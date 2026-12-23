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
