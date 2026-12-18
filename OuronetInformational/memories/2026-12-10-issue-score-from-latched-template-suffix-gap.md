# `C_IssueScoreFromLatchedTemplate` cannot reproduce either live farm's actual naming convention

**Date:** 2026-12-10 · **Context:** building OuronetUI's Farm Registration flow (Issue Pool
Wizard → register the new LP's score(s) to a matching farm).

**KNOWN GAP, DEFERRED BY THE OWNER — fix later, then update the UI to use it.**

## 1. What the function promises, verbatim

`05_FVT.pact:3382-3410`, `C_IssueScoreFromLatchedTemplate`'s own `@doc`:

> *"Build, in ONE transaction, the score entity this latched farm will admit. THE KNOWLEDGE
> BARRIER, REMOVED... Owner, 2026-12-04: 'This removes the knowledge barrier for the liqudity
> pool owner, what the fuck kind of score do i need to create to participate. The UI does the
> construction.' It is built here instead, from what the farm itself stored."*

## 2. What it actually does — SUFFIX concatenation, quoted exactly

`05_FVT.pact:3434-3439`:

```pact
(names:[string]
    (if triplet
        [ (+ base-name "Bronze")
          (+ base-name "Silver")
          (+ base-name "Golden") ]
        [ base-name ]))
```

`base-name + "Bronze"`. For a triplet, the only shape this can ever produce is
`<stem>Bronze`/`<stem>Silver`/`<stem>Golden` — the rung word LAST. Its own doc cites the one
example it was measured against: a different triplet, `AncientHoldingsBronze`/`...Silver`/
`...Golden` — suffix-style, internally consistent with itself.

## 3. Neither live farm uses that convention, and neither was built through this function

Checked directly, `2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact` — the boot script that actually
built both live class-0 farms' exemplars:

- **`OuroLpFarm`** (triplet): `BOOT|SCORE_BRONZE = "BronzeSnakePower"`,
  `BOOT|SCORE_SILVER = "SilverSnakePower"`, `BOOT|SCORE_GOLDEN = "GoldenSnakePower"` — PREFIX
  form, the rung word FIRST. Built via three direct `AQP-SCR|C_IssueLiquidityScore` calls, then
  `AQP-SCR|C_IssueTriplet` — never `C_IssueScoreFromLatchedTemplate`.
- **`SilverStoaLpFarm`** (single): `BOOT|SCORE_SSTOA_LP = "SStoaLpPower"`, issued the same way,
  one direct `C_IssueLiquidityScore` call.

No `base-name` can make `(+ base-name "Bronze")` equal `"BronzeSnakePower"` — the suffix form can
never produce a prefix. **Every farm that exists on chain today is structurally incompatible with
this entrypoint's naming logic.** Nothing refuses this at the chain level either: a score's name
is not part of `UEV_FarmMembershipOk`'s own comparison (that gate is template FIELDS — precision,
multipliers, boost-class/boost-link PRESENCE — never the name string), so calling this function
against `OuroLpFarm` today would not error; it would silently mint a triplet named
`"SnakePowerBronze"`/`"SnakePowerSilver"`/`"SnakePowerGolden"` (or whatever stem was typed),
inconsistent with the farm's own established branding, with nothing on chain ever flagging it.

## 4. Disposition

**SUPERSEDED AS THE ACTIONABLE SPEC, 2026-12-11 — read
[`HANDOFFS/HANDOFF-farm-template-score-construction-and-admission-gaps.md`](../HANDOFFS/HANDOFF-farm-template-score-construction-and-admission-gaps.md)
instead, now, before doing anything.** This gap turned out to have a sibling: `UEV_FarmMembershipOk`,
the chain's OWN admission gate, does not verify a triplet candidate rung-by-rung either — it
collapses both sides of its comparison to a single SILVER anchor, so bronze/golden are never
chain-checked at all. The owner's own instruction (2026-12-11): *"i cant make the pool and
registe its lp until this hole is fixed... write down this hole together with t fix we just
defferered, so i can have another agent make the proper pact code correction."* The linked
handoff document is the combined, actionable spec for BOTH gaps together — this file stays as the
historical record of how gap 1 (this one) was first found, but the handoff doc is where the real
work is scoped from here, including why fixing this one in isolation is not sufficient.

**Status is now BLOCKING, not merely deferred** — no real triplet should be registered to a live
farm until the handoff document's own blocking line is updated with a decision.

**Deferred, by the owner's own instruction (2026-12-10).** OuronetUI's Farm Registration flow
does NOT call this entrypoint — it reads the exemplar's real per-rung name/precision/multipliers/
boost-wiring live (`useFarmRungTemplates`, OuronetUI's `src/lib/aqp/useScoreReads.ts`) and
replicates the construction through the same granular primitives the boot script itself used
(`C_IssueLiquidityScore` × N, `C_CreateScoreBoostClassLink`/`C_CreateScoreBoostLink`/
`C_EnableDebBoost` as needed, `C_IssueTriplet`) — see `src/lib/aqp/scoreBuildRecipe.ts` there.
That is correct and stays the UI's approach for now.

**The real fix, when picked up:** `C_IssueScoreFromLatchedTemplate` should read each rung's
LOCKED name directly off the exemplar (the same way it already reads precision/multipliers/
boost-shape via `URC_FarmTemplateBoostShape`) instead of reconstructing a name from a
client-supplied `base-name` — which means dropping `base-name` from the signature entirely, since
under the product's own rule ("Score are prename and are locked in... no way to use other name")
a name is never meant to be a caller input in the first place. That is a live, deployed module
change and needs a real deploy round, not something to do inside a UI session — tracked here so it
is not rediscovered from zero.
