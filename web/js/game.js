// The game page. Every play is live: Hang and Cut go through the relay, and
// nothing falls until the chain has answered "not found" for it.
import { NET, txLink, recordLink, sourceLink } from './config.js';
import { evalJSON, walkRig, objectFound, abci } from './chain.js';
import { layout, floorSlots, placeId } from './layout.js';
import { adopt, heading, levelBlurb, levelName, spoken, shortName } from './names.js';
import { saveRun, loadRun, saveCalls, loadCalls } from './store.js';
import { untieGuide, twinFacts, untieHints } from './coach.js';
import { levelFromHash, startMode } from './route.js';
import { cardModel, drawCard, saveCard } from './card.js';
import * as skin from './skin.js';
import { getSecret, getRecord, addToRecord, getBest, offerBest, playedTonight, getStreak } from './store.js';
import { scoreCall, atStake, callMarks, scoreLine, SCORING, surprise, plainNote, holds, deposit, plainError, firedRules, ruleLines, shareText } from './score.js';

const $ = (s) => document.querySelector(s);
const reduce = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const FEATURED = { 1: 0, 2: 2, 3: 1, 4: 2, 5: 0, 6: 8, 7: 0 };
const fmt = (n) => Number(n).toLocaleString('en-US');

const S = {
  secret: getSecret(), // what this browser keeps; only the relay can turn it into the key on the chain
  token: null, // the key the chain sees, told by the relay
  coach: null, // {loop, above, step}: the guided untie of a ghost pair
  last: null, // what the last answer said, for the share line
  level: 0,
  rig: null, // Rig(key) JSON as hung
  ids: {}, // thing id -> object id
  called: new Set(),
  gone: new Set(),
  cutRopes: new Set(),
  ghosts: new Set(),
  chosen: null,
  phase: 'idle', // idle | hanging | call | sending | answering | done
  narrow: false,
  preview: null, // {level, shape} while nothing is hung
  marks: new Map(), // thing id -> true (called and it fell) | false (called and it stayed), after an answer
  day: 0,
  floor: false,
  fallStamp: 0, // fallen tags have moved to the floor
  live: null, // rope numbers the realm says can still be cut
  rigTotal: { right: 0, total: 0, cuts: 0 },
  visit: { right: 0, total: 0, cuts: 0 },
};

async function api(path, body) {
  let res;
  try {
    res = await fetch(NET.api + path, { method: 'POST', body: JSON.stringify({ secret: S.secret, ...body }) });
  } catch {
    throw new Error('Could not reach the game server. Check your connection and try again.');
  }
  let json = null;
  try {
    json = await res.json();
  } catch {
    /* handled below */
  }
  if (!json || json.ok !== true) throw new Error(plainError(json, res.status));
  if (json.token) S.token = json.token;
  return json;
}

// the relay says which key on the chain this browser's secret stands for
async function ensureToken() {
  if (!S.token) await api('/token', {});
  return S.token;
}

// what a tag says: the thing's own name and the chain's object number; on a small screen the
// same name cut to its first word (the realm gives that word too, and keeps it different for every
// thing), with the number in the lists and under the tag's title
const tagLabel = (t) => `${t.name} #${oidNum(t.id)}`;
// what a tag says: the name and the chain's object number. On a phone the name is cut to its first word
// (the package keeps that word different for every thing) and, when the rigging is so wide that even that
// would shrink the tags below a readable size, the number is left to the lists and the tag's title.
const sceneLabel = (t) => `${S.short ? shortName(t.name) : t.name}${S.bare ? '' : ' #' + oidNum(t.id)}`;

function setPhase(p) {
  S.phase = p;
  document.body.dataset.phase = p;
}

function showError(msg) {
  const el = $('#error');
  el.textContent = msg || '';
  el.hidden = !msg;
}

// ---- drawing

const shapeThings = () => S.rig.things;
const nonHooks = () => shapeThings().filter((t) => t.kind !== 'hook');
const standing = () => nonHooks().filter((t) => !S.gone.has(t.id)).map((t) => t.id);
const oidNum = (id) => (S.ids[id] ? S.ids[id].split(':').pop() : '?');

// tag text in scene units, raised when the scene is scaled down on a small screen
function tagSize(width) {
  const w = $('#scene').getBoundingClientRect().width || width;
  return Math.round(Math.max(14.5, 13 / (w / width)) * 10) / 10;
}

// lay a shape out for the screen it is on: the tag size depends on how far the
// scene is scaled down, and the scene width depends on the tag size
function place(shape, ll, fallen = null) {
  let L = layout(shape, S.narrow, 14.5, ll, fallen);
  let fs = tagSize(L.width);
  L = layout(shape, S.narrow, fs, ll, fallen);
  const fs2 = tagSize(L.width);
  if (fs2 !== fs) {
    fs = fs2;
    L = layout(shape, S.narrow, fs, ll, fallen);
  }
  return { L, fs };
}

function visibleRopes() {
  return S.rig.ropes.filter((r) => !S.gone.has(r.from) && !S.gone.has(r.to));
}

