# DEB & BOOSTER ALLOCATION — making score staleness IMPOSSIBLE rather than detectable

**Status: IMPLEMENTED — both halves, see §0.** Written 2026-12-23 from the conversation that
followed the OuroLpFarm inject failure. Owner rulings are marked **RULED**; anything else is
engineering proposal and may be wrong.

---

## 0. IMPLEMENTATION STATUS — 2026-12-23

**Both halves are built and gated, in `Deploy/PureV80`.** Read this before anything else in the
file; the rest describes the design and the reasoning, not the tree.

### Built, loaded, gate-green

| | |
|---|---|
| `AcquisitionSchemasV12` | `SCR|SubtieredIds`, `SCR|DebAllocation`, `SCR|BoostAllocation` |
| `AQP-SCORE` tables | `SCR|T|DebAllocation`, `SCR|T|BoostAllocation` (+ `create-table`, + evidence queued) |
| `AQP-SCORE` arithmetic | `UC_DebSlotCapacity`, banded↔flat converters, `UC_SlotListSet`, `UC_FirstFreeSlot`, `UC_TruncateSlots`, `UCk_BoostAllocation` |
| `AQP-SCORE` readers | `UR_DebAllocation`, `URC_DebSlots`, `URC_DebSlotCapacityOf`, `URC_DebAllocated`, `UR_BoostAllocation`, `URC_BoostSlots`, `URC_BoostAllocated`, `URC_ScoreEntityIdOf` |
| `AQP-SCORE` guards | `UEV_ScoreEntityExists`, `SCR|C>SET-DEB-SLOT`, `SCR|C>SET-BOOST-SLOT`, `SCR|XE>ALLOCATE` |
| `AQP-SCORE` writes / X | `WW_DebAllocation`, `WW_BoostAllocation`, `XI_SetDebSlot`, `XI_ReconcileDeb`, `XI_AutoAllocateDeb`, `XI_SetBoostSlot`, `XI_AutoAllocateBoost`, `XE_ReconcileDeb`, `XE_AutoAllocate` |
| **client entrypoints** | `C_SetDebSlot`, `C_SetBoostSlot` → `AQP-SCR|C_SetDebSlot`, `AQP-SCR|C_SetBoostSlot` on `TS02-C3`, with `INFO_AQP-SCR|SetDebSlot` / `SetBoostSlot` previews and IGNIS keys |
| **the behavioural change** | `URC_SingularUserScoreDeltaFromSignedUserBase` gates `deb` and `prom` on allocation; `XI_2|ApplySingularUserScoreDelta` auto-populates FIRST so the delta sees its own effect |
| tests | `[6.2.2]` `TX-SCORE-18`, 21 assertions incl. the staleness ORACLE |
| backfill | `REPL/tools/_allocbackfill.py` — sweeps the chain, refuses to emit if anyone is over a cap |

**Interfaces bumped: 3.** `AcquisitionSchemasV11→V12`, `AcquisitionScoresV17→V18`,
`TalosStageTwo_ClientThreeV21→V22`.

### LAZY CAPACITY — the change that DELETED `TS02-C4` from the plan, 2026-12-23

`§5` below still describes a `TS02-C4` orchestrator re-exposing twelve Elite-touching client ops
purely to append a reconcile leg. **That is no longer needed and is not being built.** Read §5 for
the Elite-surface enumeration, which still stands; ignore its conclusion.

**The replacement is one line.** `URC_DebAllocated` consults only the slots WITHIN the capacity
the account's CURRENT tier grants:

```pact
(contains score-entity-id
    (take (URC_DebSlotCapacityOf ouronet-account) (URC_DebSlots ouronet-account)))
```

A tier that FALLS therefore stops boosting the surplus **immediately**, with nothing notified and
nothing reconciled. The reason it works is the reason the eager design was hard: **no capacity is
ever STORED, so no capacity can ever be stale.** It is read live from DALOS, which Stage 2 may do
freely — it is Stage 1 CALLING Stage 2 that is forbidden, and this never does.

What this removes from the plan:

- `TS02-C4` — not needed. No new module, no new Talos, no re-exposed ops.
- The `URC_IzIdEA` enforcement on the 13 Elite sites — not needed for correctness. Elite movement
  needs no AQP leg at all, because nothing has to be told that a tier moved.
- `XE_ReconcileDeb` survives as **tidy-up, not correctness**: it clears the dormant slots so the
  stored row and the UI agree. Nothing depends on it running.

A tier that rises again relights whatever is still in the row. That is the friendly answer and
costs nothing to allow.

**This is strictly better than what §5 proposed** and it was found while implementing, not while
designing — the eager version was most of a module, and the lazy one is a `take`.

### COMPLETE — the deletion half landed 2026-12-23

**Everything in §7A is deleted, and the inject is short.** Measured on the 50-staker scale
fixture (`REPL/Kursan/AQP-scale-inject.repl`), with every stored deb deliberately left behind:

```
AQP-FVT|C_Inject   29,117 gas   ·   50 stakers, 50 of them stale   ·   it fixed NOTHING
```

That file used to need FIVE transactions to inject ten OURO — four `CCp_InjectFixChunk` pages at
~277,000 gas each plus a finalize — and its own header records the quadratic it found and drove
the fix for. The whole sequence is one call now, and the oracle count is **unchanged by it**,
which is the structural difference asserted rather than described.

| deleted | |
|---|---|
| `AQP-FVT` | `CC_Inject`'s fix phase (now the short **`C_Inject`**), `CC_InjectFinalize`, `CCp_InjectFixChunk`, `CCp_UnstaleAll`, `Cp_FvtFixSlice`, `C_UnstaleMyScores`, `XB_FvtInject`, `XI_CollectForcedFixPenalty`, Phase 6 + Phase 7 of the collect, `C_LatchStreamEligible`, `XI_LatchStreamEligible`, `URCi_LatchStreamEligible`, `URCi_UnstaleMyScores`, `UEV_StreamEligibleMemberOk`, `UEV_DriftLockedScoreEntity`, `UR_FVT\|StreamEligible`, `WU_Fvt\|StreamEligible`, 4 capabilities, 4 constants |
| `RPS` | `XE_FixUserFvtDeb` / `*In` / `*PenalizedIn`, `XE_FixUserMemberDeb`, `XE_FvtFixUserChunk`, `XE_FvtForcedFixCount\|Zero`, the five `XI_Fix*` bodies, both `WU_FvtForcedFixCount\|*` writers |
| `AQP-RPSC` | `URC_CollectForcedFixIgnis`, `CT_FORCED_FIX_RATE` |
| `MTX-AQP` | `C_2\|Inject`, the `MTX\|2\|C_Inject` defpact, `MTX-AQP\|C>INJECT` |
| `TS02-C3` | 8 wrappers; `AQP-FVT\|C_InjectCurrent` renamed to `AQP-FVT\|C_Inject` |
| `AQP-INFO` | 8 `INFO_` previews |
| `IGNIS` | 7 price keys and the whole `"unstale"` deterrence category |
| schema | `FVT\|Schema.stream-eligible` |

