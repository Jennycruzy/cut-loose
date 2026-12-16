// Scoring a call. `standing` is the things that were still there before the cut;
// `called` is the set the player said would fall; `gone` is the set the chain
// answered "not found" for.
import { spoken } from './names.js';

export function scoreCall(standing, called, gone) {
  // Only what was at stake counts: a thing that fell or a thing you called. A thing
  // you did not call that stayed was never in question, so it earns nothing.
  // A point for each thing you called that fell; each thing that fell without
  // your call, and each thing you called that stayed, is in the total without a point.
  let right = 0;
  let total = 0;
  for (const id of standing) {
    const fell = gone.has(id);
    const said = called.has(id);
    if (!fell && !said) continue;
    total++;
    if (fell && said) right++;
  }
  return { right, total };
}

// atStake lists the things the score is about: those that fell and those that were called.
// what the tag of a thing says after an answer: 'right' (called, and it fell), 'wrong' (called, and it stayed),
// 'missed' (it fell and was not called). A thing left alone that stayed has no mark.
export function markOf(id, called, gone) {
  const c = called.has(id), g = gone.has(id);
  if (c && g) return 'right';
  if (c) return 'wrong';
  if (g) return 'missed';
  return null;
}

// the marks of the things at stake, in the order given
export const callMarks = (standing, called, gone) => new Map(standing.map((id) => [id, markOf(id, called, gone)]).filter(([, m]) => m));

// the line over the answer: what was called and how much of it was right, in plain words
export function scoreLine(calledN, right, missed) {
  if (!calledN && !missed) return 'Nothing fell and you called nothing.';
  const head = `${calledN} called \u00B7 ${right} right`;
  return missed ? `${head} \u00B7 ${missed} fell without your call` : head;
}

export const atStake = (standing, called, gone) => standing.filter((id) => gone.has(id) || called.has(id));

export const SCORING = 'Scoring: one point for each thing you called that fell (green tick). A thing you called that stayed (red cross), or that fell without your call (grey ring), is counted but earns no point. Things you left alone that stayed are not counted.';

// What holds what, after a cut, from the rig as the realm describes it (things,
// ropes with their cut flag, hidden holds). `gone` is what the chain deleted.
//   byRope:   things an uncut rope chain from a hook still holds
//   byPlace:  things a ledger, pocket or key ring holds, and what those hold by uncut ropes
//   ghosts:   things standing that neither of those holds: they only hold each other
export function holds(rig, gone = new Set()) {
  const kind = Object.fromEntries(rig.things.map((t) => [t.id, t.kind]));
  const open = rig.ropes.filter((r) => !r.cut);
  const walk = (starts) => {
    const seen = new Set(starts);
    const queue = [...starts];
    while (queue.length) {
      const id = queue.shift();
      for (const r of open) if (r.from === id && !gone.has(r.to) && !seen.has(r.to)) { seen.add(r.to); queue.push(r.to); }
    }
    return seen;
  };
  const hooks = rig.things.filter((t) => t.kind === 'hook').map((t) => t.id);
  const byRope = walk(hooks);
  const kept = (rig.hidden || []).map((h) => h.thing).filter((id) => !gone.has(id));
  const byPlace = walk(kept);
  const ghosts = new Set(rig.things.filter((t) => kind[t.id] !== 'hook' && !gone.has(t.id) && !byRope.has(t.id) && !byPlace.has(t.id)).map((t) => t.id));
  return { byRope, byPlace, ghosts };
}

