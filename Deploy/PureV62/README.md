# PureV62 — the OURO emission unblocked, and a bounded eviction reader

**3 transactions, 4 modules, 1 interface bump.** Replayed against live chain content by
`_livesandbox.py` — **`ROUND OK`**.

| # | file | what it does |
|---|---|---|
| 01 | `01_deploy.pact` | `08b_EVCT.pact` — **interface `AcquisitionRewardEvictionV4`** + `AQP-EVCT`, then `04_TS02-C3.pact` |
| 02 | `02_deploy.pact` | `03_DSP+.pact` — **the OURO emission fix** |
| 03 | `03_deploy.pact` | `09_AQP-INFO.pact` (cascade) |

**Send in order.** Transaction 02 is the urgent one.

---

## THE URGENT HALF — the OURO emission is stuck and this unblocks it

`AA_OuroMinterStageTwoFullFlow` has been failing since day-1 genesis. **No OURO has been
distributed.**

`UDC_EmissionLegs` built its five inject targets by calling `U|DALOS::UDC_Makeid` on the vault
NAMES — an id **generator** used as a **resolver**. makeid returns
`<name>-<12 chars of the CURRENT block's prev-hash>`, so the legs pointed at vaults that do not
exist, and every fire died on `"Reward link row must exist"` (`AQP-FVT::UEV_InjectContext`),
rolling the whole atomic flow back.

**Verified on chain 0** before changing anything: all five REAL `(id, token)` pairs return
`true` from `RPS::URC_FvtRpsGlobalRowExists`; the makeid id of that block —
`CustodiansVault-Sye0BqEX5n_N` — returns `false`. The four non-Custodians vaults carry
`-x_P-KU2bWWt9` and Custodians carries `-ps_bB-76OYCJ`, so they were not even created in the
same block: **no single makeid call could ever reproduce both.**

The five ids now come from ONE `DH|FVT-*` block. That block also **replaced** the duplicate
`IGNIS-DIST|*` and `VESTA-MINT|OURO-LP-FARM` copies of the same strings — `VESTA-MINT|OURO-LP-FARM`
was a verbatim duplicate of `IGNIS-DIST|OURO-LP-FARM`, and a second copy of a literal is a thing
that can disagree with the first.

**No backfill is needed.** `last-minted` is 0, so nothing is half-done; the first good fire mints
day 1 cleanly.

### Why the test suite did not catch it, and why AQP-FVT is in this round

Every transaction in a REPL session shares **one** prev-block-hash, so makeid answered the same
string on both sides of the comparison — **the suite passed against its own mistake.**

The fixture now stands the five LIVE ids up locally and the emission settles against them, so
the test checks the emission's *real* targets. That needed a new door: `REPL_BootstrapVault`
ends on `XE_CreateFvtLink`, which requires a score whose fvt-link is still unset, and the boot
has wired **every** score it owns (measured — all twelve candidates already carry a link). So
`REPL_BootstrapLane` creates a vault at a given id with one reward lane and no member score.

The alternative was the `IGNIS-DIST` pattern — assert the WIRING and give up on settling — which
would have cost the six balance-delta assertions. Those are the ones that prove money actually
moved, and the ones that would have caught this bug. Giving them up to fix it would be the wrong
trade.

**AQP-FVT is NOT in this round, though it was for one cut.** `_deploybundle`'s `strip_repl()`
removes every `REPL_*` defun — interface declaration and module body alike — so a REPL-only
helper never reaches mainnet and the module's deployed bytes do not change by adding one.
Shipping it would have been a 330 KB transaction that deploys the module the chain already has.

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

**And the emission half**, which is the one to read first:
`emission_targets` must be exactly the five live ids in order, and `emission_lanes_ok` must be
**[true true true true true]** — that is the precise enforce that was failing. Then fire the
cronoton (or wait for it) and confirm `emission_last_minted` advances to the day
`emission_due` reported, with `URC_OuroEmissionOutstanding(day)` going empty.

`p0_scanned == 10` with a 108-candidate FVT is the whole point: the page is bounded by the
limit, not by the FVT.

Then: `_registry.py --probe` → `_registrylive.py --record` → `_liveinterfaces.py --probe` →
`_livemodules.py --probe` → `_liveinterfaces.py --seal` → **pin `AcquisitionRewardEvictionV4`
in `LIVE_INTERFACES`** → `_gate.py`.
