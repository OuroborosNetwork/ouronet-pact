# Deploy/PureV69 — DEPLOY CARD

> ## STATUS 2026-12-09 — BUILT, GATE GREEN, **NOT SENT**
>
> Two transactions. Nothing has been sent. Resume with the owner present.

**What this round does:** retires the UrStoa vault's **last-claimant dust sweep** and replaces it
with the Unity Vesta Vault's **recycle-at-creation** model, so no payout reads a counter.

| | |
|---|---|
| transactions | **2** — `00` (coin, **all ten chains**) → `01` (`O-UI-TWO`, **chain 0**) |
| modules | **coin** (native, root ns) + **O-UI-TWO** (`ouronet-ns`, dot-pin closure) |
| interfaces shipped | **0** — `coin`'s five and `OUiTwoV1` are all live and unchanged |
| tables created | **0** — neither file contains a `create-table` (verified: 0 occurrences) |
| schema fields added | **1** — `UrStoaVaultSchema.zombie-rewards` |
| fix transactions | **0 separate** — the vault repair rides **inside `00`**, and must |
| measured gas | `00` exec **126,056** + size **~293** ≈ **126 K / 2 M**; `01` ~45 K, size ~0 |
| verified | gate **GREEN**, 44,609 assertions · canary green · Stage00a **28/28** |

---

## Why the round exists

`URC_URV|ClaimableRewards` used to pay the **whole vault** to whichever claimant happened to be
last, to flush rounding dust no ordinary collect could reach:

```pact
(if (and (= (UR_URV|VaultUnclaimedCount) 1) (> available 0.0))
    (UR_URV|VaultSupply)      ;; <-- the ENTIRE pot
    available)
```

That makes `unclaimed-count` a **price input**, not a statistic. It is delta-maintained across
inject / stake / unstake / collect, and both 2026-11-09 repairs in the vault schema exist only
because of this branch. If the count ever read 1 while two accounts were genuinely owed, the
first of them took everything — **116,885 STOA** of standing exposure when this was measured.

The vault now follows `stoa-ns.UNITY`: each remainder is computed **where it arises** and parked
in `zombie-rewards` — at injection (`effective − gained×score`) and at payout
(`exact − floor(exact)`). `stoa-supply` is therefore exactly the sum of outstanding claims, the
vault empties to zero, and there is nothing for a sweep to chase. Parked dust is a **deferral,
not a write-off**: the next injection adds it back to the pot.

## The repair is NOT optional, and it must stay inside `00`

Measured on mainnet chain 0, 2026-12-09:

```
STOA balance   116818.652844718452
stoa-supply    116818.652844718452
sum of claims  116818.552974961352
                   0.099869757100   <- booked as owed, reachable ONLY by the sweep
```

**Removing the sweep without the repair strands that STOA for ever.** Nothing else can reach it
once the branch is gone, so the code change and the repair are one act. **No STOA moves** — the
repair only re-labels what the vault already holds, splitting it into *owed* and *not yet
distributable*.

And it must ride **inside the same transaction as the module**, because the upgrade adds a column
the **coinbase path reads every block on chain 0**. Sent as two transactions, the upgrade lands,
every subsequent coinbase aborts, chain 0 stops producing blocks, and the repair can no longer be
submitted **at all** — a transaction needs a block. That is the 2026-11-09 outage, ~16 h and a
fleet-wide rollback.

Two independent defences, both measured rather than assumed:

1. `UR_URV|VaultZombie` reads the row as an **object** and tests `contains` before `at`.
   `with-default-read` defaults an absent **row**, not an absent **column**, and `try` does not
   catch it either — both pinned by `REPL/modules/S1-UNCLAIMED.repl` `<<TX-S1-COL>>`.
2. The repair runs in this transaction, so the column exists from the next block onward.

`REPL/CANARY-coin-upgrade.repl` is the only test that can see this class: it loads the
**pre-upgrade** module, seeds an old-schema row, applies **this artefact**, and runs
`coin.coinbase`. Green, 10 assertions.

---

## Send order

### `00_deploy.pact` → **ALL TEN CHAINS (0–9)**, `coin` governance