**`C_InjectStream` now works on every FVT.** The latch existed only to buy a freshness proof once;
the proof is free and permanent now, so the irreversible trade an owner had to make — give up
deb-boost and booster classes on every member, forever — simply does not exist.

### THE ONE THING THE DESIGN DID NOT ACCOUNT FOR, found while implementing

**`XI_2|RecomputeAffectedBoostAggregates` writes `ANK|T|UserBoost.aggregate-promile` and does
NOT touch the score rows.** So after deleting the repair machinery, a promile change on a path
that no stake flow covers would have left a score behind with nothing able to notice and nothing
able to fix it — the design's booster half (§4.3) was specified and not built.

The uncovered path is exactly one pair: **`AQP-POOL|CC_SyncSemiFungibleAnchors` /
`CC_SyncNonFungibleAnchors`**, the absolute anchor resync. Stake, unstake and the anchor sweep
all already propagate.

Closed by `RPS::XE_ResettleUserBoostClass` — for the <=7 entities the account has ALLOCATED to the
affected class, run **`XI_SweepRecomputeUserMemberIn`, the sweep's own leg, verbatim**: refold the
aggregate, bank pending at the OLD weight across every lane, refresh the score, rewrite the RPS
weight, resync the FVT mirror. One sequence, two triggers; a second implementation of
settle-before-weight-change is the defect class this tree records as #C9.

**The allocation table is what makes it affordable, and that is the point of the whole design.**
From the system side "which score rows does this promile change touch?" is scores-in-class x
present-users — the 2,115,859-gas measurement. From the ACCOUNT side it is one row read and <=7
refreshes, paid by whoever caused it.

**It is called from the Talos wrapper and it has to be.** `AQP-POOL` is module 03; the resettle
needs RPS (04), the allocation and the FVT mirror. Talos sits above all of them. `TS02-C3` also
needed a new `P|A_AddIMP` seat on RPS — without it both wrappers died with *"None of the guards
passed"*, which is how it first failed.

Pinned by `deb-staleness-reprice.repl`, whose `<<RP-5>>` **flipped from `true` to `false`**:

```
RP-4   aggregate-promile fell EXACTLY 10x (100.0 -> 10.000)
RP-5   the FVT member reads FRESH immediately -- the sync propagated
RP-6   ...and the true-triplet lane weight already refolded DOWN (220.0 -> 202.0)
RP-14/15/16  a SECOND resync is a no-op -- aggregate, lane and freshness all unchanged
```

That file used to be a THREE-step proof whose third step was `CCp_UnstaleAll`; it is a two-step
proof now, and the idempotence case (RP-14..16) is new — nothing in the suite had ever run the
sync twice, and the eager resettle is the thing that makes running it twice interesting.

### THE THIRD WAY A SCORE COULD GO STALE — found by running the tool, 2026-12-23

The design names two inputs that can move: the Elite-DEB tier and a boost class's aggregate
promile. Both are propagated eagerly. **There is a third way the formula's answer changes, and it
is not an input at all: changing WHICH ENTITIES the multipliers apply to.** That is
`AQP-SCR|C_SetDebSlot` / `C_SetBoostSlot` — a user, on purpose, in one transaction.

`XI_SetDebSlot` writes the allocation row and nothing else, and it cannot do more: AQP-SCORE is
module 02 and settling needs RPS (04) and the FVT mirror. So **as first shipped, a holder could
de-allocate a staked score and leave the stored deb-score, the score's total mirror and the FVT
mirror all holding the previous answer** — a stale score, created deliberately, in the round built
to make staleness impossible. The oracle would have reported it and nothing else would.

**Closed by a Talos leg, same shape as the anchor-sync one, and it covers TWO entities.** The one
being PLACED is reached by the allocation walk, which reads the row after the write. The one being
DISPLACED is reached by nothing — after the write it is in no list, so its name is read BEFORE the
core call and resettled through `RPS::XE_ResettleUserEntity`.

**AND AUTO-POPULATION HAD TO BE NARROWED, which is the more interesting half.**
`XI_2|ApplySingularUserScoreDelta` auto-allocated on every call, and every eager resettle bottoms
out there with a delta of `0.0`. So the first version of the fix made **de-allocation
impossible**: the user cleared a slot, the resettle refreshed the score, and the refresh put the
entity straight back into the first free slot. The de-allocation assertion read back the entity it
had just cleared.

Auto-population now runs **only on a non-zero delta** — i.e. on a position being created or
resized, which is what it was always described as. A refresh changes no position and must not
express an opinion about which entities the holder wants boosted.

**Pinned by `modules/UNITY-VESTA.repl` `<<UV-ALLOC>>`, and the fixture is the point.** The first
home for that test was `modules/AQP.repl`, on the TfStakeVault member. It PASSED — and it passed
for the wrong reason: by that point in the AQP chain the VCT suites have vacated every holder, so
the stored base was `0.0`, and `deb x 0 = 0` whether the entity is allocated or not. **Deleting the
fix did not break the test.** Found by sabotage, not by reading. The block now asserts a non-zero
base and a tier above 1.0 *before* it asserts anything else, because the same silent vacuity
returns the moment anything upstream vacates the vault. Both halves re-verified by sabotage:
removing the displaced-entity leg, and forcing auto-allocation back on, each turn it red.

### What is KEPT, deliberately

`URH_FvtStalePresentUsers`, `URC_FvtUserHasStaleMember(In)` and `URC_U-SCR|UserScoreDebStale`
survive as the **ORACLE** — read in the suite, never from a transaction. A design whose claim is
*"this state cannot occur"* needs the function that would detect it if it did.

`FVT|T|ForcedFixCount`, `UCk_ForcedFixCount` and `UR_FVT-FFC|Count` also survive: the table holds
real history, the reader keeps it readable, and **removing a `deftable` from a live module is a
Pact behaviour this repo has not tested.** The charge is gone, so outstanding counts are
forgiven, which is the right outcome for a penalty whose cause no longer exists.

## 0A. THE REMAINING WORKLIST — OWNER RULINGS, 2026-12-23 (evening)

**ALL SIX ITEMS ARE BUILT AND GATE-GREEN (2026-12-24).** What follows is the owner's
specification and what each item turned out to require. Read §0 first for the deletion half and
§0B for a defect this work surfaced.

### THE GOVERNING RULE, and it is narrower than "anything that touches Elite-Auryn"

**RULED:** *"what must count are the transactions that change the amount of total elite auryn."*

An account's tier is a function of `URC_EliteAurynzSupply`, which SUMS the Elite-Auryn token with
its frozen, reserved, vesting, sleeping and hibernation counterparts. So:

| | |
|---|---|
| **orchestrate** | anything that changes an account's TOTAL across those six |
| **leave alone** | anything that moves BETWEEN them, or between nonces |

**RULED, by example:** *"merging of Sleeping elite auryn nonces doesnt modify total EA amount, can
still be called via the normal Merge transactions for ortofungibles."* Every ortofungible-nonce
operation on a sleeping/vesting/hibernating EA batch stays on the generic path. That is not a
concession — those ops genuinely cannot move the tier, so an orchestrated twin would be a second
implementation guarding nothing.

### THE OPTIMISATION — **BUILT**, and it needed no new storage

