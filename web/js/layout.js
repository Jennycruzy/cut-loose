// Puts a rigging on a page. Pure functions: a shape in, coordinates and boxes
// out. Hooks hang from the rafter at the top; each thing sits one row below the
// first thing that holds it. A loop (the ghost pair) puts its second twin one
// row below the first. Everything that is drawn has a box here, so a test can
// check that no thing, tag or rope number covers another.

export const ROW = 160;
export const FIRST = 180;
export const HOOK_Y = 46;
export const TAG_DROP = 44; // a tag's top edge sits this far below a thing's centre
export const BADGE_R = 14;
export const SELECT_PAD = 6; // how far the gold layer moves out when a thing is called

// half width, and how far the drawing reaches above and below the centre
const SIZE = {
  lantern: { hw: 22, up: 25, down: 25 },
  barrel: { hw: 31, up: 35, down: 35 },
  keg: { hw: 25, up: 23, down: 23 },
  chandelier: { hw: 34, up: 30, down: 40 },
  bell: { hw: 26, up: 26, down: 34 },
  sign: { hw: 54, up: 25, down: 25 },
  hook: { hw: 8, up: 4, down: 18 },
};
const sizeOf = (kind) => SIZE[kind] || SIZE.sign;

// tag text size in scene units (14.5 is the base), and the tag box for a label
export function tagBox(n, labelLength = 4, fs = 14.5) {
  const k = fs / 14.5;
  const w = Math.round((labelLength * 9 + 24) * k);
  const h = Math.round(26 * k);
  return { x: n.x - w / 2, y: n.y + TAG_DROP, w, h };
}

// Where a rope runs and where its number sits. The number goes on the clear
// stretch between the tag of the thing above and the top of the thing below.
export function ropeGeometry(a, b, aKind, bKind, loop, fs = 14.5, ll = 5) {
  const fromHook = aKind === 'hook';
  const sy = a.y + (fromHook ? 14 : 26);
  const ey = b.y - 24;
  // the clear stretch lies between the upper thing's tag and the lower thing's top,
  // whichever way the rope runs
  const up = b.y < a.y ? b : a, upKind = b.y < a.y ? bKind : aKind;
  const low = b.y < a.y ? a : b, lowKind = b.y < a.y ? aKind : bKind;
  const tb = tagBox(up, ll, fs);
  const clearTop = upKind === 'hook' ? up.y + 14 + BADGE_R + 4 : tb.y + tb.h + BADGE_R + 4;
  const clearBot = low.y - sizeOf(lowKind).up - SELECT_PAD - BADGE_R - 2;
  const y = clearBot >= clearTop ? (clearTop + clearBot) / 2 : (up.y + low.y) / 2;
  if (loop) {
    // a curve out and back: the y of a point at t is a.y + (b.y - a.y) * t
    const bend = 40;
    const cx = (a.x + b.x) / 2 + loop * bend;
    const t = Math.max(0.05, Math.min(0.95, (y - a.y) / (b.y - a.y || 1)));
    const x = (1 - t) * (1 - t) * a.x + 2 * (1 - t) * t * cx + t * t * b.x;
    return { loop, cx, cy: (a.y + b.y) / 2, sy: a.y, ey: b.y, badge: { x: Math.round(x), y: Math.round(a.y + (b.y - a.y) * t) } };
  }
  const t = ey === sy ? 0.5 : Math.max(0, Math.min(1, (y - sy) / (ey - sy)));
  return { loop: 0, sy, ey, badge: { x: Math.round(a.x + (b.x - a.x) * t), y: Math.round(y) } };
}

