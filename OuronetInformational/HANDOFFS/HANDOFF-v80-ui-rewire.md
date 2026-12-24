# HANDOFF — V80 OuronetUI rewire

**Written 2026-12-23, before V80 is sent.** This is the UI half of
`HANDOFF-deb-boost-allocation.md`. It exists because the whole investigation started from
*"inject doesn't work"* and ended by deleting the surface the UI was built against.

---

## STATUS: DONE, 2026-12-24 — OuronetUI 2.142.0, pushed to `origin/dev`

**Everything below is IMPLEMENTED.** The document is kept as the reasoning, not as a worklist.
Read it to understand *why* a thing was deleted; do not read it as outstanding work.

What was built, against the sections below:

| § | what happened |
|---|---|
| 1 | all four components deleted; the header button, batch bar, per-score action, pool-level Unstale, stale-holders panel and latch all gone |
| 2 | `CC_Inject` → `C_Inject` in `aqpConsumerSpecs`; the chooser deleted outright rather than re-pointed |
| 4 | the staleness column now reports WHICH MULTIPLIERS REACH a score; `forcedFixIgnis` removed rather than zeroed |
| 7 | **`@ouronet/talos-registry` 2.27.0 published**, surface `13a69c45a3cddecf`; UI pinned to it |
| 8b | `DPTF|C_ClearDispoForeign` spec, button and preview-parity block removed |
| 9 | the registry delta landed with the republish |
| — | **NEW, not in this document:** the CSV mass-movement now routes Elite-Auryn to `TS02-C4`, and **Score Boosting** pages were built on the Elite account and inside every booster class |

**THE TWO THINGS THIS DOCUMENT DID NOT ANTICIPATE**, recorded because both were found by
running rather than by reading:

1. **The outage was wider than §1 implies.** `fvtChain.ts` read two deleted members —
   `UR_FVT|StreamEligible` in `rowExpr` and `URC_CollectForcedFixIgnis` in `lanes` — and a
   deleted member fails the WHOLE `/local` read, not just its field. `rowExpr` is interpolated
   by both `catalogue` and `detail`, so one dead reader darkened every aggregator list and
   every aggregator detail panel at once. The second failed **only for signed-in users**,
   because its `account` ternary emitted the literal `"0.0"` when signed out.
2. **The allocation ops needed a HOME, not just specs.** `C_SetDebSlot` / `C_SetBoostSlot` are
   the only way a user spends the capacity the round introduces; unwired they would have made
   the round's whole point unreachable. That is what the Score Boosting pages are.

---

## 1. WHAT TO DELETE, AND WHY IT IS DELETION RATHER THAN REWIRING

The UI currently contains a decision tree for choosing an inject. **There is no decision left.**

| component | what happens to it |
|---|---|
| `InjectChooser` | **delete the chooser.** It simulated two entrypoints, picked, or refused with instructions. One entrypoint, always fits. |
| `FvtUnstaleFlow` | **delete.** It fanned `Cp_FvtFixSlice` over disjoint slices. There is no fix phase. |
| `BatchedUnstaleFlow` | **delete.** |
| `UnstaleHeaderButton` | **delete.** |
| the `too-big` branch | **delete.** It was reachable only because the freshness proof did not fit. |
| `MasterCollectHeaderButton` | **keep**, but re-check its cost preview — `URCi_CollectFull` lost a leg. |

**Nine entrypoints are gone** (`C_InjectCurrent`, `CC_InjectFinalize`, `CCp_InjectFixChunk`,
`CCp_UnstaleAll`, `Cp_FvtFixSlice`, `C_UnstaleMyScores`, `C_LatchStreamEligible`,
`MTX-AQP|2|CC_Inject`) **plus eight `INFO_` previews.** Any hand-written `OpSpec` literal naming
one of them is dead: `aqpConsumerSpecs`, `fvtOwnerSpecs` and the components above.
`pactSignatures.generated.ts` / `executionSpecs.generated.ts` regenerate from the chain and will
drop them on their own; the hand-written literals will not.

**The user-visible error that started this** — `Module ouronet-ns.TS02-C3 has no such member:
AQP-FVT|CC_UnstaleMyScores` — must be fixed by **removing the call**, not by renaming it to
`C_UnstaleMyScores`. That function no longer exists either.

## 2. ONE RENAME

```
  AQP-FVT|CC_Inject  ->  AQP-FVT|C_Inject      (same arguments)
```

It stopped reaching a heavy read. The prefix is the contract.

