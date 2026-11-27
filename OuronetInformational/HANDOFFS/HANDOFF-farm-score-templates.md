<!-- purpose: RESEARCHED AND DEFERRED. Farm (class-0 FVT) score-definition templates + foreign-score
     admission: the delta against what ships today, the ordering constraint that must not be got
     wrong, and the measurement that has to happen before any of it is built. -->

# Farm score templates and foreign-score admission

**Status: RESEARCHED, DEFERRED — 2026-11-25.** Owner ruling: *"its not priority now, only the FVT
owner accepts new scores in the FVT anyway, so there is no danger of fucking the fvt up. but i
think we do need to fix this."*

That ruling is correct, and **the reason it is correct is the whole point of this document.**

---

## THE ORDERING CONSTRAINT — read this even if you read nothing else

This is two features, and they are separable:

1. **Stricter gating** — constrain *which* scores a farm admits, by score DEFINITION rather than
   only by class and asset.
2. **Foreign-score admission** — relax *whose* scores, so a pool operator can bring their own.

**(2) is what creates the need for (1).**

Today a farm is safe without (1) for exactly one reason: the only person who can put a score into
your farm is **you**, and it must be a score **you own**. If you mangle your own farm, that is
your own doing and nobody else's exposure. That is why deferring this is sound.

**The moment (2) ships, a stranger's score definition becomes adversarial input**, and (1) stops
being hygiene and becomes load-bearing.

> **Never ship (2) without (1).** The tempting future mistake is someone adding *"let pool
> operators add their own LP pools to the farm"* as a convenience feature, because it is a
> two-line relaxation of `(= score-owner fvt-owner)`. It is two lines, and it is the entire
> security boundary of the farm.

---

## The delta: what a farm gates today, and what it does not

All line numbers `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/`.

### Gated today — `UEV_AddScoreEntityScoreContext` / `...TripletContext` (`05_FVT.pact:2062`, `:2121`)

| Check | Where |
|---|---|
| executor is the FVT owner | `05_FVT.pact:971` (`UEV_ExecutorIzFvtOwner`) |
| **score owner IS the FVT owner** | `05_FVT.pact:2085`, `:2193` |
| score-class in the FVT's class BAND (farm↔LP, vault↔TF/OF, treasury↔SF/NF) | `URC_ScoreClassMatchesFvtClass`, `05_FVT.pact:1828` |
| farm only: `lp-denominator = common-denominator` | `05_FVT.pact:2112` |
| farm only: `ghost-weight > 0` | `05_FVT.pact:2112` |
| `swpair` matches the resolved expected swpair | `05_FVT.pact:2108` |
| no existing link row; all `fvt-link`s BAR; score has an aqpool | `05_FVT.pact:2104-2110` |
| shape: single vs triplet, **only if `mosaic = false`** | `05_FVT.pact:2087-2094`, `:2171-2182` |
| if the FVT is stream-latched, every member must be `drift-locked` | `UEV_StreamEligibleMemberOk`, `05_FVT.pact:975` |

### NOT gated today — the score's own DEFINITION

`model-id`, `precision`, `nonces`, `nonce-score-values`, `boost-class-id`, `deb-boost`. Nothing
requires two members of one farm to be comparable in any of them.

Also note **`mosaic` is inverted and defaults open**: `mosaic = true` means *mixing allowed*, and
every FVT is issued with it true (`05_FVT.pact:2584`). `mosaic = false` latches the FVT to the
SHAPE of its FIRST admitted member (`04_RPS.pact:3475`) — single vs triplet, nothing more. The
code says it outright at `05_FVT.pact:2175`: *"every FVT built so far is mosaic."*

### Three things that LOOK like homogeneity rules and are not

A reader coming to this fresh will reach for these. All three are **reward payout shape**, not
score admission:

- **`qualitySplit` HOMOGENEOUS / HETEROGENEOUS** — keyed `<FVT-ID>|<DPTF-ID>`, i.e. **per reward
  lane**. It decides how ONE lane's payout is routed across three ladder tokens. The names are
  the trap.
- **`SplitMode` STAKED / TVL** — between-member weighting at inject. Zero admission effect.
- **`multiplet-family-id` / PLAIN vs MULTIPLET_BASE** — binds LANES, not scores.

---

## What actually breaks with mismatched scores — AND WHAT DOES NOT

**This section is REASONED FROM THE CODE AND NOT YET MEASURED.** Phase 0 below exists to settle
it, and the spec may change when it does.

