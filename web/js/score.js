// Scoring a call. `standing` is the things that were still there before the cut;
// `called` is the set the player said would fall; `gone` is the set the chain
// answered "not found" for.
import { spoken } from './names.js';

export function scoreCall(standing, called, gone) {
  let right = 0;
  for (const id of standing) if (called.has(id) === gone.has(id)) right++;
  return { right, total: standing.length };
}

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
// that stayed, or a hold in a ledger, pocket or key ring that kept a thing the
// player called. It only speaks about a thing no uncut rope from a hook still
// holds, and only when the player called it.
export function surprise(standing, called, gone, rig) {
  const h = holds(rig, gone);
  const stayed = standing.filter((id) => called.has(id) && !gone.has(id) && !h.byRope.has(id));
  if (stayed.some((id) => h.ghosts.has(id))) {
    return { kind: 'ghost', text: 'The chain surprised you. Two of the things hold each other, so nothing ever lets go of them. Gravity says they fall. The chain says something still holds them.' };
  }
  if (stayed.some((id) => h.byPlace.has(id))) {
    return { kind: 'hidden', text: 'The chain surprised you. A place on the wall lists that thing (the dotted gold thread shows it now), so it stays held with no rope above it.' };
  }
  return null;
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
export function firedRule(before, gone, rig, rope) {
  const h = holds(rig, gone);
  const by = Object.fromEntries(rig.things.map((t) => [t.id, t]));
  const nm = (id) => spoken(by[id].name);
  const left = before.filter((id) => !gone.has(id));
  const stayed = left.filter((id) => !h.byRope.has(id));
  const ghosts = stayed.filter((id) => h.ghosts.has(id));
  if (ghosts.length) {
    return { title: 'Ghost pair', text: `The ${ghosts.map(nm).join(' and the ')} hold only each other, so the chain keeps them with nothing above.` };
  }
  const placed = stayed.filter((id) => h.byPlace.has(id));
  if (placed.length) {
    const id = placed[0];
    const hid = (rig.hidden || []).find((x) => x.thing === id);
    return { title: 'Hidden hold', text: `The ${WHERE[hid && hid.where] || 'place on the wall'} still lists the ${nm(id)}, so it stays with no rope above it.` };
  }
  const cut = rig.ropes.find((r) => r.rope === rope);
  if (cut && left.includes(cut.to) && h.byRope.has(cut.to)) {
    return { title: 'Shared hold', text: `The ${nm(cut.to)} lost one rope, but another rope still holds it, so it stays.` };
  }
  const fell = before.filter((id) => gone.has(id));
  if (fell.length) return { title: 'Plain fall', text: `Everything that hung only from rope ${rope} fell: ${fell.map(nm).join(', ')}.` };
  return { title: 'Nothing fell', text: 'Everything still has a hold.' };
}

// shareText is what a player pastes: a short line with a square for each call,
// green when it was right and red when it was wrong, then the transaction link and the game.
//   Cut Loose #20803 5/8 🟩🟩🟥🟩🟩🟥🟩🟩 Ghost pair
export function shareText({ day, level, right, total, calls, rule, link, play }) {
  const squares = (calls || []).map((ok) => (ok ? '\u{1F7E9}' : '\u{1F7E5}')).join('');
  const head = `Cut Loose ${day ? '#' + day : 'level ' + level} ${right}/${total}${squares ? ' ' + squares : ''}${rule ? ' ' + rule : ''}`;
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