One transaction per chain, the **same file**. `coin`'s governance is `GOV|STOA_MASTERS` —
`enforce-one` over seven master keysets, so **one** master signature suffices, and it must be
signed **unscoped** (a signature scoped to a capability does not satisfy a bare `enforce-guard`).

The repair block is a **no-op off chain 0** and that is load-bearing: every vault reader enforces
`UEV_ChainZero`, and chains 1–9 have the vault **table** with **no row**, so an `update ... USV`
there would fail with *row not found* — and because the repair rides inside the upgrade, that
failure would take the **module upgrade down with it on nine chains**, splitting the network
across two coin versions with cross-chain broken. The chain-id test therefore comes **first**.

The module hash is computed over the `(module …)` form, **not** the transaction, so appending the
repair changes no hash — all ten chains report an identical `describe-module` hash, which is what
cross-chain transfers require.

### `01_deploy.pact` → **CHAIN 0**, `ouronet-ns` Demiurgoi keyset

`O-UI-TWO`, module-only, **source unchanged**. It is here because of the **dot-pin closure**, not
because anything in it was edited.

`URC_UrStoa` dot-calls `coin.URC_URV|ClaimableRewards` and `coin.UR_URV|UserSupply`. A dot call
records coin's dependency closure — **carrying coin's hash** — inside `O-UI-TWO` at *its* deploy
time. Both of those read `URV|UrStoaVault*`, so after `00` lands the pinned copy touches a coin
table, Pact demands the superseded hash be blessed, **`coin.pact` contains zero `bless` forms**
(checked), and the call aborts:

```
Execution aborted, hash not blessed for module: coin
```

**Verified live on 2026-12-09:** `O-UI-TWO.URC_UrStoa` answers **today**, returning
`vault-stoa-supply 116910.44` — so its pin is the **current** coin hash and this upgrade breaks
it. It is also semantically stale: `URC_URV|ClaimableRewards` loses the last-claimant branch in
this round, so a pinned copy would quote the whole vault.

Redeploying re-pins it. Nothing else does. **Order matters** — sent before `00`, it re-pins to the
old coin and the round achieves nothing.

Module-only is forced, not chosen: `OUiTwoV1` is live and unchanged, a deployed interface can
never be re-sent, and a module may expose **more** than its interface declares.

---

## Pre-flight

```bash
python3 REPL/tools/_gate.py                       # must be GREEN
python3 REPL/tools/_coindeploy.py --check         # both files verbatim + closure registered
python3 REPL/tools/_coindeploy.py --closure       # every in-module `coin.` dot-caller accounted for
cd REPL && pact CANARY-coin-upgrade.repl          # old row + new code + coinbase
python3 REPL/tools/_vaultsweep.py                 # record the BEFORE figures
```

Record `stoa-supply`, `claims-exact` and the STOA balance of `URV|KONTO` **before** sending. The
repair's own return value states the before/after split and that holdings are unchanged; compare
it against what you wrote down.

## Post-deploy

```bash
python3 REPL/tools/_vaultsweep.py                 # must flip to the books-drift view
python3 REPL/tools/_registrylive.py --record      # re-confirm the registry snapshot
```

`_vaultsweep.py` auto-detects which module is live. It currently prints **`PRE-RETIREMENT
MODULE`**; after this round it must print `books-drift` and that figure must be **0**.

Expected afterwards:

| | |
|---|---|
| `books-drift` | **0** — `stoa-supply` equals the summed exact claim |
| `zombie-rewards` | **0.099869757100** (± live traffic since the measurement) |
| vault holdings | **unchanged** — `stoa-supply + zombie-rewards` equals the balance |
| `O-UI-TWO.URC_UrStoa` | still answers (it will **abort** if `01` was skipped) |

Then re-run `_vaultsweep.py` after a coinbase, a stake and a collect have happened. A desync that
is repaired at the instant it is measured and re-breaks on the next inject is exactly what the
live watchdogs exist to catch.

---

## What is NOT in this round, and why

