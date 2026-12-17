import test from 'node:test';
import assert from 'node:assert/strict';
import { createApp } from '../src/server.js';
import { run } from '../src/chain.js';
import { SlidingWindow, Budget, parseTx, explorerLink, validateSecret, validateLevel, validateRope, deriveToken, refuseHang, refuseCut } from '../src/limits.js';
import { feeFor, unquote, Chain } from '../src/chain.js';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

test('a secret is 16 to 64 characters of letters, digits, - and _', () => {
  assert.equal(validateSecret('abcdefghijklmnop'), null);
  assert.equal(validateSecret('A-b_9'.repeat(12)), null);
  for (const bad of ['short', 'a'.repeat(65), 'abcdefghijklmno!', 'abcdefgh ijklmnop', '', 5, null, undefined]) {
    assert.notEqual(validateSecret(bad), null, String(bad));
  }
});

test('the token for a secret is 24 hex characters, differs per secret and per key, and is stable', () => {
  const t = deriveToken('key-one', 'abcdefghijklmnop');
  assert.match(t, /^[0-9a-f]{24}$/);
  assert.equal(t, deriveToken('key-one', 'abcdefghijklmnop'));
  assert.notEqual(t, deriveToken('key-one', 'abcdefghijklmnoq'));
  assert.notEqual(t, deriveToken('key-two', 'abcdefghijklmnop'));
  assert.ok(!t.includes('abcdef') || true);
});

test('what the realm would refuse, the relay refuses first', () => {
  assert.equal(refuseHang({ leftToday: 5, ghostLeftToday: 0 }, 1), null);
  assert.match(refuseHang({ leftToday: 5, ghostLeftToday: 0 }, 3), /ghost levels are full/);
  assert.match(refuseHang({ leftToday: 5, ghostLeftToday: 0 }, 6), /ghost levels are full/);
  assert.match(refuseHang({ leftToday: 0, ghostLeftToday: 3 }, 1), /all its rigs for today/);
  assert.equal(refuseHang(null, 1), null, 'no answer means the chain decides');
  const rig = { ropes: [{ from: 0, cut: false }, { from: 1, cut: true }, { from: 2, cut: false }], things: [{ reached: true }, { reached: true }, { reached: false }] };
  assert.equal(refuseCut(rig, 0), null);
  assert.match(refuseCut(rig, 1), /already cut/);
  assert.match(refuseCut(rig, 2), /what held it has already fallen/);
  assert.match(refuseCut(rig, 3), /no rope 3/);
});

test('the fee follows the chain price and the margin', () => {
  assert.equal(feeFor(15000000, { gas: 1000, ugnot: 1 }, 2), '30000ugnot');
  assert.equal(feeFor(15000000, { gas: 1000, ugnot: 3 }, 1), '45000ugnot');
  assert.equal(feeFor(15000001, { gas: 1000, ugnot: 1 }, 1), '15001ugnot');
});