// a rope can be cut while it is not cut, nothing on it has fallen, and the realm says what
// holds it is still reached (the ropes inside a pair that no rope above holds any more are not)
function cuttable(r) {
  return !S.cutRopes.has(r.rope) && !S.gone.has(r.from) && !S.gone.has(r.to) && (!S.live || S.live.has(r.rope));
}

const liveOf = (rig) => (rig && rig.ropes.some((r) => r.live !== undefined) ? new Set(rig.ropes.filter((r) => r.live).map((r) => r.rope)) : null);

// the rig with the cuts this page knows of, for working out what ropes hold
const withCuts = (rig) => ({ ...rig, ropes: rig.ropes.map((r) => ({ ...r, cut: r.cut || S.cutRopes.has(r.rope) })) });

function draw() {
  const rig = S.rig;
  if (!rig) return;
  // tags name the thing (Brass lantern #834); on a phone, when a wide row would shrink the whole scene
  // below a readable size, the tags on the scene keep to the number and the names stay in the lists
  const named = rig.things.filter((t) => t.kind !== 'hook');
  const longest = (f) => Math.max(4, ...named.map((t) => f(t).length));
  S.short = false;
  S.bare = false;
  let ll = longest(sceneLabel);
  // the floor grows with the things that have fallen, so no empty floor waits under the rigging
  const nFallen = S.gone.size;
  let placed = place(rig, ll, nFallen);
  if (S.narrow && placed.fs > 17) {
    S.short = true;
    ll = longest(sceneLabel);
    placed = place(rig, ll, nFallen);
    if (placed.fs > 17) {
      S.bare = true;
      ll = longest(sceneLabel);
      placed = place(rig, ll, nFallen);
    }
  }
  const { L, fs } = placed;
  S.layout = L;
  S.fs = fs;
  const svg = $('#scene');
  svg.classList.remove('preview');
  svg.setAttribute('viewBox', `0 0 ${L.width} ${L.height}`);
  const byId = Object.fromEntries(rig.things.map((t) => [t.id, t]));
  const out = [skin.backdrop(L.width), skin.floor(L)];
  const heldAlive = (t) => !S.gone.has(t.thing);
  for (const t of L.threads.filter(heldAlive)) out.push(skin.thread(t));
  for (const where of L.places) out.push(skin.place(where, L.nodes[placeId(where)], fs, ll));
  const slots = floorSlots(L, [...S.gone].sort((a, b) => L.nodes[a].x - L.nodes[b].x || a - b), fs, ll);
  for (const r of visibleRopes()) {
    const a = L.nodes[r.from], b = L.nodes[r.to];
    const g = L.geo[r.rope];
    const cut = S.cutRopes.has(r.rope);
    const { x: mx, y: my } = L.badges[r.rope];
    const label = `Rope ${r.rope}: ${byId[r.from].name} to ${byId[r.to].name}`;
    out.push(`<g class="rope ${S.chosen === r.rope ? 'chosen' : ''} ${cut ? 'cut' : ''}" data-rope="${r.rope}" data-from="${r.from}" data-to="${r.to}" ${cuttable(r) ? `tabindex="0" role="button" aria-pressed="${S.chosen === r.rope}" aria-label="${skin.esc(label)}"` : ''}>
      <g class="line">${skin.rope(a, b, byId[r.from].kind === 'hook', g.loop, g)}</g>
      ${cuttable(r) ? `<line class="hit" x1="${a.x}" y1="${a.y}" x2="${b.x}" y2="${b.y}"/>` : ''}
      <g class="badge"><circle cx="${mx}" cy="${my}" r="14"/><text x="${mx}" y="${my + 5}" text-anchor="middle">${r.rope}</text></g></g>`);
  }
  for (const t of rig.things) {
    if (t.kind === 'hook') out.push(`<g class="hook">${skin.hook(L.nodes[t.id])}</g>`);
  }
  for (const t of rig.things) {
    if (t.kind === 'hook') continue;
    const n = L.nodes[t.id];
    const mk = S.marks.has(t.id) ? skin.mark(n, S.marks.get(t.id), ll, fs) : '';
    if (S.gone.has(t.id)) {
      // what the chain deleted leaves its dark tag behind: "not found"
      const to = slots[t.id];
      const move = S.floor && to ? ` style="transform: translate(${to.x - n.x}px, ${to.y - n.y}px)"` : '';
      out.push(`<g class="thing gone remains" data-id="${t.id}" data-dx="${to ? to.x - n.x : 0}" data-dy="${to ? to.y - n.y : 0}"${move}><g class="tag">${skin.tag(n, sceneLabel(t), `${S.ids[t.id] || ''} ${t.name}: not found`, fs, ll)}</g>${mk}</g>`);
      continue;
    }
    const cls = ['thing', S.called.has(t.id) ? 'called' : '', S.ghosts.has(t.id) && S.phase === 'done' ? 'ghosty found' : ''].join(' ');
    // in the guided untie nothing is called, so a thing is not a button
    const tap = S.coach ? '' : ` tabindex="0" role="button" aria-pressed="${S.called.has(t.id)}"`;
    out.push(`<g class="${cls}" data-id="${t.id}"${tap} aria-label="${skin.esc(t.name)}, object ${oidNum(t.id)}">
      <g class="body" style="transform-origin:${n.x}px ${n.y}px"><rect class="hit" x="${n.x - 46}" y="${n.y - 46}" width="92" height="92"/>${skin.thing(t.kind, n, t.name)}</g>
      <g class="tag">${skin.tag(n, sceneLabel(t), (S.ids[t.id] || '') + ' ' + t.name, fs, ll)}</g>${mk}</g>`);
  }
  svg.innerHTML = out.join('');
  bindScene();
  renderCopy();
}

