import test from 'node:test';
import assert from 'node:assert/strict';
import { layout, boxes, overlap } from '../js/layout.js';
import { scoreCall, surprise, plainNote, ghostSet, hiddenSet, deposit, plainError } from '../js/score.js';
import { unquote, abci, objectFound, evalJSON, walkRig } from '../js/chain.js';
import { randomToken, getToken, getRecord, addToRecord } from '../js/store.js';
import { txLink, recordLink, sourceLink } from '../js/config.js';
import * as skin from '../js/skin.js';

const memory = () => { const m = new Map(); return { getItem: (k) => (m.has(k) ? m.get(k) : null), setItem: (k, v) => m.set(k, String(v)) }; };

const plain = {
  things: [
    { id: 0, kind: 'hook' }, { id: 1, kind: 'hook' },
    { id: 2, kind: 'lantern' }, { id: 3, kind: 'barrel' }, { id: 4, kind: 'lantern' }, { id: 5, kind: 'keg' }, { id: 6, kind: 'sign' },
  ],
  ropes: [
    { rope: 0, from: 0, to: 2, slot: 0 }, { rope: 1, from: 2, to: 3, slot: 0 }, { rope: 2, from: 2, to: 4, slot: 1 },
    { rope: 3, from: 3, to: 5, slot: 0 }, { rope: 4, from: 1, to: 6, slot: 0 },
  ],
};
const ghost = {
  things: [{ id: 0, kind: 'hook' }, { id: 1, kind: 'barrel' }, { id: 2, kind: 'lantern' }, { id: 3, kind: 'lantern' }, { id: 4, kind: 'keg' }],
  ropes: [
    { rope: 0, from: 0, to: 1, slot: 0 }, { rope: 1, from: 1, to: 2, slot: 0 }, { rope: 2, from: 2, to: 3, slot: 0 },
    { rope: 3, from: 3, to: 2, slot: 0 }, { rope: 4, from: 1, to: 4, slot: 1 },
  ],
};

const { readFileSync } = await import('node:fs');
const SHAPES = JSON.parse(readFileSync(new URL('./shapes.json', import.meta.url), 'utf8'));

test('layout puts hooks on the rafter and each thing a row below its holder', () => {
  const L = layout(plain);
  assert.equal(L.width, 600);
  assert.equal(L.nodes[0].y, 46);
  assert.ok(L.nodes[0].x < L.nodes[1].x);
  assert.equal(L.nodes[2].depth, 1);
  assert.equal(L.nodes[3].depth, 2);
  assert.equal(L.nodes[5].depth, 3);
  assert.ok(L.nodes[3].y > L.nodes[2].y);
  assert.ok(L.nodes[3].x < L.nodes[4].x, 'a row is ordered by where its holders hang');
  for (const n of Object.values(L.nodes)) assert.ok(n.x >= 40 && n.x <= L.width - 40, 'every thing is inside the scene');
  assert.ok(L.height > L.nodes[5].y + 60, 'the scene is fitted to the rigging, tags included');
  assert.ok(L.height < L.nodes[5].y + 120, 'and no more than a little room below it');
});

test('layout on a phone is narrower and keeps things inside', () => {
  const L = layout(plain, true);
  assert.equal(L.width, 360);
  for (const n of Object.values(L.nodes)) assert.ok(n.x >= 40 && n.x <= 320);
});

test('layout handles a loop: the second twin hangs one row below the first', () => {
  const L = layout(ghost);
  assert.equal(L.nodes[2].depth, 2);
  assert.equal(L.nodes[3].depth, 3);
});

// every size the page is drawn at: desktop, a phone at 390 and at 320 (where the
// scene is scaled down, so tag text is raised), and the longer "not hung yet" tags
const CASES = [
  { name: 'desktop', narrow: false, fs: 14.5, ll: 5 },
  { name: 'desktop preview', narrow: false, fs: 14.5, ll: 12 },
  { name: '390 px', narrow: true, fs: 15, ll: 5 },
  { name: '320 px', narrow: true, fs: 19, ll: 5 },
  { name: '320 px preview', narrow: true, fs: 19, ll: 8 },
];