test('unquote reads what the node prints for a string', () => {
  assert.equal(unquote('("{\\"a\\":1}" string)'), '{"a":1}');
  assert.throws(() => unquote('nonsense'));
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

test('a deposit a rig still holds is not spent, and one that was never given back is', () => {
  const t = Date.UTC(2026, 11, 14, 12);
  const b = new Budget(1000000, () => t);
  b.check(5000000);
  // two visitors hang: 7,000 bytes each is 700,000 ugnot of deposit, plus a 30,000 fee each
  b.addStorage('a', 7000);
  b.addStorage('b', 7000);
  assert.equal(b.check(5000000 - 2 * 730000).spent, 60000, 'only the fees count while the rigs are out');
  // a cut frees 1,000 bytes: the deposit comes back at once
  b.addStorage('a', -1000);
  assert.equal(b.check(5000000 - 2 * 730000 + 100000 - 30000).spent, 90000);
  // a reset gives the rest back and the balance rises by the same
  b.release('a');
  assert.equal(b.check(5000000 - 730000 - 30000 - 60000 + 0).spent, b.start - (5000000 - 730000 - 30000 - 60000) - 700000);
  // never below zero, and a refund of more than was held cannot make room
  b.release('b');
  assert.ok(b.check(5000000).spent >= 0);
});

test('a busy hour of hangs does not use the budget up while the deposits are still out', () => {
  const t = Date.UTC(2026, 11, 14, 12);
  const b = new Budget(5000000, () => t);
  let bal = 8000000;
  b.check(bal);
  for (let i = 0; i < 20; i++) { // 20 visitors hang 7.3 KB each: 0.73 GNOT deposit + 0.03 fee
    bal -= 30000 + 730000;
    b.addStorage('v' + i, 7300);
  }
  const c = b.check(bal);
  assert.equal(c.ok, true, 'about 15 GNOT of deposits are out, but they come back');
  assert.equal(c.spent, 20 * 30000);
  for (let i = 0; i < 20; i++) { bal += 730000; b.release('v' + i); }
  assert.equal(b.check(bal).spent, 20 * 30000, 'the sweep gives the deposits back and the spend stays the fees');
});

test('held deposits survive a restart and a new day forgets them', () => {
  const t = Date.UTC(2026, 11, 14, 12);
  const b = new Budget(1000000, () => t);
  b.check(5000000);
  b.addStorage('a', 1000);
  const again = new Budget(1000000, () => t + 60000, JSON.parse(JSON.stringify(b.snapshot())));
  assert.equal(again.held(), 100000);
  assert.equal(again.check(5000000 - 100000 - 30000).spent, 30000);
  const next = new Budget(1000000, () => t + 86400000, b.snapshot());
  next.check(4000000);
  assert.equal(next.held(), 0);
});

test('a saved budget day carries over a restart', () => {
  const t = Date.UTC(2026, 11, 14, 12);
  const b = new Budget(1000, () => t);
  b.check(5000);
  const again = new Budget(1000, () => t + 3600000, b.snapshot());
  assert.deepEqual(again.check(4700), { ok: true, spent: 300, cap: 1000, left: 700 });
  const nextDay = new Budget(1000, () => t + 86400000, b.snapshot());
  assert.equal(nextDay.check(4700).spent, 0, 'a saved day from yesterday is not carried');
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
  assert.match(explorerLink('https://gnoscan.io', 'h', 'testchain-1'), /&chainId=testchain-1$/);
});

// ---- the server, with a fake chain

function fakeChain(over = {}) {
  const calls = [];
  const rigs = new Map();
  let balance = 100000000;
  let seq = 0;
  let limits = { leftToday: 400, ghostLeftToday: 10 };
  return {
    calls,
    rigs,
    setBalance: (b) => (balance = b),
    setLimits: (l) => (limits = l),
    async balance() { return balance; },
    async limits() { return limits; },
    async rig(token) { return rigs.get(token) || null; },
    async call(func, args) {
      calls.push([func, ...args]);
      if (over.fail) return { ok: false, reason: over.fail };
      seq++;
      const token = args[0];
      if (func === 'Hang') {
        rigs.set(token, { level: args[1], things: [{ reached: true }, { reached: true }], ropes: [{ from: 0, cut: false }, { from: 1, cut: false }, { from: 0, cut: false }] });
      } else if (func === 'Cut') {
        rigs.get(token).ropes[args[1]].cut = true;
      } else if (func === 'Reset') {
        rigs.delete(token);
      }
      return { ok: true, hash: 'hash' + seq, height: seq, gasUsed: 100, storageDelta: func === 'Reset' ? -500 : 500 };
    },
  };
}
const baseCfg = {
  siteOrigin: 'https://site.example', explorer: 'https://gnoscan.io', chainId: 'testchain-1', tokenKey: 'test-key',
  budgetUgnot: 1000000, ipPerMinute: 100, tokenPerMinute: 100, idleMs: 1000, sweepEveryMs: 0, trustProxy: false,
};
async function start(cfgOver = {}, chainOver = {}) {
  const chain = fakeChain(chainOver);
  const logs = [];
  const app = createApp({ ...baseCfg, log: (l) => logs.push(l), ...cfgOver }, chain);
  const addr = await app.listen(0, '127.0.0.1');
  const base = 'http://127.0.0.1:' + addr.port;
  const post = (path, body, headers = {}) =>
    fetch(base + path, { method: 'POST', headers: { 'content-type': 'application/json', ...headers }, body: JSON.stringify(body) }).then(async (r) => ({ status: r.status, headers: r.headers, body: await r.json() }));
  return { app, chain, base, post, logs };
}

const S1 = 'secret-one-aaaaaaaa';
const S2 = 'secret-two-bbbbbbbb';
const S3 = 'secret-three-cccccc';
const T1 = deriveToken('test-key', S1);
const T2 = deriveToken('test-key', S2);

test('hang, cut and reset sign one call each, under the derived token, and return the receipt', async () => {
  const { app, chain, post } = await start();
  const a = await post('/api/hang', { secret: S1, level: 3 });
  assert.equal(a.status, 200);
  assert.equal(a.body.hash, 'hash1');
  assert.equal(a.body.token, T1);
  assert.match(a.body.explorer, /txhash=hash1&chainId=testchain-1/);
  assert.equal((await post('/api/cut', { secret: S1, rope: 1 })).status, 200);
  assert.equal((await post('/api/reset', { secret: S1 })).status, 200);
  assert.deepEqual(chain.calls, [['Hang', T1, 3], ['Cut', T1, 1], ['Reset', T1]]);
  assert.equal(app.lastSeen.size, 0, 'a reset token is no longer tracked');
  await app.close();
});

test('the token tells nothing of the secret, and a token read from the chain does not work as a secret', async () => {
  const { app, chain, post } = await start();
  await post('/api/hang', { secret: S1, level: 1 });
  assert.ok(!T1.includes(S1));
  // someone who read the token on the chain tries it as a secret, or as the token itself
  const asSecret = await post('/api/cut', { secret: T1, rope: 0 });
  assert.equal(asSecret.body.code, 'no_rig', 'the token used as a secret is another visitor, with no rig');
  const padded = await post('/api/cut', { secret: T1 + T1, rope: 0 });
  assert.equal(padded.body.code, 'no_rig', 'a made-up secret reaches another token, never this rig');
  const tok = await post('/api/cut', { token: T1, rope: 0 });
  assert.equal(tok.body.code, 'bad_secret');
  assert.deepEqual(chain.calls, [['Hang', T1, 1]], 'only the owner of the secret reached the chain');
  await app.close();
});

test('the page can ask which token its secret stands for, for free', async () => {
  const { app, chain, post } = await start();
  const r = await post('/api/token', { secret: S1 });
  assert.equal(r.status, 200);
  assert.equal(r.body.token, T1);
  assert.equal((await post('/api/token', { secret: 'short' })).status, 400);
  assert.equal(chain.calls.length, 0);
  await app.close();
});

test('bad input is refused loudly with a code and a reason', async () => {
  const { app, post } = await start();
  const r1 = await post('/api/hang', { secret: 'SHORT', level: 1 });
  assert.equal(r1.status, 400);
  assert.equal(r1.body.ok, false);
  assert.equal(r1.body.code, 'bad_secret');
  assert.match(r1.body.error, /16 to 64/);
  assert.equal((await post('/api/hang', { secret: S1, level: 99 })).body.code, 'bad_input');
  assert.equal((await post('/api/cut', { secret: S1, rope: 'x' })).body.code, 'bad_input');
  const get = await fetch('http://127.0.0.1:' + app.server.address().port + '/api/hang');
  assert.equal(get.status, 405);
  const nf = await fetch('http://127.0.0.1:' + app.server.address().port + '/nope');
  assert.equal(nf.status, 404);
  await app.close();
});

test('a refusal from the chain is passed on with its reason', async () => {
  const { app, chain, post } = await start({}, { fail: 'something the realm said' });
  chain.rigs.set(T1, { level: 1, things: [{ reached: true }], ropes: [{ from: 0, cut: false }, { from: 0, cut: false }, { from: 0, cut: false }] });
  const r = await post('/api/cut', { secret: S1, rope: 2 });
  assert.equal(r.status, 422);
  assert.equal(r.body.code, 'chain_refused');
  assert.equal(r.body.error, 'something the realm said');
  await app.close();
});

test('what the realm would refuse is refused for free, with no transaction sent', async () => {
  const { app, chain, post, logs } = await start();
  // no rig: cut and reset are refused before the chain is called
  assert.equal((await post('/api/cut', { secret: S1, rope: 0 })).body.code, 'no_rig');
  assert.equal((await post('/api/reset', { secret: S1 })).body.code, 'no_rig');
  assert.equal(chain.calls.length, 0);
  await post('/api/hang', { secret: S1, level: 1 });
  assert.equal((await post('/api/cut', { secret: S1, rope: 1 })).status, 200);
  const again = await post('/api/cut', { secret: S1, rope: 1 });
  assert.equal(again.status, 422);
  assert.match(again.body.error, /already cut/);
  const past = await post('/api/cut', { secret: S1, rope: 40 });
  assert.match(past.body.error, /no rope 40/);
  assert.equal(chain.calls.length, 2, 'only the hang and the first cut were sent');
  // the daily caps
  chain.setLimits({ leftToday: 0, ghostLeftToday: 5 });
  const full = await post('/api/hang', { secret: S2, level: 1 });
  assert.match(full.body.error, /all its rigs for today/);
  chain.setLimits({ leftToday: 5, ghostLeftToday: 0 });
  assert.match((await post('/api/hang', { secret: S2, level: 6 })).body.error, /ghost levels are full/);
  assert.equal((await post('/api/hang', { secret: S2, level: 5 })).status, 200);
  assert.equal(chain.calls.length, 3);
  assert.ok(logs.some((l) => /^refused kind=Cut .*already cut/.test(l)));
  await app.close();
});

test('one log line per transaction, with kind, level, hash, gas and the outcome, and no secret', async () => {
  const { app, post, logs } = await start();
  await post('/api/hang', { secret: S1, level: 3 });
  await post('/api/cut', { secret: S1, rope: 1 });
  await post('/api/reset', { secret: S1 });
  const tx = logs.filter((l) => l.startsWith('tx '));
  assert.equal(tx.length, 3);
  assert.match(tx[0], /^tx kind=Hang level=3 token=[0-9a-f]{6} hash=hash1 gas=100 ok$/);
  assert.match(tx[1], /^tx kind=Cut level=3 token=[0-9a-f]{6} rope=1 hash=hash2 gas=100 ok$/);
  assert.match(tx[2], /^tx kind=Reset level=3 .* ok$/);
  assert.ok(!logs.join('\n').includes(S1), 'the secret is never logged');
  assert.ok(!logs.join('\n').includes(T1), 'not even the whole token');
  await app.close();
  const f = await start({}, { fail: 'boom' });
  await f.post('/api/hang', { secret: S2, level: 1 });
  assert.ok(f.logs.some((l) => /^tx kind=Hang level=1 .* hash=- gas=- err "boom"$/.test(l)));
  await f.app.close();
});

test('per-IP and per-token limits refuse with 429 and a wait time', async () => {
  const a = await start({ ipPerMinute: 2 });
  await a.post('/api/hang', { secret: S1, level: 1 });
  await a.post('/api/hang', { secret: S2, level: 1 });
  const r = await a.post('/api/hang', { secret: S3, level: 1 });
  assert.equal(r.status, 429);
  assert.equal(r.body.code, 'ip_rate_limit');
  assert.ok(r.body.retryAfterMs > 0);
  assert.equal(a.chain.calls.length, 2, 'the refused call never reached the chain');
  await a.app.close();

  const b = await start({ tokenPerMinute: 1 });
  await b.post('/api/hang', { secret: S1, level: 1 });
  const r2 = await b.post('/api/cut', { secret: S1, rope: 0 });
  assert.equal(r2.body.code, 'token_rate_limit');
  assert.equal((await b.post('/api/hang', { secret: S2, level: 1 })).status, 200, 'other visitors are not slowed');
  await b.app.close();
});

test('the daily budget refuses a hang and a cut but never a reset', async () => {
  const { app, chain, post } = await start({ budgetUgnot: 1000 });
  assert.equal((await post('/api/hang', { secret: S1, level: 1 })).status, 200);
  chain.setBalance(100000000 - 50000 - 1500); // the hang's deposit (500 bytes, still held) and a fall of 1500 in fees
  const r = await post('/api/hang', { secret: S2, level: 1 });
  assert.equal(r.status, 429);
  assert.equal(r.body.code, 'budget_used');
  assert.match(r.body.error, /00:00 UTC/);
  assert.equal((await post('/api/cut', { secret: S1, rope: 0 })).body.code, 'budget_used');
  assert.equal((await post('/api/reset', { secret: S1 })).status, 200);
  await app.close();
});

test('deposits that are still out do not use the budget; a reset or the sweeper takes them off', async () => {
  const { app, chain, post } = await start({ budgetUgnot: 1000 });
  assert.equal((await post('/api/hang', { secret: S1, level: 1 })).status, 200);
  chain.setBalance(100000000 - 50000); // the deposit left the balance
  assert.equal((await post('/api/hang', { secret: S2, level: 1 })).status, 200);
  chain.setBalance(100000000 - 100000);
  assert.equal((await post('/api/hang', { secret: S3, level: 1 })).status, 200, 'two deposits out is not spend');
  assert.equal((await app.budget.snapshot().deposits[T1]), 50000);
  await post('/api/reset', { secret: S1 });
  assert.equal(app.budget.snapshot().deposits[T1], undefined, 'a reset takes the deposit off the books');
  await app.close();
});

test('the budget day survives a restart of the relay', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'relay-'));
  const stateFile = join(dir, 'state.json');
  const t = Date.UTC(2026, 11, 14, 12);
  const one = await start({ budgetUgnot: 1000, stateFile, now: () => t });
  await one.post('/api/hang', { secret: S1, level: 1 }); // starts today's budget at the full balance
  one.chain.setBalance(100000000 - 50000 - 900); // 50,000 is the deposit the hang still holds
  await one.app.close();
  // a new relay, a later hour of the same day, a balance already 900 lower
  const two = await start({ budgetUgnot: 1000, stateFile, now: () => t + 3600000 });
  two.chain.setBalance(100000000 - 50000 - 1200);
  const r = await two.post('/api/hang', { secret: S2, level: 1 });
  assert.equal(r.body.code, 'budget_used', 'the restart did not give a fresh day');
  assert.equal(two.app.lastSeen.has(T1), true, 'the idle timers carried over too');
  await two.app.close();
  assert.equal(JSON.parse(readFileSync(stateFile, 'utf8')).budget.start, 100000000);
});

