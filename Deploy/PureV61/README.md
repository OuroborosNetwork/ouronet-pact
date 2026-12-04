# PureV61 — one transaction, no modules: conform the sub-floor agency fees

**1 transaction. No module deploy, no interface, no table.** A data repair that finishes what
PureV60 started.

| # | file | what it does |
|---|---|---|
| 01 | `01_backfill_agency_fee_conformance.pact` | raises every agency fee that is BELOW its operator's Elite floor, to exactly that floor |
| — | `PREVIEW.pact` | the same derivation as a **read**. Run it first. |

---

## Why a second round at all

V60 shipped the floor; `UEV_AgencyFeeAllowed` gates **the setter and the open**, and nothing
else. Rows that already existed are untouched by it. So an agency whose fee was legal before V60
and is below its floor after it is **grandfathered** — and the only thing that would ever correct
it is its own operator choosing to edit the single field they have no incentive to touch.

Owner, 2026-12-04: *"we have to properly set the fees for the existing agencies, because they
aren't conform."*

## Measured on chain before writing a line of it

| agency | tier | floor | fee | delegator base | |
|---|---|---|---|---|---|
| AProfitableStakeTheLowestFeeEver | 1.1 | 49pm | 1pm | **0** | → 49 |
| MultiMarketTranzactions | 6.4 | 11pm | 1pm | **0** | → 11 |
| AncientHoldings | 7.6 | 2pm | 70pm | 52,219 | untouched |
| MikkiMouse | 7.3 | 5pm | 25pm | 10,379 | untouched |
| DhVision | 4.6 | 23pm | 50pm | 0 | untouched |

**The fee is skimmed from delegators only, never the operator — and both agencies this touches
are 100% operator-owned.** Raising their fee takes nothing from anyone. The two agencies that
*do* carry delegators are both already above their floor and are not written.

**That is a measurement, not a property of the design.** It would NOT be safe to run blanket if a
sub-floor agency had delegators, because raising a fee is a transfer from them to the operator.
`PREVIEW.pact` prints the `delegator-base` column for exactly this reason — **re-read it against
the chain before sending.**

A fee change reprices **future** injects only; nothing already accrued is recomputed.

## What it will not do

- **It never lowers a fee.** The floor is a minimum, not a target. Rewriting conformant agencies
  down to their floor would be a mass fee cut nobody asked for, on the only two agencies that
  have delegators.
- **It sets the floor exactly** — not the floor plus a margin. These operators chose the lowest
  number the chain would take; the minimal conformant change preserves that intent rather than
  deciding their commercial position for them.
- **It touches one field.** Not open/closed, not slots, not topup, not names.

## Properties

**Everything is derived.** No vault id, score-entity id, operator konto or fee value appears in
the transaction. It walks `DSA|T|Template` → `URH_DSA|AgenciesOfVault` → each agency's operator →
that operator's **live** Elite tier → `UC_AgencyFeeFloor` — the same two functions the setter and
the open call, so the sweep cannot disagree with the gate it is conforming to. It stays correct if
a tier moves or an agency opens between cutting this and sending it.

**Idempotent.** It writes only where `fee < floor`; after one pass nothing satisfies that.

## Send

```
1. PREVIEW.pact                                  (read — confirm 2 writes, delegator-base 0)
2. 01_backfill_agency_fee_conformance.pact       (signed: namespace keyset + Demiurgoi)
3. PREVIEW.pact again                            (read — every `would-write` must now be 0)
```

Step 3 is the verification **and** the idempotency proof in one: a second preview showing all
zeroes means the sweep landed and a re-run would change nothing.
