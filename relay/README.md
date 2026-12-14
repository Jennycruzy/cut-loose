# Relay

A small Node service (Node 20 or newer, no dependencies) that signs `Hang`, `Cut` and `Reset` with the house key for visitors who have no wallet.

| Endpoint | Body | Does |
|---|---|---|
| `POST /api/hang` | `{token, level}` | hangs a rig under the token |
| `POST /api/cut` | `{token, rope}` | lets go of one rope |
| `POST /api/reset` | `{token}` | takes the rig down and gets the deposit back |
| `GET /api/health` | | queue length, house balance, budget, counters |

Every answer is JSON. A success carries `hash`, `height`, `gasUsed` and a gnoscan link in `explorer`. A refusal carries `ok: false`, a `code` and an `error` that says why: `bad_token`, `bad_input`, `ip_rate_limit`, `token_rate_limit`, `budget_used`, `chain_refused` (the realm said no, with its own text), `chain_unreachable`.

- One queue signs every transaction, so the account sequence never clashes.
- Limits per address and per token (a sliding minute), and a daily budget: the house balance may fall by at most `CUTLOOSE_BUDGET_UGNOT` between 00:00 and 24:00 UTC. A reset is never refused for budget.
- A sweeper resets every token that has been idle for `CUTLOOSE_IDLE_MINUTES`, so deposits come back.
- CORS answers only `CUTLOOSE_SITE_ORIGIN`.
- The key stays in a gnokey home directory and a password file, both named by environment variables, never in the repository.

## Run

```
CUTLOOSE_RPC=https://rpc.example:443 CUTLOOSE_CHAIN_ID=... CUTLOOSE_PKG=gno.land/r/<namespace>/cutloose/v0 \
CUTLOOSE_KEY_HOME=/path/to/gnokey-home CUTLOOSE_KEY_NAME=... CUTLOOSE_PASS_FILE=/path/to/password-file \
CUTLOOSE_ADDRESS=g1... CUTLOOSE_SITE_ORIGIN=https://site.example node src/main.js
```

It listens on `127.0.0.1:8787` (`HOST`, `PORT`). Optional: `CUTLOOSE_GAS_FEE`, `CUTLOOSE_GAS_WANTED`, `CUTLOOSE_MAX_DEPOSIT`, `CUTLOOSE_IP_PER_MIN`, `CUTLOOSE_TOKEN_PER_MIN`, `CUTLOOSE_SWEEP_SECONDS`, `CUTLOOSE_STATE_FILE` (keeps idle timers across restarts), `CUTLOOSE_TRUST_PROXY=1` (read the address from `X-Forwarded-For`), `CUTLOOSE_EXPLORER`.

## Tests

```
cd relay && node --test test/unit.test.js
```

The integration test runs the real relay against a local node with the realm loaded (see the variables at the top of `test/integration.test.js`): two clients cutting at the same moment, a rate-limit refusal, a budget refusal, and the sweeper freeing bytes.