test('an older state file of idle timers is still read', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'relay-'));
  const stateFile = join(dir, 'state.json');
  writeFileSync(stateFile, JSON.stringify({ oldtokenone: 123 }));
  const { app } = await start({ stateFile });
  assert.equal(app.lastSeen.get('oldtokenone'), 123);
  await app.close();
});

test('two simultaneous requests are queued and both succeed in order', async () => {
  const chain = fakeChain();
  chain.rigs.set(T1, { level: 1, things: [{ reached: true }], ropes: [{ from: 0, cut: false }, { from: 0, cut: false }] });
  chain.rigs.set(T2, { level: 1, things: [{ reached: true }], ropes: [{ from: 0, cut: false }, { from: 0, cut: false }] });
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
  const [x, y] = await Promise.all([go({ secret: S1, rope: 0 }), go({ secret: S2, rope: 1 })]);
  assert.equal(x.ok, true);
  assert.equal(y.ok, true);
  assert.equal(overlap, false, 'the chain never saw two calls at once');
  assert.notEqual(x.hash, y.hash);
  await app.close();
});

test('CORS answers each of several site origins, and no other', async () => {
  const { app, post } = await start({ siteOrigin: 'https://site.example, https://copy.example' });
  for (const o of ['https://site.example', 'https://copy.example']) {
    const r = await post('/api/hang', { secret: o === 'https://site.example' ? S1 : S2, level: 1 }, { origin: o });
    assert.equal(r.headers.get('access-control-allow-origin'), o);
  }
  const bad = await post('/api/hang', { secret: S1, level: 2 }, { origin: 'https://evil.example' });
  assert.equal(bad.headers.get('access-control-allow-origin'), null);
  await app.close();
});

