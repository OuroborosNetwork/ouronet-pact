# HANDOFF: farm-template score CONSTRUCTION and ADMISSION have two linked gaps — fix together

**OWNER RULING, 2026-12-15 — GAP 1 WAS NEVER A GAP. IT IS WANTED DESIGN.** *"gap 1 isn't really a
gap, thats the wanted design. same name, but a different ID."* A score built by
`C_IssueScoreFromLatchedTemplate` is SUPPOSED to carry the same locked name as the farm's
exemplar, distinguished only by its id — that is not a defect to fix, it is the point. §2 and §5
below are kept as history (why the entrypoint looks the way it does) but describe CLOSED work, not
outstanding work. **Only Gap 2 (§3) is still open, and it now has its own dedicated handoff:**
[`HANDOFF-fix-aqp-triplet-admission-rung-check.md`](HANDOFF-fix-aqp-triplet-admission-rung-check.md)
(same directory) — give that document, not this one, to whoever picks up the Pact-side fix. This
document remains the technical appendix it points back to for the full trace.

**UPDATE, 2026-12-14 (PureV70) — GAP 1 IS FIXED. GAP 2 IS STILL OPEN. STATUS REMAINS BLOCKING.**
`AQP-FVT|C_IssueScoreFromLatchedTemplate` was redeployed with the new 3-arg signature
`(patron executor fvt-id)` — no `base-name` — reading every rung's locked name straight off the
exemplar via a new `UC_NameFromScoreId` (reverses `UDC_Makeid`), and now builds the WHOLE score
(every issue, boost-class-link, boost-link, deb-boost enable, the triplet bundle) in ONE
transaction, returning `[string]` entity-first (`[triplet-id, bronze-id, silver-id, golden-id]` or
`[score-id]`). Verified directly against the deployed module (not just the repo source) via
`describe-module` and `REPL/tools/_registry.py --probe` on 2026-12-14; `Deploy/OURONET-REGISTRY.json`
and `@ouronet/talos-registry` were both regenerated/re-synced from that live read as part of this
same pass. §2 below is HISTORY now — read it for what the bug was, not as a description of current
behavior. OuronetUI's own Farm Registration flow (`FarmRegistrationFlow.tsx`) was rewritten to
call this ONE entrypoint again, replacing the granular recipe §5 used to describe — see §6 below.

