# Cut Loose

Cut one rope, and gno.land decides what falls. This program has no delete code: the chain sweeps away whatever nothing holds any more.

## What it is

Lanterns, barrels and a chandelier hang in the rafters of a tavern, each on a rope from a hook or from another thing. `Cut` lets go of one rope. The only line in it that lets go of a hold is `*slot = nil`; the program has no delete code. When the transaction ends, the Gno VM deletes every stored object that nothing holds any more.

You are asked to call the drop before you cut: which things will fall? Four things you can get wrong:

- **Plain fall.** Cut a rope and everything that hung only from it falls.
- **Shared hold.** A thing held by two ropes stays until both are cut.
- **Ghost pair.** Two things tied only to each other are never removed, even with nothing above them. The chain follows holds, not gravity.
- **Hidden hold.** A thing listed somewhere else (a slice, an avl tree, a map) is held even with no rope above it.

## Demo video

[Watch the demo on YouTube](https://youtu.be/gSuVMN5C_bU) (4 minutes): the problem, a full play on the live site, every rule, and how to check a cut on the chain yourself.

## Play

Play it at https://cutloose.38-49-216-59.sslip.io with no wallet and no account. Pick a level, hang the rigging, call which things will fall, and cut a rope. Every hang and cut is a real transaction on the network the site plays on (the table under "Where it is deployed" says which). Nothing falls on the page until the chain has answered "found" or "not found" for each thing, and the scorecard then says how many of your calls were right. You can keep cutting the other ropes of the same rigging; the page adds up your calls for the rigging and for the visit, and keeps your best rigging on your device. The proof page lists every rule with its transaction, block and the chain's answers, and each run opens the pages of its own network.

![The twins, with two things called and a rope picked, before the cut](docs/play-called.png)
![The same rigging after the chain answered: ticks and crosses on every tag](docs/play-answered.png)

Tags name each thing and give its object number on the chain (`lantern #834`); when a rigging has two things of one kind, the tag carries the name (`Gilded bell`) and the number shows on hover and in the lists. The levels are named for what hangs in them, so the name never gives the answer away. The names and the one-line blurbs are written in the rigging package itself (`p/rigging/levels.gno`), and the realm's `Render` and `Levels()` show only those until a rope has been cut, and never say which levels hold a ghost pair. After the chain has answered, `Rig()` and the rig page also tell the rule (the level's `Title` and `Lesson`), and the scorecard shows it.

| Level | Name | Rule it shows |
|---|---|---|
| 1 | The brass lantern | Plain fall |
| 2 | The chandelier | Shared hold |
| 3 | The twins | Ghost pair |
| 4 | The ledger | Hidden hold |
| 5 | The pocket | Two hooks, one pocket (a shared hold, kept alive past its last rope by a hidden hold in an avl tree) |
| 6 | The key ring | The whole tavern (a shared hold, a ghost pair and a hidden hold kept in a map) |
| 7 | Tonight’s rigging | Several rules in one rigging, new each night: a shared hold, a ghost pair and a hidden hold, drawn from the day number |

The places that keep things without a rope (the ledger, the pocket and the key ring) hang on the wall from the moment the rigging is hung, but what they list is not shown: the realm's `Rig()` and the page give only the place until a rope has been cut. After the first cut the page draws a dotted gold thread from each place to every thing it holds, from the realm's own data. (The chain's state is public, so this keeps the puzzle in the realm's views and the page, not secret.)

Tonight's rigging keeps a streak in your browser (nights in a row, nothing stored on the chain) and, after your first cut of it, paints a result card with your calls, the rule that fired, the block and the transaction link, which you can save or share as a picture.

The networks (chain id, RPC, explorer, label) are a table in one file, `web/js/config.js`, with one line that says which one the game plays on. Every receipt on the proof page names its own network and builds its links from that, so a run on one chain keeps opening that chain's pages. The page tests run with `node --test web/test/unit.test.js`, and `node web/test/e2e.mjs <site url>` drives headless Chrome through the three pages and plays every level live.

## Where it is deployed

<!-- mainnet: when the realm is live on gnoland-1, add its realm path, package path, chain id and the curl pair below -->

| Network | Chain | Realm | Package |
|---|---|---|---|
| gno.land mainnet | `gnoland-1`, RPC `https://rpc.gno.land` | | |
| Onyx testnet (the site plays here now) | `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land` | [`gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v4`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v4) | [`gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v4`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v4) |

