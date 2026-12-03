# DEFECT LEDGER — the REPL testing round

> ### VERIFICATION STATUS — read before citing any figure from this file
>
> This ledger was **compiled from the project's own records** (74 dated memory notes, the running
> handoff, `IGNIS-PRICING.md`, and the `DEFECT`/`FINDING` annotations written beside the assertions
> that pin them). Compilation is not verification, and the two must not be confused in a published
> paper.
>
> **Independently re-verified against source as of 2026-09-14** — mechanism traced in the `.pact`
> files, not taken from the notes:
>
> | id | claim | outcome |
> |---|---|---|
> | **S-01** | STOAICO vault deadlock, open | **CONFIRMED**, then FIXED. Abort path traced `C_Mint → DPTF\|C>MINT → DPTF\|C>CREDIT → UEV_Amount → (enforce (> amount 0.0))`; all three exits confirmed to share `XI_CollectFor`; `A_Inject`'s `(= unclaimed-count 0)` barrier confirmed. |
> | **M-05** | `GOV\|MIGRATE` message inverted | **CONFIRMED**, then FIXED. `UR_GAP` true = pause active; the guard requires it true and said "offline". |
> | **W-07** | `UR_NonFungible` wrong column | **CONFIRMED**, then FIXED, and the whole codebase swept for the class (`REPL/tools/_colproj.py`) — 0 further instances, sweep mutation-tested against the known one. |
> | **W-08** | two launchpad price setters dead on arrival | **CONFIRMED**, then FIXED. Capability-guard-out-of-scope mechanism traced; both now verified by positive tests. |
> | **A-08** | NOSFERATU `A_Fix01` mis-tiled rung | **CONFIRMED**, then FIXED, and the class made permanent (`REPL/tools/_ladder.py`, gate-enforced, mutation-tested). |
> | §5 | "a green `Z.repl` executes none of the pricing assertions" | **REFUTED.** `Z.repl` runs 106 pricing assertions (`[6.1.9]` 64 + `[6.2.16]` 42); it skips `[6.1]`'s 75. The rule survives, its justification did not. CLAUDE.md and `IGNIS-PRICING.md` §8 corrected. |
>
> **FIXED-CLAIM SWEEP, 2026-09-14.** All **56 entries claiming `fixed`** were independently
> re-verified against current source by three parallel agents, split by class. Result:
> **56 FIX-CONFIRMED, 0 FIX-ABSENT, 0 FIX-PARTIAL, 0 CANNOT-DETERMINE.** Every claimed repair is
> physically present, and every named pin tag still exists in `REPL/` as a live `expect` rather
> than a comment. Two were additionally **mutation-tested**: reverting X-02's `ORBR|A_Fuel` to the
> pre-fix `SECURE`-only form makes `[admin-gate-terminal]` fire, and reverting A-08's rung to
> `Legendary 1 100` makes all three of `_ladder.py`'s rules fire.
>
> Three independent CLASS sweeps were also run to rule out partial fixes, all negative: single-
> argument `format` (exactly the 2 documented DPMF sites), 3-or-more-argument `or`/`and` (0), and
> the `UC_RemoveItem` sentinel-drop shape (0 beyond A-01).
>
> **A false `fixed` is the most damaging error this document can contain** — worse than an
> unverified `open`, because it asserts a repair that may not exist. That is why this sweep was
> run before the `open` backlog was revisited.
>
> **Not yet independently verified:** the remaining entries, and in particular the **open** count.
> That count is the figure an external auditor will press hardest on, and this round has already
> produced one cautionary example: a "78 unreached `UEV_` guards" worklist carried across two
> sessions turned out to be an artefact of reading a static call-graph tool's answer to a question
> it does not answer (it cannot resolve 89 modref call sites). The tool that owns guard coverage,
> `_enforce_coverage.py`, reports **LIVE unpinned = 0**. Treat every count here as a claim with a
> named source, not as a measurement, until it has a row in the table above.
>
> §5 (internal contradictions) is the most immediately useful section for the paper: it is the list
> of places where two project documents disagree, and a paper cannot ship with both.

**What this is.** A deduplicated register of every genuine defect that the Ouronet REPL
verification round found in the Pact contract source, with the mechanism, the instrument that
surfaced it, the reason it had survived, its current status, and the assertion tag that pins it.
It is source material for the audit paper; it is not a change log and not a test inventory.

**Scope.** "The round" is the REPL-driven verification programme: the `#76` IGNIS/STOA pricing
rehaul (2026-09-05 → 09-09), the coverage gates G1–G6 and the static tool suite under `REPL/_*.py`
(2026-09-09 → 09-13), and the `INFO_` preview-versus-charge measurement phase (2026-09-14). A small
number of earlier REPL-found defects (2026-07 → 2026-09-04) are included and dated, because they
were found by the same method. The six per-module **audit rounds** (ATS, SWP, DALOS, DPDC, AQP,
DEMIPAD — Aug 2026, agent code-reading) are a **different corpus and a different method**, and are
summarised separately in §4 so the two are never conflated.

**How it was compiled.**
1. The ~74 dated notes in `OuronetInformational/memories/`, including the two long handoffs
   (`2026-09-11-HANDOFF-next-steps.md`, `2026-09-14-HANDOFF-START-HERE.md`) and the 14-part running
   status `2026-09-14-NIGHT-RUN-STATUS.md`.
2. `OuronetInformational/IGNIS-PRICING/IGNIS-PRICING.md` **and** `DECISION-LOG-DETAILED.md` — the
   latter is where almost every concrete pricing defect is actually recorded.
3. The in-place annotations in the REPL suite
   (`grep -rn "DEFECT\|FINDING\|WAS A FINDING\|REGRESSION" REPL/ --include=*.repl`, ~166 hits).
   These are usually the most precise statement of a defect, because they sit beside the assertion
   that proves it.
4. **Independent re-verification against the Pact source.** Every entry whose status is `fixed` or
   `open` was checked by reading the current `.pact` file, and the static tools were re-run fresh
   rather than quoted from the notes. Where the notes and the source disagree, the source wins and
   the disagreement is listed in §5. Four claims carried in the notes were **falsified** this way
   and are recorded in §3 rather than the ledger.

**Status vocabulary.**

| status | meaning |
|---|---|
| **fixed** | repaired in source, with a regression assertion that fails if it returns |
| **open** | real, unrepaired; pinned as-behaves so the assertion flips when it is fixed |
| **owner** | real, unrepaired, and the repair is a product/pricing decision rather than a correction |
| **accepted** | deliberate behaviour, proven by measurement rather than assumed, pinned so it cannot drift |

Tags in `<<…>>` are assertion identifiers; `grep -rn "<<TAG>>" REPL/` locates the proof.

---

# 1. Contract defects

## 1.1 Pricing and billing

The largest class, and the one the round's own method was designed for. It splits into three
sub-classes that were found by three different instruments.

### 1.1a Preview-versus-charge defects — found by measurement (2026-09-14)

The owner's specification — *"`INFO_X.ignis-need` must equal the IGNIS actually collected when
`C_X` runs"* — is the only one of three candidate specs with an independent oracle. The other two
were tried and fail: `== <hardcoded>` had **already gone stale silently** (four AQP anchor costs
pinned at 1000.0 while the real price moved to a computed 574.0, and nothing caught it), and
`== URCi_X` is **tautological**, because the preview is literally built from that reader. Every
entry here was found by capturing the patron's balance, running the real op through Talos,
differencing, and comparing to the quote read beforehand.

| # | preview / op | module | mechanism | status | pin |
|---|---|---|---|---|---|
| **P-01** | `INFO_EQUITY\|IssueCompany` | `01_INFO-TWO.pact` | Returned `OI|UDC_NoStoaCosts` — a **literal zero**, rendered to the client as "Operation is free of native Stoa" — for an op that charges **918 STOA**. The charge has two legs: the Talos wrapper's `UC_StoaPrice "issue-shareholder"` (1000 raw) **and a nested `STOA|C_Collect` inside `DPDC-I::C_IssueDigitalCollection`** (200 raw), × the 0.765 patron discount. The first repair found only one leg and quoted 765. | fixed | `<<EQ-I1>>` |
| **P-02** | `INFO_SWP\|ToggleFeeLock` | `15_SWP.pact`, `02_INFO-ONE+.pact` | Same literal zero. `XI_ToggleFeeLock` returns `[0.0 0.0]` on LOCK and `UC_FeeUnlockPrice` on UNLOCK, then `STOA|C_Collect`s it — **432.5 STOA** on the unlock direction. | fixed | `<<SWP-I1>>` |
| **P-03** | `INFO_ATS\|ToggleParameterLock` | `08_ATS.pact`, `02_INFO-ONE+.pact` | Identical shape, **500 STOA** on unlock. The third sibling, `DPTF::C_ToggleFeeLock`, had already been given a read-only `URCi_ToggleFeeLockStoa` twin; SWP and ATS never were. | fixed | `<<ATS-I2>>` |
| **P-04** | `INFO_VST\|Create{Frozen,Reservation,Vesting,Sleeping,Hibernating}Link` (×5) | `11_VST.pact`, `02_INFO-ONE+.pact` | All five returned `NoStoaCosts`; all five charge **76.5 STOA** through `(ref-IGNIS::STOA|C_Collect patron stoa-costs)` inside `XI_CreateSpecial{True,Orto}FungibleLink`. | fixed | `<<VST-I1>>` |
| **P-05** | `INFO_AQP-FVT\|Inject`, `InjectStream`, `InjectFinalize`, `MTX\|2Inject` (×4) | `04_RPS.pact` | A **missing leg**, not a zero. The preview quoted `URCi_Inject` — the gas leg only — but `XI_FvtInjectCore` phase 1 is `(TFT::C_Transfer reward-dptf-id patron AQP|SC_NAME amount true)`, a custody transfer carrying its own cumulator. Measured 276.13 quoted vs **276.66** charged, short by exactly 0.53. Fixed by adding `RPS::URCi_InjectFull`. All four members verified separately — `InjectStream` routes through `XIv_FvtAddStream`, a different code path with the same shape. | fixed | `<<TX-INFO-GT-INJECT>>` |
| **P-06** | `INFO_SWP\|Issue{Stable,Standard,Weighted}` (×3) | `16_SWPI.pact` | **Wrong source constant.** Two issuance paths price STOA differently: single-tx `SWP\|C_IssueStandard → SWPI::C_Issue → UC_StoaPrice "issue-swp-pair"` = **500**; defpact `SWP\|C_IssueStandardPool → MTX-SWP → (+ UsagePrice "dptf" "swp")` = **600**. All six previews quoted the second, so the three single-tx ones **over-quoted by 100 STOA**. | fixed | `<<SWP-ISSUE-INFO>>`, `<<SWP-I26>>`, `<<SWP-I27>>` |
| **P-07** | `SNAKES.INFO_Acquire`, `CUSTODIANS.INFO_Acquire` (×2) | `2_CITIZEN/7_Launchpad/` | `URCi_Acquire` is documented as "the Sigma of the two Talos ops" and summed exactly two legs. The second Talos op, `DPDC\|C_MultiTransfer`, runs `C_IgnisRoyaltyCollector patron sender …` **before** its own collect, paying the collection creator **out of the patron**. Measured 89.002 vs **89.004** on a 2-share buy. The gap is 0.1% here only because this fixture's royalty is small — it is a **missing term**, which grows with the royalty, not an imprecision. | fixed | `launchpad-groundtruth.repl` |
| **P-08** | `URCi_DefineHybridSet` (DPSF + DPNF) | `08_DPDC-S.pact` | Delegated to `URCi_DefinePrimordialSet`, whose `@doc` asserted an "identical cost shape". The shape is identical; the **price is not** — `02_IGNIS.pact` charges 43.0 for primordial and composite but **45.0 for hybrid**, and `C_DefineHybridSet` bills its own key. Every hybrid set-class definition was under-quoted by 2.0 raw IGNIS on **both** fungibility sides. | fixed | `<<DPDC-S-I27>>`, `<<DPDC-S-I33>>` |
| **P-09** | `URCi_RemoveLiquidity` | `18_SWPLC.pact` | The preview's flat leg read `UC_IgnisPrice "SWP|C_RemoveLiquidity" "lp-churn"` = **1029.0** (1000 deterrent + a 29.0 component) while the exec's `ico-flat` read the bare `UC_IgnisDeter "lp-churn"` = **1000.0**. The deeper fact the disagreement exposed: all five ADD ops bill deterrent **plus** component on both sides, and the `"SWP|C_RemoveLiquidity" : 29.0` row sat in the components table **billed by nothing at all**. | fixed — owner ruled the **exec** moves up, so removal now carries its component (+29.0 raw / +15.37 net) | `<<SWP-I25>>`, `<<SWP-I25b>>` |
| **P-10** | `VST::URCi_CreateSpecial*FungibleLink` — seven previews, one reader pair | `11_VST.pact` | The only case where **both sides were wrong, in opposite directions**, which is why it was escalated rather than repaired. The preview added a `vst-link` deterrence of 279.0 raw (~$2.50) that `XI_CreateSpecial*FungibleLink` **never charged** — so the exec had been under-collecting a designed-in fee on **every special link ever created** (a revenue bug, not a quoting one) — while the preview also modelled the transfer-role toggle as a hand-made 4.0 leg against the exec's real 59.0. Measured 719.74 quoted vs 601.02 charged. | fixed after an owner ruling; both sides now read two shared module-only readers | `<<VST-I1>>`, `<<VST-I1c>>`, `<<SWP-I8>>`, `<<SWP-I9>>`, leg shape at `<<TX-IGC-008>>` |
| **P-11** | `SWPI::URCi_Issue` | `16_SWPI.pact` | Under-previewed pool issuance by **47 IGNIS**. *The sources do not preserve a leg-level breakdown, so the mechanism below leg-count granularity cannot be established from them.* | fixed (commit `8e3d4ab`) | — |
| **P-12** | `INFO_SWP\|Add*Liquidity` — the asymmetry tax | `18_SWPLC.pact`, `02_INFO-ONE+.pact` | **Not a missing leg, and that is the finding.** A balance delta reads 1118.83 quoted vs 1318.83 charged. The 200.0 is the Asymmetric-Liquidity TAX, which moves as **principal** through the CLAD's `mt-amt` (`[GAS DLK OURO DWK]` / `[200.0 10.0 10.0 10.0]`) via `XI_AddLiqSendAndMint`, never through an `OutputCumulator`. The gas quote was correct **and incomplete**: nothing in `ClientInfo` surfaced the 200, so a client funding exactly `ignis-need` ran out of IGNIS. | fixed by **declaring** it in `pre-text` (folding it into `ignis-need` would re-discount an undiscounted tax); five new per-variant `URCi_Add*LiquidityClad` readers single-source it, because the two CLAD collection flags differ per variant | `<<SWP-I14>>`, `<<SWP-I22>>`, `<<SWP-I34>>`, `<<SWP-I23>>` |
| **P-13** | Branding-upgrade STOA collection | `02_DPDC.pact:1905`, `18_SWPLC.pact:1001`, `05_DPTF.pact:2854`, `06_DPOF.pact:2891`, `08_ATS.pact:2938`, `15_SWP.pact:2063` | Every other STOA site calls `STOA|C_Collect`, which derives its `trigger` from `(URC_IsNativeGasZero)`. These call `STOA|C_CollectWT … false` with a **hardcoded literal**, and `trigger=false` is the "collect anyway" arm — so branding upgrades charge STOA **even when native gas is switched off chain-wide**. | **fixed 2026-09-15** — see §1.1d | `<<DPDC-I41>>`, `<<SWP-I29>>` |
| **P-14** | 22 `URCi_` cost readers across AQP-SCORE / RPS / AQP-DSA | `02_SCORE.pact` (9), `04_RPS.pact` (12), `06_DSA.pact` (1+) | Every one reaches a **hard `read`** of the owner konto (`UR_SCR|ScoreOwnerKonto`, `UR_FVT|OwnerKonto`), so a **cost preview cannot price an operation until the entity already exists** — it aborts with `No value found in table … for key: SCR-x`, naming neither the preview nor the missing entity. A UI cannot render "unknown score" gracefully. The ANK group previews happily on the same placeholder ids, which is what makes this a defect and not the convention. | **fixed 2026-09-15** — see §1.1d | `<<SCR>>`, `<<FVT>>`, `<<DSA>>`, `<<MTX>>` in `[6.5]_AQP-INFO.repl` |
| **P-15** | `INFO_ATS\|WithdrawRoyalties` | `10_ATSU.pact`, `09_TFT.pact` | **Client and preview disagree about whether a state is an error.** `ATS\|C_WithdrawRoyalties` refuses a zero-accrual pair cleanly. The preview reaches `TFT::URCi_MultiTransferCumulator []` and dies on `Array index out of bounds`. Same inputs, same question, one answers and one faults. The empty list arises *because of* the fix for audit #33N, which filters legs to non-zero balances. | **fixed 2026-09-15** — see §1.1d | `<<TFT-MT2>>` |
| **P-16** | `AQP-DSA\|C_FuelRoyalty` and its preview | `06_DSA.pact`, `04_RPS.pact`, `18_SWPLC.pact` | `URCi_FuelRoyaltyCustody` builds an all-zero input vector when the vault's royalty is 0.0; `SWPLC::URCi_Fuel` filters the zeros with `UC_RemoveItem` → `[]` → handed to an indexer. **Both the exec and the preview fail**, with two different native errors, so the client cannot even quote the operation before attempting it. `DSA\|C>FUEL-ROYALTY` has three enforces and **no `royalty > 0` check**. | owner — the cap's signature is `(patron, fvt-id, swpair)` and names no reward token, while royalty is per `(fvt-id, reward-dptf-id)`; *which* royalty must be non-zero is a design question | `<<GT-DOC2>>` |
| **P-17** | `SWPLC::C_AddSleepingLiquidity` carries `tier-token-issue` 500 | `20_MTX-SWP.pact` | The last legacy tier number surviving under a new name, inside a defpact that already carries `issue-swp-pair` 5000. | owner — "keep, or fold into components?" | — |

**Counting note.** The project's running tally is *"19 preview/charge defects found and fixed"*,
which counts the five VST links, the four inject members, the three swap-pair issues and the two
citizen sales individually. **P-01 … P-12 cover those 19**; P-13 … P-17 are five further billing
defects that are not preview/charge mismatches.

**Three failure modes, worth keeping separate.** (a) a **literal zero** for a currency the op
really charges — P-01/02/03/04, now detected automatically by `REPL/tools/_infostoa.py`, which reports 0
today and has been mutation-tested so that the 0 means something; (b) a **missing leg** in a
multi-part cost — P-05/07/12; (c) the **wrong source constant** — P-06/08/09.

### 1.1b Mispriced or unbilled operations — found by the `#76` pricing rehaul (2026-09-05 → 09-09)

| # | site | mechanism | status |
|---|---|---|---|
| **B-01** | `06_DPDC-MNG.pact` `URCi_Control`, `URCi_WipeNonce` | **Half-migrated `(if son …)` branches.** Both were already branchy; the migration script replaced only the **first** tier call it found, so `son=true` got the new `deter+components` price while `son=false` silently kept the old flat tier. **The functions looked migrated and were not.** Found not by any test but by noticing they still appeared in a "still on legacy tiers" scan after being reported migrated; the purpose-built detector — flag any `URCi_*` containing **both** `UC_IgnisPrice` and a `UDC_*Cumulator` — found exactly these two. *"ZALL stayed green throughout: the code is syntactically valid and merely charges the wrong number, which no existing test asserted."* | fixed. `Stage_02/[6.1.9]_PRICE-SWEEP.repl` exists **specifically** for this defect and asserts every `son`-taking reader **twice**, once per fungibility side (`<<TX-DPP-001>>`, `<<TX-OFP-001>>`, `<<TX-SWPP-001>>`, 64 assertions) |
| **B-02** | `07_U_DEC.pact` `UC_UnlockPrice` + 8 consumers | **An unbounded escalating fee ladder.** `base × (unlocks+1)` with **no ceiling** — DPTF's *first* unlock already cost $100 and each subsequent one grew without bound. Its STOA leg was computed as `ignis/100`, i.e. dollars-at-$1, **10× short** of the $0.10 peg. The owner remembered a ceiling; the code never had one. | fixed — flat **$50 IGNIS + $50 STOA**, with the retired ladder's 2-element return shape deliberately preserved so all 8 consumers changed only the call expression |
| **B-03** | `18_SWPLC.pact` | **LP churn hardcoded in remove, entirely absent from all five add paths.** `C_RemoveLiquidity` carried a hardcoded `1000.0` in the exec *and a separately-mirrored literal `1000.0` in its preview*; the five add-liquidity paths had **no churn fee at all**. | fixed — both repointed at `IG\|DETER lp-churn`, and a churn leg prepended to all five exec lists and all five previews. **The structural hazard recorded here is the one that later produced P-09**: SWPLC is *variant-B* — the exec builds its cumulator **inline** and the `URCi_` reader is a **parallel reconstruction**, so both sides must always be edited together |
| **B-04** | `03_AQP.pact`, `05_FVT.pact`, `02_SCORE.pact`, `01_ANK.pact` | **AQP issuance borrowed the account-creation price keys as "a convenient small number".** Eleven `UR_UsagePrice "smart"/"standard"` reads sat inside Issue functions; these were raw pre-rehaul STOA amounts that had never been dollar-denominated. AQP pool / FVT / score issuance charged **0.02 STOA** where the account-creation path charged **100** — a **5000× gap** that also **bypassed the global account-creation STOA switch**. Seven of the eleven were dead `smart-price` let-bindings. First recorded as *"OPEN — owner decision needed, NOT changed … closing it is a price change, not a bug fix"*; only the owner restating the dollar rule a **third** time reclassified it as a bug. | fixed — four new `URCi_IssueStoa`/`URCi_IssueScoreStoa`/`URCi_IssueAnchorStoa` readers at 100/100/100/50. Verified: `UR_UsagePrice "smart"/"standard"` no longer appears in sovereign code. **Residual:** one read survives at `2_CITIZEN/Stage_Z/01_DPL-UR.pact:2387` (a UI price display). Proof it bit: ZALL failed at `AQP-POOL|C_Issue` collecting 100.0 against a fixture holding 19.4, and **301 hardcoded `(coin.TRANSFER … 50.0)` caps across 3 files** had to be raised by hand |
| **B-05** | `04_BRD.pact` `URCi_UpgradeBranding` | Blue-flag branding priced as a raw **0.025 STOA/month**. | fixed → **250 STOA/month** at the peg. A third dead price let-binding of the same shape was removed in `XE_UpgradeBranding`; **12 dead price bindings** were deleted across the session, all the same pattern — *a `let` binds a usage price, the code then bills through a `URCi_` reader, and the binding is never removed* |
| **B-06** | `22_PYTHIA.pact` | PYTHIA deploy/rename tolls held as **raw STOA defconsts** (500.0 / 100.0), admin-tunable — so their **dollar** value moved with the oracle, the opposite of the rule everywhere else. | fixed — dollar-denominated at $50/$10 through `UC_StoaPrice`; moved no price at today's peg |
| **B-07** | `10_ATSU.pact` | **A flat placeholder ~13× below the real computation.** `C_ColdRecovery`/`C_Cull` billed `2 × ignis\|biggest` = **10** and `C_HotRecovery` `3 × ignis\|biggest` = **15**, against ~123–125 measured components. | fixed — ColdRecovery 10→**130**, Cull 10→**132**, HotRecovery 15→**117** |
| **B-08** | `05_DPTF.pact` | `C_Burn` billed **2** ($0.02) and `C_Mint` **7** ($0.07) on flat legacy tiers. The numbers *looked* like modelling artefacts; approved only after confirming `C_Burn`'s 71 components are **11 cross-module calls plus 7 reads**. | fixed — Burn 2→**72**, Mint 7→**87** |
| **B-09** | `08_DSA.pact` + `04_TS02-C3.pact` | **Seven client operations wore an admin prefix and were therefore never billed.** `A_DefineDelegationVault`, `A_SetOracleAuth`, `A_OracleWrite`, `A_WithdrawRoyalty`, `A_BurnRoyalty`, `A_FuelRoyalty`, `A_SetAgencyFee` all call `CAP_EnforceAccountOwnership fvt-owner` — **owner-gated, not GOV-gated** — so they are client ops. Because a Talos wrapper prefixed `A_`/`AA_` is classified Ouronet-Admin-run and therefore **EXEMPT**, none of them collected anything. | fixed — all seven renamed `A_`→`C_` with their Talos wrappers, references rewired across `09_AQP-INFO.pact`, `04_RPS.pact` and four `Kursan/dsa-*.repl` suites. Only `A_ToggleExternalOracle` and `A_SetOracleValidity` remain genuinely admin |
| **B-10** | `06_DPOF.pact`, `06_DPDC-MNG.pact` `WIPE-SLICE-MAX-NONCES` | The Hydra slice ceiling was **120** in both, ~40× too conservative. Measured through the real `Cp_WipeSlice` path: DPOF **405.6 gas/nonce** (≈4907 per 2M-gas transaction), DPDC **952.4** (≈2091). *A too-low ceiling charges users for needless extra transactions.* The DPDC `@doc`'s prior estimate of ~167 was directionally right on the 2.3× ratio and nowhere near the magnitude — it had most likely counted **individual** wipe calls, each paying the ~8k fixed overhead instead of amortising it. | fixed — DPOF 120→**1000**, DPDC-MNG 120→**500**, each set on its own measurement and deliberately ~4–5× under the measured ceiling. Seed-boundary asserts re-anchored in `[6.1.6]_DPOF.repl` and `[6.1.8]_DPDC-HYDRA-WIPE.repl`, which had hard-coded 121/241 |
| **B-11** | `REPL/Stage_01/[4.0]_Sovereign-Executor.repl:237` | A `codex` usage-price key is seeded and `UR_UsagePrice "codex"` is read **nowhere** — that seed line is the only occurrence of the string. A dead placeholder from before glyph pricing landed. | open / accepted; no removal recorded |
| **B-12** | `21_CODEX.pact` `UC_StoicTagStoaFee` | 1 STOA per glyph, **fixed in STOA units**, non-discountable — so its dollar value drifts with the oracle. The **only** documented exception to the dollar rule, recorded in the function's own `@doc`. | accepted (owner, 2026-09-07) — *"do not 'correct' it"* |
| **B-13** | `DPOF::URCi_MoveCumulator`, `DPDC-T::URCi_RepurposeCollectable`, `DPDC-F::URCi_RepurposeCollectableFragments`, `DPDC-N::URCi_UpdateNonces` | **Four readers at the edge of a compounding mis-migration.** Each legacy tier read here is **multiplied by an item count**, so it is a *unit*, not a price; migrating it to `deter + components` would have replaced a unit with a whole-op price and then multiplied it by the count. Caught by individually checking each of six "group A" candidates; four turned out not to be per-op prices at all, and the classification had been *"too coarse"*. | prevented — lifted into `IG\|LEGS` at parity, no price moved. **The canonical "structurally wrong price" shape in this corpus** |

### 1.1c Defects in the generated pricing artefacts (live)

The price sheet is the input to the Chapter-2 documentation. These are defects in what it
**publishes**, not in what the chain charges — but they are live today, and a published price a
client cannot pay is an audit finding in its own right.

| # | artefact | mechanism | status |
|---|---|---|---|
| **GS-01** | `IGNIS-PRICE-SHEET.md:530–536` — all five `C_Add*Liquidity` rows | Published as **`≥ 100`** with the breakdown `"legs: literal 100"`. The source (`18_SWPLC.pact:639`, and the matching exec leg at `:1106`) charges `UC_IgnisPrice "SWP|C_AddStandardLiquidity" "lp-churn"` = a **1000 deterrent plus the op's own component**, plus the CLAD fee and an LP transfer. **The sheet publishes a $1.00 floor where the chain charges more than $10.** The `"literal 100"` breakdown is the *literal-counted-as-a-price* generator bug (the same class that once published every SWP swap as free) still live on this family. | **fixed 2026-09-15** — see §1.1d |
| **GS-02** | same rows | The rows are titled `C_AddStandardLiquidity` — a **core** function name. The actual Talos client is `SWP\|C_AddLiquidity` (`04_TS01-C3.pact:81`/`:633`), and it appears **zero times** in the sheet. So one real client entrypoint is **unpriced** in the documentation input while a non-callable name is priced in its place — against the sheet's own stated contract, *"the sheet now enumerates the TALOS wrappers (what a client actually calls)."* | **fixed 2026-09-15** — see §1.1d |
| **GS-03** | `IGNIS-DETER-WORKSHEET.md` header lines 2–7 | The generated worksheet **publishes the pre-calibration formula** — `ceil(update-fields/2)` and read multipliers `1/1/2/3` — while the code that produced every number beneath it is calibrated (`REPL/tools/_ignis_deter_worksheet.py:27` `IG_UPD_FLDDIV = 4`; `_bucket` → `(1,1)/(2,2)/(3,5)/(5,9)`). Only the `print` statements at lines 264 and 267 were never updated. The document `IGNIS-PRICING.md` §1 designates as *"the supporting working the component costs are derived from"* therefore states a formula that contradicts its own contents. | **fixed 2026-09-15** — see §1.1d |

### 1.1d GS-01 / GS-02 / GS-03 closed — and why they had survived *(2026-09-15)*

All three were symptoms. The cause was that **both generators had been dead since the tools move**
(`b97b525`): each resolved a sibling by a hard-coded `REPL/_letfix.py` /
`REPL/_ignis_deter_worksheet.py` path and raised `FileNotFoundError` **at import**, before argv was
read. A static sweep for that pattern found **eleven** broken tools, not the three the move's own
"verified by output diffing" had caught — because the diffing only covered tools that were run, and
a dead tool produces no output to diff.

While dead, the two artefacts were **hand-edited**: their `Generated by` / `Regenerate:` lines were
updated to the new `REPL/tools/...` paths. *The provenance line of a document that could not be
regenerated was corrected to name a command that crashed.*

| | what it really was | fix |
|---|---|---|
| **GS-01** | not a "literal counted as a price" bug in its own right — the symptom of the **walk stopping one hop short of the cost**. `RT-F-001`'s refactor put the charge behind `URCi_AddLiquidity*`, which the walker *can* follow, so GS-01's own rows corrected themselves the moment the generator ran again. | generator revived |
| **GS-02** | the ledger said "one entrypoint unpriced". It was **18**. `CLIENT` lacked the optional `ENTITY\|` prefix its sibling `HEAVY_PREFIX` already had, so a wrapper delegating to `ref-SWPLC::STOA-PID\|C_AddStandardLiquidity` reached no core op — and the `skipped` counter it incremented **was never printed**. The footer read "0 unresolved" while 18 live client entrypoints had no row. | `CLIENT` prefix fixed (18→12); the remaining 12 are now **published** in an `UNPRICED` section and counted in the footer |
| **GS-03** | the header **retyped** the multipliers and was left behind by the substage-6 calibration. | header now **derived from `_bucket` itself**, boundaries discovered by probing. Negative control: injecting `IG_UPD_FLDDIV=7` and `(2,6)` moved the printed header to match, and reverting restored it |

**Two further live defects were found while fixing these.**

* **GS-10 — the walker could not see three whole name classes.** `X[IEB]v_` (14 functions — the
  `v` variant prefix), `UDCx_*Cumulator`, and cost readers whose name **ends in `Ignis`** (11).
  Consequences: five ops published `?` (`C_Merge`, `C_Slumber`, `C_RepurposeMerge`,
  `C_RepurposeSlumber`, `CC_InjectStream`) purely because `XI_MergeNonces` had been renamed
  `XIv_MergeNonces`; and the whole **ATS/AQP stake family was published at a floor of 3–6 IGNIS
  while the chain charges at least 18–21**, because `URC_CheckpointStakeRpsIgnis`
  (`2.0 × tier-biggest` = 10) was invisible. The five `?` rows returned to **exactly** their
  pre-rename figures (`C_Merge ≥ 146`, `CC_InjectStream ≥ 500`), which is what shows the repair
  restored resolution rather than invented numbers.
* **GS-11 — the `RT-F-001` split was double-counted.** The text carries `LQ|INITIATION-FEE`,
  the `lp-churn` deter key, **and** a subtraction of the constant; summing only additive legs
  published **≥ 1200** for an op the chain charges ~1051. GS-01's mechanism reappearing on GS-01's
  own rows, inflating this time instead of deflating. A negative leg now nets the split (**≥ 1000**).
  Found alongside it: **four sites in `20_MTX-SWP.pact` still charged a bare `100.0`** instead of
  `LQ|INITIATION-FEE`. The three add-liquidity rollback branches were converted (behaviour
  identical, 0 assertion change); `MTX|C_Issue`'s step-2 literal at `:1058` is a different pact and
  a different charge, and was **left alone**.

**Documented, not changed** (owner ruled *"whatever behaviour it has we document it"*): on the
multi-step add-liquidity path a griefed provider pays **200**, not 100 — `LQ|INITIATION-FEE` at
step 0 *and* the same amount again on the step-1 rollback branch. Both charges land, because defpact
steps are separate committed transactions. This predates the `RT-F-001` split.

**GS-02 follow-through (same day).** Publishing the 12 was the floor, not the fix. Four further
resolution gaps were found and closed, taking the unpriced set **18 → 12 → 5**:

| gap | example | why it mattered |
|---|---|---|
| `CLIENT` missing the optional `ENTITY\|` prefix | `ref-SWPLC::STOA-PID\|C_AddStandardLiquidity` | `SWP\|C_AddLiquidity` — the second add-liquidity door, the one `RT-A-001` was about — had no row at all |
| `MODULE.fn` dot-notation calls invisible | `(STOAICO.C_Collect patron account)` in `99_TS02-CPAD.pact` | `CLAUDE.md` says cross-module calls use `::`. This one does not. It works, so nothing complained — and the op was absent from the price sheet |
| same-file Talos→Talos delegation not followed | `DPNF\|C_RemoveNonceScore` is literally `(DPNF\|C_UpdateNonceScore … -1.0)` | a wrapper that delegates to a sibling reached no core op |
| …and when it was followed, only for the **same** entity prefix | `DPSF\|C_BulkTransfer` → `DPDC\|C_BulkTransfer` | its DPNF twin resolved while it did not — *the same defect surviving in one of two symmetrical ops is the shape that hides longest* |

The **5** that remain are now honestly classified rather than lumped together: **3 admin entrypoints**
(free by owner rule — the row builder already forced `d = None` for them, so reporting "could not
resolve" stated a failure where the truth was a policy) and **2 shape-B wrappers** that bill through
their own `URCi_` reader, for which the sheet **names the authoritative reader** rather than
inventing a component cost it cannot model.

Worth recording about the guard itself: after this round of generator fixes, `_pricesync --check`
**fired unprompted** on the drift the regeneration had just created in `IGNIS-PRICING.md`. That is
the check working in the workflow rather than in a selftest.

### GS-16 — GS-07 was unprotected in all 61 modules, and DPMF is INERT *(FOUND + FIXED 2026-09-15)*

GS-07 was the largest blast radius of the round — `P|UR_IMP` changed in **61 modules**. Asking the
obvious follow-up question, *what pins it?*, produced the obvious bad answer.

**Proven by removal, not by reading.** `06_VCT.pact`'s `P|UR_IMP` was reverted to the pre-GS-07 bare
`read` and the **whole gate re-run: 86 entrypoints, 21,527 assertions, still GREEN.** A 61-module
safety change whose removal nothing could detect.

**Why the existing tests do not cover it.** `[6.2.10]_AQP-NEGATIVES` pins the IMC refusal *by
message* — `"None of the guards passed"` — which is exactly right, and is why it looks like coverage.
But by the time it runs, those modules' rows **exist**, because some other module's `P|A_Define`
registered with them, so the bare read succeeds. **The pre-registration window is the thing GS-07
fixed and the thing nothing entered.**

**Finding a module that is genuinely unregistered.** Cross-referencing every module holding
`P|UR_IMP` (**59**) against every `ref-X::P|A_AddIMP` target (**46**) leaves **13 never registered
with** — and **all ten Talos modules are among them**. For those the default is not a nicety; it is
the only thing between a caller and a raw table error naming a row key.

**The pin:** `modules/CONFORMANCE.repl` `<<CONF-06>>`, six assertions. Negative control — reverting
`TS01-C1`'s `P|UR_IMP` alone:

```
FAILURE: <<CONF-06>> P|UEV_IMC on an unregistered module refuses BY POLICY, not by table error:
   expected error message 'None of the guards passed',
   got 'No value found in table ouronet-ns.TS01-C1_P|MT for key: InterModulePolicies'
```

Three of the six go red and the message names the exact pre-GS-07 error.

#### DPMF is INERT, not merely unreferenced

Writing CONF-06 turned up something stronger than the earlier "95,601 bytes, zero inbound
references" observation. DPMF failed *differently*: **`Table ouronet-ns.DPMF_P|MT not found`**.
`with-default-read` defaults a missing **row**; it cannot default a missing **table**.

**`00_DPMF.pact` contains 5 `deftable` declarations and `create-table` ZERO times.** Every other
module creates its tables at the end of the file. So the legacy MetaFungible module is deployed with
no storage at all, and every storage-backed function in it errors on contact.

That settles the earlier open question in the strong form: DPMF is not merely unreferenced, **it is
inert** — and the 13 dead modref calls inside it (see the ungated-checker sweep) could never have
been reached anyway. Pinned by `<<CONF-06>>` as an `expect-failure` on the table-not-found message,
so a half-migration that creates the tables without wiring the callers goes red.

### The owner's first rule is now fully satisfied: 401 / 401 *(2026-09-15)*

> *"the INFO function must output the exact same cost as the real execution function"*

**Every client-facing cost preview is now pinned to a measured balance delta.** The last one —
`INFO_SWP|Firestarter`, the subject of GS-15 — is pinned at `modules/SWP.repl` `<<SWPX-14b>>`:

```
quoted-ignis = 0.0    stoa-spent = 10.00    ignis-gained = 488.0
```

| | |
|---|---:|
| cost previews declared (ClientInfo-returning) | 410 |
| INFO-internal helpers (exercised transitively) | 9 |
| **client-facing** | **401** |
| **measured against a live charge** | **401** |
| never named | **0** |

**Why a balance delta alone could not state this claim.** Firestarting *credits* IGNIS, so
`before − after` is not a charge and any skim would hide inside the payout. The assertion that
actually closes it is the **native STOA leg**: exactly `10.0` leaves and nothing else does — which
makes the IGNIS increase dispositive, because the only outflow is already accounted for.

**Finding an eligible account took a survey of all ten in the harness — every one carries ≥ 1
OURO.** Two blockers were mapped on the way and are worth keeping, because they will recur for
anyone building a "poor account" fixture:

* **IGNIS has `min-move` 1000.0** (`[4.0]_Sovereign-Executor.repl:731`). An account holding ~200
  IGNIS therefore *cannot transfer it out at all* — it can only **spend** it.
* **A DPTF transfer burns exactly 1.0 IGNIS** for this patron. Draining COCA's 205.6 below the
  100 bound would have taken **~102 operations**. BYTA was one transfer away instead: 88.1 IGNIS
  (already under), 18,789 native STOA (already funded), 21.9 OURO.

**And one Pact fact the first draft got wrong:** a signature carrying a cap list is **scoped**, and
a scoped signature does **not** satisfy a bare `(enforce-guard account-guard)`. `DALOS::UEV_StandardAccOwn`
needs an **unscoped** entry (`"caps": []`), *plus* a separate scoped entry for the STOA principal's
own key — the `k:` address minus its prefix — because `C_WrapStoa` ends in a bare `coin::transfer`
out of the linked account.

### GS-15 — the sheet priced the bootstrap op at 93 IGNIS, and contradicted its own legend *(FOUND + FIXED 2026-09-15)*

Chasing the one remaining unmeasured preview (`INFO_SWP|Firestarter`) led here. The preview is
**correct** — it quotes `OI|UDC_NoIgnisCosts`, and the exec collects nothing: `SWP|C_Firestarter`
let-binds three cumulators (`C_WrapStoa`, `C_Swap`, `C_SublimateV2`), reads `gained-ouro` out of one,
and contains **no `C_Collect` at all**. Its own success message is *"Used 10 native STOA to generate
{} IGNIS with no IGNIS Costs!"*.

**The price sheet published `≥ 93`.** And it contradicted itself to do so, 535 lines apart in the
same file:

| line | says |
|---|---|
| **22** (legend) | *"**EXEMPT** — deliberately free: … the IGNIS machinery itself (the collectors, Compress/Sublimate/**Firestarter**, DalosFuel)"* |
| **557** (table) | `` C_Firestarter `` · **≥ 93** · COMPLEX |

**Why this is the worst row in the sheet to get wrong.** Firestarting is the **bootstrap op for a
brand-new account**, and it is *gated on the caller holding under 100 IGNIS*. The sheet told someone
whose defining characteristic is having no IGNIS that they needed 93 of it first — on the one
operation that exists to give them their first IGNIS.

**The generator defect.** The "free by design" branch read:

```python
elif not igl and not stl and not COLLECTS.search(talos_body_by_row[...]):
```

The `not igl` made the rule fire **only when the walker had also failed to find any legs** — so it
worked by accident for ops whose costs were invisible, and failed for exactly the ops that build
cumulators and throw them away.

**Removing `not igl` is wrong, and was tried first.** "No `C_Collect` in the wrapper" is *not*
dispositive: shapes D/E/F bill in the core, in defpact steps, or in a nested Talos wrapper. Dropping
the guard flipped **14 rows** to free, including `C_AddStandardLiquidity` — whose entire point is a
1000 `lp-churn` deterrent — and `C_BuySparks`. *A fix whose blast radius is 14 rows when the defect
is 1 row is not a fix.*

The correct rule models the actual situation: **build-and-discard**. The wrapper binds ≥1
`object{IgnisCollectorV2.OutputCumulator}`, hands none of them to a collector, and has no
`C_Collect`. Blast radius: **exactly one row.**

**Guard:** `_pricesync.py` now also checks the sheet **against its own legend** — every op the
EXEMPT paragraph names must be published free. Derived from the legend text, not a retyped list, so
a new exempt name is covered the day it is added. Proven by restoring `≥ 93` into the table alone:
*"the EXEMPT legend names 'Firestarter' as deliberately free, but the table publishes
C_Firestarter... at ≥ 93"*.

**Still open:** the exec-side pin. `INFO_SWP|Firestarter` remains the one client-facing preview with
no measured charge, because there has never been a *successful* firestart in the suite — only the
refusal path. Now that the expected answer is known to be **zero**, the pin is an equality against 0
plus a non-vacuity arm proving the account really did gain IGNIS.

### The preview-coverage denominator was measuring the wrong set *(2026-09-15)*

After GS-13 the gap bucket read **"14 never named at all"**, which looks like fourteen holes in the
owner's first rule. It was one. The instrument was counting the wrong things.

| | |
|---|---:|
| `INFO_` defuns total | 412 |
| — return `HibernatedNoncesView`, i.e. **display readers, not cost previews** | 2 |
| — **`INFO_DPDC-*`**: son-discriminated **shared implementations** called by the `INFO_DPNF\|*` / `INFO_DPSF\|*` wrappers that *are* measured | 9 |
| **client-facing cost previews** | **401** |
| measured against a live charge | **400** |
| **real gap** | **1** — `INFO_SWP\|Firestarter` |

`INFO_DPNF|Issue` is literally `(INFO_DPDC-I|Issue patron owner-account collection-name false)`; the
DPDC helpers carry 48 / 32 / 14 / 9 / 7 / 5 / 2 / 2 / 2 call sites between them. They are exercised
transitively every time a wrapper is measured.

**Why this mattered enough to fix the tool rather than just read past it:** a coverage report that
cries wolf nine times is one nobody reads to the end, and *the one real gap was ninth in an
alphabetical list of ten*. `_info_measured.py` now reports the three sets separately, so the
denominator is the thing being covered.

**The one real gap, stated honestly rather than padded.** `INFO_SWP|Firestarter` has **zero call
sites and zero mentions in any `.repl`.** Its exec, `SWP|C_Firestarter`, *is* exercised — but only
on the refusal path (`modules/SWP.repl` `<<SWPX-11>>` proves a funded account cannot firestart), so
there has never been a successful firestart to measure a charge against. **Not fixed.** A pin needs
a bespoke fixture: an account under 1.0 OURO and under 100.0 IGNIS that nonetheless holds 10 native
STOA to wrap. That is worth building — firestarting is the **bootstrap op for a brand-new user**, so
an over-quote there misinforms someone on the one operation where they have no margin — but it is a
fixture job, not a side effect of a coverage audit.

### GS-14 — the stats generator degraded silently, and took its checker with it *(FOUND + FIXED 2026-09-15)*

Adding GS-13's two pins moved the assertion count 21,519 → 21,701, so `REPL_SUITE_STATS.md` had to be
regenerated. `_figuresync --check` reported **clean** before the regeneration — truthfully, and
uselessly: it compares the narrative documents against the stats file, and **nothing compared the
stats file against a live gate.** One link in the chain had never been verified.

Regenerating exposed something worse. `_suite_stats.py` locates the newest green gate output by
globbing **`/tmp/gate*.out`**, while the convention in practice is **`/tmp/gate*.log`**. With no
match it returns `None`, the `if ex_tot:` block is skipped, and the report is written **without
"assertions executed per full gate run" and without "gate entrypoints"** — no warning, exit 0.

Then the second-order failure: `_figuresync`'s canonical figures come from that file, so its
coverage **silently dropped from three figures to one**, and it printed `clean`. *A generator that
degrades quietly takes its checker down with it, and the checker reports success about the coverage
it just lost.*

Both halves fixed:

* `_suite_stats.py` now globs both extensions and **refuses to write a report at all** when no green
  gate output exists, naming the two rows that would have gone missing.
* `_figuresync.py` now treats a **canonical figure absent from the source** as an error, not as
  nothing to check. Proven by deleting the `gate entrypoints` row: exit 1, `canonical figure 'gate
  entrypoints' is MISSING`. Applied with a `strict` flag so the synthetic selftest — which
  deliberately feeds a one-figure table — is unaffected.

This is the fourth distinct instance this round of the same shape: **a true report whose truth had
stopped covering the thing it was cited for.**

### GS-13 — GS-04's own fix was pinned on one of three twins *(FOUND + FIXED 2026-09-15)*

`_info_measured.py` answers the owner's first rule — *"the INFO function must output the exact same
cost as the real execution function"* — and reported **398 measured, 0 named-but-unmeasured**. The
line that mattered was the fourth: **14 previews are never named in any live `.repl` at all.** Two of
them were **`INFO_SWP|IssueStablePool` and `INFO_SWP|IssueWeightedPool`** — two of the three previews
GS-04 was about.

`DEFPACT-BILLING.repl`'s own header names all three and pinned one. The exec side of the other two
runs in `[6.3]_SWP.repl`, but across `commit-tx` boundaries, so nothing had ever compared either
preview to either charge. *The covered twin was the one I had fixed.*

**Negative control, run before trusting the new pins.** Re-pointing **only**
`INFO_SWP|IssueStablePool` back at the pre-GS-04 `URCi_Issue`:

| | quoted | charged | delta |
|---|---:|---:|---:|
| `DPB-02` Standard (the existing pin) | 2920.30 | 2920.30 | **0.00 — stayed GREEN** |
| `DPB-03` Stable (new) | **3265.33** | 2919.77 | **−345.56 — RED** |
| `DPB-04` Weighted (new) | 2919.77 | 2919.77 | 0.00 (untouched) |

**−345.56 is GS-04's own figure** (652 raw × the patron's 0.53 discount). So the two twins carried
the identical latent over-quote, and the existing pin could not see it: re-pointing either back at
the old reader would have left the gate green and shipped a 652-raw-IGNIS over-quote on two of three
pool-issuance previews.

**Three real business rules were discovered by running the new blocks**, each on a separate attempt,
and each is a rule the harness now documents rather than a harness quirk:

1. `SWPI::UEV_Issue` — the **first** pool token must be *directly pooled with a Principal* (`USDC`
   first failed; `BUSD` passes).
2. For a **weighted** pool (`amp = -1.0`) the first token must **be** a Principal, not merely
   neighbour one (`BUSD` first failed; `SSTOA` passes). Two different enforces, two different
   strictnesses, on ops that look symmetrical from outside.
3. A **minimum pool worth in WSTOA** — `100 / 1000 / 1000` did not clear the spawn limit.

*Fixing a defect and pinning one member of its family leaves the family unpinned.* GS-04's entry
already said "three previews"; the pin said one.

### The ungated-checker sweep — generalising GS-12 *(2026-09-15)*

`canon_check.py` was a checker nobody ran, and running it changed what was known about the repo.
That is a class, not an incident, so the obvious next question: **how many of the 56 tools does the
gate actually invoke?** Answer at the time: **10.** Most of the other 46 are one-shot generators or
mutators that should not be gated — but five were *checkers*, sitting in exactly `canon_check`'s
position. All five were run.

| checker | result |
|---|---|
| `_infostoa.py` — `INFO_` previews claiming STOA-free whose exec tree reaches `STOA\|C_Collect` | **0 to review** |
| `_vacuous.py` — positive `expect` sites that cannot fail | **0 vacuous** of 4,219; 12 weak (advisory) |
| `_audit_modref_calls.py` — modref calls to a member the bound module does not have | **13**, all in `00_DPMF.pact` |
| `_twindiverge.py` | 23 reported, 0 real (see above) |
| `tools/canon_check.py` | 15 real (see GS-12) |

**`_vacuous.py --check` is now fatal in the gate.** An assertion that cannot fail is a green light
wired to nothing, and it is indistinguishable from a real one in every summary the gate prints — it
counts toward the 21,701, it shows in the `+` column, and it never goes red. I wrote one myself this
month (`step1 > discount × 951`, which the defect it was written for would have passed). Proven by
injecting `(expect "…" 42 42)`: the check exits 1 and names the site. Only VACUOUS is fatal; WEAK
stays advisory, because *"it runs at all"* is sometimes genuinely the assertion.

#### The 13 dead modref calls, and the question underneath them

All 13 are in `00_DPMF.pact`. Eleven are the `UDC_<tier>Cumulator` refs a prior audit already scoped
out as dead code. **Two were not covered**: `(ref-DALOS::STOA|C_CollectWT …)` at `:2067` and
`(ref-DALOS::STOA|C_Collect …)` at `:2181`. Those members live on **IGNIS**, not DALOS, and
`OuronetDalosV2` declares **no `STOA|*` members at all** — yet DPMF loads, so Pact resolves the
member at call time and these two sites would abort if reached.

Reachability, checked rather than assumed: **nothing calls `ref-DPMF::` anywhere** in
`1_SOVEREIGN/` or `2_CITIZEN/`; the Talos hits for "DPMF" are `@doc` prose only; no module names
`DemiourgosPactMetaFungible`. So the paths are unreachable and this is not a live defect.

**The question underneath is worth more than the finding.** `00_DPMF.pact` is **95,601 bytes — 64%
of a full ~150k deploy slot — and has zero inbound references from anywhere in the codebase**, in a
system whose deploy-size cap is a documented hard architectural constraint that dictates module
ordering. It is still loaded at `Stage_01/[2.2]_Core.repl:107`. Whether it should still be deployed
is an owner decision, not an audit one — but the cost is now measured rather than assumed.

### Twin-divergence sweep — a measured ZERO on the contracts *(2026-09-15)*

The sharpest lesson of this round was a heuristic, not a bug: **a defect surviving in one of two
symmetrical operations hides longest, because the working twin makes the family look covered.** It
had already paid out twice — `coin`'s guarded sweep against its two ports, and the price-sheet
walker resolving `DPNF|C_BulkTransfer` while dropping `DPSF|C_BulkTransfer`. So it was worth running
against the whole tree rather than leaving as a postmortem note.

`REPL/tools/_twindiverge.py` normalises twin tokens out of function names (CamelCase, UPPER-HYPHEN,
lower-hyphen and short-form spellings all together), groups the families, and compares guard sets.
**309 twin families. 23 asymmetries reported. 0 real.**

The zero is the finding: **the symmetrical families in the contracts are guard-consistent.** Every
survivor is structural (DPTF has no nonces), factored out into a composed sibling, a naming split
(`DPOF|S>X_FREEZE` vs `DPTF|C>X_FREEZE`), a thin alias whose delegate holds the gate
(`DPNF|C_BulkTransfer` → `DPDC|C_BulkTransfer`, which *does* acquire `P|TS`), or already annotated
in place by a prior audit (`DPTF|C>UPDATE-SPECIAL`, "UNREACHABLE BY CONSTRUCTION"). **The twin
divergences this round were in the tooling, not the contracts.**

**WHAT THE ZERO CANNOT MEAN — established 2026-09-16 by a counter-example.** The sentence above is
carefully worded: the families are guard-**CONSISTENT**. It does not say they are correct, and the
difference is not pedantry. `UEV_AddScoreEntityScoreContext` and `UEV_AddScoreEntityTripletContext`
are a genuine twin pair in the same file — the codebase dispatches on exactly that distinction
(*"type 1 = score rules; type 3 = triplet rules"*) — and **both carry the same defect** (G-20 and
G-41: a message claiming existence, silenced by a hard read of its own subject). They agree
perfectly, so an asymmetry detector is structurally incapable of seeing either.

**An asymmetry detector finds a defect only when a twin got it RIGHT.** Where a mistake was made
once and copied, the copy is what makes the family *look* consistent — which is the same sentence
this section opens with, pointed the other way. The pair was found by `_eagerlet --produced` (§7.2b)
instead, and only after that tool's own window bug was fixed.

The twin family was added to `TWINS` anyway (`ScoreEntityScore` / `ScoreEntityTriplet`): measured
**310 families, 23 asymmetries, byte-identical findings** — no new signal today, but the pair is now
modelled, so a guard landing on one arm only would be caught. That is the tool's actual job.

**The instrument produced four confident false positives before it produced a trustworthy zero**,
and each correction is a reusable rule:

| the probe said | why it was wrong |
|---|---|
| "`DPOF\|S` is missing `CAP_Owner`" | `>` was not in the name character class, so ~15 distinct `DPOF\|S>*` defcaps merged into one pseudo-function |
| "this cap has no guards at all" | interface **declarations** (no body → empty guard set) were grouped with module **definitions** under the same name, and dict-overwrite let the empty one win |
| "`ANK\|C>ISSUE-DPNF` lost 4 guards" | no transitive closure over `compose-capability`; all four live in the `ANK\|XI>ISSUE-DPNF-COMMON` it composes. **Without closure the detector is loudest exactly where the code is best refactored** |
| "`DPTF\|C>MINT` lost 2 account-state guards" | those `UEV_`s do not exist in DPTF at all — reporting that a true fungible is not a collectable |

**It is deliberately NOT wired into `_gate.py`.** A 23-reported / 0-real instrument added as a gate
check is noise that trains people to ignore the gate. Its measured false-positive rate is written
into its own docstring, because *an instrument whose false-positive rate nobody has measured is
indistinguishable from a defect detector* — which is precisely the position `tools/canon_check.py`
was in until it was run (21 reported = 6 stale-classifier + 15 real).

### GS-12 — a second "hard gate", uninstalled and unrun *(FOUND 2026-09-15)*

Chasing the `MODULE-INDEX.md` → `coin-live.pact` pointer led to a **third tool directory**. There are
three, and `CLAUDE.md` asserted *"All 44 analysis scripts live in `REPL/tools/`"*:

| directory | contents | checked by the gate before today |
|---|---|---|
| `REPL/tools/` | the analysis suite + `_gate.py` | yes |
| `tools/` | StoicSyntax canon: `skeleton_emit`, `canon_check`, `cap_band`, `gate.sh`, `hooks/pre-commit` | **no** |
| `OuronetInformational/tools/` | `gen-module-index.mjs` | **no** |

`StoicSyntax-Prefixes.md` §7.13 documents **`tools/gate.sh` as "the hard gate … run before
committing / in CI"**. It runs `canon_check` plus **`Z.repl`** — which `CLAUDE.md` states outright
*is not the gate*. **Two live documents each named a different thing the hard gate, and the weaker,
unrun one was the one being pointed at.**

Measured, not inferred:

* **`tools/hooks/pre-commit` is not installed** in `.git/hooks`, so the canon check had never run
  on a commit.
* `canon_check.py` **failed on 21 files**.
* **6 of the 21 were not drift.** `FN_CLASS` in `tools/skeleton.py` did not know `URv_` (8
  functions), `XIv_` (8) or `XBv_` (6) — **the same three variant prefixes that were invisible to
  `_ignis_price_sheet.py` on the same day**. Two independent tools, one cause: each keeps its own
  hand-written copy of the prefix vocabulary and neither re-derives it from the source.
* **15 files remain genuinely non-canonical**, mostly `defconst` placement:
  `01_DALOS`, `04_BRD`, `06_DPOF`, `08_ATS`, `11_VST`, `15_SWP`, `16_SWPI`, `20_MTX-SWP`,
  `02_INFO-ONE+`, and AQP's `01_ANK`, `02_SCORE`, `03_AQP`, `04_RPS`, `05_FVT`, `08_DSA`.
  **Not fixed here** — `skeleton_emit.py` is a rewriter, and reformatting 15 live sovereign core
  modules is not a change to make as a side effect of a tooling audit. Recorded as a known,
  enumerated quantity with a one-command fix (`python3 tools/skeleton_emit.py <file>`) rather than
  left as an unrun tool of unknown state.

*A false positive rate nobody has measured is indistinguishable from a defect rate.* `canon_check`'s
21 was 6 parts stale-classifier and 15 parts real, and there was no way to tell without running it.

**Guards added:** `_prefixsync.py --check` (fatal) asserts every live `defun`/`defpact` prefix is
classifiable by `tools/skeleton.py`; validated against the real pre-fix classifier, where it names
exactly the three missing prefixes with file and example. `_toolpaths.py` now scans **all three**
tool directories (47 → 53 tools).

**On `MODULE-INDEX.md` → `coin-live.pact`** *(the thread that started this)*: verified rather than
assumed. The file the Stoa sandbox actually loads is `00_StoaSandbox/coin.pact`, and it **carries the
guarded dust sweep**. `coin-live.pact`, `coin-stoa.pact` and `coin-repl.pact` do **not** — a file
named *live* that is not live and holds a fixed bug. `MODULE-INDEX.md` is generated and lists every
file defining a module called `coin` (five of them); it is an inventory, not a deploy pointer. Left
as-is, documented here, because editing a generated inventory by hand is how the pricing artefacts
came to lie.

**The second guard, and the more general one:** `REPL/tools/_toolpaths.py --check`, also fatal in
the gate. The eleven dead tools were found by grepping for `REPL/_letfix.py` — a pattern already
suspected. *A targeted grep only finds the drift you went looking for.* `_toolpaths.py` instead
parses every tool's AST and resolves every hard-coded path literal, splitting them into **[IMPORT]**
(dies the moment anything loads the tool) and **[DEFERRED]** (dies when the owning function runs).
It is **deliberately static** — it executes nothing, because five of the tools it scans rewrite
`.pact` files at module level.

It is validated against the incident rather than against a fixture: run over a worktree of
`6ab8fe6`, the tree as it stood before the repair, it reports **11 of 11**. Getting there took two
corrections, both of which were the checker being too lenient — it first scanned only module level
(10/11, missing `_tighten.py`), then still allowed the tool's own directory as a fallback base for a
module that `chdir`s, which is exactly how `_tighten.py`'s stale `'_gate.py'` had survived: the file
does exist beside the tool, and does not exist where the tool actually looks.

**The guard:** `REPL/tools/_pricesync.py --check`, wired into `_gate.py` as **fatal**, regenerates
both artefacts and diffs them against the committed files. It sits *before* the 86-entrypoint run,
so drift fails in seconds. Proven by re-injecting GS-03 into the worksheet: the gate exited 1 with
`GATE FAILED: a generated pricing artefact does not match its generator.` and printed the offending
line. Its own `--check` dispatch was wrong on the first cut — it passed `write=True` and **silently
rewrote the artefacts while reporting success**; a checker that resolves drift by overwriting it is
a green light wired to nothing.

### Corrections from the fixed-claim sweep *(2026-09-14)*

None change a verdict; all change what the row asserts, which for an audit document is the same
kind of error.

| entry | correction |
|---|---|
| **S-08** | the cited pin `deb-staleness-proof.repl TX-AQP-DEB10` has **zero** occurrences of that tag. It lives in `Stage_02/[6.2.7]_AQP-DEB-MTX.repl` (10 occurrences) and does pin the claimed properties. |
| **R-05** | the stated mechanism does not describe the code. The row says "`try` + a single `read`"; source uses `with-default-read` with a `day: -1` sentinel (`22_PYTHIA.pact:1011-1015`) and there is no `try` on that path. The 80k-gas defect **is** gone — no `keys` survives on the flush path. Also: the cited pin is a **sizing harness that prints `env-gas` and asserts nothing**, so it would not fail if the scan returned. |
| **M-06** | the pin column reads "—", which **understates** it. Both arms are pinned in separate transactions with **different text each**, preceded by an assertion of the live state: `modules/DPTF.repl:342` `<<DPTF-07>>` (OPEN) and `:618` `<<DPTF-G1>>` (CLOSED). |
| **M-01** | two of its five sites have **no assertion demanding the new message** — `03_DSP+.pact:360` and `01_DPL-UR.pact:2433` (whose only `REPL/` hit is a comment). Both remain covered by the gate-enforced `format-no-arglist` structural detector, so the shape cannot regress, but the branches are never executed: **structurally guarded, behaviourally untested.** |
| **X-02 / X-04** | *(fixed in the tooling rather than the text — see below.)* The pins were described as detectors, implying gate enforcement. They were **hand-measured**: `_gate.py` byte-compiled `_conformance.py` and `_heavy.py` and ran conformance's selftest, but never ran either tool. Re-introducing X-02 — a defect **verified exploitable** before it was fixed — would have left the gate GREEN. Both now have a `--check` mode wired into the gate, fatal on VIOLATIONS only. |

**The generalisable rule, now in `_gate.py`'s own comment:** *a number quoted in an audit document as
evidence of a repair must be one the gate re-derives on every run. Otherwise it is a claim about the
past, and the repair it certifies can be undone without anything going red.*

### GS-04 — `INFO_SWP|Issue*Pool` over-quotes by ~652 raw IGNIS *(FOUND 2026-09-14, LIVE)*

Not in the original compilation; surfaced while verifying P-06/P-11, and it is **the same shape as
the red team's `RT-A-001`**: one reader serving two executions that bill differently.

`SWPI::URCi_Issue` was repaired under **P-11** to equal the **single-tx** `SWPI::C_Issue` — its own
comments say so outright (*"MUST equal what C_Issue bills"*). **Six** previews share that one reader,
and **three of them price the defpact instead**: `INFO_SWP|IssueStablePool` / `IssueStandardPool` /
`IssueWeightedPool` route `TS01-P -> MTX-SWP::C_Issue*Pool -> defpact MTX|C_Issue`, which hand-builds
its own bill and then discards `XE_IssueWrite`'s sub-cumulators.

| | legs | total |
|---|---|---|
| exec, `20_MTX-SWP.pact:957-966` | ONE: deter `issue-swp-pair` 5000 + `tier-token-issue` 500 + `tier-biggest` 5 + `tier-smallest` 1 | **5506** |
| preview, `16_SWPI.pact:2341-2359` | FOUR: `URCi_IssueGas 1` 1070 + `DPTF\|C_Mint usage` 87 + `tier-smallest` 1 + deter 5000 | **6158** |

Note the leg COUNT differs too, which matters independently: `UDC_PrimeIgnisCumulator` discounts and
quarter-splits per leg, so even equal totals could round apart.

**A dead parameter is the tell.** `op-key` is still in `URCi_Issue`'s signature and interface
declaration but appears **nowhere in its body** — the P-11 repair removed the component cost that
once consumed it. So all six previews now return the same number for executions that do not bill the
same, and the parameter that was added precisely to distinguish them (commit `e735f6d`) no longer
does anything.

**Why nothing caught it.** Every existing pin measures a single-tx issue. **Nothing measures a
`*Pool` issue against its preview**, and a defpact cannot be measured inside one `begin-tx` — which
is exactly the structural gap `REPL-ROUND-REPORT.md` §3 lists as the reason 3 of the 15 unmeasured
previews are unmeasurable. The gap in the instrument and the location of the defect are the same
place.

*Status:* **FIXED 2026-09-14**, and measured. The repair is exactly the one predicted above: a
separate `SWPI::URCi_IssuePool` reader for the defpact path, `URCi_Issue` reduced to the single-tx
path with the dead `op-key` **removed** from both its signature and its interface declaration, and
the three `INFO_SWP|Issue*Pool` previews re-pointed at the new reader. The part that stops it
recurring is that **`MTX|C_Issue` step 2 now COLLECTS THROUGH `URCi_IssuePool`** rather than building
its own cumulator inline — one source, so there is no second place for preview and exec to drift
apart again.

**Measured, both directions**, at `REPL/modules/DEFPACT-BILLING.repl` `<<DPB-02>>`:

| | quoted | charged | delta |
|---|---:|---:|---:|
| after the repair | 2920.30 | 2920.30 | **0.00** |
| negative control — one preview reverted to the old reader | 3265.86 | 2920.30 | **−345.56** |

The negative control is the part that makes the pin worth having: **345.56 net = 652 raw × the
patron's 0.53 discount**, reproducing this entry's own 652 figure to the decimal from a live balance
delta rather than from arithmetic on a price table. A new assertion that passes is not evidence until
you have seen it fail on the defect it was written for.

**The harness this needed now exists** — `REPL/modules/DEFPACT-BILLING.repl`, a gate entrypoint. The
blocking idiom turned out to be one line: `(continue-pact N)` resolves against the pact started in
the *same* transaction, so a defpact's whole billing can be bracketed by one pair of balance reads.
The existing suites drive defpacts across `commit-tx` boundaries with an explicit pact id — correct
when the point is to prove the steps are independent transactions, and useless for measuring a total,
because the `let` holding the opening balance does not survive the commit.

### Owner rulings, 2026-09-15 — the grief path, canon, and DPMF

**1. The 200 grief charge STANDS — and the whole continuation question is CLOSED as theoretical.**

*Owner ruling, final:* **multi-step transactions only existed because the gas limit was 150k.** With
the 2,000,000 headroom there is no reason to use them; the defpact paths are kept for
**historical / learning purposes only**; and in production **the gas station does not pay
continuations at all — the customer account does** (that is the UI implementation). So the
"foreign continuation drains the station" vector does not exist on the supported path: the station
is never the payer. **No work is planned** — no continuation-funding account, no relayer keyset, no
co-signing service. The `exec`-only station stays and is correct. The 200 survives as plain
anti-spam, which is what the owner wants; its *original* rationale (gas-station drain) does not
apply once the customer pays their own continuation gas.

*The mechanism analysis is retained anyway* — it was expensive to establish, it is correct, and the
next person to find a double-charge on the rollback branch should find the reason beside it. It also
contains a CORRECTION worth keeping on its own:

*First answer, partly wrong:* it covered only `gas-payer-v1` (the `GAS_PAYER` defcap `01_DALOS.pact`
implements, whitelisting via `exec-code`) and concluded continuations cannot be funded at all. The
owner then recalled the counterexample: **`stoa-xchain-gas`**. He was right. That account is **not a
`gas-payer-v1` module** — it is a plain `coin` account whose **guard** does the work
(`stoa-genesis-5.pact`): `enforce-guard-all [ (coin.gas-only) below-or-at-gas-price
(enforce-below-or-at-gas-limit 850) ]`. `coin.gas-only` is `(require-capability (GAS))`, so it is
spendable on gas and nothing else — and it **never inspects the payload**, which is exactly why it
funds continuations.

*What survives the correction:* nothing exposes the **pact-id** of a cont, so payload introspection
cannot restrict by namespace under any mechanism. **Kadena does not solve that either — it bounds
size**, `gas-limit <= 850`. Ouronet's measured continuation steps are 162,334 and 30,262 gas, so the
equivalent cap is ~200,000: **235× Kadena's**.

*What the correction unlocks:* a user guard can `enforce-guard` a keyset — **already proven in your
own genesis**, where `final-guard` composes `(enforce-or (keyset-ref-guard "ns-admin-keyset")
gas-restriction-guard)`. So replace *introspection* (unavailable) with *authorisation* (available):
add `(keyset-ref-guard "ouronet-ns.cont-relayer-keyset")` to the AND. Foreign continuations are then
excluded **because they cannot be signed**, which is stronger than a namespace check — a namespace
check trusts what the payload claims, a signature check trusts a key you hold. Cost: every
continuation must be co-signed by Ouronet infrastructure. Full analysis, including the two economics
facts that make it safer than it looks (gas is charged as USED not as declared, and an attacker must
fund their own step 0 because the exec station only pays for `(ouronet-ns.TS…`), plus the caveat that
the keyset conjunct is **untested during buy-gas and must be smoke-tested on chain**:
`memories/2026-09-15-gas-station-cannot-whitelist-continuations.md`.

**The ruling itself is unchanged.** Owner: *"grief costs 200 it is, the
strongest anti-spam."* The reason is structural and was not previously recorded: the Ouronet gas
station can whitelist `exec` transactions only. The buy-gas message exposes `tx-type` and — for exec
alone — `exec-code`; a `cont` payload exposes **nothing identifying the pact being continued**, so
"pay only for continuations of our namespace" has nothing to test. Allowing conts means subsidising
every defpact anyone has ever started. Kaddex reached the same conclusion
(`Audit/SWP/reference/KADDEX-SOURCE-4.md:35`: `(enforce (= "exec" (at "tx-type" (read-msg))))`).
**The second `LQ|INITIATION-FEE` is the price of that gap, not an oversight** — recorded because it
looks like a double-charge to anyone who finds it later.

**Measured, and it makes the gap retirable:** every multi-step defpact runs end to end inside ONE
transaction — worst case `MTX|C_AddLiquidity` at **415,419 gas against a 2,000,000 budget (21%,
4.8× headroom)**, including harness overhead. Pinned at `<<DPB-01>>` against **half** the budget, so
the collapse stays available. Full analysis: `memories/2026-09-15-gas-station-cannot-whitelist-continuations.md`.

**2. Canon: fix incrementally — and the first increment found that the FIXER IS LOSSY.**
Owner: *"fix incrementally … must make sure you don't break shit up."* Taking that literally and
measuring before touching anything changed the plan.

`tools/skeleton_emit.py` was described (by me, and by `canon_check`'s own footer) as a one-command
fix. **It is not safe to run blind.** Measured across all 15 offenders, whitespace-normalised,
comparing the original against the re-laid output as multisets:

| | |
|---|---:|
| forms moved | 251 |
| forms **deleted** | **0** |
| **comment lines deleted** | **24** |

No code is lost — which is exactly what makes it dangerous, because the result loads and passes the
gate. What it deletes is **audit commentary, and every single line records a prior investigation**:

* `08_ATS` — *"NEVER COMPOSED, and the asymmetry it would close is INTENTIONAL. Investigated
  2026-09-10"* and *"TESTED, AND THE HYPOTHESIS WAS WRONG"*
* `04_RPS` — *"NINE FVT|C>* defcaps were REMOVED here on 2026-09-10 (281 lines)"*
* `11_VST` — *"…close a defect that minted an unreadable nonce"*
* `04_BRD` — *"MODULE-ONLY … deliberately so: declaring it in the interface would [cascade]"*
* `02_INFO-ONE+` — *"DEFECT FIXED 2026-09-14"*

*Deleting "TESTED, AND THE HYPOTHESIS WAS WRONG" is how the next person runs the experiment again.*

**Why nobody could see this:** `canon_check` truncated every file's diff to **eight lines**
(`return diff[:8]`), so seven of the fifteen reported exactly "8" and the real scale was invisible —
and a positional diff cannot distinguish a MOVE from a DELETE, which is the only question that
matters before rewriting live core. Both fixed: it now computes net content loss as a multiset
difference and prints every comment that would be lost, and its footer no longer tells you to run
the fixer.

**Status: the 15 stay as they are.** The options are to move the forms **by hand** carrying their
commentary, or to fix `skeleton_emit` to keep comments attached to the form beneath them — after
which canon becomes a safe one-command job permanently. Until one of those happens, canon is
cosmetic and the annotations are not.

*(superseded — original ruling text)* **2. Canon: fix incrementally.** Owner: *"fix incrementally … must make sure you don't break shit
up."* The 15 files stay enumerated; they are corrected one module at a time with a full gate between,
never bundled with other work.

**3. DPMF: keep as dead material, commentary only.** Owner: *"it's only kept for historical purposes
… leaving as is and adding only commentaries."* A deprecation banner now heads `00_DPMF.pact`
recording the measured state — 0 `create-table` against 5 `deftable`, 0 inbound callers, 13 dead
modref calls, 95,601 bytes — and warning that creating the tables without wiring the callers would
turn an inert module into a live one with dead calls inside it. `<<CONF-06>>` goes red on exactly
that half-migration. **No code was restructured.**

### GS-05 — RECLASSIFIED: correct in form, but it was never a live defect *(CORRECTED 2026-09-15)*

> **This entry previously claimed a consequence that does not exist. The claim is retracted here,
> measured rather than re-reasoned.** The original text said: *"with `DALOS::UR_VirtualToggle`
> turned off, every single-tx door goes free while the defpact door keeps charging full price."*
> **That is false.**
>
> `IGNIS::C_Collect` reads `UR_VirtualToggle` **itself** and wraps the entire collection in
> `(if virtual-gas-toggle ...)` (`02_IGNIS.pact:1829`). With the switch off, **nothing is collected
> on either door, regardless of what the cumulator's `trigger` field says.** The seven hardcoded
> `false` triggers were wrong *as data* — the field means "is virtual gas zero" and they asserted
> "no" unconditionally — but the collector gates independently, so the mis-set field never changed
> what anyone was charged.
>
> **Measured three ways, not argued:**
> 1. Reverting one trigger and re-running `DEFPACT-BILLING.repl`: **identical output**.
> 2. Reverting **all six** and re-running the **whole gate**: **GREEN, 21,701 assertions, 0
>    failures.** No assertion anywhere detects the removal, because there is nothing to detect.
> 3. Regenerating the price sheet from the reverted source: **byte-identical**.
>
> The fix stands — a field should say what it means, and every other cumulator in the codebase
> passes the real reader — but it is a **correctness-of-form** change, not a defect fix, and it
> should never have been counted as one.

**What the switch actually governs, now pinned.** `DEFPACT-BILLING.repl` `<<DPB-05>>` flips IGNIS
collection off, drives the multi-step add-liquidity door, and measures:

```
switch OFF:  quoted = 0.0    charged = 200.0    tax = 200.0
```

Two things nothing had ever asserted:

* **Preview and charge agree at zero under the switch** — the owner's first rule, tested in the one
  global state no fixture had ever entered.
* **The asymmetry tax survives, and should.** The 200 is not gas: it is
  `TFT::C_Transfer ignis-id account vst-sc …` (`20_MTX-SWP.pact:935`), a real transfer of the IGNIS
  **fungible** to the VST contract. The virtual-gas switch zeroes **gas**; it does not stop asset
  transfers that happen to be denominated in the gas token. The first draft of `<<DPB-05>>` asserted
  `total == 0.0`, measured `200.0`, and the right response was to read the code rather than file a
  second defect.

*The general point, and it is the one this whole round keeps producing: an entry that records a fix
without a measurement records a belief. GS-05's consequence was plausible, undisputed for a day, and
wrong.*

#### Original GS-05 entry, retained for the record *(2026-09-14)*

Found while implementing the `RT-F-001` fee split, by reading the line either side of the one being
changed. **All seven** `UDC_ConstructOutputCumulator` calls in `20_MTX-SWP.pact` passed a hardcoded
`false` as the `trigger` argument:

```pact
(ref-IGNIS::UDC_ConstructOutputCumulator 100.0 SWP|SC_NAME false [])
```

`trigger` is the virtual-gas-zero switch: `UDC_MakeModularCumulator` returns `{"ignis": 0.0}` when it
is true. **Every other cumulator in the codebase passes `(ref-IGNIS::URC_IsVirtualGasZero)`** — a
codebase-wide grep for the literal form returned exactly these seven sites, all in this one file.

The consequence is the `RT-A-001` shape again, triggered by an admin action instead of a client
choice: with `DALOS::UR_VirtualToggle` turned **off**, every single-tx door goes free while the
defpact door keeps charging full price. The two doors to the same operation would disagree the
moment the network used a switch it is built to have.

Invisible to the suite because the toggle is **on** in every fixture, so the hardcoded `false` and
the real reader return the same value in every test that has ever run. *A constant that happens to
equal the expression it replaced is not detectable by a test that never varies the expression.*

*Status:* **fixed** — all seven now read `URC_IsVirtualGasZero`. Four were the add-liquidity /
issuance step-0 and rollback collections; three were rewritten wholesale by the `RT-F-001` split.

### GS-06 — the dust sweep tested a global and returned a per-account answer *(FOUND + FIXED 2026-09-14)*

`STOAICO::URC_ClaimableRewards` branched on one condition:

```pact
(if (= (UR_Global7) 1) (UR_Global4) (URC_AvailableRewards account))
```

`UR_Global7` is `unclaimed-count`, a property of the **vault**; `UR_Global4` is the whole remaining
`wstoa-supply`. The branch asks *"is exactly one claimant left?"* and never *"is **this** account
that claimant?"* — so whenever the count happened to be 1, **every** caller was told the entire vault
was theirs. A guard on a global, producing a per-account figure.

**Reached by a legitimate admin action, not an attack.** `unclaimed-count` is set to `nzs-count` only
at inject, so recording a late contribution moves `nzs-count` and leaves `unclaimed-count` behind.
Measured at `RedTeam/[RT-E]_Sequencing.repl` `<<RT-E-001>>`:

    post-stake: unclaimed=1  nzs=3  newcomer-owed=0.000000  newcomer-OFFERED=690.525983

**No theft was possible, and that is exactly why it survived.** `A_Stake` stamps a new contributor's
`last-collected-round` to the *current* round and the collect capability enforces
`(< last-collected-round distribution-round)` — a newcomer is born already-collected for the round
they joined. The money never moved. But the reader also feeds `URCi_Collect` and `INFO_Collect`, so
the preview *told* such an account it would receive the whole vault; and the thing preventing the
theft was a stamp written in a **different function**, with nothing connecting the two.

> **A number that is wrong everywhere except where one unrelated guard happens to stop it is a
> defect, not a defence.** Owner ruling 2026-09-14: a wrong reader is an error whether or not it is
> exploitable.

*Status:* **fixed** — `URC_IzDustSweepClaimant` adds the two missing O(1) conditions (real staker;
not already collected this round). `<<RT-E-001>>` inverts to `OFFERED=0.000000` **and** pins the
non-vacuity half: the rightful last claimant still receives the whole vault, because returning `0.0`
to everyone would satisfy the repair while destroying the dust sweep it exists to perform.

### GS-07 — `P|UR_IMP` raised instead of refusing, in 61 modules *(FOUND + FIXED 2026-09-14)*

`P|UR_IMP` was a bare `read`:

```pact
(at "m-policies" (read P|MT P|I ["m-policies"]))
```

so before **any** module had registered an inter-module policy, it raised
`No value found in table <M>_P|MT for key: InterModulePolicies`. `P|UEV_IMC` is built on it, so in
that window the inter-module gate answered with a raw table error naming a row key rather than
refusing cleanly.

Surfaced by the **X-01** repair: removing the harness registration removed the side effect that had
been creating the row.

**The reader disagreed with its own writer.** `P|A_AddIMP` already seeds the row with
`[(create-capability-guard (SECURE))]` — the module's own capability guard, which no signature can
satisfy and only the owning module's code can bring into scope. The fix makes `P|UR_IMP` default to
the same thing, so the gate's answer is identical before and after the first registration.

*Status:* **fixed in all 61 modules** that hold the function. Checked for uniformity before the
sweep — 60 bodies byte-identical, one carrying an extra `@doc`; all 61 have a nullary `SECURE`; all
61 already used that exact default in `P|A_AddIMP`. The owner's choice of default was not arbitrary:
it is what the codebase already wrote.

**Deliberately NOT defaulted to `[]`.** `UEV_Any` over an empty list is conventionally false, but
that would make the safety of 61 modules rest on a utility's edge-case convention. Seeding the
module's own guard is safe by construction.

### GS-08 — the AQP-RPS dust sweep paid whoever asked *(FOUND + FIXED 2026-09-14)*

Found by the owner asking the right question: *"the audit of the STOA ICO allegedly fixed the dust
sweep following the canonical model of the coin module — can we verify this? because if this is
incorrect, the implementation in the AQP module also might be off."* It was, and worse.

`AQP-RPS::URC_CollectClaimableRewards` (`04_RPS.pact:1867`) branched on counters alone:

```pact
(if (= gc 1) (UR_FVT-RG|AvailableRewards ...)          ;; the WHOLE global vault
  (if (and (= (UR_FVT|FvtClass fvt-id) 0) (= mc 1))
      (UR_FVT-MV|AvailableRewards ...)                  ;; the WHOLE member vault
      (URC_UserTier1AvailableRewards ... deb-user)))
```

`gc`/`mc` are properties of the VAULT and the MEMBER. `deb-user` — the one value identifying the
caller — is bound one line above and **used only in the else-branch**.

**MEASURED, on the deployed stack** (`[6.4]_AQP-TRIPLET-COLLECT` wind-down, ANHD sole claimant
deb=10.0, EMMA fully exited deb=0.0):

    gc=1   emma-claimable == anhd-claimable      <- the reader could not tell them apart
    EMMA (exited) collected the sweep, vault -> 0
    ANHD (rightful sole claimant)  gained 0.0

**Strictly worse than the STOAICO twin (GS-06).** There a `last-collected-round` stamp made the
wrong number unreachable as theft, so only the preview lied. Here **no such stamp exists** —
`UEV_CollectContext` checks pool/FVT/link/ownership and never that the caller is a staker, holds a
claim, or has already collected — and `gc == 1` is a **normal end-of-life state**, not an attack
precondition.

### GS-09 — and the claimant counter could be walked by anyone *(FOUND + FIXED 2026-09-14)*

Exposed by fixing GS-08: with the reader corrected, the same run showed ANHD receiving 0 and the
dust **stranded**. `XI_1|BookCollectUnclaimed` (`04_RPS.pact:3685`) decremented on `deb == 0` alone,
with no check that the caller was ever counted — so a zero-weight account decremented the counter
for somebody else, once per call, for the price of gas. Enough calls and `gc` reaches 1 while honest
stakers are still staked, re-arming GS-08 against them.

*Fixing GS-08 alone converts theft into a fund-lock; the two must be fixed together.*

### Both are losses from a port, and the model is correct

These phases are a **line-by-line port of the Stoa `coin` UrStoa vault** — the comments still name
the steps (*"coin step 1"*, *"coin step 2"*, *"coin step 3"*). The owner's assertion that `coin` is
correct was verified and holds. Two guards were dropped in the copy:

| | `coin` | AQP-RPS (before) |
|---|---|---|
| sweep branch | `(and (= unclaimed-count 1) (> available 0.0))` | `(= gc 1)` — the caller conjunct dropped |
| step 1 on a zero amount | `C_Transmit` → **aborts** (`X_TRANSFER` → `UEV_Amount`) | `(if (<= payout 0.0) (UC_EmptyOc) ...)` → **skips** |

The second is the subtle one and it caused GS-09. In `coin` the abort at step 1 is what makes the
step-3 decrement unreachable for a caller with nothing to collect. Turning the abort into a skip
reads like making a no-op graceful; it exposed a write three steps downstream.

> **A guard can be load-bearing for code it does not mention.** Removing an abort relaxes everything
> sequenced after it.

*Status:* **both fixed.** The repairs follow `coin`'s intent but use each module's OWN counter
semantics, because identical code would have been wrong — `coin` counts users *with unclaimed
rewards* (guard `available > 0`), STOAICO counts *non-zero scores per round* (guard `score > 0 AND
not already collected`), AQP counts *claimants retired when weight hits 0* (guard `deb > 0`). Each
reader now agrees with the writer maintaining its counter — the GS-07 correction again.
`XI_1|BookCollectUnclaimed` additionally requires unsettled `pending`, and PHASE 3 is resequenced
before PHASE 2 so that value is still readable; the two phases touch disjoint state.

**Pinned by `[6.4]_AQP-TRIPLET-COLLECT` `<<TX-AQP-CL04>>`, seven assertions**, including the two a
careless repair would break: the rightful claimant must still sweep, and the vault must still drain
to 0. Returning `0.0` to everyone satisfies "the non-claimant gets nothing" while destroying the
dust sweep.

**WHY THE SUITE WAS GREEN THROUGH BOTH.** The pre-existing assertions checked that the vault
DRAINED (`ar-final`/`mv-final` → 0). **Conservation is satisfied whether the money reaches the
rightful claimant or someone who just left.** This is the third instance this round of the same
shape — `RT-C-001`'s admin gate behind a solvency check, `RT-E-001`'s theft blocked by an unrelated
stamp, and this:

> **A test that asserts an outcome does not assert who caused it.**

### The sweep audit, closed: every counter-triggered payout in the codebase

A codebase-wide scan for the shape — a branch on `(= <counter> 1)` selecting a whole-balance
reader — returns **10 sites, and every live one is now guarded**:

| site | form | status |
|---|---|---|
| `00_StoaSandbox/coin.pact:1661` | `(and (= … 1) (> available 0.0))` | **correct** — the canonical model, and the deployed sandbox copy |
| `genesis/stoa-genesis-4.pact:1521` | same | **correct** — with the pre-fix version commented out at `:1510` |
| `04_RPS.pact:1891`, `:1894` | `(and (= gc 1) (> deb-user 0.0))` | **fixed** — GS-08 |
| `05_STOAICO.pact` | `URC_IzDustSweepClaimant` | **fixed** — GS-06 |
| `0_Stoa/coin-contract/` ×5 | `(= (UR_URV|VaultUnclaimedCount) 1)` alone | **stale snapshots**, not deployed — see below |

**The coin module was audited and fixed, and the evidence is in genesis.** `stoa-genesis-4.pact`
keeps the old unguarded `URC_URV|ClaimableRewards` commented out immediately above the guarded one.
So the repair this family needed was made once, correctly, in the model — and then **not carried
into either port**.

**Five files under `0_Stoa/coin-contract/` still hold the pre-fix form**, including one named
`coin-live.pact`. `IGNIS-PRICING.md` already warned that file is behind the sandbox copy on
bulk transfers; it is also behind on this, which is worse than being behind on a feature.
`MODULE-INDEX.md` lists it as the source for `coin`. They are historical snapshots and are
deliberately NOT edited — rewriting them would falsify the record — but the hazard is now named in
`IGNIS-PRICING.md`.

*Whether STOAICO and AQP were copied from a stale snapshot is not established and is not claimed.*
What is established: the correct form existed, in the model, before both ports carried the wrong one.

### VCT and FVT — checked, clean

`06_VCT.pact` has **no sweep branch at all**; its nearest analogue (`:2550`) is account-scoped and
settles that beneficiary's own pending. `05_FVT.pact` is a facade — `URC_CollectClaimableRewards`
(`:3728`) delegates to RPS — so the RPS repair covers it. All four RPS vaults now share one rule:
**the sweep branch must test the caller, not only the counter.**

## 1.2 Guard reachability — mute, shadowed and dead guards

The single most repeated defect class in the codebase, resting on two Pact facts: **`let` binding
groups are eager**, and **`(fold (and) true […])` does not short-circuit** (verified directly:
`(enforce (fold (and) true [false (enforce false "LATER")]) "FOLD")` raises `LATER`). The
consequence, in the round's own words:

> *A guard cannot protect the expression that computes its own operands. Whether those operands
> come from a `let` above it or from a later conjunct beside it, they run first.*

The caller then receives a raw `No value found in table … for key: |` or `Array index out of
bounds`, naming the row key rather than the rule. **Every positive path works**, which is why
review does not see it: the message is the one part of a guard that no passing test ever executes.

Three sub-shapes, and the third is the one an audit for the first two walks straight past:

- **A — binding above the enforce.** The guard's subject is hard-read in the `let` above it.
- **B — binding above a `with-capability`.** The defcap holds the guard, but the client's `let`
  reads the subject before the capability is acquired.
- **C — inside the `enforce` itself.** A later conjunct of a `fold (and)` hard-reads the value an
  earlier conjunct is validating. *The cheap check IS first; the ordering IS right; the code looks
  correct.*

### 1.2.1 Repaired sites

| # | site | what the caller used to get instead | pin |
|---|---|---|---|
| **G-01** | `13_OUROBOROS.pact` `UEV_Exchange` — both "Ouroboros is not set" and "Ignis is not set" | `DPTF ID \| does not exist` — the role read consumed the very ids the guards tested. Both boot stages produced the *same* raw error, so the staged configuration was unobservable. Fixed by **splitting the binding group** (ids depend on nothing; roles depend on ids; the enforces go between). | `<<TX4.0-CONFIG>>` |
| **G-02** | `10_ATSU.pact` `ATS\|C>RECOVER` — "Invalid Hot-RBT" | `No value found in table … ATS_ATS\|Pairs for key: \|` — `UR_ColdRewardBearingToken` returns BAR, the sibling binding then looks up pair `\|`. Fixed by acquiring the capability **before** the `let`. | `<<ATS-G14>>` |
| **G-03** | `10_ATSU.pact` `ATSU\|C>REDEEM` — same message, same mechanism | Found **because fixing G-02 did not turn the test red**: `ATS-G14` drove Redeem only, so repairing Recover alone left it green. The inverse of the usual signal. | `<<ATS-G14>>` |
| **G-04** | `21_CODEX.pact` `CODEX\|A>REGISTER-IDENTITY` — the 325-char composite-id length check | `Array index out of bounds. Length (0), Index (0)`. The sharpest instance: the length test **was the first conjunct and was already false**, and saved nothing, because the `let` is eager *and* the fold does not short-circuit. | `<<CODEX-G3>>` |
| **G-05** | `00_Demipad.pact:513` `C>DEPOSIT` — "Asset … is not registered to the Demiourgos Lauchpad" | A raw Ledger table key. The clearest instance, because the fix was already in the module three lines up: `UR_CheckRegistration` deliberately wraps its read in `(try false …)`, while its three **sibling** reads of the same row were bare. All three switched to `with-default-read`. | `<<TX-DEP-02>>`, `<<DEMIPAD-G2>>` |
| **G-06** | `04_AQP-BOOT.pact:474` `C_Step6` | An index fault for a **too-short** list; the message arrived only for a too-**long** one — the one case the `at`s survive. Native index faults are recoverable by neither `try` nor `enforce-one`. | `<<DPDC-G10>>` |
| **G-07** | `04_AQP-BOOT.pact:577` `C_Step7` — four list-shape messages | Same ×4. `C_Step9` in the **same file** is the correctly-ordered twin, so the fix was demonstrated in place. | `<<DPDC-G10>>` |
| **G-08** | `11_EQUITY+.pact` `C_IssueShareholderCollection` — "24 IPFS links must be provided" | Not only a message defect: the `let`'s `ico` binding **issues the collection**, so every rejected call **paid for a full collection issuance before the argument was inspected**, and whenever the issuance failed first for its own reasons (a duplicate name, the ordinary case) that error was reported instead. | `<<EQ-G1>>` |
| **G-09** | `05_FVT.pact` `UEV_AddScoreEntityTripletContext` — "Triplet must be issued in AQP-SCORE" | Dead until 2026-09-10: the `let` hard-read `SCR\|T\|Triplet` five times on `<triplet-id>`, even though `URC_TripletExists` is a `with-default-read` written specifically to answer for a missing row. | `<<TX-AQP-FA04>>` |
| **G-10** | `06_DPDC-MNG.pact:287` `C>ADD-QUANTITY` — `(> nonce 0)` | A **partially** shadowed guard, which is why it earns its own row: nonce `0` aborted in `UR_NonceClass`'s row read and never reached the guard, while a **negative** nonce did reach it, because that reader keys on `(abs nonce)` and found a real row. Mute for one input, live for another. | `<<DPDC-G11>>` |
| **G-11** | `02_DPDC.pact` `UEV_Nonce` — all three predicates | Shadowed by `UR_NonceValue → UR_NonceElement`. Hoisted; now live. | — |
| **G-12** | `08_DPDC-S.pact` `UEV_SetClass` — both enforces | Shadowed by `UR_Set`. Hoisted; now live. | — |
| **G-13** | `06_VCT.pact` `VCT\|C>TRUE-FUNGIBLE-VACATE-BATCH` | **A guard that knew and had no voice.** `(gas-ok (URC_TfOwnerArraysGasOk …))` correctly computes `false` for an empty batch, but the sibling binding `(legs (UC_TfLegsFromParallelArrays …))` faults first. The asymmetry proves intent: the Orto and Collectable leg builders already guard `(if (> l 0) …)`; the TF one did not. Four functions made total. | `<<AQP-F6>>`, `<<TX-VCT-N01>>` |
| **G-14** | `01_TS02-C1.pact` `DPDC\|C_BulkTransfer` + `07_DPDC-T.pact` `URCi_BulkTransferCumulator` | The core cap's shape guard is correct; the **Talos wrapper** derived `ids`/`sons` eagerly via `(enumerate 0 (- l 1))`, which for `l=0` is the descending pair `[0,-1]`. Measured matrix: empty list → index fault; more receivers than nonce legs → index fault; **more legs than receivers → the written message arrives.** That asymmetry is what makes it a defect rather than a dead guard. The **cost preview** carried the same fault, so a UI quoting an empty bulk transfer crashed. Fixed by calling the core first (matching `TS01-C1::DPOF\|C_BulkTransfer`, which was always in that order and never mute) and by making the `URCi_` **total** — a `URCi_` may not `enforce`, and an empty transfer has no legs, so it has no cost. Three independent hazards fed one symptom, which is why the first two fix attempts did not clear it. | `<<DPDC-G14>>`, `<<DPOF-G12>>` |
| **G-15** | `04_RPS.pact:2981` `UEV_AddRewardLinkContext` | Sub-shape **C**. `[(!= multiplet-family-id BAR) … (UR_FVT-MF\|Active …) …]` — the third conjunct is a bare `read`, so passing `BAR`, the exact case the first conjunct exists to reject, aborts on key `\|`. Every *other* way to fail that fold does reach the message, which bounded it and hid it. | `<<AQP-G31>>`, `<<GT-12>>` |
| **G-16** | `04_RPS.pact:3028` `UEV_QualitySplitContext` | Same shape: a PLAIN link carries a BAR family id and aborts on the raw table key instead of being told it is not a MULTIPLET ladder. Both hoists **added a new guard, and both new guards were pinned in the same edit** — a hoist that leaves its new message undriven just moves the hole. | `<<AQP-G31>>` |
| **G-42** | `01_DALOS.pact` `GOV\|MIGRATE` — the `GOV\|DALOS_ADMIN` gate | **The 2026-09-14 treasury ruling's own shape, left behind by the sweep that ruling produced.** `(enforce gap "…Pause is online")` ran before the admin compose, and *GAP offline is the normal state*, so in normal operation every caller — admin or stranger — was refused by the business rule and the admin gate was never reached. Identical in kind to `GOV\|WIPE_ALL-TREASURY-DEBT`: delete `GOV\|DALOS_ADMIN` and every refusal is byte-identical. Both composes hoisted above both enforces (`DALOS\|NATIVE-AUTOMATIC` is a C1 `true` with no precondition, so it moves safely). | `<<DALOS-ADMIN-03b>>` ×2, `<<LQD-03pre>>` |
| **G-43** | `01_DALOS.pact` `GOV\|GAP` — same gate | Same shape, weaker reach: `(enforce (!= gap current-gap) …)` refuses a no-op flip before the admin gate, so only a caller asking for the value already held is turned away without authorisation being consulted. Hoisted. The correctly-ordered twin `DALOS\|C>TOGGLE-ACCOUNT-CREATION-STOA` was **ten lines away in the same file** the whole time — which is why this needed a scan rather than a reading. | `<<DALOS-G3>>` |
| **G-44** | `08_DPDC-S.pact` `DPDC-S\|C>MAKE` — "Set-Class {} is not active for Set Composition" | A **partial** shadow: the `let` bound `(iz-active (UR_IzSetActive …))`, which funnels to `UR_Set`'s bare `read`, so an *existing but inactive* class reached the message while a *nonexistent* one died on the raw table key. Set classes are **1-based**, putting `0` — the natural off-by-one — in the mute half. Fixed with a hoisted `URC_SetExists` guard. **The defcap fix alone was NOT enough**, and that is the entry's value: the first raiser was in the **Talos wrapper**, which bound `(nonce (UR_NonceOfSet …))` eagerly *purely to print it in the success message*. Same shape as G-14; fixed the same way, by calling the core first. | `<<TX-SET-010>>` |
| **G-45** | `08_DPDC-S.pact` `DPDC-S\|C>RENAME` — no domain guard at all | Bound `(current-name (UR_SetName …))`, the same hard read, and unlike its sibling never called `UEV_SetClass` — **the module already contained a live guard for this exact input and RENAME was simply not wired to it.** Fixed with the same `URC_SetExists` hoist. | `<<TX-SET-010>>` |

**The reader both fixes needed: `URC_SetExists`** *(added 2026-09-17 under owner authorisation)*. A
`with-default-read` existence check on the sets tables, answering `false` where `UR_Set` aborts —
the blocker these two shared with G-21, and the `URC_TripletExists` precedent applied. Found by a
probe that was building a **fixture**, not hunting a defect: it asked for set-class `0` and died
inside the reader.

A related latent instance is worth recording because it is **worse in kind** than the rest:
`04_RPS.pact:3876` `XE_XI_SettleScoreRps` has the same eager-fold-operand shape **inside an `if`**,
so a settlement plan containing a BAR `fvt-id` would abort the **whole batch settle** instead of
skipping that entry — the opposite of what `(!= fvt-id BAR)` was written to do. It is latent only
because the plan builder does not emit BAR today.

### 1.2.2 Open sites

| # | site | mechanism | pin |
|---|---|---|---|
| **G-17** | `01_DALOS.pact:368` `GAS_PAYER` — "Only for transactions with code" | `iz-single` and `exec-lines` are bound in the same `let`; `(at "exec-code" (read-msg))` raises `Key "exec-code" not found in object: {}` before `iz-single` is consulted. | `<<DALOS-G1e>>`, `<<DALOS-G2e>>` |
| **G-18** | `22_PYTHIA.pact` `A>REVOKE-DUAL` | First act is `UR_DualLinkIzActive`, a hard read. An unknown dual-link key dies in the table read, not a named guard. The sibling `UR_DualLinkIzActiveOrFalse` already exists and would collapse this into the existing message at no cost. | `<<TX007d-02c>>` |
| **G-19** | `22_PYTHIA.pact` `UEV_DualPairForLink` | Degrades on an undeployed half: `(UR_Counterpart standard-apollo)` is a hard read, so a half never deployed aborts with a raw miss naming the **162-glyph row key**. The guard is live for its real case (deployed-but-taken) and useless for the case a caller most likely hits. | `<<TX007e-03>>` |
| **G-20** | `05_FVT.pact:1870` `UEV_AddScoreEntityScoreContext` | The fold contains `(!= aqpool-link BAR)`, but the `let` above binds `expected-swpair = (URC_ResolveScoreEntitySwpair …)`, which **hard-reads the pool table using that same `aqpool-link`** — so a score belonging to no pool aborts on key `"\|"` before any enforce runs. | `<<TX-BOOT-G1>>` |
| **G-21** | `03_AQP.pact:2320` `UEV_AddScorePoolAndScore` | The add-side fold's first conjunct `(= (UR_SCR\|ScoreScoreId score-id) score-id)` is meant to catch a nonexistent score, but that reader is a hard read. The named cause can never produce the named message. Fixing it needs a new `with-default-read` existence reader; `URC_TripletExists` is the in-repo precedent. | `<<AQP-G30>>` (prose) |
| **G-22** | `06_DPOF.pact:2014` `UEV_ParentOwnership` | `(parent (URCv_Parent id))` is bound eagerly and reads the properties table, so the "Sleeping LP Tokens not allowed" enforce — **moved here specifically to be reachable** — is now shielded by the very function it was extracted from. The DPTF twin enforces before its read and is pinned. | `<<DPTF-G5>>` (the working twin) |
| **G-23** | `08_ATS.pact` / `06_DPOF.pact` `UEV_RewardBearingTokenExistance`, HOT branch | The `cold-or-hot` flag routes into `DPOF::URC_IzRBTg`, which opens by asserting the id is a DPOF. A cold RBT is a DPTF, so the lookup **aborts** instead of answering `false`. Both cells of the hot column are unreachable — including the one that should legitimately succeed. | `<<ATS-G1>>` |
| **G-24** | `04_RPS.pact:3027` `UEV_QualitySplitContext` "Reward link row must exist" | A **partial** shadow that survived the G-16 repair: `UR_FVT\|OwnerKonto` still aborts for a missing FVT, so the guard is reachable only with an *existing* fvt-id that fails its own condition. Currently the single remaining hit from `_shadowed.py`. | — |
| **G-25** | `09_U_ATS.pact:649` `UEV_CRF\|FeeArray`, via `ATS\|C_SetColdRecoveryFees` | Index sub-shape: a later conjunct does `(at 0 fee-thresholds)` while an earlier one measures the length. A **length mismatch** — thresholds supplied, fee array short, far likelier than passing nothing — faults on the index instead of the sentence written for it, **which the function already contains**. *A validator returning an index fault instead of its own message is the worst version of this: rejecting bad input is its only job.* | `<<EL-5>>`, `<<EL-5b>>` |
| **G-26** | `01_DALOS.pact:397/414/425` `GAS_PAYER` exec-code folds (×3) | Same index sub-shape on `exec-lines`. | `<<DALOS-G2e>>`, `<<DALOS-G2f>>` |
| **G-27** | `04_RPS.pact:3919` | The one remaining `[read]` hit from `_foldeager.py`: a later conjunct `(= (UR_FVT\|FvtClass fvt-id) 0)` hard-reads what an earlier conjunct guards. | — |


### 1.2.3 Guards that are dead, and whose stated rule is therefore unenforced

Distinct from the class above: the input never reaches a *wrong* error, because the check is a
no-op or a duplicate.

| # | site | mechanism | status |
|---|---|---|---|
| **G-28** | `01_DALOS.pact:377` `GAS_PAYER` form count | `(>= n 1)` is enforced on the line above, and `(fold (or) false [(= n 1) (= n 2) (>= n 3)])` then covers every remaining integer. It **reads like a whitelist of accepted shapes and is a tautology.** | open, annotated |
| **G-29** | `01_DALOS.pact` `GAS_PAYER` nested `enforce-one` messages | Every `enforce`/`enforce-one` nested inside the outer `enforce-one` is **mute** — Pact discards a failed branch's message and raises the outer one, so a caller always sees "Payable Modules / form count not satisfied". Those strings document intent; they are not diagnostics. | open, annotated |
| **G-30** | `02_SCORE.pact:1110` `SCR\|XE>UPDATE-LP-STAKE-ORTO-LP` | A **tautology**: the client derives the compared value from `UR_NoncesSupplies` (total), which folds the very reader the guard compares against, so it reduces to `(= x x)`. **One word in a reader name** — `UR_AccountNoncesSupplies` vs `UR_NoncesSupplies` — is the whole difference between live and dead, and the two enforces look identical at the site. | open, annotated |
| **G-31** | `06_VCT.pact` `URC_Vacate{Collectable,Orto}LegBeneficiaryOk` (×2) | **Key-echo tautologies.** `beneficiary-id` is a *component of the lookup key*, and the reader is a `with-default-read` whose default object is built from the key — so on a present row the stored column *is* the key, and on an absent row the default echoes the argument back. The function cannot return false; confirmed live. The binding it describes is still enforced, by the balance checks. | accepted, annotated |
| **G-32** | `00_Demipad.pact:575` `DEMIPAD\|C>WITHDRAW` type enforce | Provably dead: `C_Withdraw` binds `(URv_Funds asset-id type)` before entering the capability, and that reader opens with the **identical predicate**. This is the architectural deviation (*state-dependent enforce in a reader*) being the **root cause** of a dead guard found independently by the coverage gate. | **ruled KEPT** — `<retrieval-amount>` is a parameter of the `@event` capability, so moving the read inside would change an event signature indexers consume |
| **G-33** | `09_U_ATS.pact` `UEV_AutostakeIndex` guard 2 | Two problems stacked. (a) `(contains ats aipc)` asks whether the **list** `["$" "¢" "£"]` contains the whole atspair — i.e. whether the name *is* one of those characters — while the message says "contained a prohibited character", a substring test; `"AB$CD"` sails past. (b) `¢` and `£` are non-ASCII and are eaten by the charset guard first, so **exactly one string in the universe** (`"$"`) can make guard 2 fire. | **fixed 2026-09-15** — see §1.1d | `<<UTIL-06>>` |
| **G-34** | `16_SWPI.pact` `UEV_SwapData` count guard | **Unreachable for well-formed requests** — with distinct inputs, `l2 = l3` forces the output to be an input, so the "output cannot be an input" guard fires first. What reaches it is a **duplicated** input list, because nothing in the validator rejects duplicates. The real exposure: `[a a]` into a 3-token pool — a swap naming the same token twice, **under** the bound — is accepted outright. | **fixed 2026-09-15** — see §1.1d | `<<SWP-G1>>` |
| **G-35** | `15_SWP.pact` `SWP\|S>RT_OWN` | Shadowed **by guard order**, not by a read: the Elite-tier check sits in front of the ownership flag, so `UEV_CanChangeOwnerON` is unreachable from the client until the tier is cleared. | accepted, pinned | `<<SWP-G21c>>` |
| **G-36** | `02_SCORE.pact:1282` DPNF stake amount | Shadowed cross-module: `DPDC::UEV_NonceQuantityInclusion` checks the holder identity upstream, which for an NFT is the same fact. Predicted reachable; **proved not, by running**. | accepted, annotated | `<<TX-AQP-NF01>>` |
| **G-37** | `02_SCORE.pact:805` `SCR\|C>ISSUE-SF-SCORE-DEFINITION` | Message claims existence — *"score **must exist**, sft-equality false, nonce/value lists aligned…"* — but the `let` above binds `UR_SCR\|ScoreOwnerKonto` / `ScoreScoreId` / `ScorePrecision`, all bare `read`s. A missing score dies in the table, not the sentence. **Found only after `_eagerlet`'s 300-char window was fixed**: the message sits past 300 characters, so the existence test could not see it. | `;;PRODUCED-TRIAGED` |
| **G-38** | `02_SCORE.pact:884` `SCR\|XI>X_ISSUE-NF-SCORE-DEFINITION` | *"score **must exist** as DPNF (class 4)…"*. Two reasons it is not actionable alone: the **first raiser is upstream** (`UEV_NonFungibleScoreDefinition` opens with `UR_SCR\|ScorePrecision`), so defaulting the reader beneath this guard changes nothing a caller sees; and the readers are shared with the previews (below). | `;;PRODUCED-TRIAGED` |
| **G-39** | `02_SCORE.pact:943` `SCR\|C>CREATE-BOOST-LINK-SCORE` | *"boost-score-id **must exist**, be non-BAR, not equal this score-id…"*. Same shape, same shared readers. | `;;PRODUCED-TRIAGED` |
| **G-40** | `02_SCORE.pact:980` `SCR\|C>ISSUE-TRIPLET` | Triplet row-id equality fold over three scores; each `…RowSid` is a bare read, so any one missing triplet member aborts before the fold's own message. | `;;PRODUCED-TRIAGED` |
| **G-41** | `05_FVT.pact:1982` `UEV_AddScoreEntityTripletContext` | *"Invalid AddScoreEntity triplet: row **exists**, links, or swpair mismatch"*. **This is G-20's untouched twin** — `UEV_AddScoreEntityScoreContext` was ledgered by hand in the same file and this one was not. The twin-divergence pattern §1.1d already has a section for, arriving in the guard-reachability class. | `;;PRODUCED-TRIAGED` |

**G-37 … G-41 share ONE root cause and ONE blocker with G-20 and G-21**, and are recorded together
for that reason. The readers (`UR_SCR\|Score*`, `UR_FVT\|*`) are **shared with the `INFO_` previews**,
and `Stage_02/[6.5]_AQP-INFO.repl` is **deliberately fixture-free** — it passes `"SCR-x"` / `"DPNF-x"`
to all 83 AQP readers on the sound principle that AQP prices are argument-independent — and **pins
those aborts as findings**. Defaulting any shared reader turns a pinned `expect-failure` red. That is
the same blocker §7.3 records for RT-K-007's preview half, and the same design question sits inside
it: making AQP previews validate ids needs anchor, score and boost-class fixtures for every one of
the 83.

**What is new here is the COUNT, not the shape.** G-20 and G-21 were found by hand and ledgered as
two sites. The class is **seven**, and five were invisible because the instrument was truncating the
guard it was reading (§7.2a). One of the five is the direct twin of an already-ledgered site — which
is the strongest available evidence that hand-finding had been sampling this class, not enumerating
it.

> **Not counted as defects.** 31 further `enforce` sites carry a `;;UNREACHABLE` annotation with a
> proof at the source and are **correct fail-closed backstops** — `05_DPTF.pact:951/971/1004`,
> `03_DPDC-C.pact:279/282/840`, `02_SCORE.pact:995/1021/1122/1305` (shadowed by an upstream
> validator, kept as cross-module defence in depth), `05_FVT.pact:3656/3696` (**post-condition
> self-checks**, which no *argument* can trip), `22_PYTHIA.pact:1353/1377` (an atomicity backstop
> reading through `(try false …)`), `02_IGNIS.pact:1007` (the value is normalised by a sanitising
> constructor), `07_DPDC-T.pact:356`, `01_ANK.pact:466`, `04_STOICPAY.pact:251` (a vestigial
> sentinel branch), and others. The round's rule: **annotate only when no state could ever reach
> the guard; when it is unreachable because an *invariant* holds, drive the invariant false and
> execute it instead** — an `;;UNREACHABLE` note is a claim about today's call graph and goes stale
> silently the first time someone adds a writer (applied at `01_DALOS.pact:1215`, `<<DALOS-G8>>`).

## 1.3 Arithmetic, list handling and empty input

Three Pact facts do most of the damage, and all three are counter-intuitive:

- **`(enumerate 0 -1)` is `[0, -1]`, not `[]`.** `enumerate` counts *down* when `from > to`, so the
  idiom `(enumerate 0 (- (length xs) 1))` on an empty list yields a **two-element** index list and
  the first step does `(at 0 [])`. **153 sites** use the idiom; ~84 are safe only because this
  codebase spells "none" as a one-element `[BAR]` sentinel rather than `[]`. **The danger signal is
  a `filter` (especially `UC_RemoveItem`) or a raw caller parameter feeding the idiom** — that is
  where a list escapes the sentinel convention. `try` does **not** catch an out-of-bounds index, so
  a caller cannot defend itself; the guard has to be in the callee.
- **Pact's object `+` gives precedence to the LEFT operand** on key collisions.
- **`or` and `and` are binary.**

| # | site | mechanism | status | pin |
|---|---|---|---|---|
| **A-01** | `05_DPTF.pact` `XE_UpdateRewardToken` | **Token-bricking, permanent and un-repairable.** "None" in the `reward-token` column is `[BAR]`, never `[]`. The ADD branch understood the sentinel; the REMOVE branch used `UC_RemoveItem` = `(filter (!= item) in)`, which on the last remaining pair yields a bare `[]`. `URC_IzRT` compares against `[BAR]`, so an emptied token answers **TRUE while holding no pairs** — every transfer then routes into `TFT::URCx_CPF_RT`, hits `(enumerate 0 -1)` and faults. Un-repairable because the ADD branch opens with `(at 0 rt)`, which also faults on `[]`. Reachable through the ordinary `ATS\|C_AddSecondary` client path (verified live). The `(> rt-position 0)` guard in `ATSU\|C>X_REMOVE-SECONDARY` does **not** protect it — that guards the **ATS pair's** reward-token list, a different list from the DPTF's list of pairs. *Two lists, one guard, and the guard is on the wrong one; both are called "reward token", which is exactly why it read as covered.* | fixed | `<<ATS-F1>>` — written as an **invariant sweep** over every reward token on chain, not a replay |
| **A-02** | `01_TS02-C1.pact` + `07_DPDC-T.pact` bulk transfer | See G-14. | fixed | `<<DPDC-G14>>` |
| **A-03** | `06_VCT.pact` `UC_TfLegsFromParallelArrays` + 3 siblings | See G-13. All four zip parallel arrays, so all four need the index and all four were non-total. | fixed | `<<AQP-F6>>` |
| **A-04** | `06_VCT.pact` `UC_VacateDecimalAmountsToIntegers` | Two functions doing the identical job and agreeing on every non-empty input; on `[]` one returns `[]` and the other faults. **Not a live bug** — `UC_MergeVacateNonceRowIntoLegs` always builds ≥1 leg — but a footgun armed for whoever next changed the leg builder. Fixed as a **delegation**, collapsing the duplicate so the two cannot drift. | fixed | `<<AQP-F3>>` |
| **A-05** | `03_DPDC-C.pact` `XIv_MappedCreditOrDebitDPDC` | Two empty lists are equal, so they **pass** the arity enforce; the map below then runs over `[0,-1]` and dies. The empty call does not no-op. | open, pinned as-behaves | `<<DPDC-G19>>` |
| **A-06** | `06_DPDC-MNG.pact` `URC_FilterAccountViableNonces` | Exploded on an empty nonce list. *"Never triggered before because nothing ever re-read a fully-wiped account; the Hydra 're-plan from remains' flow does exactly that."* | fixed | — |
| **A-07** | `09_TFT.pact` `URCi_MultiTransferCumulator` (+ `MultiBulk`, `UnityBulk`) | The root of P-15. Six sibling cumulators were pinned side by side: the three **size-arithmetic** ones return 0.0 on empty; the three **index-iterating** ones fault. `URCi_BulkTransferCumulator` returns 0.0 but is a **dispatcher** — safe only because that input routed to a size-arithmetic branch; its `what-type 2` branch delegates to `UnityBulk`, which faults. | **fixed 2026-09-15** — see §1.1d | `<<TFT-MT1>>`, `<<TFT-MT3>>` |
| **A-08** | `2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact` `A_Fix01` | **A mis-tiled mint plan.** The minter encodes its plan as literals in one-line wrappers; two ladders (`A_StepNN → C_Spawn` mints, `A_FixNN → C_Fix` rewrites) are identical rung-for-rung, 24 rungs each, **except rung 1**: `A_Fix01` read `1 100` against `A_Step01`'s `1 70`. Two consequences: Legendary 71–100 is covered **twice** (Fix totals 1530 positions against Spawn's 1500), and — the dangerous one — `C_Fix` enforces `(= (length mdm) number-of-positions)`, so the rung size *is* the caller's list size, and **70 is the per-transaction gas budget**, which is the entire reason the ladders carry split `a`/`b` rungs at rarity boundaries. `A_Fix01` was the one rung that could fail to fit in a transaction on chain. **No `.repl` could have caught it** — a REPL can only execute a rung, and nothing in the suite executes the `A_Fix` family at all; even full execution coverage of `C_Fix` would not have found it, because `C_Fix` is correct and the defect is in the arithmetic of the plan handed to it. | fixed | `REPL/tools/_ladder.py`, a static tiling check wired into `_gate.py` as a hard failure |
| **A-09** | `03_AQP.pact` `UDC_AQP\|SchemaWithScoreSlots` | `(+ pool {…seven slots…})` — Pact's object `+` gives the **LEFT** operand precedence on key collisions (verified live), and the pool row already carries all seven slot keys, so **every supplied value was discarded and the function returned its input unchanged**, flatly contradicting its own `@doc`. *"It fails the quietest way possible, by returning something that looks exactly like a valid row."* Found by writing the first test the function had ever had — aimed at an off-by-one across seven near-identical branches, it failed on the first assertion instead. A sweep of the six other `(+ <row> {…})` sites found **no other instance**; the discriminator is *does the LEFT operand already carry the key being merged in?* | fixed | `<<AQP-F10>>` |
| **A-10** | `05_FVT.pact:1936` `UEV_AddScoreEntityTripletContext` | **Pact's `or` is binary.** A three-argument `or` raises `Attempted to apply a closure to too many arguments` instead of evaluating — so the **admitting** membership modes failed identically to the refusing one, and **no non-mosaic FVT could admit a triplet in any mode**. A functional break, not a bad message. Fixed to `(fold (or) false [...])` per owner ruling; two such sites already existed in the same module. Exactly one instance codebase-wide, so no detector was added. | fixed | `<<GT-16>>` §03, which drives all four modes plus the mosaic short-circuit |

**Why A-10 survived is the general lesson of this class:** the broken expression is the second
argument of `(or (UR_FVT|Mosaic fvt-id) <this>)`, the outer `or` **short-circuits**, and every FVT
built so far is mosaic. *The defect sat behind a `true`.*

## 1.4 State machine, lifecycle and permanently-locked value

| # | site | mechanism | status | pin |
|---|---|---|---|---|
| **S-01** | `05_STOAICO.pact:496` `XI_CollectFor` | **A vault deadlock, severe, and still open.** The function mints the account's urSTOA **unconditionally** and only then guards the *delivery* with `(if (!= urSTOA-supply 0.0) …)`. `DPTF::UEV_Amount` refuses a zero-amount mint, and an account's urSTOA entitlement is zeroed by its **first** collect — so from its second collect onward the whole transaction aborts while real wSTOA rewards are still owed (probe: one staker with 0 urSTOA and ~309 claimable wSTOA, against a global urSTOA pool of 245,932 — per-account, not the ICO running dry). It is a deadlock rather than a nuisance because all three exits close at once: `C_Collect` aborts, `AA_FlushUncollected` shares `XI_CollectFor` and fails identically, and `A_Inject` is barred while `unclaimed-count != 0`. **The vault stops paying and cannot be restarted from any entrypoint.** The one-line fix is the guard the delivery already has; `IGNIS::C_TransferDalosFuel` documents exactly this lesson in its own `@doc` — it was simply not applied here. | **FIXED 2026-09-14** -- the mint moved inside the guard the delivery already had, and the wSTOA leg guarded on the same principle. Verified live: the stranded 309.474016486404 wSTOA reached the staker, and `unclaimed-count` fell, unblocking the inject barrier. | `<<TX-TAL>>` |
| **S-02** | `11_VST.pact` `VST\|C>MERGE` / `VST\|C>SLUMBER` | **Permanently unrecoverable value, and it reported success.** `XIv_MergeNonces` branches correctly on `vzh-tag` (2 = SLEEPING writes `{release-amount, release-date}`, 3 = HIBERNATING writes `{mint-time, release-date}`), but **neither cap checked what kind of DPOF it was handed** — so the metadata shape was decided by which client the caller picked. A slumber-merged sleeping nonce then fails Pact's **runtime typecheck** on the way into `C_Unsleep`, *before any `enforce` is consulted*, and `C_Unsleep` is the only release path. On the suite's own chain, `Z\|MOCKA` nonce 3 was in circulation, held by a real account, fully matured, carrying **200.0 of real value, and permanently un-unsleepable**. | fixed — kind guards on the two **minting** caps, deliberately **not** on the repurpose pair, which is the only exit for rows already minted wrong | `<<VST-G7>>`, `<<VST-09>>`, `<<VST-11>>` |
| **S-03** | `04_BRD.pact:197` `BRD\|DEFAULT` | A **`defconst` holding a single load-time timestamp**. `genesis` and `premium-until` are BRD's own *deploy* time, shared by every branding entity ever issued — so `genesis` is useless as a birth date and **every never-upgraded entity starts with premium already lapsed**. | fixed (`genesis` stamped per issuance; `premium-until` set to a `BRD\|NO_PREMIUM` sentinel of 1970-01-01) | `<<SWP-G24>>` |
| **S-04** | `04_BRD.pact:442` `XE_UpgradeBranding` | **Paid premium consumed by the past.** `(add-time premium seconds)` extends from the **stored** date, never from now — correct for a live subscription, wrong for a lapsed one, which S-03 made universal. Measured end-to-end: premium advanced by exactly 2,592,000 s and was **still in the past**, the flag was set to 1 (BLUE) so other code reads the entity as premium, and second and third paid upgrades were both allowed. Real STOA is spent (two `coin.TRANSFER` legs, ≈19.1 + ≈57.4). | fixed by clamping the extension base to `now` | `<<SWP-G24>>`, which also pins the **other** branch of the clamp so the fix cannot drift into confiscating a renewal's remaining days |
| **S-04b** | `04_BRD.pact` `BRD\|C>UPGRADE` fifth guard | A **coverage hole caused by a defect, not by a missing fixture**: while premium was always behind the clock, `remaining` was always negative and the 15-day threshold guard could never fire. Repairing S-04 made it reachable for the first time. | fixed + pinned; BRD now 5/5 guards pinned | `<<SWP-G24>>` |
| **S-05** | `08_ATS.pact:883` `ATS\|C>ADD-HOT-RBT` | The exclusion list read `["V|" "Z|" "H"]` while the tested value is `(take 2 hot-rbt)` — **always two characters**. The third entry is one character, so `H|` never matched and **hibernation tokens were not excluded at all**, contrary to the comment directly above it. Every other prefix test in the tree writes the pipe. | fixed | `<<ATS-G15>>` |
| **S-06** | `06_DPOF.pact` `XI_SwitchCreateRole` | Re-derived "who is the previous holder" via `UR_Verum4` **after** `XI_UpdateVerum4` had already overwritten it with the new holder, so the revoke targeted the new holder and **cancelled itself** — "move" only ever GRANTED. A single move cannot detect it; it takes two consecutive moves. | fixed | `<<DPOF-MCR>>` (audit #2C) |
| **S-07** | `10_DPDC-N.pact` via both Talos modules, `C_RemoveSetNonceScore` | `nost` = *NoNCe-Or-SET*. Both `DPSF\|` and `DPNF\|` `C_RemoveSetNonceScore` delegated to `C_UpdateNonceScore`, handing it a **set-class** integer down the **nonce** path — so removing a set-nonce score targeted `UR_NativeNonceData id son set-class` instead of the set row. Found only by tracing delegation **for pricing**; **`ZALL` was green with the bug present and two REPLs exercise the path.** | fixed (rerouted; no price change — both bill 22 through the same shared reader) | — |
| **S-08** | `05_FVT.pact` `UEV_InjectContext` / `C_Inject` | **Injecting into a pool with no stakers reverted**, stranding the operation: vault/treasury required `denominator > 0` and farms required `s-fresh > 0`. The revert *looked* like a correct guard ("don't distribute to nobody"); no test ever injected into an emptied pool because every fixture staked before injecting. A near-miss found in the same pass shaped the fix: had the escrowed amount been folded into `available-rewards`, the last-claimant **dust sweep** — which pays the sole remaining claimant the entire `available-rewards` — would have let a *prior* cohort's last claimant sweep rewards escrowed for a future cohort. | fixed — guards removed, `zombie-rewards` added as **its own field**, flushed on the next non-zero inject | `deb-staleness-proof.repl` `TX-AQP-DEB10` |
| **S-09** | `02_SCORE.pact` `C_EnableDebBoost` | Structurally irreversible: **no disable function exists at all.** | accepted | `@doc` IMMUTABLE tier, pinned |
| **S-10** | `02_SCORE.pact:744` `C_ControlScore` | `can-upgrade` is a **one-way door** — the operation writes its own precondition, and re-enabling control needs the control operation the flag just disabled. | accepted | `<<AQP-G39>>` |
| **S-11** | `18_SWPLC.pact` `UEV_RemoveLiquidity` | Full pool drain to zero is permitted deliberately; the `@doc` argues gating removal on the owner's switch *"isn't a safety mechanism, it's a trust violation."* The resulting empty state is reachable but **not repeatable**. | accepted | `<<STAGEZ-20>>` |

## 1.5 Authorisation and architectural boundary

| # | site | mechanism | status | pin |
|---|---|---|---|---|
| **X-01** | `01_DALOS.pact` `P\|UEV_IMC`, seeded at `Stage_01/[2.1]_Dalos.repl:220` | **FIXED 2026-09-14 — and the finding NARROWED first.** The genesis sequence registered the **master keyset itself** as a DALOS inter-module policy, so `P\|UEV_IMC` (a `UEV_Any` over that list) passed for any holder of the master key, reaching `DALOS::C_RotateStoa` directly and **unbilled**. On review, that registration appeared in exactly ONE place in the repository — `Stage_01/[2.1]_Dalos.repl` — and in **no genesis payload**: the deployed system never had the exception, so the red team's "live hole in *Talos is the only supported client path*" **overstated it**. What existed was an audit harness weaker than the system it audits, and it was load-bearing: five guard-type assertions called `ref-DALOS::C_Rotate*` directly while carrying the **Talos** entrypoint names in their labels. Owner ruling: the mechanism is correct, but RotateStoa must pass through Talos. Registration deleted; the five assertions re-homed on the Talos path at `[6.12]_DALOS-ADMIN.repl` `<<TX-DA-004>>`, where they now also cross the billing leg. Blast radius **measured before moving anything**: deleting the line produced exactly 10 failures — those 5 assertions, counted twice — and **no other failure in the 21,732 the suite executed at that moment** (the headline is now 21,511 — see below). | **fixed** — `<<CONF-01>>` and `<<RT-B-001>>` now assert the refusal, each with a non-vacuity arm proving the Talos route still works and, in `CONF-01`, that it is billed | `<<CONF-01>>`, `<<RT-B-001>>`, `<<TX-DA-004>>` |
| **X-02** | `01_TS01-A.pact` `ORBR\|A_Fuel` | Written as `(with-capability (SECURE) …)` where that module's `SECURE` is `(defcap SECURE () true)` — a trivially self-granting cap — while its own `@doc` said *"can only be used by the Admin"*. **Verified by calling it with only a non-admin key signing: it succeeded and billed her 87 IGNIS.** Every other `\|A_` entrypoint composes `P\|ADMINISTRATIVE-SUMMONER`; this was a single-identifier outlier. Not theft — the STOA reaches the Liquid Index either way — but **it lets an attacker force an index move at a timing of their choosing**, which is valuable to anyone holding a position either side. | fixed. The obvious fix (swap `SECURE` for the admin cap) **is wrong and the suite caught it** — `XI_DirectFuelSTOA` does `(require-capability (SECURE))` internally; the correct shape is *admin cap gates, `SECURE` still granted inside it* | `<<CONF-04>>`, `<<CONF-05>>`; detector `admin-gate-terminal` |
| **X-03** | `02_DPDC.pact:1365` `XE_DeployAccountWNE` | Missing `P\|UEV_IMC`, unlike its immediate neighbour `XE_U\|Rnaq` — a forward-module entrypoint with no inter-module gate. | fixed | — |
| **X-04** | 14 ops across 4 families | A **gas-model lie**: a single `C_`/`A_` prefix promises bounded cost while the call tree reaches a heavy `URH_*`/`URHC_*` scan. `DPOF::C_WipeHeavy`'s own docstring reads *"|Heavy| reffers to the usage of expensive functions like `select` or `keys` (that arent meant to be used in transactional context)"* — and it carried a single `C_`. **The prefix contradicted the docstring inside the same function.** Found by `_heavy.py` over a 15,863-edge whole-program call graph; a per-member scan cannot see it, because the doubling rule is a claim about a call *tree*. | fixed — renamed to `CC_`/`AA_`, 126 replacements across 30 files, because the names are also IGNIS price-table keys | `single-reaches-heavy` = 0 |
| **X-05** | `06_VCT.pact` neighbourhood, `URC_AqpOwnerKonto` | Maps `0→SWP, 1→DPTF, 2→DPOF, 3→DPSF, else→DPNF` with **no range check**, so class 9, 400 and -1 all silently resolve as DPNF and the owner check on the line above does not stop a corrupt row. Without the `06_VCT:537` backstop a corrupt row would be vacated as the wrong class, against the wrong tracker tables. | accepted, backstop retained and pinned | `06_VCT:537` |

## 1.6 Missing validation

| # | site | mechanism | status | pin |
|---|---|---|---|---|
| **V-01** | `00_Demipad.pact:742` `UC_SlippageFactor` / `URC_Acquire` | **Unguarded negative slippage.** `URC_Acquire` pads each signed `coin.TRANSFER` cap by `(1 + slippage/100)`, which has no non-negative guard, so a negative slippage **shrinks the ceilings below the true cost** and the transaction can only fail — at the coin layer, with "Managed capability not installed", naming neither DEMIPAD nor slippage. What makes it real: the value most likely to be passed by mistake is **-1.0**, the documented "slippage off" sentinel **for the sibling `max-cost` argument in the very same call**. | **fixed 2026-09-15** — see §1.1d | `<<TX-ACQ-02>>` |
| **V-02** | `02_IGNIS.pact` `IGNIS\|C>ROYALTY` via DPDC collectable transfer | **The creator cannot be the patron.** The transfer pays an IGNIS royalty patron → collection creator; with the creator as patron the leg becomes a self-payment and the cap rejects with "Sender and Receiver must be different", naming neither royalty nor the collection. The operational shape is ordinary: **the launchpad operator paying gas for their own sale IS the creator.** `UC_CleanseAggregatedRoyalties` already drops zero-royalty entries; dropping `creator == patron` entries the same way would close it. | **fixed 2026-09-15** — see §1.1d | `<<TX-ACQ-02>>` |
| **V-03** | `16_SWPI.pact` `UEV_SwapData` | See G-34 — duplicated input tokens under the count bound are accepted outright. | **fixed 2026-09-15** — see §1.1d | `<<SWP-G1>>` |
| **V-04** | `06_U_DALOS.pact` vs `09_U_ATS.pact` `UEV_Fee` | **Two same-named validators, opposite verdicts on one input.** `U\|ATS::UEV_Fee` accepts `0.0 ≤ fee ≤ 999.0` at 4 dp; `U\|DALOS::UEV_Fee` accepts only `-1.0` (the "no fee" sentinel), `0.0`, or `[1.0, 999.0]` — so **0.5 falls in a hole**. A caller choosing between them cannot tell from the names. | **fixed 2026-09-15** — see §1.1d | `<<UTIL-10>>` |
| **V-05** | `19_SWPU.pact` / `SWP\|C_SmartSwapWithSlippage` | The slippage guard compares the caller's floor against the **fee-less hop quote**, not the delivered amount, so the delivered output can be below the caller's floor while the swap executes. Measured on the suite's own 6-hop route: 5.0 in, fee-less quote 4.999878, caller's 1% floor 4.949879, **actually delivered 4.541454** — 0.408 below the floor, 8.2× the chosen tolerance. The shortfall is the route's fee drag, which scales with hop count, precisely what a caller choosing a percentage cannot see. Separately, a **breached** bound **returns a message, it does not revert**; state is untouched and the patron is charged no IGNIS. | accepted / design — code and quote agree, and the hazard is at the UI boundary (`UC_SlippageMinMax` returns `[min max]`, shaped exactly like "minimum you will receive"); the soft no-op and the zero billing are both pinned as desired | `<<SWP\|TX 054-02>>`, `<<SWP\|TX 054-03>>` |
| **V-06** | `05_STOAICO.pact` | Two `@doc`-claimed admin gates on **money-moving vault mutators** had never been verified by any test. Invisible because `_docclaims.py`'s AUTHORITY regex matched too few verbs — *"Can only be DONE by the Admin"* did not match. Widening it took the tier from 7 claims to 15 and surfaced these two. | closed — both verified | — |
| **V-07** | `15_SWP.pact` `SWP\|C_UpdateFee` | A documented 0.0001–320.0 promile bound with no assertion behind it. | closed — both edges pinned | `<<SWP-G20>>` |

## 1.7 Client-facing diagnostics

Easy to dismiss and should not be: two of its members **abort the transaction**, and one made a
cost preview unusable for every input. Three shapes, ordered by how loudly each fails, each now a
regression detector that must stay at 0.

| # | shape / site | mechanism | status | pin |
|---|---|---|---|---|
| **M-01** | `(format "…")` with **no argument list** — 5 live sites | Pact's `format` takes a template *and* a list; given one argument it is an arity error resolving to a closure and the caller dies with `Expected Pact Value, got closure or table reference`. Strictly worse than the others because it also appears on **success paths, where `enforce`'s lazy message cannot hide it**. Sites: `08_ATS.pact:883` (guard fired, then died on its own message); `12_LIQUID.pact:125`; `03_DSP+.pact:360` (a *return value* for "nothing to mint"); `01_DPL-UR.pact:2430` (UI stage text); and `02_INFO-ONE+.pact:2465`, `INFO_ATS\|Cull`'s description — **broken for every input, always, so the op was unpriceable by any client.** *"Every one of the five sits on a branch tests do not reach — that is the mechanism, not a coincidence."* | fixed (all five; `format` dropped, since none of the templates contained a `{}`). Two further sites in dead `00_DPMF.pact` carry a `{}` **and** no args, so dropping `format` would print the brace; deliberately left | `<<ATS-BRD>>`, `<<LQD-03pre>>`; detector `format-no-arglist` |
| **M-02** | `15_SWP.pact:466` `SWP\|S>RT_OWN` | The message was written as a bare tuple `("…{}" [args])` with the `format` call omitted, so a tier rejection surfaced as `Cannot apply value to non-closure`. Survived because **`enforce`'s message argument is lazy** — never evaluated until the guard fires, and this guard had never fired in a test. Found **by accident**, while trying to pin a different guard twelve lines below it. | fixed | `<<SWP-G21>>`; detector `enforce-msg-not-format` |
| **M-03** | `11_VST.pact:686` `ATSU\|C>BRUMATE` | A bare string carrying two `{}` placeholders and **no `format` call at all**, so the caller saw the braces verbatim. The variant that **fails safe and silent**, which is exactly why it survived longest. | fixed | `<<ATS-G18>>`; detector `enforce-msg-bare-template` |
| **M-04** | `12_LIQUID.pact:125` `GOV\|MIGRATE` | The guard enforces `gap` (pause **ON**) while the sentence said **"offline"**. Five sites elsewhere use "online" for pause-on, so the convention was unambiguous. **Found only after M-01 was fixed at the same line: defect 1 hid defect 2, because a message that never renders cannot be noticed to be wrong.** | fixed | `<<LQD-03pre>>` |
| **M-05** | `01_DALOS.pact:508` `GOV\|MIGRATE` | **The twin of M-04 is still inverted.** Rejected because the pause is OFF, by a message saying migration "can only be executed when Global Administrative Pause is offline". An operator following that text would disarm the pause and retry forever. One word. | **FIXED 2026-09-14** (offline -> online); the LOGIC was always right -- P|TS enforces (not gap), so demanding GAP ON freezes the chain for the window in which the gas station is empty. | `<<DALOS-ADMIN-03b>>` | `<<DALOS-ADMIN-03b>>` |
| **M-06** | `05_DPTF.pact:1958` `UEV_ReservationState` | Both messages inverted: the arm that fires when reservations are CLOSED reported "already open", and vice versa. | fixed | — |
| **M-07** | `10_ATSU.pact:395` `ATSU\|C>FUEL` | Enforced `(>= index 0.1)` under *"Fueling cannot take place on a negative Index"* — so an index of 0.05 is **positive and still rejected**, and that caller was told something untrue about their own pair. Resolved by keeping the bound and fixing the message; the sibling `ATSU\|C>KICKSTART` applies the same 0.1 bound in the same file and words it honestly, which is the author's own statement of intent. | fixed | `<<ATS-G17>>`, which drives **both** reachable states (the `-1.0` no-RBT-supply sentinel and a live pair at 0.05) |
| **M-08** | `01_ANK.pact:292`, 7 message sites | `E-ANK` is **not a label** — it is the empty-anchor row constructor — so all seven ANK rejections open with `{"anchor-id": "\|","ouronet-account": "\|","promile": 0.0}`. ANK has no string label constant at all, so whoever wrote these reached for the nearest `E-`-prefixed name; `DPOF`'s `(defconst OF "Orto-Fungible")` is the shape intended. Found not by reading but by **driving a guard to failure and reading the output** — *the message is code too*. | open, one-constant repair | `<<AQP-G35>>`, pinned both ways so the repair verifies itself |
| **M-09** | `08_DPDC-S.pact` `UEV_Primordial` | Its length guard reports *"Incompatible Input for `<UEV_Composite>` Validation"* — it **names its twin**. Also a live example of the coverage tool's caveat: identical messages mean one test text-pins both. | **fixed 2026-09-15** — see §1.1d | `<<DPDC-S-G1>>` |
| **M-10** | `00_Demipad.pact:538/539` `C>DEPOSIT` | The SSTOA and OURO branches carry the **identical** message: the else-branch checks `iz-ouro` and says "SSTOA Deposits must be turned on". A type-3 depositor is told to enable the wrong switch. | open, one word | `<<DEMIPAD-G2>>` |
| **M-11** | `09_U_ATS.pact` `UEV_AutostakeIndex` guard 2 | See G-33 — the message describes a substring test the code does not perform. | **fixed 2026-09-15** — see §1.1d | `<<UTIL-06>>` |
| **M-12** | `2_Snakes` sale + `99_TS02-CPAD.pact` | Snakes has **no nonce guard**: a nonce the pad never stocked reports the `-1` sentinel, so the rejection comes from the **SUPPLY cap** ("Insufficient Assets for Acquisiton"). Over-buying real stock gives the identical message, so **the two failure modes are indistinguishable**. The Custodians twin says "Invalid … Acquisition Nonce". | **fixed 2026-09-15** — see §1.1d | `<<TX-ACQ-03b>>` |
| **M-13** | `99_TS02-CPAD.pact` — `SNAKES\|C_Acquire`, `CUSTODIANS\|C_Acquire`, `SPARK\|C_BuySparks` | The wrappers **discard the sale's own result**: the last form is `(ref-TS01-A::XB_DynamicFuelSTOA)`, whose value is a bare `true`, so the caller cannot tell what was bought. Violates the Talos rule ("a clear `format` result string explaining the branch taken"), and `KPAY\|C_BuyStoicPay` **in the same file** does it correctly. 3 of the 4 refuel-carrying sale wrappers. | **fixed 2026-09-15** — see §1.1d | `<<TX-ACQ-02b>>`, `<<TX-ACQ-03b>>` |
| **M-14** | `01_DALOS.pact` `GAS_PAYER` | See G-29 — every message nested inside the outer `enforce-one` is swallowed. | open, annotated | `<<DALOS-G2c>>` |

## 1.8 Gas, performance and portability

| # | site | mechanism | status | pin |
|---|---|---|---|---|
| **R-01** | `2_CITIZEN/Stage_Z/01_DPL-UR.pact` `URC_0021_CollectablesHeader` | **Cannot fit in a Kadena transaction.** `keys` costs a **flat 40,009 gas** — measured at 10/100/400/1000 rows; the linear-scaling hypothesis was tested and is wrong, and that matters, because the linear story makes this a future problem while the flat one makes it a present fixed-size budget. This reader does four scans ≈160k gas, over the 150k per-transaction limit on its own. At 144× a point read, three scans is the hard ceiling. | accepted — this is the real reason these readers belong on `/local`, independent of any admin question | `<<STAGEZ-17>>` |
| **R-02** | `2_CITIZEN/Stage_Z/02_EXPLORER.pact`, `01_DPL-UR.pact` | Canonical Stage-Z readers **hardcode mainnet deployment-hash ids** (`Auryndex-O136CBn22ncY`), so they can never resolve on a test chain and **do not survive a redeployment** — if the ATS pairs are reissued under a new hash the landing page silently starts aborting and no test fails. The inconsistency is *inside a single `let`*: two ids above are derived chain-agnostically. | open owner decision — both files carry a "canonical; keep aligned with live net" header, so editing risks desynchronising the repo from what is deployed. The testing variant is **generated** by `_stagez_variant.py` with `--check` wired into the gate (*a copy rots; a generated file cannot*) | `<<STAGEZ-02>>` |
| **R-03** | codebase-wide — **150 dead `let` bindings** | Values computed and never read: 0 heavy scans, **95 point reads**, 55 pure compute. Gas waste on paid paths — one confirmed instance is on a **transactional** swap path — and a reliable sign that a function was edited without cleaning up behind the edit. Concentrations: 24 in `02_SCORE.pact`, 21 in `05_FVT.pact`. Four were deleted after pinning the equivalence by execution first. | open, catalogued | `_deadbind.py`, self-verifying against two hand-confirmed canaries |
| **R-04** | `18_SWPLC.pact` `URC_PoolValueFromGraph` | Same pool, same empty graph: the raw twin **faults**, this one returns **`[0.0 0.0]` silently**. A caller handing it a stale or empty graph gets a plausible-looking zero valuation rather than an error. Safe today only because `URCx_Hopper` always builds the graph immediately before use. | open — *the trap waiting for the first cached-graph caller* | recorded at the site |
| **R-05** | `22_PYTHIA.pact` `UR_PythDailyExists` (2026-07-21) | Called `(keys PYTHIA\|T\|PythDaily)` — a **full table enumeration — once per flush entry**, plus a per-entry `enforce` inside the cap guard and double reads during validation. ~80,000 gas per day-entry. Functionally correct, so nothing failed; only the *cost* was wrong, and nothing measured gas per entry until a probe was written to size the batch cap. | fixed — `try` + a single `read`, one batched `UEV_FlushEntries` fold, sealed-day check moved into the cap. Post-fix ~103 gas/day insert, ~217 seal; batch cap set at 1000 | `[6.10]_PYTHIA-flush-gas-probe.repl` |
| **R-06** | `05_FVT.pact`, `06_VCT.pact` `CC_*Chunk` batch clients (2026-08-20) | **Two accidentally-quadratic scans.** The per-user leaf called `URH_FvtEnabledScoreEntityIdsForFvt` and `URH_FVT-RG\|EnabledRewardRows` — scans whose argument is **FVT-level, never the user** — so a loop-invariant scan re-ran once per user, giving O(users × table). A 50-user inject cost **3,957,034 gas**, un-transactable. Every functional test passed: the result was always correct, only the cost scaled wrong, and there is **no small-N signal**. | fixed with `*In` twins taking the pre-scanned list — inject 3,957,034 → **276,925** (14×), finalize 2,106,332 → 146,273, sweep recompute 666,317 → 106,300. **Watch-out recorded:** one caller still used the old scanning leaf after the sweep path was hoisted, so sweep dropped and inject stayed at 1.4M — *when you hoist, grep every caller of the convenience leaf, not just the one you were measuring* | `Kursan/AQP-scale-*.repl` |

## 1.9 Deployment, wiring and dead-on-arrival defects

A class the paper should not miss: **code that compiles, loads and deploys cleanly, and does not
work.** Pact resolves `::` modref calls, table existence and object field names **at runtime**, so
none of these is a load-time error.

| # | site | mechanism | status |
|---|---|---|---|
| **W-01** | `2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact` | **Two `deftable`s declared, neither `create-table`d.** A `deftable` is only a declaration, so the module compiles, loads and deploys cleanly — and at runtime every path died on `Table ouronet-ns.CADUCEUS_CADUCEUS|ConfigTable not found`. Since every function reads or writes the config row, **nothing in the bridge worked at all.** Found by writing the module's **first-ever REPL suite**; CADUCEUS previously had zero coverage, its only prior exercise being a load-only structural check whose own header admits it is not a functional proof. *"A load is exactly what this defect survives."* | fixed (two `create-table` calls). `[table-never-created]` rule added to `_conformance.py`, verified by reverting the fix and watching it fire |
| **W-02** | `MTX-AQP` `P\|A_Define` | **MTX-AQP was never registered on RPS's inter-module policy** after the FVT→RPS module split. Its deb-fix and re-score defpacts drive `RPS::XE_FvtFixUserChunk` and `…SweepRecomputeChunk`, so **the whole deb-staleness fix path would have failed on-chain.** The split had been verified by a behaviour-preserving equivalence gate that ran the paths FVT/VCT/DSA exercise; the MTX defpact path was not in the fast gate. | fixed |
| **W-03** | `04_FVT.pact` (7,527 lines) | **Over the StoaChain deploy cliff — the module was undeployable.** Module-load gas rises roughly as the 7th power of transaction size, so the 2M cap corresponds to ≈6,635 lines. **The REPL loads modules under a different cost model than the chain**, so a file that loads fine locally can be undeployable on-chain, and nothing in the test pipeline measures deploy size. | fixed by a behaviour-preserving split into `04_RPS.pact` (5,617 ln, a pure leaf) + `05_FVT.pact` (3,878 ln, the client shell) |
| **W-04** | `06_DPOF.pact:756` `DPOF\|C>TRANSMIT` | The defcap read `(at "meta-data" td)` on an object whose declared schema field is **`meta-data-array`**. The constructor builds it correctly; only the consumer used the wrong string, so **every call crashed unconditionally** with `Key "meta-data" not found`. Pact's `at` on a missing object key is a **hard runtime error, not a static one** — object literals are not schema-validated at the call site the way typed parameters are — so it compiled and loaded cleanly, and the correct field name sits a few hundred lines away in the constructor. DPOF's own REPL suite had **zero assertions of any kind**. Found by accident, on the first ever live call, with a perfectly ordinary input. | fixed (one string) |
| **W-05** | 11 dead `::` modref calls | `::` calls resolve **at runtime against the concrete module**, so a misspelled member or wrong argument count deploys cleanly and dies only when that branch executes. Sites: `02_TS01-C1.pact:404/423` `DALOS::EliteAurynID` (real name `UR_EliteAurynID`) — **both Talos client entrypoints were entirely dead**; `15_SWP.pact` ×7 calling `ATS::DPTF\|C_Toggle{Burn,Mint,FeeExemption}Role`, which ATS has no member of (the 3-arg shape matches `DPTF::C_Toggle*Role` exactly and `ref-DPTF` is already bound in the same `let`); `12_LIQUID.pact:479` `DALOS::C_TransferDalosFuel`; `16_SWPI.pact:1278` `U\|SWP::UC_ComputedInverseWP`; and three `INFO-ONE+` previews passing `ats` to `URCi_` readers of a different arity. *"The pipeline being green proves nothing about call sites that no test exercises."* Of 442 Talos client ops, ~10 are never referenced by any REPL — **untested-and-dead is the combination to fear.** | 4 fixed (the two elite ops + the three previews). **The SWP ×7, LIQUID and SWPI calls are open owner decisions** on the intended target; the SWP one also raises a layering question (a core module calling another core's `C_`). Detector `_audit_modref_calls.py`, mutation-tested, exits 1 on any dead call or arity mismatch |
| **W-06** | `2_CITIZEN/Stage_Z/03_DSP+` `A_OuroMinterStageOne` | Declared return type `[decimal]`, actual returned `[string]` — a runtime check in Pact, and the entrypoint had never been invoked by an asserting test. | fixed (found by the exhaustive `ZALL` run) |
| **W-07** | `2_CITIZEN/1_AOZ/01_AOZ+.pact` `UR_NonFungible` | **A wrong-column projection, so the registry was write-only.** The reader projected `"sf-asset"` — the *SemiFungible* column, copy-pasted from the reader directly above — out of `AOZ\|T\|NonFungibles`, whose schema field is `nf-asset` and whose writer writes `nf-asset`. **A projecting `read` does not reject an unknown column; it returns `{}`**, so the `at` died with `Key "sf-asset" not found in object: {}` for **every position, always**, and the NonFungible registry could be written but never read through the public interface. It survived because nothing in the suite called either half. | fixed. New gate-enforced detector `REPL/tools/_colproj.py` for the class (currently 0 across the tree); pinned by `modules/AOZ.repl` `<<AOZ-06>>` |
| **W-08** | `02_Snakes.pact` `A_UpdateSharePrice`, `03_Custodians.pact` `A_UpdateQuintessencePrice` | **Dead on arrival, both of them.** `DEMIPAD::A_DefinePrice` opens with `P\|UEV_IMC`, a `UEV_Any` over the caller-policy guards DEMIPAD has registered, and the one that admits each sale module is a **capability guard** — `(create-capability-guard (P\|SNAKES\|CALLER))`. A capability guard only passes while its capability is **in scope**, and these defuns acquired nothing at all, so **every invocation died on `P\|UEV_IMC` with "None of the guards passed", admin signature and all.** Their sibling `C_Acquire` earns the same gate only because its defcap composes the policy capability. A second consequence: the operation's **actual** authorization chain — `DEMIPAD\|C>DEFINE-PRICE → C>SECURE-ADMIN → GOV\|DEMIPAD_ADMIN` — was therefore **unreachable**, and is now the gate that decides. | fixed by wrapping each in `(with-capability (P\|SECURE-CALLER) …)`, which grants no authority and only proves the call originates inside the module; pinned by `modules/LAUNCHPAD.repl` |

---

# 2. Methodology traps

Not contract defects. These are the things that cost time, produced false greens, or made a
measurement mean something other than what it appeared to mean. They belong in the paper because
several produced results that were **confidently wrong**, and the corrections are what makes the
rest of the evidence trustworthy.

## 2.1 Traps that produced a false green or a false clean

| # | trap | what happened |
|---|---|---|
| **T-01** | **A stale log at a well-known path answers a question nobody asked it.** | A gate run launched as `cd REPL && … python3 tools/_gate.py > /tmp/gate11.log` from a shell **already inside `REPL/`**: the `cd` failed, `&&` short-circuited, the gate never started — and an earlier session's log was still at that path, ending in `GATE GREEN`. A trailing `; echo "GATE rc=$?"` reported the *echo's* success. A stale green was read as a fresh green and it was hiding a real failure. The same shape had already cost two 6-minute runs when a generator step short-circuited an `&&` chain. **Fixed structurally, not by resolving to be careful**: `_gate.py` now prints `GATE RUN STARTED <timestamp> (pid N)` as its first line, flushed before any work — *a gate log without that header was never produced by a gate run.* |
| **T-02** | **A detector that reports zero has proven nothing until you have watched it fail.** | `_infostoa.py` reported "0 to review" **twice while live defects sat in the tree**, and both zeros were tool bugs: it matched **prose** (`STOA|C_Collect` appears inside a `@doc`, so it invented a call path), and it required `::` on callees, making it blind to every same-module hop — which is most of them. Caught only by **mutation testing**. The same discipline caught bugs in `_vacuous.py`, `_conformance.py`, `_docclaims.py`, `_eagerlet.py` and `_orphanmatch.py`. **A clean 0 from a new rule was wrong four separate times in one session.** Rule adopted: every tool carries a `--selftest` or a live canary, and `_gate.py` byte-compiles and self-tests all of them **before** running a single REPL — because for two runs the gate was GREEN while `_conformance.py` could not even be imported. |
| **T-03** | **A coverage tool that answers "was X called" is not a proxy for "does X equal Y".** | `_scale_report.py --untested` measures **static call-graph reachability** and counts a preview as covered if any `.repl` merely *names* it — including shape-only checks and abort-pins. The honest split from the purpose-built `_info_measured.py`: 412 declared previews, 397 named, and at the time only 366 actually **measured against a real charge**. The real remaining work was 46, not the 24 the reachability count implied. The same tool's `calls to a ref- binding this tool could not resolve: 89` line is why "78 unreached `UEV_` guards" was carried as the next major worklist item for two sessions — **it was an artefact**, and `_enforce_coverage.py`, which owns that question, had the live unpinned count at 0. |
| **T-04** | **Coverage computed over the wrong population.** Six independent disguises. | (a) The first "100%" was wrong — nine entrypoints lived only in files the gate does not run, so they were invoked and re-executed by nothing; protected figure 439/448. (b) Assertions in **orphaned** files counted as pins while never executing — 535 "pins" were really 526, so **9 guards had a pin on paper and no execution behind it**; closing that gap **raised no number, it made the existing number true**. (c) A **commented-out invocation is not coverage** — stripping comments dropped 98% → 94%, 13 entrypoints "covered" by `;` alone across 85 sites. (d) Coverage *counted* is not coverage *gated* — 51% → 95%, closed by fixing **exclusions**, not by writing tests: three whole suites were excluded **by filename prefix instead of role**. (e) `_enforce_coverage.py` counted *sites* rather than assertions, so it **grew** as duplicates were properly driven. (f) `_docclaims.py` counted a claim as touched if the function's name appeared anywhere in any `.repl` — over-counting comments, and under-counting behaviourally-exercised guards; **roughly a third of that worklist was naming, not coverage.** |
| **T-05** | **A bare-substring `expect-failure` is not a pin.** | Two assertions were green for the wrong reason: one expected `"Amount"` and matched `"Invalid Redemmption Amount"` by substring while the guard it credited was never reached; one was a **2-argument** `expect-failure`, which passes on *any* error. *"With the 2-arg form all six Stage-Z findings would have gone green against the wrong error and proved the opposite."* Current state: 1,147 sites, 1,112 strong, **35 weak — all 35 in ungated scratch files**, verified against the gate's entrypoint list. |
| **T-06** | **The author's own vacuity detector missed a vacuous assertion the author wrote.** | A no-leakage check written as `(expect "…" true (= (UR_NonceSupply X) (UR_NonceSupply X)))` — and `_vacuous.py` returned a clean 0, because its rule compared *expected* against *actual* and was blind to a self-comparison nested **inside** the actual. That is the shape a leakage check degrades into most naturally. Fixed with a depth-aware rule; the corrected assertion then **failed on its first run** — *a real value is something a test can be wrong about.* |
| **T-07** | **Two existing "proofs" were vacuous — the most valuable find of the doc-claims phase.** | `[6.3]_SWP.repl` carried two byte-identical proofs for a graph-**sourcing** refactor, both on a pool whose first token is OURO. `URC_PoolValueFromRaw` short-circuits on the `id == ouro` branch and **never reads the graph argument at all** — verified by passing an empty graph and getting the identical answer. **Both would have passed if the parameter were deleted.** *An equality between a function and its parameterised twin proves nothing until you show the parameter is consumed. Starve it and watch it break.* |
| **T-08** | **The gas meter must read the OP's patron, not the file's.** | Four measured blocks passed vacuously because the ops were paid by a different account than the one being differenced: the delta was a flat `0.0`, and the equality then passes **exactly when the quote is also zero** — silently converting every IGNIS-charging op in the family into a vacuous test. It surfaced only because two of the four had non-zero quotes. |
| **T-09** | **A zero-versus-zero equality is vacuous on its own.** | Every measured block carries a `(> real 0.0)` companion. Where zero *is* the right answer, the non-vacuity guard is the surrounding transaction, which independently pins that the op **did the work** — so the zero is a statement about the fee, not about whether anything ran. |
| **T-10** | **A test that restates what the code does converts a defect into a requirement.** | `<<ATS-BRD>>` asserted `(add-time (at "genesis" b) (days 90)) == premium-until` with a comment rationalising it — which is S-04 stated as a requirement, and it was *accurate about the old code*, so it read like deliberate design. *A test earns the right to state a rule only once somebody has checked the rule is intended.* |
| **T-11** | **When a test's doc string and its expected message describe different things, that gap is an unfiled defect report.** | `TX-VCT-N01`'s label said "gas-ok requires l>0" (the intent) while its expected string was `Array index out of bounds` (the symptom). Both were true at once, which is exactly why it survived review — the test was green, and green tests do not get re-read. The suite convention is now that a deliberate one carries a `FINDING:` marker; **that marker is the difference between documentation and camouflage.** |
| **T-12** | **A documented root cause is a hypothesis.** | The gate's EXCLUDED note claimed eight harnesses shared **one** root cause at a named line. It was **seven** harnesses, **three** branding sites, and branding was **not the only cause** — two then failed on a completely different ownership check. *"It had been recorded confidently enough that nobody re-tested it, and it kept seven files out of the gate."* Re-testing it took assertions from 11,563 to **17,178**. |

## 2.2 Pact-language and REPL semantics that cost time

| # | fact |
|---|---|
| **T-13** | **`expect-failure` does NOT roll back DB writes.** There is no savepoint; a failing call can have mutated shared fixture state before the abort. Proved directly: a bootstrap does four writes then hits a failing guard, and afterwards the row exists — *in the same transaction and after `commit-tx`*. *"The error is invisible: the assertion goes green, and the damage shows up as an unrelated suite failing later, or worse, not failing."* 22 such sites existed and `rollback-tx` was used in **exactly zero** places. Two detectors exist (`_leakaudit.py`, `_leakaudit_xmod.py`), because the write and the guard often live in different modules. Audit result: 0 of the pins sit downstream of a write. |
| **T-14** | **`try` forces read-only mode, and it is the mirror trap.** `keys`/`select` inside a `try` fail with *"Operation disallowed in read-only or sys-only mode"* — **the probe's error, not the code's** — while a plain `read` under `try` works, which is what makes it convincing. So probing a guard with `try` reports the *write* failing and the guard looks unreachable: *"the `try` probe said unreachable, the `expect-failure` probe said the guard fires. Both were telling the truth about different things."* `try` also returns its **fallback**, never the error text, and does not catch a native out-of-bounds index at all. |
| **T-15** | **Do not probe for an unusual VALUE with a `try` fallback that IS that value.** `(try [] (DPTF.UR_RewardToken t))` made two tokens look as though they already held `[]`; they were not DPTFs in that harness and the read was aborting. *"I briefly believed the bug was already live."* |
| **T-16** | **`test-capability` cannot acquire an `@event` defcap** — it routes to the install path. But it **can** acquire a plain defcap directly, with no Talos call, no account and no signing, which made whole families reachable that had been filed "needs a fixture"; a previous pass had concluded the `GOV|*_ADMIN` family unreachable because Talos's keyset check fires first — *true premise, invalid conclusion*. |
| **T-17** | **`env-module-admin` must sit at transaction top level.** Inside a `let` the write silently aborts the whole file with **no FAILURE line**. Corollary: `grep -c FAILURE` = 0 is **not** proof of a passing run — a hard load failure emits no FAILURE lines at all. Always confirm `Load successful`, and use the runner rather than `pact <file> | grep FAILURE`. |
| **T-18** | **A managed `coin.TRANSFER` cap is a per-TRANSACTION budget, not a per-call permission.** Signing for one call's worth and then driving six STOA-priced calls fails on the *second* with "STOA TRANSFER exceeded for balance 0.0" — which reads like the patron is broke. **Tell: a real funding problem fails on the FIRST call.** Separately, building the cap list with `(map (lambda (t) (coin.TRANSFER …)) targets)` installs **nothing**, silently — the values must be written out literally. |
| **T-19** | **A fix that changes two things proves nothing about either.** A companion claim to T-18 — "`env-sigs` inside a `let` does not install managed caps" — was recorded as a law and is **false**; two things were changed at once and the wrong one was credited. A long-green test installs four managed caps from inside a `let`. *Change one, re-run, then change the other, or you will write down a law that is half superstition.* |
| **T-20** | **The REPL timeline is not monotonic.** Each loaded file sets its own `env-chain-data`, so a transaction can run at a block-time *earlier* than the one at which an entity was issued. This is why the first BRD repair — stamping `premium-until` at issuance — broke three previously-working call sites; the answer was a fixed point no clock can overtake. A block that moves the clock must move it back, because `rollback-tx` does **not** undo it. Conversely, **moving the clock is often cheaper than building a fixture**: one guard filed as "needs a fixture" fired as the chain already stood, because the suite's clock is 2035 and the release dates were written for 2026. |
| **T-21** | **A REPL is always transactional; production is not.** Nodes run `--allowReadsInLocal` and UI readers are invoked via `/local`. `(env-exec-config ['FlagAllowReadInLocal])` is rejected as "Repl flags not recognized" — it is a node flag. **The REPL cannot model production here at all.** This single error is the root of both withdrawn findings in §3. Standing addition to the finding template: *"In which execution mode and which chain state did I observe this, and is production ever in it?"* |
| **T-22** | **Pact prints object keys alphabetically, not in constructor order.** Reading the printed shape to infer argument order gets it backwards. Read the `UDC_` body. |
| **T-23** | **Pact does not arity-check module-reference calls at load** (W-05), and `at` on a missing object key is a runtime error, not a static one (W-04), and a `deftable` without `create-table` loads fine (W-01). **"It compiles and deploys" carries far less information in Pact than it does elsewhere.** |
| **T-24** | **`env-module-admin` + `rollback-tx` is the technique for "unpinnable" guards — with a hard scope caveat.** Four conditions make it safe: unqualified module name; left-biased partial-row merge; `rollback-tx` **never** `commit-tx`; and a **separate no-leakage transaction**, which is not optional — a `commit-tx` typo would leave a sovereign table claiming an entity that does not exist and every downstream liveness check would silently agree. **The caveat is the important part: it pins a guard's *reaction* to a state and says nothing about whether the state is reachable in production.** Conflating those two produced both withdrawn findings. Prefer the client path where one exists — a flag the client takes as an argument is both cheaper and documents a real product property. |
| **T-25** | **Pact's `^` on decimals is computed via IEEE-754 float64**, silently, regardless of whether the exponent is typed `:integer` or `:decimal` — while `+ - * /` are exact. The repo's own semantics note documented `decimal` as "exact", and **small-magnitude sanity checks matched**, because those results fit inside float64's ~15–17 digits. The loss only appears once operands need more precision than that. |

## 2.3 Fixture and search discipline

| # | lesson |
|---|---|
| **T-26** | **"No fixture" almost always meant "not reachable from the state these files leave behind".** Twelve ops filed as unreachable fell to the same move — **issue a virgin entity instead of hunting for one**. The label is only honest when the op is **structurally** unreachable — a defpact that cannot fit one `begin-tx`, or an op whose preview credits rather than charges. Three guards additionally carried stale "unreachable" notes that were really statements about one collection; the fixture existed in a **sibling harness** every time. |
| **T-27** | **When two guards read as a contradiction, they are usually an intersection.** `DPTF\|C_ToggleFeeExemptionRole` was declared unreachable by **three** separate attempts reading `UEV_NotSmartOuronetAccount` AND `UEV_EnforceAccountType … true` as unsatisfiable. They are different predicates: the first rejects the eight hard-coded protocol contracts, the second demands a smart account. The intersection is exactly one class — a **user-deployed smart account** — and the fixture had been in the boot chain the whole time. *"I could not find a fixture" is a statement about the search, not about the code.* |
| **T-28** | **A guard's reachability is a property of its CALL SITES, not of the guard.** One cap's amount/parity guards are unreachable through the NFT client (which hardcodes `amount = 1` and derives both list lengths from the same list) and reachable through the SFT client (which takes all three from the caller). **Enumerate a guard's clients before filing it unreachable.** |
| **T-29** | **A fix plus a negative test can look complete while leaving the positive case permanently unexercised.** A repair to `VST\|C_Slumber` removed its only caller — which had been calling it **by mistake** — and never wrote a correct one, so the guard was tested, the misuse was tested, and the success path had **no test at all**, in an op whose only prior execution in the repo's history had been a bug. *When a repair deletes the only caller of something, check whether it was the only caller.* Four ops in total had never succeeded anywhere and now do. |
| **T-30** | **Choose fixture rows by predicate, not by literal.** `<<VST-G7>>` selected the first sleeping nonce with positive supply **at runtime** rather than hardcoding, and that is the only reason S-02 was found. |
| **T-31** | **Assert the state your fixture was supposed to create, not just the outcome you were after.** S-03/S-04 were found exactly this way; going straight for the refusal would have shown the upgrade "working" and recorded the guard as needing a fixture. And **assert the restore** — *"I wrote 'the 20-day shift is undone' without actually undoing it; the assertion caught it."* |
| **T-32** | **Before calling a preview/charge gap a defect, ask what else debited the patron in that transaction.** DPDC transfers debit twice — once for gas, once inside `C_IgnisRoyaltyCollector` — and the preview quotes only the gas leg. **The same observation is a fixture hazard in one place and a defect in another; what decides it is what the preview CLAIMS to cover.** The DPDC transfer preview does not claim the royalty; the launchpad sale's `URCi_Acquire`, documented as "the Sigma of the two Talos ops", does (P-07). Read the `@doc` before deciding which it is. |
| **T-33** | **When a measured gap is small, ask whether it is small because the quantity is small or because the error is small.** Those look identical at one data point, and widening the assertion to a tolerance would hide a structural omission behind a plausible epsilon. |
| **T-34** | **Before building a fixture, check whether an existing chain already builds the state** — and put a new test in the entrypoint that already loads its fixtures. Adding a suite load to get three assertions cost +450 executions and +24s; moving the same three to a harness that already had the state cost +3 and +4s. Host a citizen module's tests where it deploys **cheapest**, not where it conceptually belongs (2–7× wall-time differences for identical assertions). Six of one module's eight unpinned guards needed **no fixture at all** — a Kursan harness had already built the vault, the agency, the oracle authority and a second funded participant. |
| **T-35** | **A shared suite file can only use what its NARROWEST loader gives it.** A reader named inside a `Stage_0*/*.repl` compiled under one entrypoint and failed the gate under another with *"Module INFO-TWO has no such member"* — a message that points at the module, not at the missing loader. The fix is to add the load to the **runner**, never to the shared file. Applied three times. |
| **T-36** | **`archive/` and `_scratch_*` files are a fixture cookbook.** Ungated and assert little, but written while investigating real findings, and they contain worked recipes for states no gated suite leaves behind. |
| **T-37** | **Executed assertions are not distinct assertions.** `_gate.py` counts executions, and shared files run once per entrypoint that loads them — so **9 new preview blocks moved the headline by 345**, while a day that *added* 551 executions wrote only 13 assertions and saw the distinct count *fall* because probe scaffolding was deleted. **Always decompose a delta before publishing it.** |
| **T-38** | **A scratch loader outside the guarded glob runs as a real gate entrypoint.** `modules/*.repl` **and** `Kursan/*.repl` are both globbed into the gate; the scratch guard covered only the first, and a probe dropped in the second ran for real. A forgotten probe in `modules/` had earlier failed the gate 200 s in. |
| **T-39** | **Two operational rules with real cost.** `_prerun.sh` checks for leftover PROBE blocks and for **lost assertions** by comparing per-file counts against HEAD — but the HEAD comparison cannot see work lost *during* a session, so `--snapshot` records counts after a green gate (verified by replaying the exact accident that motivated it). And **tag collisions** are invisible to assertion counting: `grep -c '<<TAG>>' <file>` before appending. |

## 2.4 Tooling discipline

| # | lesson |
|---|---|
| **T-40** | **A static detector works when the defect is a property of ONE function; it fails when the defect is a DISAGREEMENT BETWEEN TWO computations.** `_infostoa.py` works because its signal is a literal zero. The IGNIS analogue was attempted twice (168 then 117 suspects, all noise) and **cannot work**: a composer `URCi_` is *supposed* to name a function the exec never calls, so the detector flags the architecture. The real question — does the aggregate equal the sum of the legs? — is **numeric**, and only measurement decides. `_infodrift.py` was deliberately not committed: *shipping a 117-line noise report would train everyone to ignore it.* |
| **T-41** | **Detector shipping criterion: does the syntax alone settle it?** Four rules were declined on signal-to-noise — an eager-`let` mute-guard rule (**182 hits**, nearly all benign, *and it missed the two instances that motivated it*), the `enumerate 0 -1` idiom (**244 hits**), `cross-module-scan`, and extending `admin-gate-terminal` to `C_` (8 hits, all false positives). The rules that shipped had 7, 2 and 1 hits with zero false positives. |
| **T-42** | **The interface-shadow trap: every name in this codebase resolves twice** — once as an interface declaration with an empty body, once as the real implementation. Any tool taking the **first** match reads the declaration, sees no body, and concludes "touches no table" / "has no gate" for every function in the file. **It has cost three tools**, producing "224 ungated `A_` functions" (true number **1**) and "159 pure-argument guards" (true number **69**). **Signature: an implausibly large finding count.** Corollary: *"if a scan of this codebase returns hundreds of hits, the scanner is broken, not the codebase."* |
| **T-43** | **Structure beats regex whenever the thing you are matching can wrap.** A plain grep for one-argument `format` found five sites; the structural rule found seven — two more whose templates wrap across lines with `\`-continuation. Relatedly: **always strip comments before counting hits** (a multi-arg `or` scan first returned 24; every extra one was prose), and **import `strip_comments` from `_pactlex`, never re-derive it** — it has shipped broken at least four times, because Pact `@doc` strings continue across lines and a naive escape parser desyncs on them. That desync has produced a "20 false leaks" report, a wrong root-cause diagnosis, and a scanner that went blind from the first continued `@doc` onward. |
| **T-44** | **Two tools answering two different questions, and the one whose number was easier to quote was the wrong one.** `_cheapseam.py`'s ~25 was quoted as the guard worklist; the real figure from `_enforce_coverage.py` was 74. `_cheapseam.py` also **overstated by ~30%** until dead-module and already-annotated filters were added. **An audit figure must name the tool that owns it** — which is why `_suite_stats.py` computes nothing itself and cites a source command beside every section. Two tools also disagreed about what counts as "annotated": matching `;;UNREACHABLE` on the line immediately above finds the *continuation* of a multi-line note and reports a clean 0. |
| **T-45** | **Subagent reports are evidence, not findings.** Two research agents contradicted each other on whether the gas toggles were on, each with a full, internally-consistent derivation; one had read the seed values and missed the line that flips them, and a direct probe cost one command. A report claiming a **1,429× under-quote** was off by three orders of magnitude and in the **opposite direction** — and **carried its own contradiction and said so**, noting that if the claim held, a known-green suite would already be red. *Read a finding's own caveats as load-bearing.* Five read-only research agents closed the last eleven guards; **two of the eleven hypotheses were wrong, and only execution caught it.** |
| **T-46** | **Anchor edits on function BODIES, not names.** Interfaces are co-located with modules in the same file, so `(defun INFO_VST|CreateFrozenLink:` matched the **interface stub** and the "next" match was ~1300 lines away inside an unrelated function. Five previews were silently rewritten to call a VST function. It was caught immediately, but **only by luck** — the inserted text happened to reference a modref those functions do not bind. *Had they bound it, this would have compiled and quietly reported VST's link price for five DPTF operations.* A related hazard: a 3-line anchor sequence that appears twice in one file *"would have charged $100 to the WRONG function."* |
| **T-47** | **Never use paren-depth scanning to define an edit region in Pact.** Use line-based boundaries. **This has destroyed source twice** — once deleting 624 lines across four files, once duplicating 1,780,444 lines across 19 — and both were caught only by checking `git diff --stat` afterwards. Always assert an invariant the edit must preserve: for an in-line substitution the line count cannot change; for a re-pricing refactor, *an already-priced row must not change value*, checked by regenerating and diffing the sheet after every step. |
| **T-48** | **Never `git checkout --` a file in a tree with uncommitted work.** It discarded an unstaged rename from a prior session; unstaged changes are not in git objects and `git fsck --lost-found` had nothing. Recovered by static analysis of stale modref references. **The blast radius of `checkout` is the whole file, not your change.** |
| **T-49** | **Never edit source while the gate is running**; it reads 305 files across 16 workers, and two runs failed on mid-edit files while **both looked like real regressions**. And **never `pgrep -f` for a string your own waiter command line contains** — it matches itself and spins forever (hit twice). |

## 2.5 Defects in the pricing generator — a class of its own

Twenty-two distinct blind spots were found and fixed in `REPL/tools/_ignis_price_sheet.py` during the
`#76` rehaul. The governing observation is stated in the pricing reference itself and is worth the
paper's attention as a methodological result:

> **Every defect found in the generator made the published sheet disagree with a chain that was
> already correct. When a price looks wrong, suspect the sheet first.**

The most instructive, because each is a distinct *kind* of blindness:

| blind spot | what it published |
|---|---|
| A literal `0.0` cumulator counted as a price — but a 0.0 cumulator is the **identity arm of a conditional**, not a charge | **every SWP swap published as FREE.** *"Publishing 'swaps are free' is strictly worse than publishing 'unknown'."* |
| Cumulator constructors not followed **cross-module** | the flat $50 fee-unlock **published as 2 ignis** — only the locking direction's base was visible and the entire unlock charge was invisible |
| son-branch legs **summed instead of selected** | `DPSF\|C_Issue` and `DPNF\|C_Issue` both published **4549** — *"a number no caller can ever pay"* |
| STOA detected only via `UR_UsagePrice`, while issuance readers call `UC_StoaPrice` directly — **compounded** by the executor seeding the per-asset keys **twice** (stale literals, then derived overrides) and the literal-only regex reading the **stale** set | the whole STOA column read `—` |
| Aliases read as module names (`ref-B\|DPOF` binds alias `B\|DPOF` to module `DPOF`) | every branding op; an earlier instance dropped the **entire AQP family** plus five citizen modules (297→393 ops when fixed) |
| `@doc` prose not stripped: `"(?:[^"\\]\|\\.)*"` cannot cross a newline, so **no doc string ever closed** — and the unmatched quote then **stripped real code** | functions charged to the wrong op, plus 12 phantom "regressions" that produced a **wrong root-cause diagnosis** and a refactor that was never needed |
| Routing by helper name instead of by collector | `C_ReleaseStoicTag` was about to be published as a **STOA charge it never makes** — both StoicTag ops price off the same helper, but one pays in STOA and the other in IGNIS |
| Row key `(talos_fn, core_fn)` **collides across modules** (a dozen modules have `C_Issue`) | a measurement claiming "23 rows resolved" was **fiction**; the true number was 8 |

**Two fixes were tried and rejected**, both caught by the "an already-priced row must not change
value" invariant: raising the walk depth globally (it crosses into **sibling** operations —
one op absorbed another's deterrent and its floor went 557 → 1150) and following same-module `C_*`
transitively (*"one hop captures a delegation alias; more hops capture the neighbourhood"*).

---

# 3. Candidate findings that were rejected

An audit paper is strengthened by showing which candidates did not survive. All of these were
measured correctly and concluded wrongly. The first four are the paper's best evidence that the
round's verification step works.

| # | candidate | why it was rejected |
|---|---|---|
| **RJ-01** | **"Six Stage-Z UI readers are uncallable on any chain"** — `keys` on another module's table aborts with `Module admin necessary for operation`. Filed as a runtime-fatal defect class with a fix proposal touching four sovereign modules and ten call sites. | Pact admin-gates cross-module scans **only in transactional mode**, and **a REPL is always transactional**. Nodes run `--allowReadsInLocal`; `/local` is how a UI reader is invoked. Owner ruling: *"keys can be called freely."* Also, **all six readers have zero callers in Pact code — one grep would have ended it on pass one.** Cost recorded: *"several passes, a conformance rule filed at the wrong severity, and a fix proposal put in front of the owner that would have added code for no reason."* Downgraded to a watch list with a `cross-module-scan-called` gate: if one ever acquires a `C_`/`A_` caller it becomes a real defect **at that moment**. Residue that *was* real: R-02 and R-01. |
| **RJ-02** | **"`LIQUID::UEV_IzLiquidStakingLive` reports LIVE when liquid staking is not live"** | What was measured was one transaction inside the **boot sequence**, between the tx that sets the two STOA ids and the tx that creates the ATS pair. Pairs are never deleted, so mainnet is past that window and cannot re-enter it. **Residue that was real and recorded at its true size:** `UR_RewardToken` returns a **one-element `[BAR]`** for "no pair", so a length-1 test cannot distinguish "exactly one pair" from "none" and all three deep guards pass vacuously in the boot window; the codebase already contains the fix as a precedent. **The "unpinnable" half of the claim was also wrong**, and that is the part that paid: `env-module-admin` + `rollback-tx` pinned all three. |
| **RJ-03** | **"The strongest pricing assertions in the repo are in no gate"** — the `INFO_` preview-vs-charge blocks live in `REPL/modules/*.repl`, which neither `Z.repl` nor `ZALL.repl` loads. | **False.** `_gate.py` is the gate, and its `GATE` list (line 95) is `[…] + sorted(glob.glob("modules/*.repl")) + KURSAN + SCRATCH_PROOFS`. Every one of those files runs on every gate. The `.repl` **entrypoints** do not load them, which is true and is why the claim is plausible — but the entrypoints are not the gate. |
| **RJ-04** | **"A green `Z.repl` on a pricing change executes none of the assertions written to protect it"** — the headline verification rule in `IGNIS-PRICING.md` §8. | **Materially overstated.** `Z.repl` → `Stage02_Tester.repl:60` loads `Stage_02/[6.1.9]_PRICE-SWEEP.repl` (64 assertions, the suite built specifically for defect B-01), and `Stage_02/[6.2]_AQP.repl:27` loads `[6.2.16]_AQP-PRICE-SWEEP.repl` (42 assertions). `Z.repl` runs **~106 price assertions**. What it actually skips is `[6.1]_Cumulator.repl`'s **75** — the central map asserts and the DPTF/ATS module sweeps. *The rule ("gate on ZALL") is still right; the justification as written is false and would mislead an auditor about what a green `Z.repl` proves.* |
| **RJ-05** | **"92 (or 153, or 244) `enumerate` index defects"** | The sweep's conclusion is a **convention, not a defect list**: *the client checks non-empty; the internal predicates assume it*. Most sites are shielded by it. Explicit standing instruction in the notes: **do not report the site inventory as a defect count.** The honest method is stated too: *call a list-taking internal predicate with `[]`, then its client with `[]`, and compare — the **pair** is the finding.* |
| **RJ-06** | **"`TFT::C_MultiTransfer` is a funds-path defect on an empty list"** | **Executing it says otherwise** — the client refuses cleanly. Funds are not at risk; the defect is the **asymmetry** with the preview (P-15). *"Only the 3-argument `expect-failure` caught this. The 2-arg form would have gone green on the client's deliberate refusal and I would have published 'the funds path crashes.'"* |
| **RJ-07** | **"`C_Slumber` writes the wrong metadata shape"** — the first diagnosis of S-02. | Wrong, and **acting on it would have broken the hibernation path**: `XIv_MergeNonces` branches correctly on its `vzh-tag`, and the four callers are deliberate. The real fault was one level up — neither cap checked the token kind. Caught by *applying* the proposed guard and watching the suite fail to load. *A fix that breaks the suite is information, not a setback.* |
| **RJ-08** | **"`ATS\|GOV` is a forgeable skeleton key"** — `(defcap ATS|GOV () true)` wired as a governor guard, so any caller could acquire it and drain the vault. | **Wrong.** Pact requires the **calling module's admin** before `with-capability` can acquire a capability defined in a **different** module. Verified in an isolated two-module REPL. Aggravating factor: *"a subagent lens whose empirical reproduction was flawed"* supported the wrong model. **The real, much narrower bug it was standing in front of** is that two *public functions inside ATS itself* compose `ATS|GOV` with no preceding ownership check — visible only by enumerating home-module call sites rather than judging the capability body. |
| **RJ-09** | **"Reentrancy window in `XI_Swap`"** | Guard and `enforce` evaluation runs **read-only, unconditionally, at VM level**, and the violation is **not `try`-catchable**. The owner's conclusion (no exploit) was right; the owner's *reasoning* ("callbacks are impossible in Pact") was **also wrong** and was pushed back on — `create-user-guard` + `enforce-guard` is a real callback, reachable in this codebase, executing caller-chosen code synchronously mid-transaction. *Callbacks are safe because they are read-only-sandboxed, not because they do not exist* — a distinction that matters if a future path ever invokes caller-supplied code through another channel. |
| **RJ-10** | **"`C-without-cumulator` (38 sites) means unbilled operations"** | There are **six** legitimate billing shapes, not the one CLAUDE.md describes: core-returns-cumulator, Talos-builds-cumulator, STOA-priced, billed-in-core, defpact-step, and nested-Talos — plus the collectors themselves, which cannot collect from themselves. All 38 traced. Reported as observations. |
| **RJ-11** | **"`self-C-call-citizen` (64 sites) violates the no-self-`C_` rule"** | The direction is inverted. The sovereign rule protects the **cumulator**; these citizen `C_`s return a *string* from a Talos wrapper that has already collected. Bounded to 3 families in 2 files. The one thing that still needed checking — two rungs split a 70-element mint across two `C_Spawn` calls, i.e. two collects instead of one — was settled by execution: the price has **no fixed per-call component**, so 30+40 costs exactly what 70 costs. `<<NSFR-G2>>` also pins the one non-linear branch as out of reach. |
| **RJ-12** | **"`TS01-C4::PYTHIA\|C_Link` is unbilled"** | Deliberate — but *"deliberate" is not "safe"*. What makes it safe is an **economic bound living in a different function**: linking needs two deployed Apollo halves at 500 native STOA each, and counterparts are **never cleared** (revoke only deactivates). One-shot per pair, forever. That bound was untested until `<<PYTHIA-LINK-ECON>>`. **If it ever weakens, this stops being an observation.** |
| **RJ-13** | **"Negative SCORE user base is legitimate" / "clamp the accumulator"** | Both wrong. The first reading dismissed a real defect; the second **broke a live vacate** that relied on a `−1 → 0` netting. The real root was a `-1.0` "unscored" sentinel read through the **RAW** reader instead of the cooked one. Rule extracted: *"a floor that changes any green test's outcome is flooring a value the system relied on — stop and trace it"*; floor at the **source**, never on a running accumulator. |
| **RJ-14** | **"`AQP-VCT::CC_FullVacate` blows the scan budget"** — static reach says 10 heavy readers ≈ 400,000 gas. | The function **dispatches on `aqp-class` and one call takes one branch**. Executed on a real pool it cost **43,187 gas** — about one scan. **A static upper bound can overstate by 10×, and the cheap move is to run the thing.** Converted into a standing guard requiring vacate to stay under 100,000 gas **and above 1,000**, so a no-op regression cannot pass trivially. |
| **RJ-15** | **"`keys` gas scales linearly with row count"** | Measured **flat at 40,009 gas** across 10/100/400/1000 rows. The distinction matters: the linear story makes cross-module scans a future problem; the flat one makes them a **present, fixed-size, three-per-transaction budget**. |
| **RJ-16** | **"Three of the twelve mute guards"** — i.e. the class was over-counted. | The original list conflated *"carries an `;;UNREACHABLE` annotation"* with *"is mute"*. Six sites across three modules are correctly annotated and **not** this class. *A mute guard's message is displaced by an abort that happens first — a defect. An unreachable guard never receives a failing input at all — defence in depth.* |
| **RJ-17** | **Three misreadings that were corrected before shipping** | *"`DEMIPAD-G2`'s mute guard is caused by `UR_CheckRegistration`"* — it blamed the **one reader that was already safe**. *"`URC_StakeOrtoFungiblePoolClassOk` refuses a class-1 true-fungible pool"* — it does not; **three** classes bear an OF lane. *"`URCi_TrueFungibleStakeFlow` prices direction true and false differently"* — equal prices are the **correct** answer, because the flag feeds a transfer classification that is symmetric for this pair; the assertion now pins the equality *and* the classification, because the equality alone would not distinguish "correct" from "flag dropped". |
| **RJ-18** | **`INFO_SWP\|AddLiquidity`, `AddIcedLiquidity`, `AddGlacialLiquidity` reported as missing-leg defects** | The first was a real documentation gap (P-12) but **not** a missing leg; the other two were **correct**, and were reported only because the first one's asymmetry-tax subtraction was reused by pattern. The CLAD collection flags differ per variant. *A correction applied by pattern rather than by reading turns a correct preview into a reported defect.* |
| **RJ-19** | **Two tool-generated false positives worth naming** | *"`FVT\|C>UNSTALE-ALL` is an untested AUTHORITY claim"* — **a defcap is never named by a test**; it is reached through its acquirer. *"`ATS\|C_VestedCoil`'s `@doc` authority claim is wrong"* — imprecise, not wrong: "Owner" means **holder**. |

---

# 4. Out of scope: the prior per-module audit rounds

A separate, earlier corpus: six agent-driven code-reading audits (AQP 2026-08-11, ATS and SWP
2026-08-16, DPDC 2026-08-19, DALOS 2026-08-23, DEMIPAD) with owner verdicts and a
`ROUND-02-FIXES.md` per module. The DPDC round alone records **56 findings** (8 critical, 14 high,
16 medium, 18 low). **These are not this round's discoveries** and are not counted in §6.

What the REPL round contributed to them is worth stating precisely. **15 distinct SWP findings now
carry live regression assertions** in `Stage_01/[6.2+3]_DPTF-SWP_Issuance-Only.repl`
(#C1, #C2, #C3, #C7, #C8, #C9, #H6, #H11, #11C, #13C, #19H, #20H, #24H, #26M) plus ATS #3C in
`[6.6]_ATS.repl` — where before, per the SWP round's own baseline note, *"none of the CRITICAL/HIGH
findings are covered by an existing assertion."* Several are worth the paper's attention as
examples of what the REPL round now protects:

- **`UC_ComputeY`'s Newton solver seeded onto the non-physical negative root**, and its inverse
  twin dividing by zero at `output == xo` and then **silently returning a plausible but meaningless
  number** past that point (asking for 5× a pool's reserve returned ~5× as the "input needed").
- **`URC_BestEdge` selecting the `argmin` among parallel pools**, executed verbatim as real
  transfers rather than as a quote.
- **Pact's `^` computed via float64**, biasing all six swap-amount formulas toward the trader with
  a repeatable fee-free round-trip profit. Fixed exactly for whole-number exponents via
  `UC_IntPow`; **accepted as a bounded language limitation for fractional exponents**, with the
  residual ~1e-16 relative and an assertion written as a regression *bound*, not "must be zero".
- **`UEV_RemoveLiquidity` reading the same `can-add` flag as the add path**, so pausing deposits
  **permanently stranded every existing LP's principal** with no escape hatch. Resolved by an owner
  decision taken after checking Curve's `kill_me` and Balancer's Recovery Mode.
- **Defpact-issued pools never receiving a `SWP|LP` row**, breaking LP-stake admission forever —
  *"two issuance paths, one bookkeeping step, only one caller remembered it"*, fixed by folding the
  insert into `XE_Issue` so every path gets it for free.
- **`UEV_Issue` checking only that weights SUM to 1.0**, so a zero-weight token div-by-zeros every
  swap that touches it, permanently.
- **`SwapTracerV1` keying the routing graph by principal identity**, so removing or rotating a
  principal orphaned every entry filed under it, system-wide, with no resync.
- **`LIQUID::C_RegisterOuronetAccountForUrstoaHoldings` taking the `guard` as a caller-supplied
  argument with no ownership check** — account hijacking. Fixed by **removal**, after establishing
  that a UI-constructed transaction already did the job more safely.
- **Three real bugs inside `INFO-ONE+` preview functions** (a doubled-prefix typo crashing a
  function outright, a copy-paste wrong-token cumulator, and a duplicate variable name silently
  dropping a cost component). These survived because `INFO_*` functions have **zero on-chain
  callers by design** — the caller is the off-chain UI, invisible to any repo grep — so a review
  lens read them as dead code. *A wrong number here ships straight to the person about to sign.*

Two other pre-round workstreams contributed defects the REPL suite now pins and that are likewise
not counted: the SWP exhaustive-path-search project (`XI_RawLiquidPump`'s unguarded index on a
no-active-route search, worked around at discovery and actually fixed later, pinned at
`SWP|TX 032z5`), and the prior fixes for the `enumerate` idiom in `U_DEC::UC_AddHybridArray`
(#20H) and the DPSF set-definitions (#47L/#51L) — **which is the point of the sweep in §1.3: the
same fact had already been established and fixed twice, and cost a whole pass to re-derive.**

---

# 5. Internal inconsistencies in the record

Flagged because the paper cannot ship two incompatible claims. Each was resolved against the
current source or a fresh tool run.

### In the engineering record

1. **"Two STOA sites collect with a HARDCODED `trigger=false`."** There are **six** live ones —
   `02_DPDC.pact:1905`, `18_SWPLC.pact:1001`, `05_DPTF.pact:2854`, `06_DPOF.pact:2891`,
   `08_ATS.pact:2938`, `15_SWP.pact:2063` (plus one in dead DPMF). All six are branding upgrades,
   so the *conclusion* is right and the *inventory* is not; only two are pinned. See **P-13**.
2. **The mute-guard class has three incompatible tallies.** One handoff says *"12 sites, 1 of 12
   done, 11 remain"*; a later re-audit says *"12 → 10 real"* after reclassifying six annotated
   sites; the source now carries **sixteen** `FIXED 2026-09-12` repairs of this shape plus at least
   **eleven** still open. The tallies were taken at different dates over a moving list and were
   never reconciled. §1.2 is built from the source, not from any of the three.
3. **`_eagerlet.py` currently reports `NOT YET ANNOTATED: 0`, and the class is not closed.** The
   tool's condition is that the *validated argument* is also a *read key named in the guard*; it
   does not see a guard whose subject is a **let-bound** value (G-20, G-21) or one that lives in a
   defcap a member away (G-17, G-18, G-19). **That 0 must be read as "the argument-named variant is
   exhausted", not "the class is closed"** — which is T-03 in a new place, and the tool's own notes
   say as much (*of the seven hand-found instances only two have that exact shape*).
4. **`AQP-G31`'s block title says "FIXED"; its body says "pinned AS IT BEHAVES … a fix has to
   update these lines deliberately."** The source shows both RPS folds hoisted on 2026-09-12; the
   body prose is retained history that now reads as a live claim.
5. **The TS02-C1 bulk-transfer mute guard is listed as an "OPEN owner decision — reorders a paid
   client"** in the 2026-09-11 handoff, while `01_TS02-C1.pact:957/971` and `07_DPDC-T.pact:596/624`
   carry `FIXED 2026-09-12` with a full rationale. Superseded, not contradicted — but the earlier
   document was never amended.
6. **"Two `URC_` sites are deliberately left un-renamed"** (`ATS::URC_RTSplitAmounts`,
   `OUROBOROS::URC_Sublimate`), pending an owner ruling on the `v` role. Both are **`URCv_` in the
   source today**; the ruling landed (commit `5c5a2c7`) and the handoff text is stale.
7. **`11_EQUITY+.pact` cites a pin that does not exist.** The fix comment says *"Pinned by
   `REPL/modules/DPDC.repl <<DPDC-G20>>`"*; there is no `DPDC-G20` anywhere in the suite. The real
   pin is `REPL/modules/EQUITY.repl <<EQ-G1>>`.
8. **`INFO_ATS|WithdrawRoyalties` is simultaneously "open, unfixed" and "measured green."** Both
   are true — `<<ATS-I39>>` measures the accrued-royalty case; `<<TFT-MT2>>` pins the zero-royalty
   crash — but neither document says so, and read alone either one is misleading.
9. **`AQP-FVT|SweepRevokeAnchor` appears in one table as structurally unmeasurable with "no
   positive exec anywhere in the tree"** and, one section later, as measured at `<<SWP1-INFO>>`
   after a single-transaction runner was written for it. The earlier tables were not amended.
10. **Gate and coverage figures are quoted at many values for what reads as the same claim** —
    19,722 / 20,142 / 20,533 / 20,690 assertions; 366 / 380 / 384 / 391 / 396 / 397 measured
    previews; 24 vs 46 previews remaining. Most are honest progress snapshots, but **one (20,533)
    was read from a log the gate never wrote** (T-01), and the document self-corrects only much
    later. Any figure the paper quotes must carry its date and its source command.
11. **The Part II findings register in `AUDIT-BOOK.md` says of its six G1 defects: "none are fixed
    yet."** True on 2026-09-09. By 2026-09-14, #2 (VST merge), #3 (one-argument `format`),
    #9 (`XE_DeployAccountWNE`) and #12 (`UEV_ReservationState`) are fixed, #6 has been ruled KEPT,
    and #4 is **half** fixed — the LIQUID twin repaired, the DALOS twin (M-05) not. Never updated.
12. **"29 state-dependent `enforce` sites in unprotected readers/writers"** was reported as a medium
    finding; the current run reports **0 violations / 114 observations**, because the sites were
    resolved by the `UCv_`/`URCv_` naming ruling rather than by moving code. **The finding was
    closed by a definition change**, which the register does not say.

### In `IGNIS-PRICING.md`, the designated authoritative reference

13. **The folder inventory is wrong.** §1 says *"there are only three files in this folder"* and
    describes `IGNIS-PRICING.md` as containing "the decision log". There are **four**;
    `DECISION-LOG-DETAILED.md` (1,142 lines) is unlisted and is where almost every concrete pricing
    defect actually lives. `CLAUDE.md` repeats the error.
14. **The headline total does not sum, and "420" is wrong.** §6 gives `182 exact · 190 floor ·
    10 STOA-only · 48 exempt` over *"all 420 Talos client functions"*. Those four sum to **430**,
    and the generated sheet has **430 data rows**. Root cause in `_ignis_price_sheet.py:569`: the
    footer computes the total as `nsimple+ncomplex+nexempt` and **omits `nstoaonly`**. So the
    sentence *"every one of the 420 … carries a price"* silently excludes 10 ops that do.
15. **§6 is already stale against its own generated artefact.** The doc says 182/190; the sheet's
    regenerated footer says **181/191**. One row moved after the reference was frozen, and the
    "regenerate after any price change" instruction has no reciprocal re-sync step.
16. **Three different counts for `IG|COMPONENTS` inside one document** — §2 says ~394, §8 says 396,
    §7 narrates 297→393. The source has **396**.
17. **"Modules that charge nothing: BRD (beyond branding), CODEX (beyond StoicTag), DEMIPAD,
    DPDC"** is contradicted by §4's own table two rows above (DPSF/DPNF issue carry 200/250 STOA
    through a DPDC core), and by the sheet for CODEX and DEMIPAD.
18. **"`URCi_` is called for billing AND served to the UI, so the two cannot drift"** is not
    architecturally true, and the document's own decision log records the exception: SWPLC is
    *variant-B*, where the exec builds its cumulator inline and the reader is a parallel
    reconstruction. That escape hatch, plus an `INFO_` layer free to hard-code
    `OI|UDC_NoStoaCosts`, produced **six of the seventeen defects in §1.1a**. The invariant should
    read *"cannot drift where the exec calls the reader."*
19. **"What is open: nothing on pricing"** (§6) is falsified by the entire 2026-09-14 wave — 17
    preview/charge defects, including a revenue bug and eight previews quoting "free" — none of
    which is recorded anywhere in the pricing folder.
20. **The `Z.repl` justification in §8 is false as written** — see RJ-04.
21. **Two live defects in the generated artefacts** — GS-01/GS-02 (the sheet publishes a $1 floor
    for an op the chain charges >$10 for, under a function name no client can call) and GS-03 (the
    worksheet header publishes the pre-calibration formula). These are §1.1c, and they matter
    because these files are the declared input to the published documentation.

---

# 6. Counts

## By class

| class | entries | fixed | **fixed 2026-09-15** — see §1.1d | owner | accepted |
|---|---:|---:|---:|---:|---:|
| 1.1a Preview-versus-charge | 17 | 12 | 3 | 2 | 0 |
| 1.1b Mispriced / unbilled operations | 13 | 10 | 1 | 0 | 2 |
| 1.1c Generated pricing artefacts | 3 | 0 | 3 | 0 | 0 |
| 1.2 Guard reachability (mute / shadowed / dead) | 36 | 16 | 16 | 0 | 4 |
| 1.3 Arithmetic, lists, empty input | 10 | 8 | 2 | 0 | 0 |
| 1.4 State machine and permanent lock | 12 | 8 | 1 | 0 | 3 |
| 1.5 Authorisation and architecture | 5 | 3 | 0 | 1 | 1 |
| 1.6 Missing validation | 7 | 2 | 4 | 0 | 1 |
| 1.7 Client-facing diagnostics | 14 | 6 | 8 | 0 | 0 |
| 1.8 Gas, performance, portability | 6 | 2 | 3 | 0 | 1 |
| 1.9 Deployment, wiring, dead-on-arrival | 8 | 7 | 0 | 1 | 0 |
| **TOTAL** | **131** | **74** | **41** | **4** | **12** |

> **The 131 above is the REPL-round figure and does not include the adversarial round.** The
> red-team programme is counted separately in **§7**: **22 attacks across 11 families, 12 defects,
> all fixed and pinned.** They are kept apart on purpose — 131 is *compiled* from the project's own
> records (see the provenance caveat at the top of this file), while every §7 entry was *measured
> exploit-first* and carries an assertion that goes red if its fix is reverted. Merging them would
> put two different standards of evidence behind one number.

Several entries cover more than one function. The 17 preview/charge entries span the project's
running count of **19 preview/charge defects**; P-14 alone covers 22 cost readers; the
guard-reachability entries cover roughly 45 individual `enforce` sites; W-05 covers 11 dead call
sites; W-08 covers two sale modules. Not counted anywhere above: **22 defects in the pricing generator** (§2.5) and **~15
rejected candidates** (§3), both of which are methodological results rather than contract defects.

## Instruments, by yield

| instrument | entries attributed |
|---|---|
| Measured preview-vs-charge (quote read before the op, charge differenced across it) | 17 |
| Driving a guard to failure and **reading what it actually says** | ~30 |
| The `#76` pricing rehaul's call-site tracing (deter/components migration) | 13 |
| Static conformance and message-shape rules (`_conformance.py`) | 9 |
| Idiom sweeps (`enumerate 0 -1`, object `+`, multi-arg `or`/`and`) | 10 |
| Whole-program call-graph analysis (`_heavy.py`, `_shadowed.py`, `_foldeager.py`, `_audit_modref_calls.py`) | ~14 |
| Writing the **first test a function or module ever had** | 10 |
| Invoking every client entrypoint once and asserting on the outcome (G1) | 6 |
| Gas measurement against a real transaction budget | 5 |
| `@doc` claim verification (`_docclaims.py`) | 4 |
| Purpose-built static checks for a bug class just found (`_ladder.py`, `_infostoa.py`, `[table-never-created]`) | 3 |

## Current state of the gates (fresh runs, 2026-09-14)

```
_gate.py             GREEN — 20,690 assertions (16,861 pos / 3,829 neg), 76 entrypoints, ~333 s
                     GATE list = ZALL + AQP-FULL + 5 named runners + deb-staleness-* +
                                 modules/*.repl + KURSAN + 6 named scratch proofs
_enforce_coverage.py 777 matchable enforce sites, 753 pinned (96%); LIVE unpinned 0
                     (all 24 unpinned sit in the dead 00_DPMF module)
_conformance.py      VIOLATIONS 0 · OBSERVATIONS 114
_info_measured.py    412 declared previews · 397 MEASURED · named-but-unmeasured 0 · 15 structural
_infostoa.py         0 to review  (mutation-tested, so the 0 means something)
_ladder.py           clean — every mint ladder tiles its collection once, within the 70-position budget
_vacuous.py          4,158 positive assertions · VACUOUS 0 · WEAK 12 (all documented inside the tool)
_expectfail.py       1,147 expect-failure sites · 1,112 strong · 35 weak, all in UNGATED scratch files
_shadowed.py         0 hard-read candidates · 1 partial shadow (04_RPS.pact:3027)
_eagerlet.py         0 unannotated  (see §5 item 3 — read as "argument-named variant exhausted")
_foldeager.py        1 [read] site · 4 [index] sites, all open and pinned
_deadbind.py         150 dead let-bindings (0 heavy · 95 point reads · 55 pure compute)
_colproj.py          0 — no projecting read asks for a column its own table's schema lacks
```

Scale for context: Pact source (`1_SOVEREIGN` + `2_CITIZEN`) **113,666 lines / 93 files**; REPL
tests **103,379 lines / 259 files** — roughly 1:1. `REPL/TOOLS.md` indexes **43** analysis scripts.

# 7. Red-team defects — the adversarial round (families A–K)

*Added 2026-09-16. Until this section existed, **9 of the 12** red-team defects were recorded only in
`RED-TEAM-REPORT.md`, and this ledger's headline of **131** silently excluded them. That is the same
failure this document catalogues elsewhere — a true record whose coverage stopped — sitting in an
audit artefact. `_redteam.py --check` now fails the gate if a `FIXED` attack is absent here, so the
two records cannot diverge again.*

**These are NOT folded into the 131.** That figure is compiled from the project's own records with a
documented provenance caveat at the top of this file; changing it would break that provenance. The
red-team count is stated separately and is **directly verified** — every entry below was measured
exploit-first, fixed, and pinned by an assertion that goes red if the fix is reverted.

| id | family | the defect | pinned by |
|---|---|---|---|
| **RT-A-001** | A | add-liquidity reachable through **two** Talos doors; one skipped the `lp-churn` deterrent — 53.0 vs 557.03 on the same op | `<<RT-A-001>>` *(also §1)* |
| **RT-A-003** | A | `URC_RBT` divides by the pool index; **`index = 0` is a live state** (5 AOZ pools at deploy) and `ATS\|C_Coil` died with `Arithmetic exception: div by zero` | `<<RT-A-003c/d>>` |
| **RT-B-001** | B | `P\|UEV_IMC` passed for the **master key**, which is not a module — the gate that makes "Talos is the only path" true | `<<RT-B-001>>` *(also §1)* |
| **RT-D-002** | D | NFT possession decided by an **11-character abbreviation** — `OI\|UC_ShortAccount`, ~6 characters of entropy — while the full-account `nonce-supply` it had already bound went unused | `<<RT-D-002d/e/f>>` |
| **RT-F-001** | F | `MTX\|C_AddLiquidity` collects its whole deterrent in step 0 and validates in step 1; a stranger's swap turns the victim's own pact into its failure branch | `<<RT-F-001>>` *(also §1)* |
| **RT-H-001** | H | `SWPU\|X>SWAP` — the no-slippage path reached by the `-1.0` sentinel — validated the wrong operand | `<<RT-H-001>>` |
| **RT-H-002** | H | the `<= 50.0` slippage ceiling lived in a **constructor** whose `@doc` says *"Called by the UI"*; the chain reads `slippage-percent` back out of a caller-supplied object. Forged `9999.0` drove the floor to **−98,990** | `<<RT-H-002>>` |
| **RT-H-003** | H | the **BAR sentinel as a table key**: `C_HotRecovery`'s eager `let` read DPOF keyed by `"\|"` before any guard could run — the identical bug fixed in `C_Recover` **twenty lines below, three days earlier** | `<<RT-H-003c/e/f/g>>` |
| **RT-I-001** | I | `iz-gassles-patron` read the *smart-account* flag, so **every** smart account was gas-exempt; `UEV_Patron` — which enforces that only `DALOS\|SC_NAME` may be a smart patron — sat inside the branch that only runs **when collecting**, so the exemption jumped the guard written to constrain it | `<<RT-I-001h/i>>` |
| **RT-J-001** | J | `C_ClearDispo` zeroed a negative OURO balance through a **one-sided** `DALOS::XB_UpdateBalance` with no supply update — OURO supply **8.0 below** the sum of all balances, widening by every dispo ever cleared | `<<RT-J-001c/d>>` |
| **RT-K-001** | K | **3 of 7** ATS previews disagreed with their execs: Fuel **quoted success** (*"Succesfully fueled …"*) for an op that refuses; ColdRecovery threw a raw ledger error **printing the caller's full account**; DirectRecovery threw div-by-zero; HotRecovery refused for a different reason | `<<RT-K-001b…f>>` |
| **RT-K-002** | K | `INFO_DPTF\|Burn` / `\|Mint` quoted *"Succesfully burned/minted 1.0 NOSUCHTOKEN-98c486052a51"* for a token that has **never existed** | `<<RT-K-002b/c>>` |
| **RT-K-007** | K | `UEV_LiveAnchor` was written to say *"Anchor `<id>` must be alive for operation"* and **could never reach that input**: `UR_ANK\|State` beneath it was a bare `read`, so the raw table error fired one line earlier, every time | `<<RT-K-007a/b/c>>` |
| **RT-K-006** | K | every **citizen launchpad** sale priced through `DEMIPAD::URCi_Deposit`, which could not share the exec's inline amount check: buying **zero** was **quoted**, and buying **negative** was refused in a *helper's* words rather than the op's | `<<RT-K-006b/c/d>>` |
| **RT-K-005** | K | both chilled-liquidity previews died on `DPTF ID \| does not exist` — the **BAR sentinel** reaching a token check — for a pair whose real problem is frozen LP being off, and whose exec does not say so until **step 1, after step 0 has charged** | `<<RT-K-005b/c/d>>` |
| **RT-K-004** | K | `INFO_DPNF\|Burn` died on a raw properties read while its exec answered cleanly **about a role on a collection it had not established exists** — *"NFT Burn Role for NOSUCHCOL-… must be set to true"*, true and useless | `<<RT-K-004a/b/c>>` |
| **RT-K-003** | K | `INFO_DPOF\|DeployAccount` quoted *"Succesfully deployed … for DPOF NOSUCHOFT-98c486052a51"*; and its exec died on a raw VerumRoles read **despite already calling `UEV_id`**, which sat in the `let` body under a binding that reads that very table | `<<RT-K-003a/b/c>>` |

**Red-team total: 27 attacks across 11 families, 17 defects, all fixed and pinned.** Ten attacks were
refused — and **seven of those by a guard other than the one the attack was about**, which is the
programme's most durable result: *the guards in this system are present and they hold; what fails is
the arithmetic around them and the order in which things happen.*

## 7.1 What each fix changed, and how it was proved

Full narratives live in `RED-TEAM-REPORT.md` (Stages 0–16). Recorded here is the measurement and the
repair, because a ledger that only names a defect cannot be audited.

- **RT-A-003** — guard `(> index 0.0)` placed inside `URC_RBT`, *the function that divides*, because
  the exec path and the INFO previews **share** it: one `enforce` covers both. A healthy pool still
  prices normally (non-vacuity). The inflation attack the hunt began with is **refused on
  arithmetic** — 24-decimal RBT precision makes it need ~10²⁴× the pool's supply — and that is worth
  recording, because audit **#11M** bounds the KickStart *ratio*, not the *scale*, so it is the
  precision and not that bound which closes it.
- **RT-D-002** — the NFT branch now spends `nonce-supply`, the `AccountSupplies` read keyed by the
  **complete 162-character account**. Purely **additive**: the original check keeps its position and
  its message, because `[6.4]_AQP-EXHAUSTIVE-DPNF` pins that refusal *by message* and my first
  attempt — which reused it — turned the gate red. That failure also revealed the AQP path calls with
  `amount = 0`, so a quantity check does not subsume a possession check.
- **RT-H-003** — `with-capability` hoisted above the binding group (the `C_Recover` repair,
  re-applied) plus a `URC_IzPresentHotRBT` check, because the toggle and the Hot-RBT are
  **independent**: `ATS\|S>SWITCH-HOT-RECOVERY` lets an owner enable recovery on a pair that has
  none, and `<<RT-H-003d>>` constructs exactly that state through the owner's own client op.
- **RT-I-001** — `iz-gassles-patron` now compares against `GOV\|DALOS\|SC_NAME`. The designated
  account stays exempt (DSP's daily minters untouched); every other smart patron reaches
  `UEV_Patron` and is refused **by name**.
- **RT-J-001** — the balance write is paired with `XBv_UpdateSupply … true`. This was the **only
  one-sided** call to `DALOS::XB_UpdateBalance` in the tree; the other four sites are the two halves
  of a transfer or DPTF's own dispatch.
- **RT-K-007** — **third instance of one shape, and the first where the obstruction was a READER
  rather than an eager `let`.** `C_Recover` (2026-09-12) and `C_HotRecovery` (RT-H-003) had their
  capability below the bindings; `C_DeployAccount` (RT-K-003) had its check below the bindings; here
  the check sits in exactly the right place and *the value it reads raises before it can be tested*.
  Same lesson from a new direction: **a guard being present is not a guard being reachable, and
  `grep` cannot tell the two apart.** Fixed by defaulting `UR_ANK|State` — an anchor that does not
  exist is not active, which is what both callers mean by the question. Non-vacuity pins that the
  refusal is **derived from the argument** rather than a constant: a second id must appear in its own
  message.
- **RT-K-006** — the **fix point** is why this one earns its runtime. Spark, Snakes, Custodians and
  StoicPay all price through `DEMIPAD::URCi_Deposit` and all execute through `DEMIPAD|C>DEPOSIT`,
  and the amount check lived **inline in the capability**, where no reader could share it. Extracted
  to `UEV_DepositDollarAmount`: **one definition, four sales**, demonstrated on StoicPay as well as
  Spark. The sale's own `amount <= remaining-supply` gate was deliberately left alone — remaining
  supply changes as other buyers act, so it is transient (RT-K-002).
- **RT-K-005** — worth more than a tidier message, because `SWP|C_AddIcedLiquidity` is a **defpact**:
  `UEV_AddChilledLiquidity` refuses the door in **step 1**, and RT-A-002 already measured that
  **step 0 succeeds and collects the initiation fee**. The quote is therefore the caller's only
  chance to learn the door is shut before paying to find out — and what it said instead named the
  **separator** as a token. Only the frozen-LP half is checked in the preview; the other enforce
  depends on the amounts, which is transient. Non-vacuity deliberately isolates the *condition*
  rather than the function: the **Standard** door must still quote the same pair and amounts.
  The bad-id sweep over five other SWP ops returned **five clean negatives**.
- **RT-K-004** — the divergence exposed an **exec diagnosis bug** as well. `DPDC-MNG|C>BURN-NFT`
  checked the burn *role* before establishing the collection exists, so for a non-existent id it
  answered *"NFT Burn Role for <id> on Account <acct> must be set to true for exec"* — true, and
  useless, because there is no collection to hold a role on. `UEV_id` (which DPDC already has) now
  runs first, and the preview calls the same function. The preview was given **only the structural
  check, not the role check**: per RT-K-002, a preview validates what the caller *cannot* change,
  not what they can.
- **RT-K-003** — the exec's guard **already existed and could not run**. `C_DeployAccount` called
  `UEV_id` from the `let` **body**, three lines under a binding group whose second entry is
  `(create-role-account (UR_Verum4 id))` — a read of the same table. Pact evaluates every binding in
  a group before the body, so the check written for exactly that input was unreachable. **Third
  occurrence of one shape**: `C_Recover` (fixed 2026-09-12), `C_HotRecovery` (RT-H-003), and here.
  *A validation placed in a `let` body cannot protect a read placed in that `let`'s bindings* — and
  the guard being **present** is what makes it hard to see, because grep finds it and the reviewer
  moves on. Fixed by hoisting it, plus the same call from the INFO wrapper.
  Five of the six DPOF ops swept were already **in parity** (both paths giving the same raw
  properties-table error); `<<RT-K-003d>>` pins that parity deliberately **without** blessing the
  shared wording, so it keeps holding when the wording is improved on both sides.
- **RT-K-001 / RT-K-002** — every repair **shares a guard**, none copies a message: a new
  `UEV_FuelableIndex` called by both the capability and the preview; the recovery previews calling
  the very `UEV_*RecoveryState` their capabilities call; one zero-index guard on
  `URCv_RTSplitAmounts` covering all **ten** of its call sites; `UEV_id` inside `URCi_Burn`/`Mint`.

## 7.2 The distinction family K is applied with

Not every preview/exec disagreement is a defect, and deciding otherwise would have meant adding
validation to 401 previews unilaterally:

1. **Structural impossibility** — the token does not exist, the index is zero, there is no Hot-RBT.
   Nothing the caller does makes the op available, so a quote is **wrong**. Fixed.
2. **Transient affordability** — balance and roles change between quote and submission. That is the
   normal life of a quote. `INFO_DPTF\|Transfer` quotes 99,999,999 BUSD against a balance of
   8,929,990; `post-text` reads as the success *template*, not a prediction.
   **DECIDED (2026-09-16): left as-is, and pinned** (`<<RT-K-002e>>`). Three reasons. A preview that
   validates balance stops answering *"what would this cost"* and starts answering *"can I do this
   right now"* — a different contract, across 401 functions. The balance it would check is **stale
   by submission anyway**, so a validating preview trades one wrong answer for a more confident
   wrong answer. And nothing is unsafe: the exec refuses correctly, so the cost of the current
   behaviour is a failed transaction, not a loss. The pin makes the behaviour explicit and
   unchangeable in silence, which is what the record needs.
3. A **raw internal error** in a preview is wrong under either answer — `try` cannot catch an
   arithmetic exception, so no caller can handle it.

## 7.2a Instrumentation: the scanner that could not see the shape it was for *(2026-09-16)*

Four instances of *"a guard that exists but cannot run"* were found **by accident** in two days —
`C_Recover`, `C_HotRecovery` (RT-H-003), `C_DeployAccount` (RT-K-003), `UEV_LiveAnchor` (RT-K-007).
`_eagerlet.py` covered the first three shapes and **modelled the wrong relation** for the fourth: it
looks for a hard read that *consumes* the guard's subject, while RT-K-007's read *produces* it. Added
as `--produced`, where the remedy also differs — the guard cannot be hoisted above the value it
tests, so the reader must be defaulted.

Chasing that exposed **two measured defects in `_pactlex.reader_kinds`**, the classifier shared by
`_eagerlet.py`, `_foldeager.py` and anything asking *"can this read abort?"*:

| | |
|---|---:|
| `UR_*` readers with a real body | 650 |
| defined in **more than one module** | **79** |
| and **disagreeing** on hard/soft | **33** |

1. **It keyed by bare name** and kept whichever body was longest, so a name defined in several
   modules got one module's verdict applied to all. `UR_AccountSupply` has five definitions — four
   soft, one hard. Ambiguous names are now **withheld** from `hard` and reported separately.
2. **`hard` meant "contains a raising read somewhere"**, not "can raise for the subject". A `read`
   whose key is a **constant** is a singleton config row that always exists and cannot abort for a
   caller's id; counting those and propagating them marked `UR_AccountRoleBurn` hard although every
   branch of it is a `with-default-read`.

**Measured effect:** hard readers **413 → 249**; `--wide` false positives **30 → 15**; narrow mode
still **0**. The correction improved the checkers that already existed, not only the new mode.

The detector itself took **three corrections against evidence** — 247 → 201 → 33 → 5 → **4** hits.
The instructive one: the existence vocabulary first included *"must be set"*, which matched
`UEV_LockState`, `UEV_EliteState` and the ATS recovery toggles — **not** this defect, because for a
pair that does not exist *"its lock must be set"* is a misleading answer and defaulting those readers
would manufacture the wrong-diagnosis problem RT-K-004 found in DPDC. **The signature only holds when
the guard's message already covers absence.**

It validated twice: it independently flagged `18_SWPLC.pact:926` — `UEV_AddChilledLiquidity`, which
RT-K-005 had reached by hand — and it flagged `CODEX|C>RELEASE-STOICTAG`, which turned out to be the
one place in the tree that answers this question properly:

```pact
(tag-row-found (not (= (try false (UR_STG|Data tag-name)) false)))   ;; try-wrap the probe
(tag-iz-active (if tag-row-found (UR_STG|IzActive tag-name) false))  ;; conditionalise the rest
(enforce tag-row-found "StoicTag not found")
```

**Four candidates remain as triage, not verdicts** — `08_ATS.pact:1790`, `18_SWPLC.pact:926`
(addressed), `02_SCORE.pact:884`, `05_FVT.pact:1843`. Each needs the same question asked by hand
before any reader is defaulted.

## 7.2b The same tool, two more defects — and the class it had been under-counting *(2026-09-16)*

§7.2a left **four `--produced` candidates** for hand-triage. Triaging them found one TOOL defect, and
fixing that found a second. Neither is a contract defect; together they changed the count of a known
contract class from two to seven.

**1. `\b` is not an identifier boundary.** `08_ATS.pact:1790` was reported as *"an enforce here tests
`c-rbt`"*. The enforce tests `c-rbt-amount`. In Python `\b` is a word/non-word transition and `-` is a
**non-word** character, so `\bc-rbt\b` matches *inside* `c-rbt-amount`. Pact uses `-` freely, so `\b`
silently turned every hyphenated name into a prefix match against every longer name containing it.
The same `\b` sat in **eight places across five tools**, including `reader_kinds`'s own hardness test
(a `read` keyed on `pool-id` "mentions" a parameter named `id`). Replaced by a shared
`_pactlex.ident_re`.

> **THE CORRECTION MATTERED MORE THAN THE FIX.** The first `ident_re` put `|` in the identifier
> class. That took `_docclaims.py` from **1 unverified doc claim to 25** — twenty-four of them false.
> Pact uses `|` as a **segment separator**, so `ATS|HOT-RBT|C_Repurpose` is searched for as
> `C_Repurpose`, and every standalone `C_Repurpose` in the corpus is preceded by one. **A checker
> that gets stricter and reports more is the easiest result to believe and the easiest to get
> wrong** — the number moves in the direction that flatters the change. One `grep` of one of the 24
> showed 17 live mentions and killed it.

**2. A fixed 300-character window is not an `enforce`.** Wrong in *both* directions:

* it **BLEEDS** into the next guard. `18_SWPLC.pact` has two adjacent enforces; scanning from the
  first, the window reached the second, so the tool took its **variable** (`iz-frozen`) from one
  guard and its **existence signal** (`exists`, in a sentence about *liquidity* existing rather than
  a row) from another, then named a third line. **That compound artefact survived hand-triage** —
  the site it named was real code that deserved a thought, so the wrong guard was reasoned about and
  a defensible conclusion reached for entirely the wrong reason.
* it **TRUNCATES**. An `enforce` whose message sits past 300 characters — every multi-line
  `(fold (and) true [...])` guard in AQP — loses its message, so the existence test cannot fire.

Running to the next `(enforce` fixes the truncation and keeps the bleed. The bound that is neither is
the form's **own balanced parens**; `_pactlex.balanced` was already imported.

**Measured:** `--wide` **15 → 6**, narrow **0 → 0**, `_pricesync --check` artefact byte-identical,
`--produced` surfaced **six** previously-invisible AQP sites. **Mutation-tested after each change** —
reverting RT-K-007's `UR_ANK|State` fix must make `--produced` name `UEV_LiveAnchor`, and does.

**What it then showed: G-37 … G-41.** Seven AQP guards claim existence while a hard read of the same
subject raises first. **Two were already ledgered** (G-20 `UEV_AddScoreEntityScoreContext`, G-21
`UEV_AddScorePoolAndScore`), both found by hand. Five were not — and one of the five is **G-20's
direct twin** in the same file. That is the strongest available evidence that hand-finding had been
*sampling* this class rather than enumerating it, and it is why the instrument mattered more than any
single site it found. All seven are annotated `;;PRODUCED-TRIAGED` at source; the mode now reports
**7 known, 0 unexamined**.

> A third annotation marker was added for them. `UNREACHABLE` and `CANNOT PROTECT` both **assert**
> something strong, and these guards *are* reachable and *do* protect the rows that exist — they
> answer a different question from the one the mode asks. Annotating them with an existing marker
> would have meant **writing down something untrue in order to quiet a scanner**, which is the
> cheapest possible way to corrupt a codebase's own record of itself.

## 7.2c Family G's threat model, converted from an accident into an invariant *(2026-09-16)*

RT-G-001 and RT-G-002 tested the two doors a hostile citizen module would knock on: a direct call to
a sovereign `C_` (refused by `P|UEV_IMC`) and `IGNIS::C_TransferDalosFuel`, the one client entrypoint
of 290 without an IMC gate (refused three times). Both REFUSED, and family G has found no defect.
*(2026-09-20: the second door was closed at the source — that function is now `XB_MoveDalosFuel`
behind `P|UEV_IMC`. RT-G-002 was rewritten to attack `coin.transfer` directly for the lower-layer
proof, so the property this entry rests on is still exercised rather than shadowed.)*

The door neither attack tried is the one Pact opens that most languages do not: **a modref is CODE**.
A function taking `module{SomeIface}` as a **parameter** is an entrypoint that executes
caller-supplied code inside the sovereign's own scope — and, for anything reached under
`with-capability`, inside its capability. A module deployed in the open `user` namespace implements
the interface and is passed straight in; `P|UEV_IMC` never sees it, because the hostile code is not
the *caller*, it is the *argument*.

**Measured: ZERO such parameters exist, across 7,630 members in 93 modules.** Every modref in the
codebase is bound internally — `(ref-X:module{I} CONCRETE-MODULE)` — naming the module at the call
site. That is *why* family G's threat model is bounded, and until now it was bounded **by accident**:
nothing stopped the next function from taking one.

Gated as `_conformance.py [no-modref-parameter]`. **Mutation-tested** — injecting
`(defun RT_HostileProbe:string (caller:string hostile:module{OuronetDalosV2}) ...)` into a module
body makes it fire with file, line and member; removing it returns the count to 0. The rule
deliberately balances the **parameter list only**, because a `let` binding a modref is the correct
idiom and appears in most members of the codebase.

> The first mutation attempt did NOT fire, and the reason is worth keeping: the probe was injected
> before the module opened, into the **interface** that these files declare first, and `members()`
> correctly skips interface stubs. A negative mutation result is not evidence the rule is blind
> until the mutation itself is verified to be in scope. **Check that the thing you broke is a thing
> the tool was ever looking at.**

## 7.2d Scanners that could not tell code from commentary *(2026-09-16)*

A survey after §7.2b: **18 of the Pact-analysing tools have no comment handling at all** — they match
their patterns against raw source. This codebase explains itself in prose that QUOTES CODE, so the
question is not whether that is sloppy but how much of it the scanners can see. Measured across
93 modules:

| token | real uses | exists ONLY in comments | inflation |
|---|---:|---:|---:|
| `C_Collect` | 508 | **26** | 5.1% |
| `URCi_` | 1578 | **45** | 2.9% |
| `with-default-read` | 260 | 11 | 4.2% |
| `(read` | 461 | 7 | 1.5% |
| `(enforce` | 875 | 6 | 0.7% |
| `(update` / `(insert` / `(write` | 567 | 3 | 0.5% |

**`_leakaudit.py` — fixed, exposure measured, effect nil.** It read raw source and re-derived its own
paren balancer without importing `_pactlex` at all. A commented `(update` becomes "the first
persisting write" in a function and mis-classifies every enforce after it; a commented `(enforce` is
a phantom guard. Now stripped, window bounded by balanced parens. **Output unchanged** — the 2 known
hits are real and the 20 comment-only writes happen not to land in functions carrying a pinned
message after them. Recorded as latent-bug removal, not as a fixed live defect.

**`_ignis_price_sheet.py` — fixed, and the bug is DEMONSTRABLE rather than latent.**
`_discards_cumulators` blanked string literals and left `;;` comments intact. It is the check that
would surface *an operation that builds an OutputCumulator and never bills it*. Unit-tested against
the two bodies directly:

| body | old | new |
|---|---|---|
| binds `ico`, never collects | `discards=True` (flagged) | `discards=True` |
| …plus `;;NOTE: the caller does (ref-IGNIS::C_Collect patron ico)` | **`discards=False` (hidden)** | `discards=True` |

One comment hides an unbilled operation. No current wrapper carries such a comment — the generated
artefact is byte-identical — but `C_Collect` appears in 26 comments across the tree, so the trigger
is one sentence away in a gate-enforced generator. **Under-reporting an unbilled op is the worst
direction for that particular check to be wrong in.**

**`_info_measured.py` — the cited number re-verified, and it holds.** This is the tool behind the
claim that the owner's first rule is satisfied. It stripped comments with `l.split(";;")[0]`, the
naive per-line form `_pactlex` was extracted to replace: it cannot see that a `;;` inside a STRING
is not a comment, and **100 string literals in this corpus contain one** (every file header's
Legend/Source line quotes `;;|| NEXT >`). Switched to `_pactlex.strip_comments` and re-run:

    cost previews declared 410 · client-facing 401 · named 401 · MEASURED 401 · not measured 0

**Byte-identical.** The affected lines are banner strings carrying no `INFO_` name and no
`"ignis-need"`, so the truncation never touched a counted token. The headline claim survives a
stricter instrument, which is worth more than the fix: it is now a re-verified number rather than an
unexamined one.

> The pattern across all three: **the fix changed nothing and was still worth making.** Two of the
> three answers were right by luck rather than by construction, and the third is a live trap waiting
> for a comment. A scanner that cannot distinguish code from commentary is not wrong yet; it is
> wrong as soon as someone documents the thing it is looking for — which, in a codebase that
> annotates its defects in place, is the most likely sentence anyone will write near it.

## 7.2e The tools-move had three survivors, and the checker built for it could not see them *(2026-09-16)*

`_toolpaths.py` exists because the 2026-09-14 move (`REPL/*.py` → `REPL/tools/*.py`) silently killed
eleven tools, and it is validated against that incident: run on the pre-repair tree it reports 11 of
11. It reported **clean** on the current tree. **Three tools were still dead.**

The checker models `open()` / `spec_from_file_location()` / `Path()` / `read_text()` — the
import-time death it was written from. It never looked inside
`subprocess.run([sys.executable, 'REPL/_thing.py', …])`, which is the *other* way a tool resolves a
sibling. Three tools resolved `_enforce_coverage.py` that way and still carried the pre-move path.

**They failed in three different ways, and only one loudly:**

| tool | symptom | why it survived |
|---|---|---|
| `_cheapseam.py` | exits with an error | **the error blamed the user's working directory.** "run this from the REPO ROOT" — so following the diagnosis never helped, because the diagnosis was wrong |
| `_orphanmatch.py` | **runs, reports a clean zero** | empty stdout from the failed subprocess became *"orphans examined: 0 … uncredited coverage: 0"*. A dead tool publishing a reassuring result |
| `_p33_classify.py` | prints nothing | silent |

`_orphanmatch.py` is the one that matters. Its real figure is **120 orphans examined** — the
conclusion (0 uncredited coverage) survives, but it was **unfounded for two days** and presented as
measured. *A zero from a tool that examined nothing is the most expensive kind of green.*

**Fixing the first bug in `_p33_classify.py` exposed a second**, which the first had masked: `ROOT`
was the literal `".."`, correct only when run from `REPL/`. It now resolves the repo root from
`__file__`. A tool that cannot start cannot show you its next defect.

### The checker's own off-by-one, found by fixing it

Teaching `_toolpaths` about `subprocess` immediately produced ten **false** positives on `_gate.py`'s
own `tools/_*.py` arguments — which resolve fine at runtime. `_chdir_base` counts the `dirname`
wrappers around `abspath(__file__)` and walks that many levels up **from a directory**. But the first
`dirname` converts a FILE path to its directory and only the rest walk up, so `_gate.py`'s two
wrappers (target: `REPL/`) resolved to the repo root.

It had gone unnoticed because **the one case it was validated against is flagged either way**:
`_tighten.py`'s stale `'_gate.py'` exists at neither base. The error only surfaces for a literal that
IS valid at the true chdir target — exactly what `_gate.py`'s subprocess arguments are. Fixed by
modelling the file rather than the directory.

**Mutation-tested end to end**: reintroducing `'REPL/_enforce_coverage.py'` into `_orphanmatch.py` is
caught at the right line and `--check` exits 1; restoring it exits 0; the tool's own `--selftest`
still passes 2/2.

### And the comment-blindness survey, closed with measurements rather than assumptions

Of the remaining Pact analysers, exposure was measured **per tool, against the patterns each one
actually uses** — not assumed:

| tool | its patterns | comment-only occurrences |
|---|---|---|
| `_ignis_cost_classify` / `_cost_inventory` / `_deter_worksheet` | `(defconst GAS\|…` | **0** (and their main pass uses a real tokenizer) |
| `_ignis_deter_worksheet` | `(deftable …` | **0** |
| `_prefixsync` | `(defun` / `(defpact` | **0** |
| `_colproj` | already stripped comments | 1 `.pact` string contains `;;`; upgraded to `_pactlex` anyway, output unchanged |

So the survey ends with three tools fixed and five cleared **by measurement**. "Probably fine" was
available and would have been wrong about `_leakaudit` and `_ignis_price_sheet`, both of which looked
equally fine.

## 7.2f The `--apply` guard was given to the five tools that caused the incident, not to the class *(2026-09-16)*

**Found by walking into it.** CLAUDE.md says *"Never run a tool to find out what it does — read its
docstring, or check the table in `REPL/TOOLS.md`."* A census that ran all 48 tools to establish which
were alive did exactly the forbidden thing, and the tree was rewritten: **188 files, 16,457
insertions.** A second, smaller run during an idempotency probe added **167 more**. Both were
stashed; nothing was lost, because the tree was committed. **"The tree was committed" is not a safety
property** — it is a description of luck at that moment.

**The mechanism is a mitigation that stopped at its own incident.** The 2026-09-15 repair added
`if "--apply" not in sys.argv: refuse` to the five `_fvt*` tools that had fired on import. The rule
was written down in CLAUDE.md as *"Tools that rewrite source require `--apply`"* — but two more
mutate-by-default tools existed, and CLAUDE.md's own tools table showed them being invoked **bare**,
three paragraphs above the rule. **The document contradicted itself, and the table is the half people
copy from.**

| tool | before | now |
|---|---|---|
| `_normalize_repl_layout.py` | rewrote every `.repl` on a bare run | refuses without `--apply` |
| `_subdivide_repl.py` | same | refuses without `--apply` |

**The guard is in `main()`, not at module level**, and that placement is the point:
`_normalize_repl_layout` *imports* `_subdivide_repl` to reuse `subdivide_text`, so a module-level
`SystemExit` would kill the importer — which is the same shape as the `_fvt*` tools having no
`__main__` guard in the first place. Verified: the import still works, `--apply` still does the work,
and two bare runs now change nothing.

**Two further facts the accident exposed, both worth keeping:**

1. **Running BOTH duplicates every banner.** `_normalize_repl_layout` already performs subdivision
   internally; `_subdivide_repl` does "only" that step. The docs imply it with the word *only*; the
   diff says it outright, twice per banner. Now stated explicitly in CLAUDE.md.
2. **The committed REPL layout has DRIFTED from its own formatter.** `--apply` is not a no-op on a
   clean tree: it changes ~167 files. That is expected — blocks are appended by hand between
   normalisation runs — but it means re-normalising is a deliberate, reviewable act and can never be
   folded into an unrelated commit. Anyone who runs the formatter "to tidy up" produces a 13,000-line
   diff that no reviewer will read.

> The general shape, and the reason this sits in the ledger rather than a commit message: **a
> mitigation written against the instances is not a mitigation of the class.** Five tools misbehaved,
> five tools were guarded, and the sentence generalising it was filed in a document whose own
> examples still showed the unguarded form.

## 7.2g Fixing the path is not fixing the swallow *(2026-09-16)*

§7.2e revived three tools killed by a stale sibling path. That repaired the trigger. The
**mechanism** that turned a dead dependency into a clean-looking result was still in place, in those
tools and in one more that matters more than either.

Surveyed every `subprocess` call site in the tool suite for an unchecked return code:

| site | consequence of a failed dependency |
|---|---|
| `_orphanmatch.py` | empty stdout → *"orphans examined: 0 … uncredited coverage: 0"* |
| `_p33_classify.py` | empty stdout → classifies nothing, prints nothing |
| **`_suite_stats.py`** | empty stdout → `grab()` returns `None` → surfaces at the first f-string, **five steps from the cause** |

**`_suite_stats.py` is the one that matters**, because it generates `REPL_SUITE_STATS.md`, which
`_figuresync --check` gates. And its own source already described this chain, verbatim, in the
comment above `TOOL()`. **GS-14 fixed the path that triggered it and left the swallow live** — the
same shape as §7.2f's `--apply` guard: the instance repaired, the mechanism documented, the mechanism
still armed.

All three now check the return code and refuse. **Mutation-tested**: reintroducing the stale path in
`_orphanmatch.py` produces

    _orphanmatch.py: _enforce_coverage.py --orphans failed (rc=2).
    REFUSING to report a zero derived from nothing.

and exit 1, where it previously produced a reassuring zero and exit 0. Restoring gives 120 orphans
and exit 0.

**The link GS-14 named as unverified was checked while here**, and it currently holds: the newest
green gate log, `REPL_SUITE_STATS.md`, and a live gate run all agree at **22,454**. Worth noting that
the tool finds that log by globbing `/tmp/gate*.out` and `/tmp/gate*.log` — so a cleared `/tmp`, or a
session that writes its gate output under any other name (this one used `/tmp/gate_*.txt`), leaves it
with nothing to read. That is now a loud failure rather than a quiet `None`.

**AND THE UNVERIFIED LINK DRIFTED WHILE THIS WAS BEING WRITTEN.** Regenerating
`REPL_SUITE_STATS.md` to test the new guard produced a real diff: **+11 comment lines**, all of them
the RT-F-001 scope note committed earlier the same day. So the stats file had been stale since that
commit, `_figuresync --check` reported clean throughout, and the gate stayed green — exactly GS-14's
point, still live. `_figuresync` compares the narrative documents **against the stats file**; nothing
compares the stats file **against the tree**. Regeneration is manual and nothing requires it, so the
drift is silent and grows with every commit that touches a `.repl`.

Not a defect in a contract, and not worth gating a full regeneration on every commit — but the
figure `REPL_SUITE_STATS.md` publishes is a *snapshot*, not a *measurement*, and this entry is the
evidence for that distinction rather than an assertion of it.

> **A zero is a claim, and a claim needs a denominator.** Each of these tools printed one that was
> true of its input and false of the world, because its input had silently become empty. Checking
> `returncode` costs one line and converts the entire class from *silent wrong answer* to *loud no
> answer* — which is the only trade worth making in an instrument.

## 7.2h The authorise-first ruling was swept in one band and never applied to the other *(2026-09-16)*

CLAUDE.md records the 2026-09-14 owner ruling — *authorisation precedes validation inside a
`defcap`* — and states it was **"Swept across all 18 sites that had the two in the wrong order."**
Re-deriving that set found the sweep was **complete for the band it was run over, and never run over
the other one** — a different and more useful statement than "the sweep missed sites".

### The sweep's own band: two residual sites, both in the ruling's own module

Scanning all **989 `defcap`s** for the sweep's literal definition — a business `enforce` preceding a
`compose-capability` of a `GOV|*_ADMIN` — leaves exactly **two**, and both are in `01_DALOS.pact`:

| site | the shadowing guard | why it shadows |
|---|---|---|
| `GOV\|MIGRATE` | `(enforce gap "Migration can only be executed when Global Administrative Pause is online")` | **GAP offline is the normal state.** In normal operation *every* caller — admin or stranger — was refused by the business rule and `GOV\|DALOS_ADMIN` was never reached. |
| `GOV\|GAP` | `(enforce (!= gap current-gap) …)` | Refuses a no-op flip before the admin gate. Weaker — the caller can pick the other boolean — but the same shape. |

`GOV|MIGRATE` is the motivating case **verbatim**. The ruling was written against
`GOV|WIPE_ALL-TREASURY-DEBT`, where "a solvent treasury is the normal state" made the admin gate
unreachable; here "the pause is off" is the normal state and does the same thing. Delete
`GOV|DALOS_ADMIN` from that capability and every refusal is byte-identical — the ruling's own test
for *a shadowed gate is indistinguishable from an absent one*.

What makes this a **methodology** finding rather than two more defect rows: the correctly-ordered
shape was already in the same file. `DALOS|C>TOGGLE-ACCOUNT-CREATION-STOA` composes
`GOV|DALOS_ADMIN` **first** and enforces after. `01_DALOS.pact` held both the swept shape and the
missed shape ten lines apart, and nothing short of a scan tells them apart by reading.

Both hoisted (G-42, G-43), under the sweep's own recorded precondition — *check what the
authorisation is nested inside*: in both, the `compose-capability` is a flat form in the `let` body,
not a branch of an `if`/`and`/`or`/`cond`, so no caller's authority changes. The four tests pinning
these messages (`DALOS-ADMIN-03b` ×2, `DALOS-G3`, `LQD-03pre`) all sign `PK_AncientHodler`, which the
sibling `TOGGLE-ACCOUNT-CREATION-STOA` assertion proves satisfies `GOV|DALOS_ADMIN` — it reaches that
cap's *business* message through an admin-first gate. Admin passes the hoisted gate, the business
rule still fires, all four keep their wording. Gate green.

### The band that was never swept

The ruling says `GOV|*_ADMIN` **"or equivalent"**, and CLAUDE.md's own prefix table defines `CAP_*` as
*"Ouronet account-ownership enforcement"* — an authorisation gate by any reading. Extend the scan to
those and the count is **62 `defcap`s across 23 files**, none touched by the sweep. The admin band was
swept clean; the **owner** band was never in scope.

### The count is definition-sensitive, and that is the finding

Four readings of "authorisation", same tree, same question:

| definition | sites |
|---|---|
| `compose-capability (GOV\|*_ADMIN)` only — the sweep's literal scope | **2** |
| + `CAP_*` account-ownership gates | **62** |
| …restricted to those whose shadowing `enforce` reads state first | **36** |
| an earlier detector written the same day, same intent | **50** |

**A headline of "N ordering violations" would have been a property of the detector, not of the
contracts**, so none is published as a defect count. What the table *does* support is the structural
claim above: one band swept, one band never.

### Why the remedy is not a blanket reorder

Reordering all 62 would be actively wrong, and the suite proves it. **Two suites deliberately depend
on the current order** to reach an argument guard *without a signature*:

- `[6.2.10]` `TX-AQP-NEG-SCRCTL` — *"`SCR|C>ROTATE-OWNERSHIP-SCORE` enforces … BEFORE
  `CAP_EnforceAccountOwnership`, so the distinctness half is reachable without any signature."*
- `[6.4]` `<<TX-AQP-FA01>>` — the same construction for the FVT twin.

Hoisting the ownership gate there would make the *distinctness* clause unreachable without a
signature: it trades one unobservable guard for another rather than removing one.

> **Ordering can expose only ONE of two state-dependent guards at a time. A fixture that satisfies
> the first guard exposes BOTH.** Ordering is a *proxy* for testability — neither necessary (a
> fixture does the job without it) nor free (it can hide the guard it displaces).

### What was actually defective: four owner gates, three never reached

The defect is not the ordering, it is the **unobserved guard**. Four AQP owner gates sit behind a
*latched* flag — once false it is irreversible, so the gate behind it is permanently unreachable for
that entity (`SnakesTreasury` holds `can-upgrade=false` forever). Exactly **one** had ever been
reached by a non-owner:

| defcap | shadowing enforce | non-owner test before 2026-09-16 |
|---|---|---|
| `FVT\|C>CONTROL-FVT` | `can-upgrade` | **yes** — `<<TX-AQP-NEG-OWNER2>>` |
| `SCR\|C>CONTROL-SCORE` | `can-upgrade` | none |
| `FVT\|C>ROTATE-OWNERSHIP-FVT` | `can-change-owner` ∧ distinct | none |
| `SCR\|C>ROTATE-OWNERSHIP-SCORE` | `can-change-owner` ∧ distinct | none |

Every `expect-failure` on the latter three signed as the **owner**, so their
`CAP_EnforceAccountOwnership` had never once been shown refusing anybody — the precise condition the
ruling exists to prevent, reached by a route the ruling does not mention.

Closed additively in `<<TX-AQP-NEG-OWNER2>>`, which already held the fixtures (`ResumeVacScore` /
`ResumeVacVault`, owned by ANHD, EMMA as foreign signer) and had already demonstrated the
fixture route for `CONTROL-FVT`. For rotation, passing EMMA as the *new* owner satisfies distinctness
by the same fact that makes her a non-owner — the one argument that cannot accidentally trip the
guard instead. Each refusal is preceded by an `expect` pinning the flag it depends on, so a future
suite that latches a flag early turns the **precondition** red rather than letting the refusal go
quietly vacuous — the failure mode the block's original comment described in prose but did not assert.

### The instrument for the general question, and the three defects found by validating it

"Which owner gates has no test ever reached?" is measurable, and a detector was written for it: map
`CAP_*`-bearing `defcap`s → the core `C_` that acquires them → the Talos wrapper that calls it → any
`expect-failure` whose refusal is attributable to that gate. It was validated against known ground
truth — the three tests added above must flip **exactly** three entries — and it was **wrong three
times** before it did:

1. **Name collision.** It matched the bare core name `C_Control`, which **seven modules define**, so a
   keyset test on DPTF's op credited SCORE's gate. The `\b` lesson of §7.2a one level up: *a name
   unique inside its module is not unique in the tree.* Fixed by resolving `ref-X::fn` through the
   `(ref-X:module{Iface} MODULE)` bindings of the enclosing Talos defun.
2. **Fixed-width window.** It read 900 chars after each `expect-failure` instead of the balanced form,
   so one keyset test credited every op in the same `map print` list. **Verbatim the defect fixed in
   `_eagerlet.py` earlier the same day**, reintroduced in the instrument written to audit that class.
3. **Proxy too narrow.** `Keyset failure` is the `CAP_*` signature, but a `defcap` may check ownership
   by hand with its own wording — `DSA|C>DEFINE-VAULT` *is* driven by a non-owner
   (`"Only the FVT owner may define the delegation vault"`, `Kursan/dsa-agency-tests.repl`
   `<<DSA-VAULT-01>>`) yet was reported unobserved. Fixed by also collecting each `defcap`'s own
   ownership-worded `enforce` messages.

**4. It recognised only one of the two ownership refusals.** `CAP_EnforceAccountOwnership` is an
`if` on account type: a `Ѻ.` standard account raises a raw keyset failure, a `Σ.` **smart** account
raises *"Smart DALOS Account … Ownership could not be verified!"*. Only the first was a signature, so
every gate on a smart-account-owned entity read as unobserved even where a test drove it. Found the
same way as defect 3 — by running the attack and reading what came back instead of what was expected
to. DPTF's special-role trio is owned by a `Σ.` account and refuses in exactly those words.

Each of the four was found by *using* the tool, never by reading it. That is the argument for
treating a new instrument's first number as a hypothesis: this one was wrong four times, and three of
the four wrongs were in the direction of **false comfort**.

After all four, it reproduces the hand result exactly and clears `DEFINE-VAULT`. Measured over
**112** owner-gated `defcap`s reachable from a named Talos op:

| state of the tree | observed refusing somebody | never observed |
|---|---|---|
| before 2026-09-16 | **19** | **93** |
| + the three `[6.2.10]` latched-flag witnesses | 22 | 90 |
| + `RT-D-003` / `RT-D-004` (the transfer doors) | 24 | 88 |
| + the two `[6.2.10]` row-existence witnesses | 26 | 86 |
| + the two SCORE boost-link witnesses | 28 | 84 |
| + recognising the SMART-account refusal (defect 4) | 29 | 83 |
| + the three `DPTF|S>` special-role witnesses | 32 | 80 |
| + the two `ATS|S>` parameter witnesses | 34 | 78 |
| + the two `DPDC-S|C>` set witnesses | 36 | 76 |
| + the two DPDC nonce-level witnesses | 38 | 74 |
| + `FVT|C>SET-SPLIT-MODE`, one line beside its sibling | **39** | **73** |
| …of the 38 whose gate sits after a business `enforce` | 11 → **29** | 27 → **9** |

**EVERY ROW ABOVE IS AGAINST A DENOMINATOR OF 112, AND THE TREE HAS 185 OWNER-GATED `defcap`s.**
*(corrected 2026-09-17)* The mapping followed **one hop** — a Talos wrapper calling a function that
acquires the cap — and **73 caps were excluded from their own ratio**, which reads as neither
witnessed nor unwitnessed. The excluded set was not a random third: it held the entire **DEBIT
layer** (`DPTF|C>DEBIT`, `DPOF|C>DEBIT`, `DPDC-C|C>SINGLE-DEBIT`) and `DPTF|C>X-TRANSFER` — the
gates that actually stop a stranger moving someone else's tokens, and, in `DPTF|C>DEBIT`'s case,
**the gate RT-D-003 was written to witness.** The tool could not see the thing its own test proves.

The chain broke at a **non-gated intermediary**: `C_Transfer` acquires `DPTF|C>CLASS-1-TRANSFER`,
which carries no `CAP_` of its own and merely *composes* `DPTF|C>X-TRANSFER`, which carries the
sender check. Recording only already-gated caps severed the transfer family at that link. Closing
over core→core calls **and** `compose-capability` edges, then filtering to gated caps last:

| | before | after |
|---|---|---|
| denominator | 112 | **167** |
| excluded, i.e. unassessable | 73 | **18** |
| observed | 39 | **63** |
| shadowed subset, actionable | 9 | **23** |

**The corrected actionable figure is 23, not 9.** The fourteen extra were never "closed" — they were
never visible. Progress reported against an excluding denominator flatters itself, and this is the
second time in the same programme that a ratio has been published without its exclusions: §7.2g
recorded the same error in other people's tools, and it recurred in mine.

**HOW loose, measured — by DEPTH, after two wrong metrics.** The question is which gate a refusal
*belongs* to. The answer is the hop-distance from the op the test actually called:

| credit | caps | what it is worth |
|---|---|---|
| **depth 0** — the called op's own gate | **46** | attributed: the refusal *is* this gate |
| depth 1 | **9** | circumstantial |
| depth 2+ — merely on the path | **8** | proves nothing about this gate |

**A depth-2+ credit is not automatically work, and treating it as work would have generated seven
impossible tasks.** Some gates are **structurally inner**: composed by another capability, or
acquired only by an `XE_` forward-module entrypoint, which by StoicSyntax is called by another
*module* and never by a client. No client-surface test can attribute a refusal to those — the outer
gate refuses first, by design. `--weak` now splits them:

| | |
|---|---|
| **testable** — a client `C_`/`A_` acquires the gate | **0 remaining** |
| **structurally inner** — composed, or `XE_`-only | **7** |

The seven: `AQP|XE>{COLLECTABLE,TRUE-FUNGIBLE}-POOL-CUSTODY`, `DPTF|C>UPDATE-SPECIAL`,
`DPOF|C>UPDATE-SPECIAL` (all `XE_`-only), and `DPTF|C>X_TOGGLE-TRANSFER-ROLE`,
`DPOF|S>X_TOGGLE-TRANSFER-ROLE`, `LIQUID|C>X_WRAPPER` (acquired by *nothing* — composed only).

The single testable one, `ATSU|C>KICKSTART`, was **credited by the wrong test entirely**:
`CONFORMANCE.repl` `<<CONF-05>>` drives `ATS|A_KickStart`, the **admin** path, and is refused by
module governance. That refusal is real and says nothing about pool ownership — the capability's own
`@doc` states the two paths differ on exactly this point: *"Owners needing a higher ratio use
A_KickStart, gated by module governance instead of pool ownership."* `ATS-G25` drives the
owner-facing `ATS|C_KickStart` instead.

**Depth is a proxy and it under-rates as well as over-rates.** `DPTF-G14` / `DPOF-G14` were written
specifically for `DPTF|C>ISSUE` and `DPOF|C>ISSUE`, and land at **depth 1**, not 0, because the Talos
wrapper reaches the core issue one hop further in than the metric's seed. The tests target those
gates exactly; the number says "circumstantial". Read the column as *evidence strength*, never as a
verdict — the same caution the observed count itself carries.

**The depth-2+ column is a worklist, and it found two gates on its first day.** `DPOF|C>BULK-TRANSFER`
and `DPDC-T|C>BULK-TRANSFER` each sat in the observed column, credited from four hops away, while no
test had ever driven either with a non-owner. Both are the **plural door** beside a singular one that
*was* witnessed — the same sibling-gate trap that left `FVT|C>SET-SPLIT-MODE` unwitnessed one line
from a passing test, and `DPTF|C>MULTI-TRANSFER` unwitnessed beside `RT-D-001`. Three instances now,
in three different families: **a separate `defcap` is a separate gate, and an adjacent green
assertion is the most convincing way for one to stay dark.**

Two earlier cuts of this metric were wrong, both in the direction of a tidy number:

1. **A binary** — "attributable" only when the crediting op reached exactly one gate — scored
   **1 of 63** and read as *the observed column is worthless*. It wasn't; it was the wrong axis.
2. **Dilution** (how many caps share a credit) was better but still wrong, because it ranks a test
   by its blast radius rather than by its target. It filed `SWP|C>ENABLE-FROZEN` as
   "near-worthless" evidence when `[6.3]_SWP.repl:3180` is a test written *specifically* for that
   gate — the M7 regression — which happens to sit on a path reaching ten others.

Depth separates them correctly: `SWP|C>ENABLE-FROZEN` is depth 0 from `SWP|C_EnableFrozenLP`, while
`DPTF|C>ISSUE`, credited by the very same refusal, is three hops downstream and proves nothing.
Selecting the **shallowest** credit rather than the first one found matters too: `DPTF|C>DEBIT` was
reported at depth 3 via `ORBR|C_WithdrawFees` while RT-D-003 — written specifically to witness it —
credits it at depth 0. A metric that ranks evidence must not pick its evidence by file iteration
order.

**A single number chosen to summarise a distribution is a claim about that distribution**, and I made
that claim wrongly twice in one day, in my own metric, about the caveat it exists to quantify.

**A DEMONSTRATED instance of the upper bound being loose, found the day it was introduced.**
`DPOF|C>TRANSFER` was scored **observed** before any test had ever driven a non-owner ortofungible
transfer — it was credited transitively by some other op that reaches it. `DPOF-G13` (2026-09-17)
wrote that attack for the first time: LUMY pays and receives, EMMA is named as sender, and the
refusal names EMMA's key. **The measured counts did not move**, because the gate was already in the
observed column. So the gap was real, the test was worth writing, and the tool said it was covered.
Use the observed column to decide nothing; use the actionable list to decide what to write next.

**The correction is not free, and the tool now says so in its own output.** Transitive reachability
makes **`observed` an UPPER bound** — a test that drives op A and is refused credits every gated cap
reachable from A, while only one of them actually refused; attribution along a path is reachability,
not proof. **`never observed` is therefore a LOWER bound on the gap**, which is the safe direction:
everything on the actionable list is genuinely unreached by any test, so the list is sound but
incomplete. It is a worklist, not a coverage score.

Re-run it with `python3 REPL/tools/_ownerobs.py`; the rows above are checkpoints on one measurement,
not four separate claims.

**What "never observed" means, precisely:** no test pins a refusal attributable to that gate — so
deleting the gate would turn nothing red. It is *not* a claim that the gate is wrong — RT-D-003 below
is the worked example of a gate whose defcap really is missing the line while the tree is still safe.
The denominator is also a floor: an op reachable other than through a Talos wrapper on the right
module ref is not counted at all (`DPTF|C>X-TRANSFER` reads `observed=None` while RT-D-001 plainly
exercises it). Under-counting observation is the safe direction for this question; over-counting
would manufacture false comfort.

**The instrument is installed, not quoted.** It lives at `REPL/tools/_ownerobs.py`, resolves its
paths from `__file__`, and carries the three validation failures above in its own docstring — so
these figures are a *measurement* anyone can re-run, not a snapshot. That distinction is the one
§7.2g had to make about `REPL_SUITE_STATS.md`, and quoting a number from a script in `/tmp` would
have reproduced exactly the defect that section records.

The sharpest instance is the **transfer family**, and it was confirmed by hand rather than taken from
the tool. The entire suite contains **exactly one** non-owner transfer test —
`RedTeam/[RT-D]_Ownership.repl` `<<RT-D-001>>`, *"paying the gas does not prove you own the sender"*,
on `DPTF|C_Transfer`. `DPOF|C>TRANSFER`, `DPOF|C>BULK-TRANSFER`, `DPDC-T|C>TRANSFER`,
`DPDC-T|C>BULK-TRANSFER`, `DPDC|C>TG_TRANSFER-R` and `DPTF|C>MULTI-TRANSFER` all gate on
`CAP_EnforceAccountOwnership sender` and **none of them has ever been shown refusing a non-owner**.
Their negative tests drive list-shape and nonce guards with the owner as sender. This is the
*sampled-not-enumerated* pattern of §7.3 applied to the highest-value operation surface in the tree:
family D has two attacks and they cover one cap.

**Closed for the plural door (RT-D-003, 2026-09-16).** The first of these was written, and the
attempt is worth recording because the static reading was wrong in an instructive direction.
`DPTF|C>MULTI-TRANSFER` reproduces `DPTF|C>X-TRANSFER`'s checklist per id — transferability, pause
state, both freeze states, move-role — and is missing **exactly one line of it**: the
`CAP_EnforceAccountOwnership sender` that X-TRANSFER opens on. It checks the RECEIVER instead, and
only when `method` is true and the receiver is a smart account. Read statically that is a
theft-grade hole in the highest-value op in the module.

**It is not one, and only running the attack showed why.** The refusal arrives as
`Keyset failure (keys-all): [PK_Ancie...]` — the victim's key — because the ownership check for true
fungible movement lives **one layer down**: every debit leg calls `DPTF::XB_DebitTrueFungible`, which
acquires `DPTF|C>DEBIT`, which carries `CAP_EnforceAccountOwnership account`. Every debit path in the
module inherits it, so the plural door is shut despite its own defcap not shutting it.

That is the fact worth keeping: **for DPTF, sender ownership is a property of the DEBIT layer, not of
the transfer defcaps.** X-TRANSFER's own check is therefore a *second* enforcement of the same rule,
and a reader comparing the two defcaps will conclude the plural one is broken. It is not.

The test still earns its place, and for a sharper reason than the one it was written for:
`DPTF|C>DEBIT`'s ownership check was pinned by **nothing**. RT-D-001 exercises X-TRANSFER's own call
site, so deleting the check inside `DPTF|C>DEBIT` would not have turned a single assertion red —
while being the sole thing standing between a stranger and every multi-transfer in the tree. A gate
with no witness, arrived at from the opposite side to the authorise-first ruling: not wrong order,
no observer.

RT-D-003 pins it with the message and a non-vacuity half (the identical call, owner signing,
succeeds) — mandatory here, because on a list-taking op an arity, length or uniqueness mistake would
also raise and would look exactly like a passing access-control test. It moves the measured figure from
22 observed to 23, and `RT-D-004` to 24 by doing the same for the collectable door — which shares
none of this code (`DPNF|C_TransferNonce` reaches `DPDC-T|C>TRANSFER`, not `DPTF|C>DEBIT`), so the
question had to be asked again rather than inferred. RT-D-004 pins the VICTIM's key by name rather
than a bare `Keyset failure`: on that family an unqualified match would not separate "the owner gate
refused" from "the attacker's own signature was rejected", which would pass while proving the
opposite. Family D goes from 2 attacks to 4.

> **Two of the three instrument defects were recurrences of defects fixed elsewhere in this same
> session.** The lesson did not transfer from the repaired tool to the next tool written — which is
> the argument for `ident_re()` and `balanced()` being *shared helpers in `_pactlex`* rather than
> advice in a ledger. Advice is re-derived, and re-derived wrongly; an imported function is not.


## 7.2i The index that tells you what a tool does was wrong about a third of them *(2026-09-16)*

CLAUDE.md's rule for the 2026-09-15 incident — five tools fired by a bare import, 111 lines of
schemas deleted — is **"Never run a tool to find out what it does; read its docstring, or check the
table in `REPL/TOOLS.md`."** The table is generated by `REPL/tools/_toolindex.py`, and **13 of its
rows said `(no docstring)` for tools that have one.** Not one of the 13 was genuinely undocumented.

The cause is one regex:

```python
m = re.search(r'"""(.*?)(?:\n|""")', src, re.S)     # "first docstring line"
```

It stops at the first newline **or** the closing quotes, whichever comes first. For the perfectly
ordinary style

```python
"""
REPL/_redteam.py -- the ATTACK REGISTER: what was attempted, and what happened.
```

the first line of the docstring *is* the newline, so the captured group is empty, and `one or
"(no docstring)"` silently substitutes the reassuring lie. Every one of the 13 opens that way;
the other 31 put text on the same line as `"""` and index correctly. Fixed by taking the first
**non-empty** line instead of the first line.

Two things make this worth its own section rather than a line in a commit message.

**It is the same silent-degradation class the file already documents about itself.** This tool's
docstring carries a long warning that after the 2026-09-14 move its cwd-relative glob matched an
empty directory and *"did not error, it wrote a TOOLS.md containing ZERO rows and printed indexed 0
tools"*. That was found by diffing output across the move. The identical failure mode — a confident
wrong answer where the input was empty — was sitting thirteen rows deep in the same file, and the
warning written about the first instance did not find the second. **A tool that has been repaired
once reads as a tool that has been checked.**

**It degrades the control that replaced the dangerous behaviour.** The whole point of the rule is
that reading the table is the *safe* alternative to executing an unknown script. A reader who
consulted `TOOLS.md` for any of those 13 — `_fvtgen.py` and `_fvtfacade.py` among them, two of the
five tools that caused the original incident — learned nothing, and the obvious next move when the
documentation is blank is the one the rule exists to forbid.

> **A generated artefact that cannot distinguish "absent" from "not extracted" will report the
> first and mean the second.** `(no docstring)` is a claim about the tool; it was a fact about the
> regex.

Related, found in the same pass and corrected: CLAUDE.md located this generator at
`tools/_toolindex.py`. It lives at `REPL/tools/_toolindex.py`. `_toolpaths.py --check` resolves path
literals *inside tools* and cannot see a path in prose.

## 7.3 Known-open, recorded deliberately

- **The AQP shared-reader question (G-37..G-41): DECIDED 2026-09-17, and the decided remedy is NOT
  the one that was proposed.** *(owner delegated the call; this is the measurement it rests on.)*

  **Defaulting the shared `UR_SCR|Score*` readers is the wrong fix, and the measurement says so.**
  Driving `AQP-SCR|C_IssueNonFungibleScoreDefinition` at a score that does not exist returns
  `No value found in table ouronet-ns.AQP-SCORE_SCR|T|Score for key: NOSUCHSCORE-…`. The caller
  **never reaches** any of the five guards whose messages claim existence, so defaulting the readers
  beneath them changes nothing anyone sees — while turning three *deliberate* pins red in
  `[6.5]_AQP-INFO.repl`, which pins those raw preview aborts on purpose. A cosmetic fix bought with
  a real regression.

  **The caller-visible defect is real and sits at the FIRST RAISER — which I failed to locate in
  three attempts, and that is the finding worth keeping.**

  | attempt | guessed raiser | result |
  |---|---|---|
  | 1 | `UEV_NonFungibleScoreDefinition`'s `(precision (UR_SCR|ScorePrecision …))` | guard added, **still the raw key** |
  | 2 | core `C_IssueNonFungibleScoreDefinition`'s `(owner-konto …)` — bound and **never used** | removed, **still the raw key** |
  | 3 | — | at least one further eager read precedes the first named guard |

  Each guess came from *reading* the call chain; each was wrong. The same pattern had just been
  demonstrated twice in one day — G-44's first raiser was in the **Talos wrapper**, not the defcap,
  and was caught only because `TX-SET-010` pinned both paths of a two-path repair. **On an eager-`let`
  path, the first raiser is found by executing, not by reading**: bind a probe to the op, drive it at
  the bad input, and read what comes back. That is cheap, and it is the only thing that has worked.

  **Status: actionable, with the method recorded and the wrong remedy ruled out.** The fix is an
  existence `enforce` at whatever the true first raiser turns out to be — `URC_ScoreExists`
  (`with-default-read`, the `URC_ScoreEntityModelExists` precedent in the same file) is the reader it
  needs. Not attempted further here: three failed locations at the end of a long session is the point
  to stop, and the tree was returned to its last green commit rather than left carrying a half-fix.

  *One measured by-product, recorded because it is independently true:* the core `C_` binds
  `owner-konto` and **never uses it** — a wasted bare `read` per call. Removing it did not change
  what a caller sees, so it was not kept as part of a fix it does not make.

- **RT-F-001's sibling question: CLOSED 2026-09-17 by owner ruling — and my entry was wrong on its
  own central claim.** *(raised 2026-09-16, settled and corrected here.)*

  **The ruling.** *"Collect before validating is correct, leave as is."* `MTX|C_AddLiquidity`,
  `MTX|C_AddFrozenLiquidity` and `MTX|C_AddSleepingLiquidity` stay as they are. Fee-before-validation
  inside these `defpact`s is the design, not a defect, and the 2026-09-14 remedy — **split the fee,
  do not refund it** — remains the whole of the mitigation.

  **The correction, which matters more than the ruling.** This entry claimed *"a repair applied to
  `MTX|C_AddLiquidity` alone would leave two siblings with the behaviour it was written to remove."*
  **That was false, and one grep would have shown it.** All three collect
  `URCi_AddLiquidityInitiation` in step 0 *and* `URCi_AddLiquidityChurnRemainder` in step 1: the
  2026-09-14 split was applied to **all three** at the time. I established that the three shared a
  **guard**, and inferred from that they shared an **unrepaired defect** — without once checking
  whether the repair was present. A shared shape is evidence of a shared question, never of a shared
  answer.

  **The heuristic that produced the wrong recommendation, named so it is not trusted blindly again.**
  The entry argued `MTX|C_Issue` was *"the counter-example, and it is the specification"*, on the
  §1.1a tell: *when one member of a family of identical ops is built the other way round, the odd
  one out is the design.* The owner's ruling says otherwise — `C_Issue` is a different shape
  (`URCi_IssuePool`, no split, no state-equality guard), and being the minority told us nothing about
  which shape was intended. **That tell finds candidates; it does not settle design questions, and
  here it pointed at the wrong member of the family.**

  What survives: the scope observation was right — the question did cover three ops rather than one,
  and asking it of all three is what produced a ruling that closes all three at once.

- `DPTF\|C_Transfer` and its preview **both** give the raw
  `No value found in table ouronet-ns.DPTF_DPTF\|PropertiesTable for key:` at a non-existent id.
  They are in **parity**, so not a family-K divergence — but neither carries the `UEV_id` check that
  `C_Burn` and `C_Mint` both have. The RT-H-003 sibling shape on the most frequently called op in
  the system.

  **Attempted 2026-09-16 and reverted**, which is worth recording because it maps the fix point.
  Guards added to `DPTF\|C>X-TRANSFER` and to `URCi_Transfer` **did not fire first**: `C_Transfer`
  binds `(at "type" (URC_TransferClasses …))` in an eager `let` *before it acquires any capability*,
  and `INFO_DPTF\|Transfer` classifies before it prices — the same three-layer shape as
  RT-K-001's DirectRecovery. The single point both paths reach first is **`URC_TransferClasses`**,
  and moving the guard there broke the module load on the first attempt. Reverted rather than left
  half-applied, because a partial guard carrying a comment that claims to fix something is worse
  than a documented gap. **Severity is message quality, not correctness** — both paths already
  refuse, in the same words as each other. Wants its own pass, on the hottest op in the system,
  with its own controls.
- **`[6.2.10]_AQP-NEGATIVES.repl` `<<TX-AQP-NEG-OWNER2>>` was vacuous with respect to the gate it
  named, and is now honest but still incomplete.** It was labelled *"anchor-owner gate"* while
  pinning `No value found in table … ANK|T|Anchor for key:` — because its `anchor-id` is
  `UDC_Makeid "AurynRain"`, derived from that block's hash, so no such anchor had ever existed. The
  refusal came from a **missing row**, not an owner check: delete the owner gate and the line would
  still have passed. RT-K-007 surfaced it by changing that message. It now pins the **liveness**
  gate, which is what that input actually tests.
  Writing the owner-gate half properly is **open**: the obvious attempt — revoke
  `(at 0 (URH_ANK|AllAnchorIds))` as a foreign account — *succeeded*, and that is **not** a bypass:
  `CAP_Owner` resolves anchor ownership through the **anchored asset**, accepting its **owner or
  creator** for a DPSF/DPNF, so the signer legitimately controlled that anchor. A correct test must
  first establish an anchor whose asset the signer neither owns nor created, and must not mutate
  state inside a negatives suite — which that attempt did, by actually revoking one.
- Family K has swept **34 of 401** previews (ATS, DPTF, DPOF, DPDC, SWP, citizen launchpad, AQP) —
  a defect in **all seven**.
- **`INFO_AQP-ANK|RevokeAnchor` still quotes a revoke of an anchor that never existed** (post-text
  *"Anchor `<id>` revoked."*). Guarding it is a two-line change and it **breaks
  `[6.5]_AQP-INFO.repl`**, which is a *deliberately fixture-free* cost-shape suite: it passes
  arbitrary ids (`"ANK-x"`, `"DPTF-x"`, `"BC-x"`) to all **83** AQP readers on the sound principle
  that AQP prices are **argument-independent**. Making AQP previews validate ids would require
  anchor, score and boost-class fixtures for every one of them — real work with a real design
  question inside it, and not something to smuggle in behind a one-line commit. Recorded here so the
  decision is visible rather than forgotten. It has now found a defect in every
  family it has touched, which is the argument for continuing it rather than a claim of coverage.

# 8. The carried-over red-team leads — worked 2026-09-17

Roadmap §1.6.1.2 filed three leads "for main's red-team pass". None had been opened. All three were
worked on 2026-09-17; two produced confirmed defects and one produced a lost fix.

## 8.1 `URC_OuroPrimordialPrice` — CONFIRMED, LIVE, and it moves money

**The lead** *(verbatim)*: "SWP `URC_OuroPrimordialPrice` (16_SWPI.pact — likely the same
weight-omission bug fixed on the WSTOA side #73C; unconfirmed, 15-min trace + live check)."

**Verdict: CONFIRMED. Not latent — live at genesis weights. FIXED 2026-09-17, pinned by `<<SWP-G27>>`.** `16_SWPI.pact:1768` computes OURO's
dollar price as `((R_wstoa + R_sstoa·k) × pid) / R_ouro` — a flat reserve ratio that **reads no
weight at all**, which is precisely the pre-`#73C` expression. The fixed sibling,
`URC_SingleOuroWorthWSTOA`, performs a real 1-unit weighted swap through `UC_ComputeWP`, the only
math in the family that consumes `(at "weights" drsi)`.

**Proven by controlled experiment, not by reading.** Reserves held constant, weights varied through
the live `SWP|C_ModifyWeights` path:

| pool weights `[SSTOA, OURO, WSTOA]` | `URC_OuroPrimordialPrice` | weight-aware sibling | error |
|---|---|---|---|
| `[0.4, 0.4, 0.2]` | `0.09200067782692156…` | `0.11998182062980…` | −23.3% |
| `[0.2, 0.6, 0.2]` | `0.09200067782692156…` *(bit-identical)* | `0.17996364248400…` | −48.9% |
| **`[0.3, 0.5, 0.2]` (genesis)** | `0.09200067782692156…` *(bit-identical)* | `0.14997348886490…` | **−38.65%** |

**The output does not move by a single digit across three weightings of the pool it prices.** The
−38.65% at genesis reproduces `#73C`'s independently measured ~38% on the WSTOA twin.

**Why it is not latent.** `SWP|C>DEFINE-PRIMORDIAL-POOL` (`15_SWP.pact:781`) enforces a *weighted*
pool of exactly three tokens — three equal decimal weights cannot sum to 1.0, so the pool it serves
**cannot** be equal-weighted. Genesis ships `[0.3 0.5 0.2]` (`0_Sample/CodeStoa.pact:1613`), and the
standard pipeline itself moves them to `[0.4 0.4 0.2]`.

**Blast radius.** The oracle write (`XI_STOA-PID|OPU`, on every swap touching the primordial pool,
enabled at genesis) publishes it as the canonical OURO price; **DEMIPAD launchpad payments** convert
with it (`00_Demipad.pact:975`), making a type-3 buyer pay ≈1.63× at genesis weights — the sign flips
with configuration, shorting the protocol the other way; the Explorer derives `dollar-auryn` /
`price-elite-auryn` from it. `OUROBOROS::URCv_Compress`/`Sublimate` clamp below $1.00 and so are
masked **today** — that masking ends the moment OURO's true price crosses $1 while the understated
feed is below it.

> **The most valuable thing here is that the code told us.** `URCx_PrimordialValueAndOuroSupply`'s own
> `@doc` files the lead verbatim — *"likely has the identical weight-omission issue, unverified, left
> for a follow-up"* — and `MERGE-HANDOFF.md` heads its section "The one item genuinely worth a look".
> It sat unopened because it was filed as a lead rather than a defect. **A known-unknown with a
> written home is only worth what the follow-up costs; this one cost 15 minutes and was real.**

**Adjacent, LATENT, found in the same trace:** `URCx_PrimordialValueAndOuroSupply` hard-codes reserve
positions `0=SSTOA, 1=OURO, 2=WSTOA`, while `C>DEFINE-PRIMORDIAL-POOL` checks only *membership* and
length — no order check and no sort on the issuance path. A primordial pool issued with the same three
tokens in a different order silently transposes the reserves. Unreachable today only because genesis
and the fixture happen to use the matching order.

## 8.2 SWP Round III re-verify — 42 fixes re-checked, one had been deleted

Every `FIXED` finding in the SWP audit tracker was re-verified against current source — 75 rows, 42
fixes, **100% covered, not sampled**. Result: **41 VERIFIED-PRESENT, 1 NOT-FOUND.**

**M14 / `#39M` — the fix was silently deleted by an automated sweep.** Fix #25 had *archived* the
frozen historical interfaces `TalosStageOne_ClientThreeV2` / `ClientPactsV2`. They are gone; zero
references remain tree-wide. Root cause is commit `6833a21` (2026-09-02), whose own message says it
*"deleted dead old versions … all 0/0"*.

> **The tool's heuristic guaranteed it would delete exactly the artefact the fix created.** Zero
> references is the *defining property* of a deliberately-frozen archive. A usage-counter sweep
> cannot distinguish "unused because obsolete" from "unused on purpose", and nothing in the archive
> said which it was. Impact here is provenance only — but the failure mode is generic, and the V3
> pair has since been bumped to V4 **without** archiving V3, so the convention is now broken twice.

**Three ordering observations that corroborate §7.2h from the other side.** The re-verify independently
found `CAP_Owner` sitting *after* the business check in `SWP|C>ENABLE-FROZEN`, `C>ENABLE-SLEEPING`,
`C>ADD-OR-SWAP`, `S>WEIGHTS`, `S>RT_CAN-CHANGE` and `SPW|S>UPDATE_SPECIAL-FEE-TARGETS` — i.e. the
2026-09-14 sweep matched `compose-capability (GOV|…)` forms and missed the `CAP_Owner` ones. That is
exactly the admin-band/owner-band split §7.2h measured, reached by a different route and on a
different module family.

**And one shape worth watching:** `C_ToggleAddOrSwap`'s `ico1` binding performs real
`DPTF::C_Toggle*Role` writes inside an eager `let`, **above** the `with-capability
(SWP|C>ADD-OR-SWAP …)` that its own `@doc` calls "the ONLY place in this call chain that enforces pool
ownership". Transaction atomicity means nothing persists on abort, so it is not exploitable today. It
is recorded because privileged writes sitting above their authorising capability is one refactor away
from mattering.

**Coverage note, independently reached:** the adversarial proofs for C1, C6, H2, H3, H4, M2, M13, L46,
L61, L62 and all nine `#65bL` phases live in suites loaded **only by `ZALL.repl`** — most of this
audit's proofs do not run under `Z.repl`. Consistent with CLAUDE.md's own warning, now stated with the
list.

## 8.3 `RT-A-004` — the AMM's slippage floor had no witness

Family A's economic surface was the thinnest on the roadmap's list. Measured, the gap was not the
design but the *witness*: `19_SWPU.pact`'s `(>= feeless-final min)` — which the source itself calls
**"the real protection this whole check exists for"** — was asserted nowhere. The only tests naming
`out of Slippage bounds` are the `#26M` pair, and **both assert the message must NOT appear** (positive
slippage is deliberately allowed, matching every major AMM). The single most important economic guard
in the swap engine was pinned only in the direction that proves it stays quiet.

`RT-A-004` quotes a swap, moves the price underneath it, then executes against the stale quote. The
quote is bound in an eager `let`, which is what makes it genuinely stale rather than a re-quote.
`RT-A-004b` runs the identical swap at the identical tolerance with nothing moving in between and it
succeeds — without that half, a refusal could equally mean "0.01% is tighter than this route's own
rounding".

**G-46 — the attack is refused, but by an index fault rather than by the guard.** The stale-quote
execution returns `Array index out of bounds. Length (1), Index (3)`, not the written
`…out of Slippage bounds…`. No value moves, so the protection holds — but it holds by *faulting*, and
an index fault tells a caller or an integrator nothing. The message is deliberately **not** pinned:
pinning it would make the defect the expected behaviour and turn the eventual repair red, the
inversion §1.2 warns about. The assertion pins only what is legitimately true today — the call is
refused and nothing moves.

## 8.4 `#32bM` / M11 — reachable, exploitable, and it falsifies §7.3's premise

**The lead** *(roadmap §1.6.1.2)*: re-examine M11/M12, whose DESIGN verdicts rested on *"MTX-SWP has
zero Talos wiring — unreachable through the only supported client path"*, retracted 2026-08-27 and
never reopened.

**The premise is dead.** `05_TS01-P.pact` wires **all six** MTX-SWP defpact starters (`:221`, `:238`,
`:249` for the three `MTX|C_Issue` doors; `:261`–`:330` for the AddLiquidity family). The wrapper
takes `p:bool` straight from the client and gates nothing but `P|TS`.

**M11 is live, and it was proven by execution, not by reading.** Each step in its own committed
transaction, pact-id pinned:

| step | what happens |
|---|---|
| 0 | `SWPI::UEV_Issue … p` — **no authorisation check of any kind**. `p=true` *skips* the spawn-limit branch, so the permissioned path is the **laxer** one. |
| 1 | **commits 5,506.0 raw IGNIS + 600.0 raw STOA** (2,919.77 / 459.0 net at a 0.53 patron) |
| 2 | `MTX-SWP\|C>ISSUE p` → `GOV\|MTX-SWP_ADMIN` → refused: `MTX-SWP Ownership not verified` |

No refund, no cancel. Rolling back costs a **further 53.00 IGNIS**; abandoning leaves the pact open
forever (L68 — structural, Pact has no scheduled execution).

**Three controls, because an unattributable refusal proves nothing.** *Attribution:* the same drive at
`p=false` fails with a **different** message (`Keyset failure`, the downstream account guard), so the
`p=true` refusal is the admin gate and nothing else. *Non-vacuity:* the pact completes when the master
key signs. *The contrast that makes it a defect:* the single-transaction twin
`TS01-C3.SWP|C_IssueStandard … p=true` refuses the same operation and charges **0 IGNIS / 0 STOA** —
because `SWPI|C>ISSUE` (`16_SWPI.pact:424`) hoists its conditional admin gate **above** `UEV_Issue`,
exactly as the 2026-09-14 authorise-first ruling requires.

> **Same logical operation, two live Talos doors, and only one charges you for a refusal.** The cost
> of the mistake is entirely a function of which door the caller walked through — and `p` is an
> undocumented raw bool on the Talos signature whose `@doc` never mentions it.

### This falsifies a claim I wrote in §7.3, and the owner ruled with it in front of them

§7.3 records `MTX|C_Issue` as *"the counter-example, and it is the specification — validates in step 0
and collects in step 1, validation before money"*. `REPL/RedTeam/[RT-F]_Griefing.repl:69` says the
same. **That is true for `p=false` and false for `p=true`:** *shape* validation precedes the money;
*authorisation* follows it. The op cited as the specification is the one carrying the unrepaired case.

**The 2026-09-17 owner ruling does not cover this.** That ruling — *"collect before validating is
correct, leave as is"* — was given on the three AddLiquidity siblings, about **validation**. M11 is
about **authorisation after payment**, which is the subject of the *2026-09-14* ruling, and the
single-transaction twin already complies with it. The two rulings do not conflict; the question was
never put in the terms that would have surfaced this one.

**FIXED 2026-09-17, pinned by `<<RT-F-002>>`.** The whole `(if p …)` form is hoisted into step 1,
ahead of `UEV_Issue` and therefore ahead of all money — the branch preserved exactly, because only a
*permissioned* issuance needs the key and unwrapping it would lock out every ordinary pool issuance.
`RT-F-002` drives the Talos starter with `p=true` as a non-Demiurgoi and pins the refusal **in step
1**, plus an attribution control: the same call with the same signer and only `p` flipped must fail
for a *different* reason, because `PK_AncientHodler` is both an account key and a Demiurgoi master in
this fixture and an ANHD-signed drive would prove nothing.

*(Original note, kept:)* The repair has a precedent three lines long — hoist the `p`-conditional admin
compose above `UEV_Issue` in step 0, mirroring `SWPI|C>ISSUE`, which is what the authorise-first sweep
did everywhere it looked. It is recorded rather than applied because it changes when money moves in a
live defpact, and this is the second time in two days that an assumption about this exact family was
wrong — mine in §7.3, and the audit's original reachability verdict before it.

**M12 splits.** *"Rollback costs more than abandonment"*: **verified, measured** — 53.00 IGNIS extra,
nothing refunded. For the AddLiquidity family the identical shape is **already ruled design** (anti-spam,
`memories/2026-09-15-gas-station-cannot-whitelist-continuations.md`); the `MTX|C_Issue` instance has no
such ruling, but it is the small term next to M11's 2,919.77. *"No TTL"*: correctly closed at L68.

**Measured aside, not chased:** `MTX|C_Issue` step 0 is the only Talos-reachable SWP client op found
that collects **zero IGNIS while doing real work** — 4,124 gas at `p=true`, **76,934 at `p=false`** —
while its three sibling defpacts all take `LQ|INITIATION-FEE` in step 0 as anti-spam. `GAS_PAYER`
Case 1 whitelists the `ouronet-ns.TS…` prefix, so the station pays it.

**One inference, named:** the REPL fixture conflates identities — `PK_AncientHodler` is both an account
key and a `DemiourgosSithMasters` member — so a single account could not both own the pool tokens and
fail the master keyset. What was *measured* is that step 1 charges and that step 2's first and only
obstacle at `p=true` is the master keyset. That a caller who cannot satisfy it therefore pays and is
refused is **one inference step**, not a measurement. Closing it needs a non-Demiurgoi account that
owns a DPTF.

## 8.5 The actionable list was overstating itself — 23 → 19, via two errors in opposite directions

`_ownerobs.py` gained a TESTABLE / STRUCTURALLY-INNER split for the depth-2+ column on 2026-09-16,
and that split prevented seven impossible tasks. It was never applied to the **actionable** column —
which is the one that drives work, and therefore the one where an impossible task actually costs
something. Fixed 2026-09-17. Getting it right took three passes, and both wrong passes are worth
keeping because they failed in *opposite* directions:

| pass | rule | actionable | wrong because |
|---|---|---|---|
| 1 | "acquired by nothing" ⇒ inner | **10** | `compose-capability` is an **edge, not a wall** |
| 2 | walk composition edges upward | **16** | client-prefix test didn't match CLAUDE.md's prefix table |
| 3 | + `Cp_`/`CCp_`/`Ap_`/`AAp_` | **19** | — |

**Pass 1 cut the list by more than half and was the tidier number** — the same pull that produced
the "1 of 63 attributable" binary. `DPOF|C>DEBIT` is composed, never directly acquired, and a client
op *does* reach it; calling it unreachable would have retired a live gate on the DEBIT layer.

**Pass 2's error is the one to generalise.** The filter tested `C_`/`A_`/`CC_`/`AA_` — four of the
**eight** client-entry prefixes CLAUDE.md documents. It missed the Hydra recipe forms, so the entire
VCT vacate-batch band was filed as unreachable although `CCp_BatchVacateCollectables` is a client
entrypoint by definition. **A prefix filter that does not match the documented prefix table fails
silently and always toward LESS work** — the direction nobody audits, because a shrinking worklist
reads as progress.

Remaining 4 are genuinely inner: the three `SCR|XE>` forward-module entrypoints (called by another
*module*, never a client) and `SWP|S>WEIGHTS` via `XB_ModifyWeights`.

## 8.6 M14: closed as SUPERSEDED, not reopened — and the fourth tool directory

§8.2 recorded M14's archived interfaces as *"silently deleted by an automated sweep"* whose heuristic
guaranteed it would delete the artefact the fix created. The mechanism is right. **The intent was
wrong, and the correction matters more than the finding.**

`6833a21` was not a rogue tool. It was step 5b-2.4 of a sequenced phase executing a dated canon
amendment — `StoicSyntax-Prefixes.md` §7.10, *"Retire the pool: delete the `0_Interfaces/` files;
**git history preserves old versions**"*, written the same day. The frozen-copy convention was
**deliberately abandoned**. The phase author's only miss was not noticing that one of the "dead 0/0"
blocks was a 10-day-old owner-directed fix.

**And the convention is self-defeating under this repo's own cascade rule.** A restored archive
cannot be both loadable and historical: the deleted V2 text carries 12 type references to interface
versions that no longer exist (`SwapperV3`, `SwapperUsageV2`, `BrandingV1`), so a verbatim restore
**fails to load** — proven at the time, Fix #25's own first attempt died on
`Module SwapperUsageV2 has no such member: Slippage`. Rewriting those refs to today's versions
fabricates a "V2" typed against types V2 never saw. Meanwhile the archive that *did* live in-tree was
rewritten by **three separate canon sweeps** in ten days (+92% in size) until its `@doc` read
`SwapperV3.PoolTokens … (superseded when SwapperV3 shipped)` — documenting a surface that never
existed. **An in-tree archive is a strictly worse provenance store than git: mutable, swept,
deployed, and silently falsifiable.**

> **M14 is CLOSED AS SUPERSEDED.** Nothing restored. Do not re-add frozen copies.

### The real defect was six comments that outlived what they described

| site | claimed | actual |
|---|---|---|
| `STAGE_01/0_Interfaces/03_Talos.pact` | "ClientFour V1–V5 historical **below**"; "Latest: ClientThreeV3/ClientPactsV3" | 9-line file, nothing below; live are **V4/V4/V8** |
| `3_Talos/04_TS01-C3.pact` | "prior live ClientThreeV2 **frozen here**" | one interface, `…V4` |
| `3_Talos/05_TS01-P.pact` | "prior live ClientPactsV2 **frozen here**" | same |
| `3_Talos/06_TS01-C4.pact` | "Historical registry … (ClientFour V1–V5 + V6BlockTime)" | deleted |
| `STAGE_01/0_Interfaces/02_Core.pact` | "SHARED + HISTORICAL only" | holds neither; **0 interfaces** |
| `STAGE_02/0_Interfaces/02_Core.pact` | "DpdcUdcV2 types … **keep here**" | **0 interfaces**; co-located |

All six corrected. **All three Stage-01 registry files declare zero interfaces** — co-location is
complete and the directory is vestigial. `REPL/Stage_01/[0.1]_Interfaces.repl` is the same shape one
layer out: three transactions that print *"Deploy Stage One Utility Interfaces"*, a `· 02 · load
module` banner and a gas cost, while containing **zero `(load …)` calls**. It is loaded by ~40
harnesses, so it stays — but it now says what it does.

> This is the shadowed-gate pathology in documentation. A comment that survived the thing it
> describes is indistinguishable from a correct one, from the outside — the same property that makes
> a shadowed `defcap` indistinguishable from an absent one.

### The fourth tool directory

CLAUDE.md said there were **three**. `scripts/embed-module-interfaces.py` is a fourth, and it
**rewrote `.pact` sources by default** (`dry = "--dry-run" in sys.argv`) — the exact inversion of
CLAUDE.md's *"Tools that rewrite source require `--apply`"* — while being invisible to
`_toolpaths.py --check`. It is a **completed one-shot migration**, so a bare re-run on today's tree
would re-slim the registries against `KEEP_*` allowlists whose names no longer exist. Less severe
than the `_fvt*` class only because it carries an `if __name__ == "__main__"` guard, so importing it
was never enough to fire it.

Fixed: `--apply` now required; `scripts/` added to `TOOL_DIRS`; and `_toolpaths.py` gained
`_orphan_tool_dirs()`, which **reports any directory holding `.py` files that `TOOL_DIRS` does not
cover**. Verified non-vacuously — a scratch directory is detected and named, then the report returns
clean when it is removed.

> **The sentence added in 2026-09-15 to warn against under-enumeration under-enumerated.** That is
> the whole argument for discovery over enumeration: a hardcoded list cannot report its own
> incompleteness, so it says *clean* about what it never opened. Same shape as the `skipped` counter
> that hid 18 unpriced entrypoints, and as the owner-gate denominator that excluded a third of the tree.

## 8.7 `DPOF|C>DEBIT` — witnessed, and the differential pair becomes the house style

`DPOF|C>DEBIT` carries `CAP_EnforceAccountOwnership sender` and had **never refused anybody anywhere
in the tree**. It is reached only *through* `DPOF|C>TRANSMIT` — which has no ownership check of its
own — so a one-hop Talos→function scan could not see it; it became visible only once `_ownerobs.py`
followed `compose-capability` edges as well as call edges (§8.5).

**The first attempt would have been worthless, and the fixture is why.** `C_Transmit` requires
`segmentation` ON. The Stage-1 MOCKO fixture ships with it **OFF**, so the attack died at
`UEV_SegmentationState` — a green `expect-failure` that says nothing whatever about ownership. Moving
to `[6.1.6]`'s COF fixture, where TX-OF-001 already enables segmentation, made the attack land on the
real gate using a real fixture rather than one manufactured for the attack.

**`TX-OF-003` pins a DIFFERENTIAL PAIR, and this is now the house style for a shadowed gate:**

| call | amount | refused by | message |
|---|---|---|---|
| shadow | `999999.0` | the amount-vs-supply fold | `Cannot Debit into the Negatives …` |
| gate | `10.0` | `CAP_EnforceAccountOwnership` | `Keyset failure (keys-all): [PK_Ancie...]` |

Everything else is held constant — same signer, same sender, same nonce. The pair proves **both**
that the shadow is real *and* that the fixture escaped it, in one artefact. A lone
`expect-failure` on the ownership message proves only that *something* refused; the pair localises
it. Non-vacuity closes it: the identical debit with the holder signing moves 10.0 to LUMY.

**One incidental confirmation worth keeping.** LUMY is left frozen for COF by TX-OF-002's wipe tests,
so the receiver leg refuses that transfer whoever signs. The attack still hit the *ownership* message
— which independently proves `DPOF|C>DEBIT` composes **ahead of** `DPOF|C>CREDIT`, i.e. ownership is
read before the receiver's freeze state. The non-vacuity half has to unfreeze first, and says so.

**A REPL trap that cost two probes.** `KST.AOZ` does not exist; the constant is `KST.AOZT`. A bad
constant is a NAME-RESOLUTION failure that kills the entire top-level form **silently — zero output,
no error line**. Two probes "returned nothing" and were misread as the transaction aborting early.
If a probe prints nothing at all, suspect a misspelled constant before suspecting the contract.

## 8.8 `ATS|C>ADD-REWARD-TOKEN` — ownership behind ownership, and why the obvious test is the useless one

This defcap carries **two** ownership checks in sequence:

```pact
(enforce (<= n 6) "An ATS Pair can have a maximum of 7 RTs")   ;; business
(ref-DPTF::CAP_Owner reward-token)                             ;; gate 1: the TOKEN
(CAP_Owner atspair)                                            ;; gate 2: the PAIR
```

Neither had ever refused anybody. **The trap is that the obvious attack cannot tell them apart.**
Every DPTF and every ATS pair in the suite is owned by ANHD, so both gates fail with the *identical*
`Keyset failure (keys-all): [PK_Ancie...]`. An assertion on that message is green, unattributable,
and **survives the deletion of gate 2 entirely** — the shadowed-gate pathology, reached not by
ordering but by two guards that happen to name the same key.

**The fixture is the separation.** `ATS-G26a` has the attacker issue a DPTF of her own — a legitimate
client op, her own STOA fee — so `CAP_Owner reward-token` passes *by construction*. The same message
then can only be `CAP_Owner atspair`. `ATS-G26` pins both calls side by side and labels the first one
as the unattributable one, deliberately, so the distinction is documented rather than assumed.

> This is the third distinct way a gate has gone dark in this programme. Not ordering (§7.2h), not a
> missing hop in the mapping (§8.5), but **two guards that refuse with the same words**. No static
> scan can see it: both checks are present, both are reached, and the test is green.

**Measured on the way, and it matters for the test's own soundness:** `ATS|C>ADD-TOKEN`'s cold- and
direct-recovery guards sit **behind** both ownership checks. Proven rather than read — the attack
reaches the ownership message on KORIndex while its direct recovery is ON. That is why the
non-vacuity half has to switch it off first, and says so.

## 8.9 G-46 and G-47 — one soft-failing guard, two wrappers, and only one of them faulted

**G-46 is root-caused, and the recorded hypothesis was wrong.** §8.3 guessed the route had shrunk
after the price move and something indexed the old length. Measured: the route is **identical**
before and after — same 4 nodes, same 3 edges. Only the reserve-derived values moved.

**The real cause is a guard that refuses by RETURNING.** `19_SWPU.pact:1401`'s slippage floor —
the line the source itself calls *"the real protection this whole check exists for"* — does not
`enforce`. On refusal it returns `UDC_ConstructOutputCumulator 0.0 BAR true [exceed-message]`, a
**one-element** payload. The success arm returns a **four-element** one. Only Talos turns that
return into anything a caller can see, and the two wrappers did it differently:

| door | index taken | on a refusal | visible result |
|---|---|---|---|
| `CC_SmartSwapWithSlippage` | `(at 3 out)` | out of range on a 1-list | **G-46** — `Array index out of bounds. Length (1), Index (3)` |
| `C_SingleSwapWithSlippage` / `C_MultiSwapWithSlippage` | `(at 0 out)` | **valid** on a 1-list | **G-47** — silent |

> **The same defect, and the louder one was the safer one.** G-46 destroyed the guard's message with
> a fault. G-47 interpolated the refusal *into a sentence beginning "Succesfully swapped"*, committed
> the transaction, and emitted the swap `@event` — which sits on the `with-capability`, ahead of the
> floor check — for a swap that moved zero in and zero out. Measured verbatim on shipped code:
>
> `"Succesfully swapped input(s) to Expected Output of 2366.80… out of Slippage bounds min of 990000.0 - max of 1010000.0 OURO-…"`
>
> An integrator matching on the leading token, or an indexer consuming the event, credits a swap that
> never happened. **G-46 was found first only because it was noisy.**

**The two repairs differ because the two payloads differ.** G-46 takes `(= (length out) 4)`, the
idiom its own bundle twin `C_SmartSwapWithSlippage` has always carried sixty lines below. G-47
**cannot** use length — on that door success is `[o-id-netto]` and refusal is `[exceed-message]`,
both one element. The **type** is the only discriminator, so the fix tests
`(= (typeof (at 0 …)) "string")`. Applied to the `NoSlippage` twins as well: their floor branch is
unreachable today (`slippage` is hardcoded `-1.0`) but their bundle twins guard it anyway, and an
unreachable branch is precisely what a later change makes reachable.

**`RT-A-004` changed shape in the same commit, by design.** It pinned no message deliberately —
pinning the fault text would have made the defect the expected behaviour (§1.2). With the wrapper
guarded the call **returns** instead of raising, so `expect-failure` no longer applies. It now
asserts the guard's own words *and* that the wrapper does not call the refusal a success, and —
because the call now commits rather than reverting — it **measures** that nothing moved rather than
relying on rollback. `RT-A-005` pins G-47 directly; its load-bearing assertion is
`(contains "Succesfully" result)` being **false**, which was **true** on shipped code.

**Open, needs a ruling rather than a measurement:** the swap-initiation `@event` fires for a swap
that did not execute, on both the bundle path (pre-existing) and now the `CC_` path. The fix does not
introduce it, but makes it reachable on one more door — and `[6.3]_SWP.repl` `SWP|TX 054-03`'s own
comment asserts the opposite (*"There is no event, no failure, and no balance change to trip over"*).
That comment is false today, independently of these fixes.

## 8.10 `_ownerobs.py` — a blind spot the repo's own style rule would have triggered

Found by controlled mutation during the VCT work, not by reading: the detector required the
ownership signature to appear **lexically inside** the balanced `expect-failure` form. Hoisting a
repeated expected-message literal into the enclosing `let` — which changes nothing about what the
test asserts, and which **this repo's own style rule actively encourages** (*"use `let` when a bound
name is used more than once"*) — made an already-witnessed gate report as NEVER OBSERVED. Measured:
hoisting one literal moved the actionable set 19 → 20 with the REPL still green.

Fixed by widening the **signature** search to the binding lists of every enclosing `let`/`let*`.
**Deliberately asymmetric** — the wrapper-name search stays on the balanced form, because a wrapper
name appears in the call itself and widening it would re-open the fixed-window over-crediting bug.
*Trading a blind spot for a false positive is not an improvement; it only moves which column lies.*

**Two things went wrong while fixing it, and both are the point.**

1. **The first cut was quadratic** — it re-scanned every `let` in the file, and re-ran `balanced()`
   on each, once per assertion. A seconds-long tool became a multi-minute one. Cached per file:
   **4.5 s**. A tool slow enough to skip is a tool that stops being run.

2. **My own mutation test was vacuous, and reported success.** I patched the literal, re-ran, and
   got *"10 → 10, unchanged"* — from a patch that had replaced **zero occurrences**. The slicing
   matched nothing. That is precisely the failure this programme exists to catch, committed by the
   instrument's author while checking the instrument, one screen after writing a negative control
   into someone else's test.

The remedy is a `--selftest` that **cannot silently fail to apply**: three synthetic snippets —
inline literal, hoisted literal, and an unrelated `let` binding that must **not** credit. The third
is what keeps the widening honest.

> A mutation test that reports "no change" is indistinguishable from a mutation that never happened.
> Assert the mutation applied, or use a fixture where non-application is impossible.

## 8.11 A reported coupling defect that measurement turned into a convention — and a real check underneath it

A reviewer found `FVT|C>ISSUE-FVT` calling `(ref-RPS::URC_FvtExists fvt-id)` where `URC_FvtExists`
is implemented in `04_RPS.pact` but **not declared** on `AcquisitionRewardPerShareV1`, and filed it
as a coupling-contract violation: a second implementer would satisfy the type and fail at runtime.
The reasoning is sound and the observation is accurate.

**Measuring the population first says otherwise.** There are **165 live instances across 20+
members** — `P|Info` alone accounts for **57**, `UDC_EmptyOutputCumulatorV2` for 21, `UC_PoolType`
for 19. That is not an oversight, it is the practice, and CLAUDE.md states it: interfaces carry
*"nearly the full public API"*. **Fixing the one instance would have made the tree less consistent
and reported a convention as a bug.**

> Same shape as the DPDC-S set-class sweep, where `RENAME` looked like a lone outlier until the
> count showed **1 of 8** call sites used the domain guard — so the *guarded* one was the exception.
> A single instance cannot tell you whether it is a defect or a dialect. Count before filing.

The residual risk is real but cannot bite here: every interface in the tree has exactly **one**
implementer. If that ever stops being true, class A becomes a defect class overnight.

**What was underneath is worth gating.** Splitting the scan by whether the member exists *anywhere*
in the implementing module separates two very different things:

| class | meaning | count | live |
|---|---|---|---|
| **A** | implemented, not declared on the interface | 166 | 165 — **convention** |
| **B** | **defined nowhere in the implementer** | 13 | **0** |

Every class-B call is inside the legacy `00_DPMF.pact` (`UDC_BiggestCumulator`, `STOA|C_Collect`, …
— members that exist in no module at all), which CLAUDE.md marks KEEP AS IS. **Live code: zero.**

New tool `REPL/tools/_modref.py`, `--check` wired fatal into `_gate.py`. It gates only class B,
and its docstring says why it refuses to gate class A. Pact 5 resolves modref members
**dynamically**, so a class-B call loads and runs and raises only if the branch is taken — which is
exactly why nothing else in the gate could see it, and why the zero needs protecting rather than
remembering.

## 8.12 A process defect of mine: `git add -A` in a shared tree, twice

Two separate agents reported it independently. Committing with `git add -A` while other work was in
flight swept **another agent's in-progress scratch state** into commits that had nothing to do with
it — first a stray `PROBE2` block into `2b92246`, which left `[6.3]_SWP.repl` failing to load at
HEAD, then temporary `"ZZZ"` probe scaffolding into `350ab4d`, `a1c6648` and `a768483`, which left
`modules/AQP.repl` RED at three commits.

Both were repaired by later commits, and the tree is green now. **"It got fixed by the next commit"
is not a safety property** — it is the same sentence as *"nothing was lost, because the tree was
committed"*, which CLAUDE.md already calls out about the 188-file formatter incident.

Two things made it worse than a tidiness problem:

- The scratch state was **deliberately failing** — `expect-failure` probes with a wrong expected
  message, the standard way to make the REPL print the real one. Committing those makes a suite red
  *by construction*, and the commit message describes something else entirely, so the red looks like
  a regression in work that never touched those files.
- It **misattributes authorship**. Two agents' tests landed under commit messages about a third
  thing, which makes the record of who established what unreliable — and this programme's entire
  value rests on that record.

**Rule, effective now: stage explicit paths. Never `git add -A` or `commit -a` while any agent is
running.** The switch was made mid-session; `e66990e` onward stages named files only.

## 8.13 Three gates where the interesting part was choosing the attacker

**`VST|C>REPURPOSE-TRUE-FUNGIBLE` guards more than its name suggests.** `VST-G1b` measures it rather
than describing it: driven successfully the op wipes the victim's **entire 999250.0 MOCKA balance**
and re-mints it to an address the caller names, with the emptied account never consenting.
`repurpose-from` is a free parameter. That gate had never refused anybody.

Its defcap authorises on `UR_Frozen <token>` — the **frozen variant**, owned by the VST smart
account — while the body operates on the **base** token. Coherent: confiscation is a power of the
freeze authority, not of the token's owner. But it means the key that matters is never the holder's,
which is exactly what makes the gate worth a witness.

**`VST|X>REPURPOSE-ORTO-FUNGIBLE` — the attacker is the victim's own asset holder.** EMMA holds
nonces 2 and 5 of `H|MOCKA` outright and is still refused, because the gate is `CAP_Owner MOCKA`,
the base token. **Holding the asset is not authority over it** — repurposing decommissions a nonce
and mints a replacement, which is an issuance power wearing a transfer's clothes. A stranger refused
here would have left *"was it ownership, or just that she has no nonce?"* open; the holder refused
answers it.

**`ATSU|C>COLD_RECOVERY` — the admin is the only caller who can reach the gate.** An ordinary
stranger never does: `10_ATSU.pact:497` runs an `enforce-one` over five guards (DALOS admin, ATSU
admin, the account's own guard, its sovereign's, its governor's) and turns them away first, with a
message about *ledger permissions* that says nothing about the recoverer. So the gate is shadowed by
a **broader** check, and only someone who passes it while not being the recoverer can reach it.

`ATSU-G1` brackets the gate with three calls that land short of it, on it, and past it:

| signer | recoverer | outcome |
|---|---|---|
| EMMA | ANHD | `Invalid permission for normalizing ATS\|Ledger Account Operations` — **short of the gate** |
| ANHD (Demiurgoi) | EMMA | `Keyset failure (keys-all): [PK_Emma...]` — **the gate** |
| ANHD | ANHD | **succeeds** — past it |

> Everywhere else in these suites, making ANHD the attacker is the mistake — he owns the fixtures,
> so his refusal is unattributable. Here he is the **only** attacker that works, because the claim
> is *"the most privileged key in the system still cannot recover on somebody else's behalf"* and no
> lesser key gets far enough to ask the question. **Which account should attack is a property of the
> gate, not a house rule.**

**Programme position: the actionable set is 23 → 2**, both DPDC and both in flight. Observed 63 → 82,
depth-0 attributed 47 → 63.

## 8.14 `RT-I-002` — and a correction to how "thin" was assessed

The gas-station family was called the round's thinnest surface on an **attack count** — one attack.
That assessment was wrong in the way counts usually are. `modules/DALOS-ADMIN.repl` already drives
`GAS_PAYER` through five blocks, including the notional ceiling at `<<DALOS-G2d>>` (same payable
form, only the gas budget changed, so the refusal is attributable) and two dead guards at
`<<DALOS-G2e>>`. **Counting attacks in a red-team family undercounts coverage that lives in a module
suite** — the same error as §8.3, where "weakest family" turned out to mean "fewest attacks", not
"least covered".

What *was* missing was not the cap but **the arm beside it**. `GAS_PAYER`'s spending cap is one arm
of an `enforce-one` whose first arm is `(enforce-guard GOV|MD_DALOS)`. An `enforce-one` passes if any
arm passes, so the Demiurgoi master keyset does not have a *higher* allowance — it has **none**.

Measured, holding everything constant but the signer set: the same payable form at **100,000,000 gas
× 0.001** is refused for a stranger and **admitted for the master keyset**.

**Not a defect.** It is the documented shape of the `enforce-one`, and an admin needing headroom is a
reasonable design. It is recorded because the property had never been witnessed and it is worth
knowing: the station's spending cap is the difference between subsidising a client call and funding
an arbitrarily expensive transaction, and for one keyset that difference does not exist. It becomes
load-bearing the day the master key is driven by automation rather than by a person.

**Secondary, already documented in the source and now pinned from the attack side:** every message
nested inside that `enforce-one` is **mute**. A caller who exceeds the allowance is never told that
is why — they receive the outer *"Add multiple conditions…"*. `RT-I-002` pins the outer message
deliberately, so the test records what a caller actually sees rather than what the code says.

## 8.15 The shadowed-gate worklist is empty — and three findings from the last band

**`DPDC-C|C>REGISTER-NONCES`, `DPDC-N|C>SET-DATA` and `DPDC|C>TG_EXEMPTION-R`** are witnessed, with
differential pairs and non-vacuity controls. That closes the programme:

| | start | end |
|---|---:|---:|
| ownership-gated defcaps reachable from a named op | 112 *(as then measured)* | **167** |
| observed | 19 | **84** |
| attributed at depth 0 | — | **65** |
| **shadowed AND never witnessed — TESTABLE** | 23 | **0** |

Four remain, all **structurally inner** — three `SCR|XE>` forward-module entrypoints and
`SWP|S>WEIGHTS` via `XB_ModifyWeights`. No client-surface test can attribute a refusal to those; the
outer gate refuses first, by design. They are not work.

**The sharpest attribution proof in the whole programme came from this band.** `DPDC-C|C>REGISTER-NONCES`
is guarded on the `r-nft-create` role-holder, and in the fixture that is the same account as the
collection owner — so `PK_Ancie` is true of *either* reading and attributes nothing. The remedy was
to **move the role**: the owner legitimately transfers `r-nft-create` to a third party, leaving the
owner konto untouched, and then **the owner — still the owner — is refused, naming the new
role-holder's key.** An owner gate cannot refuse the owner. That separates the two readings with a
legitimate operation rather than an assertion.

**A near-miss worth recording.** The verification command I supplied was wrong: `modules/DPDC.repl`
loads a mock-collection fixture, not `[6.1.3]`, so it would never have executed the new tests. The
correct tester is `modules/DPDC-S.repl`. A green run of the wrong harness is indistinguishable from a
green run of the right one — this is the `head -6` class again, and it was caught only because the
agent checked which file the tester actually loads instead of trusting the instruction.

### F1 — 112 of 298 Talos client wrappers return no sentence at all

CLAUDE.md: *"Talos `C_*` functions end with a clear `format` result string explaining the branch
taken, not raw IDs."* Measured across every Talos module, sovereign and citizen:

| file | no `format` / total |
|---|---|
| `05_TS01-P.pact` (defpacts) | **8 / 8** |
| `99_TS02-CPAD.pact` (citizen launchpad) | **7 / 7** |
| `01_TS02-C1.pact` | 36 / 62 |
| `02_TS02-C2.pact` | 33 / 57 |
| `02_TS01-C1.pact` | 14 / 59 |
| `03_TS01-C2.pact` | 5 / 70 |
| **total** | **112 / 298 (38%)** |

Those wrappers return `IGNIS::C_Collect`'s raw `"Write succeeded"`. Unlike §8.11's modref case —
where counting showed the deviation *was* the convention — here **62% comply**, so the rule is the
norm and the deviation is concentrated: Stage 1 ~15%, Stage 2 ~58%, and both the defpact and citizen
Talos at 100%. That reads as a convention applied in Stage 1 and not carried forward.

Not a security defect. It has a concrete downstream cost: the roadmap's UI capstone consumes exactly
these return strings (*"button = client fn"*), and `"Write succeeded"` tells a user nothing about
which branch ran. **Recorded with the measurement rather than fixed** — 112 functions is a deliberate
sweep, not a red-team repair, and the returns were pointedly **not pinned**, since pinning
`"Write succeeded"` would make the repair red.

### F2 / F3 — two smaller ones

- `DPSF|C_MoveCreateRole` locks the collection **owner** out of nonce creation once the role is
  moved. Intended — that is what a transferable role means — and it is precisely what makes the
  attribution proof above work. Recorded because an owner who moves the role to a lost account has no
  owner-level path back *through the create path*; recovery exists, but only by moving the role again.
- `DPDC-C|C>REGISTER-NONCES`'s length check is unreachable through the single-nonce door, which
  constructs both lists itself. Not a hole — but the *"a single Nonce"* arm of its message is dead
  text, the same shape as two `UNREACHABLE` branches already annotated in that defcap.

## 8.16 `RT-E-003` — the one Hydra recipe with no tests, found by counting

Family E (sequencing) was the round's thinnest, and §8.14 had just established that *"thinnest"*
usually means *"fewest attacks"* rather than *"least covered"*. So the gap was located by
**measurement** instead of intuition: enumerate every `Cp_`/`CCp_`/`Ap_`/`AAp_` recipe in the tree
and count the test files that drive each.

Eleven recipes. Ten are driven by between three and seven files. **`Ap_FlushUncollectedSlice` is
driven by zero** — an *admin* entrypoint that push-collects **other people's rewards**, with no test
anywhere.

Its `@doc` makes three claims, none of them previously verified. All three hold, measured:

| claim | measured |
|---|---|
| value goes to each **account** — *"not to the admin, not burned"* | straggler **+690.53** wSTOA; **the admin's balance does not move** |
| re-runs are **idempotent** | replay pays nothing more, and the round stamp does not advance again |
| order-independent | the fixture has one straggler, so **not tested** — stated rather than implied |

The admin's balance is read at every step deliberately: *"delivers to the account"* and *"delivers to
whoever ran it"* produce the **identical success string**, so the return value cannot distinguish
them and only the balance can.

### The reporting defect the replay exposed

Both runs return `"Flush slice processed 1 account(s)"` — because the count is `(length accounts)`,
the **input** length, not the number actually collected. The per-account
`"Account … already collected — skipped"` result is computed and then discarded by the `map`.

So an operator retrying a slice — which is exactly what a multi-transaction recipe invites — sees
**"processed 1 account(s)" for a run that processed none**, and cannot tell a retry from real work by
its return value.

**Same class as G-47**: a message that claims more than happened. The money is correct; only the
report is not. Pinned as an *observation of current behaviour* (`run1` equals `run2`), so a future
repair that makes the count honest turns that assertion red and has to be done deliberately.

> Both of this round's last two findings came from **counting a population** rather than inspecting a
> candidate — the Talos wrappers without a result sentence (§8.15 F1), and this recipe. Intuition
> kept pointing at surfaces that were already covered.

## 8.17 Client-entrypoint coverage — 452 measured, and the one that is never executed

The counting method that found §8.16's untested recipe generalises to the whole client surface.
Talos wrappers are the only supported client path, so they are the population that matters.

**452 Talos client entrypoints. 451 are driven by at least one test file. One is not.**

**The first run of this measurement was wrong, in the flattering direction.** It reported **zero**
undriven, because a plain substring search counts a name that appears only in a *comment*. Stripping
comments moved the answer to **1 undriven** and the thinly-covered set from 24 to **38** — fourteen
entrypoints existed in prose only. The same error the assertion-vacuity work exists to catch,
committed in a coverage measurement, on the same day as §8.10's vacuous mutation test.

### The one: `TS02-CPAD::P|A_AddIMP`

The forward inter-module-policy registration on the **citizen launchpad Talos**. It is never
executed by any test, and the reason is visible in the suites:

```pact
;;Forward IMC
;(ref-P|STOAICO::P|A_AddIMP mg)     Needed on Mainnet
;                                   Not needed on repl because it is already added on TS02-DPAD
```

Two such lines exist, both commented out, both labelled **"Needed on Mainnet"** —
`[6.3]_STOAICO.repl:69` and `[5.3]_Launchpad.repl:897`. The STOAICO one states its reason; the
launchpad one gives none.

**The reason is about the policy ROW, not about the function.** The row ends up registered by another
route in the REPL, so the deploy still works — but `P|A_AddIMP` *itself* is never called, and it is
an **authorisation-registration** function gated on the module's admin capability. If its guard or
its write were wrong, no test would say so, and the first execution would be on mainnet.

> **The deploy sequence the tests prove is not the deploy sequence mainnet will run**, and the step
> that differs is on the inter-module authorisation surface. That is a narrow gap — one function of
> 452 — but it is precisely the kind that only shows up in production, because the thing skipping it
> is the environment, not the code.

## 8.18 The acceptance criterion that a defect satisfied

Surfaced while assembling Part I of the Audit Book, and it is the most transferable item in the
entire record because **nothing was sloppy**: the test was written, was correct, and was green.

An earlier AQP round found that a reward vault's *"last claimant takes the remaining dust"* branch
tested the wrong condition. It wrote a fix — a port of the canonical `coin` vault — and it wrote down
how the fix would be verified (`ROUND-02-FIXES.md:437`):

> *"…collects → **both the global and member vaults drain to exactly 0.0** (`gc→0`). This proves…"*

**The defect satisfied that criterion.** The port had dropped two of the original's guards, and the
surviving branch let a **fully-exited** account collect the whole vault while the rightful sole
claimant received `0.0`. The vault still drained to exactly zero. Value was still conserved. Every
unit that went in came out — to the wrong account.

It was found ~2 weeks later by a red-team attack asking a different question: not *"does the vault
balance?"* but *"who received it?"* Both branches now carry `(> deb-user 0.0)` — *"still in the
claimant set"* — at `04_RPS.pact:1891` and `:1894`, and the source comment records why that predicate:
it is the one the collect path itself uses to remove a caller from the set, so reader and counter
agree. Pinned by `<<TX-AQP-CL04>>`.

> **"Nothing was lost" and "the right person got it" are different claims, and only one was being
> checked.** A conservation criterion cannot distinguish a correct payout from a theft that balances.

**The rule is not "write better tests".** It is: *when you write down how a fix will be verified, ask
what else would satisfy it.* If a defect can, the criterion is measuring a property of the system
rather than the correctness of the change. Recorded as Failure 5 in the Audit Book's method chapter,
alongside the four failure modes that concern the test itself — this one concerns the acceptance
criterion, and no amount of care in writing the test would have caught it.

## 8.19 What the fast path actually skips — measured

CLAUDE.md warns that `Z.repl` is *"the fast path, not the gate"* and names some of what it skips.
Part I's DEMIPAD chapter independently found that **both** launchpad proof suites are commented out
of `Stage02_Tester.repl`. Neither statement gives a size, so here it is, by transitively resolving
every **uncommented** `(load …)` from each runner:

| runner | files | assertion **sites** |
|---|---:|---:|
| `Z.repl` | 173 | **922** |
| `ZALL.repl` | 189 | **1,422** |
| **in ZALL only** | **20** | **561 (39%)** |

The largest omissions:

| sites | suite |
|---:|---|
| 133 | `Stage_01/[6.3]_SWP.repl` |
| 109 | `Stage_02/[5.3]_Launchpad.repl` |
| 94 | `Stage_01/[6.10]_PYTHIA.repl` |
| 75 | `Stage_01/[6.1]_Cumulator.repl` |
| 42 | `Stage_01/[6.6]_ATS.repl` |
| 32 | `Stage_02/[6.3]_STOAICO.repl` · 32 `[6.9]_CODEX.repl` |

**Read "sites", not "assertions".** These are static `(expect …)` forms; one inside a `map` over ten
items executes ten times. The gate reports **24,972 executed** assertions against **1,422 sites**, so
the ratio is roughly 18:1 and is not uniform across suites. The 39% figure is therefore a measure of
*what code is loaded*, not of *how much checking happens* — and no attempt is made here to convert
between them, because a weighted figure would look more precise and be less true.

**It corroborates three separate observations from different directions.** The SWP Round III
re-verify found that most of that audit's adversarial proofs live in `[6.3]_SWP.repl` — the single
largest omission. The DEMIPAD chapter found both its launchpad suites skipped. And CLAUDE.md's own
correction records that `[6.1]_Cumulator.repl`'s 75 leg-level pricing assertions are out of the fast
path, which is the third-largest.

None of this is a defect: the split is deliberate and documented, and **the gate runs everything**.
It is recorded so that "green" is always qualified by *which runner* — a `Z.repl` run showing green
has not executed 39% of the files, including the suite that proves the most audit findings.

## 8.20 An audit's own priority fix, with no witness that would go red

From Part I's ATS chapter, and it is the cleanest example in the book of why this project's second
rule exists (*every fix names the assertion that would go red if it were reverted*).

The ATS audit's `C2` was a **critical**-ranked finding. Its fix removed a validity gate from
`UC_ReshapeUnstakeObject`. Verified today:

- `UC_ReshapeUnstakeObject` is referenced by **exactly one** `.repl` in the tree —
  `REPL/archive/_audit_ats_baseline.repl` — and `_gate.py` **excludes `archive/` by name**, on the
  recorded grounds that it *"does not run to completion, so its 32 assertions are NOT coverage"*.
  [VERIFIED by command]
- `<<UTIL-05>>` does test something, but the **inner** function — bypassing the very gate whose
  removal was the fix.
- `UC_IzUnstakeObjectValid`, the gate itself, still exists with **no callers**. [VERIFIED by command]

So the fix is present in source and **nothing in the running suite would turn red if it were
reverted.** The `Secondary Remove 1|5`–`5|5` blocks in `[6.6]_ATS.repl` contain zero `expect` forms.

The same chapter names six more of this shape in DALOS (C3, H3, M5, M6, M7, M1) and three more in
ATS. SWP is the exception — all nine of its proof tags survive, **because they were written into the
canonical suite files rather than into scratch harnesses.** That is the whole difference, and it is
a filing decision, not a rigour one.

### CLOSED the same day — `<<UTIL-15>>`

The gap is now shut. The witness is the **zero case**, chosen because the removed gate *rejects* it —
which the test asserts rather than assumes, so that if an all-zero object ever starts passing the
predicate, the precondition goes red and tells the next reader the case no longer exercises what it
claims to.

| assertion | what it holds |
|---|---|
| `UC_IzUnstakeObjectValid zero` is **false** | the removed gate would have skipped this object |
| …and **true** for a live one | the predicate is not simply always false |
| the zero object's array **shrinks 3 → 2** | **the fix** — the reshape runs anyway |
| a live object folds `5+7 → 12` into slot 0 | non-vacuity: it is not merely truncating |

Reinstating the gate makes the zero object come back with three elements and this block turns red.
That is the property `C2` bought, and it is now held by something that runs.

### The stale justification beside it

`Stage01_Tester.repl:47` excluded `[6.6]_ATS.repl` with the reason *"ATS tests run via their own
driver `_audit_ats_baseline.repl`"* — the archived file above, which runs nowhere. The **exclusion**
is correct (the double-load abort it guards against is real) and ATS coverage **is** real
(`ZALL.repl:38`, `modules/ATS.repl:6`). Only the reason had outlived the thing it named. Corrected.

> A reason that no longer holds is worse than no reason: it answers the question a reader would
> otherwise go and check. Third instance of this shape today, after M14's dangling archive comments
> (§8.6) and the two AQP design documents (§8.11's sibling correction).

### And a counting error in the audit's own summary

ATS's `ISSUES-RANKED.md` tally says **"FIXED: 19"** and enumerates **18**; `AUDIT-REPORT.md` states
19/13/3 = 35 where the true split is 18/14/3 = 35. **Two compensating off-by-ones, so the total
checks out.** A total that reconciles is the reason nobody re-counted the parts.

## 8.21 A gate that enforced its own generator's arithmetic error

Found while assembling Part II, and it is the worst instrument defect in the record — not because the
number was large, but because **the gate would have rejected the correction.**

`_ignis_price_sheet.py`'s footer computed its headline as `nsimple + ncomplex + nexempt`, silently
dropping `nstoaonly`. STOA-only rows *are* Talos client functions — branding upgrades, the PYTHIA
tolls, the CODEX StoicTag family — priced in **STOA rather than IGNIS**, which is a billing route,
not an absence of price. The sheet listed **442** rows and published **431**.

**And `_pricesync.py --check` requires `IGNIS-PRICING.md` to quote that total**, failing the gate if
it does not. That check exists for a good reason — a generated artefact guarded by the gate, quoted
by a narrative nobody checks, just moves the stale number one file along. But its effect here was
exact and backwards:

> **The gate enforced the undercount, and anyone correcting the prose to 442 would have turned it
> red.** That is §1.2's *"pinning the wrong message is worse than pinning none"* one level up: an
> artefact check that locks in its generator's arithmetic makes the error a requirement.

Fixed at the generator; both artefacts regenerated; the narrative now quotes **442**, and
`_pricesync --check` passes on all three. The undercount had been recorded in this ledger's §5 as
420/430 and never chased to its cause.

### And a self-contradiction in the project's own entry point

`CLAUDE.md` line 122 described `2_CITIZEN/7_Launchpad/99_TS02-**D**PAD.pact` as *"the **sovereign**
Talos orchestrator … co-located with the launchpad"*. **That file does not exist**, and the sentence
contradicted the layout table thirteen lines above it, which is correct.

The two modules are `99_TS02-**C**PAD.pact` (citizen, in the launchpad) and
`1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-**D**PAD.pact` (sovereign, moved out). One letter separates
them, and the wrong one sat in the sentence that assigns the sovereign/citizen role — the single
distinction the architecture rests on. Corrected.

## 8.22 A consistency check whose source of truth was never checked

`_figuresync.py` exists so the narrative documents cannot drift from `REPL_SUITE_STATS.md`. It
verified that every document AGREES WITH the stats file — and never that the stats file agrees with
the **tree**.

That is circular, and it failed exactly as circularity does: **every figure in every document
matched, and all of them were wrong together.** Measured when the loop was closed: the stats file
claimed **5,555** distinct assertions against **5,830** in the tree, and **22,454** executed against
a gate that runs **~25,000**. `_figuresync --check` was green throughout.

> A consistency check between N documents and one source proves the N documents consistent. It says
> nothing whatever about the source, and a stale source reads exactly like a correct one — *more*
> convincingly, because everything agrees.

Fixed by re-deriving the distinct-assertion count **in memory** from the tree and comparing, which is
what `_pricesync` already does for its artefact. The **executed** count is deliberately *not* checked
here: it needs a live gate, `_figuresync` cannot see one, and checking a number this tool cannot
derive would re-create the same circularity one level down. `_gate.py` is the only thing that knows
it, and the honest move is to say so rather than to guess.

**This is the second gate-level defect of the same family today**, after §8.21's price sheet — and
the two are mirror images. `_pricesync` enforced a number that was *wrong*; `_figuresync` enforced a
number that was *unchecked*. Both were green. Both would have stayed green indefinitely.

## 8.23 The gate-log discovery that was one extension away from a day-old report

Closing §8.22's loop required regenerating `REPL_SUITE_STATS.md`, which reads the most recent green
gate output. `_suite_stats.py`'s `_newest_gate()` globbed `/tmp/gate*.out` **and** `/tmp/gate*.log`
— two extensions, added after a previous incident where globbing *one* had silently quoted a stale
run.

A gate run redirected to `/tmp/gate_run3.txt` matches neither. The function would have returned a run
**from the previous day**, and the regenerated report would have been green, plausible, and a day
wrong — with `_figuresync` then enforcing those figures across every narrative document.

> **Globbing two extensions is the same mistake as globbing one, just later.** The output's extension
> is the operator's choice; the only reliable marker is the content. Now matches any `/tmp/gate*`
> file containing `GATE GREEN`.

That is the **fourth** enumeration-vs-discovery defect found in a single session — after
`_toolpaths.py`'s directory list, `_ownerobs.py`'s client-prefix filter, and `_info_measured.py`'s
three-file preview list. All four had the same signature: a hand-maintained list, no way for the tool
to notice the list was incomplete, and a confident report about a population it had never seen in
full. The tool's own docstring here already warned about it *for two extensions* and did not
generalise.

**With all three loops closed, the figures moved for the first time in weeks:** distinct assertions
**5,555 → 5,830**, executed **22,454 → 24,986**, positive **18,300 → 20,006**, negative
**4,154 → 4,980**. Every one of those had been consistent across every document and wrong.

## 8.24 `_info_measured.py` reported a perfect score over a population it had defined to exclude the gaps

The preview-coverage tool scanned **three hardcoded files**. Every `ClientInfo`-returning preview
defined elsewhere was invisible, and it reported:

> `CLIENT-FACING: 401 · named in a live .repl: 401 · MEASURED: 401 · client-facing, NEVER named: 0`

Discovering the population instead finds **14 more** — 4 in PYTHIA, 4 in CODEX, 6 across the citizen
launchpad sales — and **one of them is named in no live `.repl` at all**. Honest figures:

| | before | after |
|---|---:|---:|
| declared | 410 | **423** |
| client-facing | 401 | **414** |
| measured | 401 | **413** |
| **never named** | **0** | **1** |

> A hardcoded list cannot report its own incompleteness, so it reports **clean** about what it never
> opened. Here it reported a **perfect score**, which is worse — a perfect score ends the enquiry.

The one gap is `STOAICO::INFO_Collect`, and chasing it found something better than a missing test —
see §8.25.

## 8.25 `RT-K-008` — the preview quoted 88× the real cost, on the ordinary case

Found by chasing §8.24's single unmeasured preview, which was itself found by fixing the tool that
had reported a perfect score. **Neither the defect nor the gap was suspected; both were counted into
view.**

`STOAICO::INFO_Collect` previews the StoicIco reward self-collect. Measured, one transaction, nothing
else moving:

| | |
|---|---|
| preview quoted | **88.0** (mint leg 87.0 + transfer leg 1.0) |
| the operation charged | **1.0** |

### Why, and why it is the NORMAL case rather than an edge

`XI_CollectFor` used to mint urSTOA **unconditionally**. The 2026-09-14 vault-deadlock fix moved that
mint **inside** a `(!= urSTOA-supply 0.0)` guard — because a zero-amount mint is refused and the
whole vault deadlocked with no entrypoint able to restart it.

That fix repaired the **executor** and left `URCi_Collect` — the reader the preview wraps — with its
mint still outside the guard. And **the collect that zeroes an account's urSTOA is its first one**,
so the two paths disagreed on **every subsequent round**. The disagreeing state is not an edge case;
it is the steady state.

> The deadlock fix's own comment runs to eighteen lines explaining the executor change, names the
> three entrypoints that shared the deadlock, and cites a sibling module's `@doc` for the same
> lesson. It does not mention the reader. **A preview and an executor are one pair; repairing one of
> them is half a repair**, and the half that stays wrong is the half a client is shown *before*
> committing.

Fixed by mirroring the executor's branch into the reader. Now quotes **0.53** against a charge of
**0.53**. Pinned by `<<RT-K-008>>`, which asserts the zero-urSTOA precondition explicitly so a
drifting fixture turns *that* line red rather than quietly making the parity check trivial.

**A register scoping fix came with it.** `_redteam.py` globbed `RedTeam/*.repl` only, so this attack —
which must live beside the STOAICO fixtures, since no RedTeam file loads them — was absent from the
register, silently: the published total read **37** while 38 attacks existed. The header is the
marker, not the directory. Widened, and attacks found outside `RedTeam/` are now **counted and
named**, so the convention stays visible rather than being dropped or quietly normalised.

That is the **fifth** enumeration-vs-discovery defect of the session, and the register was the tool
recording all the others.

## 8.26 The eleven unwitnessed fixes — all closed

Part I's verification pass found eleven fixes present in source with **nothing in the running suite
that would go red if they were reverted**. Their proofs had been written into scratch harnesses that
now live in `REPL/archive/`, which `_gate.py` excludes by name. Two were CRITICAL-ranked.

All eleven are closed. **Not one was closed by a straightforward test** — each needed a specific
input, fixture or measurement that distinguishes the fixed code from the reverted code:

| finding | witness | the difficulty |
|---|---|---|
| ATS `C2` ⚠ | `<<UTIL-15>>` | drive the **all-zero** object the removed gate *rejects*, and show it is reshaped anyway |
| ATS `#6H` | `<<ATS-G28>>` | lock a pool, then show the **same owner** is refused on both setters |
| ATS `#32N` | `<<ATS-G29>>` | an account with a ledger row but nothing ripe; one with no row dies earlier, elsewhere |
| ATS `#5C` | `<<ATS-G30>>` | no usual-owner pool has a Hot-RBT; the fixture that does is third-party-owned, which makes the refusal *more* legible |
| DALOS `C3` ⚠ | `<<DPOF-G15>>` | duplicated **nonce** lists on all three caps — the message was already asserted, at other call sites |
| DALOS `H3` | `<<CUM-G8>>` | two **distinct** smart-account interactors, or compression merges the legs and the branch is never entered |
| DALOS `M5` | `<<DPTF-G14>>` | a batch whose first leg removes the collateral the second leg's overdraft depends on |
| DALOS `M6` | `<<M6>>` | the return value cannot change, so the witness is **gas**: no more than a pure-read sibling |
| DALOS `M7` | `<<DPOF-G16>>` | the source claimed unreachable; it was a **partial** shadow, and the guard was hoisted |
| DALOS `M1` | `<<DALOS-G7>>` | read the ledger table no test had ever read |
| DALOS `N2` | `<<DPTF-G12>>` | drive the **Talos wrapper**, not the core — the existing test pinned a different guard |

### Four first attempts passed while proving nothing

This is the part worth keeping.

- **`H3`**: both legs on one interactor. They were **compressed into a single entry** before the
  fix's branch was reached — the bundle settled, `IGNIS|S>FREE` never fired, and the assertion was
  green. The block now asserts the non-merge (two COLLECT events, not one) so it cannot decay back.
- **`M5`**: control and attack in one transaction. **`expect-failure` does not roll back REPL
  writes**, so the refused batch's Elite-Auryn leg still landed and the control then failed for the
  exact reason it exists to disprove. A contaminated control looks like a broken test.
- **`M6`**: the file was already a gate entrypoint with **zero assertions** — it ran on every gate
  and could not fail. Not a vacuous assertion; no assertion at all.
- **`M7`**: the source comment asserting unreachability was **half wrong**. Measured, the reader only
  performs a table read for three id prefixes; every other shape reached the guard all along.

> **A witness for a fix is harder to write than a test for a feature**, because the question is not
> "does this work?" but "what input behaves differently under the *old* code?" Four times out of
> eleven, the obvious answer to the first question answered nothing about the second.

## 8.27 "No live pricing path reads a database table" — false as written, and a near-miss

`IGNIS-PRICING.md` §2 stated *"no live pricing path reads a database table — the DALOS usage-price
tiers are gone from every client path."* **Seven live core reads remain**: `04_BRD.pact:408`
(`"blue"`), `11_VST.pact` ×4, `20_MTX-SWP.pact:1048-49`, plus the INFO previews mirroring them.

**The single-source property nonetheless holds**, which is why this is a wording fix and not a
pricing defect: `[4.0]_Sovereign-Executor.repl:255-260` re-seeds those keys from
`IGNIS::UC_StoaPrice` — from `IG|DETER` — explicitly *"not hand-set: one source of truth"*. Verified
by execution: `UR_UsagePrice "blue"`, `UC_StoaPrice "branding-blue"` and `URCi_UpgradeBranding 1` all
return **250.0**.

**What the wording hid is that propagation is TWO steps**: constant → deploy-time seeding → table →
read. Retuning `IG|DETER` on a live chain moves nothing until the seeding is re-run. A sentence
saying the table is out of the path implies one step, and an operator who believed it would retune
the constant and watch the price not move.

### The near-miss

The same executor sets those keys to **hand-written literals** twenty lines earlier — `"blue" 0.025`
at `:236` — and that block is superseded at `:255-260`. Reading only the first block gives:
documented 250 STOA/month against a seeded 0.025, a factor of **10,000**, on a live billing path.

I had the arithmetic and stopped to measure instead. All three readings returned 250.0.

> **Two blocks writing the same keys, the second overriding the first, twenty lines apart.** Reading
> either one alone gives a confident and opposite answer. This is the fourth time in the programme
> that a defect inferred from reading evaporated on execution — and the first where the wrong answer
> would have been a ten-thousand-fold underpricing claim against a shipped system.

## 8.28 Phase 1.4.1.2 is open, and it blocks the deploy-ready gate

Measured across all 93 modules against `MODULE-SIZING.md`'s own bands:

| band | threshold | count | modules |
|---|---|---:|---|
| Target | < 3,500 lines | **87** | |
| Acceptable | 3,500–4,000 | 3 | `05_FVT` 3,978 · `06_VCT` 3,509 · `03_AQP` 3,508 |
| **Warning** | 4,000–4,500 — *"start designing the split now"* | **2** | `02_SCORE` 4,284 · `02_INFO-ONE+` 4,200 |
| **Danger** | > 4,500 — ***"split before deploying"*** | **1** | **`04_RPS` 5,621** |

`04_RPS.pact` is the module the FVT split *created*: `04_FVT.pact` was 7,527 lines and became
RPS 5,621 + FVT 3,978. The split relieved FVT and left its larger half above the line the spec says
must be cleared before deploying.

**Roadmap 1.7.2.1 requires "every module within the deploy ceiling" as a precondition of redeploy**,
so this is not a tidiness item — it gates the phase after the red team.

**Not attempted here.** Splitting a 5,600-line sovereign module is a design change with an interface
cascade behind it, and the roadmap schedules it as its own subphase. Recorded with the measurement so
the gate's precondition is a number rather than an impression.

**A framing error worth recording.** I first measured this in BYTES against CLAUDE.md's *"~150k
deploy size cap"* and got six modules over the line — which reads as far more alarming than the
truth. `MODULE-SIZING.md`'s bands are in **LINES**, and calibrated to **StoaChain's 2,000,000 block
gas limit**, not to Kadena mainnet's 150,000. Two different chains, two different limits, two
different units. The alarming version was wrong.

## 8.29 The Danger band that was never checked against the limit it approximates

§8.28 recorded `04_RPS.pact` (5,621 lines) in `MODULE-SIZING.md`'s **Danger** band — *"split before
deploying"* — and noted that roadmap 1.7.2.1 requires every module inside the ceiling before
redeploy. Scoping the split produced two dead ends and then a third finding that retired the
question.

**There is no table seam.** Pact tables are module-private, so a split must partition the *tables*.
With table reach computed **transitively** through intra-module calls — the direct-reference count
says 103 of 339 functions touch a table, transitively it is **284**, and the direct figure would have
produced a wrong design — the **15 substantive tables form ONE connected cluster**. Exhaustive search
of every 2-way partition: the best cut peels off a single table, relieving **47 lines** while **73
straddle**. *The best available split makes the module bigger.*

**There is no prose remedy.** RPS is 7% comment lines; stripping every one leaves **5,207**, still
707 above the threshold.

**And then the number that mattered.** The bands are a **proxy** for deploy gas, calibrated to
StoaChain's 2,000,000 block limit. The actual figure had never been read, and **the suite has been
printing it all along**:

| module | deploy gas | share of a block |
|---|---:|---:|
| **RPS** | **353,662** | **18%** |
| FVT | 252,470 | 13% |
| SCORE | 229,505 | 11% |

The largest module in the system uses under a fifth of a block. **The 4,500-line Danger threshold
maps to roughly 280,000 gas here — 14% — a conservative proxy by a factor of about five.**

> **The question 1.4.1.2 should answer is no longer "how do we split RPS" but "are the bands right".**
> One of those is a large refactor with an interface cascade behind it; the other is a calibration
> check against a number already on screen.
>
> The refactor got scoped first because the band said *Danger*. A proxy that has never been checked
> against the thing it approximates is indistinguishable from a measurement — and this one was
> quoted in a roadmap phase as a blocking precondition for redeploy.

**Two framing errors of mine along the way**, both caught before publication: I first sized the
modules in **bytes** against Kadena's 150k cap (wrong chain, wrong limit, wrong unit — it made six
modules look over the line), and I first measured table coupling **directly** rather than
transitively, which would have produced a split design around a seam that does not exist.

## 8.30 Gating the eager-let zero — and a check whose alarm I could not make ring

Part II noted that several coverage instruments have no `--check` and are not gate-run. Surveyed:
**36 tools** have neither, but most are generators, one-shot mutators, or ad-hoc analysers that
should not be gates. The one worth gating reports a **zero invariant that nothing protected**.

`_eagerlet.py` finds an `enforce` that **cannot fire** because a hard read in the same `let` binding
group consumes its subject first. That is the dominant failure mode of this entire audit: locating
the real first raiser by *reading* rather than executing reached a wrong conclusion in **four**
separate investigations, two of which were repairs to guards that could never have spoken (G-44/G-45).
Its narrow mode reports **0**, and that 0 was a memory.

Now gated — on the **not-yet-annotated** count rather than on existence, because a shadow is
sometimes deliberate (DPDC-S keeps one as a data-integrity assertion against a corrupt write). The
requirement is that every instance has been *looked at*, not that none exists.

### The part worth recording: I could not demonstrate the check firing

Three attempts at a synthetic shadow — a hard-reader binding, an `enforce` naming it, an
existence-word message, outside `try`/`if` — were all scanned and **none was flagged**, and I did not
establish why. Along the way two earlier mutation attempts were **vacuous**: one edited a string that
was not in the file, another removed an annotation at a site the tool does not flag.

What *is* demonstrated: the machinery runs (`--wide` returns 5 sites), and narrow mode has produced
real findings historically.

> **So this gate protects a zero whose alarm has not been shown to ring** — weaker than every other
> `--check` in the directory. It is wired in because the invariant is worth having and a silent check
> costs nothing; it is **labelled in the tool** because a check nobody can demonstrate is precisely
> the failure this programme has spent the session cataloguing, and the honest move is to say so
> rather than let the gate's green imply more than it earned.

**All 5 wide-mode hits inspected: every one a false positive** — two modref bindings, one guarded by
the `(if row-found …)` idiom, one by `try`, one whose `enforce` makes no existence claim. The mode's
own label says to expect them, and it is right. The tree is clean on this axis.

## 8.32 The last live unpinned enforce — 0 of 790

`URCv_RTSplitAmounts`' zero-index guard was the single live `enforce` in the tree with no negative
test (the other 24 unpinned sit in legacy `00_DPMF`). Closed by `<<ATS-G31>>`.
**`_enforce_coverage.py`: LIVE unpinned = 0.**

**Why it survived every sweep, and it is not the reason the source gives.** The comment calls a zero
index *"a reachable live state (rbt-supply minted outside the pool)"* — a state no suite creates. But
`URC_Index` returns **-1.0** when rbt-supply is 0, so a freshly **issued, never-kickstarted** pair
trips the same guard, and that is trivially constructible.

**That state is DOUBLE-GUARDED, and the outer guard is why nobody found this.** With rbt-supply at 0,
the enforce immediately above — `(<= rbt-amount rbt-supply)` — refuses any **positive** amount first.
Measured: at `1.0` the answer is *"Cannot compute for amounts greater than the pairs rbt supply"*,
never the index message.

> **`0.0` is what threads the needle.** It satisfies `(<= 0.0 0.0)` and leaves the index check as the
> only thing left to refuse. Every *natural* amount is stopped one line earlier — which is exactly
> why an ordinary test never reached it, and why the site sat unpinned while the suite grew past
> 25,000 assertions.

Both halves are pinned side by side, so the pair localises any regression: the shadow at `1.0`, the
guard at `0.0`.

### Coverage worklists, all axes

| axis | worklist |
|---|---|
| owner gates, shadowed and never witnessed (testable) | **0** |
| live `enforce` sites unpinned | **0** |
| client-facing cost previews never measured | **0** |
| Talos client entrypoints never driven | **0** |
| cross-module calls to a non-existent member | **0** |
| positive assertions that cannot fail | **0** |

## 8.33 `00_DPMF` scoping, settled by measurement

The open question was whether the legacy MetaFungible module is in scope for hardening — it holds
**14 of the 18** ownership capabilities `_ownerobs.py` cannot assess, so the answer decides whether
that 18 is a gap or a correct exclusion. Measured rather than left for a ruling:

| check | result |
|---|---|
| modref bindings to its interface, anywhere outside itself | **0** |
| `ref-DPMF::` call sites outside its own file | **0** |
| Talos wrappers reaching it | **0** |
| **deployed?** | **yes** — `[2.2]_Core.repl` |
| deploy cost | **128,156 gas**, 6.4% of a block |

**It is deployed, and nothing can call it.** Not "nothing does" — nothing *can*: there is no modref
binding through which any module could reach it, and no Talos wrapper exposes it, so it is
unreachable from the only supported client path.

> **So the 14 excluded capabilities are a correct exclusion, not a gap**, and `_ownerobs.py`'s
> denominator is right to omit them. Witnessing a gate on a module no caller can reach would test
> nothing. The remaining 4 are the `SCR|XE>` trio and `SWP|S>WEIGHTS`, already recorded as
> structurally inner.

The module retains a real cost — a deploy slot at 6.4% of a block on every redeploy — and that is a
separate question from auditing it, belonging to the deploy-ready phase rather than here.

### Four rename leftovers found on the way

Searching for live DPMF reach turned up four references in modules that have nothing to do with it —
all survivors of the DPMF → DPOF rename:

- `02_TS01-C1.pact` ×3 — `DPOF|C_ToggleAddQuantityRole`, `…ToggleBurnRole`, `…MoveCreateRole`, each
  calling DPOF while its `@doc` says *"for a DPMF Token"*.
- `18_SWPLC.pact` — `;;Move Z|DPMF to vst-sc and burn it`, above code that moves a sleeping **DPOF**.

Corrected. Small, but the same class as §8.6 and §8.20: **documentation that outlived what it
described**, and here it was actively misleading about which token family a live client op acts on.

## 8.34 The formatter drift was never applied because the formatter is broken

CLAUDE.md records that `_normalize_repl_layout.py --apply` changes ~167 files and calls re-normalising
*"a deliberate, reviewable act"*. Attempted, gated, and **reverted** — because the tool corrupts the
suite. Measured: **186 files, +9,051/−99**, five suites **BROKEN**, assertions **25,029 → 24,711**.

**Two distinct defects, both demonstrated:**

**1. It inserts REPL natives into inline module code.** `RedTeam/[RT-G]_HostileCitizen.repl` deploys a
hostile module inline — that *is* the attack — so the file contains a real `(module …)` block. The
formatter dropped a banner `(print …)` inside it:

```
:59:0: repl native disallowed in module code.
 59 | (print "--- [RT-G-001a - deploy a hostile module into the OPEN user namespace · 02 · …] ---")
```

**2. It inserts banners INSIDE multi-line expressions.** The serious one. In `modules/AQP.repl` a
`;;====` banner landed between the arguments of an `(expect …)` form:

```
:3222:12: Attempted to apply a closure to too many arguments
 3222 |  (expect "<<AQP-G41>> ...while the SAME amount in the STAKE direction is accepted outright"
 3223 |      "granted"
 3224 |  ;;==== AQP-G41 — … · 02 · let / invocation ====
```

> **The second defect is the dangerous one, and it is dangerous for a reason the first is not.** A
> REPL native in module code fails loudly and immediately. A banner inserted between an expression's
> arguments fails loudly **only when the result no longer parses** — and an insertion that happens to
> leave a parseable form would change what the expression *means*, silently, across 186 files. The
> gate caught this instance. Nothing guarantees it catches the next.

**The tool needs to know where a form begins and ends before it inserts anything.** The repo already
has that: `REPL/tools/_pactlex.py`'s `balanced()`, which every other tool uses precisely because
line-oriented scanning of Pact is unsafe. The formatter does not use it.

**Status: the drift stays.** It is not a tidy-up waiting for someone to run it — the committed layout
is correct and the generator is not. Re-normalising should not be attempted again until the tool
inserts only at top-level boundaries, and the honest way to prove that is to re-run this experiment
and require a green gate with an unchanged assertion count.

> CLAUDE.md's warning was right, and slightly understated: it frames the risk as *duplicated banners
> from running both tools*. The single tool alone corrupts code.

### §8.34 CLOSED — the formatter is fixed and the drift is applied

`_anchors` selected the first line matching `(let` / `(load` / `(env-sigs` **anywhere in a
transaction body, at any nesting depth**. A nested match put the banner inside another expression.

Fixed with a depth guard: candidates are filtered to lines beginning at **paren depth zero**, counted
with strings and `;;` comments discounted — because a paren inside either is not a paren, which is
the reason `_pactlex` exists. A nested anchor is **dropped rather than relocated**: a banner in the
wrong place is worse than a missing one, and the tool cannot know where the author would have put it.

**Verified by re-running the experiment that failed**, which is the condition this section set:

| | before the fix | after |
|---|---|---|
| files changed | 186 | 186 |
| insertions | 9,051 | **8,433** |
| suites BROKEN | **5** | **0** |
| gate | FAILED, 24,711 assertions | **GREEN, 25,029** |

**25,029 is the same count as before the tool ran at all.** That identity — not the green — is the
evidence that 186 files of insertion changed no behaviour. The 618 dropped insertions were every one
of the anchors landing inside an expression.

Applied in two commits: the tool fix, then the formatting alone, which is the standalone reviewable
act CLAUDE.md asks for.

### A SECOND defect, surfaced by a claim of mine that was false

I wrote here that *"a bare `--apply` is now a no-op"* — **and published it to CLAUDE.md without
testing it.** Tested afterwards: a second run over the freshly-normalised tree added **5,738
duplicate lines across 167 files.** The tool was not idempotent.

The cause is exact. The dedup check looked back **one** line for an existing `;;====` marker, but
the layout this function *produces* is three lines:

```
;;==== TITLE · 01 · slug ====
(print "--- [TITLE · 01 · slug] ---")
(env-sigs ...)                          <- the anchor
```

so on a second pass `out[ix - 1]` is the `(print …)` line, the marker two lines up is never seen, and
every banner is re-inserted. Fixed by looking back three lines. Verified the way the first claim was
not: two consecutive `--apply` runs over the normalised tree, **0 `.repl` files changed by either**,
gate green at 25,029.

> **This also corrects CLAUDE.md's long-standing warning**, which said *"running BOTH tools
> duplicates the banners it inserts."* The duplication was never about running both. **Running the
> ONE tool twice did it** — which is exactly what the 2026-09-16 census hit, and it was attributed to
> the wrong cause for a month.

**The drift is gone**, and now a bare `--apply` really is a no-op.

## 8.35 Module coverage of the red team — 88 of 88

The roadmap specifies the round as *"fan out attackers per module / attack-surface"*. Measured at the
close: of the tree's **88 modules, 85** had at least one of their symbols named inside an
`expect-failure` somewhere in the suite.

A cruder first cut — "is the module NAMED in a `RedTeam/` file?" — said **53 were not**, and that
figure is worthless: an attack drives a Talos wrapper and reaches the core without naming it, and
utilities have no client surface to attack. The measure that means something is whether any
adversarial assertion anywhere lands on the module's own symbols.

**The three that had none:** `INFO-ZERO` (1 definition), `U|BFS` (17), `U|DPTF` (8).

**None of them has a refusal to witness**, and that is the finding rather than the excuse: all three
are pure `UC_`/`UCx_`/`UDCx_` compute — no `enforce`, no table access, nothing that can turn a caller
away. An `expect-failure` against them would be meaningless.

What they do have is the question the audits actually asked of this family: **M3/#37M and M4/#38M
were both empty-list crashes in exactly this code.** So the adversarial input is MALFORMED DATA, and
`<<UTIL-16>>` pins it with *positive* assertions, because the claim is "it answers" and not "it
refuses":

| probe | result |
|---|---|
| BFS over an **empty graph** | answers with the BAR sentinel — no `(at 0 …)` fault |
| **targeted** search, node absent | likewise (a second exit condition, a second chance to fault) |
| 2-splitter at `0`, and at **`-5`** | conserves its input — floor division loses a unit if done naively |
| 8-splitter on an input **smaller than its part count** | conserves |
| volumetric tax, zero amount at zero precision | `0.0` |

All hold. The M3/M4 repairs are still in place, and now something says so.

**Module coverage is 88 of 88.** Combined with the worklists at §8.32, every axis the round can
measure is closed.

## 8.36 Phase 1.7.1 — the interface bump, and the tool it broke

**Scope, measured rather than assumed.** The roadmap frames this as *"BIG — whole codebase"*, and a
first reading agreed: **50 of 87** interfaces are affected once the cascade is followed transitively,
touching **69 of 93** files. That over-states the work, and the roadmap itself says why — *"bump per
interface, ONCE here."* An interface already sitting at live+1 has **not been deployed at that
version**, so it absorbs the cascade by rewiring its references without moving again.

Comparing `LIVE-INTERFACE-VERSIONS.md` against the tree:

| | count |
|---|---:|
| dev == live — **need a bump** | **7** |
| already at live+1 | 56 |
| ahead of live+1 (`DeployerReads` V8→V13, `SwapTracer` V1→V3) | 2 |
| never deployed | 9 |

So the work was **7 renames and 3,333 reference updates across 116 files**, not 50 renames.
Collisions checked first: none of the seven target names existed anywhere.

**A parsing error caught before it mattered.** The first bump map read `Autostake` as live at V3 and
scheduled a V4 — because it took the highest version mentioned *anywhere* in the snapshot document,
including prose. The table says V2, and `AutostakeV3` is already the bumped one. Parsing only the
table's live column cut the list from 11 to 7. **A wrong bump map cascades**; it was worth the second
look.

### The bump exposed a hardcoded interface version in the pricing tool

The gate failed with **0 suites broken** and only the price artefacts drifting — and the tally had
*moved*: `199 floor / 50 exempt` → `200 / 49`. **An interface rename must not reclassify an
operation's price.**

Cause: `_ignis_price_sheet.py:165` matched `object\{IgnisCollectorV2\.OutputCumulator\}` with the
version **hardcoded**. After the rename it stopped matching, one operation's cost legs became
unresolvable, and it silently changed class. Made version-agnostic (`IgnisCollectorV\d+`); the tally
returned to **182 / 199 / 11 / 50 / 442**, identical to pre-bump.

> **That identity is the evidence the bump changed no pricing** — not the green gate, which the wrong
> sheet would also have produced. A tool keyed to an interface *version* mis-prices on every future
> bump and does it quietly: the sheet regenerates, the artefact check passes against the new file,
> and only the tally moves.

**Result: gate GREEN at 25,035 — the same assertion count as before the bump.**

---

## 8.37 The dispenser minted the Koson and never distributed it — 70% of a daily emission

**CONFIRMED, LIVE, MEASURED, FIXED.** `2_CITIZEN/Stage_Z/03_DSP+.pact::A_KosonMinterStageOne` —
the single-transaction daily Koson emission — mints Primordial and Esoteric Koson to the
dispenser and then, contrary to its own comment, performs **neither** of the two transfers that
distribute it:

```
;;Moves Primordial Kosons: 10% To Standard-Treasury, 20% to Smart-Treasury, 40% to Custodians(Validators)
;;Leaving 30% of the Primordial Kosons to <dispenser>
```

Its three-part sibling `A_KosonMinterStageOne_1of3`, thirty lines below, does exactly that with
**identical bindings**, two lines of code:

```pact
(ref-TS01-C1::DPTF|C_BulkTransfer GASLESS-PATRON dispenser [standard-treasury validators] PrimordialKosonID [ps10 ps40])
(ref-TS01-C1::DPTF|C_Transfer GASLESS-PATRON dispenser smart-treasury PrimordialKosonID ps20 true)
```

**Measured before the fix: 0.0 to all three recipients, against an expected 46.09 / 92.17 /
184.35.** Not inferred from reading — `<<DSP-G1>>` was written first and run against the unfixed
tree.

**The loss compounds rather than stalling.** The next step of the same function reads
`daily-primordial-left` — the dispenser's *remaining* balance, which the comment documents as the
30% — and splits it six ways into the autostake pools. With the transfers missing that balance is
100%, so the pools drew **3.33×** their intended share and the treasuries and validators drew
nothing, every day this path ran.

### Why nine months of green gates never saw it

`Stage_01/[6.8]_Dispenser.repl` called the function on **every gate run**, printed
`<<<<<<<Minting Koson FullTilt Costs N GAS>>>>>>>` and asserted **nothing**. A smoke test
separates "threw" from "did not throw" and nothing else. `modules/DISPENSER.repl`'s own header
had already noticed the shape — *"(477 lines, ZERO assertions) and so asserted nothing — it
printed the deploy core's 11/7 baseline and passed because booting a chain passes"* — and
rebuilt around it without going back to cover what `[6.8]` actually invoked.

### What found it, and the rule that follows

Six **dead `let` bindings**: `ps10`, `ps20`, `ps40`, `standard-treasury`, `smart-treasury`,
`validators`, all computed and discarded. `REPL/tools/_deadbind.py` has reported dead bindings
for weeks and reported these every single day — as six lines inside a list of 150, under a
summary that ends *"… and 134 more"*.

> **A finding nobody can see is not a finding.** The tool was right, continuously, and useless.
> What was missing was not detection but a THRESHOLD.

The narrow shape — *a dead binding whose name is a near-twin of a sibling in the same `let` that
is read more than once* — has **zero** instances tree-wide once these are fixed, so it can be
gate-fatal. `_deadbind.py --twins`, wired into `_gate.py`. It found two, in different modules and
different stages, on its first run: this one, and `15_SWP::A_ToggleAsymetricLiquidityAddition`
(§ AUDIT-V2-DELTA, latent — IGNIS's konto is a smart account, so the two flags cannot currently
diverge).

**And the tool's own docstring was wrong in a way that would have destroyed the evidence.** It
said dead bindings are *"Not a correctness bug: nothing downstream sees a wrong answer."* Both
findings falsify it. When the dead name is a near-twin of a live one, the deadness is the
SYMPTOM and the live name being read twice is the DISEASE — and anyone tidying away "dead code"
on the tool's say-so would have deleted `ps10`/`ps20`/`ps40` and left a 70% shortfall behind.

### Two defects in the new detector, both exposed by its first output

1. It called `03_AQP::XI_RevokeScoreFromPool`'s `lst-v1` dead. `lst-v1` is read by the very next
   **binding** — `(lst-v2 (UC_AppL lst-v1 BAR))` — which the new code was not counting, though
   the long-standing `scan()` was.
2. It claimed `lst` was read 7×, when all seven were `lst-v2`. `\b` treats `-` as a word
   boundary and **Pact identifiers contain hyphens**. The same flaw sat in `scan()`, making its
   count a floor rather than a total: fixing it moved 149 → 155.

> A detector's first output is a test of the detector, not of the codebase.

**Result: gate GREEN at 25,641**, up 10 from 25,631 — `<<DSP-G1>>`'s four assertions and
`<<SWP-G29>>`'s two, the former reached from more than one entrypoint.

## 8.38 Pool custody made every vacate strand the position it was protecting

**Found 2026-10-10, in code shipped the previous day. Asset loss, not staleness.**

The custody feature stakes a sleeping batch with `AQP|SC_NAME` in the tracker's **owner** column —
that one column IS the mechanism, because `CAP_StakeOwner` reads it and so an early user exit is
refused by a guard that already existed, with nothing new to write and nothing to forget.

Both DPOF vacate paths then did:

```pact
(ref-DPOF::C_BulkTransfer patron AQP|SC_NAME owner-ids dpof-id nonces-array true)
```

Sender `AQP|SC_NAME` → recipients `owner-ids`, read from that same column. **For a custodial row
the two are the same account.** The pool was both sender and recipient: the batch never moved,
while `XI_1|VacateOrtoFungibleUnwindBatch` drained the tracker row and unwound the score *around*
it. Position gone, asset still inside the pool, **and no row left to find it by** — the tracker is
how a holding is located at all.

`XI_VacateOrtoFungibleBatch` (full vacate) and `XI_DrainOrtoFungibleBatch` (fast drain). The
`DPDC-T` siblings are unaffected: custody is DPOF-only.

### Why nothing caught it

The only fixture that vacated a `Z|` satellite — `[6.4]` `<<TX-AQP-CL05>>` — staked it on the
**ordinary** path, so `owner-ids` held the staker and the transfer was a real move. The custody
tests (`<<TX-AQP-CL06>>`) exercised the custodial *release*, never a vacate. Two features, each
covered, and the interaction between them covered by neither. **The defect lived exactly in the
gap between two test suites that were both green.**

### The fix, and why the beneficiary is the right destination

`UC_VacateOrtoDestinations owner-ids beneficiary-ids` substitutes the beneficiary wherever the
owner is the pool. That is not merely an available account, it is provably the correct one: a
custodial row can **only** be created by `CCp_StakeSleepingCustodial`, which moves the batch FROM
the staker and records that same staker as beneficiary. The substitution returns the asset to the
account it came from.

It returns the **still-sleeping batch**, not the native counterpart. A vacate may run long before
maturity, when unsleeping is impossible; the holder keeps the asset *and* the remaining lock.
Maturity-gated dissolution stays `CCp_ReleaseSleepingCustodial`'s job.

### How it is now pinned

`[6.4]` `<<TX-AQP-CL05>>` was migrated to the custodial client — which it had to be anyway, since
the ordinary path now refuses a `Z|` leg. Its pre-existing `Z| LP returned got=5.0` assertion now
runs against a custodial row through the real agnostic `CC_FullVacate`, and **fails without the
helper**. One fixture change, two subjects, no new test.

---

## 8.39 The custody rule was keyed on a PREFIX, and the prefix is not where the money is

Caught before shipping, in the fix for §8.38, and it took two corrections to land.

**First cut:** mandatory custody for every `URC_OrtoDpofIsSpecialLeg` — `Z|` **or** `H|`. But
`CCp_ReleaseSpecialCustodial` dissolves through `VST::XE_Unsleep`, which resolves the native
counterpart via `DPOF::UR_Sleeping`. A hibernating batch links through `UR_Hibernation`, carries
`{mint-time, release-date}` instead of `{release-amount, release-date}`, and is dissolved by
`C_Awake` — a different operation with an **80% peak fee decaying to zero at the release date**,
not a mirror. So the rule would have forced hibernating batches down a path with **no exit**:
the ordinary unstake could no longer find a row keyed to the staker, and the custodial release
would refuse forever. Exactly §8.38's failure mode, re-created by its own fix.

**Second cut** scoped it to `Z|`. Still wrong, and wrong in the direction that costs a USER rather
than the protocol. Measuring what a `Z|` leg actually earns:

- `UEV_AddScorePoolAndScore` (`03_AQP.pact:2965`) enforces `score-class == aqp-class`, so every
  score a pool can employ shares the pool's class.
- `XE_ApplyOrtoFungibleStakeDelta` (`02_SCORE.pact`) handles score-class **0 and 2 only**;
  anything else falls through to an `"of-skip"` cumulator of **0.0**.
- `URC_StakeOrtoFungibleDpofMatchesPool` lets aqp-class **1** ADMIT `Z|`/`H|` satellites, and
  aqp-class **2** admit NATIVE DPOF only.

Composed: **a sleeping satellite staked into an aqp-class-1 pool moves, is tracked, and scores
nothing.** Requiring custody there would have locked it for up to twenty-five years in exchange
for weight it provably never receives. The gamble the rule exists to close costs the protocol a
mispriced multiplier; the over-broad rule would have cost a holder their asset.

**Final:** custody follows the MULTIPLIER, not the prefix — mandatory iff the leg is `Z|` **and**
the pool is aqp-class 0, which measurement says is the only place a duration-scaled multiplier is
earned. Forbidden everywhere else, because the only exit from a custodial row is the sleeping one.

Both halves asserted: `[6.4]` `<<TX-AQP-CL06>>` (the earning case must be custodial),
`[6.2.5]` `<<TX-VCT-L01b>>` (a native leg may not be), and `[6.2.17]` `<<TX-RERATE-SKIP>>` — which
pins the zero **positively**, asserting that the ordinary path ACCEPTS a non-earning satellite. A
prefix-keyed rule makes that assertion go red, which is the point of writing it that way.

### The correction this forces to §3 of the sleeping-LP handoff

The same composition makes `XI_1|UpdateScoreDataForSpecialOrtoFungible` **unreachable from the
client surface**: a score-class-2 score can only live on an aqp-class-2 pool, and those refuse
`Z|`/`H|` outright. So `mx-sleeping`/`mx-hibernated` on a class-2 score can never be reached by
any live path.

**That means the "class-2 flat-ceiling gamble" recorded on 2026-10-09 was never live.** The fix
made to `URC_SignedBaseDeltaForSpecialDpofStake` (flat ceiling → per-nonce duration decay) is
correct and harmless, but it was applied to dead code and was reported as closing an open
exploit. It did not. The only live duration multiplier in the system is **class-0 `mx-sleeping`**,
the sleeping-LP leg — which is what `[6.4]` CL05/CL06 exercise and what the ledger, the custody
rule and the signed-floor fix all actually protect.

Recorded because the error was not in the code but in the claim: a function being *correct* was
mistaken for a path being *reachable*, and nothing in the gate distinguishes those.

### One toolchain symptom, unresolved

`VST|C_CreateHibernatingLink` on **OURO**, called from the Stage-2 AQP chain, **kills the `pact`
binary with no Pact-level error and no output** — exit 1, nothing on stdout or stderr after the
preceding `print`. Reproduced twice, with and without a preceding `env-chain-data`. Not chased
further because the hibernating path turned out not to need building; noted because a silent
interpreter death is the one failure mode no assertion can catch, and the next person to touch
hibernation on OURO will hit it.


## 8.40 Special-token satellites were admitted, tracked, and scored NOTHING

**Found 2026-10-10 by measurement, not by a failing test — nothing could fail, because nothing
asserted it.** Three rules composed into a silent dead end and none of them stated it:

- `UEV_AddScorePoolAndScore` (`03_AQP.pact`) enforces `score-class == aqp-class`, so a pool's
  employed scores all share its class.
- `XE_ApplyOrtoFungibleStakeDelta` (`02_SCORE.pact`) handled score-class **0 and 2 only**;
  everything else fell through to an `"of-skip"` cumulator of **0.0**.
- `URC_StakeOrtoFungibleDpofMatchesPool` lets aqp-class **1** ADMIT `Z|`/`H|` satellites, while
  aqp-class **2** admits native DPOF only.

Net: a sleeping or hibernating satellite staked into a class-1 pool **moved, was tracked, and
earned nothing** — and the score-class-2 path that did the weighting was unreachable from any
client, because a class-2 score can only live on a class-2 pool and those refuse special legs.

So `mx-sleeping` and `mx-hibernated` were unreachable except on the class-0 sleeping-LP leg. The
owner's intent — *"special token satelites must behave like the native token plus their designated
multiplier"* — was not implemented, and the "class-2 flat-ceiling gamble" recorded on 2026-10-09
had never been live (see §8.39).

**Fixed by routing on the LEG, not the score class**: a special leg now goes to
`XI_1|UpdateScoreDataForSpecialOrtoFungible` on any class that can hold one, with
`UEV_DpofSpecialStakeScoreContext` (class 1 **or** 2) replacing the class-2-only validator on that
path. The native path keeps the exact check, because a native DPOF can only ever be a class-2
pool's own asset.

**The legitimate zero was never in that branch**, which is why the fix could not break it: an
additive boosting satellite in a true triplet contributes no base by design, and that is enforced
downstream in `URC_SingularUserScoreDeltaFromSignedUserBase` (boost-link and boost-class-link both
non-BAR ⇒ user base 0). Routing through the normal machinery preserves it exactly rather than
re-deriving it.

Pinned by `[6.2.17]` `<<TX-RERATE-SAT>>`, which **replaced a test asserting the opposite.** That
earlier test pinned the zero and said in its own comment that it would go red the day class-1
scoring was wired up. It did — 1000.0 → 1025.0 — which is how the fix was confirmed rather than
assumed. Writing the wart down as an assertion is what made its removal self-announcing.

---

## 8.41 Collapsing two clocks into one re-created the phantom-weight defect

**Introduced and caught inside an hour, 2026-10-10.** While single-sourcing the weighting rule
(owner ruling: hibernation flat, sleeping decaying) I replaced both the stake and the unstake with
one call to `URC_SCR|SleepingLegWeight`. The rule was correctly shared. The **clock** was not
supposed to be:

- a STAKE is priced from the **live** remaining term, the commitment being made now, and
  `XI_SleepStakeRecord` stamps that same figure;
- an UNSTAKE must reverse **the stamp**, because by the time a position comes out its lock has run
  down.

Reading the live clock on the way out gives back less than was credited and strands the difference
on the holder's base permanently — exactly the defect `SCR|T|SleepStake` was created to prevent,
re-created by the refactor that was meant to make it harder to get wrong.

`[6.4]` `<<TX-AQP-CL06>>` failed immediately and quantitatively: a 5.0 batch credited at the 2.0
ceiling reversed at 1.0 and left **exactly 5.0** behind. The number named the bug.

Fixed by threading `(not direction)` as the clock selector, so one rule still serves three callers
while the two times stay distinct. The lesson is narrow and worth keeping: *"share the rule, not
the inputs"* — a shared formula applied to the wrong operand is harder to see than two formulas,
because the duplication it removed was never the risk.

---

## 8.42 Every special token is transfer-restricted from birth, which killed a stated policy rule

**Found 2026-10-10 while gating the custodial beneficiary reassignment.**

The owner's rule for that feature was: *"this changing on custody should be allowed only when the
sleeping token is freely movable."* Implemented literally — refuse whenever
`DPOF::UEV_MoveRoleCheck` finds roles active — and the first fixture refused a sale nobody had
restricted: *"Incompatible Transfer Roles from Alice to Bob."*

The cause is in `VST::XI_CreateSpecialOrtoFungibleLink`:

```pact
(ref-DPOF::C_ToggleTransferRole patron (UR_Konto special-dpof) VST|SC_NAME special-dpof true)
```

**VST grants itself the transfer role on every special token at creation**, because dissolution
moves the batch to `VST|SC_NAME` and the role check would otherwise refuse it. So
`are-transfer-roles-active` is TRUE for every sleeping, vested and hibernating token that has ever
existed. "Does this token have transfer roles" is a question with one answer and no information in
it; as a policy gate it refuses everything, forever.

Worth recording separately because the *general* default is the opposite: `r-transfer` initialises
to `[BAR]` on every token (`06_DPOF.pact`, `05_DPTF.pact`) and the gate checks nothing in that
state — so ordinary tokens are freely movable and the restriction is opt-in. The exception is
exactly the special family, and exactly because of the infrastructure grant.

Resolved with `VST::URC_SpecialLegIssuerRestricted`, which asks whether any role-holder exists
**besides VST's own account**. Every other name got there through `C_ToggleTransferRole*`, which
only the token owner can call — so its presence is the owner's intent and its absence is the
absence of intent. The predicate lives in VST because VST creates the exception: a consumer cannot
be expected to know that one role-holder is an implementation detail of unsleeping.

Both answers are pinned, which is the only way this stays honest: `[6.2.17]`
`<<TX-RERATE-SELL>>` sells a position on a token carrying only the infrastructure grant and
succeeds; `[6.4]` `<<TX-AQP-CL06>>` is refused on a token whose owner added a holder.

**Why the gate exists at all**, since "it's locked anyway" argues the other way: the release pays
the **native** counterpart to whoever is beneficiary at maturity, so a reassignment is a DEFERRED
DELIVERY of the asset — not the sale of a claim. Nothing downstream re-checks it, because the
release moves the native token, whose role list is a different object from the sleeping variant's.

## 8.43 A false RED that named the wrong edit — the gate corrupts itself when run twice

Found 2026-10-10, not by a test but by distrusting a gate failure that looked authoritative.

Two gate runs were in flight at once (my own mistake — one backgrounded, one foreground). The
second reported:

```
DRIFT: OuronetInformational/IGNIS-PRICING/IGNIS-PRICE-SHEET.md -- 2 line(s)
-| `C_Issue` | ... | **>= 1001** | ...   (committed)
+| `C_Issue` | ... | **>= 1000** | ...   (regenerated)
GATE FAILED: a generated pricing artefact does not match its generator.
```

**There was no drift.** `1001` is a string `_pricesync.py --selftest` WRITES ON PURPOSE —

```python
bad = original.replace("| **>= 1000** |", "| **>= 1001** |", 1)
```

— to prove its own checker catches a perturbed published figure, restoring the file in a
`finally`. `_gate.py` runs `--selftest` on every tool that has one, so several gate steps
deliberately mutate tracked files for a few milliseconds each. The other run's `--check` read the
artefact inside that window and faithfully reported what it saw.

### Why this is worse than wasted time

A false GREEN hides a defect. **This false RED told you precisely which wrong edit to make.** The
diff names a published PRICE, labels the perturbed side `(committed)`, and the obvious resolution
— make the artefact agree with the "committed" column — commits `>= 1001` as the price of
`DPOF|C_Issue` and leaves the gate green afterwards. One wrong number in the sheet that feeds the
Chapter-2 documentation, arrived at by doing exactly what the failure asked.

It also inverts the repo's most-repeated lesson. Everywhere else here, a checker that resolves
drift by overwriting it is the hazard — `_pricesync.py`'s own `__main__` carries a comment about
the first cut of that line passing `write=True` under `--check`. This is the mirror image: a
checker that is *correct*, reading a file that a *different* correct checker is mid-way through
corrupting on purpose.

### The fix, and the part of it that is not obvious

`_gate.py` now takes a single-run lock (`_acquire_gate_lock`, keyed by a hash of the checkout path
so two clones do not block each other) immediately **after** the freshness header — not before,
because "no header, no run" must stay true of a refused run too.

The non-obvious half is that **a stale lock is not treated as a lock.** `atexit` releases on every
normal and `sys.exit` path but not on `SIGKILL`, and this very session killed its own shells twice
with a self-matching `pkill -f`. A dead owner is therefore taken over with a warning rather than
obeyed, because a lockfile nobody owns must not wedge the gate permanently — the failure mode of a
naive lock is a tool that refuses to run and cannot explain why. The warning says what the stale
lock implies: a gate killed mid-selftest may have left a generated artefact perturbed, and
`git diff` on the generated files is how you find out. An unreadable or empty lockfile is treated
the same way, for the same reason.

All four paths are proven, not assumed: lone acquire-and-release; a live second run refused by
pid; a dead owner taken over with the warning; an empty lockfile not wedging anything.

### What it does not change

The gate was and is **GREEN at 28,344 assertions** (22,986 positive, 5,358 negative). The verdict
was never in doubt once the run was serialised — which is the one good thing about this class of
bug: the lock makes the failure impossible rather than merely unlikely, because the mutation
window is inherent to testing a checker and cannot be designed away.

## 8.44 Four live entrypoints had no execution spec, and two completeness guards both passed

Found 2026-10-10 by the Scripts pane, on its first real run, against the thing it was built for.

Exercising the new dev-only script endpoint end-to-end meant actually POSTing one of its
regenerators rather than mocking it. `generate-execution-specs.py` returned exit 0 and reported
**one changed file** — and the change was not cosmetic:

```
409 specs -> 413 specs      surface 7e59e59d4c5b7257 -> 37e9979f5a957dd9
+ TS02-C3.AQP-POOL|CC_VacateNonFungible
+ TS02-C3.AQP-POOL|CC_VacateOrtoFungible
+ TS02-C3.AQP-POOL|CC_VacateSemiFungible
+ TS02-C3.AQP-POOL|CC_VacateTrueFungible
```

`Deploy/OURONET-REGISTRY.json` was **clean in git and six days old** (2026-10-04), and already
carried all four. Nobody had re-run the specs generator after the registry was regenerated, so
OuronetUI's ExecutionTooltip had no spec for four live entrypoints — in a component whose entire
stated claim is that *a correct render proves correct wiring*.

### Why both existing guards passed

`src/__tests__/signature-sources-agree.test.ts` already checked completeness, twice:

| case | direction | verdict |
|---|---|---|
| "bundled signatures cover everything the chain offers" | registry → **signatures** | passed, correctly |
| "every execution spec's entrypoint has a signature" | **specs** → signatures | passed, correctly |

Neither can see an entrypoint with a signature and **no spec**. It satisfies the first (the
signature is present) and is absent from the second's *domain* (there is no spec to be orphaned).
The uncovered direction is the diagonal, **registry → specs**, and that is the one that drifted.
Two guards pointing at the same corner is not the same as covering it, and the count of guards is
what made it feel covered.

The staleness was also invisible in the artefact itself. The file recorded `409 specs · 14
skipped` in a header comment and nothing more, so a reader could not tell a legitimate skip from a
missing key, and no test could either.

### The fix

`generate-execution-specs.py` now **exports** its skips as `SPEC_SKIPPED`, key → reason — all 14
are `no ghost for object{…}` / `[[string]]` params the ghost synthesiser cannot build, which is a
real and coherent reason that was previously only a line of stdout. With the skips exported, the
invariant becomes an exact partition rather than a pair of subset checks:

```
registry entrypoints (427) == EXECUTION_SPECS (413) + SPEC_SKIPPED (14)
```

Asserted in **both** directions, because each catches a different failure: an unaccounted
entrypoint means the artefact is stale, and a spec or skip for an entrypoint the registry no
longer offers means it is ahead of the chain — or that a skip has outlived its site, which is the
same stale-excuse pattern `_patronslots.py` was corrected for on 2026-09-26.

Mutation-proven, not assumed: deleting exactly those four rows fails the new case and names all
four with the command to fix them. 1,639 UI tests green afterwards.

### The lesson worth keeping

**A subset check in each direction is not a partition check.** Two assertions that each look like
"nothing is missing" can leave a hole neither can express, and adding a third guard of the same
shape would not have found it — only stating the invariant as an equality did.

Second: the Scripts pane found this because exercising it for real required *running* a
regenerator instead of mocking one. The mocked component tests and the plugin's unit tests were
both green and both correct; neither could have surfaced a stale artefact, because neither
regenerated anything. **The git-diff readout that was added to answer "did it actually do
anything" is what made the drift visible** — "exit 0, one file changed" was the whole finding.

## 8.45 `create-table` on a deployed module needs `acquire-module-admin` — tx 11 failed on chain

Owner-reported 2026-10-10, mid-deploy. `Deploy/PureV6/11_init_create-table.pact` was written as:

```pact
(namespace "ouronet-ns")
(create-table ouronet-ns.AQP-SCORE.SCR|T|SleepStake)
```

and failed with **"Module admin is necessary but has not been acquired"**. The owner fixed it
himself by inserting `(acquire-module-admin AQP-SCORE)` and the transaction landed.

**Why it was not caught by anything.** Creating a table belonging to a module you are not
*inside* is a governed operation. Every other `create-table` in this repository sits in a
first-deploy source, where the module's own governance is already in scope and the call is
implicit — so there was no counter-example anywhere in the tree to pattern-match against, and
the REPL never exercises the case either: it deploys modules from scratch, where the table is
created by the module's own load. The shape only appears when a table is added to an **already
deployed** module, which had never happened before this round.

Both packers strip `create-table` from upgrade sources (correctly — it aborts when the table
exists), so the hand-written init transaction is the one place this can occur, and it is written
by hand precisely because it is rare.

**The rule, stated so the next one is right:** a standalone `create-table` for an existing module
must acquire that module's admin first, and the signer must be the module's **governance** keyset
rather than any admin key.

## 8.46 The multiplier-change gate ABORTS on collection pools instead of answering

Found 2026-10-10 while building the post-deploy transaction that sets every live score's
multipliers to their defaults. Of the 15 scores on chain, **11 abort**
`AQP-POOL::URC_AQP|ScoreMxChangeSafe` with:

```
No value found in table ouronet-ns.DPTF_DPTF|PropertiesTable for key: DHB-...
```

`03_AQP.pact:1206-1207` reads `DPTF::UR_Frozen` / `UR_Sleeping` on the **pool's asset**, which
assumes every pool's asset is a true fungible. The 11 are class-3 (DPSF/SFT) and class-4
(DPNF/NFT) **collection** pools; their asset has no row in `DPTF|PropertiesTable` and the bare
read aborts rather than returning a default.

The correct answer for such a pool is **true** — an asset with no DPTF properties cannot have a
frozen or sleeping DPTF leg — so the fix is a default-read, not new logic.

**Severity is low, and the reason is worth stating** rather than assumed: frozen, sleeping and
hibernating are variants of fungibles and ortofungibles, so a collection score's three multiplier
fields are **never read by anything**. The abort therefore blocks only the writing of values
nothing consults. What it does cost is a client entrypoint that hard-errors with a message naming
neither the score nor the real cause — and anyone reading that message would reasonably conclude
their token registry was corrupt.

It also means the natural request "set the defaults on ALL scores" cannot be satisfied as asked,
and the honest answer is that it should not be: the four scores whose multipliers are live are
the whole correct set.

## 8.47 The defaults the owner chose were never in the code — only in docstrings

Owner-reported 2026-10-10, and he was right while I had twice told him otherwise.

The agreed multiplier defaults are **2.998 frozen / 1.999 sleeping / 1.0 hibernated**, with two
rules: the sleeping interval divides by THREE, and the frozen interval is at least DOUBLE it.
Measured against the shipped code:

| claim | reality before V7 |
|---|---|
| those three are the defaults | **FALSE.** `1.999`/`2.998` appeared ONLY inside `@doc` strings as worked examples. Issuance hard-coded `2.0 / 1.0 / 1.0` for classes 3 and 4, `2.0` frozen for class 2, `1.0` sleeping for class 1 |
| sleeping interval divides by three | **NOT ENFORCED** anywhere |
| frozen interval at least double | enforced, correctly, as `UC_MxOrderingOk` |

So one of three was real. Worse, I had *checked* this once and reported the docstrings back as
if they were the implementation — the function's own documentation says *"1.999 forces >= 2.998"*,
which is a true statement about the RULE and says nothing about what issuance passes.

**A default with no named constant cannot be verified.** There was no symbol to grep, no artefact
to diff, and the only place the numbers appeared was prose that was itself correct. Every
mechanism this repo uses to catch drift — `_pricesync`, `_figuresync`, `_chapterfigures` — works
by comparing a generated figure to a stated one. A value that exists in exactly one place, as
prose, is outside all of them.

Fixed by naming them (`CT_MX_*_DEFAULT`) and using them at every issuance site, plus
`UC_MxSleepIntervalOk` for the missing rule.

### The bug the fix caused, which is the more useful half

Changing the defaults broke **eight REPL suites** with `require-capability: not granted`. The
cause: `SCR|XI>ISSUE-SCORE` is **granted** by a defcap and **required** inside `XI_Issue`, and the
nine-value tuple is written out at BOTH ends. I updated the five grants and not the five calls, so
the capability was granted with `(2.998, 1.999, 1.0)` and required with `(2.0, 1.0, 1.0)`.

That is DEFECT-LEDGER 8.41 again — *"share the rule, not the inputs"* — in its other form: here
the two sites share no code at all, they restate the same tuple, and Pact's capability equality is
what notices. It failed loudly and immediately, which is the one mercy: a capability tuple
mismatch cannot be silent, unlike the phantom-weight case that needed a test to find.

**`BOOT|MX_FROZEN` / `BOOT|MX_SLEEPING` were the actual origin of the wrong numbers on mainnet.**
Both were `2.0`, and `AQP-BOOT` Step 6 minted the only three LP scores the chain has — Bronze,
Silver and Golden SnakePower all carry `2.0 / 2.0` because of those two lines. The pair is now
illegal on *both* rules, so the constants had to move or boot itself would abort. Finding them
answered a question nobody had asked: not "what should the defaults be" but "where did the live
values come from".

### What the round could NOT fix, and why that is correct

A multiplier change still cannot be applied to a score with a frozen or sleeping position; the
re-rate sweep exists but the gate stays. Nothing in V7 relaxes it.

## 8.48 A `try` whose fallback is a well-formed object is indistinguishable from success

Owner-reported 2026-10-10, right after the first real sleeping batch existed: the UI showed
**"No Existing Supply · 1 batch"** over 10,000 freshly slept LP, in two different views.

Chain had everything. `DPOF::UR_Supply` on the sleeping id returned `10000`, `UR_Name` returned
`Sleeping^W|SilverStoa^Ouroboros^WrappedStoa`, and the account held nonce 1. The UI was not
failing to find the data; it was being handed a dead row.

### The defect

`O-UI-NINE::URC_LpValuation` built its display name with

```pact
,"t1" : (ref-DPTF::UR_Name sleeping-id)
```

A sleeping LP is an **ORTOFUNGIBLE**. It has no row in `DPTF|PropertiesTable`, so that read did
not return a default — it **aborted the whole valuation**. Every other field in the same function
already used `ref-DPOF`, and the sibling `URC_TokenValuation` reads the name correctly one
hundred lines earlier. A lone copy-paste divergence, one word wide.

### Why nobody saw it for as long as the feature existed

The only caller wraps it:

```pact
(try (UDC_ZeroValuation) (URC_LpValuation account swpair sleeping-id))
```

and `UDC_ZeroValuation` is a **complete object with every key the live valuation returns** —
`entry-ok false`, `t1 "--"`, supplies `0.0`. That is exactly, byte for byte, the correct answer
for a pool with no sleeping counterpart. So the abort degraded into the legitimate "nothing here"
row, and while no sleeping batch existed anywhere on chain the two were **indistinguishable by
construction**. The feature looked correct for as long as it was unused.

What finally exposed it is the shape of the broken row: `wallet-nonces` and `wallet-nonces-no`
are built OUTSIDE the `try` and were right, so the UI printed "1 batch" next to a supply of zero.
A row that contradicts itself is the only evidence this failure mode can produce.

### The lesson, which is NOT "don't use try"

`try` with a `false` fallback is self-announcing: the caller must branch, and the branch is
visible. **`try` with a well-formed object fallback is a silent substitution** — the consumer
indexes the same keys, gets plausible values, and cannot tell. The guard's own docstring says the
fallback exists so "a consumer indexing the merged entry cannot hit a key-not-found", which is a
real goal and is exactly what makes it undetectable.

Second instance of a bad `try` in the same week, and the pair is instructive because the failures
are opposite. In the UI (8.48's sibling, `swp-pairs-proto.tsx`) `try` wrapped a `select`, which
Pact refuses under restricted purity, so the guard MANUFACTURED a failure out of the success
path. Here the guard SWALLOWED a real failure into a plausible success. Same keyword, inverted
damage, and in both cases the comment above it asserted it was load-bearing.

**What would have caught it:** an assertion that a pool with a KNOWN sleeping counterpart returns
`entry-ok true`. The existing coverage only ever exercised the absent case, where the dead row is
the right answer — so every test was green against a function that could not succeed.

Fixed in `Deploy/PostV7/01_o-ui-nine.pact`. Safe standalone: `_dotpin.py` reports no module
dot-calls O-UI-NINE, it owns no tables, and the signatures are unchanged so the deployed
`OUiNineV2` interface is still satisfied.

## 8.49 Two buttons over one guard disagreed about that guard's precondition

Owner-reported 2026-10-10, from the nonce view of the first real sleeping batch: the Merge button
starts disabled on a single nonce — correct — and then **enables**, once the chain's button
reader answers.

`O-UI-NINE::URC_06|Buttons`:

```pact
,"merge"   : (fold (and) true [(not iz-empty)  iz-sleeping])      ;; >= 1  -- WRONG
,"slumber" : (fold (and) true [(not iz-single) iz-hibernated])    ;; >= 2  -- right
```

`iz-empty` is `length = 0`; `iz-single` is `length = 1`. Merging one nonce is refused on chain —
`VST|C>MERGE` calls `UEV_NoncesForMerging`, which is `(enforce (>= l 2) "Merging requires at
least 2 nonces")`. Measured on mainnet, all three answers:

```
INFO_VST|Merge      "…" [1]  -> OK, 110.24 IGNIS, "Succesfully merged … Nonces [1]"
TS01-C2.VST|C_Merge "…" [1]  -> ERR  Merging requires at least 2 nonces
VST.UEV_NoncesForMerging [1] -> ERR  Merging requires at least 2 nonces
```

**`slumber` is the proof this was a slip rather than a reading of the rule.** It is merge's
hibernating twin, `VST|C>SLUMBER` calls the *same* `UEV_NoncesForMerging`, and it already said
`not iz-single`. One guard, two consumers, two different ideas of what it requires — and the
right answer was already written one line below the wrong one.

### What the user would have hit

Nothing unsafe: the chain refuses it. But the path to that refusal is as misleading as it could
be. The button enables, the modal opens, and `INFO_VST|Merge` quotes **110.24 IGNIS** and prints
*"Succesfully merged … Nonces [1]"* — because an `INFO_` reader is a COST PREVIEW and does not
run the operation's capability guards. The user signs on the strength of a success sentence and
the transaction fails.

That is the general hazard worth naming: **an `INFO_` preview's prose is not a validation.** It
reports what the operation would cost and what it would say, computed from the arguments, with no
guard in the path. Anywhere a button's enablement and a preview's optimism both come from
somewhere other than the guard, the guard is the only thing that disagrees — at signing time.

### Why no UI change

OuronetUI holds no local merge rule; `TokenActionBar` is a catalogue and enablement comes
entirely from `URC_06|Buttons`. The chain is the authority on what is callable, which is the
right design — the defect was in the chain's answer, so the one-word fix is the whole fix.

Shipped in `Deploy/PostV7/01_o-ui-nine.pact` alongside the DPOF/DPTF name fix (8.48).

## 8.50 Custody retired for a maturity lock — the asset was never the thing that needed holding

Owner ruling, 2026-10-11, closing the gap §8.47's handoff had deferred: *"we switch back to the
original mode, where i am the owner of the staked batch, while specifying a beneficiary ... we
simply disallow unstaking until the sleeping period expired, while allowing switching directly
for the beneficiary while the batch is staked... the same thing must exist for every staked nft
and sft as well."*

### What changed, and why it is smaller than it looks

The PureV6 custody mechanism closed a real hole — *"the tracker names the staker as owner, so
they may unstake in the very next block and keep the batch... a 25-year rate for one block of
real lock-up"* — by making the **pool** the tracker owner, so `CAP_StakeOwner` refused the staker
for free. That fix came with a cost nobody had named until now: the tracker's owner column was
doing two jobs — *holding the asset to term* and *deciding who may ever touch the position again*
— and welding the second to the first meant redirecting earnings required redirecting the asset.

`FVT|C>ORTO-FUNGIBLE-STAKE-FLOW`'s two custody enforces are replaced by one `all-matured` check
on **both directions**: a sleeping leg that earns a duration multiplier may not unstake before
`URC_SCR|LiveRemainingTerm <= 0` for every nonce in the call. The staker stays the tracker owner
throughout. The hole is closed at the point that actually needs closing — the early exit — rather
than by relocating ownership.

### Why this needed no transfer-asset safety net, verified rather than assumed

`XI_OrtoStakePhases`'s own docstring settled it before a line of new code was written: *"the
batch moves from the USER while the tracker records `AQP|SC_NAME` as its owner. That single
split IS the custody mechanism."* The asset leaves the staker on the **ordinary** path too —
`transfer-sender` is the staker in both the old and new model — so a staker reassigning the
beneficiary was never at risk of losing possession of something they no longer held. Custody was
never about possession; it was one column, and removing it from the owner's identity costs
nothing in asset safety.

### The consequence that resolves §8.47's open question

The old `FVT|C>REASSIGN-CUSTODIAL-BENEFICIARY` required `DPOF::UEV_MoveRoleCheck` because its
release paid the native counterpart to **whoever was beneficiary at maturity** — a deferred
delivery of the asset, and the gate existed to stop reassignment becoming a way to move a
restricted token to someone the issuer excluded. Under the new model `XE_OrtoFungibleTransfer`
always returns the asset to `transfer-sender`, fixed to the real owner on every ordinary unstake
**regardless of who the beneficiary was**. Reassignment therefore carries no claim on the token
at all, and the new `FVT|C>REASSIGN-ORTO-BENEFICIARY` drops the transfer-role check entirely —
not a relaxation, a consequence of the asset no longer being in motion. Proven as a positive
assertion in `[6.4]` `<<TX-AQP-CL06>>`: reassignment now **succeeds** on a token whose owner
restricted transfers, where it used to be refused.

### Generalized to collectables, by extraction not duplication

`CC_CollectableStakeFlow`'s body was extracted into `XI_CollectableStakePhases`, mirroring
`XI_OrtoStakePhases` parameter-for-parameter (`tracker-owner` vs `transfer-sender`, `move-asset`).
`CCp_ReassignCollectableStakeBeneficiary` runs it twice with the asset pinned, exactly as the
orto version does. The extraction broke `_executorenforced.py`'s static trace the same way the
orto extraction had (StoicSyntax §2.2 requires the broken proof route to be re-stated in the
`@doc`, registered in the tool) — expected, and fixed the same way, not a new defect.

### What a re-rate costs, now stated as policy rather than discovered as a side effect

Reassignment still re-rates the incoming beneficiary to the term remaining **now** — the stake
run re-stamps `SCR|T|SleepStake`, exactly as it did under the old sale semantics. Under the new
model this is a **documented trade-off of code reuse**, not an arbitrage guard: a bespoke
weight-preserving mover was considered and rejected for this round specifically because it would
have needed new score arithmetic with no proven path through the suite, on a round already
carrying a material model change. The owner may ask for the weight-preserving version later;
until then every reassignment — selling a position or merely redirecting a friend's earnings —
rebases to the current remaining term, and that is now written down rather than implicit.

### What is deliberately NOT done this round

`CCp_StakeSpecialCustodial` / `CCp_ReleaseSpecialCustodial` are unchanged in body and now
**unreachable** — the stake-flow guard refuses the custodial path unconditionally, so neither can
ever run again. Left in place rather than removed: deleting a deployed Talos entrypoint is a
bigger, slower change than this round needed, and the chain holds **zero** custodial positions to
migrate, confirmed (`URH_AQP|DpofStakesByOwner GOV|AQP|SC_NAME -> []`) before any code was
touched. `UC_VacateOrtoDestinations`'s custodial-redirect branch (§8.38/8.39) is now dead code by
the same mechanism — the fix stays correct, the path it defends is simply unreachable.

## 8.51 Frozen LP had zero actions, and staking was never chain-gated for the nonce view

Found/closed together, 2026-10-11, while wiring the owner's "reuse the Remove-Liquidity view"
design for staking all three LP variants.

**`"frozen-lp": []`, with the comment "frozen LP is permanently locked".** True of transfer and
unfreeze — there is no unfreeze path in the tree, `C_RepurposeFrozen` is an admin migration, not
a user one — and false of staking, which `stakeableTf`'s own query already proves by including
the frozen leg as a first-class candidate (`[asset, "F|"+asset]`). The comment generalised a
true fact about two operations into a false fact about all of them, and nothing had exercised the
gap because the frozen row had never offered any action to probe.

**`URC_06|Buttons` had no `"stake"` flag.** Every other nonce action in the sleeping-LP view —
Unsleep, Merge — answers to this one chain-side reader; staking would have had to be enabled by
local guesswork (selection non-empty) had it been wired without this. Added
`"stake": (not iz-empty)`, mirroring `transfer`, the only existing flag with no leg-kind
precondition — `CC_StakeOrtoFungible` accepts native, sleeping or hibernating legs alike.

Fixed together: `frozen-lp` now offers `["stake"]`; native LP's action list carries `"stake"`
too; both route to `STAKE_TRUE_FUNGIBLE` keyed on `actionTokenId` (whichever row was clicked,
not hardcoded to the native id the way Freeze/Sleep are, since those genuinely only ever
apply to the native leg). Sleeping LP's stake lives inside the nonce view, gated by the new
chain flag, exactly like Unsleep and Merge.

Shipped as `Deploy/PostV8/01_o-ui-nine.pact`. Pinned by 5 new tests in `token-op-specs.test.ts`,
mutation-proven: reverting `frozen-lp` to `[]` fails the suite.

## 8.52 The swpair/pool-id confusion recurred in the one call site the first fix didn't audit

Found 2026-10-11, reported live against a 10,000-unit frozen LP stake attempt:
`No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: W|SSTOA-8N...`.

`RemoveLiquidityTab`'s own `poolId` prop has ALWAYS been a SWPAIR — every read inside it
(`getLPEntries`, `URCv_04|LpEntry`, `SWP.UR_TokenLP`) is keyed on one, because the component
originates on the SWP-Pairs page where the route param is a swpair. This was discovered and
fixed once already this session: `PoolsTab.tsx` (which mounts the SAME component from the AQP
Pools screen, where the native id IS a real AQP pool-id) was wired with a reverse lookup
(`useLpSwpair`) to resolve the swpair BEFORE mounting the console, closing a "reads return
nothing" bug.

**What that fix did not do: check every site INSIDE `RemoveLiquidityTab` that also needed the
OTHER direction.** Two call sites — the `STAKE_TRUE_FUNGIBLE` modal's `poolId` prop and the
`SleepingLpNonceView` mount's `poolId` prop (which forwards into `STAKE_ORTO_FUNGIBLE`) — were
wired when the Stake feature was first built, BEFORE the swpair/pool-id split had been named at
all, and both used `RemoveLiquidityTab`'s own `poolId` (the swpair) directly.
`CC_StakeTrueFungible` / `CC_StakeOrtoFungible` take a REAL AQP pool-id as their `pool-id`
argument, not a swpair — a different id space the `AQP|T|Pool` table does not key on, so
passing one through does not degrade gracefully the way a stale read would; it aborts the
execution outright.

**No reader existed to go asset-id -> pool-id.** `AQP|Schema` only stores the forward direction
(`UR_AQP|PoolAssetId`, pool-id -> asset-id). Added `URH_14|PoolForAsset` to `O-UI-FOURTEEN`
(module-only, interface `OUiFourteenV1` unchanged) — scans `URH_AQP|AllPoolIds` once, filters by
`UR_AQP|PoolAssetId == asset-id`, returns the match or BAR. Resolved from the NATIVE asset-id
covers the frozen leg too, since `URC_StakeTrueFungibleDptfMatchesPool` strips a leading `F|`
before comparing against the pool's own (always-unprefixed) stored asset-id — confirmed by
reading that function rather than assumed.

On the UI side: `usePoolForAsset` (mirrors `useLpSwpair`'s shape, opposite direction) resolves
`aqpPoolId` from `nativeFmt?.tokenId`, and both call sites now use it instead of `poolId`. The
Stake action itself is now gated on `aqpPoolId` being resolved (`nativeActions`/`frozen-lp`'s
action list, and the modal's own mount condition) rather than offering a button that cannot
execute — most swpairs wrap no AQP pool at all, and BAR is that genuine answer, not a loading
state.

**The lesson, stated plainly:** fixing the swpair/pool-id confusion where it was REPORTED is not
the same as fixing every place the same two variables were conflated. The audit after the first
fix should have grepped every `poolId` reference inside the one component that carries both
meanings, not just the specific reads the report pointed at.

Shipped as `Deploy/PostV8/02_o-ui-fourteen.pact` (standalone, no dot-callers, no tables, no
interface change — same shape as `01_o-ui-nine.pact` beside it). Pinned by 4 new tests in
`token-op-specs.test.ts`, mutation-proven: reverting either `poolId={aqpPoolId}` /
`poolId={aqpPoolId ?? ""}` back to `poolId={poolId}` fails the suite.

## 8.53 A frozen leg's id was assumed to be "F|" + the native id — it never is

Reported live, 2026-10-11, immediately after §8.52's pool-id fix deployed and unblocked testing:
staking a real frozen LP (`F|W|SSTOA-OURO-WSTOA|LP-_MYr9VcKUkBx`, 1250 units) was refused with
`Invalid dptf-id: leg does not match pool canonical asset`, while staking the native leg of the
SAME pool worked.

**The frozen counterpart is a SEPARATELY MINTED token, not the native id with "F|" glued on.**
`VST::XI_CreateSpecialTrueFungibleLink` -> `DPTF::XB_IssueFree` -> `XIv_Issue`'s `UDC_Makeid`
builds every DPTF id as `ticker + "-" + take(12, prev-block-hash)` — a fresh,
block-hash-derived suffix, independent of whatever suffix the native token got at ITS own
mint. Live proof: native `...LP-6D_MJJXmhuz3`, frozen `F|...LP-_MYr9VcKUkBx` — different
suffixes, confirmed by reading the id construction path rather than inferred from the symptom.

**Two call sites assumed the opposite**, both computing a "native id" by stripping the `F|`
prefix off a frozen id and comparing the remainder directly:

- `AQP-POOL::URC_StakeTrueFungibleDptfMatchesPool` (`03_AQP.pact`) — the direct cause of the
  reported refusal, reached from `FVT|C>ORTO-FUNGIBLE-STAKE-FLOW`'s TF leg.
- `AQP-SCORE::URC_StakeLpTokenToNativeLpDptf` (`02_SCORE.pact`) — the *next* blocker on the
  same path, reached via `UEV_LpStakeScoreContext` for weighting. Masked by the first bug while
  it stood; would have refused the same stake with a different message once that one was fixed.

Neither could ever have matched a REAL frozen leg for any pool — this was not specific to this
one LP, this session, or this pool.

**The fix is a real lookup, not string surgery.** `frozen-link` is written BIDIRECTIONALLY by
`DPTF::XE_UpdateSpecialTrueFungible` (`XI_UpdateFrozen` runs once in each direction), so
`DPTF::UR_Frozen` reverses in BOTH directions: given the native id it returns the frozen id,
and given the frozen id it returns the native parent back — the exact mechanism
`URCv_CoreDptf` (`01_ANK.pact`) already relied on for the reverse direction, found by reading
it as a style reference rather than re-deriving the same answer twice. Both fixed functions now
call `DPTF::UR_Frozen` instead of `drop 2 dptf-id`.

**A related instance was found while fixing this one, first flagged as a known gap, then
found to be the SAME fix all along.** `URC_StakeLpTokenToNativeLpDptf` also prefix-strips `Z|`
(sleeping) ids, on the identical false assumption — a sleeping DPOF's id is independently
minted too (confirmed: native `...LP-6D_MJJXmhuz3` vs sleeping `Z|...LP-jGB01kZvL4bh`, different
suffixes). The first pass here reported "no existing reverse resolver for this direction" and
left it unfixed — **wrong**, and found wrong fast: staking the sleeping leg of the SAME pool was
reported live immediately after, aborting one call later with a different message (`No value
found in table ... SWP|LP for key: Z|...`). The reverse resolver exists; it was missed because
it hides behind a name collision. `DPTF::UR_Sleeping` (native → sleeping, the one checked first)
really is one-way. But `DPOF::UR_Sleeping` — a **different function of the identical name, on a
different module** — is written the other way: `DPTF::XE_UpdateSleeping` sets the native row's
forward pointer, and `DPOF::XI_UpdateSleeping` separately sets the DPOF's OWN row with the
reverse pointer, in the same transaction. `URC_StakeOrtoFungibleDpofMatchesPool` (`03_AQP.pact`,
the admission check for an ordinary sleeping stake) already reads exactly this link to resolve a
`Z|` leg back to its pool's native asset — it was sitting in the same file as the broken
function, doing the correct thing, the whole time. Both branches of
`URC_StakeLpTokenToNativeLpDptf` now resolve via a real link: `F|` through `DPTF::UR_Frozen`,
`Z|` through `DPOF::UR_Sleeping`.

**The lesson, on top of §8.52's own:** "no resolver exists" is a claim about the SEARCH, not
necessarily the codebase — a same-named function on the sibling module (DPOF vs DPTF) was one
`grep -rn "defun UR_Sleeping"` away and was not checked before the first pass declared the gap
real. Checking a same-prefix sibling for a DIFFERENT-direction version of a lookup should be
routine before concluding a lookup does not exist.

**Why no REPL test caught either leg across 28,370 prior assertions:** none staked a REAL frozen
or sleeping leg. Every existing `CC_StakeTrueFungible`/`CC_StakeOrtoFungible` test used a native
class-1/2 asset; `modules/AQP-LP.repl`'s own earlier note records that until this round, no
chain in the suite carried both an SWP LP pair AND an AQP score together, let alone a genuinely
frozen or sleeping one. **And the obvious regression test would have passed on the OLD buggy
code too, in-sandbox**: this whole REPL pipeline sets `prev-block-hash` ONCE, to a literal
constant every Stage file opens with, and never varies it — so minting a special leg within a
single REPL session gives it the SAME suffix as whatever else was minted in that block, making
the buggy `"F|"/"Z|" + native-id` guess accidentally correct in test, the opposite of what
happens across real, differently-hashed mainnet blocks. The test (`AQPLP-G4` in
`modules/AQP-LP.repl`) explicitly varies `prev-block-hash` via `env-chain-data` around EACH
special-leg mint (a different block for the freeze, a third different block for the sleep) and
restores it immediately after each — `[6.2.17]_AQP-RERATE.repl` loads right behind this
transaction and depends on the untouched suite-wide value. Mutation-proven for both legs
independently: reverting either branch to its old `drop 2` form fails its own assertions and
leaves the other leg's passing.

Needs a deploy round: `AQP-POOL` and `AQP-SCORE` both own tables with live dot-callers
(`python3 REPL/tools/_dotpin.py --upgrade AQP-POOL/AQP-SCORE`), so `RPS`, `AQP-VCT`,
`AQP-INFO` and `AQP-BOOT` all have to re-pin in the same round or abort with "hash not
blessed" on their next call in. Packaged as `Deploy/PureV9` (see its own README for the
6-transaction order) — not yet sent; the owner gates every chain deploy explicitly.


---

## 8.54 A figure sweep overwrote a source-quoted number, in the two pages that quoted it

Found 2026-12-01, while resyncing the three cross-cutting figures `_docsfigures.py` tracks after
the VESTA-forge round moved them (`142,724 -> 143,317` lines, `10,003 -> 10,044` `defun`,
`1,068 -> 1,071` `defcap`).

Two documentation pages read:

> **The 50% slippage ceiling once lived only in the constructor** … A forged **10,003%** drove the
> floor to −98,990

`10,003` was the `defun` count. The real figure is in `19_SWPU.pact`'s own `@doc`:

> MEASURED at `RedTeam/[RT-H]_InputDomain.repl <<RT-H-002>>`: a forged **9999%** drives
> `UC_SlippageMinMax`'s floor to **-98990.0**

and the arithmetic settles it: `100 − 9999 = −9899`, times ten is `−98,990`. `10,003` produces
`−9,903`, which is not the number printed two words later **in the same sentence**.

So an earlier blanket replace of the then-current `defun` count across
`OuronetDocumentation/` hit `30-modules/31-swpu.md:119` and `25-defi/02-swap-pools.md:151`,
replacing a **red-team measurement quoted from source** with an unrelated inventory count. Both
repaired to `9999`.

**What makes this worth a ledger entry is that nothing could have caught it.** `_docsfigures.py`
checks that each tracked figure *appears* in prose; it has no opinion on a number that appears
and should not. `_docslinks.py` resolves references, not values. The corrupted sentence stayed
syntactically perfect, kept its own contradicting evidence beside it, and read as a checked
figure precisely *because* the number was one the gate checks elsewhere — the same hazard
`03-how-these-figures-were-obtained.md` already records about `defcap` drifting three times on
one line: *"an unchecked number sitting beside checked ones reads as though it were checked too,
and nothing contradicts it."* Here it is the inverse and worse: a **checked** number in a place
it does not belong.

`REPL/tools/fixround.py`'s docstring had already written the lesson down —

> Replacing only within the row that carries the label keeps the edit off every other figure in
> the file — a blanket replace across this report is how a figure that existed to CHECK another
> one got destroyed earlier in this work.

— and the rule was applied to `REPL-ROUND-REPORT.md`, the file where it was learned, while the
same blanket operation went on being run across the documentation tree. **A lesson scoped to the
file that taught it is not a lesson.**

The sweep that found this was done per-site: every occurrence of all three figures listed and
reviewed, the two `%`-suffixed ones repaired rather than updated, and `BUILD-PLAN.md` /
`MAINTAINING.md`'s *"coincidentally close to the unrelated 10,003 `defun` count"* carried forward
so the parenthetical stays true. **A figure immediately followed by `%` is never a tree
inventory**, which is the one mechanical rule that would have stopped this and is the obvious
guard to add to any future figure sweep.


---

## 8.55 Five reads of a column newer than the rows — the round that would have halted the reward surface

Found 2026-12-01 while deriving `Deploy/PureV52`, by `_newcolumnsafety.py`, and only after
`--probe`: the ledger is probe-written, so it **did not yet know the five columns were new** and
the gate had been reporting `new columns: clean` on stale evidence.

`FVT|RPS|Global` gains `epoch` / `below-dptf-id` / `above-dptf-id`; `FVT|RPS|User` gains
`last-epoch` / `raw-portion`. Pre-existing rows carry none of them, and a bound or `at`-ed absent
**column** aborts — `with-default-read` defaults an absent ROW, and `try` does not catch it
either (all three idioms measured, §8.x / `REPL/modules/S1-UNCLAIMED.repl`).

The full-row readers were guarded. **Five per-field readers were not**:

```
UR_FVT-RG|Epoch        (at "epoch"          (UR_FVT-RG|RpsGlobal ...))
UR_FVT-RG|BelowDptfId  (at "below-dptf-id"  (UR_FVT-RG|RpsGlobal ...))
UR_FVT-RG|AboveDptfId  (at "above-dptf-id"  (UR_FVT-RG|RpsGlobal ...))
UR_FVT-RU|LastEpoch    (at "last-epoch"     (UR_FVT-RU|RpsUser  ...))
UR_FVT-RU|RawPortion   (at "raw-portion"    (UR_FVT-RU|RpsUser  ...))
```

**They were safe, and safe for the wrong reason.** `UR_FVT-RG|RpsGlobal` and `UR_FVT-RU|RpsUser`
REBUILD the row through a `UDC_` constructor with `contains` guards on exactly these fields, so
the object the per-field readers index always carries them. That is safety borrowed from another
function's implementation — and rebuilding seventeen fields to read one is precisely what a later
hand optimises away. The moment either producer returns the raw row, all five start aborting.

`UR_FVT-RG|Epoch` is the one that would have hurt: **`AQP-FVT`'s collect calls it on every lane**,
all eleven live ones included.

Fixed in place — each reader now carries its own `contains` guard, or routes through the
object-taking helper that has one. The guards are runtime no-ops today; they are what makes that
refactor safe rather than fatal.

**Why nothing else could have caught it.** No REPL can: the harness builds tables fresh from the
current schema, so every row has every field, and `Z.repl` / the two dominance E2E suites / the
forge suite were all green throughout at 1,177 / 429 / 644 / 87 assertions. `_livemodules.py
--diff` reports the readers as changed but has no notion of column age. The design note in the
handoff said *"defensive `contains` reads ⇒ no backfill needed"*, which was true of the readers
its author had looked at.

### A sixth finding was a FALSE POSITIVE, and fixing it was still the right move

`AQP-DOM`'s `UR_Epoch` bound `epoch` from `DOM|T|Epoch` — a table created by this very round, so
it cannot have rows that predate any field. The tool ledgers new columns by field **name** with
the schema stripped (`fields = {v["field"] for v in cols.values()}`), so `DOM|Epoch.epoch` was
flagged against `FVT|RPS|Global.epoch`.

Resolved by **not binding it**, rather than by a waiver: `UR_Epoch`'s four key fields are built
into the row key by `UCk_Epoch`, so reading them back asked the table to confirm the question it
had just been asked. The function got shorter and clearer.

**The alternative was worse than it looks.** The tool has no exemption registry, deliberately —
its own comment says *"a known false positive in a fatal gate check … is how a check gets switched
off"*, which is why it RECOGNISES the `{}`-projection idiom instead of exempting `UR_Blessing`.
Teaching it schema-awareness via the `deftable` mapping was considered and rejected: a function
that reaches a row through a HELPER would then be skipped, which weakens the check in exactly the
direction that matters.

The residual imprecision is real and unfixed: **any two schemas sharing a field name will produce
this false positive**, and in a tree where `fvt-id`, `dptf-id` and `epoch` are everywhere that is
guaranteed to recur. The ledger key is already schema-qualified, so the information needed is
present and thrown away one line later.


---

## 8.56 `\u` is not a Pact escape — and `grep -c FAILURE` said the suite was fine

2026-12-01. A `@doc` in `03_DSP+.pact` was given `` `(+ \"Σ\" (drop 1 DSP1))` `` to name the
Dispenser's smart twin by its glyph. Pact rejects it:

```
Deploy/PureV52/10_deploy.pact:2609:9: Lexical Error: String literal parsing error:
  Invalid escape sequence
```

**The module did not compile, and the suite reported no failures.** `pact modules/VESTA-FORGE.repl`
was run immediately after the edit and `grep -c FAILURE` returned **0** — because the load aborted
at the module and no assertion ever ran. The edit was recorded as verified on that basis and three
more verification steps were built on top of it before `_livesandbox.py --round` refused the round
and named the line.

**This is the exact trap this very round had already written down**, in
`HOW-DEPLOY-ROUNDS-WORK.md` checklist item 8 and again in the round's own handoff:

> *"The failure signature is what matters, because it does not look like a failure: the two broken
> suites reported BROKEN with a failure count of ZERO. A load-time abort is not an assertion
> failure. `BROKEN` is the column that decides; the fail count is not."*

Having written that paragraph did not stop the same reading. **The cheap fix is not vigilance, it
is a second number**: every suite check in this session now reports `asserts=N FAILUREs=M` and the
last line of the run. `asserts=0` is the signal; `FAILUREs=0` alone is compatible with a file that
never executed. The same shape appeared twice more the same day as `0 FAILUREs / 0 asserts` from a
failed `cd`, which is how the habit got adopted.

Two corollaries worth keeping:

- **`\u` escapes do not exist in Pact string literals**, and this is the second time it cost
  something today — the first was `Ѱ` in a REPL file, which at least failed loudly at the
  file being edited. Inside a module `@doc` the failure surfaces in the EMITTED DEPLOY FILE, three
  artefacts downstream, with a line number that is not the one you edited. Write glyphs as prose
  or as the `(at 0 ["Ѻ…"])` literal form the codebase already uses.
- **`pkill -f` killed the shell. Again.** CLAUDE.md records this from two prior incidents
  ("Stopped using `pkill`"), and `pkill -f "_gate.py"` was still reached for, exit 144, twice in
  two minutes — once as `pkill`, once as a `kill` loop over `pgrep` output, which is the same
  thing wearing a different shape because the pattern matches the shell's own lineage. To stop a
  background gate, do not: let it finish and discard its log. A written-down rule that names only
  the tool and not the shape is one `pgrep | kill` away from being useless.


---

## 8.57 A new module's IMC registration lived in a one-shot bootstrap that had already run

Found 2026-12-01, by the owner asking *"we created a new module AQP-DOM — is IMC properly wired
for it?"*. It was not, and nothing in the repo could have said so.

`AQP-DOM::XE_WriteEpoch` is the sole writer of the dominance epoch history and opens with
`P|UEV_IMC`. That maps the caller's guard over AQP-DOM's imported-policy list, which **defaults to
AQP-DOM's own `SECURE` guard alone** (`P|UR_IMP`'s `with-default-read`). RPS holds *RPS's*
`SECURE`. So on a fresh AQP-DOM the call is refused.

RPS's `P|A_Define` *does* carry the registration — `(ref-P|DOM::P|A_AddIMP dg)`, emitted at
`Deploy/PureV52/04_deploy.pact:479`. **A `defun` is not a call.** The only thing in the tree that
calls it is `AQP-BOOT::C_Step0_WireImcAndGovernor` — a one-shot bootstrap that ran on mainnet long
before AQP-DOM existed, when RPS's `P|A_Define` had no DOM line in it. Nothing re-runs Step 0.

**The failure would have been maximally delayed.** The round deploys clean. The lanes are added
clean. `C_AddRewardLink` never touches AQP-DOM. The abort arrives at the **first Primal VESTA
inject**, as a policy error naming a module nobody edited that day.

### Why no check could see it, and this is the transferable part

The REPL is green **because it replays Step 0 from scratch on every run**, so the guard is always
present — measured: `AQP-DOM.P|UR_IMP` returns 2 entries after `deploy-stage02`. A FROM-SCRATCH
chain wires this correctly and an UPGRADED chain does not, and **the gate builds from scratch.**
This is structurally the same blind spot `_livetables.py`'s own docstring records for suppressed
`create-table`s:

> *"Every REPL fixture loads modules in GENESIS mode, where every create-table runs; the deploy
> round runs in UPGRADE mode, where none of them does … Nothing compared the two worlds."*

`_livetables.py` closed that for tables. **Nobody closed it for IMC registrations**, and the shape
is identical: a one-time wiring step whose replay the REPL performs for free and the chain does
not. `_impdiff.py` exists and answers it — `--live SNAP` reports what is MISSING — but it is **not
in the gate** (it needs a chain snapshot) and nothing in the round-building procedure says to run
it. `HOW-DEPLOY-ROUNDS-WORK.md`'s checklist has ten items and none is "run `_impdiff.py`".

### The repair, and the test that keeps it

`Deploy/PureV52/11_MANUAL_register-aqp-dom-imc.pact` — one form, the delta rather than a whole
`P|A_Define` replay, per `Deploy/2_Init/02_init.pact`'s own rule.

`REPL/modules/VESTA-FORGE-ARMING.repl` `<<ARM-16>>`..`<<ARM-20>>` makes it load-bearing rather
than remembered: it asserts the guard is present, **removes** it, asserts `XE_WriteEpoch` is then
refused, restores it, and asserts that re-adding does not duplicate — which is what makes
transaction 11 replay-safe. Without the removal step the assertion would merely restate the
fixture.

**What is still open:** any FUTURE new module with an `XE_` behind `P|UEV_IMC` has this same hole,
and the only thing standing between it and a delayed mainnet abort is someone remembering to run
`_impdiff.py`. The fix is to add that step to the round checklist, or to teach the gate to compare
the intended composition against the last recorded live snapshot the way `_livetables` does.


---

## 8.58 Four schema drifts nobody knew about — and the backfill premise that was false

2026-12-01. The owner ruled that every pre-existing row must carry the shape it would have if
created under the latest schema — *"no exception"* — and then said the thing that mattered more:
*"im sure there might be something forgotten still existing that we have forgotten to backfill,
since we never handled under this absolute assumption."*

He was right. `REPL/tools/_schemadrift.py` was written to settle it: fields from the REPO (the
latest schema), rows from the CHAIN, one `/local` dirty read per table computing the per-field
missing count on chain. **247 tables, 63 modules.**

```
DRIFT  DALOS     DALOS|GasManagementTable     1 row     account-creation-stoa x1
DRIFT  DEMIPAD   DEMIPAD|T|Properties         1 row     resident-sstoa, resident-wstoa
DRIFT  DEMIPAD   DEMIPAD|T|Ledger             2 rows    funds-sstoa, funds-wstoa, iz-sstoa,
                                                        total-sstoa-raised, total-wstoa-raised
DRIFT  STOAICO   STOAICO|T|User              34 rows    last-collected-round x33
DRIFT  RPS       FVT|T|RPS|Global            25 rows    epoch, below-dptf-id, above-dptf-id
DRIFT  RPS       FVT|T|RPS|User             383 rows    last-epoch, below-share
```

**Four of the six predate this round entirely.** `STOAICO|T|User` is the shape of the problem,
verified independently: 34 rows, **exactly one** carries `last-collected-round`. One row written
after the schema moved, thirty-three before, sitting live since November.

### Three things the tool had to get right to be evidence

**A control.** `min-inject-amount` was backfilled in October, so it must read 0-missing. It does.
Without that line the report is output, not evidence — a tool that cannot distinguish a fixed
field from a drifted one would report both as drifted and nobody could tell.

**`keys` works in a dirty read, and an earlier probe in this repo concluded it does not.** That
belief came from one malformed query — `M."T|WITH|PIPES"` instead of `M.T|WITH|PIPES` — and it
would have made this entire tool look impossible. A one-line negative against an RPC deserves a
second syntax before it becomes a fact.

**"I could not look" and "nothing is wrong" are opposite answers.** The first run reported 12
INCONCLUSIVE, mixing *not deployed* (DPMF archive mode, AQP-DOM, `VestaForge|Config`, CADUCEUS)
with *too big to read in one call* — and `DPDC|DPNF|T|Nonces`, at **15,739 rows**, was hiding in
the second group. A windowed fallback was added; it comes back **clean**, and all 11 remaining
inconclusives now carry the precise reason `not on chain`.

### The premise the existing backfills rest on is false

`Deploy/2_Init/00_MANUAL_backfill-min-inject.pact`:

> *"It is NOT conditional on the field being absent, because testing for absence is the thing
> Pact will not let us do on a typed row -- so it overwrites unconditionally, and MUST therefore
> run BEFORE any owner sets a custom floor."*

**RPS disproves it on the same table.** Read the row as an UNTYPED object with
`(try {} (read T k))` and `contains` answers — which is precisely what `UR_FVT-RG|RpsGlobal` does
on every call, on these same fields. The three backfills in `Deploy/2_Init/` are therefore more
destructive than they need to be: each would reset a live value if re-sent.

`AA_MigrateDominanceLane` / `AA_MigrateDominanceUser` are written the other way — skip any row
that already carries the field, write only what is missing. Idempotent in the strong sense, not
merely *"a no-op in effect"*; order-independent; safe to re-send for ever. Pinned by
`modules/AQP-DOMINANCE-E2E.repl` `<<DE2E-30>>`..`<<DE2E-34>>`, which runs both passes twice over
a **live** `DOMINANCE_SPLIT` lane and asserts the epoch and both splitees survive.

### Guards and backfill are not alternatives

The guards make the *deploy window* safe: without them the migration's own read of an un-migrated
row faults. `min-inject` had no guards, and its own header records the consequence — un-migrated
lanes were *unusable*, with no safe window at all. The backfill ends the mixed state. Both ship.

**Still owed:** the four pre-existing drifts need conditional `AA_Migrate*` on DALOS, DEMIPAD and
STOAICO — none of which is in PureV52. Nothing is crashing today because every one of those
fields reads through a guard, which is exactly why it went unnoticed for weeks.

**CORRECTED 2026-12-01, same day, and in both halves.** "Need conditional `AA_Migrate*` on DALOS,
DEMIPAD and STOAICO" is **wrong** — see §8.59: an `AA_` is the one shape the owner's canon forbids,
and a top-level block repairs all four with **no module redeploy at all**, which is the only reason
DALOS (and therefore most of the interface tree) stays out of the round. And *"nothing is crashing
today because every one of those fields reads through a guard"* is **false on three of the four**:
`DEMIPAD.UR_LaunchpadState` and `UR_AssetState` are declared `:object{...}` over a bare full `read`,
and a TYPED return over a row short a field fails the typecheck. `STOAICO.UR_User0` binds the whole
row with `with-read` and the straggler scan `select`s on the missing column. Those are aborting on
mainnet now, not latently. The guard claim was generalised from the one case that was guarded
(`DALOS.UR_AccountCreationStoa`, whose own `@doc` records that four idioms were tried) to all four,
without reading the other three.

---

## §8.59 — A ONE-SHOT MIGRATION WAS WRITTEN AS A MODULE FUNCTION, TWENTY-ONE DAYS AFTER THE OWNER RULED AGAINST IT

**Date:** 2026-12-01 · **Severity:** process, with a measured byte cost · **Status:** fixed, and
now mechanically enforced

### What happened

`StoicSyntax-Prefixes.md` §7.24 — *"A FIXUP TRANSACTION IS NEVER A MODULE FUNCTION"*, owner ruling
**2026-11-10** — says a one-shot migration is a top-level block under `acquire-module-admin`, never
a `defun`, because Pact cannot remove a definition from a deployed module. It carries a measured
table showing the V26 round doing it both ways: the `coin` repair left **no** dead surface, the
`RPS` one left **9,049 bytes** on all chains for ever, retirable only by a 725,729-gas redeploy.

On **2026-12-01** I added `RPS.AA_MigrateDominanceLane` and `RPS.AA_MigrateDominanceUser` —
one-shot schema backfills, as `defun`s, **on RPS**, the module that table is about. I had read
§7.24's own module in the same session. Nothing failed.

The owner caught it:

> *"also migrating/backfilling must not be done by writing functions. becuase these function
> remain there forever filling the module space up, being useless afterwards. Instead migration
> always is done by aquiring module admin, and writing directly at the table level whatever there
> is that needs writing. this is cannon, this is how it needs to be done. because thats a one time
> fix, and we dont need to waste module space for this."*

### Why nothing caught it, and this is the actual finding

§7.24's last line read **`ENFORCED: by review`**. Every other invariant of comparable weight in
this repository has a tool: the deploy pipeline, the price sheet, the patron slots, the dot-pins,
the column guards, the figures in nine generated artefacts, even the reachability of this document.
This one had a sentence. A rule enforced by review is enforced exactly as well as the reviewer
remembers it, and the reviewer here had the rule's own file open.

**The census proved it had been failing all along.** Scanning for migration-shaped admin
definitions found **five**, totalling **14,811 bytes** — and four of the five *predate* the
ruling, so they had never been reviewed against it and nobody had gone looking:

| module | definition | freed | confirmed spent against the chain |
|---|---|---:|---|
| `RPS` | `AA_MigrateMinInject` + the two above | **7,292 B** | 25/25 lane rows carry `min-inject-amount` |
| `AQP-FVT` | `AA_MigrateStreamEligible` | 1,176 B | 14/14 FVT rows carry `stream-eligible` |
| `AQP-SCORE` | `AA_MigrateDriftLocked` | 2,317 B | 31/31 score rows carry `drift-locked` |
| `STOAICO` | `A_MigrateGeneralFields` + `GOV|MIGRATE-GENERAL-FIELDS` | 4,026 B | the General row carries `distribution-round` |

### The byte cost, measured, because it is larger than it looks

7,292 of those bytes were in `04_RPS.pact` — **the largest transaction in the round being built**,
sitting at 375,875 bytes with **125 bytes** of headroom under the planner's cap. Removing them:

| | before | after |
|---|---:|---:|
| `04_deploy.pact` bytes | 375,875 | **362,465** |
| size charge (`95,225 × (S_KB/256)^7`) | 1,186,521 | **920,098** |
| transaction total | 1,564,022 | **1,297,599** |
| % of a 2,000,000-gas block | **78%** | **65%** |

**266,423 gas off one transaction, for deleting code that could never run again.** Because the
charge is seventh-power, bytes removed from the biggest file in a round are worth roughly 100× the
same bytes removed from a small one — so dead surface is not merely untidy, it is the most
expensive kind of byte in the system. Nothing else attempted on that file came close to this.

### Three corrections to things this repository believed

1. **"A migration cannot be tested in the REPL."** `HOW-DEPLOY-ROUNDS-WORK.md` item 6 said so
   flatly — *"the harness builds tables fresh from the current schema, so a row that predates a
   field is not constructible there."* **It is constructible**: deploy the module with the OLD
   schema, insert, redeploy with the NEW one. Pact does not rewrite stored rows on upgrade, which
   is the canon's own premise. `REPL/modules/MIGRATION-CANON.repl` now does this over 383 rows.
   **This belief is most of why six backfill passes shipped with no test of any kind.**
2. **"Absence cannot be tested on a typed row, so the pass must overwrite unconditionally."**
   Already corrected in §8.58, but item 6 still repeated it and still drew the alarming-but-true
   conclusion (re-running `AA_MigrateStreamEligible` would silently **UN**-latch). The premise is
   false; the right response was to make the pass conditional, not to document the hazard.
   All three `Deploy/2_Init/` passes are now conditional **and** top-level blocks.
3. **"A re-run is cheaper, it only reads."** Measured: 383 rows cost **62,676** gas cold and
   **89,511** on the re-run — *dearer*, because the migrated rows are bigger and reads dominate at
   this row size. Pinned by `<<MC-21>>`, whose first draft asserted the opposite and would have
   been a green test carrying a false claim.

### The fix

- **Five definitions deleted**, each confirmed spent **against the chain** first
  (`_schemadrift.py --probe`, per (table, field) missing counts) — deleting one that had *not* run
  would strand those rows for ever, since the only way back is another module deploy.
- **All six backfills rewritten as top-level blocks**: `Deploy/PureV52/15`, the new `16`, and the
  three spent passes in `Deploy/2_Init/`, which now carry a SPENT banner and the canonical form
  rather than a call into a function that no longer exists.
- **`REPL/tools/_fixupcanon.py --check`, fatal in `_gate.py`.** Candidate = a migration word in
  the name, or `@doc` saying ONE-TIME/ONE-SHOT *and* mentioning migrating/backfilling/repairing.
  Violation = that candidate in the ADMIN band (`A_`/`AA_`/`Ap_`/`AAp_`/`UM_`), or a `defcap`
  carrying `MIGRATE`. The band is what makes it precise: it ignores `UC_AQP|BackfillRowsFor...`
  and eleven pure-read siblings, and ignores `CCp_BackfillScoreSlice`, a permanent client recipe.
  Scanning for a WRITE FORM instead was tried and is **worse** — `SWPI.A_RebuildGraph` contains no
  `update`/`write`/`insert` at all (it maps `SWPT::XE_UpdateGraph` over every swpair) and is
  nonetheless a one-shot. Negative-tested in both directions, including registry rot.
- **Three registered exceptions, each with a reason of one of only two acceptable kinds**: *it is
  not a one-shot* (`A_MigrateLiquidFunds` moves the LiquidStaking float and may be needed again)
  or *it cannot be moved* (`SWPI.A_RebuildGraph` writes only through another module's `XE_` behind
  `P|UEV_IMC`, reachable solely while `P|SWPI|CALLER` is composed — a top-level block cannot
  compose another module's capability). "We'll do it next round" is not a reason.
- **Tests point at the ARTEFACT, per §7.24's own instruction.** `AQP-DOMINANCE-E2E.repl` `load`s
  `15_MANUAL_...` twice over a live dominance lane; `STOAICO.repl` `load`s `16_MANUAL_...` across
  three module admins. Both carry a negative half that strips the signature — without it, the
  suite would pass identically with `acquire-module-admin` deleted from the file, which is the
  same shadowed-gate failure as §7.2h.

### The generalisation worth keeping

**`ENFORCED: by review` is a defect report, not an enforcement strategy.** Where an invariant is
mechanical, the absence of a tool is the finding. Two of this ledger's entries now have the same
shape — §7.2h (an authorisation gate shadowed by a business rule, invisible from outside) and this
one — and in both cases the written rule was correct, present, and read by the person who broke it.

---

## §8.60 — THE DOMINANCE POINT IS DERIVED IN ONE UNIT AND COMPARED IN ANOTHER, ON EVERY FARM

**Status: FIXED, 2026-12-03, in `Deploy/PureV56`.** Never exploited: all five Primal lanes are at
epoch 0, so no farm staker has ever settled against a dominance point. See *The fix* at the end
of this section — the rest of the entry is the diagnosis as it stood when it was open, kept
because the lesson is in the diagnosis and not in the patch.

**Was: OPEN, on-chain, reported to the owner 2026-12-02. Not fixed by that round.**
**Severity: it decides how much of a farm staker's Primal VESTA accrual is Raw and how much is
Condensed, and the two readings give OPPOSITE answers.** Found while building the UI's dominance
bar, by the only method that could have found it: putting both numbers on one screen.

### The two halves

`AQP-DOM.UC_DominanceScalar` states the rule in its own `@doc`:

> *"g = Base.Threshold% / 100 x `<fvt-value>`, **in the same units as `<fvt-value>`**."*

`RPS.XI_DomScalar` supplies that `fvt-value`, and the two classes supply different quantities:

| class | `fvt-value` | unit |
|---|---|---|
| vault / treasury (1, 2) | `AQP-DOM.URHC_SumMemberBaseScores` | RAW BASE SCORE |
| **farm (0)** | **`RPS.URC_FarmInjectDenominatorFresh`** | **WSTOA-equivalent staked worth** (+ delegation capture units) |

`AQP-DOM.UC_BelowFromEpochs` then caps the user against it:

```pact
(capped:decimal
    (if (< g 0.0) base-score
        (let ((dp:decimal (* g tier-factor)))
            (if (< base-score dp) base-score dp))))
```

`base-score` arrives from `RPS.URHC_BelowShareOfPayout` as
`AQP-DOM.URC_ScoreEntityUserBaseWeight` — a RAW BASE SCORE, on every class.

So on a **vault** the comparison is score against score and is sound. On a **farm** it is a base
score against a WSTOA-derived threshold. **Nothing converts between them**, and the conversion
factor is not 1: it is `base / (base x stoa-value / lp-supply)` = `lp-supply / stoa-value`, which
measured **103.2474** on `OuroLpFarm-x_P-KU2bWWt9` on 2026-12-02.

### What it costs, measured

`OuroLpFarm-x_P-KU2bWWt9`, the one staker with score, `g` 119,858.401837, `m_u` 0.6, so
`dp` = 71,915.0411. The Raw fraction of any accrual is `min(base, dp) / base`:

| framing | user's figure | vs dp 71,915.04 | Raw | Condensed |
|---|---|---|---|---|
| **as the contract compares it** (base score) | 2,725,095.0580 | far ABOVE | **2.64 %** | 97.36 % |
| **in `g`'s own units** (WSTOA) | 26,393.8493 | BELOW | **100 %** | 0 % |

The contract pays this staker 97% Condensed. Under the unit `g` was derived from they are below
their point and the whole accrual is Raw. **That is not a rounding disagreement; it is the
mechanic inverted.** Generalised: because the farm factor is ~103, a farm staker's base score
almost always exceeds a WSTOA-derived `dp`, so the Raw portion collapses to roughly
`dp / base` and the dominance split is close to inoperative on farms — it condenses nearly
everything, for everyone, regardless of how small their stake is.

### Why it survived review

Both functions are individually correct and individually unit-tested. `UC_BelowFromEpochs` is
`UC_` — pure compute on arguments — so it cannot see where `g` came from, and `XI_DomScalar`
cannot see what `g` will be compared against. The mismatch exists only in the *composition*, in
a third module (`RPS.URHC_BelowShareOfPayout`), which passes one argument from each and is the
only place both units are in scope at once. **A per-function test suite cannot reach a defect
whose two halves are each right.**

It is also invisible on chain: nothing errors, nothing returns a sentinel, and the number is
plausible at every step. It became visible the moment the UI printed `g` and `base` against a
single denominator and the owner asked why a Dominance Point published as **2.7373 %** of a farm
was showing as **0.0795 per mille** on screen. Those are the same number measured against the
two different quantities, and the question "which one is right?" is this entry.

### The owner's ruling fixes the FRONT END, not the chain

> *"The bar for farms must be measured in wstoa equivalents of lp worth, we cant measure in total
> pool score, because the pool will be soon sporting multiple LP tokens, and all must be brought
> to a common denominator, with is the wstoa value."*

The bar now measures in WSTOA on a farm, so the picture agrees with `g`. **The chain still does
not** — `UC_BelowFromEpochs` is unchanged and still compares a base score. Until that is
resolved, the bar is an honest statement of where the point sits and a DISAGREEMENT with what a
collect will actually pay. Whichever way it is resolved, it is a one-line change in one of two
places and both are a judgement about intent, not about code:

- **convert the user into the denominator's units** at the call site in
  `RPS.URHC_BelowShareOfPayout` — `base x (member-weight / member-base)`, exactly what the UI
  now does — which makes the published Base.Threshold percentage mean what it says; or
- **derive `g` from the base score on farms too**, i.e. give `XI_DomScalar`'s farm branch
  `URHC_SumMemberBaseScores`, which abandons the WSTOA common denominator the owner has just
  ruled for, and breaks the day a farm carries two LP tokens.

The first is consistent with the ruling. Neither should be chosen by whoever next reads this
file without asking.

### The fix, 2026-12-03 — the owner picked the first, and the arithmetic was rewritten to allow it

**OWNER RULING:** *"for farms we leave as is, and for vaults we apply it to pre Deb boosted
scores."* So `V` stays WSTOA on farms and the USER's figure was converted to meet it — the option
that keeps the common denominator a multi-LP farm needs.

What made it more than a one-line conversion is that **`UC_BelowFromEpochs` could not express it.**
Its old body was

```pact
(k:decimal (/ deb-score base-score))          ;; the boost carrier
(* d (* k (min base-score (* g dom-factor)))) ;; per epoch
```

and `base-score` was doing **two unrelated jobs**: the dominance figure inside the `min`, and the
denominator of `k`. Algebraically `(deb/base) × min(base, point)` equals `deb × min(1, point/base)`
— but **only while the dominance figure and the payment basis are the same quantity.** The whole
defect is that they are not. So the function was rewritten in the share form:

```pact
raw = SUM over epochs of  drps_e x deb x min(1, point_e / figure)
```

The units now cancel **inside** the `min`, which means the function's only requirement is that
`figure`, `g` and `cap` agree **with each other** — and `deb-score`, which is denominated in
reward tokens, is no longer entangled with them. Had the old form merely been fed a converted
figure, every farm payout would have been multiplied by the conversion factor.

The basis choice moved into **one** function, `RPS.URC_UserDominanceFigure`, reached by both the
collect (`URHC_BelowShareOfPayout`) and the preview (`AQP-RPSC.URC_LiveClaimableSplit`) — because
a preview that picks its own basis shows a split the collect will not honour:

| class | `V` (lane side) | user figure | unit |
|---|---|---|---|
| farm (0) | `URC_FarmInjectDenominatorFresh` = Σ `URC_MemberFarmWeight` | `URC_MemberFarmWeight(member) × userBase / memberBase` | **the member's own** — WSTOA for an LP member, capture units for a DSA one |
| vault / treasury (1, 2) | `URHC_SumMemberBoostedScores` | `URC_ScoreEntityUserBoostedWeight` | pre-DEB boosted score |

`URC_MemberFarmWeight` was **factored out of** `URC_FarmInjectDenominatorFresh`, which carried the
delegation/LP branch inline. Two copies of a valuation whose entire purpose is to be *compared
against itself* is how a divergence stays invisible in both halves while being wrong in the ratio.

**AND THE FIRST ATTEMPT WAS `base × per-LP STOA`, WHICH WOULD HAVE KILLED THE COLLECT.** A
**delegation** member has no swpair — `UR_FVT-SEL|Swpair` answers the `|` sentinel — so pricing per
LP reads `SWP|Pairs` under key `|` and aborts:

```
No value found in table ouronet-ns.SWP_SWP|Pairs for key: |
```

`CustodiansVault-ps_bB-76OYCJ` is a class-0 farm whose **five members are all delegations**, so
every collect on a dominance lane there would have failed. The UI had hit exactly this expression
months earlier and its own comment recorded the rule that saves it: *the bar's weights must be the
SAME expression the denominator is, branch for branch.* The share form obeys that by construction —
and it also fixes `SPLIT|TVL` mode, where a member is worth the whole swpair TVL rather than its
staked part, so a per-LP price would have made the figures sum to **less** than `V`.

**The farm figures now telescope to `V` exactly** rather than resembling it, and in EVERY mode and
for every member kind, because the share form is unit-blind:

```
Σ over users of ( memberWeight × base_u / memberBase )  =  memberWeight
Σ over members                                          =  Σ memberWeight  =  V
```

**Pinned by:**

- `modules/AQP-DOMINANCE-FARM-E2E.repl` `<<DFARM-10>>` — the user's farm figure equals
  `floor(base × memberWeight / memberBase)`, on the real `OuroLpFarm` triplet.
- `<<DFARM-10b>>` — *and the conversion is not the identity*: that farm's LP prices at
  **0.0008000169…** WSTOA per unit of score, a factor of **1,250** — this defect's magnitude made
  concrete. At a rate of exactly 1.0 the old code would have been accidentally right and
  `DFARM-10` could not tell the two bases apart, so the guard asserts its own non-vacuity.
  **Read off SWP, not inferred from the weight** — at zero stake the weight and the base are both
  `0.0` and their ratio is undefined, which is how the first version of this guard managed to be
  vacuous *and* false at the same time.
- `<<DFARM-10c>>` — the member's weight **is** the farm's whole denominator (one member here), so
  the branch-for-branch identity is asserted and not just intended.
- `<<DFARM-11>>` — the vault branch of the same function returns a **third** quantity (pre-DEB
  boosted, unpriced), so the dispatch is tested and not just the farm arm of it.
- `[6.2.19]_AQP-DOMINANCE.repl` `<<DOM-CAP-14/14b>>` — scaling `figure`, `g` and `cap` together
  by 100× leaves Raw **identical**: the unit-agnosticism property the share form buys.
- `<<DOM-CAP-15>>` — and a 100× figure against an **unscaled** point pays **50 instead of 5,000**.
  The error is not small and not conservative: two orders of magnitude, in the direction of ABOVE.

### The lesson that generalises

**A unit is not a type, and Pact will not check it for you.** Every quantity in this subsystem is
`decimal`, so a staked-STOA worth, a base score, a DEB score and a capture-unit count are the
same type and silently interchangeable. Three of the four pass through `XI_DomScalar` and
`UC_BelowFromEpochs`. The one habit that would have caught it is the one `UC_DominanceScalar`'s
own `@doc` already practises and nothing enforced: **state the unit of every `decimal` parameter
in the `@doc`, and at a call site that joins two, state which conversion was applied or why none
was needed.** Where that sentence cannot be written, the call is the defect.

---

## §8.61 — THE DOMINANCE POINT PAID FOR SYBIL SPLITTING, BY UP TO 2,147×

**Status: FIXED, 2026-12-02, in `Deploy/PureV55`. Shipped to mainnet in V52 and never exploited
— the five Primal lanes were armed but no inject had opened an epoch, so there was nothing to
collect while the hole existed.**
**Severity: it rewarded exactly the behaviour the mechanic exists to discourage, and it did so
by a factor that grows with the holding.** Found by analysis after the owner asked whether the
formula was right, not by any test.

### What shipped

`AQP-DOM.UC_DominanceTierFactor` was `m_u = (10 − EliteTierMajor)/10`, and the user's threshold
was `g × m_u`. So a **higher** Elite tier gave a **lower** Dominance Point.

That was an owner ruling (2026-11-30) with a stated rationale, recorded in the function's own
`@doc`: *"an elite-AURYN holder is already a whale and already enjoys the higher Frozen
multipliers, while the low-tier user gets a larger Raw base on weaker multipliers."* The intent
was that the two effects cancel.

### Why it does not cancel — it compounds in the wrong direction

The Dominance Point is a **per-account** threshold measured against a **lane-level** scalar, so N
accounts get N thresholds. Splitting therefore gains on **two** axes at once:

1. each account's **share** falls as `1/N`, pushing it under the point;
2. each account's **tier** falls with its holding, and a lower tier *raises* `m_u`.

Measured against the real `CT_ET` brackets — class entry points `[… 100, 105, … 67,600 …]` — for a
holder of **67,600** elite AURYN:

| | tier | `m_u` | Raw allowance |
|---|---|---|---|
| one account, 67,600 | major 7 | 0.3 | **0.3 g** |
| 644 accounts × 105 | major 2 | 0.9 | **579.6 g** |
| 644 accounts × 1 | major 1 | 0.9 | **579.6 g** |

**A 1,932× gain for splitting at the same total holding**, and 2,147× at the figures first
measured. The IGNIS cost of N collects is the only thing opposing it, and the Ouronet gas station
sponsors the gas.

### THE TEST SUITE AGREED WITH THE DEFECT, which is the part worth keeping

`REPL/Stage_02/[6.2.19]_AQP-DOMINANCE.repl` asserted the factor **correctly and in detail** —
`<<DOM-3>>` tier 0 → 1.0, `<<DOM-4>>` *"tier 7 cuts it to 30%"*, `<<DOM-5>>`/`<<DOM-6>>` the two
clamps — and a whole block headed *"a higher Elite tier yields LESS Raw"* pinned `5100.0` at a
factor of `0.3`. `modules/AQP-DOMINANCE-E2E.repl` `<<DE2E-17>>` asserted that both halves of a
tier-7 account's split were non-zero, **and it passed**, because the narrow point made that
account dominant at 60 of a 100-score vault.

Every one of those assertions was *true of the code and faithful to the ruling of the day*. None
of them could have caught this, because **the defect is in the economics, not the arithmetic**,
and no per-function assertion has the standing to disagree with a ruling. What found it was the
owner asking *"would hoarding elite auryn be better than splitting?"* and the question being
answered with the real bracket table instead of from memory.

The honest lesson is narrow: **a pinned sign is a sign somebody has to come and change on
purpose.** That is what the assertions bought — not detection, but the certainty that the
reversal was deliberate and complete. `<<DOM-3..6c>>` and `<<DOM-22/23/23b>>` now pin the
opposite direction, and `<<DOM-23b>>` deliberately keeps the old `5100.0` figure as arithmetic so
the two directions sit side by side rather than one of them being erased.

### The fix, and the part of it that is NOT closed

`m_u` becomes the account's **DEB**, clamped to `[1.0, 4.71]` — higher DEB, **wider** point — and
a second term, `M = 1 + 0.5 × log₂(1 + floor(native elite AURYN)/10000)`, multiplies the whole
collection. Splitting now costs on both axes instead of gaining on both.

**It is not fully closed and cannot be, inside one formula.** Any per-account formula with
`M(0) = 1` hands every account one unit of multiplier weight for free, so N accounts collect N of
them. The only closure is `M(0) = 0` — no elite AURYN, no VESTA — which the owner ruled out
(*"anyone must be able to collect raw with what they stake"*). So the residual is **stated, not
hidden**: `SPEC-vesta-elite-capacity.md` §3.3 measures the cross-system cost of spreading elite
AURYN (DEB, dispo capacity, forging multipliers, the 10% transfer fee) and records that the
deterrent is deliberately spread across mechanics. **Do not reopen it in `03b_DOM.pact`.**

### And one guard the fix had to add that the old factor did not need

`(10 − major)/10` is total over every integer tier. **DEB is read off an Elite row, and an account
never Elite-fixed reads `0.0` there.** A factor of `0.0` makes `min(base, g × 0) = 0` for
everybody — the **entire** accrual to Condensed, silently, for every account the system has not
touched. That is the same failure shape `CT_DOM_NO_POINT = −1.0` exists to avoid, arriving from a
different direction. `UC_DominanceDebFactor` floors at `1.0`, which is simultaneously the safe
answer and the owner's stated base case; pinned by `<<DOM-5>>`.

---

## §8.62 — A LAST CLAIMANT'S SWEEP DUST IS PAID AS CONDENSED, WHATEVER THEIR DOMINANCE POINT

**Status: FIXED in `Deploy/PureV55`, by owner ruling 2026-12-02 — and it was ONLY found because
that round's diff was reviewed adversarially. It shipped with the dominance lane in V52, so it is
live on mainnet today, but no Primal lane has ever opened an epoch, so no collect has ever taken
this branch. Bounded by accumulated per-inject floor dust.**
**Severity: low in magnitude, but it is a DENOMINATION error, not a rounding one — Raw and
Condensed are not interchangeable downstream.** Found by an adversarial review of the V55 diff,
2026-12-02, in a branch no assertion reaches.

### The two quantities that are not the same quantity

`RPS.XI_1|DominanceSplitPay` derives the above-dominance leg as a **residual of `payout`**:

```pact
(raw-base:decimal (URHC_BelowShareOfPayout collector … payout))
(above-amt:decimal (floor (* (- payout raw-base) m) prec))
```

That identity holds only while `payout` **is** the collector's own accrual. It is not, in either
sweep branch of `URC_CollectClaimableRewards` (`04_RPS.pact:2300-2305`): a **last claimant**
(`gc = 1`, or `mc = 1` on a farm member) is paid `UR_FVT-RG|AvailableRewards` /
`UR_FVT-MV|AvailableRewards`, which **exceeds `own`** by the per-inject floor dust the lane has
accumulated. That sweep is deliberate and correct — it is how a lane empties.

But `raw-base` is `banked + replay`, and `banked` was clamped at settle time to that settle's
`new-pending`, i.e. to the collector's **own** accrual. So in the sweep branch the clamp at
`04_RPS.pact:4573` never binds and **the entire lane remainder lands in `above-amt`.**

Concretely — vault lane, Primal VESTA at 6 dp, one remaining staker whose base score is far below
`g × DEB`, so by the mechanic's own definition **every unit they are owed is Below**:

| | |
|---|---|
| `own` | 100.000000 |
| `UR_FVT-RG|AvailableRewards` (what the sweep pays) | 100.370000 |
| `raw-base` | 100.000000 |
| **paid at `m = 1.0`** | **100.0 RAW + 0.37 CONDENSED** |
| what the Dominance Point says they are owed | 100.37 Raw, 0 Condensed |

### Why it matters at all, given the magnitude

Raw and Condensed are **different doors, not different rates**. Raw reaches
`C_MintFrozenVesta` at up to **2.25×** (`03_DSP+.pact:3282`); Condensed reaches only
`C_MintBlessedVesta` at **1:1** (`:3317`). So the dust is not merely mislabelled, it is worth
less — and it is worth less to the one staker who stayed longest.

### THE OWNER RULED, and the ruling settles the question the analysis could not

> *"the last claimant sweep dust always has to be claimed as the below token, not the above
> token. so this needs to be fixed."* — owner, 2026-12-02

The first write-up of this entry argued the shipped direction was *"the conservative one"* on the
grounds that Condensed cannot over-mint. That is true and it is not the point: the dust is funded
emission the lane already holds, so paying it as Below mints nothing the lane did not fund — and
Below is what the Dominance Point says a staker beneath their point is owed on **every** unit.
Calling the misclassification "safe" was reasoning about blast radius instead of about what the
mechanic means.

### Why no assertion reaches it

`modules/AQP-DOMINANCE-E2E.repl` drives `CC_Collect` and checks the minted pair **against the
preview** (`<<DE2E-22>>`/`<<DE2E-23>>`, `<<DE2E-44>>`/`<<DE2E-45>>`) — and **the preview has the
same blind spot**: `URC_LiveClaimableSplit` takes its total from `URC_LiveClaimable`
(`04_RPS.pact:2372`), which has **no sweep branch at all**. So on a last claimant the preview and
the payer disagree, and every assertion comparing them to each other passes.

**That is the lesson worth keeping: both sides of a cross-check were derived from the same
narrower quantity.** `URC_LiveClaimable`'s `@doc` already called itself *"a UI hint, not a
promise"* for precisely this under-estimate, and that was tolerable while the only consequence was
an amount. The Raw/Condensed split turned it into a denomination, and nothing re-examined the
hint's standing when its consumer changed.

### The fix — compute the ABOVE leg, subtract for BELOW

The ruling makes the repair smaller than the proportional split I had scoped. **Invert which leg
is derived:**

```pact
(own:decimal       (URC_UserOwnClaimable collector …))        ;; NOT payout
(own-above:decimal (- own (URHC_BelowShareOfPayout collector … own)))
(above-base:decimal (if (> own-above payout) payout own-above))   ;; clamp: raw-base >= 0
(raw-base:decimal  (- payout above-base))                      ;; absorbs the dust
```

The ABOVE leg is the collector's **own** above-dominance share and nothing else; BELOW is the
remainder, so the dust falls to Raw **by construction** rather than by a correction. The two still
sum to `payout` exactly, so conservation is untouched, and **off a sweep nothing changes at all**:
`payout = own`, so `above-base = payout − own-below` and `raw-base = own-below` — bit for bit the
previous form. Every pre-existing assertion in the suite stayed green, which is the evidence.

**`own` is recomputed, not threaded.** `XI_1|DominanceSplitPay` runs in PHASE 1.1, before any
settle, so a fresh read is bit-identical to the figure `URC_CollectClaimableRewards` derived one
frame up — and both now go through the same new `URC_UserOwnClaimable`, so there is no second copy
of the derivation to drift. That reader is **module-only**: `AcquisitionRewardPerShareV15` is live
and an interface cannot be changed, and a module may expose more than its interface declares.

### The regression pin, and the fixture had to be BUILT

`modules/AQP-DOMINANCE-E2E.repl` `TX-DE2E-06`, `<<DE2E-50..58>>`.

**The suite had run green over four injects with `dust = 0` throughout**, and the reason is
arithmetic: the vault's divisor was `60 + 100 = 160 = 2⁵ × 5`, so every inject amount divides
exactly in decimal and **no dust could arise**. Staking one more unit makes it `161 = 7 × 23`, and
`10/161` is a repeating decimal, so the per-user floors leave a genuine remainder. It is `1e-24`
at this token's 24 decimals — and the magnitude is irrelevant, because the assertion is **binary**
(does the Condensed leg mint at all) and so fails at any dust above zero.

**Mutation-tested**, which is the only thing that makes the pin worth having:

| | below | above |
|---|---|---|
| fixed | +44.550255192546583850931678 | **+0.0** |
| pre-ruling form restored | +44.550255192546583850931676 | **+0.000000000000000000000002** |

`<<DE2E-53/54/55>>` go red on the unfixed module; `<<DE2E-50/51/52>>` stay green in both, so the
three preconditions are genuine guards and not the thing under test.

### What the preview does now, and it is the better way round

`URC_LiveClaimableSplit` still takes its total from `URC_LiveClaimable`, which has no sweep branch
— that is unchanged and `@doc`-ed. But now that both sides derive **above** from `own` and
subtract, the asymmetry lands where it should: **`condensed` is EXACT for every collector**, and
`raw`/`total` are a **floor** for a last claimant, short by the dust the collect will pay them as
Raw. The figure a client cannot reconcile is now the one that can only be revised **upward**.

---

## §8.63 — THE DOMINANCE POINT HAD NO CEILING, AND ON A LIVE VAULT IT READ 1,134.85‰

**Status: FIXED, 2026-12-03, in `Deploy/PureV56`. Never exploited — all five Primal lanes are at
epoch 0, so no dominance point has ever been applied to a payout.** Found by the owner, on the
UI, reading the Stoicism vault's own numbers:

> *"this is the stoicism vault. it reads the dominance point at 1134 promile. isnt that capped at
> a below of 1000 value from the pact code?"*

It was not. Nothing anywhere bounded it.

### What a dominance point above the pool means

The point is `g × m_u`, and the Raw share of an accrual is `min(1, point / figure)` where `figure`
is the holder's own position. A user's figure can never exceed `V`, so:

**once `point ≥ V`, every holder in the pool is "below their dominance point", the share is 1.0
for everybody, and the lane pays 100% BELOW and 0% ABOVE.** A DOMINANCE_SPLIT lane that mints only
one of its two tokens is not a split. The ABOVE token — `CVESTA` on the Primal lanes — would have
had **no issuance path at all** on that vault.

### Why it drifted past 1,000‰ when the published curve never does

Both factors grow, and nothing multiplied them together was ever bounded:

| factor | source | range |
|---|---|---|
| `g / V` | `UCv_DominanceBaseThreshold`, the published ladder | 0.88‰ … **845‰** |
| `m_u` | `UC_DominanceDebFactor`, the `CT_DEB` ladder | 1.0 … **4.71** |

The ladder alone is enough at the bottom: `pct = sn / log_sl(V)` and the logarithm collapses
towards 1 as `V` approaches its base, so **at `V = 10` the published threshold is 84.508859%** —
`g = 8.450885` against a pool of 10. The curve is not self-limiting, which is the thing it most
looks like it ought to be. Pinned by `<<DOM-CAP-06/07/08>>`.

And the measured case needed no such edge: Stoicism's base point is ~241‰ and a top-of-ladder DEB
of 4.71 lifts it to **1,134.85‰**. That is an ordinary account on an ordinary vault.

### The fix

`CT_DOM_MAX_SHARE = 0.8` — **800‰, owner ruling.** Stored per epoch in a new `DOM|Epoch.cap`
column, derived at write time from the same `V` as `g`:

```pact
point_e = min(g_e × m_u, cap_e)      cap_e = 0.8 × V_e
```

Three decisions inside that are worth more than the constant:

**1. The ceiling is a share of `V`, not of the holder's figure.** Capping the point at `V` would
change nothing — `min(figure, point)` already clamps at `V` because no figure exceeds it. `0.8 × V`
is below the figure of anyone holding more than 80% of the pool, and those are exactly the holders
the split exists to push into ABOVE. Pinned by `<<DOM-CAP-13>>`: a holder *under* the ceiling is
bit-identical with and without it, so the ceiling is not a tax on ordinary stakers.

**2. It is STORED, not recomputed at collect.** Both `g` and `cap` are functions of `V` through
ladders that live in code. Recomputing at settle would let an edit to `UCv_DominanceBaseThreshold`
or to `CT_DOM_MAX_SHARE` **re-price epochs a staker has not yet settled** — history they are owed
against. `XE_WriteEpoch` evaluates both once, from one `V`, in one call, which is also the only
arrangement in which the two columns cannot disagree about which inject they describe
(`<<DE2E-9g/9h>>`).

**3. `V` crosses the module boundary, not `g`.** `RPS.XI_DomRecord` is declared on
`AcquisitionRewardPerShareV15`, which is **live**, and a deployed Pact interface cannot be edited
— so its parameter list is frozen at seven and could not carry a second derivative. Sending the
primitive and deriving both in `AQP-DOM` shipped the ceiling **without bumping `V15`** and
cascading through AQP-FVT (86 references), AQP-EVCT, TS02-C3 and two AppReads.

**And Pact checks parameter NAMES on `implements`.** Renaming that slot from `g` to `fvt-value`
was tried and the module stopped loading: `does not correctly implement the function XI_DomRecord
from Interface ouronet-ns.AcquisitionRewardPerShareV15`. So the name outlives its meaning for as
long as V15 does, and says so in its own `@doc` — the alternative was bumping a live interface to
rename one argument.

### The lesson

**A product of two bounded factors is not bounded by either of them, and neither factor's own test
can see the product.** `UCv_DominanceBaseThreshold` is pinned against both published figures and
was right. `UC_DominanceDebFactor` is pinned against the full `CT_DEB` ladder and was right. The
quantity that mattered — their product, as a share of the pool — **was not a named value anywhere
in the code**, so there was nothing for an assertion to attach to. It became visible only when the
UI gave it a name and a unit and put it on a screen next to 1000‰.

That is the same finding as §8.60, reached from the other end: the defect lives in the join.
