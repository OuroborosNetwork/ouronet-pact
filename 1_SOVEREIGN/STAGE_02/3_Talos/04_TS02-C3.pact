;; Deploy: load THIS file — interface(s) + module ship together.
;; History/shared registry: 1_SOVEREIGN/STAGE_02/0_Interfaces/03_Talos.pact
;;
;; net: v1   ·   dev: v2   ;; bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface TalosStageTwo_ClientThreeV22
    @doc "Exposes Stage Two Third Batch of Client Functions: \
        \ the AcquisitionPools Client Functions"

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;{G2}  schemas
    ;;{G3}  tables  ⟨cannot exist in an interface⟩
    ;;{G4}  capabilities
    ;;{G5}  functions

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
    (defun URCi_IssueGenericEarningVault:object{IgnisCollectorV4.OutputCumulator}
        (owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
    )
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;
    ;;  [VCT] -- per-leg vacate. ONE transaction each, standalone, for a pool owner who wants to
    ;;  clear a single asset leg rather than the whole pool (CC_FullVacate does that).
    ;;
    ;;  RENAMED FROM `XB_` 2026-10-03, and the prefix was not a cosmetic error. `XB_` means
    ;;  "protected, used inside this module AND by a forward module" -- neither is true here:
    ;;  NOTHING in TS02-C3 calls these (measured: zero in-module callers) and no other module
    ;;  reaches them. They are ordinary Talos client entrypoints -- (patron, executor), P|TS,
    ;;  one core call, IGNIS on the patron, a format string -- identical in shape to every `C_`
    ;;  below, and they were simply named after their CALLEE (`AQP-VCT::XB_Vacate*`) instead of
    ;;  after their own band.
    ;;
    ;;  The consequence was not cosmetic either. `_registry.py`'s entrypoint filter is
    ;;  `^[A-Za-z0-9|_-]*\|C{1,2}p?_[A-Za-z0-9]+$`, which an `XB_` name cannot match -- so four
    ;;  live client operations were ABSENT from OURONET-REGISTRY.json and therefore unreachable
    ;;  from OuronetUI, unpriced in the IGNIS sheet, and invisible to every gate built on it.
    ;;  They were also the ONLY `X*`-named definitions in all eleven Talos modules.
    ;;
    (defun AQP-POOL|CC_VacateTrueFungible:string (patron:string executor:string pool-id:string))
    (defun AQP-POOL|CC_VacateOrtoFungible:string (patron:string executor:string pool-id:string dpof-id:string))
    (defun AQP-POOL|CC_VacateSemiFungible:string (patron:string executor:string pool-id:string dpsf-id:string))
    (defun AQP-POOL|CC_VacateNonFungible:string (patron:string executor:string pool-id:string dpnf-id:string))
    ;;
    ;;  [ANK]
    ;;
    (defun AQP-ANK|C_RevokeBoostClass:string (patron:string executor:string boost-class-id:string))
    (defun AQP-ANK|C_IssueTrueFungibleAnchor:string
        (patron:string executor:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
    )
    (defun AQP-ANK|C_IssueSemiFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
    )
    (defun AQP-ANK|C_IssueNonFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
    )
    (defun AQP-ANK|C_IssueNonFungibleSetAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
    )
    (defun AQP-ANK|C_RevokeAnchor:string (patron:string executor:string anchor-id:string))
    ;;
    ;;  [AQP-SCORE]
    ;;
    (defun AQP-SCR|C_SetDebSlot:string
        (patron:string executor:string position:integer score-entity-id:string))
    (defun AQP-SCR|C_SetBoostSlot:string
        (patron:string executor:string boost-class-id:string position:integer score-entity-id:string))
    (defun AQP-SCR|C_IssueLiquidityScore:string
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
    )
    (defun AQP-SCR|C_IssueTrueFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
    )
    (defun AQP-SCR|C_IssueOrtoFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
    )
    (defun AQP-SCR|C_IssueSemiFungibleScore:string
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
    )
    (defun AQP-SCR|C_IssueNonFungibleScore:string
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
    )
    (defun AQP-SCR|C_RotateScoreOwnership:string (patron:string executor:string executee:string score-id:string))
    (defun AQP-SCR|C_ControlScore:string (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool))
    (defun AQP-SCR|C_CreateScoreBoostClassLink:string (patron:string executor:string score-id:string boost-class-id:string))
    (defun AQP-SCR|C_CreateScoreBoostLink:string (patron:string executor:string score-id:string boost-score-id:string))
    (defun AQP-SCR|C_EnableDebBoost:string (patron:string executor:string score-id:string))
    (defun AQP-SCR|C_SetSingleShareWeight:string (patron:string executor:string score-id:string flag:bool))
    (defun AQP-SCR|C_LockScoreDrift:string (patron:string executor:string score-id:string))
    (defun AQP-FVT|C_LatchStreamEligible:string (patron:string executor:string fvt-id:string))
    ;;FARM TEMPLATES + foreign-score admission (class-0 farms only).
    (defun AQP-FVT|C_RecomputeMemberCounts:string (patron:string fvt-id:string))
    (defun AQP-FVT|C_IssueScoreFromLatchedTemplate:[string] (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|C_LatchFarmTemplate:string (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|C_ClearFarmTemplate:string (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|C_RegisterScoreEntity:string (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun AQP-FVT|C_AdmitScoreEntity:string (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun AQP-FVT|C_RejectScoreEntity:string (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun AQP-FVT|C_WithdrawScoreEntity:string (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun AQP-SCR|C_IssueTriplet:string
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
    )
    (defun AQP-SCR|C_IssueSingleScoreModel:string
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
    )
    (defun AQP-SCR|C_CombineTripletScoreModel:string
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
    )
    (defun AQP-SCR|C_IssueScoreFromModel:string (patron:string executor:string model-id:string agency-name:string))
    (defun AQP-SCR|C_IssueSemiFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
    )
    (defun AQP-SCR|C_IssueNonFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
    )
    (defun AQP-SCR|C_IssueNonFungibleSetScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
    )
    ;;
    ;;  [AQP-POOL]
    ;;
    (defun AQP-POOL|C_Issue:string
        (patron:string executor:string pool-name:string asset-id:string aqp-class:integer)
    )
    (defun AQP-POOL|C_AddScore:string
        (patron:string executor:string pool-id:string score-id:string)
    )
    (defun AQP-POOL|C_RevokeScore:string
        (patron:string executor:string pool-id:string score-id:string)
    )
    (defun AQP-POOL|C_DisablePoolStake:string
        (patron:string executor:string pool-id:string)
    )
    (defun AQP-POOL|C_EnablePoolStake:string
        (patron:string executor:string pool-id:string)
    )
    ;;
    (defun AQP-POOL|CC_StakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
    )
    (defun AQP-POOL|CC_UnstakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
    )
    (defun AQP-POOL|CC_StakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
        )
    )
    (defun AQP-POOL|CC_UnstakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
    )
    ;;
    (defun AQP-POOL|CC_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
    )
    (defun AQP-POOL|CC_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
    )
    (defun AQP-POOL|CC_StakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
    )
    (defun AQP-POOL|CC_UnstakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
    )
    (defun AQP-POOL|C_SyncTrueFungibleAnchors:string
        (patron:string executee:string dptf-id:string)
    )
    (defun AQP-POOL|CC_SyncSemiFungibleAnchors:string
        (patron:string executee:string dpsf-id:string)
    )
    (defun AQP-POOL|CC_SyncNonFungibleAnchors:string
        (patron:string executee:string dpnf-id:string)
    )
    (defun AQP-POOL|C_AbortVacate:string
        (patron:string executor:string pool-id:string)
    )
    (defun AQP-POOL|A_FinalizeVacate:string (pool-id:string))
    (defun AQP-POOL|CC_FullVacate:string (patron:string executor:string pool-id:string))
    (defun AQP-POOL|Cp_BatchVacateTrueFungible:string
        (patron:string pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun AQP-POOL|Cp_BatchVacateOrtoFungible:string
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun AQP-POOL|Cp_BatchVacateCollectables:string
        (patron:string pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun AQP-POOL|AAp_BatchDrainTrueFungible:string
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun AQP-POOL|Ap_BatchDrainOrtoFungible:string
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun AQP-POOL|Ap_BatchDrainCollectable:string
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    ;;
    ;;  [AQP-FVT]
    ;;
    (defun AQP-FVT|C_Issue:string
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
    )
    (defun AQP-FVT|C_IssueMultipletFamily:string
        (
            patron:string
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
    )
    (defun AQP-FVT|C_AddScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
    )
    (defun AQP-FVT|C_AddRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
    )
    (defun AQP-FVT|C_ToggleScoreEntityLink:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
    )
    (defun AQP-FVT|C_ToggleRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
    )
    (defun AQP-FVT|C_SetMinInjectAmount:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
    )
    (defun AQP-FVT|C_SetQualitySplit:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
    )
    (defun AQP-FVT|C_Control:string
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
    )
    (defun AQP-FVT|C_RotateOwnership:string
        (patron:string executor:string executee:string fvt-id:string)
    )
    (defun AQP-FVT|C_SetCommonDenominator:string
        (patron:string executor:string fvt-id:string common-denominator:string)
    )
    (defun AQP-FVT|C_SetMosaic:string
        (patron:string executor:string fvt-id:string mosaic:bool)
    )
    (defun AQP-FVT|C_SetSplitMode:string
        (patron:string executor:string fvt-id:string split-mode:string)
    )
    (defun AQP-FVT|C_IssueGenericEarningVault:string
        (patron:string executor:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
    )
    (defun AQP-FVT|C_InjectStream:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
    )
    (defun AQP-FVT|C_InjectCurrent:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun AQP-FVT|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun AQP-FVT|CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
    )
    (defun AQP-FVT|CC_InjectFinalize:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun AQP-FVT|CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
    )
    (defun MTX-AQP|2|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun MTX-AQP|2|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
    )
    (defun AQP-FVT|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
    )
    (defun AQP-FVT|CC_SweepBegin:string
        (patron:string executor:string anchor-id:string)
    )
    (defun AQP-FVT|CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
    )
    (defun AQP-FVT|C_UnstaleMyScores:string
        (patron:string executor:string fvt-ids:[string])
    )
    (defun AQP-FVT|C_Collect:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    ;;
    ;;  [AQP-EVCT]
    ;;
    ;;REWARD EVICTION, 2026-10-29. FOUR wrappers over TWO core functions, and the pairing is the
    ;;shape the owner asked for: "we could create 2 variants for this AA_/AAp that uses the gasless
    ;;patron, signaling its an Admin call, or CC_/CCp_ signaling its not an admin call for which
    ;;ignis has to be paid, and we can use the same name in the Talos orchestrator for it."
    ;;
    ;;ONE CORE PER SHAPE; ONLY THE PATRON AND THE GATE DIFFER. The AA_/AAp_ pair supplies
    ;;GOV|DALOS|SC_NAME -- the single account IGNIS::XE_CollectIgnis exempts via
    ;;`iz-gassles-patron` -- so the collection PATH still runs and the cumulator is still
    ;;consumed; it simply is not charged. The A-variant therefore cannot drift from the
    ;;C-variant's pricing, because it is the same call with a different account in slot 0.
    ;;
    ;;THE A-VARIANTS ARE ADMIN-GATED, AND THAT IS NOT DECORATION. AQP-EVCT's own gate is FVT
    ;;OWNERSHIP, not administration -- so a gasless wrapper carrying only P|TS would hand every
    ;;FVT owner in the system an unmetered IGNIS path, which is precisely the door narrowed to one
    ;;account on 2026-09-15 after RedTeam/[RT-I]_GasStation.repl. They gate on
    ;;P|ADMINISTRATIVE-SUMMONER instead (TS01-A's pattern, added to this module for them): the
    ;;admin keyset says the call MAY happen, <executor> says who made it happen, and AQP-EVCT still
    ;;requires that executor to own the FVT.
    ;;
    ;;TWO WRAPPERS RATHER THAN ONE WITH A BOOL: IG|COMPONENTS and the price sheet are keyed by
    ;;wrapper name, so a single entrypoint whose price is sometimes 0 and sometimes N has no honest
    ;;row.
    (defun AQP-EVCT|Cp_EvictMultiRewards:string
        (patron:string executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
    )
    (defun AQP-EVCT|Ap_EvictMultiRewards:string
        (executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
    )
    (defun AQP-EVCT|C_EvictSingleReward:string
        (patron:string executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|A_EvictSingleReward:string
        (executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|CC_FullEvictRewards:string
        (patron:string executor:string fvt-id:string)
    )
    (defun AQP-EVCT|AA_FullEvictRewards:string
        (executor:string fvt-id:string)
    )
    (defun AQP-DSA|C_DefineDelegationVault:string
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
    )
    (defun AQP-DSA|CC_OpenAgency:string
        (patron:string executor:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer
         collectable-id:string stake-nonces:[integer] stake-amounts:[integer])
    )
    (defun AQP-DSA|CC_IssueAgency:string
        (patron:string executor:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
    )
    (defun AQP-DSA|C_CloseAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
    )
    (defun AQP-DSA|CC_ReopenAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
    )
    (defun AQP-DSA|C_RecomputeCapture:string
        (patron:string fvt-id:string score-entity-id:string)
    )
    (defun AQP-DSA|C_SetOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
    )
    (defun AQP-DSA|C_OracleWrite:string
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
    )
    (defun AQP-DSA|C_WithdrawRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
    )
    (defun AQP-DSA|C_BurnRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
    )
    (defun AQP-DSA|C_FuelRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
    )
    (defun AQP-DSA|C_SetAgencyFee:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
    )
    (defun AQP-DSA|C_SetAgencyAdminName:string
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
    )
    (defun AQP-DSA|C_SetAgencySlots:string
        (patron:string executor:string fvt-id:string score-entity-id:string slot-limit:integer topup-pct:integer)
    )
    (defun AQP-DSA|A_ToggleExternalOracle:string (patron:string executor:string on:bool))
    (defun AQP-DSA|A_SetOracleValidity:string (patron:string executor:string seconds:integer))


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun AQP-FVT|CC_ClearPoolSweep:string (patron:string pool-id:string))
    (defun AQP-FVT|Cp_FvtFixSlice:string (patron:string fvt-id:string reward-dptf-id:string users:[string]))
    (defun AQP-POOL|CC_FinalizeScoreRevoke:string (patron:string executor:string pool-id:string score-id:string))
    (defun AQP-POOL|CC_ReassignCollectableStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_ReassignOrtoStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-STAKE|C_ReassignCollectableStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    ;;THE EIGHT SHORT STAKE / UNSTAKE WRAPPERS. Each mirrors its `AQP-POOL|CC_` sibling exactly;
    ;;only the settle-bundle source differs. See the banner in the module body.
    (defun AQP-STAKE|C_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal))
    (defun AQP-STAKE|C_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal))
    (defun AQP-STAKE|C_StakeOrtoFungible:string
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer]))
    (defun AQP-STAKE|C_UnstakeOrtoFungible:string
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer]))
    (defun AQP-STAKE|C_StakeSemiFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun AQP-STAKE|C_UnstakeSemiFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    ;;NONCES ONLY, mirroring `AQP-POOL|CC_StakeNonFungibleCollectable`. It is the ONE asymmetry
    ;;in the collectable surface -- the NF STAKE polls `DPDC::UR_AccountNoncesSupplies` itself
    ;;while its three siblings take the amounts -- and the twin has to reproduce it, or a client
    ;;that swaps `CC_` for `C_` has to change its argument list too.
    (defun AQP-STAKE|C_StakeNonFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer]))
    (defun AQP-STAKE|C_UnstakeNonFungibleCollectable:string
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun AQP-POOL|CC_ReassignOrtoStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary:string (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        ))
    (defun AQP-POOL|CC_UpdateScoreMultipliers:string (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal))
    (defun AQP-POOL|CCp_BackfillScoreSlice:string (patron:string pool-id:string score-id:string beneficiaries:[string]))
    (defun AQP-POOL|CCp_ReleaseSpecialCustodial:string (patron:string pool-id:string executee:string dpof-id:string nonce:integer))
    (defun AQP-POOL|CCp_StakeSpecialCustodial:string (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        ))
    (defun AQP-POOL|C_BeginScoreRevoke:string (patron:string executor:string pool-id:string score-id:string))
    (defun AQP-POOL|Cp_DrainScoreSlice:string (patron:string pool-id:string score-id:string accounts:[string]))
    (defun UC_FormatStakeCollectableResult:string (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        ))
    (defun UC_FormatStakeOrtoFungibleResult:string (pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonce-count:integer))
    (defun UC_FormatStakeTrueFungibleResult:string (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal))
    (defun UC_FormatUnstakeCollectableResult:string (pool-id:string owner-id:string collectable-id:string son:bool nonce-count:integer))
    (defun UC_FormatUnstakeOrtoFungibleResult:string (pool-id:string owner-id:string dpof-id:string nonce-count:integer))
    (defun UC_FormatUnstakeTrueFungibleResult:string (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal))
    (defun UC_FormatVacateCollectableResult:string (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        ))
    (defun UC_ShortAccount:string (account:string))

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun AQP-SCR|A_MakeScoreCritical:string (executor:string score-id:string))
)
;;
(module TS02-C3 GOV
    @doc "TALOS Stage 2 Client Functiones Part 3 - Acquisition Pools Functions"

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_ClientThreeV22)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;;
    ;;Defaults for AQP-FVT|C_IssueGenericEarningVault. Named rather than inlined because each one
    ;;is a class rule a caller would otherwise have to know: getting any of them wrong builds a
    ;;vault that looks issued and cannot be staked.
    (defconst GV|PRECISION:integer                      6)
    (defconst GV|MX_FROZEN:decimal                      2.0)
    (defconst GV|POOL_CLASS_TF:integer                  1)      ;;aqp-class 1 = non-LP true fungible
    (defconst GV|FVT_CLASS_VAULT:integer                1)      ;;fvt-class 1 = Vault
    (defconst GV|SCORE_ENTITY_SCORE:integer             1)
    (defconst GV|COMMON_BAR:string                      "|")
    (defconst GOV|MD_TS02-C3                            (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|TS02-C3_ADMIN)))
    (defcap GOV|TS02-C3_ADMIN ()                        (enforce-guard GOV|MD_TS02-C3))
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
    (defconst P|I                                       (P|Info))
    ;;{P2}  schemas
    ;;{P3}  tables
    ;;
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    ;;{P4}  capabilities
    (defcap P|TS ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (gap:bool (ref-DALOS::UR_GAP))
            )
            (enforce (not gap) "While Global Administrative Pause is online, no client Functions can be executed")
            (compose-capability (P|TALOS-SUMMONER))
        )
    )
    (defcap P|TALOS-SUMMONER ()
        @doc "Talos Summoner Capability"
        true
    )
    (defcap P|ADMINISTRATIVE-SUMMONER ()
        @doc "ADMIN-GATED Talos summoner — P|TS plus this module's deploy keyset. Added 2026-10-29 for \
            \ the gasless reward-eviction pair (AQP-EVCT|Ap_EvictMultiRewards, AQP-EVCT|AA_FullEvictRewards), \
            \ copying TS01-A's capability of the same name. \
            \ \
            \ WHY A SEPARATE GATE EXISTS AT ALL: every other admin path in Talos reaches an `A_` core \
            \ that enforces its own GOV keyset, so P|TS is sufficient there. Reward eviction does not \
            \ -- AQP-EVCT gates on FVT OWNERSHIP -- so without this, a wrapper that supplies the \
            \ gasless patron would be an unmetered IGNIS path open to every FVT owner. \
            \ \
            \ It names no account: <executor> is the actor and AQP-EVCT still checks that it owns the \
            \ FVT. Composition order is authorisation-then-validation by way of P|TS, which carries \
            \ the GAP check."
        (compose-capability (P|TS))
        (compose-capability (GOV|TS02-C3_ADMIN))
    )
    ;;{P5}  functions
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        ;;DEFAULT ADDED 2026-09-14 (owner ruling). This was a bare `read`, which RAISES
        ;;`No value found in table <M>_P|MT for key: InterModulePolicies` when the row does not
        ;;exist -- i.e. before ANY module has registered. P|UEV_IMC is built on this, so in that
        ;;window the inter-module gate answered with a raw table error naming a row key instead of
        ;;refusing cleanly. Surfaced by the X-01 repair, which removed the harness registration
        ;;that had been creating the row as a side effect.
        ;;
        ;;The default is the module's OWN SECURE capability guard, which is exactly what
        ;;P|A_AddIMP already seeds the row with. So reader and writer now agree on what an
        ;;unregistered policy list contains, and the gate's answer is the same before and after
        ;;the first registration: satisfiable only from inside this module.
        (with-default-read P|MT P|I
            {"m-policies" : [(create-capability-guard (SECURE))]}
            {"m-policies" := mp}
            mp
        )
    )
    (defun P|UEV_IMC ()
        (let
            (
                (ref-U|G:module{OuronetGuardsV2} U|G)
            )
            (ref-U|G::UEV_Any (P|UR_IMP))
        )
    )
    (defun P|A_Add (policy-name:string policy-guard:guard)
        (with-capability (GOV|TS02-C3_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|TS02-C3_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp)
                                mp
                                (ref-U|LST::UC_AppL mp policy-guard)
                            )
                        }
                    )
                )
            )
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
        (with-capability (GOV|TS02-C3_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
                    ;;
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (!= policy-guard dg) "The module's own SECURE seed cannot be revoked")
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)}
                    )
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
        (with-capability (GOV|TS02-C3_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I
                    {"m-policies" : (distinct policy-guards)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                (ref-P|ANK:module{OuronetPolicyV2} AQP-ANK)
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|VCT:module{OuronetPolicyV2} AQP-VCT)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|MTX-AQP:module{OuronetPolicyV2} MTX-AQP)
                (ref-P|DSA:module{OuronetPolicyV2} AQP-DSA)
                (ref-P|EVCT:module{OuronetPolicyV2} AQP-EVCT)
                (ref-P|STAKE:module{OuronetPolicyV2} AQP-STAKE)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|TS01-A::P|A_AddIMP mg)
            (ref-P|ANK::P|A_AddIMP mg)
            (ref-P|SCR::P|A_AddIMP mg)
            (ref-P|AQP::P|A_AddIMP mg)
            (ref-P|FVT::P|A_AddIMP mg)
            (ref-P|VCT::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            ;; MTX-AQP defpact wrapper below — register the Talos summoner as an allowed IMC caller of MTX-AQP.
            (ref-P|MTX-AQP::P|A_AddIMP mg)
            ;; DSA vault/agency wrappers below — register the Talos summoner as an allowed IMC caller of AQP-DSA.
            (ref-P|DSA::P|A_AddIMP mg)
            ;; Reward-eviction wrappers below — register the Talos summoner as an allowed IMC caller
            ;; of AQP-EVCT. Both of its client entrypoints open with P|UEV_IMC, so without this row
            ;; every AQP-EVCT|* wrapper dies with "None of the guards passed".
            (ref-P|EVCT::P|A_AddIMP mg)
            ;;AQP-STAKE — the SHORT `C_Reassign*` twins are gated by P|UEV_IMC exactly as their
            ;;LONG siblings on AQP-FVT are, so Talos needs a seat here or the cheap variant
            ;;is unreachable while the expensive one works -- a failure that would look like
            ;;the new module being broken rather than unregistered.
            (ref-P|STAKE::P|A_AddIMP mg)
            ;;IGNIS RESTRUCTURE 2026-09-20: the collectors became protected X_ functions
            ;;behind `P|UEV_IMC`, so every module that bills must be a registered IMP peer
            ;;of IGNIS or the fee call dies with "None of the guards passed".
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defun P|A_DefineUnity ()
        @doc "Registers this Talos as a trusted inter-module caller of UNITY -- the ONE \
            \ registration that cannot ride in `P|A_Define`. \
            \ \
            \ WHY IT IS SEPARATE. UNITY lives in `stoa-ns` and its `P|A_AddIMP` is gated by \
            \ `GOV|STOA_MASTERS`, the seven STOA master keysets -- not by anything Ouronet \
            \ holds. Folding this into `P|A_Define` would make EVERY policy definition, on \
            \ every deploy and in every test fixture, require a STOA master signature it has \
            \ no reason to carry. Keeping it apart means one extra transaction in the UNITY \
            \ runbook instead of a new signing requirement on an existing step. \
            \ \
            \ WHAT IT UNLOCKS: `AQP-SCR|A_MakeScoreCritical`, whose whole body is a call to \
            \ UNITY's IMC-gated `XE_UVV|LinkScore`. That gate is satisfied from the CALL \
            \ STACK, so without this row the orchestrator dies with \"None of the guards \
            \ passed\" -- the same deploy-level gap that once left launchpad collectable fuel \
            \ IMC-blocked with no test able to see it. \
            \ \
            \ IT RIDES UNITY'S ORDINARY CHAIN, WHICH STAYS MUTABLE FOR EVER. That is \
            \ deliberate on UNITY's side: the mint sits behind a SEPARATE, one-way-sealed \
            \ chain, precisely so that protecting block production does not also freeze this \
            \ registration. A single latched chain would have made the order of two deploy \
            \ steps unrecoverable -- seal first and no Score could ever be linked, by anyone."
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;{3.2}  schemas
    ;;{3.3}  tables

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
    ;;
    ;;  ONE EVENT PER CORE FUNCTION CALLED -- owner ruling, 2026-10-14.
    ;;
    ;;  A Talos shell that merely FORWARDS to a core function must not carry `@event`: the core
    ;;  module's own capability already emits one, and two capabilities firing for a single
    ;;  operation puts two near-identical events on one transaction, which is what the explorer
    ;;  showed for `CC_ReassignTrueFungibleStakeBeneficiary` (`FVT|C>REASSIGN-TRUE-FUNGIBLE-
    ;;  BENEFICIARY` from AQP-FVT *and* `AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY` from here).
    ;;  `P|TS` alone is enough for the gas/IMC scope these shells exist to provide.
    ;;
    ;;  THE EXCEPTION, and the only one: where the core function being called carries NO evented
    ;;  capability of its own, the Talos cap is the single event and stays. That is why the nine
    ;;  stake/unstake caps below KEEP `@event` -- `FVT|C>TRUE-FUNGIBLE-STAKE-FLOW`,
    ;;  `FVT|C>ORTO-FUNGIBLE-STAKE-FLOW` and `FVT|C>COLLECTABLE-STAKE-FLOW` are not evented, and
    ;;  one shared `direction:bool` recipe cap could not tell a stake from an unstake anyway.
    ;;  Stripping those would leave the entire AQP stake surface with no event at all.
    ;;
    ;;  Orchestration is NOT an exception: a shell that drives several evented core functions
    ;;  legitimately shows several events -- one per real operation -- and still adds none here.
    ;;
    ;;  Measured before the change: 23 of this module's 28 defcaps were evented, against ZERO in
    ;;  every other Talos module in the tree (all six Stage-1 Talos, TS02-C1, TS02-C2, TS02-DPAD).
    ;;  14 stripped here; 9 kept under the exception above.
    (defcap AQP|C>STAKE-TRUE-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "AQP client event: stake TrueFungible. Composes P|TS only; sovereign recipe in FVT::CC_TrueFungibleStakeFlow."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-TRUE-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "AQP client event: unstake TrueFungible. Composes P|TS only; sovereign recipe in FVT::CC_TrueFungibleStakeFlow."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        @doc "AQP client event: stake SLEEPING batches under pool custody. Composes P|TS only. \
            \ Distinct from `AQP|C>STAKE-ORTO-FUNGIBLE` so the explorer can tell a custodial stake \
            \ from an ordinary one -- they differ in who the tracker names as owner, which is \
            \ exactly the fact an observer needs and cannot otherwise see."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>RELEASE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        @doc "AQP client gate: release a MATURED custodial sleeping position. Composes P|TS only; \
            \ maturity is enforced by VST and custody by AQP-FVT. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-FVT::FVT|C>RELEASE-SPECIAL-CUSTODIAL,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-ORTO-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal])
        @doc "AQP client event: stake OrtoFungible. nonces and nonce-amounts are resolved before this cap \
            \ (DPOF::UR_NoncesSupplies — whole nonce only) so the explorer records the exact legs moved."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-ORTO-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal])
        @doc "AQP client event: unstake OrtoFungible. nonces and nonce-amounts resolved before this cap \
            \ (DPOF::UR_NoncesSupplies — whole nonce only) for explorer visibility."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "AQP client event: stake DPSF collectable (son=true). Composes P|TS only."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "AQP client event: unstake DPSF collectable (son=true). Composes P|TS only."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "AQP client event: stake DPNF collectable (son=false). Composes P|TS only."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "AQP client event: unstake DPNF collectable (son=false). Composes P|TS only."
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|A>MAKE-SCORE-CRITICAL (executor:string score-id:string)
        @doc "ADMIN event: bind <score-id> to the Unity Vesta Vault, making it CRITICAL. \
            \ EVERY condition lives here -- authorisation, the actor's identity, and all four \
            \ business rules -- so the defun below is wiring and nothing else. \
            \ \
            \ AUTHORISATION FIRST, then the actor, then validation. `P|ADMINISTRATIVE-SUMMONER` \
            \ is composed before any business rule is read, per the 2026-09-14 ruling: a \
            \ business `enforce` that runs first SHADOWS the admin gate, and a shadowed gate is \
            \ indistinguishable from an absent one -- deleting it would not turn a single test \
            \ red. \
            \ \
            \ WHY THE ADMIN GATE IS HERE AT ALL. UNITY's `XE_UVV|LinkScore` is INTER-MODULE: it \
            \ admits this module and asks nothing about who called this module. Without the \
            \ keyset, every holder of a pool could point the Unity vault at a score of their \
            \ choosing. \
            \ \
            \ <executor> IS THE ACTOR, RECORDED AND PROVEN. Ouronet's canon is that every \
            \ function names who executed it, and `CAP_EnforceAccountOwnership` is what makes \
            \ the name mean something -- without it the field is a label anyone could fill in. \
            \ There is no patron and no executee: this is pure governance, it bills no IGNIS, \
            \ and it acts on a Score rather than on behalf of a second party. \
            \ \
            \ THE POOL IS DERIVED, NOT PASSED. A score's `aqpool-link` already names the pool \
            \ that employs it, so taking a pool-id as an argument invited a caller to supply \
            \ one that disagrees with it -- and the earlier version did exactly that, checking \
            \ `(contains score-id (URC_PoolActiveScoreIds pool-id))` against a pool the caller \
            \ chose. Reading the link instead makes the two impossible to disagree, and the \
            \ non-BAR test then carries the whole weight of EMPLOYED. \
            \ \
            \ THE FOUR RULES, AND WHY EACH: \
            \   CLASS 1 ONLY -- true fungible. Class 0 is excluded even though LP tokens are \
            \   true fungibles: an LP score weighs pool LEGS against an `lp-denominator`, a \
            \   different quantity that happens to share a type. Classes 2-4 are excluded \
            \   because a score-definition revision can rewrite a collectable score's whole \
            \   weight basis underneath a live payout. \
            \   EMPLOYED -- `aqpool-link` is not BAR. An unemployed score has nothing pushing \
            \   weights, so the vault would pay for ever against a participant set that can \
            \   never change. \
            \   EMPTY -- nobody staked yet. A score with live stakers has weights ALREADY in \
            \   AQP's tables and none in UNITY's; linking it would start the vault from a blank \
            \   list while the world believes those stakes are earning, and no re-sync exists. \
            \   Both halves are asserted -- `nzs-count` counts participants, the DEB total sums \
            \   their weight -- so a bug in either one alone is caught. \
            \ \
            \ THE DEB TOTAL, NOT THE BOOSTED ONE, and that came from a measurement. A 100-unit \
            \ stake on an unboosted class-1 score leaves base 100, deb 100 and BOOSTED 0.0 -- \
            \ that field is populated only where a boost link exists. A check against the \
            \ boosted total was satisfied by EVERY unboosted score however heavily staked. \
            \ \
            \ UNITY REFUSES A SECOND LINK ITSELF, so there is no check for it here. Duplicating \
            \ that rule would be a second implementation of something UNITY already owns."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (compose-capability (P|ADMINISTRATIVE-SUMMONER))
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (let
                (
                    (pool-id:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                )
                (enforce
                    (fold (and) true
                        [ (= 1 (ref-SCR::UR_SCR|ScoreClass score-id))
                          (!= pool-id GV|COMMON_BAR)
                          (= 0 (ref-SCR::UR_SCR|ScoreNzsCount score-id))
                          (= 0.0 (ref-SCR::UR_SCR|ScoreTotalDebScore score-id)) ])
                    (format
                        "Score {} cannot be made critical: needs score-class 1 (TRUE FUNGIBLE, got {}), employment by a pool (aqpool-link {}), and no stakers (nzs {}, deb weight {})"
                        [ score-id
                          (ref-SCR::UR_SCR|ScoreClass score-id)
                          pool-id
                          (ref-SCR::UR_SCR|ScoreNzsCount score-id)
                          (ref-SCR::UR_SCR|ScoreTotalDebScore score-id) ]))
            )
        )
    )
    (defcap AQP|C>UPDATE-SCORE-MULTIPLIERS
        (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @doc "AQP client gate: re-set a score's frozen/sleeping multipliers. Composes P|TS only. \
            \ THE TALOS MIRROR CARRIES NO VALIDATION, deliberately and like its siblings: acquiring \
            \ it is what puts a registered inter-module guard in scope so the core client's \
            \ `P|UEV_IMC` passes. The real conditions — the emptiness gate in AQP-POOL, and \
            \ ownership plus the ordering invariant in AQP-SCORE — are enforced by the modules that \
            \ can actually see what they are checking. Duplicating them here would be a second \
            \ copy free to drift. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>UPDATE-SCORE-MULTIPLIERS,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>BEGIN-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string slot-index:integer)
        @doc "AQP client gate: phase 1 of a score revoke — vacate the slot, freeze the pool. \
            \ Composes P|TS only; the conditions live in AQP-POOL, which can see the slots. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>BEGIN-SCORE-REVOKE,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>DRAIN-SCORE-SLICE
        (patron:string pool-id:string score-id:string accounts:[string])
        @doc "AQP client gate: phase 2 — one fed slice of a score drain. Composes P|TS only. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>DRAIN-SCORE-SLICE,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>FINALIZE-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string)
        @doc "AQP client gate: phase 3 — cut the aqpool-link once the drain is complete. \
            \ Composes P|TS only. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>FINALIZE-SCORE-REVOKE,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-ORTO-BENEFICIARY
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        @doc "AQP client gate: redirect who earns from an already-staked orto position, custody \
            \ or not. Composes P|TS only -- the conditions live in AQP-FVT, which can see the \
            \ tracker row. Renamed from AQP|C>REASSIGN-CUSTODIAL-BENEFICIARY, 2026-10-11: custody \
            \ is retired, so this now covers every staked sleeping position, not only one locked \
            \ under the pool's name. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-FVT::FVT|C>REASSIGN-ORTO-BENEFICIARY,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        @doc "AQP client gate: the NFT/SFT counterpart of AQP|C>REASSIGN-ORTO-BENEFICIARY. \
            \ Composes P|TS only -- the conditions live in AQP-FVT. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-FVT::FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        @doc "AQP client gate: the TF counterpart of AQP|C>REASSIGN-ORTO-BENEFICIARY -- redirect \
            \ who earns from an already-staked true-fungible position, native or frozen, in whole \
            \ or in part. Composes P|TS only -- the conditions live in AQP-FVT, which can see the \
            \ tracker row. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-FVT::FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap FVT|C>CLEAR-POOL-SWEEP
        (patron:string pool-id:string)
        @doc "AQP-FVT client gate: release a pool's sweep freeze. Composes P|TS only. \
            \ Mirrors AQP-FVT's cap, not AQP-POOL's: the release lives in AQP-FVT because the \
            \ freeze has two owners and only that module can see both. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-FVT::FVT|C>CLEAR-POOL-SWEEP,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>BACKFILL-SCORE-SLICE
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        @doc "AQP client gate: one fed slice of the score re-rate sweep. Composes P|TS only. \
            \ No validation here, as for every mirror beside it — acquiring this is what puts a \
            \ registered inter-module guard in scope so the core client's `P|UEV_IMC` passes, and \
            \ the real conditions live in AQP-POOL, the only module that can see the tracker. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>BACKFILL-SCORE-SLICE,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-TF-ANCHORS
        (patron:string beneficiary-id:string dptf-id:string)
        @doc "AQP client gate: pool-agnostic TF anchor repair. Composes P|TS only. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>SYNC-TF-ANCHORS,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-SEMI-FUNGIBLE-ANCHORS
        (patron:string beneficiary-id:string dpsf-id:string)
        @doc "AQP client gate: pool-agnostic DPSF anchor repair. Composes P|TS only. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>SYNC-COLLECTABLE-ANCHORS,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-NON-FUNGIBLE-ANCHORS
        (patron:string beneficiary-id:string dpnf-id:string)
        @doc "AQP client gate: pool-agnostic DPNF anchor repair. Composes P|TS only. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-POOL::AQP|C>SYNC-COLLECTABLE-ANCHORS,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    (defcap AQP|C>ABORT-VACATE
        (patron:string pool-id:string)
        @doc "AQP client gate: clear vacate-in-progress (stake stays disabled). Composes P|TS only. \
            \ NOT EVENTED: the single event for this operation is\
            \ AQP-VCT::VCT|C>ABORT-VACATE-POOL,\
            \ which this shell forwards to -- see the {C3} banner for the rule."
        (compose-capability (P|TS))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    ;;{5.2}  Compute [UC]
    ;;
    (defun UC_ShortAccount:string (account:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UC_ShortAccount account)
        )
    )
    (defun UC_FormatStakeTrueFungibleResult:string
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "Stake success text: self-stake when owner=beneficiary; else names short owner and beneficiary."
        (if (= owner-id beneficiary-id)
            (format "Successfully staked TrueFungible {} amount {} into Pool {} (self-stake, {}). "
                [dptf-id amount pool-id (UC_ShortAccount owner-id)]
            )
            (format "Successfully staked TrueFungible {} amount {} into Pool {} for beneficiary {} (owner {}). "
                [dptf-id amount pool-id (UC_ShortAccount beneficiary-id) (UC_ShortAccount owner-id)]
            )
        )
    )
    (defun UC_FormatUnstakeTrueFungibleResult:string
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @doc "Unstake success text: self-stake when owner=beneficiary; else names short owner and beneficiary."
        (if (= owner-id beneficiary-id)
            (format "Successfully unstaked TrueFungible {} amount {} from Pool {} (self-stake, {}). "
                [dptf-id amount pool-id (UC_ShortAccount owner-id)]
            )
            (format "Successfully unstaked TrueFungible {} amount {} from Pool {} for beneficiary {} (owner {}). "
                [dptf-id amount pool-id (UC_ShortAccount beneficiary-id) (UC_ShortAccount owner-id)]
            )
        )
    )
    (defun UC_FormatStakeOrtoFungibleResult:string
        (pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonce-count:integer)
        @doc "Stake OF success text (whole-nonce Transfer)."
        (if (= owner-id beneficiary-id)
            (format "Successfully staked OrtoFungible {} ({} whole nonces) into Pool {} (self-stake, {}). "
                [
                    dpof-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount owner-id)
                ]
            )
            (format "Successfully staked OrtoFungible {} ({} whole nonces) into Pool {} for beneficiary {} (owner {}). "
                [
                    dpof-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount beneficiary-id)
                    (UC_ShortAccount owner-id)
                ]
            )
        )
    )
    (defun UC_FormatUnstakeOrtoFungibleResult:string
        (pool-id:string owner-id:string dpof-id:string nonce-count:integer)
        @doc "Unstake OF success text; beneficiary resolved from tracker in sovereign phase 1."
        (format "Successfully unstaked OrtoFungible {} ({} whole nonces) from Pool {} (owner {}). "
            [
                dpof-id
                nonce-count
                pool-id
                (UC_ShortAccount owner-id)
            ]
        )
    )
    (defun UC_FormatStakeCollectableResult:string
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        )
        @doc "Stake collectable success text."
        (if (= owner-id beneficiary-id)
            (format "Successfully staked {} {} ({} nonces) into Pool {} (self-stake, {}). "
                [
                    (if son "DPSF" "DPNF")
                    collectable-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount owner-id)
                ]
            )
            (format "Successfully staked {} {} ({} nonces) into Pool {} for beneficiary {} (owner {}). "
                [
                    (if son "DPSF" "DPNF")
                    collectable-id
                    nonce-count
                    pool-id
                    (UC_ShortAccount beneficiary-id)
                    (UC_ShortAccount owner-id)
                ]
            )
        )
    )
    (defun UC_FormatUnstakeCollectableResult:string
        (pool-id:string owner-id:string collectable-id:string son:bool nonce-count:integer)
        @doc "Unstake collectable success text."
        (format "Successfully unstaked {} {} ({} nonces) from Pool {} (owner {}). "
            [
                (if son "DPSF" "DPNF")
                collectable-id
                nonce-count
                pool-id
                (UC_ShortAccount owner-id)
            ]
        )
    )
    (defun UC_FormatVacateCollectableResult:string
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce-count:integer
        )
        @doc "Vacate collectable success text (pool-owner forced unstake)."
        (format "Successfully vacated {} {} ({} nonces) from Pool {} (owner {} → beneficiary {}). "
            [
                (if son "DPSF" "DPNF")
                collectable-id
                nonce-count
                pool-id
                (UC_ShortAccount owner-id)
                (UC_ShortAccount beneficiary-id)
            ]
        )
    )
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;;ADDED 2026-09-19. The generic-vault cost reader. It lives HERE, under {5.3} Read, and not
    ;;beside the client function it prices: URCi_ is a reader, and the canonical section order
    ;;puts every UR/URC/URH/URCi/INFO in this block regardless of what consumes it.
    (defun URCi_IssueGenericEarningVault:object{IgnisCollectorV4.OutputCumulator}
        (owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        @doc "Cost reader for AQP-FVT|C_IssueGenericEarningVault: the six component cumulators, \
            \ concatenated exactly as the operation concatenates them."
        ;;WHY IT COMPOSES RATHER THAN NAMING A PRICE. The operation is six core calls; its cost is
        ;;whatever those six cost. Writing a standalone price here would be a SECOND definition of
        ;;the same number, free to drift from the first -- the failure this codebase has found in
        ;;its own artefacts repeatedly. Concatenating the same six readers the operation's own
        ;;cumulators come from means the preview cannot disagree with the charge by construction.
        ;;
        ;;The component readers live in four different modules, and two of them are on RPS rather
        ;;than FVT (AddScoreEntity, AddRewardLink) -- which is worth knowing, because looking for
        ;;them on FVT beside the ops they price finds nothing.
        (let*
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                ;;
                (score-name:string (concat [vault-name "Score"]))
                (pool-name:string (concat [vault-name "Pool"]))
                (fvt-name:string (concat [vault-name "Vault"]))
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-SCR::URCi_IssueScore owner-konto [score-id])
                    (ref-AQP::URCi_Issue [pool-id])
                    (ref-AQP::URCi_AddScore [pool-id score-id])
                    (ref-FVT::URCi_Issue owner-konto [fvt-id])
                    ;;THE LAST TWO ARE BUILT HERE RATHER THAN CALLED, and the reason is specific.
                    ;;RPS::URCi_AddScoreEntity and URCi_AddRewardLink resolve their active-account
                    ;;with `UR_FVT|OwnerKonto fvt-id` -- a READ of the FVT row. For a PREVIEW of a
                    ;;vault that does not exist yet, that row is absent and the reader aborts:
                    ;;  No value found in table RPS_FVT|T|RewardAggregate for key: <name>Vault-...
                    ;;A cost preview for a CREATION operation cannot depend on reading the thing it
                    ;;is about to create. (Found by running it; the RT-K family is about exactly
                    ;;this class of preview/exec divergence.)
                    ;;
                    ;;The PRICE is not the problem -- it is static, from the same price-table keys
                    ;;below. Only the active-account came from the row, and here it is `owner-konto`,
                    ;;which the caller supplies. So these two use the identical UC_IgnisPrice keys
                    ;;and substitute the account. No price is restated; nothing can drift.
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-IGNIS::UC_IgnisPrice "AQP-FVT|C_AddScoreEntity" "add-score-entity")
                        owner-konto (ref-IGNIS::URC_IsVirtualGasZero) [fvt-id score-id])
                    (ref-IGNIS::UDC_ConstructOutputCumulator
                        (ref-IGNIS::UC_IgnisPrice "AQP-FVT|C_AddRewardLink" "add-reward-link")
                        owner-konto (ref-IGNIS::URC_IsVirtualGasZero)
                        [fvt-id reward-dptf-id GV|COMMON_BAR])
                ]
                []
            )
        )
    )


    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;;{5.7}  User [A/C]
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-POOL|CC_VacateTrueFungible:string
        (patron:string executor:string pool-id:string)
        @doc "Vacate rehaul — pool-owner vacate of a pool's TrueFungible leg only (one tx; used standalone or by \
            \ the agnostic CC_FullVacate for a class-1 TF+OF pool). Owner enforced in VCT|C>VACATE; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateTrueFungible executor pool-id))
                (format "Successfully vacated the TrueFungible leg of Pool {}." [pool-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-POOL|CC_VacateOrtoFungible:string
        (patron:string executor:string pool-id:string dpof-id:string)
        @doc "Vacate rehaul — pool-owner vacate of ONE OrtoFungible asset of a pool (one tx; standalone or per \
            \ class-1 satellite). Owner enforced in VCT|C>VACATE; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateOrtoFungible patron executor pool-id dpof-id))
                (format "Successfully vacated OrtoFungible {} of Pool {}." [dpof-id pool-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-POOL|CC_VacateSemiFungible:string
        (patron:string executor:string pool-id:string dpsf-id:string)
        @doc "Vacate rehaul — pool-owner vacate of the DPSF (semi-fungible) collection of a class-3 pool (one tx). \
            \ Owner enforced in VCT|C>VACATE; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateSemiFungible executor pool-id dpsf-id))
                (format "Successfully vacated SemiFungible {} of Pool {}." [dpsf-id pool-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-POOL|CC_VacateNonFungible:string
        (patron:string executor:string pool-id:string dpnf-id:string)
        @doc "Vacate rehaul — pool-owner vacate of the DPNF (non-fungible) collection of a class-4 pool (one tx). \
            \ Owner enforced in VCT|C>VACATE; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateNonFungible executor pool-id dpnf-id))
                (format "Successfully vacated NonFungible {} of Pool {}." [dpnf-id pool-id])
            )
        )
    )
    (defun AQP-DSA|C_DefineDelegationVault:string
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
        @doc "DSA (Talos): bind a class-0 FVT as a delegation vault (score-entity model + unit-score) and PIN \
            \ the multiplet family its LADDER lanes must use (PureV39); collects IGNIS on patron. Only the \
            \ FVT owner may run it. \
            \ \
            \ The pin binds MULTIPLET_BASE lanes only -- a PLAIN lane carries no family and is always \
            \ admissible, which is how a delegation vault pays one token flat across the whole score."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_DefineDelegationVault patron executor fvt-id model-id unit-score
                            multiplet-family-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "DSA vault defined on FVT {} (model {}, unit-score {}, ladder family {})."
                    [fvt-id model-id unit-score multiplet-family-id])
            )
        )
    )
    (defun AQP-DSA|C_SetOracleAuth:string
        (patron:string executor:string fvt-id:string oracle-guard:guard)
        @doc "DSA (Talos): owner authorizes the delegated oracle key for a vault + arms the 25h capture expiry; \
            \ collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetOracleAuth patron executor fvt-id oracle-guard)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Oracle authority set + oracle-on armed on FVT {}." [fvt-id])
            )
        )
    )
    (defun AQP-DSA|C_OracleWrite:string
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        @doc "DSA (Talos): the delegated oracle writes an agency's daily {nodes, uptime} + recomputes its capture \
            \ (fresh oracle-ts); collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_OracleWrite patron fvt-id score-entity-id nodes uptime)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Oracle wrote nodes {} / uptime {}‰ for agency {}." [nodes uptime score-entity-id])
            )
        )
    )
    (defun AQP-DSA|C_WithdrawRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "DSA (Talos): the FVT owner withdraws the whole royalty pool of <reward-dptf-id> on vault <fvt-id> to \
            \ the owner konto; collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_WithdrawRoyalty patron executor fvt-id reward-dptf-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Royalty pool of {} on FVT {} withdrawn to the owner." [reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-DSA|C_BurnRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string)
        @doc "DSA (Talos): the FVT owner BURNS the whole royalty pool of <reward-dptf-id> on vault <fvt-id>; \
            \ collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_BurnRoyalty patron executor fvt-id reward-dptf-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Royalty pool of {} on FVT {} burned." [reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-DSA|C_FuelRoyalty:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "DSA (Talos): the FVT owner FUELS <swpair> with the whole royalty pool of <reward-dptf-id> on vault \
            \ <fvt-id> (adds liquidity, no LP mint); collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_FuelRoyalty patron executor fvt-id reward-dptf-id swpair)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Royalty pool of {} on FVT {} fueled into swpair {}." [reward-dptf-id fvt-id swpair])
            )
        )
    )
    (defun AQP-DSA|C_SetAgencyFee:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        @doc "DSA (Talos): the FVT owner changes a delegation agency's operator fee (reprices only future injects); \
            \ collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetAgencyFee patron executor fvt-id score-entity-id fee-per-mille)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Agency {} fee set to {} per-mille." [score-entity-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|C_SetAgencyAdminName:string
        (patron:string executor:string fvt-id:string score-entity-id:string admin-name:string)
        @doc "DSA (Talos): the VAULT OWNER sets the administrative name this vault displays for \
            \ one of its agencies. BAR clears it. \
            \ \
            \ IT DOES NOT TOUCH THE OPERATOR'S OWN NAME. `DSA|Agency.display-name` stays as the \
            \ operator set it, and the resolver prefers this override only when it is not BAR -- \
            \ so a client can show the override and the true name together, and the override \
            \ reads as an override rather than a rewrite of someone else's choice. \
            \ \
            \ Authorisation is DSA|C>SET-AGENCY-ADMIN-NAME's: executor must BE the FVT owner \
            \ and prove it. Bills GAS|SET-AGENCY-ADMIN."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetAgencyAdminName patron executor fvt-id score-entity-id admin-name)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= admin-name BAR)
                    (format "Agency {} administrative name cleared -- its operator's own name shows again." [score-entity-id])
                    (format "Agency {} now displays as {} on this vault." [score-entity-id admin-name])
                )
            )
        )
    )
    (defun AQP-DSA|C_SetAgencySlots:string
        (patron:string executor:string fvt-id:string score-entity-id:string
         slot-limit:integer topup-pct:integer)
        @doc "DSA (Talos): the AGENCY OPERATOR declares how much their agency will admit -- whole \
            \ capture units of BARE score, plus optional topup headroom as a percent of ONE unit. \
            \ 0 slots clears the cap entirely. \
            \ \
            \ THE MESSAGE REPORTS SCORE, NOT UNITS, because the admission test is in score and a \
            \ limit quoted in units is not a number anyone can compare their stake against. \
            \ \
            \ ORACLE-ON CONCEPTS BOTH. With the external oracle off the cap comes from the \
            \ operator's Elite tier and these are inert -- setting them then is allowed, so an \
            \ operator can configure ahead of a switch they do not control. \
            \ \
            \ Authorisation is DSA|C>SET-AGENCY-SLOTS's: executor must BE the agency's operator. \
            \ Bills GAS|SET-AGENCY-ADMIN."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_SetAgencySlots patron executor fvt-id score-entity-id slot-limit topup-pct)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (if (= slot-limit 0)
                    (format "Agency {} admission limit cleared -- it now admits freely." [score-entity-id])
                    (format "Agency {} admits up to {} base score ({} units + {}% of one unit)."
                        [score-entity-id
                         (+ (* (dec slot-limit) (dec (ref-DSA::UR_DSA-TMP|UnitScore fvt-id)))
                            (/ (* (dec topup-pct) (dec (ref-DSA::UR_DSA-TMP|UnitScore fvt-id))) 100.0))
                         slot-limit topup-pct])
                )
            )
        )
    )
    (defun AQP-DSA|A_ToggleExternalOracle:string (patron:string executor:string on:bool)
        @doc "DSA (Talos): MODULE ADMIN (GOV) flip of the SINGULAR GLOBAL external-oracle switch for ALL agencies. \
            \ No IGNIS billing (pure governance, master-signed, no OutputCumulator)."
        (with-capability (P|TS)
            (let
                (
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-DSA::A_ToggleExternalOracle patron executor on)
                (format "Global external-oracle switch set to {}." [on])
            )
        )
    )
    (defun AQP-DSA|A_SetOracleValidity:string (patron:string executor:string seconds:integer)
        @doc "DSA (Talos): MODULE ADMIN (GOV) set of the GLOBAL oracle-validity window (freshness horizon, seconds). \
            \ No IGNIS billing (pure governance, master-signed, no OutputCumulator)."
        (with-capability (P|TS)
            (let
                (
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-DSA::A_SetOracleValidity patron executor seconds)
                (format "Global oracle-validity window set to {} seconds." [seconds])
            )
        )
    )
    ;;
    (defun AQP-ANK|C_RevokeBoostClass:string
        (patron:string executor:string boost-class-id:string)
        @doc "Revokes an empty BoostClass."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-ANK::C_RevokeBoostClass patron executor boost-class-id)
                )
                (format "Successfully revoked BoostClass {}." [boost-class-id])
            )
        )
    )
    (defun AQP-ANK|C_IssueTrueFungibleAnchor:string
        (patron:string executor:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        @doc "Issues a DPTF Anchor. acnoi=true creates BoostClass inline (2x STOA); false links to existing (1x STOA)."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueTrueFungibleAnchor 
                            patron executor anchor-name dptf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dptf-amount
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued TrueFungible Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dptf-id])
                    (format "Successfully issued TrueFungible Anchor {} for {}." [anchor-id dptf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_IssueSemiFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
        @doc "Issues a DPSF Anchor. acnoi=true creates BoostClass inline (2x STOA); false links to existing (1x STOA)."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueSemiFungibleAnchor 
                            patron executor anchor-name dpsf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpsf-nonce
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued SemiFungible Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dpsf-id])
                    (format "Successfully issued SemiFungible Anchor {} for {}." [anchor-id dpsf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_IssueNonFungibleAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
        @doc "Issues a DPNF trait-Anchor. acnoi=true creates BoostClass inline (2x STOA); false links to existing (1x STOA)."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueNonFungibleAnchor 
                            patron executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpnf-trait-key dpnf-trait-value
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued NonFungible Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dpnf-id])
                    (format "Successfully issued NonFungible Anchor {} for {}." [anchor-id dpnf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_IssueNonFungibleSetAnchor:string
        (patron:string executor:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
        @doc "Issues a DPNF set-Anchor. acnoi=true creates BoostClass inline (2x STOA); false links to existing (1x STOA)."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::C_IssueNonFungibleSetAnchor
                            patron executor anchor-name dpnf-id acnoi boost-class-name-or-id anchor-precision anchor-promile dpnf-nonce-class
                        )
                    )
                    (out:[string] (at "output" ico))
                    (anchor-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (if acnoi
                    (format "Successfully issued NonFungible Set Anchor {} (new BoostClass {}) for {}." [anchor-id (at 1 out) dpnf-id])
                    (format "Successfully issued NonFungible Set Anchor {} for {}." [anchor-id dpnf-id])
                )
            )
        )
    )
    (defun AQP-ANK|C_RevokeAnchor:string (patron:string executor:string anchor-id:string)
        @doc "Revokes an existing Anchor, removing it from its BoostClass and AssetAnchors bookkeeping."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                (ref-IGNIS::XE_CollectIgnis patron 
                    (ref-ANK::C_RevokeAnchor patron executor anchor-id)
                )
                (format "Successfully revoked Anchor {}." [anchor-id])
            )
        )
    )
    (defun AQP-SCR|C_SetDebSlot:string
        (patron:string executor:string position:integer score-entity-id:string)
        @doc "Allocate (or clear, with BAR) one of the executor's DEB slots, and collect the \
            \ resulting IGNIS on patron. \
            \ \
            \ WHY THIS ENTRYPOINT EXISTS. Slots auto-populate as scores are touched, first free \
            \ first, and once full nothing is evicted automatically -- so a holder with more \
            \ boostable entities than their Elite tier grants slots needs a way to CHOOSE which \
            \ ones their DEB multiplies. This is that way, and the only one."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_SetDebSlot patron executor position score-entity-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "DEB slot {} of {} now holds {} ({} of {} slots in use)."
                    [ position
                      (ref-I|OURONET::OI|UC_ShortAccount executor)
                      score-entity-id
                      (at "active" (ref-SCR::UR_DebAllocation executor))
                      (ref-SCR::URC_DebSlotCapacityOf executor) ])
            )
        )
    )
    (defun AQP-SCR|C_SetBoostSlot:string
        (patron:string executor:string boost-class-id:string position:integer
         score-entity-id:string)
        @doc "Allocate (or clear, with BAR) one of the executor's SEVEN boost slots for one boost \
            \ class, and collect the resulting IGNIS on patron. Seven is a flat bound per class, \
            \ not tier-derived -- so unlike the DEB allocation there is nothing to reconcile when \
            \ an Elite tier moves."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_SetBoostSlot patron executor boost-class-id position score-entity-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Boost slot {} of class {} for {} now holds {} ({} of 7 in use)."
                    [ position boost-class-id
                      (ref-I|OURONET::OI|UC_ShortAccount executor)
                      score-entity-id
                      (at "active" (ref-SCR::UR_BoostAllocation executor boost-class-id)) ])
            )
        )
    )
    (defun AQP-SCR|C_IssueLiquidityScore:string
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        @doc "Issues score-class 0 (LP) in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueLiquidityScore patron executor score-name precision lp-denominator mx-frozen mx-sleeping)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                ;;REPORTS THE GENERATED score-id, not `score-name`. The name is the caller's own
                ;;INPUT -- echoing it tells them nothing they did not already type, while the id
                ;;(`WonderCoach` -> `WonderCoach-nK4O_C00so9w`) is the only thing the transaction
                ;;produced and the key every later op takes. The core already threaded it out via
                ;;`URCi_IssueScore executor [score-id]`; this just stopped throwing it away.
                ;;StoicSyntax 2.16.2.
                (format "Successfully issued Liquidity Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueTrueFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
        @doc "Issues score-class 1 (DPTF) in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueTrueFungibleScore patron executor score-name precision mx-frozen)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                ;;REPORTS THE GENERATED score-id, not `score-name`. The name is the caller's own
                ;;INPUT -- echoing it tells them nothing they did not already type, while the id
                ;;(`WonderCoach` -> `WonderCoach-nK4O_C00so9w`) is the only thing the transaction
                ;;produced and the key every later op takes. The core already threaded it out via
                ;;`URCi_IssueScore executor [score-id]`; this just stopped throwing it away.
                ;;StoicSyntax 2.16.2.
                (format "Successfully issued TrueFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueOrtoFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        @doc "Issues score-class 2 (DPOF) in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueOrtoFungibleScore patron executor score-name precision mx-sleeping mx-hibernated)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                ;;REPORTS THE GENERATED score-id, not `score-name`. The name is the caller's own
                ;;INPUT -- echoing it tells them nothing they did not already type, while the id
                ;;(`WonderCoach` -> `WonderCoach-nK4O_C00so9w`) is the only thing the transaction
                ;;produced and the key every later op takes. The core already threaded it out via
                ;;`URCi_IssueScore executor [score-id]`; this just stopped throwing it away.
                ;;StoicSyntax 2.16.2.
                (format "Successfully issued OrtoFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueSemiFungibleScore:string
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
        @doc "Issues score-class 3 (DPSF) in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueSemiFungibleScore patron executor score-name precision sft-equality)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                ;;REPORTS THE GENERATED score-id, not `score-name`. The name is the caller's own
                ;;INPUT -- echoing it tells them nothing they did not already type, while the id
                ;;(`WonderCoach` -> `WonderCoach-nK4O_C00so9w`) is the only thing the transaction
                ;;produced and the key every later op takes. The core already threaded it out via
                ;;`URCi_IssueScore executor [score-id]`; this just stopped throwing it away.
                ;;StoicSyntax 2.16.2.
                (format "Successfully issued SemiFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleScore:string
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
        @doc "Issues score-class 4 (DPNF) in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueNonFungibleScore patron executor score-name precision nft-score-model)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                ;;REPORTS THE GENERATED score-id, not `score-name`. The name is the caller's own
                ;;INPUT -- echoing it tells them nothing they did not already type, while the id
                ;;(`WonderCoach` -> `WonderCoach-nK4O_C00so9w`) is the only thing the transaction
                ;;produced and the key every later op takes. The core already threaded it out via
                ;;`URCi_IssueScore executor [score-id]`; this just stopped throwing it away.
                ;;StoicSyntax 2.16.2.
                (format "Successfully issued NonFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_RotateScoreOwnership:string (patron:string executor:string executee:string score-id:string)
        @doc "Rotates score ownership in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_RotateOwnership patron executor executee score-id))
                (format "Successfully rotated ownership for score {} to {}." [score-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
            )
        )
    )
    (defun AQP-SCR|C_ControlScore:string (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @doc "Updates score control flags in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_Control patron executor score-id new-can-upgrade new-can-change-owner)
                )
                (format "Successfully updated control flags for score {}." [score-id])
            )
        )
    )
    (defun AQP-SCR|C_CreateScoreBoostClassLink:string (patron:string executor:string score-id:string boost-class-id:string)
        @doc "Creates score -> boost-class link in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_CreateBoostClassLink patron executor score-id boost-class-id))
                (format "Successfully linked score {} to BoostClass {}." [score-id boost-class-id])
            )
        )
    )
    (defun AQP-SCR|C_CreateScoreBoostLink:string (patron:string executor:string score-id:string boost-score-id:string)
        @doc "Creates score -> boost-score link in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_CreateBoostLink patron executor score-id boost-score-id))
                (format "Successfully linked score {} to boost score {}." [score-id boost-score-id])
            )
        )
    )
    (defun AQP-SCR|C_SetSingleShareWeight:string
        (patron:string executor:string score-id:string flag:bool)
        @doc "Sets whether an EQUITY collection's RAW SHARE -- nonce 1 -- carries weight on this \
            \ score. true = a raw share counts its 1 share; false = only the package nonces 2-8 \
            \ score. Medium IGNIS cost; no native STOA. \
            \ \
            \ THE ONLY SETTING THAT CAN MAKE TWO SCORES OVER THE SAME EQUITY COLLECTION DISAGREE. \
            \ CompanySharesTreasury counts raw shares; SnakesTreasury counts only aggregated \
            \ packages; both employ scores over the same asset. \
            \ \
            \ REVERSIBLE, BUT ONLY ON AN EMPTY SCORE. Refused unless nzs-count is 0 and the score \
            \ is not drift-locked -- the pool employing it must VACATE first, because a weight \
            \ change does not re-value positions already staked."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_SetSingleShareWeight patron executor score-id flag))
                (format "Score {} now weighs a raw single share: {}." [score-id flag])
            )
        )
    )
    (defun AQP-SCR|C_EnableDebBoost:string (patron:string executor:string score-id:string)
        @doc "Enables irreversible DEB boost on the score row. Medium IGNIS cost; no native STOA."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_EnableDebBoost patron executor score-id))
                (format "Successfully enabled DEB boost for score {}." [score-id])
            )
        )
    )
    (defun AQP-SCR|C_LockScoreDrift:string (patron:string executor:string score-id:string)
        @doc "Permanently marks a score drift-proof — irreversible. Refused unless the score is \
            \ already provably drift-free (deb-boost off, no boost-class link), and from then on \
            \ the score accepts neither. This is the per-score half of what a streaming FVT \
            \ requires; the FVT half is AQP-FVT|C_LatchStreamEligible."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_LockScoreDrift patron executor score-id))
                (format "Score {} is now permanently drift-locked." [score-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: AQP|A>MAKE-SCORE-CRITICAL
    (defun AQP-SCR|A_MakeScoreCritical:string (executor:string score-id:string)
        @doc "OURONET ADMIN: bind <score-id> to the Unity Vesta Vault, making it CRITICAL. \
            \ \
            \ WIRING ONLY. Every condition -- the admin keyset, the executor's identity, the \
            \ class, the employment and the emptiness -- lives in \
            \ `AQP|A>MAKE-SCORE-CRITICAL`, which is evented. This body acquires it and makes \
            \ one call. \
            \ \
            \ THE POOL IS NOT AN ARGUMENT. It is read from the score's own `aqpool-link`, so a \
            \ caller cannot name a pool that disagrees with where the score is actually \
            \ employed. \
            \ \
            \ EXECUTOR AND NOTHING ELSE. No patron, because this bills no IGNIS; no executee, \
            \ because it acts on a Score rather than on behalf of a second party. The executor \
            \ is the actor Ouronet records for every operation, and the capability proves the \
            \ caller owns that account. \
            \ \
            \ A_ AND NOT AA_, by the canon's own test: doubling marks a function that reaches a \
            \ heavy scan (`URH_`/`URHC_`/`URD_`) ANYWHERE in its execution tree. This one reads \
            \ four single-row values and writes one field. Doubling it would tell every client \
            \ it is expensive when it is among the cheapest admin calls in the system. \
            \ \
            \ WHY THIS LIVES IN TALOS AND ITS OPPOSITE DOES NOT. Ejecting a Score is \
            \ destructive and purely local to UNITY, so `A_UVV|EjectScore` sits there under its \
            \ own admin. ADDING one is the dangerous direction -- it starts paying real Unity \
            \ against weights UNITY cannot see -- and the conditions that make it safe live in \
            \ two OTHER modules, so the function has to live where both are visible."
        (with-capability (AQP|A>MAKE-SCORE-CRITICAL executor score-id)
            (let
                (
                    (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-UVV::XE_UVV|LinkScore score-id)
                ;;SHORTENED, per Sec7.22: an Ouronet account is ~60 characters and runs off
                ;;the edge of every panel that shows it. The full value stays in the EVENT,
                ;;where a consumer that needs it can read it.
                (format "Score {} is now CRITICAL -- the Unity Vesta Vault pays out against it, employed by pool {}. Executed by {}."
                    [score-id (ref-SCR::UR_SCR|ScoreAqpoolLink score-id)
                     (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-FVT|C_RecomputeMemberCounts:string (patron:string fvt-id:string)
        @doc "Recompute a farm's enabled/disabled member counters from its membership. HEAVY. \
            \ PERMISSIONLESS -- anyone may call it, because the counters gate admission and fail \
            \ CLOSED, so a farm whose counters drifted would otherwise be stuck until one \
            \ specific account acted. It derives both numbers and writes what it found, so the \
            \ worst outcome of a stranger calling it is that they become correct. \
            \ Run once per FVT after the round that introduced the table: that IS the backfill."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::C_RecomputeMemberCounts patron fvt-id))
                (format "FVT {} member counters recomputed from its membership." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_IssueScoreFromLatchedTemplate:[string]
        (patron:string executor:string fvt-id:string)
        @doc "Build the score entity a latched FARM admits -- triplet or single, with its boost\
            \ wiring -- in ONE transaction, from what the farm itself stored at latch time.\
            \ \
            \ THE CALLER SUPPLIES NOTHING BUT THE FARM. The NAMES, the precision, the multipliers,\
            \ which boost class each rung carries, which rung is the hub and whether deb-boost is on\
            \ are all read from the latch. That is the point: the chain does not check most of them\
            \ at admission, so a hand-built guess is ACCEPTED and merely underperforms for ever.\
            \ \
            \ UNTIL 2026-12-14 THIS TOOK A `base-name` and the names were built by concatenating\
            \ rung words onto it. That could not reproduce a latched name -- the live triplet farm\
            \ latches `BronzeSnakePower`, a PREFIX, where the concatenation produced a SUFFIX -- so\
            \ the one farm it existed for could never be built for. The name is part of the latch.\
            \ \
            \ REFUSED ON A FARM LATCHED BEFORE THE BOOST HALF EXISTED, by name, because there is no\
            \ honest default for `which boost class`. Re-latch the farm, then build.\
            \ \
            \ IT RETURNS THE IDS, ENTITY FIRST, and until 2026-12-14 it returned PROSE -- the ids\
            \ were built, written, and then discarded at this boundary, leaving a caller to go and\
            \ find what it had just created. Owner: the ids *\"must be outputed, such that they can\
            \ then be added to a pool and to a fvt\"*.\
            \   triplet -> [triplet-id, bronze-id, silver-id, golden-id]\
            \   single  -> [score-id]\
            \ Position 0 is ALWAYS the score-ENTITY id, which is what `AQP-FVT|C_RegisterScoreEntity`\
            \ takes for either shape. The rungs follow it because `AQP-POOL|C_AddScore` takes ONE\
            \ score, so a triplet is added to a pool rung by rung -- three calls, three ids.\
            \ \
            \ NEXT: issue the pool over the LP, add these to it, then register entity id 0 to the farm."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_IssueScoreFromLatchedTemplate patron executor fvt-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (at "output" ico)
            )
        )
    )
    (defun AQP-FVT|C_LatchFarmTemplate:string (patron:string executor:string fvt-id:string)
        @doc "Pin a FARM's score template from its ONE enabled member. HEAVY. From here the farm \
            \ admits, and re-enables, only scores of that same shape -- precision, the \
            \ frozen/sleeping/hibernated multipliers, whether a boost class is carried, and \
            \ deb-boost. The ASSET is deliberately NOT pinned: every member stakes a different \
            \ LP, which is the whole point of a farm. Reversible only via C_ClearFarmTemplate, \
            \ which requires every member disabled first."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::C_LatchFarmTemplate patron executor fvt-id))
                (format "Farm {} is latched to the shape of its current member." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_ClearFarmTemplate:string (patron:string executor:string fvt-id:string)
        @doc "Return a farm to unlatched so a different exemplar can be pinned. Requires every \
            \ member DISABLED -- clearing under live members would leave them admitted against a \
            \ template that no longer exists, and the next latch could pin a shape they do not \
            \ match, so the farm would refuse to re-enable its own members."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::C_ClearFarmTemplate patron executor fvt-id))
                (format "Farm {} template cleared; it is unlatched." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RegisterScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Offer a score you OWN to a FARM. If you ARE the farm owner it is admitted in this \
            \ same transaction; otherwise it becomes a PENDING registration the farm owner \
            \ accepts with C_AdmitScoreEntity. Every admission gate runs HERE either way, so a \
            \ pending row is already known to be admissible."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_RegisterScoreEntity patron executor fvt-id score-entity-type score-entity-id))
                (if (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (format "Score {} admitted to farm {} -- you own it, so no approval was needed." [score-entity-id fvt-id])
                    (format "Score {} registered with farm {}; awaiting the farm owner's admission." [score-entity-id fvt-id]))
            )
        )
    )
    (defun AQP-FVT|C_AdmitScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "As the FARM OWNER, accept a standing registration. The gates re-run: between \
            \ register and admit the score can have been linked elsewhere, the farm can have \
            \ been re-latched, and the score's owner can have changed."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AdmitScoreEntity patron executor fvt-id score-entity-id))
                (format "Score {} admitted to farm {}." [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RejectScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "As the FARM OWNER, DECLINE a standing registration and drop the pending row. No \
            \ admission gate runs -- a rejection clears a row that grants nothing, and a \
            \ registration that has since stopped qualifying is exactly the one most worth \
            \ clearing, so gating on it would strand the row forever. This is not a ban: there \
            \ is no deny-list, and the registrant may apply again at their own cost."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_RejectScoreEntity patron executor fvt-id score-entity-id))
                (format "Registration of score {} with farm {} declined; the pending row is cleared and the score may be offered again."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_WithdrawScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "As the REGISTRANT, withdraw your OWN standing registration. Only the account that \
            \ registered the score may do this -- not its current owner, since the row records \
            \ who OFFERED it and the two can differ. Without it a registrant waits on an owner \
            \ who may never answer while the row keeps the pair blocked against re-registering."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_WithdrawScoreEntity patron executor fvt-id score-entity-id))
                (format "Your registration of score {} with farm {} is withdrawn; you may register it again, here or elsewhere."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_LatchStreamEligible:string (patron:string executor:string fvt-id:string)
        @doc "Permanently latches an FVT as eligible for TIME-STREAMED injects — irreversible, and \
            \ HEAVY: it scans every enabled member and requires each to be drift-locked. Afterwards \
            \ the FVT admits and re-enables only drift-locked members. C_InjectStream refuses \
            \ until this has been done."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::C_LatchStreamEligible patron executor fvt-id))
                (format "FVT {} is now stream-eligible; its membership is permanently drift-locked." [fvt-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueTriplet:string
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Issues SCR triplet bundle T|bronze|silver|golden and collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueTriplet patron executor bronze-score-id silver-score-id golden-score-id)
                    )
                    (out:[string] (at "output" ico))
                    (triplet-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued triplet {}." [triplet-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueSingleScoreModel:string
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
        @doc "Defines a SINGLE score-entity model in AQP-SCORE and collects IGNIS on patron. Returns the model-id."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueSingleScoreModel patron executor model-name score-class collectable-id precision nonces nonce-score-values boost-class-id)
                    )
                    (model-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully defined single score-entity model {}." [model-id])
            )
        )
    )
    (defun AQP-SCR|C_CombineTripletScoreModel:string
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        @doc "Combines three single models into a TRIPLET score-entity model in AQP-SCORE and collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_CombineTripletScoreModel patron executor model-name bronze-model-id silver-model-id golden-model-id)
                    )
                    (model-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully combined triplet score-entity model {}." [model-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueScoreFromModel:string (patron:string executor:string model-id:string agency-name:string)
        @doc "FACTORY (Talos): issue a conforming score entity from <model-id> for executor; collects IGNIS on \
            \ patron. Returns the (score | triplet) id."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueScoreFromModel patron executor model-id agency-name)
                    )
                    (entity-id:string (at 0 (at "output" ico)))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued score entity {} from model {}." [entity-id model-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueSemiFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        @doc "Writes DPSF nonce score definitions in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                ;;DEAD-DEFINITION GUARD (StoicSyntax 2.16, 2026-10-06). If this score is already
                ;;employed by a pool, the collection being defined must be the one that pool
                ;;stakes -- otherwise the rows save cleanly and score nothing forever. No-op
                ;;while aqpool-link is BAR, which is the normal state at definition time.
                ;;Here rather than in AQP-SCORE because the pool fact lives one module LATER in
                ;;deploy order: AQP-SCORE cannot reference AQP-POOL, only the reverse.
                (ref-AQP::UEV_ScoreDefinitionTargetMatchesPool score-id dpsf-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_IssueSemiFungibleScoreDefinition patron executor score-id dpsf-id nonces nonce-score-values)
                )
                (format "Successfully issued SemiFungible score definitions for score {} and dpsf-id {}." [score-id dpsf-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        @doc "Writes DPNF trait score definitions in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                ;;DEAD-DEFINITION GUARD (StoicSyntax 2.16, 2026-10-06). If this score is already
                ;;employed by a pool, the collection being defined must be the one that pool
                ;;stakes -- otherwise the rows save cleanly and score nothing forever. No-op
                ;;while aqpool-link is BAR, which is the normal state at definition time.
                ;;Here rather than in AQP-SCORE because the pool fact lives one module LATER in
                ;;deploy order: AQP-SCORE cannot reference AQP-POOL, only the reverse.
                (ref-AQP::UEV_ScoreDefinitionTargetMatchesPool score-id dpnf-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_IssueNonFungibleScoreDefinition patron executor score-id dpnf-id trait-keys trait-values trait-score-values)
                )
                (format "Successfully issued NonFungible score definitions for score {} and dpnf-id {}." [score-id dpnf-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleSetScoreDefinition:string
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        @doc "Writes DPNF set-mode (nonce-class) score definitions in AQP-SCORE and collects resulting IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                ;;DEAD-DEFINITION GUARD (StoicSyntax 2.16, 2026-10-06). If this score is already
                ;;employed by a pool, the collection being defined must be the one that pool
                ;;stakes -- otherwise the rows save cleanly and score nothing forever. No-op
                ;;while aqpool-link is BAR, which is the normal state at definition time.
                ;;Here rather than in AQP-SCORE because the pool fact lives one module LATER in
                ;;deploy order: AQP-SCORE cannot reference AQP-POOL, only the reverse.
                (ref-AQP::UEV_ScoreDefinitionTargetMatchesPool score-id dpnf-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_IssueNonFungibleSetScoreDefinition patron executor score-id dpnf-id dpnf-nonce-classes class-score-values)
                )
                (format "Successfully issued NonFungible set score definitions for score {} and dpnf-id {}." [score-id dpnf-id])
            )
        )
    )
    (defun AQP-POOL|C_Issue:string
        (patron:string executor:string pool-name:string asset-id:string aqp-class:integer)
        @doc "Issues an acquisition pool (aqp-class + canonical native asset-id) and collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-AQP::C_Issue patron executor pool-name asset-id aqp-class)
                    )
                    (out:[string] (at "output" ico))
                    (pool-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully issued Acquisition Pool {} (class {} for asset {})." [pool-id aqp-class asset-id])
            )
        )
    )
    (defun AQP-POOL|C_AddScore:string
        (patron:string executor:string pool-id:string score-id:string)
        @doc "Assigns score-id to the first free slot on pool-id; collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_AddScore patron executor pool-id score-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully assigned Score {} to Pool {}." [score-id pool-id])
            )
        )
    )
    (defun AQP-POOL|C_RevokeScore:string
        (patron:string executor:string pool-id:string score-id:string)
        @doc "Revokes score-id from pool-id (compact slots, clear aqpool-link); collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_RevokeScore patron executor pool-id score-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully revoked Score {} from Pool {}." [score-id pool-id])
            )
        )
    )
    (defun AQP-POOL|C_DisablePoolStake:string
        (patron:string executor:string pool-id:string)
        @doc "Pool owner pauses new stakes (stake-enabled → false); collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_DisablePoolStake patron executor pool-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully disabled staking on Pool {}." [pool-id])
            )
        )
    )
    (defun AQP-POOL|C_EnablePoolStake:string
        (patron:string executor:string pool-id:string)
        @doc "Pool owner re-enables new stakes (stake-enabled → true); collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_EnablePoolStake patron executor pool-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully enabled staking on Pool {}." [pool-id])
            )
        )
    )
    ;;
    (defun AQP-POOL|CC_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        @doc "Stake DPTF (or native|F| LP) into pool-id. Talos client shell: event cap + FVT::CC_TrueFungibleStakeFlow direction=true."
        (with-capability (AQP|C>STAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount true)
                )
                ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                ;;transaction. A no-op on an ordinary pool. It cannot be checked BEFORE,
                ;;because what a stake adds depends on the asset, the nonces and the score
                ;;model -- predicting it would mean reimplementing the scoring that just ran.
                ;;Pact is atomic, so failing here refuses the whole stake exactly as a
                ;;pre-check would, using the number the chain itself just computed.
                ;;
                ;;IT IS CALLED FROM TALOS AND LIVES IN DSA, forced by deploy order: this
                ;;stake runs through AQP-POOL (03) and AQP-FVT (05), which both load BEFORE
                ;;AQP-DSA (08) and cannot reach it. Talos loads after all three.
                (ref-DSA::UEV_PoolAdmission pool-id)
                (UC_FormatStakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        @doc "Unstake DPTF from pool-id. Talos client shell: event cap + FVT::CC_TrueFungibleStakeFlow direction=false."
        (with-capability (AQP|C>UNSTAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount false)
                )
                (UC_FormatUnstakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-POOL|CCp_StakeSpecialCustodial:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        @doc "Stake whole SLEEPING (Z|) nonces into a pool UNDER CUSTODY: the batches leave \
            \ <executor>, but the tracker records the pool as their owner, so they cannot be \
            \ withdrawn until the lock matures. Scores, rewards and claims still accrue to \
            \ <executee> exactly as on an ordinary stake. \
            \ \
            \ Release with `AQP-POOL|CCp_ReleaseSpecialCustodial`, which is PERMISSIONLESS once \
            \ the lock matures and can only pay the beneficiary -- so the time-lock is on the \
            \ asset, not on the staker's ability to get it back. Talos shell → \
            \ AQP-FVT::CCp_StakeSpecialCustodial."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability
                (AQP|C>STAKE-SPECIAL-CUSTODIAL patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CCp_StakeSpecialCustodial
                            patron executor executee pool-id dpof-id nonces nonce-amounts
                        )
                    )
                    (format "Staked {} sleeping nonce(s) of {} into pool {} under POOL CUSTODY for {}. Releasable only at maturity."
                        [nonce-count dpof-id pool-id (UC_ShortAccount executee)]
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CCp_ReleaseSpecialCustodial:string
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer)
        @doc "Release a MATURED custodial sleeping position: unwind the score and tracker, dissolve \
            \ the batch, and send the native counterpart to <executee>. Talos shell → \
            \ AQP-FVT::CCp_ReleaseSpecialCustodial. \
            \ \
            \ PERMISSIONLESS BY DESIGN, and that is what makes custody safe to accept: the staker \
            \ cannot trigger this themselves (the pool owns the tracker row), so if it needed the \
            \ pool owner's signature an absent owner could hold a matured position forever. Anyone \
            \ may call it and nobody can profit from doing so -- the native tokens go to the \
            \ beneficiary recorded in the tracker, never to the caller. \
            \ \
            \ Refused before maturity by `VST|XE>UNSLEEP`, the same gate a user's own unsleep must \
            \ pass."
        (with-capability
            (AQP|C>RELEASE-SPECIAL-CUSTODIAL patron pool-id executee dpof-id nonce)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CCp_ReleaseSpecialCustodial patron pool-id executee dpof-id nonce)
                )
                (format "Released sleeping nonce {} of {} from pool {}: batch dissolved, native sent to {}."
                    [nonce dpof-id pool-id (UC_ShortAccount executee)]
                )
            )
        )
    )
    (defun AQP-POOL|CC_ReassignOrtoStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        @doc "Redirect who earns from an already-staked orto position -- including a sleeping \
            \ batch still inside its maturity lock -- without unstaking and restaking it. \
            \ RENAMED from AQP-POOL|CCp_ReassignCustodialBeneficiary, 2026-10-11: custody is \
            \ retired, <owner> stays the tracker owner throughout, and this works for any staked \
            \ sleeping position, not only one locked under the pool's name. \
            \ \
            \ NO ASSET EVER MOVES HERE OR AT RELEASE -- the ordinary unstake always returns the \
            \ position to <owner>, regardless of who the beneficiary was, so this is pure \
            \ earnings bookkeeping and the token's transfer rules have nothing to say about it. \
            \ \
            \ Requires the OWNER's signature -- they are the one entitled to decide who earns. \
            \ Talos shell → AQP-FVT::CC_ReassignOrtoStakeBeneficiary."
        (with-capability
            (AQP|C>REASSIGN-ORTO-BENEFICIARY
                patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ReassignOrtoStakeBeneficiary
                        patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged."
                    [nonce dpof-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_ReassignOrtoStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dpof-id:string
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        @doc "SHORT variant of `AQP-POOL|CC_ReassignOrtoStakeBeneficiary`. Identical in \
            \ effect, authorisation and IGNIS price; it differs only in building its two \
            \ settle bundles from the reward-lane INDEX instead of scanning every lane in \
            \ the system, which is ~80,000 gas cheaper on a live pool. \
            \ \
            \ THE GAS STATION PAYS THE DIFFERENCE, NOT THE USER. IGNIS is a protocol price \
            \ for an operation and the operation is the same, so both variants quote the \
            \ same figure through the same `URCi_`. What changes is what Ouronet spends to \
            \ execute it. \
            \ \
            \ WHICH TO CALL: simulate both and submit the cheaper. The crossover is near 200 \
            \ DISTINCT FARMS in one transaction -- below it this wins, above it the `CC_` \
            \ twin does. Every live pool today reaches 1. \
            \ \
            \ Talos shell -> AQP-STAKE::C_ReassignOrtoStakeBeneficiary -> \
            \ AQP-FVT::XE_ReassignOrtoBeneficiaryWithBundles, which is the SAME door the \
            \ LONG twin ends at. The money-handling code is not duplicated."
        (with-capability
            (AQP|C>REASSIGN-ORTO-BENEFICIARY
                patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_ReassignOrtoStakeBeneficiary
                        patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged. (SHORT path.)"
                    [nonce dpof-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        )
        @doc "SHORT variant of `AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary`. Identical in \
            \ effect, authorisation and IGNIS price; it differs only in building its two \
            \ settle bundles from the reward-lane INDEX instead of scanning every lane in \
            \ the system, which is ~80,000 gas cheaper on a live pool. \
            \ \
            \ THE GAS STATION PAYS THE DIFFERENCE, NOT THE USER. IGNIS is a protocol price \
            \ for an operation and the operation is the same, so both variants quote the \
            \ same figure through the same `URCi_`. What changes is what Ouronet spends to \
            \ execute it. \
            \ \
            \ WHICH TO CALL: simulate both and submit the cheaper. The crossover is near 200 \
            \ DISTINCT FARMS in one transaction -- below it this wins, above it the `CC_` \
            \ twin does. Every live pool today reaches 1. \
            \ \
            \ Talos shell -> AQP-STAKE::C_ReassignTrueFungibleStakeBeneficiary -> \
            \ AQP-FVT::XE_ReassignTrueFungibleBeneficiaryWithBundles, which is the SAME door the \
            \ LONG twin ends at. The money-handling code is not duplicated."
        (with-capability
            (AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                patron owner pool-id dptf-id amount current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_ReassignTrueFungibleStakeBeneficiary
                        patron owner pool-id dptf-id amount current-beneficiary new-beneficiary
                    )
                )
                (format "{} of {} in pool {} now earns for {} instead of {}; owner {} keeps the position. (SHORT path.)"
                    [amount dptf-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-STAKE|C_ReassignCollectableStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        @doc "SHORT variant of `AQP-POOL|CC_ReassignCollectableStakeBeneficiary`. Identical in \
            \ effect, authorisation and IGNIS price; it differs only in building its two \
            \ settle bundles from the reward-lane INDEX instead of scanning every lane in \
            \ the system, which is ~80,000 gas cheaper on a live pool. \
            \ \
            \ THE GAS STATION PAYS THE DIFFERENCE, NOT THE USER. IGNIS is a protocol price \
            \ for an operation and the operation is the same, so both variants quote the \
            \ same figure through the same `URCi_`. What changes is what Ouronet spends to \
            \ execute it. \
            \ \
            \ WHICH TO CALL: simulate both and submit the cheaper. The crossover is near 200 \
            \ DISTINCT FARMS in one transaction -- below it this wins, above it the `CC_` \
            \ twin does. Every live pool today reaches 1. \
            \ \
            \ Talos shell -> AQP-STAKE::C_ReassignCollectableStakeBeneficiary -> \
            \ AQP-FVT::XE_ReassignCollectableBeneficiaryWithBundles, which is the SAME door the \
            \ LONG twin ends at. The money-handling code is not duplicated."
        (with-capability
            (AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
                patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_ReassignCollectableStakeBeneficiary
                        patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} keeps the position. (SHORT path.)"
                    [nonce collectable-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    ;;==========================================================================================
    ;;THE EIGHT SHORT STAKE / UNSTAKE WRAPPERS, 2026-12-21
    ;;==========================================================================================
    ;;Each is its `AQP-POOL|CC_` sibling with ONE substitution: `AQP-FVT::CC_*StakeFlow` becomes
    ;;`AQP-STAKE::C_*`, which builds its settle bundle from the reward-lane INDEX instead of
    ;;scanning every lane in the system. Same capability, same arguments, same IGNIS price, same
    ;;`UEV_PoolAdmission` post-check on the stake half, same result string.
    ;;
    ;;THE GAS STATION PAYS THE DIFFERENCE, NOT THE USER. IGNIS is a protocol price for an
    ;;OPERATION and the operation is identical, so both variants quote the same figure through
    ;;the same `URCi_`. What changes is what Ouronet spends to execute it -- and at Elite
    ;;Dispersal arity that is the WALL CLOCK, not a line item: StoaChain mines ~1.84M gas per
    ;;30-second block, so a cheaper leg means more legs per block.
    ;;
    ;;WHICH TO CALL: simulate both and submit the cheaper. The crossover is near 200 DISTINCT
    ;;FARMS in one transaction; every live pool today reaches 1.
    ;;==========================================================================================
    (defun AQP-STAKE|C_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        @doc "SHORT variant of `AQP-POOL|CC_StakeTrueFungible` -- see the banner above. \
            \ Talos shell -> AQP-STAKE::C_StakeTrueFungible -> \
            \ AQP-FVT::XE_TrueFungibleStakeFlowWithBundle, which is the SAME door the LONG twin \
            \ ends at. The money-handling code is not duplicated."
        (with-capability (AQP|C>STAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_StakeTrueFungible patron executor executee pool-id dptf-id amount)
                )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction, exactly as on the `CC_` sibling. A no-op on an ordinary pool.
                    ;;It cannot be checked BEFORE, because what a stake adds depends on the
                    ;;asset, the nonces and the score model. Pact is atomic, so failing here
                    ;;refuses the whole stake exactly as a pre-check would.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                (UC_FormatStakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeTrueFungible` -- see the banner above. \
            \ No `UEV_PoolAdmission`: an unstake cannot push a pool past an agency cap, and its \
            \ LONG sibling does not assert it either."
        (with-capability (AQP|C>UNSTAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-STAKE::C_UnstakeTrueFungible patron executor executee pool-id dptf-id amount)
                )
                (UC_FormatUnstakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-STAKE|C_StakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        @doc "SHORT variant of `AQP-POOL|CC_StakeOrtoFungible` -- see the banner above. \
            \ Takes NONCES only and resolves their supplies here, exactly as the LONG twin \
            \ does: the flow capability is built from the resolved legs, so a caller-supplied \
            \ amount would be a second source for a fact the chain already owns."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>STAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_StakeOrtoFungible
                            patron executor executee pool-id dpof-id nonces nonce-amounts
                        )
                    )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction, exactly as on the `CC_` sibling. A no-op on an ordinary pool.
                    ;;It cannot be checked BEFORE, because what a stake adds depends on the
                    ;;asset, the nonces and the score model. Pact is atomic, so failing here
                    ;;refuses the whole stake exactly as a pre-check would.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeOrtoFungibleResult pool-id executor executee dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeOrtoFungible` -- see the banner above."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>UNSTAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_UnstakeOrtoFungible
                            patron executor executee pool-id dpof-id nonces nonce-amounts
                        )
                    )
                    (UC_FormatUnstakeOrtoFungibleResult pool-id executor dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-STAKE|C_StakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "SHORT variant of `AQP-POOL|CC_StakeSemiFungibleCollectable` -- see the banner above. \
            \ `son` is true here."
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_StakeSemiFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction, exactly as on the `CC_` sibling. A no-op on an ordinary pool.
                    ;;It cannot be checked BEFORE, because what a stake adds depends on the
                    ;;asset, the nonces and the score model. Pact is atomic, so failing here
                    ;;refuses the whole stake exactly as a pre-check would.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id true nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeSemiFungibleCollectable` -- see the banner above. \
            \ `son` is true here."
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_UnstakeSemiFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    (UC_FormatUnstakeCollectableResult
                        pool-id executor collectable-id true nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-STAKE|C_StakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
        )
        @doc "SHORT variant of `AQP-POOL|CC_StakeNonFungibleCollectable` -- see the banner above. \
            \ `son` is false here. \
            \ \
            \ NONCES ONLY, AND THAT ASYMMETRY IS DELIBERATE. Its three collectable siblings take \
            \ `nonce-amounts`; the NF STAKE polls `DPDC::UR_AccountNoncesSupplies` itself, \
            \ exactly as `AQP-POOL|CC_StakeNonFungibleCollectable` does. The twin reproduces the \
            \ sibling's argument list rather than tidying it, because a client swapping `CC_` \
            \ for `C_` must not have to change what it passes. (Caught by `_callarity.py` on \
            \ the FORMAT call next door, not by the load -- a short same-module call is legal \
            \ at load and fatal only when a test reaches it.)"
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[integer]
                    (ref-DPDC::UR_AccountNoncesSupplies executor collectable-id false nonces))
            )
            (with-capability
                (AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_StakeNonFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction, exactly as on the `CC_` sibling. A no-op on an ordinary pool.
                    ;;It cannot be checked BEFORE, because what a stake adds depends on the
                    ;;asset, the nonces and the score model. Pact is atomic, so failing here
                    ;;refuses the whole stake exactly as a pre-check would.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id false nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-STAKE|C_UnstakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "SHORT variant of `AQP-POOL|CC_UnstakeNonFungibleCollectable` -- see the banner above. \
            \ `son` is false here."
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-STAKE:module{AcquisitionStakeV1} AQP-STAKE)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-STAKE::C_UnstakeNonFungibleCollectable
                            patron executor executee pool-id collectable-id nonces nonce-amounts
                        )
                    )
                    (UC_FormatUnstakeCollectableResult
                        pool-id executor collectable-id false nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CC_ReassignCollectableStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            collectable-id:string
            son:bool
            nonce:integer
            current-beneficiary:string
            new-beneficiary:string
        )
        @doc "The NFT/SFT counterpart of AQP-POOL|CC_ReassignOrtoStakeBeneficiary. Collectables \
            \ carry no maturity lock -- this redirects earnings on an already-staked nonce \
            \ without an unstake/restake round trip. son=true DPSF, son=false DPNF. \
            \ Talos shell → AQP-FVT::CC_ReassignCollectableStakeBeneficiary."
        (with-capability
            (AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
                patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ReassignCollectableStakeBeneficiary
                        patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary
                    )
                )
                (format "Nonce {} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged."
                    [nonce collectable-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary:string
        (
            patron:string
            owner:string
            pool-id:string
            dptf-id:string
            amount:decimal
            current-beneficiary:string
            new-beneficiary:string
        )
        @doc "Redirect part or all of who earns from an already-staked true-fungible position -- \
            \ native or its `F|` frozen counterpart -- without unstaking and restaking it. \
            \ Unlike the OF/collectable reassigns, a TF position has no nonce, so <amount> may be \
            \ any value up to the current balance: the owner may split a position across two \
            \ beneficiaries, or move it whole. \
            \ \
            \ NO ASSET EVER MOVES -- the ordinary unstake always returns the position to <owner>, \
            \ regardless of who the beneficiary was, so this is pure earnings bookkeeping. \
            \ \
            \ Requires the OWNER's signature -- they are the one entitled to decide who earns. \
            \ Talos shell → AQP-FVT::CC_ReassignTrueFungibleStakeBeneficiary."
        (with-capability
            (AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                patron owner pool-id dptf-id amount current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ReassignTrueFungibleStakeBeneficiary
                        patron owner pool-id dptf-id amount current-beneficiary new-beneficiary
                    )
                )
                (format "{} of {} in pool {} now earns for {} instead of {}; owner {} and the position are unchanged."
                    [amount dptf-id pool-id (UC_ShortAccount new-beneficiary)
                     (UC_ShortAccount current-beneficiary) (UC_ShortAccount owner)]
                )
            )
        )
    )
    (defun AQP-POOL|CC_StakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        @doc "Stake whole DPOF nonces via C_Transfer. Poll DPOF::UR_NoncesSupplies, then @event cap with resolved legs."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>STAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_OrtoFungibleStakeFlow
                            patron executor executee pool-id dpof-id nonces nonce-amounts true
                        )
                    )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction. A no-op on an ordinary pool. It cannot be checked BEFORE,
                    ;;because what a stake adds depends on the asset, the nonces and the score
                    ;;model -- predicting it would mean reimplementing the scoring that just ran.
                    ;;Pact is atomic, so failing here refuses the whole stake exactly as a
                    ;;pre-check would, using the number the chain itself just computed.
                    ;;
                    ;;IT IS CALLED FROM TALOS AND LIVES IN DSA, forced by deploy order: this
                    ;;stake runs through AQP-POOL (03) and AQP-FVT (05), which both load BEFORE
                    ;;AQP-DSA (08) and cannot reach it. Talos loads after all three.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeOrtoFungibleResult pool-id executor executee dpof-id nonce-count)
                )
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeOrtoFungible:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            dpof-id:string
            nonces:[integer]
        )
        @doc "Unstake whole DPOF nonces via C_Transfer from the (owner, beneficiary) row. M5: executee is \
            \ caller-supplied (self OR foreign) so the exact staked row is located — mirrors TF. Poll UR_NoncesSupplies, \
            \ then @event cap with resolved legs."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>UNSTAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_OrtoFungibleStakeFlow
                            patron executor executee pool-id dpof-id nonces nonce-amounts false
                        )
                    )
                    (UC_FormatUnstakeOrtoFungibleResult pool-id executor dpof-id nonce-count)
                )
            )
        )
    )
    ;;
    (defun AQP-POOL|CC_StakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "Stake DPSF collectable (son=true): <nonce-amounts> of each <nonce>, mirroring unstake. \
            \ FVT::CC_CollectableStakeFlow direction=true. \
            \ \
            \ THE AMOUNT IS THE CALLER'S, as of PureV40 -- see the note in the body for what this \
            \ used to do and why one line of this wrapper was the whole rule. Pass the full \
            \ balance to reproduce the old behaviour."
        ;;===> THE AMOUNT IS CHOSEN, NOT ASSUMED (PureV40). This line used to read
        ;;     `(nonce-amounts:[integer] (ref-DPDC::UR_AccountNoncesSupplies executor
        ;;     collectable-id true nonces))` -- the caller named the NONCES and the wrapper staked
        ;;     the WHOLE BALANCE of each one.
        ;;
        ;;     OWNER RULING, 2026-11-24: "its high time for the update to the pact code, that
        ;;     alows staking a specific amount of your existing SFTs (of a given nonce), just
        ;;     like the unstake, instead of staking them all."
        ;;
        ;;     THE ASYMMETRY WAS ONLY EVER HERE. `CC_CollectableStakeFlow` has taken
        ;;     `nonce-amounts` in BOTH directions since it was written, the flow capability makes
        ;;     no whole-balance assumption, and `AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE` is an
        ;;     event that already carries the amounts. Unstake has always been caller-supplied.
        ;;     One derivation in one wrapper was the entire rule.
        ;;
        ;;     NOTHING NEW GUARDS THE AMOUNT, and nothing needs to: the debit runs through
        ;;     `DPDC-T::C_Transfer` -> `XI_DebitSFT`, which refuses an amount the holder does not
        ;;     have. Adding a second balance check here would be a reader that can disagree with
        ;;     the ledger it is checking.
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id true nonces nonce-amounts true
                        )
                    )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction. A no-op on an ordinary pool. It cannot be checked BEFORE,
                    ;;because what a stake adds depends on the asset, the nonces and the score
                    ;;model -- predicting it would mean reimplementing the scoring that just ran.
                    ;;Pact is atomic, so failing here refuses the whole stake exactly as a
                    ;;pre-check would, using the number the chain itself just computed.
                    ;;
                    ;;IT IS CALLED FROM TALOS AND LIVES IN DSA, forced by deploy order: this
                    ;;stake runs through AQP-POOL (03) and AQP-FVT (05), which both load BEFORE
                    ;;AQP-DSA (08) and cannot reach it. Talos loads after all three.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id true nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeSemiFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "Unstake DPSF collectable (son=true) from the (owner, beneficiary) row. M5: executee caller-supplied \
            \ (self OR foreign) so the exact staked row is located — mirrors TF."
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id true nonces nonce-amounts false
                        )
                    )
                    (UC_FormatUnstakeCollectableResult pool-id executor collectable-id true nonce-count)
                )
            )
        )
    )
    (defun AQP-POOL|CC_StakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
        )
        @doc "Stake DPNF collectable (son=false). Poll DPDC::UR_AccountNoncesSupplies, then FVT::CC_CollectableStakeFlow."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (nonce-count:integer (length nonces))
                (nonce-amounts:[integer] (ref-DPDC::UR_AccountNoncesSupplies executor collectable-id false nonces))
            )
            (with-capability
                (AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id false nonces nonce-amounts true
                        )
                    )
                    ;;THE AGENCY ADMISSION CAP, asserted AFTER the stake and inside the same
                    ;;transaction. A no-op on an ordinary pool. It cannot be checked BEFORE,
                    ;;because what a stake adds depends on the asset, the nonces and the score
                    ;;model -- predicting it would mean reimplementing the scoring that just ran.
                    ;;Pact is atomic, so failing here refuses the whole stake exactly as a
                    ;;pre-check would, using the number the chain itself just computed.
                    ;;
                    ;;IT IS CALLED FROM TALOS AND LIVES IN DSA, forced by deploy order: this
                    ;;stake runs through AQP-POOL (03) and AQP-FVT (05), which both load BEFORE
                    ;;AQP-DSA (08) and cannot reach it. Talos loads after all three.
                    (ref-DSA::UEV_PoolAdmission pool-id)
                    (UC_FormatStakeCollectableResult
                        pool-id executor executee collectable-id false nonce-count
                    )
                )
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeNonFungibleCollectable:string
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            nonces:[integer]
            nonce-amounts:[integer]
        )
        @doc "Unstake DPNF collectable (son=false) from the (owner, beneficiary) row. M5: executee caller-supplied \
            \ (self OR foreign) so the exact staked row is located — mirrors TF."
        (let
            (
                (nonce-count:integer (length nonces))
            )
            (with-capability
                (AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
                    patron pool-id executor executee collectable-id nonces nonce-amounts
                )
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id false nonces nonce-amounts false
                        )
                    )
                    (UC_FormatUnstakeCollectableResult pool-id executor collectable-id false nonce-count)
                )
            )
        )
    )
    ;;
    ;; Vacate — Full (1 tx) or Stateless Legs (N txs; auto-begin; finalize on last)
    ;;
    (defun AQP-POOL|C_AbortVacate:string
        (patron:string executor:string pool-id:string)
        @doc "Clear vacate-in-progress; stake stays disabled. Talos → AQP-VCT::C_AbortVacate."
        (with-capability (AQP|C>ABORT-VACATE patron pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::C_AbortVacate patron executor pool-id)
                )
                (format "Successfully aborted vacate-in-progress on Pool {} (stake remains disabled)."
                    [pool-id]
                )
            )
        )
    )
    (defun AQP-POOL|A_FinalizeVacate:string
        (pool-id:string)
        @doc "Vacate-v2 FINALIZE (nuke) — after a pool has been fully drained via AQP-POOL|AAp_BatchDrain*, \
            \ this bulk-zeroes every employed score + bumps their vacate-generation (lazily invalidating all \
            \ per-user rows), then clears vacate-in-progress and unfreezes the pool's FVTs. \
            \ \
            \ IT DOES NOT RE-ENABLE STAKE. Owner ruling, 2026-10-30: the pool owner reopens deliberately with \
            \ AQP-POOL|C_EnablePoolStake once the score work is done. Every exit from a vacate campaign now \
            \ leaves the pool shut — the module used to disagree with itself, since the ABORT exit already \
            \ said 'stake stays disabled' while the SUCCESS exit sprang the pool open. \
            \ \
            \ ADMIN-ONLY, BECAUSE IT IS THE DRAIN'S TERMINAL STEP AND ONLY ADMINS DRAIN. v1 \
            \ CCp_BatchVacate* auto-finalizes, so a client-callable finaliser would be a door with no room \
            \ behind it. Same two gates as the drain batches: P|ADMINISTRATIVE-SUMMONER to be allowed at all, \
            \ and AQP-VCT's nns==0 + pool-owner-by-SIGNER check inside the cap. \
            \ \
            \ GASLESS MEANS NO IGNIS, NOT NO GAS — the Chainweb gas is still paid by the Ouronet gas station."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::C_FinalizeVacate gasless gasless pool-id))
                (format "Successfully finalized vacate on Pool {} — scores nuked. Stake stays DISABLED until the owner re-enables it. [gasless admin]"
                    [pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_FullVacate:string
        (patron:string executor:string pool-id:string)
        @doc "Vacate rehaul — pool-owner AGNOSTIC full vacate (one tx): input is JUST the pool-id. VCT reads the \
            \ pool class + scans its inventory on-chain and vacates every asset type. Owner enforced in VCT|C>VACATE; \
            \ collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::CC_FullVacate patron executor pool-id))
                (format "Successfully full-vacated Pool {} (all asset types)." [pool-id])
            )
        )
    )
    (defun AQP-POOL|Cp_BatchVacateTrueFungible:string
        (patron:string pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        @doc "One TF batch of a UI-sliced vacate campaign. The first successful batch freezes the pool + its FVTs; \
            \ the batch that empties the pool auto-finalizes/unfreezes. Owner enforced in VCT; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::Cp_BatchVacateTrueFungible pool-id dptf-id owner-ids beneficiary-ids amounts))
                (format "Batch-vacated {} TF leg(s) on Pool {} (asset {})." [(length owner-ids) pool-id dptf-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainTrueFungible:string
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        @doc "Vacate-v2 FAST-DRAIN — one TF batch that returns assets + preserves rewards WITHOUT touching \
            \ scores and WITHOUT finalizing (cheaper than Cp_BatchVacateTrueFungible for large pools). First \
            \ batch freezes the pool + its FVTs; the pool stays frozen until AQP-POOL|A_FinalizeVacate nukes \
            \ the scores once empty. \
            \ \
            \ ADMIN-ONLY SINCE 2026-10-30, and the client wrapper is GONE rather than demoted. Owner ruling: \
            \ the v1 CCp_BatchVacate* path updates the score in the SAME transaction that moves the assets, so \
            \ every leg is a complete event — 'user sees he got his assets and that the score properly \
            \ updated'. v2 moves the assets and DEFERS the score, which leaves the chain stating two things \
            \ that cannot both be true — trackers empty, holders still weighted — and it is commit-forward, so \
            \ there is no Abort to back out of that state. v2 is kept for observational comparison against v1, \
            \ not for clients. \
            \ \
            \ TWO GATES, BOTH REQUIRED. P|ADMINISTRATIVE-SUMMONER says the call may happen at all, and \
            \ AQP-VCT's CAP_VctVacatePoolOwner still requires the TX SENDER to own the pool — this family \
            \ authorises by SIGNER, not by an <executor> argument, which is why none is taken. The admin can \
            \ therefore drain only pools the administrator owns, exactly as the gasless eviction pair evicts \
            \ only FVTs it owns. \
            \ \
            \ GASLESS MEANS NO IGNIS, NOT NO GAS — the Chainweb gas is still paid by the Ouronet gas station, \
            \ because this is a Talos path."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    ;;THE GASLESS PATRON, RESOLVED LOCALLY -- the same source URC_Gassless reads, so the two
                    ;;cannot drift. `GASLESS-PATRON` is a defconst in 01_TS01-A, not in this module.
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainTrueFungible pool-id dptf-id owner-ids beneficiary-ids amounts))
                (format "Fast-drained {} TF leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id dptf-id])
            )
        )
    )
    (defun AQP-POOL|Ap_BatchDrainOrtoFungible:string
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]])
        @doc "Vacate-v2 FAST-DRAIN — one OF batch that returns nonces + preserves rewards WITHOUT touching \
            \ scores and WITHOUT finalizing. First batch freezes the pool + its FVTs; it stays frozen until \
            \ AQP-POOL|A_FinalizeVacate nukes the scores once empty. \
            \ \
            \ ADMIN-ONLY SINCE 2026-10-30, and the client wrapper is GONE rather than demoted. Owner ruling: \
            \ the v1 CCp_BatchVacate* path updates the score in the SAME transaction that moves the assets, so \
            \ every leg is a complete event — 'user sees he got his assets and that the score properly \
            \ updated'. v2 moves the assets and DEFERS the score, which leaves the chain stating two things \
            \ that cannot both be true — trackers empty, holders still weighted — and it is commit-forward, so \
            \ there is no Abort to back out of that state. v2 is kept for observational comparison against v1, \
            \ not for clients. \
            \ \
            \ TWO GATES, BOTH REQUIRED. P|ADMINISTRATIVE-SUMMONER says the call may happen at all, and \
            \ AQP-VCT's CAP_VctVacatePoolOwner still requires the TX SENDER to own the pool — this family \
            \ authorises by SIGNER, not by an <executor> argument, which is why none is taken. The admin can \
            \ therefore drain only pools the administrator owns, exactly as the gasless eviction pair evicts \
            \ only FVTs it owns. \
            \ \
            \ GASLESS MEANS NO IGNIS, NOT NO GAS — the Chainweb gas is still paid by the Ouronet gas station, \
            \ because this is a Talos path."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    ;;THE GASLESS PATRON, RESOLVED LOCALLY -- the same source URC_Gassless reads, so the two
                    ;;cannot drift. `GASLESS-PATRON` is a defconst in 01_TS01-A, not in this module.
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::Cp_BatchDrainOrtoFungible gasless pool-id dpof-id owner-ids beneficiary-ids nonces-array))
                (format "Fast-drained {} OF leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id dpof-id])
            )
        )
    )
    (defun AQP-POOL|Ap_BatchDrainCollectable:string
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "Vacate-v2 FAST-DRAIN — one collectable batch (DPSF son=true / DPNF son=false) that returns \
            \ nonces + preserves rewards WITHOUT touching scores and WITHOUT finalizing. First batch freezes \
            \ the pool + its FVTs; it stays frozen until AQP-POOL|A_FinalizeVacate nukes the scores once \
            \ empty. \
            \ \
            \ ADMIN-ONLY SINCE 2026-10-30, and the client wrapper is GONE rather than demoted. Owner ruling: \
            \ the v1 CCp_BatchVacate* path updates the score in the SAME transaction that moves the assets, so \
            \ every leg is a complete event — 'user sees he got his assets and that the score properly \
            \ updated'. v2 moves the assets and DEFERS the score, which leaves the chain stating two things \
            \ that cannot both be true — trackers empty, holders still weighted — and it is commit-forward, so \
            \ there is no Abort to back out of that state. v2 is kept for observational comparison against v1, \
            \ not for clients. \
            \ \
            \ TWO GATES, BOTH REQUIRED. P|ADMINISTRATIVE-SUMMONER says the call may happen at all, and \
            \ AQP-VCT's CAP_VctVacatePoolOwner still requires the TX SENDER to own the pool — this family \
            \ authorises by SIGNER, not by an <executor> argument, which is why none is taken. The admin can \
            \ therefore drain only pools the administrator owns, exactly as the gasless eviction pair evicts \
            \ only FVTs it owns. \
            \ \
            \ GASLESS MEANS NO IGNIS, NOT NO GAS — the Chainweb gas is still paid by the Ouronet gas station, \
            \ because this is a Talos path."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                    ;;THE GASLESS PATRON, RESOLVED LOCALLY -- the same source URC_Gassless reads, so the two
                    ;;cannot drift. `GASLESS-PATRON` is a defconst in 01_TS01-A, not in this module.
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::Cp_BatchDrainCollectable pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
                (format "Fast-drained {} collectable leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id collectable-id])
            )
        )
    )
    (defun AQP-POOL|Cp_BatchVacateOrtoFungible:string
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]])
        @doc "One OF batch of a UI-sliced vacate campaign (amounts resolved on-chain from the tracker). First batch \
            \ freezes; the emptying batch auto-finalizes/unfreezes. Owner enforced in VCT; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::Cp_BatchVacateOrtoFungible patron pool-id dpof-id owner-ids beneficiary-ids nonces-array))
                (format "Batch-vacated {} OF leg(s) on Pool {} (asset {})." [(length owner-ids) pool-id dpof-id])
            )
        )
    )
    (defun AQP-POOL|Cp_BatchVacateCollectables:string
        (patron:string pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        @doc "One DPSF (son=true) / DPNF (son=false) batch of a UI-sliced vacate campaign. First batch freezes; the \
            \ emptying batch auto-finalizes/unfreezes. Owner enforced in VCT; IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV14} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::Cp_BatchVacateCollectables pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
                (format "Batch-vacated {} collectable leg(s) on Pool {} (asset {}, son {})."
                    [(length owner-ids) pool-id collectable-id son])
            )
        )
    )
    (defun AQP-POOL|CC_UpdateScoreMultipliers:string
        (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @doc "Re-set a score's frozen/sleeping/hibernating multipliers. Talos shell → AQP-POOL::CC_UpdateScoreMultipliers. \
            \ Refused while a frozen or sleeping position exists on the score; the result string says \
            \ which rule a caller just satisfied, because `mx-sleeping` is a CEILING and reads like a \
            \ factor."
        ;;THE CAPABILITY IS ACQUIRED HERE, AND THAT IS WHAT MAKES THE CALL LEGAL. `P|UEV_IMC` on
        ;;the core client asks whether a registered inter-module guard is in scope; acquiring the
        ;;callee's own `AQP|C>...` from Talos is what puts one there. Calling the client directly
        ;;fails with "None of the guards passed" from `U|G::UEV_Any`, several frames below the
        ;;mistake -- which is exactly how this was found.
        (with-capability
            (AQP|C>UPDATE-SCORE-MULTIPLIERS patron executor score-id mx-frozen mx-sleeping mx-hibernated)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_UpdateScoreMultipliers patron executor score-id mx-frozen mx-sleeping mx-hibernated)
                )
                (format "Score {} now frozen x{} (flat, a freeze is permanent), sleeping UP TO x{} (reached only at the full 25-year lock), hibernating x{} (flat, it asks no commitment)."
                    [score-id mx-frozen mx-sleeping mx-hibernated]
                )
            )
        )
    )
    (defun AQP-POOL|C_BeginScoreRevoke:string
        (patron:string executor:string pool-id:string score-id:string)
        @doc "PHASE 1 of 3 — begin retiring a score from a pool: vacate its slot and freeze the \
            \ pool. Pool owner. Talos shell → AQP-POOL::C_BeginScoreRevoke. \
            \ \
            \ Use this when `AQP-POOL|C_RevokeScore` refuses because holders still carry weight \
            \ for the score. Then drain with `AQP-POOL|Cp_DrainScoreSlice` until \
            \ `URHC_AQP|ScoreDrainOutstanding` is empty, finalize, and clear the freeze."
        ;;THE SLOT INDEX IS READ THROUGH THE MODREF, not by a dot call. `AQP-POOL.URC_...` would
        ;;have PINNED AQP-POOL's code hash at this module's deploy time, adding a permanent
        ;;(callee, caller) edge that forces Talos to redeploy with every AQP-POOL change -- and
        ;;a stale dot caller of a table-owning callee does not go quietly stale, it aborts with
        ;;"hash not blessed". `_dotpin.py --check` refused the first draft of this wrapper.
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (with-capability (AQP|C>BEGIN-SCORE-REVOKE patron executor pool-id score-id
                                (ref-AQP::URC_ScoreSlotIndexForScore pool-id score-id))
                (do
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-AQP::C_BeginScoreRevoke patron executor pool-id score-id)
                    )
                    (format "Score {} unslotted from pool {}. Pool is FROZEN: drain its holders, finalize, then clear."
                        [score-id pool-id]
                    )
                )
            )
        )
    )
    (defun AQP-POOL|Cp_DrainScoreSlice:string
        (patron:string pool-id:string score-id:string accounts:[string])
        @doc "PHASE 2 of 3 — retire one SLICE of the holders of a score that is mid-revoke. Talos \
            \ shell → AQP-POOL::Cp_DrainScoreSlice. Permissionless and idempotent: send one per \
            \ slice of `URHC_AQP|ScoreDrainOutstanding`, in any order, in parallel, as often as you \
            \ like — an account already retired contributes a zero delta. Complete when that read \
            \ returns []."
        (with-capability (AQP|C>DRAIN-SCORE-SLICE patron pool-id score-id accounts)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::Cp_DrainScoreSlice patron pool-id score-id accounts)
                )
                (format "Retired {} holder(s) of score {} in pool {}. Drain is complete when URHC_AQP|ScoreDrainOutstanding returns []."
                    [(length accounts) score-id pool-id]
                )
            )
        )
    )
    (defun AQP-POOL|CC_FinalizeScoreRevoke:string
        (patron:string executor:string pool-id:string score-id:string)
        @doc "PHASE 3 of 3 — cut the score's aqpool-link now that no holder carries weight for it. \
            \ Pool owner. Talos shell → AQP-POOL::CC_FinalizeScoreRevoke. Refused while a single \
            \ holder remains. Does NOT release the pool freeze — `AQP-POOL|CC_ClearPoolSweep` does, \
            \ and only when every score on the pool is clear."
        (with-capability (AQP|C>FINALIZE-SCORE-REVOKE patron executor pool-id score-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_FinalizeScoreRevoke patron executor pool-id score-id)
                )
                (format "Score {} fully retired from pool {}." [score-id pool-id])
            )
        )
    )
    (defun AQP-FVT|CC_ClearPoolSweep:string
        (patron:string pool-id:string)
        @doc "Release a pool's sweep freeze and return it to trading. Talos shell → \
            \ AQP-FVT::CC_ClearPoolSweep. PERMISSIONLESS and self-proving: it succeeds only when \
            \ every employed score is fully re-rated and no retired score still holds weight, so \
            \ anybody may be the one to finish the job — including a holder who wants to exit."
        (with-capability (FVT|C>CLEAR-POOL-SWEEP patron pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_ClearPoolSweep patron pool-id)
                )
                (format "Pool {} released: no outstanding re-rate or drain work remains." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BackfillScoreSlice:string
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        @doc "Re-rate one SLICE of a score's holders to their canonical base. Talos shell → \
            \ AQP-POOL::CCp_BackfillScoreSlice. Permissionless and idempotent: send one per slice \
            \ of `URHC_AQP|ScoreBackfillOutstanding`, in any order, in parallel, as many times as \
            \ you like — a holder already correctly rated contributes a zero delta. The sweep is \
            \ complete when that read returns []."
        (with-capability (AQP|C>BACKFILL-SCORE-SLICE patron pool-id score-id beneficiaries)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CCp_BackfillScoreSlice patron pool-id score-id beneficiaries)
                )
                (format "Re-rated {} holder(s) of score {} in pool {}. The sweep is complete when URHC_AQP|ScoreBackfillOutstanding returns []."
                    [(length beneficiaries) score-id pool-id]
                )
            )
        )
    )
    (defun AQP-POOL|C_SyncTrueFungibleAnchors:string
        (patron:string executee:string dptf-id:string)
        @doc "Pool-agnostic TF anchor repair for beneficiary × dptf-id. Talos shell → AQP-POOL::C_SyncTrueFungibleAnchors."
        (with-capability (AQP|C>SYNC-TF-ANCHORS patron executee dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_SyncTrueFungibleAnchors patron executee dptf-id)
                )
                (format "Successfully synced TrueFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dptf-id]
                )
            )
        )
    )
    (defun AQP-POOL|CC_SyncSemiFungibleAnchors:string
        (patron:string executee:string dpsf-id:string)
        @doc "Pool-agnostic DPSF anchor repair. Talos shell → AQP-POOL::CC_SyncCollectableAnchors son=true."
        (with-capability (AQP|C>SYNC-SEMI-FUNGIBLE-ANCHORS patron executee dpsf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_SyncCollectableAnchors patron executee dpsf-id true)
                )
                (format "Successfully synced SemiFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dpsf-id]
                )
            )
        )
    )
    (defun AQP-POOL|CC_SyncNonFungibleAnchors:string
        (patron:string executee:string dpnf-id:string)
        @doc "Pool-agnostic DPNF anchor repair. Talos shell → AQP-POOL::CC_SyncCollectableAnchors son=false."
        (with-capability (AQP|C>SYNC-NON-FUNGIBLE-ANCHORS patron executee dpnf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::CC_SyncCollectableAnchors patron executee dpnf-id false)
                )
                (format "Successfully synced NonFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dpnf-id]
                )
            )
        )
    )
    ;;
    ;; --- AQP-FVT lifecycle (Talos client shell → AQP-FVT::C_*) ---
    (defun AQP-FVT|C_Issue:string
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
        @doc "Issues an FVT (farm/vault/treasury) and collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_Issue patron executor fvt-name fvt-class common-denominator)
                    )
                    (out:[string] (at "output" ico))
                    (fvt-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully issued FVT {} (class {})." [fvt-id fvt-class])
            )
        )
    )
    (defun AQP-FVT|C_IssueMultipletFamily:string
        (
            patron:string
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        @doc "Issues chain-wide MultipletFamily F|t0|t1|t2 (rank 3) with ATS ladder validation."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_IssueMultipletFamily
                            patron executor token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id
                        )
                    )
                    (out:[string] (at "output" ico))
                    (family-id:string (at 0 out))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully issued MultipletFamily {}." [family-id])
            )
        )
    )
    (defun AQP-FVT|C_AddScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Admits score (type 1) or triplet (type 3) to fvt-id via ScoreEntityLink."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AddScoreEntity patron executor fvt-id score-entity-type score-entity-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully added score-entity type {} id {} to FVT {}."
                    [score-entity-type score-entity-id fvt-id]
                )
            )
        )
    )
    (defun AQP-FVT|C_AddRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
        @doc "Registers one reward lane on fvt-id. <reward-dptf-ids> holds ONE token normally, or \
            \ THREE -- [lane below above] -- when <dominance-split>. Collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AddRewardLink patron executor fvt-id reward-dptf-ids segmentation multiplet-family-id dominance-split)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                ;;THE MESSAGE NAMES THE SPLIT, because the two shapes are not interchangeable and a
                ;;client that asked for one and got the other must be able to see it in the receipt.
                (if dominance-split
                    (format "Successfully added DOMINANCE-SPLIT reward lane {} on FVT {} (below={} above={})."
                        [(at 0 reward-dptf-ids) fvt-id (at 1 reward-dptf-ids) (at 2 reward-dptf-ids)])
                    (format "Successfully added reward link {} on FVT {} (family={})."
                        [(at 0 reward-dptf-ids) fvt-id multiplet-family-id])
                )
            )
        )
    )
    (defun AQP-FVT|C_ToggleScoreEntityLink:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        @doc "Toggles ScoreEntityLink.enabled and collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_ToggleScoreEntityLink patron executor fvt-id score-entity-type score-entity-id enabled)
                )
                (format "Successfully toggled score-entity type {} id {} on FVT {} to enabled={}."
                    [score-entity-type score-entity-id fvt-id enabled]
                )
            )
        )
    )
    (defun AQP-FVT|C_ToggleRewardLink:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
        @doc "Toggles reward-enabled and collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_ToggleRewardLink patron executor fvt-id reward-dptf-id enabled)
                )
                (format "Successfully toggled reward link {} on FVT {} to enabled={}." [reward-dptf-id fvt-id enabled])
            )
        )
    )
    (defun AQP-FVT|C_SetMinInjectAmount:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        @doc "Sets one reward lane's MINIMUM single injection (owner-gated) and collects IGNIS on \
            \ patron. The floor exists because the stale-fix loop inside an inject runs regardless \
            \ of amount, so without it one smallest unit buys a full force-fix of the membership. \
            \ Every lane is created at the default, so this raises an existing floor rather than \
            \ introducing one."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetMinInjectAmount patron executor fvt-id reward-dptf-id min-inject-amount)
                )
                (format "Successfully set minimum injection on lane {} of FVT {} to {}." [reward-dptf-id fvt-id min-inject-amount])
            )
        )
    )
    (defun AQP-FVT|C_SetQualitySplit:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        @doc "Round B: set a MULTIPLET_BASE reward's quality-split MODE + heterogeneous MATRIX (owner-gated). \
            \ HOMOGENEOUS routes each lane to its one ladder token; HETEROGENEOUS splits each lane across all 3 \
            \ ladder tokens per its [to-t0 to-t1 to-t2] per-mille row. Collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetQualitySplit patron executor fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
                )
                (format "Successfully set quality split mode={} on reward {} of FVT {}." [mode reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_Control:string
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @doc "Updates FVT control flags and collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_Control patron executor fvt-id new-can-upgrade new-can-change-owner)
                )
                (format "Successfully updated control flags for FVT {}." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RotateOwnership:string
        (patron:string executor:string executee:string fvt-id:string)
        @doc "Rotates FVT ownership and collects IGNIS output on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_RotateOwnership patron executor executee fvt-id)
                )
                (format "Successfully rotated ownership for FVT {} to {}." [fvt-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
            )
        )
    )
    (defun AQP-FVT|C_SetCommonDenominator:string
        (patron:string executor:string fvt-id:string common-denominator:string)
        @doc "Sets farm common-denominator (before ScoreEntityLinks) and collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetCommonDenominator patron executor fvt-id common-denominator)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully set common-denominator on FVT {} to {}." [fvt-id common-denominator])
            )
        )
    )
    (defun AQP-FVT|C_SetMosaic:string
        (patron:string executor:string fvt-id:string mosaic:bool)
        @doc "Sets mosaic membership policy when FVT has no member links; collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetMosaic patron executor fvt-id mosaic)
                )
                (format "Successfully set mosaic on FVT {} to {}." [fvt-id mosaic])
            )
        )
    )
    (defun AQP-FVT|C_SetSplitMode:string
        (patron:string executor:string fvt-id:string split-mode:string)
        @doc "Sets a farm's reward-split mode (SPLIT|STAKED participation | SPLIT|TVL pool-size); collects IGNIS on patron. \
            \ Freely mutable — re-weights only future injects."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_SetSplitMode patron executor fvt-id split-mode)
                )
                (format "Successfully set reward-split mode on farm {} to {}." [fvt-id split-mode])
            )
        )
    )
    (defun AQP-FVT|C_IssueGenericEarningVault:string
        (patron:string executor:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        @doc "Stand up a complete single-asset earning Vault in ONE transaction and ONE IGNIS \
            \ collection: stake a true fungible, earn another true fungible. Composes the six core \
            \ operations a Vault needs and concatenates their cumulators, so the caller pays once \
            \ rather than six times."
        ;; WHY THIS IS A TALOS ORCHESTRATOR AND NOT A CITIZEN HELPER
        ;;   The same six steps written in a citizen module would call the six TS02-C3 wrappers,
        ;;   and EVERY ONE OF THOSE COLLECTS IGNIS ON ITS OWN -- six collections for one logical
        ;;   operation. Composing the CORE C_ functions here and concatenating their cumulators
        ;;   collects once, which is the entire reason this belongs in Talos.
        ;;
        ;; WHAT A VAULT ACTUALLY NEEDS -- six operations, four class constants
        ;;   1 score for the staked DPTF   score-class 1
        ;;   2 pool it is staked into      aqp-class 1   (0 is reserved for LP)
        ;;   3 score -> pool link          without it the pool scores nothing
        ;;   4 the FVT entity              fvt-class 1 (Vault)
        ;;   5 score admitted to the FVT   score-entity type 1
        ;;   6 reward token registered     multiplet-family-id BAR (plain, not a laddered family)
        ;;
        ;;   Step 6 is not optional: an EMPLOYED score with no reward link makes every stake abort
        ;;   in the FVT pipeline (05_FVT.pact:1210). Doing 1-5 without 6 builds a vault nobody can
        ;;   use, which is a state this function makes unreachable.
        ;;
        ;; CLASS SAFETY
        ;;   Two sovereign admission rules disagree about fvt-class for SF/NF
        ;;   (URC_ScoreClassMatchesFvtClass vs URC_TripletCategoryMatchesFvtClass). They AGREE for
        ;;   true fungibles: score-class 1 is admitted at fvt-class 1 by the first, and VAULT_TF
        ;;   maps to 1 in the second. A TF-in/TF-out vault is the case both describe identically,
        ;;   so this function does not depend on how that dispute is settled.
        ;;
        ;; NAMING -- one name in, three derived, and they MUST differ
        ;;   UDC_Makeid is <name>-<block-hash> and ids collide across families because
        ;;   BRD|BrandingTable is shared (DPDC audit #33M). Three entities minted from one name in
        ;;   one transaction would produce three byte-identical ids and the second insert would
        ;;   hard-abort. Hence <name>Score / <name>Pool / <name>Vault.
        (with-capability (P|TS)
            (let*
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    ;;
                    (score-name:string (concat [vault-name "Score"]))
                    (pool-name:string (concat [vault-name "Pool"]))
                    (fvt-name:string (concat [vault-name "Vault"]))
                    ;;ids are derived in THIS transaction for entities minted in THIS transaction,
                    ;;so UDC_Makeid returns exactly what the C_Issue calls below are about to make.
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
                    ;;The POOL's executor is the STAKED ASSET's owner konto -- which is NOT
                    ;;necessarily `executor`, the account that will own the score and vault.
                    ;;A vault operator may stake a token somebody else issued. Derived, not assumed.
                    (stake-asset-owner:string
                        (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset GV|POOL_CLASS_TF stake-dptf-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (ref-SCR::C_IssueTrueFungibleScore
                                patron executor score-name GV|PRECISION GV|MX_FROZEN)
                            (ref-AQP::C_Issue patron stake-asset-owner pool-name stake-dptf-id GV|POOL_CLASS_TF)
                            (ref-AQP::C_AddScore patron stake-asset-owner pool-id score-id)
                            (ref-FVT::C_Issue
                                patron executor fvt-name GV|FVT_CLASS_VAULT GV|COMMON_BAR)
                            ;;The FVT's executor here IS `executor` -- C_Issue two lines up
                            ;;makes that account the vault's owner, so it is derived, not assumed.
                            (ref-FVT::C_AddScoreEntity
                                patron executor fvt-id GV|SCORE_ENTITY_SCORE score-id)
                            ;;GENERIC EARNING VAULT IS NEVER DOMINANCE-SPLIT: it is the one-call
                            ;;convenience shape (issue + score + one plain lane), and a split lane
                            ;;needs three tokens the caller never supplies here.
                            (ref-FVT::C_AddRewardLink
                                patron executor fvt-id [reward-dptf-id] false GV|COMMON_BAR false)
                        ]
                        []
                    )
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format
                    "Successfully issued Generic Earning Vault {}: stake {} earn {}. score={} pool={} fvt={}."
                    [vault-name stake-dptf-id reward-dptf-id score-id pool-id fvt-id]
                )
            )
        )
    )

    (defun AQP-FVT|C_InjectStream:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        @doc "Injects reward DPTF as a TIME-STREAM (linear vesting over `duration` seconds, 1h..365d) into fvt-id \
            \ and collects IGNIS on patron. The DELAYED counterpart of AQP-FVT|CC_Inject (instant): the amount vests \
            \ continuously and whoever is staked during each slice earns it (late stakers included). Independent \
            \ overlapping streams, capped by the FVT owner konto's Elite tier. See Audit/STREAMED-INJECT-DESIGN.md."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_InjectStream patron executor fvt-id reward-dptf-id amount duration)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully streamed {} {} into FVT {} over {}s." [amount reward-dptf-id fvt-id duration])
            )
        )
    )
    (defun AQP-FVT|C_InjectCurrent:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "LIGHT inject on the CURRENT divisor -- the scan-free twin of AQP-FVT|CC_Inject, for \
            \ a caller that has ALREADY established freshness off-chain. \
            \ \
            \ STILL `CC_`, AND THE CHECKER IS WHY. The first cut of this named it `C_` on the \
            \ reasoning that it removes the scan -- `_heavy.py` refused it: through \
            \ XB_FvtInject the core still reaches AQP-DOM::URC_SumMemberBoostedScores. The \
            \ prefix states the WORST case and that claim was false. What this removes is the \
            \ O(users x members) FRESHNESS PROOF; what remains is bounded by MEMBER count \
            \ (8 on the vault that broke), which is exactly the cost that was never the \
            \ problem. Cheaper than its twin, not light. \
            \ \
            \ WHY IT EXISTS. `CC_Inject` proves freshness by scanning, and so does \
            \ `CC_InjectFinalize` -- `URH_FvtStalePresentUsers` filters every present user against \
            \ every enabled member, so the proof costs users x members whether or not anything is \
            \ stale. MEASURED on CustodiansVault-ps_bB-76OYCJ, 2026-12-14: 69 users x 8 members = \
            \ 552 probes = 1,838,819 gas to discover that ZERO users were stale, against a \
            \ 2,000,000 block-gas ceiling. Every inject into that vault was rejected at \
            \ simulation, and the cost climbs ~26,648 gas with each new staker -- so the ceiling \
            \ was reached by the vault GAINING USERS, with nothing wrong in it. \
            \ \
            \ The scan belongs off-chain. At /local the same read is charged against 100,000,000 \
            \ rather than 2,000,000, so a cronoton can run it for free, fan \
            \ `AQP-FVT|Cp_FvtFixSlice` over any stale accounts it finds (fed-slice, scan-free, \
            \ parallel-safe), and then call THIS. Nothing on that path is O(users). \
            \ \
            \ THE TRADE, STATED. This distributes on the divisor as it stands and does not refuse \
            \ a stale one. A member that goes stale between the caller's read and this \
            \ transaction mis-states reward SHARES for this injection only -- never the base, and \
            \ never any holder's principal -- and a mis-split is not corrected retroactively. \
            \ That is why `CC_Inject` remains the default for anyone without an off-chain check; \
            \ this entrypoint is for callers that do their own, and it says so rather than \
            \ pretending to a guarantee it does not make. \
            \ \
            \ Routes to AQP-FVT::XB_FvtInject -- the same single authorized inject entry the \
            \ MTX|2 defpact's terminal step uses, so all three inject shapes still bottom out in \
            \ ONE core (XI_FvtInjectCore) and cannot drift."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::XB_FvtInject patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format
                    "Successfully injected {} {} into FVT {} on the CURRENT divisor."
                    [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "HEAVY enforced-FRESH inject for ANY FVT class (farm/vault/treasury; M3 #12): refreshes every stale \
            \ staker's deb so the divisor is live before injecting, then injects + collects IGNIS on patron. Same \
            \ shape as C_Inject. Farms are covered too — a mosaic farm's singular/non-true-triplet members are \
            \ deb-stale-exposed via SCR|ScoreTotalDebScore just like a vault."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_Inject patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully FRESH-injected {} {} into FVT {}." [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|Cp_FvtFixSlice:string
        (patron:string fvt-id:string reward-dptf-id:string users:[string])
        @doc "PARALLEL fed slice of the enforced-fresh inject's fix phase: refresh exactly the \
            \ LISTED stale stakers. Read `URH_FvtStalePresentUsers`, split it into DISJOINT slices, \
            \ and send them together -- then `AQP-FVT|CC_InjectFinalize`. \
            \ \
            \ PREFER THIS OVER `AQP-FVT|CCp_InjectFixChunk` WHEN FANNING OUT. That one takes a \
            \ chunk SIZE and takes the first N of the shared stale list, so two concurrent sends \
            \ pick the SAME users -- duplicate work, and the 2e forced-fix penalty recorded twice \
            \ against those holders. This one takes the accounts, and re-checks staleness inside \
            \ the transaction, so an overlapping or replayed slice simply finds them fresh and \
            \ skips them with no second penalty. \
            \ \
            \ WHEN A SLICE IS NEEDED: adding or revoking a score entity on an FVT makes its \
            \ members deb-stale. That does NOT block stake or unstake -- a stale member mis-states \
            \ reward SHARES, never the base -- but `CC_InjectFinalize` refuses to inject while any \
            \ stale member remains, so the work has to be done before the next reward injection. \
            \ Lives in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::Cp_FvtFixSlice patron fvt-id reward-dptf-id users))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @doc "PAGE the enforced-fresh inject's fix phase — refresh up to `chunk` currently-stale stakers (penalized), \
            \ the scalable prelude to AQP-FVT|CC_InjectFinalize for stale sets exceeding one tx. Repeat until none \
            \ remain. `chunk` is the UI's simulated slice (bounded by AQP-FVT's loose INJECT-FIX-CHUNK-MAX). Lives \
            \ in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_InjectFixChunk patron fvt-id reward-dptf-id chunk))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CC_InjectFinalize:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "FINALIZE a paginated enforced-fresh inject: after CCp_InjectFixChunk pages left ZERO stale, inject on \
            \ the fresh divisor + collect IGNIS on patron — same outcome as the single-tx AQP-FVT|CC_Inject. Lives \
            \ in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_InjectFinalize patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully FRESH-injected {} {} into FVT {} (paginated)." [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @doc "OWNER mass deb-unstale — force-refresh up to `chunk` currently-stale present stakers (penalized, same \
            \ 2e tag as an inject's fix) to make the FVT INJECTION-READY, WITHOUT injecting. Repeat until the report \
            \ says injection-ready (or `all up to date` when nothing is stale), then run a light AQP-FVT|CC_Inject. \
            \ Owner-gated in AQP-FVT::CCp_UnstaleAll. `chunk` is the UI's simulated slice (bounded by INJECT-FIX-CHUNK-MAX). \
            \ Lives in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_UnstaleAll patron fvt-id reward-dptf-id chunk))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun MTX-AQP|2|CC_Inject:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Starts the 2-step enforced-fresh inject defpact (MTX-AQP — spike fallback for AQP-FVT|CC_Inject when \
            \ the stale set exceeds one tx). Step 0 runs here; advance with (continue-pact 1). Each defpact step \
            \ collects its own IGNIS on patron, so this wrapper only summons the pact."
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-AQP:module{AqpMtxV2} MTX-AQP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-MTX-AQP::C_2|Inject patron executor fvt-id reward-dptf-id amount))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun MTX-AQP|2|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
        @doc "Starts the 2-step paginated re-score SWEEP defpact (MTX-AQP — spike fallback for \
            \ AQP-FVT|CC_SweepRevokeAnchor when the recompute set exceeds one tx). Step 0 brackets (freeze + \
            \ swept-revoke) + recomputes the first window here; advance with (continue-pact 1). The defpact is \
            \ gas-only (no reward inject), so this wrapper just summons the pact and refuels."
        (with-capability (P|TS)
            (let
                (
                    (ref-MTX-AQP:module{AqpMtxV2} MTX-AQP)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-MTX-AQP::C_2|SweepRevokeAnchor patron executor anchor-id))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CC_SweepRevokeAnchor:string
        (patron:string executor:string anchor-id:string)
        @doc "Single-tx re-score SWEEP that retires an EMPLOYED anchor (H4 half-2): freezes the affected pools, \
            \ removes the anchor (swept-revoke), recomputes every affected holder (aggregate/lane refold + deb), \
            \ then unfreezes. Owner-initiated (patron = the anchored-asset owner). Lives in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                ;; READ BEFORE THE SWEEP. `XE_SweepRevokeAnchor` removes the anchor, so these two
                ;; rows do not survive it -- the nesting is what orders them, not luck.
                (let
                    (
                        (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    )
                    (let
                        (
                            (scores:integer (length (ref-ANK::UR_BC|ScoreLinks boost-class-id)))
                        )
                        (ref-FVT::CC_SweepRevokeAnchor patron executor anchor-id)
                        (ref-TS01-A::XB_DynamicFuelSTOA)
                        (format "Sweep-retired anchor {} (BoostClass {}): recomputed holders across {} employing score(s)."
                            [anchor-id boost-class-id scores])
                    )
                )
            )
        )
    )
    (defun AQP-FVT|CC_SweepBegin:string
        (patron:string executor:string anchor-id:string)
        @doc "OPEN a paginated (defun+gate) re-score sweep — the scalable twin of AQP-FVT|CC_SweepRevokeAnchor for \
            \ holder sets exceeding one tx: freezes the affected pools + swept-revokes the anchor, then defers the \
            \ recompute to AQP-FVT|CCp_SweepRecomputeChunk calls under the held freeze. Owner-initiated. Lives in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
                ;; Same ordering hazard as the single-tx twin above, plus one difference: the
                ;; HOLDER COUNT cannot be read here at all. It is a scan the core performs while
                ;; freezing the set, so the core returns it -- 7.23's "facts, not sentences".
                (let
                    (
                        (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    )
                    (let
                        (
                            (scores:integer (length (ref-ANK::UR_BC|ScoreLinks boost-class-id)))
                        )
                        (let
                            (
                                (total:integer (ref-FVT::CC_SweepBegin patron executor anchor-id))
                            )
                            (ref-TS01-A::XB_DynamicFuelSTOA)
                            (format "Sweep begun for anchor {} (BoostClass {}): swept-revoked; {} holder(s) to recompute across {} score(s) — page via CCp_SweepRecomputeChunk."
                                [anchor-id boost-class-id total scores])
                        )
                    )
                )
            )
        )
    )
    (defun AQP-FVT|CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
        @doc "PAGE an open re-score sweep: recompute the next `chunk` holders over the frozen global present set, \
            \ advancing the cursor; the finalizing chunk (set exhausted) unfreezes the affected pools. `chunk` is \
            \ the UI's simulated slice size (bounded by AQP-FVT's loose SWEEP-CHUNK-MAX backstop). Lives in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_SweepRecomputeChunk patron anchor-id chunk))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|C_UnstaleMyScores:string
        (patron:string executor:string fvt-ids:[string])
        @doc "User self-service deb-unstale: the caller refreshes THEIR OWN stale scores across the listed FVTs \
            \ (non-penalized — the cheap alternative to being force-fixed by an inject), then collects IGNIS on \
            \ patron. The UI finds the FVT list via AQP-RPSC.URC_FvtUserHasStaleMember per FVT the user stakes. \
            \ Lives in AQP-FVT."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_UnstaleMyScores patron executor fvt-ids)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Refreshed your stale scores across {} FVT(s)." [(length fvt-ids)])
            )
        )
    )
    (defun AQP-FVT|C_Collect:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Collects pending reward DPTF for the EXECUTOR on one score-entity from fvt-id; collects IGNIS on \
            \ patron. \
            \ \
            \ THE @doc SAID \"for patron\" UNTIL 2026-10-29 AND THE BALANCE DIFF BELOW BELIEVED IT. \
            \ <FVT::C_Collect> credits the EXECUTOR -- `XI_TransferRewardDptfFromVault`'s own doc calls it \
            \ the REWARD SUBJECT and says `patron` \"only pays IGNIS and is deliberately unused here\". So a \
            \ sponsored collect measured the SPONSOR's balance across a transfer that moved nothing of theirs \
            \ and reported `0.0` for a collect that really paid out. Reading the executor is the fix; the \
            \ figure is unchanged for a self-collect, where the two accounts are the same. \
            \ \
            \ IT STILL UNDERSTATES A TRIPLET LANE, and that is pre-existing rather than introduced here: a \
            \ MULTIPLET_BASE triplet pays in up to THREE tokens and this reads only <reward-dptf-id>, so the \
            \ coiled and double-coiled shares are invisible to it. <RPS::URC_CollectLadderPreview> is the \
            \ reader that answers per-token and exists for exactly that reason."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (bal-before:decimal (ref-DPTF::UR_AccountSupply reward-dptf-id executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_Collect patron executor fvt-id score-entity-type score-entity-id reward-dptf-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (let
                    (
                        (bal-after:decimal (ref-DPTF::UR_AccountSupply reward-dptf-id executor))
                        (payout:decimal (- bal-after bal-before))
                    )
                    (format "Successfully collected {} {} rewards from FVT {} for score-entity type {} id {}."
                        [payout reward-dptf-id fvt-id score-entity-type score-entity-id]
                    )
                )
            )
        )
    )
    ;;
    ;;  [AQP-EVCT -- Reward Eviction]
    ;;
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-EVCT|Cp_EvictMultiRewards:string
        (patron:string executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "ONE EVICTION SLICE: the FVT owner collects on behalf of the listed stakers, so each one \
            \ receives exactly what a self-collect would have paid them -- AQP-FVT's eviction surface \
            \ runs the SAME phase functions (XI_CollectDrip/XI_CollectPay) that C_Collect runs. Owner \
            \ enforced in EVCT|C>EVICT-SLICE; IGNIS on patron. \
            \ \
            \ FED SLICE, SO PARALLEL-SAFE: the client dirty-reads AQP-EVCT::URHC_BuildEvictSlicePlan, \
            \ splits into disjoint gas-bounded slices and fires them at once. Contrast a cursor pager, \
            \ which is strictly sequential. \
            \ \
            \ WHAT IT DOES NOT DO: it does not touch scores (eviction only moves reward tokens, and \
            \ stale scores are refreshed exactly as a collect refreshes them), and it does not freeze \
            \ the FVT -- an eviction is a collect triggered by the pool owner instead of the \
            \ beneficiary, so there is nothing to protect from a concurrent stake."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::Cp_EvictMultiRewards patron executor fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (format "Evicted {} reward leg(s) on FVT {} to their beneficiaries."
                    [(length beneficiaries) fvt-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|ADMINISTRATIVE-SUMMONER
    (defun AQP-EVCT|Ap_EvictMultiRewards:string
        (executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        @doc "GASLESS ADMIN eviction slice -- byte-for-byte AQP-EVCT|Cp_EvictMultiRewards with the Ouronet \
            \ system account in the patron slot, so no IGNIS is charged for it. \
            \ \
            \ FOR THE DAILY AUTOMATON. Owner, 2026-10-29: daily evictions across the FVTs the Ouronet \
            \ administrator owns would cost 'a ton of ignis', and the gasless patron is the only way \
            \ to make them sustainable. This wrapper IS that path, which is why no secondary \
            \ orchestration from the DSP module is needed to reach it. \
            \ \
            \ TWO GATES, BOTH REQUIRED: the ADMIN keyset (P|ADMINISTRATIVE-SUMMONER) says the call may \
            \ happen at all, and AQP-EVCT still requires <executor> to own <fvt-id>. Dropping the \
            \ first would make every FVT owner a free rider on the gas station; dropping the second \
            \ would let the administrator evict a stranger's FVT. \
            \ \
            \ GASLESS MEANS NO IGNIS, NOT NO GAS -- the Chainweb gas is still paid, by the Ouronet gas \
            \ station, because this is a Talos path."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                    ;;THE GASLESS PATRON, RESOLVED LOCALLY. `GASLESS-PATRON` is a defconst in
                    ;;01_TS01-A, not something every Talos module has, and the bare name reads as a
                    ;;MODULE reference to Pact. Read from the same source URC_Gassless reads: one
                    ;;definition, no chance of the two drifting.
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::Cp_EvictMultiRewards gasless executor fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (format "Evicted {} reward leg(s) on FVT {} to their beneficiaries. [gasless admin]"
                    [(length beneficiaries) fvt-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-EVCT|C_EvictSingleReward:string
        (patron:string executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "ONE LEG, ONE TRANSACTION — the shape a large FVT is evicted with, and the one the UI \
            \ falls back to when AQP-EVCT|CC_FullEvictRewards does not fit. Owner enforced in \
            \ EVCT|C>EVICT-SINGLE; IGNIS on patron. \
            \ \
            \ THE TRANSACTION COUNT IS THE LEG COUNT. AQP-EVCT::URHC_BuildEvictPlans returns exactly \
            \ one object per leg, so a client sends one of these per entry and nothing has to be \
            \ packed, measured or resized. Owner, 2026-10-30: 'you can see instantly if there are 120 \
            \ tx constructed there are 120 legs.' \
            \ \
            \ SAFE BY CONSTRUCTION, not by measurement: one leg is one drip plus one pay, so no \
            \ single transaction in the campaign can approach the 2,000,000 ceiling. Contrast \
            \ AQP-EVCT|Cp_EvictMultiRewards, which must be measured against it and re-measured when \
            \ the data moves. \
            \ \
            \ ORDER-INDEPENDENT EXCEPT FOR THE DUST: the last claimant on a lane sweeps the \
            \ remainder, so whichever transaction lands last on a lane receives it. The lane still \
            \ ends at zero. A leg already collected refuses and moves nothing, so a fan-out must \
            \ expect some to bounce."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::C_EvictSingleReward patron executor fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (format "Evicted {} on FVT {} to {}." [reward-dptf-id fvt-id beneficiary])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|ADMINISTRATIVE-SUMMONER
    (defun AQP-EVCT|A_EvictSingleReward:string
        (executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "GASLESS ADMIN single-leg eviction — byte-for-byte AQP-EVCT|C_EvictSingleReward with the \
            \ Ouronet system account in the patron slot, so no IGNIS is charged. \
            \ \
            \ THIS IS THE AUTOMATON'S WORKHORSE. A daily eviction across the administrator's FVTs is \
            \ a fan-out of these: the count is known from the plan before anything is sent, every \
            \ transaction is the same size, and none of them can be refused for gas. See \
            \ AQP-EVCT|Ap_EvictMultiRewards for why the pair is admin-gated as well as owner-gated."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::C_EvictSingleReward gasless executor fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (format "Evicted {} on FVT {} to {}. [gasless admin]"
                    [reward-dptf-id fvt-id beneficiary])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|TS
    (defun AQP-EVCT|CC_FullEvictRewards:string (patron:string executor:string fvt-id:string)
        @doc "WHOLE-FVT eviction in ONE transaction -- the convenience path for a small FVT, which scans \
            \ its own legs instead of being handed a slice. A large FVT must use \
            \ AQP-EVCT|Cp_EvictMultiRewards: the node gas meter is the real ceiling and this scans before \
            \ it pays. Owner enforced in EVCT|C>FULL-EVICT; IGNIS on patron. \
            \ \
            \ Stands to AQP-EVCT|Cp_EvictMultiRewards exactly as AQP-POOL|CC_FullVacate stands to the \
            \ AQP-POOL|CCp_Batch* family."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CC_FullEvictRewards patron executor fvt-id))
                (format "Evicted every outstanding reward leg on FVT {} to its beneficiaries." [fvt-id])
            )
        )
    )
    ;;Protection: Class 3 — Custom: P|ADMINISTRATIVE-SUMMONER
    (defun AQP-EVCT|AA_FullEvictRewards:string (executor:string fvt-id:string)
        @doc "GASLESS ADMIN whole-FVT eviction. See AQP-EVCT|Ap_EvictMultiRewards for why the patron slot \
            \ carries the Ouronet system account, and why the executor is STILL owner-gated on top of \
            \ the admin keyset."
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV6} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::CC_FullEvictRewards gasless executor fvt-id))
                (format "Evicted every outstanding reward leg on FVT {} to its beneficiaries. [gasless admin]"
                    [fvt-id])
            )
        )
    )
    (defun AQP-DSA|CC_OpenAgency:string
        (patron:string executor:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer
         collectable-id:string stake-nonces:[integer] stake-amounts:[integer])
        @doc "DSA (Talos): open a delegation agency ATOMICALLY under P|TS — (1) admit the operator's BLANK triplet \
            \ <score-entity-id> to vault <fvt-id> (AQP-DSA::C_AdmitAgency); (2) stake the operator's initial \
            \ <collectable-id>/<stake-nonces> from <pool-id> (FVT::CC_CollectableStakeFlow — runs under P|TS so the \
            \ deep DPDC custody transfer's IMC passes); (3) enforce the terminal quintessence >= unit-score/2 open \
            \ gate (AQP-DSA::UEV_OpenGate — a short stake reverts the whole open). Collects both cumulators on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;`ref-DPDC` IS GONE (PureV40). It existed only to derive the stake amount --
                    ;;`UR_AccountNoncesSupplies` -- which the operator now supplies. A modref that
                    ;;resolves and is read by nothing is dead weight, and `_conformance.py`'s
                    ;;dead-modref-binding rule caught both of these the moment the derivation left.
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                ;; (1) admit the blank triplet (fvt-links must be BAR) + record the agency
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_AdmitAgency patron executor fvt-id score-entity-id fee-per-mille))
                ;; (2) THE POOL MUST ALREADY BE A DELEGATION POOL OF THIS VAULT.
                ;;     Added V60, retiring the unstamped open path. This entrypoint takes a
                ;;     PRE-EXISTING pool and never stamped it, so an ORDINARY pool could be
                ;;     admitted as an agency -- and an unstamped pool reads a withdrawal floor
                ;;     of 0.0, which short-circuits the lock and leaves the operator's
                ;;     collateral free. CC_IssueAgency stamps at its step 1, so its call through
                ;;     here is unaffected; a DIRECT call with a hand-made pool is what this
                ;;     refuses. See AQP-DSA::UEV_DelegationPoolStamped for the full reasoning.
                ;;
                ;;     DELIBERATELY *AFTER* THE ADMIT, for the reason `DSA::C_AdmitAgency`'s own
                ;;     anti-respawn gate records twenty lines into its body: a check that runs
                ;;     first SHADOWS every older one behind it. Written as step (0) -- as it was
                ;;     when first added -- this refused the dummy-pool placeholder that
                ;;     `dsa-agency-tests.repl` <<DSA-VAULT-02>> uses to reach the FEE-RANGE and
                ;;     VAULT-ACTIVE guards, so five message-matched probes would have begun
                ;;     proving only that a bad pool is a bad pool, and the fee floor this very
                ;;     round rewrote would have had no reachable test. Running second costs
                ;;     nothing: it still precedes the stake at (3), so no value has moved, and
                ;;     the whole transaction reverts either way.
                (ref-DSA::UEV_DelegationPoolStamped pool-id fvt-id)
                ;; (3) stake the operator's initial quintessence into the now-linked, reward-ready triplet
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_CollectableStakeFlow
                        patron executor executor pool-id collectable-id true
                        ;;THE OPERATOR CHOOSES THE AMOUNT (PureV40). This derived the whole
                        ;;balance of every nonce named, so clearing a 10,000-quintessence gate
                        ;;meant staking EVERY fragment of whichever nonces reached it. The floor
                        ;;is the gate, not the stake, so the excess was always withdrawable --
                        ;;but only in a second transaction, after the whole holding had moved.
                        stake-nonces stake-amounts true))
                ;; (4) terminal atomic gate — after the stake, Q must clear unit-score/2 or the whole tx reverts
                (ref-DSA::UEV_OpenGate fvt-id score-entity-id)
                (format "Agency opened on FVT {} for score-entity {} (fee {} per-mille)." [fvt-id score-entity-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|CC_IssueAgency:string
        (patron:string executor:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
        @doc "DSA (Talos): open a delegation agency END TO END, in ONE transaction. The single calling point \
            \ an operator needs -- it assumes only that the VAULT is defined and its score MODEL exists. \
            \ \
            \ FOUR LEGS, numbered for where they came from. Until 2026-11-24 an operator had to run these as \
            \ four separate client calls and carry three ids between them by hand: \
            \ \
            \   STEP 1  AQP|XE_IssueDelegationPool      the operator's OWN acquisition pool, STAMPED \
            \   STEP 2  AQP-SCR|C_IssueScoreFromModel    3 scores + SF definitions + the triplet, one call \
            \   STEP 3  AQP-POOL|C_AddScore x3           employ bronze/silver/golden in that pool \
            \   STEP 4  AQP-DSA|CC_OpenAgency            admit + stake + the terminal open gate (ATOMIC) \
            \ \
            \ STEP 4 IS THE ORIGINAL `CC_OpenAgency` AND IS STILL CALLED, not reimplemented. Every leg here \
            \ is a call to the same Talos entrypoint an operator would have used alone, so there is no second \
            \ implementation to drift -- the defect class `20_MTX-SWP.pact`'s header records as #C9, where a \
            \ multi-step twin forgot a call its single-tx sibling made. \
            \ \
            \ WHY ONE TRANSACTION AND NOT A DEFPACT. The open gate (`UEV_OpenGate`) is TERMINAL -- it runs at \
            \ the END of step 4, after the operator's stake. Split across committing steps, a short stake \
            \ leaves a committed pool and three issued scores with no agency and nothing to reap them. Fused, \
            \ the whole thing reverts. Gas is not the reason to split: the three legs AQP-BOOT already fused \
            \ measure 171,131 against StoaChain's ~2,000,000 ceiling, and `20_MTX-SWP.pact` records that the \
            \ 150k ceiling its own defpact was built for no longer applies. \
            \ \
            \ WHY THE IDS ARE DERIVED HERE AND NOT PASSED IN. `UDC_Makeid` returns `<name>-<12 chars of \
            \ prev-block-hash>`, so an id recomputed in a LATER block than the one that minted it does not \
            \ match. Deriving them inside ONE transaction is the only place that is safe -- and carrying them \
            \ across transactions is precisely the mis-wiring AQP-BOOT Step 14's own doc records shipping, \
            \ which its REPL could not catch because the whole suite shares one prev-block-hash. \
            \ \
            \ THE OPERATOR IS `executor`, and owns everything created: the pool (so STEP 3's CAP_PoolOwner \
            \ passes) and the three scores (so FVT|XE>ADMIT-DELEGATION's `silver-owner == operator` passes). \
            \ The vault owner is NOT consulted -- defining the DSA template was their consent, once. \
            \ \
            \ HEAVY (CC_): inherits STEP 4's stake leg, which reaches RPS::URH_FvtEnabledScoreEntityIdsForFvt \
            \ and therefore scales with the vault's score-entity count, not with a constant."
        (with-capability (P|TS)
            (let*
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    ;;The vault's model, and the asset it scores -- asked of AQP-SCORE rather than
                    ;;unpacked here. A TRIPLET model stores collectable-id BAR and score-class 0
                    ;;(00_AQP-SCHEMAS) and names them on its BRONZE sub-model; a SINGLE model names
                    ;;them directly. This used to be the bronze unpacking, inline, which made the
                    ;;whole flow triplet-only: a single-score vault's model has no bronze-model-id
                    ;;and the `at` aborted before leg 1. Never asked of the operator either way.
                    (model-id:string (ref-DSA::UR_DSA-TMP|ModelId fvt-id))
                    (collectable-id:string (ref-SCR::URC_ModelCollectableId model-id))
                    (aqp-class:integer (ref-SCR::URC_ModelScoreClass model-id))
                    ;;ONE POOL PER AGENCY, and it must be the OPERATOR'S. Two reasons, both structural:
                    ;;AQP|C>ADD-SCORE enforces CAP_PoolOwner, so an operator cannot employ scores in the
                    ;;vault owner's pool; and a stake applies to EVERY score the pool employs
                    ;;(XE_ApplyCollectableStakeDelta over URC_PoolActiveScoreIds), so two agencies sharing
                    ;;one pool would credit both operators' rungs from one delegation.
                    (pool-name:string (+ agency-name "Pool"))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                )
                ;;ONE AGENCY PER OPERATOR PER VAULT — refused here as well as in C_AdmitAgency, so
                ;;the message names the remedy before five legs of work have been done and thrown
                ;;away. The authoritative refusal is still DSA's; this one is a courtesy.
                (enforce (not (ref-DSA::URC_DsaOperatorHasAgency fvt-id executor))
                    "This account already has an agency on this vault. Reopen it instead of opening a second.")
                ;;===> STEP 1 — the operator's OWN pool, via the DSA-only door.
                ;;     NOT AQP-POOL|C_Issue: that is gated on CAP_AqpAssetOwner, and the operator
                ;;     is precisely someone who does NOT own the asset -- which is the whole
                ;;     problem self-service agencies had to solve. XE_IssueDelegationPool is the
                ;;     one exception, reachable only through P|UEV_IMC (Talos holds a registered
                ;;     guard via P|TALOS-SUMMONER) and only ever inside this flow, which ends on
                ;;     the terminal open gate -- so a short stake reverts the pool along with
                ;;     everything else. The operator is stamped as the pool's OWNER, which is what
                ;;     makes STEP 3 below legal without a single capability being rewritten.
                (ref-AQP::XE_IssueDelegationPool executor pool-id collectable-id aqp-class fvt-id
                    (ref-DSA::URC_DsaOpenGate fvt-id))
                (let*
                    (
                        ;;===> WHAT THE FACTORY IS ABOUT TO MINT, asked of AQP-SCORE. These were three
                        ;;     literal `agency-name + "Bronze"/"Silver"/"Golden"` ids, which made legs
                        ;;     2-4 triplet-only in the most expensive way available: a SINGLE-score
                        ;;     vault would have minted ONE score named <agency-name> and then employed
                        ;;     three ids NOTHING MINTED, so leg 3 aborted on a score row that was never
                        ;;     written -- after the pool had been created.
                        ;;
                        ;;     OWNER RULING, 2026-11-24: "single score should be allowed now".
                        (member-ids:[string] (ref-SCR::URC_ModelMemberScoreIds model-id agency-name))
                        (entity-id:string (ref-SCR::URC_ModelEntityId model-id agency-name))
                    )
                    ;;===> STEP 2 — the factory: the scores + their SF definitions + (for a triplet) the
                    ;;     triplet itself, one call. It already branches on the model's entity type, so
                    ;;     this leg never needed changing -- only the ids around it did.
                    ;;     The boost class rides on the MODEL and is applied at issue, so the agency never
                    ;;     chooses it -- the vault admin defines how a score behaves.
                    (AQP-SCR|C_IssueScoreFromModel patron executor model-id agency-name)
                    ;;===> STEP 3 — employ EVERY member. For a triplet that is all three (the anchor's
                    ;;     link is the one admission reads, but all three score); for a single, one.
                    ;;     `map` rather than three calls, so the arity comes from the model.
                    (map (lambda (sid:string) (AQP-POOL|C_AddScore patron executor pool-id sid))
                         member-ids)
                    ;;===> STEP 4 — the original CC_OpenAgency: admit + stake + TERMINAL gate, atomically.
                    (AQP-DSA|CC_OpenAgency patron executor fvt-id pool-id entity-id
                        fee-per-mille collectable-id stake-nonces stake-amounts)
                    (format "Agency {} issued on FVT {}: pool {}, score entity {}, fee {} per-mille."
                        [agency-name fvt-id pool-id entity-id fee-per-mille])
                )
            )
        )
    )
    (defun AQP-DSA|C_CloseAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        @doc "DSA (Talos): wind an agency down. Disables the member, records the close, and \
            \ RELEASES the operator's collateral floor -- after which they unstake through the \
            \ ordinary path like anyone else. Moves no assets itself, deliberately: the stake \
            \ flow already handles nonces, custody and gas properly."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_CloseAgency patron executor fvt-id score-entity-id))
                (format "Agency {} on FVT {} is closed. Your collateral is unlocked -- unstake it normally."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-DSA|CC_ReopenAgency:string
        (patron:string executor:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
        @doc "DSA (Talos): bring a closed agency back, REUSING its triplet and its pool, and \
            \ re-stake the operator's collateral in the same transaction. \
            \ \
            \ MINTS NOTHING. A reopen that minted would add three permanent fvt-links to the \
            \ vault every cycle, and the vault's score-entity count is what this very flow's \
            \ stake leg scans -- so cycling would make every future open dearer for everyone. \
            \ \
            \ THE GATE IS TERMINAL HERE TOO, for the same reason it is on open: re-enabling a \
            \ member and then failing to stake would leave a live agency with no collateral \
            \ behind it. Re-enable, stake, gate -- and a short stake reverts all three."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;`ref-DPDC` IS GONE (PureV40). It existed only to derive the stake amount --
                    ;;`UR_AccountNoncesSupplies` -- which the operator now supplies. A modref that
                    ;;resolves and is read by nothing is dead weight, and `_conformance.py`'s
                    ;;dead-modref-binding rule caught both of these the moment the derivation left.
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
                    (pool-id:string (ref-DSA::UR_DSA-OPA|PoolId fvt-id executor))
                    (collectable-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
                )
                ;;1. re-enable + re-stamp the floor + rename
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_ReopenAgency patron executor fvt-id score-entity-id
                        fee-per-mille display-name))
                ;;2. the operator's collateral goes back in
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_CollectableStakeFlow
                        patron executor executor pool-id collectable-id true
                        ;;THE OPERATOR CHOOSES THE AMOUNT (PureV40). This derived the whole
                        ;;balance of every nonce named, so clearing a 10,000-quintessence gate
                        ;;meant staking EVERY fragment of whichever nonces reached it. The floor
                        ;;is the gate, not the stake, so the excess was always withdrawable --
                        ;;but only in a second transaction, after the whole holding had moved.
                        stake-nonces stake-amounts true))
                ;;3. TERMINAL gate — a short re-stake reverts the whole reopen
                (ref-DSA::UEV_OpenGate fvt-id score-entity-id)
                (format "Agency {} reopened on FVT {} (fee {} per-mille)." [score-entity-id fvt-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|C_RecomputeCapture:string
        (patron:string fvt-id:string score-entity-id:string)
        @doc "DSA (Talos): permissionlessly recompute an agency's capture from its current quintessence (after a \
            \ delegator stake/unstake changed Q); collects IGNIS on patron."
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-DSA::C_RecomputeCapture patron fvt-id score-entity-id)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Capture recomputed for agency {} on FVT {}." [score-entity-id fvt-id])
            )
        )
    )

    ;;<=========================================================================>
    ;;{6}  REPL
    ;;
    ;; --- REPL dry-run (P|TS client shell → AQP-FVT::REPL_BootstrapVault under GOV|FVT_ADMIN) ---
    (defun AQP-FVT|REPL_BootstrapVault:string
        (patron:string fvt-id:string owner-konto:string score-id:string reward-dptf-id:string)
        @doc "REPL-only Talos shell: composes P|TS for SCR XE IMC; forwards to AQP-FVT::REPL_BootstrapVault."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::REPL_BootstrapVault fvt-id owner-konto score-id reward-dptf-id)
            )
        )
    )
    (defun AQP-FVT|REPL_BootstrapLane:string
        (patron:string fvt-id:string owner-konto:string reward-dptf-id:string)
        @doc "REPL-only Talos shell: a vault AT A GIVEN ID with one reward lane and NO member \
            \ score -- the one shape `REPL_BootstrapVault` cannot produce, because its \
            \ `XE_CreateFvtLink` needs a score whose fvt-link is still unset."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::REPL_BootstrapLane fvt-id owner-konto reward-dptf-id)
            )
        )
    )
    (defun AQP-FVT|REPL_BootstrapTreasury:string
        (patron:string fvt-id:string owner-konto:string score-id:string reward-dptf-id:string)
        @doc "REPL-only Talos shell: class-2 treasury bootstrap for OF score pools."
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::REPL_BootstrapTreasury fvt-id owner-konto score-id reward-dptf-id)
            )
        )
    )


)

(create-table P|T)
(create-table P|MT)