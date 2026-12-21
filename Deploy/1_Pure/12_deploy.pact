;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 12 of 17
;; This is STEP 12 of 18 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-11 must have run first, including the init steps between deploys.
;; 3 source file(s), 576,376 gas measured in the REPL gas model, 340,072 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact
;;
;; TOTAL: 3 interface(s), 3 module(s), 9 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
;;      interface  AcquisitionFarmsVaultsTreasuriesV16
;;      module     AQP-FVT
;;      table      P|T
;;      table      P|MT
;;      table      FVT|T
;;      table      FVT|T|VacateFreeze
;;      table      FVT|T|SweepProgress
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact
;;      interface  AcquisitionStakeV1
;;      module     AQP-STAKE
;;      table      P|T
;;      table      P|MT
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact
;;      interface  AcquisitionVacateV14
;;      module     AQP-VCT
;;      table      P|T
;;      table      P|MT
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact ==============
(interface AcquisitionFarmsVaultsTreasuriesV16
    @doc "Interface for the AQP reward-distribution layer (Farms/Vaults/Treasuries). \
        \ Declares readers for FVT config, member score-entity links, RPS (reward-per-share) \
        \ global/member/user/stream accumulators, and per-user presence/weight state; UC_ \
        \ key builders; and the CC_*StakeFlow, CC_Inject/InjectStream/InjectFinalize, \
        \ CC_Collect, CC_SweepRevokeAnchor/SweepBegin, CC_UnstaleMyScores and FVT config C_ \
        \ entrypoints returning IGNIS OutputCumulators."
    (defun GOV|Demiurgoi ())
    (defun UR_FVT|CanUpgrade:bool (fvt-id:string))
    (defun UR_FVT|CanChangeOwner:bool (fvt-id:string))
    (defun UR_FVT|VacateFrozen:bool (fvt-id:string))
    (defun UR_FVT|CommonDenominator:string (fvt-id:string))
    (defun UR_FVT|OracleOn:bool (fvt-id:string))
    (defun UR_FVT|FvtId:string (fvt-id:string))
    (defun UR_FVT|SweepActive:bool (anchor-id:string))
    (defun URCi_Issue:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string]))
    (defun URCi_IssueStoa:decimal ())
    (defun URCi_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string]))
    (defun XE_EvictDrip:string
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun XE_EvictPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string))
    (defun XE_SweepBegin:string (anchor-id:string))
    (defun XE_SweepEnd:string (anchor-id:string))
    (defun XE_SetFvtVacateFrozen:string (fvt-id:string frozen:bool))
    (defun XE_SetFvtOracleOn:string (fvt-id:string oracle-on:bool))
    (defun XE_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
    )
    (defun XE_RefreshCollectableStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
    )
    (defun XB_FvtInject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun C_SetQualitySplit:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
    )
    (defun CC_TrueFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal direction:bool)
    )
    (defun CC_OrtoFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
    )
    (defun CC_CollectableStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
    )
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string fvt-id:string)
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
    )
    (defun C_SetCommonDenominator:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string common-denominator:string)
    )
    (defun C_SetMosaic:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string mosaic:bool)
    )
    (defun C_SetSplitMode:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string split-mode:string)
    )
    (defun C_AddScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
    )
    (defun CC_RecomputeMemberCounts:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string))
    (defun URC_FarmTemplateBuildable:bool (fvt-id:string))
    (defun URC_FarmTemplateBoostShape:object (fvt-id:string))
    (defun URC_ScoreEntityRungTemplateFields:[object] (score-entity-type:integer score-entity-id:string))
    (defun UC_NameFromScoreId:string (score-id:string))
    (defun C_IssueScoreFromLatchedTemplate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string))
    (defun CC_LatchFarmTemplate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string))
    (defun C_ClearFarmTemplate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string))
    (defun C_RegisterScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun C_AdmitScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun C_RejectScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun C_WithdrawScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun UEV_FarmMembershipOk (fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun UEV_FarmTemplateExemplarUniform (score-entity-type:integer score-entity-id:string))
    (defun C_ToggleScoreEntityLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
    )
    (defun C_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator}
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
    (defun UEV_RewardLinkShape (fvt-id:string reward-dptf-ids:[string] dominance-split:bool multiplet-family-id:string))
    (defun C_AddRewardLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
    )
    (defun C_ToggleRewardLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
    )
    (defun C_SetMinInjectAmount:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
    )
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string))
    (defun CC_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
    )
    (defun CC_InjectStream:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
    )
    (defun CC_Inject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
    )
    (defun CC_InjectFinalize:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    (defun CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
    )
    (defun CC_SweepRevokeAnchor (patron:string executor:string anchor-id:string))
    (defun CC_SweepBegin:integer (patron:string executor:string anchor-id:string))
    (defun CCp_SweepRecomputeChunk:string (patron:string anchor-id:string chunk:integer))
    (defun CC_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-ids:[string]))
    (defun CC_Collect:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
    )
    (defun URC_CollectClaimableRewards:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string))
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string))
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT|FvtClass:integer (fvt-id:string))
    (defun UR_FVT|MembershipMode:string (fvt-id:string))
    (defun UR_FVT|Mosaic:bool (fvt-id:string))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string))
    (defun UR_FVT|StreamEligible:bool (fvt-id:string))
    (defun CC_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string))
    (defun CC_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string))
    (defun XE_ReassignOrtoBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle} bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_ReassignTrueFungibleBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle} bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_ReassignCollectableBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle} bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_TrueFungibleStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal direction:bool settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_OrtoFungibleStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal] direction:bool settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun XE_CollectableStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string pool-id:string collectable-id:string
         son:bool nonces:[integer] nonce-amounts:[integer] direction:bool settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}))
    (defun CC_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string))
    (defun CC_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string))
    (defun CCp_FvtFixSlice:string (patron:string fvt-id:string reward-dptf-id:string users:[string]))
    (defun CCp_ReleaseSpecialCustodial:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string executee:string dpof-id:string nonce:integer))
    (defun CCp_StakeSpecialCustodial:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal]))
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ())
    (defun UEV_AddScoreEntityContextFor (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal claimant:string))
    (defun UEV_AddScoreEntityContext (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal))
    (defun UEV_AddScoreEntityScoreContext (fvt-id:string score-id:string swpair:string ghost-weight:decimal))
    (defun UEV_AddScoreEntityTripletContext (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal))
    (defun UEV_DriftLockedScoreEntity (score-entity-type:integer score-entity-id:string))
    (defun UEV_StreamEligibleMemberOk (fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun UEV_AddScoreEntityScoreContextFor (fvt-id:string score-id:string swpair:string ghost-weight:decimal claimant:string))
    (defun UEV_AddScoreEntityTripletContextFor (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal claimant:string))
    (defun UEV_CollectContext (patron:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun UEV_ExecutorIzFvtOwner (executor:string fvt-id:string))
    (defun UEV_FVT|PoolReleasable (pool-id:string))
    (defun UEV_InjectContext (patron:string fvt-id:string reward-dptf-id:string amount:decimal))
    (defun UEV_IssueMultipletFamilyContext (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        ))
    (defun UEV_SetCommonDenominatorContext (fvt-id:string common-denominator:string))
    (defun UEV_SetMosaicContext (fvt-id:string mosaic:bool))
    (defun UEV_StreamParams:bool (reward-dptf-id:string amount:decimal duration:integer))
    (defun URH_FVT|ActiveSweepCoversPool:bool (pool-id:string))
    (defun URC_CollectPoolId:string (score-entity-type:integer score-entity-id:string))
    (defun URCi_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer))
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer))
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal))
    (defun URCi_ReleaseSpecialCustodial:decimal (pool-id:string beneficiary-id:string dpof-id:string nonce:integer))
    (defun XE_EvictBulkPay:object{IgnisCollectorV4.OutputCumulator} (patron:string evictor:string fvt-id:string executee-array:[[string]] id-lst:[string]
         transfer-amount-array:[[decimal]]))
    (defun XE_EvictPayNoMove:decimal (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string))
)
(module AQP-FVT GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionFarmsVaultsTreasuriesV16)
    (defconst GOV|MD_FVT                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|FVT_ADMIN)))
    (defcap GOV|FVT_ADMIN ()                            (enforce-guard GOV|MD_FVT))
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
    (defcap P|FVT|CALLER ()
        true
    )
    (defcap P|FVT|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|FVT|CALLER))
        (compose-capability (SECURE))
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
        (with-capability (GOV|FVT_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|FVT_ADMIN)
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
        (with-capability (GOV|FVT_ADMIN)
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
        (with-capability (GOV|FVT_ADMIN)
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
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|VST:module{OuronetPolicyV2} VST)
                (dg:guard (create-capability-guard (SECURE)))
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|FVT|CALLER)))
                (rg:guard (create-capability-guard (P|FVT|REMOTE-GOV)))
            )
            (ref-P|RPS::P|A_AddIMP dg)
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "FVT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
            (ref-P|DPTF::P|A_AddIMP mg)
            (ref-P|SWPLC::P|A_AddIMP mg)
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )
    (defconst CT_FVT_RPS_PREC 48)
    (defconst FVT|DSA-ORACLE-KEY:string "GLOBAL")
    (defconst STREAM_EPOCH:time (time "1970-01-01T00:00:00Z")
        "Default stream-last-release for a lane with no live stream (irrelevant while stream-count = 0).")
    (defconst STREAM_MIN_UPS 10000000
        "Anti-degeneracy floor: min smallest-token-units released per second for a streamed inject. \
       \ Precision-normalized — the effective min rate is STREAM_MIN_UPS * 10^(-reward-decimals), so it is \
       \ uniform across tokens (a 24-dp token clears it with a tiny amount; a 12-dp token needs ~0.864/24h).")
    (defconst STREAM_MAX_DURATION 31536000
        "Max stream duration in seconds (365 days).")
    (defconst STREAM_MIN_DURATION 3600
        "Min stream duration in seconds (1 hour). duration = 0 means an INSTANT inject (unchanged path).")
    (defconst STREAM_MAX_LANES 49
        "Hard ceiling on concurrent streams per lane (7x7 grid). The per-account cap (URC_MaxStreamLanes, by \
       \ Elite tier of the FVT owner konto) is always <= this.")
    (defconst DSA_ORACLE_TTL 90000
        "Oracle validity window in seconds (25h = a daily oracle write + 1h overlap, so there is never a gap \
       \ between last-write-expired and next-write). At inject, a delegation member whose last oracle write is \
       \ older than this (now − oracle-ts > DSA_ORACLE_TTL) captures NOTHING (effective weight 0 ⇒ its whole \
       \ share routes to the royalty pool). Only consulted when the FVT's oracle-on flag is set.")
    (defconst SWEEP-CHUNK-GAS-BUDGET 2000000
        "Nominal per-tx gas envelope the sweep CC-batch chunk cap is sized against (backstop, not the optimizer).")
    (defconst SWEEP-GAS-PER-HOLDER 2000
        "Per-holder backstop for the re-score recompute (settle across every reward stream + ANK aggregate \
       \ refold + deb refresh + mirror resync). MEASURED (REPL/Kursan/AQP-scale-sweep.repl, final hoisted \
       \ code): gas(n) = 81,040 + 1,684*n on a single-score/single-stream FVT → ~1,139 holders fit 2M. Set to \
       \ 2,000 (slope + ~19% margin) → SWEEP-CHUNK-MAX = 1,000 (1,000 holders = 1.77M, headroom). NOT the \
       \ optimizer: the UI sizes real chunks by simulating (/local) against the true model-dependent gas (richer \
       \ FVTs settle across more streams → higher per-holder → simulate lower), and the node gas meter is the \
       \ real enforcement (an oversized chunk aborts atomically — submitter's gas, offset unchanged, retry smaller).")
    (defconst SWEEP-CHUNK-MAX (/ SWEEP-CHUNK-GAS-BUDGET SWEEP-GAS-PER-HOLDER)
        "1,000 holders/chunk — the UI's optimistic seed + a coarse safety ceiling; refined by simulation.")
    (defconst INJECT-FIX-CHUNK-GAS-BUDGET 2000000
        "Nominal per-tx gas envelope the inject-fix chunk cap is sized against (backstop, not the optimizer).")
    (defconst INJECT-FIX-GAS-PER-USER 6500
        "Per-stale-user backstop for the enforced-fresh deb-fix (settle across every reward stream + deb refresh \
       \ + mirror resync). MEASURED (REPL/Kursan/AQP-scale-inject.repl, final hoisted code): gas(n) = 199,096 + \
       \ 5,189*n on a single-score/single-stream FVT → ~347 users fit 2M. Set to 6,500 (slope + ~25% margin) → \
       \ INJECT-FIX-CHUNK-MAX = 307 (307 users = 1.79M, headroom). NOT the optimizer — the UI sizes real chunks \
       \ by simulating (/local) and the node gas meter is the real ceiling; an oversized chunk aborts atomically \
       \ (retry smaller). Richer FVTs → higher fixed + per-user → simulate lower.")
    (defconst INJECT-FIX-CHUNK-MAX (/ INJECT-FIX-CHUNK-GAS-BUDGET INJECT-FIX-GAS-PER-USER)
        "307 stale users/chunk — the UI's optimistic seed + a coarse safety ceiling; refined by simulation.")
    (defconst CT_FORCED_FIX_RATE:decimal 10.0)
    (defconst BAR                                       (CT_Bar))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (defconst GAS|ISSUE-FVT                         (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-fvt")))
    (defconst GAS|ADD-SCORE-ENTITY                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-score-entity")))
    (defconst GAS|ISSUE-MULTIPLET-FAMILY            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-multiplet")))
    (defconst GAS|TOGGLE-SCORE-ENTITY-LINK          (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|SET-MOSAIC                        (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|ADD-REWARD-LINK                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-reward-link")))
    (defconst GAS|TOGGLE-REWARD-LINK                (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|SET-QUALITY-SPLIT                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-COMMON-DENOMINATOR            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-SPLIT-MODE                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|INJECT                            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-inject")))
    (defconst GAS|COLLECT                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-collect")))
    (defconst GAS|UNSTALE                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "unstale")))
    (defconst CT_REWARD_KIND_PLAIN                      "PLAIN")
    (defconst CT_REWARD_KIND_MULTIPLET_BASE             "MULTIPLET_BASE")
    (defconst CT_REWARD_KIND_DOMINANCE_SPLIT            "DOMINANCE_SPLIT")
    (defconst CT_DOM_FORBIDDEN_PREFIXES:[string]        ["F|" "R|" "B|" "S|" "W|" "P|"])
    (defconst CT_REWARD_MODE_HOMOGENEOUS                "HOMOGENEOUS")
    (defconst CT_REWARD_MODE_HETEROGENEOUS              "HETEROGENEOUS")
    (defconst CT_SCORE_ENTITY_SCORE                     1)
    (defconst CT_SCORE_ENTITY_TRIPLET                   3)
    (defconst CT_FVT_NO_HUB                             -1)
    (defconst CT_MEMBERSHIP_MODE_BAR                    "BAR")
    (defconst CT_MEMBERSHIP_MODE_SCORE                  "SCORE")
    (defconst CT_MEMBERSHIP_MODE_TRUE_TRIPLET           "TRUE-TRIPLET")
    (defconst CT_MEMBERSHIP_MODE_STANDARD_TRIPLET       "STANDARD-TRIPLET")
    (defconst CT_SPLIT_MODE_STAKED                      "SPLIT|STAKED") 
    (defconst CT_SPLIT_MODE_TVL                         "SPLIT|TVL")    
    (defconst CT_SPLIT_MODE_NA                          "|")            
    (deftable FVT|T:{AcquisitionSchemasV11.FVT|Schema})                               
    (deftable FVT|T|VacateFreeze:{AcquisitionSchemasV11.FVT|VacateFreeze})            
    (deftable FVT|T|SweepProgress:{AcquisitionSchemasV11.FVT|SweepProgress})          
    (defcap SECURE ()
        true
    )
    (defcap FVT|C>RELEASE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer staked:decimal)
        @event
        (enforce
            (> staked 0.0)
            "No custodial sleeping position for that (pool, dpof, nonce, beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
            )
            (ref-DALOS::UEV_EnforceAccountExists executee)
            (let
                (
                    (supply:decimal (ref-DPOF::UR_NonceSupply dpof-id nonce))
                    (culled:decimal (at 0 (ref-VST::URC_CullMetaDataAmountWithObject dpof-id nonce)))
                )
                (enforce
                    (= supply culled)
                    (format "{} Nonce {} cannot be unsleeped yet" [dpof-id nonce])
                )
            )
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>REASSIGN-ORTO-BENEFICIARY
        (patron:string pool-id:string owner:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string staked:decimal)
        @event
        (enforce
            (> staked 0.0)
            "No position for that (pool, dpof, nonce, owner, current beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
            (ref-DALOS::UEV_EnforceAccountExists new-beneficiary)
            (ref-DALOS::UEV_EnforceAccountType new-beneficiary false)
            (enforce
                (!= current-beneficiary new-beneficiary)
                "Reassignment must name a different beneficiary"
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY
        (patron:string pool-id:string owner:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string staked:integer)
        @event
        (enforce
            (> staked 0)
            "No position for that (pool, collectable, nonce, owner, current beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
            (ref-DALOS::UEV_EnforceAccountExists new-beneficiary)
            (ref-DALOS::UEV_EnforceAccountType new-beneficiary false)
            (enforce
                (!= current-beneficiary new-beneficiary)
                "Reassignment must name a different beneficiary"
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
        (patron:string pool-id:string owner:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string staked:decimal rollup:decimal)
        @event
        (enforce
            (fold (and) true [(> amount 0.0) (<= amount staked) (<= amount rollup)])
            "Invalid amount: must be positive and not exceed the current staked/rollup balance"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner)
            (ref-DALOS::UEV_EnforceAccountExists new-beneficiary)
            (ref-DALOS::UEV_EnforceAccountType new-beneficiary false)
            (enforce
                (!= current-beneficiary new-beneficiary)
                "Reassignment must name a different beneficiary"
            )
            (compose-capability (P|SECURE-CALLER))
        )
    )
    (defcap FVT|C>CLEAR-POOL-SWEEP
        (patron:string pool-id:string)
        @event
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ISSUE-FVT
        (fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
            )
            (enforce
                (fold (and) true
                    [
                        (>= fvt-class 0)
                        (<= fvt-class 2)
                        (not (ref-RPS::URC_FvtExists fvt-id))
                    ]
                )
                "Invalid FVT issue: fvt-class must be 0..2 and fvt-name must be unused"
            )
            (if (= fvt-class 0)
                (enforce
                    (fold (and) true
                        [
                            (!= common-denominator BAR)
                            (!= common-denominator "|")
                        ]
                    )
                    "Farm FVT requires a full native DPTF common-denominator"
                )
                (enforce (= common-denominator "|") "Vault/Treasury FVT common-denominator must be |")
            )
            (if (= fvt-class 0)
                (ref-DPTF::UEV_id common-denominator)
                true
            )
            (ref-U|ATS::UEV_AutostakeIndex fvt-name)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DALOS::UEV_EnforceAccountType owner-konto false)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>ROTATE-OWNERSHIP-FVT (executor:string fvt-id:string new-owner-konto:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-now:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-change-owner:bool (UR_FVT|CanChangeOwner fvt-id))
            )
            (enforce
                (and can-change-owner (!= new-owner-konto owner-now))
                "FVT owner rotation requires can-change-owner true and a distinct new owner-konto"
            )
            (enforce (= executor owner-now)
                (format "Executor {} is not the current owner of FVT {} (owner is {})"
                    [executor fvt-id owner-now]))
            (ref-DALOS::CAP_EnforceAccountOwnership owner-now)
            (ref-DALOS::UEV_EnforceAccountType new-owner-konto false)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>CONTROL-FVT (executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
            )
            (enforce can-upgrade "FVT control update requires can-upgrade true")
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>SET-COMMON-DENOMINATOR (executor:string fvt-id:string common-denominator:string)
        @event
        (UEV_ExecutorIzFvtOwner executor fvt-id)
        (UEV_SetCommonDenominatorContext fvt-id common-denominator)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>SET-MOSAIC (executor:string fvt-id:string mosaic:bool)
        @event
        (UEV_ExecutorIzFvtOwner executor fvt-id)
        (UEV_SetMosaicContext fvt-id mosaic)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ADD-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id
                    swpair ghost-weight fvt-owner)
                (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id)
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>RECOMPUTE-MEMBER-COUNTS (patron:string fvt-id:string)
        @event
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ISSUE-FROM-LATCHED-TEMPLATE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                "Only a farm has a template to build from")
            (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                "A delegation vault carries its own template -- open an agency instead")
            (enforce (ref-RPS::URC_FvtIzLatched fvt-id)
                "This farm has no template yet -- nothing to build from")
            (enforce (URC_FarmTemplateBuildable fvt-id)
                "This farm's template names no exemplar to build from")
            (compose-capability (SECURE))
        )
    )
    (defcap FVT|C>LATCH-FARM-TEMPLATE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    "Only a farm takes a template -- vaults and treasuries are single-user")
                (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                    "A delegation vault has its own template -- this is for ordinary farms")
                (enforce (not (ref-RPS::URC_FvtIzLatched fvt-id))
                    "This farm is already latched -- clear the template first, which needs it empty")
                (enforce (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)
                    "Farm member counters disagree with the membership: run AQP-FVT|CC_RecomputeMemberCounts first")
                (enforce (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 1)
                    "Latching takes the template from the farm's ONE enabled member: add exactly one first")
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>CLEAR-FARM-TEMPLATE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                    "A delegation vault has its own template -- this is for ordinary farms")
                (enforce (ref-RPS::URC_FvtIzLatched fvt-id)
                    "This farm has no template to clear")
                (enforce (ref-RPS::URC_FvtMemberCountsCoherent fvt-id)
                    "Farm member counters disagree with the membership: run AQP-FVT|CC_RecomputeMemberCounts first")
                (enforce (= (ref-RPS::URC_FvtEnabledMemberCount fvt-id) 0)
                    "Disable every member before clearing the template")
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>REGISTER-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                "Only a farm admits other accounts' scores -- vaults and treasuries are single-user")
            (enforce (not (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id))
                "This score is already registered with this farm and awaiting a decision")
            (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id
                swpair ghost-weight executor)
            (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id)
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ADMIT-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (registrant:string (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (!= registrant BAR)
                    "No standing registration for this score on this farm")
                (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id
                    swpair ghost-weight registrant)
                (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id)
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>REJECT-SCORE-ENTITY (executor:string fvt-id:string score-entity-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            (enforce (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id)
                "No standing registration for this score on this farm")
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>WITHDRAW-SCORE-ENTITY (executor:string fvt-id:string score-entity-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (registrant:string (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                )
                (enforce (!= registrant BAR)
                    "No standing registration for this score on this farm")
                (enforce (= executor registrant)
                    "Only the account that registered this score may withdraw it")
                (ref-DALOS::CAP_EnforceAccountOwnership registrant)
            )
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>LATCH-STREAM-ELIGIBLE (executor:string fvt-id:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce (not (UR_FVT|StreamEligible fvt-id))
                "FVT is already stream-eligible — the latch is one-way")
            (map
                (lambda (m:string)
                    (UEV_DriftLockedScoreEntity (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id m) m)
                )
                (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id)
            )
            (compose-capability (SECURE))
        )
    )
    (defcap FVT|C>ISSUE-MULTIPLET-FAMILY
        (
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (UEV_IssueMultipletFamilyContext token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>TOGGLE-SCORE-ENTITY-LINK
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-entity-id) "ScoreEntityLink row must exist")
            (enforce (= score-entity-type (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)) "score-entity-type mismatch")
            (if enabled (UEV_StreamEligibleMemberOk fvt-id score-entity-type score-entity-id) true)
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>ADD-REWARD-LINK
        (executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool reward-kind:string multiplet-family-id:string dominance-split:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-RPS::UEV_AddRewardLinkContext fvt-id (at 0 reward-dptf-ids) reward-kind multiplet-family-id)
        (compose-capability (SECURE))
    )
    )
    (defcap FVT|C>SET-QUALITY-SPLIT
        (executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-RPS::UEV_QualitySplitContext fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
        (compose-capability (SECURE))
    )
    )
    (defcap FVT|C>SET-SPLIT-MODE (executor:string fvt-id:string split-mode:string)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce
                (and (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                     (or (= split-mode CT_SPLIT_MODE_STAKED) (= split-mode CT_SPLIT_MODE_TVL)))
                "Split-mode: farm (class 0) only, value must be SPLIT|STAKED or SPLIT|TVL")
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>SET-MIN-INJECT-AMOUNT (executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (> min-inject-amount 0.0) "Minimum inject amount must be positive")
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>TOGGLE-REWARD-LINK (executor:string fvt-id:string reward-dptf-id:string enabled:bool)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>UNSTALED
        (op:string subject:string lane:string fixed-count:integer penalized:bool)
        @event
        true
    )
    (defcap FVT|C>INJECT
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @event
        (UEV_InjectContext patron fvt-id reward-dptf-id amount)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|C>INJECT-STREAM
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        @event
        (UEV_InjectContext patron fvt-id reward-dptf-id amount)
        (UEV_StreamParams reward-dptf-id amount duration)
        (enforce (UR_FVT|StreamEligible fvt-id)
            "FVT is not stream-eligible: the owner must latch it (AQP-FVT|CC_LatchStreamEligible) after making every member drift-locked — use an instant inject instead, which fixes staleness inline")
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|C>INJECT-FIX (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
        (enforce (and (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id))
            "Reward link row must exist and be enabled for a fix pass")
        (enforce (and (> chunk 0) (<= chunk INJECT-FIX-CHUNK-MAX))
            "Inject-fix chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    )
    (defcap FVT|C>UNSTALE-ALL (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
        (enforce (and (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id))
            "Reward link row must exist and be enabled for an unstale pass")
        (enforce (and (> chunk 0) (<= chunk INJECT-FIX-CHUNK-MAX))
            "Unstale chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    )
    (defcap FVT|C>SWEEP-REVOKE (patron:string executor:string anchor-id:string)
        @event
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::UEV_ExecutorIzAnchorAuthority executor anchor-id)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>COLLECT
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @event
        (UEV_CollectContext patron fvt-id score-entity-type score-entity-id reward-dptf-id)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|XE>SWEEP-BRACKET (anchor-id:string)
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>SWEEP-DRAIN (patron:string anchor-id:string chunk:integer)
        @event
        (enforce (UR_FVT|SweepActive anchor-id) "No active sweep for this anchor")
        (enforce (and (> chunk 0) (<= chunk SWEEP-CHUNK-MAX))
            "Sweep chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>UNSTALE-MY-SCORES (executor:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>TRUE-FUNGIBLE-STAKE-FLOW
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (pool-class-ok:bool (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id))
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (dptf-pool-ok:bool (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
            )
            (enforce pool-class-ok "Invalid pool-id: TF stake requires aqp-class 0 or 1")
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            (enforce dptf-pool-ok "Invalid dptf-id: leg does not match pool canonical asset")
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                true
            )
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (ref-RPS::UEV_TrueFungibleStakeNotReserved dptf-id)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>ORTO-FUNGIBLE-STAKE-FLOW
        (pool-id:string owner-id:string tracker-owner:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (mx-earning:bool
                    (and (ref-SCR::URC_OrtoDpofIsSpecialLeg dpof-id)
                         (ref-SCR::URC_OrtoDpofUsesSleepingMultiplier dpof-id)))
                (custodial:bool (= tracker-owner AQP|SC_NAME))
                (all-matured:bool
                    (if (and (not direction) mx-earning)
                        (fold (and) true
                            (map (lambda (n:integer)
                                     (<= (ref-SCR::URC_SCR|LiveRemainingTerm dpof-id n) 0.0))
                                 nonces))
                        true))
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a)])
                "Invalid nonces / nonce-amounts: equal positive length required"
            )
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                true
            )
            (if direction
                (enforce (not custodial)
                    "Invalid stake path: pool custody is retired -- the staker owns the position and the maturity lock holds it to term")
                true
            )
            (enforce all-matured
                "A sleeping position that earns a duration multiplier cannot be unstaked before its release date")
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (compose-capability (SECURE))
        )
    )
    )
    (defcap FVT|C>COLLECTABLE-STAKE-FLOW
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
                (class-ok:bool (ref-AQP::URC_StakeCollectablePoolClassOk pool-id son))
                (collectable-ok:bool (ref-AQP::URC_StakeCollectableMatchesPool pool-id collectable-id))
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            (enforce class-ok "Invalid pool-id: collectable son does not match pool aqp-class")
            (enforce collectable-ok "Invalid collectable-id: leg does not match pool canonical asset")
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a)])
                "Invalid nonces / nonce-amounts: equal positive length required"
            )
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                (ref-AQP::UEV_DelegationFloorOk pool-id owner-id collectable-id nonces nonce-amounts)
            )
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (compose-capability (SECURE))
        )
    )
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_AqpScName:string
        ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defun UDC_FVT|Schema:object{AcquisitionSchemasV11.FVT|Schema}
        (
            can-upgrade:bool
            can-change-owner:bool
            common-denominator:string
            oracle-on:bool
            stream-eligible:bool
            fvt-id:string
        )
        {"can-upgrade"              : can-upgrade
        ,"can-change-owner"         : can-change-owner
        ,"common-denominator"       : common-denominator
        ,"oracle-on"                : oracle-on
        ,"stream-eligible"          : stream-eligible
        ,"fvt-id"                   : fvt-id}
    )
    (defun UDC_FVT|RewardAggregate:object{AcquisitionSchemasV11.FVT|RewardAggregate}
        (
            fvt-class:integer
            owner-konto:string
            mosaic:bool
            membership-mode:string
            split-mode:string
            total-ghost-tvl-weight:decimal
            total-base-score:decimal
            total-boosted-score:decimal
            total-deb-score:decimal
            total-nzs-count:integer
            earning-leg-count:integer
            enabled-reward-count:integer
            member-link-count:integer
            dsa-family-id:string
            dsa-unit-score:integer
            fvt-id:string
        )
        {"fvt-class"                : fvt-class
        ,"owner-konto"              : owner-konto
        ,"mosaic"                   : mosaic
        ,"membership-mode"          : membership-mode
        ,"split-mode"               : split-mode
        ,"total-ghost-tvl-weight"   : total-ghost-tvl-weight
        ,"total-base-score"         : total-base-score
        ,"total-boosted-score"      : total-boosted-score
        ,"total-deb-score"          : total-deb-score
        ,"total-nzs-count"          : total-nzs-count
        ,"earning-leg-count"        : earning-leg-count
        ,"enabled-reward-count"     : enabled-reward-count
        ,"member-link-count"        : member-link-count
        ,"dsa-family-id"            : dsa-family-id
        ,"dsa-unit-score"           : dsa-unit-score
        ,"fvt-id"                   : fvt-id}
    )
    (defun UC_NameFromScoreId:string (score-id:string)
        (take (- (length score-id) 13) score-id)
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UR_FVT|Fvt:object{AcquisitionSchemasV11.FVT|Schema} (fvt-id:string)
        (read FVT|T fvt-id)
    )
    (defun UR_FVT|CanUpgrade:bool (fvt-id:string)
        (at "can-upgrade" (read FVT|T fvt-id ["can-upgrade"]))
    )
    (defun UR_FVT|CanChangeOwner:bool (fvt-id:string)
        (at "can-change-owner" (read FVT|T fvt-id ["can-change-owner"]))
    )
    (defun UR_FVT|VacateFrozen:bool (fvt-id:string)
        (with-default-read FVT|T|VacateFreeze fvt-id
            {"frozen": false}
            {"frozen":= frozen}
            frozen
        )
    )
    (defun UR_FVT|SweepProgress:object{AcquisitionSchemasV11.FVT|SweepProgress} (anchor-id:string)
        (with-default-read FVT|T|SweepProgress anchor-id
            {"total": 0, "offset": 0, "active": false}
            {"total" := t, "offset" := o, "active" := a}
            {"total": t, "offset": o, "active": a}
        )
    )
    (defun UR_FVT|SweepActive:bool (anchor-id:string)
        (at "active" (UR_FVT|SweepProgress anchor-id))
    )
    (defun UR_FVT|CommonDenominator:string (fvt-id:string)
        (at "common-denominator" (read FVT|T fvt-id ["common-denominator"]))
    )
    (defun UR_FVT|StreamEligible:bool (fvt-id:string)
        (at "stream-eligible" (read FVT|T fvt-id ["stream-eligible"]))
    )
    (defun UR_FVT|OracleOn:bool (fvt-id:string)
        (at "oracle-on" (read FVT|T fvt-id ["oracle-on"]))
    )
    (defun UR_FVT|FvtId:string (fvt-id:string)
        (at "fvt-id" (read FVT|T fvt-id ["fvt-id"]))
    )
    (defun URC_ScoreClassMatchesFvtClass:bool (fvt-class:integer score-class:integer)
        (if (= fvt-class 0)
            (= score-class 0)
            (if (= fvt-class 1)
                (or (= score-class 1) (= score-class 2))
                (if (= fvt-class 2)
                    (or (= score-class 3) (= score-class 4))
                    false
                )
            )
        )
    )
    (defun URC_ResolveScoreEntitySwpair:string
        (score-entity-type:integer score-entity-id:string fvt-class:integer)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-SWP:module{SwapperV5} SWP)
                (sentinel:string "|")
                (pool-score-id:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                        score-entity-id
                    )
                )
                (pool-id:string (ref-SCR::UR_SCR|ScoreAqpoolLink pool-score-id))
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
                (aqp-class:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
            )
            (if (= fvt-class 0)
                (if (= aqp-class 0)
                    (ref-SWP::UR_GetLpSwpair asset-id)
                    sentinel
                )
                sentinel
            )
        )
    )
    (defun URC_ResolvePoolScoreId:string (score-entity-type:integer score-entity-id:string)
        (let 
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_SCORE)
                (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)
                (ref-SCR::UR_SCR|ScoreAqpoolLink
                    (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                )
            )
        )
    )
    (defun URC_ScoreEntityRungTemplateFields:[object]
        (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (map
                (lambda (sid:string)
                    { "score-entity-type" : score-entity-type
                    , "precision"         : (ref-SCR::UR_SCR|ScorePrecision sid)
                    , "mx-frozen"         : (ref-SCR::UR_SCR|ScoreMxFrozen sid)
                    , "mx-sleeping"       : (ref-SCR::UR_SCR|ScoreMxSleeping sid)
                    , "mx-hibernated"     : (ref-SCR::UR_SCR|ScoreMxHibernated sid)
                    , "boosted"           : (!= (ref-SCR::UR_SCR|ScoreBoostClassLink sid) BAR)
                    , "deb-boost"         : (ref-SCR::UR_SCR|ScoreDebBoost sid)
                    })
                (ref-SCR::URC_ScoreEntityMemberIds score-entity-id))
        )
    )
    (defun URCi_Issue:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|C_Issue" "issue-fvt")
                owner-konto (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_LatchStreamEligible" "setup")
                (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueStoa:decimal ()
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UC_StoaPrice "issue-fvt")
        ))
    (defun URCi_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|C_IssueMultipletFamily" "issue-multiplet")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_UnstaleMyScores" "unstale")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun UEV_ExecutorIzFvtOwner (executor:string fvt-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (enforce (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (format "Executor {} is not the owner of FVT {} (owner is {})"
                    [executor fvt-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)]))
        )
    )
    (defun UEV_SetMosaicContext (fvt-id:string mosaic:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
            )
            (enforce can-upgrade "FVT mosaic update requires can-upgrade true")
            (enforce
                (= (ref-RPS::UR_FVT|MemberLinkCount fvt-id) 0)
                "Cannot change mosaic while ScoreEntityLink rows exist"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
        )
    )
    )
    (defun UEV_DriftLockedScoreEntity (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (enforce
                    (fold (and) true
                        [
                            (ref-SCR::UR_SCR|ScoreDriftLocked (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                            (ref-SCR::UR_SCR|ScoreDriftLocked (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                            (ref-SCR::UR_SCR|ScoreDriftLocked (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                        ]
                    )
                    "Every leg of the triplet must be drift-locked (AQP-SCR|C_LockScoreDrift) — a streaming FVT admits no member whose weight can move between stakes"
                )
                (enforce
                    (ref-SCR::UR_SCR|ScoreDriftLocked score-entity-id)
                    "Score must be drift-locked (AQP-SCR|C_LockScoreDrift) — a streaming FVT admits no member whose weight can move between stakes"
                )
            )
        )
    )
    (defun UEV_StreamEligibleMemberOk (fvt-id:string score-entity-type:integer score-entity-id:string)
        (if (UR_FVT|StreamEligible fvt-id)
            (UEV_DriftLockedScoreEntity score-entity-type score-entity-id)
            true
        )
    )
    (defun UEV_FarmTemplateExemplarUniform (score-entity-type:integer score-entity-id:string)
        (let
            (
                (rungs:[object]
                    (URC_ScoreEntityRungTemplateFields score-entity-type score-entity-id))
            )
            (enforce
                (fold (and) true
                    (map (lambda (rung:object) (= (at 0 rungs) rung)) rungs))
                "Farm template: a triplet exemplar's rungs must agree on precision, multipliers, boost presence and deb-boost before it can be latched")
        )
    )
    (defun UEV_FarmMembershipOk
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (if (or (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    (!= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR))
                true
                (if (ref-RPS::URC_FvtIzLatched fvt-id)
                    (let
                        (
                            (tpl:object (ref-RPS::URC_FarmTemplateFields fvt-id))
                        )
                        (enforce
                            (fold (and) true
                                (map (lambda (rung:object) (= tpl rung))
                                    (URC_ScoreEntityRungTemplateFields
                                        score-entity-type score-entity-id)))
                            "Farm template: this score's shape does not match the one this farm was latched to -- EVERY rung of a triplet is compared, not only silver")
                    )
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
    (defun UEV_AddScoreEntityContext
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        ))
    (defun UEV_AddScoreEntityScoreContext
        (fvt-id:string score-id:string swpair:string ghost-weight:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (UEV_AddScoreEntityScoreContextFor fvt-id score-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        ))
    (defun UEV_AddScoreEntityTripletContext
        (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (UEV_AddScoreEntityTripletContextFor fvt-id triplet-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        ))
    (defun UEV_AddScoreEntityContextFor
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal claimant:string)
        (if (= score-entity-type CT_SCORE_ENTITY_SCORE)
            (UEV_AddScoreEntityScoreContextFor fvt-id score-entity-id swpair ghost-weight claimant)
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (UEV_AddScoreEntityTripletContextFor fvt-id score-entity-id swpair ghost-weight claimant)
                (enforce false "score-entity-type must be 1 (score) or 3 (triplet)")
            )
        )
    )
    (defun UEV_AddScoreEntityScoreContextFor
        (fvt-id:string score-id:string swpair:string ghost-weight:decimal claimant:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                (score-owner:string (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
                (score-class:integer (ref-SCR::UR_SCR|ScoreClass score-id))
                (fvt-link:string (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                (aqpool-link:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
                (lp-denom:string (ref-SCR::UR_SCR|ScoreLpDenominator score-id))
                (common-denom:string (UR_FVT|CommonDenominator fvt-id))
                (expected-swpair:string (URC_ResolveScoreEntitySwpair CT_SCORE_ENTITY_SCORE score-id fvt-class))
            )
            (enforce (= score-owner claimant) "Score owner must match the account offering it")
            (enforce
                (or (ref-RPS::UR_FVT|Mosaic fvt-id)
                    (let
                        (
                            (mode:string (ref-RPS::UR_FVT|MembershipMode fvt-id))
                        )
                        (or (= mode CT_MEMBERSHIP_MODE_BAR) (= mode CT_MEMBERSHIP_MODE_SCORE))
                    ))
                "Non-mosaic FVT locked to score membership only")
            (enforce
                (fold (and) true
                    [(not (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-id))
                     (= fvt-link BAR) (!= aqpool-link BAR)
                     (URC_ScoreClassMatchesFvtClass fvt-class score-class)
                     (= swpair expected-swpair)])
                "Invalid AddScoreEntity score: row exists, links, class, or swpair mismatch")
            (if (= fvt-class 0)
                (enforce (fold (and) true [(= lp-denom common-denom) (> ghost-weight 0.0)])
                    "Farm score: lp-denominator and ghost weight required")
                (enforce (fold (and) true [(= swpair "|") (= ghost-weight 0.0)])
                    "Vault/Treasury score: swpair | and zero ghost weight"))
        )
    )
    )
    (defun UEV_AddScoreEntityTripletContextFor
        (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal claimant:string)
        (let ((ref-SCR:module{AcquisitionScoresV17} AQP-SCORE))
            (enforce (ref-SCR::URC_TripletExists triplet-id) "Triplet must be issued in AQP-SCORE"))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
                (triplet-cat:string (ref-SCR::UR_SCR|TripletCategory triplet-id))
                (is-true-triplet:bool (ref-SCR::UR_SCR|TripletTrueTriplet triplet-id))
                (silver-owner:string (ref-SCR::UR_SCR|ScoreOwnerKonto silver-id))
                (silver-aqpool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id))
                (common-denom:string (UR_FVT|CommonDenominator fvt-id))
                (silver-lp-denom:string (ref-SCR::UR_SCR|ScoreLpDenominator silver-id))
                (expected-swpair:string (URC_ResolveScoreEntitySwpair CT_SCORE_ENTITY_TRIPLET triplet-id fvt-class))
            )
            (enforce (ref-SCR::URC_TripletCategoryMatchesFvtClass triplet-cat fvt-class) "Triplet category must match FVT class")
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
            (enforce
                (fold (and) true
                    [(= silver-owner claimant)
                     (not (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id triplet-id))
                     (!= silver-aqpool BAR) (= swpair expected-swpair)
                     (= (ref-SCR::UR_SCR|ScoreFvtLink bronze-id) BAR)
                     (= (ref-SCR::UR_SCR|ScoreFvtLink silver-id) BAR)
                     (= (ref-SCR::UR_SCR|ScoreFvtLink golden-id) BAR)])
                "Invalid AddScoreEntity triplet: row exists, links, or swpair mismatch")
            (if (= fvt-class 0)
                (enforce (fold (and) true [(= silver-lp-denom common-denom) (> ghost-weight 0.0)])
                    "Farm triplet: lp-denominator and ghost weight required")
                (enforce (fold (and) true [(= swpair "|") (= ghost-weight 0.0)])
                    "Vault/Treasury triplet: swpair | and zero ghost weight"))
        )
    )
    )
    (defun UEV_IssueMultipletFamilyContext
        (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            (enforce
                (fold (and) true
                    [
                        (not (ref-ATS::UR_Hibernate ats-0-1-id))
                        (not (ref-ATS::UR_Hibernate ats-1-2-id))
                    ]
                )
                "MultipletFamily requires Hibernation OFF on both ATS pairs: the collect ladder can only Coil/Curl"
            )
            (enforce
                (ref-DPTF::URC_IzRBTg ats-0-1-id token-1-id)
                "MultipletFamily token-1 must be reward-bearing on first ATS pair (Coil output)"
            )
            (enforce
                (ref-DPTF::URC_IzRBTg ats-1-2-id token-2-id)
                "MultipletFamily token-2 must be reward-bearing on second ATS pair (Curl output)"
            )
            (enforce
                (fold (and) true
                    [
                        (!= token-0-id token-1-id)
                        (!= token-1-id token-2-id)
                        (!= token-0-id token-2-id)
                        (!= ats-0-1-id BAR)
                        (!= ats-1-2-id BAR)
                        (!= ats-0-1-id ats-1-2-id)
                    ]
                )
                "Invalid MultipletFamily issue: tokens and ATS pairs must be distinct"
            )
            (ref-DPTF::UEV_id token-0-id)
            (ref-DPTF::UEV_id token-1-id)
            (ref-DPTF::UEV_id token-2-id)
            (ref-ATS::UEV_id ats-0-1-id)
            (ref-ATS::UEV_id ats-1-2-id)
            (ref-ATS::UEV_RewardTokenExistance ats-0-1-id token-0-id true)
            (ref-ATS::UEV_RewardTokenExistance ats-1-2-id token-1-id true)
        )
    )
    (defun UEV_InjectContext
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
            (enforce (> amount 0.0) "Inject amount must be positive")
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id) "Reward token is disabled for inject")
            (enforce
                (>= amount (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id reward-dptf-id))
                "Inject amount is below this lane's minimum"
            )
            (ref-DALOS::UEV_EnforceAccountExists patron)
            (ref-DPTF::UEV_id reward-dptf-id)
            (ref-DPTF::UEV_Amount reward-dptf-id amount)
        )
    )
    )
    (defun UEV_StreamParams:bool
        (reward-dptf-id:string amount:decimal duration:integer)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (reward-dec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                (min-rate:decimal (/ (dec STREAM_MIN_UPS) (dec (^ 10 reward-dec))))
                (rate:decimal (/ amount (dec duration)))
            )
            (enforce
                (fold (and) true
                    [ (>= duration STREAM_MIN_DURATION)
                      (<= duration STREAM_MAX_DURATION)
                      (>= rate min-rate) ])
                "FVT|Stream: duration must be 1h..365d and rate >= STREAM_MIN_UPS/sec (raise amount or shorten duration)")
        )
    )
    (defun UEV_CollectContext
        (patron:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (reward-kind:string (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
                (pool-id:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)))
            )
            (enforce (not (ref-AQP::UR_AQP|PoolSweepInProgress pool-id))
                "Collect is frozen while a re-score sweep is in progress on this pool")
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-entity-id) "ScoreEntityLink row must exist")
            (enforce (= score-entity-type (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)) "score-entity-type mismatch")
            (if (and (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE) (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (enforce
                    (fold (and) true
                        [
                            (!= (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id) BAR)
                            (ref-RPS::URC_MultipletFamilyExists (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                            (ref-RPS::UR_FVT-MF|Active (ref-RPS::UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                        ]
                    )
                    "MULTIPLET_BASE collect requires active MultipletFamily on global row"
                )
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership patron)
            (ref-DPTF::UEV_id reward-dptf-id)
        )
    )
    )
    (defun UEV_SetCommonDenominatorContext (fvt-id:string common-denominator:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
            )
            (enforce can-upgrade "SetCommonDenominator requires can-upgrade true")
            (enforce (= fvt-class 0) "SetCommonDenominator applies to farm (class 0) FVT only")
            (enforce
                (not (ref-RPS::URC_FvtHasScoreEntityLinks fvt-id))
                "Cannot change common-denominator after ScoreEntityLink rows exist"
            )
            (enforce
                (fold (and) true
                    [
                        (!= common-denominator BAR)
                        (!= common-denominator "|")
                    ]
                )
                "common-denominator must be a full native DPTF id"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DPTF::UEV_id common-denominator)
        )
    )
    )
    (defun WI_Fvt:string
        (fvt-id:string row:object{AcquisitionSchemasV11.FVT|Schema})
        (require-capability (SECURE))
        (insert FVT|T fvt-id row)
    )
    (defun WU2_Fvt|Control:string
        (fvt-id:string can-upgrade:bool can-change-owner:bool)
        (require-capability (SECURE))
        (update FVT|T fvt-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    (defun WU_Fvt|CommonDenominator:string
        (fvt-id:string common-denominator:string)
        (require-capability (SECURE))
        (update FVT|T fvt-id {"common-denominator": common-denominator})
    )
    (defun WU_FvtVacateFreeze:string (fvt-id:string frozen:bool)
        (require-capability (SECURE))
        (write FVT|T|VacateFreeze fvt-id {"frozen": frozen})
    )
    (defun WU_FvtSweepProgress:string (anchor-id:string total:integer offset:integer active:bool)
        (require-capability (SECURE))
        (write FVT|T|SweepProgress anchor-id {"total": total, "offset": offset, "active": active})
    )
    (defun WU_Fvt|OracleOn:string
        (fvt-id:string oracle-on:bool)
        (require-capability (SECURE))
        (update FVT|T fvt-id {"oracle-on": oracle-on})
    )
    (defun WU_Fvt|StreamEligible:string
        (fvt-id:string)
        (require-capability (SECURE))
        (update FVT|T fvt-id {"stream-eligible": true})
    )
    (defun XI_IssueFvt:string
        (fvt-id:string fvt-class:integer owner-konto:string common-denominator:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (WI_Fvt fvt-id
            (UDC_FVT|Schema true true common-denominator false false fvt-id)
        )
        (ref-RPS::XE_FvtRewardAggregate fvt-id
            (UDC_FVT|RewardAggregate fvt-class owner-konto true CT_MEMBERSHIP_MODE_BAR
                (if (= fvt-class 0) CT_SPLIT_MODE_STAKED CT_SPLIT_MODE_NA)
                0.0 0.0 0.0 0.0 0 0 0 0 BAR 0 fvt-id)
        )
    )
    )
    (defun XI_LatchStreamEligible:string
        (fvt-id:string)
        (WU_Fvt|StreamEligible fvt-id)
    )
    (defun XI_Control:string
        (fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (WU2_Fvt|Control fvt-id new-can-upgrade new-can-change-owner)
        fvt-id
    )
    (defun XI_SetCommonDenominator:string
        (fvt-id:string common-denominator:string)
        (WU_Fvt|CommonDenominator fvt-id common-denominator)
    )
    (defun XI_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (total-dptf-amount:decimal (ref-AQP::UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
                (ico-ank:object{IgnisCollectorV4.OutputCumulator}
                    (ref-ANK::XE_UpdateTrueFungibleUserAnchorValues beneficiary-id dptf-id total-dptf-amount)
                )
                (ico-aqp:object{IgnisCollectorV4.OutputCumulator}
                    (ref-AQP::XB_SetBenDptfAnkSyncCount beneficiary-id dptf-id)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico-ank ico-aqp] [])
        )
    )
    (defun XI_RefreshCollectableStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if son
                (ref-ANK::XE_UpdateSemiFungibleUserAnchorValues
                    beneficiary-id collectable-id nonces nonce-amounts direction
                )
                (ref-ANK::XE_UpdateNonFungibleUserAnchorValues
                    beneficiary-id collectable-id nonces direction
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (ref-IGNIS::UDC_LegCumulator "stake-anchor-refresh" AQP|SC_NAME)
                    (ref-AQP::XB_SetBenCollectableAnkSyncCount beneficiary-id collectable-id son)
                ]
                []
            )
        )
    )
    (defun XE_SweepBegin:string (anchor-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-BRACKET anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (score-ids:[string]
                        (ref-ANK::UR_BC|ScoreLinks (ref-ANK::UR_ANK|BoostClassId anchor-id)))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                (format "Sweep begun for anchor {}: froze {} affected pool(s), anchor swept-revoked." [anchor-id (length score-ids)])
            )
        )
    )
    (defun XE_SweepEnd:string (anchor-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-BRACKET anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (score-ids:[string]
                        (ref-ANK::UR_BC|ScoreLinks (ref-ANK::UR_ANK|BoostClassId anchor-id)))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                (format "Sweep ended for anchor {}: unfroze {} affected pool(s)." [anchor-id (length score-ids)])
            )
        )
    )
    (defun XE_SetFvtVacateFrozen:string (fvt-id:string frozen:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_FvtVacateFreeze fvt-id frozen)
        )
    )
    (defun XE_SetFvtOracleOn:string (fvt-id:string oracle-on:bool)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_Fvt|OracleOn fvt-id oracle-on)
        )
    )
    (defun XE_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
        )
    )
    (defun XE_RefreshCollectableStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RefreshCollectableStakeAnchors
                beneficiary-id collectable-id son nonces nonce-amounts direction
            )
        )
    )
    (defun XB_FvtInject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (ref-RPS::XE_FvtInjectCore "MTX-AQP|2|CC_Inject" patron executor fvt-id reward-dptf-id amount)
        )
    )
    )
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
        (P|UEV_IMC)
        (with-capability (FVT|C>ISSUE-FVT fvt-name executor fvt-class common-denominator)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueStoa))
                (XI_IssueFvt fvt-id fvt-class executor common-denominator)
                (URCi_Issue executor [fvt-id])
            )
        )
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ico:object{IgnisCollectorV4.OutputCumulator} (ref-RPSC::URCi_RotateOwnership fvt-id))
            )
            (with-capability (FVT|C>ROTATE-OWNERSHIP-FVT executor fvt-id executee)
                (ref-RPS::XE_RotateOwnership fvt-id executee)
            )
            ico
        )
    )
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (with-capability (FVT|C>CONTROL-FVT executor fvt-id new-can-upgrade new-can-change-owner)
                (XI_Control fvt-id new-can-upgrade new-can-change-owner)
            )
            (ref-RPSC::URCi_Control fvt-id)
        )
    )
    )
    (defun C_SetCommonDenominator:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string common-denominator:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-COMMON-DENOMINATOR executor fvt-id common-denominator)
                (XI_SetCommonDenominator fvt-id common-denominator)
            )
            (ref-RPSC::URCi_SetCommonDenominator fvt-id [fvt-id])
        )
    )
    )
    (defun C_SetMosaic:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string mosaic:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-MOSAIC executor fvt-id mosaic)
                (ref-RPS::XE_SetMosaic fvt-id mosaic)
            )
            (ref-RPSC::URCi_SetMosaic fvt-id [fvt-id])
        )
    )
    )
    (defun C_SetSplitMode:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string split-mode:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-SPLIT-MODE executor fvt-id split-mode)
                (ref-RPS::XE_SetSplitMode fvt-id split-mode)
            )
            (ref-RPSC::URCi_SetSplitMode fvt-id [fvt-id split-mode])
        )
    )
    )
    (defun C_AddScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (P|UEV_IMC)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                    (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (swpair:string (URC_ResolveScoreEntitySwpair score-entity-type score-entity-id fvt-class))
                    (ghost-weight:decimal (ref-RPS::URC_ResolveScoreEntityGhostWeight score-entity-type score-entity-id fvt-class swpair))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                (with-capability (FVT|C>ADD-SCORE-ENTITY executor fvt-id score-entity-type score-entity-id swpair ghost-weight)
                    (XI_AdmitMember fvt-id score-entity-type score-entity-id swpair ghost-weight)
                )
                (ref-RPSC::URCi_AddScoreEntity fvt-id [fvt-id score-entity-id])
            )
        )
        ))
    (defun XI_AdmitMember:string
        (fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (let
                    (
                        (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                        (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                    )
                    (ref-SCR::XE_CreateFvtLink bronze-id fvt-id)
                    (ref-SCR::XE_CreateFvtLink silver-id fvt-id)
                    (ref-SCR::XE_CreateFvtLink golden-id fvt-id)
                )
                (ref-SCR::XE_CreateFvtLink score-entity-id fvt-id)
            )
            (ref-RPS::XE_AddScoreEntity fvt-id score-entity-type score-entity-id swpair ghost-weight)
        )
    )
    (defun CC_RecomputeMemberCounts:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>RECOMPUTE-MEMBER-COUNTS patron fvt-id)
                (ref-RPS::XE_RecomputeMemberCounts fvt-id)
            )
            (ref-RPSC::URCi_RecomputeMemberCounts fvt-id [fvt-id])
        )
    )
    (defun URC_FarmTemplateBuildable:bool (fvt-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (and (ref-RPS::URC_FvtIzLatched fvt-id)
                 (!= (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id) BAR))
        )
    )
    (defun URC_FarmTemplateBoostShape:object (fvt-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
                (
                    (exemplar:string (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id))
                    (set-type:integer
                        (at "score-entity-type" (ref-RPS::URC_FarmTemplateFields fvt-id)))
                )
                (let
                    (
                        (ids:[string]
                            (if (= set-type CT_SCORE_ENTITY_TRIPLET)
                                (ref-SCR::URC_ScoreEntityMemberIds exemplar)
                                [exemplar]))
                    )
                    (let
                        (
                            (links:[string]
                                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreBoostLink sid)) ids))
                        )
                        { "rung-boost-classes" :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreBoostClassLink sid)) ids)
                        , "rung-deb-boosts"    :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreDebBoost sid)) ids)
                        , "rung-precisions"    :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScorePrecision sid)) ids)
                        , "rung-mx-frozens"    :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreMxFrozen sid)) ids)
                        , "rung-mx-sleepings"  :
                            (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreMxSleeping sid)) ids)
                        , "hub-slot"           :
                            (if (!= set-type CT_SCORE_ENTITY_TRIPLET)
                                CT_FVT_NO_HUB
                                (let ((hits:[integer]
                                        (filter (lambda (i:integer) (= (at i links) BAR))
                                            (enumerate 0 (- (length ids) 1)))))
                                    (if (= (length hits) 0) CT_FVT_NO_HUB (at 0 hits))))
                        , "fvt-id"             : fvt-id }
                    )
                )
            )
        )
    )
    (defun C_IssueScoreFromLatchedTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>ISSUE-FROM-LATCHED-TEMPLATE executor fvt-id)
                (let*
                    (
                        (cap:object (URC_FarmTemplateBoostShape fvt-id))
                        (triplet:bool
                            (= (at "score-entity-type" (ref-RPS::URC_FarmTemplateFields fvt-id))
                               CT_SCORE_ENTITY_TRIPLET))
                        (den:string (UR_FVT|CommonDenominator fvt-id))
                        (exemplar:string (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id))
                        (names:[string]
                            (if triplet
                                [ (UC_NameFromScoreId (ref-SCR::UR_SCR|TripletBronzeScoreId exemplar))
                                  (UC_NameFromScoreId (ref-SCR::UR_SCR|TripletSilverScoreId exemplar))
                                  (UC_NameFromScoreId (ref-SCR::UR_SCR|TripletGoldenScoreId exemplar)) ]
                                [ (UC_NameFromScoreId exemplar) ]))
                        (ids:[string]
                            (map (lambda (n:string) (ref-U|DALOS::UDC_Makeid n)) names))
                        (slots:[integer] (enumerate 0 (- (length names) 1)))
                        (issued:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (ref-SCR::XE_IssueLiquidityScore patron executor (at i names)
                                    (at i (at "rung-precisions" cap)) den
                                    (at i (at "rung-mx-frozens" cap))
                                    (at i (at "rung-mx-sleepings" cap)))) slots))
                        (classed:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (!= (at i (at "rung-boost-classes" cap)) BAR)
                                    (ref-SCR::XE_CreateBoostClassLink (at i ids)
                                        (at i (at "rung-boost-classes" cap)))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        (linked:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (and triplet (!= i (at "hub-slot" cap)))
                                    (ref-SCR::XE_CreateBoostLink (at i ids)
                                        (at (at "hub-slot" cap) ids))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        (debbed:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (at i (at "rung-deb-boosts" cap))
                                    (ref-SCR::XE_EnableDebBoost executor (at i ids))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        (bundled:[object{IgnisCollectorV4.OutputCumulator}]
                            (if triplet
                                [ (ref-SCR::XE_IssueTriplet executor
                                      (at 0 ids) (at 1 ids) (at 2 ids)) ]
                                []))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        (+ issued (+ classed (+ linked (+ debbed bundled))))
                        (if triplet
                            (+ [ (ref-SCR::UC_ComputeTripletId (at 0 ids) (at 1 ids) (at 2 ids)) ]
                               ids)
                            ids))
                )
            )
        )
    )
    (defun CC_LatchFarmTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>LATCH-FARM-TEMPLATE executor fvt-id)
                (let
                    (
                        (exemplar:string
                            (at 0 (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id)))
                    )
                    (let
                        (
                            (set-type:integer
                                (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id exemplar))
                        )
                        (UEV_FarmTemplateExemplarUniform set-type exemplar)
                        (ref-RPS::XE_LatchFarmTemplate fvt-id set-type exemplar)
                    )
                )
            )
            (ref-RPSC::URCi_LatchFarmTemplate fvt-id [fvt-id])
        )
    )
    (defun C_ClearFarmTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>CLEAR-FARM-TEMPLATE executor fvt-id)
                (ref-RPS::XE_ClearFarmTemplate fvt-id)
            )
            (ref-RPSC::URCi_ClearFarmTemplate fvt-id [fvt-id])
        )
    )
    (defun C_RegisterScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (let
                (
                    (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                    (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (let
                    (
                        (swpair:string
                            (URC_ResolveScoreEntitySwpair score-entity-type score-entity-id fvt-class))
                    )
                    (let
                        (
                            (ghost-weight:decimal
                                (ref-RPS::URC_ResolveScoreEntityGhostWeight
                                    score-entity-type score-entity-id fvt-class swpair))
                        )
                        (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                        (if (= executor owner-konto)
                            (with-capability (FVT|C>ADD-SCORE-ENTITY executor fvt-id
                                    score-entity-type score-entity-id swpair ghost-weight)
                                (XI_AdmitMember fvt-id score-entity-type score-entity-id
                                    swpair ghost-weight))
                            (with-capability (FVT|C>REGISTER-SCORE-ENTITY executor fvt-id
                                    score-entity-type score-entity-id swpair ghost-weight)
                                (ref-RPS::XE_RegisterPending fvt-id score-entity-id executor
                                    score-entity-type swpair ghost-weight))
                        )
                    )
                )
            )
            (ref-RPSC::URCi_RegisterScoreEntity fvt-id executor [fvt-id score-entity-id])
        )
    )
    (defun C_AdmitScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (let
                (
                    (pending:object{AcquisitionSchemasV11.FVT|PendingMember}
                        (ref-RPS::UR_FVT-PND|Pending fvt-id score-entity-id))
                )
                (let
                    (
                        (score-entity-type:integer (at "score-entity-type" pending))
                        (swpair:string (at "swpair" pending))
                        (ghost-weight:decimal (at "ghost-weight" pending))
                    )
                    (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                    (with-capability (FVT|C>ADMIT-SCORE-ENTITY executor fvt-id
                            score-entity-type score-entity-id swpair ghost-weight)
                        (XI_AdmitMember fvt-id score-entity-type score-entity-id
                            swpair ghost-weight)
                        (ref-RPS::XE_DropPending fvt-id score-entity-id)
                    )
                )
            )
            (ref-RPSC::URCi_AdmitScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    (defun C_RejectScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>REJECT-SCORE-ENTITY executor fvt-id score-entity-id)
                (ref-RPS::XE_DropPending fvt-id score-entity-id)
            )
            (ref-RPSC::URCi_RejectScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    (defun C_WithdrawScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-id:string)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>WITHDRAW-SCORE-ENTITY executor fvt-id score-entity-id)
                (ref-RPS::XE_DropPending fvt-id score-entity-id)
            )
            (ref-RPSC::URCi_WithdrawScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    (defun C_ToggleScoreEntityLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (if enabled (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id) true)
            (with-capability (FVT|C>TOGGLE-SCORE-ENTITY-LINK executor fvt-id score-entity-type score-entity-id enabled)
                (ref-RPS::XE_ToggleScoreEntityLink fvt-id score-entity-id enabled)
            )
            (ref-RPSC::URCi_ToggleScoreEntityLink fvt-id [fvt-id score-entity-id])
        )
    )
    )
    (defun C_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            executor:string
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (family-id:string (ref-RPS::UCk_MultipletFamily token-0-id token-1-id token-2-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>ISSUE-MULTIPLET-FAMILY executor token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
                (ref-RPS::XE_IssueMultipletFamily token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
            )
            (URCi_IssueMultipletFamily patron [family-id])
        )
    )
    )
    (defun UEV_RewardLinkShape
        (fvt-id:string reward-dptf-ids:[string] dominance-split:bool multiplet-family-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (n:integer (length reward-dptf-ids))
            )
            (if (not dominance-split)
                (enforce (= n 1)
                    "A reward link takes exactly ONE token unless it is dominance-split")
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    )
                    (enforce
                        (fold (and) true
                            [ (= n 3)
                              (= 3 (length (distinct reward-dptf-ids)))
                              (= multiplet-family-id BAR)
                              (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 2)
                            ])
                        "A dominance-split link needs THREE DISTINCT tokens [lane below above], no multiplet family, on a farm or vault")
                    (ref-DPTF::UEV_id (at 1 reward-dptf-ids))
                    (ref-DPTF::UEV_id (at 2 reward-dptf-ids))
                    (map
                        (lambda (t:string)
                            (enforce
                                (not (contains (take 2 t) CT_DOM_FORBIDDEN_PREFIXES))
                                (format
                                    "A dominance-split lane cannot use {} -- LP and Special (F|/R|/B|) tokens have supply that already means something"
                                    [t])))
                        reward-dptf-ids)
                    (map
                        (lambda (t:string)
                            (enforce
                                (not (or (ref-DPTF::URC_IzRT t) (ref-DPTF::URC_IzRBT t)))
                                (format
                                    "A dominance-split lane cannot use {} -- it is already a reward or reward-bearing token of an Autostake pair"
                                    [t])))
                        reward-dptf-ids)
                )
            )
        )
    )
    (defun C_AddRewardLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-ids:[string] segmentation:bool multiplet-family-id:string dominance-split:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (UEV_RewardLinkShape fvt-id reward-dptf-ids dominance-split multiplet-family-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (lane:string (at 0 reward-dptf-ids))
                (below:string (if dominance-split (at 1 reward-dptf-ids) BAR))
                (above:string (if dominance-split (at 2 reward-dptf-ids) BAR))
                (reward-kind:string
                    (if dominance-split
                        CT_REWARD_KIND_DOMINANCE_SPLIT
                        (if (= multiplet-family-id BAR)
                            CT_REWARD_KIND_PLAIN
                            CT_REWARD_KIND_MULTIPLET_BASE
                        )
                    )
                )
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>ADD-REWARD-LINK executor fvt-id reward-dptf-ids segmentation reward-kind multiplet-family-id dominance-split)
                (ref-RPS::XE_AddRewardLink fvt-id lane segmentation reward-kind multiplet-family-id below above)
            )
            (ref-RPSC::URCi_AddRewardLink fvt-id [fvt-id lane multiplet-family-id])
        )
    )
    )
    (defun C_ToggleRewardLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string enabled:bool)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>TOGGLE-REWARD-LINK executor fvt-id reward-dptf-id enabled)
                (ref-RPS::XE_ToggleRewardLink fvt-id reward-dptf-id enabled)
            )
            (ref-RPSC::URCi_ToggleRewardLink fvt-id [fvt-id reward-dptf-id])
        )
    )
    )
    (defun C_SetMinInjectAmount:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-MIN-INJECT-AMOUNT executor fvt-id reward-dptf-id min-inject-amount)
                (ref-RPS::XE_SetMinInjectAmount fvt-id reward-dptf-id min-inject-amount)
            )
            (ref-RPSC::URCi_ToggleRewardLink fvt-id [fvt-id reward-dptf-id])
        )
    )
    )
    (defun C_SetQualitySplit:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (FVT|C>SET-QUALITY-SPLIT executor fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
                (ref-RPS::XE_QualitySplit fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
            )
            (ref-RPSC::URCi_SetQualitySplit fvt-id [fvt-id reward-dptf-id mode])
        )
    )
    )
    (defun CC_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|C>LATCH-STREAM-ELIGIBLE executor fvt-id)
            (XI_LatchStreamEligible fvt-id)
        )
        (URCi_LatchStreamEligible fvt-id [fvt-id])
    )
    (defun CC_InjectStream:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-STREAM patron fvt-id reward-dptf-id amount duration)
            (ref-RPS::XE_FvtAddStream "AQP-FVT|CC_InjectStream" patron executor fvt-id reward-dptf-id amount duration)
        )
    )
    )
    (defun CC_Inject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (let
                            (
                                (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                                (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                                (iz-owner:bool (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
                            )
                            (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                            (let
                                (
                                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                                )
                                (if iz-owner
                                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) stale)
                                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDeb u fvt-id)) stale)
                                )
                                (emit-event (FVT|C>UNSTALED "CC_Inject" fvt-id reward-dptf-id (length stale) iz-owner))
                            )
                            (UC_EmptyOc)
                        )
                        (ref-RPS::XE_FvtInjectCore "AQP-FVT|CC_Inject" patron executor fvt-id reward-dptf-id amount)
                    ]
                    []
                )
            )
        )
    )
    )
    (defun CCp_FvtFixSlice:string
        (patron:string fvt-id:string reward-dptf-id:string users:[string])
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-FIX patron fvt-id reward-dptf-id (length users))
            (let
                (
                    (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                    (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                )
                (let
                    (
                        (batch:[string]
                            (filter
                                (lambda (u:string)
                                    (ref-RPS::URC_FvtUserHasStaleMemberIn fvt-id u members))
                                users))
                    )
                    (do
                        (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                        (map
                            (lambda (u:string)
                                (ref-RPS::XE_FixUserFvtDebPenalizedIn
                                    fvt-id reward-dptf-id u members reward-rows))
                            batch)
                        (emit-event (FVT|C>UNSTALED "CCp_FvtFixSlice" fvt-id reward-dptf-id (length batch) true))
                        (format "Fix slice: refreshed {} of {} listed staker(s) ({} were already fresh). Complete when URH_FvtStalePresentUsers returns []."
                            [(length batch) (length users) (- (length users) (length batch))])
                    )
                )
            )
        )
        )
    )
    (defun CCp_InjectFixChunk:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-FIX patron fvt-id reward-dptf-id chunk)
            (let
                (
                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                )
                (let
                    (
                        (batch:[string] (take chunk stale))
                        (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                        (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                    )
                    (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) batch)
                    (let
                        (
                            (remaining:integer (- (length stale) (length batch)))
                        )
                        (emit-event (FVT|C>UNSTALED "CCp_InjectFixChunk" fvt-id reward-dptf-id (length batch) true))
                        (format "Inject-fix: fixed {} of {} stale staker(s) — {} remain{}." [(length batch) (length stale) remaining (if (= remaining 0) " (ready to CC_InjectFinalize)" ", keep paging")])
                    )
                )
            )
        )
    )
    )
    (defun CC_InjectFinalize:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (let
                (
                    (stale-remaining:integer (length (ref-RPS::URH_FvtStalePresentUsers fvt-id)))
                )
                (enforce (= 0 stale-remaining)
                    "Stale stakers remain — page CCp_InjectFixChunk until none remain before finalizing (or use single-tx CC_Inject)")
                (ref-RPS::XE_FvtInjectCore "AQP-FVT|CC_InjectFinalize" patron executor fvt-id reward-dptf-id amount)
            )
        )
    )
    )
    (defun CCp_UnstaleAll:string
        (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>UNSTALE-ALL patron fvt-id reward-dptf-id chunk)
            (let
                (
                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                )
                (let
                    (
                        (batch:[string] (take chunk stale))
                        (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                        (reward-rows:[string] (ref-RPS::URH_FVT-RG|EnabledRewardRows fvt-id))
                    )
                    (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) batch)
                    (let
                        (
                            (remaining:integer (- (length stale) (length batch)))
                        )
                        (emit-event (FVT|C>UNSTALED "CCp_UnstaleAll" fvt-id reward-dptf-id (length batch) true))
                        (if (= (length stale) 0)
                            (format "Unstale-all: FVT {} lane {} — all present stakers up to date (injection-ready)." [fvt-id reward-dptf-id])
                            (format "Unstale-all: unstaled {} of {} stale staker(s) — {} remain{}." [(length batch) (length stale) remaining (if (= remaining 0) " (injection-ready)" ", keep paging")]))
                    )
                )
            )
        )
    )
    )
    (defun CC_SweepRevokeAnchor
        (patron:string executor:string anchor-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                (map
                    (lambda (sid:string)
                        (ref-RPS::XE_FvtSweepRecomputeChunk
                            (ref-SCR::UR_SCR|ScoreFvtLink sid)
                            (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid)
                            boost-class-id
                            (ref-RPS::URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids)
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                (emit-event (FVT|C>UNSTALED "CC_SweepRevokeAnchor" anchor-id boost-class-id (length score-ids) false))
            )
        )
    )
    )
    (defun CC_SweepBegin:integer
        (patron:string executor:string anchor-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (enforce (not (UR_FVT|SweepActive anchor-id)) "A sweep is already in progress for this anchor")
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                )
                (let
                    (
                        (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                    )
                    (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                    (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                    (let
                        (
                            (total:integer (ref-RPS::URC_FvtSweepTotalPresent score-ids))
                        )
                        (WU_FvtSweepProgress anchor-id total 0 true)
                        total
                    )
                )
            )
        )
    )
    )
    (defun URCi_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_ClearPoolSweep" "backfill")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_ReleaseSpecialCustodial:decimal
        (pool-id:string beneficiary-id:string dpof-id:string nonce:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-VST:module{VestingV5} VST)
            )
            (+ (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id AQP|SC_NAME beneficiary-id dpof-id [nonce] false)
               (ref-I|OURONET::OI|UC_IfpFromOutputCumulator
                   (ref-VST::URCi_Unsleep AQP|SC_NAME dpof-id nonce)))
        ))
    (defun CCp_StakeSpecialCustodial:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability
            (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW pool-id executor AQP|SC_NAME executee dpof-id nonces nonce-amounts true)
            (XI_OrtoStakePhases
                patron pool-id AQP|SC_NAME executor executee dpof-id nonces nonce-amounts
                true true executee
                (ref-RPS::URHC_BuildStakeSettleBundle pool-id executee))
        )
        )
    )
    (defun CCp_ReleaseSpecialCustodial:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id AQP|SC_NAME executee nonce))
            )
            (with-capability
                (FVT|C>RELEASE-SPECIAL-CUSTODIAL patron pool-id executee dpof-id nonce staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (ref-VST:module{VestingV5} VST)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_OrtoStakePhases
                                patron pool-id AQP|SC_NAME AQP|SC_NAME executee dpof-id
                                [nonce] [staked] false false executee
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id executee))
                            (ref-VST::XE_Unsleep patron AQP|SC_NAME dpof-id nonce executee)
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id owner current-beneficiary dpof-id [nonce] false)
               (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id owner new-beneficiary dpof-id [nonce] true))
        ))
    (defun CC_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id owner current-beneficiary nonce))
            )
            (with-capability
                (FVT|C>REASSIGN-ORTO-BENEFICIARY
                    patron pool-id owner dpof-id nonce current-beneficiary new-beneficiary staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_OrtoStakePhases
                                patron pool-id owner owner current-beneficiary dpof-id
                                [nonce] [staked] false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            (XI_OrtoStakePhases
                                patron pool-id owner owner new-beneficiary dpof-id
                                [nonce] [staked] true false new-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id new-beneficiary))
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_CollectableStakeFlow
                   pool-id owner current-beneficiary collectable-id son [nonce] [nonce-amount] false)
               (ref-RPSC::URCi_CollectableStakeFlow
                   pool-id owner new-beneficiary collectable-id son [nonce] [nonce-amount] true))
        ))
    (defun CC_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:integer
                    (round
                        (if son
                            (ref-AQP::UR_AQP|DPSFTrackerBalance pool-id collectable-id owner current-beneficiary nonce)
                            (ref-AQP::UR_AQP|DPNFTrackerBalance pool-id collectable-id owner current-beneficiary nonce))))
            )
            (with-capability
                (FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY
                    patron pool-id owner collectable-id son nonce current-beneficiary new-beneficiary staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_CollectableStakePhases
                                patron pool-id owner owner current-beneficiary collectable-id son
                                [nonce] [staked] false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            (XI_CollectableStakePhases
                                patron pool-id owner owner new-beneficiary collectable-id son
                                [nonce] [staked] true false new-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id new-beneficiary))
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal)
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_TrueFungibleStakeFlow
                   pool-id owner current-beneficiary dptf-id amount false)
               (ref-RPSC::URCi_TrueFungibleStakeFlow
                   pool-id owner new-beneficiary dptf-id amount true))
        ))
    (defun CC_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (P|UEV_IMC)
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPTFTrackerBalance pool-id dptf-id owner current-beneficiary))
                (rollup:decimal
                    (ref-AQP::UR_AQP|BenDptfTotalBalance current-beneficiary dptf-id))
            )
            (with-capability
                (FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                    patron pool-id owner dptf-id amount current-beneficiary new-beneficiary staked rollup)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner current-beneficiary dptf-id amount
                                false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner new-beneficiary dptf-id amount
                                true false new-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id new-beneficiary))
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun CC_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string)
        (P|UEV_IMC)
        (UEV_FVT|PoolReleasable pool-id)
        (with-capability (FVT|C>CLEAR-POOL-SWEEP patron pool-id)
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-AQP::XE_SetSweepInProgress pool-id false)
            )
        )
        (URCi_ClearPoolSweep
            [(format "Pool {} released: no re-rate, drain or anchor-sweep work remains." [pool-id])])
    )
    (defun CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-DRAIN patron anchor-id chunk)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (cursor:object{AcquisitionSchemasV11.FVT|SweepProgress} (UR_FVT|SweepProgress anchor-id))
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                )
                (let
                    (
                        (total:integer (at "total" cursor))
                        (offset:integer (at "offset" cursor))
                        (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                    )
                    (let
                        (
                            (win-hi:integer (if (< (+ offset chunk) total) (+ offset chunk) total))
                        )
                        (let
                            (
                                (n:integer (ref-RPS::XE_FvtSweepRecomputeWindow score-ids boost-class-id offset win-hi))
                            )
                            (emit-event (FVT|C>UNSTALED "CCp_SweepRecomputeChunk" anchor-id boost-class-id n false))
                            (if (>= win-hi total)
                                (do
                                    (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                                    (WU_FvtSweepProgress anchor-id total total false)
                                    (format "Sweep chunk [{}→{}): recomputed {} holder(s) — set exhausted, anchor {} retired, {} pool(s) unfrozen." [offset win-hi n anchor-id (length score-ids)]))
                                (do
                                    (WU_FvtSweepProgress anchor-id total win-hi true)
                                    (format "Sweep chunk [{}→{}): recomputed {} holder(s) of {} — {} remain, continue paging." [offset win-hi n total (- total win-hi)]))
                            )
                        )
                    )
                )
            )
        )
    )
    )
    (defun CC_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-ids:[string])
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>UNSTALE-MY-SCORES executor)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (let
                            (
                                (stale-in:[string]
                                    (filter (lambda (f:string) (ref-RPS::URC_FvtUserHasStaleMember f patron)) fvt-ids))
                            )
                            (map (lambda (fvt-id:string) (ref-RPS::XE_FixUserFvtDeb patron fvt-id)) fvt-ids)
                            (emit-event (FVT|C>UNSTALED "CC_UnstaleMyScores" executor BAR (length stale-in) false))
                            (UC_EmptyOc))
                        (URCi_UnstaleMyScores patron [(format "{}" [(length fvt-ids)])])
                    ]
                    []
                )
            )
        )
    )
    )
    (defun URC_CollectPoolId:string (score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)
            )
        )
    )
    (defun XI_CollectDrip:string
        (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (ref-RPS::XE_ReleaseStream fvt-id reward-dptf-id)
            (if (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                (ref-RPS::XE_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
                true
            )
            ""
        )
    )
    (defun XI_1|CollectPayCore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string move:bool)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (deferred:decimal
                    (ref-RPS::URC_CollectShortfall collector pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                        (if move
                            (ref-RPS::XE_TransferRewardDptfFromVault patron collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                            (UC_EmptyOc))
                        (let
                            (
                                (payout:decimal
                                    (ref-RPS::URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                                )
                                (ar:decimal (ref-RPS::UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id))
                                (new-ar:decimal (- ar payout))
                                (ma:decimal (ref-RPS::UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id))
                                (new-ma:decimal
                                    (let
                                        (
                                            (m:decimal (- ma payout))
                                        )
                                        (if (< m 0.0) 0.0 m)
                                    )
                                )
                            )
                            (ref-RPS::XE_RpsGlobal|AvailableRewards fvt-id reward-dptf-id new-ar)
                            (ref-RPS::XE_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id new-ma)
                            (ref-RPS::XE_BookCollectUnclaimed collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
                        )
                        (do
                            (ref-RPS::XE_RpsUser|PendingRewards collector fvt-id score-entity-id reward-dptf-id
                                deferred)
                            (ref-RPS::XE_RpsUser|BelowSettle collector fvt-id score-entity-id reward-dptf-id
                                0.0 (ref-RPS::UR_FVT-RG|Epoch fvt-id reward-dptf-id))
                            (UC_EmptyOc)
                        )
                        (do
                            (ref-RPS::XE_RpsUser|LastRps collector fvt-id score-entity-id reward-dptf-id
                                (ref-RPS::URC_FvtTier1IndexRps fvt-id score-entity-id reward-dptf-id)
                            )
                            (UC_EmptyOc)
                        )
                        (ref-RPS::XE_FixUserMemberDeb collector fvt-id score-entity-type score-entity-id)
                    (ref-RPSC::URCi_Collect fvt-id [fvt-id score-entity-id reward-dptf-id])
                ]
                []
            )
        )
    )
    (defun XI_CollectPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (XI_1|CollectPayCore patron collector pool-id fvt-id score-entity-type score-entity-id
            reward-dptf-id true)
    )
    (defun XI_CollectPayNoMove:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (XI_1|CollectPayCore patron collector pool-id fvt-id score-entity-type score-entity-id
            reward-dptf-id false)
    )
    (defcap FVT|XE>EVICT-REWARD
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (UEV_ExecutorIzFvtOwner evictor fvt-id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (UEV_CollectContext evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defun XE_EvictDrip:string
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (XI_CollectDrip fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun XE_EvictPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_CollectPay patron beneficiary
                            (URC_CollectPoolId score-entity-type score-entity-id)
                            fvt-id score-entity-type score-entity-id reward-dptf-id)
                    )
                )
                (ref-RPS::XE_FvtForcedFixCount|Zero fvt-id reward-dptf-id beneficiary)
                oc
            )
        )
    )
    (defcap FVT|XE>EVICT-BULK-PAY (evictor:string fvt-id:string)
        (UEV_ExecutorIzFvtOwner evictor fvt-id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defun XE_EvictBulkPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string executee-array:[[string]] id-lst:[string]
         transfer-amount-array:[[decimal]])
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-BULK-PAY evictor fvt-id)
            (let
                (
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                )
                (ref-TFT::C_MultiBulkTransfer patron AQP|SC_NAME executee-array id-lst
                    transfer-amount-array)
            )
        )
    )
    (defun URC_EvictLegMustNotBulk:bool
        (fvt-id:string score-entity-type:integer reward-dptf-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (kind:string (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
            )
            (or
                (and (= kind CT_REWARD_KIND_MULTIPLET_BASE)
                     (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (= kind CT_REWARD_KIND_DOMINANCE_SPLIT)
            )
        )
    )
    (defun XE_EvictPayNoMove:decimal
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (pool-id:string (URC_CollectPoolId score-entity-type score-entity-id))
                )
                (let
                    (
                        (owed:decimal
                            (ref-RPS::URC_CollectClaimableRewards beneficiary pool-id fvt-id
                                score-entity-type score-entity-id reward-dptf-id))
                    )
                    (XI_CollectPayNoMove patron beneficiary pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id)
                    (ref-RPS::XE_FvtForcedFixCount|Zero fvt-id reward-dptf-id beneficiary)
                    owed
                )
            )
        )
    )
    (defun XI_CollectForcedFixPenalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string fvt-id:string reward-dptf-id:string)
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (let
                (
                    (ffc:integer (ref-RPS::UR_FVT-FFC|Count fvt-id reward-dptf-id collector))
                )
                (if (<= ffc 0)
                    (UC_EmptyOc)
                    (let
                        (
                            (ref-DALOS:module{OuronetDalosV4} DALOS)
                            (penalty:decimal (* (dec ffc) CT_FORCED_FIX_RATE))
                        )
                        (ref-RPS::XE_FvtForcedFixCount|Zero fvt-id reward-dptf-id collector)
                        (ref-IGNIS::UDC_ConstructOutputCumulator
                            (/ penalty (ref-DALOS::URC_IgnisGasDiscount patron)) patron trigger []
                        )
                    )
                )
            )
        )
    )
    (defun CC_Collect:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (FVT|C>COLLECT patron fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (pool-id:string (URC_CollectPoolId score-entity-type score-entity-id))
                )
                (XI_CollectDrip fvt-id score-entity-type score-entity-id reward-dptf-id)
                (enforce
                    (> (ref-RPS::URC_CollectClaimableRewards
                            executor pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                        0.0)
                    "Nothing to collect: no rewards have accrued on this reward token for this \
                    \ score-entity"
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_CollectPay patron executor pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                        (XI_CollectForcedFixPenalty patron executor fvt-id reward-dptf-id)
                    ]
                    []
                )
            )
        )
    )
    )
    (defun CC_TrueFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>TRUE-FUNGIBLE-STAKE-FLOW pool-id executor executee dptf-id amount direction)
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id settle-beneficiary)
                    )
                )
                (XI_TrueFungibleStakePhases
                    patron pool-id executor executee dptf-id amount
                    direction true settle-beneficiary settle-bundle)
            )
        )
    )
    )
    (defun XI_TrueFungibleStakePhases:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            owner-id:string
            beneficiary-id:string
            dptf-id:string
            amount:decimal
            direction:bool
            move-asset:bool
            settle-beneficiary:string
            settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if move-asset
                            (ref-AQP::XE_TrueFungibleTransfer
                                patron pool-id owner-id beneficiary-id dptf-id amount direction)
                            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                        (ref-AQP::XE_TrueFungiblePoolTracker
                            pool-id owner-id beneficiary-id dptf-id amount direction)
                        (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                            pool-id owner-id beneficiary-id dptf-id amount direction)
                        (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                        (XI_RefreshTrueFungibleStakeAnchors settle-beneficiary dptf-id)
                        (ref-SCR::XE_ApplyTrueFungibleStakeDelta
                            pool-id settle-beneficiary dptf-id amount direction
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                            (ref-AQP::URC_DptfStakeIsNativeLeg dptf-id)
                        )
                        (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                        (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                        (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                        (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                    ]
                    []
                )
        )
    )
    (defun CC_OrtoFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW pool-id executor executor executee dpof-id nonces nonce-amounts direction)
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id settle-beneficiary)
                    )
                )
                (XI_OrtoStakePhases
                    patron pool-id executor executor executee dpof-id nonces nonce-amounts
                    direction true settle-beneficiary settle-bundle)
            )
        )
    )
    )
    (defun XE_ReassignOrtoBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string
         bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
         bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
        (let
            (
                (staked:decimal (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id owner current-beneficiary nonce))
            )
            (with-capability
                (FVT|C>REASSIGN-ORTO-BENEFICIARY
                    patron pool-id owner dpof-id nonce current-beneficiary new-beneficiary staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_OrtoStakePhases
                                patron pool-id owner owner current-beneficiary dpof-id
                                [nonce] [staked] false false current-beneficiary bundle-out)
                            (XI_OrtoStakePhases
                                patron pool-id owner owner new-beneficiary dpof-id
                                [nonce] [staked] true false new-beneficiary bundle-in)
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun XE_ReassignTrueFungibleBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string
         bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
         bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
        (let
            (
                (staked:decimal
                    (ref-AQP::UR_AQP|DPTFTrackerBalance pool-id dptf-id owner current-beneficiary))
                (rollup:decimal
                    (ref-AQP::UR_AQP|BenDptfTotalBalance current-beneficiary dptf-id))
            )
            (with-capability
                (FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY
                    patron pool-id owner dptf-id amount current-beneficiary new-beneficiary staked rollup)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner current-beneficiary dptf-id amount
                                false false current-beneficiary bundle-out)
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner new-beneficiary dptf-id amount
                                true false new-beneficiary bundle-in)
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun XE_ReassignCollectableBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string
         bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
         bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
        (let
            (
                (staked:integer
                    (if son
                        (ref-AQP::UR_AQP|DPSFTrackerBalance pool-id collectable-id owner current-beneficiary nonce)
                        (ref-AQP::UR_AQP|DPNFTrackerBalance pool-id collectable-id owner current-beneficiary nonce)))
            )
            (with-capability
                (FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY
                    patron pool-id owner collectable-id son nonce current-beneficiary new-beneficiary staked)
                (let
                    (
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_CollectableStakePhases
                                patron pool-id owner owner current-beneficiary collectable-id son
                                [nonce] [staked] false false current-beneficiary bundle-out)
                            (XI_CollectableStakePhases
                                patron pool-id owner owner new-beneficiary collectable-id son
                                [nonce] [staked] true false new-beneficiary bundle-in)
                        ]
                        []
                    )
                )
            )
        )
        )
    )
    (defun XE_TrueFungibleStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal direction:bool
         settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability
            (FVT|C>TRUE-FUNGIBLE-STAKE-FLOW pool-id executor executee dptf-id amount direction)
            (XI_TrueFungibleStakePhases
                patron pool-id executor executee dptf-id amount
                direction true executee settle-bundle)
        )
    )
    (defun XE_OrtoFungibleStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal] direction:bool
         settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability
            (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW
                pool-id executor executor executee dpof-id nonces nonce-amounts direction)
            (XI_OrtoStakePhases
                patron pool-id executor executor executee dpof-id nonces nonce-amounts
                direction true executee settle-bundle)
        )
    )
    (defun XE_CollectableStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         son:bool nonces:[integer] nonce-amounts:[integer] direction:bool
         settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability
            (FVT|C>COLLECTABLE-STAKE-FLOW
                pool-id executor executee collectable-id son nonces nonce-amounts direction)
            (XI_CollectableStakePhases
                patron pool-id executor executor executee collectable-id son nonces
                nonce-amounts direction true executee settle-bundle)
        )
    )
    (defun XI_OrtoStakePhases:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            tracker-owner:string
            transfer-sender:string
            executee:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
            move-asset:bool
            settle-beneficiary:string
            settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if move-asset
                            (ref-AQP::XE_OrtoFungibleTransfer
                                patron pool-id transfer-sender executee dpof-id nonces nonce-amounts direction)
                            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                        (ref-AQP::XE_OrtoFungiblePoolTracker
                            pool-id tracker-owner executee dpof-id nonces nonce-amounts direction)
                        (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                        (ref-SCR::XE_ApplyOrtoFungibleStakeDelta
                            pool-id settle-beneficiary dpof-id nonces nonce-amounts direction
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        )
                        (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                        (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                        (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                        (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                    ]
                    []
                )
        )
    )
    (defun CC_CollectableStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            executor:string
            executee:string
            pool-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability
            (FVT|C>COLLECTABLE-STAKE-FLOW
                pool-id executor executee collectable-id son nonces nonce-amounts direction
            )
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id settle-beneficiary)
                    )
                )
                (XI_CollectableStakePhases
                    patron pool-id executor executor executee collectable-id son nonces
                    nonce-amounts direction true settle-beneficiary settle-bundle)
            )
        )
    )
    )
    (defun XI_CollectableStakePhases:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            tracker-owner:string
            transfer-sender:string
            executee:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
            move-asset:bool
            settle-beneficiary:string
            settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
        )
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    (if move-asset
                        (ref-AQP::XE_CollectableTransfer
                            patron pool-id transfer-sender executee collectable-id son nonces nonce-amounts direction)
                        (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                    (ref-AQP::XE_CollectablePoolTracker
                        pool-id tracker-owner executee collectable-id son nonces nonce-amounts direction)
                    (ref-AQP::XE_CollectableBeneficiaryRollup
                        pool-id tracker-owner executee collectable-id son nonces nonce-amounts direction)
                    (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                    (XI_RefreshCollectableStakeAnchors
                        settle-beneficiary collectable-id son nonces nonce-amounts direction)
                    (ref-SCR::XE_ApplyCollectableStakeDelta
                        pool-id settle-beneficiary collectable-id son nonces nonce-amounts direction
                        (ref-AQP::URC_PoolActiveScoreIds pool-id)
                    )
                    (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                    (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                    (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                    (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                    (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                ]
                []
            )
        )
    )
    (defun URC_CollectClaimableRewards:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URC_CollectClaimableRewards patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
        ))
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id)
        ))
    (defun URH_FVT|ActiveSweepCoversPool:bool (pool-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            (> (length
                   (filter
                       (lambda (anchor-id:string)
                           (and
                               (UR_FVT|SweepActive anchor-id)
                               (contains pool-id
                                   (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreAqpoolLink sid))
                                        (ref-ANK::UR_BC|ScoreLinks
                                            (ref-ANK::UR_ANK|BoostClassId anchor-id))))))
                       (keys FVT|T|SweepProgress)))
               0)
        )
    )
    (defun UEV_FVT|PoolReleasable (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (let
                (
                    (rerate-clear:bool (ref-AQP::URHC_AQP|PoolSweepClear pool-id))
                    (anchor-busy:bool (URH_FVT|ActiveSweepCoversPool pool-id))
                )
                (enforce
                    (and rerate-clear (not anchor-busy))
                    "Pool is not releasable: re-rate/drain work or an open anchor sweep remains"
                )
            )
        )
    )
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id)
        ))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URH_FvtPresentUsers fvt-id)
        ))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URH_FvtStalePresentUsers fvt-id)
        ))
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-FFC|Count fvt-id dptf-id user-id)
        ))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
        ))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|AvailableRewards fvt-id dptf-id)
        ))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id dptf-id)
        ))
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id dptf-id)
        ))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|RewardKind fvt-id dptf-id)
        ))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
        ))
    (defun UR_FVT|FvtClass:integer (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|FvtClass fvt-id)
        ))
    (defun UR_FVT|MembershipMode:string (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|MembershipMode fvt-id)
        ))
    (defun UR_FVT|Mosaic:bool (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|Mosaic fvt-id)
        ))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|OwnerKonto fvt-id)
        ))
)


