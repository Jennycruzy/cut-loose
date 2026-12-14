// Puts a rigging on a page. Pure functions: a shape in, coordinates out.
// Hooks hang from the rafter at the top; each thing sits one row below the
// first thing that holds it. A loop (the ghost pair) puts its second twin one
// row below the first.

export const ROW = { wide: 125, narrow: 118 };

// layout returns {width, height, nodes: {id: {x, y, depth}}}. `narrow` is the
// phone layout: a narrower scene, so the same scale shows bigger on a phone.
export function layout(shape, narrow = false) {
  const width = narrow ? 360 : 600;
  const row = narrow ? ROW.narrow : ROW.wide;
  const margin = narrow ? 62 : 92;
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
  const nodes = {};
  hooks.forEach((h, i) => {
    nodes[h.id] = { x: Math.round((width * (i + 1)) / (hooks.length + 1)), y: 46, depth: 0 };
  });
  const maxDepth = Math.max(0, ...depth.values());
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
      nodes[id] = { x: Math.round(x), y: 46 + 124 + (d - 1) * row, depth: d };
    });
  }
  return { width, height: 46 + 124 + (Math.max(maxDepth, 1) - 1) * row + 96, nodes };
}
