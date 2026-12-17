// Everything that names a network lives here. The game plays on one network
// (DEPLOY); every receipt carries the id of its own network and builds its
// links from NETWORKS, never from the network the game plays on.
export const NETWORKS = {
  onyx: {
    id: 'onyx',
    label: 'Onyx testnet',
    chainId: 'onyx-1',
    rpc: 'https://rpc.onyx.testnets.gno.land',
    explorer: 'https://gnoscan.io',
    explorerChainParam: true, // the explorer needs ?chainId= for this network
    source: 'https://onyx.testnets.gno.land',
  },
  mainnet: {
    id: 'mainnet',
    label: 'gno.land mainnet',
    chainId: 'gnoland-1',
    rpc: 'https://rpc.gno.land',
    explorer: 'https://gnoscan.io',
    explorerChainParam: false, // the explorer shows gnoland-1 by default
    source: 'https://gno.land',
  },
};

// The namespace the packages are published under, and what the game plays on.
export const NAMESPACE = 'g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc';
export const DEPLOY = { network: 'mainnet', version: 'v1' };

export const NET = {
  ...NETWORKS[DEPLOY.network],
  realm: `gno.land/r/${NAMESPACE}/cutloose/${DEPLOY.version}`,
  packagePath: `gno.land/p/${NAMESPACE}/rigging/${DEPLOY.version}`,
  // the relay sits beside the site on its own server; a copy of the site served from elsewhere (Vercel) calls it there
  api: typeof location !== 'undefined' && location.hostname.endsWith('.vercel.app') ? 'https://cutloose.38-49-216-59.sslip.io/api' : '/api',
  repo: 'https://github.com/Jennycruzy/cut-loose',
};

// netOf is the network a receipt names, by its id.
export function netOf(id) {
  const n = NETWORKS[id];
  if (!n) throw new Error('unknown network: ' + id);
  return n;
}

// txLink is the explorer page of a transaction, on the network given (the one
// the game plays on, unless a receipt names another).
export function txLink(hash, net = NET) {
  const chain = net.explorerChainParam ? '&chainId=' + encodeURIComponent(net.chainId) : '';
  return net.explorer + '/transactions/details?txhash=' + encodeURIComponent(hash) + chain;
}

// sourceLink is the gnoweb page of the realm or the package.
export function sourceLink(kind, net = NET) {
  if (kind === 'package') return net.source + '/p/' + NET.packagePath.split('/p/')[1];
  return net.source + '/r/' + NET.realm.split('/r/')[1];
}

// recordLink is the node's own raw record of a transaction. It is there the
// moment the block is made, but it is JSON, so the pages show it second to the
// explorer page.
export function recordLink(hash, net = NET) {
  const hex = [...atob(hash)].map((ch) => ch.charCodeAt(0).toString(16).padStart(2, '0')).join('');
  return net.rpc + '/tx?hash=0x' + hex;
}

// pathLink is the gnoweb page of any realm or package path, such as one from an earlier deploy.
export function pathLink(path, net = NET) {
  return net.source + path.replace(/^gno\.land/, '');
}

// explorerRoute says where a hash can be read, in words, for pages that list a receipt.
export const explorerName = (net = NET) => (net.explorer.includes('gnoscan') ? 'gnoscan' : 'the explorer');
