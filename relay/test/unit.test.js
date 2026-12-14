import test from 'node:test';
import assert from 'node:assert/strict';
import { createApp } from '../src/server.js';
import { run } from '../src/chain.js';
import { SlidingWindow, Budget, parseTx, explorerLink, validateToken, validateLevel, validateRope } from '../src/limits.js';

test('tokens: 8 to 32 characters of a-z and 0-9', () => {
  assert.equal(validateToken('abcdefgh'), null);
  assert.equal(validateToken('a'.repeat(32)), null);
  for (const bad of ['abcdefg', 'a'.repeat(33), 'ABCDEFGH', 'abcdefg!', 'abc defgh', '', 5, null, undefined]) {
    assert.notEqual(validateToken(bad), null, String(bad));
  }
});

test('levels run 1 to 7 and ropes are small whole numbers', () => {
  assert.equal(validateLevel(1), null);
  assert.equal(validateLevel(7), null);
  for (const bad of [0, 8, 1.5, '3', null]) assert.notEqual(validateLevel(bad), null);
  assert.equal(validateRope(0), null);
  assert.equal(validateRope(63), null);
  for (const bad of [-1, 64, 2.5, '1']) assert.notEqual(validateRope(bad), null);
});

test('sliding window refuses the hit over the limit and frees it later', () => {
  let t = 1000;
  const w = new SlidingWindow(2, 60000, () => t);
  assert.equal(w.take('ip'), 0);
  assert.equal(w.take('ip'), 0);
  assert.ok(w.take('ip') > 0);
  assert.equal(w.take('other'), 0, 'another key has its own window');
  t += 60001;
  assert.equal(w.take('ip'), 0);
  w.prune();
});

test('budget counts what the balance lost since the first look of the day', () => {
  let t = Date.UTC(2026, 11, 14, 12);
  const b = new Budget(1000, () => t);
  assert.equal(b.check(5000).ok, true);
  assert.deepEqual(b.check(4500), { ok: true, spent: 500, cap: 1000, left: 500 });
  assert.equal(b.check(4000).ok, false);
  assert.equal(b.check(4900).ok, true, 'a refund brings the spend back down');
  t += 86400000;
  assert.equal(b.check(3000).ok, true, 'a new day starts from the new balance');
  assert.equal(b.check(3000).spent, 0);
});

test('parseTx reads a success and a refusal', () => {
  const ok = parseTx('\nOK!\nGAS WANTED: 1\nGAS USED:   6755925\nHEIGHT:     3\nSTORAGE DELTA:  -103 bytes\nTX HASH:    abc/def=\n');
  assert.deepEqual(ok, { ok: true, hash: 'abc/def=', height: 3, gasUsed: 6755925, storageDelta: -103 });
  const noDelta = parseTx('OK!\nGAS USED:   5\nHEIGHT:     9\nTX HASH:    h\n');
  assert.equal(noDelta.storageDelta, null);
  const bad = parseTx('--= Error =--\nData: that rope is already cut\nMsg Traces:\n');
  assert.deepEqual(bad, { ok: false, reason: 'that rope is already cut' });
});

test('explorer link encodes the hash', () => {
  assert.equal(explorerLink('https://gnoscan.io', 'a+b/c=', 'gnoland-1'), 'https://gnoscan.io/transactions/details?txhash=a%2Bb%2Fc%3D');
  assert.match(explorerLink('https://gnoscan.io', 'h', 'onyx-1'), /&chainId=onyx-1$/);
});

// ---- the server, with a fake chain

function fakeChain(over = {}) {
  const calls = [];
  let balance = 100000000;
  let seq = 0;
  return {
    calls,
    setBalance: (b) => (balance = b),
    async balance() { return balance; },
    async call(func, args) {
      calls.push([func, ...args]);
      if (over.fail) return { ok: false, reason: over.fail };
      seq++;
      return { ok: true, hash: 'hash' + seq, height: seq, gasUsed: 100, storageDelta: func === 'Reset' ? -500 : 500 };
    },
  };
}
const baseCfg = {
  siteOrigin: 'https://site.example', explorer: 'https://gnoscan.io', chainId: 'onyx-1',
  budgetUgnot: 1000000, ipPerMinute: 100, tokenPerMinute: 100, idleMs: 1000, sweepEveryMs: 0, trustProxy: false,
};
async function start(cfgOver = {}, chainOver = {}) {
  const chain = fakeChain(chainOver);
  const app = createApp({ ...baseCfg, ...cfgOver }, chain);
  const addr = await app.listen(0, '127.0.0.1');
  const base = 'http://127.0.0.1:' + addr.port;
  const post = (path, body, headers = {}) =>
    fetch(base + path, { method: 'POST', headers: { 'content-type': 'application/json', ...headers }, body: JSON.stringify(body) }).then(async (r) => ({ status: r.status, headers: r.headers, body: await r.json() }));
  return { app, chain, base, post };
}