// surprise says what the chain did that gravity would not have: a ghost pair
// that stayed, or a hold in a ledger, pocket or key ring that kept a thing, with
// no rope above it. It speaks whether or not the player called the thing; when
// they did, it says the chain surprised them. `wasHeld`, when given, is the set of
// things a rope still held before this cut, so only what this cut left behind is told.
export function surprise(standing, called, gone, rig, wasHeld = null) {
  const h = holds(rig, gone);
  const by = Object.fromEntries(rig.things.map((t) => [t.id, t]));
  const nm = (id) => spoken((by[id] && by[id].name) || 'thing');
  const stayed = standing.filter((id) => !gone.has(id) && !h.byRope.has(id) && (!wasHeld || wasHeld.has(id)));
  const ghosts = stayed.filter((id) => h.ghosts.has(id));
  const placed = stayed.filter((id) => !h.ghosts.has(id) && h.byPlace.has(id));
  if (!ghosts.length && !placed.length) return null;
  // "The chain surprised you." leads the whole text once, when any of the things the chain kept was called
  const lead = [...ghosts, ...placed].some((id) => called.has(id)) ? 'The chain surprised you. ' : '';
  const list = (ids) => 'the ' + ids.map(nm).join(' and the ');
  const kinds = [];
  const parts = [];
  if (ghosts.length) {
    kinds.push('ghost');
    parts.push(`${list(ghosts).replace(/^t/, 'T')} hold${ghosts.length > 1 ? '' : 's'} each other, so nothing lets go of ${ghosts.length > 1 ? 'them' : 'it'} even with no rope above. Gravity says they fall. The chain kept them.`);
  }
  if (placed.length) {
    kinds.push('hidden');
    const hid = (rig.hidden || []).find((x) => x.thing === placed[0]);
    parts.push(`The ${WHERE[hid && hid.where] || 'place on the wall'} lists ${list(placed)}, so ${placed.length > 1 ? 'they stay' : 'it stays'} held with no rope above (the dotted gold line shows it now).`);
  }
  return { kind: kinds[0], kinds, text: lead + parts.join(' ') };
}

// plainNote is the line under the score when nothing surprised the player.
export function plainNote(gone) {
  if (gone.size === 0) return 'Nothing was removed. Everything you see still has a hold.';
  return 'The chain removed ' + gone.size + (gone.size === 1 ? ' thing.' : ' things.') + ' Cut never said which.';
}

const WHERE = { ledger: 'ledger', pocket: 'gnome\u2019s pocket', ring: 'key ring' };

// firedRule names the rule that decided this cut, in the order the game teaches
// them: a ghost pair that stayed, a hold on the wall that kept a thing, a thing
// another rope still holds, a plain fall. `gone` is everything the chain has
// deleted so far, `before` the things standing before this cut, `rope` the rope
// that was cut and `rig` the realm's rig after it.
export function firedRules(before, gone, rig, rope, wasHeld = null) {
  const h = holds(rig, gone);
  const by = Object.fromEntries(rig.things.map((t) => [t.id, t]));
  const nm = (id) => spoken(by[id].name);
  const left = before.filter((id) => !gone.has(id));
  // only what this cut changed: a thing a rope still held before the cut and that none holds now.
  // A pair that was already ropeless from an earlier cut is not this cut's doing.
  const stayed = left.filter((id) => !h.byRope.has(id) && (!wasHeld || wasHeld.has(id)));
  const out = [];
  const ghosts = stayed.filter((id) => h.ghosts.has(id));
  if (ghosts.length) {
    out.push({ title: 'Ghost pair', text: `The ${ghosts.map(nm).join(' and the ')} hold only each other, so the chain keeps them with nothing above.` });
  }
  const placed = stayed.filter((id) => !h.ghosts.has(id) && h.byPlace.has(id));
  if (placed.length) {
    const id = placed[0];
    const hid = (rig.hidden || []).find((x) => x.thing === id);
    out.push({ title: 'Hidden hold', text: `The ${WHERE[hid && hid.where] || 'place on the wall'} still lists the ${nm(id)}, so it stays with no rope above it.` });
  }
  // a thing that lost a rope this cut, because the rope was cut or because the thing above it fell, and that another rope still holds
  const fellNow = new Set(before.filter((id) => gone.has(id)));
  const lostOne = left.filter((id) => h.byRope.has(id) && rig.ropes.some((r) => r.to === id && (r.rope === rope || fellNow.has(r.from))));
  if (lostOne.length) {
    const names = lostOne.map(nm);
    out.push({ title: 'Shared hold', text: `The ${names.join(' and the ')} lost one rope, but another rope still holds ${names.length > 1 ? 'them' : 'it'}, so ${names.length > 1 ? 'they stay' : 'it stays'}.` });
  }
  if (!out.length) {
    const fell = before.filter((id) => gone.has(id));
    if (fell.length) return [{ title: 'Plain fall', text: `Once rope ${rope} let go, nothing held these any more, and they fell: ${fell.map(nm).join(', ')}.` }];
    return [{ title: 'Nothing fell', text: 'Everything still has a hold.' }];
  }
  return out;
}

