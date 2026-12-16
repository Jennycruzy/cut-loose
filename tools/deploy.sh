#!/usr/bin/env bash
# Publish the package and the realm to one network, in the only safe order.
#
#   tools/deploy.sh -n onyx|mainnet -v v2 -t <namespace address> [--dry-run]
#
# Needs these in the environment (nothing secret is ever printed):
#   GNOKEY_HOME       the gnokey home directory that holds the deploy key
#   GNOKEY_NAME       the key's name in that home
#   GNOKEY_PASS_FILE  a file holding the key's password
# Optional: GNOKEY (the gnokey command), GNO (the gno command), GO (the go
# command), WAIT_MINUTES (how long to wait for each step to go live; 120).
#
# What it does, in order:
#   1. builds the deploy copy with the namespace tool and runs the tests on it;
#   2. stages only the source files of the package and of the realm;
#   3. checks both paths are free on the network;
#   4. publishes the package and waits until it is live;
#   5. only then publishes the realm and waits until it is live;
#   6. compares every deployed file with the staged one and checks that the
#      realm's House() is the deploy key's address.
#
# A network may park a package until an approver lets it go live, and the
# deposit is taken then, not when the package is sent. So the realm is sent
# only after the package is live, and nothing else spends from the deploy key
# in between. --dry-run prints every command and sends nothing.
set -euo pipefail

net="" ver="" ns="" dry=0
while [ $# -gt 0 ]; do
  case "$1" in
    -n) net="$2"; shift 2 ;;
    -v) ver="$2"; shift 2 ;;
    -t) ns="$2"; shift 2 ;;
    --dry-run) dry=1; shift ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

# the networks this script knows: chain id, node, and the fees that go with it
case "$net" in
  onyx)
    chain=onyx-1; rpc=https://rpc.onyx.testnets.gno.land:443 ;;
  mainnet)
    chain=gnoland-1; rpc=https://rpc.gno.land:443 ;;
  *) echo "-n must be onyx or mainnet" >&2; exit 2 ;;
esac
# gas wanted, fee and the most deposit one send may take (twice the lowest
# price of 1 ugnot per 1000 gas, with room above what a deploy used)
pkg_gas=80000000;   pkg_fee=160000ugnot;  pkg_dep=8000000ugnot
rlm_gas=40000000;   rlm_fee=80000ugnot;   rlm_dep=5000000ugnot

[ -n "$ver" ] || { echo "-v <version> is required: there is no default" >&2; exit 2; }
[[ "$ver" =~ ^v[0-9]+$ ]] || { echo "-v looks like v1, v2" >&2; exit 2; }
[[ "$ns" =~ ^g1[a-z0-9]{38}$ ]] || { echo "-t <namespace address> is required" >&2; exit 2; }
: "${GNOKEY_HOME:?set GNOKEY_HOME}" "${GNOKEY_NAME:?set GNOKEY_NAME}" "${GNOKEY_PASS_FILE:?set GNOKEY_PASS_FILE}"
gnokey=${GNOKEY:-gnokey}
wait_min=${WAIT_MINUTES:-120}
here=$(cd "$(dirname "$0")/.." && pwd)

pkgpath="gno.land/p/$ns/rigging/$ver"
rlmpath="gno.land/r/$ns/cutloose/$ver"

say() { printf '%s\n' "$*"; }
# run prints a command and, unless this is a dry run, runs it.
run() {
  say "+ $*"
  if [ "$dry" = 0 ]; then "$@"; fi
}
query() { "$gnokey" query -remote "$rpc" "$@"; }

say "network $net ($chain, $rpc), version $ver, namespace $ns"
if [ "$dry" = 1 ]; then say "dry run: nothing is sent"; fi

# 1. build
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
say "== build"
nsbin="$work/ns"
(cd "$here/tools/ns" && ${GO:-go} build -o "$nsbin" .)
say "+ ns -to $ns -version $ver -out $work/build -verify"
(cd "$here" && "$nsbin" -to "$ns" -version "$ver" -out "$work/build" -verify ${GNO:+-gno "$GNO"})

