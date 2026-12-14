import http from 'node:http';
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { SlidingWindow, Budget, validateToken, validateLevel, validateRope, explorerLink } from './limits.js';

// createApp builds the relay. `chain` has call(func, args) and balance();
// tests pass a fake one, the real service passes a Chain.
export function createApp(cfg, chain) {
  const now = cfg.now || (() => Date.now());
  const ipLimit = new SlidingWindow(cfg.ipPerMinute, 60000, now);
  const tokenLimit = new SlidingWindow(cfg.tokenPerMinute, 60000, now);
  const budget = new Budget(cfg.budgetUgnot, now);
  const lastSeen = new Map(); // token -> ms of the last action
  const stats = { served: 0, refused: 0, swept: 0, sweepErrors: 0, startedAt: now() };
  let queued = 0;
  let tail = Promise.resolve();

  if (cfg.stateFile && existsSync(cfg.stateFile)) {
    try {
      for (const [t, ms] of Object.entries(JSON.parse(readFileSync(cfg.stateFile, 'utf8')))) lastSeen.set(t, ms);
    } catch {
      /* a damaged state file only means idle timers start over */
    }
  }
  const saveState = () => {
    if (cfg.stateFile) writeFileSync(cfg.stateFile, JSON.stringify(Object.fromEntries(lastSeen)));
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
    if (origin && cfg.siteOrigin && origin === cfg.siteOrigin) {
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

  function txBody(func, tx) {
    return {
      ok: true,
      func,
      hash: tx.hash,
      height: tx.height,
      gasUsed: tx.gasUsed,
      storageDelta: tx.storageDelta,
      explorer: explorerLink(cfg.explorer, tx.hash, cfg.chainId),
    };
  }

  // act runs one on-chain action for a token: limits, budget, then the queue.
  async function act(req, res, func, build) {
    if (req.method !== 'POST') return refuse(res, 405, 'method', 'use POST');
    let body;
    try {
      body = await readJson(req);
    } catch (e) {
      return refuse(res, e.status || 400, 'bad_body', e.message);
    }
    const tokenErr = validateToken(body.token);
    if (tokenErr) return refuse(res, 400, 'bad_token', tokenErr);
    const args = build(body);
    if (typeof args === 'string') return refuse(res, 400, 'bad_input', args);

    const wait1 = ipLimit.take(clientIp(req));
    if (wait1) return refuse(res, 429, 'ip_rate_limit', 'too many requests from your address; try again in ' + Math.ceil(wait1 / 1000) + ' s', { retryAfterMs: wait1 });
    const wait2 = tokenLimit.take(body.token);
    if (wait2) return refuse(res, 429, 'token_rate_limit', 'too many requests for this token; try again in ' + Math.ceil(wait2 / 1000) + ' s', { retryAfterMs: wait2 });

    // a reset gives deposits back, so it is never refused for budget
    if (func !== 'Reset') {
      let bal;
      try {
        bal = await chain.balance();
      } catch (e) {
        return refuse(res, 502, 'chain_unreachable', String(e.message));
      }
      const b = budget.check(bal);
      if (!b.ok) {
        return refuse(res, 429, 'budget_used', 'the daily budget of the house is used up (' + b.spent + ' of ' + b.cap + ' ugnot); it starts again at 00:00 UTC', { spent: b.spent, cap: b.cap });
      }
    }

    let tx;
    try {
      tx = await enqueue(() => chain.call(func, args));
    } catch (e) {
      return refuse(res, 502, 'chain_unreachable', String(e.message));
    }
    if (!tx.ok) return refuse(res, 422, 'chain_refused', tx.reason);
    stats.served++;
    if (func === 'Reset') lastSeen.delete(body.token);
    else lastSeen.set(body.token, now());
    saveState();
    send(res, 200, txBody(func, tx));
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
        if (origin && cfg.siteOrigin && origin === cfg.siteOrigin) {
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
      if (url.pathname === '/api/hang') {
        return act(req, res, 'Hang', (b) => validateLevel(b.level) || [b.token, b.level]);
      }
      if (url.pathname === '/api/cut') {
        return act(req, res, 'Cut', (b) => validateRope(b.rope) || [b.token, b.rope]);
      }
      if (url.pathname === '/api/reset') {
        return act(req, res, 'Reset', (b) => [b.token]);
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
        if (tx.ok || /no rig/i.test(tx.reason || '')) {
          lastSeen.delete(token);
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
