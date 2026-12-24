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

## Order — and the LAST step must be last

**RENUMBERED 2026-12-24, when step 01 was finally cut.** The manual steps used to be numbered
`02/03/04` against a step 01 that did not exist. The generated batch is **ten transactions**, so
they now sit at `11/12/13` — their old numbers collided with `02_deploy.pact` and
`03_deploy.pact`, and a round folder whose filenames imply the wrong order is a trap that reads
as documentation.

```
01..10  NN_deploy.pact                              <- GENERATED. 30 modules, 3,808,600 gas
11      11_MANUAL_create-allocation-tables.pact     <- 2 allocation tables + ELITE|T|Orchestration
12      12_APPREADS_repair.pact                     <- O-UI-FOURTEEN + FIFTEEN, rebound to V18/V19
12b     12b_BACKFILL_allocations.pact               <- GENERATED at send time, under the pause
13      13_MANUAL_arm-elite-orchestration.pact      <- (ELITE.A_SetOrchestrationLive true)
```

`MANIFEST-round.md` carries the per-transaction gas and byte figures and the module list for each
of the ten. The fullest batch is **608,022 gas — 30% of a block**, and the largest is
**337,828 bytes** against the 376,000-byte cap, so no transaction is close to either limit.

**11 must precede any stake** — auto-population writes on every stake, so a stake landing before
the tables exist aborts with `Table not found`. Loud, which is the safe direction, but still an
outage.

**12 is not optional.** The round bumps `AcquisitionScoresV18` and `AcquisitionRewardPerShareV19`,
and the live AppReads modules bind the old names. A modref naming a superseded interface aborts
with `The argument is modref but the expected type is modref` — which names neither version — and
that single abort darkens Boosters, Scores, Acquisition Pools and Delegated Score Aggregators.
That is the V78 defect; this file exists so it is not repeated. The two modules are **excluded
from the generated batch by name**, in `_deploybundle.py`, each with that reason written out —
because they are in no deploy chain and an absent module is indistinguishable from a forgotten one.

**13 must be last, and only after 01–10 have landed.** It arms the redirect. Arming it earlier
points every generic door at a module that is not on chain.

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
python3 REPL/tools/_allocbackfill.py --emit Deploy/PureV80/12b_BACKFILL_allocations.pact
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

## Step 13 now has more to arm

`13_MANUAL_arm-elite-orchestration.pact` (renumbered from `04`) is unchanged as a file, but what it switches on is now
**fourteen refusals across TS01-C1 and TS01-C2** rather than seven. Its preconditions are the same
and still have to be checked: TS02-C4 on chain, `ELITE|T|Orchestration` created (step 11), and
TS02-C4's `P|A_Define` run so RPS and ATSU accept it.

**The reverse is still one transaction.** `(ouronet-ns.ELITE.A_SetOrchestrationLive false)` reopens
every generic door. The `ClearDispoForeign` deletion and the AQP deletions are NOT reversible that
way.

## Hand-offs to read before sending

- `HANDOFFS/HANDOFF-v80-cronoton-impact.md` §7 — the nine entrypoints §4 did not list, and the
  one campaign shape that must be RETIRED rather than re-pointed.
- `HANDOFFS/HANDOFF-v80-ui-rewire.md` §8 — the routing rule per surface, and the preview lines.

---

# STEP 01 IS CUT — 2026-12-24. WHAT THE CUT ITSELF FOUND

The order block above used to open on `01 generated deploy transactions` with nothing that could
emit them: there was no `ROUNDS` entry in `REPL/tools/_deploybundle.py`, so the folder held only
the manual steps. `_liveinterfaces.py --check` reported it **in the grammar of success** —

```
live interfaces: clean -- PureV80 emits 0 interface(s), none already on chain
```

— which is a check with nothing to inspect, not a verdict. It now reads `emits 14 interface(s)`.

**Cut with `_cutround.py`, not by hand.** `_deploybundle.py` has one output directory and no
`--out`, so cutting a round folder is three steps and the middle one is the only memorable one;
doing it by hand overwrites `Deploy/1_Pure` and leaves the gate red with a misleading message.
That happened once here before the tool was used.

## The round, measured

| | |
|---|---|
| generated transactions | **10** (`01..10_deploy.pact`) |
| modules | **30** |
| measured gas | **3,808,600** |
| fullest batch | 608,022 gas — **30% of a block** |
| largest batch | 337,828 B against the 376,000 cap |
| hand-written steps | 3, at **11 / 12 / 13** |