# 2. stage only what is published: no tests, no filetests
stage() {
  src="$1"; dst="$2"
  mkdir -p "$dst"
  for f in "$src"/*.gno "$src"/gnomod.toml; do
    case "$f" in *_test.gno|*_filetest.gno) continue ;; esac
    cp "$f" "$dst/"
  done
}
stage "$work/build/p/rigging" "$work/stage/package"
stage "$work/build/r/cutloose" "$work/stage/realm"
say "staged: package $(ls "$work/stage/package" | wc -l) files, realm $(ls "$work/stage/realm" | wc -l) files"
if find "$work/stage" -name '*fixture*' | grep -q .; then say "the test fixture is in the stage; stopping"; exit 1; fi

# 3. the paths must be free, and say what the network charges
say "== network"
query auth/gasprice || true
if [ "$dry" = 0 ]; then
  query bank/balances/"$ns" || true
  for p in "$pkgpath" "$rlmpath"; do
    if query vm/qfile -data "$p" 2>&1 | grep -q '\.gno'; then say "$p is live already; stopping"; exit 1; fi
  done
else
  say "+ gnokey query vm/qfile -data $pkgpath   (must say not available)"
  say "+ gnokey query vm/qfile -data $rlmpath   (must say not available)"
fi

send() { # kind path dir gas fee deposit
  say "== send $1: $2"
  local cmd=("$gnokey" maketx addpkg -insecure-password-stdin -home "$GNOKEY_HOME" -remote "$rpc" -chainid "$chain"
    -pkgpath "$2" -pkgdir "$3" -gas-wanted "$4" -gas-fee "$5" -max-deposit "$6" -broadcast "$GNOKEY_NAME")
  say "+ ${cmd[*]}   (password from the file)"
  if [ "$dry" = 0 ]; then
    out=$( (cat "$GNOKEY_PASS_FILE"; echo) | "${cmd[@]}" 2>&1 )
    printf '%s\n' "$out" | grep -E '^(OK!|TX HASH|HEIGHT|GAS USED|STORAGE|Data:|Msg)' || printf '%s\n' "$out" | tail -5
    printf '%s\n' "$out" | grep -q '^OK!' || { say "the send failed; stopping"; exit 1; }
  fi
}

# live polls until the network lists the package's files: a parked package
# answers "not available" until an approver lets it go live.
live() {
  say "== wait until $1 is live (up to $wait_min minutes)"
  if [ "$dry" = 1 ]; then say "+ poll: gnokey query vm/qfile -data $1  every 15 s until it lists files"; return; fi
  local end=$(( $(date +%s) + wait_min * 60 ))
  while [ "$(date +%s)" -lt "$end" ]; do
    if query vm/qfile -data "$1" 2>&1 | grep -q 'gnomod.toml'; then say "$1 is live"; return; fi
    sleep 15
  done
  say "$1 is still not live after $wait_min minutes. It may still be parked; ask the approvers before sending anything else."
  exit 1
}

# 4 and 5. the package first, and the realm only when the package is live
send package "$pkgpath" "$work/stage/package" "$pkg_gas" "$pkg_fee" "$pkg_dep"
live "$pkgpath"
send realm "$rlmpath" "$work/stage/realm" "$rlm_gas" "$rlm_fee" "$rlm_dep"
live "$rlmpath"

# 6. what is live is what was built, and the house is the deploy key
say "== check"
if [ "$dry" = 1 ]; then
  say "+ compare each file of $pkgpath and $rlmpath (gnokey query vm/qfile -data <path>/<file>) with the staged copy"
  say "+ gnokey query vm/qeval -data '$rlmpath.House()'   (must be $ns)"
  exit 0
fi
# norm drops what the network adds to a file: the [addpkg] block of the module
# file, and blank lines at the end.
norm() { awk '/^\[addpkg\]/{exit} {a[NR]=$0} END{n=NR; while(n>0 && a[n]==""){n--}; for(i=1;i<=n;i++) print a[i]}'; }
bad=0
for pair in "$pkgpath:$work/stage/package" "$rlmpath:$work/stage/realm"; do
  p=${pair%%:*}; d=${pair#*:}
  for f in "$d"/*; do
    n=$(basename "$f")
    if diff <(query vm/qfile -data "$p/$n" 2>&1 | sed '1d;s/^data: //' | norm) <(norm < "$f") >/dev/null; then say "same: $p/$n"; else say "DIFFERENT: $p/$n"; bad=1; fi
  done
done
house=$(query vm/qeval -data "$rlmpath.House()" 2>&1 | grep -o 'g1[a-z0-9]\{38\}' | head -1 || true)
say "House() = $house"
if [ "$house" != "$ns" ]; then say "the house is not the deploy key; this realm is unusable and needs a new version"; bad=1; fi
[ "$bad" = 0 ] && say "deploy checks pass" || { say "deploy checks FAILED"; exit 1; }

# Steps after a deploy (by hand, not run here):
#   1. Check the daily caps with Limits(): the realm starts at 30 rigs a key, 400
#      rigs a day and 60 ghost levels a day (every visitor plays through the
#      house key, so the ghost cap is shared by all of them). A reset gives the
#      whole deposit of a hang back, so only a pair of twins a cut leaves
#      behind costs the house anything for good. To change them:
#        gnokey maketx call ... -pkgpath "$rlmpath" -func SetLimits -args 30 -args 400 -args 60
#   2. Give the relay the new realm path and a daily budget that fits the plays
#      expected: about 0.09 of a coin per play in fees (hang, cut, reset).
