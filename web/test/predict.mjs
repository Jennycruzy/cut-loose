// An independent predictor of what the chain deletes when a rope is cut: a
// hold-count sweep over the rig as the realm describes it. It is not the realm's
// own code; the e2e run compares it with what the chain really answers.
//
// rig is the JSON of Rig(key): things (id, kind), ropes (rope, from, to, cut)
// and hidden (thing). A hook holds its thing for good. A thing is deleted when
// nothing holds it, and then what it held loses one hold, and so on. Two things
// that hold only each other are never reached, so they stay (a ghost pair).
export function predictFall(rig, rope) {
  const kind = Object.fromEntries(rig.things.map((t) => [t.id, t.kind]));
  const out = new Map(); // thing id -> ids it holds by ropes still standing
  const count = new Map(); // thing id -> number of holds on it
  const alive = new Set(rig.things.filter((t) => t.kind !== 'hook').map((t) => t.id));
  const standing = rig.ropes.filter((r) => !r.cut && r.rope !== rope);
  for (const r of standing) {
    if (!out.has(r.from)) out.set(r.from, []);
    out.get(r.from).push(r.to);
    count.set(r.to, (count.get(r.to) || 0) + 1);
  }
  for (const h of rig.hidden || []) count.set(h.thing, (count.get(h.thing) || 0) + 1);
  // ropes cut before this one already released their things
  const queue = [...alive].filter((id) => !count.get(id));
  const gone = new Set();
  while (queue.length) {
    const id = queue.shift();
    if (gone.has(id)) continue;
    gone.add(id);
    for (const to of out.get(id) || []) {
      count.set(to, count.get(to) - 1);
      if (!count.get(to) && kind[to] !== 'hook') queue.push(to);
    }
  }
  return gone;
}

// What a player would call if they thought in trees: everything that no rope
// reaches from a hook any more, with no thought for hidden holds or ghost pairs.
export function treeGuess(rig, rope) {
  const kind = Object.fromEntries(rig.things.map((t) => [t.id, t.kind]));
  const reach = new Set(rig.things.filter((t) => t.kind === 'hook').map((t) => t.id));
  const standing = rig.ropes.filter((r) => !r.cut && r.rope !== rope);
  let grew = true;
  while (grew) {
    grew = false;
    for (const r of standing) if (reach.has(r.from) && !reach.has(r.to)) { reach.add(r.to); grew = true; }
  }
  return new Set(rig.things.filter((t) => kind[t.id] !== 'hook' && !reach.has(t.id)).map((t) => t.id));
}