function bindScene() {
  document.querySelectorAll('#scene .thing').forEach((el) => {
    const pick = (viaKey) => {
      if (S.phase !== 'call' || S.coach) return;
      const id = Number(el.dataset.id);
      S.called.has(id) ? S.called.delete(id) : S.called.add(id);
      if (S.rig) saveCalls(S.token, S.rig.level, S.rig.seed, S.called);
      draw();
      // the scene is redrawn, so a keyboard user gets their place back
      if (viaKey) document.querySelector(`#scene .thing[data-id="${id}"]`)?.focus({ preventScroll: true });
    };
    el.addEventListener('click', () => pick(false));
    el.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        pick(true);
      }
    });
  });
  document.querySelectorAll('#scene .rope[role="button"]').forEach((el) => {
    const pick = (viaKey) => {
      if (S.phase !== 'call') return;
      S.chosen = Number(el.dataset.rope);
      draw();
      if (viaKey) document.querySelector(`#scene .rope[data-rope="${S.chosen}"]`)?.focus({ preventScroll: true });
    };
    el.addEventListener('click', () => pick(false));
    el.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        pick(true);
      }
    });
  });
}

function ropeSentence(r) {
  const by = Object.fromEntries(S.rig.things.map((t) => [t.id, t]));
  const from = by[r.from], to = by[r.to];
  return `Rope ${r.rope} runs from the ${spoken(from.name)} down to the ${spoken(to.name)}.`;
}

function renderCopy() {
  const idle = S.phase === 'idle' || S.phase === 'hanging';
  const rig = idle ? null : S.rig;
  const n = idle ? S.level || 1 : S.level;
  $('#h1').textContent = heading(n);
  $('#lede').textContent = levelBlurb(n);
  const r = rig && rig.ropes.find((x) => x.rope === S.chosen);
  const left = idle ? 0 : S.rig.ropes.filter(cuttable).length;
  $('#ltitle').textContent = idle ? 'Nothing hung yet' : S.phase === 'done' ? `The chain has answered · ${left} ${left === 1 ? 'rope' : 'ropes'} left to cut` : `Rigging hung · ${left} ${left === 1 ? 'rope' : 'ropes'} left to cut`;
  if (idle) {
    $('#ask').textContent = 'Hang the rigging in the rafters. Then you call which things will fall, cut one rope, and the chain answers.';
    $('#calln').textContent = '';
  } else if (S.phase === 'call' && r) {
    $('#ask').textContent = coachText() || ropeSentence(r) + ' Which things will the chain remove?';
    $('#calln').textContent = S.coach
      ? untieHints(r.rope).calln
      : S.narrow
        // on a phone the line under the picture would sit under the sticky panel, so its words are in the panel
        ? (S.called.size ? `${S.called.size} called. Tap a rope to pick another.` : 'None called yet. Tap the things you think will fall.') + (S.bare ? ' Object numbers are in the lists below.' : '')
        : S.called.size ? `${S.called.size} called. Tap a rope to cut a different one.` : 'Tap the things you think will fall. Tap a rope to pick another one to cut.';
  }
  $('#stagecap').hidden = S.phase === 'done';
  $('#stagecap').textContent = idle
    ? `Live on ${NET.label}. Hang a level to begin.`
    : S.phase === 'call'
      ? S.coach
        ? untieHints(r && r.rope).stagecap
        : `Each tag has the thing\u2019s name${S.bare ? '' : ' and its object number on the chain'}. Tap things you think will fall; tap a rope to pick which one to cut.${S.bare ? ' The object numbers are in the lists under the answer.' : ''}`
      : 'The chain is answering. Each tag will show what it says about its object.';
  const done = S.phase === 'done';
  $('#ask').hidden = done;
  $('#calln').hidden = done || idle;
  const btn = $('#cut');
  btn.textContent = r ? `Cut rope ${r.rope}` : 'Cut';
  btn.hidden = !(S.phase === 'call' || S.phase === 'sending' || S.phase === 'answering');
  btn.disabled = S.phase !== 'call' || !r;
  $('#hangwrap').hidden = S.phase !== 'idle';
  $('#start').textContent = n === 7 ? 'Hang tonight\u2019s rigging' : `Hang level ${n}`;
  document.querySelectorAll('[data-level]').forEach((b) => b.setAttribute('aria-current', String(Number(b.dataset.level) === n)));
  $('#record').textContent = recordText();
}

function recordText() {
  const r = getRecord();
  const best = getBest();
  const parts = [];
  parts.push(r.total ? `Your record on this device: ${r.right} of ${r.total} right over ${r.plays} ${r.plays === 1 ? 'cut' : 'cuts'}.` : 'Your record starts with your first cut.');
  if (best) parts.push(`Best rigging: ${best.right} of ${best.total} right (${levelName(best.level)}).`);
  return parts.join(' ');
}

