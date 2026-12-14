import test from 'node:test';
import assert from 'node:assert/strict';
import { layout } from '../js/layout.js';
import { scoreCall, surprise, plainNote, ghostSet, hiddenSet, deposit, plainError } from '../js/score.js';
import { unquote, abci, objectFound, evalJSON, walkRig } from '../js/chain.js';
import { randomToken, getToken, getRecord, addToRecord } from '../js/store.js';
import { txLink, sourceLink } from '../js/config.js';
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
  assert.ok(L.height > L.nodes[5].y + 60);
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

test('no two things in a row sit closer than their tags', () => {
  for (const shape of [plain, ghost]) for (const narrow of [false, true]) {
    const L = layout(shape, narrow);
    const rows = {};
    for (const [id, n] of Object.entries(L.nodes)) if (n.depth) (rows[n.depth] ||= []).push(n.x);
    for (const xs of Object.values(rows)) { xs.sort((a, b) => a - b); for (let i = 1; i < xs.length; i++) assert.ok(xs[i] - xs[i - 1] >= 90, `row gap ${xs[i] - xs[i - 1]}`); }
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
