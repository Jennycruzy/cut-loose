# Cut Loose

Cut one rope, and gno.land decides what falls. This program never deletes an object: a cut only lets go of a rope, and the chain sweeps away whatever nothing holds any more.

**[Play now, no wallet](https://cutloose.vercel.app)** · [Demo video](https://youtu.be/OgG7qGtjfOU) · [Proof page](https://cutloose.vercel.app/proof/) · [The realm on gno.land mainnet](https://gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1)

## Judges: start here

| What to try | Where | Time | You need |
|---|---|---|---|
| Play a level on gno.land mainnet | [cutloose.vercel.app](https://cutloose.vercel.app): Hang, tap what will fall, Cut | 1 min | nothing |
| See the chain surprise you | Level 3: call the two lanterns, cut rope 0. They stay, because they hold each other | 1 min | nothing |
| Check a cut on the chain yourself | One `curl` in [Check a cut yourself](#check-a-cut-yourself) | 1 min | a terminal |
| See every rule run on mainnet | [The proof page](https://cutloose.vercel.app/proof/): blocks, transactions, the chain's answer for every object | 2 min | nothing |
| See the realm draw itself | [The realm on gnoweb](https://gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1) | 1 min | nothing |
| Play with your own wallet | [Three `gnokey` calls](#play-with-your-own-wallet) | 5 min | a funded key |
| Run the agreement test against the Gno VM | [Run the tests](#run-the-tests) | 10 min | Go 1.25 and `gno` |

## What it is

Lanterns, barrels and a chandelier hang in the rafters of a tavern, each on a rope from a hook or from another thing. `Cut` lets go of one rope. The only line in it that lets go of a hold is `*slot = nil`; the program never deletes an object itself. When the transaction ends, the Gno VM deletes every stored object that nothing holds any more.

You are asked to call the drop before you cut: which things will fall? Four things you can get wrong:

- **Plain fall.** Cut a rope and everything that hung only from it falls.
- **Shared hold.** A thing held by two ropes stays until both are cut.
- **Ghost pair.** Two things tied only to each other stay, even with nothing above them: the chain follows holds, not gravity. To let them fall, cut a rope between them while the rafters still reach them.
- **Hidden hold.** A thing listed somewhere else (a slice, an avl tree, a map) is held even with no rope above it.

## Demo video

[Watch the demo on YouTube](https://youtu.be/OgG7qGtjfOU) (under 3 minutes, recorded on gno.land mainnet): the problem, a full play on the live site, every rule, the guided untie, tonight's rigging, and how to check a cut on the chain yourself.

## Play

Play it at https://cutloose.vercel.app with no wallet and no account. Pick a level, hang the rigging, call which things will fall, and cut a rope. Every hang and cut is a real transaction on the network the site plays on (the table under "Where it is deployed" says which). Nothing falls on the page until the chain has answered "found" or "not found" for each thing, and the scorecard then says how many of your calls were right. You can keep cutting the other ropes of the same rigging; the page adds up your calls for the rigging and for the visit, and keeps your best rigging on your device. The proof page lists every rule with its transaction, block and the chain's answers, and each run opens the pages of its own network.

![Level 3, with two things called and a rope picked, before the cut](docs/play-called.png)
![The same rigging after the chain answered: both called things stayed, so each tag has a red cross and the headline reads 2 called, 0 right](docs/play-answered.png)

On a phone the scene comes first and the answer follows below it, with the object number on every tag:

![The same level on a phone, before the cut](docs/play-called-phone.png) ![After the answer on a phone: the two called twins stayed, shown with red crosses](docs/play-answered-phone.png)

Each thing has one name, given by the rigging package, and every tag, prompt, list and the result card uses it: a tag reads the name and the chain's object number (`Brass lantern #834`), and on a small screen the name is cut to its first word (`Brass #834`), which the package keeps different for every thing in a rigging; when a rigging is so wide that even that would shrink the tags below a readable size (level 6 on a narrow phone), the tag keeps the first word and the object numbers move to the lists under the answer, and the line above the Cut button says so. The levels are named for what hangs in them, and each level's one-line blurb is written by the package from the things that hang there (a test checks every blurb against its things), so neither gives the answer away. The realm's `Render` and `Levels()` show only the name and blurb until a rope has been cut; after the chain has answered, `Rig()` and the rig page also tell the rule (the level's `Title` and `Lesson`), and the scorecard shows it. `Rig()` also says, for each rope, whether it can still be cut (`live`): a rope inside a pair that nothing above holds any more is not live, and `Cut` refuses it.

Scoring is simple: a point for each thing you called that fell. After the answer each tag that was called or that fell carries one of three marks: a green tick (called, and it fell), a red cross (called, and it stayed) or a grey ring (it fell and you did not call it). The headline says it in the same words ("2 called · 1 right"). A thing you left alone that stayed has no mark and does not count, so calling nothing cannot score. If something stays with no rope above it, the page says so whether or not you called it. The guided untie is practice: neither of its cuts is scored or added to your record, nothing is asked of you but to press Cut, and no marks are shown. A reload picks the rigging up again from the chain, with the things you had tapped still tapped.

| Level | Name | Rule it shows |
|---|---|---|
| 1 | The brass lantern | Plain fall |
| 2 | The chandelier | Shared hold |
| 3 | The oak barrel | Ghost pair |
| 4 | The ledger | Hidden hold |
| 5 | The pocket | Two hooks, one pocket (a shared hold, kept alive past its last rope by a hidden hold in an avl tree) |
| 6 | The key ring | The whole tavern (a shared hold, a ghost pair and a hidden hold kept in a map) |
| 7 | Tonight’s rigging | Several rules in one rigging, new each night: a shared hold, a ghost pair and a hidden hold, drawn from the day number |

The places that keep things without a rope (the ledger, the pocket and the key ring) hang on the wall from the start, but what they list stays out of the realm's views and the page until a rope has been cut. Then dotted gold lines run from each place to every thing it holds. (Chain state is public; this keeps the puzzle in the views, not secret.)

Tonight's rigging keeps a streak in your browser (nothing is stored on the chain). After your first cut of it the page paints a result card to save or share: the headline, the rigging after the cut laid out as in the scene with the same three marks, the rule that fired, the block and the start of the transaction hash. "Copy your result" gives a short line with a square for each thing at stake (green, red, or white for a thing that fell without a call).

The networks (chain id, RPC, explorer, label) are one table in `web/js/config.js`, with one line saying which the game plays on; each receipt on the proof page links to its own network. Page tests: `node --test web/test/unit.test.js` needs only Node. `node web/test/e2e.mjs <site url>` plays every level live in headless Chrome, so it needs `google-chrome` (or set `CHROME` to its path).

## Where it is deployed

| Network | Chain | Realm | Package |
|---|---|---|---|
| gno.land mainnet (the site plays here) | `gnoland-1` | [`cutloose/v1`](https://gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1) | [`rigging/v1`](https://gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v1) |
| Onyx testnet | `onyx-1` | [`cutloose/v13`](https://onyx.testnets.gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v13) | [`rigging/v13`](https://onyx.testnets.gno.land/p/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/rigging/v13) |

Earlier Onyx deploys (`v0`, `v1`, `v3`, `v4`, `v5`, `v6`, `v7`, `v8`, `v9`, `v10`, `v11`, `v12`) stay on the chain as they were, under the same namespace (`g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc`). The proof page has a fresh run of every rule on mainnet `v1`, the same run on Onyx `v13`, and the earlier runs, each with its transactions and the chain's answers.

## Why this only works on gno.land

A Gno realm keeps its state as stored objects, and the chain collects them by hold counts when each transaction ends: an object that nothing holds any more is deleted, and so is what only it held. That is why `Cut` can let go of a reference with one assignment and never call a delete. On a chain like Ethereum, contract storage is only ever cleared by code that writes to it, so letting go of a reference frees nothing and there is no sweep to predict. The same rule also explains the surprises in this game: two things that hold only each other keep each other alive (a cycle is never reached), and a thing kept in a slice, an avl tree or a map stays while that container holds it.

## Check a cut yourself

Every thing in a rigging has an object number, shown on its tag as `#N`. The full object ID is the realm's ID, a colon and that number. Ask the node about it directly, with no help from this site. A thing that is still stored answers with its data; a thing the chain deleted answers `ObjectNotFoundError`.

Still stored (the tin lantern from the ghost-pair run on mainnet `v1`, shown on the proof page; nothing has ever removed it):

```
curl -s "https://rpc.gno.land/abci_query?path=%22vm/qobject_json%22&data=0x$(printf '%s' 03528af1272ee61819ad95a37eeff3d092d9bc8c:86 | xxd -p -c 200)"
```

Deleted (the brass lantern of the plain-fall run on mainnet `v1`, which fell when its rope was cut):

```
curl -s "https://rpc.gno.land/abci_query?path=%22vm/qobject_json%22&data=0x$(printf '%s' 03528af1272ee61819ad95a37eeff3d092d9bc8c:56 | xxd -p -c 200)"
```

The first prints `"Error": null` and a `Data` field (the object, with `RefCount` 1 inside once decoded from base64). The second prints `"Error": { "@type": "/vm.ObjectNotFoundError" }`. To check one of your own cuts, hover a tag on the page to see its full object ID and put that in the same command. These two are on gno.land mainnet.

## Play with your own wallet

The site hangs and cuts through a house key, so a visitor needs no wallet. You can also play the realm directly with your own key, with no help from the site. The realm's rule: the `token` you pass to `Hang`, `Cut` and `Reset` is the rig's key, and for anyone but the house it must be your own address. Your rig lives under that address, you pay for its bytes yourself, and a stranger who passes someone else's token (or acts on a rig that is not theirs) gets `this rig belongs to someone else: use your own address as the key`. A stranger's first hang stores about 7.3 KB (7,278 bytes measured on level 1, about 0.73 GNOT of deposit), so the call needs a deposit allowance. `Reset` gives back almost all of it, but not every byte: on the first play by an address `Cut` freed 1,716 bytes and `Reset` freed 3,638, so 1,924 bytes (about 0.19 GNOT) stay with the address. That is the address's entry in the daily-count table, which by design outlives `Reset` so that taking a rig down does not reset the day's limit. Later plays by the same address balance to within about 20 bytes.

Three calls on gno.land mainnet (replace `<addr>` with your address, which is also the token, and `<key>` with the name of your key in `gnokey`):

```
REALM=gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v1
CALL="-remote https://rpc.gno.land:443 -chainid gnoland-1 -gas-fee 52000ugnot -gas-wanted 26000000 -max-deposit 2000000ugnot -broadcast"

# hang level 1 under your address
gnokey maketx call -pkgpath $REALM -func Hang -args <addr> -args 1 $CALL <key>

# cut rope 0 (then ask the chain about each thing as in "Check a cut yourself")
gnokey maketx call -pkgpath $REALM -func Cut -args <addr> -args 0 $CALL <key>

# take the rig down and get the deposit back (all but the address's day-count entry, about 0.19 GNOT, kept after the first play)
gnokey maketx call -pkgpath $REALM -func Reset -args <addr> $CALL <key>
```

On the Onyx testnet the same three calls work with `REALM=gno.land/r/g1ac5vadt60742hxduwg7rldmhhsgn69yxdwcssc/cutloose/v13` and `-remote https://rpc.onyx.testnets.gno.land:443 -chainid onyx-1` in `CALL`; there the GNOT comes from the faucet. On mainnet the fees and the deposit are real GNOT.

The gas limit is about one and a half times the most any call used when measured over levels 1 to 6 and sixty nights of tonight's rigging, each hung over the rig before it: `Hang` at most 17.1 million (11.6 million on the fixed levels), `Cut` at most 12.8 million (9.5 million), `Reset` at most 11.8 million (7.9 million). A `Cut` or `Reset` needs only 20 million or 18 million, and the site's relay asks for exactly those limits; the one number above is the largest. At the node's lowest price (1 ugnot for every 1,000 gas) the limit costs 0.026 GNOT, and the fee given above is twice that.

The realm's page on gnoweb has an Actions tab that builds the same three calls in a form, with the same arguments. To read your rig, evaluate `Rig("<addr>")` there or with `gnokey query vm/qeval`.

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
- `Cut` refuses a rope that does not exist, a rope that is already cut, and a rope that nothing reaches any more (its holder fell, or sits out of reach in a ghost pair).
- **Daily caps, and who they bind.** The tavern's caps are for the house key only, because it pays for the visitors it hangs for: at most 400 rigs a day over all its tokens, and at most 60 ghost levels (3, 6 and tonight's rigging) a day (the realm starts at 60 on its own, because every visitor plays through the house key and each pair of twins a cut leaves behind costs the house about 0.08 GNOT for good). A single house token hangs at most 30 rigs a day, counted in its rig, so a `Reset` starts that count again; the tavern cap is what bounds the house. Everyone else pays for their own rigs and has a limit of their own per address, 30 a day, kept apart from the rig, so a `Reset` does not clear it. What a stranger hangs never uses up the tavern's caps, so a stranger cannot block the house. The house key can change the caps with `SetLimits` (a day limit of 0 pauses the house).
- **Ghost pairs stay until untied.** Two things that hold only each other stay in storage while the rafters no longer reach them. `Reset` and a new `Hang` over a rig untie everything the rig still reaches first, so twins that were never orphaned are swept with the rest and their deposit comes back. A pair that a cut has already orphaned is out of reach: nothing holds a way to it any more, so it stays in storage for good (about 0.08 GNOT of deposit each). To see twins go, cut the rope that ties one twin to the other first, then the rope above them; the game offers this after a ghost pair surprises you.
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

It writes filetests for 200 random riggings (with ghost pairs and hidden holds), for levels 1 to 6 and for a run of nightly riggings through the real realm (14 by default; CI runs `-days 60`, which is the run the proof page reports). For every rope it hangs a fresh rig, cuts that rope, reads the object IDs the VM deleted from the store log, maps them to things, and requires the set to equal what the predictor said.

## Storage

A rig is small on purpose, because the account that hangs it pays for the bytes it stores until the rig is reset. A thing carries no name and no kind: only its slots. Names come from the shape of the level. One hang stores about 4.0 to 7.3 KB depending on the level (4,026 to 7,278 bytes measured over the live runs, the top one on level 1 hung by a stranger's first play; at 100 ugnot a byte that is 0.40 to 0.73 GNOT), and `Reset` gives it back, except for a ghost pair a cut has already orphaned (about 0.075 to 0.08 GNOT, kept for good). The deposit comes from the house account that signs for the visitors, not from the visitor. The ghost pair is the cost that is kept on purpose: the default first cut on level 3, a cut on level 6 and a cut on tonight's rigging can each leave a pair of twins that nothing reaches any more, and the chain keeps them for good. Each stranded pair costs the house about 0.075 to 0.08 GNOT, never returned, and the house hangs at most 60 ghost levels a day, so the most it can leave behind in a day is about 4.8 GNOT. `Stranded()` counts the pairs, and the game's ghost lesson depends on that cut, so it stays. An address that plays with its own key also keeps about 1.9 KB (about 0.19 GNOT) after `Reset`: its entry in the daily-count table, which outlives `Reset` on purpose (the first play by one address stored 7,278 bytes, `Cut` freed 1,716 and `Reset` freed 3,638; later plays balance to within about 20 bytes).

## Deploying under a namespace

The paths in the repository use a placeholder namespace. A chain only lets an account publish under its own, so a deploy build is a rewritten copy:

```
(cd tools/ns && go build -o ../../ns-bin .)
./ns-bin -to <namespace> -version v13 -out ../deploy-copy -verify
```

`-version` is required (there is no default): it sets the version suffix of the package and realm paths (`rigging/v13`, `cutloose/v13`), and the realm's own page links are rewritten along with the import paths. `-verify` runs the tests on the copy and requires every filetest output to match the source. The test-only realm is used for that and is removed from the output, and the tool prints the two paths to publish.

`tools/deploy.sh` does the whole deploy for one network from a table of chain ids and nodes:

```
GNOKEY_HOME=... GNOKEY_NAME=... GNOKEY_PASS_FILE=... tools/deploy.sh -n onyx -v v13 -t <namespace address> --dry-run
```

It builds and verifies the copy, publishes only the package and the realm, waits until the package is live (a network may park a package until an approver lets it go live, and the storage deposit is taken then), only then publishes the realm and waits again, and finally compares every deployed file with the build and checks that `House()` is the deploy key. `-n mainnet` uses `gnoland-1`; `--dry-run` prints every command and sends nothing.

## How a cut is read back

Every thing is stored as one object: an array of slots, each slot holding the thing below it. After a cut, a lookup of each object number on the chain answers either the object or "not found". The realm also answers `Rig(key)` with its own view as JSON and draws the rigging with `Render` as an SVG.
