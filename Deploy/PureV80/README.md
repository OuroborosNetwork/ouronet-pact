# PureV80 — DEB & BOOSTER ALLOCATION (phase 1: the allocation layer)

**Status: NOT COMPLETE. Do not send yet.** This round carries the ADDITIVE half of the design in
`OuronetInformational/HANDOFFS/HANDOFF-deb-boost-allocation.md`. The half that DELETES the
staleness subsystem is specified there and is **not implemented**. See *What is not here* below —
that section is the point of this file.

## What this round does

Makes `deb` and `prom` apply **only to score entities an account has ALLOCATED**, with the
allocation bounded and maintained eagerly. That is the mechanism that makes a score incapable of
going stale. It does not yet remove the machinery that currently detects staleness.

| | |
|---|---|
| new tables | `SCR|T|DebAllocation` (50 slots, `1 + small Elite tier`), `SCR|T|BoostAllocation` (7 per class) |
| new client entrypoints | `AQP-SCR|C_SetDebSlot`, `AQP-SCR|C_SetBoostSlot` (+ 2 `INFO_` previews) |
| changed behaviour | `URC_SingularUserScoreDeltaFromSignedUserBase` consults the allocation; `XI_2|ApplySingularUserScoreDelta` auto-populates **before** computing the delta |
| interfaces bumped | `AcquisitionSchemasV11→V12`, `AcquisitionScoresV17→V18`, `TalosStageTwo_ClientThreeV21→V22` |

## Order

```
01   generated deploy transactions (the interface cascade + AQP-SCORE + TS02-C3 + AQP-INFO)
02   02_MANUAL_create-allocation-tables.pact     <- AFTER AQP-SCORE lands, BEFORE any stake
03   03_BACKFILL_allocations.pact                <- GENERATED at send time, see below
```

**02 must precede any stake.** Auto-population writes on every stake, so a stake landing before
the tables exist aborts with `Table not found`. That is loud, which is the safe direction — but
it is still an outage, so do not interleave.

## The backfill is generated, under administrative pause

```bash
python3 REPL/tools/_allocbackfill.py --scan                       # read-only, report
python3 REPL/tools/_allocbackfill.py --emit Deploy/PureV80/03_BACKFILL_allocations.pact
```

`SCR|T|UserScore` is keyed `<account>|<pool>|<score>` and has **no enumerator** — which is the
same fact the whole design rests on. So the sweep runs off chain and emits literal writes, and
the only thing that makes those literals correct is that **nothing was written between the sweep
and the send.** Hence the pause.

`--emit` **REFUSES** if any holder is over either cap, because that would be a reduction rather
than a backfill. Measured 2026-12-23: **0 over on both**, so it is pure.

An account missing from the backfill has no allocation, which reads as *"DEB applies to
nothing"* — **unboosted, never mis-boosted.** The failure mode of a missed row is a visibly
smaller score, not a wrong divisor. That asymmetry is why the backfill is a separate step here
and was NOT one in V76, where an empty index made an inject divide by zero.

## Why no holder silently loses a boost — the property that makes this safe to ship alone

The obvious fear: a pre-V80 row was written with `deb` applied unconditionally. After V80 the
formula consults the allocation. So does an existing holder's score collapse to base the first
time anything recomputes it?

**No, and it is structural rather than lucky.** Every path that RECOMPUTES a user score goes
through `XI_2|ApplySingularUserScoreDelta`, and auto-allocation is the FIRST thing that function
does — before the delta is computed, so the delta sees its own effect. Verified for the one path
that could plausibly have bypassed it:

```
XE_RefreshUserScoreDeb -> XI_2|ApplySingularUserScoreDelta(... 0.0)   ->  auto-allocates first
```

So a holder is allocated at the moment anything would otherwise have written them an unallocated
score. **The backfill is therefore a convenience, not a correctness requirement** — it makes the
state explicit and deterministic up front instead of filling lazily in whatever order traffic
happens to arrive. For a holder with more entities than slots that ordering is the only
difference, and `AQP-SCR|C_SetDebSlot` exists to change it.

What the backfill does buy: holders can SEE and reorder their allocation before it matters,
rather than discovering it after a stake.

## WHAT IS NOT HERE — and must not be assumed done

Everything in §7A of the handoff. None of it is implemented:

