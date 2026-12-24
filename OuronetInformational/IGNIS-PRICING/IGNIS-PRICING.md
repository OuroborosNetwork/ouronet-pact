# IGNIS + STOA pricing — the authoritative reference

**This is the single source of truth for how Ouronet charges.** It replaces the README, the SPEC,
the PLAN, the URCi architecture note, the Hydra design note and the pre-rehaul archive, all of
which were folded in here and deleted (git history keeps them).

There are only **three** files in this folder, and only one of them is written by hand:

| file | what it is |
|---|---|
| **`IGNIS-PRICING.md`** (this file) | the rules, every price decision, the architecture, status, and the decision log |
| `IGNIS-PRICE-SHEET.md` | **GENERATED** — the per-function price list. This is the input to the Chapter-2 documentation |
| `IGNIS-DETER-WORKSHEET.md` | **GENERATED** — the per-op compute estimate the component costs are derived from (supporting working) |

Regenerate both after any price change:

```bash
python3 REPL/tools/_ignis_price_sheet.py     > OuronetInformational/IGNIS-PRICING/IGNIS-PRICE-SHEET.md
python3 REPL/tools/_ignis_deter_worksheet.py > OuronetInformational/IGNIS-PRICING/IGNIS-DETER-WORKSHEET.md
```

---

# 1. The cost model

```
IGNIS charged = deter (IG|DETER)  +  the op's own compute (IG|COMPONENTS)     ;; UC_IgnisPrice
STOA  charged = dollars(deter) / stoa_price       — ISSUE ops only            ;; UC_StoaPrice
```

* **1 IGNIS = 1 US/EUR cent.** Hard peg. A 5000 deterrence is $50.
* **Deterrence is a MULTIPLIER, and it is ADDITIVE — not the total.** "A $50 function" means its
  deterrence is 5000; the op still pays its ordinary compute on top. **`usage` = 1 is the neutral
  element**: an op with "no deterrence" still pays its full computation, it just carries no premium.
* **Every price is denominated in DOLLARS** and converted to STOA at the oracle price. When a real
  oracle replaces the $0.10 peg the STOA *amount* moves but the *value* the user pays does not.
  Never hard-code a STOA quantity.
* **All prices in this document are FULL prices.** Discounts apply on top: **IGNIS up to 49%**
  (Elite tiers), **STOA up to 24.5%** (exactly half the IGNIS discount).
* **Non-discountable exceptions**, taxed in full and flagged explicitly in code: **PYTHIA** tolls,
  **StoicTag** registration, and some legs of the asymmetric-liquidity-addition path.

## The one deliberate exception to the dollar rule

`CODEX::UC_StoicTagStoaFee` = **1 STOA per glyph**, fixed in STOA units, non-discountable
(owner, 2026-09-07). A glyph costs one STOA whatever the oracle says. This is intentional —
do not "correct" it to derive from IG\|DETER.

---

# 2. Where a price lives