// ruleLines are the two lines under a result: what fired on this cut, and what the level
// teaches. The lesson is left out when it would say the opposite of what happened (the
// twins of an untied pair are swept like anything else) or when the cut was only the untie.
export function ruleLines({ level, fired, title, lesson, hideLesson = false }) {
  const what = fired.map((f) => `${f.title}. ${f.text}`).join(' ');
  const head = level === 7 ? (fired.length > 1 ? 'The rules that fired' : 'The rule that fired') : (fired.length > 1 ? 'What fired on this cut' : 'What fired on this cut');
  return {
    fired: what ? `${head}: ${what}` : '',
    lesson: level === 7 || hideLesson || !title ? '' : `This level teaches: ${title}. ${lesson}`,
  };
}

// firedRule is the first rule that fired, for places that name one.
export const firedRule = (before, gone, rig, rope) => firedRules(before, gone, rig, rope)[0];

// shareText is what a player pastes: a short line with a square for each call,
// green when it was right and red when it was wrong, then the transaction link and the game.
//   Cut Loose #20803 5/8 🟩🟩🟥🟩🟩🟥🟩🟩 Ghost pair
export function shareText({ day, level, right, total, calls, rule, link, play }) {
  // `calls` holds one entry for each thing the score is about
  // right: green, called and stayed: red, fell without a call: white
  const squares = (calls || []).map((c) => (c === true || c === 'right' ? '\u{1F7E9}' : c === 'missed' ? '\u2B1C' : '\u{1F7E5}')).join('');
  const night = day ? '#' + day : 'level ' + level;
  const head = `Cut Loose ${night} ${squares ? `${right}/${total} ${squares}` : 'nothing at stake'}${rule ? ' ' + rule : ''}`;
  return [head, link, play].filter(Boolean).join('\n');
}

// money turns a storage delta in bytes into the deposit moved, at 100 ugnot a byte.
export function deposit(storageDelta) {
  if (storageDelta === null || storageDelta === undefined) return null;
  const ugnot = Math.abs(storageDelta) * 100;
  const gnot = ugnot / 1e6;
  return { bytes: Math.abs(storageDelta), back: storageDelta < 0, gnot: gnot >= 0.01 ? gnot.toFixed(2) : gnot.toFixed(3) };
}

// plainError turns a relay refusal into words a visitor can act on.
export function plainError(body, status) {
  if (!body || body.ok !== false) return 'Something went wrong. Try again in a moment.';
  if (/time.?out|timed out|took too long/i.test(body.error || '')) return 'The network was slow to answer. Wait a few seconds and try again.';
  switch (body.code) {
    case 'ip_rate_limit':
    case 'token_rate_limit':
    {
      const secs = Math.max(1, Math.ceil((body.retryAfterMs || 5000) / 1000));
      return `You are going a little fast. Wait ${secs} ${secs === 1 ? 'second' : 'seconds'} and try again.`;
    }
    case 'budget_used':
      return "The tavern's budget for today is used up. It opens again at 00:00 UTC.";
    case 'chain_unreachable':
      return 'The network did not answer. Try again in a minute.';
    case 'no_rig':
      return 'Your rigging was taken down after a quiet while. Pick the level again to hang a new one.';
    case 'chain_refused':
      if (/^\/?abci\.|StringError/.test(body.error || '')) return 'The network hiccuped on that one. Try again in a moment.';
      if (/no rig/i.test(body.error)) return 'Your rigging was taken down after a quiet while. Pick the level again to hang a new one.';
      if (/for today|daily|limit|too many|budget/i.test(body.error)) return 'The realm says: ' + body.error + '.';
      return 'The realm refused: ' + body.error + '.';
    case 'bad_secret':
    case 'bad_input':
    case 'bad_body':
      return body.error + '.';
    default:
      return status >= 500 ? 'The game server had a problem. Try again in a moment.' : 'Something went wrong. Try again in a moment.';
  }
}