**RULED:** *"it is wise to store deb at last interaction, to update the scores only when deb
moves instead on every elite auryn movement."*

**Measured: the system already stores it.** `deb` lives on the account's Elite row and
`DALOS::XE_UpdateElite` rewrites it from live supply on every movement that touches it. So the
value read BEFORE the operation **is** the deb at last interaction. A dedicated column would have
been a second copy of a number the system already keeps.

`TS02-C4::XI_ResettleIfDebMoved (account, deb-before)` is the leg. All nine `ELITE|C_*` doors bind
`deb-pre-<account>` before the core call and compare after; the bulk transfer pairs a per-account
list, because one receiver can cross a tier when another does not. On the common path the whole
leg is **one decimal comparison and no write** — which is what makes it affordable to put on
EVERY Elite-moving entrypoint rather than only the ones that look dangerous.

Pinned both ways by `[6.2.2] <<SCR-19b>>`: passing the current deb must write nothing and say so;
passing a value that cannot be a real deb must run the resettle.

**AND THE TWO CONDITIONS ARE DIFFERENT QUESTIONS.** **RULED:** *"ADDING or REMOVING a score ID
from its slot also triggers an in place update of said score after the ADD/REMOVE event."* A slot
write moves no Elite-Auryn, so the deb gate would correctly do nothing — and the entity still
needs re-settling, because WHICH entities the multiplier applies to has changed. That case is
unconditional and lives on the slot writers (§0's "third way", already built). Neither condition
implies the other.

### THE WORKLIST — ALL SIX ITEMS NOW CLOSED (2026-12-24)

Every item in the owner's 2026-12-23 specification is built and gate-green. What follows replaces
the "still missing" list; the reasoning each item taught is kept, because three of the six were
wrong on the first attempt and the reasons are reusable.

**1 · TRANSFER VARIANTS — DONE.** `ELITE|C_MultiTransfer` and `ELITE|C_MultiBulkTransfer`, with
`UEV_AnyEliteAuryn` / `UEV_NoEliteAuryn` as exact complements over a LIST. The owner's rule is
`any`, not `all`, and the test drives a **mixed** list explicitly — nine ordinary ids plus one
Elite — because a pure list would pass against an `all` implementation.

**`C_MultiBulkTransfer` resettles ONLY the sender, stated in its `@doc` rather than hidden.**
`executee-array` is a list of lists, so the distinct receiver set is caller-sized and resettling
all of them is the unbounded fan-out the whole design exists to avoid. A receiver who crosses a
tier there is repaired by their next movement, their next stake, or `ELITE|C_ResettleScores`.
`ELITE|C_BulkTransfer` takes a flat list and does resettle every member.

**2 · CLEAR DISPO — DONE,** both variants, and it has **no id to test**: it force-spends
Elite-Auryn at 2.5x the OURO debt, so it always moves a total. The generic pair therefore refuses
UNCONDITIONALLY rather than branching on a token — and the refusal had to be asserted, since no
`IzIdEA` call appears on that path at all. `ClearDispoForeign` resettles the **executee**: the
generic version's own `@doc` records that clearing spends *the executee's* Elite-Auryn. The
executor signs and pays gas; the tier that can move is not theirs.

**3 · THE AUTOSTAKE SURFACE — DONE.** Five doors (`Coil`, `Curl`, `ColdRecovery`, `HotRecovery`,
`DirectRecovery`), chosen by measurement: a scan of `10_ATSU.pact` with docs and comments
**stripped** shows those five move a reward-bearing token, while `Cull`, `Redeem`, `Fuel` and
`Syphon` move the REWARD token, which on `EliteAuryndex` is AURYN. The first pass of that scan
read raw bodies and "matched" everything, because the `@doc`s discuss `c-rbt` at length — a prose
mention is not a code path.

**THE GUARD KEYS ON THE PAIR, NOT THE TOKEN, and that is why this surface was missed twice.** A
coil's caller names a REWARD token, and `08_ATS.pact`'s own mainnet note records that Elite-Auryn
is *"a reward token nowhere"* — so a token-level test reads FALSE on every coil and guards
nothing. What moves an Elite total is the reward-BEARING token the pair mints or burns, a property
of the pair. **Both RBTs are tested, cold and hot**: only the cold one is Elite today, and keying
the guard on that measurement would make it silently wrong the first time a pair ships with an
Elite hot RBT.

**AND IT SURFACED A LATENT DEFECT IN `URC_IzIdEA`** — see §0B.

**4 · THE PROMILE GATE — DONE, and the place matters more than the gate.** `aggregate-promile`
is already stored, exactly as `deb` turned out to be, so again no column was added. But the first
attempt put the before/after comparison inside `RPS::XI_ResettleUserBoostClass` and **that is
wrong**: the thing which rewrites the aggregate is the anchor SYNC CORE, which runs before that
leg is reached. A comparison taken there compares the new value with itself, finds no change, and
skips the very walk the sync exists to drive — measured as `deb-staleness-reprice.repl`
`<<RP-5>>` going red with the member still stale.

**A bracket has to ENCLOSE the thing that moves the value.** Only the Talos wrapper can: it calls
the sync. `TS02-C3::XI_ResettleBoostIfPromileMoved` holds the gate, and the two sync wrappers
capture a per-class promile list before the core and `zip` it after — per class, because one sync
can move one class and leave another alone. Driven both ways by `<<RP-17>>` / `<<RP-18>>`, because
RP-14..16 (a second sync changes nothing) is consistent with the gate firing AND with the gate
being absent and the work merely idempotent — different claims, only one of them the optimisation.

**5 · THE AQP RETIREMENT PASS — DONE, and the answer is ZERO.** A reachability diff between the
V80 baseline and HEAD — every name whose only remaining occurrence is its own definition site,
strings and comments stripped — found **0 definitions that had callers before the deletions and
have none now.** The deletion pass took the helpers along with their callers, because the
`XI_Fix*` family went out with the `XE_` doors and the `C_` entrypoints that reached them.

What the pass DID find was stale TEST scaffolding: `[6.2.18]_AQP-EVICT`'s forced-fix branch could
never be taken again, and its skip message named two files V80 had deleted. Replaced with the
stronger statement — the count cannot RISE, because nothing increments it.

**AND "THIS FUNCTION IS GONE" IS NOT ASSERTABLE FROM INSIDE PACT**, which is worth knowing. The
first version tried `(expect-failure "no such member" (RPS.XE_FixUserFvtDebPenalizedIn ...))`.
That does not fail at runtime — it fails to COMPILE, while the file is being loaded, before any
`expect-failure` exists to catch it, and it takes the whole suite down. Absence is a property of
the tree, enforced by the gate: every suite loading at all is the proof that no surviving caller
names a deleted function.

**6 · THE PREVIEWS — DONE, and the price adjustment is ZERO.** The owner's ruling was that the
Elite entrypoints need no new `INFO_` of their own, *"or at the most update the existing ones to
account for when a token is elite auryn, and adjust the price accordingly."*

Measured: **no adjustment is owed.** `INFO_DPTF|Transfer` already carried an Elite branch, and the
price already distinguishes Elite transfer classes (`URC_TransferClasses` returns the
`CX_Class2TransferElite` / `Class3TransferElite` types). The resettle leg collects **no IGNIS** —
`ELITE|C_ResettleScores` is one of the two deliberately free client ops in the tree — so an Elite
transfer is quoted exactly what the generic one is.

What the previews gained instead is **disclosure of the WORK**, which is a different question from
the PRICE and was being conflated when this was first scoped. `ELITE::URC_DebWouldMove(account,
delta)` answers, before the transaction, whether a movement will cross a tier — and `deb` being a
step function makes "no" the common answer. The single-transfer preview asks both ends, because a
transfer lowers the sender's total and raises the receiver's and the two can cross independently,
in opposite directions. The BULK preview asks the **sender only, summed**: the receiver list is
caller-sized, and a preview that scaled with it would be the same unbounded read this design
exists to remove. Execution still resettles every receiver; it simply is not predicted.

### WHERE THE CODE LIVES — RULED

*"the update and tables are kept in the ELITE module, and TS02-C4 orchestrates from dptf tft ats
atsu and elite modules, and of course aqp-modules."* Built that way: `ELITE|T|Orchestration` and
the switch are in ELITE; TS02-C4 binds DPTF/TFT/DALOS/ELITE/RPS today and will add ATS/ATSU.

## 0B. A LATENT DEFECT THE AUTOSTAKE GUARD SURFACED — `URC_IzIdEA` ANSWERED TRUE FOR BAR

Found 2026-12-23 while wiring item 3, and it is the kind of defect that cannot be found by
reading: the function was correct-looking, had one caller, and that caller was in archived DPMF.

```pact
(contains id [ea-id fea rea vea sea hea])      ;; fea/rea/vea/sea/hea are BAR when unset
```

`UR_Frozen` / `UR_Reservation` / `UR_Vesting` / `UR_Sleeping` / `UR_Hibernation` each answer
**BAR** when Elite-Auryn has no counterpart of that kind — which is the live state for most of
them. So the membership test matched **every "this slot is unset" sentinel in the system**, and
`URC_IzIdEA("|")` returned `true`.

**NOT THEORETICAL.** `UR_HotRewardBearingToken` is BAR on any ATS pair without hot recovery, so
the new autostake guard reported `Auryndex` — cold RBT AURYN, hot RBT unset — as Elite-bearing.
Ordinary coils would have been refused by the generic door and pushed onto the Elite orchestrator
to pay a score resettle they do not need. The operation would still have *worked*, which is why
nothing would have complained: one door accepts, and the extra cost is gas the station absorbs.

**Fixed** by excluding BAR first, and pinned by its own regression case in `[6.2.2] <<SCR-19>>`.
The owner confirmed it as a real defect on 2026-12-24.

**THE GENERAL SHAPE IS WORTH KEEPING.** A predicate built by listing optional ids will match the
sentinel that means "there is no id here" unless it says otherwise. Any `(contains x [a b c])`
over values that can be BAR has the same hole.

## 1. WHAT HAPPENED, MEASURED

`AQP-FVT|CC_Inject` and `CC_InjectFinalize` both stopped fitting in a transaction on
`OuroLpFarm-x_P-KU2bWWt9`. Measured against mainnet 2026-12-22:

```
present users                                     220
STALE users                                         0
URH_FvtStalePresentUsers  (the freshness GATE)   2,115,859 gas
URH_FvtPresentUsers       (the list it filters)     56,796 gas
CC_InjectFinalize         (total)                2,140,625 gas
per-transaction limit                            2,000,000
```

**The gate is 99% of the call, and the answer was ZERO.** 2.1M gas was spent proving nothing
needed doing. The injection it guards is ~25,000 gas.

Why it costs that: the gate re-derives the whole deb formula per user per score rung.
OuroLpFarm has 2 enabled members, both TRIPLET, so 3 rungs each:

```
220 users × 2 members × 3 rungs = 1,320 full re-derivations  ≈ 1,560 gas each
```

Every inject route runs it — `CC_Inject` (05_FVT:4289), `CCp_InjectFixChunk` (:4398),
`CC_InjectFinalize` (:4449), `CCp_UnstaleAll` (:4475), and the MTX defpact
(07_MTX-AQP:454, :507). **There is no door that isn't behind it**, including the door that
exists to page the work when it is too large.

### The precise flaw

Not the rule — "do not inject on a wrong divisor" is correct and load-bearing. The flaw is that
a GLOBAL assertion ("no member is stale") is proven by EXHAUSTIVE LOCAL RE-DERIVATION at the
moment of use. That is O(users × rungs) and cannot be made cheap by checking harder.

**The repair was paged; the detection was not.** `CCp_InjectFixChunk` exists precisely because
someone foresaw "too many stale to fix in one transaction" — and then assumed the PROOF would
always fit. It crossed the limit at roughly 213 users. Every other farm is on the same curve.

---

## 2. WHAT THE INPUTS ACTUALLY ARE

```pact
deb-score = (base + base-for-boost × prom/1000) × deb

base            stored on the user's own row — written by the stake that changes it
base-for-boost  same, or the user's OWN row on the hub score (boost-link)
prom            ANK::UR_UB|AggregatePromile(account, boost-class)   ← per account, STORED
deb             DALOS::UR_Elite-DEB(account)                        ← per account, STORED
```

Both live inputs are **per-account stored point reads**:

```pact
UR_Elite-DEB(acct)              = (at "deb" (UR_Elite acct))
UR_UB|AggregatePromile(acct,bc) = (at "aggregate-promile" (UR_UB|Data acct bc))
```

So there are exactly **two causes** of staleness, and both are per-user:

1. the account's **Elite DEB tier** moves
2. the account's **aggregate promile** in a boost class moves (they stake/unstake a booster,
   or an anchor is revoked/swept)

