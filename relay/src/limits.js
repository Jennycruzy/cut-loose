// Small pieces of policy, kept apart from the server so each can be tested alone.

export const TOKEN_RE = /^[a-z0-9]{8,32}$/;

// validateToken returns an error text, or null when the token is acceptable.
export function validateToken(token) {
  if (typeof token !== 'string') return 'token must be a string';
  if (!TOKEN_RE.test(token)) return 'token must be 8 to 32 characters of a-z and 0-9';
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
// and fees both count, because both come out of the same balance; refunds from
// resets and swept rigs count back in.
export class Budget {
  constructor(capUgnot, now = () => Date.now()) {
    this.cap = capUgnot;
    this.now = now;
    this.day = -1;
    this.start = 0;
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
    }
    const spent = Math.max(0, this.start - balance);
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
