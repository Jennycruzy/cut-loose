// The screen-print look of the scene, as SVG strings. Every object is drawn
// twice: a gold layer a few pixels off register, then the inked shape on top.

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
export function rope(a, b, aIsHook, loop) {
  if (loop) {
    return `<path d="M${a.x} ${a.y} Q${(a.x + b.x) / 2 + loop * 34} ${(a.y + b.y) / 2} ${b.x} ${b.y}" fill="none" stroke="${GOLD}" stroke-width="4" stroke-linecap="round"/>`;
  }
  const y1 = a.y + (aIsHook ? 14 : 26);
  const y2 = b.y - 24;
  return `<line x1="${a.x}" y1="${y1}" x2="${b.x}" y2="${y2}" stroke="${INK}" stroke-width="4" stroke-linecap="round"/>`;
}

function shapeOf(kind, x, y, fill, ink) {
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
      return `<rect x="${x - 54}" y="${y - 25}" width="108" height="50" rx="10" fill="${fill}" ${st}/>` + (ink ? `<text x="${x}" y="${y + 9}" text-anchor="middle" font-family="Shrikhand,cursive" font-size="20" fill="#FBEBD2">Inn</text>` : '');
  }
}

export function thing(kind, n) {
  return `<g class="mis">${shapeOf(kind, n.x, n.y, GOLD, false)}</g>` + shapeOf(kind, n.x, n.y, COLOUR[kind] || COLOUR.sign, true);
}

// tag is the pill with the chain's own object number under a thing.
// fs is the font size in scene units; the page raises it on small screens so the
// tag is never under 12 px on the real display.
export function tag(n, label, title, fs = 14.5) {
  const k = fs / 14.5;
  const w = Math.round((label.length * 9 + 24) * k);
  const h = Math.round(26 * k);
  const x = n.x - w / 2;
  const y = n.y + 38;
  return `<title>${esc(title)}</title><rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${h / 2}"/><text x="${n.x}" y="${y + h * 0.69}" text-anchor="middle" font-family="Courier Prime,monospace" font-weight="700" font-size="${fs}">${esc(label)}</text>`;
}