// ---- play

// everything the page knows about one hung rig, forgotten: a new hang or another level starts clean
function clearRigState() {
  S.rig = null;
  S.ids = {};
  S.live = null;
  S.called = new Set();
  S.gone = new Set();
  S.cutRopes = new Set();
  S.ghosts = new Set();
  S.marks = new Map();
  S.chosen = null;
  S.last = null;
  S.floor = false;
  S.fallStamp++;
  S.rigTotal = { right: 0, total: 0, cuts: 0 };
  $('#wait').textContent = '';
  $('#result').hidden = true;
  $('#surprise').hidden = true;
  $('#surprise').textContent = '';
  $('#tonight').hidden = true;
  $('#sharetext').hidden = true;
}

// the address keeps the level the page shows, so a reload or a pasted link comes back to it
function keepHash(n) {
  if (n >= 1 && n <= 7 && levelFromHash(location.hash) !== n) {
    try { history.replaceState(null, '', `#level=${n}`); } catch { /* a page that cannot change its address stays as it is */ }
  }
}

// the level's own shape, asked of the package on the chain (a free query), drawn
// dimmed with "not hung yet" tags until the player hangs it
async function showPreview(n) {
  if (S.phase === 'hanging' || S.phase === 'sending' || S.phase === 'answering') return;
  showError('');
  S.level = n;
  clearRigState();
  S.coach = null;
  keepHash(n);
  setPhase('idle');
  renderCopy();
  let shape = S.shapes[n];
  if (!shape) {
    try {
      shape = await evalJSON(`Build(LevelShape(${n}, ${S.day}), ${n === 7 ? S.day : 0}).JSON("preview")`, { realm: NET.packagePath });
      S.shapes[n] = shape;
    } catch {
      shape = null;
    }
  }
  if (S.level !== n || S.phase !== 'idle') return;
  const svg = $('#scene');
  svg.classList.add('preview');
  if (!shape) {
    svg.setAttribute('viewBox', '0 0 360 300');
    svg.innerHTML = skin.backdrop(360);
    return;
  }
  const label = S.narrow ? 'not hung' : 'not hung yet';
  const { L, fs } = place(shape, label.length, 1);
  svg.setAttribute('viewBox', `0 0 ${L.width} ${L.height}`);
  const by = Object.fromEntries(shape.things.map((t) => [t.id, t]));
  const out = [skin.backdrop(L.width), skin.floor(L)];
  for (const t of L.threads) out.push(skin.thread(t));
  for (const where of L.places) out.push(skin.place(where, L.nodes[placeId(where)], fs, label.length));
  for (const r of shape.ropes) {
    const g = L.geo[r.rope];
    const { x, y } = L.badges[r.rope];
    out.push(`<g class="rope"><g class="line">${skin.rope(L.nodes[r.from], L.nodes[r.to], by[r.from].kind === 'hook', g.loop, g)}</g><g class="badge"><circle cx="${x}" cy="${y}" r="14"/><text x="${x}" y="${y + 5}" text-anchor="middle">${r.rope}</text></g></g>`);
  }
  for (const t of shape.things) {
    const n2 = L.nodes[t.id];
    if (t.kind === 'hook') out.push(`<g class="hook">${skin.hook(n2)}</g>`);
    else out.push(`<g class="thing" aria-hidden="true"><g class="body">${skin.thing(t.kind, n2, t.name)}</g><g class="tag">${skin.tag(n2, label, `${t.name}: not hung yet`, fs, label.length)}</g></g>`);
  }
  svg.innerHTML = out.join('');
}

// keep the level's title in view when the page is rebuilt under the player (the answer panel is tall)
function keepTitleInView() {
  const top = $('#h1').getBoundingClientRect().top;
  if (top < 0) $('#h1').scrollIntoView({ block: 'start', behavior: 'auto' });
}

