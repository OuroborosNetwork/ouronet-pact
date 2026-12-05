# PureV64 — the inject divisor and the claim basis must come from the same set

**1 transaction, 1 module, no interface bump, no table, no backfill.**

| # | file | what it does |
|---|---|---|
| 01 | `01_deploy.pact` | `04_RPS.pact` — `URC_InjectDenominator` reads **fresh** for both classes |

Send it, then re-run `python3 REPL/tools/_lanesolvency.py`. The divisor audit at the bottom must
go from **4 drifted** to **0**.

---

## The bug

An injection is split

```
index advance  =  amount / DENOMINATOR
your claim     =  your weight × index advance
```

so `DENOMINATOR` must be **the sum of the weights that will claim against it**. Nothing enforced
that, and on 2026-12-05 it was measured false on **4 of 7 live vault/treasuries**:

| FVT | divisor | claimable weight | share that can be claimed |
|---|---:|---:|---:|
| **BloodshedTreasury** | 92,764,411 | 15,702,764 | **0.1693** |
| CompanySharesTreasury | 356,000 | 127,500 | **0.3581** |
| SnakesTreasury | 1,014,105 | 470,920 | **0.4644** |
| SubsidiaryTreasury | 142,633 | 77,792 | **0.5454** |

**83% of every injection into BloodshedTreasury was stranded the moment it landed** — physically
in the pot, on the books, and unreachable by any claim formula.

Predicted from those ratios, then confirmed against a live 10 OURO injection into each lane:

```
CompanyShares   10 × 0.3581 = 3.581      measured Δclaims = 3.581461
SnakesTreasury  10 × 0.4644 = 4.644      measured Δclaims = 4.643701
```

Six decimals, derived **before** the measurement was taken.

## The cause

`UR_FVT|TotalDebScore` is a **delta-maintained** mirror — a running total updated `+x`/`−x` as
weight moves, never recomputed. Any path that changes weight without applying its delta leaves it
permanently wrong.

**The farm branch had the same disease and was already half-cured**, which is the part worth
knowing. `UR_FVT|TotalGhostTvlWeight` is equally drifted — OuroLpFarm reads 2,356,872 against a
fresh 5,104,688 — but inject already bypassed it via `URC_FarmInjectDenominatorFresh`:

> *"No cache, no sync — the value is base-dependent so it must be read at inject."*

The lesson had been learned on one branch and never carried to the other, and this function still
handed the stale cache to anyone who called it on a farm. **Both branches read fresh now.**

## Why there is no interface bump

The `@doc` justified the point-read as *"No scan, so it is defcap-safe (UEV_InjectContext)"*.
**That justification was stale.** `URC_InjectDenominator` has exactly three callers —
`URC_ProjectedIndexAdvance`, `XI_DistributeInjectAmount`, and AQP-FVT's facade — and **none is a
defcap**. `UEV_InjectContext` does not call it at all. A scan is therefore permitted, on the same
argument `URC_FarmInjectDenominatorFresh` already makes for itself: inject is an infrequent,
bounded operator path.

So: no new function, no new interface member, no cascade. One module, one transaction.

## Why V63's cap did not catch this — and the lesson

**Direction.**

- a divisor reading **too low** → **over-credit** → insolvency. That is the 191 OURO on
  OuroLpFarm, and what `UC_CapToPot` now refuses.
- a divisor reading **too high** → **under-credit** → rewards strand. **Nothing ever bounces**,
  and `_lanesolvency.py` reported all four lanes as *healthy*, because stranding inflates
  `available`.

The audit asked `owed ≤ available` and could only ever see **one of the two signs**. It now checks
the divisor against the claim basis directly, and `<<SOLV-20>>` asserts the same equality across
every FVT in the fixture.

## This is NOT the OuroLpFarm culprit

That lane is class 0, uses the fresh farm denominator, and never touched this mirror. Same defect
**family** — divisor and claim basis derived from different sets — **different instance.** The
farm-side cause remains unidentified; its damage is bounded by V63's cap.

## After sending

```bash
python3 REPL/tools/_lanesolvency.py            # divisor audit: 4 drifted -> 0
python3 REPL/tools/_livemodules.py   --probe
python3 REPL/tools/_liveinterfaces.py --seal PureV64   # will confirm ZERO interfaces -- correct
python3 REPL/tools/_registrylive.py  --record
```

Then drop `("2026-12-v64-inject-denominator", "Deploy/PureV64")` from `_cutround.py`'s `PENDING`.

**The stranded OURO already in those four pots is not recovered by this round.** It stays until
the lanes are drained or `A_RepairLanePot` is used deliberately. This round stops the bleeding; it
does not reverse it.