Four constant maps, all in `1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact`.
**A price is retuned there and nowhere else.** As of 2026-09-07 the DALOS usage-price tiers no
longer carry an independent value (owner: *"we run no more table values, but constants for
determining prices now"*).

> **CORRECTED 2026-09-17.** This used to say **"no live pricing path reads a database table"**, and
> that sentence is false as written. **Seven live core reads of `UR_UsagePrice` remain** on pricing
> paths — `04_BRD.pact:408` (`"blue"`), `11_VST.pact` ×4 (`"dptf"`/`"dpmf"`), `20_MTX-SWP.pact:1048-49`
> (`"dptf"`+`"swp"`) — plus the INFO previews that mirror them.
>
> **The single-source property still holds**, which is why this is a wording fix and not a defect:
> `REPL/Stage_01/[4.0]_Sovereign-Executor.repl:255-260` re-seeds those keys from
> `IGNIS::UC_StoaPrice`, i.e. **from `IG|DETER`**, explicitly *"not hand-set: one source of truth"*.
> Verified by execution: `UR_UsagePrice "blue"`, `UC_StoaPrice "branding-blue"` and
> `URCi_UpgradeBranding 1` all return **250.0**.
>
> **What the old wording hid is that propagation is TWO steps, not one**: constant → deploy-time
> seeding → table → read. Retuning `IG|DETER` on a live chain does not move these seven prices until
> the seeding is re-run. A sentence saying the table is out of the path implies one step, and an
> operator who believed it would retune the constant and see no change.
>
> *(A caution from finding this: the executor ALSO sets these keys to hand-written literals at
> `:228-236` — `"blue" 0.025` — and those lines are superseded twenty lines later. Reading only the
> first block suggests the constant is ignored and the price is 10,000x wrong. It is not. The
> measurement above is what settled it.)*

| map | holds | keys |
|---|---|---:|
| IG\|DETER | per-op deterrence — the business decision | 54 |
| IG\|COMPONENTS | per-op computed work cost, keyed `ENTITY\|FN` — GENERATED, calibrated to measured gas | ~394 |
| IG\|WEIGHTS | the primitives components are computed from | 14 |
| IG\|LEGS | per-write and per-item unit costs charged inside `XI_`/`XB_` writers | 22 |

**IG\|WEIGHTS** (the cost model's primitives, calibrated against measured gas in substage 6):

```
tx 1 · ins 3 · upd-per-4f 1 · xcall 2
writes   w-s 1 · w-m 2 · w-l 3 · w-xl 5
reads    r-s 1 · r-m 2 · r-l 5 · r-xl 9
wipe-nonce 5 · frag-nonce 100
```

Calibration overturned three of four modelled parameters: reads became 1/2/5/9 (from 1/1/2/3),
updates `ceil(÷4)` (from `ceil(÷2)`), and the wipe ceiling 1000 for DPOF / 500 for DPDC (from 120).
Only the write multipliers survived unchanged. Collectible wipes measured 2.3x heavier than
ortofungible (952.4 vs 405.6 gas/nonce).

**IG\|LEGS** — named internal write legs plus the generic per-item unit tiers:

```
tracker-write-tf/of/collectable 3 · tracker-zero-tf 3 · ben-total-tf 5
ben-nonce-total-sf/nf 3 · ank-sync-count-tf 5 · ank-sync-count-collectable 5
stake-anchor-refresh 3 · special-tf-link 5 · special-of-link 5
vst-link-role-toggle-tf 4 · vst-link-role-toggle-of 5 · lp-mint 2
UNIT TIERS: tier-smallest 1 · tier-small 2 · tier-medium 3 · tier-big 4
            tier-biggest 5 · tier-branding 100 · tier-token-issue 500
```

The unit tiers are the pre-rehaul DALOS table values lifted verbatim, so the move changed no
price. They are the per-ITEM unit fed to scaling formulas (per nonce, per amount, per fragment,
per transfer-size band) — **not** per-op prices.

> **The distinction that matters most.** A legacy tier read that is MULTIPLIED BY A COUNT is a
> **unit**, not a price. Migrating such a site to `deter + components` replaces a unit with a
> whole-op price and then multiplies it by the item count — a compounding error far worse than the
> flat tier. Four ops were caught at the edge of exactly this mistake (DPOF move, both Repurpose
> families, UpdateNonces). **Before migrating any tier read, check whether it is multiplied.**

---

# 3. Deterrence — the full table

`IG|DETER`, 54 keys. Dollar value = ignis ÷ 100.

### Generic tiers

| key | ignis | $ | meaning |
|---|---:|---:|---|
| usage | 1 | $0.01 | ordinary operation — the neutral element, no premium |
| setup | 5 | $0.05 | config / property change |
| auth | 10 | $0.10 | authority change (ownership, guard rotation) |
| fee | 25 | $0.25 | fee-parameter change |
| small | 50 | $0.50 | small deterrent |
| token-account | 50 | $0.50 | token-account creation |

### Asset issuance (these also carry a STOA leg — see §4)

| key | ignis | $ | applies to |
|---|---:|---:|---|
| issue-tf | 1000 | $10 | DPTF true fungible |
| issue-of | 1000 | $10 | DPOF ortofungible |
| issue-sft | 2000 | $20 | DPSF collection |
| issue-nft | 2500 | $25 | DPNF collection |
| issue-ats-pair | 4000 | $40 | ATS autostake pair |
| issue-swp-pair | 5000 | $50 | SWP liquidity pool |
| issue-shareholder | 10000 | $100 | DPSF equity / company |
| issue-dsa-vault | 5000 | $50 | DSA delegation vault |
| issue-dsa-agency | 2000 | $20 | DSA agency |

### AQP / scoring

| key | ignis | $ | | key | ignis | $ |
|---|---:|---:|---|---|---:|---:|
| issue-pool | 1000 | $10 | | add-score | 200 | $2 |
| issue-fvt | 1000 | $10 | | revoke-score | 250 | $2.50 |
| issue-score | 1000 | $10 | | add-score-entity | 500 | $5 |
| issue-triplet | 500 | $5 | | add-reward-link | 500 | $5 |
| issue-score-model | 500 | $5 | | aqp-inject | 500 | $5 |
| issue-multiplet | 500 | $5 | | aqp-collect | 500 | $5 |
| combine-triplet | 100 | $1 | | unstale | 100 | $1 |
| anchor | 500 | $5 | | sync-anchors | 50 | $0.50 |
| revoke-anchor | 100 | $1 | | pool-stake-toggle | 50 | $0.50 |
| revoke-boost | 500 | $5 | | fvt-split-setup | 100 | $1 |
| recompute-capture | 300 | $3 | | fvt-link-toggle | 50 | $0.50 |

### Everything else

| key | ignis | $ | note |
|---|---:|---:|---|
| fee-unlock | 5000 | $50 | flat per unlock — replaced the escalating ladder; also $50 STOA |
| pythia-deploy | 5000 | $50 | STOA only — PYTHIA carries NO ignis cost. Non-discountable |
| pythia-rename | 1000 | $10 | STOA only, non-discountable |
| branding-blue | 2500 | $25 | STOA only, **per month** |
| acct-smart | 1000 | $10 | STOA only, behind the account-creation switch |
| acct-standard | 500 | $5 | STOA only, behind the account-creation switch |
| define-set | 500 | $5 | defining a collectable Set — NOT an issuance, no STOA leg |
| vst-link | 250 | $2.50 | VST link creation — the DPTF/DPOF it triggers is taxed on its own |
| ats-secondary | 250 | $2.50 | add/remove an ATS secondary — a link, not an issuance |
| lp-churn | 1000 | $10 | liquidity churn |
| fee-withdraw | 100 | $1 | **deter-only — the one op that charges NO component cost** |
| frag-enable | 100 | $1 | nonce-fragmentation gate |
| royalty-fuel | 500 | $5 | |
| royalty-dispose | 400 | $4 | |
| set-oracle-auth | 300 | $3 | |
| set-agency-fee | 300 | $3 | |
| oracle-write | 200 | $2 | |

---

# 4. The STOA rule — issuance only

```
STOA = dollars(deter) / stoa_price      ;; UC_StoaPrice — at the $0.10 peg, deter / 10
```

| op | deter | $ | STOA @ $0.10 |
|---|---:|---:|---:|
| DPTF C_Issue · DPOF C_Issue | 1000 | $10 | 100 |
| DPSF C_Issue | 2000 | $20 | 200 |
| DPNF C_Issue | 2500 | $25 | 250 |
| ATS C_Issue | 4000 | $40 | 400 |
| SWP C_IssueStable / Standard / Weighted (+ the 3 defpact pool variants) | 5000 | $50 | 500 |
| DPSF C_IssueCompany | 10000 + 2000 | $120 | 1200 |
| AQP pool / FVT / score issue | 1000 | $10 | 100 |
| AQP anchor issue (x2 when acnoi) | 500 | $5 | 50 |
| Account deploy — standard / smart | 500 / 1000 | $5 / $10 | 50 / 100 |
| Branding blue flag, **per month** | 2500 | $25 | 250 |
| Fee unlock (DPTF / ATS / SWP) | 5000 | $50 | 500 |
| PYTHIA deploy / rename (non-discountable) | 5000 / 1000 | $50 / $10 | 500 / 100 |

Everything derives from `IG|DETER` through `UC_StoaPrice`. **No STOA price is a hardcoded amount**
— retune the dollar value in IG\|DETER and every consumer follows.

**Account-creation STOA sits behind its own switch** (`DALOS::UR_AccountCreationStoa`, admin
`A_ToggleAccountCreationStoa` + Talos wrapper), independent of the global STOA switch, so the
global can be on while onboarding stays free. **Default OFF.**

Modules that charge **nothing**: BRD (beyond branding), CODEX (beyond StoicTag), DEMIPAD, DPDC.

---

# 5. Architecture

## `URCi_` — one cost definition, two callers

Every cost-emitting op has a `URCi_*` reader: pure, read-only, **no `enforce`**, returns the cost
cumulator. It is called **inside the execution path for billing AND served to the UI for preview**,
so the two cannot drift. This is the Option-A decision of 2026-08-27 that introduced the prefix.

* **Leaf `URCi`** — one per cost-emitting `XE_`/`XI_`; the writer returns it after its write.
* **Composer `URCi`** — one per `C_`/`CC_`/`A_`; concatenates leaf `URCi`s into the op's total.
  This is what the INFO function calls.

**Placement rule:** a `URCi` lives in the **same module as the function it prices**, never in a
shared cost module. An atomic leaf cost must not cross a module boundary. If a module gets too
big, split the module — do not exile its cost functions.

**INFO layer, re-measured 2026-09-17** (the figures below replace *"345 of 365 … 14 free … 4 data
views. 395 of 401 Talos client ops"*, which was a correct census on 2026-09-06 and has been
superseded by the round's own work — and whose sub-counts summed to 363, not the 365 it quoted):

| | measured today | how |
|---|---:|---|
| `ClientInfo`-returning previews declared | **423** | `_info_measured.py` |
| …client-facing (excluding INFO-internal helpers) | **414** | " |
| …**measured** by a cost proof in a running suite | **414** | " |
| …client-facing and never named by any test | **0** | " |
| previews that wrap a `URCi_` reader | **346** | independent count, comments stripped |
| Talos client entrypoints | **452** | independent count |

The old *"395 of 401"* pairs a **preview** count with an **operation** count under one label; the
Talos client surface is 452, so the two numbers were never the same population. `_info_measured.py`
itself reported `401 of 401` until 2026-09-17, when it was found to be scanning three hardcoded
files — see DEFECT-LEDGER §8.24.

> **To decide whether an op charges, follow the Talos wrapper's `IGNIS::C_Collect` argument —
> never the core `C_`'s return type.** A core `C_` returning a `string` says nothing; the cumulator
> comes from its `URCi_` at the Talos hop. Reading it wrong produced a false "CODEX is gasless"
> report that survived two rounds.

## Hydra — parallel wipe

`URH_*` dirty-read preflight → `Cp_`/`CCp_` order-independent retryable slices fired in parallel →
optional `C_`/`CC_` finalize. Contrast `defpact`, which is sequential. Slices are disjoint by
construction, the frozen target cannot move nonces mid-campaign, and a replayed slice reverts (a
wiped nonce is decommissioned to supply -1.0, failing debit validation) — no job state, the live
table is the completion ledger.

---

# 6. Status — 2026-09-07

| phase | state |
|---|---|
| **P1** foundation (the four constant maps + helpers) | **done** |
| **P2** account-creation STOA switch | **done** |
| **P3** issue functions, IGNIS + dollar-pegged STOA | **done** |
| **P4** fee-unlock flat $50 + $50 | **done** |
| **P5** migrate ~200 `URCi_` readers off legacy tiers | **done** — zero deterrence-only readers, zero legacy tier calls on a client path |
| **P6** retire dead cumulator constructors | **done in practice** — the 11 surviving `UDC_<tier>Cumulator` refs are all in `00_DPMF.pact`, dead code that is out of scope |
| **P7** REPL price assertions (acceptance gate) | **done** — 73 assertions in `[6.1]_Cumulator.repl` plus 8 full-module sweeps (DPTF, ATS, DPDC, DPOF, SWP, SCORE/RPS, AQP, IG\|LEGS) |
| **P8** the documentation price list | **done** — **471** Talos client functions priced, 0 unresolved. (2026-09-17: was published as **431** — the generator's headline summed exact+floor+exempt and silently dropped the 11 STOA-only rows, which ARE priced client functions, billed in STOA rather than IGNIS. `_pricesync --check` requires this prose to quote the generator's total, so the gate ENFORCED the undercount and would have gone red on anyone correcting it.) 5 entrypoints carry no row: 3 admin ops (free by rule) and 2 shape-B wrappers that bill through their own `URCi_` reader. All 5 are listed in the sheet's `UNPRICED` section (2026-09-15: they used to be dropped silently) |

**Beyond the original plan** (owner decisions taken after it was written): the dollar rule for all
STOA; the constants-only conversion (65 table reads lifted); the `define-set` / `ats-secondary` /
`fee-withdraw` / branding / PYTHIA / CODEX tiers; and real-cost migrations for ATSU recovery
(10 -> 130) and DPTF Mint/Burn ($0.07 -> $0.87, $0.02 -> $0.72).

## What is open

**503** Talos client functions carry a price; **18** carry no row
*(2026-12-23, V80: eight AQP-FVT entrypoints and the MTX inject defpact starter were DELETED with the deb-staleness subsystem, and two allocation entrypoints added -- so the census falls by seven. The deleted set is `CC_Inject` (which became the short `C_Inject`), `C_InjectCurrent`, `CC_InjectFinalize`, `CCp_InjectFixChunk`, `CCp_UnstaleAll`, `Cp_FvtFixSlice`, `C_UnstaleMyScores`, `C_LatchStreamEligible` and `MTX-AQP|2|CC_Inject`; the added pair is `AQP-SCR|C_SetDebSlot` / `AQP-SCR|C_SetBoostSlot`. The whole `"unstale"` deterrence category went with them. Then
**TS02-C4** added nine: the eight `ELITE|C_*` orchestrated true-fungible ops that can change an
account's Elite-Auryn TOTAL, plus `ELITE|C_ResettleScores`. The eight quote the SAME figures as
their generic TS01-C1 twins -- they are the same operation, transplanted shell and all, with a
bounded score-resettle appended -- and `ELITE|C_ResettleScores` is deliberately FREE, the second
such op in the tree after `PYTHIA|C_Link`, for the reason given in its `@doc`: it is bounded
rather than cheap, and the usual caller is the account repairing its own state.)*, and the sheet now says which:
*(2026-12-21, +11: the `AQP-STAKE|C_*` SHORT twins -- three reassigns and the eight
stake/unstakes. They add no PRICE -- each quotes the
same figure through the same `URCi_` as its `AQP-POOL|CC_` sibling, because IGNIS is a protocol
price for an OPERATION and the operation is identical; the twins differ only in building their
settle bundles from an index instead of a scan, which is ~80,000 gas cheaper. **The gas station
pays the difference, not the user.** They are counted here because the generator counts Talos
client FUNCTIONS, and there are now eleven more of them. The stake half measured SHORT 54,642
against LONG 94,598 -- a 42% gas cut at an identical IGNIS price.)*
*(2026-12-04, +1: `AQP-FVT|C_IssueScoreFromLatchedTemplate`, which builds the score entity a
latched farm admits -- triplet or single, with its boost wiring -- in ONE transaction. Its price
is not a picked number: the function composes AQP-SCORE's issuance primitives and returns a
SINGLE cumulator that is the SUM of theirs, via `UDC_ConcatenateOutputCumulators`, so what it
charges is exactly what the same work costs through the separate doors and the only thing the
fusion saves is gas, not IGNIS. Owner, 2026-12-04: *"a single ignis collect event that is the
sum of all ignis cumulators of the transactions it is making."*)*
*(2026-11-26, the pending queue's two EXITS: +2 — `AQP-FVT|C_RejectScoreEntity` (the farm owner
declines) and `AQP-FVT|C_WithdrawScoreEntity` (the registrant takes the offer back). Both are
**7.0 components on deter `usage` (1.0)**, the cheapest pair in the farm family, and both numbers
are positioned rather than picked. COMPONENTS: each is one `XE_DropPending` — a single blanking
write, no membership write, no counter bump, no scan — which is structurally `C_RotateOwnership`
(7.0) and is `C_ClearFarmTemplate` (9.0) minus the two derived membership reads its defcap does
and a rejection does not. DETERRENCE: they DELETE a row, and `add-score-entity` (500) was already
paid once by the registrant at `C_RegisterScoreEntity`; charging it again to clear what that
bought would price the tidy-up at a fifth of the registration and bill it to the party who never
asked for the row. Precedent for a clearing op on `usage`: `AQP-POOL|C_FinalizeVacate`,
`ATS|C_Cull`. The two are EQUAL to each other because they do identical work and differ only in
which party is entitled — a cheaper exit would be the one callers reach for regardless.)*
*(2026-11-25, farm templates: +5 — `AQP-FVT|C_RecomputeMemberCounts`, `C_LatchFarmTemplate`,
`C_ClearFarmTemplate`, `C_RegisterScoreEntity` and `C_AdmitScoreEntity`. The latch/clear pair
bills `fvt-split-setup`, register/admit bill `add-score-entity` — the SAME deter as the
owner's own `C_AddScoreEntity`, because they are the same outcome reached by a different
party and pricing them apart would charge two rates for one admission. The recompute gets a
new `recompute-counts` deter at 150, half its DSA twin `recompute-capture`, because it is one
scan and two integers rather than a quintessence re-derivation across a triplet.)*
*(2026-10-25, V14 round: +2 — `AQP-SCR|C_LockScoreDrift` and `AQP-FVT|C_LatchStreamEligible`,
the drift-lock / stream-eligible latches.)*
*(2026-10-30: +2 — the eviction surface became THREE shapes on an owner ruling, so the quartet
below is now a sextet: `CC_/A_EvictSingleReward` joined it, and `CCp_/AAp_EvictRewards` were
renamed `…EvictMultiRewards`. All three price through the same per-leg component.)*
*(2026-10-29: +4 — the AQP-EVCT reward-eviction quartet. Two are floor-priced at the collect
component they drive; the gasless `AA_`/`AAp_` twins are exempt by the `A_`-prefix rule, which is
why the exempt count moved by two and the priced count by four.)*

*(2026-11-08: one row moved floor -> exact, and it moved because a COMMENT changed.
`AQP-POOL|C_AddScore` was published COMPLEX at `>= 243` because `SCALES` is run over
`billing_text`, which deliberately keeps `@doc` and comment prose so `charge()` can harvest
deter keys out of string literals -- and `SCALES` carries `per-nonce` as a LITERAL PHRASE.
The freeze-site comment in `C_AddScore` contained "per-nonce TABLE VALUES", so the prose, not
the code, was setting the classification. Rewriting that comment for the equity share-count
round dropped the phrase and the row became exact. CHECKED BEFORE ACCEPTING: `URCi_AddScore`
builds ONE cumulator from a single fixed `UC_IgnisPrice "AQP-POOL|C_AddScore" "add-score"`, with
no `length`, no `fold` and no item count anywhere in its charge, so `243` is the true price and
the old `>= 243` was the artefact. The tool's own comment warns that those two literal phrases
"can match prose"; this is that warning arriving. The lesson is not "avoid the word" -- it is
that a price classification driven by prose will move when prose moves, so a floor label on a
fixed charge should be confirmed against the cumulator rather than trusted.)*

```
238 exact  ·  200 floor  ·  2 STOA-only  ·  63 exempt  ·  5 unresolved  ·  18 unpriced
```

**NEW OP, 2026-12-14: `AQP-FVT|C_InjectCurrent`.** UNPRICED, taking the tally from 16 to 17, and it is
the SAME SHAPE as the four `AQP-POOL|C_Vacate*` rows below rather than a new kind of gap: the
wrapper ends on `XE_CollectIgnis patron (ref-FVT::XB_FvtInject …)`, so the generator finds no
core `C_`/`CC_` in the body to key a row on. **It is billed.** `XB_FvtInject` charges
`XE_FvtInjectCore` under the op-key `MTX-AQP|2|CC_Inject` — 11 components live, against 21 for
`AQP-FVT|CC_Inject` — and that is the correct price rather than a borrowed one: it is the
defpact terminal step's key, inject-only with no fix phase, which is exactly what this
entrypoint does. `INFO_AQP-FVT|InjectCurrent` quotes the same literal, so the preview and the exec
cannot disagree.

**IT DOES NOT GET ITS OWN KEY, AND THAT IS A DELIBERATE DEBT.** `UC_IgnisComponents` is
`(at op-key IG|COMPONENTS)` on a defconst and fails fast on an unknown op, so a key of its own
means redeploying IGNIS — a root module, a far deeper round than the four-module one this op
shipped in. The cost is that IGNIS history records `MTX-AQP|2|CC_Inject` for calls that went
through `AQP-FVT|C_InjectCurrent`. Fix it the next time IGNIS ships for its own reasons; do not ship
IGNIS for this.

**NEW OP, 2026-11-21: `AQP-SCR|A_MakeScoreCritical`.** UNPRICED, which takes the tally from 15
to 16. It binds a Score to the Unity Vesta Vault, and it is an ADMIN entrypoint -- free by the
owner rule that every `A_` is free, and it builds no cumulator at all, so there is nothing to
price rather than a price that was overlooked. It is the fourth of the three admin ops that line
284 counts; that sentence's "3 admin ops" is now 4, and the generator is what keeps the arithmetic
honest rather than this prose.

**NEW OP, 2026-10-12: `AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary`.** TF's counterpart to
the OF/collectable beneficiary reassigns, published COMPLEX/floor like its siblings — the TF phase
chain runs twice over the caller's `amount` with the asset pinned, same shape as
`URCi_ReassignOrtoStakeBeneficiary`. Its core flow (`CC_TrueFungibleStakeFlow`) was extracted into
`XI_TrueFungibleStakePhases` so the ordinary stake/unstake path and the reassign share one copy of
the phase chain, mirroring the `XI_OrtoStakePhases` extraction. That extraction moves
`CC_StakeTrueFungible`/`CC_UnstakeTrueFungible`'s published floor from `>= 20` to `>= 21` and
their deter-worksheet leg count from 19 to 2 (same shape `CC_CollectableStakeFlow` already shows
after its own extraction) — a reconstruction-depth artefact of the static sheet generator, not a
runtime billing change: `move-asset` is `true` on the ordinary path, so the real `OutputCumulator`
summed at execution is unchanged leg-for-leg from before the extraction.

**MOVED SHARPLY ON 2026-10-06, AND THE OLD NUMBERS WERE WRONG.** `COLLECTS` -- the regex deciding
whether a Talos wrapper collects anything -- matched `C_Collect`, which is the spelling the IGNIS
collectors had BEFORE they became `XE_Collect*` / `XB_Collect*`. Measured in the Talos layer: 378
`XE_Collect*` calls against 11 surviving `C_Collect`. **The check recognised 3% of the collection
in the tree and read the other 97% as "no collector here."**

Everything it then classified as *"free by design"* was asserted on that blind spot. Ten
operations were published as FREE that charge real IGNIS, the worst by a wide margin being
`AQP-DSA|C_DefineDelegationVault` at **5,011 IGNIS ($50.11)**; also `C_IssueMultipletFamily` 509,
`C_FuelRoyalty` 505, `C_BurnRoyalty` / `C_WithdrawRoyalty` 405, `C_RecomputeCapture` 321,
`C_SetOracleAuth` 310, `C_SetAgencyFee` 308, `C_OracleWrite` 222, `C_CombineTripletScoreModel` 116
-- plus the five VST link creators and `VST|C_Awake`, which are floor-priced from 128 to 1,338.

**`0 → 5 unresolved` is the honest direction.** The five are `C_MultiTransfer`, `C_TransferNonce`
and `C_TransferNonces`, all driven by `C_IgnisRoyaltyCollector`, whose cumulator comes from a
reader in another module and cannot be resolved statically. They were previously published as
*free*; they are not free, and `?` with a stated reason beats a confident zero.

**How it surfaced is worth keeping.** Nothing audited this. It came out of a refactor that changed
no billing at all: six set-definition wrappers were changed to bind their cumulator so they could
report the id they generated (StoicSyntax 2.16.2), and binding it moved them into the one narrow
slice -- cumulator bound, IGNIS legs, no STOA -- where the blind spot was reachable. The sheet
flipped them from `>= 544` to `0` and the gate went red. A latent error in a generated document is
found by perturbing it, not by reading it.

**11 → 15 on 2026-10-03, and the four are not new work — they are newly VISIBLE.**
`TS02-C3`'s four per-leg vacate entrypoints were named `AQP-POOL|XB_Vacate*`, and the sheet
reads the same `|C{1,2}p?_` filter the registry does, so an `XB_` name was invisible to it.
They are now `AQP-POOL|C_Vacate*` and the sheet can see them for the first time.

They are **billed** — each ends on `XE_CollectIgnis patron (ref-VCT::XB_Vacate* …)`, which is
shape A — so "unpriced" here means *no row in the generated sheet*, not *free*. The row arrives
when the registry picks the new names up, which is `_registrylive.py --record` then
`_registry.py --probe` after `Deploy/PureV2/28_deploy.pact` lands. Until then the figure is an
honest four-function gap rather than a silent one, which is the whole point of the prefix fix.

MOVED 2026-09-22, 185 exact → 183. Both rows are `C_RepurposeFragments` (the DPSF and DPNF
doors onto `DPDC-F::C_RepurposeCollectableFragments`), and they were published as an EXACT
$0.05 for an op that charges `((if son small else medium)/1000) × (1 + Σ fragment-amounts)` —
a price that scales with the request. Two separate defects had to line up to produce that:

* `_ignis_price_sheet.SCALES` decided "does this charge scale?" partly on the literal phrases
  `per-nonce` / `price-per-nonce`, and it runs over text that INCLUDES `@doc` prose. Its twin
  `DPDC-T::C_RepurposeCollectable` computes the identical shape and says "per-nonce construct
  priced" in its cost-preview doc; the fragments one says "per-fragment". One word, two price
  classes. Fixed by matching the STRUCTURE — `(dec (fold …))` — instead.
* both functions carried a DEAD pre-computation of the price, binding BOTH tier legs
  unconditionally where the live code charges one. The sheet summed them, so the floor read 5
  where it is 2 (SFT) or 3 (NFT). Removing the dead bindings corrected the legs.

Neither changed what any account is charged: the live price is built by the `URCi_` cumulator
and never moved. What moved is what the sheet SAYS, which is the thing an integrator quotes.

MOVED AGAIN 2026-09-21, 441 → 439. One cause, and it is the DPTF change repeated on its twin:
`DPOF::C_DeployAccount` was reclassified to `XBv_DeployAccount`, so both of its Talos doors lost
the core `C_` a row is keyed on. `DPOF|C_DeployAccount` moved exact → unpriced as a **shape-B**
entry naming its real reader `URCi_DeployAccount` (it still CHARGES); `DPOF|A_DeployAccount`
moved exempt → unpriced as an admin op. Nothing was repriced, and nothing became free.

MOVED 2026-09-21, 443 → 441 and 7 → 9 unpriced. Two causes, neither a repricing:

- **`00_DPMF` went to ARCHIVE MODE**, so its two `BrandingUsagePrimaryV2` client functions no
  longer exist. −2 from the total. Nothing became more or less expensive.
- **`DPTF::C_DeployAccount` was reclassified to `XB_DeployAccount`.** The Talos wrapper
  `DPTF|C_DeployAccount` still exists and still CHARGES; it simply has no core `C_` to key a row
  on, so it moved into UNPRICED as a **shape-B** entry naming its real reader,
  `URCi_DeployAccount`. +1 unpriced, −1 exact.

The second +1 is not from this change at all — it is a **latent defect this pass exposed**. The
sheet's shape-B detector grepped for a collector named `C_Collect*`, and that name has not
existed since 2026-09-20, when the IGNIS collectors were reclassified (`C_Collect` →
`XE_CollectIgnis`, `STOA|C_Collect*` → `XE_`/`XB_CollectStoa*`). The regex was not carried along.
Nothing failed loudly: shape-B wrappers stopped being RECOGNISED and fell through to the generic
*"no core client op reached from body"*, so the sheet silently stopped naming the `URCi_` reader
that holds their cost — for `DALOS|C_UpdateEliteAccount`, its `Squared` twin, and now
`DPTF|C_DeployAccount`. All three are informative again.

The lesson is the one this file already records about the 431 undercount, in a new form: **a
rename pass has to carry the TOOLS that grep for the old name.** The gate could not catch it
because the generator and its artefact agreed with each other — they were consistently wrong.

Of the 7: **5 are admin entrypoints** (`ORBR|A_Fuel`, `P|A_Add`, `P|A_AddIMP`, and — new on
2026-09-20 — `P|A_RemoveIMP` and `P|A_SetIMP`, the guard-chain revoke and replace) — IGNIS and
STOA free by owner rule, so there is nothing to price. The other **2 are billing shape B**
(`DALOS|C_UpdateEliteAccount` and its `Squared` twin): the Talos wrapper builds the cumulator from a
`URCi_` reader and collects it itself, so there is no core op for this sheet's row model to key on.
Their cost is knowable — the sheet names the authoritative reader instead of inventing a component
cost for it.

CORRECTED 2026-09-15. This block used to read *"Nothing on pricing. Every one of the 420 Talos
client functions now carries a price … complete and ready as the Chapter-2 input."* Two things were
wrong. The figures were **stale** — both generators had been dead since the tools move, so nothing
had re-derived them. And "every one" was never true: the generator kept a `skipped` counter that it
**incremented at two sites and printed nowhere**, so 18 live client entrypoints had no row while the
footer reported `0 unresolved`. Recovering them took four separate fixes — the `CLIENT` regex was
missing the optional `ENTITY|` prefix its sibling already had; `MODULE.fn` dot-notation calls were
invisible (`99_TS02-CPAD.pact` uses them, against the `::` convention); same-file Talos→Talos
delegation was not followed; and when it was, it only matched delegates wearing the *same* entity
prefix, so `DPSF|C_BulkTransfer` → `DPDC|C_BulkTransfer` still fell through while its DPNF twin
resolved.

The numbers above are re-derived from `IGNIS-PRICE-SHEET.md` by `REPL/tools/_pricesync.py --check`,
which is fatal in the gate — so this block cannot go stale again without something going red.

Two small judgement calls remain, neither blocking:
* `MTX-SWP::C_AddSleepingLiquidity` carries `tier-token-issue` 500 — the last legacy number
  under a new name. It is a leg inside a defpact that already carries `issue-swp-pair` 5000.
  Keep, or fold into components?
* `MTX-AQP|2|C_Inject` / `2|C_SweepRevokeAnchor` — odd double-piped Talos names; intentional
  defpact step marker, or a naming slip?

---

# 7. The sheet generator

`REPL/tools/_ignis_price_sheet.py` walks the Talos client surface and extracts the real cumulator legs.
**Every defect found in it made the published sheet disagree with a chain that was already
correct.** When a price looks wrong, suspect the sheet first.

The full-coverage pass (2026-09-09) took it from 82 unresolved rows to **0**, resolving 80 and
repricing 14, with **zero rows demoted**. The fixes, each a distinct blind spot:

| blind spot | what it hid |
|---|---|
| `@doc` prose not stripped (`\\.` cannot cross a newline, so no doc string ever closed — and the unmatched quote then stripped REAL CODE) | doc-mentioned functions charged to the wrong op; the mis-pairing looked like a deep "walk vs extractor" coupling problem |
| aliases read as module names (`ref-B|DPOF` is module `DPOF`) | every branding op |
| same-module delegation not followed (`C_WipeClean` -> `C_WipePure`) | thin alias ops |
| `defpact` bodies invisible (`defun_body` matched only `(defun`) | all 5 SWP liquidity adds + 3 pool issuances |
| `ENTITY\|` prefixes on client names (`MTX\|C_AddLiquidity`) | the same SWP family |
| cumulator constructors not followed cross-module (`IGNIS::UDC_BrandingCumulator`) | the 100-ignis branding charge, and the **flat $50 fee-unlock**, which published as 2 ignis |
| price helpers not followed (`UC_DeployPrice` -> `UR_Config` -> `UC_StoaPrice`) | the PYTHIA tolls |
| flat fees held as a `defconst`, not a map entry | `PYTHIA\|REVOKE-IGNIS-FEE` |
| a literal `0.0` cumulator counted as a price | **every SWP swap published as FREE** |
| no notion of a STOA-only or free-by-design op | 58 rows that read `?` when the honest answer was "no IGNIS charged" or "charges nothing" |

**Two rules the walk must keep.** Both were violated, caught by the invariant, and reverted:
1. **Depth stays 3**, escalating to 5 then 7 *only for a row that resolved to nothing*. Raising
   it globally crosses into SIBLING operations — `AQP-FVT|C_Collect` absorbed `deter:aqp-inject`
   500 and `DPTF|C_Mint`, floor 557 -> 1150.
2. **Same-module `C_*` is followed for ONE hop, from the op's own body.** Transitively it reaches
   neighbouring client ops — `DPDC-F|C_MergeFragments` absorbed `frag-enable` 100 and
   `C_MakeFragments`, floor 18 -> 152, though its code calls only `C_Transfer`.
   *One hop captures a delegation alias; more hops capture the neighbourhood.*

**Classification rules that make "no price" a real answer, not a gap.** Talos is the only place
IGNIS is collected, so a wrapper with no `C_Collect` charges nothing (free by design — the
gas-station-subsidised hydra slices). A core op returning `UC_EmptyOc` charges nothing
(`AQP-VCT::C_AbortVacate`). An op with a STOA leg and no IGNIS leg is STOA-only, not unresolved.

---

# 8. Verification rules — learned the hard way

* **Gate on `python3 REPL/tools/_gate.py` — or at minimum `ZALL.repl`, never `Z.repl`.**
  CORRECTED 2026-09-14. This rule previously said a green `Z.repl` "executes none of the assertions
  written to protect" pricing. That is **false**, and it was never checked: `Z.repl` →
  `Stage02_Tester.repl` runs `[6.1.9]_PRICE-SWEEP.repl` (64 assertions) and, through
  `[6.2]_AQP.repl`, `[6.2.16]_AQP-PRICE-SWEEP.repl` (42). **106 pricing assertions do run under
  `Z.repl`.** What it skips is `[6.1]_Cumulator.repl`'s **75**, commented out at
  `Stage01_Tester.repl:32`.
  The rule itself survives, and the skipped 75 are the ones that matter most: they are the
  **leg-level** assertions. On 2026-09-14 `[6.1]`'s `<<TX-IGC-008>>` was the only assertion in the
  entire suite that caught a VST preview leg-split — every total-level assertion agreed, because
  the total was unchanged. So: a quarter of the pricing assertions, including every leg-level one,
  are outside the fast path. State it that way; an overstated rule is one people stop believing.
  A clean full run is **6279 lines** ending "Load successful".
* **A green pipeline is not evidence a price is right.** A half-migrated `(if son …)` branch kept
  charging the legacy NFT price through many green runs. Only an assertion catches that.
* **Never use paren-depth scanning to define an edit region in Pact.** Use line-based boundaries
  (`^    \(defun `), which are monotonic and cannot overlap. **This has destroyed source twice** —
  once deleting 624 lines across four utility files, once duplicating 1,780,444 lines across 19
  files. Both were caught only by checking `git diff --stat` after the edit.
* **Assert an invariant the edit must preserve.** For an in-line substitution, the line count
  cannot change — that single assertion turns a silent catastrophe into a clean abort. For a
  re-pricing refactor, the invariant is "an already-priced row must not change value"; diffing the
  regenerated sheet at each step is what caught both rejected generator fixes before they shipped.
* **A missing IG\|COMPONENTS key is not evidence of a missing price.** Whole families bill through
  one shared reader (all ~20 `C_UpdateNonce*` price from `DPDC-N::URCi_UpdateNonceField`), and thin
  alias ops delegate to a priced op. 222 of 396 component keys are legitimately never read directly.
* **An alias is not a module name.** `(ref-B|DPOF:module{BrandingUsagePrimaryV2} DPOF)` binds alias
  `B|DPOF` to module `DPOF`. Also ANK -> AQP-ANK, AQP -> AQP-POOL, ORBR -> OUROBOROS,
  LEDGER -> PYTHIA, and every `B|*`/`P|*` form. Resolving the alias literally returns nothing and
  silently drops the hop.
* **Pact `@doc` quoting.** Never emit a bare `"` inside a `@doc` body; put trailing text INSIDE the
  closing quote; use `\` continuations for long docs. This class of error bit three times.
* **Derived fixture values survive a re-pricing; hardcoded ones do not.** The AQP fixtures compute
  `split-smart` as `(* 2.0 (UR_UsagePrice "smart"))` and auto-scaled through a 5000x change, while
  301 hardcoded `(coin.TRANSFER … 50.0)` caps had to be raised by hand.

---

# 9. Decision log

Owner rulings, in the order they were made. Where two entries conflict, the later one wins.

**2026-08-27 — Option A.** Leaves expose `URCi_`, the executor composes as today; INFO composers
concat the same leaf readers. Option B (billing through the composer) rejected as a top-to-bottom
rehaul. `URCi_` lives in its own module, never a shared cost module.

**2026-09-05 — the pricing spec.** True fungible $10, ortofungible $10, semifungible $20,
nonfungible $25, shareholder collection $100, ATS pair $40, SWP pool $50. All `A_` admin functions
exempt; `C_TransferDalosFuel` exempt. Per-table size buckets (Option A) for component granularity.
Talos hops excluded from cost, priced at 2 ignis. **Deterrence constants centralised in the IGNIS
module as `defconst`** — one place, not scattered. DPDC-MNG wipe mirrors DPOF's 5 ignis/nonce.

**2026-09-06 — corrections.** Deterrence is ADDITIVE, not the total. "Simple" means fixed logic
(the building blocks). Group the sheet by logical Talos entity. Anchors are a flat 500 for every
type. Fee-unlock is flat $50 + $50, replacing the escalating ladder. Nonce-field updates take one
uniform price. DPMF is dead code — leave it alone.

**2026-09-07 — the dollar rule and the last tiers.**
* An issuance op's STOA fee carries the **same dollar value as its deterrence**, at the oracle price.
* **"No more table values — constants for determining prices now."** All 65 legacy table reads
  lifted into IG\|LEGS at parity.
* **"No deterrence means 1x, as 1 is the neutral element of multiplication."**
* CODEX ops pay structural ignis at deterrence 1x. StoicTag stays 1 STOA/glyph, fixed in STOA.
* PYTHIA becomes dollar-denominated at $50 / $10 — the same amounts at today's peg.
* Blue-flag branding $25/month. Standard account $5, smart account $10.
* `define-set` 500 — a Set is not an issuance, only its ignis cost. `ats-secondary` 250 — a link,
  same deal as a VST link. `fee-withdraw` 100 flat, deterrence only.
* Score definitions, SWP Enable/Toggle ops: leave as priced. ATSU recovery/cull: ordinary usage.
  Vest/unvest: normal operation, no deterrence.
* DPTF Mint $0.07 -> $0.87 and Burn $0.02 -> $0.72 — approved after confirming `C_Burn`'s 71
  components are 11 cross-module calls plus 7 reads, not a modelling artifact.

**Sandbox note.** The Stoa sandbox `coin` tracks **current chain state, not genesis** — genesis
lacks all three `coin` functions Ouronet calls (`UC_MinimumGasPriceANU`, `URC_URV|ClaimableRewards`,
`UR_URV|UserSupply`), so on genesis Ouronet would not load. Beware
`0_Stoa/coin-contract/coin-live.pact`: despite the name it is BEHIND the sandbox copy and lacks
the whole bulk-transfer surface that `Stage00b_StoaBulkTests.repl` exercises 49 times.

**And it is behind on a SECURITY fix, which is worse than being behind on a feature (2026-09-15).**
`coin-live.pact:1491` — plus `coin-repl.pact`, `coin-stoa.pact`, `stoa-v1.pact`, `stoa-v2.pact` —
still carry the **pre-fix** UrStoa dust sweep:

```pact
(if (= (UR_URV|VaultUnclaimedCount) 1) (UR_URV|VaultSupply) (URC_AvailableRewards account))
```

The deployed form, in `00_StoaSandbox/coin.pact:1661` and `genesis/stoa-genesis-4.pact:1521`, adds
the conjunct that identifies the CALLER — `(and (= … 1) (> available 0.0))`. Genesis keeps the old
version commented out immediately above the new one, so the repair is legible there and nowhere else.

**What runs is correct; what is named "live" is not.** Treat every file in `0_Stoa/coin-contract/`
as a historical snapshot. `MODULE-INDEX.md` currently lists `coin-live.pact` as the source for
`coin`, which points a reader at the stale copy.

**Why this is called out here rather than filed as a coin defect.** The unguarded shape is exactly
what `STOAICO::URC_ClaimableRewards` and `AQP-RPS::URC_CollectClaimableRewards` both carried until
2026-09-15 (ledger `GS-06`, `GS-08`) — in AQP it was a **measured, working theft**: an account that
had fully exited took the whole vault while the rightful sole claimant received zero. Whether those
two were copied from a stale snapshot is not established and is not claimed. What IS established is
that a file named `coin-live.pact`, containing the pre-fix form of a function two modules went on to
reproduce incorrectly, is a hazard regardless of how it was used.
