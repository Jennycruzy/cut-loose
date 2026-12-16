// What the page remembers on this device: a random secret that stands for this
// visitor (only the relay can turn it into the key on the chain) and a record of
// right calls. Storage can be missing (private mode), so every call is guarded.
const SECRET = 'cutloose.secret';
const RECORD = 'cutloose.record';
const BEST = 'cutloose.best';
const STREAK = 'cutloose.streak';
const RUN = 'cutloose.run';

export function randomSecret(rand = (n) => crypto.getRandomValues(new Uint8Array(n))) {
  const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
  let out = '';
  for (const b of rand(32)) out += alphabet[b % alphabet.length];
  return out;
}

export function getSecret(storage = safeStorage()) {
  let t = storage && storage.getItem(SECRET);
  if (!t || !/^[A-Za-z0-9_-]{16,64}$/.test(t)) {
    t = randomSecret();
    if (storage) storage.setItem(SECRET, t);
  }
  return t;
}

export function getRecord(storage = safeStorage()) {
  try {
    const r = JSON.parse(storage.getItem(RECORD));
    if (r && Number.isFinite(r.right) && Number.isFinite(r.total)) return { right: r.right, total: r.total, plays: r.plays || 0 };
  } catch {
    /* no record yet */
  }
  return { right: 0, total: 0, plays: 0 };
}

export function addToRecord(right, total, storage = safeStorage()) {
  const r = getRecord(storage);
  r.right += right;
  r.total += total;
  r.plays += 1;
  if (storage) storage.setItem(RECORD, JSON.stringify(r));
  return r;
}

// The best rigging on this device: the most things right across all the cuts of one rigging.
export function getBest(storage = safeStorage()) {
  try {
    const b = JSON.parse(storage.getItem(BEST));
    if (b && Number.isFinite(b.right) && Number.isFinite(b.total)) return { right: b.right, total: b.total, level: b.level || 0 };
  } catch {
    /* none yet */
  }
  return null;
}

// offerBest keeps a rigging's total if it beats the best (more right; on a tie, the better share).
export function offerBest(level, right, total, storage = safeStorage()) {
  const b = getBest(storage);
  const better = !b || right > b.right || (right === b.right && total < b.total);
  if (better && total > 0 && storage) storage.setItem(BEST, JSON.stringify({ level, right, total }));
  return better ? { level, right, total } : b;
}

// The nightly streak: how many nights in a row this browser played tonight's
// rigging. `day` is the realm's day number. It is kept here only; the realm is not asked.
export function getStreak(storage = safeStorage()) {
  try {
    const s = JSON.parse(storage.getItem(STREAK));
    if (s && Number.isFinite(s.last) && Number.isFinite(s.count)) return { last: s.last, count: s.count, best: s.best || s.count };
  } catch {
    /* no streak yet */
  }
  return { last: -1, count: 0, best: 0 };
}

// playedTonight records that tonight's rigging was played on `day` and returns the streak.
export function playedTonight(day, storage = safeStorage()) {
  const s = getStreak(storage);
  if (s.last === day) return s;
  const count = s.last === day - 1 ? s.count + 1 : 1;
  const next = { last: day, count, best: Math.max(s.best, count) };
  if (storage) storage.setItem(STREAK, JSON.stringify(next));
  return next;
}

function safeStorage() {
  try {
    return globalThis.localStorage || null;
  } catch {
    return null;
  }
}

// the rig being played: its key, level and the chain's object number for each thing, so a
// reloaded page can pick the game up from the rig the chain still holds
export function saveRun(run, storage = safeStorage()) {
  try {
    storage.setItem(RUN, JSON.stringify(run));
  } catch {
    /* no storage: a reload starts fresh */
  }
}

export function loadRun(storage = safeStorage()) {
  try {
    const r = JSON.parse(storage.getItem(RUN));
    if (r && typeof r.token === 'string' && Number.isFinite(r.level) && r.ids && typeof r.ids === 'object') return r;
  } catch {
    /* nothing saved */
  }
  return null;
}

// the things the player has tapped as "will fall", kept with the rig being played so a reload keeps them
export function saveCalls(token, level, seed, called, storage = safeStorage()) {
  const run = loadRun(storage);
  if (!run || run.token !== token || run.level !== level || run.seed !== seed) return;
  saveRun({ ...run, called: [...called] }, storage);
}

export function loadCalls(token, level, seed, storage = safeStorage()) {
  const run = loadRun(storage);
  if (!run || run.token !== token || run.level !== level || run.seed !== seed || !Array.isArray(run.called)) return [];
  return run.called.filter((n) => Number.isInteger(n));
}