`python3 REPL/tools/_dotpin.py --cover 2026-12-v80-inject-goes-short` →
**clean, the round contains its own closure.** That check was impossible to run while the round
was unregistered, and leaving it unrun is the V64 `hash not blessed` failure.

`python3 REPL/tools/_livesandbox.py --round Deploy/PureV80` →
**ROUND OK, 11 transactions composed clean against live content.**

## TWO REAL DEFECTS THE CUT EXPOSED, both invisible to every static check

**1 — three live interfaces would have shipped again, aborting transactions 05 and 07.**
`03b_DOM.pact`, `03_AQP.pact` and `05b_STAKE.pact` are in the round for **cascade reasons only**
(each names a bumped interface), and they CO-HOST `AcquisitionDominanceV4`, `AcquisitionPoolsV7`
and `AcquisitionStakeV1` — which this round does **not** bump. Pact cannot upgrade an interface
even to an identical body, so both transactions would have aborted and deployed nothing. Fixed by
pinning all three in `LIVE_INTERFACES`, after checking the two things a pin claims: `--probe`
reports all three `signatures_match: true`, and none declares a member typed on any interface this
round bumps. Had one done so, the answer would have been a bump, not a pin. **This is the fourth
round to hit this** — V62 died on it, V70 and V73 caught it one round early.

**2 — a stale `NEW_MODULES` entry would have aborted transaction 07.** `03_AQP/05b_STAKE.pact` was
still registered as a new module from PureV76, which **sealed on 2026-12-22**. Its own comment
predicted this in so many words — *"leaving it un-suppresses `P|T` / `P|MT` on the NEXT round and
aborts the first transaction that carries one"* — and V80 is the next round, so `07_deploy.pact`
emitted `(create-table P|T)` ACTIVE and the replay died on
`Table ouronet-ns.AQP-STAKE_P|T already exists`.

**Note what did not catch either one.** The gate was green. `--cover` was clean. `_livetables.py`
was satisfied. Un-suppressing a `create-table` produces well-formed Pact that is wrong only
against a chain, and re-emitting a live interface is wrong only against a chain. **The round
replay found both.** `_tableevidence.py --probe` afterwards confirms `AQP-STAKE`'s two tables are
on chain — 247 of 251 suppressed tables confirmed — which is the independent evidence that
retiring the entry was right rather than merely convenient.

## The manual steps were RENUMBERED

`02/03/04` → **`11/12/13`**, because the old numbers collided with `02_deploy.pact` and
`03_deploy.pact`. A round folder whose filenames imply the wrong order is worse than one with no
order, because the first reads as documentation. Every cross-reference inside the three files was
re-pointed, and the three `SHIPPING` paths in `_tableevidence.py` with them.

## Interfaces — the count this file got wrong twice

The heading below says *"Interfaces bumped — 9"* and then lists **twelve**; the addendum adds a
thirteenth. **Measured: 13 bumps + 1 new = 14**, and the round emits exactly that. Do not plan off
the prose — run `_liveinterfaces.py --probe`.

`DemiourgosPactMetaFungibleV8` also reads as not-live and is **not this round's**: it belongs to
the DPMF archive-mode retirement, which is deliberately never redeployed.

## One piece of standing backlog this round must NOT absorb

`OuronetDalosV4` is live and carries **one more member in the tree than on chain** — an addition
made to a live interface without a bump. `01_DALOS.pact` is **untouched by V80**, so the round
correctly leaves it alone and `--check` files it as *"backlog, not blocking this round"*. The
moment any round ships DALOS it must become `OuronetDalosV5`, cascading to every consumer of the
most-consumed interface in the system. Do not fold `01_DALOS.pact` into step 01 to tidy something.

Likewise `BLOODSHED-*` (5) and `NOSFERATU` appear in `_livemodules.py --diff` but are **untouched
since the branch point** — pre-existing drift, excluded by name, and shipping them would pull the
`Bloodshed` interface bump into this round for nothing.

## What is left before sending

1. `python3 REPL/tools/_mocknet.py --presend Deploy/PureV80` — V80 does not touch `coin`, so this
   should pass without a node run; confirm rather than assume.
2. The owner throws **administrative pause**, then `_allocbackfill.py --emit` produces `12b`.
3. Send `01..10`, then `11 → 12 → 12b → 13`.
4. Post-deploy: `_registrylive.py --record`, `_liveinterfaces.py --seal PureV80`,
   `_appreads.py --probe`, drop the `PENDING` entry in `_cutround.py`, and remove
   `3_Talos/06_TS02-C4.pact` from `NEW_MODULES` — which is the exact entry whose staleness broke
   this round's own transaction 07.