Earlier deploys stay on Onyx as they were: [`cutloose/v3`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v3) with [`rigging/v3`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v3), [`cutloose/v1`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1) with [`rigging/v1`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v1), and [`cutloose/v0`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v0) with [`rigging/v0`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v0). The proof page has a fresh run of every rule on `v4` and the earlier runs on `v3`, `v1` and `v0`, each with its transaction and the chain's answers.

## Why this only works on gno.land

A Gno realm keeps its state as stored objects, and the chain collects them by hold counts when each transaction ends: an object that nothing holds any more is deleted, and so is what only it held. That is why `Cut` can let go of a reference with one assignment and never call a delete. On a chain like Ethereum, contract storage is only ever cleared by code that writes to it, so letting go of a reference frees nothing and there is no sweep to predict. The same rule also explains the surprises in this game: two things that hold only each other keep each other alive (a cycle is never reached), and a thing kept in a slice, an avl tree or a map stays while that container holds it.

## Check a cut yourself

Every thing in a rigging has an object number, shown on its tag as `#N`. The full object ID is the realm's ID, a colon and that number. Ask the node about it directly, with no help from this site. A thing that is still stored answers with its data; a thing the chain deleted answers `ObjectNotFoundError`.

Still stored (twin lantern A from the ghost-pair run on `v4`, shown on the proof page; nothing has ever removed it):

```
curl -s "https://rpc.onyx.testnets.gno.land/abci_query?path=%22vm/qobject_json%22&data=0x$(printf '%s' 0930f5576ec22f4e566ab1b2b09551af3d8635a4:64 | xxd -p -c 200)"
```

Deleted (the brass lantern of the plain-fall run on `v4`, which fell when its rope was cut):

```
curl -s "https://rpc.onyx.testnets.gno.land/abci_query?path=%22vm/qobject_json%22&data=0x$(printf '%s' 0930f5576ec22f4e566ab1b2b09551af3d8635a4:46 | xxd -p -c 200)"
```

The first prints `"Error": null` and a `Data` field (the object, with `RefCount` 1 inside once decoded from base64). The second prints `"Error": { "@type": "/vm.ObjectNotFoundError" }`. To check one of your own cuts, hover a tag on the page to see its full object ID and put that in the same command. These two are on Onyx; the same pair for mainnet goes in the table above once it is live.

## Layout

| Path | What it holds |
|---|---|
| `p/rigging` | The pure package: things, the six teaching levels, the nightly generator seeded by day number, the sweep predictor, JSON and SVG drawing |
| `r/cutloose` | The realm: `Hang`, `Cut`, `Reset`, `Rig`, `Levels`, `Render`, the caller rule, the daily caps and a two-step hand-over of the house |
| `tests/fixture` | A small realm used only by the agreement test |
| `tools/agree` | The agreement test |
| `relay` | The service that signs for visitors without a wallet: a queue, a secret per browser, limits, a saved daily budget, free refusals and an idle sweeper |
| `web` | The site: landing page, the game, the proof page, and the page tests (plain HTML, CSS and JS, no build step) |
| `tools/ns` | Copies the packages under a deploy namespace and version and runs the tests on the copy |
| `tools/deploy.sh` | Publishes the package, waits until it is live, then the realm, then checks the files and the house, on Onyx or mainnet; `--dry-run` prints every command |

## The rules of the realm

