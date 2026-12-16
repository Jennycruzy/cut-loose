import { spawn } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { parseTx } from './limits.js';

// runGnokey runs one gnokey command with the key password on stdin and returns
// its combined output. Only this module touches the key.
// A command that has not finished in timeoutMs is killed and refused, so one
// stuck node call can never hold the queue for everyone behind it.
export function run(bin, args, stdin, timeoutMs = 110000) {
  return new Promise((resolve, reject) => {
    const p = spawn(bin, args, { stdio: ['pipe', 'pipe', 'pipe'] });
    let out = '';
    let done = false;
    const timer = setTimeout(() => {
      done = true;
      p.kill('SIGKILL');
      reject(new Error('The network took too long to answer.'));
    }, timeoutMs);
    p.stdout.on('data', (d) => (out += d));
    p.stderr.on('data', (d) => (out += d));
    p.on('error', (e) => {
      clearTimeout(timer);
      if (!done) reject(e);
    });
    p.on('close', () => {
      clearTimeout(timer);
      if (!done) resolve(out);
    });
    p.stdin.on('error', () => {}); // a killed or finished process may close its input first
    p.stdin.end(stdin || '');
  });
}

// unquote turns Go's printed `("...escaped..." string)` into the string.
export function unquote(printed) {
  const m = String(printed).match(/^\("([\s\S]*)" string\)\s*$/);
  if (!m) throw new Error('unexpected answer from the node: ' + String(printed).slice(0, 80));
  return JSON.parse('"' + m[1].replace(/\\x([0-9a-fA-F]{2})/g, '\\u00$1') + '"');
}

// feeFor is the fee that goes with a gas limit: the node's lowest price times
// the limit, times a margin, so a rise of the price does not refuse every call.
export function feeFor(gasWanted, price, margin) {
  const floor = Math.ceil((gasWanted / price.gas) * price.ugnot);
  return Math.ceil(floor * margin) + 'ugnot';
}

// Chain talks to the node through gnokey. The key lives in a gnokey home
// directory and a password file; both are paths from the environment.
export class Chain {
  constructor(cfg) {
    this.cfg = cfg;
    this.gasFee = cfg.gasFee || null; // replaced by a fee read from the chain's price
    this.fees = {}; // the fee of each kind of call, once the price is read
  }
  // gasFor is the gas limit of one kind of call: a number for every call, or one
  // limit for each of Hang, Cut and Reset, each about one and a half times the most that kind used.
  gasFor(func) {
    const g = this.cfg.gasWanted;
    if (typeof g === 'object') return g[func] || Math.max(...Object.values(g));
    return g;
  }
  password() {
    return readFileSync(this.cfg.passFile, 'utf8').replace(/\n+$/, '') + '\n';
  }
  // query runs a free query and returns the text after "data:".
  async query(path, data) {
    const a = ['query', '-remote', this.cfg.rpc, path];
    if (data !== undefined) a.push('-data', data);
    const out = await run(this.cfg.gnokey, a, '', this.cfg.timeoutMs || 30000);
    const m = out.match(/(^|\n)data:\s*([\s\S]*?)\s*$/);
    if (!m) throw Object.assign(new Error(cleanErr(out)), { text: out });
    return m[2];
  }
  // eval calls a realm function that returns JSON text, and parses it.
  async evalJSON(expr) {
    return JSON.parse(unquote(await this.query('vm/qeval', this.cfg.pkg + '.' + expr)));
  }
  // rig returns what Rig() reports for a token, or null when there is no rig.
  async rig(token) {
    try {
      return await this.evalJSON('Rig("' + token + '")');
    } catch (e) {
      if (/no rig for this key/.test(e.text || e.message)) return null;
      throw e;
    }
  }
  limits() {
    return this.evalJSON('Limits()');
  }
  // gasPrice reads the chain's lowest price: ugnot per `gas` units of gas.
  async gasPrice() {
    const j = JSON.parse(await this.query('auth/gasprice'));
    const m = String(j.price).match(/^(\d+)ugnot$/);
    if (!m || !Number(j.gas)) throw new Error('unexpected gas price: ' + JSON.stringify(j));
    return { gas: Number(j.gas), ugnot: Number(m[1]) };
  }
  // refreshFee sets the fee from the chain's price; it keeps the old fee if the
  // chain does not answer.
  async refreshFee() {
    const price = await this.gasPrice();
    const margin = this.cfg.feeMargin || 2;
    const kinds = typeof this.cfg.gasWanted === 'object' ? Object.keys(this.cfg.gasWanted) : [];
    for (const k of kinds) this.fees[k] = feeFor(this.gasFor(k), price, margin);
    this.gasFee = feeFor(this.gasFor(), price, margin); // the dearest call
    return this.gasFee;
  }
  async call(func, args) {
    const c = this.cfg;
    const a = [
      'maketx', 'call',
      '-insecure-password-stdin',
      '-home', c.keyHome,
      '-remote', c.rpc,
      '-chainid', c.chainId,
      '-pkgpath', c.pkg,
      '-func', func,
      '-gas-fee', this.fees[func] || this.gasFee || '30000ugnot',
      '-gas-wanted', String(this.gasFor(func)),
      '-max-deposit', c.maxDeposit,
      '-broadcast',
    ];
    for (const x of args) a.push('-args', String(x));
    a.push(c.keyName);
    const out = await run(c.gnokey, a, this.password(), c.timeoutMs);
    return parseTx(out);
  }
  async balance() {
    const out = await run(this.cfg.gnokey, ['query', '-remote', this.cfg.rpc, 'bank/balances/' + this.cfg.address]);
    const m = out.match(/data:\s*"(\d+)ugnot"/);
    if (!m) throw new Error('could not read the house balance: ' + out.slice(0, 200));
    return Number(m[1]);
  }
}

function cleanErr(out) {
  const m = String(out).match(/Data:\s*(.+)/);
  return (m ? m[1] : String(out)).replace(/\s+/g, ' ').trim().slice(0, 200);
}