test('hang, cut and reset sign one call each and return the receipt', async () => {
  const { app, chain, post } = await start();
  const a = await post('/api/hang', { token: 'tokenone1', level: 3 });
  assert.equal(a.status, 200);
  assert.equal(a.body.hash, 'hash1');
  assert.match(a.body.explorer, /txhash=hash1&chainId=onyx-1/);
  assert.equal((await post('/api/cut', { token: 'tokenone1', rope: 1 })).status, 200);
  assert.equal((await post('/api/reset', { token: 'tokenone1' })).status, 200);
  assert.deepEqual(chain.calls, [['Hang', 'tokenone1', 3], ['Cut', 'tokenone1', 1], ['Reset', 'tokenone1']]);
  assert.equal(app.lastSeen.size, 0, 'a reset token is no longer tracked');
  await app.close();
});

test('bad input is refused loudly with a code and a reason', async () => {
  const { app, post } = await start();
  const r1 = await post('/api/hang', { token: 'SHORT', level: 1 });
  assert.equal(r1.status, 400);
  assert.equal(r1.body.ok, false);
  assert.equal(r1.body.code, 'bad_token');
  assert.match(r1.body.error, /8 to 32/);
  assert.equal((await post('/api/hang', { token: 'tokenone1', level: 99 })).body.code, 'bad_input');
  assert.equal((await post('/api/cut', { token: 'tokenone1', rope: 'x' })).body.code, 'bad_input');
  const get = await fetch(app.server.address() ? 'http://127.0.0.1:' + app.server.address().port + '/api/hang' : '');
  assert.equal(get.status, 405);
  const nf = await fetch('http://127.0.0.1:' + app.server.address().port + '/nope');
  assert.equal(nf.status, 404);
  await app.close();
});

test('a refusal from the chain is passed on with its reason', async () => {
  const { app, post } = await start({}, { fail: 'that rope is already cut' });
  const r = await post('/api/cut', { token: 'tokenone1', rope: 2 });
  assert.equal(r.status, 422);
  assert.equal(r.body.code, 'chain_refused');
  assert.equal(r.body.error, 'that rope is already cut');
  await app.close();
});

test('per-IP and per-token limits refuse with 429 and a wait time', async () => {
  const a = await start({ ipPerMinute: 2 });
  await a.post('/api/hang', { token: 'tokenone1', level: 1 });
  await a.post('/api/hang', { token: 'tokentwo2', level: 1 });
  const r = await a.post('/api/hang', { token: 'tokenthr3', level: 1 });
  assert.equal(r.status, 429);
  assert.equal(r.body.code, 'ip_rate_limit');
  assert.ok(r.body.retryAfterMs > 0);
  assert.equal(a.chain.calls.length, 2, 'the refused call never reached the chain');
  await a.app.close();

  const b = await start({ tokenPerMinute: 1 });
  await b.post('/api/hang', { token: 'tokenone1', level: 1 });
  const r2 = await b.post('/api/cut', { token: 'tokenone1', rope: 0 });
  assert.equal(r2.body.code, 'token_rate_limit');
  assert.equal((await b.post('/api/hang', { token: 'tokentwo2', level: 1 })).status, 200, 'other tokens are not slowed');
  await b.app.close();
});

test('the daily budget refuses a hang and a cut but never a reset', async () => {
  const { app, chain, post } = await start({ budgetUgnot: 1000 });
  assert.equal((await post('/api/hang', { token: 'tokenone1', level: 1 })).status, 200);
  chain.setBalance(100000000 - 1500); // the house balance fell by 1500
  const r = await post('/api/hang', { token: 'tokentwo2', level: 1 });
  assert.equal(r.status, 429);
  assert.equal(r.body.code, 'budget_used');
  assert.match(r.body.error, /00:00 UTC/);
  assert.equal((await post('/api/cut', { token: 'tokenone1', rope: 0 })).body.code, 'budget_used');
  assert.equal((await post('/api/reset', { token: 'tokenone1' })).status, 200);
  await app.close();
});

