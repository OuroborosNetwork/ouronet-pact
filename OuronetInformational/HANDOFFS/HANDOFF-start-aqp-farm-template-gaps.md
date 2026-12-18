# HANDOFF: START HERE — two linked AQP farm-template gaps need a real Pact fix

**SUPERSEDED, 2026-12-15 — read
[`HANDOFF-fix-aqp-triplet-admission-rung-check.md`](HANDOFF-fix-aqp-triplet-admission-rung-check.md)
instead.** The owner has ruled directly that Gap 1 (below) was never a real gap — *"gap 1 isn't
really a gap, thats the wanted design. same name, but a different ID."* Only Gap 2 (admission not
checking rung-by-rung) is still open, and it now has a dedicated, self-contained handoff of its
own rather than sharing this "two gaps" framing. This file is kept for history.

**UPDATE, 2026-12-14 (PureV70): GAP 1 IS DONE.** `C_IssueScoreFromLatchedTemplate` was
redeployed with the fixed 3-arg signature, builds the whole score in one transaction, and
OuronetUI's Farm Registration flow was rewritten to call it again. **Gap 2 (admission not
checking rung-by-rung shape) is CONFIRMED STILL OPEN** — re-read against current `05_FVT.pact`/
`04_RPS.pact` source the same day, nothing changed there. See the linked combined spec's own
top-of-file update for the full detail and citations. **Priority remains blocking** — do not
treat Gap 1 landing as clearance to register a real triplet to `OuroLpFarm`.

**To:** whichever agent/session owns Pact-side work on this repo (`ouronet-ns`,
`1_SOVEREIGN/STAGE_02/2_Core/03_AQP/`).
**From:** the OuronetUI session that found both gaps while building Farm Registration
(`daimons/OuronetUI`).
**Date:** 2026-12-12. **Priority: blocking** — a real pool/triplet launch on OuronetUI is held
until this lands or the owner records an explicit risk acceptance.

---

## Read this first, in full, before touching any `.pact` file

**[`HANDOFF-farm-template-score-construction-and-admission-gaps.md`](HANDOFF-farm-template-score-construction-and-admission-gaps.md)**
— same directory. It is the complete, self-contained technical spec: both gaps, exact
file:line citations, verbatim Pact quotes for every claim, why the two gaps need fixing
together, and specifically why Gap 2 is a schema change and not a one-line comparison fix. Do
not start from this document alone — it is a pointer, the other one is the work order.

One more document worth reading alongside it, for how gap 1 was originally found (same
information, earlier and narrower): `OuronetInformational/memories/
2026-12-10-issue-score-from-latched-template-suffix-gap.md` — now marked superseded, pointing
back to the combined spec above.

## What you are being asked to do

1. **Re-verify the trace yourself.** The linked document's own instructions say so explicitly —
   read the cited lines in `05_FVT.pact` / `04_RPS.pact` / `02_SCORE.pact` directly and confirm
   they still say what is quoted. This repo has a documented, repeated failure mode
   (`CLAUDE.md`'s own `_patronslots.py` and `_skillreach.py` incidents) where a written claim
   outlives the code it described. Do not build on top of a stale quote.

2. **Scope and implement Gap 2 first (or alongside Gap 1), per the linked document's own §4
   ordering rationale** — it is the actual safety property the owner asked for ("so the scores
   aren't similar to each other, which busts the farm math"), and Gap 1 is a convenience fix
   that only pays off once Gap 2 exists. The linked document's §3.4 names exactly what this
   entails: a schema change to `FVT|FarmTemplate`, a decision on migrating/re-latching the farms
   that are ALREADY latched under the old anchor-only shape (`OuroLpFarm`, `SilverStoaLpFarm`),
   an interface version bump and its cascade, and real red-team testing against the live
   exemplar plus at least one deliberately-mismatched synthetic candidate before anything ships.

3. ~~Then fix Gap 1~~ — **DONE, PureV70 (2026-12-14).** `C_IssueScoreFromLatchedTemplate` now
   takes `(patron executor fvt-id)`, reads every locked name off the exemplar, and builds the
   whole score in one transaction. What remains from this step: Gap 2, once fixed, should get a
   fresh look at whether this entrypoint needs any further change now that admission will
   actually verify per-rung shape — it may not, since it already builds from the real exemplar.

4. **Follow this repo's own deploy discipline.** This is `1_SOVEREIGN/` work on a module
   (`AQP-FVT`/`RPS`) with real, live, staked value already in it — `OuroLpFarm` has real members
   today. Read `OuronetInformational/HOW-DEPLOY-ROUNDS-WORK.md` before building any `Deploy/`
   round. This is AQP, not `coin`, so the mocknet-clone tier does not apply — but it is still a
   real mainnet deploy, not a REPL exercise, and the interface-versioning cascade rule applies in
   full if `FVT|FarmTemplate`'s schema changes shape.

5. **When you land a decision or a fix, update BOTH documents in place** — the linked combined
   spec's own closing line says exactly this: *"This line should be updated (not deleted) once
   that decision is made, so the next reader does not have to re-derive it."* Do the same for
   `HANDOFF-swp-pool-issuance-wizard.md`'s own §3bb correction (same directory), which currently
   says the OuronetUI side is blocked on this.

## What NOT to do

- Do not change anything on the OuronetUI (TypeScript/React) side to work around this — that
  side is already correct and already deliberately does more than the chain currently requires
  (see the linked document's §5). This is a Pact/contract-only fix.
- Do not ship a comparison-function-only fix for Gap 2 and call it done — the linked document's
  §3.4 explains precisely why that is insufficient (the STORED template row does not have the
  per-rung data to compare against yet).
- Do not treat "the owner said defer this on 2026-12-10" as still current — the same owner
  reversed that explicitly on 2026-12-11 once Gap 2 was found: *"this means i cant make the pool
  and registe its lp until this hole is fixed."* Current status is blocking, not deferred.

Start by reading the linked document in full.
