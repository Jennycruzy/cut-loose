// Reading the chain. Everything here is a free query straight to the node.
import { NET } from './config.js';

const enc = new TextEncoder();
const hex = (s) => Array.from(enc.encode(s), (b) => b.toString(16).padStart(2, '0')).join('');

export class QueryError extends Error {}

// abci runs one query and returns the raw answer text, or throws.
export async function abci(path, data, rpc = NET.rpc, fetchFn = fetch) {
  const url = rpc + '/abci_query?path=%22' + path + '%22&data=0x' + hex(data);
  let res;
  try {
    res = await fetchFn(url);
  } catch (e) {
    throw new QueryError('the node did not answer');
  }
  if (!res.ok) throw new QueryError('the node answered with ' + res.status);
  const body = await res.json();
  const r = (body.result && body.result.response) || {};
  const err = r.ResponseBase ? r.ResponseBase.Error : r.Error;
  if (err) {
    const e = new QueryError(String(err['@type'] || 'error'));
    e.notFound = /ObjectNotFound/.test(String(err['@type']));
    throw e;
  }
  const d = (r.ResponseBase && r.ResponseBase.Data) || r.Data;
  if (!d) return '';
  const bin = atob(d);
  return new TextDecoder().decode(Uint8Array.from(bin, (c) => c.charCodeAt(0)));
}

// unquote turns Go's printed `("...escaped..." string)` into the string.
export function unquote(printed) {
  const m = printed.match(/^\("([\s\S]*)" string\)\s*$/);
  if (!m) throw new QueryError('unexpected answer: ' + printed.slice(0, 80));
  const inner = m[1].replace(/\\x([0-9a-fA-F]{2})/g, '\\u00$1');
  return JSON.parse('"' + inner + '"');
}

// evalJSON calls a realm function that returns JSON text.
export async function evalJSON(expr, deps = {}) {
  const text = await abci('vm/qeval', (deps.realm || NET.realm) + '.' + expr, deps.rpc, deps.fetchFn);
  return JSON.parse(unquote(text));
}

// objectFound asks the chain for one stored object: true if it is there,
// false for "not found". Other failures throw, so they are never shown as a fall.
export async function objectFound(oid, deps = {}) {
  try {
    await abci('vm/qobject_json', oid, deps.rpc, deps.fetchFn);
    return true;
  } catch (e) {
    if (e.notFound) return false;
    throw e;
  }
}

async function objectJSON(oid, cache, deps) {
  if (!cache.has(oid)) {
    const p = abci('vm/qobject_json', oid, deps.rpc, deps.fetchFn).then((t) => (t ? JSON.parse(t).value : null));
    cache.set(oid, p);
  }
  return cache.get(oid);
}

const refOf = (v) => (v && v.V && v.V.Base && v.V.Base.ObjectID) || null;

// walkRig finds the object ID of every thing the rig under `token` stores, by
// reading stored objects only: realm package, the tree of rigs, the rig, then
// each thing's array of slots, following the ropes of the shape.
export async function walkRig(token, shape, deps = {}) {
  const cache = new Map();
  const obj = (oid) => objectJSON(oid, cache, deps);
  const unbox = async (oid) => {
    const box = await obj(oid);
    return obj(box.Value.V.ObjectID);
  };
  const pk = JSON.parse(await abci('vm/qpkg_json', deps.realm || NET.realm, deps.rpc, deps.fetchFn));
  const rigsVar = pk.values[pk.names.indexOf('rigs')];
  const tree = await unbox(refOf(rigsVar));
  let node = refOf(tree.Fields[0]);
  let rig = null;
  while (node) {
    const ns = await unbox(node);
    const key = ns.Fields[0].V.value;
    if (ns.Fields[1].V) {
      if (key !== token) throw new QueryError('the rig is not under this key');
      rig = await unbox(refOf(ns.Fields[1]));
      break;
    }
    node = refOf(token < key ? ns.Fields[4] : ns.Fields[5]);
  }
  if (!rig) throw new QueryError('the rig was not found');
  const hooks = shape.things.filter((t) => t.kind === 'hook').map((t) => t.id);
  const ids = {};
  for (let changed = true; changed; ) {
    changed = false;
    for (const r of shape.ropes) {
      if (ids[r.to] !== undefined) continue;
      let oid = null;
      const k = hooks.indexOf(r.from);
      if (k >= 0) oid = refOf(rig.Fields[4 + k]);
      else if (ids[r.from] !== undefined) {
        const o = await obj(ids[r.from]);
        oid = o && o.List ? refOf(o.List[r.slot]) : null;
      }
      if (oid) {
        ids[r.to] = oid;
        changed = true;
      }
    }
  }
  return ids;
}