Nothing decays with time. Every instance is caused by a transaction that names the user.

---

## 3. WHY THE OBVIOUS FIXES WERE REJECTED

Recorded because each was proposed and each is wrong, and the reasons are the design.

**Epoch bumped by writers** — needs a complete enumeration of every writer of a deb input.
Owner: *"you can't know every transaction that installs score in a farm."* An incomplete
enumeration fails SILENTLY, on the divisor.

**Store the inputs at FVT level and compare** — withdrawn. There is no global promile;
`UR_UB|AggregatePromile` is per account. Nothing global to compare.

**Eager refresh of the user's rows on any input change** — unbounded. There is no cap on
deb-enabled scores, so a plain Elite Auryn transfer would carry unbounded cost. Also blocked:
DALOS is Stage 1 and cannot call AQP (Stage 2).

**Per-tier RPS indices (bucket the 50 DEB tiers)** — the aggregate decomposes to
`Σ_T deb(T) × PreDebSum(T)`, 50 terms instead of N. But RPS is already kept per
`(fvt, reward-lane, score-entity)`, so a tier dimension multiplies it:
**250 triplets × 50 tiers = 12,500 index rows per inject.** Worse than what we have. Dead.

**Inject on the stored divisor, repair opportunistically** — **RULED OUT (owner).**
*"Each earner must earn, when the inject occurs, at its current score as it is with its current
deb, not at the score that was (higher or lower)."* Arithmetically the mirror is consistent
(`WU_Fvt|TotalDebScore` is maintained by delta), so nothing mis-splits — but a user whose deb
FELL would keep earning at the better rate. Not acceptable.

