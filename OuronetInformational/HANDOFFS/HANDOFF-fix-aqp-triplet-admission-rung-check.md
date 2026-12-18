# HANDOFF: fix AQP farm-template admission — it must verify EVERY score in a triplet, not just Silver

**To:** whichever agent/session owns Pact-side work on this repo (`ouronet-ns`,
`1_SOVEREIGN/STAGE_02/2_Core/03_AQP/`).
**From:** the OuronetUI session that found this while building Farm Registration
(`daimons/OuronetUI`).
**Date:** 2026-12-15. **Priority: BLOCKING** — the owner will not register a real triplet to a
live farm until this is fixed or the owner records an explicit risk acceptance in this file.

**Owner's own words, verbatim:** *"bro of course the admission must check all the score within a
triplet that they are correct. if this is a gap (gap 2) make me a handoff for the pact agent so we
can fix thi."* This is a direct instruction to fix the thing, not a request to discuss it further.

---

## This supersedes the "two gaps" framing. There is only ONE gap now.

Earlier work (2026-12-10/11) found and wrote up TWO things under the names "Gap 1" and "Gap 2" in
`HANDOFF-farm-template-score-construction-and-admission-gaps.md` (same directory). **The owner has
now ruled directly that Gap 1 was never a real gap:**

> *"gap 1 isn't really a gap, thats the wanted design. same name, but a different ID."*

Gap 1 was: `AQP-FVT|C_IssueScoreFromLatchedTemplate` builds a NEW score with the SAME locked name
as the farm's exemplar (e.g. a second `BronzeSnakePower`), distinguished only by its id (the block
hash baked into `UDC_Makeid`'s output), never by the name. That is exactly right and exactly
intended — an owner who owns the exemplar and also builds via this entrypoint is SUPPOSED to end
up with two same-named, different-id scores; the probe-level ambiguity that follows from that
(`rival-scores`/`rival-pools` on `URC_14|LpFarmJoinProgress`) is handled correctly on the UI side
already (shown as a count, never auto-resolved — see `HANDOFF-swp-pool-issuance-wizard.md` for that
work). **Nothing about Gap 1 needs fixing. Do not touch `C_IssueScoreFromLatchedTemplate`'s naming
behavior.** It was redeployed in PureV70 (2026-12-14) with a 3-arg signature
`(patron executor fvt-id)` that reads every rung's locked name straight off the exemplar, and that
is correct, live, and in use by OuronetUI today.

**What remains — the ONE real gap, renamed here from "Gap 2" to just "the gap" — is this
document's entire subject:** the chain's own admission check for a triplet joining a latched farm
only ever verifies the SILVER rung against the farm's stored template. Bronze and Golden are never
independently checked, for any farm, by anyone's call path — including calls that don't go through
the (correct) fused entrypoint at all. That is what busts the farm math if it's ever wrong, and
it's what needs fixing.

---

## Read this first, in full, before touching any `.pact` file

**[`HANDOFF-farm-template-score-construction-and-admission-gaps.md`](HANDOFF-farm-template-score-construction-and-admission-gaps.md)**,
**§3 and §3.4 specifically** — same directory. It contains the full trace already done: exact
file:line citations and verbatim Pact quotes for the gate, the two compared objects, the anchor
resolution that collapses a triplet to Silver, the separate (and insufficient) true-triplet wiring
check, and — most importantly — **why this needs a schema change, not just a smarter comparison
function.** Do not re-derive that analysis from scratch; re-verify it against current source (the
line numbers may have drifted since 2026-12-11) and build from there.

The rest of that document's "Gap 1" material (§2, §5) is now historical only, confirmed by the
owner's ruling above — read it for context on why the fused entrypoint looks the way it does, not
as outstanding work.

## The gate and the objects it compares, re-stated here for a self-contained start

`UEV_FarmMembershipOk` (`05_FVT.pact`, around line 2253 as of 2026-12-11 — re-locate it) is a plain
`defun`, not a defcap, called from the body of every admitting client function
(`C_AddScoreEntity`, `C_RegisterScoreEntity`, `C_AdmitScoreEntity`, the enable branch of
`C_ToggleScoreEntityLink`). For a latched, class-0 farm it reduces to one `enforce`:

```pact
(enforce
    (= (ref-RPS::URC_FarmTemplateFields fvt-id)
       (ref-RPS::URC_ScoreEntityTemplateFields score-entity-type score-entity-id))
    "Farm template: this score's shape does not match the one this farm was latched to")
```

