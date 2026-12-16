import test from 'node:test';
import { readFileSync as readSource } from 'node:fs';
import assert from 'node:assert/strict';
import { layout, boxes, overlap, floorSlots, places, placeId, tagBox, CONTAINER_HW, CONTAINER_UP, CONTAINER_DOWN, HOOK_Y, TAG_DROP } from '../js/layout.js';
import { LEVELS, levelName, levelBlurb, heading, adopt, spoken } from '../js/names.js';
import { markOf, callMarks, scoreLine, ruleLines, firedRules, scoreCall, atStake, SCORING, surprise, plainNote, holds, deposit, plainError, firedRule, shareText } from '../js/score.js';
import { unquote, abci, objectFound, evalJSON, walkRig } from '../js/chain.js';
import { randomSecret, getSecret, getRecord, addToRecord, getBest, offerBest } from '../js/store.js';
import { NET, NETWORKS, DEPLOY, netOf, txLink, recordLink, sourceLink, pathLink } from '../js/config.js';
import { ruleCard, deployCard, runSection, runTitle } from '../js/receipts.js';
import * as skin from '../js/skin.js';
import { twinFacts, untieGuide, ropeHolds, untieHints } from '../js/coach.js';
import { levelFromHash, startMode } from '../js/route.js';
import { cardModel, wrapLines } from '../js/card.js';
import { saveRun, loadRun, saveCalls, loadCalls } from '../js/store.js';
import { playedTonight, getStreak } from '../js/store.js';
import { strandedText } from '../js/receipts.js';
import { shortName } from '../js/names.js';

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
  assert.ok(L.floorTop > L.nodes[5].y + 60, 'the scene is fitted to the rigging, tags included');
  assert.ok(L.floorTop < L.nodes[5].y + 120, 'and no more than a little room below it');
  assert.ok(L.height > L.floorTop + 30, 'a floor is kept under the rigging for what falls');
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
  // tags that name the thing: "chandelier #12345" is the longest
  { name: 'desktop, named tags', narrow: false, fs: 14.5, ll: 17 },
  { name: '390 px, named tags', narrow: true, fs: 15, ll: 17 },
  { name: '320 px, named tags', narrow: true, fs: 19, ll: 17 },
  { name: 'desktop, longest names', narrow: false, fs: 14.5, ll: 20 },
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

test('the scene is fitted to the rigging: the floor starts just under the lowest box', () => {
  for (const shape of SHAPES) {
    const L = layout(shape, true, 15, 5);
    const bottom = Math.max(...boxes(shape, L, 15, 5).map((b) => b.y + b.h));
    assert.ok(L.floorTop - bottom >= 8 && L.floorTop - bottom <= 30, `${shape.name}: ${L.floorTop - bottom} units between the lowest box and the floor`);
  }
});

test('every place that holds things is drawn, with a thread to every thing it holds, from the realm data', () => {
  for (const shape of SHAPES) {
    const L = layout(shape, false);
    assert.deepEqual(L.places, places(shape));
    assert.equal(L.threads.length, shape.hidden.length, `${shape.name}: one thread per hold`);
    for (const h of shape.hidden) {
      const th = L.threads.find((x) => x.thing === h.thing && x.where === h.where);
      assert.ok(th, `${shape.name}: a thread from the ${h.where} to thing ${h.thing}`);
      const p = L.nodes[placeId(h.where)], n = L.nodes[h.thing];
      assert.equal(th.x1, p.x);
      assert.equal(th.x2, n.x);
      assert.ok(th.y1 < th.y2, 'the thread runs down from the place to the thing');
    }
  }
  const levels = Object.fromEntries(SHAPES.filter((s) => s.name.startsWith('level')).map((s) => [s.name, layout(s).places]));
  assert.deepEqual(levels['level 1'], []);
  assert.deepEqual(levels['level 4'], ['ledger']);
  assert.deepEqual(levels['level 5'], ['pocket']);
  assert.deepEqual(levels['level 6'], ['ring']);
});

test('the floor row for fallen things holds every thing, inside the scene, without overlap', () => {
  for (const c of CASES) {
    for (const shape of SHAPES) {
      const L = layout(shape, c.narrow, c.fs, c.ll);
      const ids = shape.things.filter((t) => t.kind !== 'hook').map((t) => t.id);
      const slots = floorSlots(L, ids, c.fs, c.ll);
      const bx = ids.map((id) => ({ id, ...tagBox(slots[id], c.ll, c.fs) }));
      for (const b of bx) {
        assert.ok(b.x >= 0 && b.x + b.w <= L.width, `${shape.name} at ${c.name}: floor tag ${b.id} is inside`);
        assert.ok(b.y >= L.floorTop && b.y + b.h <= L.height, `${shape.name} at ${c.name}: floor tag ${b.id} is on the floor`);
      }
      for (let i = 0; i < bx.length; i++) for (let j = i + 1; j < bx.length; j++) assert.ok(!overlap(bx[i], bx[j]), `${shape.name} at ${c.name}: floor tags ${bx[i].id} and ${bx[j].id}`);
    }
  }
});

test('levels are named for what hangs in them, not for the rule', () => {
  const rules = /plain|shared|ghost|hidden|hold|twin lanterns hold|never fall/i;
  for (const n of Object.keys(LEVELS)) {
    assert.ok(!/ghost|hidden|shared|plain fall|hold/i.test(levelName(Number(n))), `level ${n} name: ${levelName(Number(n))}`);
    assert.ok(!rules.test(levelBlurb(Number(n))), `level ${n} blurb gives nothing away`);
  }
  assert.equal(heading(3), 'Level 3: The oak barrel');
  assert.equal(heading(7), 'Tonight\u2019s rigging');
  assert.equal(levelName(4), 'The ledger');
  assert.equal(levelName(5), 'The pocket');
  assert.equal(levelName(6), 'The key ring');
});

test('the names and blurbs on the page are the ones the rigging package gives', () => {
  for (let n = 1; n <= 6; n++) {
    const row = SHAPES.find((x) => x.name === `level ${n}`);
    assert.equal(LEVELS[n].name, row.levelName, `level ${n} name`);
    assert.equal(LEVELS[n].blurb, row.blurb, `level ${n} blurb`);
  }
  for (const row of SHAPES.filter((x) => x.name.startsWith('nightly'))) {
    assert.equal(row.levelName, LEVELS[7].name);
    assert.ok(row.blurb.startsWith(LEVELS[7].blurb.replace(' Call what falls.', '')), row.blurb);
  }
});

