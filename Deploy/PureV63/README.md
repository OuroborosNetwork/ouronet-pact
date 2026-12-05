# PureV63 — per-lane solvency, and the LP→farm join

**9 transactions, 16 modules, 5 interface bumps, no new table, no backfill.**

> **Transaction 10 is NOT a deploy and it is NOT optional.** After 01–09 land, run the
> `A_RepairLanePot` call in `10_MANUAL_repair_ourolpfarm_ouro.pact` **before anything else
> touches that lane.** `UC_CapToPot` funds nothing from a negative pot, so without the repair
> the cap strands `OuroLpFarm|OURO` permanently.

| # | file | what it does |
|---|---|---|
| 01 | `01_deploy.pact` | **`AcquisitionScoresV15`** + `AQP-SCORE` — five forward issuance primitives |
| 02 | `02_deploy.pact` | `AQP-POOL`, `AQP-DOM` (cascade) |
| 03 | `03_deploy.pact` | **`AcquisitionRewardPerShareV16`** + `RPS` — **the solvency cap** |
| 04 | `04_deploy.pact` | `AQP-RPSC` (cascade) |
| 05 | `05_deploy.pact` | **`AcquisitionFarmsVaultsTreasuriesV12`** + `AQP-FVT` — the deferral, the build door |
| 06 | `06_deploy.pact` | `AQP-VCT`, `MTX-AQP`, `AQP-DSA` (cascade) |
| 07 | `07_deploy.pact` | `AQP-EVCT`, **`TalosStageTwo_ClientThreeV18`** + `TS02-C3` |
| 08 | `08_deploy.pact` | `AQP-INFO`, `AQP-BOOT` (cascade) |
| 09 | `09_deploy.pact` | `DSP`, **`OUiFourteenV3`** + `O-UI-FOURTEEN`, `O-UI-FIFTEEN` |
| 10 | `10_MANUAL_repair_ourolpfarm_ouro.pact` | **the book repair — run it immediately after 09** |

---

## 1 — The live money bug this round exists for

On 2026-12-05 `OuroLpFarm-x_P-KU2bWWt9 | OURO-8Nh-JO8JO4F5` was found at

```
available-rewards  =  -156.499164994671775788496640      <-- a NEGATIVE pot
still owed         =    35.187742843094325223904884
                       ─────────────────────────────
SHORTFALL          =   191.686907837766101012401524 OURO
```

Every AQP reward pool lives in **one shared smart account**, `AQP|SC_NAME`. So the excess was
paid out of **CustodiansVault's and CompanySharesTreasury's** OURO, and the only thing that ever
refused was the DPTF debit on that shared account — **four days later, in an unrelated FVT**, as
`dispo capabilities exceeded`. 23 of 25 legs had already been overpaid.

A full audit of **all 14 FVTs × 30 lanes** found exactly **one** insolvent lane, with the global
books balancing to the last of 24 decimals: nothing leaked, one lane ate its siblings.

### `UC_CapToPot` — the cap

`available-rewards` is now a **hard cap**, applied inside `URC_CollectClaimableRewards` — the one
function both the token move (PHASE 1) and the book move (PHASE 5) call, so the two cannot
disagree. Capping at PHASE 5 would be too late: the tokens have already moved.

**It under-pays rather than aborting.** An abort would strand every holder behind whoever is owed
most.

### `URC_CollectShortfall` — so the cap cannot become a theft

A collect resets `pending` to 0 and advances `last-rps`, which together say *paid in full*. After
a **capped** payout that reset would delete the difference. PHASE 2 writes the unpaid remainder
back instead, so a short lane **defers** a claim rather than cancelling it.

It is **bound before any write and threaded**, never re-derived — PHASE 5 runs first and
decrements the pot. Worked through: own 100, pot 60 → PHASE 5 pays the capped 60 and leaves the
pot at 0 → a re-derived shortfall reads `100 − 0 = 100` and credits pending 100 **on top of** the
60 just paid. The cap would have **invented** 60.

### The originating line was never found, and the fix is deliberately defence in depth

Every scenario reproducible against current code conserves **exactly** —
`REPL/modules/RPS-SOLVENCY.repl` `<<SOLV-1>>`..`<<SOLV-19>>`: a staker arriving after a lane has
accrued, a weight growing mid-accrual, drain by collect, drain by evict, the MULTIPLET_BASE coil
ladder, and the cap's own boundaries. That lane's history spans **seven** RPS/FVT rounds in two
weeks, one of which (V58) shipped **neither** of the two modules it existed to change.

### The suite had the assertion, and it was one-sided

```pact
(expect "... available-rewards residual small" true (< ar-left 0.05))   ;; TRUE for -156.5
```

Written to prove the pot **drained**, blind to it going **negative**. 8,387 assertions passed over
that lane. Two-sided now, and `REPL/tools/_lanesolvency.py` audits the live chain.

### `A_RepairLanePot` — the primitive the system lacked

