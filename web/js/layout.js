// Puts a rigging on a page. Pure functions: a shape in, coordinates and boxes
// out. Hooks hang from the rafter at the top; each thing sits one row below the
// first thing that holds it. A loop (the ghost pair) puts its second twin one
// row below the first. Everything that is drawn has a box here, so a test can
// check that no thing, tag or rope number covers another.

export const ROW = 180;
export const FIRST = 180;
export const HIDDEN_DROP = 70; // the rafter row sinks this much when a rigging has places that hold things
export const CONTAINER_Y = 100; // centre of a place that holds things (a ledger, a pocket, a key ring)
export const CONTAINER_HW = 32;
export const CONTAINER_UP = 28;
export const CONTAINER_DOWN = 26;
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
// A thread is a straight line unless it would run through a tag or a thing; then it bends
// the least that clears them (a quadratic curve with its middle pushed sideways).
function bendClear(th, shape, nodes, kind, ll, fs, width) {
  const boxes = [];
  for (const t of shape.things) {
    if (t.kind === 'hook' || !nodes[t.id]) continue;
    const tb = tagBox(nodes[t.id], ll, fs);
    boxes.push({ x0: tb.x - 6, x1: tb.x + tb.w + 6, y0: tb.y - 6, y1: tb.y + tb.h + 6 });
    if (t.id !== th.thing) {
      const n = nodes[t.id];
      boxes.push({ x0: n.x - 34, x1: n.x + 34, y0: n.y - 34, y1: n.y + 34 });
    }
  }
  const at = (u, cx, cy) => ({
    x: (1 - u) * (1 - u) * th.x1 + 2 * (1 - u) * u * cx + u * u * th.x2,
    y: (1 - u) * (1 - u) * th.y1 + 2 * (1 - u) * u * cy + u * u * th.y2,
  });
  const clear = (cx, cy) => {
    for (let k = 1; k < 28; k++) {
      const p = at(k / 28, cx, cy);
      if (p.x < 8 || p.x > width - 8) return false;
      if (boxes.some((b) => p.x > b.x0 && p.x < b.x1 && p.y > b.y0 && p.y < b.y1)) return false;
    }
    return true;
  };
  const mx = (th.x1 + th.x2) / 2, my = (th.y1 + th.y2) / 2;
  if (clear(mx, my)) return th;
  for (const d of [40, 80, 120, 160, 220, 300, 400, 520, 700]) {
    for (const dy of [0, -80, 80, -160, 160, -260, 260, 360]) {
      for (const sign of [1, -1]) {
        if (clear(mx + sign * d, my + dy)) return { ...th, cx: Math.round(mx + sign * d), cy: Math.round(my + dy) };
      }
    }
  }
  // no single bend clears them: a curve with two bends, steered round each side of the rows
  const cubicClear = (c) => {
    for (let k = 1; k < 28; k++) {
      const u = k / 28, v = 1 - u;
      const x = v * v * v * th.x1 + 3 * v * v * u * c[0] + 3 * v * u * u * c[2] + u * u * u * th.x2;
      const y = v * v * v * th.y1 + 3 * v * v * u * c[1] + 3 * v * u * u * c[3] + u * u * u * th.y2;
      if (x < 8 || x > width - 8) return false;
      if (boxes.some((b) => x > b.x0 && x < b.x1 && y > b.y0 && y < b.y1)) return false;
    }
    return true;
  };
  for (const s1 of [0, 120, 240, 360, 480]) {
    for (const s2 of [-360, -240, -120, 0, 120, 240, 360]) {
      for (const dy of [60, 160, 260]) {
        const c = [th.x1 + s1, th.y1 + dy, th.x2 + s2, th.y2 - dy];
        if (cubicClear(c)) return { ...th, c: c.map(Math.round) };
      }
    }
  }
  return th;
}

export function tagBox(n, labelLength = 4, fs = 14.5) {
  const k = fs / 14.5;
  const w = Math.round((labelLength * 9 + 24) * k);
  const h = Math.round(26 * k);
  return { x: n.x - w / 2, y: n.y + TAG_DROP, w, h };
}