**Restrict large farms to drift-locked membership** — **RULED OUT (owner).** DEB-enabled farms
must stay DEB-enabled at any size.

### The impossibility, stated once

Conservation pins it. `index += amount / Σ(pre × deb)` needs that denominator EXACT at that
instant. No accumulator makes an out-of-band weight change lazy, because the increment is
divided by the thing that changed. RPS makes DISTRIBUTION lazy; it cannot make WEIGHT
MAINTENANCE lazy.

So the options are exactly two: **never go stale**, or **allow untruthful injects**. The second
is ruled out. Therefore: never go stale — which is only affordable if the work is BOUNDED.

---

## 4. THE DESIGN — BOUNDED ALLOCATION

**RULED (owner).** DEB boosting and booster-class boosting become a **finite allocation the
user spends**, not an automatic property of every score they touch.

| | positions | bound |
|---|---|---|
| **DEB** | `1 + small Elite tier` → **2 … 50** | a TRIPLET counts as ONE score entity |
| **booster class** | **7** score entities per class | mirrors "a class may hold up to 7 boosters" |

With the allocation bounded, the eager update is bounded, so **nothing can ever be stale** — and
the entire detection subsystem is deleted rather than optimised.

### 4.1 The DEB allocation table

One row per account. Owner's shape, mirroring the `7.7` tier display:

```
base-id          : string                      position 0
tier-one-ids     : object{SubtieredIdsSchema}  positions 1..7
tier-two-ids     : object{SubtieredIdsSchema}
… through tier-seven-ids                       → 1 + 49 = 50 positions
active           : integer                     how many are occupied

SubtieredIdsSchema  { st1 … st7 : string }
BAR ("|") marks a free position
```

*Engineering note, non-blocking:* a flat `[string]` of 50 is simpler to iterate and mutate
(`take`/`drop` instead of 8 field reads plus key arithmetic) with identical semantics; the UI can
still present it as 7×7. Owner's call — the nested form is what is written down here.

### 4.2 Auto-population and eviction — RULED

- Positions fill **automatically**: interacting with a deb-enabled score writes it into the first
  free position.
- **Downward reconciliation on interaction.** If the account's current tier grants fewer
  positions than are occupied (e.g. 35 held, tier now allows 33), the **last 2 are evicted** at
  the next interaction. No prompt.
- **When full and within allowance, nothing happens.** 47 allowed, 47 filled → the check passes
  and the new score is simply not deb-boosted. **No eviction to make room.**
- A **tier downgrade** (7.7 → 1.1) drops the surplus — up to 48 allocations — **no questions
  asked.** The user may re-allocate afterwards.

*This is the worst case of the whole design: 48 revocations in one transaction, bounded at 50.*

### 4.3 The boosters — the easy half

`WW_UserBoost(account, boost-class-id, aggregate-promile)` is the **single write point** for
aggregate promile. The module says so itself: *"WU_UserBoost|AggregatePromile — not used:
mutates via WW_UserBoost (full row)."*

```
ANK|T|UserBoostAllocation    key = <account>|<boost-class-id>     7 positions

every XI_ that calls WW_UserBoost
    -> after the promile changes, refresh that account's ≤7 allocated score entities
       for THAT class
```

**No Talos, no new module, no layer problem** — ANK and AQP-SCORE are both Stage 2, so ANK
refreshes through a modref. The hook belongs in the `XI_` callers, not in `WW_UserBoost` (a
writer must not orchestrate), and those callers are enumerable FROM that one function.

**This half is self-contained and can ship first.** It needs no ruling and no new module.

---

## 5. THE ELITE SURFACE — INVESTIGATED 2026-12-23

### 5.0 `ELITE` ALREADY EXISTS. Do not create it.

`1_SOVEREIGN/STAGE_01/2_Core/07_ELITE.pact`, implementing `EliteV3`. Its own `@doc`:

> *"the Elite-account helper core … holds no domain tables of its own, instead providing
> Elite-Aurynz supply reads (summing the Elite-Auryn token plus its frozen/reserved/vesting/
> sleeping counterparts) and **XE_UpdateElite entrypoints that recompute an account's Elite tier
> when Elite-Auryn balances move.** Other modules call it on transfers/mints to keep Elite tiers
> current."*

It already provides exactly the two things this design needs:

```
URC_EliteAurynzSupply(account)      the full total, all variants summed
URC_IzIdEA(id) : bool               IS THIS ID AN ELITE-AURYN VARIANT  <- the guard predicate
XE_UpdateEliteSingle(id, account)   recompute one side
XE_UpdateElite(id, sender, receiver) recompute both sides of a transfer
```

**So the module is not new work.** What is missing is the leg AFTER the recompute: refreshing the
account's allocated scores. ELITE is Stage 1 and cannot call AQP, which is why `TS02-C4` exists.

### 5.1 The surface, enumerated

`XE_UpdateElite*` is the choke point. Every path that can move a tier calls it. Measured:

```
TS01-C1   12 client ops   DALOS|C_UpdateEliteAccount, DALOS|C_UpdateEliteAccountSquared,
                          DPTF|C_WipeSlim, DPTF|C_Wipe,
                          DPOF|C_WipeSlim, DPOF|CC_WipeHeavy, DPOF|C_WipePure,
                          DPOF|C_WipeClean, DPOF|Cp_WipeSlice,
                          DPOF|C_Transmit, DPOF|C_Transfer, DPOF|C_BulkTransfer
TFT        1 call site    the true-fungible transfer core covers its own path
```

**`TS02-C4` re-exposes those 12, each with an AQP reconcile+refresh leg appended.**

### 5.2 THE GAP TO CLOSE — `URC_IzIdEA` is effectively unused

The predicate that should keep Elite ids off the un-orchestrated paths is referenced in
**exactly one module: `00_DPMF.pact` — which is in ARCHIVE MODE.** Live code does not use it.

So the enforcement half does not exist yet. Every Stage-1 generic op listed above must gain
`(enforce (not (ref-ELITE::URC_IzIdEA id)) …)` and the Elite ids must route through `TS02-C4`
instead. **That enforcement, plus a gate check that no new generic path appears without it, is
the registry this design needs** — and it is now a 13-site list rather than an open question.

## 5A. THE NEW TABLES AND SCHEMAS — and where they must live

**Two new tables. Nothing else is added; everything else in this round is deletion.**

### Layering correction — they do NOT live in ELITE

The first sketch put the allocation writes in `ELITE`. That is wrong, and the reason is
decisive: **AQP must WRITE the allocation itself**, because auto-population happens when a user
stakes into a deb-enabled score — an AQP operation. `ELITE` is Stage 1, below AQP, so AQP cannot
write a table ELITE owns.

**The tables live in `AQP-SCORE`.** `ELITE` is unchanged. `TS02-C4` sequences
`Stage-1 Elite movement leg → AQP reconcile+refresh leg`, and the AQP leg reads the new tier
downward from DALOS, which is always legal.

### Table 1 — the DEB allocation, per account