async function startLevel(n) {
  if (S.phase === 'hanging' || S.phase === 'sending' || S.phase === 'answering') return;
  showError('');
  setPhase('hanging');
  S.level = n;
  clearRigState();
  keepHash(n);
  $('#hangwrap').hidden = true;
  $('#overlay').hidden = false;
  keepTitleInView();
  $('#overlayText').textContent = `Hanging level ${n} on the ${NET.label}. This takes a few seconds, because it is a real transaction.`;
  document.querySelectorAll('[data-level]').forEach((b) => b.setAttribute('aria-current', String(Number(b.dataset.level) === n)));
  try {
    await ensureToken();
    let hung = null;
    try {
      hung = await api('/hang', { level: n });
    } catch (e) {
      // a slow node can answer late after the hang has landed: look before giving up
      const there = await evalJSON(`Rig("${S.token}")`).catch(() => null);
      if (!(there && there.level === n && !there.ropes.some((r) => r.cut))) throw e;
    }
    $('#overlayText').textContent = 'Reading the chain for the number of every object…';
    // the node the page asks can be a block behind the one that took the hang, and would still
    // answer with the rig that was hung before: wait for the hang's block and for a fresh rig
    if (hung && hung.height) await waitForBlock(hung.height);
    let rig = await evalJSON(`Rig("${S.token}")`);
    for (let i = 0; i < 12 && !(rig.level === n && !rig.ropes.some((r) => r.cut)); i++) {
      await sleep(700);
      rig = await evalJSON(`Rig("${S.token}")`);
    }
    S.ids = await walkRig(S.token, rig);
    S.rig = rig;
    S.live = liveOf(rig);
    saveRun({ token: S.token, level: n, seed: rig.seed, ids: S.ids });
    S.chosen = nextRope(FEATURED[n]);
    if (S.coach) {
      // the guided untie: find the rope that ties one twin back to the other and the rope above the pair
      const t = twinFacts(rig);
      if (t) {
        S.coach = { loop: t.loop, above: t.above, step: 1 };
        S.chosen = t.loop;
      } else S.coach = null;
    }
    $('#overlay').hidden = true;
    setPhase('call');
    draw();
    if (S.narrow) $('#stage').scrollIntoView({ block: 'start', behavior: reduce() ? 'auto' : 'smooth' });
    else keepTitleInView();
    $('#scene').classList.add('entrance');
    setTimeout(() => $('#scene').classList.remove('entrance'), 800);
  } catch (e) {
    $('#overlay').hidden = true;
    clearRigState();
    S.coach = null;
    setPhase('idle');
    await showPreview(n);
    showError(e.message || 'Something went wrong. Try again in a moment.');
  }
}

function nextRope(prefer) {
  const open = S.rig.ropes.filter(cuttable);
  if (!open.length) return null;
  const p = open.find((r) => r.rope === prefer);
  return (p || open[0]).rope;
}

// what the guide says while the player unties a pair, written from the rig that is hung
function guide() {
  return S.rig ? untieGuide(S.rig) : null;
}

function coachText() {
  const c = S.coach;
  const g = guide();
  if (!c || !g) return '';
  return c.step === 1 ? g.step1.text : g.step2.text;
}

async function chainHeight() {
  try {
    const r = await fetch(NET.rpc + '/status');
    const j = await r.json();
    return Number(j.result.sync_info.latest_block_height);
  } catch {
    return null;
  }
}

// the node the page asks may be a block behind the node that took the cut: wait until it has the cut's block
async function waitForBlock(height) {
  for (let i = 0; i < 20; i++) {
    const h = await chainHeight();
    if (h === null || h >= height) return;
    await sleep(700);
  }
}

async function cut() {
  if (S.phase !== 'call' || S.chosen === null) return;
  showError('');
  const rope = S.chosen;
  setPhase('sending');
  renderCopy();
  const before = standing();
  const calledNow = new Set(S.called);
  const wasHeld = holds(withCuts(S.rig), S.gone).byRope; // what a rope still held before this cut
  const coached = !!S.coach; // the guided untie is practice
  saveCalls(S.token, S.rig.level, S.rig.seed, []);
  $('#wait').textContent = 'Sent. Waiting for the next block…';
  let stop = false;
  (async () => {
    // a block counter while the cut is on its way
    while (!stop) {
      const h = await chainHeight();
      if (h && !stop) $('#wait').textContent = `Sent at block ${fmt(h)}. Waiting for the block that holds your cut…`;
      await sleep(1200);
    }
  })();
  let tx;
  try {
    tx = await api('/cut', { rope });
  } catch (e) {
    // a slow node can answer late after the cut has landed: ask the realm before giving up
    const there = await evalJSON(`Rig("${S.token}")`).catch(() => null);
    const landed = there && there.ropes.some((r) => r.rope === rope && r.cut);
    if (!landed) {
      stop = true;
      $('#wait').textContent = '';
      setPhase('call');
      renderCopy();
      showError(e.message);
      return;
    }
    tx = { height: await chainHeight(), hash: null, storageDelta: null };
  }
  stop = true;
  setPhase('answering');
  renderCopy();
  $('#wait').textContent = `${tx.height ? 'Block ' + fmt(tx.height) + '. ' : ''}Asking the chain about each object…`;
  S.cutRopes.add(rope);
  if (tx.height) await waitForBlock(tx.height);
  let answers;
  try {
    answers = await Promise.all(before.map(async (id) => [id, await objectFound(S.ids[id])]));
  } catch (e) {
    setPhase('call');
    $('#wait').textContent = '';
    renderCopy();
    showError('The cut went through, but the network did not answer our questions about it. Reload and look again.');
    return;
  }
  const goneNow = new Set(answers.filter(([, f]) => !f).map(([id]) => id));
  let fresh = S.rig;
  try {
    fresh = await evalJSON(`Rig("${S.token}")`);
  } catch {
    /* the answers above are the chain's; this only adds the ghost halo */
  }
  // the realm tells what its places list only once a rope is cut
  S.rig = { ...S.rig, hidden: fresh.hidden || [] };
  if (liveOf(fresh)) S.live = liveOf(fresh);
  // the realm's own flags say which ropes are cut; make sure this one is among them even if the read failed
  fresh = { ...fresh, ropes: fresh.ropes.map((r) => ({ ...r, cut: r.cut || S.cutRopes.has(r.rope) })) };
  await animateAnswer(before, goneNow, answers);
  goneNow.forEach((id) => S.gone.add(id));
  S.ghosts = holds(fresh, S.gone).ghosts;
  finish({ before, calledNow, goneNow, tx, fresh, rope, wasHeld, coached });
}

