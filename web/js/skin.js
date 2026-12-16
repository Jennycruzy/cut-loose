// The screen-print look of the scene, as SVG strings. Every object is drawn
// twice: a gold layer a few pixels off register, then the inked shape on top.

import { tagBox, PLACE_LABEL, CONTAINER_HW, CONTAINER_UP, CONTAINER_DOWN, TAG_DROP } from './layout.js';

const INK = '#2A0E0A';
const GOLD = '#F4C14E';
const COLOUR = { lantern: '#E75A26', barrel: '#6E181A', keg: '#C4561F', sign: '#2A0E0A', chandelier: '#6E181A', bell: '#C4561F' };

export const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

export function backdrop(width) {
  return `<rect x="0" y="12" width="${width}" height="30" fill="#6E181A"/><path d="M0 42h${width}" stroke="${INK}" stroke-width="4"/>`;
}

export function hook(n) {
  return `<path d="M${n.x} 42v8a7 7 0 1 0 7 7" fill="none" stroke="${INK}" stroke-width="5" stroke-linecap="round"/>`;
}

// rope draws a rope between two nodes. `loop` is -1 or 1 for the twin ropes
// that curve out and back.
export function rope(a, b, aIsHook, loop, geo) {
  if (loop) {
    return `<path d="M${a.x} ${a.y} Q${geo.cx} ${geo.cy} ${b.x} ${b.y}" fill="none" stroke="${GOLD}" stroke-width="4" stroke-linecap="round"/>`;
  }
  const y1 = a.y + (aIsHook ? 14 : 26);
  const y2 = b.y - 24;
  return `<line x1="${a.x}" y1="${y1}" x2="${b.x}" y2="${y2}" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
}

function shapeOf(kind, x, y, fill, ink, name) {
  const st = ink ? `stroke="${INK}" stroke-width="3"` : '';
  switch (kind) {
    case 'lantern':
      return `<path d="M${x - 15} ${y - 25}h30l7 11v28l-7 11h-30l-7-11v-28z" fill="${fill}" ${st}/>` + (ink ? `<rect x="${x - 9}" y="${y - 12}" width="18" height="26" rx="5" fill="${GOLD}"/>` : '');
    case 'barrel':
      return `<ellipse cx="${x}" cy="${y}" rx="31" ry="35" fill="${fill}" ${st}/>` + (ink ? `<path d="M${x - 30} ${y - 11}h60M${x - 30} ${y + 11}h60" ${st} fill="none"/>` : '');
    case 'keg':
      return `<rect x="${x - 25}" y="${y - 23}" width="50" height="46" rx="12" fill="${fill}" ${st}/>`;
    case 'chandelier':
      return `<path d="M${x - 34} ${y + 6}a34 34 0 0 0 68 0z" fill="${fill}" ${st}/>` + (ink ? `<path d="M${x - 20} ${y + 2}v-18M${x} ${y + 2}v-24M${x + 20} ${y + 2}v-18" stroke="${GOLD}" stroke-width="6" stroke-linecap="round"/>` : '');
    case 'bell':
      return `<path d="M${x - 26} ${y + 24}c4-8 6-16 6-30a20 20 0 0 1 40 0c0 14 2 22 6 30z" fill="${fill}" ${st} transform="translate(-0 0)"/>` + (ink ? `<circle cx="${x}" cy="${y + 28}" r="6" fill="${GOLD}" ${st}/>` : '');
    default:
      return `<rect x="${x - 54}" y="${y - 25}" width="108" height="50" rx="10" fill="${fill}" ${st}/>` + (ink ? `<text x="${x}" y="${y + 9}" text-anchor="middle" font-family="Shrikhand,cursive" font-size="${signSize(name)}" fill="#FBEBD2">${esc(signWord(name))}</text>` : '');
  }
}

// a sign shows the first word of its name: Inn, Big, Painted
const signWord = (name) => String(name || 'Inn').split(' ')[0];
const signSize = (name) => (signWord(name).length > 6 ? 15 : 20);

export function thing(kind, n, name) {
  return `<g class="mis">${shapeOf(kind, n.x, n.y, GOLD, false, name)}</g>` + shapeOf(kind, n.x, n.y, COLOUR[kind] || COLOUR.sign, true, name);
}

// tag is the pill with the chain's own object number under a thing.
// fs is the font size in scene units; the page raises it on small screens so the
// tag is never under 12 px on the real display.
export function tag(n, label, title, fs = 14.5, ll = label.length) {
  const t = tagBox(n, ll, fs);
  return `<title>${esc(title)}</title><rect x="${t.x}" y="${t.y}" width="${t.w}" height="${t.h}" rx="${t.h / 2}"/><text x="${n.x}" y="${t.y + t.h * 0.69}" text-anchor="middle" font-family="Courier Prime,monospace" font-weight="700" font-size="${fs}">${esc(label)}</text>`;
}

// the mark after an answer, on the tag's top right corner: a green tick when the call was right
// (called, and it fell), a red cross when it was wrong (called, and it stayed), a grey ring when the
// thing fell and was not called. `kind` is 'right', 'wrong' or 'missed' (true and false mean the first two).
export function mark(n, kind, ll = 5, fs = 14.5) {
  const k = kind === true ? 'right' : kind === false ? 'wrong' : kind;
  const t = tagBox(n, ll, fs);
  const r = Math.round(10 * Math.max(1, fs / 14.5));
  const cx = t.x + t.w - 8, cy = t.y + 1; // inside the tag's right edge, so the scene's margin holds it
  const g = r * 0.42;
  const sym = k === 'right'
    ? `<path d="M${cx - g} ${cy + 0.5} l${g * 0.8} ${g * 0.9} l${g * 1.5} -${g * 1.8}" fill="none" stroke="${INK}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>`
    : k === 'wrong'
      ? `<path d="M${cx - g} ${cy - g}l${2 * g} ${2 * g}M${cx + g} ${cy - g}l-${2 * g} ${2 * g}" fill="none" stroke="#FBEBD2" stroke-width="3" stroke-linecap="round"/>`
      : `<circle cx="${cx}" cy="${cy}" r="${g * 1.2}" fill="none" stroke="${INK}" stroke-width="2.5"/>`;
  const fill = k === 'right' ? '#9FD6B8' : k === 'wrong' ? '#6E181A' : '#D8CDBB';
  const words = k === 'right' ? 'You called this right: it fell' : k === 'wrong' ? 'You called this wrong: it stayed' : 'It fell and you did not call it';
  return `<g class="callmark ${k}"><title>${words}</title><circle cx="${cx}" cy="${cy}" r="${r}" fill="${fill}" stroke="${INK}" stroke-width="2.5"/>${sym}</g>`;
}