test('the page takes the names the realm lists', () => {
  const keep = JSON.stringify(LEVELS);
  adopt([{ level: 2, name: 'A new name', blurb: 'A new line.' }, { level: 3 }]);
  assert.equal(levelName(2), 'A new name');
  assert.equal(levelBlurb(2), 'A new line.');
  assert.equal(levelName(3), 'The oak barrel');
  adopt(undefined);
  Object.assign(LEVELS, JSON.parse(keep));
});

test('the proof page has a fresh run of every rule on the current realm, named as the game names the levels', () => {
  const d = JSON.parse(readFileSync(new URL('../data/receipts.json', import.meta.url), 'utf8'));
  const cur = d.runs.filter((r) => r.current);
  assert.equal(cur.length, 1, 'exactly one run is the current one');
  assert.equal(cur[0].version, DEPLOY.version);
  assert.equal(cur[0].network, DEPLOY.network);
  assert.deepEqual(cur[0].rules.map((r) => r.id), ['plain', 'shared', 'ghost', 'untie', 'hidden', 'pocket', 'ring', 'tonight']);
  for (const r of cur[0].rules) {
    assert.equal(r.name, levelName(r.level), `receipt ${r.id}`);
    assert.ok(r.title && r.lesson && r.steps.length >= 2 && r.answers.length >= 1);
  }
  for (const run of d.runs) {
    assert.ok(NETWORKS[run.network], `run ${run.id} names a known network`);
    assert.ok(run.deploys.every((x) => x.path.endsWith('/' + run.version)), `run ${run.id}: the deploy paths end in its version`);
  }
  assert.ok(d.runs.some((r) => r.version === 'v1') && d.runs.some((r) => r.version === 'v0'), 'the earlier deploys stay on the page');
});

