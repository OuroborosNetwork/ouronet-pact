;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 11 of 18
;; This is STEP 11 of 19 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-10 must have run first, including the init steps between deploys.
;; 2 source file(s), 302,812 gas measured in the REPL gas model, 189,832 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact
;;
;; TOTAL: 2 interface(s), 2 module(s), 17 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact
;;      interface  AcquisitionPoolsV7
;;      module     AQP-POOL
;;      table      P|T
;;      table      P|MT
;;      table      AQP|T|Pool
;;      table      AQP|T|DPTFTracker
;;      table      AQP|T|DPOFTracker
;;      table      AQP|T|DPSFTracker
;;      table      AQP|T|DPNFTracker
;;      table      AQP|T|BenDptfTotal
;;      table      AQP|T|BenDpsfNonceTotal
;;      table      AQP|T|BenDpnfNonceTotal
;;      table      AQP|T|BenDpsfAnkMeta
;;      table      AQP|T|BenDpnfAnkMeta
;;      table      AQP|T|UserOccupancy
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact
;;      interface  AcquisitionDominanceV4
;;      module     AQP-DOM
;;      table      P|T
;;      table      P|MT
;;      table      DOM|T|Epoch
;;      table      DOM|T|Mint
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact ==============
(interface AcquisitionPoolsV7
    @doc "Interface for AQP acquisition pools and staking. Declares tracker key builders and \
        \ readers for pool config, per-(pool,asset,owner,beneficiary) stake trackers \
        \ (DPTF/DPOF/DPSF/DPNF), and per-beneficiary rollups/anchor-sync state; URC_ \
        \ stake/unstake admission checks; URH_ heavy stake enumerations; XE_/XB_ transfer, \
        \ pool-tracker, rollup, vacate-state and sync building blocks; and \
        \ C_Issue/C_AddScore/C_*PoolStake/C_Sync client entrypoints."
    (defun GOV|Demiurgoi ())
    (defun UCk_DPTFTracker:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string))
    (defun UCk_DPOFTracker:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UCk_DPSFTracker:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UCk_DPNFTracker:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UCk_BenDptfTotal:string (beneficiary-id:string dptf-id:string))
    (defun UCk_BenDpsfNonceTotal:string (beneficiary-id:string dpsf-id:string nonce:integer))
    (defun UCk_BenDpnfNonceTotal:string (beneficiary-id:string dpnf-id:string nonce:integer))
    (defun UCk_BenDpsfAnkMeta:string (beneficiary-id:string dpsf-id:string))
    (defun UCk_BenDpnfAnkMeta:string (beneficiary-id:string dpnf-id:string))
    (defun UCk_UserOccupancy:string (pool-id:string beneficiary-id:string))
    (defun UR_AQP|PoolAqpClass:integer (pool-id:string))
    (defun UR_AQP|PoolAssetId:string (pool-id:string))
    (defun UR_AQP|PoolScorePrimary:string (pool-id:string))
    (defun UR_AQP|PoolScoreSecondary:string (pool-id:string))
    (defun UR_AQP|PoolScoreTertiary:string (pool-id:string))
    (defun UR_AQP|PoolScoreQuaternary:string (pool-id:string))
    (defun UR_AQP|PoolScoreQuinary:string (pool-id:string))
    (defun UR_AQP|PoolScoreSenary:string (pool-id:string))
    (defun UR_AQP|PoolScoreSeptenary:string (pool-id:string))
    (defun UR_AQP|PoolAqpId:string (pool-id:string))
    (defun UR_AQP|PoolStakeEnabled:bool (pool-id:string))
    (defun UR_AQP|PoolNns:integer (pool-id:string))
    (defun UR_AQP|UserUnn:integer (pool-id:string beneficiary-id:string))
    (defun UR_AQP|PoolSweepInProgress:bool (pool-id:string))
    (defun UR_AQP|PoolDelegationFvt:string (pool-id:string))
    (defun UR_AQP|PoolDelegationOperator:string (pool-id:string))
    (defun UR_AQP|PoolDelegationFloor:decimal (pool-id:string))
    (defun UEV_DelegationFloorOk (pool-id:string owner-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer]))
    (defun XE_IssueDelegationPool:string (operator:string pool-id:string asset-id:string aqp-class:integer fvt-id:string lock:decimal))
    (defun XE_SetDelegationFloor:string (pool-id:string lock:decimal))
    (defun XE_ClearDelegationFloor:string (pool-id:string))
    (defun UR_AQP|PoolVacateSession:object (pool-id:string))
    (defun UR_AQP|DPTFTrackerBalance:decimal (pool-id:string dptf-id:string owner-id:string beneficiary-id:string))
    (defun UR_AQP|DPTFTrackerPoolId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string))
    (defun UR_AQP|DPTFTrackerDptfId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string))
    (defun UR_AQP|DPTFTrackerOwnerId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string))
    (defun UR_AQP|DPTFTrackerBeneficiaryId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string))
    (defun UR_AQP|BenDptfTotalBalance:decimal (beneficiary-id:string dptf-id:string))
    (defun UR_AQP|BenDptfLastAnkSyncCount:integer (beneficiary-id:string dptf-id:string))
    (defun URC_BenDptfAnchorsNeedSync:bool (beneficiary-id:string dptf-id:string))
    (defun UR_AQP|BenDpsfNonceAmount:integer (beneficiary-id:string dpsf-id:string nonce:integer))
    (defun UR_AQP|BenDpsfLastAnkSyncCount:integer (beneficiary-id:string dpsf-id:string))
    (defun UR_AQP|BenDpsfActiveNonceCount:integer (beneficiary-id:string dpsf-id:string))
    (defun URC_BenDpsfHasStake:bool (beneficiary-id:string dpsf-id:string))
    (defun URC_BenDpsfAnchorsNeedSync:bool (beneficiary-id:string dpsf-id:string))
    (defun UR_AQP|BenDpnfNonceAmount:integer (beneficiary-id:string dpnf-id:string nonce:integer))
    (defun UR_AQP|BenDpnfLastAnkSyncCount:integer (beneficiary-id:string dpnf-id:string))
    (defun UR_AQP|BenDpnfActiveNonceCount:integer (beneficiary-id:string dpnf-id:string))
    (defun URC_BenDpnfHasStake:bool (beneficiary-id:string dpnf-id:string))
    (defun URC_BenDpnfAnchorsNeedSync:bool (beneficiary-id:string dpnf-id:string))
    (defun UR_AQP|DPOFTrackerBalance:decimal (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPOFTrackerPoolId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPOFTrackerDpofId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPOFTrackerOwnerId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPOFTrackerBeneficiaryId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPOFTrackerNonce:integer (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPSFTrackerBalance:decimal (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPSFTrackerPoolId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPSFTrackerDpsfId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPSFTrackerOwnerId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPSFTrackerBeneficiaryId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPSFTrackerNonce:integer (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPNFTrackerBalance:decimal (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPNFTrackerPoolId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPNFTrackerDpnfId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPNFTrackerOwnerId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPNFTrackerBeneficiaryId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun UR_AQP|DPNFTrackerNonce:integer (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer))
    (defun URC_DptfStakeIsNativeLeg:bool (dptf-id:string))
    (defun URC_PoolActiveScoreIds:[string] (pool-id:string))
    (defun URC_PoolHasEmployedScores:bool (pool-id:string))
    (defun URC_PoolStakeAdmissionOk:bool (pool-id:string))
    (defun URC_PoolUnstakeAdmissionOk:bool (pool-id:string))
    (defun URC_StakeTrueFungiblePoolClassOk:bool (pool-id:string))
    (defun URC_StakeTrueFungibleDptfMatchesPool:bool (pool-id:string dptf-id:string))
    (defun URC_StakeOrtoFungiblePoolClassOk:bool (pool-id:string))
    (defun URC_StakeOrtoFungibleDpofMatchesPool:bool (pool-id:string dpof-id:string))
    (defun URC_OrtoUnstakeNoncesSufficient:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[decimal])
    )
    (defun URC_StakeCollectablePoolClassOk:bool (pool-id:string son:bool))
    (defun URC_StakeCollectableMatchesPool:bool (pool-id:string collectable-id:string))
    (defun UEV_ScoreDefinitionTargetMatchesPool (score-id:string asset-id:string))
    (defun URC_CollectableUnstakeNoncesSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
    )
    (defun URH_AQP|AllPoolIds:[string] ())
    (defun URH_AQP|ActiveDptfTrackerRows:[object] (pool-id:string dptf-id:string))
    (defun URH_AQP|ActiveDpofTrackerRows:[object] (pool-id:string dpof-id:string))
    (defun URH_AQP|ActiveDpsfTrackerRows:[object] (pool-id:string dpsf-id:string))
    (defun URH_AQP|ActiveDpnfTrackerRows:[object] (pool-id:string dpnf-id:string))
    (defun URH_AQP|DptfStakesByOwner:[object] (owner-id:string))
    (defun URH_AQP|DptfStakesByBeneficiary:[object] (beneficiary-id:string))
    (defun URH_AQP|DpofStakesByOwner:[object] (owner-id:string))
    (defun URH_AQP|DpofStakesByBeneficiary:[object] (beneficiary-id:string))
    (defun URH_AQP|DpsfStakesByOwner:[object] (owner-id:string))
    (defun URH_AQP|DpsfStakesByBeneficiary:[object] (beneficiary-id:string))
    (defun URH_AQP|DpnfStakesByOwner:[object] (owner-id:string))
    (defun URH_AQP|DpnfStakesByBeneficiary:[object] (beneficiary-id:string))
    (defun URH_AQP|BenDpsfActiveNonceSupplies:[object] (beneficiary-id:string dpsf-id:string))
    (defun URH_AQP|BenDpnfActiveNonceSupplies:[object] (beneficiary-id:string dpnf-id:string))
    (defun URCi_Issue:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_IssueStoa:decimal ())
    (defun URCi_AddScore:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_RevokeScore:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_SetPoolStake:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_SyncTrueFungibleAnchors:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_SyncCollectableAnchors:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun XE_ZeroDptfTrackerSlot:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string)
    )
    (defun XE_SetVacateJobState:string
        (pool-id:string vacate-in-progress:bool)
    )
    (defun XE_SetSweepInProgress:string
        (pool-id:string flag:bool)
    )
    (defun XE_TrueFungibleTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
    )
    (defun XE_TrueFungiblePoolTracker:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
    )
    (defun XE_TrueFungibleBeneficiaryRollup:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
    )
    (defun XE_OrtoFungibleTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
    )
    (defun XE_OrtoFungiblePoolTracker:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
    )
    (defun XE_CollectableTransfer:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
    )
    (defun XE_CollectablePoolTracker:object{IgnisCollectorV4.OutputCumulator}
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
    )
    (defun XE_CollectableBeneficiaryRollup:object{IgnisCollectorV4.OutputCumulator}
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
    )
    (defun XB_SetPoolStakeEnabled:string (pool-id:string enabled:bool))
    (defun XB_SetBenDptfAnkSyncCount:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
    )
    (defun XB_SetBenCollectableAnkSyncCount:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string collectable-id:string son:bool)
    )
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-name:string asset-id:string aqp-class:integer)
    )
    (defun C_AddScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string score-id:string)
    )
    (defun C_RevokeScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string score-id:string)
    )
    (defun C_DisablePoolStake:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
    )
    (defun C_EnablePoolStake:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
    )
    (defun C_SyncTrueFungibleAnchors:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executee:string dptf-id:string)
    )
    (defun CC_SyncCollectableAnchors:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executee:string collectable-id:string son:bool)
    )
    (defun CC_FinalizeScoreRevoke:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string score-id:string))
    (defun CC_UpdateScoreMultipliers:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal))
    (defun CCp_BackfillScoreSlice:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string score-id:string beneficiaries:[string]))
    (defun C_BeginScoreRevoke:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string pool-id:string score-id:string))
    (defun Cp_DrainScoreSlice:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string score-id:string accounts:[string]))
    (defun CAP_AqpAssetOwner (aqp-class:integer asset-id:string))
    (defun CAP_PoolOwner (pool-id:string))
    (defun CAP_StakeOwner (owner-id:string))
    (defun UC_AQP|BackfillRowsForBeneficiary:[object] (beneficiary-id:string rows:[object]))
    (defun UC_AQP|BackfillSumForBeneficiary:decimal (beneficiary-id:string rows:[object]))
    (defun UC_AQP|BackfillUniqueBeneficiaries:[string] (rows:[object]))
    (defun UC_PoolScoreSlotPatch:object (slot-index:integer score-id:string))
    (defun UEV_AQP|ScoreDrainComplete (pool-id:string score-id:string))
    (defun UEV_AQP|ScoreMxChangeSafe (score-id:string))
    (defun UEV_AddScorePoolAndScore (pool-id:string score-id:string slot-index:integer))
    (defun UEV_BeginScoreRevoke (pool-id:string score-id:string slot-index:integer))
    (defun UEV_ExecutorIzAqpAssetOwner (executor:string aqp-class:integer asset-id:string))
    (defun UEV_ExecutorIzPoolOwner (executor:string pool-id:string))
    (defun UEV_IssuePoolClassAndAsset (aqp-class:integer asset-id:string))
    (defun UEV_RevokeScorePoolAndScore (pool-id:string score-id:string slot-index:integer))
    (defun UEV_StakeBeneficiaryAccount (beneficiary-id:string))
    (defun UEV_StakeCollectableLeg (collectable-id:string son:bool))
    (defun UEV_StakeOrtoFungibleDpofLeg (dpof-id:string))
    (defun UEV_StakeTrueFungibleDptfLeg (dptf-id:string))
    (defun URHC_AQP|PoolOrphanedScores:[string] (pool-id:string))
    (defun URHC_AQP|PoolSweepClear:bool (pool-id:string))
    (defun URHC_AQP|ScoreBackfillCandidates:[string] (pool-id:string score-id:string leg-rows:object))
    (defun URHC_AQP|ScoreBackfillNeeded:bool (pool-id:string score-id:string))
    (defun URHC_AQP|ScoreBackfillOutstanding:[object] (pool-id:string score-id:string))
    (defun URHC_AQP|ScoreDrainOutstanding:[string] (pool-id:string score-id:string))
    (defun URH_AQP|ScoreBackfillLegRows:object (pool-id:string))
    (defun URH_AQP|ScoreTargetBaseForBeneficiary:decimal (pool-id:string score-id:string beneficiary-id:string
         nat-rows:[object] frz-rows:[object] slp-rows:[object]))
    (defun UR_AQP|PoolVacateInProgress:bool (pool-id:string))
    (defun GOV|AQP|GUARD:guard ())
    (defun UC_AQP|BackfillNoncePairsForBeneficiary:object (beneficiary-id:string rows:[object]))
    (defun UEV_AQP|NoLiveStakeOfAsset (dpsf-id:string))
    (defun URC_AqpOwnerKontoFromClassAndAsset:string (aqp-class:integer asset-id:string))
    (defun URCi_BackfillScoreSlice:object{IgnisCollectorV4.OutputCumulator} (beneficiaries:[string] output:[string]))
    (defun URCi_BeginScoreRevoke:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_DrainScoreSlice:object{IgnisCollectorV4.OutputCumulator} (accounts:[string] output:[string]))
    (defun URCi_FinalizeScoreRevoke:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URCi_SyncCollectableAnchorsFull:decimal (beneficiary-id:string collectable-id:string))
    (defun URCi_SyncTrueFungibleAnchorsFull:decimal (beneficiary-id:string dptf-id:string))
    (defun URCi_UpdateScoreMultipliers:object{IgnisCollectorV4.OutputCumulator} (output:[string]))
    (defun URH_AQP|DpsfStakedPools:[string] (dpsf-id:string))
    (defun URH_AQP|ScoreTargetBaseForBeneficiaryLp:decimal (pool-id:string score-id:string beneficiary-id:string
         nat-rows:[object] frz-rows:[object] slp-rows:[object]))
    (defun URH_AQP|ScoreTargetBaseForBeneficiaryNf:decimal (pool-id:string score-id:string beneficiary-id:string nat-rows:[object]))
    (defun URH_AQP|ScoreTargetBaseForBeneficiarySf:decimal (pool-id:string score-id:string beneficiary-id:string nat-rows:[object]))
)
(module AQP-POOL GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionPoolsV7)
    (defconst GOV|MD_AQP                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|AQP_ADMIN)))
    (defcap GOV|AQP_ADMIN ()                            (enforce-guard GOV|MD_AQP))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    (defun GOV|AQP|GUARD:guard ()
        (create-capability-guard (AQP|GOV)))
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|AQP|CALLER ()
        true
    )
    (defcap P|AQP|REMOTE-GOV ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|AQP|CALLER))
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
        (with-capability (GOV|AQP_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|AQP_ADMIN)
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
        (with-capability (GOV|AQP_ADMIN)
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
        (with-capability (GOV|AQP_ADMIN)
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
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|AQP|CALLER)))
            )
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
            true
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst GAS|ISSUE-POOL                        (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-pool")))
    (defconst GAS|ADD-SCORE                         (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-score")))
    (defconst GAS|REVOKE-SCORE                      (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "revoke-score")))
    (defconst GAS|SET-POOL-STAKE                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "pool-stake-toggle")))
    (defconst GAS|SYNC-TF-ANCHORS                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "sync-anchors")))
    (defconst GAS|SYNC-COLLECTABLE-ANCHORS          (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "sync-anchors")))
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (deftable AQP|T|Pool:{AcquisitionSchemasV12.AQP|Schema})                                  
    (deftable AQP|T|DPTFTracker:{AcquisitionSchemasV12.AQP|TrueFungibleTracker})              
    (deftable AQP|T|DPOFTracker:{AcquisitionSchemasV12.AQP|OrtoFungibleTracker})              
    (deftable AQP|T|DPSFTracker:{AcquisitionSchemasV12.AQP|SemiFungibleTracker})              
    (deftable AQP|T|DPNFTracker:{AcquisitionSchemasV12.AQP|NonFungibleTracker})               
    (deftable AQP|T|BenDptfTotal:{AcquisitionSchemasV12.AQP|BenDptfTotal})                    
    (deftable AQP|T|BenDpsfNonceTotal:{AcquisitionSchemasV12.AQP|BenDpsfNonceTotal})          
    (deftable AQP|T|BenDpnfNonceTotal:{AcquisitionSchemasV12.AQP|BenDpnfNonceTotal})          
    (deftable AQP|T|BenDpsfAnkMeta:{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta})                
    (deftable AQP|T|BenDpnfAnkMeta:{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta})                
    (deftable AQP|T|UserOccupancy:{AcquisitionSchemasV12.AQP|UserOccupancy})                  
    (defcap SECURE ()
        true
    )
    (defcap AQP|GOV ()
        true
    )
    (defcap AQP|C>ISSUE-POOL
        (executor:string pool-name:string asset-id:string aqp-class:integer)
        @event
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
            )
            (ref-U|ATS::UEV_AutostakeIndex pool-name)
            (UEV_IssuePoolClassAndAsset aqp-class asset-id)
            (CAP_AqpAssetOwner aqp-class asset-id)
            (UEV_ExecutorIzAqpAssetOwner executor aqp-class asset-id)
            (compose-capability (SECURE))
        )
    )
    (defcap AQP|C>ADD-SCORE
        (executor:string pool-id:string score-id:string slot-index:integer)
        @event
        (UEV_AddScorePoolAndScore pool-id score-id slot-index)
        (CAP_PoolOwner pool-id)
        (UEV_ExecutorIzPoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>REVOKE-SCORE
        (executor:string pool-id:string score-id:string slot-index:integer)
        @event
        (UEV_RevokeScorePoolAndScore pool-id score-id slot-index)
        (CAP_PoolOwner pool-id)
        (UEV_ExecutorIzPoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>DISABLE-POOL-STAKE
        (executor:string pool-id:string)
        @event
        (CAP_PoolOwner pool-id)
        (UEV_ExecutorIzPoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>ENABLE-POOL-STAKE
        (executor:string pool-id:string)
        @event
        (enforce
            (not (UR_AQP|PoolVacateInProgress pool-id))
            "Cannot enable pool stake while a vacate is in progress; finish or abort the vacate first"
        )
        (CAP_PoolOwner pool-id)
        (UEV_ExecutorIzPoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (staked-bal:decimal (UR_AQP|DPTFTrackerBalance pool-id dptf-id owner-id beneficiary-id))
                (rollup-bal:decimal (UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
                (class-ok:bool (URC_StakeTrueFungiblePoolClassOk pool-id))
                (stake-admission-ok:bool (if direction (URC_PoolStakeAdmissionOk pool-id) (URC_PoolUnstakeAdmissionOk pool-id)))
                (dptf-ok:bool (URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (tracker-ok:bool (or direction (>= staked-bal amount)))
                (rollup-ok:bool (or direction (>= rollup-bal amount)))
            )
            (enforce
                (fold (and) true [class-ok stake-admission-ok dptf-ok tracker-ok rollup-ok])
                "Invalid TF pool custody: pool class/stake admission/dptf-id or insufficient staked/rollup balance"
            )
            (UEV_StakeBeneficiaryAccount beneficiary-id)
            (CAP_StakeOwner owner-id)
            (compose-capability (P|AQP|CALLER))
            (compose-capability (AQP|GOV))
            (compose-capability (SECURE))
        )
    )
    (defcap AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (let
            (
                (stake-admission-ok:bool (if direction (URC_PoolStakeAdmissionOk pool-id) (URC_PoolUnstakeAdmissionOk pool-id)))
                (class-ok:bool (URC_StakeOrtoFungiblePoolClassOk pool-id))
                (dpof-ok:bool (URC_StakeOrtoFungibleDpofMatchesPool pool-id dpof-id))
                (tracker-ok:bool
                    (if direction
                        true
                        (URC_OrtoUnstakeNoncesSufficient pool-id dpof-id owner-id beneficiary-id nonces nonce-amounts)
                    )
                )
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a) stake-admission-ok class-ok dpof-ok tracker-ok])
                "Invalid OF pool custody: pool class/dpof-id, equal nonce/amount length, stake admission, or insufficient tracker balance"
            )
            (if direction
                (let
                    (
                        (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    )
                    (ref-DPOF::UEV_NoncesToAccount dpof-id owner-id nonces)
                    (ref-DPOF::UEV_NoncesCirculating dpof-id nonces)
                    (map
                        (lambda (idx:integer)
                            (ref-DPOF::UEV_Amount dpof-id (at idx nonce-amounts))
                        )
                        (enumerate 0 (- l-n 1))
                    )
                )
                true
            )
            (UEV_StakeOrtoFungibleDpofLeg dpof-id)
            (UEV_StakeBeneficiaryAccount beneficiary-id)
            (CAP_StakeOwner owner-id)
            (compose-capability (P|AQP|CALLER))
            (compose-capability (AQP|GOV))
            (compose-capability (SECURE))
        )
    )
    (defcap AQP|XE>COLLECTABLE-POOL-CUSTODY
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
                (stake-admission-ok:bool (if direction (URC_PoolStakeAdmissionOk pool-id) (URC_PoolUnstakeAdmissionOk pool-id)))
                (class-ok:bool (URC_StakeCollectablePoolClassOk pool-id son))
                (collectable-ok:bool (URC_StakeCollectableMatchesPool pool-id collectable-id))
                (tracker-ok:bool
                    (if direction
                        true
                        (URC_CollectableUnstakeNoncesSufficient
                            pool-id collectable-id son owner-id beneficiary-id nonces nonce-amounts
                        )
                    )
                )
                (rollup-ok:bool
                    (if direction
                        true
                        (URC_CollectableUnstakeRollupSufficient
                            pool-id collectable-id son owner-id beneficiary-id nonces nonce-amounts
                        )
                    )
                )
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a) stake-admission-ok class-ok collectable-ok tracker-ok rollup-ok])
                "Invalid collectable pool custody: pool class/collectable-id, stake admission, or insufficient tracker balance"
            )
            (if direction
                (let
                    (
                        (ref-DPDC:module{DpdcV4} DPDC)
                    )
                    (ref-DPDC::UEV_NonceQuantityInclusionMapper owner-id collectable-id son nonces nonce-amounts)
                )
                true
            )
            (UEV_StakeCollectableLeg collectable-id son)
            (UEV_StakeBeneficiaryAccount beneficiary-id)
            (CAP_StakeOwner owner-id)
            (compose-capability (P|AQP|CALLER))
            (compose-capability (AQP|GOV))
            (compose-capability (SECURE))
        )
    )
    (defcap AQP|XE>SET-BENEFICIARY-DPTF-ANK-SYNC
        (beneficiary-id:string dptf-id:string)
        (UEV_StakeBeneficiaryAccount beneficiary-id)
        (UEV_StakeTrueFungibleDptfLeg dptf-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>UPDATE-SCORE-MULTIPLIERS
        (patron:string executor:string score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @event
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (enforce
                (= executor (ref-SCR::UR_SCR|ScoreOwnerKonto score-id))
                "executor must be the score owner"
            )
        )
        (compose-capability (SECURE))
    )
    (defcap AQP|C>BACKFILL-SCORE-SLICE
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        @event
        (enforce
            (> (length beneficiaries) 0)
            "Empty slice"
        )
        (enforce
            (URC_AQP|ScoreBackfillSupported pool-id score-id)
            "Score is not re-ratable: it must be a class-0/1/3 score employed by this pool and not an additive satellite"
        )
        (compose-capability (SECURE))
    )
    (defcap AQP|C>BEGIN-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string slot-index:integer)
        @event
        (UEV_BeginScoreRevoke pool-id score-id slot-index)
        (CAP_PoolOwner pool-id)
        (UEV_ExecutorIzPoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>DRAIN-SCORE-SLICE
        (patron:string pool-id:string score-id:string accounts:[string])
        @event
        (enforce
            (> (length accounts) 0)
            "Empty slice"
        )
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (enforce
                (and
                    (not (contains score-id (URC_PoolActiveScoreIds pool-id)))
                    (= (ref-SCR::UR_SCR|ScoreAqpoolLink score-id) pool-id)
                )
                "Score is not mid-revoke on this pool: it must be unslotted but still linked"
            )
        )
        (compose-capability (SECURE))
    )
    (defcap AQP|C>FINALIZE-SCORE-REVOKE
        (patron:string executor:string pool-id:string score-id:string)
        @event
        (CAP_PoolOwner pool-id)
        (UEV_ExecutorIzPoolOwner executor pool-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>SYNC-TF-ANCHORS
        (patron:string beneficiary-id:string dptf-id:string)
        @event
        (enforce
            (> (UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id) 0.0)
            "No cross-pool TF stake to sync"
        )
        (UEV_StakeBeneficiaryAccount beneficiary-id)
        (UEV_StakeTrueFungibleDptfLeg dptf-id)
        (compose-capability (SECURE))
    )
    (defcap AQP|C>SYNC-COLLECTABLE-ANCHORS
        (patron:string beneficiary-id:string collectable-id:string son:bool)
        @event
        (enforce
            (URC_BenCollectableHasStake beneficiary-id collectable-id son)
            "No cross-pool collectable stake to sync"
        )
        (UEV_StakeBeneficiaryAccount beneficiary-id)
        (UEV_StakeCollectableLeg collectable-id son)
        (compose-capability (SECURE))
    )
    (defcap AQP|XE>SET-BEN-COLLECTABLE-ANK-SYNC
        (beneficiary-id:string collectable-id:string son:bool)
        (UEV_StakeBeneficiaryAccount beneficiary-id)
        (UEV_StakeCollectableLeg collectable-id son)
        (compose-capability (SECURE))
    )
    (defun CT_Bar:string
        ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_EmptyCumulator ()
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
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
    (defun UDC_AQP|TrueFungibleTracker:object{AcquisitionSchemasV12.AQP|TrueFungibleTracker}
        (bal:decimal pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dptf-id"          : dptf-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id}
    )
    (defun UDC_AQP|OrtoFungibleTracker:object{AcquisitionSchemasV12.AQP|OrtoFungibleTracker}
        (bal:decimal pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dpof-id"          : dpof-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|SemiFungibleTracker:object{AcquisitionSchemasV12.AQP|SemiFungibleTracker}
        (bal:decimal pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dpsf-id"          : dpsf-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|NonFungibleTracker:object{AcquisitionSchemasV12.AQP|NonFungibleTracker}
        (bal:decimal pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dpnf-id"          : dpnf-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|BenDptfTotal:object{AcquisitionSchemasV12.AQP|BenDptfTotal}
        (total:decimal sync-count:integer beneficiary-id:string dptf-id:string)
        {"total-balance"        : total
        ,"last-ank-sync-count"  : sync-count
        ,"beneficiary-id"       : beneficiary-id
        ,"dptf-id"              : dptf-id}
    )
    (defun UDC_AQP|BenDpsfNonceTotal:object{AcquisitionSchemasV12.AQP|BenDpsfNonceTotal}
        (amount:integer beneficiary-id:string dpsf-id:string nonce:integer)
        {"amount"           : amount
        ,"beneficiary-id"   : beneficiary-id
        ,"dpsf-id"          : dpsf-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|BenDpnfNonceTotal:object{AcquisitionSchemasV12.AQP|BenDpnfNonceTotal}
        (amount:integer beneficiary-id:string dpnf-id:string nonce:integer)
        {"amount"           : amount
        ,"beneficiary-id"   : beneficiary-id
        ,"dpnf-id"          : dpnf-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|BenDpsfAnkMeta:object{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta}
        (sync-count:integer active-nonce-count:integer beneficiary-id:string dpsf-id:string)
        {"last-ank-sync-count"  : sync-count
        ,"active-nonce-count"   : active-nonce-count
        ,"beneficiary-id"       : beneficiary-id
        ,"dpsf-id"              : dpsf-id}
    )
    (defun UDC_AQP|BenDpnfAnkMeta:object{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta}
        (sync-count:integer active-nonce-count:integer beneficiary-id:string dpnf-id:string)
        {"last-ank-sync-count"  : sync-count
        ,"active-nonce-count"   : active-nonce-count
        ,"beneficiary-id"       : beneficiary-id
        ,"dpnf-id"              : dpnf-id}
    )
    (defun UDC_AQP|UserOccupancy:object{AcquisitionSchemasV12.AQP|UserOccupancy}
        (unn:integer pool-id:string beneficiary-id:string)
        {"unn"                  : unn
        ,"pool-id"              : pool-id
        ,"beneficiary-id"       : beneficiary-id}
    )
    (defun UDC_AQP|Schema:object{AcquisitionSchemasV12.AQP|Schema}
        (aqp-class:integer asset-id:string aqp-id:string)
        {"aqp-class"            : aqp-class
        ,"asset-id"             : asset-id
        ,"score-primary"        : BAR
        ,"score-secondary"      : BAR
        ,"score-tertiary"       : BAR
        ,"score-quaternary"     : BAR
        ,"score-quinary"        : BAR
        ,"score-senary"         : BAR
        ,"score-septenary"      : BAR
        ,"stake-enabled"        : true
        ,"vacate-in-progress"   : false
        ,"sweep-in-progress"    : false
        ,"nns"                  : (if (< aqp-class 1) -1 0)
        ,"delegation-fvt"       : BAR
        ,"delegation-operator"  : BAR
        ,"delegation-floor"     : 0.0
        ,"aqp-id"               : aqp-id}
    )
    (defun UDC_AQP|DelegationSchema:object{AcquisitionSchemasV12.AQP|Schema}
        (aqp-class:integer asset-id:string aqp-id:string
         delegation-fvt:string delegation-operator:string delegation-floor:decimal)
        (+ {"delegation-fvt"      : delegation-fvt
           ,"delegation-operator" : delegation-operator
           ,"delegation-floor"    : delegation-floor}
           (UDC_AQP|Schema aqp-class asset-id aqp-id))
    )
    (defun UDC_AQP|SchemaWithScoreSlots:object{AcquisitionSchemasV12.AQP|Schema}
        (pool:object{AcquisitionSchemasV12.AQP|Schema}
            score-primary:string
            score-secondary:string
            score-tertiary:string
            score-quaternary:string
            score-quinary:string
            score-senary:string
            score-septenary:string
        )
        (+  {"score-primary"    : score-primary
            ,"score-secondary"  : score-secondary
            ,"score-tertiary"   : score-tertiary
            ,"score-quaternary" : score-quaternary
            ,"score-quinary"    : score-quinary
            ,"score-senary"     : score-senary
            ,"score-septenary"  : score-septenary}
            pool
        )
    )
    (defun UDC_AQP|SchemaWithScoreAtSlot:object{AcquisitionSchemasV12.AQP|Schema}
        (pool:object{AcquisitionSchemasV12.AQP|Schema} slot-index:integer score-id:string)
        (UDC_AQP|SchemaWithScoreSlots pool
            (if (= slot-index 0) score-id (at "score-primary" pool))
            (if (= slot-index 1) score-id (at "score-secondary" pool))
            (if (= slot-index 2) score-id (at "score-tertiary" pool))
            (if (= slot-index 3) score-id (at "score-quaternary" pool))
            (if (= slot-index 4) score-id (at "score-quinary" pool))
            (if (= slot-index 5) score-id (at "score-senary" pool))
            (if (= slot-index 6) score-id (at "score-septenary" pool))
        )
    )
    (defun UCk_DPTFTracker:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (concat [pool-id BAR dptf-id BAR owner-id BAR beneficiary-id])
    )
    (defun UCk_DPOFTracker:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (concat [pool-id BAR dpof-id BAR owner-id BAR beneficiary-id BAR (format "{}" [nonce])])
    )
    (defun UCk_DPSFTracker:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (concat [pool-id BAR dpsf-id BAR owner-id BAR beneficiary-id BAR (format "{}" [nonce])])
    )
    (defun UCk_DPNFTracker:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (concat [pool-id BAR dpnf-id BAR owner-id BAR beneficiary-id BAR (format "{}" [nonce])])
    )
    (defun UCk_BenDptfTotal:string (beneficiary-id:string dptf-id:string)
        (concat [beneficiary-id BAR dptf-id])
    )
    (defun UCk_BenDpsfNonceTotal:string (beneficiary-id:string dpsf-id:string nonce:integer)
        (concat [beneficiary-id BAR dpsf-id BAR (format "{}" [nonce])])
    )
    (defun UCk_BenDpnfNonceTotal:string (beneficiary-id:string dpnf-id:string nonce:integer)
        (concat [beneficiary-id BAR dpnf-id BAR (format "{}" [nonce])])
    )
    (defun UCk_BenDpsfAnkMeta:string (beneficiary-id:string dpsf-id:string)
        (concat [beneficiary-id BAR dpsf-id])
    )
    (defun UCk_BenDpnfAnkMeta:string (beneficiary-id:string dpnf-id:string)
        (concat [beneficiary-id BAR dpnf-id])
    )
    (defun UCk_UserOccupancy:string (pool-id:string beneficiary-id:string)
        (concat [pool-id BAR beneficiary-id])
    )
    (defun UC_PoolScoreSlotPatch:object
        (slot-index:integer score-id:string)
        (if (= slot-index 0)
            {"score-primary": score-id}
            (if (= slot-index 1)
                {"score-secondary": score-id}
                (if (= slot-index 2)
                    {"score-tertiary": score-id}
                    (if (= slot-index 3)
                        {"score-quaternary": score-id}
                        (if (= slot-index 4)
                            {"score-quinary": score-id}
                            (if (= slot-index 5)
                                {"score-senary": score-id}
                                {"score-septenary": score-id}
                            )
                        )
                    )
                )
            )
        )
    )
    (defun UR_AQP|Pool:object{AcquisitionSchemasV12.AQP|Schema} (pool-id:string)
        (read AQP|T|Pool pool-id)
    )
    (defun UR_AQP|PoolAqpClass:integer (pool-id:string)
        (at "aqp-class" (read AQP|T|Pool pool-id ["aqp-class"]))
    )
    (defun URC_AQP|ScoreMxChangeSafe:bool (score-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (pool-id:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
            )
            (if (or (= pool-id BAR) (> (UR_AQP|PoolAqpClass pool-id) 1))
                true
                (let
                    (
                        (asset:string (UR_AQP|PoolAssetId pool-id))
                    )
                    (let
                        (
                            (frozen:string (ref-DPTF::UR_Frozen asset))
                            (sleeping:string (ref-DPTF::UR_Sleeping asset))
                            (hibernating:string (ref-DPTF::UR_Hibernation asset))
                        )
                        (fold (and) true
                            [
                                (if (= frozen BAR) true
                                    (= (length (URH_AQP|ActiveDptfTrackerRows pool-id frozen)) 0))
                                (if (= sleeping BAR) true
                                    (= (length (URH_AQP|ActiveDpofTrackerRows pool-id sleeping)) 0))
                                (if (= hibernating BAR) true
                                    (= (length (URH_AQP|ActiveDpofTrackerRows pool-id hibernating)) 0))
                            ])
                    )
                )
            )
        )
    )
    (defun UR_AQP|PoolAssetId:string (pool-id:string)
        (at "asset-id" (read AQP|T|Pool pool-id ["asset-id"]))
    )
    (defun UR_AQP|PoolScorePrimary:string (pool-id:string)
        (at "score-primary" (read AQP|T|Pool pool-id ["score-primary"]))
    )
    (defun UR_AQP|PoolScoreSecondary:string (pool-id:string)
        (at "score-secondary" (read AQP|T|Pool pool-id ["score-secondary"]))
    )
    (defun UR_AQP|PoolScoreTertiary:string (pool-id:string)
        (at "score-tertiary" (read AQP|T|Pool pool-id ["score-tertiary"]))
    )
    (defun UR_AQP|PoolScoreQuaternary:string (pool-id:string)
        (at "score-quaternary" (read AQP|T|Pool pool-id ["score-quaternary"]))
    )
    (defun UR_AQP|PoolScoreQuinary:string (pool-id:string)
        (at "score-quinary" (read AQP|T|Pool pool-id ["score-quinary"]))
    )
    (defun UR_AQP|PoolScoreSenary:string (pool-id:string)
        (at "score-senary" (read AQP|T|Pool pool-id ["score-senary"]))
    )
    (defun UR_AQP|PoolScoreSeptenary:string (pool-id:string)
        (at "score-septenary" (read AQP|T|Pool pool-id ["score-septenary"]))
    )
    (defun UR_AQP|PoolAqpId:string (pool-id:string)
        (at "aqp-id" (read AQP|T|Pool pool-id ["aqp-id"]))
    )
    (defun UR_AQP|PoolStakeEnabled:bool (pool-id:string)
        (at "stake-enabled" (read AQP|T|Pool pool-id ["stake-enabled"]))
    )
    (defun UR_AQP|PoolDelegationFvt:string (pool-id:string)
        (let ((row:object (try {} (read AQP|T|Pool pool-id))))
            (if (contains "delegation-fvt" row) (at "delegation-fvt" row) BAR))
    )
    (defun UR_AQP|PoolDelegationOperator:string (pool-id:string)
        (let ((row:object (try {} (read AQP|T|Pool pool-id))))
            (if (contains "delegation-operator" row) (at "delegation-operator" row) BAR))
    )
    (defun UR_AQP|PoolDelegationFloor:decimal (pool-id:string)
        (let ((row:object (try {} (read AQP|T|Pool pool-id))))
            (if (contains "delegation-floor" row) (at "delegation-floor" row) 0.0))
    )
    (defun UR_AQP|PoolNns:integer (pool-id:string)
        (at "nns" (read AQP|T|Pool pool-id ["nns"]))
    )
    (defun UR_AQP|UserUnn:integer (pool-id:string beneficiary-id:string)
        (with-default-read AQP|T|UserOccupancy (UCk_UserOccupancy pool-id beneficiary-id)
            {"unn" : 0} {"unn" := u} u)
    )
    (defun UR_AQP|PoolVacateInProgress:bool (pool-id:string)
        (at "vacate-in-progress" (read AQP|T|Pool pool-id ["vacate-in-progress"]))
    )
    (defun UR_AQP|PoolSweepInProgress:bool (pool-id:string)
        (at "sweep-in-progress" (read AQP|T|Pool pool-id ["sweep-in-progress"]))
    )
    (defun UR_AQP|DPTFTracker:object{AcquisitionSchemasV12.AQP|TrueFungibleTracker}
        (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (with-default-read AQP|T|DPTFTracker (UCk_DPTFTracker pool-id dptf-id owner-id beneficiary-id)
            (UDC_AQP|TrueFungibleTracker 0.0 pool-id dptf-id owner-id beneficiary-id)
            {"balance"          := bal
            ,"pool-id"          := pid
            ,"dptf-id"          := did
            ,"owner-id"         := oid
            ,"beneficiary-id"   := bid}
            (UDC_AQP|TrueFungibleTracker bal pid did oid bid)
        )
    )
    (defun UR_AQP|DPTFTrackerBalance:decimal (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (at "balance" (UR_AQP|DPTFTracker pool-id dptf-id owner-id beneficiary-id))
    )
    (defun UR_AQP|DPTFTrackerPoolId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (at "pool-id" (UR_AQP|DPTFTracker pool-id dptf-id owner-id beneficiary-id))
    )
    (defun UR_AQP|DPTFTrackerDptfId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (at "dptf-id" (UR_AQP|DPTFTracker pool-id dptf-id owner-id beneficiary-id))
    )
    (defun UR_AQP|DPTFTrackerOwnerId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (at "owner-id" (UR_AQP|DPTFTracker pool-id dptf-id owner-id beneficiary-id))
    )
    (defun UR_AQP|DPTFTrackerBeneficiaryId:string (pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        (at "beneficiary-id" (UR_AQP|DPTFTracker pool-id dptf-id owner-id beneficiary-id))
    )
    (defun UR_AQP|BenDptfTotal:object{AcquisitionSchemasV12.AQP|BenDptfTotal}
        (beneficiary-id:string dptf-id:string)
        (with-default-read AQP|T|BenDptfTotal (UCk_BenDptfTotal beneficiary-id dptf-id)
            (UDC_AQP|BenDptfTotal 0.0 0 beneficiary-id dptf-id)
            {"total-balance"        := tb
            ,"last-ank-sync-count"  := sc
            ,"beneficiary-id"       := bid
            ,"dptf-id"              := did}
            (UDC_AQP|BenDptfTotal tb sc bid did)
        )
    )
    (defun UR_AQP|BenDptfTotalBalance:decimal (beneficiary-id:string dptf-id:string)
        (at "total-balance" (UR_AQP|BenDptfTotal beneficiary-id dptf-id))
    )
    (defun UR_AQP|BenDptfLastAnkSyncCount:integer (beneficiary-id:string dptf-id:string)
        (at "last-ank-sync-count" (UR_AQP|BenDptfTotal beneficiary-id dptf-id))
    )
    (defun URC_BenDptfAnchorsNeedSync:bool (beneficiary-id:string dptf-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (total:decimal (UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
                (last-sync:integer (UR_AQP|BenDptfLastAnkSyncCount beneficiary-id dptf-id))
                (live-count:integer (ref-ANK::UR_AA|AnchorsActive dptf-id))
            )
            (and (> total 0.0) (> live-count last-sync))
        )
    )
    (defun UR_AQP|BenDpsfNonceTotal:object{AcquisitionSchemasV12.AQP|BenDpsfNonceTotal}
        (beneficiary-id:string dpsf-id:string nonce:integer)
        (with-default-read AQP|T|BenDpsfNonceTotal
            (UCk_BenDpsfNonceTotal beneficiary-id dpsf-id nonce)
            (UDC_AQP|BenDpsfNonceTotal 0 beneficiary-id dpsf-id nonce)
            {"amount"           := amt
            ,"beneficiary-id"   := bid
            ,"dpsf-id"          := did
            ,"nonce"            := n}
            (UDC_AQP|BenDpsfNonceTotal amt bid did n)
        )
    )
    (defun UR_AQP|BenDpsfNonceAmount:integer (beneficiary-id:string dpsf-id:string nonce:integer)
        (at "amount" (UR_AQP|BenDpsfNonceTotal beneficiary-id dpsf-id nonce))
    )
    (defun UR_AQP|BenDpsfAnkMeta:object{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta}
        (beneficiary-id:string dpsf-id:string)
        (with-default-read AQP|T|BenDpsfAnkMeta
            (UCk_BenDpsfAnkMeta beneficiary-id dpsf-id)
            (UDC_AQP|BenDpsfAnkMeta 0 0 beneficiary-id dpsf-id)
            {"last-ank-sync-count"  := sc
            ,"active-nonce-count"   := anc
            ,"beneficiary-id"       := bid
            ,"dpsf-id"              := did}
            (UDC_AQP|BenDpsfAnkMeta sc anc bid did)
        )
    )
    (defun UR_AQP|BenDpsfLastAnkSyncCount:integer (beneficiary-id:string dpsf-id:string)
        (at "last-ank-sync-count" (UR_AQP|BenDpsfAnkMeta beneficiary-id dpsf-id))
    )
    (defun UR_AQP|BenDpsfActiveNonceCount:integer (beneficiary-id:string dpsf-id:string)
        (at "active-nonce-count" (UR_AQP|BenDpsfAnkMeta beneficiary-id dpsf-id))
    )
    (defun URC_BenDpsfHasStake:bool (beneficiary-id:string dpsf-id:string)
        (> (UR_AQP|BenDpsfActiveNonceCount beneficiary-id dpsf-id) 0)
    )
    (defun URC_BenDpsfAnchorsNeedSync:bool (beneficiary-id:string dpsf-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (last-sync:integer (UR_AQP|BenDpsfLastAnkSyncCount beneficiary-id dpsf-id))
                (live-count:integer (ref-ANK::UR_AA|AnchorsActive dpsf-id))
            )
            (and (URC_BenDpsfHasStake beneficiary-id dpsf-id) (> live-count last-sync))
        )
    )
    (defun UR_AQP|BenDpnfNonceTotal:object{AcquisitionSchemasV12.AQP|BenDpnfNonceTotal}
        (beneficiary-id:string dpnf-id:string nonce:integer)
        (with-default-read AQP|T|BenDpnfNonceTotal
            (UCk_BenDpnfNonceTotal beneficiary-id dpnf-id nonce)
            (UDC_AQP|BenDpnfNonceTotal 0 beneficiary-id dpnf-id nonce)
            {"amount"           := amt
            ,"beneficiary-id"   := bid
            ,"dpnf-id"          := nid
            ,"nonce"            := n}
            (UDC_AQP|BenDpnfNonceTotal amt bid nid n)
        )
    )
    (defun UR_AQP|BenDpnfNonceAmount:integer (beneficiary-id:string dpnf-id:string nonce:integer)
        (at "amount" (UR_AQP|BenDpnfNonceTotal beneficiary-id dpnf-id nonce))
    )
    (defun UR_AQP|BenDpnfAnkMeta:object{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta}
        (beneficiary-id:string dpnf-id:string)
        (with-default-read AQP|T|BenDpnfAnkMeta
            (UCk_BenDpnfAnkMeta beneficiary-id dpnf-id)
            (UDC_AQP|BenDpnfAnkMeta 0 0 beneficiary-id dpnf-id)
            {"last-ank-sync-count"  := sc
            ,"active-nonce-count"   := anc
            ,"beneficiary-id"       := bid
            ,"dpnf-id"              := nid}
            (UDC_AQP|BenDpnfAnkMeta sc anc bid nid)
        )
    )
    (defun UR_AQP|BenDpnfLastAnkSyncCount:integer (beneficiary-id:string dpnf-id:string)
        (at "last-ank-sync-count" (UR_AQP|BenDpnfAnkMeta beneficiary-id dpnf-id))
    )
    (defun UR_AQP|BenDpnfActiveNonceCount:integer (beneficiary-id:string dpnf-id:string)
        (at "active-nonce-count" (UR_AQP|BenDpnfAnkMeta beneficiary-id dpnf-id))
    )
    (defun URC_BenDpnfHasStake:bool (beneficiary-id:string dpnf-id:string)
        (> (UR_AQP|BenDpnfActiveNonceCount beneficiary-id dpnf-id) 0)
    )
    (defun URC_BenDpnfAnchorsNeedSync:bool (beneficiary-id:string dpnf-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (last-sync:integer (UR_AQP|BenDpnfLastAnkSyncCount beneficiary-id dpnf-id))
                (live-count:integer (ref-ANK::UR_AA|AnchorsActive dpnf-id))
            )
            (and (URC_BenDpnfHasStake beneficiary-id dpnf-id) (> live-count last-sync))
        )
    )
    (defun UR_AQP|DPOFTracker:object{AcquisitionSchemasV12.AQP|OrtoFungibleTracker}
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (with-default-read AQP|T|DPOFTracker (UCk_DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce)
            (UDC_AQP|OrtoFungibleTracker 0.0 pool-id dpof-id owner-id beneficiary-id nonce)
            {"balance"          := bal
            ,"pool-id"          := pid
            ,"dpof-id"          := did
            ,"owner-id"         := oid
            ,"beneficiary-id"   := bid
            ,"nonce"            := n}
            (UDC_AQP|OrtoFungibleTracker bal pid did oid bid n)
        )
    )
    (defun UR_AQP|DPOFTrackerBalance:decimal (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "balance" (UR_AQP|DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPOFTrackerPoolId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "pool-id" (UR_AQP|DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPOFTrackerDpofId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "dpof-id" (UR_AQP|DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPOFTrackerOwnerId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "owner-id" (UR_AQP|DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPOFTrackerBeneficiaryId:string (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "beneficiary-id" (UR_AQP|DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPOFTrackerNonce:integer (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "nonce" (UR_AQP|DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPSFTracker:object{AcquisitionSchemasV12.AQP|SemiFungibleTracker}
        (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (with-default-read AQP|T|DPSFTracker (UCk_DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce)
            (UDC_AQP|SemiFungibleTracker 0.0 pool-id dpsf-id owner-id beneficiary-id nonce)
            {"balance"          := bal
            ,"pool-id"          := pid
            ,"dpsf-id"          := did
            ,"owner-id"         := oid
            ,"beneficiary-id"   := bid
            ,"nonce"            := n}
            (UDC_AQP|SemiFungibleTracker bal pid did oid bid n)
        )
    )
    (defun UR_AQP|DPSFTrackerBalance:decimal (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "balance" (UR_AQP|DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPSFTrackerPoolId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "pool-id" (UR_AQP|DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPSFTrackerDpsfId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "dpsf-id" (UR_AQP|DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPSFTrackerOwnerId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "owner-id" (UR_AQP|DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPSFTrackerBeneficiaryId:string (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "beneficiary-id" (UR_AQP|DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPSFTrackerNonce:integer (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "nonce" (UR_AQP|DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPNFTracker:object{AcquisitionSchemasV12.AQP|NonFungibleTracker}
        (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (with-default-read AQP|T|DPNFTracker (UCk_DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce)
            (UDC_AQP|NonFungibleTracker 0.0 pool-id dpnf-id owner-id beneficiary-id nonce)
            {"balance"          := bal
            ,"pool-id"          := pid
            ,"dpnf-id"          := did
            ,"owner-id"         := oid
            ,"beneficiary-id"   := bid
            ,"nonce"            := n}
            (UDC_AQP|NonFungibleTracker bal pid did oid bid n)
        )
    )
    (defun UR_AQP|DPNFTrackerBalance:decimal (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "balance" (UR_AQP|DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPNFTrackerPoolId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "pool-id" (UR_AQP|DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPNFTrackerDpnfId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "dpnf-id" (UR_AQP|DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPNFTrackerOwnerId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "owner-id" (UR_AQP|DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPNFTrackerBeneficiaryId:string (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "beneficiary-id" (UR_AQP|DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce))
    )
    (defun UR_AQP|DPNFTrackerNonce:integer (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        (at "nonce" (UR_AQP|DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce))
    )
    (defun URC_AqpOwnerKontoFromClassAndAsset:string (aqp-class:integer asset-id:string)
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-EQUITY:module{EquityV7} EQUITY)
            )
            (if (= aqp-class 0)
                (ref-SWP::UR_OwnerKonto (ref-SWP::UR_GetLpSwpair asset-id))
                (if (= aqp-class 1)
                    (ref-DPTF::UR_Konto asset-id)
                    (if (= aqp-class 2)
                        (ref-DPOF::UR_Konto asset-id)
                        (if (= aqp-class 3)
                            (if (ref-EQUITY::URC_IzEquitySemiFungible asset-id)
                                (ref-DPDC::UR_CreatorKonto asset-id true)
                                (ref-DPDC::UR_OwnerKonto asset-id true)
                            )
                            (ref-DPDC::UR_OwnerKonto asset-id false)
                        )
                    )
                )
            )
        )
    )
    (defun URC_AqpOwnerKonto:string (pool-id:string)
        (let ((operator:string (UR_AQP|PoolDelegationOperator pool-id)))
            (if (!= operator BAR)
                operator
                (URC_AqpOwnerKontoFromClassAndAsset
                    (UR_AQP|PoolAqpClass pool-id) (UR_AQP|PoolAssetId pool-id))))
    )
    (defun URC_PoolActiveScoreIds:[string] (pool-id:string)
        (filter
            (lambda (sid:string) (!= sid BAR))
            [
                (UR_AQP|PoolScorePrimary pool-id)
                (UR_AQP|PoolScoreSecondary pool-id)
                (UR_AQP|PoolScoreTertiary pool-id)
                (UR_AQP|PoolScoreQuaternary pool-id)
                (UR_AQP|PoolScoreQuinary pool-id)
                (UR_AQP|PoolScoreSenary pool-id)
                (UR_AQP|PoolScoreSeptenary pool-id)
            ]
        )
    )
    (defun URC_StakeTrueFungibleDptfMatchesPool:bool (pool-id:string dptf-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (c:integer (UR_AQP|PoolAqpClass pool-id))
                (asset-id:string (UR_AQP|PoolAssetId pool-id))
                (core-ok:bool
                    (or
                        (= dptf-id asset-id)
                        (or
                            (and
                                (= (URC_DptfLegPrefix dptf-id) "F|")
                                (= dptf-id (ref-DPTF::UR_Frozen asset-id))
                            )
                            (and
                                (= (URC_DptfLegPrefix dptf-id) "B|")
                                (= dptf-id (ref-DPTF::UR_Blessing asset-id))
                            )
                        )
                    )
                )
            )
            (if (= c 1)
                core-ok
                (if (= c 0)
                    (and (URC_DptfIsLpNomenclature dptf-id) core-ok)
                    false
                )
            )
        )
    )
    (defun URC_PoolScoreSlotValue:string (pool-id:string slot-index:integer)
        (if (= slot-index 0)
            (UR_AQP|PoolScorePrimary pool-id)
            (if (= slot-index 1)
                (UR_AQP|PoolScoreSecondary pool-id)
                (if (= slot-index 2)
                    (UR_AQP|PoolScoreTertiary pool-id)
                    (if (= slot-index 3)
                        (UR_AQP|PoolScoreQuaternary pool-id)
                        (if (= slot-index 4)
                            (UR_AQP|PoolScoreQuinary pool-id)
                            (if (= slot-index 5)
                                (UR_AQP|PoolScoreSenary pool-id)
                                (UR_AQP|PoolScoreSeptenary pool-id)
                            )
                        )
                    )
                )
            )
        )
    )
    (defun URC_PriorScoreSlotsOccupied:bool (pool-id:string slot-index:integer)
        (if (= slot-index 0)
            true
            (fold (and) true
                (map
                    (lambda (i:integer) (!= (URC_PoolScoreSlotValue pool-id i) BAR))
                    (enumerate 0 (- slot-index 1))
                )
            )
        )
    )
    (defun URC_FirstFreeScoreSlotIndex:integer (pool-id:string)
        (if (= (UR_AQP|PoolScorePrimary pool-id) BAR)
            0
            (if (= (UR_AQP|PoolScoreSecondary pool-id) BAR)
                1
                (if (= (UR_AQP|PoolScoreTertiary pool-id) BAR)
                    2
                    (if (= (UR_AQP|PoolScoreQuaternary pool-id) BAR)
                        3
                        (if (= (UR_AQP|PoolScoreQuinary pool-id) BAR)
                            4
                            (if (= (UR_AQP|PoolScoreSenary pool-id) BAR)
                                5
                                (if (= (UR_AQP|PoolScoreSeptenary pool-id) BAR)
                                    6
                                    -1
                                )
                            )
                        )
                    )
                )
            )
        )
    )
    (defun URC_ScoreSlotIndexForScore:integer (pool-id:string score-id:string)
        (let
            (
                (lst:[string]
                    [
                        (UR_AQP|PoolScorePrimary pool-id)
                        (UR_AQP|PoolScoreSecondary pool-id)
                        (UR_AQP|PoolScoreTertiary pool-id)
                        (UR_AQP|PoolScoreQuaternary pool-id)
                        (UR_AQP|PoolScoreQuinary pool-id)
                        (UR_AQP|PoolScoreSenary pool-id)
                        (UR_AQP|PoolScoreSeptenary pool-id)
                    ]
                )
            )
            (cond
                ((= score-id (at 0 lst)) 0)
                ((= score-id (at 1 lst)) 1)
                ((= score-id (at 2 lst)) 2)
                ((= score-id (at 3 lst)) 3)
                ((= score-id (at 4 lst)) 4)
                ((= score-id (at 5 lst)) 5)
                ((= score-id (at 6 lst)) 6)
                -1
            )
        )
    )
    (defun URC_NoEmployedBoostLinkTarget:bool (pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (active-ids:[string] (URC_PoolActiveScoreIds pool-id))
            )
            (fold (and) true
                (map
                    (lambda (peer-id:string)
                        (if (= peer-id score-id)
                            true
                            (!= (ref-SCR::UR_SCR|ScoreBoostLink peer-id) score-id)
                        )
                    )
                    active-ids
                )
            )
        )
    )
    (defun URC_DptfLegPrefix:string (dptf-id:string)
        (take 2 dptf-id)
    )
    (defun URC_DptfStakeIsNativeLeg:bool (dptf-id:string)
        (!= (URC_DptfLegPrefix dptf-id) "F|")
    )
    (defun URC_DptfStakeIsReservedLeg:bool (dptf-id:string)
        (= (URC_DptfLegPrefix dptf-id) "R|")
    )
    (defun URC_DptfIsLpNomenclature:bool (dptf-id:string)
        (let
            (
                (p2:string (URC_DptfLegPrefix dptf-id))
                (core:string
                    (if (= p2 "F|")
                        (drop 2 dptf-id)
                        dptf-id
                    )
                )
            )
            (contains (take 2 core) ["S|" "W|" "P|"])
        )
    )
    (defun URC_PoolHasEmployedScores:bool (pool-id:string)
        (> (length (URC_PoolActiveScoreIds pool-id)) 0)
    )
    (defun URC_PoolStakeAdmissionOk:bool (pool-id:string)
        (fold (and) true
            [
                (UR_AQP|PoolStakeEnabled pool-id)
                (URC_PoolHasEmployedScores pool-id)
                (not (UR_AQP|PoolVacateInProgress pool-id))
                (not (UR_AQP|PoolSweepInProgress pool-id))
            ]
        )
    )
    (defun URC_PoolUnstakeAdmissionOk:bool (pool-id:string)
        (and
            (not (UR_AQP|PoolVacateInProgress pool-id))
            (not (UR_AQP|PoolSweepInProgress pool-id))
        )
    )
    (defun URC_StakeTrueFungiblePoolClassOk:bool (pool-id:string)
        (let
            (
                (c:integer (UR_AQP|PoolAqpClass pool-id))
            )
            (or (= c 0) (= c 1))
        )
    )
    (defun URC_StakeOrtoFungiblePoolClassOk:bool (pool-id:string)
        (let
            (
                (c:integer (UR_AQP|PoolAqpClass pool-id))
            )
            (or (= c 0) (or (= c 1) (= c 2)))
        )
    )
    (defun URC_DpofLegPrefix:string (dpof-id:string)
        (take 2 dpof-id)
    )
    (defun URC_StakeOrtoFungibleDpofMatchesPool:bool (pool-id:string dpof-id:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (c:integer (UR_AQP|PoolAqpClass pool-id))
                (asset-id:string (UR_AQP|PoolAssetId pool-id))
                (p2:string (URC_DpofLegPrefix dpof-id))
            )
            (if (= c 2)
                (and
                    (= dpof-id asset-id)
                    (not (contains p2 ["Z|" "H|"]))
                )
                (if (= c 1)
                    (or
                        (and (= p2 "Z|") (= (ref-DPOF::UR_Sleeping dpof-id) asset-id))
                        (and (= p2 "H|") (= (ref-DPOF::UR_Hibernation dpof-id) asset-id))
                    )
                    (if (= c 0)
                        (and
                            (= p2 "Z|")
                            (and
                                (URC_DptfIsLpNomenclature asset-id)
                                (= (ref-DPOF::UR_Sleeping dpof-id) asset-id)
                            )
                        )
                        false
                    )
                )
            )
        )
    )
    (defun URC_OrtoUnstakeNoncesSufficient:bool
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[decimal])
        (let
            (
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
                                (bal:decimal (UR_AQP|DPOFTrackerBalance pool-id dpof-id owner-id beneficiary-id n))
                            )
                            (>= bal q)
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_StakeCollectablePoolClassOk:bool (pool-id:string son:bool)
        (= (UR_AQP|PoolAqpClass pool-id) (if son 3 4))
    )
    (defun URC_StakeCollectableMatchesPool:bool (pool-id:string collectable-id:string)
        (= collectable-id (UR_AQP|PoolAssetId pool-id))
    )
    (defun URC_CollectableUnstakeNoncesSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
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
                                        (UR_AQP|DPSFTrackerBalance pool-id collectable-id owner-id beneficiary-id n)
                                        (UR_AQP|DPNFTrackerBalance pool-id collectable-id owner-id beneficiary-id n)
                                    )
                                )
                            )
                            (>= bal (dec q))
                        )
                    )
                    (enumerate 0 (- l 1))
                )
            )
        )
    )
    (defun URC_BenCollectableHasStake:bool (beneficiary-id:string collectable-id:string son:bool)
        (if son
            (URC_BenDpsfHasStake beneficiary-id collectable-id)
            (URC_BenDpnfHasStake beneficiary-id collectable-id)
        )
    )
    (defun URC_CollectableUnstakeRollupSufficient:bool
        (pool-id:string collectable-id:string son:bool owner-id:string beneficiary-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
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
                                        (UR_AQP|BenDpsfNonceAmount beneficiary-id collectable-id n)
                                        (UR_AQP|BenDpnfNonceAmount beneficiary-id collectable-id n)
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
    (defun UR_AQP|PoolVacateSession:object
        (pool-id:string)
        (read AQP|T|Pool pool-id
            ["vacate-in-progress"])
    )
    (defun URH_AQP|AllPoolIds:[string] ()
        (keys AQP|T|Pool)
    )
    (defun URH_AQP|BenDpsfActiveNonceSupplies:[object] (beneficiary-id:string dpsf-id:string)
        (let
            (
                (results
                    (filter
                        (lambda (x) (> (at "amount" x) 0))
                        (select AQP|T|BenDpsfNonceTotal ["nonce" "amount"]
                            (and?
                                (where "beneficiary-id" (= beneficiary-id))
                                (where "dpsf-id" (= dpsf-id))
                            )
                        )
                    )
                )
            )
            (if (= (length results) 0) [] results)
        )
    )
    (defun URH_AQP|BenDpnfActiveNonceSupplies:[object] (beneficiary-id:string dpnf-id:string)
        (let
            (
                (results
                    (filter
                        (lambda (x) (> (at "amount" x) 0))
                        (select AQP|T|BenDpnfNonceTotal ["nonce" "amount"]
                            (and?
                                (where "beneficiary-id" (= beneficiary-id))
                                (where "dpnf-id" (= dpnf-id))
                            )
                        )
                    )
                )
            )
            (if (= (length results) 0) [] results)
        )
    )
    (defun URH_AQP|ActiveDptfTrackerRows:[object] (pool-id:string dptf-id:string)
        (filter
            (lambda (row:object) (> (at "balance" row) 0.0))
            (select AQP|T|DPTFTracker ["owner-id" "beneficiary-id" "balance"]
                (and?
                    (where "pool-id" (= pool-id))
                    (where "dptf-id" (= dptf-id))
                )
            )
        )
    )
    (defun URH_AQP|ActiveDpofTrackerRows:[object] (pool-id:string dpof-id:string)
        (map
            (lambda (row:object)
                {"owner-id": (at "owner-id" row), "beneficiary-id": (at "beneficiary-id" row),
                 "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter
                (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPOFTracker ["owner-id" "beneficiary-id" "nonce" "balance"]
                    (and?
                        (where "pool-id" (= pool-id))
                        (where "dpof-id" (= dpof-id))
                    )
                )
            )
        )
    )
    (defun URH_AQP|ActiveDpsfTrackerRows:[object] (pool-id:string dpsf-id:string)
        (map
            (lambda (row:object)
                {"owner-id": (at "owner-id" row), "beneficiary-id": (at "beneficiary-id" row),
                 "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter
                (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPSFTracker ["owner-id" "beneficiary-id" "nonce" "balance"]
                    (and?
                        (where "pool-id" (= pool-id))
                        (where "dpsf-id" (= dpsf-id))
                    )
                )
            )
        )
    )
    (defun URH_AQP|DpsfStakedPools:[string] (dpsf-id:string)
        (distinct
            (map
                (lambda (row:object) (at "pool-id" row))
                (filter
                    (lambda (row:object) (> (at "balance" row) 0.0))
                    (select AQP|T|DPSFTracker ["pool-id" "balance"]
                        (where "dpsf-id" (= dpsf-id))
                    )
                )
            )
        )
    )
    (defun URH_AQP|ActiveDpnfTrackerRows:[object] (pool-id:string dpnf-id:string)
        (map
            (lambda (row:object)
                {"owner-id": (at "owner-id" row), "beneficiary-id": (at "beneficiary-id" row),
                 "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter
                (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPNFTracker ["owner-id" "beneficiary-id" "nonce" "balance"]
                    (and?
                        (where "pool-id" (= pool-id))
                        (where "dpnf-id" (= dpnf-id))
                    )
                )
            )
        )
    )
    (defun UC_AQP|BackfillUniqueBeneficiaries:[string] (rows:[object])
        (fold
            (lambda (acc:[string] row:object)
                (let
                    (
                        (b:string (at "beneficiary-id" row))
                    )
                    (if (contains b acc) acc (+ acc [b]))
                )
            )
            []
            rows
        )
    )
    (defun UC_AQP|BackfillRowsForBeneficiary:[object] (beneficiary-id:string rows:[object])
        (filter
            (lambda (row:object) (= (at "beneficiary-id" row) beneficiary-id))
            rows
        )
    )
    (defun UC_AQP|BackfillSumForBeneficiary:decimal (beneficiary-id:string rows:[object])
        (fold (+) 0.0
            (map
                (lambda (row:object) (at "balance" row))
                (UC_AQP|BackfillRowsForBeneficiary beneficiary-id rows)
            )
        )
    )
    (defun UC_AQP|BackfillNoncePairsForBeneficiary:object (beneficiary-id:string rows:[object])
        (let
            (
                (mine:[object] (UC_AQP|BackfillRowsForBeneficiary beneficiary-id rows))
            )
            {"nonces"  : (map (lambda (row:object) (at "nonce" row)) mine)
            ,"amounts" : (map (lambda (row:object) (round (at "balance" row))) mine)}
        )
    )
    (defun URC_AQP|PoolLiquidityLegs:object (pool-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (asset:string (UR_AQP|PoolAssetId pool-id))
            )
            {"native"   : asset
            ,"frozen"   : (ref-DPTF::UR_Frozen asset)
            ,"sleeping" : (ref-DPTF::UR_Sleeping asset)}
        )
    )
    (defun URC_AQP|ScoreBackfillSupported:bool (pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (fold (and) true
                [
                    (= (ref-SCR::UR_SCR|ScoreAqpoolLink score-id) pool-id)
                    (contains score-id (URC_PoolActiveScoreIds pool-id))
                    (contains (ref-SCR::UR_SCR|ScoreClass score-id) [0 1 3 4])
                    (not
                        (and
                            (!= (ref-SCR::UR_SCR|ScoreBoostLink score-id) BAR)
                            (!= (ref-SCR::UR_SCR|ScoreBoostClassLink score-id) BAR)
                        )
                    )
                ]
            )
        )
    )
    (defun URC_AQP|ScoreAutoFreezeOnAdd:bool (pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (and
                (URC_AQP|ScoreBackfillSupported pool-id score-id)
                (contains (ref-SCR::UR_SCR|ScoreClass score-id) [0 1])
            )
        )
    )
    (defun URH_AQP|ScoreTargetBaseForBeneficiary:decimal
        (pool-id:string score-id:string beneficiary-id:string
         nat-rows:[object] frz-rows:[object] slp-rows:[object])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (if (= (ref-SCR::UR_SCR|ScoreClass score-id) 3)
                (URH_AQP|ScoreTargetBaseForBeneficiarySf
                    pool-id score-id beneficiary-id nat-rows)
            (if (= (ref-SCR::UR_SCR|ScoreClass score-id) 4)
                (URH_AQP|ScoreTargetBaseForBeneficiaryNf
                    pool-id score-id beneficiary-id nat-rows)
                (URH_AQP|ScoreTargetBaseForBeneficiaryLp
                    pool-id score-id beneficiary-id nat-rows frz-rows slp-rows)
            ))
        )
    )
    (defun URH_AQP|ScoreTargetBaseForBeneficiarySf:decimal
        (pool-id:string score-id:string beneficiary-id:string nat-rows:[object])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (pairs:object (UC_AQP|BackfillNoncePairsForBeneficiary beneficiary-id nat-rows))
            )
            (if (= (length (at "nonces" pairs)) 0)
                0.0
                (ref-SCR::URC_SignedBaseDeltaForDpsfStake
                    score-id (UR_AQP|PoolAssetId pool-id)
                    (at "nonces" pairs) (at "amounts" pairs) true)
            )
        )
    )
    (defun URH_AQP|ScoreTargetBaseForBeneficiaryNf:decimal
        (pool-id:string score-id:string beneficiary-id:string nat-rows:[object])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (pairs:object (UC_AQP|BackfillNoncePairsForBeneficiary beneficiary-id nat-rows))
            )
            (if (= (length (at "nonces" pairs)) 0)
                0.0
                (ref-SCR::URC_SignedBaseDeltaForDpnfStake
                    score-id (UR_AQP|PoolAssetId pool-id)
                    (at "nonces" pairs) (at "amounts" pairs) true)
            )
        )
    )
    (defun URH_AQP|ScoreTargetBaseForBeneficiaryLp:decimal
        (pool-id:string score-id:string beneficiary-id:string
         nat-rows:[object] frz-rows:[object] slp-rows:[object])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (legs:object (URC_AQP|PoolLiquidityLegs pool-id))
                (slp-mine:[object] (UC_AQP|BackfillRowsForBeneficiary beneficiary-id slp-rows))
            )
            (fold (+) 0.0
                [
                    (if (= (ref-SCR::UR_SCR|ScoreClass score-id) 0)
                        (ref-SCR::URC_SignedBaseDeltaForDptfLpStake
                            score-id (at "native" legs)
                            (UC_AQP|BackfillSumForBeneficiary beneficiary-id nat-rows)
                            true true)
                        (ref-SCR::URC_SignedBaseDeltaForDptfStake
                            score-id (at "native" legs)
                            (UC_AQP|BackfillSumForBeneficiary beneficiary-id nat-rows)
                            true true)
                    )
                    (if (= (at "frozen" legs) BAR)
                        0.0
                        (if (= (ref-SCR::UR_SCR|ScoreClass score-id) 0)
                            (ref-SCR::URC_SignedBaseDeltaForDptfLpStake
                                score-id (at "frozen" legs)
                                (UC_AQP|BackfillSumForBeneficiary beneficiary-id frz-rows)
                                false true)
                            (ref-SCR::URC_SignedBaseDeltaForDptfStake
                                score-id (at "frozen" legs)
                                (UC_AQP|BackfillSumForBeneficiary beneficiary-id frz-rows)
                                false true)
                        )
                    )
                    (if (or (= (at "sleeping" legs) BAR)
                            (!= (ref-SCR::UR_SCR|ScoreClass score-id) 0))
                        0.0
                        (ref-SCR::URC_SCR|SleepingLegHeldWeight
                            score-id (at "sleeping" legs)
                            (map (lambda (r:object) (at "nonce" r)) slp-mine)
                            (map (lambda (r:object) (at "balance" r)) slp-mine)
                            300
                        )
                    )
                ]
            )
        )
    )
    (defun URH_AQP|ScoreBackfillLegRows:object (pool-id:string)
        (if (contains (UR_AQP|PoolAqpClass pool-id) [3 4])
            {"nat-rows" : (if (= (UR_AQP|PoolAqpClass pool-id) 3)
                            (URH_AQP|ActiveDpsfTrackerRows pool-id (UR_AQP|PoolAssetId pool-id))
                            (URH_AQP|ActiveDpnfTrackerRows pool-id (UR_AQP|PoolAssetId pool-id)))
            ,"frz-rows" : []
            ,"slp-rows" : []}
        (let
            (
                (legs:object (URC_AQP|PoolLiquidityLegs pool-id))
            )
            {"nat-rows" : (URH_AQP|ActiveDptfTrackerRows pool-id (at "native" legs))
            ,"frz-rows" : (if (= (at "frozen" legs) BAR)
                            []
                            (URH_AQP|ActiveDptfTrackerRows pool-id (at "frozen" legs)))
            ,"slp-rows" : (if (= (at "sleeping" legs) BAR)
                            []
                            (URH_AQP|ActiveDpofTrackerRows pool-id (at "sleeping" legs)))}
        )
        )
    )
    (defun URHC_AQP|ScoreBackfillCandidates:[string] (pool-id:string score-id:string leg-rows:object)
        (fold
            (lambda (acc:[string] a:string) (if (contains a acc) acc (+ acc [a])))
            (UC_AQP|BackfillUniqueBeneficiaries
                (+ (+ (at "nat-rows" leg-rows) (at "frz-rows" leg-rows)) (at "slp-rows" leg-rows))
            )
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-SCR::URH_SCR|ScoreHolderAccounts pool-id score-id)
            )
        )
    )
    (defun URHC_AQP|ScoreBackfillOutstanding:[object] (pool-id:string score-id:string)
        (if (not (URC_AQP|ScoreBackfillSupported pool-id score-id))
            []
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (leg-rows:object (URH_AQP|ScoreBackfillLegRows pool-id))
                )
                (filter
                    (lambda (row:object) (!= (at "delta" row) 0.0))
                    (map
                        (lambda (b:string)
                            (let
                                (
                                    (target:decimal
                                        (URH_AQP|ScoreTargetBaseForBeneficiary
                                            pool-id score-id b
                                            (at "nat-rows" leg-rows)
                                            (at "frz-rows" leg-rows)
                                            (at "slp-rows" leg-rows)))
                                    (current:decimal
                                        (ref-SCR::UR_U-SCR|UserScoreBaseScore b pool-id score-id))
                                )
                                {"beneficiary-id" : b
                                ,"target"         : target
                                ,"current"        : current
                                ,"delta"          : (- target current)}
                            )
                        )
                        (URHC_AQP|ScoreBackfillCandidates pool-id score-id leg-rows)
                    )
                )
            )
        )
    )
    (defun URHC_AQP|ScoreBackfillNeeded:bool (pool-id:string score-id:string)
        (> (length (URHC_AQP|ScoreBackfillOutstanding pool-id score-id)) 0)
    )
    (defun URC_AQP|PoolHasWeightedStakers:bool (pool-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (> (length
                   (filter
                       (lambda (sid:string) (> (ref-SCR::UR_SCR|ScoreNzsCount sid) 0))
                       (URC_PoolActiveScoreIds pool-id)))
               0)
        )
    )
    (defun URHC_AQP|PoolOrphanedScores:[string] (pool-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (employed:[string] (URC_PoolActiveScoreIds pool-id))
            )
            (filter
                (lambda (sid:string) (not (contains sid employed)))
                (ref-SCR::URH_SCR|PoolScoreIdsWithHolders pool-id)
            )
        )
    )
    (defun URHC_AQP|ScoreDrainOutstanding:[string] (pool-id:string score-id:string)
        (if (contains score-id (URC_PoolActiveScoreIds pool-id))
            []
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-SCR::URH_SCR|ScoreHolderAccounts pool-id score-id)
            )
        )
    )
    (defun URHC_AQP|PoolSweepClear:bool (pool-id:string)
        (and
            (= (length
                   (filter
                       (lambda (sid:string) (URHC_AQP|ScoreBackfillNeeded pool-id sid))
                       (URC_PoolActiveScoreIds pool-id)))
               0)
            (= (length (URHC_AQP|PoolOrphanedScores pool-id)) 0)
        )
    )
    (defun URH_AQP|DptfStakesByOwner:[object] (owner-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dptf-id": (at "dptf-id" row),
                 "beneficiary-id": (at "beneficiary-id" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPTFTracker ["pool-id" "dptf-id" "beneficiary-id" "balance"]
                    (where "owner-id" (= owner-id))))
        )
    )
    (defun URH_AQP|DptfStakesByBeneficiary:[object] (beneficiary-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dptf-id": (at "dptf-id" row),
                 "owner-id": (at "owner-id" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPTFTracker ["pool-id" "dptf-id" "owner-id" "balance"]
                    (where "beneficiary-id" (= beneficiary-id))))
        )
    )
    (defun URH_AQP|DpofStakesByOwner:[object] (owner-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dpof-id": (at "dpof-id" row),
                 "beneficiary-id": (at "beneficiary-id" row), "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPOFTracker ["pool-id" "dpof-id" "beneficiary-id" "nonce" "balance"]
                    (where "owner-id" (= owner-id))))
        )
    )
    (defun URH_AQP|DpofStakesByBeneficiary:[object] (beneficiary-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dpof-id": (at "dpof-id" row),
                 "owner-id": (at "owner-id" row), "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPOFTracker ["pool-id" "dpof-id" "owner-id" "nonce" "balance"]
                    (where "beneficiary-id" (= beneficiary-id))))
        )
    )
    (defun URH_AQP|DpsfStakesByOwner:[object] (owner-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dpsf-id": (at "dpsf-id" row),
                 "beneficiary-id": (at "beneficiary-id" row), "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPSFTracker ["pool-id" "dpsf-id" "beneficiary-id" "nonce" "balance"]
                    (where "owner-id" (= owner-id))))
        )
    )
    (defun URH_AQP|DpsfStakesByBeneficiary:[object] (beneficiary-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dpsf-id": (at "dpsf-id" row),
                 "owner-id": (at "owner-id" row), "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPSFTracker ["pool-id" "dpsf-id" "owner-id" "nonce" "balance"]
                    (where "beneficiary-id" (= beneficiary-id))))
        )
    )
    (defun URH_AQP|DpnfStakesByOwner:[object] (owner-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dpnf-id": (at "dpnf-id" row),
                 "beneficiary-id": (at "beneficiary-id" row), "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPNFTracker ["pool-id" "dpnf-id" "beneficiary-id" "nonce" "balance"]
                    (where "owner-id" (= owner-id))))
        )
    )
    (defun URH_AQP|DpnfStakesByBeneficiary:[object] (beneficiary-id:string)
        (map
            (lambda (row:object)
                {"pool-id": (at "pool-id" row), "dpnf-id": (at "dpnf-id" row),
                 "owner-id": (at "owner-id" row), "nonce": (at "nonce" row), "balance": (at "balance" row)}
            )
            (filter (lambda (row:object) (> (at "balance" row) 0.0))
                (select AQP|T|DPNFTracker ["pool-id" "dpnf-id" "owner-id" "nonce" "balance"]
                    (where "beneficiary-id" (= beneficiary-id))))
        )
    )
    (defun URCi_Issue:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_Issue" "issue-pool")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueStoa:decimal ()
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UC_StoaPrice "issue-pool")
        ))
    (defun URCi_AddScore:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_AddScore" "add-score")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_RevokeScore:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_RevokeScore" "revoke-score")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetPoolStake:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_EnablePoolStake" "pool-stake-toggle")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SyncTrueFungibleAnchors:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_SyncTrueFungibleAnchors" "sync-anchors")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_UpdateScoreMultipliers:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|CC_UpdateScoreMultipliers" "setup")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BackfillScoreSlice:object{IgnisCollectorV4.OutputCumulator}
        (beneficiaries:[string] output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (* (dec (length beneficiaries))
                   (r::UC_IgnisPrice "AQP-POOL|CCp_BackfillScoreSlice" "backfill"))
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_BeginScoreRevoke:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|C_BeginScoreRevoke" "setup")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_DrainScoreSlice:object{IgnisCollectorV4.OutputCumulator}
        (accounts:[string] output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (* (dec (length accounts))
                   (r::UC_IgnisPrice "AQP-POOL|Cp_DrainScoreSlice" "backfill"))
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_FinalizeScoreRevoke:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|CC_FinalizeScoreRevoke" "setup")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SyncCollectableAnchors:object{IgnisCollectorV4.OutputCumulator} (output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-POOL|CC_SyncSemiFungibleAnchors" "sync-anchors")
                AQP|SC_NAME (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SyncTrueFungibleAnchorsFull:decimal (beneficiary-id:string dptf-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (n-live:integer (length (ref-ANK::UR_ANK|AnchorsForAsset dptf-id)))
            )
            (fold (+) 0.0
                [ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                                     
                      (ref-IGNIS::UDC_ConstructOutputCumulator
                          (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live)
                          AQP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                                     
                      (ref-IGNIS::UDC_LegCumulator "ank-sync-count-tf" AQP|SC_NAME))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                                     
                      (URCi_SyncTrueFungibleAnchors [beneficiary-id dptf-id]))
                ])
        ))
    (defun URCi_SyncCollectableAnchorsFull:decimal (beneficiary-id:string collectable-id:string)
        (let
            (
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (n-live:integer (length (ref-ANK::UR_ANK|AnchorsForAsset collectable-id)))
            )
            (fold (+) 0.0
                [ (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                                     
                      (ref-IGNIS::UDC_ConstructOutputCumulator
                          (ref-ANK::URC_TrueFungibleStakeAnchorRefreshIgnis n-live)
                          AQP|SC_NAME (ref-IGNIS::URC_IsVirtualGasZero) []))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                                     
                      (ref-IGNIS::UDC_LegCumulator "ank-sync-count-tf" AQP|SC_NAME))
                  (ref-I|OURONET::OI|UC_IfpFromOutputCumulator                                     
                      (URCi_SyncCollectableAnchors [beneficiary-id collectable-id]))
                ])
        ))
    (defun UEV_ScoreDefinitionTargetMatchesPool (score-id:string asset-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (aqpool:string (ref-SCR::UR_SCR|ScoreAqpoolLink score-id))
            )
            (enforce
                (or (= aqpool BAR) (= asset-id (UR_AQP|PoolAssetId aqpool)))
                (format
                    "Score {} is employed by pool {}, which stakes {} -- a definition for {} would score nothing"
                    [score-id aqpool (if (= aqpool BAR) BAR (UR_AQP|PoolAssetId aqpool)) asset-id]
                )
            )
        )
    )
    (defun UEV_IssuePoolClassAndAsset (aqp-class:integer asset-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-DPDC:module{DpdcV4} DPDC)
                (p2:string (take 2 asset-id))
                (is-class-ok:bool (contains aqp-class (enumerate 0 4)))
                (is-native:bool
                    (not
                        (fold (or) false
                            [(= p2 "F|") (= p2 "Z|") (= p2 "H|") (= p2 "V|") (= p2 "R|")]
                        )
                    )
                )
            )
            (enforce
                (fold (and) true
                    [
                        is-class-ok
                        is-native
                        (if (<= aqp-class 2)
                            (enforce-one
                                "Invalid pool issue asset-id for aqp-class"
                                [
                                    (enforce
                                        (fold (and) true
                                            [
                                                (= aqp-class 0)
                                                (contains p2 ["S|" "W|" "P|"])
                                                (= asset-id (ref-SWP::UR_TokenLP (ref-SWP::UR_GetLpSwpair asset-id)))
                                            ]
                                        )
                                        "class 0 asset-id must be native LP nomenclature matching its swap pair"
                                    )
                                    (enforce
                                        (fold (and) true
                                            [
                                                (= aqp-class 1)
                                                (not (contains p2 ["S|" "W|" "P|"]))
                                            ]
                                        )
                                        "class 1 asset-id must be a non-LP DPTF"
                                    )
                                    (enforce
                                        (fold (and) true
                                            [
                                                (= aqp-class 2)
                                                (not
                                                    (fold (or) false
                                                        [
                                                            (= (take 2 (ref-DPOF::UR_Ticker asset-id)) "Z|")
                                                            (= (take 2 (ref-DPOF::UR_Ticker asset-id)) "H|")
                                                        ]
                                                    )
                                                )
                                            ]
                                        )
                                        "class 2 asset-id must not be a sleeping or hibernating DPOF collection"
                                    )
                                ]
                            )
                            true
                        )
                    ]
                )
                "Invalid pool issue aqp-class or asset-id"
            )
            (if (or (= aqp-class 0) (= aqp-class 1))
                (ref-DPTF::UEV_id asset-id)
                (if (= aqp-class 2)
                    (ref-DPOF::UEV_id asset-id)
                    (if (= aqp-class 3)
                        (ref-DPDC::UEV_id asset-id true)
                        (ref-DPDC::UEV_id asset-id false)
                    )
                )
            )
        )
    )
    (defun UEV_AddScorePoolAndScore (pool-id:string score-id:string slot-index:integer)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-SWP:module{SwapperV5} SWP)
                (aqp-class:integer (UR_AQP|PoolAqpClass pool-id))
                (asset-id:string (UR_AQP|PoolAssetId pool-id))
            )
            (enforce
                (fold (and) true
                    [
                        (contains slot-index (enumerate 0 6))
                        (= (URC_PoolScoreSlotValue pool-id slot-index) BAR)
                        (URC_PriorScoreSlotsOccupied pool-id slot-index)
                    ]
                )
                "Invalid or unavailable score slot index for pool"
            )
            (enforce
                (fold (and) true
                    [
                        (= (ref-SCR::UR_SCR|ScoreScoreId score-id) score-id)
                        (= (ref-SCR::UR_SCR|ScoreAqpoolLink score-id) BAR)
                        (= (ref-SCR::UR_SCR|ScoreClass score-id) aqp-class)
                        (not (contains score-id (URC_PoolActiveScoreIds pool-id)))
                    ]
                )
                "Invalid score-id for pool assignment (missing score, class mismatch, aqpool-link set, or duplicate slot)"
            )
            (enforce
                (if (= aqp-class 0)
                    (let
                        (
                            (lp-denom:string (ref-SCR::UR_SCR|ScoreLpDenominator score-id))
                            (swpair:string (ref-SWP::UR_GetLpSwpair asset-id))
                            (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                        )
                        (contains lp-denom pool-tokens)
                    )
                    true
                )
                "Class 0 score lp-denominator must appear in the swap pair for the pool native LP asset-id"
            )
        )
    )
    (defun UEV_RevokeScorePoolAndScore (pool-id:string score-id:string slot-index:integer)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (enforce (!= slot-index -1) "score-id is not assigned to pool")
            (enforce
                (fold (and) true
                    [
                        (contains slot-index (enumerate 0 6))
                        (= (URC_PoolScoreSlotValue pool-id slot-index) score-id)
                        (= (ref-SCR::UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id) 0.0)
                        (= (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id) 0.0)
                        (= (ref-SCR::UR_SCR|ScoreTotalDebScore score-id) 0.0)
                        (= (ref-SCR::UR_SCR|ScoreNzsCount score-id) 0)
                        (= (ref-SCR::UR_SCR|ScoreFvtLink score-id) BAR)
                        (URC_NoEmployedBoostLinkTarget pool-id score-id)
                    ]
                )
                "Invalid score revoke for pool (slot, aqpool-link, zero totals, fvt-link, or boost-link dependents)"
            )
        )
    )
    (defun UEV_AQP|ScoreMxChangeSafe (score-id:string)
        (let
            (
                (safe:bool (URC_AQP|ScoreMxChangeSafe score-id))
            )
            (enforce
                safe
                "A frozen, sleeping or hibernating position exists for this score -- re-rate it first"
            )
        )
    )
    (defun UEV_AQP|ScoreDrainComplete (pool-id:string score-id:string)
        (let
            (
                (remaining:integer (length (URHC_AQP|ScoreDrainOutstanding pool-id score-id)))
            )
            (enforce
                (= remaining 0)
                "Drain is not complete: holders still carry weight for this score"
            )
        )
    )
    (defun UEV_AQP|NoLiveStakeOfAsset (dpsf-id:string)
        (let
            (
                (blocking:[string] (URH_AQP|DpsfStakedPools dpsf-id))
            )
            (enforce
                (= (length blocking) 0)
                (format
                    "{} is staked in {} -- vacate or unstake these pools before changing its share count"
                    [dpsf-id blocking]
                )
            )
        )
    )
    (defun UEV_BeginScoreRevoke (pool-id:string score-id:string slot-index:integer)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (enforce (!= slot-index -1) "score-id is not assigned to pool")
            (enforce
                (fold (and) true
                    [
                        (contains slot-index (enumerate 0 6))
                        (= (URC_PoolScoreSlotValue pool-id slot-index) score-id)
                        (= (ref-SCR::UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (ref-SCR::UR_SCR|ScoreFvtLink score-id) BAR)
                        (URC_NoEmployedBoostLinkTarget pool-id score-id)
                    ]
                )
                "Invalid score revoke-begin for pool (slot, aqpool-link, fvt-link, or boost-link dependents)"
            )
        )
    )
    (defun UEV_StakeBeneficiaryAccount (beneficiary-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists beneficiary-id)
            (ref-DALOS::UEV_EnforceAccountType beneficiary-id false)
        )
    )
    (defun UEV_StakeTrueFungibleDptfLeg (dptf-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (enforce (not (URC_DptfStakeIsReservedLeg dptf-id)) "Reserved DPTF (R|) cannot be staked")
            (ref-DPTF::UEV_id dptf-id)
        )
    )
    (defun UEV_StakeOrtoFungibleDpofLeg (dpof-id:string)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (ref-DPOF::UEV_id dpof-id)
        )
    )
    (defun UEV_StakeCollectableLeg (collectable-id:string son:bool)
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (ref-DPDC::UEV_id collectable-id son)
        )
    )
    (defun UEV_ExecutorIzPoolOwner (executor:string pool-id:string)
        (enforce (= executor (URC_AqpOwnerKonto pool-id))
            (format "Executor {} is not the owner of pool {} (owner is {})"
                [executor pool-id (URC_AqpOwnerKonto pool-id)]))
    )
    (defun UEV_ExecutorIzAqpAssetOwner (executor:string aqp-class:integer asset-id:string)
        (enforce (= executor (URC_AqpOwnerKontoFromClassAndAsset aqp-class asset-id))
            (format "Executor {} is not the owner of the canonical asset {} (owner is {})"
                [executor asset-id (URC_AqpOwnerKontoFromClassAndAsset aqp-class asset-id)]))
    )
    (defun CAP_AqpAssetOwner (aqp-class:integer asset-id:string)
        (let 
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (URC_AqpOwnerKontoFromClassAndAsset aqp-class asset-id))
        )
    )
    (defun CAP_PoolOwner (pool-id:string)
        (let 
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (URC_AqpOwnerKonto pool-id))
        )
    )
    (defun CAP_StakeOwner (owner-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-id)
        )
    )
    (defun WI_Pool:string
        (pool-id:string row:object{AcquisitionSchemasV12.AQP|Schema})
        (require-capability (SECURE))
        (insert AQP|T|Pool pool-id row)
    )
    (defun WU_Pool|StakeEnabled:string
        (pool-id:string enabled:bool)
        (require-capability (SECURE))
        (update AQP|T|Pool pool-id {"stake-enabled": enabled})
    )
    (defun WU_Pool|DelegationFloor:string
        (pool-id:string lock:decimal)
        (require-capability (SECURE))
        (update AQP|T|Pool pool-id {"delegation-floor": lock})
    )
    (defun WU_Pool|SweepInProgress:string
        (pool-id:string flag:bool)
        (require-capability (SECURE))
        (update AQP|T|Pool pool-id {"sweep-in-progress": flag})
    )
    (defun WU_Pool|ScoreSlot:string
        (pool-id:string slot-index:integer score-id:string)
        (require-capability (SECURE))
        (update AQP|T|Pool pool-id (UC_PoolScoreSlotPatch slot-index score-id))
    )
    (defun WU4_Pool|VacateJobState:string
        (pool-id:string vacate-in-progress:bool)
        (require-capability (SECURE))
        (update AQP|T|Pool pool-id
            {"vacate-in-progress"   : vacate-in-progress}
        )
    )
    (defun WU_Pool|Nns:string
        (pool-id:string delta:integer)
        (require-capability (SECURE))
        (let
            (
                (cur:integer (at "nns" (read AQP|T|Pool pool-id ["nns"])))
            )
            (if (= cur -1)
                "nns N/A (amount pool)"
                (update AQP|T|Pool pool-id {"nns" : (+ cur delta)})
            )
        )
    )
    (defun WU_User|Unn:string
        (pool-id:string beneficiary-id:string delta:integer)
        (require-capability (SECURE))
        (if (= (at "nns" (read AQP|T|Pool pool-id ["nns"])) -1)
            "unn N/A (amount pool)"
            (with-default-read AQP|T|UserOccupancy (UCk_UserOccupancy pool-id beneficiary-id)
                {"unn" : 0} {"unn" := cur}
                (write AQP|T|UserOccupancy (UCk_UserOccupancy pool-id beneficiary-id)
                    (UDC_AQP|UserOccupancy (+ cur delta) pool-id beneficiary-id))
            )
        )
    )
    (defun WU_Pool|Occupancy:string
        (pool-id:string beneficiary-id:string delta:integer)
        (require-capability (SECURE))
        (WU_Pool|Nns pool-id delta)
        (WU_User|Unn pool-id beneficiary-id delta)
    )
    (defun WU7_Pool|ScoreSlots:string
        (pool-id:string
            score-primary:string
            score-secondary:string
            score-tertiary:string
            score-quaternary:string
            score-quinary:string
            score-senary:string
            score-septenary:string
        )
        (require-capability (SECURE))
        (update AQP|T|Pool pool-id
            {"score-primary"    : score-primary
            ,"score-secondary"  : score-secondary
            ,"score-tertiary"   : score-tertiary
            ,"score-quaternary" : score-quaternary
            ,"score-quinary"    : score-quinary
            ,"score-senary"     : score-senary
            ,"score-septenary"  : score-septenary}
        )
    )
    (defun WW_DPTFTracker:string
        (pool-id:string dptf-id:string owner-id:string beneficiary-id:string row:object{AcquisitionSchemasV12.AQP|TrueFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPTFTracker (UCk_DPTFTracker pool-id dptf-id owner-id beneficiary-id) row)
    )
    (defun WW_DPOFTracker:string
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer row:object{AcquisitionSchemasV12.AQP|OrtoFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPOFTracker (UCk_DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce) row)
    )
    (defun WW_DPSFTracker:string
        (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer row:object{AcquisitionSchemasV12.AQP|SemiFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPSFTracker (UCk_DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce) row)
    )
    (defun WW_DPNFTracker:string
        (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer row:object{AcquisitionSchemasV12.AQP|NonFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPNFTracker (UCk_DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce) row)
    )
    (defun WW_BenDptfTotal:string
        (beneficiary-id:string dptf-id:string row:object{AcquisitionSchemasV12.AQP|BenDptfTotal})
        (require-capability (SECURE))
        (write AQP|T|BenDptfTotal (UCk_BenDptfTotal beneficiary-id dptf-id) row)
    )
    (defun WU_BenDptfTotal|LastAnkSyncCount:string
        (beneficiary-id:string dptf-id:string row:object{AcquisitionSchemasV12.AQP|BenDptfTotal} sync-count:integer)
        (require-capability (SECURE))
        (update AQP|T|BenDptfTotal (UCk_BenDptfTotal beneficiary-id dptf-id)
            {"last-ank-sync-count": sync-count}
        )
    )
    (defun WW_BenDpsfNonceTotal:string
        (beneficiary-id:string dpsf-id:string nonce:integer row:object{AcquisitionSchemasV12.AQP|BenDpsfNonceTotal})
        (require-capability (SECURE))
        (write AQP|T|BenDpsfNonceTotal (UCk_BenDpsfNonceTotal beneficiary-id dpsf-id nonce) row)
    )
    (defun WW_BenDpnfNonceTotal:string
        (beneficiary-id:string dpnf-id:string nonce:integer row:object{AcquisitionSchemasV12.AQP|BenDpnfNonceTotal})
        (require-capability (SECURE))
        (write AQP|T|BenDpnfNonceTotal (UCk_BenDpnfNonceTotal beneficiary-id dpnf-id nonce) row)
    )
    (defun WW_BenDpsfAnkMeta:string
        (beneficiary-id:string dpsf-id:string row:object{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta})
        (require-capability (SECURE))
        (write AQP|T|BenDpsfAnkMeta (UCk_BenDpsfAnkMeta beneficiary-id dpsf-id) row)
    )
    (defun WU_BenDpsfAnkMeta|LastAnkSyncCount:string
        (beneficiary-id:string dpsf-id:string row:object{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta} sync-count:integer)
        (require-capability (SECURE))
        (write AQP|T|BenDpsfAnkMeta (UCk_BenDpsfAnkMeta beneficiary-id dpsf-id)
            (UDC_AQP|BenDpsfAnkMeta sync-count (at "active-nonce-count" row) beneficiary-id dpsf-id)
        )
    )
    (defun WW_BenDpnfAnkMeta:string
        (beneficiary-id:string dpnf-id:string row:object{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta})
        (require-capability (SECURE))
        (write AQP|T|BenDpnfAnkMeta (UCk_BenDpnfAnkMeta beneficiary-id dpnf-id) row)
    )
    (defun WU_BenDpnfAnkMeta|LastAnkSyncCount:string
        (beneficiary-id:string dpnf-id:string row:object{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta} sync-count:integer)
        (require-capability (SECURE))
        (write AQP|T|BenDpnfAnkMeta (UCk_BenDpnfAnkMeta beneficiary-id dpnf-id)
            (UDC_AQP|BenDpnfAnkMeta sync-count (at "active-nonce-count" row) beneficiary-id dpnf-id)
        )
    )
    (defun XI_IssuePool:string
        (pool-id:string aqp-class:integer asset-id:string)
        (WI_Pool pool-id (UDC_AQP|Schema aqp-class asset-id pool-id))
        pool-id
    )
    (defun XI_AddScoreToPool:string
        (pool-id:string score-id:string slot-index:integer)
        (WU_Pool|ScoreSlot pool-id slot-index score-id)
        score-id
    )
    (defun XI_RevokeScoreFromPool:string
        (pool-id:string slot-index:integer)
        (let
            (
                (ref-U|LST:module{StringProcessorV2} U|LST)
                (lst:[string]
                    [
                        (UR_AQP|PoolScorePrimary pool-id)
                        (UR_AQP|PoolScoreSecondary pool-id)
                        (UR_AQP|PoolScoreTertiary pool-id)
                        (UR_AQP|PoolScoreQuaternary pool-id)
                        (UR_AQP|PoolScoreQuinary pool-id)
                        (UR_AQP|PoolScoreSenary pool-id)
                        (UR_AQP|PoolScoreSeptenary pool-id)
                    ]
                )
                (lst-v1:[string] (ref-U|LST::UC_RemoveItemAt lst slot-index))
                (lst-v2:[string] (ref-U|LST::UC_AppL lst-v1 BAR))
            )
            (WU7_Pool|ScoreSlots pool-id
                (at 0 lst-v2)
                (at 1 lst-v2)
                (at 2 lst-v2)
                (at 3 lst-v2)
                (at 4 lst-v2)
                (at 5 lst-v2)
                (at 6 lst-v2)
            )
        )
    )
    (defun XI_1|WriteCollectableTrackerSlot:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonce:integer
            amount:integer
            direction:bool
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (delta:decimal (if direction (dec amount) (- (dec amount))))
            )
            (if son
                (let
                    (
                        (bal:decimal (UR_AQP|DPSFTrackerBalance pool-id collectable-id owner-id beneficiary-id nonce))
                        (new-bal:decimal (+ bal delta))
                    )
                    (WW_DPSFTracker pool-id collectable-id owner-id beneficiary-id nonce
                        (UDC_AQP|SemiFungibleTracker new-bal pool-id collectable-id owner-id beneficiary-id nonce)
                    )
                    (if (and (= bal 0.0) (> new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id 1)
                        (if (and (> bal 0.0) (= new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id -1) "no nns transition"))
                )
                (let
                    (
                        (bal:decimal (UR_AQP|DPNFTrackerBalance pool-id collectable-id owner-id beneficiary-id nonce))
                        (new-bal:decimal (+ bal delta))
                    )
                    (WW_DPNFTracker pool-id collectable-id owner-id beneficiary-id nonce
                        (UDC_AQP|NonFungibleTracker new-bal pool-id collectable-id owner-id beneficiary-id nonce)
                    )
                    (if (and (= bal 0.0) (> new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id 1)
                        (if (and (> bal 0.0) (= new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id -1) "no nns transition"))
                )
            )
            (ref-IGNIS::UDC_LegCumulator "tracker-write-collectable" AQP|SC_NAME)
        )
    )
    (defun XI_1|BumpBenCollectableNonceTotalSlot:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string collectable-id:string son:bool nonce:integer amount:integer direction:bool)
        (if son
            (XI_2|BumpBenDpsfNonceTotal beneficiary-id collectable-id nonce amount direction)
            (XI_2|BumpBenDpnfNonceTotal beneficiary-id collectable-id nonce amount direction)
        )
    )
    (defun XI_2|BumpBenDpsfNonceTotal:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dpsf-id:string nonce:integer amount:integer direction:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (amt:integer (UR_AQP|BenDpsfNonceAmount beneficiary-id dpsf-id nonce))
                (delta:integer (if direction amount (- amount)))
                (new-amt:integer (+ amt delta))
                (meta:object{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta} (UR_AQP|BenDpsfAnkMeta beneficiary-id dpsf-id))
                (sc:integer (at "last-ank-sync-count" meta))
                (anc:integer (at "active-nonce-count" meta))
                (new-anc:integer
                    (if (and (= amt 0) (> new-amt 0))
                        (+ anc 1)
                        (if (and (> amt 0) (= new-amt 0))
                            (- anc 1)
                            anc
                        )
                    )
                )
            )
            (WW_BenDpsfNonceTotal beneficiary-id dpsf-id nonce
                (UDC_AQP|BenDpsfNonceTotal new-amt beneficiary-id dpsf-id nonce)
            )
            (if (!= new-anc anc)
                (WW_BenDpsfAnkMeta beneficiary-id dpsf-id
                    (UDC_AQP|BenDpsfAnkMeta sc new-anc beneficiary-id dpsf-id)
                )
                true
            )
            (ref-IGNIS::UDC_LegCumulator "ben-nonce-total-sf" AQP|SC_NAME)
        )
    )
    (defun XI_2|BumpBenDpnfNonceTotal:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dpnf-id:string nonce:integer amount:integer direction:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (amt:integer (UR_AQP|BenDpnfNonceAmount beneficiary-id dpnf-id nonce))
                (delta:integer (if direction amount (- amount)))
                (new-amt:integer (+ amt delta))
                (meta:object{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta} (UR_AQP|BenDpnfAnkMeta beneficiary-id dpnf-id))
                (sc:integer (at "last-ank-sync-count" meta))
                (anc:integer (at "active-nonce-count" meta))
                (new-anc:integer
                    (if (and (= amt 0) (> new-amt 0))
                        (+ anc 1)
                        (if (and (> amt 0) (= new-amt 0))
                            (- anc 1)
                            anc
                        )
                    )
                )
            )
            (WW_BenDpnfNonceTotal beneficiary-id dpnf-id nonce
                (UDC_AQP|BenDpnfNonceTotal new-amt beneficiary-id dpnf-id nonce)
            )
            (if (!= new-anc anc)
                (WW_BenDpnfAnkMeta beneficiary-id dpnf-id
                    (UDC_AQP|BenDpnfAnkMeta sc new-anc beneficiary-id dpnf-id)
                )
                true
            )
            (ref-IGNIS::UDC_LegCumulator "ben-nonce-total-nf" AQP|SC_NAME)
        )
    )
    (defun XI_1|WriteDptfTrackerSlot:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (bal:decimal (UR_AQP|DPTFTrackerBalance pool-id dptf-id owner-id beneficiary-id))
                (delta:decimal (if direction amount (- amount)))
                (new-bal:decimal (+ bal delta))
            )
            (WW_DPTFTracker pool-id dptf-id owner-id beneficiary-id
                (UDC_AQP|TrueFungibleTracker new-bal pool-id dptf-id owner-id beneficiary-id)
            )
            (if (and (= bal 0.0) (> new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id 1)
                (if (and (> bal 0.0) (= new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id -1) "no nns transition"))
            (ref-IGNIS::UDC_LegCumulator "tracker-write-tf" AQP|SC_NAME)
        )
    )
    (defun XI_1|ZeroDptfTrackerSlot:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (bal:decimal (UR_AQP|DPTFTrackerBalance pool-id dptf-id owner-id beneficiary-id))
            )
            (WW_DPTFTracker pool-id dptf-id owner-id beneficiary-id
                (UDC_AQP|TrueFungibleTracker 0.0 pool-id dptf-id owner-id beneficiary-id)
            )
            (if (> bal 0.0) (WU_Pool|Occupancy pool-id beneficiary-id -1) "no nns transition")
            (ref-IGNIS::UDC_LegCumulator "tracker-zero-tf" AQP|SC_NAME)
        )
    )
    (defun XI_1|BumpBenDptfTotalSlot:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (tb:decimal (UR_AQP|BenDptfTotalBalance beneficiary-id dptf-id))
                (sc:integer (UR_AQP|BenDptfLastAnkSyncCount beneficiary-id dptf-id))
                (delta:decimal (if direction amount (- amount)))
                (new-total:decimal (+ tb delta))
            )
            (WW_BenDptfTotal beneficiary-id dptf-id
                (UDC_AQP|BenDptfTotal new-total sc beneficiary-id dptf-id)
            )
            (ref-IGNIS::UDC_LegCumulator "ben-total-tf" AQP|SC_NAME)
        )
    )
    (defun XI_1|WriteDpofTrackerSlot:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            dpof-id:string
            nonce:integer
            amount:decimal
            direction:bool
        )
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (bal:decimal (UR_AQP|DPOFTrackerBalance pool-id dpof-id owner-id beneficiary-id nonce))
                (delta:decimal (if direction amount (- amount)))
                (new-bal:decimal (+ bal delta))
            )
            (WW_DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce
                (UDC_AQP|OrtoFungibleTracker new-bal pool-id dpof-id owner-id beneficiary-id nonce)
            )
            (if (and (= bal 0.0) (> new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id 1)
                (if (and (> bal 0.0) (= new-bal 0.0)) (WU_Pool|Occupancy pool-id beneficiary-id -1) "no nns transition"))
            (ref-IGNIS::UDC_LegCumulator "tracker-write-of" AQP|SC_NAME)
        )
    )
    (defun XE_SetVacateJobState:string
        (pool-id:string vacate-in-progress:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (WU4_Pool|VacateJobState pool-id vacate-in-progress)
        )
        pool-id
    )
    (defun XE_SetSweepInProgress:string
        (pool-id:string flag:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (WU_Pool|SweepInProgress pool-id flag)
        )
        pool-id
    )
    (defun XE_TrueFungibleTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (P|UEV_IMC)
        (with-capability (AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY pool-id owner-id beneficiary-id dptf-id amount direction)
            (let
                (
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (vault:string AQP|SC_NAME)
                )
                (if direction
                    (ref-TFT::C_Transfer patron owner-id vault dptf-id amount true)
                    (ref-TFT::C_Transfer patron vault owner-id dptf-id amount true)
                )
            )
        )
    )
    (defun XE_TrueFungiblePoolTracker:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|WriteDptfTrackerSlot pool-id owner-id beneficiary-id dptf-id amount direction)
        )
    )
    (defun XE_ZeroDptfTrackerSlot:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|ZeroDptfTrackerSlot pool-id owner-id beneficiary-id dptf-id)
        )
    )
    (defun XE_TrueFungibleBeneficiaryRollup:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (XI_1|BumpBenDptfTotalSlot pool-id owner-id beneficiary-id dptf-id amount direction)
        )
    )
    (defun XE_OrtoFungibleTransfer:object{IgnisCollectorV4.OutputCumulator}
        (patron:string 
            pool-id:string
            owner-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (P|UEV_IMC)
        (with-capability (AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY pool-id owner-id beneficiary-id dpof-id nonces nonce-amounts direction)
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (vault:string AQP|SC_NAME)
                    (sender:string (if direction owner-id vault))
                    (receiver:string (if direction vault owner-id))
                )
                (ref-DPOF::C_Transfer patron sender receiver dpof-id nonces true)
            )
        )
    )
    (defun XE_OrtoFungiblePoolTracker:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            owner-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (l:integer (length nonces))
                    (slot-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (XI_1|WriteDpofTrackerSlot
                                    pool-id owner-id beneficiary-id dpof-id (at idx nonces) (at idx nonce-amounts) direction
                                )
                            )
                            (enumerate 0 (- l 1))
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators slot-ocs [])
            )
        )
    )
    (defun XE_CollectableTransfer:object{IgnisCollectorV4.OutputCumulator}
        (
            patron:string
            pool-id:string
            owner-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (P|UEV_IMC)
        (with-capability
            (AQP|XE>COLLECTABLE-POOL-CUSTODY
                pool-id owner-id beneficiary-id collectable-id son nonces nonce-amounts direction
            )
            (let
                (
                    (ref-DPDC-T:module{DpdcTransferV3} DPDC-T)
                    (vault:string AQP|SC_NAME)
                    (sender:string (if direction owner-id vault))
                    (receiver:string (if direction vault owner-id))
                )
                (ref-DPDC-T::C_Transfer patron sender receiver [collectable-id] [son] [nonces] [nonce-amounts] true)
            )
        )
    )
    (defun XE_CollectablePoolTracker:object{IgnisCollectorV4.OutputCumulator}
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
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (l:integer (length nonces))
                    (slot-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (XI_1|WriteCollectableTrackerSlot
                                    pool-id owner-id beneficiary-id collectable-id son (at idx nonces) (at idx nonce-amounts) direction
                                )
                            )
                            (enumerate 0 (- l 1))
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators slot-ocs [])
            )
        )
    )
    (defun UEV_DelegationFloorOk
        (pool-id:string owner-id:string collectable-id:string nonces:[integer] nonce-amounts:[integer])
        (let ((lock:decimal (UR_AQP|PoolDelegationFloor pool-id)))
            (if (or (= lock 0.0) (!= owner-id (UR_AQP|PoolDelegationOperator pool-id)))
                true
                (let*
                    (
                        (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                        (scores:[string] (URC_PoolActiveScoreIds pool-id))
                        (current:decimal
                            (fold (+) 0.0
                                (map (lambda (sid:string)
                                        (ref-SCR::UR_U-SCR|UserScoreBaseScore owner-id pool-id sid))
                                     scores)))
                        (delta:decimal
                            (fold (+) 0.0
                                (map (lambda (sid:string)
                                        (ref-SCR::URC_SignedBaseDeltaForDpsfStake
                                            sid collectable-id nonces nonce-amounts false))
                                     scores)))
                        (post:decimal (+ current delta))
                    )
                    (enforce (>= post lock)
                        (format
                            "Agency collateral is locked: this withdrawal leaves {} of the {} the operator must keep staked while the agency is open. Close the agency first."
                            [post lock]))
                )
            )
        )
    )
    (defun XE_IssueDelegationPool:string
        (operator:string pool-id:string asset-id:string aqp-class:integer fvt-id:string lock:decimal)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (WI_Pool pool-id
                (UDC_AQP|DelegationSchema aqp-class asset-id pool-id fvt-id operator lock))
            pool-id
        )
    )
    (defun XE_SetDelegationFloor:string (pool-id:string lock:decimal)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (WU_Pool|DelegationFloor pool-id lock)
            pool-id
        )
    )
    (defun XE_ClearDelegationFloor:string (pool-id:string)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (WU_Pool|DelegationFloor pool-id 0.0)
            pool-id
        )
    )
    (defun XE_CollectableBeneficiaryRollup:object{IgnisCollectorV4.OutputCumulator}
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
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (l:integer (length nonces))
                    (slot-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                        (map
                            (lambda (idx:integer)
                                (XI_1|BumpBenCollectableNonceTotalSlot
                                    beneficiary-id collectable-id son (at idx nonces) (at idx nonce-amounts) direction
                                )
                            )
                            (enumerate 0 (- l 1))
                        )
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators slot-ocs [])
            )
        )
    )
    (defun XB_SetPoolStakeEnabled:string
        (pool-id:string enabled:bool)
        (P|UEV_IMC)
        (with-capability (P|SECURE-CALLER)
            (WU_Pool|StakeEnabled pool-id enabled)
        )
        pool-id
    )
    (defun XB_SetBenDptfAnkSyncCount:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        (P|UEV_IMC)
        (with-capability (AQP|XE>SET-BENEFICIARY-DPTF-ANK-SYNC beneficiary-id dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (row:object{AcquisitionSchemasV12.AQP|BenDptfTotal} (UR_AQP|BenDptfTotal beneficiary-id dptf-id))
                    (live-count:integer (ref-ANK::UR_AA|AnchorsActive dptf-id))
                )
                (WU_BenDptfTotal|LastAnkSyncCount beneficiary-id dptf-id row live-count)
                (ref-IGNIS::UDC_LegCumulator "ank-sync-count-tf" AQP|SC_NAME)
            )
        )
    )
    (defun XB_SetBenCollectableAnkSyncCount:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string collectable-id:string son:bool)
        (P|UEV_IMC)
        (with-capability (AQP|XE>SET-BEN-COLLECTABLE-ANK-SYNC beneficiary-id collectable-id son)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (live-count:integer (ref-ANK::UR_AA|AnchorsActive collectable-id))
                )
                (if son
                    (let
                        (
                            (row:object{AcquisitionSchemasV12.AQP|BenDpsfAnkMeta} (UR_AQP|BenDpsfAnkMeta beneficiary-id collectable-id))
                        )
                        (WU_BenDpsfAnkMeta|LastAnkSyncCount beneficiary-id collectable-id row live-count)
                    )
                    (let
                        (
                            (row:object{AcquisitionSchemasV12.AQP|BenDpnfAnkMeta} (UR_AQP|BenDpnfAnkMeta beneficiary-id collectable-id))
                        )
                        (WU_BenDpnfAnkMeta|LastAnkSyncCount beneficiary-id collectable-id row live-count)
                    )
                )
                (ref-IGNIS::UDC_LegCumulator "ank-sync-count-collectable" AQP|SC_NAME)
            )
        )
    )
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-name:string asset-id:string aqp-class:integer)
        (P|UEV_IMC)
        (with-capability (AQP|C>ISSUE-POOL executor pool-name asset-id aqp-class)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (pool-id:string (ref-U|DALOS::UDC_Makeid pool-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueStoa))
                (XI_IssuePool pool-id aqp-class asset-id)
                (URCi_Issue [pool-id])
            )
        )
    )
    (defun C_AddScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (let 
            (
                (slot-index:integer (URC_FirstFreeScoreSlotIndex pool-id))
            )
            (with-capability (AQP|C>ADD-SCORE executor pool-id score-id slot-index)
                (let
                    (
                        (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (ref-SCR::XE_CreateAqpoolLink score-id pool-id)
                    (XI_AddScoreToPool pool-id score-id slot-index)
                    (if (and (URC_AQP|PoolHasWeightedStakers pool-id)
                             (URC_AQP|ScoreAutoFreezeOnAdd pool-id score-id))
                        (WU_Pool|SweepInProgress pool-id true)
                        "No re-ratable drift: either the pool carries no weight yet, or this score shape has no sweep")
                    (URCi_AddScore [pool-id score-id])
                )
            )
        )
    )
    (defun C_RevokeScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (let
            (
                (slot-index:integer (URC_ScoreSlotIndexForScore pool-id score-id))
            )
            (with-capability (AQP|C>REVOKE-SCORE executor pool-id score-id slot-index)
                (let
                    (
                        (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    )
                    (ref-SCR::XE_RevokeAqpoolLink score-id pool-id)
                    (XI_RevokeScoreFromPool pool-id slot-index)
                    (URCi_RevokeScore [pool-id score-id])
                )
            )
        )
    )
    (defun C_DisablePoolStake:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (AQP|C>DISABLE-POOL-STAKE executor pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (XB_SetPoolStakeEnabled pool-id false)
                (URCi_SetPoolStake [pool-id])
            )
        )
    )
    (defun C_EnablePoolStake:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (AQP|C>ENABLE-POOL-STAKE executor pool-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (XB_SetPoolStakeEnabled pool-id true)
                (URCi_SetPoolStake [pool-id])
            )
        )
    )
    (defun CC_UpdateScoreMultipliers:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string
         mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (P|UEV_IMC)
        (UEV_AQP|ScoreMxChangeSafe score-id)
        (with-capability
            (AQP|C>UPDATE-SCORE-MULTIPLIERS patron executor score-id mx-frozen mx-sleeping mx-hibernated)
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-SCR::XE_SetScoreMultipliers score-id mx-frozen mx-sleeping mx-hibernated)
            )
        )
        (URCi_UpdateScoreMultipliers
            [(format "Score {} multipliers set: frozen {} (flat) / sleeping UP TO {} (ceiling at 300 months) / hibernating {} (flat)"
                [score-id mx-frozen mx-sleeping mx-hibernated])])
    )
    (defun CCp_BackfillScoreSlice:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string score-id:string beneficiaries:[string])
        (P|UEV_IMC)
        (with-capability (AQP|C>BACKFILL-SCORE-SLICE patron pool-id score-id beneficiaries)
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                    (leg-rows:object (URH_AQP|ScoreBackfillLegRows pool-id))
                )
                (map
                    (lambda (b:string)
                        (ref-SCR::XE_ApplyRawBaseDelta b pool-id score-id
                            (-
                                (URH_AQP|ScoreTargetBaseForBeneficiary
                                    pool-id score-id b
                                    (at "nat-rows" leg-rows)
                                    (at "frz-rows" leg-rows)
                                    (at "slp-rows" leg-rows))
                                (ref-SCR::UR_U-SCR|UserScoreBaseScore b pool-id score-id)
                            )
                        )
                    )
                    beneficiaries
                )
            )
        )
        (URCi_BackfillScoreSlice beneficiaries
            [(format "Re-rated {} holder(s) of score {} in pool {}"
                [(length beneficiaries) score-id pool-id])])
    )
    (defun C_BeginScoreRevoke:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (let
            (
                (slot-index:integer (URC_ScoreSlotIndexForScore pool-id score-id))
            )
            (with-capability (AQP|C>BEGIN-SCORE-REVOKE patron executor pool-id score-id slot-index)
                (do
                    (XI_RevokeScoreFromPool pool-id slot-index)
                    (WU_Pool|SweepInProgress pool-id true)
                    (URCi_BeginScoreRevoke
                        [(format "Score {} unslotted from pool {}: pool frozen. Drain its holders, finalize, then clear."
                            [score-id pool-id])])
                )
            )
        )
    )
    (defun Cp_DrainScoreSlice:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string score-id:string accounts:[string])
        (P|UEV_IMC)
        (with-capability (AQP|C>DRAIN-SCORE-SLICE patron pool-id score-id accounts)
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (map
                    (lambda (a:string) (ref-SCR::XE_DrainBase a pool-id score-id))
                    accounts
                )
            )
        )
        (URCi_DrainScoreSlice accounts
            [(format "Retired {} holder(s) of score {} in pool {}" [(length accounts) score-id pool-id])])
    )
    (defun CC_FinalizeScoreRevoke:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (UEV_AQP|ScoreDrainComplete pool-id score-id)
        (with-capability (AQP|C>FINALIZE-SCORE-REVOKE patron executor pool-id score-id)
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                )
                (ref-SCR::XE_RevokeAqpoolLink score-id pool-id)
            )
        )
        (URCi_FinalizeScoreRevoke
            [(format "Score {} fully retired from pool {}: link cut. Pool stays frozen until CC_ClearPoolSweep."
                [score-id pool-id])])
    )
    (defun C_SyncTrueFungibleAnchors:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executee:string dptf-id:string)
        (P|UEV_IMC)
        (with-capability (AQP|C>SYNC-TF-ANCHORS patron executee dptf-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (total:decimal (UR_AQP|BenDptfTotalBalance executee dptf-id))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                    (ico-ank:object{IgnisCollectorV4.OutputCumulator}
                        (ref-ANK::XE_UpdateTrueFungibleUserAnchorValues executee dptf-id total)
                    )
                    (ico-meta:object{IgnisCollectorV4.OutputCumulator}
                        (XB_SetBenDptfAnkSyncCount executee dptf-id)
                    )
                    (ico-gas:object{IgnisCollectorV4.OutputCumulator}
                        (URCi_SyncTrueFungibleAnchors [executee dptf-id])
                    )
                )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico-ank ico-meta ico-gas] [])
            )
        )
    )
    (defun CC_SyncCollectableAnchors:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executee:string collectable-id:string son:bool)
        (P|UEV_IMC)
        (let
            (
                (supplies:[object]
                    (if son
                        (URH_AQP|BenDpsfActiveNonceSupplies executee collectable-id)
                        (URH_AQP|BenDpnfActiveNonceSupplies executee collectable-id)
                    )
                )
            )
            (with-capability (AQP|C>SYNC-COLLECTABLE-ANCHORS patron executee collectable-id son)
                (let
                    (
                        (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                        (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                        (nonces:[integer] (map (at "nonce") supplies))
                        (nonce-amounts:[integer] (map (at "amount") supplies))
                        (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                        (ico-ank:object{IgnisCollectorV4.OutputCumulator}
                            (if son
                                (ref-ANK::XE_ResyncSemiFungibleUserAnchorValues
                                    executee collectable-id nonces nonce-amounts
                                )
                                (ref-ANK::XE_ResyncNonFungibleUserAnchorValues
                                    executee collectable-id nonces
                                )
                            )
                        )
                        (ico-meta:object{IgnisCollectorV4.OutputCumulator}
                            (XB_SetBenCollectableAnkSyncCount executee collectable-id son)
                        )
                        (ico-gas:object{IgnisCollectorV4.OutputCumulator}
                            (URCi_SyncCollectableAnchors [executee collectable-id])
                        )
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators [ico-ank ico-meta ico-gas] [])
                )
            )
        )
    )
)


;; --- tables for 03_AQP.pact (13 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table AQP|T|Pool)
;; (create-table AQP|T|DPTFTracker)
;; (create-table AQP|T|DPOFTracker)
;; (create-table AQP|T|DPSFTracker)
;; (create-table AQP|T|DPNFTracker)
;; (create-table AQP|T|BenDptfTotal)
;; (create-table AQP|T|BenDpsfNonceTotal)
;; (create-table AQP|T|BenDpnfNonceTotal)
;; (create-table AQP|T|BenDpsfAnkMeta)
;; (create-table AQP|T|BenDpnfAnkMeta)
;; (create-table AQP|T|UserOccupancy)

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact =============
(interface AcquisitionDominanceV4
    @doc "THE DOMINANCE POINT -- an AQP earning algorithm, tied to the Elite Account, for reward \
        \ lanes of kind DOMINANCE_SPLIT. TOKEN-AGNOSTIC: a lane names a REWARD token, a BELOW \
        \ token and an ABOVE token, and this module decides per user and per epoch how much of \
        \ an accrual is paid BELOW rather than ABOVE, and by how much the pair scales with the \
        \ collector's Elite standing. It is NOT a VESTA mechanic -- VESTA is its first consumer \
        \ (owner ruling, 2026-12-02; see the file header). \
        \ The caller (04_RPS.pact) supplies the lane history and the user's scores; the \
        \ ARITHMETIC here is pure compute on arguments, which is what makes it unit-testable \
        \ corner by corner."
    (defschema DOM|Epoch
        @doc "Key = <FVT-ID> | <DPTF-ID> | <Score-Entity-ID> | <epoch>. The lane's dominance \
            \ history. NO USER IN THE KEY, which is the whole point: the Raw/Condensed split \
            \ costs nothing per staker at inject and is paid for by each user, in their own \
            \ transaction, when they settle. \
            \ THE SCORE ENTITY IS IN THE KEY BECAUSE THE ACCRUAL INDEX IS. URC_FvtTier1IndexRps \
            \ is single-tier for a VAULT or treasury (the lane-global current-rps, shared by \
            \ every member) but PER MEMBER for a FARM (member-deb-rps on FVT|T|RPS|Member, since \
            \ the farm splits each inject across members by STOA weight first). Replaying a \
            \ farm user against a lane-level drps would pay them the whole farm's index. \
            \ So: a vault writes ONE row per inject under CT_DOM_LANE_SCOPE and stays O(1) in \
            \ members; a farm writes one per member, inside the member loop its split already \
            \ runs, so inject gains no asymptotic cost there either. \
            \ <drps> is the index delta THIS inject added and <rps-after> the running index once \
            \ it had. Both are stored, and the redundancy is load-bearing: <drps> is what the \
            \ per-epoch Raw split needs, while <rps-after> is what lets a CAPPED replay stop \
            \ part-way through and still leave last-rps and last-epoch agreeing with each other. \
            \ <g> is the lane-level, ACCOUNT-FREE dominance scalar in force for that inject; a \
            \ user's own threshold is g x m_u, where m_u is their DEB -- the per-account term \
            \ having factored out, which is the whole reason one stored number per inject can \
            \ serve every account. CORRECTED 2026-12-02: m_u USED to be (10-tier)/10 and the \
            \ word here was TIER-FREE. The stored rows did not change meaning when the factor \
            \ did, and that is not luck -- it is what factoring the per-account term out BUYS. \
            \ g = CT_DOM_NO_POINT (-1.0) means no dominance point existed for that inject and \
            \ the whole of that slice is Raw. It is NOT 0.0 -- zero would cap every user at \
            \ nothing and send the lot to Condensed instead. \
            \ <cap> IS THE CEILING ON THE DOMINANCE POINT for that inject, absolute and in the \
            \ same units as <g>: CT_DOM_MAX_SHARE x V, i.e. 800 permille of whatever the FVT \
            \ was worth. It is STORED rather than re-derived because both it and <g> are \
            \ functions of V through a LADDER that lives in code, and a ladder edit must not \
            \ re-price epochs that stakers have not yet settled. Carries CT_DOM_NO_POINT \
            \ whenever <g> does, so the two columns are always readable as a pair. \
            \ BOTH ARE DERIVED AT WRITE TIME, inside XE_WriteEpoch, from the ONE primitive \
            \ RPS passes in -- the FVT value V. See that function for why V and not g crosses \
            \ the module boundary."
        drps:decimal
        rps-after:decimal
        g:decimal
        cap:decimal
        fvt-id:string
        dptf-id:string
        score-entity-id:string
        epoch:integer
    )
    (defschema DOM|Mint
        @doc "Key = <DPTF-ID>, the lane token. ONE ROW PER REWARD TOKEN, aggregated over every \
            \ lane that pays it -- so a reward token has exactly one row however many \
            \ aggregators carry a lane paying it. (Primal VESTA is the first such token; \
            \ nothing in this schema is specific to it.) \
            \ WHY THIS LEDGER EXISTS AT ALL. A DOMINANCE_SPLIT collect BURNS the nominal lane \
            \ amount and MINTS the elite-scaled pair, so the two sides of that transaction are \
            \ DELIBERATELY UNEQUAL and the difference IS the expansion the elite multiplier \
            \ bought. Nothing else in the system can see it: the burn and the two mints are \
            \ DPTF supply movements on three different tokens, and no supply figure anywhere \
            \ separates `minted because it was earned` from `minted because the collector \
            \ holds elite AURYN`. Without this row the expansion is unobservable in arrears. \
            \ <base-paid> is what the lane actually funded; <bonus-minted> is what the \
            \ multiplier added. bonus/base over a known number of epochs IS the expansion \
            \ coefficient. <below-minted> + <above-minted> = base-paid + bonus-minted by \
            \ construction, which is what makes the row self-checking."
        base-paid:decimal
        bonus-minted:decimal
        below-minted:decimal
        above-minted:decimal
        dptf-id:string
    )
    (defun P|UEV_IMC ())
    (defun UCk_Epoch:string (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun UC_DominanceDebFactor:decimal (deb:decimal))
    (defun UC_EliteMultiplier:decimal (elite-auryn:decimal))
    (defun UCv_DominanceBaseThreshold:decimal (fvt-value:decimal))
    (defun UCv_SleepingMultiplier:decimal (years:integer))
    (defun UC_MaxSleepYears:integer (elite-major:integer elite-minor:integer))
    (defun UCv_FrozenMultiplier:decimal (elite-major:integer elite-minor:integer))
    (defun UC_DominanceScalar:decimal (fvt-value:decimal threshold-floor:decimal))
    (defun UC_DominanceCap:decimal (fvt-value:decimal threshold-floor:decimal))
    (defun UC_EpochRowCap:decimal (row:object))
    (defun UC_BelowFromEpochs:decimal
        (drps-list:[decimal] g-list:[decimal] cap-list:[decimal] figure:decimal
         deb-score:decimal dom-factor:decimal precision:integer))
    (defun UR_Epoch:object{DOM|Epoch} (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun UR_EpochRpsAfter:decimal (fvt-id:string dptf-id:string score-entity-id:string epoch:integer))
    (defun URC_EpochWindow:[object{DOM|Epoch}] (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer))
    (defun UR_Mint:object{DOM|Mint} (dptf-id:string))
    (defun UR_MintBasePaid:decimal (dptf-id:string))
    (defun UR_MintBonusMinted:decimal (dptf-id:string))
    (defun UR_MintBelowMinted:decimal (dptf-id:string))
    (defun UR_MintAboveMinted:decimal (dptf-id:string))
    (defun URC_EliteBearer:string (user-id:string))
    (defun URC_UserDominanceFactor:decimal (user-id:string))
    (defun URC_UserEliteMultiplier:decimal (user-id:string))
    (defun URC_TripletUserBaseSum:decimal (user-id:string triplet-id:string))
    (defun URC_ScoreBoostedTotal:decimal (score-id:string))
    (defun URC_UserScoreBoostedTotal:decimal (user-id:string pool-id:string score-id:string))
    (defun URC_TripletUserBoostedSum:decimal (user-id:string triplet-id:string))
    (defun URC_SumMemberBaseScores:decimal (score-entity-ids:[string] score-entity-types:[integer]))
    (defun URC_SumMemberBoostedScores:decimal (score-entity-ids:[string] score-entity-types:[integer]))
    (defun URC_ScoreEntityUserBaseWeight:decimal (user-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_ScoreEntityUserBoostedWeight:decimal (user-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_MintExpansion:decimal (dptf-id:string))
    (defun URC_BelowShare:decimal
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer
         figure:decimal deb-score:decimal dom-factor:decimal precision:integer))
    (defun XE_WriteEpoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal fvt-value:decimal))
    (defun XE_BumpMint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal))
)
(module AQP-DOM GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionDominanceV4)
    (defconst GOV|MD_DOM (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV () (compose-capability (GOV|DOM_ADMIN)))
    (defcap GOV|DOM_ADMIN () (enforce-guard GOV|MD_DOM))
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
    (defcap P|DOM|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|DOM|CALLER))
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
        (with-capability (GOV|DOM_ADMIN)
            (write P|T policy-name {"policy" : policy-guard})
        )
    )
    (defun P|A_RemoveIMP (policy-guard:guard)
        (with-capability (GOV|DOM_ADMIN)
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
                        {"m-policies" : (ref-U|LST::UC_RemoveItem mp policy-guard)})
                )
            )
        )
    )
    (defun P|A_SetIMP (policy-guards:[guard])
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (enforce (contains dg policy-guards) "The module's own SECURE seed must be present")
                (write P|MT P|I {"m-policies" : (distinct policy-guards)})
            )
        )
    )
    (defun P|A_Define ()
        true
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|DOM_ADMIN)
            (let
                (
                    (dg:guard (create-capability-guard (SECURE)))
                )
                (with-default-read P|MT P|I
                    {"m-policies" : [dg]}
                    {"m-policies" := mp}
                    (write P|MT P|I
                        {"m-policies" :
                            (if (contains policy-guard mp) mp (+ mp [policy-guard]))})
                )
            )
        )
    )
    (defconst CT_DOM_NO_POINT:decimal                   -1.0)
    (defconst CT_DOM_MIN_VALUE:decimal                  1.000001)
    (defconst CT_DOM_LANE_SCOPE:string                  "|")
    (defconst CT_SCORE_ENTITY_TRIPLET:integer           3)
    (defconst CT_DOM_PREC:integer                       6)
    (defconst CT_DOM_DEB_MAX:decimal                    4.71)
    (defconst CT_DOM_EA_UNIT:decimal                    10000.0)
    (defconst CT_DOM_EA_STEP:decimal                    0.5)
    (defconst CT_DOM_MAX_SHARE:decimal                  0.8)
    (defconst BAR                                       (CT_Bar))
    (deftable DOM|T|Epoch:{AcquisitionDominanceV4.DOM|Epoch})
    (deftable DOM|T|Mint:{AcquisitionDominanceV4.DOM|Mint})
    (defcap SECURE ()
        true
    )
    (defcap DOM|XE>WRITE-EPOCH (fvt-id:string dptf-id:string epoch:integer)
        (compose-capability (SECURE))
    )
    (defcap DOM|XE>BUMP-MINT (dptf-id:string base-paid:decimal bonus-minted:decimal)
        (compose-capability (SECURE))
    )
    (defun CT_Bar ()
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun UCk_Epoch:string (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        (format "{}|{}|{}|{}" [fvt-id dptf-id score-entity-id epoch])
    )
    (defconst CT_SLEEP_LADDER:[decimal]
      [
        1.011978141345759135 1.014295364792125460 1.016998767191242713 1.020139838554226335 1.023774474086979700
        1.027962901166763723 1.032769507307145986 1.038262555355394414 1.044513772832331983 1.051597803520000000
        1.059591511176747839 1.068573127647901101 1.078621240660116510 1.089813620234168835 1.102225886894275830
        1.115930029634318566 1.130992786834976924 1.147473908893094111 1.165424327078090392 1.184884258895036416
        1.205881285811331695 1.228428444376559071 1.252522376304065382 1.278141586755764345 1.305244862652117320
      ]
      "Sleeping multiplier by whole years 1..25, index n-1.")
    (defun UCv_SleepingMultiplier:decimal (years:integer)
        (enforce (and (>= years 1) (<= years 25))
            "Sleeping term must be a whole number of years in 1..25")
        (at (- years 1) CT_SLEEP_LADDER)
    )
    (defun UC_MaxSleepYears:integer (elite-major:integer elite-minor:integer)
        (let
            (
                (v:integer (+ (* 5 (- elite-major 2)) (if (> elite-minor 3) (- elite-minor 3) 0)))
            )
            (if (< v 0) 0 (if (> v 25) 25 v))
        )
    )
    (defun UCv_FrozenMultiplier:decimal (elite-major:integer elite-minor:integer)
        (enforce (>= elite-major 3) "Frozen VESTA requires Elite tier 3 or above")
        (+ 1.0
            (/ (+ 40.0 (+ (* 2.5 (dec (- elite-minor 1))) (* 17.5 (dec (- elite-major 3))))) 100.0))
    )
    (defun UC_DominanceDebFactor:decimal (deb:decimal)
        (if (< deb 1.0)
            1.0
            (if (> deb CT_DOM_DEB_MAX) CT_DOM_DEB_MAX (floor deb CT_DOM_PREC))
        )
    )
    (defun UC_EliteMultiplier:decimal (elite-auryn:decimal)
        (if (<= elite-auryn 0.0)
            1.0
            (floor
                (+ 1.0
                    (* CT_DOM_EA_STEP
                        (log 2.0 (+ 1.0 (/ (floor elite-auryn 0) CT_DOM_EA_UNIT)))))
                CT_DOM_PREC)
        )
    )
    (defun UCv_DominanceBaseThreshold:decimal (fvt-value:decimal)
        (enforce (>= fvt-value CT_DOM_MIN_VALUE)
            "AQP-DOM: Dominance threshold undefined at or below unit FVT value")
        (let*
            (
                (sf:decimal (+ 1.0 (/ (/ fvt-value 1000.0) 1000.0)))
                (sl:decimal (+ 2.0 (/ 5.0 sf)))
                (sn:decimal (+ 25.0 (/ 75.0 sf)))
            )
            (floor (/ sn (log sl fvt-value)) CT_DOM_PREC)
        )
    )
    (defun UC_DominanceScalar:decimal (fvt-value:decimal threshold-floor:decimal)
        (if (or (< fvt-value threshold-floor) (< fvt-value CT_DOM_MIN_VALUE))
            CT_DOM_NO_POINT
            (floor
                (* (/ (UCv_DominanceBaseThreshold fvt-value) 100.0) fvt-value)
                CT_DOM_PREC)
        )
    )
    (defun UC_DominanceCap:decimal (fvt-value:decimal threshold-floor:decimal)
        (if (or (< fvt-value threshold-floor) (< fvt-value CT_DOM_MIN_VALUE))
            CT_DOM_NO_POINT
            (floor (* CT_DOM_MAX_SHARE fvt-value) CT_DOM_PREC)
        )
    )
    (defun UC_EpochRowCap:decimal (row:object)
        (if (contains "cap" row) (at "cap" row) CT_DOM_NO_POINT)
    )
    (defun UC_BelowFromEpochs:decimal
        (drps-list:[decimal] g-list:[decimal] cap-list:[decimal] figure:decimal
         deb-score:decimal dom-factor:decimal precision:integer)
        (let
            (
                (point-list:[decimal]
                    (zip
                        (lambda (g:decimal cap:decimal)
                            (if (< g 0.0)
                                CT_DOM_NO_POINT
                                (let ((u:decimal (* g dom-factor)))
                                    (if (and (>= cap 0.0) (> u cap)) cap u))))
                        g-list cap-list))
            )
            (floor
                (* deb-score
                    (fold (+) 0.0
                        (zip
                            (lambda (d:decimal point:decimal)
                                (* d
                                    (if (< point 0.0)
                                        1.0
                                        (if (<= figure 0.0)
                                            0.0
                                            (if (>= point figure) 1.0 (/ point figure))))))
                            drps-list point-list)))
                precision)
        )
    )
    (defun UDC_DOM|Epoch:object{AcquisitionDominanceV4.DOM|Epoch}
        (
            drps:decimal
            rps-after:decimal
            g:decimal
            cap:decimal
            fvt-id:string
            dptf-id:string
            score-entity-id:string
            epoch:integer
        )
        {"drps"             : drps
        ,"rps-after"        : rps-after
        ,"g"                : g
        ,"cap"              : cap
        ,"fvt-id"           : fvt-id
        ,"dptf-id"          : dptf-id
        ,"score-entity-id"  : score-entity-id
        ,"epoch"            : epoch}
    )
    (defun UDC_DOM|Mint:object{AcquisitionDominanceV4.DOM|Mint}
        (
            base-paid:decimal
            bonus-minted:decimal
            below-minted:decimal
            above-minted:decimal
            dptf-id:string
        )
        {"base-paid"        : base-paid
        ,"bonus-minted"     : bonus-minted
        ,"below-minted"     : below-minted
        ,"above-minted"     : above-minted
        ,"dptf-id"          : dptf-id}
    )
    (defun UR_Epoch:object{AcquisitionDominanceV4.DOM|Epoch}
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        (let
            (
                (row:object
                    (try {} (read DOM|T|Epoch (UCk_Epoch fvt-id dptf-id score-entity-id epoch))))
            )
            (if (not (contains "drps" row))
                (UDC_DOM|Epoch 0.0 0.0 CT_DOM_NO_POINT CT_DOM_NO_POINT
                    fvt-id dptf-id score-entity-id epoch)
                (UDC_DOM|Epoch (at "drps" row) (at "rps-after" row) (at "g" row)
                    (UC_EpochRowCap row)
                    fvt-id dptf-id score-entity-id epoch)
            )
        )
    )
    (defun UR_EpochRpsAfter:decimal (fvt-id:string dptf-id:string score-entity-id:string epoch:integer)
        (at "rps-after" (UR_Epoch fvt-id dptf-id score-entity-id epoch))
    )
    (defun UR_Mint:object{AcquisitionDominanceV4.DOM|Mint} (dptf-id:string)
        (with-default-read DOM|T|Mint dptf-id
            {"base-paid"    : 0.0
            ,"bonus-minted" : 0.0
            ,"below-minted" : 0.0
            ,"above-minted" : 0.0
            ,"dptf-id"      : dptf-id}
            {"base-paid"    := base-paid
            ,"bonus-minted" := bonus-minted
            ,"below-minted" := below-minted
            ,"above-minted" := above-minted}
            (UDC_DOM|Mint base-paid bonus-minted below-minted above-minted dptf-id)
        )
    )
    (defun UR_MintBasePaid:decimal (dptf-id:string)
        (at "base-paid" (UR_Mint dptf-id))
    )
    (defun UR_MintBonusMinted:decimal (dptf-id:string)
        (at "bonus-minted" (UR_Mint dptf-id))
    )
    (defun UR_MintBelowMinted:decimal (dptf-id:string)
        (at "below-minted" (UR_Mint dptf-id))
    )
    (defun UR_MintAboveMinted:decimal (dptf-id:string)
        (at "above-minted" (UR_Mint dptf-id))
    )
    (defun URC_EpochWindow:[object{AcquisitionDominanceV4.DOM|Epoch}]
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer)
        (if (>= from-epoch to-epoch)
            []
            (map
                (lambda (e:integer) (UR_Epoch fvt-id dptf-id score-entity-id e))
                (enumerate (+ from-epoch 1) to-epoch))
        )
    )
    (defun URC_EliteBearer:string (user-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (if (ref-DALOS::UR_AccountType user-id)
                (ref-DALOS::UR_AccountSovereign user-id)
                user-id)
        )
    )
    (defun URC_UserDominanceFactor:decimal (user-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (UC_DominanceDebFactor
                (ref-DALOS::UR_Elite-DEB (URC_EliteBearer user-id)))
        )
    )
    (defun URC_UserEliteMultiplier:decimal (user-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ea-id:string (ref-DALOS::UR_EliteAurynID))
            )
            (if (= ea-id BAR)
                1.0
                (UC_EliteMultiplier
                    (ref-DPTF::UR_AccountSupply ea-id (URC_EliteBearer user-id)))
            )
        )
    )
    (defun URC_SumMemberBaseScores:decimal
        (score-entity-ids:[string] score-entity-types:[integer])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (fold (+) 0.0
                (zip
                    (lambda (sid:string stype:integer)
                        (if (= stype CT_SCORE_ENTITY_TRIPLET)
                            (+
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletBronzeScoreId sid))
                                (+
                                    (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletSilverScoreId sid))
                                    (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletGoldenScoreId sid))
                                )
                            )
                            (ref-SCR::UR_SCR|ScoreTotalBaseScore sid)
                        )
                    )
                    score-entity-ids score-entity-types))
        )
    )
    (defun URC_ScoreBoostedTotal:decimal (score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (+ (ref-SCR::UR_SCR|ScoreTotalBaseScore score-id)
               (ref-SCR::UR_SCR|ScoreTotalBoostedScore score-id))
        )
    )
    (defun URC_UserScoreBoostedTotal:decimal (user-id:string pool-id:string score-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (+ (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id pool-id score-id)
               (ref-SCR::UR_U-SCR|UserScoreBoostedScore user-id pool-id score-id))
        )
    )
    (defun URC_SumMemberBoostedScores:decimal
        (score-entity-ids:[string] score-entity-types:[integer])
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (fold (+) 0.0
                (zip
                    (lambda (sid:string stype:integer)
                        (if (= stype CT_SCORE_ENTITY_TRIPLET)
                            (+
                                (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletBronzeScoreId sid))
                                (+
                                    (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletSilverScoreId sid))
                                    (URC_ScoreBoostedTotal (ref-SCR::UR_SCR|TripletGoldenScoreId sid))
                                )
                            )
                            (URC_ScoreBoostedTotal sid)
                        )
                    )
                    score-entity-ids score-entity-types))
        )
    )
    (defun URC_TripletUserBoostedSum:decimal (user-id:string triplet-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (URC_UserScoreBoostedTotal user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )
    (defun URC_TripletUserBaseSum:decimal (user-id:string triplet-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )
    (defun URC_ScoreEntityUserBaseWeight:decimal
        (user-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (URC_TripletUserBaseSum user-id score-entity-id)
                (ref-SCR::UR_U-SCR|UserScoreBaseScore user-id pool-id score-entity-id)
            )
        )
    )
    (defun URC_ScoreEntityUserBoostedWeight:decimal
        (user-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
            (URC_TripletUserBoostedSum user-id score-entity-id)
            (URC_UserScoreBoostedTotal user-id pool-id score-entity-id)
        )
    )
    (defun URC_MintExpansion:decimal (dptf-id:string)
        (let
            (
                (row:object{AcquisitionDominanceV4.DOM|Mint} (UR_Mint dptf-id))
            )
            (let
                (
                    (base:decimal (at "base-paid" row))
                )
                (if (<= base 0.0)
                    1.0
                    (floor (/ (+ base (at "bonus-minted" row)) base) CT_DOM_PREC))
            )
        )
    )
    (defun URC_BelowShare:decimal
        (fvt-id:string dptf-id:string score-entity-id:string from-epoch:integer to-epoch:integer
         figure:decimal deb-score:decimal dom-factor:decimal precision:integer)
        (let
            (
                (window:[object{AcquisitionDominanceV4.DOM|Epoch}]
                    (URC_EpochWindow fvt-id dptf-id score-entity-id from-epoch to-epoch))
            )
            (UC_BelowFromEpochs
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (at "drps" r)) window)
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (at "g" r)) window)
                (map (lambda (r:object{AcquisitionDominanceV4.DOM|Epoch}) (UC_EpochRowCap r)) window)
                figure deb-score dom-factor precision)
        )
    )
    (defun WI_Epoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal g:decimal cap:decimal)
        (require-capability (SECURE))
        (insert DOM|T|Epoch (UCk_Epoch fvt-id dptf-id score-entity-id epoch)
            (UDC_DOM|Epoch drps rps-after g cap fvt-id dptf-id score-entity-id epoch))
    )
    (defun WI_Mint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal)
        (require-capability (SECURE))
        (let
            (
                (row:object{AcquisitionDominanceV4.DOM|Mint} (UR_Mint dptf-id))
            )
            (write DOM|T|Mint dptf-id
                (UDC_DOM|Mint
                    (+ (at "base-paid" row) base-paid)
                    (+ (at "bonus-minted" row) bonus-minted)
                    (+ (at "below-minted" row) below-minted)
                    (+ (at "above-minted" row) above-minted)
                    dptf-id))
        )
    )
    (defun XE_WriteEpoch:string
        (fvt-id:string dptf-id:string score-entity-id:string epoch:integer drps:decimal
         rps-after:decimal fvt-value:decimal)
        (P|UEV_IMC)
        (with-capability (DOM|XE>WRITE-EPOCH fvt-id dptf-id epoch)
            (WI_Epoch fvt-id dptf-id score-entity-id epoch drps rps-after
                (UC_DominanceScalar fvt-value 0.0)
                (UC_DominanceCap fvt-value 0.0))
        )
    )
    (defun XE_BumpMint:string
        (dptf-id:string base-paid:decimal bonus-minted:decimal
         below-minted:decimal above-minted:decimal)
        (P|UEV_IMC)
        (with-capability (DOM|XE>BUMP-MINT dptf-id base-paid bonus-minted)
            (WI_Mint dptf-id base-paid bonus-minted below-minted above-minted)
        )
    )
)


;; --- tables for 03b_DOM.pact (4 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table DOM|T|Epoch)
;; (create-table DOM|T|Mint)