;; --- tables for 05_FVT.pact (5 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table FVT|T)
;; (create-table FVT|T|VacateFreeze)
;; (create-table FVT|T|SweepProgress)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact ===========
(interface AcquisitionStakeV1
    @doc "The SHORT (point-read) client variants of the AQP stake-beneficiary surface. Every \
        \ function here has a LONG twin on `AcquisitionFarmsVaultsTreasuriesV16`; see the file \
        \ header for the pair table and the measured crossover."
    (defun C_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string))
    (defun C_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string))
    (defun C_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string))
    (defun C_StakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal))
    (defun C_UnstakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal))
    (defun C_StakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal]))
    (defun C_UnstakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal]))
    (defun C_StakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun C_UnstakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun C_StakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun C_UnstakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer]))
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer))
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal))
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer))
)
(module AQP-STAKE GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionStakeV1)
    (defconst GOV|MD_STAKE                              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|STAKE_ADMIN)))
    (defcap GOV|STAKE_ADMIN ()                          (enforce-guard GOV|MD_STAKE))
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
    (defcap P|AQP-STAKE|CALLER ()
        true
    )
    (defcap SECURE ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|AQP-STAKE|CALLER))
        (compose-capability (SECURE))
    )
    (defcap P|DT ()
        (compose-capability (P|AQP-STAKE|CALLER))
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
        (with-capability (GOV|STAKE_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|STAKE_ADMIN)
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
        (with-capability (GOV|STAKE_ADMIN)
            (with-default-read P|MT P|I
                {"m-policies" : []}
                {"m-policies" := mp}
                (write P|MT P|I
                    {"m-policies" : (filter (lambda (g:guard) (!= g policy-guard)) mp)}
                )
            )
        )
    )
    (defun P|A_Define ()
        (let
            (
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (mg:guard (create-capability-guard (P|AQP-STAKE|CALLER)))
            )
            (ref-P|FVT::P|A_AddIMP mg)
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|STAKE_ADMIN)
            (write P|MT P|I {"m-policies" : policy-guards})
        )
    )
    (defun URCi_ReassignOrtoStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dpof-id:string nonce:integer)
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::URCi_ReassignOrtoStakeBeneficiary
                pool-id owner current-beneficiary new-beneficiary dpof-id nonce)
        )
    )
    (defun URCi_ReassignTrueFungibleStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         dptf-id:string amount:decimal)
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::URCi_ReassignTrueFungibleStakeBeneficiary
                pool-id owner current-beneficiary new-beneficiary dptf-id amount)
        )
    )
    (defun URCi_ReassignCollectableStakeBeneficiary:decimal
        (pool-id:string owner:string current-beneficiary:string new-beneficiary:string
         collectable-id:string son:bool nonce:integer nonce-amount:integer)
        (let
            (
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::URCi_ReassignCollectableStakeBeneficiary
                pool-id owner current-beneficiary new-beneficiary collectable-id son nonce nonce-amount)
        )
    )
    (defun C_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::XE_ReassignOrtoBeneficiaryWithBundles
                    patron owner pool-id dpof-id nonce current-beneficiary new-beneficiary
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id current-beneficiary)
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id new-beneficiary))
            )
        )
    )
    (defun C_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::XE_ReassignTrueFungibleBeneficiaryWithBundles
                    patron owner pool-id dptf-id amount current-beneficiary new-beneficiary
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id current-beneficiary)
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id new-beneficiary))
            )
        )
    )
    (defun C_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                )
                (ref-FVT::XE_ReassignCollectableBeneficiaryWithBundles
                    patron owner pool-id collectable-id son nonce current-beneficiary new-beneficiary
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id current-beneficiary)
                    (ref-RPS::URC_BuildStakeSettleBundleShort pool-id new-beneficiary))
            )
        )
    )
    (defun C_StakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount true)
        )
    )
    (defun C_UnstakeTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|TrueFungibleStakeFlow patron executor executee pool-id dptf-id amount false)
        )
    )
    (defun C_StakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|OrtoFungibleStakeFlow
                patron executor executee pool-id dpof-id nonces nonce-amounts true)
        )
    )
    (defun C_UnstakeOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal])
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|OrtoFungibleStakeFlow
                patron executor executee pool-id dpof-id nonces nonce-amounts false)
        )
    )
    (defun C_StakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id true nonces nonce-amounts true)
        )
    )
    (defun C_UnstakeSemiFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id true nonces nonce-amounts false)
        )
    )
    (defun C_StakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id false nonces nonce-amounts true)
        )
    )
    (defun C_UnstakeNonFungibleCollectable:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         nonces:[integer] nonce-amounts:[integer])
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|CollectableStakeFlow
                patron executor executee pool-id collectable-id false nonces nonce-amounts false)
        )
    )
    (defun XI_1|TrueFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal direction:bool)
        (require-capability (P|SECURE-CALLER))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::XE_TrueFungibleStakeFlowWithBundle
                patron executor executee pool-id dptf-id amount direction
                (ref-RPS::URC_BuildStakeSettleBundleShort pool-id executee))
        )
    )
    (defun XI_1|OrtoFungibleStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (require-capability (P|SECURE-CALLER))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::XE_OrtoFungibleStakeFlowWithBundle
                patron executor executee pool-id dpof-id nonces nonce-amounts direction
                (ref-RPS::URC_BuildStakeSettleBundleShort pool-id executee))
        )
    )
    (defun XI_1|CollectableStakeFlow:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         son:bool nonces:[integer] nonce-amounts:[integer] direction:bool)
        (require-capability (P|SECURE-CALLER))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
            )
            (ref-FVT::XE_CollectableStakeFlowWithBundle
                patron executor executee pool-id collectable-id son nonces nonce-amounts direction
                (ref-RPS::URC_BuildStakeSettleBundleShort pool-id executee))
        )
    )
)