test('every receipt builds its links from its own network, whatever network the game plays on', () => {
  const run = (network) => ({ id: network, network, version: 'v9', deploys: [], rules: [] });
  const hash = 'nlKrqvbg1k4FgXm+Xgj5TlWRVqCZjzxTE8I2JpOnCW4=';
  const rule = { id: 'ghost', level: 3, title: 'Ghost pair', lesson: 'x', note: 'y', steps: [{ call: 'Cut', arg: 1, height: 5, tx: hash, storage: -83 }], things: { 'Oak barrel': 'abc:70' }, answers: [] };
  const onyx = ruleCard(rule, run('onyx'));
  assert.match(onyx, /gnoscan\.io\/transactions\/details\?txhash=[^"]+&amp;?chainId=onyx-1|chainId=onyx-1/);
  assert.ok(onyx.includes('https://rpc.onyx.testnets.gno.land/tx?hash=0x'), 'the raw record is the Onyx node');
  const main = ruleCard(rule, run('mainnet'));
  assert.ok(main.includes('https://rpc.gno.land/tx?hash=0x'), 'the raw record is the mainnet node');
  assert.ok(!main.includes('onyx'), 'a mainnet receipt has no Onyx link in it');
  assert.ok(!main.includes('chainId=onyx-1'));
  // and the same hash links differently per network, whichever one is the game's
  assert.match(txLink(hash, NETWORKS.onyx), /chainId=onyx-1$/);
  assert.equal(txLink(hash, NETWORKS.mainnet), 'https://gnoscan.io/transactions/details?txhash=nlKrqvbg1k4FgXm%2BXgj5TlWRVqCZjzxTE8I2JpOnCW4%3D');
  assert.equal(pathLink('gno.land/r/g1abc/cutloose/v1', NETWORKS.onyx), 'https://onyx.testnets.gno.land/r/g1abc/cutloose/v1');
  assert.equal(pathLink('gno.land/r/g1abc/cutloose/v1', NETWORKS.mainnet), 'https://gno.land/r/g1abc/cutloose/v1');
  assert.equal(runTitle(run('mainnet')), 'gno.land mainnet, v9');
  assert.throws(() => netOf('nowhere'));
  const sec = runSection({ ...run('onyx'), current: true, deploys: [{ name: 'Realm', path: 'gno.land/r/g1abc/cutloose/v9', height: 1, tx: hash }], rules: [rule] }, true);
  assert.match(sec.title, /Onyx testnet, v9: the one the game plays on/);
  assert.ok(sec.body.includes('onyx.testnets.gno.land/r/g1abc/cutloose/v9'));
});

test('no page, error text or test hard-codes a network name: the label comes from the config', () => {
  const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
  const files = ['../index.html', '../app/index.html', '../proof/index.html', '../js/game.js', '../js/score.js', '../js/landing.js', '../js/proof.js', '../js/receipts.js', '../js/layout.js', '../../relay/src/chain.js', '../../relay/src/server.js'];
  for (const f of files) {
    const text = read(f);
    assert.ok(!/onyx|test ?network|testnet|onyx-1/i.test(text), `${f} names a network`);
  }
  assert.ok(NET.label && NET.chainId, 'the network label is in the config');
});

test('the best rigging is kept on this device', () => {
  const s = memory();
  assert.equal(getBest(s), null);
  offerBest(3, 4, 6, s);
  assert.deepEqual(getBest(s), { level: 3, right: 4, total: 6 });
  offerBest(5, 3, 3, s);
  assert.equal(getBest(s).right, 4, 'fewer right does not replace it');
  offerBest(6, 4, 5, s);
  assert.deepEqual(getBest(s), { level: 6, right: 4, total: 5 }, 'same right out of fewer is better');
  assert.equal(getBest(null), null);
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

test('scoring: a point for each called thing that fell; only what was at stake counts', () => {
  const standing = [2, 3, 4, 5, 6];
  const gone = new Set([2, 3, 4, 5]);
  assert.deepEqual(scoreCall(standing, new Set([2, 3, 4, 5]), gone), { right: 4, total: 4 });
  assert.deepEqual(scoreCall(standing, new Set([2]), gone), { right: 1, total: 4 }, 'things that fell without a call are in the total');
  assert.deepEqual(scoreCall(standing, new Set(), gone), { right: 0, total: 4 }, 'calling nothing cannot score');
  assert.deepEqual(scoreCall(standing, new Set([2, 6]), new Set([2])), { right: 1, total: 2 }, 'a called thing that stayed is in the total with no point');
  assert.deepEqual(scoreCall(standing, new Set(), new Set()), { right: 0, total: 0 }, 'nothing at stake');
  assert.deepEqual(atStake(standing, new Set([6]), new Set([2])), [2, 6]);
  assert.match(SCORING, /one point for each thing you called that fell/);
});

const rigOf = (things, ropes, hidden = [], cut = []) => ({
  things: things.map(([id, kind]) => ({ id, kind })),
  ropes: ropes.map(([rope, from, to]) => ({ rope, from, to, cut: cut.includes(rope) })),
  hidden,
});

test('the chain kept a thing with no rope above it: a ghost pair or a hold on the wall, called or not', () => {
  // a barrel with a pair of lanterns and a keg; rope 0 (hook to barrel) is cut and the barrel and keg fell
  const ghost = rigOf([[0, 'hook'], [1, 'barrel'], [2, 'lantern'], [3, 'lantern'], [4, 'keg']], [[0, 0, 1], [1, 1, 2], [2, 2, 3], [3, 3, 2], [4, 1, 4]], [], [0]);
  ghost.things[2].name = 'Tin lantern';
  ghost.things[3].name = 'Copper lantern';
  const gone = new Set([1, 4]);
  const said = surprise([1, 2, 3, 4], new Set([2, 3]), gone, ghost);
  assert.equal(said.kind, 'ghost');
  assert.match(said.text, /^The chain surprised you\. The tin lantern and the copper lantern hold each other/);
  const quiet = surprise([1, 2, 3, 4], new Set(), gone, ghost);
  assert.equal(quiet.kind, 'ghost', 'the surprise shows even when the player did not call the pair');
  assert.ok(!/surprised you/.test(quiet.text) && /Gravity says they fall\. The chain kept them\./.test(quiet.text));
  assert.equal(surprise([1, 2, 3, 4], new Set([1]), gone, ghost, new Set([1, 4])), null, 'only what this cut left behind is told when the held set is given');
  assert.equal(surprise([1, 2, 3, 4], new Set([1]), gone, ghost).kind, 'ghost');
  assert.equal(surprise([1], new Set([1]), gone, ghost), null, 'a thing that did fall is no surprise');
  // a keg listed on the ledger stays with no rope above it
  const ledger = rigOf([[0, 'hook'], [1, 'barrel'], [2, 'keg']], [[0, 0, 1], [1, 1, 2]], [{ where: 'ledger', key: '', thing: 2 }], [1]);
  assert.equal(surprise([2], new Set([2]), new Set(), ledger).kind, 'hidden');
  assert.equal(surprise([2], new Set(), new Set(), ledger).kind, 'hidden');
});

test('no surprise when a rope from a hook still holds the thing, even if a place also lists it (the Tonight case)', () => {
  // two signs hang from hooks; a ledger lists them too; a different rope is cut
  const tonight = rigOf([[0, 'hook'], [1, 'hook'], [2, 'sign'], [3, 'sign'], [4, 'keg']], [[0, 0, 2], [1, 1, 3], [2, 2, 4]], [{ where: 'pocket', key: 'p1', thing: 2 }, { where: 'pocket', key: 'p2', thing: 3 }], [2]);
  const gone = new Set([4]);
  assert.equal(surprise([2, 3, 4], new Set([2, 3]), gone, tonight), null);
  const h = holds(tonight, gone);
  assert.ok(h.byRope.has(2) && h.byRope.has(3));
});

test('on every level and several nightly riggings the surprise text is true to what holds the thing', async () => {
  const { predictFall, treeGuess } = await import('./predict.mjs');
  let said = { ghost: 0, hidden: 0, none: 0 };
  for (const s of SHAPES) {
    const base = { things: s.things, ropes: s.ropes.map((r) => ({ ...r, cut: false })), hidden: s.hidden };
    for (const r of s.ropes) {
      const gone = predictFall(base, r.rope);
      const rig = { ...base, ropes: base.ropes.map((x) => ({ ...x, cut: x.rope === r.rope })) };
      const standing = s.things.filter((t) => t.kind !== 'hook').map((t) => t.id);
      const called = treeGuess(base, r.rope);
      const h = holds(rig, gone);
      const sur = surprise(standing, called, gone, rig);
      const stayed = standing.filter((id) => !gone.has(id) && !h.byRope.has(id));
      const expected = stayed.some((id) => h.ghosts.has(id)) ? 'ghost' : stayed.some((id) => h.byPlace.has(id)) ? 'hidden' : null;
      assert.equal(sur ? sur.kind : null, expected, `${s.name}, rope ${r.rope}`);
      said[sur ? sur.kind : 'none']++;
    }
  }
  assert.ok(said.ghost > 0 && said.hidden > 0, 'the cases cover both kinds of surprise: ' + JSON.stringify(said));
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
  assert.match(plainError({ ok: false, code: 'chain_unreachable', error: 'The network took too long to answer.' }, 502), /slow to answer/);
  assert.match(plainError({ ok: false, code: 'no_rig', error: 'x' }, 422), /taken down/);
  assert.doesNotMatch(plainError({ ok: false, code: 'chain_unreachable', error: 'x' }, 502), /test/i);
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

test('the visitor secret is random, lasts, and is 16 to 64 characters the relay accepts', () => {
  const s = memory();
  const t = getSecret(s);
  assert.match(t, /^[a-z0-9]{32}$/);
  assert.equal(getSecret(s), t);
  assert.notEqual(randomSecret(), randomSecret());
  s.setItem('cutloose.secret', 'BAD!');
  assert.notEqual(getSecret(s), 'BAD!');
  s.setItem('cutloose.secret', 'short');
  assert.match(getSecret(s), /^[a-z0-9]{32}$/);
});

test('the record adds up right calls and survives a missing store', () => {
  const s = memory();
  assert.deepEqual(getRecord(s), { right: 0, total: 0, plays: 0 });
  addToRecord(4, 5, s);
  assert.deepEqual(addToRecord(2, 3, s), { right: 6, total: 8, plays: 2 });
  assert.deepEqual(getRecord(null), { right: 0, total: 0, plays: 0 });
});

test('links carry the chain id and the realm path', () => {
  assert.equal(recordLink('nlKrqvbg1k4FgXm+Xgj5TlWRVqCZjzxTE8I2JpOnCW4=', NETWORKS.onyx), 'https://rpc.onyx.testnets.gno.land/tx?hash=0x9e52abaaf6e0d64e058179be5e08f94e559156a0998f3c5313c2362693a7096e');
  assert.match(txLink('a+b/c=', NETWORKS.onyx), /gnoscan\.io\/transactions\/details\?txhash=a%2Bb%2Fc%3D&chainId=onyx-1$/);
  assert.equal(recordLink('nlKrqvbg1k4FgXm+Xgj5TlWRVqCZjzxTE8I2JpOnCW4=').startsWith(NET.rpc + '/tx?hash=0x'), true, 'by default, the game network');
  assert.match(sourceLink('realm'), new RegExp('/r/g1[a-z0-9]+/cutloose/' + DEPLOY.version + '$'));
  assert.match(sourceLink('package'), new RegExp('/p/g1[a-z0-9]+/rigging/' + DEPLOY.version + '$'));
});

test('tonight names the rule that fired, with the things it fired on', () => {
  const things = [{ id: 0, kind: 'hook', name: 'Hook' }, { id: 1, kind: 'barrel', name: 'Oak barrel' }, { id: 2, kind: 'lantern', name: 'Tin lantern' }, { id: 3, kind: 'lantern', name: 'Copper lantern' }, { id: 4, kind: 'keg', name: 'Ale keg' }];
  const rope = (n, from, to, cut = false) => ({ rope: n, from, to, cut });
  // ghost: rope 1 above the twins is cut, both stay
  const g = { things, ropes: [rope(0, 0, 1), rope(1, 1, 2, true), rope(2, 2, 3), rope(3, 3, 2), rope(4, 1, 4)], hidden: [] };
  assert.deepEqual(firedRule([1, 2, 3, 4], new Set([]), g, 1).title, 'Ghost pair');
  assert.match(firedRule([1, 2, 3, 4], new Set([]), g, 1).text, /tin lantern and the copper lantern hold only each other/);
  // hidden: the keg is kept by the ledger with its rope cut
  const h = { things, ropes: [rope(0, 0, 1), rope(1, 1, 4, true)], hidden: [{ where: 'pocket', key: 'k', thing: 4 }] };
  const hf = firedRule([1, 4], new Set([]), h, 1);
  assert.equal(hf.title, 'Hidden hold');
  assert.match(hf.text, /gnome\u2019s pocket still lists the ale keg/);
  // shared: lantern cut from one rope, still held by the other
  const sh = { things, ropes: [rope(0, 0, 2), rope(1, 0, 3), rope(2, 2, 4, true), rope(3, 3, 4)], hidden: [] };
  assert.equal(firedRule([2, 3, 4], new Set([]), sh, 2).title, 'Shared hold');
  // plain fall
  const pf = { things, ropes: [rope(0, 0, 1, true), rope(1, 1, 4)], hidden: [] };
  const plainFall = firedRule([1, 4], new Set([1, 4]), pf, 0);
  assert.equal(plainFall.title, 'Plain fall');
  assert.match(plainFall.text, /Once rope 0 let go, nothing held these any more, and they fell: oak barrel, ale keg/);
});

test('the share line is short: the night, the score, a square for each call, the rule, then the links', () => {
  const line = shareText({ day: 20803, right: 5, total: 6, calls: [true, true, false, true, true, true], rule: 'Hidden hold', link: 'https://gnoscan.io/x', play: 'https://site.example/' });
  assert.equal(line, 'Cut Loose #20803 5/6 \u{1F7E9}\u{1F7E9}\u{1F7E5}\u{1F7E9}\u{1F7E9}\u{1F7E9} Hidden hold\nhttps://gnoscan.io/x\nhttps://site.example/');
  const plain = shareText({ level: 1, right: 1, total: 2, calls: [true, false] });
  assert.equal(plain, 'Cut Loose level 1 1/2 \u{1F7E9}\u{1F7E5}');
  assert.ok(!plain.includes('undefined'));
});

test('a thing is spoken by its own name inside a sentence', () => {
  assert.equal(spoken('Tin lantern'), 'tin lantern');
  assert.equal(spoken('Chandelier'), 'chandelier');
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

// ---- the untie guide says only what the rig makes true

const named = (rig, names) => ({ ...rig, things: rig.things.map((t) => ({ ...t, name: names[t.id] || t.name || t.kind })) });
const twinsShape = (shape) => shape.name === 'level 3' ? shape : null;

test('the untie guide: every sentence matches the ropes of the rig it is written from', () => {
  const lvl3 = SHAPES.find((x) => x.name === 'level 3');
  const lvl6 = SHAPES.find((x) => x.name === 'level 6');
  // the same twins hung under another holder, with the loop rope numbered the other way round
  const moved = {
    things: [{ id: 0, kind: 'hook', name: 'Hook' }, { id: 1, kind: 'bell', name: 'Gilded bell' }, { id: 2, kind: 'lantern', name: 'Tin lantern' }, { id: 3, kind: 'lantern', name: 'Copper lantern' }],
    ropes: [{ rope: 0, from: 0, to: 1, slot: 0 }, { rope: 1, from: 1, to: 3, slot: 0 }, { rope: 2, from: 3, to: 2, slot: 0 }, { rope: 3, from: 2, to: 3, slot: 0 }],
  };
  for (const rig of [lvl3, lvl6, moved]) {
    const g = untieGuide(rig);
    assert.ok(g, 'a guide is made for a rig with twins');
    for (const key of ['step1', 'afterStep1', 'step2', 'swept']) {
      const step = g[key];
      for (const [from, to] of step.holds) assert.ok(ropeHolds(rig, step.cut, from, to), `${key}: ${from} holds ${to} while ropes ${step.cut} are cut: ${step.text}`);
      for (const [from, to] of step.notHolds) assert.ok(!ropeHolds(rig, step.cut, from, to), `${key}: ${from} must not hold ${to}: ${step.text}`);
    }
    // the text names the ropes and things that are really there
    const f = g.facts;
    assert.ok(g.step1.text.includes(`rope ${f.loop}`) && g.step2.text.includes(`rope ${f.above}`));
    const nameOf = (id) => rig.things.find((t) => t.id === id).name.toLowerCase();
    assert.ok(g.afterStep1.text.toLowerCase().includes(nameOf(f.a)) && g.afterStep1.text.toLowerCase().includes(nameOf(f.b)), 'the pair is named');
    assert.ok(g.afterStep1.text.toLowerCase().includes(nameOf(f.holder).replace(/^./, (c) => c)), 'the holder above the twins is named');
    // the first step cuts a rope that really closes the loop, the second the rope that really holds the pair
    const loop = rig.ropes.find((r) => r.rope === f.loop), above = rig.ropes.find((r) => r.rope === f.above);
    assert.ok(rig.ropes.some((r) => r.from === loop.to && r.to === loop.from), 'the loop rope has a partner');
    assert.ok(![loop.from, loop.to].includes(above.from) && [loop.from, loop.to].includes(above.to), 'the other rope comes from outside the pair');
  }
  const g3 = untieGuide(lvl3);
  // on level 3 itself: A holds B, B holds A, the barrel holds A
  assert.match(g3.afterStep1.text, /copper lantern no longer holds the tin lantern/);
  assert.match(g3.afterStep1.text, /The tin lantern still holds the copper lantern/);
  for (const rig of [lvl3, lvl6]) {
    const g = untieGuide(rig);
    for (const key of ['step1', 'afterStep1', 'step2', 'swept']) {
      for (const sentence of g[key].text.split(/(?<=[.?]) /)) assert.match(sentence, /^[A-Z0-9]/, `${key}: "${sentence}" starts with a capital`);
    }
  }
  assert.match(g3.afterStep1.text, /oak barrel still holds the tin lantern/);
  assert.equal(untieGuide(SHAPES.find((x) => x.name === 'level 1')), null);
  assert.equal(twinFacts(SHAPES.find((x) => x.name === 'level 2')), null);
});

test('a place shows no thread until the realm says what it lists', () => {
  const rig = { ...SHAPES.find((x) => x.name === 'level 4'), hidden: [{ where: 'ledger' }] };
  const L = layout(rig);
  assert.deepEqual(L.places, ['ledger']);
  assert.equal(L.threads.length, 0);
  const L2 = layout({ ...rig, hidden: [{ where: 'ledger', key: '', thing: 3 }] });
  assert.equal(L2.threads.length, 1);
});

test('the nightly streak counts nights in a row in the browser', () => {
  const m = memory();
  assert.equal(getStreak(m).count, 0);
  assert.equal(playedTonight(100, m).count, 1);
  assert.equal(playedTonight(100, m).count, 1, 'the same night twice is one night');
  assert.equal(playedTonight(101, m).count, 2);
  assert.equal(playedTonight(102, m).best, 3);
  assert.equal(playedTonight(105, m).count, 1, 'a missed night starts again');
  assert.equal(getStreak(m).best, 3);
});

test('the result card says how many were called and how many were right, the rule, the block and the link', () => {
  const m = cardModel({ day: 20800, right: 1, total: 3, called: 2, missed: 1, rule: 'Ghost pair. They hold each other.', rope: 2, height: 1900123, hash: '6QsP41xS/bTW29lCMIg4', netLabel: 'Test net', streak: { count: 3 } });
  assert.equal(m.score, '2 called \u00B7 1 right');
  assert.equal(m.detail, '1 fell without your call');
  assert.equal(m.legend.length, 3, 'one legend row for each of the three marks');
  assert.deepEqual(m.legend.map((l) => l[0]), ['right', 'wrong', 'missed']);
  assert.match(m.sub, /^Tonight, 2026-/);
  assert.match(m.where, /Rope 2 was cut at block 1,900,123 on Test net/);
  assert.equal(m.streak, '3 nights in a row');
  assert.equal(m.tx, 'tx 6QsP41xS\u2026');
  assert.equal(cardModel({ day: 20800, right: 0, total: 0, called: 0, missed: 0, rope: 1, netLabel: 'n' }).score, 'Nothing fell, nothing called');
});

test('three distinct marks after an answer: called and fell, called and stayed, fell without a call', () => {
  const called = new Set([1, 2]);
  const gone = new Set([2, 3]);
  assert.equal(markOf(1, called, gone), 'wrong');
  assert.equal(markOf(2, called, gone), 'right');
  assert.equal(markOf(3, called, gone), 'missed');
  assert.equal(markOf(4, called, gone), null, 'a thing left alone that stayed has no mark');
  assert.deepEqual([...callMarks([1, 2, 3, 4], called, gone)], [[1, 'wrong'], [2, 'right'], [3, 'missed']]);
  const marks = new Set(['right', 'wrong', 'missed'].map((k) => skin.mark({ x: 100, y: 100 }, k, 8, 14.5)));
  assert.equal(marks.size, 3, 'each mark is drawn differently');
  assert.match(skin.mark({ x: 1, y: 1 }, 'missed'), /did not call it/);
  assert.equal(scoreLine(2, 1, 1), '2 called \u00B7 1 right \u00B7 1 fell without your call');
  assert.equal(scoreLine(0, 0, 0), 'Nothing fell and you called nothing.');
  assert.match(shareText({ level: 3, right: 1, total: 3, calls: ['right', 'wrong', 'missed'], rule: 'Ghost pair', link: 'x' }), /1\/3 \u{1F7E9}\u{1F7E5}\u2B1C Ghost pair/u);
});

test('the surprise leads with "The chain surprised you." once, before the first group', () => {
  const rig = { things: [{ id: 0, kind: 'hook', name: 'Hook' }, { id: 1, kind: 'lantern', name: 'Tin lantern' }, { id: 2, kind: 'lantern', name: 'Copper lantern' }, { id: 3, kind: 'keg', name: 'Ale keg' }],
    ropes: [{ rope: 0, from: 0, to: 1, cut: true }, { rope: 1, from: 1, to: 2, cut: false }, { rope: 2, from: 2, to: 1, cut: false }, { rope: 3, from: 0, to: 3, cut: true }], hidden: [{ where: 'ring', thing: 3 }] };
  const sur = surprise([1, 2, 3], new Set([1, 3]), new Set(), rig);
  assert.ok(sur.text.startsWith('The chain surprised you. '), sur.text);
  assert.equal((sur.text.match(/surprised you/g) || []).length, 1);
  assert.deepEqual(sur.kinds, ['ghost', 'hidden']);
  assert.ok(!surprise([1, 2, 3], new Set(), new Set(), rig).text.includes('surprised'), 'not called: no lead');
});

test('the practice cuts of the guided untie are not scored and the running total does not say "calls"', () => {
  const src = readSource(new URL('../js/game.js', import.meta.url), 'utf8');
  assert.ok(src.includes('if (!coached) {'), 'only a real cut is added to the record');
  assert.ok(src.includes('This rigging: ${r.right} of ${r.total} right over'), 'the running total counts things, not calls');
  assert.ok(!/calls? right/.test(src), 'no line says "calls right": the total includes things that fell without a call');
  assert.ok(src.includes('does not count toward your rigging or your record'));
});

test('short names and the stranded line', () => {
  assert.equal(shortName('Copper lantern'), 'Copper');
  assert.equal(shortName('Gilded bell'), 'Gilded');
  assert.match(strandedText(3), /holds 3 ghost pairs on the chain for good/);
  assert.match(strandedText(1), /1 ghost pair /);
  assert.equal(strandedText(undefined), '');
});

test('card text wraps at spaces and inside a word too long for the line, so nothing runs off', () => {
  const measure = (t) => t.length * 10;
  const lines = wrapLines(measure, 'Painted chandelier hangs above the cracked bell', 120);
  assert.ok(lines.every((l) => measure(l) <= 120), lines.join('|'));
  assert.equal(lines.join(' '), 'Painted chandelier hangs above the cracked bell');
  const long = wrapLines(measure, 'https://gnoscan.io/transactions/details?txhash=abcdefghijklmnopqrstuvwxyz', 120);
  assert.ok(long.length > 1 && long.every((l) => measure(l) <= 120));
  assert.equal(long.join(''), 'https://gnoscan.io/transactions/details?txhash=abcdefghijklmnopqrstuvwxyz');
});

test('when a ghost pair and a hold on the wall both kept things, both rules are named', () => {
  const things = [{ id: 0, kind: 'hook', name: 'Hook' }, { id: 1, kind: 'barrel', name: 'Oak barrel' }, { id: 2, kind: 'lantern', name: 'Tin lantern' }, { id: 3, kind: 'lantern', name: 'Copper lantern' }, { id: 4, kind: 'keg', name: 'Ale keg' }];
  const rope = (n, from, to, cut = false) => ({ rope: n, from, to, cut });
  // the rope above the pair and the rope to the keg are cut; a key ring lists the keg
  const rig = { things, ropes: [rope(0, 0, 1), rope(1, 1, 2, true), rope(2, 2, 3), rope(3, 3, 2), rope(4, 1, 4, true)], hidden: [{ where: 'ring', key: 'k', thing: 4 }] };
  const fired = firedRules([1, 2, 3, 4], new Set(), rig, 4);
  assert.deepEqual(fired.map((f) => f.title), ['Ghost pair', 'Hidden hold']);
  const sur = surprise([1, 2, 3, 4], new Set(), new Set(), rig);
  assert.deepEqual(sur.kinds, ['ghost', 'hidden']);
  assert.match(sur.text, /hold each other.*key ring lists the ale keg/);
});

test('the rig being played is kept on this device, so a reload can pick it up', () => {
  const mem = new Map();
  const storage = { getItem: (k) => (mem.has(k) ? mem.get(k) : null), setItem: (k, v) => mem.set(k, String(v)) };
  assert.equal(loadRun(storage), null);
  saveRun({ token: 'abc12345', level: 4, seed: 0, ids: { 1: 'aa:46' } }, storage);
  assert.deepEqual(loadRun(storage), { token: 'abc12345', level: 4, seed: 0, ids: { 1: 'aa:46' } });
  mem.set('cutloose.run', 'not json');
  assert.equal(loadRun(storage), null);
});

test('the card carries the drawing of the rigging after the cut and says it when nothing was at stake', () => {
  const pic = { nodes: [{ x: 1, y: 2, hook: true, fell: false }], ropes: [] };
  const m = cardModel({ day: 20800, right: 0, total: 0, calls: [], rule: 'Nothing fell. Everything still has a hold.', rope: 0, height: 5, hash: 'abcdefghijkl', netLabel: 'n', streak: { count: 1 }, pic });
  assert.equal(m.pic, pic);
  assert.equal(m.score, 'Nothing fell, nothing called');
});

test('a dotted thread from a place never runs through a tag on the fixed levels, and almost never on a night', () => {
  let nightly = 0;
  for (const shape of SHAPES.filter((x) => x.hidden.length)) {
    for (const narrow of [false, true]) {
      const ll = narrow ? 11 : 19;
      const L = layout(shape, narrow, 14.5, ll, null);
      const boxes = shape.things.filter((t) => t.kind !== 'hook').map((t) => ({ id: t.id, ...tagBox(L.nodes[t.id], ll, 14.5) }));
      for (const th of L.threads) {
        let through = null;
        for (let k = 1; k < 40; k++) {
          const u = k / 40;
          const v = 1 - u;
          let x, y;
          if (th.c) {
            x = v * v * v * th.x1 + 3 * v * v * u * th.c[0] + 3 * v * u * u * th.c[2] + u * u * u * th.x2;
            y = v * v * v * th.y1 + 3 * v * v * u * th.c[1] + 3 * v * u * u * th.c[3] + u * u * u * th.y2;
          } else {
            const cx = th.cx === undefined ? (th.x1 + th.x2) / 2 : th.cx, cy = th.cy === undefined ? (th.y1 + th.y2) / 2 : th.cy;
            x = v * v * th.x1 + 2 * v * u * cx + u * u * th.x2;
            y = v * v * th.y1 + 2 * v * u * cy + u * u * th.y2;
          }
          for (const b of boxes) if (x > b.x && x < b.x + b.w && y > b.y && y < b.y + b.h) through = b.id;
        }
        if (through === null) continue;
        if (shape.name.startsWith('nightly')) nightly++;
        else assert.fail(`${shape.name} ${narrow ? 'phone' : 'desktop'}: the thread to ${th.thing} runs through the tag of ${through}`);
      }
    }
  }
  assert.ok(nightly <= 2, `${nightly} nightly threads still pass behind a tag`);
});

test('the share line says when nothing was at stake, and a node hiccup reads plainly', () => {
  assert.equal(shareText({ level: 2, right: 0, total: 0, calls: [], rule: 'Shared hold' }), 'Cut Loose level 2 nothing at stake Shared hold');
  assert.match(plainError({ ok: false, code: 'chain_refused', error: '/abci.StringError' }, 400), /hiccuped/);
});

// a rigging with a pair of twins and a keg: the barrel holds the pair by rope 1, the hook holds the keg by rope 4
const twinRig = (cut = []) => ({
  things: [
    { id: 0, kind: 'hook', name: 'Beam hook' }, { id: 1, kind: 'barrel', name: 'Oak barrel' },
    { id: 2, kind: 'lantern', name: 'Tin lantern' }, { id: 3, kind: 'lantern', name: 'Copper lantern' }, { id: 4, kind: 'keg', name: 'Ale keg' },
  ],
  ropes: [
    { rope: 0, from: 0, to: 1 }, { rope: 1, from: 1, to: 2 }, { rope: 2, from: 2, to: 3 }, { rope: 3, from: 3, to: 2 }, { rope: 4, from: 0, to: 4 },
  ].map((r) => ({ ...r, cut: cut.includes(r.rope) })),
  hidden: [],
});

test('a rule that fired on an earlier cut is not announced again on the next one', () => {
  // first cut: rope 1 lets go of the pair; they stay
  const first = twinRig([1]);
  const heldBefore1 = holds(twinRig(), new Set()).byRope;
  const f1 = firedRules([1, 2, 3, 4], new Set(), first, 1, heldBefore1);
  assert.deepEqual(f1.map((f) => f.title), ['Ghost pair']);
  // second cut: rope 4 drops the keg. The pair was already ropeless, so only a plain fall is said
  const second = twinRig([1, 4]);
  const heldBefore2 = holds(first, new Set()).byRope;
  const f2 = firedRules([1, 2, 3, 4], new Set([4]), second, 4, heldBefore2);
  assert.deepEqual(f2.map((f) => f.title), ['Plain fall']);
  // without the set of what a rope still held, the old behaviour repeats the pair
  assert.deepEqual(firedRules([1, 2, 3, 4], new Set([4]), second, 4).map((f) => f.title), ['Ghost pair']);
});

test('the lines under a result name what fired on this cut and the lesson of the level apart', () => {
  const fired = [{ title: 'Plain fall', text: 'Once rope 2 let go, nothing held these any more, and they fell: the keg.' }];
  const a = ruleLines({ level: 2, fired, title: 'Shared hold', lesson: 'A thing with two ropes stays.' });
  assert.equal(a.fired, 'What fired on this cut: Plain fall. Once rope 2 let go, nothing held these any more, and they fell: the keg.');
  assert.equal(a.lesson, 'This level teaches: Shared hold. A thing with two ropes stays.');
  // the share line names the same rule as the box
  assert.match(shareText({ level: 2, right: 1, total: 1, calls: [true], rule: fired.map((f) => f.title).join(' + '), link: 'x' }), /Plain fall/);
  assert.ok(a.fired.includes('Plain fall'));
  // tonight has no lesson of its own and names every rule that fired
  const t = ruleLines({ level: 7, fired: [...fired, { title: 'Ghost pair', text: 'x' }], title: 'T', lesson: 'L' });
  assert.match(t.fired, /^The rules that fired: /);
  assert.equal(t.lesson, '');
  // after the twins of an untied pair are swept, the never-fall lesson is not printed
  const swept = ruleLines({ level: 3, fired, title: 'Ghost pair', lesson: 'Two things tied only to each other never fall.', hideLesson: true });
  assert.equal(swept.lesson, '');
  assert.ok(!/never fall/.test(swept.fired));
});

test('the untie says there is nothing to call once, not in the prompt and again in the hint', () => {
  const g = untieGuide(twinRig());
  assert.ok(g);
  const h = untieHints(g.facts.loop);
  const all = [g.step1.text, h.calln, h.stagecap].join(' ');
  assert.equal((all.match(/nothing to (call|tap)/gi) || []).length, 1, all);
  assert.match(h.calln, /Press Cut for rope/);
});

test('a link to a level wins over the rig the chain holds, which waits until the visitor hangs', () => {
  assert.equal(levelFromHash('#level=7'), 7);
  assert.equal(levelFromHash('#level=0'), 0);
  assert.equal(levelFromHash('#level=9'), 0);
  assert.equal(levelFromHash('#x'), 0);
  assert.equal(levelFromHash(''), 0);
  assert.equal(startMode(7, 3), 'preview', 'the link names another level');
  assert.equal(startMode(3, 3), 'resume');
  assert.equal(startMode(0, 3), 'resume', 'no link: pick the rig up');
  assert.equal(startMode(5, 0), 'preview', 'nothing held');
  assert.equal(startMode(0, 0), 'preview');
});

test('hanging a rig and switching level both forget everything about the old rig', () => {
  const src = readSource(new URL('../js/game.js', import.meta.url), 'utf8');
  const body = (name) => src.slice(src.indexOf(`function ${name}(`), src.indexOf('\n}\n', src.indexOf(`function ${name}(`)));
  const clear = body('clearRigState');
  for (const what of ['S.rig = null', 'S.ids = {}', 'S.cutRopes = new Set()', 'S.gone = new Set()', 'S.marks = new Map()', 'S.ghosts = new Set()', "$('#wait').textContent = ''"]) assert.ok(clear.includes(what), `clearRigState does not reset: ${what}`);
  assert.ok(src.slice(src.indexOf('async function showPreview'), src.indexOf('async function showPreview') + 400).includes('clearRigState()'));
  assert.ok(src.slice(src.indexOf('async function startLevel'), src.indexOf('async function startLevel') + 400).includes('clearRigState()'));
  assert.ok(src.includes("addEventListener('hashchange'"), 'a link followed on the open page is handled');
});

// the layout as the page makes it on a screen of a given width (scene width on screen, tag size from the scale)
function laidOutFor(shape, viewport) {
  const narrow = viewport < 600;
  const onScreen = narrow ? viewport - 24 : 640;
  const tagSize = (width) => Math.round(Math.max(14.5, 13 / (onScreen / width)) * 10) / 10;
  const named = shape.things.filter((t) => t.kind !== 'hook');
  let ll = Math.max(4, ...named.map((t) => `${t.name} #1234`.length));
  const place = () => {
    let L = layout(shape, narrow, 14.5, ll, 0);
    let fs = tagSize(L.width);
    L = layout(shape, narrow, fs, ll, 0);
    const fs2 = tagSize(L.width);
    if (fs2 !== fs) { fs = fs2; L = layout(shape, narrow, fs, ll, 0); }
    return { L, fs };
  };
  let got = place();
  if (narrow && got.fs > 17) {
    ll = Math.max(4, ...named.map((t) => shortName(t.name).length));
    got = place();
  }
  return { ...got, ll };
}

test('every rope starts at its real holder and no place sits over a hook or the start of a rope, on every width', () => {
  for (const shape of SHAPES) {
    for (const viewport of [1440, 390, 320]) {
      const { L, fs } = laidOutFor(shape, viewport);
      const label = `${shape.name} at ${viewport}`;
      const hooks = shape.things.filter((t) => t.kind === 'hook');
      for (const r of shape.ropes) {
        const a = L.nodes[r.from];
        assert.ok(a, `${label}: rope ${r.rope} has no holder drawn`);
        // the rope is drawn from its holder's own spot (the ropes of hooks from the hook)
        if (hooks.some((h) => h.id === r.from)) assert.equal(a.y, HOOK_Y, `${label}: rope ${r.rope} does not start at its hook`);
        assert.ok(!a.place, `${label}: rope ${r.rope} starts at a place`);
      }
      for (const where of L.places) {
        const c = L.nodes[placeId(where)];
        const box = { x: c.x - CONTAINER_HW, y: c.y - CONTAINER_UP, w: 2 * CONTAINER_HW, h: CONTAINER_UP + CONTAINER_DOWN };
        const lb = tagBox({ x: c.x, y: c.y - TAG_DROP + CONTAINER_DOWN + 8 }, where.length + 6, fs);
        for (const h of hooks) {
          const n = L.nodes[h.id];
          // the hook, and the first stretch of rope below it
          const hookBox = { x: n.x - 18, y: n.y - 8, w: 36, h: 80 };
          assert.ok(!overlap(box, hookBox), `${label}: the ${where} is drawn over the ${h.name}`);
          assert.ok(!overlap(lb, hookBox), `${label}: the label of the ${where} is drawn over the ${h.name}`);
        }
        for (const r of shape.ropes.filter((q) => hooks.some((h) => h.id === q.from))) {
          const a = L.nodes[r.from], b = L.nodes[r.to];
          for (let y = box.y; y <= box.y + box.h; y += 6) {
            const t = (y - a.y) / (b.y - a.y || 1);
            if (t < 0 || t > 1) continue;
            const x = a.x + (b.x - a.x) * t;
            assert.ok(x < box.x - 4 || x > box.x + box.w + 4, `${label}: the ${where} sits on rope ${r.rope}`);
          }
        }
      }
    }
  }
});

test('the tapped calls are kept with the rig being played and come back after a reload', () => {
  const m = memory();
  saveRun({ token: 'tok', level: 7, seed: 20800, ids: { 2: 'a:1' } }, m);
  saveCalls('tok', 7, 20800, new Set([2, 5]), m);
  assert.deepEqual(loadCalls('tok', 7, 20800, m), [2, 5]);
  assert.deepEqual(loadCalls('tok', 7, 20801, m), [], 'another rigging of the same level starts with no taps');
  assert.deepEqual(loadCalls('other', 7, 20800, m), []);
  saveCalls('tok', 7, 20800, [], m);
  assert.deepEqual(loadCalls('tok', 7, 20800, m), [], 'a cut clears them');
  assert.equal(loadRun(m).ids[2], 'a:1', 'the object numbers stay');
});

// WCAG contrast of the text on the tags of fallen things
function luminance(hex) {
  const c = hex.replace('#', '').match(/../g).map((h) => parseInt(h, 16) / 255).map((v) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4));
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}
const contrast = (a, b) => { const [x, y] = [luminance(a), luminance(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };

test('the text on the tag of a fallen thing meets WCAG AA (4.5 to 1)', () => {
  const css = readSource(new URL('../css/site.css', import.meta.url), 'utf8');
  const vars = Object.fromEntries([...css.matchAll(/--([a-z-]+):\s*(#[0-9A-Fa-f]{6})/g)].map((m) => [m[1], m[2]]));
  const color = (selector, prop) => {
    const m = css.match(new RegExp(selector.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '\\s*\\{[^}]*?' + prop + ':\\s*var\\(--([a-z-]+)\\)'));
    assert.ok(m, `${selector} ${prop} is set from a colour`);
    return vars[m[1]];
  };
  const text = color('.thing.gone .tag text', 'fill');
  const back = color('.thing.gone .tag rect', 'fill');
  assert.ok(contrast(text, back) >= 4.5, `fallen tags: ${text} on ${back} is ${contrast(text, back).toFixed(2)} to 1`);
  // and the other tag states
  const base = contrast(color('.thing .tag text', 'fill'), color('.thing .tag rect', 'fill'));
  assert.ok(base >= 4.5, `plain tags ${base.toFixed(2)}`);
});

test('the test counts on the proof page are what the repository runs', () => {
  const counts = JSON.parse(readSource(new URL('../data/receipts.json', import.meta.url), 'utf8')).tests;
  const countIn = (rel, re) => (readSource(new URL(rel, import.meta.url), 'utf8').match(re) || []).length;
  assert.equal(countIn('./unit.test.js', /^test\(/gm), counts.webUnit, 'website unit tests');
  assert.equal(countIn('../../relay/test/unit.test.js', /^test\(/gm), counts.relayUnit, 'relay unit tests');
  assert.equal(countIn('../../p/rigging/rigging_test.gno', /^func Test/gm) + countIn('../../r/cutloose/cutloose_test.gno', /^func Test/gm) + countIn('../../r/cutloose/textdump_test.gno', /^func Test/gm), counts.unit, 'gno unit tests');
  const ci = readSource(new URL('../../.github/workflows/ci.yml', import.meta.url), 'utf8');
  assert.ok(/agree" -days 60/.test(ci) && /60 nightly riggings/.test(counts.agreementLevels), 'CI runs the agreement test over the nights the page reports');
});

test('a thing kept by its other rope after the thing above it fell is a shared hold, and a plain fall does not say "only from"', () => {
  const rig = {
    things: [{ id: 0, kind: 'hook', name: 'Beam hook' }, { id: 1, kind: 'hook', name: 'Lintel hook' }, { id: 2, kind: 'barrel', name: 'Oak barrel' }, { id: 3, kind: 'lantern', name: 'Brass lantern' }, { id: 4, kind: 'chandelier', name: 'Chandelier' }],
    ropes: [{ rope: 0, from: 0, to: 2, cut: true }, { rope: 1, from: 1, to: 3, cut: false }, { rope: 2, from: 2, to: 4, cut: false }, { rope: 3, from: 3, to: 4, cut: false }],
    hidden: [],
  };
  const f = firedRules([2, 3, 4], new Set([2]), rig, 0);
  assert.deepEqual(f.map((x) => x.title), ['Shared hold']);
  assert.match(f[0].text, /chandelier lost one rope, but another rope still holds it/);
  const plain = firedRules([2], new Set([2]), { things: rig.things.slice(0, 3), ropes: [rig.ropes[0]], hidden: [] }, 0);
  assert.ok(!/only from/.test(plain[0].text), plain[0].text);
});

test('the guided untie is practice: no marks, no calls asked for and the things are not buttons', () => {
  const src = readSource(new URL('../js/game.js', import.meta.url), 'utf8');
  assert.ok(src.includes('if (coached) S.marks = new Map()'), 'a practice cut shows no marks');
  assert.ok(src.includes("if (S.phase !== 'call' || S.coach) return;"), 'a thing cannot be tapped in the untie');
  assert.ok(src.includes("const tap = S.coach ? '' :"), 'a thing is not a button in the untie');
  assert.ok(/\$\('#calln'\)\.textContent = S\.coach\n\s+\? untieHints/.test(src), 'both untie steps say what to press, not what to call');
});