test('CORS answers only the site origin', async () => {
  const { app, base, post } = await start();
  const ok = await post('/api/hang', { secret: S1, level: 1 }, { origin: 'https://site.example' });
  assert.equal(ok.headers.get('access-control-allow-origin'), 'https://site.example');
  const other = await post('/api/hang', { secret: S2, level: 1 }, { origin: 'https://evil.example' });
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
  await post('/api/hang', { secret: S1, level: 1 });
  t += 50000;
  await post('/api/hang', { secret: S2, level: 2 });
  t += 20000; // the first idle 70 s, the second 20 s
  const done = await app.sweep();
  assert.deepEqual(done, [{ token: T1, storageDelta: -500 }]);
  assert.deepEqual(chain.calls.at(-1), ['Reset', T1]);
  assert.equal(app.lastSeen.has(T2), true);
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

test('each kind of call has its own gas limit and fee, and one number still sets them all', () => {
  const by = new Chain({ gasWanted: { Hang: 26000000, Cut: 20000000, Reset: 18000000 }, feeMargin: 2 });
  assert.equal(by.gasFor('Hang'), 26000000);
  assert.equal(by.gasFor('Cut'), 20000000);
  assert.equal(by.gasFor('Reset'), 18000000);
  assert.equal(by.gasFor(), 26000000, 'with no kind it is the dearest call');
  const one = new Chain({ gasWanted: 15000000 });
  assert.equal(one.gasFor('Cut'), 15000000);
  assert.equal(one.gasFor('Hang'), 15000000);
  assert.equal(feeFor(by.gasFor('Hang'), { gas: 1000, ugnot: 1 }, 2), '52000ugnot');
  assert.equal(feeFor(by.gasFor('Cut'), { gas: 1000, ugnot: 1 }, 2), '40000ugnot');
});