;; --- tables for 05b_STAKE.pact (2 defined) ---
;; NEW MODULE this round -- not live on chain, so its tables do
;; not exist yet and these create-table calls are ACTIVE.
(create-table P|T)
(create-table P|MT)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact ==============
(interface AcquisitionVacateV14
    @doc "Interface for the AQP pool-vacate subsystem. Declares UC_ helpers for slice \
        \ sizing, URC_/URH_ readers for vacate progress, per-asset inventory and gas-bounded \
        \ owner-array checks, URHC_ slice-plan builders, per-fungibility XB_Vacate leg \
        \ writers, the CC_FullVacate drain flow, and C_AbortVacate/C_FinalizeVacate client \
        \ entrypoints returning IGNIS OutputCumulators."
    (defun GOV|Demiurgoi ())
    (defun UC_ComputeMinSliceCount:integer (unit-count:integer vacate-kind:integer))
    (defun UC_ZeroIntAmountsMatrix:[[integer]] (nonces-array:[[integer]]))
    (defun UR_VacateInProgress:bool (pool-id:string))
    (defun URC_PoolFullyVacated:bool (pool-id:string))
    (defun URC_TfOwnerArraysGasOk:bool (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun URC_BatchOwnerArraysGasOk:bool (owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] gas-max:integer))
    (defun URHC_BuildVacateSlicePlan:object
        (pool-id:string asset-id:string vacate-kind:integer slice-count:integer))
    (defun URHC_VacateUnitCountForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer))
    (defun URH_VacateTfInventory:object (pool-id:string dptf-id:string))
    (defun URH_VacateOfInventory:object (pool-id:string dpof-id:string))
    (defun URH_VacateCollectableInventory:object (pool-id:string collectable-id:string son:bool))
    (defun XB_VacateTrueFungible:object{IgnisCollectorV4.OutputCumulator} (executor:string pool-id:string))
    (defun XB_VacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string dpof-id:string))
    (defun XB_VacateSemiFungible:object{IgnisCollectorV4.OutputCumulator} (executor:string pool-id:string dpsf-id:string))
    (defun XB_VacateNonFungible:object{IgnisCollectorV4.OutputCumulator} (executor:string pool-id:string dpnf-id:string))
    (defun CC_FullVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string))
    (defun CCp_BatchVacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun CCp_BatchVacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun CCp_BatchVacateCollectables:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun CCp_BatchDrainTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string owner-ids:[string] beneficiary-ids:[string] amounts:[decimal]))
    (defun CCp_BatchDrainOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]]))
    (defun CCp_BatchDrainCollectable:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun C_AbortVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string))
    (defun C_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string))
    (defun CAP_VctVacatePoolOwner (pool-id:string))
    (defun UC_BatchNonceTotal:integer (nonces-array:[[integer]]))
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer))
    (defun UC_DecimalAmountsMatrixToInt:[[integer]] (rows:[[decimal]]))
    (defun UC_DecimalAmountsRowToInt:[integer] (amounts:[decimal]))
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ())
    (defun UC_GasMaxForKind:integer (vacate-kind:integer))
    (defun UC_OwnerRowNonceTotal:integer (owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun UC_VacateCollectableLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun UC_VacateDecimalAmountsToIntegers:[integer] (amounts:[decimal]))
    (defun UC_VacateKindSon:bool (vacate-kind:integer))
    (defun UC_VacateMergeDecimalNonceRowsForBeneficiary:object (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[decimal]]))
    (defun UC_VacateMergeIntNonceRowsForBeneficiary:object (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun UC_VacateOfLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun UC_VacateOrtoDestinations:[string] (owner-ids:[string] beneficiary-ids:[string]))
    (defun UC_VacateSumAmountForBeneficiaryFromLegs:decimal (beneficiary-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun UC_VacateTfLegsToTftBulkArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun UC_VacateUniqueBeneficiaries:[string] (beneficiary-ids:[string]))
    (defun UC_VacateUniqueBeneficiariesFromLegs:[string] (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun UC_ZeroIntAmountsRow:[integer] (nonces:[integer]))
    (defun UEV_ExecutorIzVacatePoolOwner (executor:string pool-id:string))
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string))
    (defun URHC_VacateNonceTotalForKind:integer (pool-id:string asset-id:string vacate-kind:integer))
    (defun URHC_VacateOwnerCountForKind:integer (pool-id:string asset-id:string vacate-kind:integer))
    (defun UR_VacateSessionFields:object (pool-id:string))
    (defun UC_VacateBulkDestinations:[string] (destinations:[string]))
    (defun UC_VacateMergeIntRowsByDestination:object (destinations:[string] nonces-array:[[integer]] amounts-array:[[integer]]))
    (defun UC_VacateMergeNonceRowsByDestination:object (destinations:[string] nonces-array:[[integer]]))
    (defun URCi_BatchDrainCollectable:decimal (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchDrainOrtoFungible:decimal (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchDrainTrueFungible:decimal (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun URCi_BatchVacateCollectables:decimal (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchVacateOrtoFungible:decimal (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]))
    (defun URCi_BatchVacateTrueFungible:decimal (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]))
    (defun URCi_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator} ())
    (defun URCi_FullVacate:decimal (pool-id:string
         tf-lanes:[object{AcquisitionSchemasV11.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-son:bool))
    (defun URCi_VacateNonFungible:decimal (pool-id:string dpnf-id:string))
    (defun URCi_VacateOrtoFungible:decimal (pool-id:string dpof-id:string))
    (defun URCi_VacateSemiFungible:decimal (pool-id:string dpsf-id:string))
    (defun URCi_VacateTrueFungible:decimal (pool-id:string))
)
(module AQP-VCT GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionVacateV14)
    (defconst GOV|MD_VCT (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|VCT_ADMIN)))
    (defcap GOV|VCT_ADMIN () (enforce-guard GOV|MD_VCT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defconst P|I (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})                          
    (deftable P|MT:{OuronetPolicyV2.P|MS})                        
    (defcap P|VCT|CALLER ()
        true
    )
    (defcap P|VCT|REMOTE-GOV ()
        true
    )
    (defcap P|VCT|RECIPE ()
        (compose-capability (P|VCT|CALLER))
        (compose-capability (P|VCT|REMOTE-GOV))
        (compose-capability (SECURE))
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
        (with-capability (GOV|VCT_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|VCT_ADMIN)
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
        (with-capability (GOV|VCT_ADMIN)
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
        (with-capability (GOV|VCT_ADMIN)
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
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|FVT:module{OuronetPolicyV2} AQP-FVT)
                (ref-P|RPS:module{OuronetPolicyV2} RPS)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (dg:guard (create-capability-guard (SECURE)))
                (mg:guard (create-capability-guard (P|VCT|CALLER)))
                (rg:guard (create-capability-guard (P|VCT|REMOTE-GOV)))
            )
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|FVT::P|A_AddIMP dg)
            (ref-P|RPS::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "VCT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
        )
    )
    (defconst BAR (CT_Bar))
    (defconst AQP|SC_NAME (CT_AqpScName))
    (defconst VACATE-KIND-TF 1)
    (defconst VACATE-KIND-OF 2)
    (defconst VACATE-KIND-DPSF 3)
    (defconst VACATE-KIND-DPNF 4)
    (defconst VACATE-FULL-MAX-LEGS 128)
    (defconst VACATE-FULL-MAX-NONCES 512)
    (defconst VACATE-GAS-MAX-TF 24)                     
    (defconst VACATE-GAS-MAX-OF 33)                     
    (defconst VACATE-GAS-MAX-DPSF 29)
    (defconst VACATE-GAS-MAX-DPNF 30)
    (defconst VACATE-GAS-BUDGET 2000000)
    (defconst VACATE-GAS-PER-BEN 75000)
    (defconst VACATE-GAS-PER-POS 4000)
    (defcap SECURE () true)
    (defcap VCT|C>TRUE-FUNGIBLE-VACATE
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (class-ok:bool (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id))
                (asset-ok:bool (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (gas-ok:bool (URC_TfOwnerArraysGasOk owner-ids beneficiary-ids amounts))
                (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
                    (UC_TfLegsFromParallelArrays owner-ids beneficiary-ids amounts))
                (owners-ok:bool (URC_VacateTfLegsOk pool-id dptf-id legs))
            )
            (enforce (fold (and) true [class-ok asset-ok gas-ok owners-ok]) "Invalid TF vacate cap input")
            (CAP_VctVacatePoolOwner pool-id)
            (UEV_TrueFungibleStakeNotReserved dptf-id)
            (compose-capability (P|VCT|RECIPE))
        )
    )
    (defcap VCT|C>ORTO-FUNGIBLE-VACATE-BATCH
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (asset-ok:bool (ref-AQP::URC_StakeOrtoFungibleDpofMatchesPool pool-id dpof-id))
                (gas-ok:bool (URC_BatchOwnerArraysGasOk owner-ids beneficiary-ids nonces-array VACATE-GAS-MAX-OF))
                (legs-ok:bool
                    (URC_VacateOrtoLegsOk pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array))
            )
            (enforce (fold (and) true [asset-ok gas-ok legs-ok]) "Invalid OF vacate batch")
            (CAP_VctVacatePoolOwner pool-id)
            (compose-capability (P|VCT|RECIPE))
        )
    )
    (defcap VCT|C>COLLECTABLE-VACATE-BATCH
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (class-ok:bool (ref-AQP::URC_StakeCollectablePoolClassOk pool-id son))
                (asset-ok:bool (ref-AQP::URC_StakeCollectableMatchesPool pool-id collectable-id))
                (gas-max:integer
                    (if son VACATE-GAS-MAX-DPSF VACATE-GAS-MAX-DPNF)
                )
                (gas-ok:bool (URC_BatchOwnerArraysGasOk owner-ids beneficiary-ids nonces-array gas-max))
                (legs-ok:bool
                    (URC_VacateCollectableLegsOk pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array))
            )
            (enforce (fold (and) true [class-ok asset-ok gas-ok legs-ok]) "Invalid collectable vacate batch")
            (CAP_VctVacatePoolOwner pool-id)
            (compose-capability (P|VCT|RECIPE))
        )
    )
    (defcap VCT|C>LEGS-TRUE-FUNGIBLE-VACATE
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
            finalize:bool
        )
        @event
        (compose-capability
            (VCT|C>TRUE-FUNGIBLE-VACATE pool-id dptf-id owner-ids beneficiary-ids amounts)
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>LEGS-ORTO-FUNGIBLE-VACATE
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
            finalize:bool
        )
        @event
        (compose-capability
            (VCT|C>ORTO-FUNGIBLE-VACATE-BATCH
                pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array
            )
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>LEGS-COLLECTABLE-VACATE
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
            finalize:bool
        )
        @event
        (compose-capability
            (VCT|C>COLLECTABLE-VACATE-BATCH
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array
            )
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>ABORT-VACATE-POOL
        (executor:string pool-id:string)
        @event
        (CAP_VctVacatePoolOwner pool-id)
        (UEV_ExecutorIzVacatePoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap VCT|C>FINALIZE-VACATE (executor:string pool-id:string)
        @event
        (CAP_VctVacatePoolOwner pool-id)
        (UEV_ExecutorIzVacatePoolOwner executor pool-id)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (enforce (ref-AQP::UR_AQP|PoolVacateInProgress pool-id) "Finalize: no vacate in progress on this pool")
            (enforce (URC_PoolFullyVacated pool-id) "Finalize: pool not fully drained (nns != 0)")
        )
        (compose-capability (SECURE))
    )
    (defcap VCT|C>VACATE (executor:string pool-id:string)
        @event
        (CAP_VctVacatePoolOwner pool-id)
        (UEV_ExecutorIzVacatePoolOwner executor pool-id)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (enforce (contains (ref-AQP::UR_AQP|PoolAqpClass pool-id) [0 1 2 3 4])
                "VCT|C>VACATE: unknown aqp-class")
        )
        (compose-capability (SECURE))
        (compose-capability (P|VCT|RECIPE))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_AqpScName:string ()
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    (defun UDC_TfSlicePayload:object{AcquisitionSchemasV11.VCT|SlicePayload}
        (
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        {"pool-id"              : pool-id
        ,"asset-id"             : asset-id
        ,"vacate-asset-kind"    : vacate-asset-kind
        ,"owner-ids"            : owner-ids
        ,"beneficiary-ids"      : beneficiary-ids
        ,"amounts"              : amounts
        ,"nonces-array"         : []
        ,"amounts-array"        : []}
    )
    (defun UDC_NonceSlicePayload:object{AcquisitionSchemasV11.VCT|SlicePayload}
        (
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        {"pool-id"              : pool-id
        ,"asset-id"             : asset-id
        ,"vacate-asset-kind"    : vacate-asset-kind
        ,"owner-ids"            : owner-ids
        ,"beneficiary-ids"      : beneficiary-ids
        ,"amounts"              : []
        ,"nonces-array"         : nonces-array
        ,"amounts-array"        : amounts-array}
    )
    (defun UDC_VacateSlicePlan:object{AcquisitionSchemasV11.VCT|VacateSlicePlan}
        (
            vacate-job-id:string
            pool-id:string
            asset-id:string
            vacate-asset-kind:integer
            slice-count:integer
            slices:[object{AcquisitionSchemasV11.VCT|SlicePayload}]
        )
        {"vacate-job-id"        : vacate-job-id
        ,"pool-id"              : pool-id
        ,"asset-id"             : asset-id
        ,"vacate-asset-kind"    : vacate-asset-kind
        ,"slice-count"          : slice-count
        ,"slices"               : slices}
    )
    (defun UDC_VacateTfLeg:object{AcquisitionSchemasV11.VCT|VacateTfLeg}
        (owner-id:string beneficiary-id:string balance:decimal)
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "balance" : balance}
    )
    (defun UDC_VacateNonceRow:object{AcquisitionSchemasV11.VCT|VacateNonceRow}
        (owner-id:string beneficiary-id:string nonce:integer balance:decimal)
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "nonce" : nonce, "balance" : balance}
    )
    (defun UDC_VacateNonceLeg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}
        (owner-id:string beneficiary-id:string nonces:[integer] amounts:[decimal])
        {"owner-id" : owner-id, "beneficiary-id" : beneficiary-id, "nonces" : nonces, "amounts" : amounts}
    )
    (defun UDC_VacateTfLane:object{AcquisitionSchemasV11.VCT|VacateTfLane}
        (asset-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        {"asset-id" : asset-id, "legs" : legs}
    )
    (defun UDC_VacateNonceLane:object{AcquisitionSchemasV11.VCT|VacateNonceLane}
        (asset-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        {"asset-id" : asset-id, "legs" : legs}
    )
    (defun UDC_VacateTfInventory:object{AcquisitionSchemasV11.VCT|VacateTfInventory}
        (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        {"legs" : legs, "leg-count" : (length legs)}
    )
    (defun UDC_VacateNonceLegInventory:object{AcquisitionSchemasV11.VCT|VacateNonceLegInventory}
        (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        {"legs" : legs, "leg-count" : (length legs)}
    )
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )
    (defun UC_CeilDiv:integer (numerator:integer denominator:integer)
        (if (<= denominator 0)
            numerator
            (let
                (
                    (q:integer (/ numerator denominator))
                    (r:integer (mod numerator denominator))
                )
                (if (= r 0) q (+ q 1))
            )
        )
    )
    (defun UC_GasMaxForKind:integer (vacate-kind:integer)
        (if (= vacate-kind VACATE-KIND-TF)
            VACATE-GAS-MAX-TF
            (if (= vacate-kind VACATE-KIND-OF)
                VACATE-GAS-MAX-OF
                (if (= vacate-kind VACATE-KIND-DPSF) VACATE-GAS-MAX-DPSF VACATE-GAS-MAX-DPNF)
            )
        )
    )
    (defun UC_ComputeMinSliceCount:integer (unit-count:integer vacate-kind:integer)
        (let
            (
                (slice-size:integer (/ (- VACATE-GAS-BUDGET VACATE-GAS-PER-BEN) VACATE-GAS-PER-POS))
                (raw:integer (UC_CeilDiv unit-count slice-size))
            )
            (if (> raw 1) raw 1)
        )
    )
    (defun UC_BatchNonceTotal:integer (nonces-array:[[integer]])
        (fold
            (+)
            0
            (map (lambda (ns:[integer]) (length ns)) nonces-array)
        )
    )
    (defun UC_OwnerRowNonceTotal:integer (owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (fold
            (+)
            0
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (length (at "nonces" row))) owner-rows)
        )
    )
    (defun UC_SplitNonceOwnerRowToMax:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (owner-row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg} max-nonces:integer)
        (let
            (
                (ns:[integer] (at "nonces" owner-row))
                (ams:[decimal] (at "amounts" owner-row))
                (owner-id:string (at "owner-id" owner-row))
                (beneficiary-id:string (at "beneficiary-id" owner-row))
                (L:integer (length ns))
                (chunk-count:integer (UC_CeilDiv L max-nonces))
            )
            (if (<= L max-nonces)
                [owner-row]
                (map
                    (lambda (chunk-idx:integer)
                        (let
                            (
                                (start:integer (* chunk-idx max-nonces))
                                (cnt:integer
                                    (if (< max-nonces (- L start)) max-nonces (- L start))
                                )
                            )
                            {
                                "owner-id": owner-id,
                                "beneficiary-id": beneficiary-id,
                                "nonces": (take cnt (drop start ns)),
                                "amounts": (take cnt (drop start ams))
                            }
                        )
                    )
                    (enumerate 0 (- chunk-count 1))
                )
            )
        )
    )
    (defun UC_ExpandNonceOwnerRowsForGasMax:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] max-nonces:integer)
        (fold
            (lambda
                (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
                    owner-row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}
                )
                (+ acc (UC_SplitNonceOwnerRowToMax owner-row max-nonces))
            )
            []
            owner-rows
        )
    )
    (defun UC_VacateKindSon:bool (vacate-kind:integer)
        (= vacate-kind VACATE-KIND-DPSF)
    )
    (defun UC_ZeroIntAmountsRow:[integer] (nonces:[integer])
        (map (lambda (_:integer) 0) nonces)
    )
    (defun UC_ZeroIntAmountsMatrix:[[integer]] (nonces-array:[[integer]])
        (map UC_ZeroIntAmountsRow nonces-array)
    )
    (defun UC_DecimalAmountsRowToInt:[integer] (amounts:[decimal])
        (map (lambda (a:decimal) (floor a)) amounts)
    )
    (defun UC_DecimalAmountsMatrixToInt:[[integer]] (rows:[[decimal]])
        (map UC_DecimalAmountsRowToInt rows)
    )
    (defun UC_TfSlicePayloadFromOwnerRows:object{AcquisitionSchemasV11.VCT|SlicePayload}
        (pool-id:string asset-id:string owner-rows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (UDC_TfSlicePayload
            pool-id
            asset-id
            VACATE-KIND-TF
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "owner-id" row)) owner-rows)
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "beneficiary-id" row)) owner-rows)
            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "balance" row)) owner-rows)
        )
    )
    (defun UC_NonceSlicePayloadFromOwnerRows:object{AcquisitionSchemasV11.VCT|SlicePayload}
        (pool-id:string asset-id:string vacate-kind:integer owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (let
            (
                (nonces-array:[[integer]]
                    (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" row)) owner-rows)
                )
                (amounts-array:[[integer]]
                    (if (= vacate-kind VACATE-KIND-OF)
                        (UC_ZeroIntAmountsMatrix nonces-array)
                        (UC_DecimalAmountsMatrixToInt
                            (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "amounts" row)) owner-rows)
                        )
                    )
                )
            )
            (UDC_NonceSlicePayload
                pool-id
                asset-id
                vacate-kind
                (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" row)) owner-rows)
                (map (lambda (row:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" row)) owner-rows)
                nonces-array
                amounts-array
            )
        )
    )
    (defun UC_BuildTfVacateSlicePlanFromOwnerRows:object{AcquisitionSchemasV11.VCT|VacateSlicePlan}
        (
            pool-id:string
            asset-id:string
            slice-count:integer
            owner-rows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
        )
        (let
            (
                (L:integer (length owner-rows))
                (N:integer slice-count)
                (owners-per-slice:integer (UC_CeilDiv L N))
            )
            (UDC_VacateSlicePlan
                ""
                pool-id
                asset-id
                VACATE-KIND-TF
                slice-count
                (map
                    (lambda (slice-idx:integer)
                        (let
                            (
                                (start:integer (* slice-idx owners-per-slice))
                                (count:integer
                                    (if (< owners-per-slice (- L start)) owners-per-slice (- L start))
                                )
                                (slice-owner-rows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
                                    (if (= count 0) [] (take count (drop start owner-rows)))
                                )
                            )
                            (UC_TfSlicePayloadFromOwnerRows pool-id asset-id slice-owner-rows)
                        )
                    )
                    (enumerate 0 (- N 1))
                )
            )
        )
    )
    (defun UC_BuildNonceVacateSlicePlanFromOwnerRows:object{AcquisitionSchemasV11.VCT|VacateSlicePlan}
        (
            pool-id:string
            asset-id:string
            vacate-kind:integer
            slice-count:integer
            owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        )
        (let
            (
                (L:integer (length owner-rows))
                (N:integer slice-count)
                (owners-per-slice:integer (UC_CeilDiv L N))
            )
            (UDC_VacateSlicePlan
                ""
                pool-id
                asset-id
                vacate-kind
                slice-count
                (map
                    (lambda (slice-idx:integer)
                        (let
                            (
                                (start:integer (* slice-idx owners-per-slice))
                                (count:integer
                                    (if (< owners-per-slice (- L start)) owners-per-slice (- L start))
                                )
                                (slice-owner-rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
                                    (if (= count 0) [] (take count (drop start owner-rows)))
                                )
                            )
                            (UC_NonceSlicePayloadFromOwnerRows pool-id asset-id vacate-kind slice-owner-rows)
                        )
                    )
                    (enumerate 0 (- N 1))
                )
            )
        )
    )
    (defun UC_MergeVacateNonceRowIntoLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] owner-id:string beneficiary-id:string nonce:integer amount:decimal)
        (if (= (length acc) 0)
            [
                (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
            ]
            (let
                (
                    (last-idx:integer (- (length acc) 1))
                    (last:object{AcquisitionSchemasV11.VCT|VacateNonceLeg} (at last-idx acc))
                    (last-owner:string (at "owner-id" last))
                    (last-ben:string (at "beneficiary-id" last))
                )
                (if (and (= owner-id last-owner) (= beneficiary-id last-ben))
                    (+ (take last-idx acc)
                        [
                            (UDC_VacateNonceLeg
                                owner-id
                                beneficiary-id
                                (+ (at "nonces" last) [nonce])
                                (+ (at "amounts" last) [amount])
                            )
                        ]
                    )
                    (+ acc
                        [
                            (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
                        ]
                    )
                )
            )
        )
    )
    (defun UC_MergeVacateCollectableRowIntoLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] owner-id:string beneficiary-id:string nonce:integer amount:decimal)
        (if (= (length acc) 0)
            [
                (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
            ]
            (let
                (
                    (last-idx:integer (- (length acc) 1))
                    (last:object{AcquisitionSchemasV11.VCT|VacateNonceLeg} (at last-idx acc))
                    (last-owner:string (at "owner-id" last))
                    (last-ben:string (at "beneficiary-id" last))
                )
                (if (and (= owner-id last-owner) (= beneficiary-id last-ben))
                    (+ (take last-idx acc)
                        [
                            (UDC_VacateNonceLeg
                                owner-id
                                beneficiary-id
                                (+ (at "nonces" last) [nonce])
                                (+ (at "amounts" last) [amount])
                            )
                        ]
                    )
                    (+ acc
                        [
                            (UDC_VacateNonceLeg owner-id beneficiary-id [nonce] [amount])
                        ]
                    )
                )
            )
        )
    )
    (defun UC_VacateDecimalAmountsToIntegers:[integer] (amounts:[decimal])
        (UC_DecimalAmountsRowToInt amounts)
    )
    (defun UC_VacateOfLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        {
            "owner-ids"             : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" leg)) legs)
            ,"beneficiary-ids"      : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" leg)) legs)
            ,"nonces-array"         : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" leg)) legs)
            ,"nonce-amounts-array"  : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "amounts" leg)) legs)
        }
    )
    (defun UC_VacateCollectableLegsToVacateArrays:object (legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        {
            "owner-ids"         : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" leg)) legs)
            ,"beneficiary-ids"  : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" leg)) legs)
            ,"nonces-array"     : (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" leg)) legs)
            ,"amounts-array"    : (map
                (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                    (UC_VacateDecimalAmountsToIntegers (at "amounts" leg))
                )
                legs
            )
        }
    )
    (defun UC_VacateUniqueBeneficiaries:[string] (beneficiary-ids:[string])
        (fold (lambda (acc:[string] b:string) (if (contains b acc) acc (+ acc [b]))) [] beneficiary-ids)
    )
    (defun UC_VacateOrtoDestinations:[string] (owner-ids:[string] beneficiary-ids:[string])
        (zip (lambda (o:string b:string) (if (= o AQP|SC_NAME) b o)) owner-ids beneficiary-ids)
    )
    (defun UC_VacateBulkDestinations:[string] (destinations:[string])
        (fold (lambda (acc:[string] d:string) (if (contains d acc) acc (+ acc [d]))) [] destinations)
    )
    (defun UC_VacateMergeIntRowsByDestination:object
        (destinations:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        (if (= (length destinations) 0)
            {"destinations": [], "nonces-array": [], "amounts-array": []}
            (let
                (
                    (uniq:[string] (UC_VacateBulkDestinations destinations))
                    (idxs:[integer] (enumerate 0 (- (length destinations) 1)))
                )
                {
                    "destinations": uniq
                   ,"nonces-array"
                        : (map
                            (lambda (d:string)
                                (fold (lambda (acc:[integer] i:integer)
                                        (if (= d (at i destinations)) (+ acc (at i nonces-array)) acc))
                                      [] idxs))
                            uniq)
                   ,"amounts-array"
                        : (map
                            (lambda (d:string)
                                (fold (lambda (acc:[integer] i:integer)
                                        (if (= d (at i destinations)) (+ acc (at i amounts-array)) acc))
                                      [] idxs))
                            uniq)
                }
            )
        )
    )
    (defun UC_VacateMergeNonceRowsByDestination:object
        (destinations:[string] nonces-array:[[integer]])
        (if (= (length destinations) 0)
            {"destinations": [], "nonces-array": []}
            (let
                (
                    (uniq:[string] (UC_VacateBulkDestinations destinations))
                    (idxs:[integer] (enumerate 0 (- (length destinations) 1)))
                )
                {
                    "destinations": uniq
                   ,"nonces-array"
                        : (map
                            (lambda (d:string)
                                (fold (lambda (acc:[integer] i:integer)
                                        (if (= d (at i destinations)) (+ acc (at i nonces-array)) acc))
                                      [] idxs))
                            uniq)
                }
            )
        )
    )
    (defun UC_VacateMergeDecimalNonceRowsForBeneficiary:object
        (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[decimal]])
        (if (= (length beneficiary-ids) 0)
            {"nonces": [], "amounts": []}
            (fold
                (lambda (acc:object idx:integer)
                    (if (= beneficiary-id (at idx beneficiary-ids))
                        {"nonces": (+ (at "nonces" acc) (at idx nonces-array)), "amounts": (+ (at "amounts" acc) (at idx amounts-array))}
                        acc))
                {"nonces": [], "amounts": []}
                (enumerate 0 (- (length beneficiary-ids) 1))
            )
        )
    )
    (defun UC_VacateMergeIntNonceRowsForBeneficiary:object
        (beneficiary-id:string beneficiary-ids:[string] nonces-array:[[integer]] amounts-array:[[integer]])
        (if (= (length beneficiary-ids) 0)
            {"nonces": [], "amounts": []}
            (fold
                (lambda (acc:object idx:integer)
                    (if (= beneficiary-id (at idx beneficiary-ids))
                        {"nonces": (+ (at "nonces" acc) (at idx nonces-array)), "amounts": (+ (at "amounts" acc) (at idx amounts-array))}
                        acc))
                {"nonces": [], "amounts": []}
                (enumerate 0 (- (length beneficiary-ids) 1))
            )
        )
    )
    (defun UC_VacateUniqueBeneficiariesFromLegs:[string]
        (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (fold
            (lambda (acc:[string] leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                (let
                    (
                        (b:string (at "beneficiary-id" leg))
                    )
                    (if (contains b acc) acc (+ acc [b]))
                )
            )
            []
            legs
        )
    )
    (defun UC_VacateSumAmountForBeneficiaryFromLegs:decimal
        (beneficiary-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (fold
            (+)
            0.0
            (map
                (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                    (if (= beneficiary-id (at "beneficiary-id" leg))
                        (at "balance" leg)
                        0.0
                    )
                )
                legs
            )
        )
    )
    (defun UC_TfLegsFromParallelArrays:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
        (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        (if (= (length owner-ids) 0)
            []
            (map
                (lambda (idx:integer)
                    (UDC_VacateTfLeg
                        (at idx owner-ids)
                        (at idx beneficiary-ids)
                        (at idx amounts)
                    )
                )
                (enumerate 0 (- (length owner-ids) 1))
            )
        )
    )
    (defun UC_VacateTfLegsToTftBulkArrays:object
        (legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (let
            (
                (owners:[string]
                    (UC_VacateBulkDestinations
                        (map (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (at "owner-id" leg)) legs)))
            )
            {
                "receiver-array" : [owners]
                ,"transfer-amount-array"
                    : [
                        (map
                            (lambda (o:string)
                                (fold (+) 0.0
                                    (map
                                        (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                                            (if (= o (at "owner-id" leg)) (at "balance" leg) 0.0)
                                        )
                                        legs
                                    )
                                )
                            )
                            owners
                        )
                    ]
            }
        )
    )
    (defun URCi_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator} ()
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_FinalizeVacate" "usage")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_BatchVacateTrueFungible:decimal
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS) (ref-TFT:module{TrueFungibleTransferV4} TFT))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (unique-benefs:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                        (n-live:integer (length (ref-ANK::UR_ANK|AnchorsForAsset dptf-id)))
                        (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                        (score-delta:decimal (ref-RPS::URC_StakeScoreDeltaSum pool-id))
                    )
                    (fold (+) 0.0
                        [ (* (ref-RPSC::URC_TierMedium) (dec (length legs)))                                 
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (fold (+) 0.0
                                          [ (ref-RPSC::URC_TierBiggest)                                      
                                            (ref-RPSC::URC_TierFixed (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live)) 
                                            (ref-RPSC::URC_TierBiggest)                                      
                                            (ref-RPSC::URC_TierFixed score-delta)                            
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef)))) 
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))  
                                          ]))
                                  unique-benefs))
                          (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                              (ref-TFT::URCi_MultiBulkTransferCumulator [dptf-id] AQP|SC_NAME
                                  (at "receiver-array" bulk-arr) (at "transfer-amount-array" bulk-arr))))
                        ])
                )
            )
        ))
    (defun URCi_BatchVacateOrtoFungible:decimal
        (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (all-nonces:[integer] (fold (+) [] nonces-array))
                        (score-delta:decimal (ref-RPSC::URC_StakeScoreDeltaSumForClasses pool-id [0 2]))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                              (ref-DPOF::URCi_MoveCumulator dpof-id all-nonces false)))
                          (* (ref-RPSC::URC_TierMedium) (dec (length all-nonces)))                            
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (fold (+) 0.0
                                          [ (ref-RPSC::URC_TierFixed score-delta)                             
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef)))) 
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))   
                                          ]))
                                  unique-benefs))
                        ])
                )
            )
        ))
    (defun URCi_BatchVacateCollectables:decimal
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-DPDC-T:module{DpdcTransferV3} DPDC-T) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                        (amounts-array:[[integer]]
                            (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                                    (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs))
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (score-delta:decimal (ref-RPSC::URC_StakeScoreDeltaSumForClasses pool-id (if son [3] [4])))
                        (anchor-flat:decimal (+ (ref-RPSC::URC_TierMedium) (ref-RPSC::URC_TierBiggest)))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                              (ref-DPDC-T::URCi_BulkTransferCumulator collectable-id son AQP|SC_NAME
                                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                                  nonces-array amounts-array)))
                          (* (* 2.0 (ref-RPSC::URC_TierMedium)) (dec (length (fold (+) [] nonces-array))))    
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (fold (+) 0.0
                                          [ (ref-RPSC::URC_TierFixed anchor-flat)                             
                                            (ref-RPSC::URC_TierFixed score-delta)                             
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef)))) 
                                            (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis))   
                                          ]))
                                  unique-benefs))
                        ])
                )
            )
        ))
    (defun URCi_BatchDrainTrueFungible:decimal
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK) (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS) (ref-TFT:module{TrueFungibleTransferV4} TFT))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (unique-benefs:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                        (n-live:integer (length (ref-ANK::UR_ANK|AnchorsForAsset dptf-id)))
                        (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                        (anchor-ifp:decimal (+ (ref-RPSC::URC_TierFixed (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live)) (ref-RPSC::URC_TierBiggest)))
                        (checkpoint:decimal (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis)))
                    )
                    (fold (+) 0.0
                        [ (* (dec (length legs)) (+ (ref-RPSC::URC_TierMedium) (ref-RPSC::URC_TierBiggest)))    
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (if (= (- (ref-AQP::UR_AQP|UserUnn pool-id benef)
                                                (length (filter (lambda (l:object{AcquisitionSchemasV11.VCT|VacateTfLeg}) (= (at "beneficiary-id" l) benef)) legs)))
                                             0)
                                          (+ (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef))))
                                             (+ checkpoint anchor-ifp))
                                          0.0))
                                  unique-benefs))
                          (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                              (ref-TFT::URCi_MultiBulkTransferCumulator [dptf-id] AQP|SC_NAME
                                  (at "receiver-array" bulk-arr) (at "transfer-amount-array" bulk-arr))))
                        ])
                )
            )
        ))
    (defun URCi_BatchDrainOrtoFungible:decimal
        (pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (all-nonces:[integer] (fold (+) [] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs)))
                        (checkpoint:decimal (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis)))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                              (ref-DPOF::URCi_MoveCumulator dpof-id all-nonces false)))
                          (* (ref-RPSC::URC_TierMedium) (dec (length all-nonces)))                            
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (if (= (- (ref-AQP::UR_AQP|UserUnn pool-id benef)
                                                (fold (+) 0 (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (length (at "nonces" l)))
                                                                 (filter (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (= (at "beneficiary-id" l) benef)) legs))))
                                             0)
                                          (+ (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef))))
                                             checkpoint)
                                          0.0))
                                  unique-benefs))
                        ])
                )
            )
        ))
    (defun URCi_BatchDrainCollectable:decimal
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (let ((ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let ((ref-AQP:module{AcquisitionPoolsV6} AQP-POOL) (ref-DPDC-T:module{DpdcTransferV3} DPDC-T) (ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
                (let
                    (
                        (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                        (nonces-array:[[integer]] (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs))
                        (amounts-array:[[integer]]
                            (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                                    (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs))
                        (unique-benefs:[string]
                            (UC_VacateUniqueBeneficiaries
                                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)))
                        (checkpoint:decimal (ref-RPSC::URC_TierFixed (ref-RPS::URC_CheckpointStakeRpsIgnis)))
                    )
                    (fold (+) 0.0
                        [ (ref-RPSC::URC_TierFixed (ref-I|OURONET::OI|UC_IfpFromOutputCumulator               
                              (ref-DPDC-T::URCi_BulkTransferCumulator collectable-id son AQP|SC_NAME
                                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                                  nonces-array amounts-array)))
                          (* (* 2.0 (ref-RPSC::URC_TierMedium)) (dec (length (fold (+) [] nonces-array))))    
                          (* (+ (ref-RPSC::URC_TierMedium) (ref-RPSC::URC_TierBiggest)) (dec (length legs)))    
                          (fold (+) 0.0
                              (map
                                  (lambda (benef:string)
                                      (if (= (- (ref-AQP::UR_AQP|UserUnn pool-id benef)
                                                (fold (+) 0 (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (length (at "nonces" l)))
                                                                 (filter (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (= (at "beneficiary-id" l) benef)) legs))))
                                             0)
                                          (+ (ref-RPSC::URC_TierFixed (ref-RPS::URC_BookStakeUnclaimedIgnis
                                                (at "distinct-fvts" (ref-RPS::URHC_BuildStakeSettleBundle pool-id benef))))
                                             checkpoint)
                                          0.0))
                                  unique-benefs))
                        ])
                )
            )
        ))
    (defun URCi_VacateTrueFungible:decimal (pool-id:string)
        (fold (+) 0.0
            (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateTfLane})
                     (URCi_BatchVacateTrueFungible pool-id (at "asset-id" l) (at "legs" l)))
                 (URH_VacateTrueFungiblePoolLegs pool-id)))
    )
    (defun URCi_VacateOrtoFungible:decimal (pool-id:string dpof-id:string)
        (URCi_BatchVacateOrtoFungible pool-id dpof-id
            (URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF))
    )
    (defun URCi_VacateSemiFungible:decimal (pool-id:string dpsf-id:string)
        (URCi_BatchVacateCollectables pool-id dpsf-id true
            (URHC_VacateNonceOwnerRowsRaw pool-id dpsf-id VACATE-KIND-DPSF))
    )
    (defun URCi_VacateNonFungible:decimal (pool-id:string dpnf-id:string)
        (URCi_BatchVacateCollectables pool-id dpnf-id false
            (URHC_VacateNonceOwnerRowsRaw pool-id dpnf-id VACATE-KIND-DPNF))
    )
    (defun URCi_FullVacate:decimal
        (pool-id:string
         tf-lanes:[object{AcquisitionSchemasV11.VCT|VacateTfLane}]
         of-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}]
         coll-son:bool)
        (fold (+) 0.0
            [ (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateTfLane})
                          (URCi_BatchVacateTrueFungible pool-id (at "asset-id" l) (at "legs" l))) tf-lanes))
              (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                          (URCi_BatchVacateOrtoFungible pool-id (at "asset-id" l) (at "legs" l))) of-lanes))
              (fold (+) 0.0
                  (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                          (URCi_BatchVacateCollectables pool-id (at "asset-id" l) coll-son (at "legs" l))) coll-lanes))
            ])
    )
    (defun URC_TfOwnerArraysGasOk:bool
        (owner-ids:[string] beneficiary-ids:[string] amounts:[decimal])
        (let
            (
                (l:integer (length owner-ids))
                (bens:integer (length (distinct beneficiary-ids)))
            )
            (fold
                (and)
                true
                [
                    (> l 0)
                    (= l (length beneficiary-ids))
                    (= l (length amounts))
                    (<= (+ (* bens VACATE-GAS-PER-BEN) (* l VACATE-GAS-PER-POS)) VACATE-GAS-BUDGET)
                ]
            )
        )
    )
    (defun URC_BatchOwnerArraysGasOk:bool
        (owner-ids:[string] beneficiary-ids:[string] nonces-array:[[integer]] gas-max:integer)
        (let
            (
                (l:integer (length owner-ids))
                (nonce-total:integer (UC_BatchNonceTotal nonces-array))
                (bens:integer (length (distinct beneficiary-ids)))
            )
            (fold
                (and)
                true
                [
                    (> l 0)
                    (> nonce-total 0)
                    (= l (length beneficiary-ids))
                    (= l (length nonces-array))
                    (<= (+ (* bens VACATE-GAS-PER-BEN) (* nonce-total VACATE-GAS-PER-POS)) VACATE-GAS-BUDGET)
                ]
            )
        )
    )
    (defun URC_VacateKindAssetOk:bool
        (pool-id:string asset-id:string vacate-kind:integer)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (if (= vacate-kind VACATE-KIND-TF)
                (fold
                    (and)
                    true
                    [
                        (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id)
                        (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id asset-id)
                    ]
                )
                (if (= vacate-kind VACATE-KIND-OF)
                    (ref-AQP::URC_StakeOrtoFungibleDpofMatchesPool pool-id asset-id)
                    (if (= vacate-kind VACATE-KIND-DPSF)
                        (fold
                            (and)
                            true
                            [
                                (ref-AQP::URC_StakeCollectablePoolClassOk pool-id true)
                                (ref-AQP::URC_StakeCollectableMatchesPool pool-id asset-id)
                            ]
                        )
                        (if (= vacate-kind VACATE-KIND-DPNF)
                            (fold
                                (and)
                                true
                                [
                                    (ref-AQP::URC_StakeCollectablePoolClassOk pool-id false)
                                    (ref-AQP::URC_StakeCollectableMatchesPool pool-id asset-id)
                                ]
                            )
                            false
                        )
                    )
                )
            )
        )
    )
    (defun URC_NonceAmountsAreZeroSentinel:bool (amounts-array:[[integer]])
        (fold
            (and)
            true
            (map
                (lambda (row:[integer])
                    (fold (and) true (map (lambda (x:integer) (= x 0)) row))
                )
                amounts-array
            )
        )
    )
    (defun URC_VacatePoolTfIds:[string] (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
            )
            (+
                [asset-id]
                (filter
                    (lambda (fid:string) (!= fid BAR))
                    [(ref-DPTF::UR_Frozen asset-id) (ref-DPTF::UR_Blessing asset-id)]
                )
            )
        )
    )
    (defun URC_VacatePoolOfIds:[string] (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (c:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
                (asset-id:string (ref-AQP::UR_AQP|PoolAssetId pool-id))
            )
            (if (= c 2)
                [asset-id]
                (filter
                    (lambda (sat-id:string) (!= sat-id BAR))
                    (if (= c 0)
                        [(ref-DPTF::UR_Sleeping asset-id)]
                        [(ref-DPTF::UR_Sleeping asset-id) (ref-DPTF::UR_Hibernation asset-id)]
                    )
                )
            )
        )
    )
    (defun URC_VacatePoolCollectableIds:[string] (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            [(ref-AQP::UR_AQP|PoolAssetId pool-id)]
        )
    )
    (defun URC_ResolveOfDecimalAmountsFromTracker
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
        )
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (if (= (length owner-ids) 0)
                []
                (map
                    (lambda (idx:integer)
                        (map
                            (lambda (n:integer)
                                (ref-AQP::UR_AQP|DPOFTrackerBalance
                                    pool-id dpof-id (at idx owner-ids) (at idx beneficiary-ids) n
                                )
                            )
                            (at idx nonces-array)
                        )
                    )
                    (enumerate 0 (- (length owner-ids) 1))
                )
            )
        )
    )
    (defun UR_VacateInProgress:bool (pool-id:string)
        (at "vacate-in-progress" (UR_VacateSessionFields pool-id))
    )
    (defun UR_VacateSessionFields:object
        (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (ref-AQP::UR_AQP|PoolVacateSession pool-id)
        )
    )
    (defun URC_VacateOrtoLegBeneficiaryOk:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer])
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (row-ben:string
                                    (ref-AQP::UR_AQP|DPOFTrackerBeneficiaryId pool-id dpof-id owner-id beneficiary-id n)
                                )
                            )
                            (= row-ben beneficiary-id)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateOrtoNoncesSufficient:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[decimal])
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (q:decimal (at idx nonce-amounts))
                                (bal:decimal
                                    (ref-AQP::UR_AQP|DPOFTrackerBalance pool-id dpof-id owner-id beneficiary-id n)
                                )
                            )
                            (= bal q)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateTfLegBalancesOk:bool
        (pool-id:string dptf-id:string owner-id:string beneficiary-id:string amount:decimal)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (staked-bal:decimal (ref-AQP::UR_AQP|DPTFTrackerBalance pool-id dptf-id owner-id beneficiary-id))
                (rollup-bal:decimal (ref-AQP::UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
            )
            (fold (and) true [(> amount 0.0) (= amount staked-bal) (>= rollup-bal amount)])
        )
    )
    (defun URC_VacateCollectableLegBeneficiaryOk:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer])
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (row-ben:string
                                    (if son
                                        (ref-AQP::UR_AQP|DPSFTrackerBeneficiaryId pool-id collectable-id owner-id beneficiary-id n)
                                        (ref-AQP::UR_AQP|DPNFTrackerBeneficiaryId pool-id collectable-id owner-id beneficiary-id n)
                                    )
                                )
                            )
                            (= row-ben beneficiary-id)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateCollectableNoncesSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (q:integer (at idx nonce-amounts))
                                (bal:decimal
                                    (if son
                                        (ref-AQP::UR_AQP|DPSFTrackerBalance pool-id collectable-id owner-id beneficiary-id n)
                                        (ref-AQP::UR_AQP|DPNFTrackerBalance pool-id collectable-id owner-id beneficiary-id n)
                                    )
                                )
                            )
                            (= bal (dec q))
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateCollectableRollupSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (l:integer (length nonces))
            )
            (fold
                (and)
                true
                (map
                    (lambda (idx:integer)
                        (let
                            (
                                (n:integer (at idx nonces))
                                (q:integer (at idx nonce-amounts))
                                (rollup-amt:integer
                                    (if son
                                        (ref-AQP::UR_AQP|BenDpsfNonceAmount beneficiary-id collectable-id n)
                                        (ref-AQP::UR_AQP|BenDpnfNonceAmount beneficiary-id collectable-id n)
                                    )
                                )
                            )
                            (>= rollup-amt q)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_VacateTfLegsOk:bool
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (let
            (
                (l:integer (length legs))
            )
            (fold
                (and)
                true
                [
                    (> l 0)
                    (<= l VACATE-FULL-MAX-LEGS)
                    (fold
                        (lambda (ok:bool leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                            (and
                                ok
                                (URC_VacateTfLegBalancesOk
                                    pool-id
                                    dptf-id
                                    (at "owner-id" leg)
                                    (at "beneficiary-id" leg)
                                    (at "balance" leg)
                                )
                            )
                        )
                        true
                        legs
                    )
                ]
            )
        )
    )
    (defun URC_VacateOrtoLegsOk:bool
        (pool-id:string dpof-id:string owner-ids:[string] beneficiary-ids:[string]
         nonces-array:[[integer]] nonce-amounts-array:[[decimal]])
        (let
            (
                (l:integer (length owner-ids))
            )
            (if (> l 0)
                (fold (and) true
                    (map
                        (lambda (idx:integer)
                            (and
                                (URC_VacateOrtoLegBeneficiaryOk
                                    pool-id dpof-id (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array))
                                (URC_VacateOrtoNoncesSufficient
                                    pool-id dpof-id (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array) (at idx nonce-amounts-array))
                            )
                        )
                        (enumerate 0 (- l 1))
                    )
                )
                true
            )
        )
    )
    (defun URC_VacateCollectableLegsOk:bool
        (pool-id:string collectable-id:string son:bool owner-ids:[string] beneficiary-ids:[string]
         nonces-array:[[integer]] amounts-array:[[integer]])
        (let
            (
                (l:integer (length owner-ids))
            )
            (if (> l 0)
                (fold (and) true
                    (map
                        (lambda (idx:integer)
                            (fold (and) true
                                [
                                    (URC_VacateCollectableLegBeneficiaryOk
                                        pool-id collectable-id son (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array))
                                    (URC_VacateCollectableNoncesSufficient
                                        pool-id collectable-id son (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array) (at idx amounts-array))
                                    (URC_VacateCollectableRollupSufficient
                                        pool-id collectable-id son (at idx owner-ids) (at idx beneficiary-ids) (at idx nonces-array) (at idx amounts-array))
                                ]
                            )
                        )
                        (enumerate 0 (- l 1))
                    )
                )
                true
            )
        )
    )
    (defun URC_PoolFullyVacated:bool (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (nns:integer (ref-AQP::UR_AQP|PoolNns pool-id))
            )
            (if (!= nns -1)
                (= nns 0)
                (let
                    (
                        (slots:[string]
                            [
                                (ref-AQP::UR_AQP|PoolScorePrimary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreSecondary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreTertiary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreQuaternary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreQuinary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreSenary pool-id)
                                (ref-AQP::UR_AQP|PoolScoreSeptenary pool-id)
                            ]
                        )
                    )
                    (fold (and) true
                        (map
                            (lambda (score-id:string)
                                (if (= score-id BAR)
                                    true
                                    (= (ref-SCR::UR_SCR|ScoreNzsCount score-id) 0)
                                )
                            )
                            slots
                        )
                    )
                )
            )
        )
    )
    (defun URHC_VacateTfOwnerRows:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}]
        (pool-id:string dptf-id:string)
        (at "legs" (URH_VacateTfInventory pool-id dptf-id))
    )
    (defun URHC_VacateNonceOwnerRowsRaw:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (pool-id:string asset-id:string vacate-kind:integer)
        (let*
            (
                (son:bool (UC_VacateKindSon vacate-kind))
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (operator:string (ref-AQP::UR_AQP|PoolDelegationOperator pool-id))
                (rows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
                    (if (= vacate-kind VACATE-KIND-OF)
                        (at "legs" (URH_VacateOfInventory pool-id asset-id))
                        (at "legs" (URH_VacateCollectableInventory pool-id asset-id son))))
            )
            (filter (lambda (r:object{AcquisitionSchemasV11.VCT|VacateNonceLeg})
                        (!= (at "owner-id" r) operator))
                    rows)
        )
    )
    (defun URHC_VacateNonceOwnerRows:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}]
        (pool-id:string asset-id:string vacate-kind:integer)
        (UC_ExpandNonceOwnerRowsForGasMax
            (URHC_VacateNonceOwnerRowsRaw pool-id asset-id vacate-kind)
            (UC_GasMaxForKind vacate-kind)
        )
    )
    (defun URH_VacateTrueFungiblePoolLegs:[object{AcquisitionSchemasV11.VCT|VacateTfLane}] (pool-id:string)
        (let
            (
                (dptf-ids:[string] (URC_VacatePoolTfIds pool-id))
            )
            (map
                (lambda (dptf-id:string)
                    (UDC_VacateTfLane
                        dptf-id
                        (URHC_VacateTfOwnerRows pool-id dptf-id)
                    )
                )
                dptf-ids
            )
        )
    )
    (defun URH_VacateOrtoFungiblePoolLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}] (pool-id:string)
        (let
            (
                (dpof-ids:[string] (URC_VacatePoolOfIds pool-id))
            )
            (map
                (lambda (dpof-id:string)
                    (UDC_VacateNonceLane
                        dpof-id
                        (URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF)
                    )
                )
                dpof-ids
            )
        )
    )
    (defun URH_VacateCollectablesPoolLegs:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}] (pool-id:string son:bool)
        (let
            (
                (collectable-ids:[string] (URC_VacatePoolCollectableIds pool-id))
                (vacate-kind:integer (if son VACATE-KIND-DPSF VACATE-KIND-DPNF))
            )
            (map
                (lambda (collectable-id:string)
                    (UDC_VacateNonceLane
                        collectable-id
                        (URHC_VacateNonceOwnerRowsRaw pool-id collectable-id vacate-kind)
                    )
                )
                collectable-ids
            )
        )
    )
    (defun URHC_BuildVacateSlicePlan:object
        (pool-id:string asset-id:string vacate-kind:integer slice-count:integer)
        (if (= vacate-kind VACATE-KIND-TF)
            (UC_BuildTfVacateSlicePlanFromOwnerRows
                pool-id
                asset-id
                slice-count
                (URHC_VacateTfOwnerRows pool-id asset-id)
            )
            (UC_BuildNonceVacateSlicePlanFromOwnerRows
                pool-id
                asset-id
                vacate-kind
                slice-count
                (URHC_VacateNonceOwnerRows pool-id asset-id vacate-kind)
            )
        )
    )
    (defun URHC_VacateOwnerCountForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer)
        (let
            (
                (son:bool (UC_VacateKindSon vacate-kind))
            )
            (if (= vacate-kind VACATE-KIND-TF)
                (at "leg-count" (URH_VacateTfInventory pool-id asset-id))
                (if (= vacate-kind VACATE-KIND-OF)
                    (at "leg-count" (URH_VacateOfInventory pool-id asset-id))
                    (at "leg-count" (URH_VacateCollectableInventory pool-id asset-id son))
                )
            )
        )
    )
    (defun URHC_VacateNonceTotalForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer)
        (UC_OwnerRowNonceTotal (URHC_VacateNonceOwnerRowsRaw pool-id asset-id vacate-kind))
    )
    (defun URHC_VacateUnitCountForKind:integer
        (pool-id:string asset-id:string vacate-kind:integer)
        (if (= vacate-kind VACATE-KIND-TF)
            (URHC_VacateOwnerCountForKind pool-id asset-id vacate-kind)
            (URHC_VacateNonceTotalForKind pool-id asset-id vacate-kind)
        )
    )
    (defun URH_VacateTfInventory:object (pool-id:string dptf-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (UDC_VacateTfInventory
                (map
                    (lambda (row:object)
                        (UDC_VacateTfLeg (at "owner-id" row) (at "beneficiary-id" row) (at "balance" row))
                    )
                    (ref-AQP::URH_AQP|ActiveDptfTrackerRows pool-id dptf-id)
                )
            )
        )
    )
    (defun URH_VacateOfNonceRows:[object{AcquisitionSchemasV11.VCT|VacateNonceRow}] (pool-id:string dpof-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (map
                (lambda (row:object)
                    (UDC_VacateNonceRow (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                (ref-AQP::URH_AQP|ActiveDpofTrackerRows pool-id dpof-id)
            )
        )
    )
    (defun URH_VacateOfInventory:object (pool-id:string dpof-id:string)
        (UDC_VacateNonceLegInventory
            (fold
                (lambda (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] row:object{AcquisitionSchemasV11.VCT|VacateNonceRow})
                    (UC_MergeVacateNonceRowIntoLegs acc (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                []
                (URH_VacateOfNonceRows pool-id dpof-id)
            )
        )
    )
    (defun URH_VacateCollectableNonceRows:[object{AcquisitionSchemasV11.VCT|VacateNonceRow}]
        (pool-id:string collectable-id:string son:bool)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (map
                (lambda (row:object)
                    (UDC_VacateNonceRow (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                (if son
                    (ref-AQP::URH_AQP|ActiveDpsfTrackerRows pool-id collectable-id)
                    (ref-AQP::URH_AQP|ActiveDpnfTrackerRows pool-id collectable-id)
                )
            )
        )
    )
    (defun URH_VacateCollectableInventory:object
        (pool-id:string collectable-id:string son:bool)
        (UDC_VacateNonceLegInventory
            (fold
                (lambda (acc:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}] row:object{AcquisitionSchemasV11.VCT|VacateNonceRow})
                    (UC_MergeVacateCollectableRowIntoLegs acc (at "owner-id" row) (at "beneficiary-id" row) (at "nonce" row) (at "balance" row))
                )
                []
                (URH_VacateCollectableNonceRows pool-id collectable-id son)
            )
        )
    )
    (defun UEV_ExecutorIzVacatePoolOwner (executor:string pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (enforce (= executor (ref-AQP::URC_AqpOwnerKonto pool-id))
                (format "Executor {} is not the owner of pool {} (owner is {})"
                    [executor pool-id (ref-AQP::URC_AqpOwnerKonto pool-id)]))
        )
    )
    (defun CAP_VctVacatePoolOwner (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-AQP::URC_AqpOwnerKonto pool-id))
        )
    )
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string)
        (enforce (not (= (take 2 dptf-id) "R|")) "Reserved DPTF (R|) cannot be vacated")
    )
    (defun XI_SetPoolFvtsVacateFrozen:string (pool-id:string frozen:bool)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                (fvt-ids:[string]
                    (distinct
                        (filter
                            (lambda (fid:string) (!= fid BAR))
                            (map
                                (lambda (score-id:string) (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                                (ref-AQP::URC_PoolActiveScoreIds pool-id)
                            )
                        )
                    )
                )
            )
            (do
                (map
                    (lambda (fvt-id:string) (ref-FVT::XE_SetFvtVacateFrozen fvt-id frozen))
                    fvt-ids
                )
                "pool-fvts-freeze-set"
            )
        )
    )
    (defun XI_EnsureVacateBegun:string (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (if (UR_VacateInProgress pool-id)
                "already-begun"
                (do
                    (ref-AQP::XE_SetVacateJobState pool-id true)
                    (if (ref-AQP::UR_AQP|PoolStakeEnabled pool-id)
                        (ref-AQP::XB_SetPoolStakeEnabled pool-id false)
                        true
                    )
                    (XI_SetPoolFvtsVacateFrozen pool-id true)
                    "begun"
                )
            )
        )
    )
    (defun XI_ClearVacateInProgress:string (pool-id:string)
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
            )
            (ref-AQP::XE_SetVacateJobState pool-id false)
            (XI_SetPoolFvtsVacateFrozen pool-id false)
        )
    )
    (defun XI_MaybeFinalizeVacate:string
        (
            pool-id:string
            asset-id:string
            vacate-kind:integer
            finalize:bool
        )
        (if (and finalize (URC_PoolFullyVacated pool-id))
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                )
                (ref-AQP::XE_SetVacateJobState pool-id false)
                (XI_SetPoolFvtsVacateFrozen pool-id false)
                "finalized"
            )
            (if finalize "finalize-deferred-inventory-remains" "continued")
        )
    )
    (defun XI_3|RpsVacatePreZero:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (settle-plans:[object] (at "settle-plans" settle-bundle))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (map
                    (lambda (plan:object)
                        (ref-RPS::XE_BankScorePendingRewards beneficiary-id pool-id plan)
                    )
                    settle-plans
                )
                (ref-IGNIS::UDC_ConstructOutputCumulator
                    0.0
                    AQP|SC_NAME
                    trigger
                    [pool-id beneficiary-id "vacate-rps-pre-zero"]
                )
            )
        ))
    (defun XI_2|SettleBeneficiaryRewardsOnly:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (settle-bundle:object (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id))
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        ))
    (defun XI_2|VacateTrueFungibleBeneficiaryUnwind:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal)
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (settle-bundle:object
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                            pool-id "" beneficiary-id dptf-id amount false
                        )
                        (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                        (ref-FVT::XE_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
                        (ref-SCR::XE_ApplyTrueFungibleStakeDelta
                            pool-id beneficiary-id dptf-id amount false
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                            (ref-AQP::URC_DptfStakeIsNativeLeg dptf-id)
                        )
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        ))
    (defun XI_1|VacateTrueFungibleUnwindFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                            (ref-AQP::XE_ZeroDptfTrackerSlot
                                pool-id
                                (at "owner-id" leg)
                                (at "beneficiary-id" leg)
                                dptf-id
                            )
                        )
                        legs
                    )
                )
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (beneficiary-id:string)
                            (XI_2|VacateTrueFungibleBeneficiaryUnwind
                                pool-id
                                beneficiary-id
                                dptf-id
                                (UC_VacateSumAmountForBeneficiaryFromLegs beneficiary-id legs)
                            )
                        )
                        unique-beneficiaries
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs score-ocs) [])
        )
    )
    (defun XI_VacateTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_1|VacateTrueFungibleUnwindFromLegs pool-id dptf-id legs)
                    )
                    (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                    (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_MultiBulkTransfer
                            AQP|SC_NAME
                            AQP|SC_NAME
                            (at "receiver-array" bulk-arr)
                            [dptf-id]
                            (at "transfer-amount-array" bulk-arr)
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [unwind-oc bulk-oc] [])
            )
        )
    )
    (defun XI_1|DrainTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiariesFromLegs legs))
            )
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (leg:object{AcquisitionSchemasV11.VCT|VacateTfLeg})
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (ref-AQP::XE_ZeroDptfTrackerSlot
                                            pool-id (at "owner-id" leg) (at "beneficiary-id" leg) dptf-id)
                                        (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                                            pool-id (at "owner-id" leg) (at "beneficiary-id" leg)
                                            dptf-id (at "balance" leg) false)
                                    ]
                                    []
                                )
                            )
                            legs
                        )
                    )
                )
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                            [
                                                (XI_2|SettleBeneficiaryRewardsOnly pool-id beneficiary-id)
                                                (ref-FVT::XE_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
                                            ]
                                            []
                                        )
                                        (UC_EmptyOc)
                                    )
                                )
                                unique-beneficiaries
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs settle-ocs) [])
                )
            )
        )
    )
    (defun XI_DrainTrueFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string dptf-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateTfLeg}])
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_1|DrainTrueFungibleFromLegs pool-id dptf-id legs)
                    )
                    (bulk-arr:object (UC_VacateTfLegsToTftBulkArrays legs))
                    (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                        (ref-TFT::C_MultiBulkTransfer
                            AQP|SC_NAME
                            AQP|SC_NAME
                            (at "receiver-array" bulk-arr)
                            [dptf-id]
                            (at "transfer-amount-array" bulk-arr)
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [unwind-oc bulk-oc] [])
            )
        )
    )
    (defun XI_VacateOrtoFungibleFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string dpof-id:string legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (XI_VacateOrtoFungibleBatch patron pool-id dpof-id
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "amounts" l)) legs)
            )
        )
    )
    (defun XI_VacateCollectablesFromLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string collectable-id:string son:bool legs:[object{AcquisitionSchemasV11.VCT|VacateNonceLeg}])
        (require-capability (P|VCT|RECIPE))
        (if (= (length legs) 0)
            (UC_EmptyOc)
            (XI_VacateCollectableBatch pool-id collectable-id son
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "owner-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "beneficiary-id" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (at "nonces" l)) legs)
                (map (lambda (l:object{AcquisitionSchemasV11.VCT|VacateNonceLeg}) (map (lambda (q:decimal) (floor q)) (at "amounts" l))) legs)
            )
        )
    )
    (defun XI_VacateTrueFungiblePoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string lanes:[object{AcquisitionSchemasV11.VCT|VacateTfLane}])
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (= (length lanes) 0)
                (UC_EmptyOc)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    (map
                        (lambda (lane:object{AcquisitionSchemasV11.VCT|VacateTfLane})
                            (XI_VacateTrueFungibleFromLegs pool-id (at "asset-id" lane) (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    (defun XI_VacateOrtoFungiblePoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}])
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (= (length lanes) 0)
                (UC_EmptyOc)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    (map
                        (lambda (lane:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                            (XI_VacateOrtoFungibleFromLegs patron pool-id (at "asset-id" lane) (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    (defun XI_VacateCollectablesPoolLegs:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string son:bool lanes:[object{AcquisitionSchemasV11.VCT|VacateNonceLane}])
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (if (= (length lanes) 0)
                (UC_EmptyOc)
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    (map
                        (lambda (lane:object{AcquisitionSchemasV11.VCT|VacateNonceLane})
                            (XI_VacateCollectablesFromLegs pool-id (at "asset-id" lane) son (at "legs" lane)))
                        lanes)
                    [])
            )
        )
    )
    (defun XI_2|VacateOrtoFungibleScoreUnwind:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
        )
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (settle-bundle:object
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                        (ref-SCR::XE_ApplyOrtoFungibleStakeDelta
                            pool-id beneficiary-id dpof-id nonces nonce-amounts false
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        )
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        ))
    (defun XI_2|VacateCollectableScoreUnwind:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
        )
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (settle-bundle:object
                        (ref-RPS::URHC_BuildStakeSettleBundle pool-id beneficiary-id)
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (XI_3|RpsVacatePreZero beneficiary-id pool-id settle-bundle)
                        (ref-FVT::XE_RefreshCollectableStakeAnchors beneficiary-id collectable-id son nonces nonce-amounts false)
                        (ref-SCR::XE_ApplyCollectableStakeDelta
                            pool-id beneficiary-id collectable-id son nonces nonce-amounts false
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        )
                        (ref-RPS::XE_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
                        (ref-RPS::XE_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
                    ]
                    []
                )
            )
        ))
    (defun XI_1|VacateOrtoFungibleUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (ref-AQP::XE_OrtoFungiblePoolTracker
                                pool-id
                                (at idx owner-ids)
                                (at idx beneficiary-ids)
                                dpof-id
                                (at idx nonces-array)
                                (at idx nonce-amounts-array)
                                false
                            )
                        )
                        (enumerate 0 (- L 1))
                    )
                )
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (beneficiary-id:string)
                            (let
                                (
                                    (merged:object
                                        (UC_VacateMergeDecimalNonceRowsForBeneficiary
                                            beneficiary-id beneficiary-ids nonces-array nonce-amounts-array
                                        )
                                    )
                                )
                                (XI_2|VacateOrtoFungibleScoreUnwind
                                    pool-id
                                    beneficiary-id
                                    dpof-id
                                    (at "nonces" merged)
                                    (at "amounts" merged)
                                )
                            )
                        )
                        unique-beneficiaries
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs score-ocs) [])
        )
    )
    (defun XI_1|VacateCollectableUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
                (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (idx:integer)
                            (let
                                (
                                    (ns:[integer] (at idx nonces-array))
                                    (ams:[integer] (at idx amounts-array))
                                )
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (ref-AQP::XE_CollectablePoolTracker
                                            pool-id
                                            (at idx owner-ids)
                                            (at idx beneficiary-ids)
                                            collectable-id
                                            son
                                            ns
                                            ams
                                            false
                                        )
                                        (ref-AQP::XE_CollectableBeneficiaryRollup
                                            pool-id
                                            (at idx owner-ids)
                                            (at idx beneficiary-ids)
                                            collectable-id
                                            son
                                            ns
                                            ams
                                            false
                                        )
                                    ]
                                    []
                                )
                            )
                        )
                        (enumerate 0 (- L 1))
                    )
                )
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (beneficiary-id:string)
                            (let
                                (
                                    (merged:object
                                        (UC_VacateMergeIntNonceRowsForBeneficiary
                                            beneficiary-id beneficiary-ids nonces-array amounts-array
                                        )
                                    )
                                )
                                (XI_2|VacateCollectableScoreUnwind
                                    pool-id
                                    beneficiary-id
                                    collectable-id
                                    son
                                    (at "nonces" merged)
                                    (at "amounts" merged)
                                )
                            )
                        )
                        unique-beneficiaries
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs score-ocs) [])
        )
    )
    (defun XI_VacateOrtoFungibleBatch:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (bulk:object (UC_VacateMergeNonceRowsByDestination
                                 (UC_VacateOrtoDestinations owner-ids beneficiary-ids) nonces-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::C_BulkTransfer patron AQP|SC_NAME
                        (at "destinations" bulk)
                        dpof-id (at "nonces-array" bulk) true)
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|VacateOrtoFungibleUnwindBatch
                        pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XI_VacateCollectableBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (bulk:object (UC_VacateMergeIntRowsByDestination owner-ids nonces-array amounts-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPDC-T::C_BulkTransfer
                        AQP|SC_NAME AQP|SC_NAME (at "destinations" bulk) collectable-id son
                        (at "nonces-array" bulk) (at "amounts-array" bulk) true
                    )
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|VacateCollectableUnwindBatch
                        pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XI_1|DrainOrtoFungibleUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
            )
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (ref-AQP::XE_OrtoFungiblePoolTracker
                                    pool-id (at idx owner-ids) (at idx beneficiary-ids)
                                    dpof-id (at idx nonces-array) (at idx nonce-amounts-array) false)
                            )
                            (enumerate 0 (- L 1))
                        )
                    )
                )
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        (XI_2|SettleBeneficiaryRewardsOnly pool-id beneficiary-id)
                                        (UC_EmptyOc)
                                    )
                                )
                                unique-beneficiaries
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs settle-ocs) [])
                )
            )
        )
    )
    (defun XI_DrainOrtoFungibleBatch:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            nonce-amounts-array:[[decimal]]
        )
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (bulk:object (UC_VacateMergeNonceRowsByDestination
                                 (UC_VacateOrtoDestinations owner-ids beneficiary-ids) nonces-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPOF::C_BulkTransfer patron AQP|SC_NAME
                        (at "destinations" bulk)
                        dpof-id (at "nonces-array" bulk) true)
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|DrainOrtoFungibleUnwindBatch
                        pool-id dpof-id owner-ids beneficiary-ids nonces-array nonce-amounts-array)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XI_1|DrainCollectableUnwindBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV16} AQP-FVT)
                (L:integer (length owner-ids))
                (unique-beneficiaries:[string] (UC_VacateUniqueBeneficiaries beneficiary-ids))
            )
            (let
                (
                    (tracker-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (let
                                    (
                                        (ns:[integer] (at idx nonces-array))
                                        (ams:[integer] (at idx amounts-array))
                                    )
                                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                        [
                                            (ref-AQP::XE_CollectablePoolTracker
                                                pool-id (at idx owner-ids) (at idx beneficiary-ids)
                                                collectable-id son ns ams false)
                                            (ref-AQP::XE_CollectableBeneficiaryRollup
                                                pool-id (at idx owner-ids) (at idx beneficiary-ids)
                                                collectable-id son ns ams false)
                                            (ref-FVT::XE_RefreshCollectableStakeAnchors
                                                (at idx beneficiary-ids) collectable-id son ns ams false)
                                        ]
                                        []
                                    )
                                )
                            )
                            (enumerate 0 (- L 1))
                        )
                    )
                )
                (let
                    (
                        (settle-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                            (map
                                (lambda (beneficiary-id:string)
                                    (if (= (ref-AQP::UR_AQP|UserUnn pool-id beneficiary-id) 0)
                                        (XI_2|SettleBeneficiaryRewardsOnly pool-id beneficiary-id)
                                        (UC_EmptyOc)
                                    )
                                )
                                unique-beneficiaries
                            )
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators (+ tracker-ocs settle-ocs) [])
                )
            )
        )
    )
    (defun XI_DrainCollectableBatch:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (require-capability (P|VCT|RECIPE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                (bulk:object (UC_VacateMergeIntRowsByDestination owner-ids nonces-array amounts-array))
                (bulk-oc:object{IgnisCollectorV4.OutputCumulator}
                    (ref-DPDC-T::C_BulkTransfer
                        AQP|SC_NAME AQP|SC_NAME (at "destinations" bulk) collectable-id son
                        (at "nonces-array" bulk) (at "amounts-array" bulk) true
                    )
                )
                (unwind-oc:object{IgnisCollectorV4.OutputCumulator}
                    (XI_1|DrainCollectableUnwindBatch
                        pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array)
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators [bulk-oc unwind-oc] [])
        )
    )
    (defun XB_VacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateTrueFungiblePoolLegs pool-id (URH_VacateTrueFungiblePoolLegs pool-id))
        )
    )
    (defun XB_VacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string dpof-id:string)
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateOrtoFungibleFromLegs patron pool-id dpof-id
                (URHC_VacateNonceOwnerRowsRaw pool-id dpof-id VACATE-KIND-OF))
        )
    )
    (defun XB_VacateSemiFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string dpsf-id:string)
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateCollectablesFromLegs pool-id dpsf-id true
                (URHC_VacateNonceOwnerRowsRaw pool-id dpsf-id VACATE-KIND-DPSF))
        )
    )
    (defun XB_VacateNonFungible:object{IgnisCollectorV4.OutputCumulator}
        (executor:string pool-id:string dpnf-id:string)
        (P|UEV_IMC)
        (with-capability (VCT|C>VACATE executor pool-id)
            (XI_VacateCollectablesFromLegs pool-id dpnf-id false
                (URHC_VacateNonceOwnerRowsRaw pool-id dpnf-id VACATE-KIND-DPNF))
        )
    )
    (defun CC_FullVacate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (c:integer (ref-AQP::UR_AQP|PoolAqpClass pool-id))
                (son:bool (= c 3))
            )
            (with-capability (VCT|C>VACATE executor pool-id)
                (if (ref-AQP::UR_AQP|PoolStakeEnabled pool-id)
                    (ref-AQP::XB_SetPoolStakeEnabled pool-id false)
                    true
                )
                (if (or (= c 0) (= c 1))
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [
                            (XI_VacateTrueFungiblePoolLegs pool-id (URH_VacateTrueFungiblePoolLegs pool-id))
                            (XI_VacateOrtoFungiblePoolLegs patron pool-id (URH_VacateOrtoFungiblePoolLegs pool-id))
                        ]
                        [])
                    (if (= c 2)
                        (XI_VacateOrtoFungiblePoolLegs patron pool-id (URH_VacateOrtoFungiblePoolLegs pool-id))
                        (XI_VacateCollectablesPoolLegs pool-id son (URH_VacateCollectablesPoolLegs pool-id son))
                    )
                )
            )
        )
    )
    (defun CCp_BatchVacateOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
        )
        (P|UEV_IMC)
        (let
            (
                (of-amounts:[[decimal]]
                    (URC_ResolveOfDecimalAmountsFromTracker pool-id dpof-id owner-ids beneficiary-ids nonces-array)
                )
            )
            (with-capability
                (VCT|C>LEGS-ORTO-FUNGIBLE-VACATE
                    pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts true
                )
                (XI_EnsureVacateBegun pool-id)
                (let
                    (
                        (oc:object{IgnisCollectorV4.OutputCumulator}
                            (XI_VacateOrtoFungibleBatch
                                patron pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts
                            )
                        )
                    )
                    (XI_MaybeFinalizeVacate pool-id dpof-id VACATE-KIND-OF true)
                    oc
                )
            )
        )
    )
    (defun CCp_BatchVacateTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-TRUE-FUNGIBLE-VACATE pool-id dptf-id owner-ids beneficiary-ids amounts true)
            (XI_EnsureVacateBegun pool-id)
            (let
                (
                    (oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_VacateTrueFungibleFromLegs pool-id dptf-id
                            (UC_TfLegsFromParallelArrays owner-ids beneficiary-ids amounts))
                    )
                )
                (XI_MaybeFinalizeVacate pool-id dptf-id VACATE-KIND-TF true)
                oc
            )
        )
    )
    (defun CCp_BatchDrainTrueFungible:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            dptf-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            amounts:[decimal]
        )
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-TRUE-FUNGIBLE-VACATE pool-id dptf-id owner-ids beneficiary-ids amounts false)
            (XI_EnsureVacateBegun pool-id)
            (XI_DrainTrueFungibleFromLegs pool-id dptf-id
                (UC_TfLegsFromParallelArrays owner-ids beneficiary-ids amounts))
        )
    )
    (defun CCp_BatchDrainOrtoFungible:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            dpof-id:string
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
        )
        (P|UEV_IMC)
        (let
            (
                (of-amounts:[[decimal]]
                    (URC_ResolveOfDecimalAmountsFromTracker pool-id dpof-id owner-ids beneficiary-ids nonces-array)
                )
            )
            (with-capability
                (VCT|C>LEGS-ORTO-FUNGIBLE-VACATE
                    pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts false
                )
                (XI_EnsureVacateBegun pool-id)
                (XI_DrainOrtoFungibleBatch patron pool-id dpof-id owner-ids beneficiary-ids nonces-array of-amounts)
            )
        )
    )
    (defun CCp_BatchDrainCollectable:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-COLLECTABLE-VACATE
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array false
            )
            (XI_EnsureVacateBegun pool-id)
            (XI_DrainCollectableBatch
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array)
        )
    )
    (defun CCp_BatchVacateCollectables:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            collectable-id:string
            son:bool
            owner-ids:[string]
            beneficiary-ids:[string]
            nonces-array:[[integer]]
            amounts-array:[[integer]]
        )
        (P|UEV_IMC)
        (with-capability
            (VCT|C>LEGS-COLLECTABLE-VACATE
                pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array true
            )
            (XI_EnsureVacateBegun pool-id)
            (let
                (
                    (oc:object{IgnisCollectorV4.OutputCumulator}
                        (XI_VacateCollectableBatch
                            pool-id collectable-id son owner-ids beneficiary-ids nonces-array amounts-array
                        )
                    )
                )
                (XI_MaybeFinalizeVacate pool-id collectable-id
                    (if son VACATE-KIND-DPSF VACATE-KIND-DPNF) true)
                oc
            )
        )
    )
    (defun C_AbortVacate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (VCT|C>ABORT-VACATE-POOL executor pool-id)
            (XI_ClearVacateInProgress pool-id)
            (UC_EmptyOc)
        )
    )
    (defun C_FinalizeVacate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (VCT|C>FINALIZE-VACATE executor pool-id)
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                )
                (map
                    (lambda (score-id:string) (ref-SCR::XE_NukeScoreForVacate score-id))
                    (ref-AQP::URC_PoolActiveScoreIds pool-id)
                )
                (ref-AQP::XE_SetVacateJobState pool-id false)
                (XI_SetPoolFvtsVacateFrozen pool-id false)
                (URCi_FinalizeVacate)
            )
        )
    )
)


;; --- tables for 06_VCT.pact (2 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)

