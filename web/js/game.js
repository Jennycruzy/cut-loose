// The game page. Every play is live: Hang and Cut go through the relay, and
// nothing falls until the chain has answered "not found" for it.
import { NET, txLink, sourceLink } from './config.js';
import { evalJSON, walkRig, objectFound, abci } from './chain.js';
import { layout } from './layout.js';
import * as skin from './skin.js';
import { getToken, getRecord, addToRecord } from './store.js';
import { scoreCall, surprise, plainNote, ghostSet, hiddenSet, deposit, plainError } from './score.js';

const $ = (s) => document.querySelector(s);
const reduce = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const FEATURED = { 1: 0, 2: 2, 3: 1, 4: 2, 5: 4, 6: 8, 7: 0 };
const fmt = (n) => Number(n).toLocaleString('en-US');

const S = {
  token: getToken(),
  level: 0,
  rig: null, // Rig(key) JSON as hung
  ids: {}, // thing id -> object id
  called: new Set(),
  gone: new Set(),
  cutRopes: new Set(),
  ghosts: new Set(),
  chosen: null,
  phase: 'idle', // idle | hanging | call | sending | answering | done
  titles: {},
  narrow: false,
};

async function api(path, body) {
  let res;
  try {
    res = await fetch(NET.api + path, { method: 'POST', body: JSON.stringify(body) });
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
  return json;
}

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
function tagSize(L) {
  const w = $('#scene').getBoundingClientRect().width || L.width;
  return Math.round(Math.max(14.5, 13 / (w / L.width)) * 10) / 10;
}

// the number badge of a rope sits on the clear stretch between the tag of the
// thing above and the thing below, so it never covers a tag
function badgeAt(a, b, fromHook, loop) {
  if (loop) return { x: (a.x + b.x) / 2 + loop * 17, y: (a.y + b.y) / 2 };
  const y1 = a.y + (fromHook ? 14 : 66);
  const y2 = b.y - 28;
  const t = a.y === b.y ? 0.5 : Math.max(0.25, Math.min(0.75, ((y1 + y2) / 2 - a.y) / (b.y - a.y)));
  return { x: a.x + (b.x - a.x) * t, y: (y1 + y2) / 2 };
}

function visibleRopes() {
  return S.rig.ropes.filter((r) => !S.gone.has(r.from) && !S.gone.has(r.to));
}

function cuttable(r) {
  return !S.cutRopes.has(r.rope) && !S.gone.has(r.from) && !S.gone.has(r.to);
}

function draw() {
  const rig = S.rig;
  if (!rig) return;
  const L = layout(rig, S.narrow);
  S.layout = L;
  const svg = $('#scene');
  svg.setAttribute('viewBox', `0 0 ${L.width} ${L.height}`);
  const byId = Object.fromEntries(rig.things.map((t) => [t.id, t]));
  const out = [skin.backdrop(L.width)];
  // twin ropes (a loop between two things) curve to opposite sides
  const pair = new Set(rig.ropes.map((r) => r.from + '>' + r.to));
  for (const r of visibleRopes()) {
    const a = L.nodes[r.from], b = L.nodes[r.to];
    const looped = pair.has(r.to + '>' + r.from);
    const loop = looped ? (r.from < r.to ? -1 : 1) : 0;
    const cut = S.cutRopes.has(r.rope);
    const { x: mx, y: my } = badgeAt(a, b, byId[r.from].kind === 'hook', loop);
    const label = `Rope ${r.rope}: ${byId[r.from].name} to ${byId[r.to].name}`;
    out.push(`<g class="rope ${S.chosen === r.rope ? 'chosen' : ''} ${cut ? 'cut' : ''}" data-rope="${r.rope}" data-from="${r.from}" data-to="${r.to}" ${cuttable(r) ? `tabindex="0" role="button" aria-pressed="${S.chosen === r.rope}" aria-label="${skin.esc(label)}"` : ''}>
      <g class="line">${skin.rope(a, b, byId[r.from].kind === 'hook', loop)}</g>
      ${cuttable(r) ? `<line class="hit" x1="${a.x}" y1="${a.y}" x2="${b.x}" y2="${b.y}"/>` : ''}
      <g class="badge"><circle cx="${mx}" cy="${my}" r="14"/><text x="${mx}" y="${my + 5}" text-anchor="middle">${r.rope}</text></g></g>`);
  }
  for (const t of rig.things) {
    if (t.kind === 'hook') out.push(`<g class="hook">${skin.hook(L.nodes[t.id])}</g>`);
  }
  for (const t of rig.things) {
    if (t.kind === 'hook' || S.gone.has(t.id)) continue;
    const n = L.nodes[t.id];
    const cls = ['thing', S.called.has(t.id) ? 'called' : '', S.ghosts.has(t.id) && S.phase === 'done' ? 'ghosty found' : ''].join(' ');
    out.push(`<g class="${cls}" data-id="${t.id}" tabindex="0" role="button" aria-pressed="${S.called.has(t.id)}" aria-label="${skin.esc(t.name)}, object ${oidNum(t.id)}">
      <g class="body" style="transform-origin:${n.x}px ${n.y}px"><rect class="hit" x="${n.x - 46}" y="${n.y - 46}" width="92" height="92"/>${skin.thing(t.kind, n)}</g>
      <g class="tag">${skin.tag(n, '#' + oidNum(t.id), (S.ids[t.id] || '') + ' ' + t.name, tagSize(L))}</g></g>`);
  }
  svg.innerHTML = out.join('');
  bindScene();
  renderCopy();
}

function bindScene() {
  document.querySelectorAll('#scene .thing').forEach((el) => {
    const pick = (viaKey) => {
      if (S.phase !== 'call') return;
      const id = Number(el.dataset.id);
      S.called.has(id) ? S.called.delete(id) : S.called.add(id);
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
  return `Rope ${r.rope} runs from the ${from.name.toLowerCase()} down to the ${to.name.toLowerCase()}.`;
}

function renderCopy() {
  const rig = S.rig;
  $('#h1').textContent = rig.title;
  $('#lede').textContent = S.lesson || '';
  const r = rig.ropes.find((x) => x.rope === S.chosen);
  $('#ltitle').textContent = `Level ${S.level} · ${rig.title}`;
  if (S.phase === 'call' && r) {
    $('#ask').textContent = ropeSentence(r) + ' Which things will the chain remove?';
    $('#calln').textContent = S.called.size ? `${S.called.size} called. Tap a rope to cut a different one.` : 'Tap the things you think will fall. Tap a rope to pick another one to cut.';
  }
  const done = S.phase === 'done';
  $('#ask').hidden = done;
  $('#calln').hidden = done;
  const btn = $('#cut');
  btn.textContent = r ? `Cut rope ${r.rope}` : 'Cut';
  btn.hidden = !(S.phase === 'call' || S.phase === 'sending' || S.phase === 'answering');
  btn.disabled = S.phase !== 'call' || !r;
  $('#record').textContent = recordText();
}

function recordText() {
  const r = getRecord();
  return r.total ? `Your record on this device: ${r.right} of ${r.total} right over ${r.plays} ${r.plays === 1 ? 'cut' : 'cuts'}.` : 'Your record starts with your first cut.';
}

// ---- play

async function startLevel(n) {
  if (S.phase === 'hanging' || S.phase === 'sending' || S.phase === 'answering') return;
  showError('');
  setPhase('hanging');
  S.level = n;
  $('#result').hidden = true;
  $('#intro').hidden = true;
  $('#overlay').hidden = false;
  $('#spin').hidden = false;
  $('#overlayText').textContent = `Hanging level ${n} on ${NET.label}. This takes a few seconds, because it is a real transaction.`;
  document.querySelectorAll('[data-level]').forEach((b) => b.setAttribute('aria-current', String(Number(b.dataset.level) === n)));
  try {
    await api('/hang', { token: S.token, level: n });
    $('#overlayText').textContent = 'Reading the chain for the number of every object…';
    const rig = await evalJSON(`Rig("${S.token}")`);
    S.ids = await walkRig(S.token, rig);
    S.rig = rig;
    S.lesson = (S.titles[n] && S.titles[n].lesson) || '';
    S.called = new Set();
    S.gone = new Set();
    S.cutRopes = new Set();
    S.ghosts = new Set();
    S.chosen = nextRope(FEATURED[n]);
    $('#overlay').hidden = true;
    setPhase('call');
    $('#play').hidden = false;
    draw();
    $('#scene').classList.add('entrance');
    setTimeout(() => $('#scene').classList.remove('entrance'), 800);
  } catch (e) {
    setPhase('idle');
    $('#intro').hidden = false;
    if (S.rig) {
      $('#overlay').hidden = true;
      $('#play').hidden = false;
      $('#intro').hidden = true;
      setPhase('call');
    } else {
      idleScene();
    }
    showError(e.message || 'Something went wrong. Try again in a moment.');
  }
}

function nextRope(prefer) {
  const open = S.rig.ropes.filter(cuttable);
  if (!open.length) return null;
  const p = open.find((r) => r.rope === prefer);
  return (p || open[0]).rope;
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

async function cut() {
  if (S.phase !== 'call' || S.chosen === null) return;
  showError('');
  const rope = S.chosen;
  setPhase('sending');
  renderCopy();
  const before = standing();
  const calledNow = new Set(S.called);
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
    tx = await api('/cut', { token: S.token, rope });
  } catch (e) {
    stop = true;
    $('#wait').textContent = '';
    setPhase('call');
    renderCopy();
    showError(e.message);
    return;
  }
  stop = true;
  setPhase('answering');
  renderCopy();
  $('#wait').textContent = `Block ${fmt(tx.height)}. Asking the chain about each object…`;
  S.cutRopes.add(rope);
  let answers;
  try {
    answers = await Promise.all(before.map(async (id) => [id, await objectFound(S.ids[id])]));
  } catch (e) {
    setPhase('call');
    $('#wait').textContent = '';
    renderCopy();
    showError('The cut went through, but the test network did not answer our questions about it. Reload and look again.');
    return;
  }
  const goneNow = new Set(answers.filter(([, f]) => !f).map(([id]) => id));
  let fresh = S.rig;
  try {
    fresh = await evalJSON(`Rig("${S.token}")`);
  } catch {
    /* the answers above are the chain's; this only adds the ghost halo */
  }
  const ghosts = ghostSet(fresh, new Set([...S.gone, ...goneNow]));
  await animateAnswer(before, goneNow, answers);
  goneNow.forEach((id) => S.gone.add(id));
  S.ghosts = ghosts;
  S.rig.things.forEach((t) => (t.reached = (fresh.things.find((x) => x.id === t.id) || t).reached));
  finish({ before, calledNow, goneNow, tx, fresh, ghosts, rope });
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

function finish({ before, calledNow, goneNow, tx, fresh, ghosts }) {
  const sc = scoreCall(before, calledNow, goneNow);
  addToRecord(sc.right, sc.total);
  const sur = surprise(before, calledNow, goneNow, ghosts, hiddenSet(fresh));
  setPhase('done');
  $('#wait').textContent = '';
  $('#score').textContent = `Your call: ${sc.right} of ${sc.total} right`;
  const sp = $('#surprise');
  sp.hidden = !sur;
  sp.textContent = sur ? sur.text : '';
  $('#note').textContent = sur ? '' : plainNote(goneNow);
  const num = (id) => '#' + oidNum(id);
  const nf = before.filter((id) => goneNow.has(id)).map(num);
  const fd = before.filter((id) => !goneNow.has(id)).map(num);
  $('#lists').textContent = `Not found: ${nf.join(' ') || 'none'} · Found: ${fd.join(' ') || 'none'}`;
  $('#block').textContent = fmt(tx.height);
  const a = $('#tx');
  a.textContent = tx.hash.slice(0, 10) + '…';
  a.href = txLink(tx.hash);
  const d = deposit(tx.storageDelta);
  $('#bytes').textContent = d ? (d.back ? `The realm freed ${fmt(d.bytes)} bytes and the deposit of ${d.gnot} GNOT came back.` : `The realm now holds ${fmt(d.bytes)} more bytes.`) : '';
  $('#result').hidden = false;
  $('#cut').hidden = true;
  const left = S.rig.ropes.filter(cuttable);
  $('#again').hidden = !left.length;
  $('#record').textContent = recordText();
  draw();
  // keep the scene and the answer in view together on a phone
  $('#stage').scrollIntoView({ block: 'start', behavior: reduce() ? 'auto' : 'smooth' });
}

function anotherRope() {
  S.called = new Set();
  S.chosen = nextRope();
  setPhase('call');
  $('#result').hidden = true;
  draw();
}

function nextLevel() {
  startLevel(S.level >= 7 ? 1 : S.level + 1);
}

// ---- start

// before anything hangs: an empty rafter, so the stage is never a blank box
function idleScene() {
  const L = layout({ things: [{ id: 0, kind: 'hook' }, { id: 1, kind: 'hook' }], ropes: [] }, S.narrow);
  const svg = $('#scene');
  svg.setAttribute('viewBox', `0 0 ${L.width} ${S.narrow ? 380 : 330}`);
  svg.innerHTML = skin.backdrop(L.width) + Object.values(L.nodes).map((n) => skin.hook(n)).join('');
  $('#overlay').hidden = false;
  $('#spin').hidden = true;
  $('#overlayText').textContent = 'The rafters are empty. Hang level 1 and a real rigging goes up on the chain.';
}

function buildLevelNav(levels) {
  const nav = $('#levels');
  nav.innerHTML = '';
  for (let n = 1; n <= 7; n++) {
    const b = document.createElement('button');
    b.className = 'pill';
    b.dataset.level = String(n);
    b.setAttribute('aria-current', 'false');
    const t = S.titles[n];
    b.textContent = n === 7 ? 'Tonight' : String(n);
    b.title = t ? `Level ${n}: ${t.title}` : `Level ${n}`;
    b.setAttribute('aria-label', b.title);
    b.addEventListener('click', () => startLevel(n));
    nav.appendChild(b);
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
  $('#start').addEventListener('click', () => startLevel(1));
  $('#sourcelink').href = sourceLink('realm');
  $('#net').textContent = `on gno.land · ${NET.label}`;
  $('#record').textContent = recordText();
  try {
    const lv = await evalJSON('Levels()');
    lv.levels.forEach((l) => (S.titles[l.level] = l));
  } catch {
    /* the titles are a nicety; the game does not need them */
  }
  buildLevelNav();
  idleScene();
  const hash = Number((location.hash.match(/level=(\d)/) || [])[1]);
  if (hash >= 1 && hash <= 7) $('#start').textContent = `Hang level ${hash}`;
}

init();
