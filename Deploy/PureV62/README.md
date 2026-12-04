# PureV62 — a bounded, windowed eviction reader

**2 transactions, 3 modules, 1 interface bump. ADDITIVE — nothing is deleted.** Replayed against
live chain content by `_livesandbox.py` — **`ROUND OK`**.

| # | file | what it does |
|---|---|---|
| 01 | `01_deploy.pact` | `08b_EVCT.pact` — **interface `AcquisitionRewardEvictionV4`** + `AQP-EVCT`, then `04_TS02-C3.pact` (cascade) |
| 02 | `02_deploy.pact` | `09_AQP-INFO.pact` (cascade) |

---

## The problem, measured rather than assumed

`URHC_BuildEvictPlans(fvt-id)` returns every eviction leg an FVT owes in **one** gas-metered
read. It is a **cartesian product** — present-users × score-entity-plans × lanes — with every
pair pushed through `URC_LiveClaimable` and *only then* filtered to `claimable > 0`.

Measured on chain 2026-12-04:

| FVT | users | slots | **candidates** | legs | gas |
|---|---|---|---|---|---|
| OuroLpFarm | 27 | 4 | **108** | 22 | 5,016,497 |
| CustodiansVault | 16 | 10 | **160** | 3 | 7,685,424 |

`URH_FvtPresentUsers` 40,098 + `URHC_BuildInjectScorePlans` 80,102 — the two scans are **2%**.
Subtract them and both divide out at **~46,000 gas per candidate** (45,338 / 47,284).

So the enumerable unit is the **candidate triple**, not the staker and not the leg. Note which
FVT is dearer: CustodiansVault returns **three** legs and costs **more** than OuroLpFarm's
twenty-two, because its candidate product is larger. **Anything that windows over legs windows
over the output of the thing it is trying to bound.**

## What ships

```
UC_EvictSlots(plans) -> [slot]                       pure; the (score-entity, lane) axis
URHC_EvictCandidateCount(fvt-id) -> integer          |users| x |slots|, ~120,000 gas, any size
URHC_EvictPage(fvt-id, slot, after-user, limit)
    -> { legs, next-slot, next-after-user, done, scanned }
```

First call `(fvt-id, 0, "", 25)`; feed `next-slot` / `next-after-user` back until `done`.
`legs` is the **existing** leg shape — the write consumes it unchanged.

**LIMIT:** a page costs `120,000 + min(limit, users-left-in-slot) × ~46,000`.

| limit | gas/page |
|---|---|
| 10 | ~0.6M |
| **25** | **~1.3M** ← recommended |
| 50 | ~1.4M |

**Two parameters, not one opaque cursor string** — a deliberate departure from the brief. An
Ouronet account id is arbitrary unicode and nothing forbids a `|` in one, so `"<slot>|<user>"`
would make correctness depend on a split that can be ambiguous on exactly the data this walks.

**Keyset, not offset.** `after-user` resumes *by value* over `sort`ed users, so a staker joining
or leaving between pages cannot shift a window into skipping or repeating anybody.

**One slot per page.** A slot boundary is where `pool-id` changes; stopping there keeps the
cursor two plain values instead of a nested position.

## What is NOT in this round

**No deletions.** `URHC_BuildEvictPlans`, `URHC_BuildEvictSlicePlan`, `URHC_EvictLegCount` and
`URH_EvictInventory` still have live consumers — `EvictRewardsFlow.tsx`, `EvictSection.tsx`,
`VaultsMgmt.tsx`, `fvtChain.ts`, `useFvtReads.ts`, plus `AQP-INFO` and `TS02-C3`. Deleting now
breaks the UI. Sequence: ship additive → cut over the khronoton planner and OuronetUI → delete
in a following round.

**An exact outstanding-leg count cannot be cheap**, and nothing here pretends otherwise: it
requires evaluating every candidate, which is the read this replaces. `URHC_EvictCandidateCount`
gives the *denominator* — work remaining — and the UI pages for actual legs.

## The pin that nearly cost the round

This round ships `04_TS02-C3.pact` for an unrelated reason, and that file **co-hosts**
`TalosStageTwo_ClientThreeV17`, which went live with V60. Re-emitting it aborts transaction 01:

```
Interface cannot be upgraded: ouronet-ns.TalosStageTwo_ClientThreeV17
```

V60's three interfaces are now pinned in `LIVE_INTERFACES` so the bundler strips them —
verified byte-identical to chain first, which is that registry's own discipline. **This is a
post-deploy step for every round: pin what just went live, or the next round that touches a
co-hosting file dies at transaction 01 and deploys nothing.**

Only `_livesandbox.py` caught it. No offline check could — the tree is self-consistent.

## MANDATORY post-deploy probe

Paste `VERIFY.pact` as a read. It is proven to **fail before** the round
(`no such member: URHC_EvictPage`), so a pass means the round landed.

Expect: `candidate_count` **108**, `slots` **4**, `users` **27**, `p0_scanned` **10**,
`p0_done` **false**, `p0_next_slot` **0**, `p1_resumed_above` **true**,
`past_end_done` **[true 0 0]**.

`p0_scanned == 10` with a 108-candidate FVT is the whole point: the page is bounded by the
limit, not by the FVT.

Then: `_registry.py --probe` → `_registrylive.py --record` → `_liveinterfaces.py --probe` →
`_livemodules.py --probe` → `_liveinterfaces.py --seal` → **pin `AcquisitionRewardEvictionV4`
in `LIVE_INTERFACES`** → `_gate.py`.