// the signature moment: tags go dark one by one as the chain says "not found",
// and only then do the things and their ropes fall
async function animateAnswer(before, goneNow, answers) {
  const L = S.layout;
  const order = [...before].sort((a, b) => L.nodes[a].depth - L.nodes[b].depth || a - b);
  const q = (id) => document.querySelector(`#scene .thing[data-id="${id}"]`);
  for (const id of order) {
    const el = q(id);
    if (!el) continue;
    el.classList.remove('called');
    el.classList.add(goneNow.has(id) ? 'gone' : 'found');
    if (!reduce()) await sleep(450);
  }
  if (!reduce()) await sleep(250);
  goneNow.forEach((id) => {
    q(id)?.classList.add('fell');
    document.querySelectorAll('#scene .rope').forEach((r) => {
      if (Number(r.dataset.from) === id || Number(r.dataset.to) === id) r.classList.add('fell');
    });
  });
  if (!reduce() && goneNow.size) await sleep(1200);
}

function finish({ before, calledNow, goneNow, tx, fresh, rope, wasHeld, coached }) {
  const sc = scoreCall(before, calledNow, goneNow);
  const untying = S.coach && S.coach.step === 1; // the first cut of the guided untie lets nothing fall
  const stake = atStake(before, calledNow, goneNow);
  S.marks = callMarks(before, calledNow, goneNow);
  // both cuts of the guided untie are practice: not scored, not in the record, not in the totals
  if (!coached) {
    if (sc.total) addToRecord(sc.right, sc.total);
    S.rigTotal = { right: S.rigTotal.right + sc.right, total: S.rigTotal.total + sc.total, cuts: S.rigTotal.cuts + 1 };
    S.visit = { right: S.visit.right + sc.right, total: S.visit.total + sc.total, cuts: S.visit.cuts + 1 };
    offerBest(S.level, S.rigTotal.right, S.rigTotal.total);
  }
  if (coached) S.marks = new Map(); // a practice cut shows no marks
  const sur = surprise(before, calledNow, S.gone, fresh, wasHeld);
  const fired = firedRules(before, S.gone, fresh, rope, wasHeld);
  setPhase('done');
  renderCopy(); // the call line and the question of the cut go away with the answer
  $('#wait').textContent = '';
  const calledN = before.filter((id) => calledNow.has(id)).length;
  const missedN = before.filter((id) => goneNow.has(id) && !calledNow.has(id)).length;
  $('#score').textContent = untying ? 'Untied. Nothing fell.' : coached ? 'Practice cut. It is not scored and not added to your record.' : scoreLine(calledN, sc.right, missedN);
  $('#howscored').textContent = coached ? '' : SCORING;
  const sp = $('#surprise');
  sp.hidden = !sur;
  sp.textContent = sur ? sur.text : '';
  const twinsGone = S.coach && S.coach.step === 2 && goneNow.size > 0;
  const g = guide();
  $('#note').textContent = sur ? '' : twinsGone && g ? g.swept.text : untying && g ? g.afterStep1.text : plainNote(goneNow);
  // the rule of the level, now that the chain has answered; tonight's rigging says which rule fired
  const lines = ruleLines({ level: S.level, fired, title: fresh && fresh.title, lesson: fresh && fresh.lesson, hideLesson: untying || twinsGone });
  $('#rule').textContent = untying ? '' : lines.fired;
  $('#lesson').textContent = lines.lesson;
  const num = (id) => tagLabel(fresh.things.find((t) => t.id === id) || { kind: 'thing', id });
  const nf = before.filter((id) => goneNow.has(id)).map(num);
  const fd = before.filter((id) => !goneNow.has(id)).map(num);
  $('#lists').textContent = `Not found: ${nf.join(', ') || 'none'} · Found: ${fd.join(', ') || 'none'}`;
  $('#block').textContent = tx.height ? fmt(tx.height) : 'a recent block';
  const a = $('#tx');
  a.textContent = tx.hash ? tx.hash.slice(0, 10) + '…' : 'confirmed by the realm';
  if (tx.hash) {
    a.href = txLink(tx.hash);
    $('#txscan').href = recordLink(tx.hash);
  } else {
    a.removeAttribute('href');
    $('#txscan').removeAttribute('href');
  }
  $('#txscan').hidden = !tx.hash;
  const d = deposit(tx.storageDelta);
  $('#bytes').textContent = d ? (d.back ? `The realm freed ${fmt(d.bytes)} bytes. The deposit of ${d.gnot} GNOT went back to the house account that pays for every rig, not to you.` : `The realm now holds ${fmt(d.bytes)} more bytes. The house account paid the deposit, not you.`) : '';
  $('#running').textContent = coached ? 'The untie is practice: it does not count toward your rigging or your record.' : runningText();
  S.last = coached ? null : {
    where: S.level === 7 ? 'tonight\u2019s rigging' : `level ${S.level}, ${levelName(S.level).toLowerCase()}`,
    right: sc.right, total: sc.total, rule: fired.map((f) => f.title).join(' + '), calls: stake.map((id) => S.marks.get(id)), day: S.level === 7 ? S.day : null, level: S.level,
    link: tx.hash ? txLink(tx.hash) : '',
  };
  $('#share').hidden = !S.last;
  showTonightCard(coached, sc, fired, rope, tx, stake, calledNow, goneNow);
  $('#share').textContent = 'Copy your result';
  // a ghost pair that stayed can be untied: the guided retry
  const canUntie = !!(S.ghosts.size && !S.coach);
  $('#untiebox').hidden = !canUntie;
  if (S.coach && S.coach.step === 1) S.coach.step = 2;
  else if (S.coach && S.coach.step === 2) S.coach = null;
  $('#result').hidden = false;
  $('#cut').hidden = true;
  const left = S.rig.ropes.filter(cuttable);
  $('#again').hidden = !left.length;
  $('#record').textContent = recordText();
  S.floor = false;
  draw();
  // after the ticks and crosses have been seen, the fallen tags move to the floor
  const stamp = ++S.fallStamp;
  setTimeout(() => {
    if (stamp === S.fallStamp) moveFallen();
  }, reduce() ? 0 : 1500);
  // on a phone keep the scene and the answer in view together; on a desktop the page stays where it is
  if (S.narrow) $('#stage').scrollIntoView({ block: 'start', behavior: reduce() ? 'auto' : 'smooth' });
}