## 3. WHAT TO BUILD — the allocation page

This is the real new work, and the owner named it: **a Boosted Scores page on the Elite account
view (T3).** The design is in `HANDOFF-deb-boost-allocation.md`; what the UI needs:

**DEB allocation.** `1 + small Elite tier` slots, so **2 at tier 1.1 and 50 at tier 7.7**. Show
them as the `7.7` grid the tier display already uses — a base position plus seven tiers of seven —
because that is the shape of the stored row (`base-id` + `tier-one-ids`..`tier-seven-ids`, each a
7-field object). A free slot is `BAR`.

```
  reads     AQP-SCORE.URC_DebSlots        <account>                 -> [string], flat, 50 long
            AQP-SCORE.URC_DebSlotCapacityOf <account>               -> integer, LIVE from the tier
            AQP-SCORE.URC_DebAllocated    <account> <entity>        -> bool
  write     TS02-C3.AQP-SCR|C_SetDebSlot  patron executor position entity-id
  preview   AQP-INFO.INFO_AQP-SCR|SetDebSlot patron account position entity-id
```

**CAPACITY IS NOT STORED.** `URC_DebSlots` returns all 50; only the first
`URC_DebSlotCapacityOf` of them are IN EFFECT. A tier that falls DIMS the surplus immediately and
a tier that rises relights it — the row is not rewritten. **Render the dormant tail as dormant,
not as empty**, or a user who drops a tier will think their allocations were destroyed.

**Booster allocation.** 7 slots **per account per boost class**, flat.

```
  reads     AQP-SCORE.URC_BoostSlots      <account> <boost-class-id> -> [string], 7 long
            AQP-SCORE.URC_BoostAllocated  <account> <bc> <entity>    -> bool
  write     TS02-C3.AQP-SCR|C_SetBoostSlot patron executor boost-class-id position entity-id
  preview   AQP-INFO.INFO_AQP-SCR|SetBoostSlot patron account bc position entity-id
```

**Rules the UI must surface rather than discover:**

- A slot may only be set to a score entity that **EXISTS** (triplet id or score id). The chain
  refuses otherwise with `Score Entity <id> does not exist`.
- Clearing a slot = setting it to `BAR`. One path, one capability, one price.
- Slots **auto-populate on stake** while a position is free. A user arriving at this page will
  usually find it already filled in — say so, or it reads as something they did not do.
- A full allocation **never evicts to make room.** A new deb-enabled score simply is not boosted.
  That is the thing users will ask about; it needs a sentence on the page, not in a tooltip.
- **A triplet counts as ONE position**, not three.
- An **unallocated** deb-enabled score earns at `deb = 1.0` and takes no booster promile. It still
  earns; it is just not multiplied. Showing it as "0" would be wrong.

## 4. WHAT CHANGED UNDERNEATH — three things the UI reads that moved

**`C_InjectStream` now works on EVERY FVT.** Any copy that says streaming needs the owner to latch
the aggregator first, or that latching costs the aggregator its boosts permanently, is wrong. The
latch is deleted. Remove the latch button and the warning that went with it.

**Collect got cheaper and its preview shape changed.** `XI_1|CollectPayCore`'s Phase 6 (a deb
refresh) and Phase 7 (the forced-fix penalty) are both gone, so `URCi_CollectFull` is now
*payout leg + collect leg* and no longer quotes a penalty term. `URC_CollectForcedFixIgnis` is
deleted. Anything rendering "includes a forced-fix penalty" should stop.

**`FVT|Schema` lost `stream-eligible`.** Reading that key will not compile against the new schema.
Pre-V80 rows keep the value as an unreachable orphan — if any client compares whole row objects
for equality, old and new rows will differ by that key.

## 5. THE ELITE-AURYN PATHS — this is the one that can break a working screen

After V80's **step 13** (renumbered from 04 on 2026-12-24, when the ten generated deploy
transactions were cut into slots 01..10), `TS01-C1`'s generic DPTF ops **refuse an Elite-Auryn
id**:

```
  <id> is an Elite-Auryn class token: use the TS02-C4 ELITE|C_* entrypoints,
  which recompute the affected scores
```

Every UI path that transfers, mints, burns, wipes or transmutes **Elite-Auryn** must move to
`TS02-C4`. Argument lists are identical — only the module and the `ELITE|` prefix change. The
full table is in `HANDOFF-v80-cronoton-impact.md` §4.