- A rig is kept under a key. The house key (the account that deployed the realm) acts on short tokens of 8 to 32 characters, `a-z` and `0-9`. Anyone else acts only on the key that is their own address, so no other address can cut, reset or replace a rig it does not own.
- Levels run from 1 to 7. Levels 1 to 6 teach in order; level 7 is tonight's rigging, drawn from the day number.
- `Cut` refuses a rope that does not exist, a rope that is already cut, and a rope whose holder has already fallen.
- **Daily caps, and who they bind.** The tavern's caps are for the house key only, because it pays for the visitors it hangs for: at most 400 rigs a day over all its tokens, and at most 10 ghost levels (3, 6 and tonight's rigging) a day (the realm starts at 10 and the deploy steps raise it to 40, because every visitor plays through the house key). A single house token hangs at most 30 rigs a day, counted in its rig, so a `Reset` starts that count again; the tavern cap is what bounds the house. Everyone else pays for their own rigs and has a limit of their own per address, 30 a day, kept apart from the rig, so a `Reset` does not clear it. What a stranger hangs never uses up the tavern's caps, so a stranger cannot block the house. The house key can change the caps with `SetLimits` (a day limit of 0 pauses the house).
- **Ghost pairs stay until untied.** Two things that hold only each other are never removed. `Reset` and a new `Hang` over a rig untie everything the rig still reaches first, so twins that were never orphaned are swept with the rest and their deposit comes back. A pair that a cut has already orphaned is out of reach: nothing holds a way to it any more, so it stays in storage for good (about 0.08 GNOT of deposit each). To see twins go, cut the rope that ties one twin to the other first, then the rope above them; the game offers this after a ghost pair surprises you.
- **What the caller rule protects.** A short token is public: it is a call argument and it sits in every `Hang`, `Cut` and `Reset` event, and the house key acts on any valid one. The realm therefore cannot tell the visitors of a program that signs for the house apart. The relay does that instead: each browser keeps a random secret, and the relay turns it into the token with an HMAC under a key only it holds, so a token read from a block is no use to anyone else.
- `Stranded()` reports, as JSON, how many ghost pairs this realm has left on the chain for good (a cut that took away the last way to reach a pair that still holds itself). It only counts up. The site reads it live.
- The house hands over in two steps: `ProposeHouse` names the new address, and only that address can `AcceptHouse`, so a mistyped address cannot lock the house out.
- No free text is stored. Things have fixed names.

## Run the tests

You need `gno` built from the gno repository (CI uses commit `a9d308e52cfb7935e4462b68a004b83edfc394f3`) and Go 1.25.

```
gno test ./...
```

That runs the unit tests and the filetests: one filetest for each rule and for each refusal, with the store log of the VM written into the expected output.

The agreement test checks the predictor against the VM itself:

```
(cd tools/agree && go build -o ../../agree-bin .)
./agree-bin
```

It writes filetests for 200 random riggings (with ghost pairs and hidden holds), for levels 1 to 6 and for a run of nightly riggings through the real realm. For every rope it hangs a fresh rig, cuts that rope, reads the object IDs the VM deleted from the store log, maps them to things, and requires the set to equal what the predictor said.

## Storage

A rig is small on purpose, because the account that hangs it pays for the bytes it stores until the rig is reset. A thing carries no name and no kind: only its slots. Names come from the shape of the level. One hang stores about 4.0 to 7.2 KB depending on the level (4,026 to 7,204 bytes measured over the live runs; at 100 ugnot a byte that is 0.40 to 0.72 GNOT), and `Reset` gives it back, except for a ghost pair a cut has already orphaned (about 0.075 to 0.08 GNOT, kept for good). The deposit comes from the house account that signs for the visitors, not from the visitor.

## Deploying under a namespace

The paths in the repository use a placeholder namespace. A chain only lets an account publish under its own, so a deploy build is a rewritten copy:

```
(cd tools/ns && go build -o ../../ns-bin .)
./ns-bin -to <namespace> -version v4 -out ../deploy-copy -verify
```

`-version` is required (there is no default): it sets the version suffix of the package and realm paths (`rigging/v4`, `cutloose/v4`), and the realm's own page links are rewritten along with the import paths. `-verify` runs the tests on the copy and requires every filetest output to match the source. The test-only realm is used for that and is removed from the output, and the tool prints the two paths to publish.

`tools/deploy.sh` does the whole deploy for one network from a table of chain ids and nodes:

```
GNOKEY_HOME=... GNOKEY_NAME=... GNOKEY_PASS_FILE=... tools/deploy.sh -n onyx -v v4 -t <namespace address> --dry-run
```

It builds and verifies the copy, publishes only the package and the realm, waits until the package is live (a network may park a package until an approver lets it go live, and the storage deposit is taken then), only then publishes the realm and waits again, and finally compares every deployed file with the build and checks that `House()` is the deploy key. `-n mainnet` uses `gnoland-1`; `--dry-run` prints every command and sends nothing.

## How a cut is read back

Every thing is stored as one object: an array of slots, each slot holding the thing below it. After a cut, a lookup of each object number on the chain answers either the object or "not found". The realm also answers `Rig(key)` with its own view as JSON and draws the rigging with `Render` as an SVG.
