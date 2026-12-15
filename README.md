# Cut Loose

Cut one rope, and gno.land decides what falls. This program has no delete code: the chain sweeps away whatever nothing holds any more.

## What it is

Lanterns, barrels and a chandelier hang in the rafters of a tavern, each on a rope from a hook or from another thing. `Cut` lets go of one rope. It runs one line, `*slot = nil`, and nothing else. When the transaction ends, the Gno VM deletes every stored object that nothing holds any more.

You are asked to call the drop before you cut: which things will fall? Four things you can get wrong:

- **Plain fall.** Cut a rope and everything that hung only from it falls.
- **Shared hold.** A thing held by two ropes stays until both are cut.
- **Ghost pair.** Two things tied only to each other are never removed, even with nothing above them. The chain follows holds, not gravity.
- **Hidden hold.** A thing listed somewhere else (a slice, an avl tree, a map) is held even with no rope above it.

## Demo video

[Watch the demo on YouTube](https://youtu.be/gSuVMN5C_bU) (4 minutes): the problem, a full play on the live site, every rule, and how to check a cut on the chain yourself.

## Play

Play it at https://cutloose.38-49-216-59.sslip.io with no wallet and no account. Pick a level, hang the rigging, call which things will fall, and cut a rope. Every hang and cut is a real transaction on the Onyx testnet. Nothing falls on the page until the chain has answered "found" or "not found" for each thing, and the scorecard then says how many of your calls were right. You can keep cutting the other ropes of the same rigging; the page adds up your calls for the rigging and for the visit, and keeps your best rigging on your device. The proof page lists every rule with its transaction, block and the chain's answers.

![The twins, with two things called and a rope picked, before the cut](docs/play-called.png)
![The same rigging after the chain answered: ticks and crosses on every tag](docs/play-answered.png)

The levels are named for what hangs in them, so the name never gives the answer away. The names and the one-line blurbs are written in the rigging package itself (`p/rigging/levels.gno`), and the realm's `Render` and `Levels()` show only those until a rope has been cut. After the chain has answered, `Rig()` and the rig page also tell the rule (the level's `Title` and `Lesson`), and the scorecard shows it.

| Level | Name | Rule it shows |
|---|---|---|
| 1 | The brass lantern | Plain fall |
| 2 | The chandelier | Shared hold |
| 3 | The twins | Ghost pair |
| 4 | The ledger | Hidden hold |
| 5 | The pocket | Two hooks, one pocket (a shared hold and a hidden hold kept in an avl tree) |
| 6 | The key ring | The whole tavern (a shared hold, a ghost pair and a hidden hold kept in a map) |
| 7 | Tonight’s rigging | Any rule, new each night |

The places that keep things without a rope (the ledger, the pocket and the key ring) hang on the wall with a dotted gold thread to every thing they hold, from the moment the rigging is hung. The threads are drawn from the realm's own data.

The network (chain id, RPC, realm path) is set in one file, `web/js/config.js`. The page tests run with `node --test web/test/unit.test.js`, and `node web/test/e2e.mjs <site url>` drives headless Chrome through the three pages and plays every level live.

## On the Onyx testnet