```pact
(defschema SCR|SubtieredIds
    st1:string  st2:string  st3:string  st4:string  st5:string  st6:string  st7:string )

(defschema SCR|DebAllocation
    base-id:string                              ;; position 0
    tier-one-ids:object{SCR|SubtieredIds}       ;; positions 1..7
    tier-two-ids:object{SCR|SubtieredIds}
    tier-three-ids:object{SCR|SubtieredIds}
    tier-four-ids:object{SCR|SubtieredIds}
    tier-five-ids:object{SCR|SubtieredIds}
    tier-six-ids:object{SCR|SubtieredIds}
    tier-seven-ids:object{SCR|SubtieredIds}     ;; -> 1 + 49 = 50 positions
    active:integer )                            ;; how many are occupied

(deftable SCR|T|DebAllocation:{SCR|DebAllocation})   ;; Key = <Ouronet-Account>
```

`BAR` marks a free position. A TRIPLET occupies ONE position (its triplet id).

### Table 2 — the booster allocation, per account per class

```pact
(defschema SCR|BoostAllocation
    e1:string  e2:string  e3:string  e4:string  e5:string  e6:string  e7:string
    active:integer )

(deftable SCR|T|BoostAllocation:{SCR|BoostAllocation})
;; Key = <Ouronet-Account> | <Boost-Class-ID>
```

Flat seven — no sub-tiering, because the bound is a constant rather than tier-derived.

### What is NOT added, and why that is the point

**No `deb-at-write` / `prom-at-write` columns.** Those were for DETECTING staleness. Nothing can
go stale, so nothing is compared — the oracle re-derives from scratch, which is fine for a
test-only function. The earlier draft's self-describing columns are dropped.

**No per-user staleness flag, no per-FVT stale counter, no epoch, no version integer anywhere.**
Every one of those was a way to track a condition this design makes unreachable.

### One schema SHRINKS

`stream-eligible` is removed from the FVT row (see 7C — tested, legal, no migration, the
orphaned value lingers unreachable on pre-V80 rows).

### Where the formula must now read

`URC_SingularUserScoreDeltaFromSignedUserBase` currently reads `deb` and `prom`
**unconditionally**. It must become conditional on allocation:

```
deb  applies only if this entity occupies a position in SCR|T|DebAllocation(account)
prom applies only if this entity occupies a position in
     SCR|T|BoostAllocation(account | boost-class-link)
otherwise  deb = 1.0  and  prom = 0.0
```

Read the allocation row ONCE per transaction and thread it down as an argument — the `*In`
convention this codebase already uses (`XE_FixUserFvtDebIn fvt-id user-id members reward-rows`).
Do not re-read it per rung.

---

## 6. THE REMAINING WAYS A SCORE COULD GO STALE — all closed

**Score definition toggled `deb-boost` ON** — no problem. The tables update silently at the next
interaction.

**Score definition toggled `deb-boost` OFF** — would strand every holder. **RULED (owner): an
enabled DEB cannot be disabled. It is immutable.** Closed by construction.

**Boost class revoked** — `ANK|C>REVOKE-BOOST-CLASS` enforces `anchors == 0`. A class must be
EMPTY first, and emptiness is reached through anchor revocations, which already refold every
holder's aggregate via `XI_2|RecomputeAffectedBoostAggregates`. By the time the class can be
revoked, every promile in it is 0 and the scores were already refreshed. **No hole.**

**Anchor revoked / swept** — affects every holder of that anchor, unbounded. Already a PAGED
operation (`CC_SweepBegin` → `CCp_SweepRecomputeChunk`). Under this design each page also
refreshes the allocated scores of the users it touches — bounded at 7 per user, paged overall.

**Hub base changes (boost-link satellites)** — already handled: `URC_HubsFirstScoreIds`
guarantees the hub is written before its satellites inside the same stake transaction.

---

## 7. WHAT THIS CHANGES, FUNCTION BY FUNCTION

This is the section to read before implementing. The inject is what exposed the problem, but it
is not the only thing the fix touches — **collect and evict pay the same tax, and stake gets
MORE expensive, not less.**

### 7.1 Inject — the reason we are here

| | today | after |
|---|---|---|
| `CC_Inject` | scan + inline fix + distribute | **`C_Inject`** — distribute. The fix phase is deleted. |
| `CC_InjectFinalize` | scan + `enforce (= 0 stale)` + distribute | **deleted.** Its only distinct behaviour was refusing when something was stale. Nothing can be stale. |
| `CCp_InjectFixChunk` | page the fix, re-scanning each call | **deleted.** |
| `MTX|2|C_Inject` | 2-step defpact: fix, then inject | **deleted or collapsed** to the single-tx inject. |
| `InjectChooser` (UI) | simulate two entrypoints, pick, or refuse | **deleted.** One button, one entrypoint, always fits. |

```
CC_InjectFinalize   2,140,625 gas   ->   C_Inject   ~25,000 gas      O(1) in membership
```

### 7.2 Collect — a quieter win, and it was paying the same tax

`XI_1|CollectPayCore` runs **Phase 7**: `XE_FixUserMemberDeb collector fvt-id score-entity-type
score-entity-id` — it force-fixes the collector's own deb mid-collect and records the 2e penalty
against them.

After: **the collector is never stale, so Phase 7 is a no-op and is deleted.** Collect gets
cheaper, and `URCi_CollectFull` loses a term — its own doc currently lists *"the Phase-7
forced-fix penalty"* as part of the quoted cost, so the **cost preview shape changes** and the
IGNIS leg for it disappears.

### 7.3 Evict — the same deletion, multiplied by the leg count

`XE_EvictPay -> XI_CollectPay -> XI_1|CollectPayCore` reaches the same Phase 7. So **every evict
leg pays a deb fix today**, and every one of them stops.

This compounds with the V76 lane-scan lift (~87,685 -> 47,679 per leg). On a 500-leg nightly
campaign the fix removal is a second, independent reduction — **size it by simulation, not by
this document.**

### 7.4 Stake / Unstake — these get MORE expensive, and that is the trade

They already recompute and write deb-scores through
`URC_SingularUserScoreDeltaFromSignedUserBase`, so the score itself is refreshed for free.
What is ADDED:

- **auto-population**: if the score is deb-enabled and a position is free, write it into the
  allocation table (1 row read, 1 write)
- **downward reconciliation**: if the current tier grants fewer positions than are occupied,
  evict the surplus (bounded at 48 in the worst case)
- the same for the booster-class allocation (bounded at 7)

**This is where the cost moved to.** The system stops charging every injector 2.1M gas to prove
a global property, and instead charges each user a bounded amount on their own transactions.
That is the whole trade, and it should be stated plainly in any review: *stake and Elite-Auryn
movement get slightly more expensive so that inject, collect and evict stop being impossible.*

### 7.5 Elite Auryn movement — new cost where there was none

Every path that changes an account's Elite total gains: a tier comparison (cheap, usually
unchanged) and, **only when the tier actually crosses**, a refresh of up to 50 allocated scores
plus the surplus eviction. Rare, bounded, paid by the account whose tier moved.

### 7.6 Booster staking — new cost where there was none

Staking or unstaking a booster refreshes the ≤7 score entities allocated to that class. Bounded
at 7 by construction.