test('on every level and three or more nightly riggings no thing, tag or rope number covers another', () => {
  assert.ok(SHAPES.filter((s) => s.name.startsWith('level')).length === 6);
  assert.ok(SHAPES.filter((s) => s.name.startsWith('nightly')).length >= 3);
  for (const c of CASES) {
    for (const shape of SHAPES) {
      const L = layout(shape, c.narrow, c.fs, c.ll);
      const bx = boxes(shape, L, c.fs, c.ll);
      for (let i = 0; i < bx.length; i++) {
        for (let j = i + 1; j < bx.length; j++) {
          const a = bx[i], b = bx[j];
          if (a.kind === 'thing' && b.kind === 'tag' && a.id === b.id) continue; // a tag sits under its own thing
          assert.ok(!overlap(a, b), `${shape.name} at ${c.name}: ${a.kind} ${a.id} covers ${b.kind} ${b.id}`);
        }
      }
      for (const b of bx) assert.ok(b.x >= 0 && b.x + b.w <= L.width, `${shape.name} at ${c.name}: ${b.kind} ${b.id} is inside the scene`);
    }
  }
});

test('the scene is fitted to the rigging: the lowest tag is the bottom edge', () => {
  for (const shape of SHAPES) {
    const L = layout(shape, true, 15, 5);
    const bottom = Math.max(...boxes(shape, L, 15, 5).map((b) => b.y + b.h));
    assert.ok(L.height - bottom >= 8 && L.height - bottom <= 30, `${shape.name}: ${L.height - bottom} units under the lowest box`);
  }
});

test('a rope number sits on its rope, clear of both ends', () => {
  for (const shape of SHAPES) {
    const L = layout(shape);
    for (const r of shape.ropes) {
      const a = L.nodes[r.from], b = L.nodes[r.to], bd = L.badges[r.rope];
      const lo = Math.min(a.y, b.y), hi = Math.max(a.y, b.y);
      if (lo === hi) assert.ok(bd.x > Math.min(a.x, b.x) && bd.x < Math.max(a.x, b.x), `${shape.name} rope ${r.rope}: number between its two ends`);
      else assert.ok(bd.y > lo && bd.y < hi, `${shape.name} rope ${r.rope}: number between its two ends`);
    }
  }
});

test('scoring counts a thing right when the call matches what the chain did', () => {
  const standing = [2, 3, 4, 5, 6];
  const gone = new Set([2, 3, 4, 5]);
  assert.deepEqual(scoreCall(standing, new Set([2, 3, 4, 5]), gone), { right: 5, total: 5 });
  assert.deepEqual(scoreCall(standing, new Set([2]), gone), { right: 2, total: 5 });
  assert.deepEqual(scoreCall(standing, new Set(), new Set()), { right: 5, total: 5 });
});

test('the chain surprised you: a ghost the player called, or a hidden hold', () => {
  const standing = [1, 2, 3, 4];
  const ghosts = new Set([2, 3]);
  const s = surprise(standing, new Set([2, 3]), new Set(), ghosts, new Set());
  assert.equal(s.kind, 'ghost');
  assert.match(s.text, /surprised you/);
  assert.equal(surprise(standing, new Set(), new Set(), ghosts, new Set()), null, 'no surprise if the player did not call the ghosts');
  const h = surprise([1, 4], new Set([4]), new Set(), new Set(), new Set([4]));
  assert.equal(h.kind, 'hidden');
  assert.equal(surprise(standing, new Set([2]), new Set([2]), ghosts, new Set()), null, 'a thing that did fall is no surprise');
});

test('ghosts are the things the realm does not reach by any rope but the chain still has', () => {
  const rig = { things: [{ id: 0, kind: 'hook', reached: true }, { id: 1, kind: 'barrel', reached: true }, { id: 2, kind: 'lantern', reached: false }, { id: 3, kind: 'lantern', reached: false }, { id: 4, kind: 'keg', reached: false }], hidden: [{ where: 'ledger', thing: 4 }] };
  assert.deepEqual([...ghostSet(rig, new Set([4]))].sort(), [2, 3]);
  assert.deepEqual([...hiddenSet(rig)], [4]);
});

test('plain notes and deposits', () => {
  assert.match(plainNote(new Set()), /Nothing was removed/);
  assert.match(plainNote(new Set([1])), /1 thing\./);
  assert.match(plainNote(new Set([1, 2])), /2 things\./);
  assert.deepEqual(deposit(-1720), { bytes: 1720, back: true, gnot: '0.17' });
  assert.deepEqual(deposit(84), { bytes: 84, back: false, gnot: '0.008' });
  assert.equal(deposit(null), null);
});