| What | Where |
|---|---|
| Chain | `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land` |
| Realm | [`gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1) |
| Package | [`gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v1`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v1) |
| First deploy | [`cutloose/v0`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v0) and [`rigging/v0`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v0), left on the chain as they were |
| Receipts | every rule run live on `v1` (and on the first deploy), with its transaction and the chain's answers, on the site's proof page |

## Why this only works on gno.land

A Gno realm keeps its state as stored objects, and the chain collects them by hold counts when each transaction ends: an object that nothing holds any more is deleted, and so is what only it held. That is why `Cut` can be one line that lets go of a reference and never calls a delete. On a chain like Ethereum, contract storage is only ever cleared by code that writes to it, so letting go of a reference frees nothing and there is no sweep to predict. The same rule also explains the surprises in this game: two things that hold only each other keep each other alive (a cycle is never reached), and a thing kept in a slice, an avl tree or a map stays while that container holds it.

## Check a cut yourself

Every thing in a rigging has an object number, shown on its tag as `#N`. The full object ID is the realm's ID, a colon and that number. Ask the node about it directly, with no help from this site. A thing that is still stored answers with its data; a thing the chain deleted answers `ObjectNotFoundError`.

Still stored (a twin lantern from the ghost-pair run on the proof page, which nothing has ever removed):

```
curl -s "https://rpc.onyx.testnets.gno.land/abci_query?path=%22vm/qobject_json%22&data=0x$(printf '%s' 077d87f2f6f02e9a6189e966111428e95d6fd27a:109 | xxd -p -c 200)"
```

Deleted (the brass lantern of the plain-fall run, which fell when its rope was cut):

```
curl -s "https://rpc.onyx.testnets.gno.land/abci_query?path=%22vm/qobject_json%22&data=0x$(printf '%s' 077d87f2f6f02e9a6189e966111428e95d6fd27a:85 | xxd -p -c 200)"
```

The first prints `"Error": null` and a `Data` field (the object, with `RefCount` 1 inside once decoded from base64). The second prints `"Error": { "@type": "/vm.ObjectNotFoundError" }`. To check one of your own cuts, hover a tag on the page to see its full object ID and put that in the same command.

## Layout

| Path | What it holds |
|---|---|
| `p/rigging` | The pure package: things, the six teaching levels, the nightly generator seeded by day number, the sweep predictor, JSON and SVG drawing |
| `r/cutloose` | The realm: `Hang`, `Cut`, `Reset`, `Rig`, `Levels`, `Render`, the caller rule and the daily budget |
| `tests/fixture` | A small realm used only by the agreement test |
| `tools/agree` | The agreement test |
| `relay` | The service that signs for visitors without a wallet: a queue, limits, a daily budget and an idle sweeper |
| `web` | The site: landing page, the game, the proof page, and the page tests (plain HTML, CSS and JS, no build step) |
| `tools/ns` | Copies the packages under a deploy namespace and runs the tests on the copy |

## The rules of the realm

- A rig is kept under a key. The house key (the account that deployed the realm) acts on short tokens of 8 to 32 characters, `a-z` and `0-9`. Anyone else acts only on the key that is their own address. Nobody else can cut a rig.
- Levels run from 1 to 7. Levels 1 to 6 teach in order; level 7 is tonight's rigging, drawn from the day number.
- `Cut` refuses a rope that does not exist, a rope that is already cut, and a rope whose holder has already fallen.
- Each key hangs at most 30 rigs a day, the tavern at most 400, and ghost levels at most 60. The house key can change these with `SetLimits`.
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

A rig is small on purpose, because the account that hangs it pays for the bytes it stores until the rig is reset. A thing carries no name and no kind: only its slots. Names come from the shape of the level. One hang stores about 3 to 5.7 KB depending on the level, and `Reset` gives it back.

## Deploying under a namespace

The paths in the repository use a placeholder namespace. A chain only lets an account publish under its own, so a deploy build is a rewritten copy:

```
(cd tools/ns && go build -o ../../ns-bin .)
./ns-bin -to <namespace> -version v1 -out ../deploy-copy -verify
```

`-version` sets the version suffix of the package and realm paths (`rigging/v1`, `cutloose/v1`); the default is `v0`. The realm's own page links (`/r/<namespace>/cutloose/v1`) are rewritten along with the import paths.

`-verify` runs the tests on the copy and requires every filetest output to match the source.

## How a cut is read back

Every thing is stored as one object: an array of slots, each slot holding the thing below it. After a cut, a lookup of each object number on the chain answers either the object or "not found". The realm also answers `Rig(key)` with its own view as JSON and draws the rigging with `Render` as an SVG.