// tonight's result: a streak kept in this browser and a card to save or share
function showTonightCard(coached, sc, fired, rope, tx, stake, calledNow, goneNow) {
  const tonight = S.level === 7 && !coached && S.day;
  $('#tonight').hidden = !tonight;
  if (!tonight) return;
  const streak = playedTonight(S.day);
  // the rigging after the cut, laid out by the same code as the scene (one name per thing, first word only)
  const named = S.rig.things.filter((t) => t.kind !== 'hook');
  const cardLl = Math.max(4, ...named.map((t) => shortName(t.name).length));
  const CL = layout(S.rig, true, 14.5, cardLl, 0);
  const pic = {
    width: CL.width, height: CL.rigBottom,
    nodes: S.rig.things.map((t) => ({ x: CL.nodes[t.id].x, y: CL.nodes[t.id].y, hook: t.kind === 'hook', kind: t.kind, name: shortName(t.name), fell: S.gone.has(t.id), mark: S.marks.get(t.id) || null })),
    ropes: S.rig.ropes.map((r) => ({ a: r.from, b: r.to, cut: S.cutRopes.has(r.rope), fell: S.gone.has(r.to) || S.gone.has(r.from) })),
  };
  const calledN = S.rig.things.filter((t) => calledNow.has(t.id)).length;
  const missedN = S.rig.things.filter((t) => goneNow.has(t.id) && !calledNow.has(t.id)).length;
  S.card = cardModel({
    day: S.day, right: sc.right, total: sc.total, called: calledN, missed: missedN, rule: fired.map((f) => `${f.title}. ${f.text}`).join(' '), rope, height: tx.height,
    hash: tx.hash || '', netLabel: NET.label, streak, pic,
  });
  const open = $('#cardtx');
  open.hidden = !tx.hash;
  if (tx.hash) open.href = txLink(tx.hash);
  $('#streak').textContent = streak.count > 1 ? `${streak.count} nights in a row. Best: ${streak.best}.` : 'First night of a streak. Come back tomorrow for a new rigging.';
  drawCard($('#card'), S.card);
}

// copy the result as one line to paste, with the link of the transaction
async function copyResult() {
  if (!S.last) return;
  const text = shareText({ ...S.last, play: location.origin + location.pathname.replace(/app\/?$/, '') });
  try {
    await navigator.clipboard.writeText(text);
  } catch {
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.setAttribute('readonly', '');
    ta.style.cssText = 'position:fixed;left:-999px';
    document.body.appendChild(ta);
    ta.select();
    try { document.execCommand('copy'); } catch { /* the line stays shown below */ }
    ta.remove();
  }
  $('#share').textContent = 'Copied';
  $('#sharetext').textContent = text;
  $('#sharetext').hidden = false;
  setTimeout(() => { $('#share').textContent = 'Copy your result'; }, 2500);
}

// the fallen tags, with their tick or cross, slide down to a row along the floor
function moveFallen() {
  S.floor = true;
  document.querySelectorAll('#scene .thing.remains').forEach((el) => {
    el.style.transform = `translate(${el.dataset.dx}px, ${el.dataset.dy}px)`;
  });
}

function runningText() {
  const r = S.rigTotal, v = S.visit;
  const left = S.rig ? S.rig.ropes.filter(cuttable).length : 0;
  return `This rigging: ${r.right} of ${r.total} right over ${r.cuts} ${r.cuts === 1 ? 'cut' : 'cuts'}` + (left ? `, ${left} ${left === 1 ? 'rope' : 'ropes'} still to cut.` : '. No rope left to cut.') + ` This visit: ${v.right} of ${v.total} right over ${v.cuts} ${v.cuts === 1 ? 'cut' : 'cuts'}.`;
}