// Where a rope runs and where its number sits. The number goes on the clear
// stretch between the tag of the thing above and the top of the thing below.
export function ropeGeometry(a, b, aKind, bKind, loop, fs = 14.5, ll = 5, hasPlaces = false) {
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
  // under a row of places the number sits low on the rope, below their labels
  const lowest = hasPlaces && upKind === 'hook';
  const y = clearBot >= clearTop ? (lowest ? clearBot - 4 : (clearTop + clearBot) / 2) : (up.y + low.y) / 2;
  if (loop) {
    // a curve out and back: the y of a point at t is a.y + (b.y - a.y) * t
    const bend = 40;
    const cx = (a.x + b.x) / 2 + loop * bend;
    const t = Math.max(0.05, Math.min(0.95, (y - a.y) / (b.y - a.y || 1)));
    const x = (1 - t) * (1 - t) * a.x + 2 * (1 - t) * t * cx + t * t * b.x;
    return { loop, cx, cy: (a.y + b.y) / 2, sy: a.y, ey: b.y, badge: { x: Math.round(x), y: Math.round(a.y + (b.y - a.y) * t) } };
  }
  const t = ey === sy ? 0.5 : Math.max(0, Math.min(1, (y - sy) / (ey - sy)));
  return { loop: 0, sy, ey, range: [Math.min(up.y + 8, sy), Math.max(low.y - 8, ey)], badge: { x: Math.round(a.x + (b.x - a.x) * t), y: Math.round(y) } };
}

// The places in a rigging that keep things without a rope, in the order the
// realm lists them. Several holds in one place share one drawing.
export function places(shape) {
  const out = [];
  for (const h of shape.hidden || []) if (!out.includes(h.where)) out.push(h.where);
  return out;
}
export const placeId = (where) => 'c:' + where;

// Where fallen things go: a row along the floor, wrapping when it is full.
// `count` is how many; ids are placed left to right in the order given.
export function floorSlots(L, ids, fs = 14.5, ll = 5) {
  const t = tagBox({ x: 0, y: 0 }, ll, fs);
  const cap = Math.max(1, Math.floor((L.width - 16) / (t.w + 10)));
  const out = {};
  ids.forEach((id, i) => {
    const row = Math.floor(i / cap);
    const inRow = Math.min(cap, ids.length - row * cap);
    const col = i - row * cap;
    const x = L.width / 2 + (col - (inRow - 1) / 2) * (t.w + 10);
    out[id] = { x: Math.round(x), y: L.floorTop + 22 + row * (t.h + 10) - TAG_DROP };
  });
  return out;
}
export const floorHeight = (width, count, fs = 14.5, ll = 5) => {
  const t = tagBox({ x: 0, y: 0 }, ll, fs);
  const cap = Math.max(1, Math.floor((width - 16) / (t.w + 10)));
  return Math.ceil(count / cap) * (t.h + 10) + 30;
};