**Freeze / reserve / vest / sleep / hibernate are NOT affected** and must keep using the generic
ops: the tier is a function of the account's total, which a bucket move does not change.

**Detecting it generically:** `ELITE.URC_IzIdEA <id>` answers whether an id is an Elite-Auryn class
token. The same predicate gates both doors, so a client can route on it without a hard-coded list.

## 6. WHAT **NOT** TO DO

**Do not rebuild a staleness indicator.** `URH_FvtStalePresentUsers` survives and will answer, but
it is the **oracle** — it exists so tests can prove the invariant holds, and it costs >1.5M gas on
a 220-member farm. A dashboard that polls it has reintroduced the problem V80 removed, off chain
and at the UI's expense. If a screen wants to say "this farm is healthy", the honest answer is that
it structurally cannot be otherwise.

## 7. OUTSTANDING BEFORE ANY OF THIS SHIPS

The `@ouronet/talos-registry` publish and the UI dependency bump are **still outstanding from
before V80** — the package is staged into `node_modules` by hand, so a fresh `npm install`
restores the pre-V76 names. V80 adds nine deletions and a new module to that same gap. Publish
first; rewire against the published registry, not against a hand-staged tree.

---

## 8. ADDED 2026-12-24 — THE ELITE SURFACE IS FOURTEEN ENTRYPOINTS, NOT EIGHT

§5 above told you to move seven DPTF ops plus `UpdateEliteAccount` to `TS02-C4`. That list is
INCOMPLETE. The full partition, as built:

| generic (TS01-C1 / TS01-C2) | orchestrated (TS02-C4) | argument lists |
|---|---|---|
| `DPTF\|C_Transfer` | `ELITE\|C_Transfer` | identical |
| `DPTF\|C_BulkTransfer` | `ELITE\|C_BulkTransfer` | identical |
| `DPTF\|C_MultiTransfer` | `ELITE\|C_MultiTransfer` | identical |
| `DPTF\|C_MultiBulkTransfer` | `ELITE\|C_MultiBulkTransfer` | identical |
| `DPTF\|C_Mint` / `C_Burn` / `C_Wipe` / `C_WipeSlim` / `C_Transmute` | `ELITE\|C_*` same names | identical |
| `DALOS\|C_UpdateEliteAccount` | `ELITE\|C_UpdateEliteAccount` | identical |
| `DPTF\|C_ClearDispo` | `ELITE\|C_ClearDispo` | identical |
| **`DPTF\|C_ClearDispoForeign`** | **GONE — no replacement** | — |
| `ATS\|C_Coil` / `C_Curl` / `C_ColdRecovery` / `C_HotRecovery` / `C_DirectRecovery` | `ELITE\|C_*` same names | identical |

### 8a · The routing rule a client needs

**Single-id ops:** route on `ELITE.URC_IzIdEA(id)`.

**LIST ops (`MultiTransfer`, `MultiBulkTransfer`): route on ANY, not ALL.** If *one* id in the
list is an Elite variant, the whole call goes to `TS02-C4`. A UI that splits a mixed basket into
"Elite" and "ordinary" transactions doubles the gas and loses atomicity for no reason — the
orchestrated door takes mixed lists.

**ATS ops: route on the PAIR, not the token.** `ATS.UR_ColdRewardBearingToken(ats)` and
`UR_HotRewardBearingToken(ats)` — if either is an Elite variant, use `TS02-C4`. A token-level
check reads FALSE on every coil and will silently route wrong, because the caller names a reward
token and Elite-Auryn is a reward token nowhere. Today exactly one pair qualifies
(`EliteAuryndex`), but do not hard-code that.

### 8b · `ClearDispoForeign` must be REMOVED from the UI, not re-pointed

Any screen offering "clear this account's dispo for them" has to go. Owner ruling 2026-12-24: a
dispo clear is triggered by the user on himself and nobody may run one on someone else. The core
enforces `executor == executee`, the Talos entrypoint is deleted, and **its `INFO_` preview is
deleted too** (`INFO_DPTF|ClearDispoForeign`) — so a cost panel calling it will fail to resolve.

`INFO_DPTF|ClearDispo` is the whole preview surface for the operation now.

### 8c · Two previews gained a line, and the PRICE did not change

Per the owner's ruling, the Elite entrypoints need no new `INFO_` of their own: they are quoted
by the existing generic previews, and the figure is the same, because **the resettle collects no
IGNIS**. Do not add a surcharge.

What `INFO_DPTF|Transfer` and `INFO_DPTF|BulkTransfer` now return is an extra narrative line:

