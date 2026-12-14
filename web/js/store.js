// What the page remembers on this device: a random visitor key and a record of
// right calls. Storage can be missing (private mode), so every call is guarded.
const TOKEN = 'cutloose.token';
const RECORD = 'cutloose.record';

export function randomToken(rand = (n) => crypto.getRandomValues(new Uint8Array(n))) {
  const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
  let out = '';
  for (const b of rand(16)) out += alphabet[b % alphabet.length];
  return out;
}

export function getToken(storage = safeStorage()) {
  let t = storage && storage.getItem(TOKEN);
  if (!t || !/^[a-z0-9]{8,32}$/.test(t)) {
    t = randomToken();
    if (storage) storage.setItem(TOKEN, t);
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

function safeStorage() {
  try {
    return globalThis.localStorage || null;
  } catch {
    return null;
  }
}
