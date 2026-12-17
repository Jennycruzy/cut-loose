import { randomBytes } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { createApp } from './server.js';
import { Chain } from './chain.js';

const env = process.env;
const need = (k) => {
  if (!env[k]) {
    console.error('missing environment variable ' + k);
    process.exit(1);
  }
  return env[k];
};

const cfg = {
  rpc: need('CUTLOOSE_RPC'),
  chainId: need('CUTLOOSE_CHAIN_ID'),
  pkg: need('CUTLOOSE_PKG'),
  keyHome: need('CUTLOOSE_KEY_HOME'), // gnokey home directory that holds the house key
  keyName: need('CUTLOOSE_KEY_NAME'),
  passFile: need('CUTLOOSE_PASS_FILE'), // file with the key password; never in the repository
  address: need('CUTLOOSE_ADDRESS'),
  gnokey: env.CUTLOOSE_GNOKEY || 'gnokey',
  siteOrigin: need('CUTLOOSE_SITE_ORIGIN'), // the origins allowed by CORS, comma-separated
  explorer: env.CUTLOOSE_EXPLORER || 'https://gnoscan.io',
  gasFee: env.CUTLOOSE_GAS_FEE || '', // empty: read the price from the chain
  // one and a half times the most each call used when measured over every level and 60 nights
  gasWanted: env.CUTLOOSE_GAS_WANTED ? Number(env.CUTLOOSE_GAS_WANTED) : { Hang: 26000000, Cut: 20000000, Reset: 18000000 },
  feeMargin: Number(env.CUTLOOSE_FEE_MARGIN || 2), // times the chain's lowest price
  timeoutMs: Number(env.CUTLOOSE_NODE_TIMEOUT_MS || 110000), // a node call longer than this is killed
  maxDeposit: env.CUTLOOSE_MAX_DEPOSIT || '1500000ugnot',
  budgetUgnot: Number(env.CUTLOOSE_BUDGET_UGNOT || 5000000),
  ipPerMinute: Number(env.CUTLOOSE_IP_PER_MIN || 20),
  tokenPerMinute: Number(env.CUTLOOSE_TOKEN_PER_MIN || 10),
  idleMs: Number(env.CUTLOOSE_IDLE_MINUTES || 15) * 60000,
  sweepEveryMs: Number(env.CUTLOOSE_SWEEP_SECONDS || 60) * 1000,
  stateFile: env.CUTLOOSE_STATE_FILE || '',
  trustProxy: env.CUTLOOSE_TRUST_PROXY === '1',
};

// The key that turns a visitor's secret into the token on the chain. It is made
// once and kept next to the state file; losing it only orphans live rigs.
function tokenKey() {
  if (env.CUTLOOSE_TOKEN_KEY) return env.CUTLOOSE_TOKEN_KEY;
  const file = (cfg.stateFile || 'relay-state.json') + '.key';
  if (existsSync(file)) return readFileSync(file, 'utf8').trim();
  const k = randomBytes(32).toString('hex');
  writeFileSync(file, k + '\n', { mode: 0o600 });
  return k;
}
cfg.tokenKey = tokenKey();

const chain = new Chain(cfg);
// the fee follows the chain's lowest price, read now and again every ten minutes
const refreshFee = () => chain.refreshFee().catch((e) => console.error('could not read the gas price: ' + e.message));
if (!cfg.gasFee) {
  await refreshFee();
  if (!chain.gasFee) {
    console.error('no gas fee: the chain gave no price and CUTLOOSE_GAS_FEE is not set');
    process.exit(1);
  }
  setInterval(refreshFee, 600000).unref();
}
console.log('fee per call: ' + chain.gasFee + ' for ' + chain.gasFor() + ' gas at most; daily budget ' + cfg.budgetUgnot + ' ugnot');
cfg.log = (line) => console.log(line);
const app = createApp(cfg, chain);
const addr = await app.listen(Number(env.PORT || 8787), env.HOST || '127.0.0.1');
console.log('relay listening on ' + addr.address + ':' + addr.port);