- ordinary token → nothing
- Elite token, no tier crossing → *"ELITEAURYN moves here, but neither Elite tier crosses — no
  score update is triggered."*
- Elite token, tier crossing → *"This moves an Elite tier (<account>), so every score that account
  has allocated its DEB to is re-settled in the same transaction."*

Backed by `ELITE.URC_DebWouldMove(account, delta)`, which a client can also call directly to
decide whether to warn before the user signs. A **negative** delta is the sender's side, a
positive one the receiver's.

**The BULK preview predicts the SENDER only** — the receiver list is caller-sized and a `/local`
walk over it would reintroduce the unbounded read this round removed. The EXECUTION does resettle
every receiver. So the preview under-reports the work and never over-reports it; a UI should not
present it as exhaustive.

### 8d · One more thing to build: the slot writes resettle

`AQP-SCR|C_SetDebSlot` and `C_SetBoostSlot` now re-settle the displaced AND the placed entity in
the same transaction. Two consequences for the Boosted Scores page:

- **a slot write is not free of side effects** — it can move reward weights for the account, so a
  confirmation step should say so rather than presenting it as a bookkeeping edit;
- **de-allocation sticks now.** Auto-population was narrowed to fire only on a real stake delta,
  because firing it on a refresh made clearing a slot impossible — the resettle put the entity
  straight back. If an older build observed that behaviour, it is fixed.

---

## 9. ADDED 2026-12-24 — THE REGISTRY DELTA, MEASURED. 19 OUT, 18 IN

§7 says V80 "adds nine deletions and a new module" to the publish gap. **Measured against
`Deploy/OURONET-REGISTRY.json`: nineteen entries stop resolving and eighteen must be added.** The
nine was the count of deleted Talos *entrypoints* and missed the previews entirely.

### 9a · Invalid at the deploy instant — 10 entrypoints

```
TS01-C1.DPTF|C_ClearDispoForeign        <- DELETED OUTRIGHT. No replacement, ever.
TS02-C3.AQP-FVT|CC_Inject
TS02-C3.AQP-FVT|CC_InjectFinalize
TS02-C3.AQP-FVT|CCp_InjectFixChunk
TS02-C3.AQP-FVT|CCp_UnstaleAll
TS02-C3.AQP-FVT|C_InjectCurrent         <- becomes AQP-FVT|C_Inject
TS02-C3.AQP-FVT|C_LatchStreamEligible
TS02-C3.AQP-FVT|C_UnstaleMyScores
TS02-C3.AQP-FVT|Cp_FvtFixSlice
TS02-C3.MTX-AQP|2|CC_Inject             <- the defpact fallback; the whole pact is gone
```

### 9b · And 9 previews, which is the half §7 missed

```
AQP-INFO.INFO_AQP-FVT|FvtFixSlice           AQP-INFO.INFO_AQP-FVT|UnstaleAll
AQP-INFO.INFO_AQP-FVT|InjectCurrent         AQP-INFO.INFO_AQP-FVT|UnstaleMyScores
AQP-INFO.INFO_AQP-FVT|InjectFinalize        AQP-INFO.INFO_AQP-MTX|2Inject
AQP-INFO.INFO_AQP-FVT|InjectFixChunk        INFO-ONE.INFO_DPTF|ClearDispoForeign
AQP-INFO.INFO_AQP-FVT|LatchStreamEligible
```

**A cost panel fails differently from an action button, which is why the previews matter
separately.** An action that no longer resolves fails when the user presses it; a preview that no
longer resolves fails when the screen RENDERS, before the user has done anything, and typically
takes the whole panel with it.

### 9c · 18 additions

The seventeen `TS02-C4.ELITE|C_*` entrypoints — `Transfer`, `BulkTransfer`, `MultiTransfer`,
`MultiBulkTransfer`, `Mint`, `Burn`, `Wipe`, `WipeSlim`, `Transmute`, `ClearDispo`,
`UpdateEliteAccount`, `Coil`, `Curl`, `ColdRecovery`, `HotRecovery`, `DirectRecovery`,
`ResettleScores` — plus the renamed `TS02-C3.AQP-FVT|C_Inject`.

**Sixteen of the seventeen take argument lists IDENTICAL to their generic twins** (§8a has the
routing rule). `ELITE|C_ResettleScores` is the exception and has no twin: `(account)`, free,
idempotent, callable by anyone for anyone.

