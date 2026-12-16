// The guide for untying a pair of twins, written from the rigging the chain
// holds: the names and the ropes come from the rig, so every sentence says what
// is true of that rig. Each sentence comes with the holds it claims, so a test
// can check it against the ropes.
import { spoken } from './names.js';

// twinFacts finds a pair of things that hold each other and the rope that holds the pair from above.
//   A holds B (rope ab), B holds A (rope ba), and a rope from outside the pair into one of them.
export function twinFacts(rig) {
  const ba = rig.ropes.find((r) => rig.ropes.some((q) => q.from === r.to && q.to === r.from && q.rope < r.rope));
  if (!ba) return null;
  const ab = rig.ropes.find((q) => q.from === ba.to && q.to === ba.from);
  const pair = new Set([ba.from, ba.to]);
  const above = rig.ropes.find((r) => pair.has(r.to) && !pair.has(r.from));
  if (!above) return null;
  const by = Object.fromEntries(rig.things.map((t) => [t.id, t]));
  const nm = (id) => `the ${spoken(by[id].name)}`;
  const Nm = (id) => nm(id).charAt(0).toUpperCase() + nm(id).slice(1); // the same, at the start of a sentence
  return {
    loop: ba.rope, ab: ab.rope, above: above.rope,
    a: ba.to, b: ba.from, holder: above.from, held: above.to,
    nm, Nm,
  };
}

// untieGuide says, step by step, what the page tells the player. A claim is
// [from, to]: `holds` must be a rope that is uncut at that moment, `notHolds`
// must have no uncut rope. `cut` lists the ropes already cut when it is said.
export function untieGuide(rig) {
  const f = twinFacts(rig);
  if (!f) return null;
  const { nm, Nm, a, b, holder, held } = f;
  return {
    facts: f,
    step1: {
      text: `Untie the twins. Cut rope ${f.loop}: it is the rope that ties ${nm(b)} back to ${nm(a)}. Nothing will fall yet, so there is nothing to call.`,
      cut: [], holds: [[b, a]], notHolds: [],
    },
    afterStep1: {
      text: `Rope ${f.loop} is cut, so ${nm(b)} no longer holds ${nm(a)}. ${Nm(a)} still holds ${nm(b)}, and ${nm(holder)} still holds ${nm(held)}. Now cut rope ${f.above}.`,
      cut: [f.loop], holds: [[a, b], [holder, held]], notHolds: [[b, a]],
    },
    step2: {
      text: `Now cut rope ${f.above}, the one that holds ${nm(held)}. ${Nm(a)} still holds ${nm(b)}, but ${nm(b)} no longer holds ${nm(a)}. Press Cut to see what the chain does with them.`,
      cut: [f.loop], holds: [[a, b], [holder, held]], notHolds: [[b, a]],
    },
    swept: {
      text: `Both twins are gone from the chain. Rope ${f.loop} had let go of the loop, and rope ${f.above} was the last hold on ${nm(held)}, so nothing held either twin and the chain swept them both.`,
      cut: [f.loop, f.above], holds: [], notHolds: [[holder, held]],
    },
  };
}

// untieHints are the short lines around the call while the first cut of the untie is picked:
// the guide's own sentence says there is nothing to call, so these only say what to press.
export function untieHints(rope) {
  return {
    calln: `Press Cut for rope ${rope}.`,
    stagecap: 'Rope picked for you.',
  };
}

// claimsHold checks a claim against the ropes: is `from` holding `to` by a rope that is not cut?
export function ropeHolds(rig, cutRopes, from, to) {
  return rig.ropes.some((r) => r.from === from && r.to === to && !cutRopes.includes(r.rope) && !r.cut);
}