// ---- the places that keep things without a rope, drawn on the wall

function placeShape(where, x, y, fill, ink) {
  const st = ink ? `stroke="${INK}" stroke-width="3"` : '';
  switch (where) {
    case 'ledger': // a slice: a board with a list
      return `<rect x="${x - 30}" y="${y - 26}" width="60" height="50" rx="7" fill="${fill}" ${st}/>` + (ink ? `<path d="M${x - 18} ${y - 12}h36M${x - 18} ${y}h36M${x - 18} ${y + 12}h24" stroke="${INK}" stroke-width="3" stroke-linecap="round"/><rect x="${x - 30}" y="${y - 26}" width="9" height="50" rx="4" fill="#6E181A" ${st}/>` : '');
    case 'pocket': // an avl tree: a satchel
      return `<path d="M${x - 26} ${y - 6}h52v30a10 10 0 0 1-10 10h-32a10 10 0 0 1-10-10z" fill="${fill}" ${st}/>` + (ink ? `<path d="M${x - 26} ${y - 6}h52l-5 16q-21 9-42 0z" fill="#6E181A" ${st}/><path d="M${x - 14} ${y - 6}q14 -26 28 0" fill="none" stroke="${INK}" stroke-width="4" stroke-linecap="round"/><circle cx="${x}" cy="${y + 14}" r="4" fill="${GOLD}" ${st}/>` : '');
    default: { // a map: a key ring with keys
      const key = (dx, len) => `<rect x="${x + dx - 4.5}" y="${y + 6}" width="9" height="${len}" rx="3" fill="${ink ? '#C4561F' : fill}" ${st}/>` + (ink ? `<path d="M${x + dx + 4.5} ${y + 6 + len - 8}h7M${x + dx + 4.5} ${y + 6 + len - 3}h5" stroke="${INK}" stroke-width="3" stroke-linecap="round"/>` : '');
      return `<circle cx="${x}" cy="${y - 8}" r="17" fill="none" stroke="${ink ? INK : fill}" stroke-width="${ink ? 7 : 9}"/>` + (ink ? `<circle cx="${x}" cy="${y - 8}" r="17" fill="none" stroke="${GOLD}" stroke-width="2.5"/>` : '') + key(-15, 19) + key(0, 22) + key(15, 19);
    }
  }
}

// place draws a ledger, a pocket or a key ring hung on the rafter, with its label
export function place(where, n, fs, ll) {
  const label = PLACE_LABEL[where] || where;
  const ln = { x: n.x, y: n.y - TAG_DROP + CONTAINER_DOWN + 8 };
  return `<g class="place place-${where}" data-where="${where}"><path d="M${n.x} 42V${n.y - CONTAINER_UP + 2}" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`
    + `<g class="body"><g class="mis">${placeShape(where, n.x, n.y, GOLD, false)}</g>${placeShape(where, n.x, n.y, where === 'pocket' ? '#C4561F' : where === 'ledger' ? '#FBEBD2' : GOLD, true)}</g>`
    + `<g class="ptag">${tag(ln, label, `The ${label}: it holds things without a rope`, fs, label.length)}</g></g>`;
}

// threads are the dotted gold lines from a place to each thing it holds
export function thread(t) {
  if (t.c) return `<path class="thread" data-thing="${t.thing}" d="M${t.x1} ${t.y1} C${t.c[0]} ${t.c[1]} ${t.c[2]} ${t.c[3]} ${t.x2} ${t.y2}" fill="none"/>`;
  if (t.cx !== undefined) return `<path class="thread" data-thing="${t.thing}" d="M${t.x1} ${t.y1} Q${t.cx} ${t.cy} ${t.x2} ${t.y2}" fill="none"/>`;
  return `<line class="thread" data-thing="${t.thing}" x1="${t.x1}" y1="${t.y1}" x2="${t.x2}" y2="${t.y2}"/>`;
}

// the floor along the bottom of the scene, where fallen things end up
export function floor(L) {
  return `<rect class="floor" x="0" y="${L.floorTop}" width="${L.width}" height="12" fill="#6E181A"/><path d="M0 ${L.floorTop + 12}h${L.width}" stroke="${INK}" stroke-width="4"/>`;
}