**No new previews.** Owner ruling: the Elite entrypoints are quoted by the existing generic
previews and the figure is unchanged, because the resettle collects no IGNIS. Do not add a
surcharge. See §8c for the two narrative lines that WERE added.

### 9d · Why the artefact still shows the old surface, and why that is not drift

`Deploy/OURONET-REGISTRY.json` is generated **from the chain**, and V80 has not been sent — so it
is currently CORRECT about a surface that is about to change. Both guards on it (`_pkgsync.py`
here, `sync-registry.mjs` in the package) compare it to a **copy of itself**, so after the deploy
they will both report "in sync" while everything derived from it agrees with itself about the OLD
surface. That is this repo's own documented trap, and it is what made the V72 drift invisible for
weeks.

**So the post-deploy order is not optional:** `_registrylive.py --record` →
`_registry.py --probe` → regenerate → publish → bump the UI dependency. Rewiring against the
staged tree before the probe reproduces the gap §7 describes, one round larger.

## 10. ADDED 2026-12-24 — IS A GLOBAL SCORE RE-SYNC NEEDED? MEASURED: NO. SIX ROWS, ONE FARM.

The question was asked directly after the round sealed — *"stuff reading as stale, i think that is
redundant, nothing should be stale now, or we should re-sync all the scores for all the users"* —
and it is answerable rather than arguable, because V80 deliberately kept
`URH_FvtStalePresentUsers` alive **as an oracle**: read from a `/local` dirty read, never from a
transaction. So it was read.

**Measured 2026-12-24 against mainnet (`node2.stoachain.com`, `/local`), all 14 aggregators:**

| aggregator | present | stale |
|---|---:|---:|
| OuroLpFarm | 220 | **6** |
| CustodiansVault | 80 | 0 |
| VestaMakerVault / VestaMinerVault | 45 / 45 | 0 / 0 |
| SubsidiaryTreasury | 37 | 0 |
| StoicismVault | 32 | 0 |
| BloodshedTreasury | 30 | 0 |
| CodingDivisionTreasury | 24 | 0 |
| WonderCoachTreasury | 24 | 0 |
| NosferatuTreasury | 22 | 0 |
| CompanySharesTreasury / SnakesTreasury | 20 / 20 | 0 / 0 |
| SilverStoaLpFarm | 11 | 0 |
| UnityVault | 0 | 0 |
| **TOTAL** | **610** | **6** |

**So "nothing should be stale now" is very nearly true, and the UI copy was removed on the right
grounds.** 6 of 610 is not a condition worth a badge, a panel and a repair button on every score
row — which is what was deleted.

### What the oracle actually measures, which is NOT a latched flag

`URC_U-SCR|UserScoreDebStale` compares the **stored** `deb-score` against what
`URC_SingularUserScoreDeltaFromSignedUserBase` would produce **right now at zero base delta**. It
is a live recompute, so a row reads stale exactly while its stored product disagrees with its live
inputs, and it stops reading stale the instant something rewrites it. Its short-circuit is the
proof of V80's claim: a row is incapable of drifting when `(not ScoreDebBoost)` **and**
`BoostClassLink = BAR`, i.e. when neither input can move it.

### The repair door survives, and it is FREE

**`TS02-C4::ELITE|C_ResettleScores <ouronet-account>`.** This is the replacement for the deleted
`C_UnstaleMyScores`, and it is strictly better:

- **no `patron`** — the account named is the SUBJECT of a refresh, not a signatory (canon 2.2);
- **collects no IGNIS** — one of only two deliberately free client ops in the tree, the other
  being `PYTHIA|C_Link`, and justified the same way: BOUNDED, not cheap;
- **≤ 50 entities**, and each leaf is guarded by `URC_FvtMemberDebNeedsFix`, so an already-fresh
  member is skipped without a write. An account with no allocation pays one row read.

Its own doc states the intent: *"the usual caller is the account itself, fixing state some other
path left behind."* So the "re-sync for all users" is **six free transactions**, not a campaign —
and anyone may send them, for anyone.

### CLOSED 2026-12-24, AFTER THE MASTER DEPLOY — SWEPT DIRECTLY, 1,437 ROWS, 16 STALE

The section above left one question open: whether a stale row could sit OUTSIDE its account's
tier capacity, where `C_ResettleScores` would never walk it. It cannot, measured. And the sweep
was redone against a **broader population**, because the FVT oracle was the wrong instrument for
the question *"are all scores correct"* — it enumerates FVT present users, so its coverage is a
function of aggregator membership.