test('relay refusals are put in plain words', () => {
  assert.match(plainError({ ok: false, code: 'ip_rate_limit', retryAfterMs: 12000 }, 429), /12 seconds/);
  assert.match(plainError({ ok: false, code: 'budget_used', error: 'x' }, 429), /00:00 UTC/);
  assert.match(plainError({ ok: false, code: 'chain_refused', error: 'that rope is already cut' }, 422), /already cut/);
  assert.match(plainError({ ok: false, code: 'chain_refused', error: 'no rig for this key' }, 422), /taken down/);
  assert.match(plainError({ ok: false, code: 'chain_unreachable', error: 'x' }, 502), /did not answer/);
  assert.match(plainError({ ok: false, code: 'chain_refused', error: 'RPC error -32603 - Internal error: request timeout' }, 422), /slow to answer/);
  assert.match(plainError({ ok: false, code: 'chain_unreachable', error: 'The test network took too long to answer.' }, 502), /slow to answer/);
  assert.match(plainError(null, 500), /Something went wrong/);
  assert.doesNotMatch(plainError({ ok: false, code: 'budget_used', error: '9999 ugnot balance' }, 429), /ugnot|balance/, 'no money figures in visitor messages');
});

test('unquote reads Go printed strings', () => {
  assert.equal(unquote('("{\\"a\\":1}" string)'), '{"a":1}');
  assert.equal(unquote('("caf\\xe9" string)'), 'café');
  assert.throws(() => unquote('nonsense'));
});

function fakeFetch(map) {
  return async (url) => {
    const q = decodeURIComponent(url.split('data=0x')[1].match(/../g).map((h) => '%' + h).join(''));
    const path = url.match(/path=%22([^%]+)%22/)[1];
    const r = map[path + ' ' + q];
    if (r === undefined) return { ok: true, json: async () => ({ result: { response: { ResponseBase: { Error: { '@type': '/vm.ObjectNotFoundError' } } } } }) };
    return { ok: true, json: async () => ({ result: { response: { ResponseBase: { Data: Buffer.from(r).toString('base64') } } } }) };
  };
}

test('a found object is found and a missing one is not found; other failures throw', async () => {
  const f = fakeFetch({ 'vm/qobject_json abc:1': '{"value":{}}' });
  assert.equal(await objectFound('abc:1', { fetchFn: f }), true);
  assert.equal(await objectFound('abc:2', { fetchFn: f }), false);
  const broken = async () => ({ ok: false, status: 502 });
  await assert.rejects(() => objectFound('abc:1', { fetchFn: broken }), /502/);
  const offline = async () => { throw new Error('offline'); };
  await assert.rejects(() => objectFound('abc:1', { fetchFn: offline }), /did not answer/);
});

test('evalJSON asks a realm function and parses the JSON it returns', async () => {
  const f = fakeFetch({ 'vm/qeval gno.land/r/x/c/v0.Levels()': '("{\\"day\\":5}" string)' });
  assert.deepEqual(await evalJSON('Levels()', { realm: 'gno.land/r/x/c/v0', fetchFn: f }), { day: 5 });
});

test('walkRig finds every thing by following stored objects', async () => {
  const slice = (id) => ({ V: { Base: { ObjectID: id } } });
  const box = (sid) => ({ value: { Value: { V: { ObjectID: sid } } } });
  const objs = {
    'p:rigsbox': box('p:rigstree'),
    'p:rigstree': { value: { Fields: [slice('p:node')] } },
    'p:node': box('p:nodes'),
    'p:nodes': { value: { Fields: [{ V: { value: 'tok' } }, { V: {} }, 0, 0, 0, 0] } },
    'p:nodeval': box('p:rig'),
    'p:rig': { value: { Fields: [0, 0, 0, 0, slice('p:t2'), slice('p:t9')] } },
    'p:t2': { value: { List: [slice('p:t3'), slice('p:t4')] } },
    'p:t3': { value: { List: [slice('p:t5')] } },
  };
  objs['p:nodes'].value.Fields[1] = { V: { Base: { ObjectID: 'p:nodeval' } } };
  const f = async (url) => {
    const path = url.match(/path=%22([^%]+)%22/)[1];
    const q = Buffer.from(url.split('data=0x')[1], 'hex').toString();
    let data;
    if (path === 'vm/qpkg_json') data = JSON.stringify({ names: ['x', 'rigs'], values: [{}, slice('p:rigsbox')] });
    else if (objs[q]) data = JSON.stringify(objs[q]);
    else return { ok: true, json: async () => ({ result: { response: { ResponseBase: { Error: { '@type': '/vm.ObjectNotFoundError' } } } } }) };
    return { ok: true, json: async () => ({ result: { response: { ResponseBase: { Data: Buffer.from(data).toString('base64') } } } }) };
  };
  const shape = { things: [{ id: 0, kind: 'hook' }, { id: 1, kind: 'hook' }, { id: 2, kind: 'barrel' }, { id: 3, kind: 'lantern' }, { id: 4, kind: 'keg' }, { id: 5, kind: 'sign' }, { id: 6, kind: 'sign' }], ropes: [
    { rope: 0, from: 0, to: 2, slot: 0 }, { rope: 1, from: 2, to: 3, slot: 0 }, { rope: 2, from: 2, to: 4, slot: 1 }, { rope: 3, from: 3, to: 5, slot: 0 }, { rope: 4, from: 1, to: 6, slot: 0 }] };
  const ids = await walkRig('tok', shape, { realm: 'gno.land/r/x/c/v0', fetchFn: f });
  assert.deepEqual(ids, { 2: 'p:t2', 6: 'p:t9', 3: 'p:t3', 4: 'p:t4', 5: 'p:t5' });
});

