// Everything that names a network lives here. Switching networks is a change
// to this one object.
export const NET = {
  label: 'Onyx testnet',
  chainId: 'onyx-1',
  rpc: 'https://rpc.onyx.testnets.gno.land',
  realm: 'gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1',
  packagePath: 'gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v1',
  explorer: 'https://gnoscan.io',
  source: 'https://onyx.testnets.gno.land',
  api: '/api',
  repo: 'https://github.com/Jennycruzy/cut-loose',
};

// txLink is the explorer page of a transaction on this network.
export function txLink(hash) {
  return NET.explorer + '/transactions/details?txhash=' + encodeURIComponent(hash) + '&chainId=' + encodeURIComponent(NET.chainId);
}

// sourceLink is the gnoweb page of the realm or the package.
export function sourceLink(kind) {
  if (kind === 'package') return NET.source + '/p/' + NET.packagePath.split('/p/')[1];
  return NET.source + '/r/' + NET.realm.split('/r/')[1];
}

// recordLink is the chain's own record of a transaction, served by the node the
// moment the block is made (an explorer can take a while to index a new block).
export function recordLink(hash) {
  const hex = [...atob(hash)].map((ch) => ch.charCodeAt(0).toString(16).padStart(2, '0')).join('');
  return NET.rpc + '/tx?hash=0x' + hex;
}

// pathLink is the gnoweb page of any realm or package path, such as one from an earlier deploy.
export function pathLink(path) {
  return NET.source + path.replace(/^gno\.land/, '');
}
