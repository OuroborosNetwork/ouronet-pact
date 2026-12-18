;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 1 of 2
;; This is STEP 1 of 2 in the full sequence (see Deploy/MANIFEST.md).
;; NOTHING precedes it.
;; 3 source file(s), 267,784 gas measured in the REPL gas model, 342,568 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;   2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;
;; TOTAL: 1 interface(s), 3 module(s), 2 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact
;;      interface  TalosStageTwo_ClientThreeV20
;;      module     TS02-C3
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact
;;      module     AQP-INFO
;;   -- 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact
;;      module     AQP-BOOT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact ================
(interface TalosStageTwo_ClientThreeV20
    @doc "Exposes Stage Two Third Batch of Client Functions: \
        \ the AcquisitionPools Client Functions"
    (defun URCi_IssueGenericEarningVault:object{IgnisCollectorV4.OutputCumulator}
        (owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
    )
    (defun AQP-POOL|CC_VacateTrueFungible:string (patron:string executor:string pool-id:string))
    (defun AQP-POOL|CC_VacateOrtoFungible:string (patron:string executor:string pool-id:string dpof-id:string))
    (defun AQP-POOL|CC_VacateSemiFungible:string (patron:string executor:string pool-id:string dpsf-id:string))
    (defun AQP-POOL|CC_VacateNonFungible:string (patron:string executor:string pool-id:string dpnf-id:string))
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
    (defun AQP-FVT|CC_LatchStreamEligible:string (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|CC_RecomputeMemberCounts:string (patron:string fvt-id:string))
    (defun AQP-FVT|C_IssueScoreFromLatchedTemplate:[string] (patron:string executor:string fvt-id:string))
    (defun AQP-FVT|CC_LatchFarmTemplate:string (patron:string executor:string fvt-id:string))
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
    (defun AQP-POOL|C_SyncSemiFungibleAnchors:string
        (patron:string executee:string dpsf-id:string)
    )
    (defun AQP-POOL|C_SyncNonFungibleAnchors:string
        (patron:string executee:string dpnf-id:string)
    )
    (defun AQP-POOL|C_AbortVacate:string
        (patron:string executor:string pool-id:string)
    )
    (defun AQP-POOL|A_FinalizeVacate:string (pool-id:string))
    (defun AQP-POOL|CC_FullVacate:string (patron:string executor:string pool-id:string))
    (defun AQP-POOL|CCp_BatchVacateTrueFungible:string
        (patron:string pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun AQP-POOL|CCp_BatchVacateOrtoFungible:string
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun AQP-POOL|CCp_BatchVacateCollectables:string
        (patron:string pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun AQP-POOL|AAp_BatchDrainTrueFungible:string
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun AQP-POOL|AAp_BatchDrainOrtoFungible:string
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun AQP-POOL|AAp_BatchDrainCollectable:string
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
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
    (defun AQP-FVT|CC_InjectStream:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
    )
    (defun AQP-FVT|CC_InjectCurrent:string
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
    (defun AQP-FVT|CC_UnstaleMyScores:string
        (patron:string executor:string fvt-ids:[string])
    )
    (defun AQP-FVT|CC_Collect:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|CCp_EvictMultiRewards:string
        (patron:string executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
    )
    (defun AQP-EVCT|AAp_EvictMultiRewards:string
        (executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
    )
    (defun AQP-EVCT|CC_EvictSingleReward:string
        (patron:string executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun AQP-EVCT|AA_EvictSingleReward:string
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
    (defun AQP-FVT|CC_ClearPoolSweep:string (patron:string pool-id:string))
    (defun AQP-FVT|CCp_FvtFixSlice:string (patron:string fvt-id:string reward-dptf-id:string users:[string]))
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
    (defun AQP-SCR|A_MakeScoreCritical:string (executor:string score-id:string))
)
(module TS02-C3 GOV
    (implements OuronetPolicyV2)
    (implements TalosStageTwo_ClientThreeV20)
    (defconst GV|PRECISION:integer                      6)
    (defconst GV|MX_FROZEN:decimal                      2.0)
    (defconst GV|POOL_CLASS_TF:integer                  1)      
    (defconst GV|FVT_CLASS_VAULT:integer                1)      
    (defconst GV|SCORE_ENTITY_SCORE:integer             1)
    (defconst GV|COMMON_BAR:string                      "|")
    (defconst GOV|MD_TS02-C3                            (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|TS02-C3_ADMIN)))
    (defcap GOV|TS02-C3_ADMIN ()                        (enforce-guard GOV|MD_TS02-C3))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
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
        true
    )
    (defcap P|ADMINISTRATIVE-SUMMONER ()
        (compose-capability (P|TS))
        (compose-capability (GOV|TS02-C3_ADMIN))
    )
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
        (with-capability (GOV|TS02-C3_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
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
        (with-capability (GOV|TS02-C3_ADMIN)
            (let
                (
                    (ref-U|LST:module{StringProcessorV2} U|LST)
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
            (ref-P|MTX-AQP::P|A_AddIMP mg)
            (ref-P|DSA::P|A_AddIMP mg)
            (ref-P|EVCT::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defun P|A_DefineUnity ()
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|TALOS-SUMMONER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defcap SECURE ()
        true
    )
    (defcap AQP|C>STAKE-TRUE-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-TRUE-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>RELEASE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-ORTO-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-ORTO-FUNGIBLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-SEMI-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>STAKE-NON-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|C>UNSTAKE-NON-FUNGIBLE-COLLECTABLE
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        @event
        (compose-capability (P|TS))
    )
    (defcap AQP|A>MAKE-SCORE-CRITICAL (executor:string score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (compose-capability (P|TS))
    )
    (defcap AQP|C>BEGIN-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string slot-index:integer)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>DRAIN-SCORE-SLICE
        (patron:string pool-id:string score-id:string accounts:[string])
        (compose-capability (P|TS))
    )
    (defcap AQP|C>FINALIZE-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-ORTO-BENEFICIARY
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        (compose-capability (P|TS))
    )
    (defcap FVT|C>CLEAR-POOL-SWEEP
        (patron:string pool-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>BACKFILL-SCORE-SLICE
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-TF-ANCHORS
        (patron:string beneficiary-id:string dptf-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-SEMI-FUNGIBLE-ANCHORS
        (patron:string beneficiary-id:string dpsf-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>SYNC-NON-FUNGIBLE-ANCHORS
        (patron:string beneficiary-id:string dpnf-id:string)
        (compose-capability (P|TS))
    )
    (defcap AQP|C>ABORT-VACATE
        (patron:string pool-id:string)
        (compose-capability (P|TS))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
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
    (defun URCi_IssueGenericEarningVault:object{IgnisCollectorV4.OutputCumulator}
        (owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        (let*
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
    (defun AQP-POOL|CC_VacateTrueFungible:string
        (patron:string executor:string pool-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateTrueFungible executor pool-id))
                (format "Successfully vacated the TrueFungible leg of Pool {}." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_VacateOrtoFungible:string
        (patron:string executor:string pool-id:string dpof-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateOrtoFungible patron executor pool-id dpof-id))
                (format "Successfully vacated OrtoFungible {} of Pool {}." [dpof-id pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_VacateSemiFungible:string
        (patron:string executor:string pool-id:string dpsf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateSemiFungible executor pool-id dpsf-id))
                (format "Successfully vacated SemiFungible {} of Pool {}." [dpsf-id pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_VacateNonFungible:string
        (patron:string executor:string pool-id:string dpnf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::XB_VacateNonFungible executor pool-id dpnf-id))
                (format "Successfully vacated NonFungible {} of Pool {}." [dpnf-id pool-id])
            )
        )
    )
    (defun AQP-DSA|C_DefineDelegationVault:string
        (patron:string executor:string fvt-id:string model-id:string unit-score:integer
         multiplet-family-id:string)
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
    (defun AQP-ANK|C_RevokeBoostClass:string
        (patron:string executor:string boost-class-id:string)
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
    (defun AQP-SCR|C_IssueLiquidityScore:string
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueLiquidityScore patron executor score-name precision lp-denominator mx-frozen mx-sleeping)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued Liquidity Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueTrueFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueTrueFungibleScore patron executor score-name precision mx-frozen)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued TrueFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueOrtoFungibleScore:string
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueOrtoFungibleScore patron executor score-name precision mx-sleeping mx-hibernated)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued OrtoFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueSemiFungibleScore:string
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueSemiFungibleScore patron executor score-name precision sft-equality)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued SemiFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_IssueNonFungibleScore:string
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-SCR::C_IssueNonFungibleScore patron executor score-name precision nft-score-model)
                    )
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (format "Successfully issued NonFungible Score {} for owner {}." [(at 0 (at "output" ico)) (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-SCR|C_RotateScoreOwnership:string (patron:string executor:string executee:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_RotateOwnership patron executor executee score-id))
                (format "Successfully rotated ownership for score {} to {}." [score-id (ref-I|OURONET::OI|UC_ShortAccount executee)])
            )
        )
    )
    (defun AQP-SCR|C_ControlScore:string (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-SCR::C_Control patron executor score-id new-can-upgrade new-can-change-owner)
                )
                (format "Successfully updated control flags for score {}." [score-id])
            )
        )
    )
    (defun AQP-SCR|C_CreateScoreBoostClassLink:string (patron:string executor:string score-id:string boost-class-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_CreateBoostClassLink patron executor score-id boost-class-id))
                (format "Successfully linked score {} to BoostClass {}." [score-id boost-class-id])
            )
        )
    )
    (defun AQP-SCR|C_CreateScoreBoostLink:string (patron:string executor:string score-id:string boost-score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_CreateBoostLink patron executor score-id boost-score-id))
                (format "Successfully linked score {} to boost score {}." [score-id boost-score-id])
            )
        )
    )
    (defun AQP-SCR|C_SetSingleShareWeight:string
        (patron:string executor:string score-id:string flag:bool)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_SetSingleShareWeight patron executor score-id flag))
                (format "Score {} now weighs a raw single share: {}." [score-id flag])
            )
        )
    )
    (defun AQP-SCR|C_EnableDebBoost:string (patron:string executor:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_EnableDebBoost patron executor score-id))
                (format "Successfully enabled DEB boost for score {}." [score-id])
            )
        )
    )
    (defun AQP-SCR|C_LockScoreDrift:string (patron:string executor:string score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-SCR::C_LockScoreDrift patron executor score-id))
                (format "Score {} is now permanently drift-locked." [score-id])
            )
        )
    )
    (defun AQP-SCR|A_MakeScoreCritical:string (executor:string score-id:string)
        (with-capability (AQP|A>MAKE-SCORE-CRITICAL executor score-id)
            (let
                (
                    (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-UVV::XE_UVV|LinkScore score-id)
                (format "Score {} is now CRITICAL -- the Unity Vesta Vault pays out against it, employed by pool {}. Executed by {}."
                    [score-id (ref-SCR::UR_SCR|ScoreAqpoolLink score-id)
                     (ref-I|OURONET::OI|UC_ShortAccount executor)])
            )
        )
    )
    (defun AQP-FVT|CC_RecomputeMemberCounts:string (patron:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::CC_RecomputeMemberCounts patron fvt-id))
                (format "FVT {} member counters recomputed from its membership." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_IssueScoreFromLatchedTemplate:[string]
        (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ico:object{IgnisCollectorV4.OutputCumulator}
                        (ref-FVT::C_IssueScoreFromLatchedTemplate patron executor fvt-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron ico)
                (at "output" ico)
            )
        )
    )
    (defun AQP-FVT|CC_LatchFarmTemplate:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::CC_LatchFarmTemplate patron executor fvt-id))
                (format "Farm {} is latched to the shape of its current member." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_ClearFarmTemplate:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::C_ClearFarmTemplate patron executor fvt-id))
                (format "Farm {} template cleared; it is unlatched." [fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RegisterScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-RPS:module{AcquisitionRewardPerShareV17} RPS)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AdmitScoreEntity patron executor fvt-id score-entity-id))
                (format "Score {} admitted to farm {}." [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|C_RejectScoreEntity:string
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_WithdrawScoreEntity patron executor fvt-id score-entity-id))
                (format "Your registration of score {} with farm {} is withdrawn; you may register it again, here or elsewhere."
                    [score-entity-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CC_LatchStreamEligible:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-FVT::CC_LatchStreamEligible patron executor fvt-id))
                (format "FVT {} is now stream-eligible; its membership is permanently drift-locked." [fvt-id])
            )
        )
    )
    (defun AQP-SCR|C_IssueTriplet:string
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_EnablePoolStake patron executor pool-id)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully enabled staking on Pool {}." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CC_StakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        (with-capability (AQP|C>STAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount true)
                )
                (ref-DSA::UEV_PoolAdmission pool-id)
                (UC_FormatStakeTrueFungibleResult pool-id executor executee dptf-id amount)
            )
        )
    )
    (defun AQP-POOL|CC_UnstakeTrueFungible:string
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal)
        (with-capability (AQP|C>UNSTAKE-TRUE-FUNGIBLE patron pool-id executor executee dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability
                (AQP|C>STAKE-SPECIAL-CUSTODIAL patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability
            (AQP|C>RELEASE-SPECIAL-CUSTODIAL patron pool-id executee dpof-id nonce)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability
            (AQP|C>REASSIGN-ORTO-BENEFICIARY
                patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability
            (AQP|C>REASSIGN-COLLECTABLE-BENEFICIARY
                patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability
            (AQP|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                patron owner pool-id dptf-id amount current-beneficiary new-beneficiary)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>STAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_OrtoFungibleStakeFlow
                            patron executor executee pool-id dpof-id nonces nonce-amounts true
                        )
                    )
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
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (nonce-count:integer (length nonces))
                (nonce-amounts:[decimal] (ref-DPOF::UR_NoncesSupplies dpof-id nonces))
            )
            (with-capability (AQP|C>UNSTAKE-ORTO-FUNGIBLE patron pool-id executor executee dpof-id nonces nonce-amounts)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id true nonces nonce-amounts true
                        )
                    )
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
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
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
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                        (ref-DSA:module{DsaV10} AQP-DSA)
                    )
                    (ref-IGNIS::XE_CollectIgnis patron
                        (ref-FVT::CC_CollectableStakeFlow
                            patron executor executee pool-id collectable-id false nonces nonce-amounts true
                        )
                    )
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
                        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
    (defun AQP-POOL|C_AbortVacate:string
        (patron:string executor:string pool-id:string)
        (with-capability (AQP|C>ABORT-VACATE patron pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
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
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron (ref-VCT::CC_FullVacate patron executor pool-id))
                (format "Successfully full-vacated Pool {} (all asset types)." [pool-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BatchVacateTrueFungible:string
        (patron:string pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::CCp_BatchVacateTrueFungible pool-id dptf-id owner-ids beneficiary-ids amounts))
                (format "Batch-vacated {} TF leg(s) on Pool {} (asset {})." [(length owner-ids) pool-id dptf-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainTrueFungible:string
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainTrueFungible pool-id dptf-id owner-ids beneficiary-ids amounts))
                (format "Fast-drained {} TF leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id dptf-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainOrtoFungible:string
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainOrtoFungible gasless pool-id dpof-id owner-ids beneficiary-ids nonces-array))
                (format "Fast-drained {} OF leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id dpof-id])
            )
        )
    )
    (defun AQP-POOL|AAp_BatchDrainCollectable:string
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-VCT::CCp_BatchDrainCollectable pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
                (format "Fast-drained {} collectable leg(s) on Pool {} (asset {}) — scores untouched, awaiting finalize. [gasless admin]"
                    [(length owner-ids) pool-id collectable-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BatchVacateOrtoFungible:string
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::CCp_BatchVacateOrtoFungible patron pool-id dpof-id owner-ids beneficiary-ids nonces-array))
                (format "Batch-vacated {} OF leg(s) on Pool {} (asset {})." [(length owner-ids) pool-id dpof-id])
            )
        )
    )
    (defun AQP-POOL|CCp_BatchVacateCollectables:string
        (patron:string pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-VCT:module{AcquisitionVacateV13} AQP-VCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-VCT::CCp_BatchVacateCollectables pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
                (format "Batch-vacated {} collectable leg(s) on Pool {} (asset {}, son {})."
                    [(length owner-ids) pool-id collectable-id son])
            )
        )
    )
    (defun AQP-POOL|CC_UpdateScoreMultipliers:string
        (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (with-capability
            (AQP|C>UPDATE-SCORE-MULTIPLIERS patron executor score-id mx-frozen mx-sleeping mx-hibernated)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (AQP|C>DRAIN-SCORE-SLICE patron pool-id score-id accounts)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (AQP|C>FINALIZE-SCORE-REVOKE patron executor pool-id score-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (FVT|C>CLEAR-POOL-SWEEP patron pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (AQP|C>BACKFILL-SCORE-SLICE patron pool-id score-id beneficiaries)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
        (with-capability (AQP|C>SYNC-TF-ANCHORS patron executee dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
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
    (defun AQP-POOL|C_SyncSemiFungibleAnchors:string
        (patron:string executee:string dpsf-id:string)
        (with-capability (AQP|C>SYNC-SEMI-FUNGIBLE-ANCHORS patron executee dpsf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_SyncCollectableAnchors patron executee dpsf-id true)
                )
                (format "Successfully synced SemiFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dpsf-id]
                )
            )
        )
    )
    (defun AQP-POOL|C_SyncNonFungibleAnchors:string
        (patron:string executee:string dpnf-id:string)
        (with-capability (AQP|C>SYNC-NON-FUNGIBLE-ANCHORS patron executee dpnf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-AQP::C_SyncCollectableAnchors patron executee dpnf-id false)
                )
                (format "Successfully synced NonFungible anchors for beneficiary {} on {}."
                    [(UC_ShortAccount executee) dpnf-id]
                )
            )
        )
    )
    (defun AQP-FVT|C_Issue:string
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::C_AddRewardLink patron executor fvt-id reward-dptf-ids segmentation multiplet-family-id dominance-split)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let*
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (score-name:string (concat [vault-name "Score"]))
                    (pool-name:string (concat [vault-name "Pool"]))
                    (fvt-name:string (concat [vault-name "Vault"]))
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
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
                            (ref-FVT::C_AddScoreEntity
                                patron executor fvt-id GV|SCORE_ENTITY_SCORE score-id)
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
    (defun AQP-FVT|CC_InjectStream:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_InjectStream patron executor fvt-id reward-dptf-id amount duration)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully streamed {} {} into FVT {} over {}s." [amount reward-dptf-id fvt-id duration])
            )
        )
    )
    (defun AQP-FVT|CC_InjectCurrent:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_Inject patron executor fvt-id reward-dptf-id amount)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Successfully FRESH-injected {} {} into FVT {}." [amount reward-dptf-id fvt-id])
            )
        )
    )
    (defun AQP-FVT|CCp_FvtFixSlice:string
        (patron:string fvt-id:string reward-dptf-id:string users:[string])
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                )
                (let
                    (
                        (r:string (ref-FVT::CCp_FvtFixSlice patron fvt-id reward-dptf-id users))
                    )
                    (ref-TS01-A::XB_DynamicFuelSTOA)
                    r
                )
            )
        )
    )
    (defun AQP-FVT|CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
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
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                )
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
        (with-capability (P|TS)
            (let
                (
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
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
    (defun AQP-FVT|CC_UnstaleMyScores:string
        (patron:string executor:string fvt-ids:[string])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_UnstaleMyScores patron executor fvt-ids)
                )
                (ref-TS01-A::XB_DynamicFuelSTOA)
                (format "Refreshed your stale scores across {} FVT(s)." [(length fvt-ids)])
            )
        )
    )
    (defun AQP-FVT|CC_Collect:string
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TS01-A:module{TalosStageOne_AdminV2} TS01-A)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    (bal-before:decimal (ref-DPTF::UR_AccountSupply reward-dptf-id executor))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_Collect patron executor fvt-id score-entity-type score-entity-id reward-dptf-id)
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
    (defun AQP-EVCT|CCp_EvictMultiRewards:string
        (patron:string executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CCp_EvictMultiRewards patron executor fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (format "Evicted {} reward leg(s) on FVT {} to their beneficiaries."
                    [(length beneficiaries) fvt-id])
            )
        )
    )
    (defun AQP-EVCT|AAp_EvictMultiRewards:string
        (executor:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::CCp_EvictMultiRewards gasless executor fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (format "Evicted {} reward leg(s) on FVT {} to their beneficiaries. [gasless admin]"
                    [(length beneficiaries) fvt-id])
            )
        )
    )
    (defun AQP-EVCT|CC_EvictSingleReward:string
        (patron:string executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CC_EvictSingleReward patron executor fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (format "Evicted {} on FVT {} to {}." [reward-dptf-id fvt-id beneficiary])
            )
        )
    )
    (defun AQP-EVCT|AA_EvictSingleReward:string
        (executor:string fvt-id:string beneficiary:string
         score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                    (gasless:string (ref-DALOS-G::GOV|DALOS|SC_NAME))
                )
                (ref-IGNIS::XE_CollectIgnis gasless
                    (ref-EVCT::CC_EvictSingleReward gasless executor fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (format "Evicted {} on FVT {} to {}. [gasless admin]"
                    [reward-dptf-id fvt-id beneficiary])
            )
        )
    )
    (defun AQP-EVCT|CC_FullEvictRewards:string (patron:string executor:string fvt-id:string)
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-EVCT::CC_FullEvictRewards patron executor fvt-id))
                (format "Evicted every outstanding reward leg on FVT {} to its beneficiaries." [fvt-id])
            )
        )
    )
    (defun AQP-EVCT|AA_FullEvictRewards:string (executor:string fvt-id:string)
        (with-capability (P|ADMINISTRATIVE-SUMMONER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-DALOS-G:module{OuronetDalosV4} DALOS)
                    (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_AdmitAgency patron executor fvt-id score-entity-id fee-per-mille))
                (ref-DSA::UEV_DelegationPoolStamped pool-id fvt-id)
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_CollectableStakeFlow
                        patron executor executor pool-id collectable-id true
                        stake-nonces stake-amounts true))
                (ref-DSA::UEV_OpenGate fvt-id score-entity-id)
                (format "Agency opened on FVT {} for score-entity {} (fee {} per-mille)." [fvt-id score-entity-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|CC_IssueAgency:string
        (patron:string executor:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
        (with-capability (P|TS)
            (let*
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (model-id:string (ref-DSA::UR_DSA-TMP|ModelId fvt-id))
                    (collectable-id:string (ref-SCR::URC_ModelCollectableId model-id))
                    (aqp-class:integer (ref-SCR::URC_ModelScoreClass model-id))
                    (pool-name:string (+ agency-name "Pool"))
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (enforce (not (ref-DSA::URC_DsaOperatorHasAgency fvt-id executor))
                    "This account already has an agency on this vault. Reopen it instead of opening a second.")
                (ref-AQP::XE_IssueDelegationPool executor pool-id collectable-id aqp-class fvt-id
                    (ref-DSA::URC_DsaOpenGate fvt-id))
                (let*
                    (
                        (member-ids:[string] (ref-SCR::URC_ModelMemberScoreIds model-id agency-name))
                        (entity-id:string (ref-SCR::URC_ModelEntityId model-id agency-name))
                    )
                    (AQP-SCR|C_IssueScoreFromModel patron executor model-id agency-name)
                    (map (lambda (sid:string) (AQP-POOL|C_AddScore patron executor pool-id sid))
                         member-ids)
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
        (with-capability (P|TS)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (pool-id:string (ref-DSA::UR_DSA-OPA|PoolId fvt-id executor))
                    (collectable-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
                )
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-DSA::C_ReopenAgency patron executor fvt-id score-entity-id
                        fee-per-mille display-name))
                (ref-IGNIS::XE_CollectIgnis patron
                    (ref-FVT::CC_CollectableStakeFlow
                        patron executor executor pool-id collectable-id true
                        stake-nonces stake-amounts true))
                (ref-DSA::UEV_OpenGate fvt-id score-entity-id)
                (format "Agency {} reopened on FVT {} (fee {} per-mille)." [score-entity-id fvt-id fee-per-mille])
            )
        )
    )
    (defun AQP-DSA|C_RecomputeCapture:string
        (patron:string fvt-id:string score-entity-id:string)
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
)


;; --- tables for 04_TS02-C3.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact =========
(module AQP-INFO GOV
    (defconst GOV|MD_INFO|AQP                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|INFO|AQP_ADMIN)))
    (defcap GOV|INFO|AQP_ADMIN ()                       (enforce-guard GOV|MD_INFO|AQP))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun INFO_AQP-ANK|IssueTrueFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dptf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dptf-amount:decimal)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a True-Fungible (DPTF) anchor for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueTrueFungibleAnchor."]
                [(format "Anchor '{}' issued on DPTF {}." [anchor-name dptf-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueTrueFungibleAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|IssueSemiFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dpsf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpsf-nonce:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a Semi-Fungible (DPSF) anchor for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueSemiFungibleAnchor."]
                [(format "Anchor '{}' issued on DPSF {} nonce {}." [anchor-name dpsf-id dpsf-nonce])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueSemiFungibleAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|IssueNonFungibleAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-trait-key:string dpnf-trait-value:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a Non-Fungible (DPNF) trait-anchor for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueNonFungibleAnchor."]
                [(format "Anchor '{}' issued on DPNF {} trait {}={}." [anchor-name dpnf-id dpnf-trait-key dpnf-trait-value])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueNonFungibleAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|IssueNonFungibleSetAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-name:string dpnf-id:string acnoi:bool boost-class-name-or-id:string anchor-precision:integer anchor-promile:decimal dpnf-nonce-class:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Issue a Non-Fungible (DPNF) set-anchor (by nonce-class) for pool boosting."
                 (if acnoi "Creates a new BoostClass inline (2x STOA)." "Links to an existing BoostClass (1x STOA).")
                 "Executes via TS02-C3.AQP-ANK|C_IssueNonFungibleSetAnchor."]
                [(format "Anchor '{}' issued on DPNF {} nonce-class {}." [anchor-name dpnf-id dpnf-nonce-class])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_IssueAnchor "AQP-ANK|C_IssueNonFungibleSetAnchor" [])))
                (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-ANK::URCi_IssueAnchorStoa acnoi))
                []
            )
        )
    )
    (defun INFO_AQP-ANK|RevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Revoke an anchor and update its BoostClass bookkeeping."
                 "Executes via TS02-C3.AQP-ANK|C_RevokeAnchor."]
                [(format "Anchor {} revoked." [anchor-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_RevokeAnchor)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_AQP-ANK|RevokeBoostClass:object{OuronetInfoV4.ClientInfo}
        (patron:string boost-class-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Revoke an empty BoostClass."
                 "Executes via TS02-C3.AQP-ANK|C_RevokeBoostClass."]
                [(format "BoostClass {} revoked." [boost-class-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-ANK::URCi_RevokeBoostClass)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                []
            )
        )
    )
    (defun INFO_AQP-SCR|IssueLiquidityScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-0 (Liquidity) score." "Executes via TS02-C3.AQP-SCR|C_IssueLiquidityScore."]
                    [(format "Liquidity score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueTrueFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer mx-frozen:decimal)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-1 (True-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueTrueFungibleScore."]
                    [(format "True-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueOrtoFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-2 (Orto-Fungible / special) score." "Executes via TS02-C3.AQP-SCR|C_IssueOrtoFungibleScore."]
                    [(format "Orto-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueSemiFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer sft-equality:bool)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-3 (Semi-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueSemiFungibleScore."]
                    [(format "Semi-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueNonFungibleScore:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string score-name:string precision:integer nft-score-model:integer)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a class-4 (Non-Fungible) score." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleScore."]
                    [(format "Non-Fungible score '{}' issued for {}." [score-name owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScore owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-SCR::URCi_IssueScoreStoa))
                    [])
            )
        ))
    (defun INFO_AQP-SCR|RotateScoreOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-owner-konto:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Transfer a score's owner-konto." "Executes via TS02-C3.AQP-SCR|C_RotateScoreOwnership."]
                    [(format "Score {} ownership moved to {}." [score-id new-owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_RotateOwnership score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|ControlScore:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set a score's can-upgrade / can-change-owner flags." "Executes via TS02-C3.AQP-SCR|C_ControlScore."]
                    [(format "Score {} control flags updated." [score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_Control score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|CreateScoreBoostClassLink:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string boost-class-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Link a score to a BoostClass (once)." "Executes via TS02-C3.AQP-SCR|C_CreateScoreBoostClassLink."]
                    [(format "Score {} linked to BoostClass {}." [score-id boost-class-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_CreateBoostClassLink score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|CreateScoreBoostLink:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string boost-score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Link a score to a boost-score (once)." "Executes via TS02-C3.AQP-SCR|C_CreateScoreBoostLink."]
                    [(format "Score {} boost-linked to {}." [score-id boost-score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_CreateBoostLink score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|SetSingleShareWeight:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string flag:bool)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: set whether an equity collection's raw share (nonce 1) carries weight."
                     "Requires the score to be EMPTY -- vacate the pool employing it first."
                     "Executes via TS02-C3.AQP-SCR|C_SetSingleShareWeight."]
                    [(format "Score {} now weighs a raw single share: {}." [score-id flag])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_SetSingleShareWeight score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|EnableDebBoost:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Enable deb-boost on a score (irreversible)." "Executes via TS02-C3.AQP-SCR|C_EnableDebBoost."]
                    [(format "Score {} deb-boost enabled." [score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_EnableDebBoost score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|LockScoreDrift:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Permanently mark a score drift-proof (irreversible)." "Executes via TS02-C3.AQP-SCR|C_LockScoreDrift."]
                    [(format "Score {} drift-locked: {} -> true. It then refuses deb-boost and any boost-class link, for good."
                        [score-id (ref-SCR::UR_SCR|ScoreDriftLocked score-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_LockScoreDrift score-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueTriplet:object{OuronetInfoV4.ClientInfo}
        (patron:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Bundle three scores into one triplet (T|bronze|silver|golden)." "Executes via TS02-C3.AQP-SCR|C_IssueTriplet."]
                    [(format "Triplet issued from {} / {} / {}." [bronze-score-id silver-score-id golden-score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueTriplet silver-score-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueSingleScoreModel:object{OuronetInfoV4.ClientInfo}
        (patron:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Define a SINGLE score-entity model." "Executes via TS02-C3.AQP-SCR|C_IssueSingleScoreModel."]
                    [(format "Single score model '{}' defined (class {})." [model-name score-class])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueSingleScoreModel" patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|CombineTripletScoreModel:object{OuronetInfoV4.ClientInfo}
        (patron:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Combine three SINGLE models into a TRIPLET model." "Executes via TS02-C3.AQP-SCR|C_CombineTripletScoreModel."]
                    [(format "Triplet score model '{}' combined." [model-name])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_CombineTripletModel patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueScoreFromModel:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string model-id:string agency-name:string)
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Issue a score/triplet entity conforming to a model." "Executes via TS02-C3.AQP-SCR|C_IssueScoreFromModel."]
                    [(format "Entity '{}' issued from model {} for {}." [agency-name model-id owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueSemiFungibleScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Write Semi-Fungible score definition rows (one per nonce)." "Executes via TS02-C3.AQP-SCR|C_IssueSemiFungibleScoreDefinition."]
                    [(format "Wrote {} SF score-definition rows on score {}." [(length nonces) score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueSemiFungibleScoreDefinition score-id nonces)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueNonFungibleScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Write Non-Fungible trait-score definition rows (one per trait)." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleScoreDefinition."]
                    [(format "Wrote {} NF trait-score rows on score {}." [(length trait-keys) score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueNonFungibleScoreDefinition score-id trait-keys)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-SCR|IssueNonFungibleSetScoreDefinition:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (let ((ref-SCR:module{AcquisitionScoresV16} AQP-SCORE))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Write Non-Fungible SET score definition rows (one per nonce-class)." "Executes via TS02-C3.AQP-SCR|C_IssueNonFungibleSetScoreDefinition."]
                    [(format "Wrote {} NF set score-definition rows on score {}." [(length dpnf-nonce-classes) score-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-SCR::URCi_IssueNonFungibleSetScoreDefinition score-id dpnf-nonce-classes)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-name:string asset-id:string aqp-class:integer)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a new staking pool over an asset." "Executes via TS02-C3.AQP-POOL|C_Issue."]
                    [(format "Pool '{}' created over asset {} (class {})." [pool-name asset-id aqp-class])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_Issue [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-AQP::URCi_IssueStoa))
                    [])
            )
        ))
    (defun INFO_AQP-POOL|AddScore:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Assign a score to the pool's first free slot." "Executes via TS02-C3.AQP-POOL|C_AddScore."]
                    [(format "Score {} added to pool {}." [score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_AddScore [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|RevokeScore:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Clear a score from its pool slot." "Executes via TS02-C3.AQP-POOL|C_RevokeScore."]
                    [(format "Score {} revoked from pool {}." [score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_RevokeScore [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|EnablePoolStake:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Re-enable new stakes on a pool." "Executes via TS02-C3.AQP-POOL|C_EnablePoolStake."]
                    [(format "Pool {} staking enabled." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_SetPoolStake [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|DisablePoolStake:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Pause new stakes on a pool." "Executes via TS02-C3.AQP-POOL|C_DisablePoolStake."]
                    [(format "Pool {} staking disabled." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_SetPoolStake [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|SyncTrueFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dptf-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's True-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|C_SyncTrueFungibleAnchors."]
                    [(format "TF anchors synced for {} on DPTF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dptf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncTrueFungibleAnchorsFull beneficiary-id dptf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|SyncSemiFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpsf-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's Semi-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|C_SyncSemiFungibleAnchors."]
                    [(format "SF anchors synced for {} on DPSF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpsf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncCollectableAnchorsFull beneficiary-id dpsf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|SyncNonFungibleAnchors:object{OuronetInfoV4.ClientInfo}
        (patron:string beneficiary-id:string dpnf-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Repair a beneficiary's Non-Fungible anchor slots after a stake."
                     "Full IGNIS shown: gas + per-anchor repair + sync-count stamp (reconstructed byte-for-byte)."
                     "Executes via TS02-C3.AQP-POOL|C_SyncNonFungibleAnchors."]
                    [(format "NF anchors synced for {} on DPNF {}." [(ref-I|OURONET::OI|UC_ShortAccount beneficiary-id) dpnf-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-AQP::URCi_SyncCollectableAnchorsFull beneficiary-id dpnf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|StakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake a True-Fungible amount into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-POOL|CC_StakeTrueFungible."]
                [(format "Staked {} of {} into pool {} for {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_TrueFungibleStakeFlow pool-id owner-id beneficiary-id dptf-id amount true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-POOL|UnstakeTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake a True-Fungible amount from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeTrueFungible."]
                [(format "Unstaked {} of {} from pool {} for {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_TrueFungibleStakeFlow pool-id owner-id beneficiary-id dptf-id amount false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-POOL|StakeOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake whole Orto-Fungible nonces into the pool for a beneficiary."
                 "Executes via TS02-C3.AQP-POOL|CC_StakeOrtoFungible."]
                [(format "Staked {} nonces of {} into pool {} for {}." [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|UnstakeOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake whole Orto-Fungible nonces from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeOrtoFungible."]
                [(format "Unstaked {} nonces of {} from pool {} for {}." [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|StakeSpecialCustodial:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Stake sleeping (Z|) LP nonces under POOL CUSTODY — held until the lock matures."
                 "Scores and rewards still accrue to the beneficiary; release is permissionless once matured."
                 "Executes via TS02-C3.AQP-POOL|CCp_StakeSpecialCustodial."]
                [(format "Staked {} sleeping nonce(s) of {} into pool {} under custody for {}."
                    [(length nonces) dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_OrtoFungibleStakeFlow pool-id owner-id beneficiary-id dpof-id nonces true))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|ReleaseSpecialCustodial:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Release a MATURED custodial sleeping position — dissolve the batch, send the native asset to the staker."
                     "Permissionless once the lock has matured; refused before."
                     "Executes via TS02-C3.AQP-POOL|CCp_ReleaseSpecialCustodial."]
                    [(format "Released nonce {} of {} from pool {} to {}." [nonce dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReleaseSpecialCustodial pool-id beneficiary-id dpof-id nonce))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        ))
    (defun INFO_AQP-POOL|ReassignOrtoStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dpof-id:string nonce:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked sleeping position — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-POOL|CC_ReassignOrtoStakeBeneficiary."]
                    [(format "Nonce {} of {} in pool {} now earns for {} instead of {}." [nonce dpof-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignOrtoStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dpof-id nonce))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        ))
    (defun INFO_AQP-POOL|ReassignCollectableStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string collectable-id:string son:bool nonce:integer nonce-amount:integer)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked NFT/SFT — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-POOL|CC_ReassignCollectableStakeBeneficiary."]
                    [(format "Nonce {} of {} in pool {} now earns for {} instead of {}." [nonce collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignCollectableStakeBeneficiary pool-id owner current-beneficiary new-beneficiary collectable-id son nonce nonce-amount))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [nonce])
            )
        ))
    (defun INFO_AQP-POOL|ReassignTrueFungibleStakeBeneficiary:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner:string current-beneficiary:string
         new-beneficiary:string dptf-id:string amount:decimal)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Redirect who earns from an already-staked true-fungible position — the owner and the position are unchanged."
                     "Requires the OWNER's signature — they decide who earns, as they did at the original stake."
                     "Executes via TS02-C3.AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary."]
                    [(format "{} of {} in pool {} now earns for {} instead of {}." [amount dptf-id pool-id (ref-I|OURONET::OI|UC_ShortAccount new-beneficiary) (ref-I|OURONET::OI|UC_ShortAccount current-beneficiary)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-FVT::URCi_ReassignTrueFungibleStakeBeneficiary pool-id owner current-beneficiary new-beneficiary dptf-id amount))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [amount])
            )
        ))
    (defun INFO_AQP-POOL|StakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stake Semi-Fungible collectable nonces (DPSF) into the pool for a beneficiary."
                     "Executes via TS02-C3.AQP-POOL|CC_StakeSemiFungibleCollectable."]
                    [(format "Staked {} DPSF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces
                            (ref-DPDC::UR_AccountNoncesSupplies owner-id collectable-id true nonces) true))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length nonces)])
            )
        ))
    (defun INFO_AQP-POOL|UnstakeSemiFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake Semi-Fungible collectable nonces (DPSF) from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeSemiFungibleCollectable."]
                [(format "Unstaked {} DPSF nonces of {} from pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id true nonces nonce-amounts false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|StakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer])
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stake Non-Fungible collectable nonces (DPNF) into the pool for a beneficiary."
                     "Executes via TS02-C3.AQP-POOL|CC_StakeNonFungibleCollectable."]
                    [(format "Staked {} DPNF nonces of {} into pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces
                            (ref-DPDC::UR_AccountNoncesSupplies owner-id collectable-id false nonces) true))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length nonces)])
            )
        ))
    (defun INFO_AQP-POOL|UnstakeNonFungibleCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string owner-id:string beneficiary-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Unstake Non-Fungible collectable nonces (DPNF) from the pool."
                 "Executes via TS02-C3.AQP-POOL|CC_UnstakeNonFungibleCollectable."]
                [(format "Unstaked {} DPNF nonces of {} from pool {} for {}." [(length nonces) collectable-id pool-id (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id)])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_CollectableStakeFlow pool-id owner-id beneficiary-id collectable-id false nonces nonce-amounts false))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length nonces)])
        )
    )
    (defun INFO_AQP-POOL|BatchVacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one DPTF asset's owner-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateTrueFungible."]
                    [(format "Batch-vacated {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateTrueFungible pool-id dptf-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchVacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one DPOF asset's owner nonce-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateOrtoFungible."]
                    [(format "Batch-vacated {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateOrtoFungible pool-id dpof-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchVacateCollectables:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-vacate one collectable collection's owner nonce-legs out of the pool."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchVacateCollectables."]
                    [(format "Batch-vacated {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchVacateCollectables pool-id collectable-id son legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchDrainTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateTfLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one DPTF asset's owner-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainTrueFungible."]
                    [(format "Batch-drained {} legs of {} from pool {}." [(length legs) dptf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainTrueFungible pool-id dptf-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchDrainOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one DPOF asset's owner nonce-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainOrtoFungible."]
                    [(format "Batch-drained {} nonce-legs of {} from pool {}." [(length legs) dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainOrtoFungible pool-id dpof-id legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BatchDrainCollectable:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV10.VCT|VacateNonceLeg}])
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Batch-drain one collectable collection's owner nonce-legs out of the pool (score-free)."
                     "Executes via TS02-C3.AQP-POOL|CCp_BatchDrainCollectable."]
                    [(format "Batch-drained {} nonce-legs of {} (son={}) from pool {}." [(length legs) collectable-id son pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_BatchDrainCollectable pool-id collectable-id son legs))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateTrueFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate every TrueFungible lane of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateTrueFungible."]
                    [(format "Vacated the TrueFungible side of Pool {}." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateTrueFungible pool-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateOrtoFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpof-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate ONE OrtoFungible satellite of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateOrtoFungible."]
                    [(format "Vacated OrtoFungible {} of Pool {}." [dpof-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateOrtoFungible pool-id dpof-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateSemiFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpsf-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate ONE semi-fungible collection of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateSemiFungible."]
                    [(format "Vacated SemiFungible {} of Pool {}." [dpsf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateSemiFungible pool-id dpsf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|VacateNonFungible:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string dpnf-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Vacate ONE non-fungible collection of a pool, for all owners."
                     "Executes via TS02-C3.AQP-POOL|CC_VacateNonFungible."]
                    [(format "Vacated NonFungible {} of Pool {}." [dpnf-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_VacateNonFungible pool-id dpnf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|FullVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string
         tf-lanes:[object{AcquisitionSchemasV10.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV10.VCT|VacateNonceLane}]
         coll-son:bool)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Fully vacate a pool in a single transaction (all assets, all owners)."
                     "Executes via TS02-C3.AQP-POOL|CC_FullVacate."]
                    [(format "Fully vacated pool {} ({} TF + {} OF + {} collectable lanes)."
                        [pool-id (length tf-lanes) (length of-lanes) (length coll-lanes)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-VCT::URCi_FullVacate pool-id tf-lanes of-lanes coll-lanes coll-son))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|FinalizeVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-VCT:module{AcquisitionVacateV13} AQP-VCT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Finalize a vacate — nuke employed scores, unfreeze FVTs, re-enable stake."
                     "Executes via TS02-C3.AQP-POOL|C_FinalizeVacate."]
                    [(format "Finalized vacate on pool {}." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-VCT::URCi_FinalizeVacate)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|AbortVacate:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Abort an in-progress vacate (clear the in-progress flag; stake stays disabled)."
                 "Costs you nothing."
                 "Executes via TS02-C3.AQP-POOL|C_AbortVacate."]
                [(format "Aborted vacate on pool {}." [pool-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-POOL|UpdateScoreMultipliers:object{OuronetInfoV4.ClientInfo}
        (patron:string score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Re-set a score's frozen, sleeping and hibernating multipliers."
                     "Refused while any frozen or sleeping position exists on the score."
                     "Executes via TS02-C3.AQP-POOL|CC_UpdateScoreMultipliers."]
                    [(format "Score {} multipliers set to frozen={} sleeping={} hibernated={}."
                        [score-id mx-frozen mx-sleeping mx-hibernated])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_UpdateScoreMultipliers [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|BackfillScoreSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Re-rate one slice of holders after a score was added to a pool."
                     "Order-independent and replay-safe — fire slices in parallel; a converged holder is a no-op."
                     "Executes via TS02-C3.AQP-POOL|CCp_BackfillScoreSlice."]
                    [(format "Re-rated {} holder(s) on score {} of pool {}." [(length beneficiaries) score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-AQP::URCi_BackfillScoreSlice beneficiaries [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length beneficiaries)])
            )
        ))
    (defun INFO_AQP-POOL|BeginScoreRevoke:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string slot-index:integer)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Begin revoking a score from a pool (phase 1/3 — vacate the slot, freeze the pool)."
                     "Then drain with Cp_DrainScoreSlice, and finish with CC_FinalizeScoreRevoke."
                     "Executes via TS02-C3.AQP-POOL|C_BeginScoreRevoke."]
                    [(format "Score {} vacated from slot {} of pool {}; pool frozen pending drain." [score-id slot-index pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_BeginScoreRevoke [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-POOL|DrainScoreSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string accounts:[string])
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Drain one slice of holders' bases for a score being revoked (phase 2/3)."
                     "Order-independent and replay-safe — fire slices in parallel."
                     "Executes via TS02-C3.AQP-POOL|Cp_DrainScoreSlice."]
                    [(format "Drained {} holder(s) of score {} on pool {}." [(length accounts) score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-AQP::URCi_DrainScoreSlice accounts [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [(length accounts)])
            )
        ))
    (defun INFO_AQP-POOL|FinalizeScoreRevoke:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string score-id:string)
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Finish revoking a score from a pool (phase 3/3 — cut the link, release the freeze)."
                     "Refused while any holder still carries a base for the score."
                     "Executes via TS02-C3.AQP-POOL|CC_FinalizeScoreRevoke."]
                    [(format "Score {} unlinked from pool {}." [score-id pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-AQP::URCi_FinalizeScoreRevoke [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|Issue:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Create a Farm / Vault / Treasury." "Executes via TS02-C3.AQP-FVT|C_Issue."]
                    [(format "FVT '{}' created (class {}) for {}." [fvt-name fvt-class owner-konto])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_Issue owner-konto [])))
                    (ref-I|OURONET::OI|UDC_DynamicStoaCost patron (ref-FVT::URCi_IssueStoa))
                    [])
            )
        ))
    (defun INFO_AQP-FVT|RotateOwnership:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string new-owner-konto:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Transfer an FVT's owner-konto." "Executes via TS02-C3.AQP-FVT|C_RotateOwnership."]
                [(format "FVT {} ownership moved to {}." [fvt-id new-owner-konto])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RotateOwnership fvt-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|Control:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set an FVT's can-upgrade / can-change-owner flags." "Executes via TS02-C3.AQP-FVT|C_Control."]
                [(format "FVT {} control flags updated." [fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_Control fvt-id)))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetCommonDenominator:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string common-denominator:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set a farm's common-denominator (before any links)." "Executes via TS02-C3.AQP-FVT|C_SetCommonDenominator."]
                [(format "FVT {} common-denominator set to {}." [fvt-id common-denominator])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetCommonDenominator fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetMosaic:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string mosaic:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Toggle a farm's mosaic membership policy." "Executes via TS02-C3.AQP-FVT|C_SetMosaic."]
                [(format "FVT {} mosaic set to {}." [fvt-id mosaic])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetMosaic fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|RecomputeMemberCounts:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Recompute a farm's enabled/disabled member counters from its membership."
                     "Executes via TS02-C3.AQP-FVT|CC_RecomputeMemberCounts. Permissionless."]
                    [(format "FVT {} counters: {} enabled / {} disabled, {} links -- coherent: {}."
                        [fvt-id (ref-RPS::URC_FvtEnabledMemberCount fvt-id)
                         (at "disabled-count" (ref-RPS::UR_FVT-MC|Counts fvt-id))
                         (ref-RPS::UR_FVT|MemberLinkCount fvt-id)
                         (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RecomputeMemberCounts fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|LatchFarmTemplate:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Pin a farm's score template from its ONE enabled member."
                     "From here the farm admits, and re-enables, only scores of that shape. The ASSET is NOT pinned -- every member stakes a different LP."
                     "Reversible only via C_ClearFarmTemplate, which needs every member disabled first."]
                    [(format "Farm {}: latched={} enabled-members={}. Template would be taken from the single enabled member."
                        [fvt-id (ref-RPS::URC_FvtIzLatched fvt-id) (ref-RPS::URC_FvtEnabledMemberCount fvt-id)])
                     (if (ref-RPS::URC_FvtIzLatched fvt-id)
                         "Already latched -- clear the template first, which needs every member disabled."
                         (let
                             (
                                 (m:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                             )
                             (if (!= (length m) 1)
                                 "Latching takes the template from the farm's ONE enabled member: add exactly one first."
                                 (if (at "boosted"
                                         (ref-RPS::URC_ScoreEntityTemplateFields
                                             (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id (at 0 m)) (at 0 m)))
                                     "WARNING: this exemplar carries a BOOST CLASS, so the farm will admit only BOOSTED scores. A pool operator cannot issue one -- C_IssueLiquidityScore has no boost parameter, and the link is made against a boost class somebody else owns. Latch on an unboosted exemplar if this farm is meant to take other people's pools."
                                     "This exemplar is unboosted, so any operator holding a matching LP score can register with this farm."))))]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_LatchFarmTemplate fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|ClearFarmTemplate:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Return a farm to unlatched, so a different exemplar can be pinned."
                     "Requires EVERY member disabled: clearing under live members would leave them admitted against a template that no longer exists."]
                    [(format "Farm {}: latched={} exemplar={} enabled-members={} (must be 0 to clear)."
                        [fvt-id (ref-RPS::URC_FvtIzLatched fvt-id) (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id)
                         (ref-RPS::URC_FvtEnabledMemberCount fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ClearFarmTemplate fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|RegisterScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (let
                    (
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                    )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Offer a score you OWN to a FARM."
                     "If you ARE the farm owner it is admitted in this same transaction; otherwise it becomes a PENDING registration the owner accepts with C_AdmitScoreEntity."
                     "Every admission gate runs HERE either way, so a pending row is already known to be admissible."]
                    [(format "Farm {} (latched={}): registering {} as {} -> {}."
                        [fvt-id (ref-RPS::URC_FvtIzLatched fvt-id) score-entity-id sa
                         (if (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                             "ADMITTED IMMEDIATELY (you own this farm)"
                             "PENDING the farm owner's admission")])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RegisterScoreEntity fvt-id executor [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
                )
            )
        ))
    (defun INFO_AQP-FVT|AdmitScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: As the FARM OWNER, accept a standing registration."
                     "The gates re-run: between register and admit the score can have been linked elsewhere, or the farm re-latched."]
                    [(format "Farm {}: admitting {} registered by {}."
                        [fvt-id score-entity-id (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AdmitScoreEntity fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|RejectScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (let
                    (
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                        (sr:string (ref-I|OURONET::OI|UC_ShortAccount
                                       (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id)))
                    )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: As the FARM OWNER, decline a standing registration and drop the pending row."
                     "NO admission gate runs: a rejection clears a row that grants nothing, and a registration that has since STOPPED qualifying is exactly the one most worth clearing."
                     "This is not a ban -- there is no deny-list, and the registrant may apply again at their own cost."]
                    [(format "Farm {}: declining {} (registered by {}); pending={}. Declined by {}."
                        [fvt-id score-entity-id sr
                         (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id) sa])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_RejectScoreEntity fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
                )
            )
        ))
    (defun INFO_AQP-FVT|WithdrawScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (let
                    (
                        (sa:string (ref-I|OURONET::OI|UC_ShortAccount executor))
                        (sr:string (ref-I|OURONET::OI|UC_ShortAccount
                                       (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id)))
                    )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: As the REGISTRANT, withdraw your own standing registration."
                     "Without this a registration could only be cleared by a farm owner who may never answer -- and the row keeps the pair blocked, so you could not re-register the same score on the same farm."
                     "Only the account that REGISTERED the score may withdraw it, even if the score has since changed hands."]
                    [(format "Farm {}: withdrawing {} offered by {}; pending={}, you are {} -- {}."
                        [fvt-id score-entity-id sr
                         (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id) sa
                         (if (= executor (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                             "the registrant, so this will be accepted"
                             "NOT the registrant, so this will be refused")])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_WithdrawScoreEntity fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
                )
            )
        ))
    (defun INFO_AQP-FVT|SetSplitMode:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string split-mode:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set a farm's reward-split mode (SPLIT|STAKED participation | SPLIT|TVL pool-size)." "Executes via TS02-C3.AQP-FVT|C_SetSplitMode."]
                    [(format "Farm {} reward-split mode: {} -> {}." [fvt-id (ref-RPS::UR_FVT|SplitMode fvt-id) split-mode])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetSplitMode fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|SetMinInjectAmount:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV17} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set the per-injection floor on one reward lane (future injections only)." "Executes via TS02-C3.AQP-FVT|C_SetMinInjectAmount."]
                    [(format "Lane {} on FVT {} minimum inject: {} -> {}."
                        [reward-dptf-id fvt-id (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id reward-dptf-id) min-inject-amount])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleRewardLink fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|LatchStreamEligible:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Permanently latch an FVT as eligible for time-streamed injects (irreversible)." "Executes via TS02-C3.AQP-FVT|CC_LatchStreamEligible."]
                    [(format "FVT {} stream-eligible: {} -> true. Afterwards it admits only drift-locked members."
                        [fvt-id (ref-FVT::UR_FVT|StreamEligible fvt-id)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_LatchStreamEligible fvt-id [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|AddScoreEntity:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Register a score (type 1) or triplet (type 3) on an FVT." "Executes via TS02-C3.AQP-FVT|C_AddScoreEntity."]
                [(format "Score-entity {} (type {}) registered on FVT {}." [score-entity-id score-entity-type fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AddScoreEntity fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ToggleScoreEntityLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Enable/disable a ScoreEntityLink on an FVT." "Executes via TS02-C3.AQP-FVT|C_ToggleScoreEntityLink."]
                [(format "FVT {} score-entity {} enabled={}." [fvt-id score-entity-id enabled])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleScoreEntityLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|IssueMultipletFamily:object{OuronetInfoV4.ClientInfo}
        (patron:string token-0-id:string token-1-id:string token-2-id:string ats-0-1-id:string ats-1-2-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Issue a chain-wide MultipletFamily reward ladder." "Executes via TS02-C3.AQP-FVT|C_IssueMultipletFamily."]
                    [(format "MultipletFamily issued: {} -> {} -> {}." [token-0-id token-1-id token-2-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_IssueMultipletFamily patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|IssueGenericEarningVault:object{OuronetInfoV4.ClientInfo}
        (patron:string owner-konto:string vault-name:string stake-dptf-id:string reward-dptf-id:string)
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Stand up a complete earning Vault in one transaction -- score, pool, pool-score link, FVT entity, score admission and reward link."
                     "Executes via TS02-C3.AQP-FVT|C_IssueGenericEarningVault."]
                    [(format "Vault {}: stake {} to earn {}. Creates {}Score, {}Pool, {}Vault."
                        [vault-name stake-dptf-id reward-dptf-id vault-name vault-name vault-name])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-TS02-C3::URCi_IssueGenericEarningVault owner-konto vault-name stake-dptf-id reward-dptf-id)))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|AddRewardLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-ids:[string] segmentation:bool
         multiplet-family-id:string dominance-split:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Register a reward DPTF on an FVT." "Executes via TS02-C3.AQP-FVT|C_AddRewardLink."]
                [(if dominance-split
                    (format "DOMINANCE-SPLIT reward lane {} on FVT {} (below={} above={})."
                        [(at 0 reward-dptf-ids) fvt-id (at 1 reward-dptf-ids) (at 2 reward-dptf-ids)])
                    (format "Reward {} linked on FVT {} (family {})."
                        [(at 0 reward-dptf-ids) fvt-id multiplet-family-id])
                )]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_AddRewardLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ToggleRewardLink:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Toggle a reward link's enabled flag." "Executes via TS02-C3.AQP-FVT|C_ToggleRewardLink."]
                [(format "FVT {} reward {} enabled={}." [fvt-id reward-dptf-id enabled])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_ToggleRewardLink fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SetQualitySplit:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set a MULTIPLET_BASE reward's quality-split mode + matrix." "Executes via TS02-C3.AQP-FVT|C_SetQualitySplit."]
                [(format "FVT {} reward {} quality-split mode={}." [fvt-id reward-dptf-id mode])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-RPSC::URCi_SetQualitySplit fvt-id [])))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|InjectStream:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Inject reward tokens as a linear time-stream over the given duration."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectStream."]
                [(format "Streaming {} of {} into FVT {} over {}s." [amount reward-dptf-id fvt-id duration])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_InjectStream" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Enforced-fresh single-tx inject (fixes all stale members first)."
                 "Executes via TS02-C3.AQP-FVT|CC_Inject."]
                [(format "Fresh-injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|LightInject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: LIGHT inject on the CURRENT divisor -- no stale scan, no fix phase."
                 "The caller is responsible for freshness: read URH_FvtStalePresentUsers off-chain\
                 \ and clear it with AQP-FVT|CCp_FvtFixSlice before calling."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectCurrent."]
                [(format "Injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "MTX-AQP|2|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFinalize:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Finalize a paginated fresh inject (zero-stale gate, then inject)."
                 "Executes via TS02-C3.AQP-FVT|CC_InjectFinalize."]
                [(format "Finalized fresh inject of {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "AQP-FVT|CC_InjectFinalize" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-FVT|InjectFixChunk:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Page the enforced-fresh FIX phase (up to `chunk` stale members)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_InjectFixChunk."]
                [(format "Fixed up to {} stale members on FVT {} reward {}." [chunk fvt-id reward-dptf-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|UnstaleAll:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Owner mass deb-unstale (make injection-ready; no inject)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_UnstaleAll."]
                [(format "Unstaled up to {} members on FVT {}." [chunk fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|UnstaleMyScores:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-ids:[string])
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Self-service deb-unstale of your own scores across FVTs." "Executes via TS02-C3.AQP-FVT|CC_UnstaleMyScores."]
                    [(format "Unstaled your scores across {} FVTs." [(length fvt-ids)])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_UnstaleMyScores patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|Collect:object{OuronetInfoV4.ClientInfo}
        (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Collect your claimable reward from this FVT membership."
                 "Full IGNIS shown: payout transfer/ladder + any forced-fix penalty + gas (reconstructed byte-for-byte)."
                 "Executes via TS02-C3.AQP-FVT|CC_Collect."]
                [(format "Collected reward token {} from score-entity {}." [reward-dptf-id score-entity-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-RPSC::URCi_CollectFull patron collector fvt-id score-entity-type score-entity-id reward-dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SweepRevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Single-tx re-score sweep retiring an employed anchor."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CC_SweepRevokeAnchor."]
                [(format "Swept + retired anchor {}." [anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SweepBegin:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Open a paginated re-score sweep (freeze + swept-revoke + cursor)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CC_SweepBegin."]
                [(format "Opened sweep on anchor {}." [anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|SweepRecomputeChunk:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string chunk:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Page a re-score sweep (recompute the next `chunk` holders; final page unfreezes)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_SweepRecomputeChunk."]
                [(format "Recomputed up to {} holders on anchor {}'s sweep." [chunk anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-FVT|ClearPoolSweep:object{OuronetInfoV4.ClientInfo}
        (patron:string pool-id:string)
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Release a pool's sweep freeze once the outstanding work list is empty."
                     "Permissionless — anyone may finish the job; refused while either owner still has work."
                     "Executes via TS02-C3.AQP-FVT|CC_ClearPoolSweep."]
                    [(format "Sweep freeze lifted on pool {}." [pool-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-FVT::URCi_ClearPoolSweep [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-FVT|FvtFixSlice:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string accounts:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Fix one explicit slice of deb-stale FVT members (parallel-safe)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.AQP-FVT|CCp_FvtFixSlice."]
                [(format "Fixed up to {} stale member(s) on FVT {}." [(length accounts) fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [(length accounts)])
        )
    )
    (defun INFO_AQP-DSA|DefineDelegationVault:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string model-id:string unit-score:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Bind a class-0 FVT as a DSA delegation vault." "Executes via TS02-C3.AQP-DSA|C_DefineDelegationVault."]
                    [(format "FVT {} bound as delegation vault (model {})." [fvt-id model-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_DefineDelegationVault patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|OpenAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string pool-id:string score-entity-id:string fee-per-mille:integer collectable-id:string stake-nonces:[integer])
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Open a delegation agency (admit + operator-stake + terminal gate)."
                     "Base IGNIS shown; the operator collateral stake adds its legs at execution."
                     "Executes via TS02-C3.AQP-DSA|CC_OpenAgency."]
                    [(format "Agency {} opened on vault {} (fee {} per-mille)." [score-entity-id fvt-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_OpenAgency patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|IssueAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string agency-name:string fee-per-mille:integer
         stake-nonces:[integer] stake-amounts:[integer])
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Issue a delegation agency END TO END -- pool, three scores, three"
                     "employments, then admit + operator-stake + the terminal open gate."
                     "ALL FIVE BILLED LEGS ARE INCLUDED; the operator stake adds its own at execution."
                     "Executes via TS02-C3.AQP-DSA|CC_IssueAgency."]
                    [(format "Agency {} issued on vault {} (fee {} per-mille)."
                        [agency-name fvt-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_IssueAgency patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|CloseAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Close a delegation agency -- it stops admitting and stops earning."
                     "Executes via TS02-C3.AQP-DSA|C_CloseAgency."]
                    [(format "Agency {} closed on vault {}." [score-entity-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-DSA::URCi_OpenAgency patron [score-entity-id])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|ReopenAgency:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string fee-per-mille:integer
         display-name:string stake-nonces:[integer] stake-amounts:[integer])
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Reopen a closed delegation agency -- re-enable plus the stake leg."
                     "Base IGNIS shown; the operator collateral re-stake adds its legs at execution."
                     "Executes via TS02-C3.AQP-DSA|CC_ReopenAgency."]
                    [(format "Agency {} reopened on vault {} (fee {} per-mille)."
                        [score-entity-id fvt-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                        (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                            (ref-DSA::URCi_OpenAgency patron [score-entity-id])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|RecomputeCapture:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Recompute an agency's capture (permissionless; preserves oracle-ts)." "Executes via TS02-C3.AQP-DSA|C_RecomputeCapture."]
                    [(format "Agency {} capture recomputed on vault {}." [score-entity-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_RecomputeCapture patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetOracleAuth:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string oracle-guard:guard)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Authorize the delegated oracle key + arm the capture expiry." "Executes via TS02-C3.AQP-DSA|C_SetOracleAuth."]
                    [(format "Oracle authority set on vault {}." [fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetOracleAuth patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|OracleWrite:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string nodes:integer uptime:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Oracle writes an agency's daily {nodes, uptime} + recomputes its capture." "Executes via TS02-C3.AQP-DSA|C_OracleWrite."]
                    [(format "Oracle wrote nodes {} / uptime {} for agency {}." [nodes uptime score-entity-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_OracleWrite patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|ToggleExternalOracle:object{OuronetInfoV4.ClientInfo}
        (on:bool)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Flip the SINGULAR GLOBAL external-oracle switch for ALL agencies (governance)."
                 "Master-signed governance action — no gas."
                 "Executes via TS02-C3.AQP-DSA|A_ToggleExternalOracle."]
                [(format "Global external-oracle switch set to {}." [on])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|SetOracleValidity:object{OuronetInfoV4.ClientInfo}
        (seconds:integer)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Set the GLOBAL oracle-validity window (freshness horizon; governance)."
                 "Master-signed governance action — no gas."
                 "Executes via TS02-C3.AQP-DSA|A_SetOracleValidity."]
                [(format "Global oracle-validity window set to {} seconds." [seconds])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-DSA|WithdrawRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Withdraw the whole royalty pool to the FVT owner."
                     "Full IGNIS shown: gas + custody move (reconstructed from the live royalty balance)."
                     "Executes via TS02-C3.AQP-DSA|C_WithdrawRoyalty."]
                    [(format "Royalty pool of reward {} on FVT {} withdrawn to owner." [reward-dptf-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DSA::URCi_WithdrawRoyaltyFull patron fvt-id reward-dptf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|BurnRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Burn the whole royalty pool."
                     "Full IGNIS shown: gas + custody burn (reconstructed from the live royalty balance)."
                     "Executes via TS02-C3.AQP-DSA|C_BurnRoyalty."]
                    [(format "Royalty pool of reward {} on FVT {} burned." [reward-dptf-id fvt-id])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DSA::URCi_BurnRoyaltyFull patron fvt-id reward-dptf-id))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|FuelRoyalty:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Fuel a swap pair with the whole royalty pool (no LP mint)."
                     "Full IGNIS shown: gas + custody fuel (reconstructed from the live royalty balance)."
                     "Executes via TS02-C3.AQP-DSA|C_FuelRoyalty."]
                    [(format "Royalty pool of reward {} on FVT {} fueled into {}." [reward-dptf-id fvt-id swpair])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-DSA::URCi_FuelRoyaltyFull patron fvt-id reward-dptf-id swpair))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetAgencyFee:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string fee-per-mille:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Change a delegation agency's operator fee (reprices only future injects)." "Executes via TS02-C3.AQP-DSA|C_SetAgencyFee."]
                    [(format "Agency {} fee set to {} per-mille." [score-entity-id fee-per-mille])]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetAgencyFee patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetAgencyAdminName:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string admin-name:string)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Set the administrative name this vault displays for an agency (vault owner only)." "Executes via TS02-C3.AQP-DSA|C_SetAgencyAdminName."]
                    [(if (= admin-name BAR)
                        (format "Agency {} administrative name CLEARED -- the operator's own name shows again." [score-entity-id])
                        (format "Agency {} will display as {}; the operator's own name is unchanged." [score-entity-id admin-name]))]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetAgencyAdmin patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-DSA|SetAgencySlots:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string score-entity-id:string slot-limit:integer topup-pct:integer)
        (let ((ref-DSA:module{DsaV10} AQP-DSA))
            (let
                (
                    (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                    (unit:decimal (dec (ref-DSA::UR_DSA-TMP|UnitScore fvt-id)))
                )
                (ref-I|OURONET::OI|UDC_ClientInfo
                    ["Operation: Declare an agency's admission limit (agency operator only)." "Executes via TS02-C3.AQP-DSA|C_SetAgencySlots."]
                    [(if (= slot-limit 0)
                        (format "Agency {} admission limit CLEARED -- no cap; it earns on min(stake, attested nodes)." [score-entity-id])
                        (format "Agency {} admits up to {} base score ({} units + {}% of one unit)."
                            [score-entity-id
                             (+ (* (dec slot-limit) unit) (/ (* (dec topup-pct) unit) 100.0))
                             slot-limit topup-pct]))]
                    (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron (ref-I|OURONET::OI|UC_IfpFromOutputCumulator (ref-DSA::URCi_SetAgencyAdmin patron [])))
                    (ref-I|OURONET::OI|UDC_NoStoaCosts)
                    [])
            )
        ))
    (defun INFO_AQP-MTX|2Inject:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: 2-step enforced-fresh inject (spike fallback for CC_Inject on vault/treasury)."
                 "Executes via TS02-C3.MTX-AQP|2|CC_Inject."]
                [(format "2-step fresh-injected {} of {} into FVT {}." [amount reward-dptf-id fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-RPSC::URCi_InjectFull "MTX-AQP|2|CC_Inject" patron fvt-id reward-dptf-id amount))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [amount])
        )
    )
    (defun INFO_AQP-MTX|2SweepRevokeAnchor:object{OuronetInfoV4.ClientInfo}
        (patron:string anchor-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: 2-step paginated sweep retiring an employed anchor (spike fallback for CC_SweepRevokeAnchor)."
                 "Gas-station subsidised — costs you nothing."
                 "Executes via TS02-C3.MTX-AQP|2|CC_SweepRevokeAnchor."]
                [(format "2-step swept + retired anchor {}." [anchor-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|EvictMultiRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiaries:[string]
         score-entity-types:[integer] score-entity-ids:[string] reward-dptf-ids:[string])
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict one slice of this FVT's outstanding rewards to their beneficiaries."
                 "You are paying the IGNIS for collects the beneficiaries would otherwise pay themselves."
                 "Executes via TS02-C3.AQP-EVCT|CCp_EvictMultiRewards."]
                [(format "Evicted {} reward leg(s) on FVT {}." [(length beneficiaries) fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-EVCT::URCi_EvictMultiRewards patron fvt-id beneficiaries
                        score-entity-types score-entity-ids reward-dptf-ids))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|EvictSingleReward:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiary:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict ONE reward leg to its beneficiary."
                 "One leg per transaction — the transaction count is the leg count, and no single one can exceed the gas limit."
                 "Executes via TS02-C3.AQP-EVCT|CC_EvictSingleReward."]
                [(format "Evicted {} on FVT {} to {}." [reward-dptf-id fvt-id beneficiary])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-EVCT::URCi_EvictSingleReward patron fvt-id beneficiary
                        score-entity-type score-entity-id reward-dptf-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|AdminEvictSingleReward:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiary:string reward-dptf-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict ONE reward leg as the Ouronet administrator."
                 "Gasless admin path — costs you nothing. Requires the admin keyset AND FVT ownership."
                 "Executes via TS02-C3.AQP-EVCT|AA_EvictSingleReward."]
                [(format "Evicted {} on FVT {} to {} (gasless)." [reward-dptf-id fvt-id beneficiary])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|FullEvictRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let
            (
                (ref-EVCT:module{AcquisitionRewardEvictionV5} AQP-EVCT)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict EVERY outstanding reward on this FVT in one transaction."
                 "Small FVTs only — the node gas meter is the real ceiling, and this scans before it pays."
                 "Executes via TS02-C3.AQP-EVCT|CC_FullEvictRewards."]
                [(format "Evicted every outstanding reward leg on FVT {}." [fvt-id])]
                (ref-I|OURONET::OI|UDC_DynamicIgnisCost patron
                    (ref-EVCT::URCi_FullEvictRewards patron fvt-id))
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|AdminEvictMultiRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string beneficiaries:[string])
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict one slice of this FVT's rewards as the Ouronet administrator."
                 "Gasless admin path — costs you nothing. Requires the admin keyset AND FVT ownership."
                 "Executes via TS02-C3.AQP-EVCT|AAp_EvictMultiRewards."]
                [(format "Evicted {} reward leg(s) on FVT {} (gasless)." [(length beneficiaries) fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
    (defun INFO_AQP-EVCT|AdminFullEvictRewards:object{OuronetInfoV4.ClientInfo}
        (patron:string fvt-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (ref-I|OURONET::OI|UDC_ClientInfo
                ["Operation: Evict EVERY outstanding reward on this FVT as the Ouronet administrator."
                 "Gasless admin path — costs you nothing. Requires the admin keyset AND FVT ownership."
                 "Executes via TS02-C3.AQP-EVCT|AA_FullEvictRewards."]
                [(format "Evicted every outstanding reward leg on FVT {} (gasless)." [fvt-id])]
                (ref-I|OURONET::OI|UDC_NoIgnisCosts)
                (ref-I|OURONET::OI|UDC_NoStoaCosts)
                [])
        )
    )
)


;; ===== 2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact ===================
;; AcquisitionPoolBootV4: already deployed and unchanged -- see LIVE_INTERFACES

(module AQP-BOOT GOV
    (implements AcquisitionPoolBootV4)
    (defconst GOV|MD_AQP-BOOT                           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|AQP_BOOT_ADMIN)))
    (defcap GOV|AQP_BOOT_ADMIN ()                       (enforce-guard GOV|MD_AQP-BOOT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst BOOT|SCORE_SILVER:string                  "SilverSnakePower")
    (defconst BOOT|SCORE_BRONZE:string                  "BronzeSnakePower")
    (defconst BOOT|SCORE_GOLDEN:string                  "GoldenSnakePower")
    (defconst BOOT|PRECISION:integer                    6)
    (defconst BOOT|MX_FROZEN:decimal                    2.998)
    (defconst BOOT|MX_SLEEPING:decimal                  1.999)
    (defconst BOOT|FVT_OURO_LP_FARM:string              "OuroLpFarm")
    (defconst BOOT|FVT_SUBSIDIARY_TREASURY:string       "SubsidiaryTreasury")
    (defconst BOOT|FVT_CODING_TREASURY:string           "CodingDivisionTreasury")
    (defconst BOOT|FVT_SNAKES_TREASURY:string           "SnakesTreasury")
    (defconst BOOT|FVT_SHARES_TREASURY:string           "CompanySharesTreasury")
    (defconst BOOT|FVT_BLOODSHED_TREASURY:string "BloodshedTreasury")
    (defconst BOOT|FVT_NOSFERATU_TREASURY:string        "NosferatuTreasury")
    (defconst BOOT|FVT_WONDERCOACH_TREASURY:string      "WonderCoachTreasury")
    (defconst BOOT|FVT_STOICISM_VAULT:string            "StoicismVault")
    (defconst BOOT|POOL_STOICISM:string                 "StoicismPool")
    (defconst BOOT|POOL_VESTA:string                    "VestaPool")
    (defconst BOOT|SCORE_UNIFIED_MINING:string          "UnifiedMiningIndex")
    (defconst BOOT|SCORE_VESTA_POWER:string             "VestaPower")
    (defconst BOOT|FVT_VESTA_MINER:string               "VestaMinerVault")
    (defconst BOOT|FVT_VESTA_MAKER:string               "VestaMakerVault")
    (defconst BOOT|POOL_UNITY:string                    "UnityPool")
    (defconst BOOT|SCORE_UNITY_POWER:string             "UnityPower")
    (defconst BOOT|FVT_UNITY_VAULT:string               "UnityVault")
    (defconst BOOT|POOL_SSTOA_LP:string                 "SStoaLpPool")
    (defconst BOOT|SCORE_SSTOA_LP:string                "SStoaLpPower")
    (defconst BOOT|FVT_SILVER_STOA_LP_FARM:string       "SilverStoaLpFarm")
    (defconst BOOT|FVT_CLASS_FARM:integer               0)
    (defconst BOOT|VESTA_SPLIT_UNITY_VAULT:decimal      0.06)
    (defconst BOOT|VESTA_SPLIT_VESTA_MAKER:decimal      0.13)
    (defconst BOOT|VESTA_SPLIT_STOICISM:decimal         0.20)
    (defconst BOOT|VESTA_SPLIT_OURO_LP:decimal          0.27)
    (defconst BOOT|FVT_CLASS_VAULT:integer              1)
    (defconst BOOT|FVT_CLASS_TREASURY:integer           2)
    (defconst BOOT|POOL_CLASS_TF:integer                1)
    (defconst BOOT|FVT_CUSTODIANS_VAULT:string          "CustodiansVault")
    (defconst BOOT|MODEL_CUSTODIANS_BRONZE:string       "CustodiansBronzeQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_SILVER:string       "CustodiansSilverQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_GOLDEN:string       "CustodiansGoldenQuintessence")
    (defconst BOOT|MODEL_CUSTODIANS_TRIPLET:string      "CustodiansQuintessenceTriplet")
    (defconst BOOT|CUSTODIANS_UNIT_SCORE:integer        20000)
    (defconst BOOT|CUSTODIANS_SPLIT_BRONZE:[integer]    [200 400 400])
    (defconst BOOT|CUSTODIANS_SPLIT_SILVER:[integer]    [400 300 300])
    (defconst BOOT|CUSTODIANS_SPLIT_GOLDEN:[integer]    [600 200 200])
    (defconst BOOT|CUSTODIANS_NONCES_BRONZE:[integer]   [1 -1])
    (defconst BOOT|CUSTODIANS_NONCES_SILVER:[integer]   [2 -2])
    (defconst BOOT|CUSTODIANS_NONCES_GOLDEN:[integer]   [3 -3 4])
    (defconst BOOT|CUSTODIANS_VALUE_BRONZE:[decimal]    [1000.0 1000.0])
    (defconst BOOT|CUSTODIANS_VALUE_SILVER:[decimal]    [10000.0 10000.0])
    (defconst BOOT|CUSTODIANS_VALUE_GOLDEN:[decimal]    [100000.0 100000.0 1000.0])
    (defconst BOOT|CUSTODIANS_OG_ANCHOR:string          "CustodiansOgFounder")
    (defconst BOOT|CUSTODIANS_OG_BOOST_CLASS:string     "CustodiansOgBoost")
    (defconst BOOT|CUSTODIANS_OG_PROMILE:decimal        50.0)
    (defconst BOOT|CUSTODIANS_OG_NONCE:integer          4)
    (defconst BOOT|CUSTODIANS_ANK_PRECISION:integer     3)
    (defconst BOOT|CUSTODIANS_PRECISION:integer         24)
    (defconst BOOT|REWARD_MODE_HETEROGENEOUS:string     "HETEROGENEOUS")
    (defconst BOOT|TREASURY_COMMON:string               "|")
    (defconst BOOT|SCORE_ENTITY_SCORE:integer           1)
    (defconst BOOT|SCORE_ENTITY_TRIPLET:integer         3)
    (defun UEV_BootStepState (step-name:string what:string actual:integer expected:integer)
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
                        (aqp-sc:string (ref-ANK::GOV|AQP|SC_NAME))
                    )
                    (ref-P|AQP::P|A_Define)
                    (ref-P|RPS::P|A_Define)   
                    (ref-P|FVT::P|A_Define)
                    (ref-P|VCT::P|A_Define)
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
        (let ((ref-KBN:module{KBunniesV1} KBN))
            (let ((ref-DPDC:module{DpdcV4} DPDC))
                (with-capability (GOV|AQP_BOOT_ADMIN)
                    (UEV_BootStepState "Step1" "set-classes-used on the collection"
                        (ref-DPDC::UR_SetClassesUsed kbn-id false) 0)
                    (ref-KBN::A_BunnyRGBSet patron kbn-id)
                    (format "AQP-BOOT Step 1 done. kbn-id={}. NEXT=Step2,Step3:kbn-id={}." [kbn-id kbn-id])
                )
            )
        ))
    (defun C_Step2_CreateSnakePowerAnchorClasses:string
        (patron:string kbn-id:string)
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (UEV_BootStepState "Step2" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 0)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (bronze-boost-class-id:string (ref-U|DALOS::UDC_Makeid "BronzeSnakePower"))
                        (silver-boost-class-id:string (ref-U|DALOS::UDC_Makeid "SilverSnakePower"))
                        (golden-boost-class-id:string (ref-U|DALOS::UDC_Makeid "GoldenSnakePower"))
                        (anchor-ouroboros-rain-id:string (ref-U|DALOS::UDC_Makeid "OuroborosRain"))
                        (anchor-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "AurynRain"))
                        (anchor-elite-auryn-rain-id:string (ref-U|DALOS::UDC_Makeid "EliteAurynRain"))
                        (anchor-legendary-snake-token-rain-id:string (ref-U|DALOS::UDC_Makeid "LegendarySnakeTokenRain"))
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "OuroborosRain" kbn-id true "BronzeSnakePower" 3 50.0 "Background" "Ouroboros Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "AurynRain" kbn-id true "SilverSnakePower" 3 100.0 "Background" "Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "EliteAurynRain" kbn-id true "GoldenSnakePower" 3 200.0 "Background" "Elite-Auryn Rain")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendarySnakeTokenRain" kbn-id false golden-boost-class-id 3 400.0 "Rarity" "Legendary")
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
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (UEV_BootStepState "Step3" "anchors-active on the collection"
                    (ref-ANK::UR_AA|AnchorsActive kbn-id) 4)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (unity-boost-class-id:string (ref-U|DALOS::UDC_Makeid "UnityBooster"))
                        (stoa-boost-class-id:string (ref-U|DALOS::UDC_Makeid "StoaBooster"))
                        (vesta-boost-class-id:string (ref-U|DALOS::UDC_Makeid "VestaBooster"))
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
                        (kbn-owner:string (ref-ANK::URC_AnchorableAssetOwner kbn-id [false false]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Elk0nite" kbn-id true "UnityBooster" 3 100.0 "Eyes" "Elk0nite Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Osmiridium" kbn-id false unity-boost-class-id 3 300.0 "Eyes" "Osmiridium Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "Titanium" kbn-id false unity-boost-class-id 3 900.0 "Eyes" "Titaniumgold Unity Glasses")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryUnityBooster" kbn-id false unity-boost-class-id 3 1000.0 "Rarity" "Legendary")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "VegoldEyes" kbn-id true "StoaBooster" 3 1000.0 "Eyes" "vEGLD Focus")
                    (ref-TS02-C3::AQP-ANK|C_IssueNonFungibleAnchor patron kbn-owner "LegendaryStoaBooster" kbn-id false stoa-boost-class-id 3 3500.0 "Rarity" "Legendary")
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (enforce (= (length boost-class-ids) 3) "Step 6 expects boost-class-ids=[silver bronze golden].")
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (silver-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_SILVER))
                    (bronze-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_BRONZE))
                    (golden-id:string (ref-U|DALOS::UDC_Makeid BOOT|SCORE_GOLDEN))
                    (silver-boost-class-id:string (at 0 boost-class-ids))
                    (bronze-boost-class-id:string (at 1 boost-class-ids))
                    (golden-boost-class-id:string (at 2 boost-class-ids))
                )
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_SILVER BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto silver-id silver-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_BRONZE BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto bronze-id bronze-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto bronze-id silver-id)
                (ref-TS02-C3::AQP-SCR|C_IssueLiquidityScore
                    patron owner-konto BOOT|SCORE_GOLDEN BOOT|PRECISION lp-denominator BOOT|MX_FROZEN BOOT|MX_SLEEPING
                )
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostClassLink patron owner-konto golden-id golden-boost-class-id)
                (ref-TS02-C3::AQP-SCR|C_CreateScoreBoostLink patron owner-konto golden-id silver-id)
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                    (enforce (= (length dh-asset-ids) 6) "Step 7 expects dh-asset-ids=[coding bloodshed company wondercoach nosferatu bunnies].")
                    (enforce (= (length dh-score-ids) 11) "Step 7 expects dh-score-ids=[coding sub-coding bloodshed sub-bloodshed company-share company-snakes sub-wondercoach sub-nosferatu sub-bunnies core-wondercoach core-nosferatu].")
                    (enforce (= (length ouro-triplet-score-ids) 3) "Step 7 expects ouro-triplet-score-ids=[silver bronze golden].")
                (let
                    (
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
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
                        (score-coding:string (at 0 dh-score-ids))
                        (score-sub-coding:string (at 1 dh-score-ids))
                        (score-bloodshed:string (at 2 dh-score-ids))
                        (score-sub-bloodshed:string (at 3 dh-score-ids))
                        (score-company-share:string (at 4 dh-score-ids))
                        (score-company-snakes:string (at 5 dh-score-ids))
                        (score-sub-wondercoach:string (at 6 dh-score-ids))
                        (score-sub-nosferatu:string (at 7 dh-score-ids))
                        (score-core-wondercoach:string (at 9 dh-score-ids))
                        (score-core-nosferatu:string (at 10 dh-score-ids))
                        (score-sub-bunnies:string (at 8 dh-score-ids))
                        (score-silver:string (at 0 ouro-triplet-score-ids))
                        (score-bronze:string (at 1 ouro-triplet-score-ids))
                        (score-golden:string (at 2 ouro-triplet-score-ids))
                        (ouro-lp-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset 0 ouro-lp-asset-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-coding-owner "DHCodingDivision" asset-coding 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-coding)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-coding-owner pool-coding score-sub-coding)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bloodshed-owner "DHBloodshed" asset-bloodshed 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bloodshed-owner pool-bloodshed score-sub-bloodshed)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-company-owner "DHCompany" asset-company 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-share)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-company-owner pool-company score-company-snakes)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-wondercoach-owner "DHWonderCoach" asset-wondercoach 3)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-sub-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-wondercoach-owner pool-wondercoach score-core-wondercoach)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-nosferatu-owner "DHNosferatu" asset-nosferatu 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-sub-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-nosferatu-owner pool-nosferatu score-core-nosferatu)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron asset-bunnies-owner "DHBunnies" asset-bunnies 4)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron pool-bunnies-owner pool-bunnies score-sub-bunnies)
                    (ref-TS02-C3::AQP-POOL|C_Issue patron ouro-lp-asset-owner "DHOuroLp" ouro-lp-asset-id 0)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-silver)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-bronze)
                    (ref-TS02-C3::AQP-POOL|C_AddScore patron ouro-lp-asset-owner pool-ouro-lp score-golden)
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (with-capability (GOV|AQP_BOOT_ADMIN)
                (let
                    (
                        (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                        (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                        (pool-id:string (ref-U|DALOS::UDC_Makeid BOOT|POOL_STOICISM))
                        (stake-asset-owner:string
                            (ref-AQP::URC_AqpOwnerKontoFromClassAndAsset
                                BOOT|POOL_CLASS_TF stoicism-dptf-id))
                    )
                    (ref-TS02-C3::AQP-POOL|C_Issue
                        patron stake-asset-owner BOOT|POOL_STOICISM stoicism-dptf-id BOOT|POOL_CLASS_TF)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-auryn-id] false bar false)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto bloodshed-treasury-id) bloodshed-treasury-id [reward-wstoa-id] false bar false)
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
                        (custodians-dpsf-owner:string
                            (ref-ANK::URC_AnchorableAssetOwner custodians-dpsf-id [false true]))
                    )
                    (ref-TS02-C3::AQP-ANK|C_IssueSemiFungibleAnchor patron custodians-dpsf-owner BOOT|CUSTODIANS_OG_ANCHOR
                        custodians-dpsf-id true BOOT|CUSTODIANS_OG_BOOST_CLASS
                        BOOT|CUSTODIANS_ANK_PRECISION BOOT|CUSTODIANS_OG_PROMILE BOOT|CUSTODIANS_OG_NONCE)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_BRONZE
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_BRONZE BOOT|CUSTODIANS_VALUE_BRONZE og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_SILVER
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_SILVER BOOT|CUSTODIANS_VALUE_SILVER og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_IssueSingleScoreModel patron patron BOOT|MODEL_CUSTODIANS_GOLDEN
                        3 custodians-dpsf-id BOOT|CUSTODIANS_PRECISION
                        BOOT|CUSTODIANS_NONCES_GOLDEN BOOT|CUSTODIANS_VALUE_GOLDEN og-boost-class-id)
                    (ref-TS02-C3::AQP-SCR|C_CombineTripletScoreModel patron patron BOOT|MODEL_CUSTODIANS_TRIPLET
                        bronze-model-id silver-model-id golden-model-id)
                    (ref-TS02-C3::AQP-FVT|C_Issue patron owner-konto BOOT|FVT_CUSTODIANS_VAULT 0 ouro-id)
                    (ref-TS02-C3::AQP-FVT|C_AddRewardLink patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id [ouro-id] false multiplet-family-id false)
                    (ref-TS02-C3::AQP-FVT|C_SetQualitySplit patron (ref-FVT::UR_FVT|OwnerKonto fvt-id) fvt-id ouro-id
                        BOOT|REWARD_MODE_HETEROGENEOUS
                        BOOT|CUSTODIANS_SPLIT_BRONZE BOOT|CUSTODIANS_SPLIT_SILVER BOOT|CUSTODIANS_SPLIT_GOLDEN)
                    (ref-TS02-C3::AQP-DSA|C_DefineDelegationVault patron patron fvt-id triplet-model-id
                        BOOT|CUSTODIANS_UNIT_SCORE multiplet-family-id)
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                )
                (ref-TS02-C3::AQP-DSA|A_ToggleExternalOracle patron executor external-oracle-on)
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
        (with-capability (GOV|AQP_BOOT_ADMIN)
            (let*
                (
                    (ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3)
                    (ref-SCR:module{AcquisitionScoresV16} AQP-SCORE)
                    (ref-DSA:module{DsaV10} AQP-DSA)
                    (ref-DPDC:module{DpdcV4} DPDC)
                    (collectable-id:string
                        (ref-SCR::URC_ModelCollectableId (ref-DSA::UR_DSA-TMP|ModelId fvt-id)))
                )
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL))
            (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV14} AQP-FVT))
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
        (let ((ref-TS02-C3:module{TalosStageTwo_ClientThreeV20} TS02-C3))
            (ref-TS02-C3::AQP-FVT|C_IssueGenericEarningVault
                patron owner-konto vault-name stake-dptf-id reward-dptf-id)
        ))
)