Both sides, for a TRIPLET, resolve through `URC_ScoreEntityAnchorId` (`02_SCORE.pact`) to
**Silver's score id alone**, then read seven fields (`score-entity-type`, `precision`,
`mx-frozen`, `mx-sleeping`, `mx-hibernated`, `boosted`, `deb-boost`) off that one id. Bronze's and
Golden's own values for every one of those fields are never read by this check. The source's own
docstring on `URC_ScoreEntityTemplateFields` says this is deliberate v1 scope, not an oversight —
but deliberate-and-incomplete is still the gap the owner is asking to close.

## What "fixed" means — concretely

1. **The stored template must hold per-rung data, not just Silver's.** Today
   `FVT|FarmTemplate`/`URC_FarmTemplateFields` only ever captured the anchor's seven fields,
   because `XI_LatchFarmTemplate` populates it by calling `URC_ScoreEntityTemplateFields` once on
   the exemplar (which itself collapses to the anchor). This has to widen to carry Bronze's,
   Silver's, and Golden's fields separately — a schema change to `FVT|FarmTemplate`.
2. **The live-candidate reader must widen the same way.** `URC_ScoreEntityTemplateFields` needs to
   read all three rungs via `URC_ScoreEntityMemberIds` (returns `[bronze silver golden]` for a
   triplet) instead of collapsing to the anchor, and the comparison must be **slot-to-slot**
   (bronze-vs-bronze, silver-vs-silver, golden-vs-golden) — fixed by `URC_ScoreEntityMemberIds`'s
   own declared order, not by wiring role, since hub/satellite role is a property of the boost
   wiring, not of which slot a rung occupies.
3. **Interface version bump and cascade** wherever `FVT|FarmTemplate`'s schema (or any interface
   naming it) is declared. Follow `CLAUDE.md`'s cascade rule — grep every interface that names the
   bumped one, bump all of them, lockstep.
4. **Decide how the two ALREADY-LATCHED live farms migrate.** `OuroLpFarm`'s and
   `SilverStoaLpFarm`'s stored template rows were written under the OLD, anchor-only shape, before
   this fix exists. Pick one, explicitly, and write the decision into this file:
   - re-latch both (`C_ClearFarmTemplate` + `CC_LatchFarmTemplate` again, run after the fix ships),
     or
   - a migration/backfill transaction that reads the still-live exemplars and populates the new
     per-rung fields directly.
   Either way: **test this exact scenario** before sending anything to mainnet. A missing
   `with-default-read` on the new fields could make an old template silently read as all-zero,
   which would make admission wrongly refuse every candidate — or, worse, wrongly admit every
   candidate, depending which direction the default falls. Both failure directions must be
   red-teamed, not assumed away.
5. **Red-team the new gate before shipping**, against: the current live exemplar on each farm
   (must still pass), and at least one deliberately bronze-or-golden-mismatched synthetic candidate
   (must now be refused, where today it would silently pass).

## Deploy discipline

This is `1_SOVEREIGN/` work on `AQP-FVT`/`RPS`, modules with real, live, staked value already in
them (`OuroLpFarm` has real members today). Read
`OuronetInformational/HOW-DEPLOY-ROUNDS-WORK.md` before building any `Deploy/` round. This is AQP,
not `coin`, so the mocknet-clone tier
(`OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md`) does not apply — but it is still a real
mainnet deploy with real staked funds behind it, not a REPL exercise.

## What NOT to do

- Do not touch `C_IssueScoreFromLatchedTemplate`'s naming behavior — that is closed, per the
  owner's ruling at the top of this file. Same name, different id, by design.
- Do not change anything on the OuronetUI (TypeScript/React) side to work around this — the UI
  side is already correct, already reads each rung off the real exemplar, and calls the one
  correct construction entrypoint. This is a Pact/contract-only fix.
- Do not ship a comparison-function-only fix — the stored template row genuinely does not have the
  per-rung data to compare against yet (see §3.4 of the linked combined spec). A real fix touches
  the schema, the latch writer, and the comparison reader together.
- Do not treat PureV70 landing as having touched this at all. It didn't — it only fixed the naming
  question the owner has now separately closed as "not a gap."

## When you land a fix or a decision

Update **this file** and
`HANDOFF-farm-template-score-construction-and-admission-gaps.md`'s §3/§3.4 in place — record what
shipped, which migration path was taken for the two already-latched farms, and the re-verification
evidence (re-run against the live exemplar + the synthetic mismatch case). Also update
`HANDOFF-swp-pool-issuance-wizard.md`'s §3bb, which currently says this is open and blocking real
triplet registration.