---

## 7A. WHAT GETS DELETED

Dead once nothing can go stale:

```
the freshness gate in CC_InjectFinalize      the 2e forced-fix accounting:
CC_InjectFinalize                               FVT|T|ForcedFixCount
CCp_InjectFixChunk                              UR_FVT-FFC|Count
CCp_UnstaleAll                                  the IGNIS reimbursement at next collect
Cp_FvtFixSlice                               XE_FixUserFvtDeb / *In / *PenalizedIn
C_UnstaleMyScores                            XE_FixUserMemberDeb
CC_Inject's fix phase                        Phase 7 of XI_1|CollectPayCore
MTX|2|C_Inject (the 2-step defpact)          URC_FvtUserHasStaleMember(In)
C_LatchStreamEligible                        UEV_StreamEligibleMemberOk
FVT|C>LATCH-STREAM-ELIGIBLE                  XI_LatchStreamEligible
URCi_LatchStreamEligible                     the `stream-eligible` field itself
```

### 7A.0 THE STREAM LATCH GOES TOO — and it is a feature, not just a deletion

`C_LatchStreamEligible` exists for ONE reason, stated in its own `@doc`: a stream
*"divides by the stored total-deb mirror and pays against stored per-member deb for its whole
duration, with no fix loop and no freshness enforce"*, so the latch *"pays for that proof ONCE
instead of at every drip"*, at the price of admitting *"only drift-locked members ... a score
carrying deb-boost or a boost class can never join it."*

**Once nothing can go stale, that proof is free and permanent for every FVT.** So:

- `C_LatchStreamEligible`, its capability, its `XI_`, its `URCi_` and
  `UEV_StreamEligibleMemberOk` are all deleted.
- **`C_InjectStream` works on EVERY FVT**, including deb-boosted and booster-boosted ones.
  Streaming stops being a thing you trade your boosts away for.
- The permanent, irreversible decision an owner currently has to make — give up drift-capable
  membership forever to unlock streams — **ceases to exist**.

That is a genuine product gain that falls out of the refactor, and it should be named as one.


`URH_FvtStalePresentUsers` and `URC_U-SCR|UserScoreDebStale` are **KEPT as the ORACLE** — never
called from a transaction, asserted in the REPL after every mutation to return `[]` / `false`. A
design that claims staleness is impossible must be continuously checked by the function that
can detect it. **Deleting the detector would remove the only evidence the claim is true.**

### 7A.1 The cascade this implies — budget for it

Deleting a function from a module is an **interface change**, so every one of those removals
cascades:

- **interfaces**: `AcquisitionRewardPerShareV18`, `AcquisitionFarmsVaultsTreasuriesV16`,
  `AcquisitionSchemasV11`, `TalosStageTwo_ClientThreeV21` and anything naming them, each +1,
  with every consumer updated in lockstep (`INTERFACE_VERSIONING.md`).
- **IGNIS price keys**: every deleted priced entrypoint drops its key — and **IGNIS is a Stage 1
  module that must ship in the SAME round**, or the V76/V79 defect repeats exactly
  (`Key AQP-FVT|C_... not found in object`, 13 operations dead on mainnet for a day).
- **Talos**: the `TS02-C3` wrappers for every deleted entrypoint go with them; `TS02-C4` is new.
- **AQP-INFO**: the `INFO_` previews for the deleted entrypoints go too.
- **Registry + UI**: `pactSignatures.generated.ts` / `executionSpecs.generated.ts` regenerate
  from the chain, but the HAND-WRITTEN `OpSpec` entrypoint literals do not — `aqpConsumerSpecs`,
  `fvtOwnerSpecs`, `InjectChooser`, `FvtUnstaleFlow`, `BatchedUnstaleFlow`,
  `UnstaleHeaderButton`, `MasterCollectHeaderButton`.
- **Cronotons**: the Hub's evict/inject campaigns. The rename and the deploy are the same
  instant; there is no window where both names resolve.

---

## 7B. WHAT IT BUYS, AND HOW

Stated as properties rather than numbers, because the numbers move:

**1. The inject stops depending on membership.** `C_Inject` is O(1) at 220 users or 1,000,000.
The farm can grow without the operation that feeds it getting harder. *How:* there is no global
property left to prove, because the property is maintained at every write instead of checked at
every read.

**2. Collect and evict get cheaper for free.** Both reached the same Phase 7 fix. *How:* the
same deletion, in a shared code path neither of them owned.

**3. An entire subsystem disappears rather than getting faster.** Fourteen functions, a table,
a penalty-accounting mechanism and a UI flow. *How:* the problem is removed, not optimised —
which is the only kind of fix that does not need re-optimising at the next order of magnitude.

**4. The failure mode improves.** Today's failure is a 2.1M-gas refusal: loud, expensive,
survivable. The failure mode of a maintained flag would be a wrong divisor: silent and monetary.
This design has **neither**, because it maintains no flag — it makes the invalid state
unreachable. *How:* bounded eager update, enforced at allocation time.

**5. DEB becomes worth more.** A capped, allocatable boost is a reason to climb Elite tiers and
a decision the user makes deliberately. *How:* scarcity, with a cap users want to raise rather
than an invisible global limit discovered at the worst moment — which is precisely where this
started.

**6. The cost lands on whoever causes it.** A user whose tier moves, or who stakes a booster,
pays for the consequences of their own action. Today the injector pays 2.1M gas for everyone
else's drift. *How:* eager, bounded, at the originating transaction.

### What it costs, stated honestly

- stake/unstake, Elite-Auryn movement and booster staking all get more expensive (bounded)
- a new module, a new Talos, a new table per account per concern, and a migration under pause
- a large interface cascade and a coordinated IGNIS round
- **a semantic change to a live system**: not every deb-enabled score a user holds will be
  deb-boosted any more. That is a product change, not just an engineering one.

## 7C. REMOVING A FIELD FROM A LIVE SCHEMA — TESTED, 2026-12-23

The `stream-eligible` field becomes dead. The question was whether a deployed schema may SHRINK.
It can, and the behaviour was measured rather than assumed:

```
v1 schema {a, b}  -> write row1 {"a":"hello","b":true}
v2 schema {a}     -> module UPGRADES CLEANLY, no abort, no migration

  narrow projection of the old row   "hello"
  FULL read of the old row           {"a":"hello","b":true}     <- orphan survives
  a NEW row                          {"a":"world"}
  after (update) on the old row      {"a":"changed","b":true}   <- orphan STILL survives
  (select) over the table            [{"a":"changed","b":true}]
```

**Findings:**

1. **Shrinking a schema is legal and needs no migration.** The narrower module loads over the
   wider one and nothing aborts — in contrast to ADDING a field, which leaves pre-existing rows
   without it and does need a backfill (CLAUDE.md records that asymmetry; `with-default-read`
   defaults an absent ROW, not an absent FIELD).
2. **The orphaned value is immortal on existing rows.** `update` MERGES, so the removed field
   survives every subsequent update. Only a full `write` (whole-row replace) drops it.
3. **It is unreachable from code**, which is the point: `(at "stream-eligible" …)` no longer
   compiles against the narrow schema, so nothing can read it by accident.