function anotherRope() {
  S.called = new Set();
  S.marks = new Map();
  S.fallStamp++;
  S.chosen = S.coach && S.coach.step === 2 ? S.coach.above : nextRope();
  setPhase('call');
  $('#result').hidden = true;
  $('#sharetext').hidden = true;
  draw();
}

function nextLevel() {
  startLevel(S.level >= 7 ? 1 : S.level + 1);
}

// ---- start

function buildLevelNav(levels) {
  const nav = $('#levels');
  nav.innerHTML = '';
  for (let n = 1; n <= 7; n++) {
    const b = document.createElement('button');
    b.className = 'pill';
    b.dataset.level = String(n);
    b.setAttribute('aria-current', 'false');
    b.textContent = n === 7 ? 'Tonight' : String(n);
    b.title = heading(n);
    b.setAttribute('aria-label', b.title);
    b.addEventListener('click', () => showPreview(n));
    nav.appendChild(b);
  }
}

// pick the game up again after a reload: the realm still holds the rig under this browser's
// key, and the object numbers saved at the hang say which of its things are still stored
async function resume(wantLevel = 0) {
  try {
    await ensureToken();
    const rig = await evalJSON(`Rig("${S.token}")`);
    if (!rig || !rig.things || !rig.level) return false;
    if (startMode(wantLevel, rig.level) !== 'resume') return false; // a link names another level: show that one, the held rig waits
    const run = loadRun();
    let ids = run && run.token === S.token && run.level === rig.level && run.seed === rig.seed ? { ...run.ids } : {};
    const named = rig.things.filter((t) => t.kind !== 'hook');
    const cuts = rig.ropes.filter((r) => r.cut).length;
    if (!cuts) ids = { ...(await walkRig(S.token, rig)) };
    if (named.some((t) => ids[t.id] === undefined)) return false;
    const found = await Promise.all(named.map(async (t) => [t.id, await objectFound(ids[t.id])]));
    // every thing the realm still reaches must be stored; if not, the saved numbers belong to another rig
    if (found.some(([id, f]) => !f && rig.things.find((t) => t.id === id).reached)) return false;
    clearRigState();
    S.level = rig.level;
    keepHash(rig.level);
    S.rig = rig;
    S.ids = ids;
    S.live = liveOf(rig);
    S.cutRopes = new Set(rig.ropes.filter((r) => r.cut).map((r) => r.rope));
    S.gone = new Set(found.filter(([, f]) => !f).map(([id]) => id));
    S.ghosts = holds(rig, S.gone).ghosts;
    // the things the player had tapped before the reload stay tapped (the ones still standing)
    S.called = new Set(loadCalls(S.token, rig.level, rig.seed).filter((id) => named.some((t) => t.id === id) && !S.gone.has(id)));
    S.marks = new Map();
    S.coach = null;
    S.rigTotal = { right: 0, total: 0, cuts: 0 };
    S.chosen = nextRope(FEATURED[rig.level]);
    if (S.chosen === null) return false; // nothing left to cut: start from the level picker
    S.floor = true;
    S.fallStamp++;
    $('#result').hidden = true;
    setPhase('call');
    draw();
    $('#wait').textContent = cuts ? `Picked up your rigging from the chain: ${cuts} ${cuts === 1 ? 'rope is' : 'ropes are'} already cut.` : 'Picked up your rigging from the chain.';
    return true;
  } catch {
    return false;
  }
}

async function init() {
  const mq = matchMedia('(max-width: 560px)');
  S.narrow = mq.matches;
  mq.addEventListener('change', () => {
    S.narrow = mq.matches;
    if (S.rig && S.phase !== 'answering' && S.phase !== 'sending') draw();
  });
  $('#cut').addEventListener('click', cut);
  $('#again').addEventListener('click', anotherRope);
  $('#next').addEventListener('click', nextLevel);
  $('#replay').addEventListener('click', () => startLevel(S.level));
  $('#start').addEventListener('click', () => startLevel(S.level || 1));
  $('#share').addEventListener('click', copyResult);
  $('#savecard').addEventListener('click', () => saveCard($('#card')));
  $('#untie').addEventListener('click', () => {
    S.coach = { step: 0 };
    startLevel(S.level);
  });
  $('#sourcelink').href = sourceLink('realm');
  $('#net').textContent = `on gno.land · ${NET.label}`;
  ensureToken().catch(() => {});
  $('#record').textContent = recordText();
  S.shapes = {};
  try {
    const lv = await evalJSON('Levels()');
    adopt(lv.levels);
    S.day = lv.day;
  } catch {
    /* the names ship with the page too; the realm's own are used when it answers */
  }
  buildLevelNav();
  const hash = levelFromHash(location.hash);
  if (!(await resume(hash))) showPreview(hash || 1);
  // a link followed while the page is open: show the level it names (the held rig stays until a Hang)
  addEventListener('hashchange', () => {
    const h = levelFromHash(location.hash);
    if (h && h !== S.level) showPreview(h);
  });
}

init();