test('two simultaneous requests are queued and both succeed in order', async () => {
  const chain = fakeChain();
  let active = 0;
  let overlap = false;
  const slow = chain.call.bind(chain);
  chain.call = async (f, a) => {
    active++;
    if (active > 1) overlap = true;
    await new Promise((r) => setTimeout(r, 40));
    const out = await slow(f, a);
    active--;
    return out;
  };
  const app = createApp(baseCfg, chain);
  const addr = await app.listen(0, '127.0.0.1');
  const url = 'http://127.0.0.1:' + addr.port;
  const go = (body) => fetch(url + '/api/cut', { method: 'POST', body: JSON.stringify(body) }).then((r) => r.json());
  const [x, y] = await Promise.all([go({ token: 'tokenone1', rope: 0 }), go({ token: 'tokentwo2', rope: 1 })]);
  assert.equal(x.ok, true);
  assert.equal(y.ok, true);
  assert.equal(overlap, false, 'the chain never saw two calls at once');
  assert.notEqual(x.hash, y.hash);
  await app.close();
});

test('CORS answers only the site origin', async () => {
  const { app, base, post } = await start();
  const ok = await post('/api/hang', { token: 'tokenone1', level: 1 }, { origin: 'https://site.example' });
  assert.equal(ok.headers.get('access-control-allow-origin'), 'https://site.example');
  const other = await post('/api/hang', { token: 'tokentwo2', level: 1 }, { origin: 'https://evil.example' });
  assert.equal(other.headers.get('access-control-allow-origin'), null);
  const pre = await fetch(base + '/api/cut', { method: 'OPTIONS', headers: { origin: 'https://site.example' } });
  assert.equal(pre.status, 204);
  assert.equal(pre.headers.get('access-control-allow-origin'), 'https://site.example');
  const preBad = await fetch(base + '/api/cut', { method: 'OPTIONS', headers: { origin: 'https://evil.example' } });
  assert.equal(preBad.status, 403);
  await app.close();
});

test('health reports queue, balance and budget', async () => {
  const { app, base } = await start();
  const h = await fetch(base + '/api/health').then((r) => r.json());
  assert.equal(h.ok, true);
  assert.equal(h.queued, 0);
  assert.equal(h.balanceUgnot, 100000000);
  assert.equal(h.budget.cap, 1000000);
  await app.close();
});

test('health shows the balance only to a direct local caller, never through the proxy', async () => {
  const { app, base } = await start();
  const viaProxy = await fetch(base + '/api/health', { headers: { 'x-forwarded-for': '203.0.113.9' } }).then((r) => r.json());
  assert.deepEqual(Object.keys(viaProxy).sort(), ['ok', 'queued']);
  assert.equal(viaProxy.ok, true);
  await app.close();
});

test('the sweeper resets idle tokens only', async () => {
  let t = 1000000;
  const { app, chain, post } = await start({ now: () => t, idleMs: 60000 });
  await post('/api/hang', { token: 'tokenone1', level: 1 });
  t += 50000;
  await post('/api/hang', { token: 'tokentwo2', level: 2 });
  t += 20000; // tokenone1 idle 70 s, tokentwo2 idle 20 s
  const done = await app.sweep();
  assert.deepEqual(done, [{ token: 'tokenone1', storageDelta: -500 }]);
  assert.deepEqual(chain.calls.at(-1), ['Reset', 'tokenone1']);
  assert.equal(app.lastSeen.has('tokentwo2'), true);
  assert.equal(app.stats.swept, 1);
  await app.close();
});

test('a body that is not JSON or is too large is refused', async () => {
  const { app, base } = await start();
  const bad = await fetch(base + '/api/hang', { method: 'POST', body: '{nope' });
  assert.equal(bad.status, 400);
  const big = await fetch(base + '/api/hang', { method: 'POST', body: 'x'.repeat(5000) });
  assert.equal(big.status, 413);
  await app.close();
});

test('a node call that does not finish is killed and refused, not waited on for ever', async () => {
  const t0 = Date.now();
  await assert.rejects(() => run('/bin/sleep', ['5'], '', 200), /took too long/);
  assert.ok(Date.now() - t0 < 2000, 'refused soon after the limit');
  assert.equal(await run('/bin/echo', ['fine'], '', 2000), 'fine\n');
});
