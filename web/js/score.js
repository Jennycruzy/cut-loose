// Scoring a call. `standing` is the things that were still there before the cut;
// `called` is the set the player said would fall; `gone` is the set the chain
// answered "not found" for.

export function scoreCall(standing, called, gone) {
  let right = 0;
  for (const id of standing) if (called.has(id) === gone.has(id)) right++;
  return { right, total: standing.length };
}

// surprise says what the chain did that gravity would not have: a ghost pair
// that stayed, or a hidden hold that kept a thing the player called. It only
// speaks when the player's call was wrong about it.
export function surprise(standing, called, gone, ghosts, hidden) {
  const ghostCalled = standing.filter((id) => ghosts.has(id) && called.has(id) && !gone.has(id));
  if (ghostCalled.length) {
    return { kind: 'ghost', text: 'The chain surprised you. The twin lanterns hold each other, so nothing lets go of them. Gravity says they fall. The chain says something still holds them.' };
  }
  const hiddenCalled = standing.filter((id) => hidden.has(id) && called.has(id) && !gone.has(id));
  if (hiddenCalled.length) {
    return { kind: 'hidden', text: 'The chain surprised you. Something else in the tavern still lists that thing, so it stays held with no rope above it.' };
  }
  return null;
}

// plainNote is the line under the score when nothing surprised the player.
export function plainNote(gone) {
  if (gone.size === 0) return 'Nothing was removed. Everything you see still has a hold.';
  return 'The chain removed ' + gone.size + (gone.size === 1 ? ' thing.' : ' things.') + ' Cut never said which.';
}

// ghostSet picks the things the realm no longer reaches by any rope although
// the chain still has them.
export function ghostSet(rigJson, gone) {
  const out = new Set();
  for (const t of rigJson.things) if (t.kind !== 'hook' && !t.reached && !gone.has(t.id)) out.add(t.id);
  return out;
}

export function hiddenSet(rigJson) {
  return new Set((rigJson.hidden || []).map((h) => h.thing));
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
  if (/time.?out|timed out|took too long/i.test(body.error || '')) return 'The test network was slow to answer. Wait a few seconds and try again.';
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
      return 'The test network did not answer. Try again in a minute.';
    case 'chain_refused':
      if (/no rig/i.test(body.error)) return 'Your rigging was taken down after a quiet while. Pick the level again to hang a new one.';
      if (/daily|limit|too many|budget/i.test(body.error)) return 'The realm says: ' + body.error;
      return 'The realm refused: ' + body.error + '.';
    case 'bad_token':
    case 'bad_input':
    case 'bad_body':
      return body.error + '.';
    default:
      return status >= 500 ? 'The game server had a problem. Try again in a moment.' : 'Something went wrong. Try again in a moment.';
  }
}