test('the visitor key is random, lasts, and is 8 to 32 characters of a-z and 0-9', () => {
  const s = memory();
  const t = getToken(s);
  assert.match(t, /^[a-z0-9]{16}$/);
  assert.equal(getToken(s), t);
  assert.notEqual(randomToken(), randomToken());
  s.setItem('cutloose.token', 'BAD!');
  assert.notEqual(getToken(s), 'BAD!');
});

test('the record adds up right calls and survives a missing store', () => {
  const s = memory();
  assert.deepEqual(getRecord(s), { right: 0, total: 0, plays: 0 });
  addToRecord(4, 5, s);
  assert.deepEqual(addToRecord(2, 3, s), { right: 6, total: 8, plays: 2 });
  assert.deepEqual(getRecord(null), { right: 0, total: 0, plays: 0 });
});

test('links carry the chain id and the realm path', () => {
  assert.equal(recordLink('nlKrqvbg1k4FgXm+Xgj5TlWRVqCZjzxTE8I2JpOnCW4='), 'https://rpc.onyx.testnets.gno.land/tx?hash=0x9e52abaaf6e0d64e058179be5e08f94e559156a0998f3c5313c2362693a7096e');
  assert.match(txLink('a+b/c='), /gnoscan\.io\/transactions\/details\?txhash=a%2Bb%2Fc%3D&chainId=onyx-1$/);
  assert.match(sourceLink('realm'), /\/r\/g1[a-z0-9]+\/cutloose\/v0$/);
  assert.match(sourceLink('package'), /\/p\/g1[a-z0-9]+\/rigging\/v0$/);
});

test('every kind of thing has a drawing and every drawing is misregistered', () => {
  for (const kind of ['lantern', 'barrel', 'keg', 'sign', 'chandelier', 'bell']) {
    const svg = skin.thing(kind, { x: 100, y: 100 });
    assert.match(svg, /class="mis"/);
    assert.match(svg, /#2A0E0A/);
  }
  assert.equal(skin.esc('<a "b">'), '&lt;a &quot;b&quot;&gt;');
});

test('the code card on the landing page shows lines that are in the realm source', () => {
  const src = readFileSync(new URL('../../r/cutloose/cutloose.gno', import.meta.url), 'utf8').split('\n');
  const card = JSON.parse(readFileSync(new URL('../data/cut.json', import.meta.url), 'utf8'));
  assert.equal(card.lines.length, 4);
  for (const l of card.lines) assert.equal(src[l.n - 1], l.text, `line ${l.n} is as in the source`);
  assert.ok(card.lines.some((l) => l.text.includes('*slot = nil')));
});

test('the predictor: plain fall, shared hold, ghost pair and hidden hold', async () => {
  const { predictFall, treeGuess } = await import('./predict.mjs');
  const rig = (things, ropes, hidden = []) => ({ things: things.map(([id, kind]) => ({ id, kind })), ropes: ropes.map(([rope, from, to]) => ({ rope, from, to, cut: false })), hidden });
  const chain = rig([[0, 'hook'], [1, 'lantern'], [2, 'barrel']], [[0, 0, 1], [1, 1, 2]]);
  assert.deepEqual([...predictFall(chain, 0)].sort(), [1, 2]);
  const shared = rig([[0, 'hook'], [1, 'hook'], [2, 'lantern']], [[0, 0, 2], [1, 1, 2]]);
  assert.deepEqual([...predictFall(shared, 0)], []);
  const ghost = rig([[0, 'hook'], [1, 'barrel'], [2, 'lantern'], [3, 'lantern'], [4, 'keg']], [[0, 0, 1], [1, 1, 2], [2, 2, 3], [3, 3, 2], [4, 1, 4]]);
  assert.deepEqual([...predictFall(ghost, 0)].sort(), [1, 4], 'the twins keep each other');
  assert.deepEqual([...treeGuess(ghost, 0)].sort(), [1, 2, 3, 4], 'a tree-minded player calls them');
  const hidden = rig([[0, 'hook'], [1, 'keg']], [[0, 0, 1]], [{ thing: 1 }]);
  assert.deepEqual([...predictFall(hidden, 0)], []);
});
