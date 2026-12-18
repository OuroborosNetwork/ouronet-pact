;; AQP-BOOT — live-chain AQP provisioning helpers.
;; Purpose: one-shot bootstrap writers for score/anchor/pool/fvt infra.
;;
;; HANDOFF PATTERN (mainnet + REPL)
;;   • Each C_StepN_* is intended as its own transaction (or REPL begin-tx block).
;;   • Functions that CREATE entities echo ids in a formatted return string — copy these
;;     into the NEXT step's arguments when steps run on separate txs.
;;   • Functions that WIRE existing entities take explicit id lists (Step 7) so mainnet
;;     ids from prior txs are passed in; REPL uses the same shape with REPL chain ids.
;;   • UDC_Makeid("<Name>") is NOT deterministic from the name alone.
;;     CORRECTED 2026-09-18 -- this line used to read "ids are deterministic from names", and
;;     that is wrong in the dangerous direction. `UDC_Makeid ticker` returns
;;     `<ticker>-<first 12 chars of prev-block-hash>`, so the SAME ticker in a DIFFERENT BLOCK
;;     yields a DIFFERENT id.
;;     THE REPL CANNOT SHOW THIS: the whole suite runs under one `prev-block-hash`, so all 194
;;     fixture ids share a single suffix and recomputing an id in a later tx always matches.
;;     On mainnet, where every transaction is in its own block, it never will.
;;     CONSEQUENCE FOR DEPLOYMENT: an id for an entity created in an EARLIER transaction must be
;;     CARRIED FORWARD from that transaction's output string. Recomputing it with UDC_Makeid is
;;     a silent mis-wiring that no test in this repository can catch. Recomputing is only safe
;;     for an entity created in the SAME transaction (which is why Step 7's pool ids are fine
;;     but its score ids, from Steps 4-6, are arguments).
;;   • Collection asset ids (DHCD-…, DHB-…, OURO-…, LP native ids) are ALWAYS inputs —
;;     never embedded in code; REPL examples live in ;; blocks only.
;;   • Full step chain table: 2_CITIZEN/Stage_02/README_AQP_BOOT.md
;;   • OURO LP user flow: 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/README.md § OURO LP onboarding
;;
;; STEP ORDER — and as of 2026-11-22 THE DEFINITIONS BELOW ARE IN THIS ORDER, so reading the
;; module top to bottom IS the runbook. They were not: the four late steps sat after 14 and the
;; interface declared them in the order they were appended (20, 12b, 15–19, 7b, 8b, 9b), which is
;; the order nothing should ever be run in.
;;
;;   0 → 1 → 2 → 3 → 4 → 5 → 6 → 7 → 7b → 8 → 8b → 9 → 9b → 10 → 11 → 12 → 12b
;;     → 13 → 13a → 13b → 14 → 14b → 15 → 16 → 17 → 18 → 19 → 20
;;
;;   Step 0 — after sovereign AQP modules (ANK, SCR, AQP-POOL, FVT) are deployed: IMC + vault governor.
;;
;; THE SUFFIXED STEPS ARE NOT SUB-STEPS; they are ADDITIVE SIBLINGS of an already-run step, and
;; the suffix is what lets them be inserted without renumbering anything downstream.
;;   7b, 8b, 9b, 12b (2026-10-08) — Steps 7 and 8 HAD ALREADY RUN ON MAINNET. Step 8 minted six
;;     FVT entities and `C_Issue` aborts on a duplicate name, so widening Step 8 would have made
;;     it permanently unrunnable rather than usefully extended; Step 7 likewise already created
;;     its seven pools. An additive step can run NOW, against the chain as it actually is; an
;;     edited one could only run against a chain that no longer exists. Steps 9 and 12 had NOT
;;     run and COULD have been widened -- but 9 already takes 11 arguments and 12 takes nine, and
;;     both are hand-fed from earlier transactions' output strings, so widening them to 17 and 15
;;     would put the new work and the old work in one irreversible paste.
;;     Dependencies: 7b and 8b are independent of each other and of everything else; 9b needs 8b
;;     (and, for StoicPower, 7b); 12b needs 8b. Nothing in that group needs 9 or 12 to have run.
;;   13a, 13b, 14b (2026-11-22) — the DSA ORACLE chain, without which a Custodians agency opens
;;     and then captures NOTHING. external-oracle defaults ON and an agency with no fresh oracle
;;     write captures zero, so Step 14 alone produces a live agency that cannot earn. 13a sets
;;     the two global knobs, 13b registers the vault's oracle guard, 14b is the commissioning
;;     write. Numbered against 13 and 14 rather than 21/22/23 because they belong beside the
;;     steps they complete, and renumbering 15-20 would invalidate every note already written
;;     against those numbers.
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface AcquisitionPoolBootV4




    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions
    (defun GOV|Demiurgoi ())

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables  ⟨cannot exist in an interface⟩
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;{3.2}  schemas
    ;;{3.3}  tables  ⟨cannot exist in an interface⟩

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;{5.4}  Validate [UEV/CAP]
    ;;
    ;;DECLARED AS OF V3. For V1 and V2 it was not, and the comment that stood here said it never
    ;;should be -- "an internal guard, not public API ... declaring it would force a bump and a
    ;;cascade for a helper nobody calls from outside." The 2026-10-12 owner ruling on interface
    ;;membership (StoicSyntax-Prefixes.md Sec5) decided the other way: the interface is where a
    ;;reader sees a module's WHOLE callable surface, and "nobody outside calls it" is an argument
    ;;about today's callers rather than about the surface. V3 is the bump that paid for it.
    (defun UEV_BootStepState (step-name:string what:string actual:integer expected:integer))

    ;;{5.7}  User [A/C]
    ;;
    ;;IN RUN ORDER, and that is load-bearing rather than tidy. Until 2026-11-22 this list read
    ;;0-14, then C_IssueGenericEarningVault, then 20, 12b, 15, 16, 17, 18, 19, 7b, 8b, 9b -- the
    ;;order the declarations were APPENDED in, across two sweeps. An interface is the first thing
    ;;a reader opens to find out what to run, and that one answered in an order that would have
    ;;split the Vesta emission before the vaults it splits into existed.
    ;;
    ;;The module body below is in the SAME order. Keep them in step.
    (defun C_Step0_WireImcAndGovernor:string
        (patron:string)
    )
    (defun C_Step1_CreateBunnySet:string
        (patron:string kbn-id:string)
    )
    (defun C_Step2_CreateSnakePowerAnchorClasses:string
        (patron:string kbn-id:string)
    )
    (defun C_Step3_CreateBoosterAnchorClasses:string
        (patron:string kbn-id:string)
    )
    (defun C_Step4_CreateCoreScores:string
        (patron:string owner-konto:string)
    )
    (defun C_Step5_CreateSubsidiaryScores:string
        (patron:string owner-konto:string)
    )
    (defun C_Step6_CreateOuroLpTriplet:string
        (patron:string owner-konto:string lp-denominator:string boost-class-ids:[string])
    )
    (defun C_Step7_CreatePoolsAndScores:string
        (patron:string dh-asset-ids:[string] ouro-lp-asset-id:string dh-score-ids:[string] ouro-triplet-score-ids:[string])
    )
    (defun C_Step7b_CreateStoicismPool:string
        (patron:string stoicism-dptf-id:string stoic-power-score-id:string)
    )
    (defun C_Step8_IssueFvtEntities:string
        (patron:string owner-konto:string lp-denominator:string)
    )
    (defun C_Step8b_IssueLateFvtEntities:string
        (patron:string owner-konto:string)
    )
    (defun C_Step9_AddFvtScoreEntities:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string subsidiary-score-ids:[string] coding-score-id:string snakes-score-id:string shares-score-id:string bloodshed-score-id:string)
    )
    (defun C_Step9b_AddLateFvtScoreEntities:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string core-nosferatu-score-id:string core-wondercoach-score-id:string stoic-power-score-id:string)
    )
    (defun C_Step10_IssueMultipletFamily:string
        (patron:string ouro-id:string auryn-id:string elite-auryn-id:string ats-0-1-id:string ats-1-2-id:string)
    )
    (defun C_Step11_WireFarmTriplet:string
        (patron:string farm-id:string bronze-score-id:string silver-score-id:string golden-score-id:string ouro-id:string multiplet-family-id:string)
    )
    (defun C_Step12_AddFvtRewardLinks:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string reward-auryn-id:string reward-ouroboros-id:string reward-wstoa-id:string)
    )
    (defun C_Step12b_AddLateFvtRewardLinks:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string nosferatu-reward-id:string wondercoach-reward-id:string stoicism-reward-id:string)
    )
    (defun C_Step13_CreateCustodiansVault:string
        (patron:string owner-konto:string custodians-dpsf-id:string ouro-id:string multiplet-family-id:string)
    )
    (defun C_Step13a_ConfigureDsaOracleGlobals:string
        (patron:string executor:string external-oracle-on:bool oracle-validity-seconds:integer)
    )
    (defun C_Step13b_SetCustodiansOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
    )
    (defun CC_Step14_OpenCustodiansAgency:string
        (patron:string agency-name:string fvt-id:string stake-nonces:[integer]
         fee-per-mille:integer)
    )
    (defun C_Step14b_WriteCustodiansOracle:string
        (patron:string fvt-id:string triplet-id:string nodes:integer uptime:integer)
    )
    (defun C_Step15_CreateVestaPoolAndScores:string
        (patron:string owner-konto:string vesta-id:string vesta-boost-class-id:string)
    )
    (defun C_Step16_CreateVestaVaults:string
        (patron:string owner-konto:string unified-mining-score-id:string vesta-power-score-id:string vesta-id:string wstoa-id:string)
    )
    (defun C_Step17_CreateUnityVault:string
        (patron:string owner-konto:string unity-dptf-id:string unity-boost-class-id:string vesta-id:string)
    )
    (defun C_Step18_CreateSilverStoaLpFarm:string
        (patron:string owner-konto:string sstoa-lp-id:string lp-denominator-id:string stoa-boost-class-id:string vesta-id:string)
    )
    (defun C_Step19_AddLegacyVestaLanes:string
        (patron:string ouro-lp-farm-id:string stoicism-vault-id:string vesta-id:string unity-dptf-id:string)
    )
    (defun CC_Step20_SplitVestaEmission:string
        (patron:string executor:string unity-vault-id:string vesta-maker-id:string stoicism-vault-id:string ouro-lp-farm-id:string silver-lp-farm-id:string vesta-id:string amount:decimal)
    )
    ;;NOT A STEP -- a thin delegate to Talos, kept for existing callers. Declared last because it
    ;;is not part of the chain above and must not read as step 21.
    (defun C_IssueGenericEarningVault:string
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
    )
)

