# PureV80 — THE INJECT BECOMES SHORT

**Status: BUILT AND GATE-GREEN. Not sent.** This round makes a score INCAPABLE of going stale and
then deletes the entire subsystem that existed to detect and repair staleness. Design and
reasoning: `OuronetInformational/HANDOFFS/HANDOFF-deb-boost-allocation.md`.

## Why

`AQP-FVT|CC_Inject` on OuroLpFarm measured **2,115,859 of 2,140,625 gas — 99% of the call — on
the freshness proof, and the proof returned ZERO.** Every door was behind it, including
`CCp_InjectFixChunk`, the door that exists to page the work. The farm was un-injectable at 220
members with nothing wrong in it.

```
before   CC_InjectFinalize   2,140,625 gas   ·  220 stakers  ·  0 stale
after    C_Inject                29,222 gas   ·   50 stakers  ·  0 stale, and it repairs nothing
```

## The two halves

**ALLOCATION (shipped in this round's first half).** `deb` and `prom` apply only to score entities
an account has ALLOCATED — `SCR|T|DebAllocation` (1 + small Elite tier, so 2..50) and
`SCR|T|BoostAllocation` (7 per class). Capacity is read **live** from the Elite tier and never
stored, so no stored capacity can drift. `AQP-SCR|C_SetDebSlot` / `C_SetBoostSlot` let a user
place an entity in a slot; a slot may only name an entity that EXISTS, and a full allocation
never evicts to make room.

**EAGER PROPAGATION (this half).** The allocation bounds the work, so the two inputs that can move
are propagated at the moment they move, by the account that moved them:

| input | where it changes | who propagates |
|---|---|---|
| Elite-DEB tier | DALOS / ELITE, **Stage 1** | **`TS02-C4`** (new) — runs the operation, then `RPS::XE_ResettleUserDebAllocation` |
| aggregate promile | AQP-ANK, Stage 2 | the anchor-SYNC Talos wrappers — `RPS::XE_ResettleUserBoostClass` |

Both bottom out in **one** sequence, `XI_ResettleUserMemberIn`: bank pending at the OLD weight
across every lane, refresh the score, rewrite the RPS weight, resync the FVT mirror, refold
triplet lanes. It is the old repair code under an honest name — the WORK was never the problem,
the DISCOVERY was.

## TS02-C4, and the switch

`TS02-C4` re-exposes the eight client ops that can change an account's Elite-Auryn **total**
(`ELITE|C_Transfer` / `BulkTransfer` / `Mint` / `Burn` / `Wipe` / `WipeSlim` / `Transmute` /
`UpdateEliteAccount`) plus `ELITE|C_ResettleScores`. Each body is **transplanted verbatim** from
its `TS01-C1` twin — same core call, same IGNIS collection — with a guard and a resettle leg
added. The money path has exactly one implementation.

`TS01-C1` refuses an Elite id on those same ops and names TS02-C4. **That guard is behind
`ELITE|T|Orchestration`, a switch**, because TS01-C1 is Stage 1 and TS02-C4 is Stage 2: the guard
necessarily lands before its replacement exists, and unconditional it would make Elite-Auryn
unmovable for the length of the round — including by the round's own init.

Movement between an account's own buckets (freeze / reserve / vest / sleep / hibernate) is
**deliberately not guarded**: `URC_EliteAurynzSupply` sums the token together with all of those,
so the tier is a function of the total and a bucket move cannot change it.

## Order — and step 04 must be LAST

```
01   generated deploy transactions (the interface cascade + TS02-C4 + every consumer)
02   02_MANUAL_create-allocation-tables.pact   <- the 2 allocation tables + ELITE|T|Orchestration
03   03_APPREADS_repair.pact                   <- O-UI-FOURTEEN + FIFTEEN, rebound to V18/V19
03b  03_BACKFILL_allocations.pact              <- GENERATED at send time, under the pause
04   04_MANUAL_arm-elite-orchestration.pact    <- (ELITE.A_SetOrchestrationLive true)
```

**02 must precede any stake** — auto-population writes on every stake, so a stake landing before
the tables exist aborts with `Table not found`. Loud, which is the safe direction, but still an
outage.

**03 is not optional.** The round bumps `AcquisitionScoresV18` and `AcquisitionRewardPerShareV19`,
and the live AppReads modules bind the old names. A modref naming a superseded interface aborts
with `The argument is modref but the expected type is modref` — which names neither version — and
that single abort darkens Boosters, Scores, Acquisition Pools and Delegated Score Aggregators.
That is the V78 defect; this file exists so it is not repeated.

**04 must be last, and only after 01 has landed.** It arms the redirect. Arming it earlier points
callers at a module that is not on chain.

## Interfaces bumped — 9

`AcquisitionSchemasV11→V12` · `AcquisitionScoresV17→V18` · `TalosStageTwo_ClientThreeV21→V22` ·
`AcquisitionFarmsVaultsTreasuriesV16→V17` · `AcquisitionRewardPerShareV18→V19` ·
`AcquisitionRewardCostsV5→V6` · `AcquisitionRewardEvictionV6→V7` · `AcquisitionVacateV14→V15` ·
`AqpMtxV2→V3` · `DispenserV13→V14` · `TalosStageOne_ClientOneV4→V5` · `EliteV2→V3`
— plus `TalosStageTwo_ClientFourV1`, new.

Every one was confirmed live by `_liveinterfaces.py --probe` before bumping, and
`_ifacecascade.py` reports a fixed point.

## The backfill, under administrative pause

```bash
python3 REPL/tools/_allocbackfill.py --scan
python3 REPL/tools/_allocbackfill.py --emit Deploy/PureV80/03_BACKFILL_allocations.pact
```

`SCR|T|UserScore` is keyed `<account>|<pool>|<score>` and has **no enumerator** — the same fact
the whole design rests on. So the sweep runs off chain and emits literal writes, and the only
thing that makes those literals correct is that **nothing was written between the sweep and the
send.** `--emit` REFUSES if any holder is over either cap. Measured 2026-12-23: **0 over on both.**

**An account missing from the backfill reads as "DEB applies to nothing" — unboosted, never
mis-boosted.** The failure mode of a missed row is a visibly smaller score, not a wrong divisor.

## Cronotons — one rename, one dropped argument

`AA_OuroMinterStageTwoLeg`, `AA_IgnisDistributorLeg`, `AA_VestaMinterLeg` and
`AA_CustodiansDrainStep` **lost their `fresh:bool` parameter.** There is one inject now and no
freshness for a caller to assert, so the argument could not mean anything. Campaign definitions
passing it will fail with an arity error at the deploy instant.

`AQP-FVT|CC_Inject` → **`AQP-FVT|C_Inject`**, and `C_InjectCurrent`, `CC_InjectFinalize`,
`CCp_InjectFixChunk`, `CCp_UnstaleAll`, `Cp_FvtFixSlice`, `C_UnstaleMyScores`,
`C_LatchStreamEligible` and `MTX-AQP|2|CC_Inject` are **gone**.

## After the send

```bash
python3 REPL/tools/_registrylive.py --record     # the registry snapshot
python3 REPL/tools/_liveinterfaces.py --probe    # confirm the 12 bumps + the new interface
python3 REPL/tools/_appreads.py --probe          # confirm the AppReads rebind
```

Then remove `3_Talos/06_TS02-C4.pact` from `_deploybundle.py`'s `NEW_MODULES` and the three
`SHIPPING` entries from `_tableevidence.py` — leaving them un-suppresses `create-table` on the
NEXT round and aborts the first transaction that carries one.

---

# ADDENDUM — 2026-12-24. THE ROUND GREW, AND THIS SECTION IS WHAT CHANGED

Everything above was written when `TS02-C4` carried nine entrypoints and the Elite partition
covered the single-id DPTF ops. It now carries **seventeen** and the partition is complete across
three surfaces. The order, the tables and the step list above are unchanged; what follows is the
scope.

## The partition, final

| surface | generic door refuses | orchestrated door requires |
|---|---|---|
| DPTF single-id — `Transfer`, `Mint`, `Burn`, `Wipe`, `WipeSlim`, `Transmute` | the id is an Elite variant | the id IS |
| DPTF lists — `MultiTransfer`, `MultiBulkTransfer`, `BulkTransfer` | **ANY** id in the list is | **at least one** is |
| ATS — `Coil`, `Curl`, `ColdRecovery`, `HotRecovery`, `DirectRecovery` | the **PAIR** bears an Elite rbt | it does |

Plus `DALOS|C_UpdateEliteAccount`, `ClearDispo`, and `ELITE|C_ResettleScores` (the free repair
door). Both guards in every pair read the **same predicate** from opposite sides, so every input
has exactly one legal door.

**ONE UNMODIFIED CORE PER OPERATION.** Each orchestrated door calls the same
`ref-TFT::C_*` / `ref-ATSU::C_*` the generic one does. What is duplicated is the shell -- modref
bindings, IGNIS collection, format string -- transplanted verbatim. The money has one
implementation.

## `DPTF|C_ClearDispoForeign` IS DELETED — this is the only REMOVAL outside AQP

Owner ruling 2026-12-24: a dispo clear is triggered by the user on himself and nobody may run one
on someone else. `DPTF|C>CLEAR-DISPO` now enforces `executor == executee` **in the core**, and the
entrypoint, its `INFO_` preview and its 51.0 IGNIS price key are all removed.

**This is a client-visible deletion in Stage 1, not Stage 2.** Anything calling it breaks at the
deploy instant with `no such member`, which `try` cannot catch.

## What makes it affordable — the two gates

Both were asked for as *"a value at last interaction"*, and **neither needed a new column**, because
both values are already stored:

| | reads | gate | where it lives |
|---|---|---|---|
| Elite-DEB | `DALOS` Elite row, rewritten by `XE_UpdateElite` | `TS02-C4::XI_ResettleIfDebMoved` | each `ELITE\|C_*` brackets its core call |
| aggregate promile | `ANK\|T\|UserBoost`, rewritten by the sync core | `TS02-C3::XI_ResettleBoostIfPromileMoved` | the two anchor-SYNC wrappers bracket the sync |

On the common path each is **one decimal comparison and no write**. That is what makes a leg on
every Elite-moving entrypoint affordable rather than only on the ones that look dangerous.

## Additional interface bumps since the list above

`TalosStageOne_ClientOneV4→V5` · `TalosStageOne_ClientTwoV6→V7` · `EliteV2→V3`
— on top of the twelve already listed. Every one confirmed live by `--probe` before bumping;
`_ifacecascade.py` reports a fixed point.

## Step 04 now has more to arm

`04_MANUAL_arm-elite-orchestration.pact` is unchanged as a file, but what it switches on is now
**fourteen refusals across TS01-C1 and TS01-C2** rather than seven. Its preconditions are the same
and still have to be checked: TS02-C4 on chain, `ELITE|T|Orchestration` created (step 02), and
TS02-C4's `P|A_Define` run so RPS and ATSU accept it.

**The reverse is still one transaction.** `(ouronet-ns.ELITE.A_SetOrchestrationLive false)` reopens
every generic door. The `ClearDispoForeign` deletion and the AQP deletions are NOT reversible that
way.

## Hand-offs to read before sending

- `HANDOFFS/HANDOFF-v80-cronoton-impact.md` §7 — the nine entrypoints §4 did not list, and the
  one campaign shape that must be RETIRED rather than re-pointed.
- `HANDOFFS/HANDOFF-v80-ui-rewire.md` §8 — the routing rule per surface, and the preview lines.

---

# BLOCKER — 2026-12-24. **STEP 01 DOES NOT EXIST YET.**

The order block above opens with:

```
01   generated deploy transactions (the interface cascade + TS02-C4 + every consumer)
```

**Nothing generates it.** `Deploy/PureV80/` holds only `02`, `03` and `04` — the two MANUAL files
and the AppReads repair. There is no `01_deploy.pact`, and there is no
`ROUNDS["2026-12-v80-…"]` entry in `REPL/tools/_deploybundle.py`, which is the only thing that
emits module transactions. `_liveinterfaces.py --check` states it plainly and it reads as success:

```
live interfaces: clean -- PureV80 emits 0 interface(s), none already on chain
```

**"emits 0" is not "nothing to emit".** It is the tool reporting that the round ships no modules,
and a round that ships no modules cannot be sent. Steps 02–04 are the *tail* of the round; they
arm and repair what 01 deploys. Running them against the current chain would create two tables and
arm a redirect pointing at a `TS02-C4` that is not there.

## What 01 has to carry — MEASURED, not estimated

**Interface cascade — 14 tree interfaces are not on chain** (`_liveinterfaces.py --probe`,
2026-12-24; `_ifacecascade.py` independently reports a 15-interface seed and a fixed point):

```
AcquisitionSchemasV12          AcquisitionScoresV18        AcquisitionRewardPerShareV19
AcquisitionRewardCostsV6       AcquisitionRewardEvictionV7 AcquisitionFarmsVaultsTreasuriesV17
AcquisitionVacateV15           AqpMtxV3                    DispenserV14
EliteV3                        TalosStageOne_ClientOneV5   TalosStageOne_ClientTwoV7
TalosStageTwo_ClientThreeV22   TalosStageTwo_ClientFourV1  (new)
```

`DemiourgosPactMetaFungibleV8` also reads as not-live and is NOT this round's: it belongs to the
DPMF archive-mode retirement, which is deliberately never redeployed.

**Correcting this file's own count.** The heading above says *"Interfaces bumped — 9"* and then
lists **twelve**; the addendum adds a thirteenth. The measured figure is **13 bumps + 1 new = 14**.
Do not plan the round off the prose — run the probe.

**Modules — 33 source files changed since the `dce02684` branch point**, of which
`_livemodules.py --diff` finds **11 changed in SHAPE** against the chain (`AQP-FVT`, `AQP-INFO`,
`AQP-RPSC`, `AQP-SCORE`, `ELITE`, `INFO-ONE`, `MTX-AQP`, `RPS`, `TS01-C1`, `TS01-C2`, `TS02-C3`)
plus `TS02-C4` new. **The other 21 must ship anyway** — `--diff` compares shapes, and a module
that only had `module{FooV17}` rewritten to `module{FooV18}` reads as identical while being unable
to bind. That is the trap `HOW-DEPLOY-ROUNDS-WORK.md` names, and it is why the shape diff is a
floor and the changed-file set is the planning input.

`BLOODSHED-*` (5) and `NOSFERATU` also appear in the shape diff. They are **pre-existing drift,
not V80** — untouched since the branch point. Leave them out; shipping them would pull the
`Bloodshed` interface bump into this round for no reason.

## And one piece of standing backlog this round must NOT absorb

`OuronetDalosV4` is live and carries **one more member in the tree than on chain** — an addition
made to a live interface without a bump. `01_DALOS.pact` is **untouched by V80**, so the round
correctly leaves it alone, and `--check` files it as *"backlog, not blocking this round"*. But the
moment any round ships DALOS it must become `OuronetDalosV5`, and that cascades to every consumer
of the most-consumed interface in the system. Do not quietly fold `01_DALOS.pact` into V80's
step 01 to tidy something up.

## So the remaining work, in order

1. Add `ROUNDS["2026-12-v80-inject-goes-short"]` to `REPL/tools/_deploybundle.py` with the module
   set above and the interface cascade; `--write` to emit `Deploy/PureV80/01*`.
2. `python3 REPL/tools/_dotpin.py --cover Deploy/PureV80` — it refuses an unregistered round, so
   it cannot be run until step 1 is done. Its job is the closure: every module whose pinned copy
   this round invalidates must be IN the round. Unrun, this is the V64 failure
   (`hash not blessed`, staking and all thirteen evictor steps down).
3. Re-run `_liveinterfaces.py --check` and confirm it now reports a non-zero emit count.
4. Only then the owner's pause, the backfill, and steps 02 → 03 → 03b → 04.
