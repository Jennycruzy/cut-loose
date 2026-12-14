import { spawn } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { parseTx } from './limits.js';

// runGnokey runs one gnokey command with the key password on stdin and returns
// its combined output. Only this module touches the key.
function run(bin, args, stdin) {
  return new Promise((resolve, reject) => {
    const p = spawn(bin, args, { stdio: ['pipe', 'pipe', 'pipe'] });
    let out = '';
    p.stdout.on('data', (d) => (out += d));
    p.stderr.on('data', (d) => (out += d));
    p.on('error', reject);
    p.on('close', () => resolve(out));
    p.stdin.end(stdin || '');
  });
}

// Chain talks to the node through gnokey. The key lives in a gnokey home
// directory and a password file; both are paths from the environment.
export class Chain {
  constructor(cfg) {
    this.cfg = cfg;
  }
  password() {
    return readFileSync(this.cfg.passFile, 'utf8').replace(/\n+$/, '') + '\n';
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
      '-gas-fee', c.gasFee,
      '-gas-wanted', String(c.gasWanted),
      '-max-deposit', c.maxDeposit,
      '-broadcast',
    ];
    for (const x of args) a.push('-args', String(x));
    a.push(c.keyName);
    const out = await run(c.gnokey, a, this.password());
    return parseTx(out);
  }
  async balance() {
    const out = await run(this.cfg.gnokey, ['query', '-remote', this.cfg.rpc, 'bank/balances/' + this.cfg.address]);
    const m = out.match(/data:\s*"(\d+)ugnot"/);
    if (!m) throw new Error('could not read the house balance: ' + out.slice(0, 200));
    return Number(m[1]);
  }
}