**§3 (GAP 2, admission not verifying rung-by-rung) IS UNCHANGED AND STILL OPEN** — re-confirmed
against current source on 2026-12-14: `UEV_FarmMembershipOk` (`05_FVT.pact:2272-2333` as of this
re-read) still compares only the 7 anchor-only fields in §3.2 below, still resolving a triplet to
Silver alone via `URC_ScoreEntityAnchorId`, and `04_RPS.pact`'s own docstring still states the
scope explicitly ("ANCHOR TO ANCHOR for a triplet... not rung by rung... Rung-level comparison is
therefore a v1 omission with a reason, not an oversight"). Nothing in PureV70 touched this gate.
**The owner's own blocking condition ("i cant make the pool and registe its lp until this hole is
fixed") is therefore only HALF resolved — do not register a real triplet to `OuroLpFarm` yet.**

---

**Status, 2026-12-11: BLOCKING.** Owner: *"this means i cant make the pool and registe its lp
until this hole is fixed... only then will we be able to truly finalize this."* OuronetUI's Farm
Registration flow (the triplet-build recipe for `OuroLpFarm`) is built, tested, and verified
correct on the UI side — see
`OuronetInformational/HANDOFFS/HANDOFF-swp-pool-issuance-wizard.md` §3v-§3bb for that full
history. **Do not treat that as clearance to register a real triplet to a live farm** until the
two gaps below are actually fixed on chain. The UI's own correctness depends entirely on its own
discipline (reading the exemplar faithfully); the chain itself does not verify most of what it
should.

This is written for an agent with NO prior context on this work. Everything below is traced
directly against the Pact source, with file:line citations — re-verify by reading the cited lines
yourself before changing anything; do not trust this document's prose over the source if they
ever disagree (gate rot is a real, repeatedly-measured failure mode in this repo — see
`CLAUDE.md`'s own `_patronslots.py` and `_skillreach.py` sections for two prior incidents of
exactly this).

---

## 1. Context — what a "farm template" is and why two scores need to "match"

`1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact` (module `AQP-FVT`) lets a farm (FVT, class 0)
"latch" a template off its own single enabled exemplar member (`CC_LatchFarmTemplate`). Once
latched, every OTHER score that wants to join the farm must match that template, or it is
refused. The purpose is economic: a farm's reward-per-share math assumes every member earns on a
comparable basis, so a wildly different score shape "busts the farm math" (owner's own words).

Two live farms exist today: `OuroLpFarm` (class 0, `score-entity-type: 3`, a TRIPLET — Bronze/
Silver/Golden) and `SilverStoaLpFarm` (class 0, `score-entity-type: 1`, a single score). Both
were built by `2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact`'s boot script, by hand, with literal
hardcoded names — never through the entrypoint in Gap 1 below.

---

## 2. GAP 1 — CONSTRUCTION: `C_IssueScoreFromLatchedTemplate` cannot reproduce either live farm's naming

Full detail already written up in
`OuronetInformational/memories/2026-12-10-issue-score-from-latched-template-suffix-gap.md` —
read that file in full; summarized here so this document is self-contained.

**The promise** (`05_FVT.pact:3382-3410`, the function's own `@doc`): *"Build, in ONE
transaction, the score entity this latched farm will admit... This removes the knowledge barrier
for the liqudity pool owner... The UI does the construction."*

**What it actually does** (`05_FVT.pact:3434-3439`), verbatim:

```pact
(names:[string]
    (if triplet
        [ (+ base-name "Bronze")
          (+ base-name "Silver")
          (+ base-name "Golden") ]
        [ base-name ]))
```

SUFFIX concatenation. `OuroLpFarm`'s real exemplar rungs are named `"BronzeSnakePower"` /
`"SilverSnakePower"` / `"GoldenSnakePower"` — PREFIX form. No `base-name` makes
`base-name + "Bronze"` equal `"BronzeSnakePower"`; the rung word is at the front, not the back.
Confirmed from the other direction too: `04_AQP-BOOT.pact` built both live farms' exemplars via
direct `AQP-SCR|C_IssueLiquidityScore`/`C_IssueTriplet` calls with literal name constants, never
through this entrypoint.

**The recommended fix:** `C_IssueScoreFromLatchedTemplate` should read each rung's LOCKED name
directly off the exemplar — the same way it already reads precision/multipliers/boost-shape via
`URC_FarmTemplateBoostShape` (`05_FVT.pact:3302-3378`) — instead of reconstructing a name from a
client-supplied `base-name`. Concretely: resolve the exemplar's own rungs via
`URC_ScoreEntityMemberIds` (`02_SCORE.pact:2883`, returns `[bronze silver golden]` for a triplet
or `[score-entity-id]` for a single), read each rung's own `name` field directly
(`02_SCORE.pact`'s score-row reader — the same field `URC_14|ScoreDefinition`'s `"label"` key
surfaces at the TypeScript layer, `02_SCORE.pact`'s own stored name on `SCR|T|Score`), and use
those names verbatim for the new rungs. This means dropping `base-name` from the function's
signature entirely — under the product's own rule ("Score are prename and are locked in... no
way to use other name"), a name is never meant to be a caller input in the first place.

---

## 3. GAP 2 — ADMISSION: `UEV_FarmMembershipOk` does not verify a triplet candidate rung-by-rung

**This is the NEW finding (2026-12-10/11) and the harder of the two.** Traced directly against
`05_FVT.pact` / `04_RPS.pact` / `02_SCORE.pact`.

### 3.1 The gate itself

`UEV_FarmMembershipOk` (`05_FVT.pact:2253-2314`) — a plain `defun`, not a defcap, called
explicitly from the body of every admitting client function (`C_AddScoreEntity`
`05_FVT.pact:3209`, `C_RegisterScoreEntity` `05_FVT.pact:3594`, `C_AdmitScoreEntity`
`05_FVT.pact:3637`, the enable branch of `C_ToggleScoreEntityLink` `05_FVT.pact:3721`):

```pact
(defun UEV_FarmMembershipOk
    (fvt-id:string score-entity-type:integer score-entity-id:string)
    (let
        (
            (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
        )
        (if (or (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                (!= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR))
            true
            (if (ref-RPS::URC_FvtIzLatched fvt-id)
                (enforce
                    (= (ref-RPS::URC_FarmTemplateFields fvt-id)
                       (ref-RPS::URC_ScoreEntityTemplateFields score-entity-type score-entity-id))
                    "Farm template: this score's shape does not match the one this farm was latched to")
                (let
                    (
                        (ignore:bool true)
                    )
                    (enforce (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)
                        "Farm member counters disagree with the membership: call AQP-FVT|CC_RecomputeMemberCounts on this farm first")
                    (enforce
                        (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 0)
                        "Farm has an enabled member and no template: latch the template before adding a second score")
                )
            )
        )
    )
)
```

For an ordinary, latched farm (both live farms qualify), this reduces to ONE `enforce` over ONE
equality.

### 3.2 The two compared objects — seven fields, ANCHOR-ONLY for a triplet

Both in `04_RPS.pact`:

**`URC_FarmTemplateFields(fvt-id)`** (`04_RPS.pact:2113-2131`) — the STORED/latched side:

```pact
(defun URC_FarmTemplateFields:object (fvt-id:string)
    (let
        (
            (t:object{AcquisitionSchemasV10.FVT|FarmTemplate} (UR_FVT-TPL|Template fvt-id))
        )
        { "score-entity-type" : (at "score-entity-type" t)
        , "precision"         : (at "precision" t)
        , "mx-frozen"         : (at "mx-frozen" t)
        , "mx-sleeping"       : (at "mx-sleeping" t)
        , "mx-hibernated"     : (at "mx-hibernated" t)
        , "boosted"           : (at "boosted" t)
        , "deb-boost"         : (at "deb-boost" t)
        }
    )
)
```

**`URC_ScoreEntityTemplateFields(score-entity-type, score-entity-id)`** (`04_RPS.pact:2069-2111`)
— the LIVE/candidate side:

```pact
(defun URC_ScoreEntityTemplateFields:object
    (score-entity-type:integer score-entity-id:string)
    @doc "...ANCHOR TO ANCHOR for a triplet (silver -- URC_ScoreEntityAnchorId), not rung by
        \ rung. `SCR|C>ISSUE-TRIPLET` already forces one owner and one score-class across
        \ the three, and per-rung divergence cannot reach the between-member split, which is
        \ denominated in STOA value rather than in score -- MEASURED, farm-mixed-scores
        \ <<FMS-9>>. Rung-level comparison is therefore a v1 omission with a reason, not an
        \ oversight. ..."
    (let
        (
            (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
        )
        (let
            (
                (anchor:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::URC_ScoreEntityAnchorId score-entity-id)
                        score-entity-id))
            )
            { "score-entity-type" : score-entity-type
            , "precision"         : (ref-SCR::UR_SCR|ScorePrecision anchor)
            , "mx-frozen"         : (ref-SCR::UR_SCR|ScoreMxFrozen anchor)
            , "mx-sleeping"       : (ref-SCR::UR_SCR|ScoreMxSleeping anchor)
            , "mx-hibernated"     : (ref-SCR::UR_SCR|ScoreMxHibernated anchor)
            , "boosted"           : (!= (ref-SCR::UR_SCR|ScoreBoostClassLink anchor) BAR)
            , "deb-boost"         : (ref-SCR::UR_SCR|ScoreDebBoost anchor)
            }
        )
    )
)
```

`URC_ScoreEntityAnchorId` (`02_SCORE.pact:2873-2882`) resolves a triplet id to **SILVER ONLY**:

```pact
(defun URC_ScoreEntityAnchorId:string (score-entity-id:string)
    (if (URC_TripletExists score-entity-id)
        (UR_SCR|TripletSilverScoreId score-entity-id)
        score-entity-id
    )
)
```

**Consequence: for a triplet, EVERY field in both compared objects is read off Silver alone.**
Bronze's and golden's own `precision`/`mx-frozen`/`mx-sleeping`/`mx-hibernated`/boost-class-
presence/`deb-boost` are **never read by `UEV_FarmMembershipOk` at all** — a candidate whose
bronze or golden diverges arbitrarily from the exemplar's bronze/golden is admitted exactly as
readily as one that matches, as long as its silver matches. The source names this as deliberate
scope ("v1 omission with a reason, not an oversight"), not something broken by accident — but it
is still the gap the owner is worried about, and it is real.

The stored side (`URC_FarmTemplateFields`) is populated once, at latch time, by
`XI_LatchFarmTemplate` (`04_RPS.pact:4253-4274`), which itself just calls
`URC_ScoreEntityTemplateFields` on the exemplar and writes the result verbatim — so the stored
template ALSO only ever captures silver's values. **Fixing the comparison function alone is not
enough** — see §3.4.

### 3.3 True-triplet WIRING — checked, but by a different, conditional gate

`URC_IsTrueTriplet` (`02_SCORE.pact:2984-3000`) is a real structural check (exactly one rung's
`boost-link` is BAR, the other two point at it), evaluated ONCE at `C_IssueTriplet` time
(`XI_IssueTriplet`, `02_SCORE.pact:4774-4793`) and stored immutably as `true-triplet` on the
`SCR|T|Triplet` row — not re-derivable or fakeable by the issuer.

It is read back only inside `UEV_AddScoreEntityTripletContextFor` (`05_FVT.pact:2430-2503`,
clause at `05_FVT.pact:2471-2482`), a DIFFERENT gate from `UEV_FarmMembershipOk`, invoked from the
`FVT|C>ADD-SCORE-ENTITY` / `FVT|C>REGISTER-SCORE-ENTITY` / `FVT|C>ADMIT-SCORE-ENTITY`
capabilities:

```pact
(enforce
    (or (ref-RPS::UR_FVT|Mosaic fvt-id)
        (let
            (
                (mode:string (ref-RPS::UR_FVT|MembershipMode fvt-id))
            )
            (fold (or) false
                [(= mode CT_MEMBERSHIP_MODE_BAR)
                 (and (= mode CT_MEMBERSHIP_MODE_TRUE_TRIPLET) is-true-triplet)
                 (and (= mode CT_MEMBERSHIP_MODE_STANDARD_TRIPLET) (not is-true-triplet))])
        ))
    "Non-mosaic FVT membership mode mismatch for triplet admission")
```

This only fires on a non-mosaic farm, and only after `membership-mode` has locked (from whatever
was admitted FIRST — `04_RPS.pact:4234-4241`, `XI_AddScoreEntity`). For `OuroLpFarm`, the
exemplar (a confirmed true triplet) was the first member, so mode is already locked to
`TRUE_TRIPLET` — meaning a NEW candidate that is NOT a true triplet would be refused here, even
though `UEV_FarmMembershipOk` itself would not have caught it. This gate is sound for what it
covers; it just does not cover per-rung FIELD matching (precision/multipliers/boost-class/
deb-boost) at all — only the wiring SHAPE.

### 3.4 Why this needs a schema change, not just a smarter comparison function

The stored `FVT|FarmTemplate` row (`AcquisitionSchemasV10.FVT|FarmTemplate`) currently has ONE
set of the seven fields — because it is populated by calling `URC_ScoreEntityTemplateFields` ONCE
on the exemplar, which itself collapses to the anchor. **Making the comparison rung-by-rung
requires the STORED template to hold three rungs' worth of fields (or at minimum, three rungs'
worth of precision/mx-frozen/mx-sleeping/mx-hibernated/boosted/deb-boost), not just a smarter
`enforce` at admission time.** That is a schema change to `FVT|FarmTemplate` (new fields or a
nested per-rung nested object), which means:

- re-deriving `XI_LatchFarmTemplate` to read and store all three rungs (via
  `URC_ScoreEntityMemberIds`) for a triplet, one set per rung, instead of one set from the anchor;
- `URC_FarmTemplateFields` widening to return the per-rung shape;
- `URC_ScoreEntityTemplateFields` widening to build the SAME per-rung shape for a live candidate
  (read bronze/silver/golden each, not just the anchor) and comparing per-rung IN THE FIXED
  bronze/silver/golden SLOT ORDER (`URC_ScoreEntityMemberIds`'s own order — not hub/satellite
  role, since roles are a property of the wiring, not the slot);
- an interface version bump wherever `FVT|FarmTemplate`'s schema is declared, and the cascade
  that follows (see `CLAUDE.md`'s own interface-versioning section);
- **ALREADY-LATCHED FARMS DO NOT AUTOMATICALLY GET THE NEW FIELDS.** `OuroLpFarm`'s own stored
  template row was written under the OLD anchor-only schema. Decide and implement: does the
  farm need re-latching (`C_ClearFarmTemplate` + `CC_LatchFarmTemplate` again) after the fix
  ships, or does a migration/backfill populate the new per-rung fields from the still-live
  exemplar? Either way, **test this exact scenario** before touching production — a farm whose
  template silently reads as "0 for the fields it doesn't have" because of a missing
  `with-default-read` would make admission either wrongly refuse everyone, or (worse) wrongly
  admit everyone, depending which direction the default goes.
- this is `1_SOVEREIGN/` work and therefore needs a real deploy round
  (`OuronetInformational/HOW-DEPLOY-ROUNDS-WORK.md`) — it is not something to rush, and it is
  not mocknet-gated (this touches AQP, not `coin`), but it IS a live-chain schema change on a
  module with real staked value already in it (`OuroLpFarm` has real members today). Treat the
  blast radius accordingly: red-team the new admission logic against the CURRENT live exemplar
  and at least one deliberately-mismatched synthetic candidate before sending anything.

---

## 4. Why these two should be fixed in the SAME round

Fixing Gap 1 (construction) without Gap 2 (enforcement) means `C_IssueScoreFromLatchedTemplate`
would correctly BUILD a matching triplet, but nothing would stop a DIFFERENT caller (anyone
calling the granular primitives by hand, exactly as OuronetUI's own current client-side recipe
does, or any other future client) from building and admitting a bronze/golden-mismatched one —
the gate still would not catch it. Fixing Gap 2 without Gap 1 closes the verification hole but
leaves the "no guessing needed" entrypoint still structurally unable to produce the right names
for either live farm. Doing both means: the entrypoint becomes the one correct, convenient way to
build a compliant member, AND the chain itself would refuse a member that didn't actually match —
which is what "verification that needs to pass" means in the owner's own words.

**Recommended order, if split into two transactions/rounds anyway:** Gap 2 (the schema +
admission change) is strictly more valuable to land first or alongside, since it is the actual
safety property the owner is asking for ("so the scores aren't similar to each other, which busts
the farm math" is an ADMISSION problem, not a construction-convenience problem). Gap 1 is a
convenience/DX fix once Gap 2 exists — `C_IssueScoreFromLatchedTemplate`, fixed, becomes the
natural way to build something that NOW gets properly checked at the door.

---

## 5. What stayed true BEFORE PureV70, on the UI side (HISTORY — see §6 for current behavior)

Through 2026-12-14, OuronetUI's own Farm Registration flow
(`daimons/OuronetUI/src/lib/aqp/scoreBuildRecipe.ts` + `src/components/cfm/FarmRegistrationFlow.tsx`)
did NOT wait on the Gap 1 fix — it read each rung's real name/precision/boost-class/boost-link/
deb-boost individually from the live exemplar and replicated them rung-by-rung with a hand-built,
multi-transaction recipe, which is what made its own output correct DESPITE the chain's gap (see
`HANDOFF-swp-pool-issuance-wizard.md` §3x/§3bb for the full build history and the per-rung
precision hardening shipped then, v2.131.4).

## 6. What is true NOW, on the UI side (PureV70, 2026-12-14)

With Gap 1 fixed on chain, `scoreBuildRecipe.ts`'s granular recipe (`buildScoreRecipe`) is gone —
`FarmRegistrationFlow.tsx` calls `AQP-FVT|C_IssueScoreFromLatchedTemplate` directly again (one
transaction, the chain builds the whole shape), and resuming an in-progress run is now driven by
a new resume-authority read, `O-UI-FOURTEEN.URC_14|LpFarmJoinProgress(account, fvt-id, lp-id)`
(`2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact`), rather than two independently-read
catalogues. `scoreBuildRecipe.ts` keeps only the display-only `RungTemplate` shape, for showing
the locked name(s) before the button is pressed.

**None of this touches Gap 2.** The UI calling the ONE correct construction entrypoint does not
make the chain's admission gate check rung-by-rung shape — a triplet built by hand through the
granular primitives (still possible; nothing prevents it) and submitted for admission would still
only be checked against Silver, exactly as before. The UI being right is necessary but not
sufficient; Gap 2 is the actual safety property the owner asked for ("so the scores aren't
similar to each other, which busts the farm math" is an ADMISSION problem).

**Do not register a real triplet to `OuroLpFarm` (or any other latched triplet farm) until Gap 2
specifically has a decision recorded here** — either fixed, or a deliberate owner call that the
current anchor-only check is an acceptable risk for now. This line should be updated (not
deleted) once that decision is made, so the next reader does not have to re-derive it.