// layout returns {width, height, nodes: {id: {x, y, depth}}, badges: {rope: {x, y}}}.
// `narrow` is the phone layout: a narrower scene, so the same scale shows bigger.
// `fs` is the tag text size, which the page raises on small screens.
export function layout(shape, narrow = false, fs = 14.5, ll = 5) {
  const k = fs / 14.5;
  const hooks = shape.things.filter((t) => t.kind === 'hook');
  const depth = new Map();
  hooks.forEach((h) => depth.set(h.id, 0));
  const parents = new Map();
  for (const r of shape.ropes) {
    if (!parents.has(r.to)) parents.set(r.to, []);
    parents.get(r.to).push(r.from);
  }
  // breadth-first from the hooks: the shortest way down is the row
  let frontier = hooks.map((h) => h.id);
  while (frontier.length) {
    const next = [];
    for (const id of frontier) {
      for (const r of shape.ropes) {
        if (r.from === id && !depth.has(r.to)) {
          depth.set(r.to, depth.get(id) + 1);
          next.push(r.to);
        }
      }
    }
    frontier = next;
  }
  const maxDepth = Math.max(0, ...depth.values());
  const rowSizes = [];
  for (let d = 1; d <= maxDepth; d++) rowSizes.push(shape.things.filter((t) => depth.get(t.id) === d).length);
  const tagW = tagBox({ x: 0, y: 0 }, ll, fs).w;
  const margin = Math.max(narrow ? 62 : 92, Math.ceil(tagW / 2) + 8);
  // wide enough that the widest row keeps its tags apart (a thing is 70 wide, a tag a little more)
  const gap = Math.max(96, tagBox({ x: 0, y: 0 }, ll, fs).w + 12);
  const base = narrow ? 360 : 600;
  const width = Math.max(base, Math.max(1, ...rowSizes, hooks.length) > 1 ? (Math.max(...rowSizes, hooks.length) - 1) * gap + 2 * margin : 0);
  const nodes = {};
  hooks.forEach((h, i) => {
    nodes[h.id] = { x: Math.round((width * (i + 1)) / (hooks.length + 1)), y: HOOK_Y, depth: 0 };
  });
  for (let d = 1; d <= maxDepth; d++) {
    const ids = shape.things.filter((t) => depth.get(t.id) === d).map((t) => t.id);
    // order a row by where its holders hang, so ropes cross as little as possible
    const bary = (id) => {
      const ps = (parents.get(id) || []).filter((p) => nodes[p]);
      return ps.length ? ps.reduce((s, p) => s + nodes[p].x, 0) / ps.length : width / 2;
    };
    ids.sort((a, b) => bary(a) - bary(b) || a - b);
    const span = width - 2 * margin;
    ids.forEach((id, i) => {
      const x = ids.length === 1 ? Math.max(margin, Math.min(width - margin, bary(id))) : margin + (span * i) / (ids.length - 1);
      nodes[id] = { x: Math.round(x), y: FIRST + (d - 1) * ROW, depth: d };
    });
  }
  // rope numbers
  const kind = Object.fromEntries(shape.things.map((t) => [t.id, t.kind]));
  const pair = new Set(shape.ropes.map((r) => r.from + '>' + r.to));
  const badges = {};
  const geo = {};
  for (const r of shape.ropes) {
    const looped = pair.has(r.to + '>' + r.from);
    const loop = looped ? (r.from < r.to ? -1 : 1) : 0;
    geo[r.rope] = ropeGeometry(nodes[r.from], nodes[r.to], kind[r.from], kind[r.to], loop, fs, ll);
    badges[r.rope] = geo[r.rope].badge;
  }
  const bottom = Math.max(HOOK_Y + 70, ...Object.values(nodes).filter((n) => n.depth).map((n) => tagBox(n, ll, fs).y + tagBox(n, ll, fs).h));
  return { width, height: Math.round(bottom + 16), nodes, badges, geo };
}

// Every box that is drawn, for the overlap test: things (with the gold layer
// moved out), their tags, and the rope numbers.
export function boxes(shape, L, fs = 14.5, ll = 5) {
  const out = [];
  for (const t of shape.things) {
    if (t.kind === 'hook') continue;
    const n = L.nodes[t.id];
    const s = sizeOf(t.kind);
    out.push({ kind: 'thing', id: t.id, x: n.x - s.hw - SELECT_PAD, y: n.y - s.up, w: 2 * s.hw + 2 * SELECT_PAD, h: s.up + s.down + SELECT_PAD });
    const tb = tagBox(n, ll, fs);
    out.push({ kind: 'tag', id: t.id, x: tb.x, y: tb.y, w: tb.w, h: tb.h });
  }
  for (const r of shape.ropes) {
    const b = L.badges[r.rope];
    out.push({ kind: 'badge', id: r.rope, x: b.x - BADGE_R, y: b.y - BADGE_R, w: 2 * BADGE_R, h: 2 * BADGE_R });
  }
  return out;
}

export const overlap = (a, b) => a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
