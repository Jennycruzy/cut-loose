// Small pieces of policy, kept apart from the server so each can be tested alone.

import { createHmac } from 'node:crypto';

export const TOKEN_RE = /^[a-z0-9]{8,32}$/;

// validateToken returns an error text, or null when the token is acceptable.
export function validateToken(token) {
  if (typeof token !== 'string') return 'token must be a string';
  if (!TOKEN_RE.test(token)) return 'token must be 8 to 32 characters of a-z and 0-9';
  return null;
}

// A secret is what a visitor's browser keeps. The relay turns it into the token
// the chain sees, so the token on the chain tells nobody the secret.
export const SECRET_RE = /^[A-Za-z0-9_-]{16,64}$/;

export function validateSecret(secret) {
  if (typeof secret !== 'string') return 'secret must be a string';
  if (!SECRET_RE.test(secret)) return 'secret must be 16 to 64 characters of letters, digits, - and _';
  return null;
}

// deriveToken is the on-chain token for a secret: 24 hex characters of an HMAC
// under a key only the relay knows. Without the key nobody can go from a token
// they read on the chain to the secret, or from a secret to a token.
export function deriveToken(key, secret) {
  return createHmac('sha256', key).update(secret).digest('hex').slice(0, 24);
}

// The levels whose rigging holds a ghost pair. The realm no longer says which
// they are, so the relay keeps its own list.
export const GHOST_LEVELS = [3, 6];

// refuseHang says why the realm would refuse a hang today, or null. It reads
// what Limits() reports, so the relay never pays a fee for a refusal it can see.
export function refuseHang(limits, level) {
  if (!limits || typeof limits.leftToday !== 'number') return null;
  if (limits.leftToday <= 0) return 'the tavern has hung all its rigs for today';
  if (GHOST_LEVELS.includes(level) && limits.ghostLeftToday <= 0) return 'the ghost levels are full for today';
  return null;
}

// refuseCut says why the realm would refuse a cut of this rope on this rig, or
// null. The rig is what the realm's Rig() reports.
export function refuseCut(rig, rope) {
  const r = rig.ropes && rig.ropes[rope];
  if (!r) return 'there is no rope ' + rope + ' in this rigging';
  if (r.cut) return 'that rope is already cut';
  const holder = rig.things && rig.things[r.from];
  if (holder && holder.reached === false) return 'that rope is gone: what held it has already fallen';
  return null;
}

export function validateLevel(level) {
  if (!Number.isInteger(level) || level < 1 || level > 7) return 'level must be a whole number from 1 to 7';
  return null;
}

export function validateRope(rope) {
  if (!Number.isInteger(rope) || rope < 0 || rope > 63) return 'rope must be a whole number from 0 to 63';
  return null;
}

// SlidingWindow allows at most `max` hits per `windowMs` for each key.
export class SlidingWindow {
  constructor(max, windowMs, now = () => Date.now()) {
    this.max = max;
    this.windowMs = windowMs;
    this.now = now;
    this.hits = new Map();
  }
  // take records a hit and returns 0 when allowed, or the milliseconds to wait.
  take(key) {
    const t = this.now();
    const list = (this.hits.get(key) || []).filter((x) => t - x < this.windowMs);
    if (list.length >= this.max) {
      this.hits.set(key, list);
      return this.windowMs - (t - list[0]);
    }
    list.push(t);
    this.hits.set(key, list);
    return 0;
  }
  // forget keys with no recent hits, so the map does not grow for ever.
  prune() {
    const t = this.now();
    for (const [k, list] of this.hits) {
      if (list.every((x) => t - x >= this.windowMs)) this.hits.delete(k);
    }
  }
}

// Budget limits how much the house balance may fall in one UTC day. Deposits
// and fees both count, because both come out of the same balance; storage deposits
// that a rig still holds are not spent (they come back when it is reset or swept), so
// only fees and deposits that did not come back are.
export const STORAGE_UGNOT_PER_BYTE = 100;

export class Budget {
  constructor(capUgnot, now = () => Date.now(), saved = null) {
    this.cap = capUgnot;
    this.now = now;
    this.day = -1;
    this.start = 0;
    this.dirty = false;
    // the storage deposit each rig holds right now, token by token: it left the balance but it
    // comes back when the rig is reset or swept, so it is not spent
    this.deposits = new Map();
    // a saved day carries over a restart, so a restart is not a fresh budget
    if (saved && Number.isInteger(saved.day) && Number.isFinite(saved.start)) {
      this.day = saved.day;
      this.start = saved.start;
      for (const [t, v] of Object.entries(saved.deposits || {})) if (v > 0) this.deposits.set(t, v);
    }
  }
  snapshot() {
    return { day: this.day, start: this.start, deposits: Object.fromEntries(this.deposits) };
  }
  // a hang or a cut changed what the realm stores for this token by `bytes` (negative: some came back)
  addStorage(token, bytes) {
    if (!Number.isFinite(bytes) || !token) return;
    const v = Math.max(0, (this.deposits.get(token) || 0) + bytes * STORAGE_UGNOT_PER_BYTE);
    if (v > 0) this.deposits.set(token, v);
    else this.deposits.delete(token);
  }
  // the rig is gone: its deposit is back in the balance
  release(token) {
    this.deposits.delete(token);
  }
  held() {
    let n = 0;
    for (const v of this.deposits.values()) n += v;
    return n;
  }
  dayNumber() {
    return Math.floor(this.now() / 86400000);
  }
  // check takes the current balance and says whether the budget still has room.
  check(balance) {
    const d = this.dayNumber();
    if (d !== this.day) {
      this.day = d;
      this.start = balance;
      this.deposits = new Map(); // deposits paid yesterday are already out of today's first balance
      this.dirty = true;
    }
    const spent = Math.max(0, this.start - balance - this.held());
    return { ok: spent < this.cap, spent, cap: this.cap, left: Math.max(0, this.cap - spent) };
  }
}

// parseTx reads what gnokey prints after a broadcast.
export function parseTx(text) {
  const ok = /(^|\n)OK!/.test(text);
  const grab = (re) => {
    const m = text.match(re);
    return m ? m[1] : null;
  };
  if (!ok) {
    const data = grab(/Data:\s*(.+)/);
    return { ok: false, reason: cleanReason(data || text) };
  }
  return {
    ok: true,
    hash: grab(/TX HASH:\s+(\S+)/),
    height: Number(grab(/HEIGHT:\s+(\d+)/)),
    gasUsed: Number(grab(/GAS USED:\s+(\d+)/)),
    storageDelta: grab(/STORAGE DELTA:\s+(-?\d+)/) === null ? null : Number(grab(/STORAGE DELTA:\s+(-?\d+)/)),
  };
}

function cleanReason(s) {
  return String(s).replace(/\s+/g, ' ').trim().slice(0, 300);
}

// explorerLink builds the link to a transaction on gnoscan.
export function explorerLink(base, hash, chainId) {
  let u = base + '/transactions/details?txhash=' + encodeURIComponent(hash);
  if (chainId && chainId !== 'gnoland-1') u += '&chainId=' + encodeURIComponent(chainId);
  return u;
}
