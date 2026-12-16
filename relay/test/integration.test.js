// Runs the relay against a real local node (gnodev) with the realm loaded.
// Needs: RELAY_IT_RPC, RELAY_IT_CHAIN_ID, RELAY_IT_PKG, RELAY_IT_KEY_HOME,
// RELAY_IT_KEY_NAME, RELAY_IT_PASS_FILE, RELAY_IT_ADDRESS (the house key).
import test from 'node:test';
import assert from 'node:assert/strict';
import { createApp } from '../src/server.js';
import { Chain } from '../src/chain.js';
import { deriveToken } from '../src/limits.js';

const e = process.env;
const skip = !e.RELAY_IT_RPC && 'set RELAY_IT_RPC and the other RELAY_IT_* variables to run against a node';
const cfg = (over = {}) => ({
  rpc: e.RELAY_IT_RPC, chainId: e.RELAY_IT_CHAIN_ID, pkg: e.RELAY_IT_PKG, keyHome: e.RELAY_IT_KEY_HOME,
  keyName: e.RELAY_IT_KEY_NAME, passFile: e.RELAY_IT_PASS_FILE, address: e.RELAY_IT_ADDRESS, gnokey: 'gnokey',
  siteOrigin: 'https://site.example', explorer: 'https://gnoscan.io', gasFee: '30000ugnot', gasWanted: 15000000,
  maxDeposit: '5000000ugnot', budgetUgnot: 50000000, ipPerMinute: 1000, tokenPerMinute: 1000, idleMs: 300,
  sweepEveryMs: 0, trustProxy: false, tokenKey: KEY, ...over,
});
const run = Date.now().toString(36); // tokens differ between runs of the same node
const tok = (s) => ('it-' + s + '-' + run + '-xxxxxxxxxxxx').slice(0, 24); // a visitor secret
const KEY = 'integration-key';
const token = (secret) => deriveToken(KEY, secret); // what the chain sees

async function start(over) {
  const c = cfg(over);
  const chain = new Chain(c);
  const app = createApp(c, chain);
  const addr = await app.listen(0, '127.0.0.1');
  const base = 'http://127.0.0.1:' + addr.port;
  const post = (path, body) => fetch(base + path, { method: 'POST', body: JSON.stringify(body) }).then(async (r) => ({ status: r.status, body: await r.json() }));
  return { app, chain, post, base };
}

async function rigText(token) {
  const u = e.RELAY_IT_RPC + '/abci_query?path=%22vm/qeval%22&data=0x' + Buffer.from(e.RELAY_IT_PKG + '.Rig("' + token + '")').toString('hex');
  const r = await fetch(u).then((x) => x.json());
  const d = r.result.response.ResponseBase?.Data || r.result.response.Data;
  return d ? Buffer.from(d, 'base64').toString().replace(/\\"/g, '"') : '';
}

test('two clients cut at the same moment and both succeed', { skip }, async () => {
  const { app, post } = await start();
  const a = tok('ca'), b = tok('cb');
  assert.equal((await post('/api/hang', { secret: a, level: 1 })).status, 200);
  assert.equal((await post('/api/hang', { secret: b, level: 1 })).status, 200);
  const [x, y] = await Promise.all([post('/api/cut', { secret: a, rope: 2 }), post('/api/cut', { secret: b, rope: 2 })]);
  console.log('simultaneous cuts:', JSON.stringify([x.body, y.body]));
  assert.equal(x.status, 200, JSON.stringify(x.body));
  assert.equal(y.status, 200, JSON.stringify(y.body));
  assert.notEqual(x.body.hash, y.body.hash);
  assert.notEqual(x.body.height, y.body.height, 'the queue put them in different blocks');
  assert.match(x.body.explorer, /gnoscan\.io\/transactions\/details\?txhash=/);
  assert.match(await rigText(token(a)), /"rope":2,[^}]*"cut":true/);
  await post('/api/reset', { secret: a });
  await post('/api/reset', { secret: b });
  await app.close();
});

test('the chain refuses a second cut of the same rope, loudly', { skip }, async () => {
  const { app, post } = await start();
  const t = tok('cr');
  await post('/api/hang', { secret: t, level: 1 });
  assert.equal((await post('/api/cut', { secret: t, rope: 3 })).status, 200);
  const r = await post('/api/cut', { secret: t, rope: 3 });
  console.log('second cut:', JSON.stringify(r.body));
  assert.equal(r.status, 422);
  assert.match(r.body.error, /already cut/);
  await post('/api/reset', { secret: t });
  await app.close();
});

test('a rate limit refuses the request and the chain is not called', { skip }, async () => {
  const { app, post } = await start({ ipPerMinute: 1 });
  const t = tok('rl');
  assert.equal((await post('/api/hang', { secret: t, level: 1 })).status, 200);
  const r = await post('/api/cut', { secret: t, rope: 0 });
  console.log('rate limit:', JSON.stringify(r.body));
  assert.equal(r.status, 429);
  assert.equal(r.body.code, 'ip_rate_limit');
  assert.match(await rigText(token(t)), /"rope":0,[^}]*"cut":false/, 'nothing was cut');
  await app.close();
  const c = await start();
  await c.post('/api/reset', { secret: t });
  await c.app.close();
});

test('the daily budget refuses once the house balance has fallen past it', { skip }, async () => {
  const { app, post } = await start({ budgetUgnot: 1000 });
  const t = tok('bu');
  const first = await post('/api/hang', { secret: t, level: 1 });
  assert.equal(first.status, 200, JSON.stringify(first.body));
  const r = await post('/api/hang', { secret: tok('bv'), level: 1 });
  console.log('budget:', JSON.stringify(r.body));
  assert.equal(r.status, 429);
  assert.equal(r.body.code, 'budget_used');
  assert.equal((await post('/api/reset', { secret: t })).status, 200, 'a reset is allowed over budget');
  await app.close();
});

test('the sweeper resets an idle token and the deposit comes back', { skip }, async () => {
  const { app, chain, post } = await start({ idleMs: 300 });
  const t = tok('sw');
  assert.equal((await post('/api/hang', { secret: t, level: 3 })).status, 200);
  const afterHang = await chain.balance();
  assert.match(await rigText(token(t)), /"level":3/);
  await new Promise((r) => setTimeout(r, 500));
  const done = await app.sweep();
  console.log('sweeper:', JSON.stringify(done));
  assert.equal(done.length, 1);
  assert.equal(done[0].token, token(t));
  assert.ok(done[0].storageDelta < 0, 'bytes were freed: ' + done[0].storageDelta);
  const afterSweep = await chain.balance();
  console.log('balance after hang', afterHang, 'after sweep', afterSweep);
  assert.ok(afterSweep > afterHang - 100000, 'the deposit came back (gas fee aside)');
  assert.doesNotMatch(await rigText(token(t)), /"level":3/, 'the rig is gone');
  await app.close();
});
