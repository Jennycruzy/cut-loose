# Relay

A small Node service (Node 20 or newer, no dependencies) that signs `Hang`, `Cut` and `Reset` with the house key for visitors who have no wallet.

| Endpoint | Body | Does |
|---|---|---|
| `POST /api/token` | `{secret}` | says which token the secret stands for (free; nothing is sent to the chain) |
| `POST /api/hang` | `{secret, level}` | hangs a rig under the visitor's token |
| `POST /api/cut` | `{secret, rope}` | lets go of one rope |
| `POST /api/reset` | `{secret}` | takes the rig down and gets the deposit back |
| `GET /api/health` | | queue length, house balance, fee, budget, counters |

Every answer is JSON. A success carries `token`, `hash`, `height`, `gasUsed` and a gnoscan link in `explorer`. A refusal carries `ok: false`, a `code` and an `error` that says why: `bad_secret`, `bad_input`, `ip_rate_limit`, `token_rate_limit`, `budget_used`, `no_rig`, `chain_refused` (the realm said no, or would have, with its own text), `chain_unreachable`.

- **Secrets, not tokens.** A visitor's browser keeps a random secret (16 to 64 characters). The relay turns it into the token the chain sees: the first 24 hex characters of an HMAC-SHA-256 of the secret under a key only the relay holds (`CUTLOOSE_TOKEN_KEY`, or a file made next to the state file). A token read from a block is therefore no use to anyone: only the browser that holds the secret can cut or reset that rig through the relay. The realm itself cannot tell visitors of one signer apart, so this is the relay's job.
- **Free refusals.** Before it signs, the relay reads the realm (`Rig`, `Limits`, free queries) and refuses what the realm would refuse: a cut of a rope that is already cut, past the end or whose holder has fallen, a cut or reset with no rig, a hang when the day's caps are used. A refused transaction still costs its fee, so none is sent.
- One queue signs every transaction, so the account sequence never clashes.
- Limits per address and per visitor (a sliding minute), and a daily budget: the house balance may fall by at most `CUTLOOSE_BUDGET_UGNOT` (5 GNOT unless set) between 00:00 and 24:00 UTC. The day's starting balance is saved in the state file, so a restart is not a fresh budget. A reset is never refused for budget.
- Gas: 15 million per call. The fee is read from the chain's lowest price (`auth/gasprice`) when the relay starts and every ten minutes, times `CUTLOOSE_FEE_MARGIN` (2). Set `CUTLOOSE_GAS_FEE` to fix it instead.
- One log line per transaction: `tx kind=Cut level=3 token=ab12cd rope=1 hash=... gas=... ok` (or `err "reason"`), and one per refusal. Never a secret, never a whole token.
- A sweeper resets every rig idle for `CUTLOOSE_IDLE_MINUTES` (15 unless set), so deposits come back.
- CORS answers only `CUTLOOSE_SITE_ORIGIN`.
- The key stays in a gnokey home directory and a password file, both named by environment variables, never in the repository.

## Run

```
CUTLOOSE_RPC=https://rpc.example:443 CUTLOOSE_CHAIN_ID=... CUTLOOSE_PKG=gno.land/r/<namespace>/cutloose/<version> \
CUTLOOSE_KEY_HOME=/path/to/gnokey-home CUTLOOSE_KEY_NAME=... CUTLOOSE_PASS_FILE=/path/to/password-file \
CUTLOOSE_ADDRESS=g1... CUTLOOSE_SITE_ORIGIN=https://site.example node src/main.js
```

It listens on `127.0.0.1:8787` (`HOST`, `PORT`). Optional: `CUTLOOSE_GAS_WANTED` (one limit for every call; by default Hang 26000000, Cut 20000000, Reset 18000000), `CUTLOOSE_GAS_FEE`, `CUTLOOSE_FEE_MARGIN`, `CUTLOOSE_MAX_DEPOSIT` (1500000ugnot), `CUTLOOSE_BUDGET_UGNOT`, `CUTLOOSE_IP_PER_MIN`, `CUTLOOSE_TOKEN_PER_MIN`, `CUTLOOSE_SWEEP_SECONDS`, `CUTLOOSE_STATE_FILE` (keeps idle timers and the budget day across restarts), `CUTLOOSE_TOKEN_KEY`, `CUTLOOSE_TRUST_PROXY=1` (read the address from `X-Forwarded-For`), `CUTLOOSE_EXPLORER`.

## Tests

```
cd relay && node --test test/unit.test.js
```

The integration test runs the real relay against a local node with the realm loaded (see the variables at the top of `test/integration.test.js`): two clients cutting at the same moment, a rate-limit refusal, a budget refusal, and the sweeper freeing bytes.