(module AQP-BOOT GOV






    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements AcquisitionPoolBootV4)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    (defconst GOV|MD_AQP-BOOT                           (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|AQP_BOOT_ADMIN)))
    (defcap GOV|AQP_BOOT_ADMIN ()                       (enforce-guard GOV|MD_AQP-BOOT))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )

    ;;<=========================================================================>
    ;;{2}  POLICY
    ;;{P1}  constants
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;{P4}  capabilities
    ;;{P5}  functions

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    ;;
    (defconst BOOT|SCORE_SILVER:string                  "SilverSnakePower")
    (defconst BOOT|SCORE_BRONZE:string                  "BronzeSnakePower")
    (defconst BOOT|SCORE_GOLDEN:string                  "GoldenSnakePower")
    (defconst BOOT|PRECISION:integer                    6)
    ;;THE CANONICAL DEFAULTS, 2026-10-10. These were 2.0 / 2.0, and that pair is now ILLEGAL on
    ;;both of the rules AQP-SCORE enforces: a sleeping interval of 1.0 does not divide by three
    ;;(`UC_MxSleepIntervalOk`), and 2.0 frozen is below the 3.0 floor that a 2.0 ceiling demands
    ;;(`UC_MxOrderingOk`). Boot produced the only three LP scores on mainnet -- Bronze, Silver and
    ;;Golden SnakePower all carry 2.0/2.0 because of these two lines -- so this is where the wrong
    ;;numbers came from, and changing them here is what stops the next boot reintroducing them.
    ;;Deliberately NOT a reference to AQP-SCORE's CT_MX_* constants: AQP-BOOT is a CITIZEN module
    ;;and reaching into a sovereign module's constants for a value it passes as an ARGUMENT would
    ;;couple a boot script to an internal it does not own.
    (defconst BOOT|MX_FROZEN:decimal                    2.998)
    (defconst BOOT|MX_SLEEPING:decimal                  1.999)
    (defconst BOOT|FVT_OURO_LP_FARM:string              "OuroLpFarm")
    (defconst BOOT|FVT_SUBSIDIARY_TREASURY:string       "SubsidiaryTreasury")
    (defconst BOOT|FVT_CODING_TREASURY:string           "CodingDivisionTreasury")
    (defconst BOOT|FVT_SNAKES_TREASURY:string           "SnakesTreasury")
    (defconst BOOT|FVT_SHARES_TREASURY:string           "CompanySharesTreasury")
    ;;ADDED 2026-09-19. The fifth treasury. C_Step4 creates FOUR core scores and three of them
    ;;had a treasury of their own -- TheCodingDivision, DemiourgosSnakes, DemiourgosShareholder --
    ;;while `Bloodshed` had none, even though C_Step7 attaches it to DHBloodshed and so makes it
    ;;EMPLOYED. An employed score with no FVT link and no reward DPTF aborts every stake at
    ;;05_FVT.pact:1031. Owner ruling 2026-09-19: "staking bloodshed assets determines the pure
    ;;bloodshed score, and we need to be able to earn stuff via that score alone" -- so it earns,
    ;;and it earns through its own class-2 Treasury (the score is NF, and treasuries take SF/NF).
    (defconst BOOT|FVT_BLOODSHED_TREASURY:string "BloodshedTreasury")
    ;;THE THREE LATE ENTITIES, added 2026-10-08. Steps 8/9/12 were written when the boot ladder
    ;;owned every score it wired. Three scores exist that it does not:
    ;;
    ;;  NosferatuDracula  class 4 (DPNF)  pool DHNosferatu     -- issued from the UI
    ;;  WonderCoach       class 3 (DPSF)  pool DHWonderCoach   -- issued from the UI
    ;;  StoicPower        class 1 (DPTF)  pool NONE            -- issued from the UI
    ;;
    ;;Step 7 already attaches the first two to their pools (dh-score-ids[9..10]); what it has
    ;;never had is an FVT for either, so Step 9 could not admit them and their pools would stay
    ;;unstakeable however many aggregators existed. StoicPower has neither pool nor FVT.
    (defconst BOOT|FVT_NOSFERATU_TREASURY:string        "NosferatuTreasury")
    (defconst BOOT|FVT_WONDERCOACH_TREASURY:string      "WonderCoachTreasury")
    (defconst BOOT|FVT_STOICISM_VAULT:string            "StoicismVault")
    (defconst BOOT|POOL_STOICISM:string                 "StoicismPool")
    ;;<=========================================================================>
    ;;  THE VESTA EMISSION VERTICAL -- the four farms that share Vesta emission, and the
    ;;  first score links the three BOOSTER classes have ever had.
    ;;
    ;;  WHY THE BOOSTERS WERE INERT UNTIL NOW. `C_Step3_CreateBoosterAnchorClasses` mints 11
    ;;  anchors across StoaBooster / UnityBooster / VestaBooster and its own doc ends
    ;;  "NEXT=none-for-Steps4-7". Nothing in this repository has ever called
    ;;  `C_CreateScoreBoostClassLink` with any of the three -- grep it. On chain that shows as
    ;;  the three SnakePower classes reading "1 score link -- boosters locked" while these
    ;;  three read none: anchors present, nothing boosted, still revocable. Steps 15 and 17
    ;;  below are where that changes.
    (defconst BOOT|POOL_VESTA:string                    "VestaPool")
    (defconst BOOT|SCORE_UNIFIED_MINING:string          "UnifiedMiningIndex")
    (defconst BOOT|SCORE_VESTA_POWER:string             "VestaPower")
    (defconst BOOT|FVT_VESTA_MINER:string               "VestaMinerVault")
    (defconst BOOT|FVT_VESTA_MAKER:string               "VestaMakerVault")
    ;;UNITY STAKING -- stake the WRAPPED Unity DPTF, earn Vesta. The only place Unity itself
    ;;is a STAKE rather than a reward, and the only score UnityBooster boosts.
    (defconst BOOT|POOL_UNITY:string                    "UnityPool")
    (defconst BOOT|SCORE_UNITY_POWER:string             "UnityPower")
    (defconst BOOT|FVT_UNITY_VAULT:string               "UnityVault")
    ;;THE SILVERSTOA FARM TAKES TWO LP LINES, one per 50/50 pair: SSTOA-Vesta and SSTOA-Unity.
    ;;Two pairs, two LP tokens, two class-0 pools, two scores -- and ONE farm employing both,
    ;;which works because a BoostClass's score-link set is a SET: StoaBooster boosts both.
    ;;ONE POOL AND ONE SCORE, collapsed from two 2026-11-22 (owner). The pair is a SINGLE
    ;;TRIPLE-TOKEN pool, SSTOA-OURO-WSTOA, so there is one LP token -- the same one the
    ;;OuroLpFarm already employs. The earlier `*_VESTA_LP` / `*_UNITY_LP` split assumed two
    ;;separate SSTOA pairs, which do not exist.
    ;;
    ;;THE POOL IS SEPARATE AND THAT IS THE WHOLE POINT. It accepts the SAME LP as the Ouro
    ;;pool, so a holder CHOOSES which farm to stake into; staking is custodial, so the LP
    ;;leaves their account and cannot be in both. The alternative -- a second score on the
    ;;EXISTING pool -- is available in AQP and is exactly what this design exists to avoid;
    ;;see `C_Step18_CreateSilverStoaLpFarm`'s doc.
    (defconst BOOT|POOL_SSTOA_LP:string                 "SStoaLpPool")
    (defconst BOOT|SCORE_SSTOA_LP:string                "SStoaLpPower")
    (defconst BOOT|FVT_SILVER_STOA_LP_FARM:string       "SilverStoaLpFarm")
    (defconst BOOT|FVT_CLASS_FARM:integer               0)
    ;;THE VESTA EMISSION SPLIT -- 6/13/20/27/34 (owner, 2026-11-21). FOUR fractions and a
    ;;REMAINDER, never five fractions: the last share is `amount - (the first four)`, so the
    ;;five parts add to the input EXACTLY by construction rather than by luck. Five independent
    ;;floors would shed dust on every emission for ever with nothing to sweep it -- the same
    ;;reasoning UNITY's own block split uses, and the residue lands on the largest share where
    ;;it is proportionally smallest.
    (defconst BOOT|VESTA_SPLIT_UNITY_VAULT:decimal      0.06)
    (defconst BOOT|VESTA_SPLIT_VESTA_MAKER:decimal      0.13)
    (defconst BOOT|VESTA_SPLIT_STOICISM:decimal         0.20)
    (defconst BOOT|VESTA_SPLIT_OURO_LP:decimal          0.27)
    ;;CLASS CONSTANTS, named rather than written as digits at the call site. The two sovereign
    ;;admission rules disagree about SF/NF (see Step 8's @doc), so the one thing that must not be
    ;;a bare literal is the class.
    ;;  treasury(2) admits score-class 3/4  -- NosferatuDracula(4), WonderCoach(3)
    ;;  vault(1)    admits score-class 1/2  -- StoicPower(1)
    ;;TF-in/TF-out is the case BOTH rules describe identically, so the Stoicism vault does not
    ;;depend on how that dispute is settled; the two treasuries follow the same class the four
    ;;existing ones were issued at.
    (defconst BOOT|FVT_CLASS_VAULT:integer              1)
    (defconst BOOT|FVT_CLASS_TREASURY:integer           2)
    (defconst BOOT|POOL_CLASS_TF:integer                1)

    ;;<---------------------------------------------------------------------->
    ;; CUSTODIANS DELEGATED-STAKING VAULT (Steps 13-14). Added 2026-09-19.
    ;;
    ;; WHY THIS IS A CLASS-0 FVT AND NOT A TREASURY. It was specified as "a DSA Treasury",
    ;; and it behaves like one -- users stake an SFT collection, no LP is involved. But
    ;; 08_DSA.pact:292 refuses anything else outright:
    ;;     (enforce (= (RPS.UR_FVT|FvtClass fvt-id) 0) "DSA vault must be a class-0 FVT")
    ;; and AQP.repl <<AQP-G20b>> pins that refusal for a class-1 vault. The reason is in that
    ;; test's own note: capture arithmetic is denominated in an LP denominator, which classes
    ;; 1 and 2 do not have. Delegation members are then admitted through
    ;; RPS::XE_AdmitDelegationMember with swpair "|" and ghost-tvl 0.0, which SKIPS every LP
    ;; rule and the triplet-category<->fvt-class check. So class 0 is the container; the
    ;; behaviour is vault-like. Same shape as OuroLpFarm, which is the working precedent for
    ;; triplet + MULTIPLET_BASE + quality split.
    (defconst BOOT|FVT_CUSTODIANS_VAULT:string          "CustodiansVault")
    (defconst BOOT|MODEL_CUSTODIANS_BRONZE:string       "CustodiansBronzeQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_SILVER:string       "CustodiansSilverQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_GOLDEN:string       "CustodiansGoldenQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_TRIPLET:string      "CustodiansQuintessenceTriplet")

    ;; ONE number sets both published thresholds. `unit-score` is quintessence per capture
    ;; unit -- "1 staking unit = 1 node" -- and UEV_OpenGate (08_DSA.pact:672) requires only
    ;; HALF of it to open an agency:
    ;;     (enforce (>= (URC_AgencyQuintessence score-entity-id) (/ (dec unit-score) 2.0)))
    ;; So 20000 => a node at 20000 and an agency at 10000. Do not add a second constant for
    ;; the agency gate; there is no second knob, and inventing one would let the two drift.
    (defconst BOOT|CUSTODIANS_UNIT_SCORE:integer        20000)

    ;; HETEROGENEOUS quality split, per-mille, each row summing to 1000. Rows are read as
    ;; [to-t0 to-t1 to-t2] against the MULTIPLET ladder, which for this vault is the
    ;; OURO|AURYN|ELITEAURYN family from Step 10 -- so t0=OURO, t1=Auryn, t2=Elite-Auryn.
    ;;   bronze  20% OURO / 40% Auryn / 40% Elite-Auryn
    ;;   silver  40% / 30% / 30%
    ;;   golden  60% / 20% / 20%
    (defconst BOOT|CUSTODIANS_SPLIT_BRONZE:[integer]    [200 400 400])
    (defconst BOOT|CUSTODIANS_SPLIT_SILVER:[integer]    [400 300 300])
    (defconst BOOT|CUSTODIANS_SPLIT_GOLDEN:[integer]    [600 200 200])

    ;; QUINTESSENCE PER CUSTODIANS UNIT — owner values, 2026-09-19.
    ;;     nonce 1 Bronze   1 000 whole   ·  1  per fragment
    ;;     nonce 2 Silver  10 000 whole   ·  10 per fragment
    ;;     nonce 3 Golden 100 000 whole   ·  100 per fragment
    ;;     nonce 4 OG      1 000, GOLDEN type, NOT fragmentable — plus a 5% anchor boost (below)
    ;;
    ;; WHY WHOLE AND FRAGMENT CARRY THE SAME NUMBER. URCx_SfStakeDefinitionWeightedRawWeight
    ;; scales a NEGATIVE (fragment) nonce by 0.001 and a whole by 1.0, and one whole splits into
    ;; exactly 1000 fragments. So a single value per tier expresses both:
    ;;     1 whole bronze      = 1000 x 1.000 x 1    = 1000
    ;;     1000 bronze frags   = 1000 x 0.001 x 1000 = 1000
    ;;     1 bronze fragment   = 1000 x 0.001 x 1    = 1
    ;; Listing only the negatives (as the Kursan DSA fixtures do) would make a WHOLE nonce score
    ;; ZERO. <<TX-BOOT-14>> stakes whole nonces precisely to keep that path honest.
    ;;
    ;; CORRECTED 2026-09-19: these were 1.0 / 10.0 / 100.0 — the right RATIO but 1000x too small,
    ;; taken from the collection's "a third of ownership over 10000/1000/100 units" description
    ;; rather than from the quintessence schedule. The ratio held, so every test still passed;
    ;; only the absolute scale was wrong, which is the kind of error a ratio-preserving fixture
    ;; cannot see. It matters: the whole collection is 30,000,000 quintessence, not 30,000, so at
    ;; unit-score 20000 it supports ~1500 capture units rather than one.
    (defconst BOOT|CUSTODIANS_NONCES_BRONZE:[integer]   [1 -1])
    (defconst BOOT|CUSTODIANS_NONCES_SILVER:[integer]   [2 -2])
    (defconst BOOT|CUSTODIANS_NONCES_GOLDEN:[integer]   [3 -3 4])
    (defconst BOOT|CUSTODIANS_VALUE_BRONZE:[decimal]    [1000.0 1000.0])
    (defconst BOOT|CUSTODIANS_VALUE_SILVER:[decimal]    [10000.0 10000.0])
    ;; Golden carries nonce 4 as a THIRD entry: the OG Founder SFT scores 1000 of the golden
    ;; type. It has no fragment negative because nonce 4 is not fragmentable.
    (defconst BOOT|CUSTODIANS_VALUE_GOLDEN:[decimal]    [100000.0 100000.0 1000.0])

    ;; NONCE 4 IS ALSO AN ANCHOR — +5% on the staked quintessence, owner ruling 2026-09-19.
    ;; ank-promile is per-mille and the boost is ADDITIVE (02_SCORE.pact: boosted = base x
    ;; promile/1000, stored as the boost PART, not a replacement), so 5% is 50.0.
    ;; The anchor is issued ONCE with the vault (Step 13); each agency's three scores link to
    ;; the class in Step 14, which is why the boost lands on the user's WHOLE staked
    ;; quintessence and not just the golden lane.
    (defconst BOOT|CUSTODIANS_OG_ANCHOR:string          "CustodiansOgFounder")
    (defconst BOOT|CUSTODIANS_OG_BOOST_CLASS:string     "CustodiansOgBoost")
    (defconst BOOT|CUSTODIANS_OG_PROMILE:decimal        50.0)
    (defconst BOOT|CUSTODIANS_OG_NONCE:integer          4)
    (defconst BOOT|CUSTODIANS_ANK_PRECISION:integer     3)
    (defconst BOOT|CUSTODIANS_PRECISION:integer         24)
    ;;Mirrors AQP-FVT/RPS CT_REWARD_MODE_HETEROGENEOUS. Pinned against the real thing by
    ;;<<TX-BOOT-13>>, which reads the mode back out of RPS after Step 13 writes it, so a drift in
    ;;either spelling fails the suite.
    ;;
    ;;CORRECTED 2026-12-05. This said a defconst "is not reachable through a module reference",
    ;;citing "Cannot apply value to non-closure". Measured, that is half true and the half that
    ;;was dropped is the operative one: APPLYING it fails, REFERENCING it works.
    ;;    (r::KC)   -> Cannot apply value to non-closure
    ;;    r::KC     -> 7
    ;;So `ref-RPS::CT_REWARD_MODE_HETEROGENEOUS`, with no parentheses, would resolve, and this
    ;;restatement is a convenience rather than a necessity. It is KEPT anyway -- <<TX-BOOT-13>>
    ;;already pins it to the real value, so the duplication cannot drift silently, and a citizen
    ;;module holding its own literal has one less cross-module dependency at deploy time.
    (defconst BOOT|REWARD_MODE_HETEROGENEOUS:string     "HETEROGENEOUS")
    (defconst BOOT|TREASURY_COMMON:string               "|")
    (defconst BOOT|SCORE_ENTITY_SCORE:integer           1)
    (defconst BOOT|SCORE_ENTITY_TRIPLET:integer         3)
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    ;;{5.2}  Compute [UC]
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;
    ;;Step 0 - Wire AQP sovereign IMC policies + AQP|SC_NAME vault governor (run once after module deploy)
    ;;Step 1 - Create the Bunny Set Definition
    ;;Step 2 - Create the BronzeSnakePower, SilverSnakePower and GoldenSnakePower Anchor-Class Definitions
    ;;Step 3 - Create the UnityBooster, StoaBooster and VestaBooster Anchor-Class Definitions
    ;;Step 4 - Create the TheCodingDivision, Bloodshed, DemiourgosShareholder and DemiourgosSnakes Score Definitions
    ;;Step 5 - Create the SubsidiaryCodingDivision, SubsidiaryWonderCoach, SubsidiaryBloodshed, SubsidiaryNosferatu and SubsidiaryBunnies Score Definitions
    ;;Step 6 - Create the Ouro LP Triplet Score Definition
    ;;Step 7 - Create six DH pools (class 3/4 by entity) + class-0 OURO LP pool; assign Step4/5/6 scores
    ;;Step 8 - Issue five FVT entities (farm + vault treasuries) — C_Issue only
    ;;Step 9 - C_AddScoreEntity (type 1) on vault/treasury FVT entities (not farm LP triplet)
    ;;Step 10 - C_IssueMultipletFamily (OURO / Auryn / Elite-Auryn ATS ladder)
    ;;Step 11 - C_IssueTriplet + C_AddScoreEntity (type 3) + C_AddRewardLink (OURO + multiplet-family) on OuroLpFarm
    ;;Step 12 - C_AddRewardLink on vault/treasury FVT entities (plain rewards)

    ;;<=========================================================================>
    ;;{5.4}  Validate [UEV]
    ;;
    (defun UEV_BootStepState (step-name:string what:string actual:integer expected:integer)
        @doc "Refuses a bootstrap step whose CHAIN STATE says it has already completed. \
            \ \
            \ WHY THIS EXISTS, 2026-10-02. These steps are one-shot populators and none of \
            \ them was re-run-safe. Every id they create comes from U|DALOS::UDC_Makeid, \
            \ which seeds on <prev-block-hash> -- block-level, not per-tx. A second run in \
            \ the SAME block collides on a raw insert and aborts, which looks like protection \
            \ and is not: a second run in a LATER block gets fresh ids, inserts cleanly, and \
            \ leaves a COMPLETE DUPLICATE set of entities with no error anywhere. \
            \ \
            \ Observed on mainnet. C_DefinePrimordialSet computes (set-class = used + 1) and \
            \ inserts at that fresh key, so re-running Step 1 does not fail -- it adds a \
            \ second <Bunny RGB Set> at class 2, identically named, with the same recipe, and \
            \ the same 120 nonces then compose into either. \
            \ \
            \ A CHAIN-STATE CHECK, NOT A STEP LEDGER, and the difference is the point. A \
            \ ledger records that this module ran something; the state records that the THING \
            \ EXISTS. Only the second is true retroactively -- it refuses Step 1 on a chain \
            \ where the set was created before this guard was written, which no ledger row \
            \ could do. It also cannot drift from reality, which a ledger can."
        (enforce (= actual expected)
            (format
                "AQP-BOOT {} refused: {} is {}, expected {}. Either this step already ran -- \
                \ it is NOT re-runnable, a second run creates DUPLICATE entities rather than \
                \ failing -- or its predecessor step has not."
                [step-name what actual expected]
            )
        )
    )

    (defun C_Step0_WireImcAndGovernor:string
        (patron:string)
        @doc "Step 0 — AQP-POOL TFT + DPOF IMC + AQP|SC_NAME governor rotate. \
            \ Run once after all four sovereign AQP modules are on chain (before stake/unstake or Step 1+). \
            \ Prerequisite: AQP|SC_NAME smart account deployed (DALOS|A_DeploySmartAccount). \
            \ Talos TS02-C3 P|A_Define (P|TALOS-SUMMONER) is separate — sovereign executor / [4.0]. \
            \ FVT + VCT P|A_Define register IMP; FVT|RemoteAqpGov + VCT|RemoteAqpGov on AQP-POOL for vault legs."
        ;; INPUT
        ;;   patron — gas payer konto (REPL: KST.ANHD)
        ;; REPL: (AQP-BOOT.C_Step0_WireImcAndGovernor KST.ANHD)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                        (ref-P|RPS:module{OuronetPolicyV2} RPS)
                        (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                        (ref-P|VCT:module{OuronetPolicyV2} AQP-VCT)
                        (ref-TS01-C1:module{TalosStageOne_ClientOneV4} TS01-C1)
                        (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                        ;;
                        (aqp-sc:string (ref-ANK::GOV|AQP|SC_NAME))
                    )
                    (ref-P|AQP::P|A_Define)
                    (ref-P|RPS::P|A_Define)   ;; #75 B': RPS reward engine registers its guards on deps (royalty disposal)
                    (ref-P|FVT::P|A_Define)
                    (ref-P|VCT::P|A_Define)
                    ;; C_RotateGovernor — AQP|SC_NAME: AQP-POOL.AQP|GOV (stake) + FVT|RemoteAqpGov + VCT|RemoteAqpGov.
                    (ref-TS01-C1::DALOS|C_RotateGovernor patron aqp-sc
                        (let
                            (
                                (ref-U|G:module{OuronetGuardsV2} U|G)
                            )
                            (ref-U|G::UEV_GuardOfAny
                                [
                                    (ref-AQP::GOV|AQP|GUARD)
                                    (ref-P|AQP::P|UR "FVT|RemoteAqpGov")
                                    (ref-P|AQP::P|UR "VCT|RemoteAqpGov")
                                ]
                            )
                        )
                    )
                    (format "AQP-BOOT Step 0 done. aqp-sc={}. TFT+DPOF IMC + gov wired. NEXT=Step1 or client txs." [aqp-sc])
                )
            )
        
        ))
    (defun C_Step1_CreateBunnySet:string
        (patron:string kbn-id:string)
        @doc "Step 1 — Create Bunny set definition on KBN. INPUT: kbn-id from chain deploy. \
            \ OUTPUT echo: kbn-id. NEXT: Steps 2 and 3 use the same kbn-id."
        ;; INPUT
        ;;   patron   — gas payer konto (REPL: KST.ANHD)
        ;;   kbn-id   — KBN collection id already on chain (REPL: "KBN-98c486052a51")
        ;; OUTPUT (return string)
        ;;   kbn-id echoed — pass unchanged to Steps 2 and 3
        ;; REPL: (AQP-BOOT.C_Step1_CreateBunnySet KST.ANHD "KBN-98c486052a51")
        (let ((ref-KBN:module{KBunniesV1} KBN))
            (let ((ref-DPDC:module{DpdcV4} DPDC))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    ;;AUTHORISATION FIRST (2026-09-14 ruling): the admin gate is acquired by the
                    ;;with-capability above, so a non-admin is refused before this business check is
                    ;;reached and the check can never be what shadows the gate.
                    (UEV_BootStepState "Step1" "set-classes-used on the collection"
                        (ref-DPDC::UR_SetClassesUsed kbn-id false) 0)
                    ;;A DOT CALL, AND IT PINS KBN'S CODE INTO THIS MODULE at AQP-BOOT's deploy time.
                    ;;KBN implements no interface, so there is nothing to modref -- which is why this is
                    ;;the only non-modref call in the file. The consequence is not theoretical:
                    ;;
                    ;;  block 621,458  KBN upgraded to write the Arweave artwork
                    ;;  block 621,472  THIS step ran and wrote the OLD placeholder strings
                    ;;
                    ;;because AQP-BOOT had not been redeployed and was still carrying the KBN it was
                    ;;compiled against. The set had to be repaired by hand with C_UpdateSetNonceURI.
                    ;;
                    ;;SO: ANY KBN CHANGE REQUIRES REDEPLOYING AQP-BOOT. `_dotpin.py --upgrade KBN` says
                    ;;so mechanically, and `--check` is gate-fatal on a new unregistered dot edge.
                    (ref-KBN::A_BunnyRGBSet patron kbn-id)
                    (format "AQP-BOOT Step 1 done. kbn-id={}. NEXT=Step2,Step3:kbn-id={}." [kbn-id kbn-id])
                )
            
            )
        ))
    (defun C_Step2_CreateSnakePowerAnchorClasses:string
        (patron:string kbn-id:string)
        @doc "Step 2 — SnakePower anchor classes (Bronze/Silver/Golden). INPUT: kbn-id from Step 1. \
            \ OUTPUT: anchor-ids, boost-class-ids. NEXT: Step 6 boost-class-ids=[Silver Bronze Golden]."
        ;; INPUT
        ;;   kbn-id — from Step 1 output
        ;; OUTPUT (return string)
        ;;   anchor-ids[4]       — OuroborosRain, AurynRain, EliteAurynRain, LegendarySnakeTokenRain
        ;;   boost-class-ids[3]  — emitted ONCE, in Step 6 order: silver, bronze, golden
        ;; NEXT
        ;;   Step 6: paste the bracketed list at the end of the output string directly into the
        ;;           `boost-class-ids` argument. It is already in Step 6 order (silver, bronze,
        ;;           golden) and already quoted. No reordering, no re-quoting.
        ;; REPL: (AQP-BOOT.C_Step2_CreateSnakePowerAnchorClasses KST.ANHD "KBN-98c486052a51")
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                ;;Step 2 issues the collection's FIRST four anchors, so the asset's bookkeeping row
                ;;must still be empty. UR_AA|AnchorsActive is a with-default-read, so a collection
                ;;that has never been anchored answers 0 rather than aborting on a missing row.
                (UEV_BootStepState "Step2" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 0)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        ;;
                        (bronze-boost-class-id:string (ref-U|DALOS::UDC_Makeid "BronzeSnakePower"))
                        (silver-boost-class-id:string (ref-U|DALOS::UDC_Makeid "SilverSnakePower"))
                        (golden-boost-class-id:string (ref-U|DALOS::UDC_Makeid "GoldenSnakePower"))
                        ;;
                        (anchor-ouroboros-rain-id:string (ref-U|DALOS::UDC_Makeid "OuroborosRain"))
                        (anchor-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "AurynRain"))
                        (anchor-elite-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "EliteAurynRain"))
                        (anchor-legendary-snake-token-rain-id:string (ref-U|DALOS::UDC_Makeid "LegendarySnakeTokenRain"))
                        ;;The EXECUTOR of an anchor issuance is the ANCHORED ASSET's owner, which is not
                        ;;necessarily the patron paying for it -- sovereign assets are owned by SMART
                        ;;accounts whose key the admin merely holds. Read it, never assume it.
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "OuroborosRain" kbn-id true "BronzeSnakePower" 3 50.0 "Background" "Ouroboros Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "AurynRain" kbn-id true "SilverSnakePower" 3 100.0 "Background" "Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "EliteAurynRain" kbn-id true "GoldenSnakePower" 3 200.0 "Background" "Elite-Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendarySnakeTokenRain" kbn-id false golden-boost-class-id 3 400.0 "Rarity" "Legendary")
                    ;;OUTPUT SHAPE CHANGED 2026-09-18, for deployment use.
                    ;;
                    ;;It used to print the three boost classes TWICE, in two different orders: first
                    ;;`boost-class-ids=[bronze silver golden]` (creation order) and then
                    ;;`NEXT=Step6:[silver bronze golden]` (consumption order). An operator copying the
                    ;;first list into Step 6 would wire the 50.0-weight class where the 100.0 belongs,
                    ;;and NOTHING WOULD ERROR -- the pools would simply pay the wrong boosts forever.
                    ;;
                    ;;Now it prints them ONCE, in Step 6's order, as a QUOTED PACT LIST that can be
                    ;;pasted straight into the `boost-class-ids` argument with no reordering and no
                    ;;re-quoting. A format an operator has to transform is a format that will
                    ;;eventually be transformed wrongly.
                    ;;
                    ;;No test asserts on this string -- both call sites are `print` -- so the change
                    ;;breaks nothing. Verified before editing.
                    (format "AQP-BOOT Step 2 done. kbn-id={}. anchors issued=[{} {} {} {}]. \
                            \ PASTE INTO Step6 boost-class-ids (silver bronze golden, already ordered): \
                            \ [\"{}\" \"{}\" \"{}\"]"
                        [
                            kbn-id
                            anchor-ouroboros-rain-id anchor-auryn-rain-id
                            anchor-elite-auryn-rain-id anchor-legendary-snake-token-rain-id
                            silver-boost-class-id bronze-boost-class-id golden-boost-class-id
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step3_CreateBoosterAnchorClasses:string
        (patron:string kbn-id:string)
        @doc "Step 3 — Unity/Stoa/Vesta booster anchor classes. INPUT: kbn-id from Step 1. \
            \ OUTPUT: anchor-ids, boost-class-ids. NEXT: none required for Steps 4–7 (user ANK boosting)."
        ;; INPUT
        ;;   kbn-id — from Step 1 output
        ;; OUTPUT (return string)
        ;;   anchor-ids[11], boost-class-ids[3] — UnityBooster, StoaBooster, VestaBooster
        ;; REPL: (AQP-BOOT.C_Step3_CreateBoosterAnchorClasses KST.ANHD "KBN-98c486052a51")
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                ;;EXACTLY FOUR, not "at least four". Step 2 leaves 4 and Step 3 adds 11, so 4 is the
                ;;only count that means "Step 2 done, Step 3 not" -- it pins the predecessor and the
                ;;re-run in one check. A >= would admit a second run of Step 3 at 15.
                (UEV_BootStepState "Step3" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 4)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        ;;
                        (unity-boost-class-id:string (ref-U|DALOS::UDC_Makeid "UnityBooster"))
                        (stoa-boost-class-id:string (ref-U|DALOS::UDC_Makeid "StoaBooster"))
                        (vesta-boost-class-id:string (ref-U|DALOS::UDC_Makeid "VestaBooster"))
                        ;;
                        (anchor-elk0nite-id:string (ref-U|DALOS::UDC_Makeid "Elk0nite"))
                        (anchor-osmiridium-id:string (ref-U|DALOS::UDC_Makeid "Osmiridium"))
                        (anchor-titanium-id:string (ref-U|DALOS::UDC_Makeid "Titanium"))
                        (anchor-legendary-unity-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryUnityBooster"))
                        (anchor-vegold-eyes-id:string (ref-U|DALOS::UDC_Makeid "VegoldEyes"))
                        (anchor-legendary-stoa-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryStoaBooster"))
                        (anchor-red-eyes-id:string (ref-U|DALOS::UDC_Makeid "RedEyes"))
                        (anchor-green-eyes-id:string (ref-U|DALOS::UDC_Makeid "GreenEyes"))
                        (anchor-blue-eyes-id:string (ref-U|DALOS::UDC_Makeid "BlueEyes"))
                        (anchor-legendary-vesta-booster-id:string (ref-U|DALOS::UDC_Makeid "LegendaryVestaBooster"))
                        (anchor-rgb-eyes-id:string (ref-U|DALOS::UDC_Makeid "RGBEyes"))
                        ;;Anchor executor = the anchored asset's owner, read not assumed.
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    ;; Unity
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Elk0nite" kbn-id true "UnityBooster" 3 100.0 "Eyes" "Elk0nite Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Osmiridium" kbn-id false unity-boost-class-id 3 300.0 "Eyes" "Osmiridium Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Titanium" kbn-id false unity-boost-class-id 3 900.0 "Eyes" "Titaniumgold Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryUnityBooster" kbn-id false unity-boost-class-id 3 1000.0 "Rarity" "Legendary")
                    ;; Stoa
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "VegoldEyes" kbn-id true "StoaBooster" 3 1000.0 "Eyes" "vEGLD Focus")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryStoaBooster" kbn-id false stoa-boost-class-id 3 3500.0 "Rarity" "Legendary")
                    ;; Vesta
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "RedEyes" kbn-id true "VestaBooster" 3 250.0 "Eyes" "Red")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "GreenEyes" kbn-id false vesta-boost-class-id 3 250.0 "Eyes" "Green")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "BlueEyes" kbn-id false vesta-boost-class-id 3 250.0 "Eyes" "Blue")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryVestaBooster" kbn-id false vesta-boost-class-id 3 3500.0 "Rarity" "Legendary")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleSetAnchor patron kbn-owner "RGBEyes" kbn-id false vesta-boost-class-id 3 1000.0 1)
                    (format "AQP-BOOT Step 3 done. kbn-id={}. anchor-ids=[{} {} {} {} {} {} {} {} {} {} {}]. boost-class-ids=[unity={} stoa={} vesta={}]. NEXT=none-for-Steps4-7."
                        [
                            kbn-id
                            anchor-elk0nite-id anchor-osmiridium-id anchor-titanium-id anchor-legendary-unity-booster-id
                            anchor-vegold-eyes-id anchor-legendary-stoa-booster-id
                            anchor-red-eyes-id anchor-green-eyes-id anchor-blue-eyes-id anchor-legendary-vesta-booster-id anchor-rgb-eyes-id
                            unity-boost-class-id stoa-boost-class-id vesta-boost-class-id
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step4_CreateCoreScores:string
        (patron:string owner-konto:string)
        @doc "Step 4 — Core scores (SF/NF). OUTPUT: score-ids ×4. NEXT: Step7 dh-score-ids slots 0,2,4,5."
        ;; INPUT
        ;;   patron, owner-konto — score owner (REPL: KST.ANHD for both)
        ;; OUTPUT (return string) — score-ids (UDC_Makeid names):
        ;;   TheCodingDivision, Bloodshed, DemiourgosShareholder, DemiourgosSnakes
        ;; NEXT Step 7 dh-score-ids[0,2,4,5] = these four ids (see README_AQP_BOOT.md index map)
        ;; REPL: (AQP-BOOT.C_Step4_CreateCoreScores KST.ANHD KST.ANHD)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (score-coding:string (ref-U|DALOS::UDC_Makeid "TheCodingDivision"))
                    (score-bloodshed:string (ref-U|DALOS::UDC_Makeid "Bloodshed"))
                    (score-company-share:string (ref-U|DALOS::UDC_Makeid "DemiourgosShareholder"))
                    (score-company-snakes:string (ref-U|DALOS::UDC_Makeid "DemiourgosSnakes"))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "TheCodingDivision" 3 false)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "Bloodshed" 6 0)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "DemiourgosShareholder" 6 true)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "DemiourgosSnakes" 6 false)
                (format "AQP-BOOT Step 4 done. score-ids=[coding={} bloodshed={} company-share={} company-snakes={}]. NEXT=Step7:dh-score-ids[0,2,4,5]=[{} {} {} {}]."
                    [
                        score-coding score-bloodshed score-company-share score-company-snakes
                        score-coding score-bloodshed score-company-share score-company-snakes
                    ]
                )
            )
        )
    )
    (defun C_Step5_CreateSubsidiaryScores:string
        (patron:string owner-konto:string)
        @doc "Step 5 — Subsidiary scores. OUTPUT: score-ids ×5. NEXT: Step7 dh-score-ids slots 1,3,6,7,8."
        ;; INPUT
        ;;   patron, owner-konto — score owner (REPL: KST.ANHD for both)
        ;; OUTPUT (return string) — score-ids:
        ;;   SubsidiaryCodingDivision, SubsidiaryWonderCoach, SubsidiaryBloodshed, SubsidiaryNosferatu, SubsidiaryBunnies
        ;; NEXT Step 7 dh-score-ids[1,3,6,7,8] = these five ids
        ;; REPL: (AQP-BOOT.C_Step5_CreateSubsidiaryScores KST.ANHD KST.ANHD)
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (score-sub-coding:string (ref-U|DALOS::UDC_Makeid "SubsidiaryCodingDivision"))
                    (score-sub-wondercoach:string (ref-U|DALOS::UDC_Makeid "SubsidiaryWonderCoach"))
                    (score-sub-bloodshed:string (ref-U|DALOS::UDC_Makeid "SubsidiaryBloodshed"))
                    (score-sub-nosferatu:string (ref-U|DALOS::UDC_Makeid "SubsidiaryNosferatu"))
                    (score-sub-bunnies:string (ref-U|DALOS::UDC_Makeid "SubsidiaryBunnies"))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "SubsidiaryCodingDivision" 6 true)
                (ref-TS02-C3::AQP-SCR|C_IssueSemiFungibleScore patron owner-konto "SubsidiaryWonderCoach" 6 false)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryBloodshed" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryNosferatu" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_IssueNonFungibleScore patron owner-konto "SubsidiaryBunnies" 6 -1)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-coding)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-wondercoach)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-bloodshed)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-nosferatu)
                (ref-TS02-C3::AQP-SCR|C_EnableDebBoost patron owner-konto score-sub-bunnies)
                ;;ORDERING BUG FIXED 2026-09-18. The `NEXT=Step7:dh-score-ids[1,3,6,7,8]` list used
                ;;to be emitted in CREATION order -- coding, wondercoach, bloodshed, nosferatu,
                ;;bunnies -- while slots [1,3,6,7,8] are coding, BLOODSHED, WONDERCOACH, nosferatu,
                ;;bunnies. Positions 2 and 3 were transposed against the slots the same string
                ;;names. An operator pasting it into Step 7 would put SubsidiaryWonderCoach in slot
                ;;3 and SubsidiaryBloodshed in slot 6, so DHBloodshed would carry the WonderCoach
                ;;subsidiary score and DHWonderCoach the Bloodshed one -- PERMANENTLY, and WITHOUT
                ;;ERRORING, because both are valid score ids.
                ;;Now emitted in slot order, and as a quoted pasteable list. Same defect class as
                ;;Step 2's boost-class ordering, fixed the same day.
                (format "AQP-BOOT Step 5 done. score-ids=[sub-coding={} sub-wondercoach={} sub-bloodshed={} sub-nosferatu={} sub-bunnies={}] deb-boost=enabled×5. \
                        \ PASTE INTO Step7 dh-score-ids slots [1,3,6,7,8] IN THIS ORDER: \
                        \ [\"{}\" \"{}\" \"{}\" \"{}\" \"{}\"]"
                    [
                        score-sub-coding score-sub-wondercoach score-sub-bloodshed score-sub-nosferatu score-sub-bunnies
                        score-sub-coding score-sub-bloodshed score-sub-wondercoach score-sub-nosferatu score-sub-bunnies
                    ]
                )
            )
        )
    )
    (defun C_Step6_CreateOuroLpTriplet:string
        (patron:string owner-konto:string lp-denominator:string boost-class-ids:[string])
        @doc "Step 6 — Issue OURO LP triplet **scores only** (Silver/Bronze/Golden class-0). \
            \ Does not create a pool or farm links — wire those in Step 7 (first LP) or manually per new LP line."
        ;;
        ;; WHAT THIS STEP DOES (scores only — no pool, no FVT)
        ;; Creates three class-0 liquidity scores sharing one lp-denominator (full OURO DPTF id):
        ;;   SilverSnakePower  — primary; owns user base-score for the triplet boost chain
        ;;   BronzeSnakePower  — foreign boost-link → Silver
        ;;   GoldenSnakePower  — foreign boost-link → Silver
        ;; Each score also gets a boost-class-link from Step 2 anchor classes.
        ;;
        ;; lp-denominator — full native DPTF id of the OURO pool leg (NOT ticker "OURO"):
        ;;   REPL example: "OURO-98c486052a51"
        ;;   Must match the Farm FVT common-denominator when scores are later admitted to a farm.
        ;;
        ;; boost-class-ids[0..2] — from Step 2 (SnakePower anchor classes).
        ;;
        ;; !! MAINNET: PASTE THESE FROM STEP 2's OUTPUT. DO NOT RECOMPUTE THEM.
        ;; The `UDC_Makeid` forms shown below are the REPL shape, and they are correct ONLY when
        ;; Step 2 ran in the same block -- which is true in the REPL (one prev-block-hash for the
        ;; whole suite) and false on mainnet, where Step 2 is its own transaction. Recomputing here
        ;; yields three ids that do not exist, the triplet wires to nothing, and no test can catch
        ;; it. Step 2's output ends with a ready-to-paste `["silver" "bronze" "golden"]` list for
        ;; exactly this argument.
        ;;
        ;;   0 silver-boost-class-id  e.g. (U|DALOS.UDC_Makeid "SilverSnakePower")
        ;;   1 bronze-boost-class-id  e.g. (U|DALOS.UDC_Makeid "BronzeSnakePower")
        ;;   2 golden-boost-class-id  e.g. (U|DALOS.UDC_Makeid "GoldenSnakePower")
        ;;
        ;; Score ids created (fixed names — first OURO LP line only):
        ;;   (U|DALOS.UDC_Makeid "SilverSnakePower")
        ;;   (U|DALOS.UDC_Makeid "BronzeSnakePower")
        ;;   (U|DALOS.UDC_Makeid "GoldenSnakePower")
        ;;
        ;; AFTER Step 6 — per LP line (full flow: README.md § OURO LP onboarding flow):
        ;;   1. C_Issue class-0 pool (DHOuroLp) with native LP asset-id  ← Step 7
        ;;   2. C_AddScore × 3 — employ triplet on that pool              ← Step 7
        ;;   3. Users stake LP into pool → SCORE user rows update
        ;;   4. C_AddScoreEntity (type 3) on shared Farm FVT                     ← Step 11
        ;;   5. C_AddRewardLink (OURO, multiplet-family-id) on farm    ← Step 11
        ;;
        ;; SECOND OURO LP: repeat score issuance with **new score names** (cannot reuse ids),
        ;; then new pool + C_AddScore × 3 + C_IssueTriplet + C_AddScoreEntity (type 3) on the same farm.
        ;;
        ;; REPL call (after Steps 2–3 anchor classes exist):
        ;; (AQP-BOOT.C_Step6_CreateOuroLpTriplet
        ;;   KST.ANHD
        ;;   KST.ANHD
        ;;   "OURO-98c486052a51"
        ;;   [(U|DALOS.UDC_Makeid "SilverSnakePower") (U|DALOS.UDC_Makeid "BronzeSnakePower") (U|DALOS.UDC_Makeid "GoldenSnakePower")]
        ;; )
        (with-capability (GOV|AQP_BOOT_ADMIN)
            ;;FIXED 2026-09-12: the LENGTH check is enforced HERE, above the binding group.
            ;;It used to sit BELOW a `let` that already did `(at 0 boost-class-ids)`, `(at 1 …)` and
            ;;`(at 2 …)`. A `let` is EAGER, so for a SHORT list those indexes ran first and the
            ;;operator got `Array index out of bounds` instead of the sentence naming the argument.
            ;;The message only ever arrived for a list that was too LONG -- the one case the `at`s
            ;;survive. C_Step9 in this same file is the correctly-ordered twin, so the fix was
            ;;demonstrated in place. A length test needs nothing but the parameter, so it can run
            ;;before anything is derived. Pinned by REPL/modules/DPDC.repl <<DPDC-G10>>.
            (enforce (= (length boost-class-ids) 3) "Step 6 expects boost-class-ids=[silver bronze golden].")
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    ;;
                    (silver-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SILVER))
                    (bronze-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_BRONZE))
                    (golden-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_GOLDEN))
                    ;;
                    (silver-boost-class-id:string (at 0 boost-class-ids))
                    (bronze-boost-class-id:string (at 1 boost-class-ids))
                    (golden-boost-class-id:string (at 2 boost-class-ids))
                )
                ;; [1..2] Silver
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_SILVER BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto silver-id silver-boost-class-id)
                ;; [3..5] Bronze
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_BRONZE BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto bronze-id bronze-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto bronze-id silver-id)
                ;; [6..8] Golden
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_GOLDEN BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto golden-id golden-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto golden-id silver-id)
                ;;
                (format "AQP-BOOT Step 6 done. lp-denominator={}. score-ids=[silver={} bronze={} golden={}]. \
                        \ boost-class-ids-IN=[{} {} {}]. boost-links=[{}->{} {}->{}]. \
                        \ PASTE INTO Step7 ouro-triplet-score-ids (these are the SCORES made here, \
                        \ NOT the Step 2 boost classes of the same name): [\"{}\" \"{}\" \"{}\"]."
                    [
                        lp-denominator
                        silver-id bronze-id golden-id
                        silver-boost-class-id bronze-boost-class-id golden-boost-class-id
                        bronze-id silver-id golden-id silver-id
                        silver-id bronze-id golden-id
                    ]
                )
            )
        )
    )
    (defun C_Step7_CreatePoolsAndScores:string
        (patron:string dh-asset-ids:[string] ouro-lp-asset-id:string dh-score-ids:[string] ouro-triplet-score-ids:[string])
        @doc "Step 7 — Issue six DH pools (class 3 or 4 by entity) plus one class-0 OURO LP pool and assign existing scores. \
            \ All ids are caller-supplied so this step can run after Steps 4–6 in separate transactions. \
            \ Pool aqp-class is fixed per entity (see ;; block). This step does not create FVT links."
        ;;
        ;; POOL MAP (aqp-class is fixed in code — pass the matching native collection id in dh-asset-ids)
        ;; | Pool name         | aqp-class | pass in dh-asset-ids     | Scores attached                                         |
        ;; | DHCodingDivision  | 3 DPSF    | DHCD-… dpsf-id           | TheCodingDivision, SubsidiaryCodingDivision             |
        ;; | DHBloodshed       | 4 DPNF    | DHB-… dpnf-id            | Bloodshed, SubsidiaryBloodshed                          |
        ;; | DHCompany         | 3 DPSF    | E|DH-… dpsf-id           | DemiourgosShareholder, DemiourgosSnakes                 |
        ;; | DHWonderCoach     | 3 DPSF    | DHWC-… dpsf-id           | SubsidiaryWonderCoach + the UI-issued CORE WonderCoach  |
        ;; | DHNosferatu       | 4 DPNF    | DHN-… dpnf-id            | SubsidiaryNosferatu + the UI-issued CORE Nosferatu      |
        ;; | DHBunnies         | 4 DPNF    | KBN-… dpnf-id            | SubsidiaryBunnies                                       |
        ;; | DHOuroLp          | 0 LP      | native LP id             | SilverSnakePower, BronzeSnakePower, GoldenSnakePower    |
        ;;
        ;; dh-asset-ids[0..5] — REPL examples (replace suffix with mainnet hash):
        ;;   0 "DHCD-98c486052a51"
        ;;   1 "DHB-98c486052a51"
        ;;   2 "E|DH-98c486052a51"
        ;;   3 "DHWC-98c486052a51"
        ;;   4 "DHN-98c486052a51"
        ;;   5 "SBN-98c486052a51"   (the Bunnies collection is SBN-, not KBN-)
        ;; ouro-lp-asset-id — e.g. "W|SSTOA-OURO-WSTOA|LP-98c486052a51"
        ;;
        ;; dh-pool-ids[0..5]:
        ;;   [(U|DALOS.UDC_Makeid "DHCodingDivision") (U|DALOS.UDC_Makeid "DHBloodshed") (U|DALOS.UDC_Makeid "DHCompany")
        ;;    (U|DALOS.UDC_Makeid "DHWonderCoach") (U|DALOS.UDC_Makeid "DHNosferatu") (U|DALOS.UDC_Makeid "DHBunnies")]
        ;; ouro-lp-pool-id — (U|DALOS.UDC_Makeid "DHOuroLp")
        ;;
        ;; !! MAINNET, AND THE TWO HALVES OF THIS STEP BEHAVE DIFFERENTLY:
        ;;
        ;;   dh-pool-ids / ouro-lp-pool-id  -- SAFE to recompute with UDC_Makeid. This step CREATES
        ;;      those pools, in this transaction, so the id it derives is the id it makes. The
        ;;      `UDC_Makeid "DHCodingDivision"` forms above are correct on mainnet.
        ;;
        ;;   dh-score-ids / ouro-triplet-score-ids  -- MUST BE PASTED FROM EARLIER OUTPUTS. The
        ;;      nine scores are created in Steps 4 and 5, the three triplet scores in Step 2, all
        ;;      in their own transactions and therefore their own blocks. The `UDC_Makeid` forms
        ;;      below are the REPL shape and are WRONG on mainnet. They look right, they typecheck,
        ;;      and the suite passes -- because the REPL runs every step under one prev-block-hash.
        ;;      Take these ids from the return strings of Steps 2, 4 and 5.
        ;;
        ;; dh-score-ids[0..10] — 0-8 from Steps 4-5; 9-10 are the UI-issued CORE scores:
        ;;   [TheCodingDivision SubsidiaryCodingDivision Bloodshed SubsidiaryBloodshed
        ;;    DemiourgosShareholder DemiourgosSnakes SubsidiaryWonderCoach SubsidiaryNosferatu
        ;;    SubsidiaryBunnies  <core-wondercoach>  <core-nosferatu>]
        ;; ouro-triplet-score-ids[0..2] — from Step 6:
        ;;   [SilverSnakePower BronzeSnakePower GoldenSnakePower]
        ;;
        ;; !! THE CALL TAKES FIVE ARGUMENTS. This example used to show SEVEN -- it still passed
        ;; !! `dh-pool-ids` and `ouro-lp-pool-id`, which were removed when this step started MINTING
        ;; !! those pools and deriving their ids itself. Pasting the old shape gives an arity error,
        ;; !! and the example is the thing an operator actually copies. Corrected 2026-10-06.
        ;;
        ;; REPL call (copy/paste; swap ids for mainnet):
        ;; (AQP-BOOT.C_Step7_CreatePoolsAndScores
        ;;   KST.ANHD
        ;;   ["DHCD-98c486052a51" "DHB-98c486052a51" "E|DH-98c486052a51" "DHWC-98c486052a51" "DHN-98c486052a51" "SBN-98c486052a51"]
        ;;   "W|SSTOA-OURO-WSTOA|LP-98c486052a51"
        ;;   [(U|DALOS.UDC_Makeid "TheCodingDivision") (U|DALOS.UDC_Makeid "SubsidiaryCodingDivision")
        ;;    (U|DALOS.UDC_Makeid "Bloodshed") (U|DALOS.UDC_Makeid "SubsidiaryBloodshed")
        ;;    (U|DALOS.UDC_Makeid "DemiourgosShareholder") (U|DALOS.UDC_Makeid "DemiourgosSnakes")
        ;;    (U|DALOS.UDC_Makeid "SubsidiaryWonderCoach") (U|DALOS.UDC_Makeid "SubsidiaryNosferatu")
        ;;    (U|DALOS.UDC_Makeid "SubsidiaryBunnies")
        ;;    (U|DALOS.UDC_Makeid "WonderCoach") (U|DALOS.UDC_Makeid "Nosferatu")]
        ;;   [(U|DALOS.UDC_Makeid "SilverSnakePower") (U|DALOS.UDC_Makeid "BronzeSnakePower") (U|DALOS.UDC_Makeid "GoldenSnakePower")]
        ;; )
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                ;;FIXED 2026-09-12: all FOUR length checks are enforced HERE, above the binding group.
                ;;They used to sit BELOW a `let` that indexes every one of these lists -- (at 0 dh-score-ids)
                ;;through (at 8 dh-score-ids), and so on. A `let` is EAGER, so for any list that was too
                ;;SHORT the indexes ran first and the operator got `Array index out of bounds` instead of
                ;;the sentence naming which argument was wrong. Six operator-facing messages in this file
                ;;arrived only when a list was too LONG -- the one case the `at`s survive.
                ;;C_Step9 in this same file is the correctly-ordered twin. Length tests need nothing but
                ;;the parameters, so they run before anything is derived.
                ;;Pinned by REPL/modules/DPDC.repl <<DPDC-G10>>.
                    (enforce (= (length dh-asset-ids) 6) "Step 7 expects dh-asset-ids=[coding bloodshed company wondercoach nosferatu bunnies].")
                    (enforce (= (length dh-score-ids) 11) "Step 7 expects dh-score-ids=[coding sub-coding bloodshed sub-bloodshed company-share company-snakes sub-wondercoach sub-nosferatu sub-bunnies core-wondercoach core-nosferatu].")
                    (enforce (= (length ouro-triplet-score-ids) 3) "Step 7 expects ouro-triplet-score-ids=[silver bronze golden].")
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        ;;
                        (asset-coding:string (at 0 dh-asset-ids))
                        (asset-coding-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-coding))
                        (asset-bloodshed:string (at 1 dh-asset-ids))
                        (asset-bloodshed-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-bloodshed))
                        (asset-company:string (at 2 dh-asset-ids))
                        (asset-company-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-company))
                        (asset-wondercoach:string (at 3 dh-asset-ids))
                        (asset-wondercoach-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 3 asset-wondercoach))
                        (asset-nosferatu:string (at 4 dh-asset-ids))
                        (asset-nosferatu-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-nosferatu))
                        (asset-bunnies:string (at 5 dh-asset-ids))
                        (asset-bunnies-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 4 asset-bunnies))
                        ;;
                        ;;POOL IDS ARE DERIVED HERE, NOT PASSED IN. Changed 2026-09-18.
                        ;;They used to be two arguments -- `dh-pool-ids` (6) and `ouro-lp-pool-id` --
                        ;;which the caller had to supply. But this step MINTS these seven pools, from
                        ;;the very name literals used in the C_Issue calls below, in this transaction.
                        ;;`UDC_Makeid` on the same literal in the same transaction therefore returns
                        ;;exactly the id C_Issue is about to create. Passing them in could only ever
                        ;;match or be wrong; it could never be MORE right.
                        ;;
                        ;;Removing them takes seven values off the caller, removes one of the four
                        ;;length guards, and removes an entire class of operator error on mainnet.
                        ;;What remains as arguments is precisely what this step CANNOT know: the six
                        ;;live collection assets, and the twelve scores created in earlier blocks.
                        ;;THE POOL OWNERS ARE RESOLVED FROM THE ASSET, NOT READ FROM THE POOL ROW.
                        ;;
                        ;;FIXED 2026-10-06. These seven were `(AQP-POOL.URC_AqpOwnerKonto pool-X)` --
                        ;;a read of `AQP|T|Pool` for a pool THIS TRANSACTION HAS NOT CREATED YET. A
                        ;;Pact `let` is EAGER, so all seven ran before the `C_Issue` calls in the body
                        ;;below, and the step aborted on the first one:
                        ;;
                        ;;    No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: DHCodingDi...
                        ;;
                        ;;Step 7 could therefore never have succeeded, on any chain, since the day it
                        ;;was written.
                        ;;
                        ;;THE VALUE IS IDENTICAL, which is why this is a fix and not a workaround:
                        ;;`URC_AqpOwnerKonto` is DEFINED as
                        ;;`(URC_AqpOwnerKontoFromClassAndAsset (UR_AQP|PoolAqpClass p) (UR_AQP|PoolAssetId p))`
                        ;;-- it resolves the governor from the pool's class and asset, having first
                        ;;read those two fields off the row. We already hold both as literals here, so
                        ;;the row lookup is the only thing being removed. The sibling resolver is
                        ;;documented for exactly this case: "issue-time or PRE-POOL-ROW".
                        ;;
                        ;;These are now the same bindings the `C_Issue` executor uses one block below,
                        ;;which is also the honest statement of the fact: the pool's governor IS the
                        ;;asset's governor.
                        (pool-coding:string (ref-U|DALOS::UDC_Makeid "DHCodingDivision"))
                        (pool-coding-owner:string asset-coding-owner)
                        (pool-bloodshed:string (ref-U|DALOS::UDC_Makeid "DHBloodshed"))
                        (pool-bloodshed-owner:string asset-bloodshed-owner)
                        (pool-company:string (ref-U|DALOS::UDC_Makeid "DHCompany"))
                        (pool-company-owner:string asset-company-owner)
                        (pool-wondercoach:string (ref-U|DALOS::UDC_Makeid "DHWonderCoach"))
                        (pool-wondercoach-owner:string asset-wondercoach-owner)
                        (pool-nosferatu:string (ref-U|DALOS::UDC_Makeid "DHNosferatu"))
                        (pool-nosferatu-owner:string asset-nosferatu-owner)
                        (pool-bunnies:string (ref-U|DALOS::UDC_Makeid "DHBunnies"))
                        (pool-bunnies-owner:string asset-bunnies-owner)
                        (pool-ouro-lp:string (ref-U|DALOS::UDC_Makeid "DHOuroLp"))
                        ;;
                        (score-coding:string (at 0 dh-score-ids))
                        (score-sub-coding:string (at 1 dh-score-ids))
                        (score-bloodshed:string (at 2 dh-score-ids))
                        (score-sub-bloodshed:string (at 3 dh-score-ids))
                        (score-company-share:string (at 4 dh-score-ids))
                        (score-company-snakes:string (at 5 dh-score-ids))
                        (score-sub-wondercoach:string (at 6 dh-score-ids))
                        (score-sub-nosferatu:string (at 7 dh-score-ids))
                        ;;THE TWO CORE SCORES, added 2026-10-06. They are NOT created by any boot step --
                        ;;the owner issues them from the UI, because they are deliberately NOT DEB-enhanced
                        ;;and carry hand-built weight tables (WonderCoach: per-nonce, rarity x set
                        ;;completeness; Nosferatu: one rarity worth twice the last). Steps 4-5 make the nine
                        ;;Subsidiary/primary scores; these two ride in beside them so the pool that stakes
                        ;;their collection scores BOTH -- the subsidiary weighting and the core one.
                        ;;Passed in rather than derived: UDC_Makeid would be wrong, exactly as it is for the
                        ;;other nine, because they were issued in their own blocks.
                        (score-core-wondercoach:string (at 9 dh-score-ids))
                        (score-core-nosferatu:string (at 10 dh-score-ids))
                        (score-sub-bunnies:string (at 8 dh-score-ids))
                        (score-silver:string (at 0 ouro-triplet-score-ids))
                        (score-bronze:string (at 1 ouro-triplet-score-ids))
                        (score-golden:string (at 2 ouro-triplet-score-ids))
                        ;;The LP pool's executor is the LP token's owner konto -- read, not assumed.
                        (ouro-lp-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 0 ouro-lp-asset-id))
                    )
                    ;;
                    ;; [1] DHCodingDivision — aqp-class 3 (DPSF)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-coding-owner "DHCodingDivision" asset-coding 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-coding)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-sub-coding)
                    ;; [2] DHBloodshed — aqp-class 4 (DPNF)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bloodshed-owner "DHBloodshed" asset-bloodshed 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-sub-bloodshed)
                    ;; [3] DHCompany — aqp-class 3 (DPSF)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-company-owner "DHCompany" asset-company 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-share)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-snakes)
                    ;; [4] DHWonderCoach — aqp-class 3 (DPSF)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-wondercoach-owner "DHWonderCoach" asset-wondercoach 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-sub-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-core-wondercoach)
                    ;; [5] DHNosferatu — aqp-class 4 (DPNF)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-nosferatu-owner "DHNosferatu" asset-nosferatu 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-sub-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-core-nosferatu)
                    ;; [6] DHBunnies — aqp-class 4 (DPNF)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bunnies-owner "DHBunnies" asset-bunnies 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bunnies-owner pool-bunnies score-sub-bunnies)
                    ;; [7] DHOuroLp — aqp-class 0 (LP); triplet from Step 6 — see Step 6 ;; for OURO LP flow
                    (ref-TS02-C3::AQP-POOL|C_Issue patron ouro-lp-asset-owner "DHOuroLp" ouro-lp-asset-id 0)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-silver)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-bronze)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-golden)
                    ;;
                    (format "AQP-BOOT Step 7 done. pool-ids=[coding={} bloodshed={} company={} wondercoach={} nosferatu={} bunnies={} ouro-lp={}]. ouro-lp-asset-id={}. score-slots-wired=14. NEXT=Step8:C_Step8_IssueFvtEntities."
                        [
                            pool-coding pool-bloodshed pool-company pool-wondercoach pool-nosferatu pool-bunnies pool-ouro-lp
                            ouro-lp-asset-id
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step7b_CreateStoicismPool:string
        (patron:string stoicism-dptf-id:string stoic-power-score-id:string)
        @doc "Step 7b — The one pool Step 7 never made. Issues <StoicismPool> at aqp-class 1 \
            \ (non-LP true fungible) over the STOICISM DPTF and employs the existing StoicPower \
            \ score in it. Step 7 builds pools for the six DH collections and the OURO LP; \
            \ StoicPower is a true-fungible score over a plain token and belongs to neither \
            \ group, so it was left with no pool at all -- the only score on chain in that state. \
            \ NEXT=Step8b (the vault), then Step9b (admit), then Step12b (reward link)."
        ;;
        ;; INPUT
        ;;   stoicism-dptf-id    — the STOICISM DPTF id (the token users stake)
        ;;   stoic-power-score-id — the EXISTING StoicPower score, carried from its issue tx
        ;;
        ;; WHY NOT `C_IssueGenericEarningVault`, WHICH DOES ALL OF THIS IN ONE CALL:
        ;;   because it MINTS ITS OWN SCORE (`<name>Score`). StoicPower already exists, with its
        ;;   own weighting, and the request is to build a pool FOR IT. Calling the generic vault
        ;;   would stand up a second, empty `StoicismScore` beside it and leave StoicPower exactly
        ;;   as orphaned as it is now. The generic function remains the right tool for a vault
        ;;   that has no score yet; this is the variant for one that does.
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_STOICISM))
                        ;;THE STAKED ASSET'S OWNER, DERIVED -- not read from the pool row, which this
                        ;;transaction has not created yet. Step 7 aborted for exactly that reason on
                        ;;every chain until 2026-10-06: a Pact `let` is EAGER, so a read of
                        ;;`AQP|T|Pool` for a pool created later in the same body runs first and fails.
                        ;;`URC_AqpOwnerKontoFromClassAndAsset` is documented for the pre-pool-row case
                        ;;and resolves the same value the row would have held.
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                BOOT|POOL_CLASS_TF stoicism-dptf-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_STOICISM stoicism-dptf-id BOOT|POOL_CLASS_TF)
                    ;;The executor on C_AddScore is the ASSET's owner, matching the issue above and
                    ;;`AQP-FVT|C_IssueGenericEarningVault`'s own sequence -- a vault operator may
                    ;;stake a token somebody else issued, so this is not necessarily `patron`.
                    (ref-TS02-C3::AQP-POOL|C_AddScore
                        patron stake-asset-owner pool-id stoic-power-score-id)
                    (format "AQP-BOOT Step 7b done. pool={} asset={} score={}. NEXT=Step8b:C_IssueLateFvtEntities."
                        [pool-id stoicism-dptf-id stoic-power-score-id]
                    )
                )
            )
        
        ))
    (defun C_Step8_IssueFvtEntities:string
        (patron:string owner-konto:string lp-denominator:string)
        @doc "Step 8 — Issue five production FVT entities (C_Issue only). \
            \ OuroLpFarm class 0 when lp-denominator non-empty (same OURO DPTF id as Step 6). \
            \ Four class-1 vault treasuries with common-denominator '|'. \
            \ Product names say Treasury; they are issued at fvt-class 1. \
            \ !! 2026-09-19: TWO SOVEREIGN ADMISSION RULES DISAGREE ABOUT WHAT CLASS 1 MEANS. \
            \ URC_ScoreClassMatchesFvtClass (05_FVT.pact) says vault(1) admits score-class 1/3/4 \
            \ = TF/SF/NF and treasury(2) admits 2 = OF. URC_TripletCategoryMatchesFvtClass \
            \ (02_SCORE.pact) says VAULT_TF<->1 and TREASURY_SF_NF<->2, i.e. vault = TF only and \
            \ treasury = SF/NF. The schema comment at 05_FVT.pact:580 reads 0=Farm 1=Vault \
            \ 2=Treasury. Owner intent (2026-09-19): vaults take TF and OF, treasuries take SF \
            \ and NF -- which the TRIPLET rule matches and the SCORE rule does not. \
            \ This step issues four entities NAMED Treasury at class 1, and Step 9 links SF/NF \
            \ subsidiary scores to them; that passes only because the score rule permits 3/4 at \
            \ class 1. UNRESOLVED -- do not treat either rule as authoritative until ruled on. \
            \ NEXT=Step9 vault score links, Steps 10–11 farm triplet — pass fvt-ids from this output."
        ;;
        ;; INPUT
        ;;   patron, owner-konto — FVT owner (REPL: KST.ANHD)
        ;;   lp-denominator — full OURO DPTF id for OuroLpFarm; pass \"\" to skip farm (vault-only bootstrap)
        ;; OUTPUT — fvt-ids ×6 (farm skipped → echo farm=skipped)
        ;; REPL: see 2_CITIZEN/Stage_02/README_AQP_BOOT.md § Steps 8–12
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (farm-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_OURO_LP_FARM))
                    (sub-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SUBSIDIARY_TREASURY))
                    (coding-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CODING_TREASURY))
                    (snakes-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SNAKES_TREASURY))
                    (shares-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SHARES_TREASURY))
                    (bloodshed-treasury-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_BLOODSHED_TREASURY))
                )
                (if (!= lp-denominator "")
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_OURO_LP_FARM 0 lp-denominator)
                    true
                )
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SUBSIDIARY_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CODING_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SNAKES_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_SHARES_TREASURY 2 BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_BLOODSHED_TREASURY 2 BOOT|TREASURY_COMMON)
                (format "AQP-BOOT Step 8 done. fvt-ids=[farm={} sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={} bloodshed-treasury={}]. NEXT=Step9:C_AddScoreEntity."
                    [
                        (if (!= lp-denominator "") farm-id "skipped")
                        sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        bloodshed-treasury-id
                    ]
                )
            )
        )
    )
    (defun C_Step8b_IssueLateFvtEntities:string
        (patron:string owner-konto:string)
        @doc "Step 8b — The three FVT entities Step 8 never issued. NosferatuTreasury and \
            \ WonderCoachTreasury at fvt-class 2 (treasury), matching the four Step 8 issued for \
            \ the other collection cores; StoicismVault at fvt-class 1 (vault), because \
            \ StoicPower is a true fungible and treasury admits only SF/NF. All three take the \
            \ BAR common denominator -- only a farm carries a real one. \
            \ SAFE TO RUN AFTER STEP 8: these are three NEW names, so nothing collides. \
            \ NEXT=Step9b with the three ids below."
        ;;
        ;; INPUT — patron, owner-konto (the FVT owner; the same account Step 8 used)
        ;; OUTPUT — three fvt-ids, to be pasted into Step 9b AND Step 12b
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (nosferatu-treasury-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_NOSFERATU_TREASURY))
                    (wondercoach-treasury-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_WONDERCOACH_TREASURY))
                    (stoicism-vault-id:string
                        (ref-U|DALOS::UDC_Makeid BOOT|FVT_STOICISM_VAULT))
                )
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_NOSFERATU_TREASURY BOOT|FVT_CLASS_TREASURY BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_WONDERCOACH_TREASURY BOOT|FVT_CLASS_TREASURY BOOT|TREASURY_COMMON)
                (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                    BOOT|FVT_STOICISM_VAULT BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                (format "AQP-BOOT Step 8b done. fvt-ids=[nosferatu-treasury={} wondercoach-treasury={} stoicism-vault={}]. NEXT=Step9b:C_AddLateFvtScoreEntities."
                    [nosferatu-treasury-id wondercoach-treasury-id stoicism-vault-id]
                )
            )
        )
    )
    (defun C_Step9_AddFvtScoreEntities:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string subsidiary-score-ids:[string] coding-score-id:string snakes-score-id:string shares-score-id:string bloodshed-score-id:string)
        @doc "Step 9 — Admit score entities (type 1) on vault/treasury FVT entities only. \
            \ SubsidiaryTreasury: five subsidiary scores. \
            \ CodingDivisionTreasury: TheCodingDivision. SnakesTreasury: DemiourgosSnakes. \
            \ CompanySharesTreasury: DemiourgosShareholder. BloodshedTreasury: Bloodshed \
            \ (the PURE score from Step 4, not the subsidiary -- that one is in the five). \
            \ Farm OURO LP triplet is wired in Step 11."
        ;;
        ;; INPUT — fvt-ids from Step 8 output; score ids from Steps 4–5
        ;; REPL: see 2_CITIZEN/Stage_02/README_AQP_BOOT.md § Steps 8–12
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    )
                    (enforce (= (length subsidiary-score-ids) 5) "Step 9 expects subsidiary-score-ids×5.")
                    (map
                        (lambda (score-id:string)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id BOOT|SCORE_ENTITY_SCORE score-id)
                        )
                        subsidiary-score-ids
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id BOOT|SCORE_ENTITY_SCORE coding-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id BOOT|SCORE_ENTITY_SCORE snakes-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id BOOT|SCORE_ENTITY_SCORE shares-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id BOOT|SCORE_ENTITY_SCORE bloodshed-score-id)
                    (format "AQP-BOOT Step 9 done. score-entities=[sub=5 coding=1 snakes=1 shares=1]. fvt-ids=[sub-treasury={} coding-treasury={} snakes-treasury={} shares-treasury={}]. NEXT=Step10:C_IssueMultipletFamily."
                        [
                            sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step9b_AddLateFvtScoreEntities:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string core-nosferatu-score-id:string core-wondercoach-score-id:string stoic-power-score-id:string)
        @doc "Step 9b — Admit the three late scores (score-entity type 1) on the three Step 8b \
            \ entities: NosferatuDracula -> NosferatuTreasury, WonderCoach -> WonderCoachTreasury, \
            \ StoicPower -> StoicismVault. Independent of Step 9, which admits the nine scores \
            \ the boot ladder itself created. \
            \ A SCORE MAY BE ADMITTED ONCE: fvt-link is written once and never re-pointed, so \
            \ running this twice aborts rather than moving anything."
        ;;
        ;; INPUT — fvt-ids from Step 8b's output; the three score ids from their issue txs
        ;;
        ;; HARD PRECONDITION — EVERY SCORE HERE MUST ALREADY BE EMPLOYED IN A POOL.
        ;;   CORRECTED 2026-10-08. This note used to say Step 7b "must have run, or it has no
        ;;   pool and the aggregate still refuses its stakes" -- i.e. that admitting a pool-less
        ;;   score merely under-earns. It does not. It ABORTS:
        ;;
        ;;     No value found in table ouronet-ns.AQP-POOL_AQP|T|Pool for key: |
        ;;
        ;;   `URC_ResolveScoreEntitySwpair` (05_FVT.pact:1334) binds
        ;;   `(asset-id (UR_AQP|PoolAssetId pool-id))` in an EAGER `let`, so the pool row is read
        ;;   even at fvt-class 1/2 where the value is never used. A BAR pool-link is therefore
        ;;   fatal at admission, not at earning time.
        ;;
        ;;   On chain the two core scores are already pooled by Step 7; StoicPower is not, so
        ;;   STEP 7b MUST LAND BEFORE THIS STEP. Found by the REPL fixture, which minted the three
        ;;   scores and went straight here -- the error above is verbatim from that run.
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto nosferatu-treasury-id)
                        nosferatu-treasury-id BOOT|SCORE_ENTITY_SCORE core-nosferatu-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto wondercoach-treasury-id)
                        wondercoach-treasury-id BOOT|SCORE_ENTITY_SCORE core-wondercoach-score-id)
                    (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id BOOT|SCORE_ENTITY_SCORE stoic-power-score-id)
                    (format "AQP-BOOT Step 9b done. admitted=[{}->{} {}->{} {}->{}]. NEXT=Step12b:C_AddLateFvtRewardLinks."
                        [
                            core-nosferatu-score-id nosferatu-treasury-id
                            core-wondercoach-score-id wondercoach-treasury-id
                            stoic-power-score-id stoicism-vault-id
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step10_IssueMultipletFamily:string
        (patron:string ouro-id:string auryn-id:string elite-auryn-id:string ats-0-1-id:string ats-1-2-id:string)
        @doc "Step 10 — Issue chain-wide MultipletFamily (rank 3) for OURO→Auryn→Elite-Auryn Coil/Curl ladder. \
            \ INPUT: live DPTF ids + ATS pair ids (token-0 RT on ats-0-1; token-1 RBT/RT; token-2 RBT)."
        ;;
        ;; family-id = F|ouro-id|auryn-id|elite-auryn-id (deterministic — pass to Step 11)
        ;; REPL: ouro-id, auryn-id, elite-auryn-id from DALOS; ats ids from deployed ATS pairs
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (family-id:string (concat ["F" "|" ouro-id "|" auryn-id "|" elite-auryn-id]))
                )
                (ref-TS02-C3::AQP-FVT|C_IssueMultipletFamily
                    patron patron ouro-id auryn-id elite-auryn-id ats-0-1-id ats-1-2-id
                )
                (format "AQP-BOOT Step 10 done. multiplet-family-id={}. tokens=[ouro={} auryn={} elite={}] ats=[{} {}]. NEXT=Step11:C_IssueTriplet+AddScoreEntity."
                    [family-id ouro-id auryn-id elite-auryn-id ats-0-1-id ats-1-2-id]
                )
            )
        )
    )
    (defun C_Step11_WireFarmTriplet:string
        (patron:string farm-id:string bronze-score-id:string silver-score-id:string golden-score-id:string ouro-id:string multiplet-family-id:string)
        @doc "Step 11 — Issue triplet bundle, admit to OuroLpFarm (type 3), register OURO MULTIPLET_BASE reward. \
            \ Skip when farm-id empty or 'skipped'. INPUT: score ids from Step 6; family id from Step 10 echo."
        ;;
        ;; triplet-id = T|bronze|silver|golden (deterministic from score ids)
        ;; REPL: farm-id from Step 8; ouro-id = lp-denominator; multiplet-family-id from Step 10
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (wire-farm:bool
                            (and
                                (!= farm-id "")
                                (!= farm-id "skipped")
                            )
                        )
                        (triplet-id:string (concat ["T" "|" bronze-score-id "|" silver-score-id "|" golden-score-id]))
                    )
                    (if wire-farm
                        (do
                            (ref-TS02-C3::AQP-SCR|C_IssueTriplet patron patron bronze-score-id silver-score-id golden-score-id)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron (ref-FVT::UR_FVT|OwnerKonto farm-id) farm-id BOOT|SCORE_ENTITY_TRIPLET triplet-id)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto farm-id) farm-id [ouro-id] false multiplet-family-id false)
                        )
                        true
                    )
                    (format "AQP-BOOT Step 11 done. farm={} triplet-id={} multiplet-family-id={} ouro-reward={}. NEXT=Step12:C_AddRewardLink."
                        [
                            (if wire-farm farm-id "skipped")
                            (if wire-farm triplet-id "skipped")
                            (if wire-farm multiplet-family-id "skipped")
                            (if wire-farm ouro-id "skipped")
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step12_AddFvtRewardLinks:string
        (patron:string sub-treasury-id:string coding-treasury-id:string snakes-treasury-id:string shares-treasury-id:string bloodshed-treasury-id:string reward-auryn-id:string reward-ouroboros-id:string reward-wstoa-id:string)
        @doc "Step 12 — Register reward tokens on treasury FVT entities via C_AddRewardLink (multiplet-family-id BAR). \
            \ SubsidiaryTreasury, SnakesTreasury → Auryn. CodingDivisionTreasury → Wstoa. \
            \ CompanySharesTreasury → Ouroboros. BloodshedTreasury → Auryn AND Wstoa (the only \
            \ multi-reward FVT here). Farm OURO + family is Step 11."
        ;;
        ;; INPUT — fvt-ids from Step 8; reward DPTF ids from live chain
        ;; REPL: AURYN-98c486052a51, DALOS::UR_OuroborosID, DALOS::UR_WrappedStoaID
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto sub-treasury-id) sub-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto coding-treasury-id) coding-treasury-id [reward-wstoa-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto snakes-treasury-id) snakes-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto shares-treasury-id) shares-treasury-id [reward-ouroboros-id] false bar false)
                    ;;BloodshedTreasury earns TWO tokens -- owner ruling 2026-09-19: "add wstoa and
                    ;;auryn for now on the pure bloodshed score vault". It is the only FVT here with
                    ;;more than one reward; the other four take a single token each.
                    ;;
                    ;;This is supported by construction, not a workaround: FVT|T|RPS|Global is keyed
                    ;;`fvt-id | dptf-id` (RPS::UCk_RpsGlobal), so reward state is per (FVT, token) and
                    ;;UR_FVT|EnabledRewardCount exists to count them. Two links are two rows.
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-wstoa-id] false bar false)
                    ;;LABELLING FIXED 2026-09-18. This read
                    ;;  reward-links=[sub={} coding={} snakes={} shares={}]
                    ;;fed with the REWARD TOKEN ids, so `sub=<auryn-id>` looked like it was naming the
                    ;;sub-treasury when it was naming what the sub-treasury was linked TO -- and the
                    ;;same three reward ids were then printed again under `rewards=`. Arity was always
                    ;;correct; the labels were not, and the treasury ids the links actually attach to
                    ;;did not appear at all. Now each link is printed as the PAIR it is.
                    (format "AQP-BOOT Step 12 done. reward-links=[{}<-auryn {}<-wstoa {}<-auryn {}<-ouroboros {}<-auryn+wstoa]. rewards=[auryn={} wstoa={} ouroboros={}]. Bootstrap complete — ready for inject/stake/collect."
                        [
                            sub-treasury-id coding-treasury-id snakes-treasury-id shares-treasury-id
                            bloodshed-treasury-id
                            reward-auryn-id reward-wstoa-id reward-ouroboros-id
                        ]
                    )
                )
            )
        
        ))

    (defun C_Step12b_AddLateFvtRewardLinks:string
        (patron:string nosferatu-treasury-id:string wondercoach-treasury-id:string stoicism-vault-id:string nosferatu-reward-id:string wondercoach-reward-id:string stoicism-reward-id:string)
        @doc "Step 12b — Register one reward token on each Step 8b entity. \
            \ NOT OPTIONAL: an employed score whose FVT has no enabled reward token makes every \
            \ stake abort in the FVT pipeline (05_FVT.pact:1210), so Steps 7b/8b/9b without this \
            \ one build three aggregators nobody can stake into. \
            \ THE REWARD TOKENS ARE PARAMETERS, NOT BAKED IN. Step 12 hardcodes its mapping \
            \ (sub/snakes->Auryn, coding->Wstoa, shares->Ouroboros, bloodshed->both) because \
            \ those were ruled on. Only the Stoicism one has been: owner, 2026-10-08 -- stake \
            \ Stoicism, earn WSTOA. What NosferatuTreasury and WonderCoachTreasury should pay \
            \ has not, so this step asks rather than guessing."
        ;;
        ;; INPUT — fvt-ids from Step 8b; three reward DPTF ids chosen by the operator
        ;;   stoicism-reward-id — WSTOA, per the owner ruling above
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto nosferatu-treasury-id)
                        nosferatu-treasury-id [nosferatu-reward-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto wondercoach-treasury-id)
                        wondercoach-treasury-id [wondercoach-reward-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [stoicism-reward-id] false bar false)
                    (format "AQP-BOOT Step 12b done. reward-links=[{}<-{} {}<-{} {}<-{}]. The three late entities are now stakeable. NEXT=Step13:C_Step13_CreateCustodiansVault."
                        [
                            nosferatu-treasury-id nosferatu-reward-id
                            wondercoach-treasury-id wondercoach-reward-id
                            stoicism-vault-id stoicism-reward-id
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step13_CreateCustodiansVault:string
        (patron:string owner-konto:string custodians-dpsf-id:string ouro-id:string multiplet-family-id:string)
        @doc "Step 13 — stand up the Custodians DELEGATED-STAKING vault: three quintessence score \
            \ MODELS (bronze/silver/golden) + the triplet model every agency instantiates, a class-0 \
            \ FVT, a MULTIPLET_BASE OURO reward on the Step-10 ladder, the HETEROGENEOUS quality \
            \ split, the DSA template, and the pool the Custodians SFT stakes into. \
            \ Issues NO agency — that is Step 14, once per operator."
        ;;
        ;; INPUT
        ;;   custodians-dpsf-id  — the live Custodians DPSF collection id (REPL: DHOC-98c486052a51)
        ;;   ouro-id             — OURO DPTF id; BOTH the FVT common-denominator and the reward token
        ;;   multiplet-family-id — from Step 10. MUST be the OURO|AURYN|ELITEAURYN family: the
        ;;                         quality split routes per-mille across t0/t1/t2 OF THIS LADDER, so
        ;;                         a different family silently redirects every payout.
        ;; OUTPUT — fvt-id and the four model ids. Step 14 needs ONLY fvt-id now: it reads the
        ;;          triplet model off the vault template rather than being handed it.
        ;;
        ;; ORDER IS FORCED, not stylistic:
        ;;   * C_SetQualitySplit's own guard (04_RPS.pact UEV_QualitySplitContext) demands the reward
        ;;     link already exist, BE MULTIPLET_BASE, and carry an ACTIVE family. A reward link is
        ;;     MULTIPLET_BASE precisely when C_AddRewardLink is passed a family id instead of BAR.
        ;;     So: family (Step 10) -> reward link -> split. It cannot be reordered.
        ;;   * C_DefineDelegationVault requires the FVT to exist and be class 0, owned by patron.
        ;;   * NO POOL IS ISSUED HERE since V60. Leg 8 below records why: the agency's pool is
        ;;     issued BY the agency, stamped, in Step 14.
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_CUSTODIANS_VAULT))
                        (bronze-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_BRONZE))
                        (silver-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_SILVER))
                        (golden-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_GOLDEN))
                        (triplet-model-id:string (ref-U|DALOS::UDC_Makeid BOOT|MODEL_CUSTODIANS_TRIPLET))
                        (og-boost-class-id:string (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS))
                        ;;Anchor executor = the anchored SFT collection's owner, read not assumed.
                        (custodians-dpsf-owner:string
                            (ref-ANK::URC_AnchorableAssetOwner custodians-dpsf-id [false true]))
                    )
                    ;; 1. the OG-Founder ANCHOR (+5%) and the boost class it creates. `acnoi` true means
                    ;;    the next argument is a NAME to create rather than an existing class id.
                    ;;    Issued once, here: the class is shared by every agency's scores (Step 14
                    ;;    links them), which is what makes the 5% apply to a user's WHOLE staked
                    ;;    quintessence rather than only the golden lane.
                    (ref-TS02-C3::AQP-ANK|C_IssueSemiFungibleAnchor patron custodians-dpsf-owner BOOT|CUSTODIANS_OG_ANCHOR
                        custodians-dpsf-id true BOOT|CUSTODIANS_OG_BOOST_CLASS
                        BOOT|CUSTODIANS_ANK_PRECISION BOOT|CUSTODIANS_OG_PROMILE BOOT|CUSTODIANS_OG_NONCE)
                    ;; 2. the three single models — score-class 3 (SemiFungible); v1 models are SF-only.
                    ;;    Each carries og-boost-class-id, so every score minted from them is boost-linked
                    ;;    AT ISSUE by the vault's rule. The agency never chooses.
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_BRONZE
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_BRONZE BOOT|CUSTODIANS_VALUE_BRONZE og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_SILVER
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_SILVER BOOT|CUSTODIANS_VALUE_SILVER og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_GOLDEN
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_GOLDEN BOOT|CUSTODIANS_VALUE_GOLDEN og-boost-class-id)
                    ;; 3. the triplet model — what every agency instantiates, so all agencies score alike
                    (ref-TS02-C3::AQP-SCR|C_CombineTripletScoreModel patron patron BOOT|MODEL_CUSTODIANS_TRIPLET
                        bronze-model-id silver-model-id golden-model-id)
                    ;; 4. the class-0 FVT. common-denominator is a REAL DPTF here, not BAR: DSA capture
                    ;;    arithmetic is denominated in it, which is the whole reason class 1/2 is refused.
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CUSTODIANS_VAULT 0 ouro-id)
                    ;; 5. MULTIPLET_BASE reward — the family id is what makes it so
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [ouro-id] false multiplet-family-id false)
                    ;; 6. the heterogeneous split across the OURO|AURYN|ELITEAURYN ladder
                    (ref-TS02-C3::AQP-FVT|C_SetQualitySplit patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id ouro-id
                        BOOT|REWARD_MODE_HETEROGENEOUS
                        BOOT|CUSTODIANS_SPLIT_BRONZE BOOT|CUSTODIANS_SPLIT_SILVER BOOT|CUSTODIANS_SPLIT_GOLDEN)
                    ;; 7. the DSA template — unit-score sets the node bar AND, at half, the agency bar
                    ;;    multiplet-family-id is the PureV39 LADDER PIN: every MULTIPLET_BASE lane added
                    ;;    to this vault afterwards must name this same family. Step 5's lane above already
                    ;;    does -- it is the SAME binding -- and it is admitted before the pin exists
                    ;;    anyway, which is why the order of 5 and 7 does not matter. A PLAIN lane (say a
                    ;;    flat VESTA line paid across the whole score, regardless of rung) carries no
                    ;;    family and is admissible at any point.
                    (ref-TS02-C3::AQP-DSA|C_DefineDelegationVault patron patron fvt-id triplet-model-id
                        BOOT|CUSTODIANS_UNIT_SCORE multiplet-family-id)
                    ;; 8. THE SHARED `CustodiansPool` IS NO LONGER CREATED, and its absence is the
                    ;;    structural half of V60's agency-pool fix.
                    ;;
                    ;;    It used to be issued here through `AQP-POOL|C_Issue` -- an ORDINARY pool,
                    ;;    carrying no delegation columns -- and handed to Step 14 as a parameter. One
                    ;;    pool, named after the VAULT, shared by every agency the vault would ever
                    ;;    have. That is what left the first agency's operator collateral unlocked
                    ;;    (`delegation-floor` 0.0 short-circuits `UEV_DelegationFloorOk` to true), and
                    ;;    it is why the live pool is called `CustodiansPool` rather than
                    ;;    `AncientHoldingsPool`.
                    ;;
                    ;;    Step 14 now calls `AQP-DSA|CC_IssueAgency`, which issues ONE pool PER AGENCY
                    ;;    through `AQP|XE_IssueDelegationPool` -- stamping fvt + operator + floor as it
                    ;;    creates it -- and names it `<agency-name>Pool`. So there is nothing left for
                    ;;    this leg to make: a pool created here could only be the ordinary, shared,
                    ;;    unstamped kind, and nothing would consume it.
                    ;;
                    ;;    THE LIVE `CustodiansPool` IS NOT ABANDONED. It still holds the existing
                    ;;    AncientHoldings agency's scores and stakes, and `Deploy/PureV60/`'s backfill
                    ;;    stamps it in place. This removal governs FUTURE boots only; code cannot
                    ;;    reach back, which is why the repair is a data transaction and not this edit.
                    (format "AQP-BOOT Step 13 done. fvt={} triplet-model={} models=[bronze={} silver={} golden={}] og-boost-class={} (+5%% on nonce 4) unit-score={} (agency gate {}). Each agency now brings its OWN stamped pool -- Step 14 issues it. NEXT=Step13a:C_Step13a_ConfigureDsaOracleGlobals -- RUN IT WITH external-oracle-on=false BEFORE any agency opens, or every agency captures ZERO: the switch DEFAULTS TO TRUE and TRUE with no oracle write means an effective capture of 0."
                        [
                            fvt-id triplet-model-id
                            bronze-model-id silver-model-id golden-model-id
                            (ref-U|DALOS::UDC_Makeid BOOT|CUSTODIANS_OG_BOOST_CLASS)
                            BOOT|CUSTODIANS_UNIT_SCORE (/ (dec BOOT|CUSTODIANS_UNIT_SCORE) 2.0)
                        ]
                    )
                )
            )
        
        ))
    (defun C_Step13a_ConfigureDsaOracleGlobals:string
        (patron:string executor:string external-oracle-on:bool oracle-validity-seconds:integer)
        @doc "Step 13a — set the two GLOBAL DSA oracle knobs: the external-oracle switch and the \
            \ freshness window. SINGULAR AND PROTOCOL-WIDE -- not per vault, not per agency -- so \
            \ it runs once for the whole system, and it runs BEFORE the first agency opens."
        ;;
        ;; INPUT
        ;;   external-oracle-on      — true  => an agency captures only while its last oracle write
        ;;                              is fresher than the window below; with no write, or a stale
        ;;                              one, it captures ZERO.
        ;;                              false => oracling is bypassed system-wide and every agency
        ;;                              captures its STORED weight.
        ;;   oracle-validity-seconds — the freshness horizon. 90000 (25h) is the designed value: a
        ;;                              daily reporter that runs an hour late still counts.
        ;;
        ;; WHY THIS STEP EXISTS WHEN THE DEFAULTS ARE ALREADY CORRECT. RPS reads both knobs with
        ;; `with-default-read`, defaulting to {external-oracle: true, oracle-validity: 25h}, so a
        ;; system where this has never run already behaves correctly and NOTHING HERE IS REQUIRED
        ;; for correctness. What a default cannot do is be turned OFF -- and OFF is the setting a
        ;; vault needs on the day it opens, because ON plus no oracle write means the first agency
        ;; captures nothing. Run it with `false` to commission the vault, then Step 13b + 14b, then
        ;; run it again with `true` once a reporter is actually writing. Idempotent in both
        ;; directions; it writes one single-row config and reads nothing per-agency.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                )
                ;; 1. the switch. OFF ⇒ stored weight captures; ON ⇒ the freshness gate applies.
                (ref-TS02-C3::AQP-DSA|A_ToggleExternalOracle patron executor external-oracle-on)
                ;; 2. the window. Set second: it is meaningless while the switch is off, and
                ;;    setting it first would leave a tx where the horizon moved for nobody.
                (ref-TS02-C3::AQP-DSA|A_SetOracleValidity patron executor oracle-validity-seconds)
                (format "AQP-BOOT Step 13a done. external-oracle={} oracle-validity={}s ({}h). {} NEXT=Step14:CC_Step14_OpenCustodiansAgency while oracling is OFF. Step13b is for LATER: it registers the reporter guard AND arms the staleness clock in one inseparable operation, so running it before a reporter exists zeroes every agency."
                    [
                        external-oracle-on oracle-validity-seconds
                        (round (/ (dec oracle-validity-seconds) 3600.0) 2)
                        (if external-oracle-on
                            "Agencies now capture ONLY on a fresh oracle write -- capture is 0 until one lands."
                            "Oracling BYPASSED -- every agency captures its stored weight, no oracle needed.")
                    ]
                )
            )
        )
    )
    (defun C_Step13b_SetCustodiansOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        @doc "Step 13b — register the delegated ORACLE GUARD on the Custodians vault and arm the \
            \ oracle-on expiry. Once per VAULT. The guard registered here is the only authority \
            \ under which Step 14b's writes are accepted, for every agency of this vault."
        ;;
        ;; INPUT
        ;;   fvt-id       — CARRIED FROM STEP 13's OUTPUT STRING. Never recomputed here; see the
        ;;                  file header, and Step 14's INPUT block for what recomputing costs.
        ;;   executor     — MUST BE THE FVT OWNER. DSA|C>SET-ORACLE-AUTH binds (= executor
        ;;                  fvt-owner) and then enforces ownership of that same derived account,
        ;;                  so a wrong executor is refused rather than quietly accepted.
        ;;   oracle-guard — the reporter's guard: a keyset guard for a keypair the operator holds,
        ;;                  or a capability guard for a module reporting on their behalf. This is
        ;;                  the single value that decides who may move an agency's capture, which
        ;;                  is why it is an argument and is derived from nothing.
        ;;
        ;; WHAT IT ALSO DOES, which the name does not say: it sets the FVT's oracle-on flag, which
        ;; ARMS the expiry. From this call onward an agency's capture goes stale once its last
        ;; write is older than the Step-13a window. Registering the guard and arming the clock is
        ;; one operation in DSA and cannot be split -- so do not run this until a reporter exists,
        ;; or run Step 13a with `false` first.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|C_SetOracleAuth patron executor fvt-id oracle-guard)
                (format "AQP-BOOT Step 13b done. Oracle authority registered on vault {} and the oracle-on expiry is ARMED. Capture now requires a write fresher than the global validity window. NEXT=Step14:CC_Step14_OpenCustodiansAgency (per operator), then Step14b per agency."
                    [fvt-id]
                )
            )
        )
    )
    (defun CC_Step14_OpenCustodiansAgency:string
        (patron:string agency-name:string fvt-id:string stake-nonces:[integer]
         fee-per-mille:integer)
        @doc "Step 14 — open ONE Custodians agency for <patron> on delegation vault <fvt-id>, \
            \ staking that operator's WHOLE balance of the vault asset's <stake-nonces>. Run once \
            \ per operator; the first run is the vault's first agency. \
            \ HEAVY (CC_): reaches RPS::URH_FvtEnabledScoreEntityIdsForFvt through CC_IssueAgency's \
            \ stake leg, so its cost scales with the vault's score-entity count, not with a constant."
        ;;
        ;; ----------------------------------------------------------------------------------------
        ;;  REWRITTEN FOR V60. THIS STEP USED TO HAND-ROLL AN AGENCY, AND IT SHIPPED A LIVE DEFECT.
        ;; ----------------------------------------------------------------------------------------
        ;; It took a PRE-EXISTING `pool-id` and performed the open as five legs of its own:
        ;; C_IssueScoreFromModel, three C_AddScore calls, then CC_OpenAgency. The pool it was
        ;; handed was `CustodiansPool` -- an ORDINARY pool created by Step 13 through
        ;; `AQP-POOL|C_Issue`, which writes no delegation columns.
        ;;
        ;; WHAT THAT COST, measured on chain 2026-12-03 rather than reasoned about. The agency this
        ;; step opened on mainnet (`AncientHoldings` on `CustodiansVault`) has:
        ;;   delegation-fvt      BAR   -- the pool does not know which vault it serves
        ;;   delegation-operator BAR   -- nor whose collateral it holds
        ;;   delegation-floor    0.0   -- and `UEV_DelegationFloorOk` short-circuits to TRUE on
        ;;                                0.0, so THE OPERATOR'S COLLATERAL WAS NEVER LOCKED
        ;; plus NO `DSA|T|OperatorAgency` row at all, which left `URC_DsaOperatorHasAgency` FALSE
        ;; for that operator -- so the "one agency per operator per vault, EVER" anti-respawn gate
        ;; did not hold for them either. The four agencies opened later through `CC_IssueAgency`
        ;; are all correct; only this step's was wrong, and it was wrong because it was a SECOND
        ;; IMPLEMENTATION of a flow that already existed.
        ;;
        ;; THAT IS THE #C9 DEFECT CLASS `20_MTX-SWP.pact`'s header records -- a multi-step twin that
        ;; forgets a call its single-tx sibling makes -- and it is why the fix is DELEGATION rather
        ;; than three more lines here. `CC_IssueAgency` does every leg this step did, in the same
        ;; order, plus the one it omitted: it issues the pool through `AQP|XE_IssueDelegationPool`,
        ;; which stamps fvt + operator + floor as it creates it. There is now ONE implementation of
        ;; "open an agency" in the system and this step is a caller of it.
        ;;
        ;; THE EXISTING ROW IS NOT REPAIRED BY THIS CHANGE. Code cannot reach back; a data repair
        ;; can, and `Deploy/PureV60/` carries it as a backfill transaction. This rewrite stops the
        ;; NEXT one.
        ;;
        ;; ----------------------------------------------------------------------------------------
        ;;  INPUT
        ;; ----------------------------------------------------------------------------------------
        ;;   patron         — THE OPERATOR. There is deliberately no separate operator parameter:
        ;;                    the operator is whoever calls. `CC_IssueAgency` threads `patron` as
        ;;                    BOTH patron and executor below, and the executor is who ends up
        ;;                    owning the pool and the three scores -- which is what makes
        ;;                    `CAP_PoolOwner` pass on the employ legs and `silver-owner == operator`
        ;;                    pass inside FVT|XE>ADMIT-DELEGATION. An earlier draft took an
        ;;                    `operator-konto` alongside `patron`; it could only ever be the same
        ;;                    value, and passing anything else failed inside RPS with a message
        ;;                    naming neither parameter. The test passed because both were KST.ANHD,
        ;;                    which is exactly how a parameter that cannot vary looks like one that
        ;;                    can. The operator need NOT be the vault owner -- only the caller.
        ;;   agency-name    — names the three scores <agency-name>Bronze/Silver/Golden AND the pool
        ;;                    <agency-name>Pool, so it must be unique per agency or the second one
        ;;                    collides on the branding table.
        ;;
        ;;                    THIS IS WHY THE LIVE POOL IS CALLED `CustodiansPool` AND NOT
        ;;                    `AncientHoldingsPool`: under the old signature the pool was PASSED,
        ;;                    and Step 13 had named it after the VAULT ("CustodiansPool").
        ;;                    Every agency would have shared that one name. `CC_IssueAgency` derives
        ;;                    the pool name from the AGENCY instead, which is why the four
        ;;                    self-service agencies are named after themselves.
        ;;   fvt-id         — CARRIED FROM STEP 13's OUTPUT STRING, and still is. `UDC_Makeid`
        ;;                    returns `<name>-<12 chars of prev-block-hash>`, so an id recomputed in
        ;;                    a LATER BLOCK than the one that minted it does not match. Step 14 used
        ;;                    to re-derive all three of its ids that way until 2026-11-22; THE REPL
        ;;                    CANNOT FAIL ON THAT, because the whole suite shares one
        ;;                    prev-block-hash, so [6.2.9] passed while mainnet could not have.
        ;;                    Two of the three ids are gone now -- pool-id and triplet-model-id are
        ;;                    DERIVED inside the one call, in the block that creates them -- so this
        ;;                    parameter is the last one that can be got wrong, and it is the one
        ;;                    Step 13 echoes.
        ;;   stake-nonces   — the operator's OWN opening stake, e.g. [-1 -2 -3] for fragments of all
        ;;                    three tiers. This is not optional: UEV_OpenGate is TERMINAL inside
        ;;                    CC_OpenAgency, so a stake too small to reach unit-score/2 reverts the
        ;;                    whole open rather than leaving a half-built agency.
        ;;   fee-per-mille  — 1..500 (0.1%..50%), skimmed from DELEGATORS only, never the operator,
        ;;                    and since V60 floored per-operator by Elite tier
        ;;                    (`AQP-DSA::UEV_AgencyFeeAllowed`: floor = 50 - elite-index per-mille).
        ;;                    SET BY THE OPERATOR AT OPEN. Only the VAULT OWNER may change it
        ;;                    afterwards (DSA|C>SET-AGENCY-FEE enforces `executor == fvt-owner`),
        ;;                    and the change reprices only FUTURE injects.
        ;;
        ;; WHAT IS NO LONGER A PARAMETER, and why none of it is a loss of control:
        ;;   pool-id           derived as `agency-name + "Pool"` and ISSUED here, so it cannot be an
        ;;                     ordinary pool and cannot be another agency's.
        ;;   triplet-model-id  read from the vault's own DSA template (`UR_DSA-TMP|ModelId`), so the
        ;;                     agency is necessarily minted from the model the vault was DEFINED
        ;;                     with. Passing it allowed a mismatch that `UEV_AgencyMatchesTemplate`
        ;;                     then had to catch.
        ;;   custodians-dpsf-id  read from that model (`URC_ModelCollectableId`), below, purely to
        ;;                     size the whole-balance stake.
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let*
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-DPDC:module{DpdcV4} DPDC)
                    ;;THE VAULT'S ASSET, ASKED OF THE VAULT. Step 14 used to be handed this as
                    ;;`custodians-dpsf-id` and it is needed for exactly one thing: sizing the
                    ;;whole-balance stake. Deriving it from the model the vault was defined with
                    ;;means the amounts cannot be computed against a DIFFERENT asset from the one
                    ;;`CC_IssueAgency` will actually stake.
                    (collectable-id:string
                        (ref-SCR::URC_ModelCollectableId (ref-DSA::UR_DSA-TMP|ModelId fvt-id)))
                )
                ;;THE WHOLE BALANCE, SAID OUT LOUD. `CC_OpenAgency` used to derive this itself;
                ;;AQP-BOOT's Step 14 is a bootstrap that genuinely does stake the operator's
                ;;entire holding of the nonces it names, so it passes exactly what the wrapper
                ;;used to compute. An operator opening by hand now chooses.
                (format "AQP-BOOT Step 14 done (V60: via CC_IssueAgency, one stamped pool per agency). {} NEXT=Step15:C_Step15_CreateVestaPoolAndScores while oracling is OFF -- Step14b (the oracle write) only matters once Step13b has armed it. Repeat THIS step per operator first."
                    [ (ref-TS02-C3::AQP-DSA|CC_IssueAgency patron patron fvt-id agency-name
                          fee-per-mille stake-nonces
                          (ref-DPDC::UR_AccountNoncesSupplies patron collectable-id true stake-nonces)) ]
                )
            )
        )
    )
    (defun C_Step14b_WriteCustodiansOracle:string
        (patron:string fvt-id:string triplet-id:string nodes:integer uptime:integer)
        @doc "Step 14b — the COMMISSIONING oracle write for one agency: report its {nodes, uptime} \
            \ and recompute its capture against a fresh timestamp. Once per agency to bring it \
            \ online; after that the reporter writes DAILY through Talos, not through this module."
        ;;
        ;; INPUT
        ;;   fvt-id      — from Step 13's output.
        ;;   triplet-id  — from STEP 14's output, which prints it as `triplet=`. This is the
        ;;                 agency's score-entity id, and it is a PARAMETER for the same reason
        ;;                 Step 14's three ids are: it is built from three UDC_Makeid score ids
        ;;                 minted in Step 14's block, so recomputing it in a later block yields an
        ;;                 id for an agency that does not exist. DSA refuses it with "Score entity
        ;;                 is not a delegation member", which names neither the step nor the block.
        ;;   nodes       — nodes the operator is actually running, >= 0.
        ;;   uptime      — per-mille, 0..1000. 1000 is full; a shortfall is not lost, it is routed
        ;;                 to the vault's royalty pool, which the owner later disposes of.
        ;;
        ;; AUTHORISED BY A GUARD, NOT BY THIS MODULE'S ADMIN KEY. DSA|A>ORACLE-WRITE enforces the
        ;; guard registered in Step 13b, so GOV|AQP_BOOT_ADMIN is NOT sufficient on its own and is
        ;; not claimed here -- this step holds no with-capability of its own. The oracle's guard
        ;; must be satisfied by the transaction's signatures, exactly as for a routine daily write.
        ;; That is deliberate: a boot helper that could move capture on its admin key alone would
        ;; be a second, quieter authority over every agency's payout.
        ;;
        ;; WHY IT IS HERE AT ALL, given that it is a recurring operation rather than a boot one:
        ;; while external-oracle is ON an agency captures ZERO until its first write lands, so the
        ;; first write is part of commissioning the vault and belongs in the step chain. The
        ;; SECOND onwards do not, and are not modelled here.
        (let
            (
                (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
            )
            (ref-TS02-C3::AQP-DSA|C_OracleWrite patron fvt-id triplet-id nodes uptime)
            (format "AQP-BOOT Step 14b done. Agency {} reported nodes={} uptime={}/1000 on vault {}; capture recomputed with a fresh timestamp. {} NEXT=Step15:C_Step15_CreateVestaPoolAndScores."
                [
                    triplet-id nodes uptime fvt-id
                    (if (= uptime 1000)
                        "Full uptime -- nothing routed to royalty."
                        (format "Shortfall of {}/1000 routed to the vault royalty pool." [(- 1000 uptime)]))
                ]
            )
        )
    )
    (defun C_Step15_CreateVestaPoolAndScores:string
        (patron:string owner-konto:string vesta-id:string vesta-boost-class-id:string)
        @doc "Step 15 -- ONE Vesta pool, TWO scores. \
            \ \
            \ ONE POOL HOLDS ALL FOUR VESTA VARIANTS AND NEEDS NO HELP TO DO IT. A class-1 pool \
            \ is issued over a single NATIVE dptf and admits that token's VST satellite family \
            \ automatically: `URC_StakeTrueFungibleDptfMatchesPool` admits the native id and \
            \ `DPTF::UR_Frozen` of it, and `URC_StakeOrtoFungibleDpofMatchesPool` admits the \
            \ `Z|` sleeping and `H|` hibernated DPOFs whose stored reverse link is this asset. \
            \ Native + F| + Z| + H| -- the four variants -- stake into this one pool, each \
            \ weighted by its own multiplier on the score row. The satellites are SEPARATELY \
            \ MINTED tokens created by `VST|C_Create{Frozen,Sleeping,Hibernating}Link`, not \
            \ string prefixes, which is why the pool matches by stored link and never by \
            \ `take 2`. Nothing here creates them; VST-FORGE will. \
            \ \
            \ TWO SCORES OVER ONE STAKE, AND ONLY ONE OF THEM IS BOOSTED: \
            \ \
            \   UnifiedMiningIndex  NO BOOST CLASS AT ALL. This is the score the Unity Vesta \
            \                       Vault captures -- `A_MakeScoreCritical` binds THIS one -- \
            \                       and its payout is native Unity, computed on StoaChain where \
            \                       no Ouronet boost reaches. A booster here would create a \
            \                       multiplier AQP can see and the UVV cannot. \
            \   VestaPower          boosted by VestaBooster. Feeds the Vesta Maker Vault. \
            \ \
            \ WHY TWO AND NOT ONE, MECHANICALLY: a score row carries ONE `boost-class-link`. \
            \ The two halves of a Vesta stake need different treatment -- one boosted, one \
            \ deliberately not -- and a single score cannot express that. \
            \ \
            \ ORDERING. The VestaBooster link is made HERE, before anything is staked and \
            \ before the Unified Mining Index is made critical. `C_CreateScoreBoostClassLink` \
            \ refuses a score with `nzs-count != 0` and refuses a CRITICAL score outright \
            \ (`UEV_ScoreNotCritical`). So: this step, THEN `AQP-SCR|A_MakeScoreCritical`, THEN \
            \ stakers. \
            \ \
            \ !! MAINNET: PASTE <vesta-boost-class-id> FROM STEP 3's OUTPUT."
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_VESTA))
                        (umi-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNIFIED_MINING))
                        (vp-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_VESTA_POWER))
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                BOOT|POOL_CLASS_TF vesta-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_VESTA vesta-id BOOT|POOL_CLASS_TF)
                    (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                        patron owner-konto BOOT|SCORE_UNIFIED_MINING BOOT|PRECISION BOOT|MX_FROZEN)
                    (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                        patron owner-konto BOOT|SCORE_VESTA_POWER BOOT|PRECISION BOOT|MX_FROZEN)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id umi-id)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id vp-id)
                    (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                        patron owner-konto vp-id vesta-boost-class-id)
                    (format "AQP-BOOT Step 15 done. pool={} asset={} scores=[unified-mining-index={} (UNBOOSTED, for the UVV) vesta-power={} (VestaBooster {})]. The four Vesta legs all stake here. NEXT=Step16:C_CreateVestaVaults; A_MakeScoreCritical on the Unified Mining Index AFTER this step, never before."
                        [pool-id vesta-id umi-id vp-id vesta-boost-class-id]
                    )
                )
            )
        
        ))
    (defun C_Step16_CreateVestaVaults:string
        (patron:string owner-konto:string unified-mining-score-id:string vesta-power-score-id:string vesta-id:string wstoa-id:string)
        @doc "Step 16 -- the two vaults over the Vesta stake. \
            \ \
            \ VestaMinerVault  employs the Unified Mining Index. It is the OURONET REFLECTION of \
            \                  the Unity Vesta Vault: the UVV pays NATIVE Unity on StoaChain \
            \                  against this same score, and this vault is how that index earns \
            \                  ordinary Ouronet tokens. ONE REAL LANE, WSTOA. Its native Unity \
            \                  yield is a VIRTUAL lane -- there is no `RPS|Global` row for it, \
            \                  because that payout happens entirely on the StoaChain side via \
            \                  `XB_UVV|Sync` and `C_UVV|Collect`. Nothing in AQP knows about it, \
            \                  and nothing in AQP should. \
            \ VestaMakerVault  employs Vesta Power, boosted by VestaBooster. ONE LANE, Vesta -- \
            \                  the 13%% share. \
            \ \
            \ HARD PRECONDITION: both scores must ALREADY be employed in a pool (Step 15). \
            \ `URC_ResolveScoreEntitySwpair` binds the pool row in an EAGER `let`, so a BAR \
            \ aqpool-link is fatal AT ADMISSION, not later at earning time. \
            \ \
            \ STEP 12's RULE APPLIES AND IS NOT OPTIONAL: an employed score whose FVT has no \
            \ enabled reward token makes every stake into it ABORT in the FVT pipeline."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (miner-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_VESTA_MINER))
                        (maker-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_VESTA_MAKER))
                    )
                    (let
                        (
                            (bar:string (ref-U|CT::CT_BAR))
                        )
                        (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                            BOOT|FVT_VESTA_MINER BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                        (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                            BOOT|FVT_VESTA_MAKER BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                            (ref-FVT::UR_FVT|OwnerKonto miner-id)
                            miner-id BOOT|SCORE_ENTITY_SCORE unified-mining-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                            (ref-FVT::UR_FVT|OwnerKonto maker-id)
                            maker-id BOOT|SCORE_ENTITY_SCORE vesta-power-score-id)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                            (ref-FVT::UR_FVT|OwnerKonto miner-id) miner-id [wstoa-id] false bar false)
                        (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                            (ref-FVT::UR_FVT|OwnerKonto maker-id) maker-id [vesta-id] false bar false)
                        (format "AQP-BOOT Step 16 done. vesta-miner={} (score {}, lane wstoa={}, plus the VIRTUAL native-Unity lane via the UVV) vesta-maker={} (score {}, lane vesta={} -- the 13%% share). NEXT=Step17:C_CreateUnityVault."
                            [miner-id unified-mining-score-id wstoa-id
                             maker-id vesta-power-score-id vesta-id]
                        )
                    )
                )
            )
        
        ))
    (defun C_Step17_CreateUnityVault:string
        (patron:string owner-konto:string unity-dptf-id:string unity-boost-class-id:string vesta-id:string)
        @doc "Step 17 -- the Unity Vault: stake the WRAPPED Unity DPTF, earn Vesta. \
            \ \
            \ THE ONLY PLACE UNITY IS A STAKE RATHER THAN A REWARD, and the answer to the \
            \ question the system did not previously have one for -- what a Unity holder does \
            \ with Unity besides move it. The 6%% share is the interest on holding. \
            \ \
            \ IT IS THE WRAPPED DPTF, NOT THE NATIVE COIN, and it has to be: AQP pools stake \
            \ DPTFs, and native Unity lives in `stoa-ns` where AQP cannot reach. So the staking \
            \ path is wrap-then-stake, and the Unity DPTF's own transfer fee is a separate \
            \ question settled on the UNITY side. \
            \ \
            \ UnityBooster BOOSTS THIS SCORE AND NOTHING ELSE (owner, 2026-11-21). An earlier \
            \ draft put it on the Unified Mining Index; that was wrong, because the UMI's payout \
            \ is native Unity computed on StoaChain, where an Ouronet boost cannot be seen. A \
            \ boost belongs where the reward it multiplies is actually paid. \
            \ \
            \ !! MAINNET: PASTE <unity-boost-class-id> FROM STEP 3's OUTPUT."
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                            (ref-U|CT:module{OuronetConstantsV2} U|CT)
                            (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_UNITY))
                            (score-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_UNITY_POWER))
                            (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_UNITY_VAULT))
                            (stake-asset-owner:string
                                (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                    BOOT|POOL_CLASS_TF unity-dptf-id))
                        )
                        (let
                            (
                                (bar:string (ref-U|CT::CT_BAR))
                            )
                            (ref-TS02-C3::AQP-POOL|C_Issue
                                patron stake-asset-owner BOOT|POOL_UNITY unity-dptf-id BOOT|POOL_CLASS_TF)
                            (ref-TS02-C3::AQP-SCR|C_IssueTrueFungibleScore
                                patron owner-konto BOOT|SCORE_UNITY_POWER BOOT|PRECISION BOOT|MX_FROZEN)
                            (ref-TS02-C3::AQP-POOL|C_AddScore patron stake-asset-owner pool-id score-id)
                            (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                                patron owner-konto score-id unity-boost-class-id)
                            (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                                BOOT|FVT_UNITY_VAULT BOOT|FVT_CLASS_VAULT BOOT|TREASURY_COMMON)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id)
                                fvt-id BOOT|SCORE_ENTITY_SCORE score-id)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [vesta-id] false bar false)
                            (format "AQP-BOOT Step 17 done. vault={} pool={} asset={} score={} (UnityBooster {}) lane vesta={} -- the 6%% share. NEXT=Step18:C_CreateSilverStoaLpFarm."
                                [fvt-id pool-id unity-dptf-id score-id unity-boost-class-id vesta-id]
                            )
                        )
                    )
                )
            
            )
        ))
    (defun C_Step18_CreateSilverStoaLpFarm:string
        (patron:string owner-konto:string sstoa-lp-id:string lp-denominator-id:string stoa-boost-class-id:string vesta-id:string)
        @doc "Step 18 -- the SilverStoa LP farm, and the first score link StoaBooster has had. \
            \ \
            \ ONE LP, ONE POOL, ONE SCORE, ONE FARM. <sstoa-lp-id> is the LP of the TRIPLE \
            \ pair SSTOA-OURO-WSTOA -- a single token, and the SAME token the OuroLpFarm \
            \ already employs. \
            \ \
            \ COLLAPSED FROM TWO LINES, 2026-11-22. The previous shape took an SSTOA-Vesta LP \
            \ and an SSTOA-Unity LP and built a pool and a score for each. There are no such \
            \ pairs: there is one triple pair. The old shape could only be satisfied by \
            \ passing the same id twice, which is what the REPL fixture did -- and that built \
            \ two pools and two scores over one asset while every assertion passed, because \
            \ every one of them was satisfied by the alias. \
            \ \
            \ ---------------------------------------------------------------------------- \
            \ WHY A SEPARATE POOL, WHEN A SECOND SCORE ON THE EXISTING POOL WOULD BE LESS \
            \ WORK. Because that second score is the thing this design exists to prevent, and \
            \ NOTHING IN AQP PREVENTS IT -- the segregation is a configuration decision, not \
            \ a structural guarantee. Stated plainly because an earlier version of this note \
            \ claimed the opposite. \
            \ \
            \ THE DOUBLE-DIP THAT IS AVAILABLE. `UEV_AddScorePoolAndScore` admits slots 0..6, \
            \ i.e. SEVEN scores per pool, with no class-0 exception -- the schema's remark \
            \ that a class-0 pool employs \"one score\" is intent, not an enforce. A second \
            \ class-0 score denominated in SSTOA is LEGAL on the Ouro pool, because the \
            \ class-0 rule is `(contains lp-denom pool-tokens)` and SSTOA is a member of the \
            \ triple pair. Add it to slot 1 and link it to this farm and ONE STAKE EARNS IN \
            \ BOTH: `URHC_BuildStakeSettleBundle` takes `URC_PoolActiveScoreIds pool-id` -- \
            \ ALL of them -- and `URC_SettleDistinctFvtLinks` resolves the set to DISTINCT \
            \ FVTs, plural. That is a supported capability of AQP and may be wanted \
            \ elsewhere; it is not wanted here. \
            \ \
            \ WHAT A SEPARATE POOL BUYS, AND IT IS ARITHMETIC RATHER THAN A RULE. Staking is \
            \ CUSTODIAL: `AQP::XE_TrueFungibleTransfer` phase 1.1 is a real \
            \ `TFT::C_Transfer owner -> AQP|SC_NAME`, so staked LP LEAVES the holder's \
            \ account. A holder of 100 LP who stakes it into the Ouro pool has 0 left for \
            \ this one. Two pools over one asset are a CHOICE OF DESTINATION. \
            \ \
            \ AND THE BOOKS STAY APART. `AQP|T|DPTFTracker` is keyed \
            \ `pool | dptf | owner | beneficiary`; `SCR|T|UserScore` is keyed \
            \ `account | pool | score`. The one table that is NOT pool-keyed is \
            \ `AQP|T|BenDptfTotal` (`beneficiary | dptf`), and it is not a hole: the custody \
            \ defcap ANDs its cross-pool `rollup-ok` with a per-pool \
            \ `tracker-ok (>= staked-bal amount)`, so the per-pool check binds and the rollup \
            \ is a redundant floor. Its only other reader is `AQP|C>SYNC-TF-ANCHORS`, \
            \ deliberately pool-agnostic ANK repair. \
            \ ---------------------------------------------------------------------------- \
            \ \
            \ <lp-denominator-id> IS `DALOS::UR_SilverStoaID` ON MAINNET. It is a parameter \
            \ rather than a derived constant because the mechanism is denominator-agnostic \
            \ and the REPL fixture has no SSTOA pair -- the suite exercises the identical \
            \ code path with a member of the pair it does have. A class-0 score's \
            \ `lp-denominator` is a VALIDATION KEY against the pair's token list, not a \
            \ valuation multiplier. \
            \ \
            \ !! MAINNET: the pair must have a NON-ZERO STOA VALUE, which is stronger than \
            \ having liquidity and is the admission test a reader will get wrong. \
            \ `AQP-FVT::C_AddScoreEntity` enforces `(> ghost-weight 0.0)` and \
            \ `URC_ResolveScoreEntityGhostWeight` IS `SWP::UR_StoaValue(swpair)`. Measured in \
            \ the fixture: one pair carries 7,920 of STOA value, while a seven-token euro \
            \ basket with MORE LP supply (10,000,000 against 9,900,000) carries 0.0 and is \
            \ refused. So \"it has liquidity\" is not the test."
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (let
                        (
                            (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                            (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                            (ref-U|CT:module{OuronetConstantsV2} U|CT)
                            (fvt-id:string (ref-U|DALOS::UDC_Makeid BOOT|FVT_SILVER_STOA_LP_FARM))
                            (pool:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_SSTOA_LP))
                            (score:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SSTOA_LP))
                        )
                        (let
                            (
                                (bar:string (ref-U|CT::CT_BAR))
                                ;;THE POOL GOVERNOR IS DERIVED FROM (class, asset), so it is the SAME
                                ;;konto the Ouro pool has -- both pools sit over one LP whose owner is
                                ;;one swap pair. That is correct: the governor says who may administer
                                ;;a pool, not which pool a stake belongs to.
                                (pool-owner:string (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                                        BOOT|FVT_CLASS_FARM sstoa-lp-id))
                            )
                            (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                                patron owner-konto BOOT|SCORE_SSTOA_LP BOOT|PRECISION
                                lp-denominator-id BOOT|MX_FROZEN BOOT|MX_SLEEPING)
                            (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink
                                patron owner-konto score stoa-boost-class-id)
                            (ref-TS02-C3::AQP-POOL|C_Issue
                                patron pool-owner BOOT|POOL_SSTOA_LP sstoa-lp-id BOOT|FVT_CLASS_FARM)
                            (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-owner pool score)
                            (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto
                                BOOT|FVT_SILVER_STOA_LP_FARM BOOT|FVT_CLASS_FARM lp-denominator-id)
                            (ref-TS02-C3::AQP-FVT|C_AddScoreEntity patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id)
                                fvt-id BOOT|SCORE_ENTITY_SCORE score)
                            (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                                (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [vesta-id] false bar false)
                            (format "AQP-BOOT Step 18 done. farm={} (lane vesta={} -- the 34%% share) pool={} score={} lp={} denominated in {}, boosted by StoaBooster {}. The LP is the SSTOA-OURO-WSTOA triple pair LP -- the SAME token the OuroLpFarm takes, in a SEPARATE pool, so staking it is a CHOICE of farm. NEXT=Step19:C_AddLegacyVestaLanes."
                                [fvt-id vesta-id pool score sstoa-lp-id lp-denominator-id
                                 stoa-boost-class-id]
                            )
                        )
                    )
                )
            
            )
        ))
    (defun C_Step19_AddLegacyVestaLanes:string
        (patron:string ouro-lp-farm-id:string stoicism-vault-id:string vesta-id:string unity-dptf-id:string)
        @doc "Step 19 -- lanes on the two entities that ALREADY EXIST on chain. \
            \ \
            \ OuroLpFarm and StoicismVault are live; Steps 11 and 12b gave them their original \
            \ lanes. This adds Vesta beside those -- 27%% to the Ouro LP farm, 20%% to the \
            \ Stoicism vault -- and a UNITY DPTF lane on the Stoicism vault. \
            \ `FVT|T|RPS|Global` is keyed `fvt-id | dptf-id`, so each is a NEW ROW and the \
            \ existing lanes are untouched. \
            \ \
            \ THE STOICISM VAULT IS THE ONLY ENTITY EARNING UNITY ON THE OURONET SIDE, and the \
            \ reason is what it holds: StoicPower, not an index tied to one stake. It is \
            \ therefore where a Unity distribution reaches holders who are neither Vesta stakers \
            \ nor LP providers. \
            \ \
            \ BOTH IDS ARE PASSED IN, NOT DERIVED: they were created in earlier transactions on \
            \ chain and `UDC_Makeid` appends the block hash, so recomputing them here yields \
            \ names that do not exist and the links go nowhere, silently."
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV15} AQP-FVT))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-U|CT:module{OuronetConstantsV2} U|CT)
                        (bar:string (ref-U|CT::CT_BAR))
                    )
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto ouro-lp-farm-id)
                        ouro-lp-farm-id [vesta-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [vesta-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron
                        (ref-FVT::UR_FVT|OwnerKonto stoicism-vault-id)
                        stoicism-vault-id [unity-dptf-id] false bar false)
                    (format "AQP-BOOT Step 19 done. vesta={} lanes on [ouro-lp-farm={} (27%%) stoicism-vault={} (20%%)], plus a unity={} lane on the stoicism vault. NEXT=Step20:CC_SplitVestaEmission."
                        [vesta-id ouro-lp-farm-id stoicism-vault-id unity-dptf-id]
                    )
                )
            )
        
        ))
    (defun CC_Step20_SplitVestaEmission:string
        (patron:string executor:string unity-vault-id:string vesta-maker-id:string stoicism-vault-id:string ouro-lp-farm-id:string silver-lp-farm-id:string vesta-id:string amount:decimal)
        @doc "Step 20 -- inject <amount> of Vesta across the five earners at 6/13/20/27/34. \
            \ \
            \    6%% UnityVault        stake Unity DPTF            (UnityBooster) \
            \   13%% VestaMakerVault   stake Vesta, VestaPower     (VestaBooster) \
            \   20%% StoicismVault     StoicPower                  (no booster) \
            \   27%% OuroLpFarm        OURO LP, SnakePower triplet (Bronze/Silver/Golden) \
            \   34%% SilverStoaLpFarm  two SSTOA LP lines          (StoaBooster) \
            \ \
            \ THE VESTA MINER VAULT TAKES NOTHING HERE, and that is the design. It employs the \
            \ Unified Mining Index, whose yield is NATIVE Unity paid by the Unity Vesta Vault on \
            \ StoaChain, plus WSTOA from its own lane. It has no Vesta lane at all, so passing \
            \ it would abort at the reward link rather than quietly mis-pay -- the right failure. \
            \ \
            \ THE FIFTH SHARE IS A REMAINDER, NOT A FIFTH PERCENTAGE. The first four are each \
            \ floored to the token's precision and the last is `amount - (their sum)`. Five \
            \ independent floors would shed dust on every emission for ever with nothing to \
            \ sweep it; the residue lands on the 34%% share, where it is proportionally smallest. \
            \ \
            \ <executor>'s Vesta is debited -- `XE_FvtInjectCore` moves the reward principal out \
            \ of the executor's account, five times. It must hold the full <amount>. \
            \ \
            \ HEAVY (`CC_`): each `CC_Inject` unstales every stale present user on its FVT first."
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                )
                (let
                    (
                        (p:integer (ref-DPTF::UR_Decimals vesta-id))
                    )
                    (let
                        (
                            (unity:decimal  (floor (* amount BOOT|VESTA_SPLIT_UNITY_VAULT) p))
                            (maker:decimal  (floor (* amount BOOT|VESTA_SPLIT_VESTA_MAKER) p))
                            (stoic:decimal  (floor (* amount BOOT|VESTA_SPLIT_STOICISM) p))
                            (ouro:decimal   (floor (* amount BOOT|VESTA_SPLIT_OURO_LP) p))
                        )
                        (let
                            (
                                (silver:decimal
                                    (- amount (fold (+) 0.0 [unity maker stoic ouro])))
                            )
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor unity-vault-id vesta-id unity)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor vesta-maker-id vesta-id maker)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor stoicism-vault-id vesta-id stoic)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor ouro-lp-farm-id vesta-id ouro)
                            (ref-TS02-C3::AQP-FVT|CC_Inject patron executor silver-lp-farm-id vesta-id silver)
                            (format "AQP-BOOT Step 20 done. vesta={} total={} split=[unity-vault={} vesta-maker={} stoicism={} ouro-lp={} silver-lp={}] (the last is the REMAINDER, so the five sum to the input exactly)."
                                [vesta-id amount unity maker stoic ouro silver]
                            )
                        )
                    )
                )
            )
        )
    )
    (defun C_IssueGenericEarningVault:string
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        @doc "Thin delegate to TS02-C3.AQP-FVT|C_IssueGenericEarningVault. Kept so existing callers \
            \ keep working; the operation itself moved to Talos on 2026-09-19."
        ;;WHY THE BODY MOVED. This used to compose the six TS02-C3 wrappers directly, and each of
        ;;those collects IGNIS on its own -- six collections for one logical operation. The work now
        ;;lives in TS02-C3, composing the six CORE C_ functions and concatenating their cumulators
        ;;into ONE collection. Single-collection billing is a Talos concern, not a citizen one, and
        ;;putting it there also makes the operation a public client feature rather than something
        ;;only the AQP-BOOT admin can reach.
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3))
            (ref-TS02-C3::AQP-FVT|C_IssueGenericEarningVault
                patron owner-konto vault-name stake-dptf-id reward-dptf-id)
        
        ))

)
