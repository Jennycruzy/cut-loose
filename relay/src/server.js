import http from 'node:http';
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { SlidingWindow, Budget, validateSecret, validateLevel, validateRope, deriveToken, refuseHang, refuseCut, explorerLink } from './limits.js';

// createApp builds the relay. `chain` has call(func, args), balance(), rig(token)
// and limits(); tests pass a fake one, the real service passes a Chain.
//
// A visitor's browser keeps a secret. The relay turns it into the token the
// chain sees (see deriveToken), so a token read from a block is no use to
// anyone: only the browser that holds the secret can act on that rig.
export function createApp(cfg, chain) {
  const now = cfg.now || (() => Date.now());
  // the site can be served from more than one address (comma-separated); CORS answers only those
  const siteOrigins = String(cfg.siteOrigin || '').split(',').map((o) => o.trim()).filter(Boolean);
  const ipLimit = new SlidingWindow(cfg.ipPerMinute, 60000, now);
  const tokenLimit = new SlidingWindow(cfg.tokenPerMinute, 60000, now);
  const lastSeen = new Map(); // token -> ms of the last action
  let savedBudget = null;
  const log = cfg.log || (() => {});
  const stats = { served: 0, refused: 0, swept: 0, sweepErrors: 0, startedAt: now() };
  let queued = 0;
  let tail = Promise.resolve();

  if (cfg.stateFile && existsSync(cfg.stateFile)) {
    try {
      const saved = JSON.parse(readFileSync(cfg.stateFile, 'utf8'));
      // the older file was only the idle timers, token by token
      const timers = saved.lastSeen || (saved.budget ? {} : saved);
      for (const [t, ms] of Object.entries(timers)) lastSeen.set(t, ms);
      savedBudget = saved.budget || null;
    } catch {
      /* a damaged state file only means idle timers and the day's budget start over */
    }
  }
  const budget = new Budget(cfg.budgetUgnot, now, savedBudget);
  const saveState = () => {
    if (cfg.stateFile) writeFileSync(cfg.stateFile, JSON.stringify({ lastSeen: Object.fromEntries(lastSeen), budget: budget.snapshot() }));
  };

  // one queue: every transaction waits for the one before it, so the account
  // sequence never clashes.
  function enqueue(job) {
    queued++;
    const run = tail.then(job, job);
    tail = run.then(() => { queued--; }, () => { queued--; });
    return run;
  }

  function refuse(res, status, code, error, extra = {}) {
    stats.refused++;
    send(res, status, { ok: false, code, error, ...extra });
  }

  function send(res, status, body, req) {
    const headers = { 'content-type': 'application/json', 'cache-control': 'no-store' };
    const origin = res.req && res.req.headers.origin;
    if (origin && siteOrigins.includes(origin)) {
      headers['access-control-allow-origin'] = origin;
      headers.vary = 'Origin';
    }
    res.writeHead(status, headers);
    res.end(JSON.stringify(body));
  }

  function clientIp(req) {
    if (cfg.trustProxy) {
      const f = req.headers['x-forwarded-for'];
      if (f) return String(f).split(',')[0].trim();
    }
    return req.socket.remoteAddress || 'unknown';
  }

  async function readJson(req) {
    const chunks = [];
    let size = 0;
    for await (const c of req) {
      size += c.length;
      if (size > 2048) throw Object.assign(new Error('request body is too large'), { status: 413 });
      chunks.push(c);
    }
    try {
      return JSON.parse(Buffer.concat(chunks).toString('utf8') || '{}');
    } catch {
      throw Object.assign(new Error('request body is not valid JSON'), { status: 400 });
    }
  }

  function txBody(func, tx, token) {
    return {
      ok: true,
      func,
      token,
      hash: tx.hash,
      height: tx.height,
      gasUsed: tx.gasUsed,
      storageDelta: tx.storageDelta,
      explorer: explorerLink(cfg.explorer, tx.hash, cfg.chainId),
    };
  }

  // logTx writes one line per transaction: no secret, and only the start of
  // the token (which is public on the chain anyway).
  function logTx(kind, level, extra, tx) {
    const gas = tx && tx.ok ? tx.gasUsed : '-';
    const outcome = tx && tx.ok ? 'ok' : 'err ' + JSON.stringify(tx ? tx.reason : 'no answer');
    log('tx kind=' + kind + ' level=' + (level ?? '-') + ' ' + extra + ' hash=' + (tx && tx.hash ? tx.hash : '-') + ' gas=' + gas + ' ' + outcome);
  }

  // act runs one on-chain action for a visitor: the secret becomes a token,
  // then limits, the free checks the realm would make, the budget, the queue.
  async function act(req, res, func, build) {
    if (req.method !== 'POST') return refuse(res, 405, 'method', 'use POST');
    let body;
    try {
      body = await readJson(req);
    } catch (e) {
      return refuse(res, e.status || 400, 'bad_body', e.message);
    }
    const secretErr = validateSecret(body.secret);
    if (secretErr) return refuse(res, 400, 'bad_secret', secretErr);
    const token = deriveToken(cfg.tokenKey, body.secret);
    const args = build(body, token);
    if (typeof args === 'string') return refuse(res, 400, 'bad_input', args);

    const wait1 = ipLimit.take(clientIp(req));
    if (wait1) return refuse(res, 429, 'ip_rate_limit', 'too many requests from your address; try again in ' + Math.ceil(wait1 / 1000) + ' s', { retryAfterMs: wait1 });
    const wait2 = tokenLimit.take(token);
    if (wait2) return refuse(res, 429, 'token_rate_limit', 'too many requests for this visitor; try again in ' + Math.ceil(wait2 / 1000) + ' s', { retryAfterMs: wait2 });

    // Refuse for free what the realm would refuse, so no fee is paid for it.
    let level = body.level;
    try {
      if (func === 'Hang') {
        const why = refuseHang(await chain.limits(), body.level);
        if (why) {
          log('refused kind=Hang level=' + level + ' token=' + token.slice(0, 6) + ' why=' + JSON.stringify(why));
          return refuse(res, 422, 'chain_refused', why);
        }
      } else {
        const rig = await chain.rig(token);
        if (!rig) {
          lastSeen.delete(token);
          log('refused kind=' + func + ' token=' + token.slice(0, 6) + ' why="no rig"');
          return refuse(res, 422, 'no_rig', 'there is no rig for this visitor: hang one first');
        }
        level = rig.level;
        const why = func === 'Cut' ? refuseCut(rig, body.rope) : null;
        if (why) {
          log('refused kind=Cut level=' + level + ' token=' + token.slice(0, 6) + ' why=' + JSON.stringify(why));
          return refuse(res, 422, 'chain_refused', why);
        }
      }
    } catch (e) {
      return refuse(res, 502, 'chain_unreachable', String(e.message));
    }

    // a reset gives deposits back, so it is never refused for budget
    if (func !== 'Reset') {
      let bal;
      try {
        bal = await chain.balance();
      } catch (e) {
        return refuse(res, 502, 'chain_unreachable', String(e.message));
      }
      const b = budget.check(bal);
      if (budget.dirty) {
        budget.dirty = false;
        saveState();
      }
      if (!b.ok) {
        log('refused kind=' + func + ' why="budget" spent=' + b.spent + ' cap=' + b.cap);
        return refuse(res, 429, 'budget_used', 'the daily budget of the house is used up (' + b.spent + ' of ' + b.cap + ' ugnot); it starts again at 00:00 UTC', { spent: b.spent, cap: b.cap });
      }
    }

    let tx;
    try {
      tx = await enqueue(() => chain.call(func, args));
    } catch (e) {
      logTx(func, level, 'token=' + token.slice(0, 6), { ok: false, reason: String(e.message) });
      return refuse(res, 502, 'chain_unreachable', String(e.message));
    }
    logTx(func, level, 'token=' + token.slice(0, 6) + (func === 'Cut' ? ' rope=' + body.rope : ''), tx);
    if (!tx.ok) return refuse(res, 422, 'chain_refused', tx.reason);
    stats.served++;
    if (func === 'Reset') {
      lastSeen.delete(token);
      budget.release(token);
    } else {
      lastSeen.set(token, now());
      budget.addStorage(token, tx.storageDelta);
    }
    saveState();
    send(res, 200, txBody(func, tx, token));
  }

  // tokenFor tells the page which token its secret stands for, so it can read
  // its rig on the chain. It costs nothing and touches no chain.
  async function tokenFor(req, res) {
    if (req.method !== 'POST') return refuse(res, 405, 'method', 'use POST');
    let body;
    try {
      body = await readJson(req);
    } catch (e) {
      return refuse(res, e.status || 400, 'bad_body', e.message);
    }
    const err = validateSecret(body.secret);
    if (err) return refuse(res, 400, 'bad_secret', err);
    const wait = ipLimit.take(clientIp(req));
    if (wait) return refuse(res, 429, 'ip_rate_limit', 'too many requests from your address; try again in ' + Math.ceil(wait / 1000) + ' s', { retryAfterMs: wait });
    send(res, 200, { ok: true, token: deriveToken(cfg.tokenKey, body.secret) });
  }

  // health: the full picture (house balance and budget) goes only to a caller on
  // this machine that did not come through the proxy; everyone else learns
  // just whether the relay is up.
  async function health(req, res) {
    const local = !req.headers['x-forwarded-for'] && ['127.0.0.1', '::1', '::ffff:127.0.0.1'].includes(req.socket.remoteAddress);
    let balance = null;
    let b = null;
    try {
      balance = await chain.balance();
      b = budget.check(balance);
    } catch {
      /* health still answers when the node does not */
    }
    if (!local) return send(res, 200, { ok: balance !== null, queued });
    send(res, 200, {
      ok: balance !== null,
      queued,
      rigsTracked: lastSeen.size,
      balanceUgnot: balance,
      fee: chain.gasFee || null,
      budget: b,
      stats,
      uptimeMs: now() - stats.startedAt,
    });
  }

  const server = http.createServer(async (req, res) => {
    res.req = req;
    try {
      const url = new URL(req.url, 'http://x');
      if (req.method === 'OPTIONS') {
        const origin = req.headers.origin;
        if (origin && siteOrigins.includes(origin)) {
          res.writeHead(204, {
            'access-control-allow-origin': origin,
            'access-control-allow-methods': 'GET, POST, OPTIONS',
            'access-control-allow-headers': 'content-type',
            'access-control-max-age': '600',
            vary: 'Origin',
          });
        } else {
          res.writeHead(403);
        }
        return res.end();
      }
      if (url.pathname === '/api/health' && req.method === 'GET') return health(req, res);
      if (url.pathname === '/api/token') return tokenFor(req, res);
      if (url.pathname === '/api/hang') {
        return act(req, res, 'Hang', (b, token) => validateLevel(b.level) || [token, b.level]);
      }
      if (url.pathname === '/api/cut') {
        return act(req, res, 'Cut', (b, token) => validateRope(b.rope) || [token, b.rope]);
      }
      if (url.pathname === '/api/reset') {
        return act(req, res, 'Reset', (b, token) => [token]);
      }
      return refuse(res, 404, 'not_found', 'no such endpoint');
    } catch (e) {
      return refuse(res, 500, 'internal', String(e.message));
    }
  });

  // The sweeper resets every token idle for longer than idleMs, so deposits
  // come back to the house. It goes through the same queue as visitors.
  async function sweep() {
    const t = now();
    ipLimit.prune();
    tokenLimit.prune();
    const idle = [...lastSeen].filter(([, ms]) => t - ms > cfg.idleMs).map(([tok]) => tok);
    const done = [];
    for (const token of idle) {
      try {
        const tx = await enqueue(() => chain.call('Reset', [token]));
        logTx('Reset', null, 'token=' + token.slice(0, 6) + ' sweep', tx);
        if (tx.ok || /no rig/i.test(tx.reason || '')) {
          lastSeen.delete(token);
          budget.release(token);
          stats.swept++;
          done.push({ token, storageDelta: tx.storageDelta ?? null });
        } else {
          stats.sweepErrors++;
        }
      } catch {
        stats.sweepErrors++;
      }
    }
    if (done.length) saveState();
    return done;
  }

  let timer = null;
  return {
    server,
    sweep,
    lastSeen,
    budget,
    stats,
    listen(port, host) {
      return new Promise((resolve) => {
        server.listen(port, host, () => {
          if (cfg.sweepEveryMs > 0) timer = setInterval(() => sweep().catch(() => {}), cfg.sweepEveryMs);
          resolve(server.address());
        });
      });
    },
    close() {
      if (timer) clearInterval(timer);
      return new Promise((r) => server.close(r));
    },
  };
}