```
the freshness gate in CC_InjectFinalize      the 2e forced-fix accounting (FVT|T|ForcedFixCount,
CC_InjectFinalize                               UR_FVT-FFC|Count, the IGNIS reimbursement)
CCp_InjectFixChunk                           XE_/XI_FixUserFvtDeb*, XE_/XI_FixUserMemberDeb*
CCp_UnstaleAll                               Phase 7 of XI_1|CollectPayCore
Cp_FvtFixSlice                               MTX|2|C_Inject (the 2-step defpact)
C_UnstaleMyScores                            C_LatchStreamEligible + the stream-eligible field
CC_Inject's fix phase                        CC_Inject -> C_Inject
```

**`TS02-C4` is NOT needed and is not being built.** The design originally called for it, to
append an allocation-reconcile leg to the twelve Elite-touching client ops. Capacity is now
applied at READ time instead:

```pact
URC_DebAllocated  ->  (contains entity (take (URC_DebSlotCapacityOf acct) (URC_DebSlots acct)))
```

A tier that FALLS stops boosting the surplus immediately, with nothing notified. **No capacity is
ever stored, so none can ever be stale** — it is read live from DALOS, which Stage 2 may do
freely. `XI_ReconcileDeb` survives as tidy-up (it clears dormant slots so the row and the UI
agree), and nothing depends on it running.

## Why no holder silently loses a boost — the property that makes this safe to ship alone

The obvious fear: a pre-V80 row was written with `deb` applied unconditionally. After V80 the
formula consults the allocation. So does an existing holder's score collapse to base the first
time anything recomputes it?

**No, and it is structural rather than lucky.** Every path that RECOMPUTES a user score goes
through `XI_2|ApplySingularUserScoreDelta`, and auto-allocation is the FIRST thing that function
does — before the delta is computed, so the delta sees its own effect. Verified for the one path
that could plausibly have bypassed it:

```
XE_RefreshUserScoreDeb -> XI_2|ApplySingularUserScoreDelta(... 0.0)   ->  auto-allocates first
```

So a holder is allocated at the moment anything would otherwise have written them an unallocated
score. **The backfill is therefore a convenience, not a correctness requirement** — it makes the
state explicit and deterministic up front instead of filling lazily in whatever order traffic
happens to arrive. For a holder with more entities than slots that ordering is the only
difference, and `AQP-SCR|C_SetDebSlot` exists to change it.

What the backfill does buy: holders can SEE and reorder their allocation before it matters,
rather than discovering it after a stake.

## WHAT IS NOT HERE — and must not be assumed done

Everything in §7A of the handoff. None of it is implemented:

```
the freshness gate in CC_InjectFinalize      the 2e forced-fix accounting (FVT|T|ForcedFixCount,
CC_InjectFinalize                               UR_FVT-FFC|Count, the IGNIS reimbursement)
CCp_InjectFixChunk                           XE_/XI_FixUserFvtDeb*, XE_/XI_FixUserMemberDeb*
CCp_UnstaleAll                               Phase 7 of XI_1|CollectPayCore
Cp_FvtFixSlice                               MTX|2|C_Inject (the 2-step defpact)
C_UnstaleMyScores                            C_LatchStreamEligible + the stream-eligible field
CC_Inject's fix phase                        CC_Inject -> C_Inject
```

**The tier-drop gap is CLOSED** — see the lazy-capacity note above. A holder whose tier falls
stops boosting the surplus on the very next read, so there is no window in which an over-capacity
slot is believed. That was the one thing that made this round questionable to send alone, and it
is no longer true.

**What remains missing is only the deletion half**, and its absence costs performance, not
correctness: the inject still runs the 2.1M-gas freshness gate it no longer needs.

## Verification

- Gate green with the allocation layer in, **45,805 → see REPL_SUITE_STATS.md** for the current
  executed count.
- `[6.2.2]_AQP-SCORE.repl` `TX-SCORE-18` covers the arithmetic: tier capacity at both ends and
  at the band seam, the banded↔flat round trip, first-free-slot including the refusal to evict,
  downward reconciliation at the 7.7→1.1 boundary, the existence gate, and the **staleness
  oracle** asserting an unallocated entity is not stale.
- `_tableevidence.py` carries both new tables queued against `02_MANUAL_*`; it will report them
  STALE once they are on chain, which is the confirmation the step ran.