**The authoritative population is the table.** `(keys AQP-SCORE.SCR|T|UserScore)` = **1,437 rows**
— 221 accounts, **20 pools**, 48 scores — against the 14 aggregators the oracle reaches. Each row
key is `account|pool|score` (`rsplit('|', 2)`; no key carries a quote or backslash), and each was
passed through `URC_U-SCR|UserScoreDebStale`, the same predicate the oracle filters on, in batches
of 120.

**Result: 1,437 checked, 16 stale, 0 failed batches.** The 16 are exactly the rows belonging to the
6 users the FVT oracle reported — so nothing is stale outside its reach, and the two instruments
agree once you account for the oracle counting USERS where this counts ROWS.

**THE SWEEP WAS PROVED NON-VACUOUS BEFORE IT WAS BELIEVED.** An empty `filter` result is
indistinguishable from a predicate that never fires, so the 6 known-stale users were run FIRST and
returned 16 rows. A clean sweep after that is evidence; before it, it is a null result.

### The 16, characterised

| | |
|---|---|
| accounts | 6 |
| pools | `DHOuroLp-mRAo7_KLqsJI`, `OuroborosVestaLpPool-WT3oMpoD_g4w` |
| scores | Bronze/Golden `SnakePower` in two triplets (`-Q8MUmoWxOGW`, `1CYOzjiwZm55`) — never Silver |
| `ScoreDebBoost` | **true** on all four |
| `ScoreBoostClassLink` | **set** on all four |

That combination is the point: the staleness short-circuit returns false early when
`(not ScoreDebBoost)` **and** `BoostClassLink = BAR`. All four stale scores carry BOTH movable
inputs, so every stale row in the system is in the only category that is capable of drifting. No
row outside that category was found stale — which is the invariant holding, not an accident.

### All 16 are reachable by the free repair — each of the three gates checked

`ELITE|C_ResettleScores` is not unconditional; it has three ways to skip a row, and each was
measured rather than assumed:

1. **allocated?** `URC_DebAllocated` is **true** for all 16.
2. **inside the capacity window?** This is the one the earlier note worried about, and it is a
   real gate: `XI_ResettleUserDebAllocation` walks
   `(take (URC_DebSlotCapacityOf acct) (URC_DebSlots acct))`, and `URC_DebSlots` returns a
   **fixed 50-entry list** while capacities measured 18/46/48/6/40/41. So `debAllocated = true`
   is NOT sufficient — an entity past the cut is allocated and unreachable at the same time.
   Measured slot indices: **2, 3, 4, 5, 6, 7** — every one inside its own account's capacity.
   The tightest case is the `cap = 6` account, whose 6 non-BAR allocations exactly fill its
   capacity and whose stale entities sit at indices 4 and 5.
3. **authority rung FVT-linked?** `XI_ResettleUserEntity` skips an entity whose anchor rung has
   `ScoreFvtLink = BAR`. For a triplet the anchor is the SILVER rung; all four resolve to
   `OuroLpFarm-x_P-KU2bWWt9`. No skip.

**So the repair is six free transactions**, one per account:
`TS02-C4::ELITE|C_ResettleScores <account>` — no patron, no IGNIS, idempotent, and each leaf is
guarded by `URC_FvtMemberDebNeedsFix` so an already-fresh member costs a read and no write.

It could not be executed from here: `P|TS` composes `P|TALOS-SUMMONER` and an unsigned `/local`
is refused with `None of the guards passed` — correctly.

### "AND REMAINS AS SUCH" — the structural half

A row can only drift through the two inputs above, and V80 propagates **both** eagerly, in the
transaction that moves them. Both paths have live callers, which is the part worth checking rather
than trusting:

- Elite-DEB tier moves → `RPS::XE_ResettleUserDebAllocation` — `TS02-C4.pact:500`,
  `TS02-C3.pact:1883`
- boost-class promile moves → `RPS::XE_ResettleUserBoostClass` — `TS02-C3.pact:1836`, `:1922`

So the 16 are **pre-V80 residue**, not a live leak: drift that accumulated while repair was
on-demand, in the window before eager propagation existed. Clear them and the count should stay at
zero without anybody maintaining it.

**Re-run the whole sweep** (the batched filter over `SCR|T|UserScore` keys) to confirm zero after
the six calls. That number going above zero afterwards would mean a write path that moves a deb or
a promile WITHOUT its resettle leg — which is the only remaining way to make a score stale, and
worth finding immediately rather than repairing.