// layout returns {width, height, floorTop, nodes: {id: {x, y, depth}}, badges: {rope: {x, y}},
// geo, threads}. `narrow` is the phone layout: a narrower scene, so the same scale shows bigger.
// `fs` is the tag text size, which the page raises on small screens. `ll` is the longest tag label.
// Places that hold things hang on the rafter row beside the hooks; a dotted thread runs from
// each to every thing it holds. A floor band at the bottom is kept for the things that fall.
export function layout(shape, narrow = false, fs = 14.5, ll = 5, fallen = null) {
  const k = fs / 14.5;
  const hooks = shape.things.filter((t) => t.kind === 'hook');
  const wheres = places(shape);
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
  // a rope that would run sideways or upward (to a thing reached sooner by another way) pushes its
  // thing down a row, so every rope runs downward; only the loop of a ghost pair goes back up
  const reaches = (from, to, seen = new Set()) => {
    if (from === to) return true;
    if (seen.has(from)) return false;
    seen.add(from);
    return shape.ropes.some((r) => r.from === from && reaches(r.to, to, seen));
  };
  for (let pass = 0; pass < 12; pass++) {
    let moved = false;
    for (const r of shape.ropes) {
      if (depth.has(r.from) && depth.has(r.to) && depth.get(r.to) <= depth.get(r.from) && !reaches(r.to, r.from)) {
        depth.set(r.to, depth.get(r.from) + 1);
        moved = true;
      }
    }
    if (!moved) break;
  }
  const maxDepth = Math.max(0, ...depth.values());
  const rowSizes = [];
  for (let d = 1; d <= maxDepth; d++) rowSizes.push(shape.things.filter((t) => depth.get(t.id) === d).length);
  const tagW = tagBox({ x: 0, y: 0 }, ll, fs).w;
  const margin = Math.max(narrow ? 62 : 92, Math.ceil(tagW / 2) + 22); // room for the mark that sits on a tag corner
  // wide enough that the widest row keeps its tags apart (a thing is 70 wide, a tag a little more)
  const gap = Math.max(96, tagW + 12);
  const base = narrow ? 360 : 600;
  const top = hooks.length + wheres.length;
  const widest = Math.max(1, ...rowSizes);
  const width = Math.max(base, widest > 1 ? (widest - 1) * gap + 2 * margin : 0, top > 1 ? (top + 1) * Math.max(80, CONTAINER_HW * 2 + 20) : 0);
  const nodes = {};
  // the rafter row: the first place on the left, the hooks, then any other places on the right
  const rafter = [...wheres.slice(0, 1).map(placeId), ...hooks.map((h) => h.id), ...wheres.slice(1).map(placeId)];
  rafter.forEach((id, i) => {
    const hook = typeof id === 'number';
    if (!hook) return; // a place is set after the rigging, where no rope runs
    nodes[id] = { x: Math.round((width * (i + 1)) / (rafter.length + 1)), y: hook ? HOOK_Y : CONTAINER_Y, depth: 0, place: !hook };
  });
  const first = FIRST + (wheres.length ? HIDDEN_DROP : 0);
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
      nodes[id] = { x: Math.round(x), y: first + (d - 1) * ROW, depth: d };
    });
  }
  // a place keeps its own spot on the wall: the one furthest from every rope that runs down from a hook
  wheres.forEach((where, k) => {
    const taken = wheres.slice(0, k).map((w) => nodes[placeId(w)].x);
    const band = [CONTAINER_Y - CONTAINER_UP - 8, CONTAINER_Y + 70];
    // what a place may not touch, nearest first: a hook (with the start of its rope), a rope on its way
    // down, another place. `parts` gives each distance so a spot can be required to clear all of them.
    const clearAt = (x, parts = null) => {
      let c = Infinity;
      let rope = Infinity, hook = Infinity, other = Infinity;
      for (const r of shape.ropes) {
        const a = nodes[r.from], b = nodes[r.to];
        if (!a || !b || a.depth !== 0 || a.place || !hooks.some((h) => h.id === r.from)) continue;
        for (let y = band[0]; y <= band[1]; y += 8) {
          const t = (y - a.y) / (b.y - a.y || 1);
          const d = Math.abs(x - (a.x + (b.x - a.x) * t));
          c = Math.min(c, d);
          rope = Math.min(rope, d);
        }
      }
      for (const h of hooks) { c = Math.min(c, Math.abs(x - nodes[h.id].x) + 20); hook = Math.min(hook, Math.abs(x - nodes[h.id].x)); }
      for (const x2 of taken) { c = Math.min(c, Math.abs(x - x2) / 1.5); other = Math.min(other, Math.abs(x - x2)); }
      if (parts) Object.assign(parts, { rope, hook, other });
      return c;
    };
    let best = null;
    const half = Math.max(CONTAINER_HW, tagBox({ x: 0, y: 0 }, (PLACE_LABEL[where] || where).length, fs).w / 2) + 8;
    const lo = half, hi = width - half;
    // a spot must clear every hook and the first stretch of its rope by the width of the place and the
    // hook's own drawing, and any other place; among those the one furthest from the ropes wins. Only
    // when no spot does (a narrow scene) does the nearest miss win.
    const need = { hook: half + 18 + 6, rope: CONTAINER_HW + 6, other: 2 * CONTAINER_HW + 10 };
    for (const level of [3, 2, 1, 0]) {
      for (let x = lo; x <= hi; x += 6) {
        const parts = {};
        const c = clearAt(x, parts);
        const ok = parts.hook >= need.hook && (level < 3 || parts.rope >= need.rope) && (level < 2 || parts.other >= need.other);
        if (level === 3 ? ok : level === 2 ? ok : level === 1 ? parts.hook >= need.hook : true) {
          if (!best || c > best.c + 0.5) best = { x, c };
        }
      }
      if (best) break;
    }
    nodes[placeId(where)] = { x: Math.round(best.x), y: CONTAINER_Y, depth: 0, place: true };
  });
  // rope numbers: each goes on its rope, in the first spot along it that no thing, tag, place or
  // other number covers
  const kind = Object.fromEntries(shape.things.map((t) => [t.id, t.kind]));
  const solid = [];
  for (const t of shape.things) {
    if (t.kind === 'hook') continue;
    const n = nodes[t.id], sz = sizeOf(t.kind);
    solid.push({ x: n.x - sz.hw - SELECT_PAD, y: n.y - sz.up, w: 2 * sz.hw + 2 * SELECT_PAD, h: sz.up + sz.down + SELECT_PAD });
    const tb = tagBox(n, ll, fs);
    solid.push({ x: tb.x, y: tb.y, w: tb.w, h: tb.h });
  }
  for (const where of wheres) {
    const n = nodes[placeId(where)];
    solid.push({ x: n.x - CONTAINER_HW, y: n.y - CONTAINER_UP, w: 2 * CONTAINER_HW, h: CONTAINER_UP + CONTAINER_DOWN });
    const lb = tagBox({ x: n.x, y: n.y - TAG_DROP + CONTAINER_DOWN + 8 }, (PLACE_LABEL[where] || where).length, fs);
    solid.push({ x: lb.x, y: lb.y, w: lb.w, h: lb.h });
  }
  const pair = new Set(shape.ropes.map((r) => r.from + '>' + r.to));
  const badges = {};
  const geo = {};
  const free = (p) => {
    const box = { x: p.x - BADGE_R, y: p.y - BADGE_R, w: 2 * BADGE_R, h: 2 * BADGE_R };
    return !solid.some((o) => overlap(o, box));
  };
  const boxOf = (p) => ({ x: p.x - BADGE_R, y: p.y - BADGE_R, w: 2 * BADGE_R, h: 2 * BADGE_R });
  const mine = {}; // rope -> its badge box in `solid`
  const spotsOf = {}; // rope -> every place along it a number could go, nearest the clear stretch first
  const spotsFor = (r, g, a, b, loop) => {
    const spots = [];
    if (loop) {
      for (let t = 0.06; t <= 0.94; t += 0.02) {
        const x = (1 - t) * (1 - t) * a.x + 2 * (1 - t) * t * g.cx + t * t * b.x;
        spots.push({ x: Math.round(x), y: Math.round(a.y + (b.y - a.y) * t) });
      }
    } else if (a.y === b.y) {
      for (let t = 0.05; t <= 0.95; t += 0.05) spots.push({ x: Math.round(a.x + (b.x - a.x) * t), y: Math.round(g.sy + (g.ey - g.sy) * t) });
    } else {
      for (let y = g.range[0]; y <= g.range[1]; y += 4) {
        const t = (y - g.sy) / (g.ey - g.sy || 1);
        spots.push({ x: Math.round(a.x + (b.x - a.x) * t), y: Math.round(y) });
      }
      const top = Math.min(a.y, b.y), bottom = Math.max(a.y, b.y);
      for (let y = top + 6; y <= bottom - 6; y += 3) {
        const t = (y - a.y) / (b.y - a.y);
        spots.push({ x: Math.round(a.x + (b.x - a.x) * t), y: Math.round(y) });
      }
    }
    return spots.sort((p, q) => Math.abs(p.y - g.badge.y) + Math.abs(p.x - g.badge.x) - (Math.abs(q.y - g.badge.y) + Math.abs(q.x - g.badge.x)));
  };
  for (const r of shape.ropes) {
    const looped = pair.has(r.to + '>' + r.from);
    const loop = looped ? (r.from < r.to ? -1 : 1) : 0;
    const a = nodes[r.from], b = nodes[r.to];
    const g = ropeGeometry(a, b, kind[r.from], kind[r.to], loop, fs, ll, wheres.length > 0);
    geo[r.rope] = g;
    const spots = spotsFor(r, g, a, b, loop);
    spotsOf[r.rope] = spots;
    if (!free(g.badge)) {
      let hit = spots.find(free);
      if (!hit) {
        // no room left: move a badge placed earlier out of the way, if that frees a spot here
        for (const e of shape.ropes) {
          const old = mine[e.rope];
          if (hit || !old) continue;
          const at = { x: old.x + BADGE_R, y: old.y + BADGE_R };
          const others = (box) => !solid.some((o) => o !== old && overlap(o, box));
          for (const alt of spotsOf[e.rope]) {
            if (alt.x === at.x && alt.y === at.y) continue;
            if (!others(boxOf(alt))) continue;
            Object.assign(old, boxOf(alt));
            const h = spots.find(free);
            if (h) { badges[e.rope] = alt; geo[e.rope].badge = alt; hit = h; break; }
            Object.assign(old, boxOf(at));
          }
        }
      }
      if (hit) g.badge = hit;
    }
    badges[r.rope] = g.badge;
    mine[r.rope] = boxOf(g.badge);
    solid.push(mine[r.rope]);
  }
  // threads from a place to each thing it holds
  const threads = (shape.hidden || []).filter((h) => Number.isInteger(h.thing)).map((h, i) => {
    const a = nodes[placeId(h.where)], b = nodes[h.thing];
    const th = { i, where: h.where, thing: h.thing, x1: a.x, y1: a.y + CONTAINER_DOWN - 4, x2: b.x, y2: b.y - sizeOf(kind[h.thing]).up - SELECT_PAD };
    return bendClear(th, shape, nodes, kind, ll, fs, width);
  });
  const rigBottom = Math.max(HOOK_Y + 70, wheres.length ? CONTAINER_Y + 80 : 0, ...Object.values(nodes).filter((n) => n.depth).map((n) => tagBox(n, ll, fs).y + tagBox(n, ll, fs).h));
  const floorTop = Math.round(rigBottom + 12);
  const bodies = shape.things.filter((t) => t.kind !== 'hook').length;
  // the floor has room for the things that could fall, or for as many as have, when the page says
  const height = floorTop + floorHeight(width, fallen === null ? bodies : Math.max(1, fallen), fs, ll);
  return { width, height, floorTop, rigBottom: Math.round(rigBottom), nodes, badges, geo, threads, places: wheres };
}

// The labels of the places, as they read on the scene.
export const PLACE_LABEL = { ledger: 'ledger', pocket: 'pocket', ring: 'key ring' };

// Every box that is drawn, for the overlap test: things (with the gold layer
// moved out), their tags, the places that hold things and their labels, and the
// rope numbers. The fallen row on the floor is checked on its own.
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
  for (const where of L.places) {
    const n = L.nodes[placeId(where)];
    out.push({ kind: 'place', id: where, x: n.x - CONTAINER_HW, y: n.y - CONTAINER_UP, w: 2 * CONTAINER_HW, h: CONTAINER_UP + CONTAINER_DOWN });
    const lb = tagBox({ x: n.x, y: n.y - TAG_DROP + CONTAINER_DOWN + 8 }, (PLACE_LABEL[where] || where).length, fs);
    out.push({ kind: 'placetag', id: where, x: lb.x, y: lb.y, w: lb.w, h: lb.h });
  }
  for (const r of shape.ropes) {
    const b = L.badges[r.rope];
    out.push({ kind: 'badge', id: r.rope, x: b.x - BADGE_R, y: b.y - BADGE_R, w: 2 * BADGE_R, h: 2 * BADGE_R });
  }
  return out;
}

export const overlap = (a, b) => a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