There was **no way to credit a lane's book without also advancing the index**. An inject raises
pot *and* claims by the same amount, so it can fund a lane and **cannot repair one**. Moving
tokens in is a plain DPTF transfer the owner makes unaided — the smart account's **sovereign**
guard satisfies `UEV_SmartAccOwn`'s `enforce-one`, so `method = true` works with the sender's and
the sovereign's signatures.

The 191.686907837766101012401524 OURO is already in `AQP|SC_NAME` (custody read
`1200.618829900702959269490884`, exactly the pre-repair `1008.931922062936858257089360` plus the
transfer). Transaction 10 sets the book to `+35.187742843094325223904884`, at which point
`Σ books == custody` exactly and the two stuck legs can pay.

---

## 2 — We ship Pact code, not comments

`_deploybundle` now strips `;;` comments **at emit time**; the repo keeps every one of them.

```
7,583,419 source bytes  ->  6,237,329 emitted     -17.8%
from-scratch chain        28 transactions -> 23
```

`@doc` strings are **untouched** — they are code, they reach `describe-module`, and they are the
on-chain documentation surface.

**Forced by a ceiling, not chosen for tidiness.** Bumping `AcquisitionRewardPerShare V15 → V16`
**un-strips** the interface body from RPS's transaction — 19,619 bytes that had been free:

```
                              size gas    + exec     = total     (limit 2,000,000)
with comments    384 KB      1,627,008    377,501    2,004,509   REJECTED
stripped         329 KB        466,650    377,501      844,151   fits
```

**String-aware, and that is the whole risk.** A `;` inside a Pact string is **data** — 1,178
string literals in the tree contain one, overwhelmingly inside multi-line `@doc`s. A
line-oriented stripper truncates every one. Verified across all 111 `.pact` files by comparing
paren-depth-at-EOF and top-level form count before and after: **0 differ**.

The **57** live-interface pins were re-based onto the **stripped** block — which is what
`strip_live_interfaces` always claimed to hash (*"the block AS EMITTED"*) and makes the pin
comment-insensitive. Gated on the chain probe reporting signatures unchanged for all 57.

---

## 3 — The LP→farm join

Four chained transactions from the UI: issue the Score matching the farm's latched template,
create the AQP pool, add the Score to the Pool, submit to the FVT. Resume is **derived from chain
state** by `URC_14|LpFarmJoinProgress` — nothing is tracked.

**Latching now latches the whole score.** `FVT|FarmTemplate` snapshots seven fields and **not one
names a boost class**, so a score built to match matched on admission while carrying no boost at
all. Measured: **`OuroLpFarm` is the TRIPLET farm** (Bronze/Silver/GoldenSnakePower, three
*distinct* anchor classes over the Snake Bunnies NFT, silver the hub) and **`SilverStoaLpFarm` is
the single-score one** — the opposite of what an earlier draft said.

**And the table it no longer needs.** The first cut snapshotted that wiring into a new table.
`FVT|FarmTemplate.exemplar-id` **already was** the field it would have duplicated, so
`URC_FarmTemplateBoostShape` derives the rung wiring live off the exemplar. The table, its
`create-table` transaction and its `_livetables` queue entry are gone — **and both live farms
became buildable with no re-latch**, where the table design had them reading NOT BUILDABLE until
their owners re-latched.

The **admission** snapshot stays a snapshot, deliberately: an exemplar owner must not be able to
move what the farm admits by editing their own score. **Construction** is the opposite case —
what it builds is checked against that snapshot anyway, so reading live is self-correcting.

---

## Proof

| suite | result |
|---|---|
| full gate | **GREEN — 43,959 assertions, 0 failures** |
| `REPL/modules/RPS-SOLVENCY.repl` *(new)* | `<<SOLV-1>>`..`<<SOLV-19>>` |
| `REPL/Kursan/farm-mixed-scores.repl` | 698 assertions |
| `REPL/modules/LP-FARM-JOIN.repl` | 667 assertions |
| `REPL/tools/_lanesolvency.py` *(new)* | 1 insolvent lane, 191.686907837766101012401524 |

## After sending

```bash
# 1] send 01..09, then transaction 10 -- the repair -- BEFORE anything else touches that lane
python3 REPL/tools/_lanesolvency.py            # must report 0 insolvent lanes
python3 REPL/tools/_liveinterfaces.py --probe
python3 REPL/tools/_livemodules.py   --probe
python3 REPL/tools/_liveinterfaces.py --seal PureV63
python3 REPL/tools/_registrylive.py  --record
```

Then drop `("2026-12-v63-lp-farm-join", "Deploy/PureV63")` from `_cutround.py`'s `PENDING`.

**Known-good end state** after the repair and an evict of the two stuck legs: `OuroLpFarm|OURO`
at `available 0, owed 0`; `CompanySharesTreasury|OURO` holding ≈ `23.9204` of orphaned residue
that no current claim reaches (the last-claimant sweep cannot drain it — `unclaimed-count` reads
too high on **17 of 30 lanes**, stranding ≈ 6,843 GAS system-wide). **That restore is NOT in this
round** and is the first candidate for the next one.
