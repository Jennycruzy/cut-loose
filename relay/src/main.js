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
  siteOrigin: need('CUTLOOSE_SITE_ORIGIN'), // the only origin allowed by CORS
  explorer: env.CUTLOOSE_EXPLORER || 'https://gnoscan.io',
  gasFee: env.CUTLOOSE_GAS_FEE || '30000ugnot',
  gasWanted: Number(env.CUTLOOSE_GAS_WANTED || 30000000),
  timeoutMs: Number(env.CUTLOOSE_NODE_TIMEOUT_MS || 110000), // a node call longer than this is killed
  maxDeposit: env.CUTLOOSE_MAX_DEPOSIT || '5000000ugnot',
  budgetUgnot: Number(env.CUTLOOSE_BUDGET_UGNOT || 20000000),
  ipPerMinute: Number(env.CUTLOOSE_IP_PER_MIN || 20),
  tokenPerMinute: Number(env.CUTLOOSE_TOKEN_PER_MIN || 10),
  idleMs: Number(env.CUTLOOSE_IDLE_MINUTES || 30) * 60000,
  sweepEveryMs: Number(env.CUTLOOSE_SWEEP_SECONDS || 60) * 1000,
  stateFile: env.CUTLOOSE_STATE_FILE || '',
  trustProxy: env.CUTLOOSE_TRUST_PROXY === '1',
};

const app = createApp(cfg, new Chain(cfg));
const addr = await app.listen(Number(env.PORT || 8787), env.HOST || '127.0.0.1');
console.log('relay listening on ' + addr.address + ':' + addr.port);
