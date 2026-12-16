// The landing page: a looping replay of a real ghost-pair cut that was recorded
// on a chain. It is labelled as a replay, with its block and tx, and its links
// open the network the cut was recorded on.
import { NET, netOf, txLink, sourceLink } from './config.js';
import { evalJSON } from './chain.js';
import { strandedText } from './receipts.js';
import { layout } from './layout.js';
import * as skin from './skin.js';
import { esc } from './skin.js';

const $ = (s) => document.querySelector(s);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const reduce = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
const fmt = (n) => Number(n).toLocaleString('en-US');

const SHAPE = {
  things: [
    { id: 0, kind: 'hook', name: 'Rafter hook' },
    { id: 1, kind: 'barrel', name: 'Oak barrel' },
    { id: 2, kind: 'lantern', name: 'Twin lantern A' },
    { id: 3, kind: 'lantern', name: 'Twin lantern B' },
    { id: 4, kind: 'keg', name: 'Spare keg' },
  ],
  ropes: [
    { rope: 0, from: 0, to: 1, slot: 0 },
    { rope: 1, from: 1, to: 2, slot: 0 },
    { rope: 2, from: 2, to: 3, slot: 0 },
    { rope: 3, from: 3, to: 2, slot: 0 },
    { rope: 4, from: 1, to: 4, slot: 1 },
  ],
};

function render(L, st) {
  const by = Object.fromEntries(SHAPE.things.map((t) => [t.id, t]));
  const out = [skin.backdrop(L.width)];
  for (const r of SHAPE.ropes) {
    const a = L.nodes[r.from], b = L.nodes[r.to];
    const loop = r.rope === 2 ? -1 : r.rope === 3 ? 1 : 0;
    const cls = `rope ${st.chosen === r.rope ? 'chosen' : ''} ${st.cut === r.rope ? 'cut' : ''}`;
    out.push(`<g class="${cls}"><g class="line">${skin.rope(a, b, by[r.from].kind === 'hook', L.geo[r.rope].loop || loop, L.geo[r.rope])}</g></g>`);
  }
  for (const t of SHAPE.things) if (t.kind === 'hook') out.push(skin.hook(L.nodes[t.id]));
  for (const t of SHAPE.things) {
    if (t.kind === 'hook') continue;
    const n = L.nodes[t.id];
    const cls = ['thing', st.called.has(t.id) ? 'called' : '', st.found.has(t.id) ? 'found' : '', st.ghosty && (t.id === 2 || t.id === 3) ? 'ghosty' : ''].join(' ');
    out.push(`<g class="${cls}" aria-hidden="true"><g class="body" style="transform-origin:${n.x}px ${n.y}px">${skin.thing(t.kind, n)}</g><g class="tag">${skin.tag(n, `${t.kind} #${st.oids[t.id]}`, 'replay', st.fs, 12)}</g></g>`);
  }
  return out.join('');
}

// the lines of Cut, as they are in the realm source (data/cut.json is written by
// build/excerpt.mjs from that file); a gap between line numbers shows as a gap
async function codeCard() {
  const { lines } = await (await fetch('data/cut.json')).json();
  let html = '';
  lines.forEach((l, i) => {
    if (i && l.n - lines[i - 1].n > 1) html += '<span class="gap">⋮</span>\n';
    html += `<span class="ln">${l.n}</span>${esc(l.text.replace(/\t/g, '    '))}\n`;
  });
  $('#codelines').innerHTML = html;
  $('#codelink').href = sourceLink('realm') + '$source&file=cutloose.gno';
}

async function main() {
  $('#sourcelink').href = sourceLink('realm');
  $('#netname').textContent = NET.label;
  $('#net').textContent = `on gno.land · ${NET.label}`;
  codeCard().catch(() => {});
  evalJSON('Stranded()').then((j) => { const t = strandedText(j.pairs); if (t) { $('#stranded').textContent = t; $('#stranded').hidden = false; } }).catch(() => {});
  const data = await (await fetch('data/receipts.json')).json();
  const run = data.runs.find((r) => r.current);
  const recNet = netOf(run.network);
  const rule = run.rules.find((r) => r.id === 'ghost');
  const cut = rule.steps.find((s) => s.call === 'Cut');
  const oids = {};
  for (const t of SHAPE.things) if (rule.things[t.name]) oids[t.id] = rule.things[t.name].split(':')[1];
  const narrow = matchMedia('(max-width: 560px)').matches;
  const svg = $('#scene');
  let L = layout(SHAPE, narrow);
  svg.setAttribute('viewBox', `0 0 ${L.width} ${L.height}`);
  const cap = $('#replaycap');
  const label = (extra) => `Replay, not live: a real cut recorded on the ${recNet.label}, block ${fmt(cut.height)} · tx <a href="${txLink(cut.tx, recNet)}" target="_blank" rel="noopener">${cut.tx.slice(0, 8)}…</a>${extra ? ' · ' + extra : ''}`;
  const base = { chosen: null, cut: null, called: new Set(), found: new Set(), ghosty: false, oids };
  const fs = Math.round(Math.max(14.5, 13 / ((svg.getBoundingClientRect().width || L.width) / L.width)) * 10) / 10;
  L = layout(SHAPE, narrow, fs, 12);
  svg.setAttribute('viewBox', `0 0 ${L.width} ${L.height}`);
  const draw = (st) => { svg.innerHTML = render(L, { ...base, fs, ...st }); };
  if (reduce()) {
    draw({ cut: 1, found: new Set([1, 2, 3, 4]), ghosty: true });
    cap.innerHTML = label('the recorded answer: both twins are still found');
    return;
  }
  for (;;) {
    draw({});
    cap.innerHTML = label('someone calls: the twins fall');
    await sleep(1400);
    draw({ chosen: 1, called: new Set([2, 3]) });
    await sleep(1500);
    draw({ cut: 1, called: new Set([2, 3]) });
    for (const h of [cut.height - 2, cut.height - 1]) {
      cap.innerHTML = label(`block ${fmt(h)}, then the block that holds the cut`);
      await sleep(700);
    }
    cap.innerHTML = label(`block ${fmt(cut.height)}: the chain is asked about each object`);
    const found = new Set();
    for (const id of [1, 2, 3, 4]) {
      found.add(id);
      draw({ cut: 1, called: new Set([2, 3].filter((x) => !found.has(x))), found: new Set(found) });
      await sleep(550);
    }
    draw({ cut: 1, found, ghosty: true });
    cap.innerHTML = label('the chain kept both twins: each is still found');
    await sleep(4200);
  }
}
main();