The farm split is two tiers on **different bases**:

- **Between members** (how much of an inject each pool's cohort gets) —
  `URC_ResolveScoreEntityGhostWeight` = `SWP::UR_StoaValue(swpair)`, or the member's staked STOA
  value under `SPLIT|STAKED` (`URC_MemberLevel2Weight`, `04_RPS.pact:1775`). **Denominated in
  STOA, not in score.** Two LP scores with wildly different score SCALES should therefore not
  skew the farm split — TVL normalises them.
- **Within a member** (how that pool's own stakers divide their slice) — the score's own
  `total-deb`. One score, internally self-consistent; scale cancels between numerator and
  divisor.

So the naive fear — *"a score with a bigger multiplier steals the farm"* — is probably unfounded.
**The hazard the owner actually named is narrower and real:**

> *"one with deb, another without"*

`00_AQP-SCHEMAS.pact:198` — `deb-boost:bool ;;[.t] Specifies if DEB boosting occurs.` A per-score
boolean, fixed at define. And the comment beneath it already states the consequence:

> *"`CC_InjectStream` divides by the STORED total-deb mirror and pays each member against their
> STORED deb for the stream's whole duration, **with no fix loop and no freshness enforce**. A
> mis-split there is not corrected retroactively."*

Which is precisely why `StreamEligible` already requires every member to be `drift-locked`
(`deb-boost false` + no boost class). **So one instance of per-FVT member homogeneity already
exists and is already enforced at admission.** It just covers streams only.

---

## The build

### Phase 0 — MEASURE FIRST. Do not skip this.

A REPL harness putting **two deliberately mismatched LP scores in one class-0 farm** — different
precision, different nonce-score scales, one `deb-boost = true` and one `false` — then inject and
**measure the split**.

- If it is sound, the template is a **policy** latch and its docstring must say so, rather than
  claiming to fix a bug that was not there. *A guard with a false justification is the one nobody
  dares remove later.*
- If it is skewed, you have the failing number, and the template pins whatever produced it.

**Settle `UR_FVT-SEL|GhostTvlWeight` in the same harness.** It is a STORED value maintained
incrementally (`04_RPS.pact:3484`) while `URC_MemberLevel2Weight` computes the same between-member
weight FRESH. Two readers of one quantity, one stored and one live, is the exact shape of the bug
that cost PureV41 and PureV42. It may well be deliberate checkpoint semantics — **it is not
claimed here to be a defect** — but it is unsettled, and foreign admission would build on top of
it.

### Phase 1 — the template latch

**Mirror `UEV_StreamEligibleMemberOk` exactly.** That pattern already solves this shape: an opt-in
latch, a member check inside the admission capability, a no-op when unlatched, locally checkable
with no reverse index and no cross-module lock.

- **Schema** — `FVT|RewardAggregate` gains `template-model-id:string ;;[.]` — BAR = open farm
  (today's behaviour), else the `SCR|ScoreEntityModel` every member must instantiate.

  **On `FVT|RewardAggregate`, NOT a new table, and the reason is deploy order:** the check runs in
  `05_FVT.pact` (module 05), and a DSA-style table in `08_DSA.pact` loads three modules later. A
  Stage-2 module cannot read a table defined after it. This is the same constraint that put
  `dsa-family-id` on this row (`00_AQP-SCHEMAS.pact:766`), and the mirror is safe for the same
  reason: `model-id` is `[.]`-immutable. **Mirroring a MOVING value is what caused the V41/V42
  escrow defect.**

- **Setter** — `C_DefineFarmTemplate fvt-id model-id`, gated like `C_DefineDelegationVault`:
  FVT owner, `fvt-class = 0`, model exists, and **`member-link-count = 0`**. A farm is templated
  or it is not; it does not convert with members in it.

- **Check** — `UEV_TemplateMemberOk`, placed in **`FVT|C>ADD-SCORE-ENTITY`** (the capability, not
  the body) so every door inherits it, including doors added later. Same argument
  `UEV_AgencyMatchesTemplate`'s placement makes (`08_DSA.pact:481`).

  Reuse the DSA's two DERIVED checks: shape (`URC_ScoreEntityType == UR_SCR|ModelEntityType`) and
  asset (`UR_AQP|PoolAssetId(anchor pool) == URC_ModelCollectableId(model)`). Plus whatever
  Phase 0 proves is needed.

  **Call `URC_ModelCollectableId` rather than inlining the bronze-vs-single branch** — see the
  defect below.

### Phase 2 — foreign scores

`05_FVT.pact:2085` / `:2193`, the thing that actually blocks the scenario today:

```pact
(if (= template-model-id BAR)
    (enforce (= score-owner fvt-owner) "Score owner must match FVT owner")
    (enforce (= score-owner executor)  "Templated farm: you may only add your own score"))
```

and `UEV_ExecutorIzFvtOwner` relaxes correspondingly. That makes admission **self-service**: the
operator calls `C_AddScoreEntity` themselves, the farm owner does nothing, and the template is
what makes it safe. Exactly `CC_IssueAgency`'s shape, which is already proven on mainnet.

**No request table, no pending state, no handshake.** Phases 1+2 are the whole feature.

### Phase 3 — curation, deferred behind 2

`admission-mode: OPEN | CURATED`, plus `FVT|T|Application` keyed `<fvt-id>|<score-entity-id>`,
`C_ApplyToFarm` / `C_AdmitApplication` / `C_RejectApplication`, Talos wiring, IGNIS prices,
`INFO_` previews, UI. Roughly triple Phases 1+2.

**A template and an approval handshake are SUBSTITUTES, not complements.** The DSA already chose:
`CC_IssueAgency` is permissionless because the template makes approval unnecessary. Owner approval
buys an **economic** lever — who may dilute my emissions — not a safety one. Build it only if the
economics demand it, and never as the primary safety mechanism: a handshake sold as a guard is a
guard nobody can later remove.

---

## What the round costs

- A field on `FVT|RewardAggregate` bumps `AcquisitionSchemasV8` → **transitive interface cascade
  to fixpoint** (`HOW-DEPLOY-ROUNDS-WORK.md` §2a), plus new functions bumping RPS's and FVT's own
  interfaces.
- Then the **dot-pin closure on top** (§2b) — `_dotpin.py --cover <round>`. As of 2026-11-25 that
  means essentially the whole AQP family ships: RPS, AQP-RPSC, AQP-FVT, AQP-VCT, MTX-AQP, AQP-DSA,
  AQP-EVCT, AQP-INFO, AQP-BOOT, TS02-C3, AppReads. PureV41-sized, ~16 modules.
- **Plus a backfill transaction.** A new column on 14+ live aggregator rows. Pre-existing rows
  carry no such FIELD, and `with-default-read` defaults an absent ROW, not an absent FIELD. Every
  reader must be `(try {} (read …))` + `contains`. This is the V39/V41 lesson and it bites again
  every single time it is not written into the round from the start.

---

## Two incidental defects found during this research — both cheap, both worth fixing anyway

1. **`URC_IzLadderLeg` DOES NOT EXIST.** `08_DSA.pact:436` and `04_RPS.pact:5731` both state the
   ladder-leg condition is *"deliberately kept in one copy (`URC_IzLadderLeg`, 05_FVT)"*. A
   repo-wide grep finds no such `defun` — only those two comments. The condition is spelled inline
   in **two** places, `04_RPS.pact:3715` and `05_FVT.pact:2409`. A comment claiming single-sourcing
   is worse than no comment, because it stops the next reader checking.

2. **`URC_ModelCollectableId`'s de-duplication landed on the builder side only.** Its docstring
   (`02_SCORE.pact:2927`) says it exists to merge two copies of the asset rule — `CC_IssueAgency`,
   which decides what gets BUILT, and `UEV_AgencyMatchesTemplate`, which decides what gets
   ACCEPTED — and calls that *"the pairing that must not drift."* `UEV_AgencyMatchesTemplate` still
   inlines the branch at `08_DSA.pact:1125`. The two copies the doc warns about are still two
   copies.

Both are the same family as the capture-mirror defect that cost V41 and V42: **one rule, several
copies, each reader carrying its own.**

---

## Open questions for whoever picks this up

- **Does Phase 0 show real skew?** Everything in "what actually breaks" is reasoned from source
  and unmeasured. Treat it as a hypothesis with citations, not a finding.
- **Does the template pin `deb-boost`/`drift-locked` outright, or is the real rule narrower —
  "all members share the same `deb-boost`" rather than "all members frozen"?** These differ for a
  farm you never intend to stream from, and the narrower rule admits strictly more pools.
- **`precision`** — does a low-precision member cause dust or truncation against a high-precision
  sibling? Cheap to answer in the Phase 0 harness, and it decides whether precision joins the pin.