| | |
|---|---|
| `1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact` | dot-calls `coin.UC_MinimumGasPriceANU` — `chain-data` plus four `defconst`s, **no table read**, so the pin cannot abort; it would silently run old logic, and this round changes neither that function nor its constants. **Would** go stale if `GENESIS-TIME` / `GAS-PRICE-INTERVAL` / `GENESIS-MIN-GAS-PRICE` / `MAX-GAS-PRICE` ever moved. |
| `stoa-ns.stoic-xchain` (live body = `…V3.pact`) | its hot path dot-calls only `coin.UC_MinimumGasPriceANU` — pure, no table read — so nothing can abort, and the persisted gas guards resolve `coin.gas-only` **by name** at enforcement time. See the section below; this was got wrong once and the correction is written out there. |
| the AQP vault | **left as it is, deliberately** (owner, 2026-12-09). AQP lets dust collect and has a *correct* sweep for it as of the V68 fix. Two engines, both doing their job; converting a working one is risk without benefit. |

### `stoa-ns.stoic-xchain` is FINE — checked, after getting it wrong

**It exists from genesis and works.** An earlier draft of this card called it "already broken."
That was wrong, and the two mistakes behind it are worth recording because both are easy to repeat.

**Mistake 1 — reading a filename as a module name.** The tree holds `stoic-xchain.pact`,
`…V2.pact` and `…V3.pact`. Those are **three source versions of ONE module**,
`stoa-ns.stoic-xchain` — not three modules. `describe-module stoa-ns.stoic-xchainV2` answering
*"Cannot find module"* is the right answer to the wrong question. **V3 is the live body**, proven
rather than assumed: `stoa-ns.stoic-xchain.GAS-PRICE-BUFFER-ANU` reads **10** on chain and that
`defconst` is declared **only** in V3. Analysis done against the 62-line genesis file was
therefore analysis of a source nobody is running.

**Mistake 2 — treating a dormant admin function as the hot path.** What runs on *every*
cross-chain gas payment is `enforce-at-or-below-current-min-gas-price`, reached through the user
guard persisted on both gas accounts. Its only coin call is `coin.UC_MinimumGasPriceANU` —
`chain-data` plus four `defconst`s, **no table read** — so there is nothing that can abort, and
this round changes neither that function nor its constants. Both accounts are live and spending:
`kadena-xchain-gas` **9.99679491**, `stoa-xchain-gas` **999.99635240269**.

**And the mechanism that makes this structural, not lucky.** A `create-user-guard` serialises as
a **function name**, not a hash. Read off chain, the stored guard is literally:

```json
{"args": [], "fun": "coin.gas-only"}
```

So Pact resolves `coin.gas-only` at **enforcement** time, against whatever `coin` is current.
**Persisted user guards are immune to a coin upgrade by construction** — which is *"we always run
the latest variant of the deployed module"* holding at the guard level. A pin is a property of
compiled **module** code; it does not reach into a guard that stores a name.

The only residual item is dormant, not broken: `create-xchain-gas-account` and
`update-xchain-gas-account` dot-call `coin.C_CreateAccount` / `coin.C_RotateAccount`, which do
write coin's tables and so would abort under a stale pin. Both accounts already exist and nothing
is pending. **If either is ever needed, redeploy `stoic-xchain` first** — 206 lines, cheap.

## Tooling notes for whoever picks this up

- **The artefacts are GENERATED.** `python3 REPL/tools/_coindeploy.py --write` writes both files;
  `--check` is fatal in the gate. Edit `00_StoaSandbox/coin.pact` or the AppReads source, never
  these. `00` is coin.pact **verbatim** plus the repair block; `01` is the AppReads module
  **verbatim** plus a header.
- **The closure is DERIVED, not remembered.** `--closure` re-scans the tree for in-module
  `(coin.fn` calls with comments and strings stripped by the shared `_authsurface` parser. An
  unregistered caller is fatal; a registered caller whose site has disappeared is an **orphan**
  and also fatal. Both negative-tested.
- **This round is NOT a `_deploybundle.py` round**, so it has no `MANIFEST-round.md` and is not in
  `_cutround.py`'s `PENDING` list. `coin` is not in the sovereign bundle; `_coindeploy.py` is its
  pipeline. Do not add it to `PENDING` — `--check-pending` re-cuts from `_deploybundle.py`, which
  knows nothing about `coin`.
- **`Deploy/PureV26/00_deploy.pact` is the 2026-11-09 coin round and is now FROZEN.** It used to
  be the live generated slot, which worked only while `coin.pact` had not changed since it
  shipped. This round splits those roles; V26 is the record of what was sent.