4. **The table becomes heterogeneous** — old rows carry the key, new ones do not. Harmless for
   field access; it would matter to anything comparing WHOLE ROW OBJECTS for equality. Check for
   that before relying on it.

**So `stream-eligible` can simply be removed from the schema.** No migration, no backfill, no
lingering reachable state. Rows written before V80 keep a dead key that nothing can see.

---

## 7D. SCOPE — RULED (owner): THIS IS V80, AND IT IS LARGE

*"a comprehensive rewrite of multiple modules, removal of functions, modifications of existing
ones ... one of the most comprehensive rounds that we made lately."*

Non-negotiables before it is called deploy-ready:

- **Every involved module refactored deliberately**, not patched around the deletions.
- **Interfaces bumped accordingly**, with the cascade followed transitively — a deletion is an
  interface change, and the cascade rule is not satisfied by grep.
- **Full REPL coverage, embedded in the EXISTING FIXTURES** — not a side suite. Every deleted
  path, every new allocation path, every eviction case (auto-populate, downward reconciliation,
  full-and-within-allowance, tier downgrade dropping 48) exercised in the staged harnesses that
  already run in the gate.
- **The detectors are kept precisely so the tests can use them** (owner): after every mutation
  in the suite, `URH_FvtStalePresentUsers` must return `[]` and `URC_U-SCR|UserScoreDebStale`
  must return `false`. That assertion IS the proof the design holds.
- **Equivalence on the money path**: identical injects and claims, to the last decimal, before
  and after. This round touches the divisor.

### A note on `C_UnstaleMyScores`

**RULED (owner): it is not fixed, it is REMOVED.** It is currently broken in the production UI
(the V76 `CC_` → `C_` rename), and repairing a function this round deletes would be wasted work.
The UI must be rewired for its removal rather than for its new name. The same applies to every
unstale/fix surface: `FvtUnstaleFlow`, `BatchedUnstaleFlow`, `UnstaleHeaderButton`, and the
`too-big` branch of `InjectChooser`.

---

## 8. MIGRATION — RULED (owner)

1. Ouronet into **administrative pause**.
2. Scan all accounts × all scores (`/local` sweep — can be written and run BEFORE the pause, so
   the pause window is only the write).
3. Backfill the allocation tables, first position to last.
4. Verify nobody exceeds their cap. *Expected: nobody does — to be confirmed by the scan.*

Measured 2026-12-22 for scale: **220 accounts hold 868 user-score rows; median 1, mean 3.9,
p90 14, p99 21, max 26.** Comfortably under a cap of 2–50.

---

## 8A. THE CAPS MEASURED AGAINST THE LIVE CHAIN — 2026-12-23

Scanned all 21 pools / 49 active score slots, every holder, every account's Elite tier.

### DEB cap (`1 + small tier` → 2..50): SAFE, nobody is over

```
accounts holding >=1 deb-boosted score   220
positions held, max                        8
allowance in the live set              5..48
ACCOUNTS OVER THEIR ALLOWANCE              0
histogram of positions held   {1:180, 2:12, 3:3, 4:3, 5:3, 6:6, 7:6, 8:7}
```

The migration is a pure backfill for DEB. Nothing is stripped.

### Booster cap (7 per account per class): SAFE, nobody is over

**RULED: it is a property of the ACCOUNT**, exactly like DEB — a holder may have up to 7 score
ENTITIES boosted by a given class, and a TRIPLET is one entity. Owner: *"with the Custodians OG,
it can boost up to 7 triplets — this means on up to 7 agencies you get boosted, the 8th would
get no boost."*

```
(account, boost-class) pairs with a link   354
entities held, max                           4
histogram   {1:312, 2:39, 3:2, 4:1}
PAIRS OVER THE 7 CAP                          0
```

### THE MIGRATION IS A PURE BACKFILL — both caps, nothing stripped

```
DEB       220 accounts, max 8 positions, allowances 5..48,  0 over
BOOSTER   354 (account,class) pairs, max 4 entities,        0 over
```

### Two measurement errors, recorded because they are easy to repeat

This figure was got wrong twice before it was got right, both times by counting the wrong
thing — and both wrong answers looked alarming:

1. **Rungs instead of entities.** Counting score ids gives max 13, because a triplet is three
   rows. The cap is on ENTITIES; collapse rungs by `UR_SCR|ScoreTripletId` first.
2. **Global instead of per-account.** Counting entities linked to a class gives
   `CustodiansOgBoost = 27`, which is the size of the CLASS, not of anyone's allocation.

Only the third measurement — **per account, per class, triplets collapsed** — answers the
question the cap is about. Anyone re-deriving this should start from that sentence.

---

## 9. UI

New page on **T3 → Elite Account → Boosted Scores**:

- which scores occupy which positions
- how many positions are free, and what the current tier grants
- reassignment (the only way to change an allocation once full)
- the same for each booster class (7 positions)

---

## 9A. RULINGS SETTLED 2026-12-23

- **An UNALLOCATED deb-enabled score earns `deb = 1.0x`** — i.e. nothing. The same for an
  unallocated booster-class link: no boost. The allocation is what switches the multiplier on.
  *(This must be reflected in `URC_SingularUserScoreDeltaFromSignedUserBase`, which currently
  reads `deb` and `prom` unconditionally, and therefore in the divisor.)*
- **Gas is paid by the transaction's patron, as always.** There is no special funding question
  for the Elite-Auryn refresh — the initiator pays, like every other operation.
- **The bound is on SCORE ENTITIES, and a triplet is one entity.** The WORK is per rung, so
  **50 allocated triplets = 150 row refreshes** in the worst case. That is accepted.
- **Settle before weight change.** The user is settled for what WAS; the change takes force at
  the next settle. This is the existing discipline (`XI_FixUserFvtDebPenalizedIn` settles at the
  old deb, then refreshes) and the new allocate/de-allocate paths must honour it.
- **The booster cap is a property of the CLASS, not the account** — see 8A.

## 10. SUGGESTED ORDER

1. **The Elite-surface registry + gate check.** Input to everything else; useful even if the
   design changes. Enumerates every path that can move an account's Elite total.
2. **The booster half.** Self-contained, Stage 2, bounded at 7, no new module, no rulings.
3. **`ELITE` + `TS02-C4`** and the DEB allocation table.
4. **The deletions and the interface cascade** — including the stream latch — with IGNIS in the
   SAME round.
5. **REPL coverage into the existing fixtures**, detectors asserted clean after every mutation.
6. **Migration** under administrative pause.
7. **UI rewiring** — the new allocation page, and the removal of every unstale/fix surface.

## 11. STILL OPEN

- Flat `[string]` vs nested 7×7 for the allocation schema (engineering preference only).
- Exactly which functions `ELITE` must re-expose versus which are composed in `TS02-C4`.
- Whether any code compares WHOLE ROW OBJECTS from a shrunk schema for equality (see 7C.4).
- The equivalence proof plan for the divisor — identical injects and claims, to the last
  decimal, before and after.
- Whether `C_InjectStream`'s per-lane stream cap, currently tied to the owner konto's Elite
  tier, needs revisiting now that every FVT can stream.
