;; net: v1   ·   dev: v2   ;; AcquisitionRewardPerShare V4 -> V5 (2026-10-29): 14 declarations
;; REMOVED -- the cost/client surface moved to AQP-RPSC (04b_RPSC.pact) to free deploy
;; bytes for the AQP|SC_NAME reward ladder. See that file's header for the seam.
(interface AcquisitionRewardPerShareV16
    @doc "RPS reward-per-share ledger interface (extracted from AQP-FVT, #75). Per-field \
        \ global/member/user/stream + member-vault + forced-fix readers, the SECURE-composed \
        \ IMC-gated XE_ writer entrypoints FVT drives, and the royalty-custody XE_/URCi that \
        \ DSA consumes. Object-returning full-row readers/constructors stay in the RPS module."
    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ())
    (defun UCk_MultipletFamily:string (token-0-id:string token-1-id:string token-2-id:string))
    (defun URC_CollectClaimableRewards:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun URC_CollectShortfall:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun UC_CapToPot:decimal (amount:decimal pot:decimal))
    (defun URC_FvtHasScoreEntityLinks:bool (fvt-id:string))
    (defun URC_FvtRpsGlobalRowExists:bool (fvt-id:string dptf-id:string))
    (defun URC_FvtScoreEntityLinkRowExists:bool (fvt-id:string score-entity-id:string))
    (defun URC_FvtSweepTotalPresent:integer (score-ids:[string]))
    (defun URC_FvtTier1IndexRps:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun URC_MultipletFamilyExists:bool (multiplet-family-id:string))
    (defun URC_ResolveScoreEntityGhostWeight:decimal (score-entity-type:integer score-entity-id:string fvt-class:integer swpair:string))
    (defun URHC_BuildStakeSettleBundle:object (pool-id:string beneficiary-id:string))
    (defun URH_FVT-RG|EnabledRewardRows:[string] (fvt-id:string))
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string))
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string))
    (defun UR_FVT-MF|Active:bool (multiplet-family-id:string))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|MultipletFamilyId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|Epoch:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|BelowDptfId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|AboveDptfId:string (fvt-id:string dptf-id:string))
    (defun WU_RpsGlobal|Epoch:string (fvt-id:string dptf-id:string epoch:integer))
    (defun XI_DomOpenEpoch:integer (fvt-id:string reward-dptf-id:string))
    (defun XI_DomScalar:decimal (fvt-id:string))
    (defun WU_RpsUser|BelowSettle:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string below-share:decimal last-epoch:integer))
    (defun XI_DomBankBelow:string (user-id:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string new-pending:decimal))
    (defun URHC_BelowShareOfPayout:decimal (user-id:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string payout:decimal))
    (defun XI_DomRecord:string (fvt-id:string reward-dptf-id:string score-entity-id:string epoch:integer g:decimal drps:decimal rps-after:decimal))
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string))
    (defun XE_SetMinInjectAmount:string (fvt-id:string reward-dptf-id:string min-inject-amount:decimal))
    (defun XE_FixUserFvtDebIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string user-id:string members:[string] reward-rows:[string]))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-SEL|Enabled:bool (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT|FvtClass:integer (fvt-id:string))
    (defun UR_FVT|MemberLinkCount:integer (fvt-id:string))
    (defun UR_FVT|MembershipMode:string (fvt-id:string))
    (defun UR_FVT|Mosaic:bool (fvt-id:string))
    (defun UR_FVT|DsaFamilyId:string (fvt-id:string))
    (defun UR_FVT|DsaUnitScore:integer (fvt-id:string))
    (defun URC_DelegationQuintessence:decimal (score-entity-id:string))
    (defun URC_MemberEffectiveCaptureUnits:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string))
    (defun XE_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string reward-dptf-id:string))
    (defun XE_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string reward-dptf-id:string swpair:string))
    (defun XE_FvtSweepRecomputeChunk:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string score-entity-id:string swept-boost-class-id:string users:[string]))
    (defun XE_SetAgencyFee:string (fvt-id:string score-entity-id:string operator-konto:string fee-per-mille:integer))
    (defun XE_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string reward-dptf-id:string destination:string))
    (defun XE_QualitySplit:string (fvt-id:string dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer]))
    (defun XE_FvtForcedFixCount|Zero:string (fvt-id:string dptf-id:string user-id:string))
    (defun XE_MemberVault|AvailableRewards:string (fvt-id:string score-entity-id:string dptf-id:string available-rewards:decimal))
    (defun XE_RpsGlobal|AvailableRewards:string (fvt-id:string dptf-id:string available-rewards:decimal))
    (defun A_RepairLanePot:string (patron:string executor:string fvt-id:string reward-dptf-id:string available-rewards:decimal))
    (defun XE_RpsUser|LastRps:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string last-rps:decimal))
    (defun XE_RpsUser|PendingRewards:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string pending-rewards:decimal))
    (defun XE_RpsUser|BelowSettle:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string below-share:decimal last-epoch:integer))
    (defun XE_2|SettleMemberTier2:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun XE_AddRewardLink:string (fvt-id:string reward-dptf-id:string segmentation:bool reward-kind:string multiplet-family-id:string below-dptf-id:string above-dptf-id:string))
    (defun XE_AddScoreEntity:string (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal))
    (defun XE_BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string payout:decimal))
    (defun XE_FixUserFvtDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string))
    (defun XE_FixUserFvtDebPenalizedIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string user-id:string members:[string] reward-rows:[string]))
    (defun XE_FixUserMemberDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun XE_FvtAddStream:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer))
    (defun XE_FvtInjectCore:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal))
    (defun XE_FvtSweepRecomputeWindow:integer (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer))
    (defun XE_IssueMultipletFamily:string (token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string))
    (defun XE_ReleaseStream:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string))
    (defun XE_RotateOwnership:string (fvt-id:string new-owner-konto:string))
    (defun XE_SetMosaic:string (fvt-id:string mosaic:bool))
    (defun XE_SetSplitMode:string (fvt-id:string split-mode:string))
    (defun XE_SyncFvtPresence:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string distinct-fvts:[string] direction:bool))
    (defun XE_ToggleRewardLink:string (fvt-id:string reward-dptf-id:string enabled:bool))
    (defun XE_ToggleScoreEntityLink:string (fvt-id:string score-entity-id:string enabled:bool))
    ;;FARM TEMPLATES (class-0). Write halves; every gate is in AQP-FVT.
    (defun XE_RecomputeMemberCounts:string (fvt-id:string))
    (defun UR_FVT-MC|Counts:object{AcquisitionSchemasV10.FVT|MemberCounts} (fvt-id:string))
    (defun URC_FvtEnabledMemberCount:integer (fvt-id:string))
    (defun URC_FvtMemberCountsCoherent:bool (fvt-id:string))
    (defun XE_LatchFarmTemplate:string (fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun XE_ClearFarmTemplate:string (fvt-id:string))
    (defun XE_RegisterPending:string (fvt-id:string score-entity-id:string registrant:string score-entity-type:integer swpair:string ghost-weight:decimal))
    (defun XE_DropPending:string (fvt-id:string score-entity-id:string))
    (defun UCk_FarmPending:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-TPL|Template:object{AcquisitionSchemasV10.FVT|FarmTemplate} (fvt-id:string))
    (defun UR_FVT-TPL|ExemplarId:string (fvt-id:string))
    (defun URC_FvtIzLatched:bool (fvt-id:string))
    (defun UR_FVT-PND|Pending:object{AcquisitionSchemasV10.FVT|PendingMember} (fvt-id:string score-entity-id:string))
    (defun UR_FVT-PND|Registrant:string (fvt-id:string score-entity-id:string))
    (defun URC_FvtPendingExists:bool (fvt-id:string score-entity-id:string))
    (defun URH_FvtPendingIdsForFvt:[string] (fvt-id:string))
    (defun URC_ScoreEntityTemplateFields:object (score-entity-type:integer score-entity-id:string))
    (defun URC_FarmTemplateFields:object (fvt-id:string))
    (defun XE_TransferRewardDptfFromVault:object{IgnisCollectorV4.OutputCumulator} (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun XE_AdmitDelegationMember:string (fvt-id:string triplet-id:string operator:string))
    (defun XE_BankScorePendingRewards:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string plan:object))
    (defun XE_BookStakeUnclaimedCounts:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}))
    (defun XE_CheckpointStakeRps:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}))
    (defun XE_FvtFixUserChunk:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string users:[string]))
    (defun XE_SetExternalOracle:string (on:bool))
    (defun XE_SetMemberCapture:string (fvt-id:string score-entity-id:string capture-units:decimal capture-weight:decimal oracle-ts:time))
    (defun XE_SetMemberDelegation:string (fvt-id:string score-entity-id:string delegation:bool))
    (defun XE_SetDsaVaultPins:string (fvt-id:string dsa-family-id:string dsa-unit-score:integer))
    (defun XE_SetOracleValidity:string (seconds:integer))
    (defun XE_SweepSyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string fvt-id:string score-entity-id:string))
    (defun XE_FvtRewardAggregate:string (fvt-id:string row:object{AcquisitionSchemasV10.FVT|RewardAggregate}))
    (defun XE_RpsGlobal:string (fvt-id:string dptf-id:string row:object{AcquisitionSchemasV10.FVT|RPS|Global}))
    (defun XE_ScoreEntityLink:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.FVT|ScoreEntityLink}))
    (defun XE_RpsPreScore:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}))
    (defun XE_SyncFvtTotalDebMirrors:object{IgnisCollectorV4.OutputCumulator} (pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}]))
    (defun XE_SyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]))
    (defun UC_ComputeInjectGainedRps:decimal (reward-amount:decimal denominator:decimal))
    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool))
    (defun UC_PerMilleRow:bool (row:[integer]))
    (defun UCk_ForcedFixCount:string (fvt-id:string dptf-id:string user-id:string))
    (defun UCk_MemberUserWeight:string (user-id:string fvt-id:string score-entity-id:string))
    (defun UCk_RpsGlobal:string (fvt-id:string dptf-id:string))
    (defun UCk_RpsMember:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UCk_RpsStream:string (fvt-id:string dptf-id:string position:integer))
    (defun UCk_RpsUser:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UCk_ScoreEntityLink:string (fvt-id:string score-entity-id:string))
    (defun UCk_UserPresence:string (fvt-id:string ouronet-account:string))
    (defun UEV_AddRewardLinkContext (fvt-id:string reward-dptf-id:string reward-kind:string multiplet-family-id:string))
    (defun UEV_QualitySplitContext (fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer]))
    (defun UEV_TrueFungibleStakeBeneficiaryAccount (beneficiary-id:string))
    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string))
    (defun UEV_TrueFungibleStakeOwnerAccount (owner-id:string))
    (defun UR_ExternalOracle:bool ())
    (defun UR_FVT-AF|FeePerMille:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT-AF|Operator:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-MF|Ats01Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Ats12Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|MultipletFamilyId:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Rank:integer (multiplet-family-id:string))
    (defun UR_FVT-MF|Token0Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Token1Id:string (multiplet-family-id:string))
    (defun UR_FVT-MF|Token2Id:string (multiplet-family-id:string))
    (defun UR_FVT-MUW|ContribWeight:decimal (user-id:string fvt-id:string score-entity-id:string))
    (defun UR_FVT-MV|UnclaimedCount:integer (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-QS|BronzeSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|GoldSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|Mode:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|SilverSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|CurrentRps:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|DptfId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|FvtId:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RoyaltyRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|Segmentation:bool (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamLastRelease:time (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamUnreleased:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|UnclaimedCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|ZombieRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RM|DptfId:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|FvtId:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|LastFarmRpsG:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|MemberDebRps:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|PendingMemberRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|ScoreEntityId:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|DptfId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|FvtId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|LastRps:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|PendingRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|BelowLastEpochOf:integer (row:object))
    (defun UR_FVT-RU|BelowShareOf:decimal (row:object))
    (defun UR_FVT-RU|LastEpoch:integer (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|BelowShare:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|ScoreEntityId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|UserId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-SEL|CaptureUnits:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|CaptureWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Delegation:bool (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|FvtId:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|GhostTvlWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|OracleTs:time (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|ScoreEntityId:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Swpair:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|TotalLaneWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-UP|IsPresent:bool (fvt-id:string ouronet-account:string))
    (defun UR_FVT|EnabledRewardCount:integer (fvt-id:string))
    (defun UR_FVT|SplitMode:string (fvt-id:string))
    (defun UR_FVT|TotalBaseScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalBoostedScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalDebScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalGhostTvlWeight:decimal (fvt-id:string))
    (defun UR_FVT|TotalNzsCount:integer (fvt-id:string))
    (defun UR_OracleValidity:integer ())
)


;;==============================================================================
;;THIS MODULE SHOULD HAVE BEEN CALLED `AQP-RPS`, AND NO LONGER CAN BE. It is the one member of
;;the ten-module AQP family without the family prefix. A Pact module's name IS its identity and
;;`deftable` binds storage to it, so there is no rename and no safe migration. Owner ruling,
;;2026-10-29: leave it. The sibling split out of it the same day carries the correct name,
;;`AQP-RPSC`, so the convention is right from here on and this file is the documented exception.
;;Full note: rps-design-notes.md 4
;;==============================================================================
(module RPS GOV
    @doc "Recompute both counters from the membership and write them. THE SCAN IS LEGAL HERE \
            \ and illegal in the admission gate: this runs at the top of its own client function, \
            \ not under another module's capability, so the database is not in the read-only mode \
            \ GOV|AQP_BOOT_ADMIN imposes. Backfill AND repair: every FVT predating this table \
            \ reads 0/0 and the gate refuses until this has run. It DERIVES rather than adjusts, \
            \ so its result does not depend on the counters having been right before."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    (implements OuronetPolicyV2)
    (implements AcquisitionRewardPerShareV16)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    (defconst GOV|MD_RPS                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|RPS_ADMIN)))
    (defcap GOV|RPS_ADMIN ()                            (enforce-guard GOV|MD_RPS))
    (defcap GOV|REPAIR-LANE-POT (executor:string fvt-id:string reward-dptf-id:string available-rewards:decimal)
        @doc "ONE-SHOT REPAIR of a lane's available-rewards. Admin; composes SECURE so the \
            \ field writer is reachable. Authorisation first, then the shape rule. \
            \ <executor> is PROVEN, not decorative: this is the one op that can rewrite a \
            \ reward book, so the event must name an account that actually signed."
        @event
        ;;AUTHORISATION BEFORE VALIDATION (owner ruling 2026-09-14): a business rule in front of
        ;;the admin gate makes the gate untestable -- a stranger and an admin are refused by the
        ;;same message and deleting the gate changes nothing.
        (compose-capability (GOV|RPS_ADMIN))
        ;;AND THE EXECUTOR IS PROVEN. The admin key authorises the OP; this binds the op to a
        ;;NAMED account. Without it the caller picks the string and the event implicates whoever
        ;;they type -- which is not an audit trail, it is a free-text field.
        (let ((ref-DALOS:module{OuronetDalosV3} DALOS))
            (ref-DALOS::CAP_EnforceAccountOwnership executor))
        (enforce (>= available-rewards 0.0)
            "A repaired pot cannot be negative -- that is the condition being repaired")
        (enforce (URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id)
            "No such reward lane")
        (compose-capability (SECURE))
    )
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::GOV|Demiurgoi)
        )
    )
    ;;<=========================================================================>
    ;;{2}  POLICY
    (defconst P|I                                       (P|Info))
    (deftable P|T:{OuronetPolicyV2.P|S})
    (deftable P|MT:{OuronetPolicyV2.P|MS})
    (defcap P|RPS|CALLER ()
        true
    )
    (defcap P|RPS|REMOTE-GOV ()
        @doc "Remote governor for AQP|SC_NAME vault TFT legs (inject/collect). Registered on AQP-POOL P|T as FVT|RemoteAqpGov."
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|RPS|CALLER))
        (compose-capability (SECURE))
    )
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::P|Info)
        )
    )
    (defun P|UR:guard (policy-name:string)
        (at "policy" (read P|T policy-name ["policy"]))
    )
    (defun P|UR_IMP:[guard] ()
        ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L274 (moved verbatim, not dropped)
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
        (with-capability (GOV|RPS_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|RPS_ADMIN)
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
        (with-capability (GOV|RPS_ADMIN)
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
        (with-capability (GOV|RPS_ADMIN)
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
        @doc "Post-deploy (AQP-BOOT Step 0): FVT SECURE on AQP-SCORE + AQP-POOL IMP; \
            \ P|RPS|CALLER on TFT/DPOF/DPDC-T; FVT|RemoteAqpGov on AQP-POOL for inject/collect vault legs. \
            \ Vacate recipes live in AQP-VCT."
        (let
            (
                (ref-P|SCR:module{OuronetPolicyV2} AQP-SCORE)
                (ref-P|AQP:module{OuronetPolicyV2} AQP-POOL)
                (ref-P|TFT:module{OuronetPolicyV2} TFT)
                (ref-P|DPOF:module{OuronetPolicyV2} DPOF)
                (ref-P|DPDC-T:module{OuronetPolicyV2} DPDC-T)
                (ref-P|DPTF:module{OuronetPolicyV2} DPTF)
                (ref-P|SWPLC:module{OuronetPolicyV2} SWPLC)
                (ref-P|ORBR:module{OuronetPolicyV2} OUROBOROS)
                (ref-P|ATSU:module{OuronetPolicyV2} ATSU)
                (ref-P|DOM:module{OuronetPolicyV2} AQP-DOM)
                ;;
                (dg:guard (create-capability-guard (SECURE)))
                (mg:guard (create-capability-guard (P|RPS|CALLER)))
                (rg:guard (create-capability-guard (P|RPS|REMOTE-GOV)))
            )
            (ref-P|SCR::P|A_AddIMP dg)
            (ref-P|AQP::P|A_AddIMP dg)
            (ref-P|AQP::P|A_Add "FVT|RemoteAqpGov" rg)
            (ref-P|TFT::P|A_AddIMP mg)
            (ref-P|DPOF::P|A_AddIMP mg)
            (ref-P|DPDC-T::P|A_AddIMP mg)
            ;; DPTF: FVT burns the royalty pool in place from AQP|SC_NAME (DSA royalty burn disposal).
            (ref-P|DPTF::P|A_AddIMP mg)
            ;; SWPLC: FVT fuels a swpair with the royalty pool from AQP|SC_NAME (DSA royalty fuel disposal).
            (ref-P|SWPLC::P|A_AddIMP mg)
            ;; OUROBOROS: FVT normalizes an IGNIS royalty leg to OURO (XB_Compress) before disposal.
            (ref-P|ORBR::P|A_AddIMP mg)
            (ref-P|ATSU::P|A_AddIMP mg)
            ;; AQP-DOM: RPS is the SOLE writer of the dominance epoch history. XE_WriteEpoch is
            ;; reached from XI_DistributeInjectAmount inside RPS's own SECURE scope, so it is the
            ;; plain SECURE guard (dg) that registers, not the caller guard. AQP-DOM deploys
            ;; BEFORE RPS, which is what makes it nameable here; its own P|A_Define registers
            ;; nothing, because it calls nothing.
            (ref-P|DOM::P|A_AddIMP dg)
        )
    )
    ;;<=========================================================================>
    ;;{3}  CST
    (defconst CT_FVT_RPS_PREC 48)
    (defconst STREAM_EPOCH:time (time "1970-01-01T00:00:00Z")
        "Default stream-last-release for a lane with no live stream (irrelevant while stream-count = 0).")
    (defconst CT_FORCED_FIX_RATE:decimal 10.0)
    (defconst CT_DEFAULT_MIN_INJECT:decimal 1.0
        "Per-lane injection floor used when the lane's owner has never set one. Read through \
        \ `with-default-read`, so it applies to every pre-existing lane with no migration.")
    (defconst BAR                                       (CT_Bar))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (defconst CT_REWARD_KIND_PLAIN                      "PLAIN")
    ;;Third lane kind: pays ONE token, split at collect by the Dominance Point. A PLAIN lane
    ;;writes no epoch row and replays nothing, but is NOT free: one kind read per inject.
    (defconst CT_REWARD_KIND_DOMINANCE_SPLIT            "DOMINANCE_SPLIT")
    ;;FARM dominance floor in wrapped STOA (owner ruling, 2026-11-30). Vaults have none -- they
    ;;are denominated in raw score and the curve self-handles at the bottom.
    (defconst CT_DOM_FARM_FLOOR:decimal                 10000.0)
    ;;MIRROR of AQP-DOM::CT_DOM_NO_POINT -- the `no dominance point existed for this inject`
    ;;sentinel. Mirrored rather than read because a defconst is not on an interface and cannot
    ;;be reached through a modref; pinned against its origin by [6.2.19] <<DOM-SENTINEL-PIN>>.
    (defconst CT_DOM_NO_POINT:decimal                   -1.0)
    (defconst CT_SCORE_ENTITY_TRIPLET                   3)
    (defconst CT_MEMBERSHIP_MODE_BAR                    "BAR")
    (defconst CT_MEMBERSHIP_MODE_SCORE                  "SCORE")
    (defconst CT_MEMBERSHIP_MODE_STANDARD_TRIPLET       "STANDARD-TRIPLET")
    (defconst CT_MEMBERSHIP_MODE_TRUE_TRIPLET           "TRUE-TRIPLET")
    (defconst CT_REWARD_KIND_MULTIPLET_BASE             "MULTIPLET_BASE")
    (defconst CT_REWARD_MODE_HETEROGENEOUS              "HETEROGENEOUS")
    (defconst CT_REWARD_MODE_HOMOGENEOUS                "HOMOGENEOUS")
    ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L467 (moved verbatim, not dropped)
    (defconst CT_DSA_FLAT                               "F|FLAT")
    (defconst CT_SCORE_ENTITY_SCORE                     1)
    (defconst CT_SPLIT_MODE_STAKED                      "SPLIT|STAKED")
    (defconst CT_SPLIT_MODE_TVL                         "SPLIT|TVL")
    (defconst DSA_ORACLE_TTL 90000
        "Oracle validity window in seconds (25h = a daily oracle write + 1h overlap, so there is never a gap \
       \ between last-write-expired and next-write). At inject, a delegation member whose last oracle write is \
       \ older than this (now − oracle-ts > DSA_ORACLE_TTL) captures NOTHING (effective weight 0 ⇒ its whole \
       \ share routes to the royalty pool). Only consulted when the FVT's oracle-on flag is set.")
    (defconst FVT|DSA-ORACLE-KEY:string "GLOBAL")
    (defconst GAS|ADD-REWARD-LINK                   (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-reward-link")))
    (defconst GAS|ADD-SCORE-ENTITY                  (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "add-score-entity")))
    (defconst GAS|COLLECT                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-collect")))
    (defconst GAS|INJECT                            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "aqp-inject")))
    (defconst GAS|ISSUE-MULTIPLET-FAMILY            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-multiplet")))
    (defconst GAS|SET-COMMON-DENOMINATOR            (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-MOSAIC                        (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-QUALITY-SPLIT                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|SET-SPLIT-MODE                    (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-split-setup")))
    (defconst GAS|TOGGLE-REWARD-LINK                (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|TOGGLE-SCORE-ENTITY-LINK          (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "fvt-link-toggle")))
    (defconst GAS|UNSTALE                           (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "unstale")))
    (defconst STREAM_MAX_LANES 49
        "Hard ceiling on concurrent streams per lane (7x7 grid). The per-account cap (URC_MaxStreamLanes, by \
       \ Elite tier of the FVT owner konto) is always <= this.")
    (defun CT_Bar ()
        @doc "Returns CT_BAR constant."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
            )
            (ref-U|CT::CT_BAR)
        )
    )
    (defun CT_AqpScName:string
        ()
        @doc "Resolves AQP|SC_NAME from canonical AQP-ANK via interface ref."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    (defcap SECURE ()
        true
    )

    (defcap RPS|XE>WRITE ()
        @doc "Forward entry: FVT (registered IMC caller) drives one RPS ledger write. Composes SECURE."
        (compose-capability (SECURE))
    )
    ;;<=========================================================================>
    ;;{S}  SCHEMAS
    ;;<=========================================================================>
    ;;{T}  TABLES
    (deftable FVT|T|RPS|Global:{AcquisitionSchemasV10.FVT|RPS|Global})
    (deftable FVT|T|RPS|Member:{AcquisitionSchemasV10.FVT|RPS|Member})
    (deftable FVT|T|RPS|User:{AcquisitionSchemasV10.FVT|RPS|User})
    (deftable FVT|T|RPS|Stream:{AcquisitionSchemasV10.FVT|RPS|Stream})
    (deftable FVT|T|MemberVault:{AcquisitionSchemasV10.FVT|MemberVault})
    (deftable FVT|T|MemberUserWeight:{AcquisitionSchemasV10.FVT|MemberUserWeight})
    (deftable FVT|T|ForcedFixCount:{AcquisitionSchemasV10.FVT|ForcedFixCount})
    (deftable FVT|T|RewardAggregate:{AcquisitionSchemasV10.FVT|RewardAggregate})
    (deftable FVT|T|ScoreEntityLink:{AcquisitionSchemasV10.FVT|ScoreEntityLink})
    (deftable FVT|T|MultipletFamily:{AcquisitionSchemasV10.FVT|MultipletFamily})
    (deftable FVT|T|UserPresence:{AcquisitionSchemasV10.FVT|UserPresence})
    (deftable FVT|T|AgencyFee:{AcquisitionSchemasV10.FVT|AgencyFee})
    (deftable FVT|T|QualitySplit:{AcquisitionSchemasV10.FVT|QualitySplit})
    (deftable FVT|T|DsaOracleConfig:{AcquisitionSchemasV10.FVT|DsaOracleConfig})
    ;; FARM TEMPLATES (class-0 only). Two NEW tables -- they need `(create-table ...)` in a
    ;; hand transaction after the round, because `_deploybundle.py` strips create-table for a
    ;; module that already exists on chain and RPS does. See Deploy/PureVnn/README.md.
    (deftable FVT|T|MemberCounts:{AcquisitionSchemasV10.FVT|MemberCounts})
    (deftable FVT|T|FarmTemplate:{AcquisitionSchemasV10.FVT|FarmTemplate})
    (deftable FVT|T|PendingMember:{AcquisitionSchemasV10.FVT|PendingMember})
    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    (defcap FVT|XE>SWEEP-FIX (fvt-id:string)
        @doc "Forward (MTX-AQP MTX|n|C_Inject defpact): authorize a chunked deb-staleness FIX pass over an FVT's \
            \ stale stakers — NO fund movement (settle + refresh + mirror-resync only). Composes SECURE."
        (compose-capability (SECURE))
    )

    ;;NINE FVT|C>* defcaps were REMOVED here on 2026-09-10 (281 lines). They were duplicates left
    ;;behind when those caps moved to AQP-FVT, and a Pact capability is MODULE-SCOPED -- RPS's
    ;;copies could never be acquired. Do not re-add one here on the strength of seeing FVT acquire
    ;;it; the name it binds is the CALLING module's.
    ;;Full note: rps-design-notes.md 12






    (defcap FVT|XE>ADMIT-DELEGATION (fvt-id:string triplet-id:string operator:string)
        @doc "DSA: authorize admitting an OPERATOR-owned triplet as a delegation agency member on a class-0 DSA \
            \ vault FVT — vault-like (swpair \"|\", ghost 0; its inject weight is capture, not ghost-tvl). Runs the \
            \ STRUCTURAL subset of the normal triplet admission (triplet issued, category matches class, no \
            \ pre-existing link, silver has an aqpool, all three fvt-links BAR) but with `silver-owner == operator` \
            \ + the operator's account ownership, and SKIPS the LP-farm rules (swpair/lp-denominator/ghost-weight) \
            \ — a delegation member does not use ghost-tvl. Isolated from C_AddScoreEntity's admission (never \
            \ weakened). Composes SECURE for the XE_CreateFvtLink + XI_AddScoreEntity writes."
        ;;SHADOWED-GUARD FIX: this existence check must stay ABOVE the let. Three of those bindings are
        ;;HARD reads of SCR|T|Triplet, and Pact evaluates let bindings before the body -- below the let,
        ;;a missing triplet aborts on "row not found" and this enforce is unreachable for EVERY input.
        ;;THE MESSAGE STILL SAYS "Triplet", deliberately: `dsa-grand-tour` <<GT-03>> pins this sentence,
        ;;and PureV39 widened what is ACCEPTED without changing what is refused. Rewording it would turn
        ;;a widening into a test change, which is the shape of an accidentally-weakened guard.
        ;;Full note: rps-design-notes.md 13
        (let ((ref-SCR:module{AcquisitionScoresV15} AQP-SCORE))
            (enforce (ref-SCR::URC_ScoreEntityExists triplet-id) "Triplet must be issued in AQP-SCORE"))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L597 (moved verbatim, not dropped)
                (anchor-id:string (ref-SCR::URC_ScoreEntityAnchorId triplet-id))
            )
            ;; NOTE: the triplet-category↔fvt-class check is intentionally SKIPPED for delegation — a DSA agency is
            ;; an SF/quintessence triplet admitted to a class-0 FVT purely to ride the farm-split code; it does not
            ;; fit the LP class model (see DSA-DELEGATED-STAKING-DESIGN.md §2). All class/LP rules are bypassed here.
            (enforce
                (fold (and) true
                    [(= (ref-SCR::UR_SCR|ScoreOwnerKonto anchor-id) operator)
                     (not (URC_FvtScoreEntityLinkRowExists fvt-id triplet-id))
                     (!= (ref-SCR::UR_SCR|ScoreAqpoolLink anchor-id) BAR)
                     (ref-SCR::URC_ScoreEntityFvtLinksAllBar triplet-id)])
                "Invalid delegation admission: operator ownership, existing link, silver aqpool, or fvt-links")
            (ref-DALOS::CAP_EnforceAccountOwnership operator)
            (compose-capability (SECURE))
        )
    )

    (defcap FVT|XE>DISPOSE-ROYALTY (fvt-id:string reward-dptf-id:string)
        @doc "DSA royalty disposal: authorize moving the whole royalty pool (reward-dptf) OUT of the AQP pool-vault \
            \ custody (AQP|SC_NAME) + zeroing royalty-rewards. Enforces a non-empty pool. Composes P|SECURE-CALLER + \
            \ P|RPS|REMOTE-GOV — the AQP custody-governor authority for the TFT leg out of AQP|SC_NAME (same as \
            \ FVT|C>INJECT). Owner authorization is enforced upstream in the DSA A_ shell."
        (enforce (> (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id) 0.0) "No royalty to dispose")
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|RPS|REMOTE-GOV))
    )




    (defun UDC_FVT|ScoreEntityLink:object{AcquisitionSchemasV10.FVT|ScoreEntityLink}
        (
            score-entity-type:integer
            earning-user-count:integer
            enabled:bool
            swpair:string
            ghost-tvl-weight:decimal
            total-lane-weight:decimal
            delegation:bool
            capture-units:decimal
            capture-weight:decimal
            oracle-ts:time
            fvt-id:string
            score-entity-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|ScoreEntityLink}. DSA fields (delegation / capture-units / \
            \ capture-weight / oracle-ts) pass through faithfully — a normal member passes \
            \ false / 0.0 / 0.0 / STREAM_EPOCH; DSA passes an agency's live capture."
        {"score-entity-type"        : score-entity-type
        ,"earning-user-count"       : earning-user-count
        ,"enabled"                  : enabled
        ,"swpair"                   : swpair
        ,"ghost-tvl-weight"         : ghost-tvl-weight
        ,"total-lane-weight"        : total-lane-weight
        ,"delegation"               : delegation
        ,"capture-units"            : capture-units
        ,"capture-weight"           : capture-weight
        ,"oracle-ts"                : oracle-ts
        ,"fvt-id"                   : fvt-id
        ,"score-entity-id"          : score-entity-id}
    )

    (defun UDC_FVT|RPS|Global:object{AcquisitionSchemasV10.FVT|RPS|Global}
        (
            reward-enabled:bool
            current-rps:decimal
            available-rewards:decimal
            unclaimed-count:integer
            dormant-claim-count:integer
            zombie-rewards:decimal
            segmentation:bool
            reward-kind:string
            multiplet-family-id:string
            stream-count:integer
            stream-last-release:time
            stream-unreleased:decimal
            royalty-rewards:decimal
            min-inject-amount:decimal
            epoch:integer
            below-dptf-id:string
            above-dptf-id:string
            fvt-id:string
            dptf-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|RPS|Global}. Stream-ledger fields (stream-count / \
            \ stream-last-release / stream-unreleased) + the DSA royalty-rewards pool pass through faithfully; \
            \ true inserts seed them 0 / STREAM_EPOCH / 0.0 / 0.0 (a fresh lane has no stream, no royalty)."
        {"reward-enabled"       : reward-enabled
        ,"current-rps"          : current-rps
        ,"available-rewards"    : available-rewards
        ,"unclaimed-count"      : unclaimed-count
        ,"dormant-claim-count"  : dormant-claim-count
        ,"zombie-rewards"       : zombie-rewards
        ,"segmentation"         : segmentation
        ,"reward-kind"          : reward-kind
        ,"multiplet-family-id"    : multiplet-family-id
        ,"stream-count"         : stream-count
        ,"stream-last-release"  : stream-last-release
        ,"stream-unreleased"    : stream-unreleased
        ,"royalty-rewards"      : royalty-rewards
        ,"min-inject-amount"    : min-inject-amount
        ,"epoch"                : epoch
        ,"below-dptf-id"        : below-dptf-id
        ,"above-dptf-id"        : above-dptf-id
        ,"fvt-id"               : fvt-id
        ,"dptf-id"              : dptf-id}
    )

    (defun UDC_FVT|RPS|Stream:object{AcquisitionSchemasV10.FVT|RPS|Stream}
        (
            rate:decimal
            finish:time
            amount:decimal
            released:decimal
            fvt-id:string
            dptf-id:string
            position:integer
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|RPS|Stream} — one active linear-release stream position."
        {"rate"             : rate
        ,"finish"           : finish
        ,"amount"           : amount
        ,"released"         : released
        ,"fvt-id"           : fvt-id
        ,"dptf-id"          : dptf-id
        ,"position"         : position}
    )

    (defun UDC_FVT|MultipletFamily:object{AcquisitionSchemasV10.FVT|MultipletFamily}
        (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
            rank:integer
            active:bool
            multiplet-family-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|MultipletFamily}."
        {"token-0-id"           : token-0-id
        ,"token-1-id"           : token-1-id
        ,"token-2-id"           : token-2-id
        ,"ats-0-1-id"           : ats-0-1-id
        ,"ats-1-2-id"           : ats-1-2-id
        ,"rank"                 : rank
        ,"active"               : active
        ,"multiplet-family-id"  : multiplet-family-id}
    )

    (defun UDC_FVT|RPS|Member:object{AcquisitionSchemasV10.FVT|RPS|Member}
        (
            last-farm-rps-g:decimal
            member-deb-rps:decimal
            pending-member-rewards:decimal
            fvt-id:string
            score-entity-id:string
            dptf-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|RPS|Member}."
        {"last-farm-rps-g"          : last-farm-rps-g
        ,"member-deb-rps"           : member-deb-rps
        ,"pending-member-rewards"   : pending-member-rewards
        ,"fvt-id"                   : fvt-id
        ,"score-entity-id"          : score-entity-id
        ,"dptf-id"                  : dptf-id}
    )

    (defun UDC_FVT|RPS|User:object{AcquisitionSchemasV10.FVT|RPS|User}
        (
            last-rps:decimal
            pending-rewards:decimal
            last-epoch:integer
            below-share:decimal
            user-id:string
            fvt-id:string
            score-entity-id:string
            dptf-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|RPS|User}. <last-epoch> and \
            \ <below-share> are the DOMINANCE_SPLIT pair, 0/0.0 on every other lane kind."
        {"last-rps"         : last-rps
        ,"pending-rewards"  : pending-rewards
        ,"last-epoch"       : last-epoch
        ,"below-share"      : below-share
        ,"user-id"          : user-id
        ,"fvt-id"           : fvt-id
        ,"score-entity-id"  : score-entity-id
        ,"dptf-id"          : dptf-id}
    )

    (defun UDC_FVT|SettleFvtRewards:object{AcquisitionSchemasV10.FVT|SettleFvtRewards}
        (fvt-id:string reward-dptf-ids:[string])
        @doc "Constructor for object{AcquisitionSchemasV10.FVT|SettleFvtRewards} — one URH_FVT|SettleFvtRewardBundle entry."
        {"fvt-id"           : fvt-id
        ,"reward-dptf-ids"  : reward-dptf-ids}
    )

    (defun UDC_FVT|SettleScorePlan:object{AcquisitionSchemasV10.FVT|SettleScorePlan}
        (score-entity-type:integer score-entity-id:string fvt-id:string reward-dptf-ids:[string])
        @doc "Constructor for object{AcquisitionSchemasV10.FVT|SettleScorePlan} — one URC_SettleScorePlanRows entry."
        {"score-entity-type" : score-entity-type
        ,"score-entity-id"   : score-entity-id
        ,"fvt-id"            : fvt-id
        ,"reward-dptf-ids"   : reward-dptf-ids}
    )

    (defun UDC_FVT|ScorePreNzFlag:object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}
        (score-id:string was-nz:bool)
        @doc "Constructor for object{AcquisitionSchemasV10.FVT|ScorePreNzFlag} — pre-SCORE nz snapshot for one employed score."
        {"score-id" : score-id
        ,"was-nz"   : was-nz}
    )

    (defun UDC_FVT|StakeSettleBundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        (
            settle-scores:[string]
            distinct-fvts:[string]
            settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
            pre-nz-flags:[object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}]
            pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}]
        )
        @doc "Constructor for object{AcquisitionSchemasV10.FVT|StakeSettleBundle} — shared phase 2.1 / 2.35 / 2.4 settle scope."
        {"settle-scores"    : settle-scores
        ,"distinct-fvts"    : distinct-fvts
        ,"settle-plans"     : settle-plans
        ,"pre-nz-flags"     : pre-nz-flags
        ,"pre-member-debs"  : pre-member-debs}
    )

    (defun UCk_ScoreEntityLink:string (fvt-id:string score-entity-id:string)
        @doc "Composite key for FVT|T|ScoreEntityLink: fvt-id | score-entity-id."
        (concat [fvt-id BAR score-entity-id])
    )

    (defun UCk_FarmPending:string (fvt-id:string score-entity-id:string)
        @doc "Composite key for FVT|T|PendingMember: fvt-id | score-entity-id."
        (concat [fvt-id BAR score-entity-id])
    )

    (defun UCk_RpsGlobal:string (fvt-id:string dptf-id:string)
        @doc "Composite key for FVT|T|RPS|Global: fvt-id | dptf-id."
        (concat [fvt-id BAR dptf-id])
    )


    (defun UCk_RpsMember:string (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Composite key for FVT|T|RPS|Member: fvt-id | score-entity-id | dptf-id."
        (concat [fvt-id BAR score-entity-id BAR dptf-id])
    )

    (defun UCk_RpsUser:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Composite key for FVT|T|RPS|User: user-id | fvt-id | score-entity-id | dptf-id."
        (concat [user-id BAR fvt-id BAR score-entity-id BAR dptf-id])
    )

    (defun UCk_MemberUserWeight:string (user-id:string fvt-id:string score-entity-id:string)
        @doc "Composite key for FVT|T|MemberUserWeight: user-id | fvt-id | score-entity-id."
        (concat [user-id BAR fvt-id BAR score-entity-id])
    )

    (defun UCk_UserPresence:string (fvt-id:string ouronet-account:string)
        @doc "Composite key for FVT|T|UserPresence: fvt-id | ouronet-id."
        (concat [fvt-id BAR ouronet-account])
    )

    (defun UCk_ForcedFixCount:string (fvt-id:string dptf-id:string user-id:string)
        @doc "Composite key for FVT|T|ForcedFixCount: fvt-id | dptf-id | user-id."
        (concat [fvt-id BAR dptf-id BAR user-id])
    )

    (defun UCk_MultipletFamily:string (token-0-id:string token-1-id:string token-2-id:string)
        @doc "Composite key for FVT|T|MultipletFamily: F | token-0 | token-1 | token-2."
        (concat ["F" BAR token-0-id BAR token-1-id BAR token-2-id])
    )

    (defun UCk_RpsStream:string (fvt-id:string dptf-id:string position:integer)
        @doc "Composite key for FVT|T|RPS|Stream: fvt-id | dptf-id | position."
        (concat [fvt-id BAR dptf-id BAR (int-to-str 10 position)])
    )

    (defun UC_CapToPot:decimal (amount:decimal pot:decimal)
        @doc "<amount>, never more than <pot>, never below zero. THE SOLVENCY CAP. \
            \ A payout is weight x (index - checkpoint) and nothing in that expression consults \
            \ the pot, so the lane can compute more than was ever injected. Measured on mainnet \
            \ 2026-12-05: OuroLpFarm|OURO at -156.499164994671775788496640, having overpaid \
            \ 191.686907837766101012401524 out of sibling lanes through the shared custody \
            \ account. Capped HERE because the collect computes the payout twice (PHASE 1 moves \
            \ tokens, PHASE 5 moves books) and both call this one function. UNDER-PAYS rather \
            \ than aborting; the remainder is preserved by URC_CollectShortfall. \
            \ Full note: rps-design-notes.md 21"
        (if (<= pot 0.0)
            0.0
            (if (> amount pot) pot amount)
        )
    )

    (defun UC_ComputeInjectGainedRps:decimal (reward-amount:decimal denominator:decimal)
        @doc "Pure: Tier-2 G increment for one inject — floor(R / S, CT_FVT_RPS_PREC). UrStoa ≡ floor(stoa/S, STOA_PREC)."
        (if (<= denominator 0.0)
            0.0
            (floor (/ reward-amount denominator) CT_FVT_RPS_PREC)
        )
    )

    (defun UC_EmptyOc:object{IgnisCollectorV4.OutputCumulator} ()
        @doc "Empty OutputCumulator for write-only inject/collect phase slots."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (ref-IGNIS::UDC_EmptyOutputCumulatorV2)
        )
    )

    (defun UC_PerMilleRow:bool (row:[integer])
        @doc "True when `row` is exactly 3 non-negative integers summing to 1000 (a heterogeneous lane split)."
        (and
            (= (length row) 3)
            (and
                (fold (and) true (map (lambda (x:integer) (>= x 0)) row))
                (= (fold (+) 0 row) 1000)
            )
        )
    )

    (defun UC_GasPrice:decimal (full-price:decimal trigger:bool)
        @doc "Full price when live billing is on (trigger=false); 0.0 when the gas toggle zeroes it."
        (if trigger 0.0 full-price)
    )

    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Member mini-vault available-rewards (Tier-1 sweep); 0.0 when absent."
        (with-default-read FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards": 0.0} {"available-rewards" := ar} ar)
    )

    (defun UR_FVT-MV|UnclaimedCount:integer (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Member mini-vault unclaimed-count (users with a live claim); 0 when absent."
        (with-default-read FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"unclaimed-count": 0} {"unclaimed-count" := uc} uc)
    )

    (defun UR_FVT-MV|DormantClaimCount:integer (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Member mini-vault dormant-claim-count: users in this member still OWED but earning \
            \ nothing at the next accrual -- fully unstaked without collecting, or sitting under a \
            \ toggled-off link. 0 when absent. \
            \ \
            \ THE TIER-1 HALF OF THE S1 RESTORE: `unclaimed-count := earning-user-count + this`. \
            \ \
            \ KEY-TESTED: the column is NEWER THAN THE ROWS, and nothing defaults an \
            \ absent FIELD -- not `with-default-read`, not `try`. Read the row as an \
            \ OBJECT and test `contains`. 0 is the correct pre-migration value. Full \
            \ note: rps-design-notes.md 14"
        ;;READ THE ROW, THEN TEST FOR THE KEY. Do not bind it, do not `at` it, do not `try` it.
        (let
            (
                (row:object (try {} (read FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id))))
            )
            (if (contains "dormant-claim-count" row)
                (at "dormant-claim-count" row)
                0)
        )
    )

    (defun UR_FVT-UP|IsPresent:bool (fvt-id:string ouronet-account:string)
        @doc "True while this user holds a live position in ≥1 of the FVT's score-entities; false/absent otherwise."
        (with-default-read FVT|T|UserPresence (UCk_UserPresence fvt-id ouronet-account)
            {"is-present": false} {"is-present" := p} p)
    )

    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string)
        @doc "Inject-forced deb-fix count on this (fvt, reward lane, user) since the user last collected it; 0 absent."
        (with-default-read FVT|T|ForcedFixCount (UCk_ForcedFixCount fvt-id dptf-id user-id)
            {"count": 0} {"count" := c} c)
    )

    (defun UR_FVT|FvtClass:integer (fvt-id:string)
        @doc "Reads fvt-class from FVT row."
        (at "fvt-class" (read FVT|T|RewardAggregate fvt-id ["fvt-class"]))
    )

    (defun UR_FVT|OwnerKonto:string (fvt-id:string)
        @doc "Reads owner-konto from FVT row."
        (at "owner-konto" (read FVT|T|RewardAggregate fvt-id ["owner-konto"]))
    )

    (defun UR_FVT|TotalGhostTvlWeight:decimal (fvt-id:string)
        @doc "Reads total-ghost-tvl-weight (Tier-2 sum S) from FVT row."
        (at "total-ghost-tvl-weight" (read FVT|T|RewardAggregate fvt-id ["total-ghost-tvl-weight"]))
    )

    (defun UR_FVT|TotalBaseScore:decimal (fvt-id:string)
        @doc "Reads total-base-score mirror from FVT row."
        (at "total-base-score" (read FVT|T|RewardAggregate fvt-id ["total-base-score"]))
    )

    (defun UR_FVT|TotalBoostedScore:decimal (fvt-id:string)
        @doc "Reads total-boosted-score mirror from FVT row."
        (at "total-boosted-score" (read FVT|T|RewardAggregate fvt-id ["total-boosted-score"]))
    )

    (defun UR_FVT|TotalDebScore:decimal (fvt-id:string)
        @doc "Reads total-deb-score mirror from FVT row."
        (at "total-deb-score" (read FVT|T|RewardAggregate fvt-id ["total-deb-score"]))
    )

    (defun UR_FVT|TotalNzsCount:integer (fvt-id:string)
        @doc "Reads total-nzs-count mirror from FVT row."
        (at "total-nzs-count" (read FVT|T|RewardAggregate fvt-id ["total-nzs-count"]))
    )

    (defun UR_FVT|EarningLegCount:integer (fvt-id:string)
        @doc "`(user, score-entity)` pairs holding non-zero weight anywhere on this FVT -- the number \
            \ of legs that RECEIVE a share of the next accrual. \
            \ \
            \ NOT `total-nzs-count`, AND THE DIFFERENCE IS NOT COSMETIC. `nzs-count` is per SCORE and \
            \ one member can employ several scores: measured on chain, DHOuroLp employs THREE and the \
            \ same six accounts hold all three, so a sum over employed scores counts one user three \
            \ times for ONE leg. Restoring `unclaimed-count` from such a sum sets it ABOVE the \
            \ collectable legs, the sweep never reaches 1, and the dust accrues exactly as before. \
            \ \
            \ KEY-TESTED: the column is NEWER THAN THE ROWS, and nothing defaults an \
            \ absent FIELD -- not `with-default-read`, not `try`. Read the row as an \
            \ OBJECT and test `contains`. 0 is the correct pre-migration value. Full \
            \ note: rps-design-notes.md 14"
        ;;READ THE ROW, THEN TEST FOR THE KEY. Do not bind it, do not `at` it, do not `try` it.
        ;;The column list is dropped on purpose: naming an absent column in one aborts too.
        (let
            (
                (row:object (try {} (read FVT|T|RewardAggregate fvt-id)))
            )
            (if (contains "earning-leg-count" row)
                (at "earning-leg-count" row)
                0)
        )
    )

    (defun UR_FVT|EnabledRewardCount:integer (fvt-id:string)
        @doc "Reads enabled-reward-count from FVT row."
        (at "enabled-reward-count" (read FVT|T|RewardAggregate fvt-id ["enabled-reward-count"]))
    )

    (defun UR_FVT|MemberLinkCount:integer (fvt-id:string)
        @doc "Reads member-link-count from FVT row (ScoreEntityLink admissions)."
        (at "member-link-count" (read FVT|T|RewardAggregate fvt-id ["member-link-count"]))
    )

    (defun UR_FVT|Mosaic:bool (fvt-id:string)
        @doc "Reads mosaic from FVT row."
        (at "mosaic" (read FVT|T|RewardAggregate fvt-id ["mosaic"]))
    )

    (defun UR_FVT|DsaFamilyId:string (fvt-id:string)
        @doc "THE DSA LANE PIN (PureV39): the multiplet family every reward lane on this delegation vault \
            \ must use, or BAR when this is not a delegation vault. \
            \ `(try {} (read ...))` + `contains` IS THE ONLY IDIOM THAT WORKS HERE. `with-default-read` \
            \ defaults an absent ROW, and the live FVT|T|RewardAggregate rows EXIST -- it is BINDING a \
            \ column they lack that raises, so that spelling would have ABORTED rather than answered BAR. \
            \ Its only caller runs on EVERY C_AddRewardLink, so between the round and the backfill, adding a \
            \ lane to ANY aggregator would have failed. See `_newcolumnsafety.py` for all three traps. \
            \ Full note: rps-design-notes.md 19"
        (let
            (
                (row:object (try {} (read FVT|T|RewardAggregate fvt-id)))
            )
            (if (contains "dsa-family-id" row)
                (at "dsa-family-id" row)
                BAR)
        )
    )

    (defun UR_FVT|DsaUnitScore:integer (fvt-id:string)
        @doc "PureV41 -- the delegation vault's unit score, mirrored from DSA|Template so RPS can \
            \ derive capture without reading four modules forward. 0 when this is not a \
            \ delegation vault. \
            \ \
            \ SAFE TO MIRROR BECAUSE IT CANNOT MOVE: `unit-score` is `[.]` fixed at define and \
            \ no function writes it afterwards. That is exactly the property the thing it \
            \ replaces did NOT have -- capture-weight was a mirror of a QUANTITY, refreshed only \
            \ by paths somebody remembered to wire, and the one nobody wired was the stake. \
            \ \
            \ `contains`-guarded, like every column newer than its rows."
        (let
            (
                (row:object (try {} (read FVT|T|RewardAggregate fvt-id)))
            )
            (if (contains "dsa-unit-score" row)
                (at "dsa-unit-score" row)
                0)
        )
    )

    (defun URC_DelegationQuintessence:decimal (score-entity-id:string)
        @doc "PureV41 -- an agency's live quintessence: the sum of total-base-score over every \
            \ member score of the entity. The SAME quantity `AQP-DSA::URC_AgencyQuintessence` \
            \ returns, computed here because RPS cannot call four modules forward. \
            \ \
            \ TWO COPIES OF ONE SUM, AND THE DUPLICATION IS DELIBERATE rather than overlooked: \
            \ the alternative is for the inject numerator to read a mirror, which is the defect \
            \ this round exists to remove. Both read the SAME rows through the SAME AQP-SCORE \
            \ readers, so they cannot disagree about a value -- only about arithmetic, and \
            \ `dsa-two-agencies` <<2A-45>> asserts they are equal on a live agency."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (+) 0.0
                (map (lambda (sid:string) (ref-SCR::UR_SCR|ScoreTotalBaseScore sid))
                     (ref-SCR::URC_ScoreEntityMemberIds score-entity-id)))
        )
    )

    (defun UR_FVT|MembershipMode:string (fvt-id:string)
        @doc "Reads membership-mode from FVT row."
        (at "membership-mode" (read FVT|T|RewardAggregate fvt-id ["membership-mode"]))
    )

    (defun UR_FVT|SplitMode:string (fvt-id:string)
        @doc "Reads the farm reward-split mode (D1-G2): SPLIT|STAKED (participation, default) | SPLIT|TVL (pool-size). \
            \ Farm (class 0) only consults it at inject; vault/treasury store the default but never read it."
        (at "split-mode" (read FVT|T|RewardAggregate fvt-id ["split-mode"]))
    )


    (defun UR_FVT-SEL|ScoreEntityLink:object{AcquisitionSchemasV10.FVT|ScoreEntityLink} (fvt-id:string score-entity-id:string)
        @doc "Reads ScoreEntityLink row; absent rows read as disabled with farm sentinels via default object."
        ;;ONE read, THEN test for the key -- and the `earning-user-count` BIND that used to sit in
        ;;this `with-default-read` is why this matters more here than anywhere else. A default
        ;;object covers an absent ROW and NOTHING covers an absent COLUMN, so that bind aborted on
        ;;all 13 pre-existing link rows; every other `UR_FVT-SEL|*` reader fans out of this one,
        ;;so it would have taken the entire member surface -- and the migration itself -- with it.
        (let
            (
                (row:object (try {} (read FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id))))
            )
            (if (contains "score-entity-id" row)
                (UDC_FVT|ScoreEntityLink
                    (at "score-entity-type" row)
                    (if (contains "earning-user-count" row) (at "earning-user-count" row) 0)
                    (at "enabled" row)
                    (at "swpair" row)
                    (at "ghost-tvl-weight" row)
                    (at "total-lane-weight" row)
                    (at "delegation" row)
                    (at "capture-units" row)
                    (at "capture-weight" row)
                    (at "oracle-ts" row)
                    (at "fvt-id" row)
                    (at "score-entity-id" row))
                (UDC_FVT|ScoreEntityLink CT_SCORE_ENTITY_SCORE 0 false BAR 0.0 0.0 false 0.0 0.0 STREAM_EPOCH fvt-id score-entity-id))
        )
    )

    (defun UR_FVT-SEL|Enabled:bool (fvt-id:string score-entity-id:string)
        @doc "Reads enabled from ScoreEntityLink row."
        (at "enabled" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string)
        @doc "Reads score-entity-type from ScoreEntityLink row."
        (at "score-entity-type" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|EarningUserCount:integer (fvt-id:string score-entity-id:string)
        @doc "Users with NON-ZERO weight on this member -- the tier-1 earning count. Lane-independent, \
            \ because weight is not per reward token, which is why it lives on the link row rather \
            \ than on the per-lane mini-vault. \
            \ \
            \ KEY-TESTED: the column is NEWER THAN THE ROWS, and nothing defaults an \
            \ absent FIELD -- not `with-default-read`, not `try`. Read the row as an \
            \ OBJECT and test `contains`. 0 is the correct pre-migration value. Full \
            \ note: rps-design-notes.md 14"
        ;;READ THE ROW, THEN TEST FOR THE KEY. Reads the TABLE rather than going through
        ;;`UR_FVT-SEL|ScoreEntityLink`, so this guard stands on its own.
        (let
            (
                (row:object (try {} (read FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id))))
            )
            (if (contains "earning-user-count" row)
                (at "earning-user-count" row)
                0)
        )
    )

    (defun UR_FVT-SEL|Swpair:string (fvt-id:string score-entity-id:string)
        @doc "Reads swpair from ScoreEntityLink row."
        (at "swpair" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|GhostTvlWeight:decimal (fvt-id:string score-entity-id:string)
        @doc "Reads ghost-tvl-weight (W_i) from ScoreEntityLink row."
        (at "ghost-tvl-weight" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|TotalLaneWeight:decimal (fvt-id:string score-entity-id:string)
        @doc "Reads total-lane-weight (Σ w-user) from the ScoreEntityLink row. NOTE since 2026-10-08: this is a \
            \ MAINTAINED MIRROR, no longer the Tier-2 divisor — URC_ScoreEntityMemberTier2Divisor reads the SCORE \
            \ total-deb basis so numerator and divisor share one ledger. Kept for inspection and continuity."
        (at "total-lane-weight" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|Delegation:bool (fvt-id:string score-entity-id:string)
        @doc "DSA: is this member a delegation agency? false for a normal member."
        (at "delegation" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        @doc "DSA: an agency's ideal capacity = min(floor(Q/unit-score), nodes) — the IDEAL inject denominator term. 0.0 for a normal member."
        (at "capture-units" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|CaptureWeight:decimal (fvt-id:string score-entity-id:string)
        @doc "DSA: an agency's uptime-adjusted actual = capture-units × uptime/1000 — the inject NUMERATOR (pre-expiry). 0.0 for a normal member."
        (at "capture-weight" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|OracleTs:time (fvt-id:string score-entity-id:string)
        @doc "DSA: timestamp of the last oracle write for this agency (now − ts > 25h ⇒ expired ⇒ effective capture 0)."
        (at "oracle-ts" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-MUW|ContribWeight:decimal (user-id:string fvt-id:string score-entity-id:string)
        @doc "Reads a farm-triplet user's stored Level-1 weight snapshot; 0.0 when absent."
        (with-default-read FVT|T|MemberUserWeight (UCk_MemberUserWeight user-id fvt-id score-entity-id)
            {"contrib-weight"          : 0.0}
            {"contrib-weight"          := cw}
            cw
        )
    )

    (defun UR_FVT-SEL|FvtId:string (fvt-id:string score-entity-id:string)
        @doc "Reads fvt-id from ScoreEntityLink row."
        (at "fvt-id" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-SEL|ScoreEntityId:string (fvt-id:string score-entity-id:string)
        @doc "Reads score-entity-id from ScoreEntityLink row."
        (at "score-entity-id" (UR_FVT-SEL|ScoreEntityLink fvt-id score-entity-id))
    )

    (defun UR_FVT-RG|RpsGlobal:object{AcquisitionSchemasV10.FVT|RPS|Global} (fvt-id:string dptf-id:string)
        @doc "Reads global RPS row for one reward token; absent rows read as disabled with zeroed rps fields."
        ;;ONE read, THEN test for the key. Same defect as `UR_FVT-SEL|ScoreEntityLink`: the
        ;;`dormant-claim-count` bind that used to sit here aborted on all 11 pre-existing lane
        ;;rows, and every `UR_FVT-RG|*` reader -- reward-enabled, current-rps, available-rewards,
        ;;unclaimed-count -- fans out of this one.
        (let
            (
                (row:object (try {} (read FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id))))
            )
            (if (contains "dptf-id" row)
                (UDC_FVT|RPS|Global
                    (at "reward-enabled" row)
                    (at "current-rps" row)
                    (at "available-rewards" row)
                    (at "unclaimed-count" row)
                    (if (contains "dormant-claim-count" row) (at "dormant-claim-count" row) 0)
                    (at "zombie-rewards" row)
                    (at "segmentation" row)
                    (at "reward-kind" row)
                    (at "multiplet-family-id" row)
                    (at "stream-count" row)
                    (at "stream-last-release" row)
                    (at "stream-unreleased" row)
                    (at "royalty-rewards" row)
                    (at "min-inject-amount" row)
                    ;;GUARDED, for the dormant-claim-count reason recorded above: a lane row
                    ;;written before DOMINANCE_SPLIT existed carries no <epoch>, and a bare `at`
                    ;;would abort every read of all eleven live lanes.
                    (if (contains "epoch" row) (at "epoch" row) 0)
                    (if (contains "below-dptf-id" row) (at "below-dptf-id" row) BAR)
                    (if (contains "above-dptf-id" row) (at "above-dptf-id" row) BAR)
                    (at "fvt-id" row)
                    (at "dptf-id" row))
                (UDC_FVT|RPS|Global false 0.0 0.0 0 0 0.0 false CT_REWARD_KIND_PLAIN BAR 0 STREAM_EPOCH 0.0 0.0 CT_DEFAULT_MIN_INJECT 0 BAR BAR fvt-id dptf-id))
        )
    )

    (defun UR_FVT-RG|BelowDptfId:string (fvt-id:string dptf-id:string)
        @doc "The token the BELOW-dominance share is paid in. BAR unless DOMINANCE_SPLIT. \
            \ GUARDED ON ITS OWN FIELD'S AGE -- see DEFECT-LEDGER 8.55."
        (let ((row:object (UR_FVT-RG|RpsGlobal fvt-id dptf-id)))
            (if (contains "below-dptf-id" row) (at "below-dptf-id" row) BAR))
    )

    (defun UR_FVT-RG|AboveDptfId:string (fvt-id:string dptf-id:string)
        @doc "The token the ABOVE-dominance share is paid in. BAR unless DOMINANCE_SPLIT. \
            \ Guarded on its own field's age (8.55)."
        (let ((row:object (UR_FVT-RG|RpsGlobal fvt-id dptf-id)))
            (if (contains "above-dptf-id" row) (at "above-dptf-id" row) BAR))
    )

    (defun UR_FVT-RG|Epoch:integer (fvt-id:string dptf-id:string)
        @doc "Reads the lane's inject counter -- the newest epoch written to AQP-DOM's history. \
            \ 0 on every lane that is not DOMINANCE_SPLIT, and on one yet to inject. \
            \ Guarded on its own field's age (8.55); AQP-FVT's collect calls it on EVERY lane."
        (let ((row:object (UR_FVT-RG|RpsGlobal fvt-id dptf-id)))
            (if (contains "epoch" row) (at "epoch" row) 0))
    )

    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string)
        @doc "Reads reward-enabled from global RPS row."
        (at "reward-enabled" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|CurrentRps:decimal (fvt-id:string dptf-id:string)
        @doc "Reads current-rps (Tier-2 G) from global RPS row."
        (at "current-rps" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string)
        @doc "The owner's per-lane minimum for ONE injection. ABSENT READS AS 1.0 — the whole \
            \ point of `with-default-read` here: every lane that existed before this table, and \
            \ every lane whose owner never set a floor, answers 1.0 without a migration pass ever \
            \ touching it. A floor exists because `CC_Inject` runs its stale-fix loop regardless \
            \ of amount, so without one a dust injection could force-fix (and, when the owner is \
            \ the injector, force-BILL) an entire membership for a token's smallest unit."
        (at "min-inject-amount" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string)
        @doc "Reads available-rewards from global RPS row."
        (at "available-rewards" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|UnclaimedCount:integer (fvt-id:string dptf-id:string)
        @doc "Reads unclaimed-count from global RPS row."
        (at "unclaimed-count" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|DormantClaimCount:integer (fvt-id:string dptf-id:string)
        @doc "Reads dormant-claim-count from the global RPS row: legs on this lane still OWED but \
            \ earning nothing at the next accrual. \
            \ \
            \ THE GLOBAL HALF OF THE S1 RESTORE: `unclaimed-count := earning-leg-count + this`. It \
            \ exists because the two cannot be derived from one another -- an orphan is absent from \
            \ every stake-side count and is still owed, which is exactly the case the canonical \
            \ `coin` vault removed its `nzs` reset for. \
            \ \
            \ KEY-TESTED: the column is NEWER THAN THE ROWS, and nothing defaults an \
            \ absent FIELD -- not `with-default-read`, not `try`. Read the row as an \
            \ OBJECT and test `contains`. 0 is the correct pre-migration value. Full \
            \ note: rps-design-notes.md 14"
        ;;READ THE ROW, THEN TEST FOR THE KEY. Reads the TABLE rather than going through
        ;;`UR_FVT-RG|RpsGlobal`, so this guard stands on its own.
        (let
            (
                (row:object (try {} (read FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id))))
            )
            (if (contains "dormant-claim-count" row)
                (at "dormant-claim-count" row)
                0)
        )
    )

    (defun UR_FVT-RG|ZombieRewards:decimal (fvt-id:string dptf-id:string)
        @doc "Reads zombie-rewards (escrow-on-empty limbo balance) from the global RPS row; 0.0 when absent."
        (at "zombie-rewards" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|Segmentation:bool (fvt-id:string dptf-id:string)
        @doc "Reads segmentation flag from global RPS row."
        (at "segmentation" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|FvtId:string (fvt-id:string dptf-id:string)
        @doc "Reads fvt-id from global RPS row."
        (at "fvt-id" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|DptfId:string (fvt-id:string dptf-id:string)
        @doc "Reads dptf-id from global RPS row."
        (at "dptf-id" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string)
        @doc "Reads reward-kind from global RPS row."
        (at "reward-kind" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|MultipletFamilyId:string (fvt-id:string dptf-id:string)
        @doc "Reads multiplet-family-id from global RPS row."
        (at "multiplet-family-id" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|StreamCount:integer (fvt-id:string dptf-id:string)
        @doc "Reads stream-count (live linear-release stream positions on this lane; 0 = none) from global RPS row."
        (at "stream-count" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|StreamLastRelease:time (fvt-id:string dptf-id:string)
        @doc "Reads stream-last-release (shared lane drip checkpoint) from global RPS row."
        (at "stream-last-release" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|StreamUnreleased:decimal (fvt-id:string dptf-id:string)
        @doc "Reads stream-unreleased (custodied-but-not-yet-dripped total on this lane) from global RPS row."
        (at "stream-unreleased" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RG|RoyaltyRewards:decimal (fvt-id:string dptf-id:string)
        @doc "DSA: the royalty pool (uptime-shortfall custody) on this lane; 0.0 when absent / non-delegation."
        (at "royalty-rewards" (UR_FVT-RG|RpsGlobal fvt-id dptf-id))
    )

    (defun UR_FVT-RS|Stream:object{AcquisitionSchemasV10.FVT|RPS|Stream} (fvt-id:string dptf-id:string position:integer)
        @doc "Reads one FVT|T|RPS|Stream row (an active stream position). Positions 1..stream-count always exist."
        (read FVT|T|RPS|Stream (UCk_RpsStream fvt-id dptf-id position))
    )

    (defun UR_FVT-MF|MultipletFamily:object{AcquisitionSchemasV10.FVT|MultipletFamily} (multiplet-family-id:string)
        @doc "Reads full MultipletFamily row."
        (read FVT|T|MultipletFamily multiplet-family-id)
    )

    (defun UR_FVT-MF|Token0Id:string (multiplet-family-id:string)
        @doc "Reads token-0-id from MultipletFamily row."
        (at "token-0-id" (read FVT|T|MultipletFamily multiplet-family-id ["token-0-id"]))
    )

    (defun UR_FVT-MF|Token1Id:string (multiplet-family-id:string)
        @doc "Reads token-1-id from MultipletFamily row."
        (at "token-1-id" (read FVT|T|MultipletFamily multiplet-family-id ["token-1-id"]))
    )

    (defun UR_FVT-MF|Token2Id:string (multiplet-family-id:string)
        @doc "Reads token-2-id from MultipletFamily row."
        (at "token-2-id" (read FVT|T|MultipletFamily multiplet-family-id ["token-2-id"]))
    )

    (defun UR_FVT-MF|Ats01Id:string (multiplet-family-id:string)
        @doc "Reads ats-0-1-id from MultipletFamily row."
        (at "ats-0-1-id" (read FVT|T|MultipletFamily multiplet-family-id ["ats-0-1-id"]))
    )

    (defun UR_FVT-MF|Ats12Id:string (multiplet-family-id:string)
        @doc "Reads ats-1-2-id from MultipletFamily row."
        (at "ats-1-2-id" (read FVT|T|MultipletFamily multiplet-family-id ["ats-1-2-id"]))
    )

    (defun UR_FVT-MF|Rank:integer (multiplet-family-id:string)
        @doc "Reads rank (lane count) from MultipletFamily row."
        (at "rank" (read FVT|T|MultipletFamily multiplet-family-id ["rank"]))
    )

    (defun UR_FVT-MF|Active:bool (multiplet-family-id:string)
        @doc "Reads active from MultipletFamily row."
        (at "active" (read FVT|T|MultipletFamily multiplet-family-id ["active"]))
    )

    (defun UR_FVT-MF|MultipletFamilyId:string (multiplet-family-id:string)
        @doc "Reads multiplet-family-id from MultipletFamily row."
        (at "multiplet-family-id" (read FVT|T|MultipletFamily multiplet-family-id ["multiplet-family-id"]))
    )

    (defun UR_FVT-RM|RpsMember:object{AcquisitionSchemasV10.FVT|RPS|Member} (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads member-score RPS row; absent rows read as zero g_i / L_i / pending-member-rewards."
        (with-default-read FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id dptf-id)
            {"last-farm-rps-g"          := g
            ,"member-deb-rps"          := l
            ,"pending-member-rewards"  := ptr
            ,"fvt-id"                   := fid
            ,"score-entity-id"                 := sid
            ,"dptf-id"                  := did}
            (UDC_FVT|RPS|Member g l ptr fid sid did)
        )
    )

    (defun UR_FVT-RM|LastFarmRpsG:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads last-farm-rps-g (g_i) from member RPS row."
        (at "last-farm-rps-g" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RM|MemberDebRps:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads member-deb-rps (L_i) from member RPS row."
        (at "member-deb-rps" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RM|PendingMemberRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads pending-member-rewards from member RPS row."
        (at "pending-member-rewards" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RM|FvtId:string (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads fvt-id from member RPS row."
        (at "fvt-id" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RM|ScoreEntityId:string (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads score-entity-id from member RPS row."
        (at "score-entity-id" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RM|DptfId:string (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads dptf-id from member RPS row."
        (at "dptf-id" (UR_FVT-RM|RpsMember fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|RpsUser:object{AcquisitionSchemasV10.FVT|RPS|User}
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads user RPS row; absent rows read as zero pending and zero last-rps checkpoint."
        (with-default-read FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|User 0.0 0.0 0 0.0 user-id fvt-id score-entity-id dptf-id)
            {"last-rps"         := lr
            ,"pending-rewards"  := pr
            ,"user-id"          := uid
            ,"fvt-id"           := fid
            ,"score-entity-id"         := sid
            ,"dptf-id"          := did}
            ;;THE TWO DOMINANCE FIELDS ARE READ DEFENSIVELY RATHER THAN BOUND, for the reason
            ;;recorded on UR_FVT-RG|RpsGlobal: binding a field pre-existing rows do not carry
            ;;aborts every read of them. It is also why this table needs NO backfill -- 0 / 0.0
            ;;is exactly the state a staker who predates DOMINANCE_SPLIT has.
            (let
                (
                    (raw-row:object
                        (try {} (read FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id))))
                )
                (UDC_FVT|RPS|User lr pr
                    (UR_FVT-RU|BelowLastEpochOf raw-row) (UR_FVT-RU|BelowShareOf raw-row)
                    uid fid sid did))
        )
    )

    (defun UR_FVT-RU|BelowLastEpochOf:integer (row:object)
        @doc "Object-taking helper: <last-epoch> out of a RAW FVT|T|RPS|User row, 0 when the row \
            \ predates the field or is absent. Takes the row, not the key, so the caller reads once."
        (if (contains "last-epoch" row) (at "last-epoch" row) 0)
    )

    (defun UR_FVT-RU|BelowShareOf:decimal (row:object)
        @doc "Object-taking helper: <below-share> out of a RAW FVT|T|RPS|User row, 0.0 when the \
            \ row predates the field or is absent."
        (if (contains "below-share" row) (at "below-share" row) 0.0)
    )

    (defun UR_FVT-RU|LastEpoch:integer (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads last-epoch -- where this user's dominance replay window starts -- from user \
            \ RPS row. Routed through the object-taking helper (8.55)."
        (UR_FVT-RU|BelowLastEpochOf (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|BelowShare:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads below-share -- the Raw share OF pending-rewards -- from user RPS row. The \
            \ Condensed share is always the difference, so the two cannot disagree on the \
            \ total. Routed through the object-taking helper (8.55)."
        (UR_FVT-RU|BelowShareOf (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|LastRps:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads last-rps (user checkpoint vs L_i) from user RPS row."
        (at "last-rps" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|PendingRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads pending-rewards from user RPS row."
        (at "pending-rewards" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|UserId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads user-id from user RPS row."
        (at "user-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|FvtId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads fvt-id from user RPS row."
        (at "fvt-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|ScoreEntityId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads score-entity-id from user RPS row."
        (at "score-entity-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun UR_FVT-RU|DptfId:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Reads dptf-id from user RPS row."
        (at "dptf-id" (UR_FVT-RU|RpsUser user-id fvt-id score-entity-id dptf-id))
    )

    (defun URC_FvtHasScoreEntityLinks:bool (fvt-id:string)
        @doc "True when member-link-count > 0 (cheap row read; preferred over keys/select)."
        (> (UR_FVT|MemberLinkCount fvt-id) 0)
    )

    (defun URC_FvtScoreEntityLinkRowExists:bool (fvt-id:string score-entity-id:string)
        @doc "True when FVT|T|ScoreEntityLink row exists (not default-read absent sentinel)."
        (let
            (
                (trial (try false (read FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )

    (defun URC_FvtRpsGlobalRowExists:bool (fvt-id:string dptf-id:string)
        @doc "True when FVT|T|RPS|Global row exists."
        (let
            (
                (trial (try false (read FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )

    (defun URC_InjectDenominator:decimal (fvt-id:string)
        @doc "POINT READ of the maintained divisor mirrors -- farm total-ghost-tvl-weight, \
            \ vault/treasury total-deb-score. DEFCAP-SAFE, and it has to stay that way: a \
            \ `select` reached from inside a defcap is refused with `Operation disallowed in \
            \ read-only or sys-only mode`, measured 2026-12-05 by making this fresh and \
            \ watching AQP-FULL break. \
            \ \
            \ BOTH MIRRORS HAVE DRIFTED AND NEITHER IS USED TO SPLIT MONEY ANY MORE. The \
            \ inject divides by `URC_InjectDenominatorFresh`; this remains for the gating and \
            \ preview paths that cannot afford a scan. Do NOT reintroduce it into a \
            \ distribution path. \
            \ Full note: rps-design-notes.md 24"
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (UR_FVT|TotalGhostTvlWeight fvt-id)
            (UR_FVT|TotalDebScore fvt-id)
        )
    )

    (defun URC_InjectDenominatorFresh:decimal (fvt-id:string)
        @doc "THE DIVISOR AN INJECTION IS ACTUALLY SPLIT BY, computed fresh at inject: a farm \
            \ sums its enabled members staked STOA value; a vault/treasury sums their deb \
            \ weight -- which is the SAME basis the claims are computed against, so the divisor \
            \ and the claim basis cannot disagree. \
            \ \
            \ IT SCANS, SO IT MAY ONLY BE CALLED FROM A WRITE PATH. `XI_DistributeInjectAmount` \
            \ is the only caller and is not a defcap; inject is an infrequent, bounded operator \
            \ path, which is the same argument `URC_FarmInjectDenominatorFresh` already makes. \
            \ Full note: rps-design-notes.md 24"
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (URC_FarmInjectDenominatorFresh fvt-id)
            (fold (+) 0.0
                (map
                    (lambda (m:string)
                        (URC_ScoreEntityMemberDebWeight (UR_FVT-SEL|ScoreEntityType fvt-id m) m))
                    (URH_FvtEnabledScoreEntityIdsForFvt fvt-id)))
        )
    )

    (defun URC_FarmInjectDenominatorFresh:decimal (fvt-id:string)
        @doc "Split-at-inject farm S computed FRESH (audit LP redesign / Stage 2): sum of each enabled member's \
            \ current staked STOA value (URC_MemberStakedStoaValue). No cache, no sync — the value is base-dependent \
            \ so it must be read at inject. Enumerates members (URD) — inject is an infrequent, bounded operator path. \
            \ DSA: a delegation member contributes its IDEAL capacity (capture-units), NOT its staked value — the \
            \ ideal denominator that lets the uptime shortfall route to royalty (S §4)."
        (let
            (
                (member-ids:[string] (URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
            )
            (fold (+) 0.0
                (map
                    (lambda (score-entity-id:string)
                        (URC_MemberFarmWeight fvt-id
                            (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
                            score-entity-id))
                    member-ids
                )
            )
        )
    )

    (defun URC_MaxStreamLanes:integer (account:string)
        @doc "Max concurrent streamed injects the FVT owner konto may run, by Elite tier (snapshot at inject, D5). \
            \ Smart accounts have no Elite level, so they resolve to their sovereign standard account. \
            \ slots = max(1, (major-1)*7 + minor): everyone gets >= 1, capped at STREAM_MAX_LANES (49 at tier 7.7)."
        (let*
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;; 1. smart account → its controlling sovereign (standard) account; standard account → itself
                (tier-acct:string
                    (if (ref-DALOS::UR_AccountType account)
                        (ref-DALOS::UR_AccountSovereign account)
                        account))
                ;; 2. the stored Elite tier of that account, as major.minor integers
                (major:integer (ref-DALOS::UR_Elite-Tier-Major tier-acct))
                (minor:integer (ref-DALOS::UR_Elite-Tier-Minor tier-acct))
                ;; 3. tier → slot count; NOVICE (major 0) underflows to <1 and is floored to the guaranteed 1
                (slots:integer (+ (* (- major 1) 7) minor))
            )
            (if (< slots 1) 1 slots)
        )
    )

    (defun URC_MemberStakedStoaValue:decimal
        (score-entity-type:integer score-entity-id:string swpair:string)
        @doc "Level-2 farm member weight = the member's STAKED value in wrapped-STOA (audit LP redesign / G2): \
            \ staked LP amount (SCORE total-base) x per-LP STOA value (stoa-value / LP-supply). Uses the \
            \ SWP-maintained stoa-value (cheap point read, refreshed by Talos on every SWP op). 0.0 until users stake. \
            \ Triplet: SUM the three scores' total-base — the hub (boost-link BAR) carries the LP base, the two \
            \ satellites are additive satellites (base 0), so the sum equals the single underlying LP position (mirrors \
            \ URC_ScoreEntityMemberDebWeight's triplet handling; the hub is not necessarily the silver slot)."
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                ;;
                (staked-amount:decimal
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (+
                            (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                            (+
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                                (ref-SCR::UR_SCR|ScoreTotalBaseScore (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                            )
                        )
                        (ref-SCR::UR_SCR|ScoreTotalBaseScore score-entity-id)
                    )
                )
                (lp-supply:decimal (ref-SWP::URC_LpCapacity swpair))
                (per-lp:decimal
                    (if (<= lp-supply 0.0)
                        0.0
                        (/ (ref-SWP::UR_StoaValue swpair) lp-supply)
                    )
                )
            )
            (floor (* staked-amount per-lp) CT_FVT_RPS_PREC)
        )
    )

    (defun URC_UserDominanceFigure:decimal
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string)
        @doc "THE USER'S DOMINANCE FIGURE -- the quantity their own dominance point is compared \
            \ against, and THE ONE PLACE that chooses the basis. It must be in the SAME UNITS \
            \ as the g/cap columns XI_DomScalar feeds the epoch rows, because AQP-DOM divides \
            \ one by the other and cannot see an FVT's class to check. \
            \ CLOSES DEFECT-LEDGER 8.60. V on a farm is a sum of WRAPPED-STOA values while the \
            \ user's figure used to be a raw SCORE, so the two sides of the comparison were in \
            \ different units -- measured ~1,250x apart on the real OuroLpFarm, which is not a \
            \ rounding difference but an opposite answer about whether a holder is above or \
            \ below their point. \
            \ FARM -> A PROPORTIONAL SHARE OF THE MEMBER'S OWN WEIGHT: the user's raw base over \
            \ the member's total base, times whatever URC_MemberFarmWeight says that member is \
            \ worth to the denominator. NOT `base x per-LP STOA`, and the difference is not \
            \ cosmetic. \
            \ (a) A DELEGATION MEMBER HAS NO SWPAIR. Its UR_FVT-SEL|Swpair is the `|` sentinel, \
            \ so pricing per LP reads SWP|Pairs under key `|` and THE WHOLE COLLECT DIES with \
            \ `No value found in table ouronet-ns.SWP_SWP|Pairs for key: |`. \
            \ CustodiansVault-ps_bB-76OYCJ is a class-0 farm whose five members are ALL \
            \ delegations, so this is measured rather than hypothetical -- the UI hit it first, \
            \ on exactly this expression, before the collect path was written. \
            \ (b) IN SPLIT|TVL MODE a member is worth the whole swpair TVL rather than its \
            \ staked part, so a per-LP price would make the figures sum to LESS than V. \
            \ Routing through URC_MemberFarmWeight makes the shares a PARTITION OF V by \
            \ construction -- in every split mode and for every member kind -- because it is \
            \ the SAME expression the denominator is, branch for branch. That is the invariant, \
            \ not a coincidence to re-check at each change. \
            \ ITS UNITS ARE THE MEMBER'S OWN: wrapped STOA for an LP member, delegation CAPTURE \
            \ UNITS for a DSA one, exactly as V mixes the two. \
            \ VAULT -> PRE-DEB BOOSTED score, base + boost (owner ruling 2026-12-03)."
        (let
            (
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
            )
            (if (!= (UR_FVT|FvtClass fvt-id) 0)
                (ref-DOM::URC_ScoreEntityUserBoostedWeight user-id pool-id
                    score-entity-type score-entity-id)
                (let
                    (
                        ;;The member's own total base, triplet-aware. AQP-DOM already carries
                        ;;this expression and RPS has no bytes to spare for a second copy; it
                        ;;is 1 read for one member, 3 for a triplet.
                        (m-base:decimal
                            (ref-DOM::URHC_SumMemberBaseScores
                                [score-entity-id] [score-entity-type]))
                    )
                    (if (<= m-base 0.0)
                        0.0
                        (floor
                            (* (ref-DOM::URC_ScoreEntityUserBaseWeight user-id pool-id
                                   score-entity-type score-entity-id)
                               (/ (URC_MemberFarmWeight fvt-id score-entity-type score-entity-id)
                                  m-base))
                            CT_FVT_RPS_PREC))
                )
            )
        )
    )

    (defun UR_ExternalOracle:bool ()
        @doc "The GLOBAL DSA external-oracle switch (single row). ON (default) ⇒ delegation capture is gated by \
            \ oracle freshness; OFF ⇒ oracling is bypassed and the stored capture-weight is trusted."
        (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
            {"external-oracle" : true} {"external-oracle" := x} x)
    )

    (defun UR_OracleValidity:integer ()
        @doc "The GLOBAL DSA oracle-validity window in seconds (default DSA_ORACLE_TTL = 25h). An oracle write older \
            \ than this captures nothing while external-oracle is ON."
        (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
            {"oracle-validity" : DSA_ORACLE_TTL} {"oracle-validity" := v} v)
    )

    ;;====  FVT|T|MemberCounts  ====
    (defun UR_FVT-MC|Counts:object{AcquisitionSchemasV10.FVT|MemberCounts} (fvt-id:string)
        @doc "Enabled/disabled member counts. A never-written FVT default-reads 0/0, which is \
            \ CORRECT for an FVT with no members and WRONG for the live ones that already have \
            \ some -- which is exactly what URC_FvtMemberCountsCoherent detects and what \
            \ CC_RecomputeMemberCounts repairs. The default is deliberately not clever: a \
            \ guessed-high default would be indistinguishable from a real count."
        (with-default-read FVT|T|MemberCounts fvt-id
            { "enabled-count" : 0, "disabled-count" : 0, "fvt-id" : fvt-id }
            { "enabled-count" := e, "disabled-count" := d, "fvt-id" := f }
            { "enabled-count" : e, "disabled-count" : d, "fvt-id" : f })
    )

    (defun URC_FvtEnabledMemberCount:integer (fvt-id:string)
        @doc "How many members are ENABLED. THE POINT READ the farm-template gate runs instead \
            \ of a scan -- see FVT|MemberCounts for why a scan is not available there. \
            \ Meaningful only when URC_FvtMemberCountsCoherent is true; callers must check."
        (at "enabled-count" (UR_FVT-MC|Counts fvt-id))
    )

    (defun URC_FvtMemberCountsCoherent:bool (fvt-id:string)
        @doc "enabled + disabled = member-link-count. \
            \ \
            \ THE MIRROR CHECKING ITSELF, with a point read and no scan. `member-link-count` is \
            \ maintained independently by XI_AddScoreEntity, so agreement between it and the \
            \ two counters is evidence they have tracked every membership change. Disagreement \
            \ means either they were never initialised (every FVT that predates this table) or \
            \ they have drifted, and the caller cannot tell which -- nor does it need to, \
            \ because the answer is the same: refuse, and run CC_RecomputeMemberCounts. \
            \ \
            \ It cannot prove the counters right -- a +1/-1 pair of compensating errors would \
            \ pass -- and that is worth stating rather than overselling. What it rules out is \
            \ the realistic failure: a write path that forgot to bump one of them."
        (let
            (
                (c:object{AcquisitionSchemasV10.FVT|MemberCounts} (UR_FVT-MC|Counts fvt-id))
            )
            (= (+ (at "enabled-count" c) (at "disabled-count" c))
               (UR_FVT|MemberLinkCount fvt-id))
        )
    )

    ;;====  FVT|T|FarmTemplate  ====
    ;;A NEW TABLE, so an absent row is the honest default and `with-default-read` is CORRECT
    ;;here -- it defaults an absent ROW, which is exactly what an unlatched farm is. The
    ;;`(try {} (read ...))` + `contains` idiom that PureV39/V41/V42 had to retrofit is for an
    ;;absent FIELD on a row that already exists, which cannot arise on a table nothing has
    ;;ever written. Stated because the two look alike and the wrong one aborts on live rows.
    (defun UR_FVT-TPL|Template:object{AcquisitionSchemasV10.FVT|FarmTemplate} (fvt-id:string)
        @doc "The whole template row. BAR exemplar-id = this farm is NOT latched."
        (with-default-read FVT|T|FarmTemplate fvt-id
            { "exemplar-id"       : BAR, "score-entity-type" : 0
            , "precision"         : 0,   "mx-frozen"         : 0.0
            , "mx-sleeping"       : 0.0, "mx-hibernated"     : 0.0
            , "boosted"           : false, "deb-boost"       : false
            , "fvt-id"            : fvt-id }
            { "exemplar-id"       := a, "score-entity-type" := b
            , "precision"         := c, "mx-frozen"         := d
            , "mx-sleeping"       := e, "mx-hibernated"     := f
            , "boosted"           := g, "deb-boost"         := h
            , "fvt-id"            := i }
            { "exemplar-id"       : a, "score-entity-type"  : b
            , "precision"         : c, "mx-frozen"          : d
            , "mx-sleeping"       : e, "mx-hibernated"      : f
            , "boosted"           : g, "deb-boost"          : h
            , "fvt-id"            : i })
    )

    (defun UR_FVT-TPL|ExemplarId:string (fvt-id:string)
        @doc "The member this farm's template was taken FROM, or BAR when unlatched. PROVENANCE \
            \ ONLY -- `UEV_ScoreEntityMatchesTemplate` does NOT read it, because two of the \
            \ exemplar's fields can still move after the latch (`boost-class-link` is [..], \
            \ `deb-boost` is [.t]) and a template that re-read them would change meaning."
        (at "exemplar-id" (UR_FVT-TPL|Template fvt-id))
    )

    (defun URC_FvtIzLatched:bool (fvt-id:string)
        @doc "Is this farm's template pinned? ONE definition of latched, in one place -- the \
            \ admission gate, the re-enable gate, the latch itself and the clear all ask THIS."
        (!= (UR_FVT-TPL|ExemplarId fvt-id) BAR)
    )

    ;;====  FVT|T|PendingMember  ====
    (defun UR_FVT-PND|Pending:object{AcquisitionSchemasV10.FVT|PendingMember}
        (fvt-id:string score-entity-id:string)
        @doc "A registration awaiting the farm owner's decision. BAR registrant = no such row."
        (with-default-read FVT|T|PendingMember (UCk_FarmPending fvt-id score-entity-id)
            { "registrant"        : BAR, "score-entity-type" : 0
            , "swpair"            : BAR, "ghost-weight"      : 0.0
            , "fvt-id"            : fvt-id, "score-entity-id" : score-entity-id }
            { "registrant"        := a, "score-entity-type" := b
            , "swpair"            := c, "ghost-weight"      := d
            , "fvt-id"            := e, "score-entity-id"   := f }
            { "registrant"        : a, "score-entity-type"  : b
            , "swpair"            : c, "ghost-weight"       : d
            , "fvt-id"            : e, "score-entity-id"    : f })
    )

    (defun UR_FVT-PND|Registrant:string (fvt-id:string score-entity-id:string)
        @doc "Who offered this score to this farm, or BAR when nothing is pending."
        (at "registrant" (UR_FVT-PND|Pending fvt-id score-entity-id))
    )

    (defun URC_FvtPendingExists:bool (fvt-id:string score-entity-id:string)
        @doc "Is there a standing registration for this pair?"
        (!= (UR_FVT-PND|Registrant fvt-id score-entity-id) BAR)
    )

    ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L1822 (moved verbatim, not dropped)
    (defun URC_ScoreEntityTemplateFields:object
        (score-entity-type:integer score-entity-id:string)
        @doc "The comparable shape of a score-entity: the fields a latched farm requires its \
            \ members to share. \
            \ \
            \ ANCHOR TO ANCHOR for a triplet (silver -- URC_ScoreEntityAnchorId), not rung by \
            \ rung. `SCR|C>ISSUE-TRIPLET` already forces one owner and one score-class across \
            \ the three, and per-rung divergence cannot reach the between-member split, which is \
            \ denominated in STOA value rather than in score -- MEASURED, farm-mixed-scores \
            \ <<FMS-9>>. Rung-level comparison is therefore a v1 omission with a reason, not an \
            \ oversight. \
            \ \
            \ `boosted` is PRESENCE, not identity: two operators legitimately carry different \
            \ boost classes, and requiring the same one would make the template un-satisfiable \
            \ by anybody but the exemplar's owner. \
            \ \
            \ NO ASSET AND NO lp-denominator. The asset is free BY DESIGN -- every member stakes \
            \ a different LP, which is the entire difference from DSA|Template, where every \
            \ agency stakes the SAME one. `lp-denominator` is already enforced LIVE against the \
            \ farm's common-denominator by UEV_AddScoreEntityScoreContext, and copying a live \
            \ rule into a snapshot is the trap named above."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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

    (defun URC_FarmTemplateFields:object (fvt-id:string)
        @doc "The STORED template in the same shape URC_ScoreEntityTemplateFields returns, so the \
            \ two can be compared whole. Projected field by field rather than returned raw \
            \ because the row also carries `exemplar-id` and `fvt-id`, which are provenance and \
            \ must NOT take part in the comparison."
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

    (defun URH_FvtPendingIdsForFvt:[string] (fvt-id:string)
        @doc "Every score-entity awaiting admission to <fvt-id>. HEAVY -- a `select` over the \
            \ pending table. For the farm owner's queue and nothing on a hot path."
        (map (lambda (r:object{AcquisitionSchemasV10.FVT|PendingMember}) (at "score-entity-id" r))
            (select FVT|T|PendingMember (where "fvt-id" (= fvt-id))))
    )

    (defun URC_MemberEffectiveCapture:decimal (fvt-id:string score-entity-id:string)
        @doc "DSA agency inject NUMERATOR. \
            \   external-oracle OFF  LIVE: floor(Q / unit-score), at full uptime. Nothing stored is read, \
            \                        so a stake earns from the moment it lands. \
            \   external-oracle ON   the member's stored, uptime-adjusted capture-weight, ZEROED when this \
            \                        member's last oracle write has expired (now - oracle-ts > the global \
            \                        oracle-validity, default 25h). A default oracle-ts is always stale, so \
            \                        no entry => 0. \
            \ THE OFF BRANCH MUST NOT READ THE STORED WEIGHT. It did, and nothing on the stake path writes \
            \ it: found on mainnet 2026-11-25, a 10 OURO injection divided by zero weight and went entirely \
            \ to escrow. Nothing failed; nobody earned. Deriving removes the class of defect rather than \
            \ adding another writer. \
            \ Full note: rps-design-notes.md 17"
        (let
            (
                (unit:integer (UR_FVT|DsaUnitScore fvt-id))
            )
            (if (UR_ExternalOracle)
                (if (> (diff-time (at "block-time" (chain-data)) (UR_FVT-SEL|OracleTs fvt-id score-entity-id)) (dec (UR_OracleValidity)))
                    0.0
                    (UR_FVT-SEL|CaptureWeight fvt-id score-entity-id))
                ;;ORACLE OFF -- derived, and `unit` is the only guard needed. A vault that is not
                ;;a delegation vault mirrors 0 and takes this branch to 0.0 without dividing, and
                ;;a non-delegation member never reaches this function at all.
                ;;FULL UPTIME IS IMPLICIT, not multiplied in: `UC_CaptureWeight` is
                ;;units × uptime / 1000, and the design doc's OFF branch specifies uptime = 1000,
                ;;so the weight IS the unit count. Writing `× 1.0` would only invite someone to
                ;;believe a different uptime could apply here.
                (if (<= unit 0)
                    0.0
                    (floor (/ (URC_DelegationQuintessence score-entity-id) (dec unit)) 0))
            )
        )
    )

    (defun URC_MemberEffectiveCaptureUnits:decimal (fvt-id:string score-entity-id:string)
        @doc "A delegation member's IDEAL capacity in whole units -- the inject DENOMINATOR's contribution, \
            \ and the `ideal-i` the uptime shortfall is measured against. \
            \   external-oracle OFF  LIVE: floor(Q / unit-score). Identical to the numerator, so the \
            \                        shortfall is 0 and nothing routes to royalty -- correct, because with \
            \                        no reporter there is no uptime claim to fall short of. \
            \   external-oracle ON   the STORED capture-units: the attested capacity. \
            \ ONE QUANTITY HAD FOUR READERS, each with its own copy of the rule, and PureV41 fixed one -- \
            \ leaving numerator 19 against DENOMINATOR 0 on mainnet, which escrowed every injection and made \
            \ `royalty-i` NEGATIVE at the second site. One function per question; every caller asks. \
            \ Full note: rps-design-notes.md 18"
        (let
            (
                (unit:integer (UR_FVT|DsaUnitScore fvt-id))
            )
            (if (UR_ExternalOracle)
                (UR_FVT-SEL|CaptureUnits fvt-id score-entity-id)
                (if (<= unit 0)
                    0.0
                    (floor (/ (URC_DelegationQuintessence score-entity-id) (dec unit)) 0))
            )
        )
    )

    (defun URC_ResolveScoreEntityGhostWeight:decimal
        (score-entity-type:integer score-entity-id:string fvt-class:integer swpair:string)
        @doc "Farm admission: W_i from SWP::UR_StoaValue(swpair); vault/treasury 0.0."
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (if (= fvt-class 0)
                (ref-SWP::UR_StoaValue swpair)
                0.0
            )
        )
    )

    (defun URC_MemberLevel2Weight:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string)
        @doc "Mode-aware Level-2 W_i for a NON-delegation farm member (D1-G2 dual reward-split). Reads the farm's \
            \ split-mode and returns: SPLIT|STAKED (participation, default) ⇒ the member's STAKED value \
            \ (URC_MemberStakedStoaValue = staked LP amount × per-LP STOA value); SPLIT|TVL (pool-size) ⇒ the whole \
            \ swpair TVL (URC_ResolveScoreEntityGhostWeight at farm class 0 = SWP::UR_StoaValue). Used IDENTICALLY by \
            \ the fresh inject denominator S (URC_FarmInjectDenominatorFresh) and the per-member numerator \
            \ (XI_1|FarmSplitInject / URC_ProjectedIndexAdvance) so member slices always sum to the injected amount. \
            \ A mode switch re-weights only future injects (RPS is checkpoint-based). Delegation members bypass this \
            \ (they weight by capture, not staked value/TVL)."
        (if (= (UR_FVT|SplitMode fvt-id) CT_SPLIT_MODE_TVL)
            (URC_ResolveScoreEntityGhostWeight score-entity-type score-entity-id 0 swpair)
            (URC_MemberStakedStoaValue score-entity-type score-entity-id swpair)
        )
    )

    (defun URC_MemberFarmWeight:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "WHAT ONE FARM MEMBER IS WORTH TO THE INJECT DENOMINATOR -- and since 2026-12-03 \
            \ the ONE expression of it. A DELEGATION member contributes its IDEAL capacity in \
            \ capture-units; every other member contributes its mode-aware Level-2 weight \
            \ (staked WSTOA worth, or the whole swpair TVL in SPLIT|TVL mode). \
            \ FACTORED OUT of URC_FarmInjectDenominatorFresh because a SECOND caller appeared: \
            \ URC_UserDominanceFigure needs the member's weight to compute a user's share OF \
            \ it, and the two must agree BRANCH FOR BRANCH or the per-user figures stop being a \
            \ partition of V. A copy would have agreed on the day it was written and diverged \
            \ at the next branch added to either -- and the divergence is invisible in both \
            \ halves while being wrong in the ratio, which is the whole shape of 8.60. \
            \ THE DELEGATION BRANCH IS DERIVED, NOT STORED (PureV42). It used to read the \
            \ capture mirror, and with the oracle off that mirror is written by nothing on a \
            \ stake -- so S was 0 for a vault whose only member held 19 units and every \
            \ injection took XI_DistributeInjectAmount's ESCROW branch. The caller's name says \
            \ FRESH; this is what makes it so for a delegation member. \
            \ AND IT IS WHY THE BRANCH CANNOT BE SKIPPED: a delegation member has NO swpair -- \
            \ UR_FVT-SEL|Swpair answers the `|` sentinel -- so reaching URC_MemberLevel2Weight \
            \ for one aborts on `No value found in table ouronet-ns.SWP_SWP|Pairs for key: |`."
        (if (UR_FVT-SEL|Delegation fvt-id score-entity-id)
            (URC_MemberEffectiveCaptureUnits fvt-id score-entity-id)
            (URC_MemberLevel2Weight fvt-id score-entity-type score-entity-id
                (UR_FVT-SEL|Swpair fvt-id score-entity-id))
        )
    )

    (defun URC_ScoreEntityMemberDebWeight:decimal
        (score-entity-type:integer score-entity-id:string)
        @doc "Vault/treasury Tier-2 member weight: score total-deb or sum of triplet score totals."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (let
                    (
                        (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                        (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id))
                    )
                    (+
                        (ref-SCR::UR_SCR|ScoreTotalDebScore bronze-id)
                        (+
                            (ref-SCR::UR_SCR|ScoreTotalDebScore silver-id)
                            (ref-SCR::UR_SCR|ScoreTotalDebScore golden-id)
                        )
                    )
                )
                (ref-SCR::UR_SCR|ScoreTotalDebScore score-entity-id)
            )
        )
    )

    (defun URC_ScoreEntityMemberWeight:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Tier-2 member tranche weight: farm ghost W_i; vault/treasury aggregate deb."
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id)
            (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)
        )
    )

    (defun URC_ScoreEntityMemberTier2Divisor:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Tier-2 L_i advance divisor = Σ of the member's scores' total-deb (3 legs for a triplet, its own \
            \ for a singular score). Still a point-read, still no staker scan. \
            \ CHANGED 2026-10-08: true triplets used to divide by the maintained total-lane-weight snapshot while \
            \ their numerator came from the contrib-weight snapshot. Both snapshots were fed by the broken lane \
            \ formula, so both were 0 and the tranche could not move. Now numerator and divisor share the SCORE \
            \ deb basis, which SCORE maintains itself on every stake/unstake/deb-refresh — one basis, no \
            \ second ledger to keep in step. fvt-id is retained in the signature for call-shape stability."
        (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)
    )

    (defun URC_ComputeTripletLanes:object
        (user-id:string pool-id:string triplet-id:string)
        @doc "Per-slot lane weights = each leg's STORED deb-score, read at that leg's OWN aqpool-link. \
            \ `pool-id` is accepted for call-shape symmetry and deliberately IGNORED (each leg owns its pool). \
            \ FIXED 2026-10-08. The previous formula was `silver base-score × that slot's ANK promile`, which \
            \ was wrong three ways: (a) it DROPPED THE BASE — the hub's own lane was base×its-own-promile, so a \
            \ holder with no boosters had w-user = 0 and the member's whole Tier-2 tranche was undistributable; \
            \ (b) it ignored DEB entirely; (c) it assumed the hub is the SILVER slot, which the triplet rules do \
            \ not guarantee (the hub is whichever leg has boost-link = BAR). Reading the stored deb-scores fixes \
            \ all three at once and is slot-agnostic, because SCORE already computes exactly the owner's model: \
            \ the hub row holds (base + its own boost)×deb and an additive-satellite row holds \
            \ (hub base × that satellite's promile)×deb with base 0. Σ lanes is therefore the triplet's whole \
            \ weight, and it equals URC_TripletUserDebSum by construction — same basis as the non-true path."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
                (lane-b:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id))
                (lane-s:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id))
                (lane-g:decimal (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id))
            )
            {"lane-b" : lane-b, "lane-s" : lane-s, "lane-g" : lane-g
            ,"w-user" : (+ lane-b (+ lane-s lane-g))}
        )
    )

    (defun URC_TripletUserLaneWeightLive:decimal
        (user-id:string pool-id:string triplet-id:string)
        @doc "Live w-user for a TRUE triplet = Σ of the three legs' deb-scores. Feeds the contrib-weight \
            \ re-snapshot at stake/unstake (phase 4.6). Since 2026-10-08 BANKING ALSO READS THIS BASIS LIVE \
            \ (via URC_TripletUserDebSum, the identical sum), so the snapshot is a maintained mirror rather \
            \ than the source of truth — no stale snapshot can mis-pay a holder."
        (at "w-user" (URC_ComputeTripletLanes user-id pool-id triplet-id))
    )

    (defun URC_TripletUserDebSum:decimal
        (user-id:string triplet-id:string)
        @doc "Non-true triplet user weight: Σ of the user's deb-score across the 3 bundled scores, each read at \
            \ its own aqpool-link. Matches the non-true divisor (Σ of the 3 scores' total-deb) → conservation."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (bronze-id:string (ref-SCR::UR_SCR|TripletBronzeScoreId triplet-id))
                (silver-id:string (ref-SCR::UR_SCR|TripletSilverScoreId triplet-id))
                (golden-id:string (ref-SCR::UR_SCR|TripletGoldenScoreId triplet-id))
            )
            (+
                (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink bronze-id) bronze-id)
                (+
                    (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id) silver-id)
                    (ref-SCR::UR_U-SCR|UserScoreDebScore user-id (ref-SCR::UR_SCR|ScoreAqpoolLink golden-id) golden-id)
                )
            )
        )
    )

    (defun URC_ScoreEntityUserWeight:decimal
        (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        @doc "Tier-1 user weight (numerator). Branches on the TRUE-TRIPLET flag (any FVT class): true triplet → \
            \ ANY triplet → Σ user deb over the 3 bundled legs; singular score → SCR deb-user. \
            \ CHANGED 2026-10-08: the true-triplet branch used to read the stored contrib-weight SNAPSHOT. Now \
            \ that lanes ARE the legs' deb-scores, Σ lanes ≡ URC_TripletUserDebSum, so the live read is the same \
            \ number with none of the snapshot's staleness surface — and conservation is the non-true argument \
            \ verbatim: Σ over holders of (Σ legs user-deb) = Σ legs total-deb = the divisor. The snapshot is \
            \ still MAINTAINED (XI_SyncTripletLaneWeights) so the columns stay meaningful, but nothing reads it \
            \ to pay anyone, which is why no admin correction tx is needed to recover the zeroed snapshots."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (URC_TripletUserDebSum user-id score-entity-id)
                (ref-SCR::UR_U-SCR|UserScoreDebScore user-id pool-id score-entity-id)
            )
        )
    )

    (defun URC_FvtUserStillPresent:bool (fvt-id:string user-id:string)
        @doc "HEAVY (enumerates the FVT's enabled score-entities — one `select` over ScoreEntityLink): true iff the \
            \ user still holds a nonzero Tier-1 weight in AT LEAST ONE of them. Used by the unstake-side presence \
            \ recompute to decide whether to flip is-present → false. Must run AFTER phase 4 SCORE mutation + phase \
            \ 4.6 lane re-snapshot so the weights reflect the post-unstake state. pool-id is only consulted for \
            \ singular members (BAR for triplets, whose branch ignores it)."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (or) false
                (map
                    (lambda (se-id:string)
                        (let
                            (
                                (se-type:integer (UR_FVT-SEL|ScoreEntityType fvt-id se-id))
                            )
                            (> (URC_ScoreEntityUserWeight user-id fvt-id
                                   (if (= se-type CT_SCORE_ENTITY_TRIPLET) BAR (ref-SCR::UR_SCR|ScoreAqpoolLink se-id))
                                   se-type se-id)
                               0.0)
                        )
                    )
                    (URH_FvtEnabledScoreEntityIdsForFvt fvt-id)
                )
            )
        )
    )

    (defun URC_ResolveEmployedScoreEntity:object
        (score-id:string)
        @doc "Map employed SCR score-id to score-entity-type + score-entity-id for RPS banking."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (if (ref-SCR::UR_SCR|ScoreTriplet score-id)
                {"score-entity-type" : CT_SCORE_ENTITY_TRIPLET
                ,"score-entity-id"   : (ref-SCR::UR_SCR|ScoreTripletId score-id)}
                {"score-entity-type" : CT_SCORE_ENTITY_SCORE
                ,"score-entity-id"   : score-id}
            )
        )
    )

    (defun URC_MultipletFamilyExists:bool (multiplet-family-id:string)
        @doc "True when FVT|T|MultipletFamily row exists."
        (let
            (
                (trial (try false (read FVT|T|MultipletFamily multiplet-family-id)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )

    (defun URC_FvtResolveClass:integer (fvt-id:string)
        @doc "Probe FVT|T row: returns fvt-class, or -1 when the row is absent (read failure)."
        (try -1 (UR_FVT|FvtClass fvt-id))
    )

    (defun URC_FvtExists:bool (fvt-id:string)
        @doc "True when fvt-id is an issued FVT|T row (class resolves ≠ -1)."
        (!= (URC_FvtResolveClass fvt-id) -1)
    )

    (defun URC_FvtHasEnabledRewardToken:bool (fvt-id:string)
        @doc "True when FVT|T.enabled-reward-count > 0. Counter maintained by C_AddRewardLink (+1 on add) \
            \ and C_ToggleRewardLink (±1 on reward-enabled flip). Returns false when FVT row absent."
        (> (try 0 (UR_FVT|EnabledRewardCount fvt-id)) 0)
    )

    (defun URC_ScoreFvtStakeReady:bool (score-id:string)
        @doc "True when employed score maps to enabled ScoreEntityLink on issued FVT with ≥1 reward DPTF."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (entity:object (URC_ResolveEmployedScoreEntity score-id))
                (fvt-id:string (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                (score-entity-id:string (at "score-entity-id" entity))
            )
            (fold (and) true
                [
                    (!= fvt-id BAR)
                    (URC_FvtExists fvt-id)
                    (UR_FVT-SEL|Enabled fvt-id score-entity-id)
                    (URC_FvtHasEnabledRewardToken fvt-id)
                ]
            )
        )
    )

    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string)
        @doc "True when pool has ≥1 employed score and every employed score passes URC_ScoreFvtStakeReady. \
            \ Used by FVT|C>TRUE-FUNGIBLE-STAKE-FLOW."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                ;;
                (employed-ids:[string] (ref-AQP::URC_PoolActiveScoreIds pool-id))
            )
            (if (= (length employed-ids) 0)
                false
                (fold (and) true
                    (map (lambda (score-id:string) (URC_ScoreFvtStakeReady score-id)) employed-ids)
                )
            )
        )
    )

    (defun URC_SettleEligibleEmployedScores:[string] (employed-ids:[string])
        @doc "Employed scores that run phase 2.1 settle — fvt-link≠BAR and parent ScoreEntityLink enabled."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (filter
                (lambda (score-id:string)
                    (let
                        (
                            (fvt-link:string (ref-SCR::UR_SCR|ScoreFvtLink score-id))
                            (entity:object (URC_ResolveEmployedScoreEntity score-id))
                            (score-entity-id:string (at "score-entity-id" entity))
                        )
                        (fold (and) true
                            [
                                (!= score-entity-id BAR)
                                (!= fvt-link BAR)
                                (UR_FVT-SEL|Enabled fvt-link score-entity-id)
                            ]
                        )
                    )
                )
                employed-ids
            )
        )
    )

    (defun URC_SettleDistinctFvtLinks:[string] (settle-scores:[string])
        @doc "Internal: distinct SCR|ScoreFvtLink values for settle-scores — one FVT entity counted once for IGNIS and settle scope."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (distinct
                ;; map: settle-eligible scores → SCR fvt-link (dedupe for URD bundle scope)
                (map
                    (lambda (score-id:string)
                        (ref-SCR::UR_SCR|ScoreFvtLink score-id)
                    )
                    settle-scores
                )
            )
        )
    )

    (defun URC_FvtRewardDptfIdsFromBundle:[string]
        (fvt-id:string fvt-reward-bundle:[object{AcquisitionSchemasV10.FVT|SettleFvtRewards}])
        @doc "Internal: cheap bundle lookup (filter ≤7 rows) on URH_FVT|SettleFvtRewardBundle — avoids repeat select when scores share FVT."
        (at "reward-dptf-ids"
            (at 0
                (filter
                    (lambda (row:object{AcquisitionSchemasV10.FVT|SettleFvtRewards})
                        (= (at "fvt-id" row) fvt-id)
                    )
                    fvt-reward-bundle
                )
            )
        )
    )

    (defun URC_FvtRpsUserRowExists:bool
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Internal: true when FVT|T|RPS|User row exists (UrStoa UR_URV|IzAccount try-read pattern)."
        (let
            (
                (trial (try false (read FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )

    (defun URC_FvtRpsMemberRowExists:bool
        (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Internal: true when FVT|T|RPS|Member row exists."
        (let
            (
                (trial (try false (read FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id))))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )

    (defun URC_FvtTier1IndexRps:decimal
        (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Internal: Tier-1 accrual index vs user last-rps. Farm (class 0): L_i on RPS|Member. \
            \ Vault/treasury (class 1/2): UrStoa single-tier — global G on RPS|Global (README vault simplification)."
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (UR_FVT-RM|MemberDebRps fvt-id score-entity-id dptf-id)
            (UR_FVT-RG|CurrentRps fvt-id dptf-id)
        )
    )

    (defun URC_UserTier1AvailableRewards:decimal
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string deb-user:decimal)
        @doc "Internal: UrStoa URC_AvailableRewards — pending + floor(deb×(index−last_rps), reward DPTF decimals). \
            \ index = L_i (farm) or G (vault/treasury). deb-user is pre-2.3 OLD SCR deb-score."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (current-pending:decimal (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id))
                (last-rps:decimal (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id))
                (index-rps:decimal (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id))
                (reward-prec:integer (ref-DPTF::UR_Decimals dptf-id))
                (diff-rps:decimal (- index-rps last-rps))
                (gained:decimal (floor (* deb-user diff-rps) reward-prec))
            )
            (+ current-pending gained)
        )
    )

    (defun URC_UserOwnClaimable:decimal
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        @doc "What THIS user has accrued on this lane, with NO last-claimant sweep: \
            \ pending + floor(deb x (index - last-rps)). \
            \ NAMED, AND NOT INLINE, BECAUSE TWO CALLERS NEED THE SAME NUMBER AND ONE OF THEM \
            \ IS THE DOMINANCE SPLIT. URC_CollectClaimableRewards uses it as the guard on both \
            \ sweep branches; XI_1|DominanceSplitPay needs it because <payout> is NOT this \
            \ figure on a sweep -- see that function. A second copy of the derivation is how the \
            \ two would drift, and the drift would be invisible: both are decimals in the same \
            \ units and both are correct answers to DIFFERENT questions."
        (URC_UserTier1AvailableRewards user-id fvt-id score-entity-id reward-dptf-id
            (URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id))
    )

    (defun URC_CollectClaimableRewards:decimal
        (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "UrStoa claimable with the two-tier last-claimant sweep (M1/#10): if this is the last user globally \
            \ (global unclaimed-count 1) → pay the whole global available-rewards (sweeps the remainder); else, \
            \ FARMS ONLY (class 0, two-tier L_i), if last user in this member (member unclaimed-count 1) → pay the \
            \ member's available-rewards (sweeps the tier-1 floor dust); else the normal floored pending + \
            \ weight×(index−last_rps). The member branch is FARM-ONLY: vault/treasury (class≠0) are single-tier \
            \ (global G), their member mini-vault is never funded (inject bumps only the global pool), so their \
            \ dust is swept by the gc==1 global branch — taking the member branch there would pay 0 (audit R2 \
            \ regression fix: treasury single-staker-per-member had gc>1 ∧ mc==1 → paid the empty member vault). \
            \ Amounts in token-0 (ATS base); the ladder converts downstream and is itself dust-free."
        (let
            (
                (mc:integer (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id reward-dptf-id))
                (gc:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
            )
            ;;THE GUARD IS THE CALLER'S OWN CLAIMABLE, and it has been wrong twice in opposite directions.
            ;;Both sweep branches once tested ONLY a counter -- `gc`, `mc` -- which are properties of the
            ;;VAULT and of the MEMBER and say nothing about the CALLER: an exited account collected another
            ;;account's sweep. The replacement `deb-user > 0` was then too NARROW under S1, refusing a
            ;;dormant last claimant that is legitimately owed. The claimable is the figure this function
            ;;already computes, so reader and writer agree by construction rather than by cross-reference.
            ;;Full note: rps-design-notes.md 2
            (let
                (
                    (own:decimal
                        (URC_UserOwnClaimable patron pool-id fvt-id score-entity-type
                            score-entity-id reward-dptf-id))
                )
                ;;CAPPED AT WHAT THE LANE ACTUALLY HOLDS. See UC_CapToPot for why this is the
                ;;only place it can be done.
                (UC_CapToPot
                    (if (and (= gc 1) (> own 0.0))
                        (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id)
                        (if (fold (and) true
                                [(= (UR_FVT|FvtClass fvt-id) 0) (= mc 1) (> own 0.0)])
                            (UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id)
                            own
                        )
                    )
                    (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id))
            )
        )
    )

    (defun URC_CollectShortfall:decimal
        (patron:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        @doc "What a collect RIGHT NOW would leave UNPAID -- own claimable minus what the lane \
            \ can fund. 0 on every solvent lane, which is every lane every day. \
            \ EXISTS SO A CAP CANNOT BECOME A THEFT: the collect resets pending to 0 and \
            \ advances last-rps, which together say `paid in full`. After a CAPPED payout that \
            \ reset would delete the difference. PHASE 2 writes THIS instead, so a short lane \
            \ DEFERS rather than cancels. Clamped at 0 -- a sweep branch can pay more than own. \
            \ MUST be bound before any write and threaded, never re-derived. \
            \ Full note: rps-design-notes.md 22"
        (let
            (
                (own:decimal
                    (URC_UserOwnClaimable patron pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
                (paid:decimal
                    (URC_CollectClaimableRewards patron pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
            )
            (if (> own paid) (- own paid) 0.0)
        )
    )

    (defun URC_ReleasableToNow:decimal (fvt-id:string dptf-id:string)
        @doc "Read-only: the total a drip would release RIGHT NOW across the lane's active streams — rate*elapsed \
            \ floored to the token's decimals, or the exact remainder for a finished stream. Mirrors XI_ReleaseStream's \
            \ per-stream rel WITHOUT writes (for URC_LiveClaimable / URC_StreamStatus). 0.0 when no stream is active."
        (let
            (
                (count:integer (UR_FVT-RG|StreamCount fvt-id dptf-id))
            )
            (if (= count 0)
                0.0
                (let*
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                        (now:time (at "block-time" (chain-data)))
                        (last:time (UR_FVT-RG|StreamLastRelease fvt-id dptf-id))
                        (reward-dec:integer (ref-DPTF::UR_Decimals dptf-id))
                    )
                    (fold
                        (lambda (acc:decimal idx:integer)
                            (let*
                                (
                                    (s:object{AcquisitionSchemasV10.FVT|RPS|Stream} (UR_FVT-RS|Stream fvt-id dptf-id idx))
                                    (remaining:decimal (- (at "amount" s) (at "released" s)))
                                    (rel:decimal
                                        (if (>= now (at "finish" s))
                                            remaining
                                            (let
                                                (
                                                    (by-rate:decimal (floor (* (at "rate" s) (diff-time now last)) reward-dec))
                                                )
                                                (if (> by-rate remaining) remaining by-rate)
                                            )))
                                )
                                (+ acc rel)
                            ))
                        0.0
                        (enumerate 1 count))
                ))
        ))

    (defun URC_ProjectedIndexAdvance:decimal
        (fvt-id:string score-entity-type:integer score-entity-id:string dptf-id:string releasable:decimal)
        @doc "Read-only: the Tier-1 index (L_i / G) advance that distributing `releasable` right now would produce \
            \ (for URC_LiveClaimable). VAULT/TREASURY: floor(releasable / total-deb-score, 48). FARM: member-slice = \
            \ floor(releasable × member-STOA-weight / S, reward-dec), then floor(member-slice / member-deb-divisor, 48) \
            \ — mirrors XI_1|FarmSplitInject (ignores the rare pending-member ptr flush). Uses UC_ComputeInjectGainedRps. \
            \ \
            \ THE MEMBER WEIGHT COMES FROM URC_MemberFarmWeight, AND IT MUST. Corrected 2026-12-03: \
            \ this read URC_MemberLevel2Weight with UR_FVT-SEL|Swpair inline, which is the \
            \ expression URC_MemberFarmWeight was FACTORED OUT OF on 2026-12-03 precisely so every \
            \ caller would branch identically. Two callers were moved then and this third was not. \
            \ \
            \ IT ABORTED ON EVERY DELEGATION MEMBER. A delegation has no swpair — the reader \
            \ answers the `|` sentinel — so the inline form died on `No value found in table \
            \ ouronet-ns.SWP_SWP|Pairs for key: |`. CustodiansVault-ps_bB-76OYCJ is a class-0 farm \
            \ whose five members are ALL delegations, so URC_LiveClaimable, and with it \
            \ AQP-EVCT::URHC_BuildEvictPlans and every UI claimable read, failed outright for it. \
            \ Found 2026-12-03 by the VaultRewardsEvictor cronoton, whose 13th step is that vault. \
            \ \
            \ AND IT WAS A PARTITION BUG BEFORE IT WAS A CRASH, which is the half that would have \
            \ stayed invisible. S here is URC_FarmInjectDenominatorFresh — a fold over \
            \ URC_MemberFarmWeight — so a numerator built from a DIFFERENT expression than the \
            \ denominator's own terms stops the member slices from summing to the injected amount. \
            \ On a farm with no delegation member the two forms agree and nothing shows; mix one \
            \ in, or change either branch, and they diverge silently. Same shape as DEFECT-LEDGER \
            \ 8.60, and the same remedy: one expression, reached by every caller."
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (let*
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (reward-dec:integer (ref-DPTF::UR_Decimals dptf-id))
                    (s-farm:decimal (URC_FarmInjectDenominatorFresh fvt-id))
                    (w-i:decimal (URC_MemberFarmWeight fvt-id score-entity-type score-entity-id))
                    (member-slice:decimal (if (> s-farm 0.0) (floor (/ (* releasable w-i) s-farm) reward-dec) 0.0))
                    (total-deb:decimal (URC_ScoreEntityMemberTier2Divisor fvt-id score-entity-type score-entity-id))
                )
                (if (> total-deb 0.0) (floor (/ member-slice total-deb) CT_FVT_RPS_PREC) 0.0)
            )
            (UC_ComputeInjectGainedRps releasable (URC_InjectDenominator fvt-id))))

    (defun URC_LiveClaimable:decimal
        (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string dptf-id:string)
        @doc "Read-only PROJECTION of the user's claimable INCLUDING stream time vested up to now (drips the lane in \
            \ memory, no writes): pending + floor(deb-user × (projected-index − last-rps), reward-dec), where \
            \ projected-index = current index + URC_ProjectedIndexAdvance(releasable-to-now). Lets the UI show accrual \
            \ ticking with no tx. Uses the NORMAL per-user path — for the last-claimant dust-sweep edge the real \
            \ collect pays the whole available-rewards, so this slightly under-estimates there (a UI hint, not a promise)."
        (let*
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (reward-dec:integer (ref-DPTF::UR_Decimals dptf-id))
                (deb-user:decimal (URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id))
                (releasable:decimal (URC_ReleasableToNow fvt-id dptf-id))
                (proj-index:decimal
                    (+ (URC_FvtTier1IndexRps fvt-id score-entity-id dptf-id)
                       (URC_ProjectedIndexAdvance fvt-id score-entity-type score-entity-id dptf-id releasable)))
                (pending:decimal (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id))
                (last-rps:decimal (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id))
            )
            (+ pending (floor (* deb-user (- proj-index last-rps)) reward-dec))
        ))

    (defun URC_SettleScorePlanRows:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
        (settle-scores:[string] fvt-reward-bundle:[object{AcquisitionSchemasV10.FVT|SettleFvtRewards}])
        @doc "Distinct score-entity settle plans — triplet members collapse to one triplet-id plan."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (entity-ids:[string]
                    (distinct
                        (map
                            (lambda (score-id:string)
                                (at "score-entity-id" (URC_ResolveEmployedScoreEntity score-id))
                            )
                            settle-scores
                        )
                    )
                )
            )
            (map
                (lambda (score-entity-id:string)
                    (let
                        (
                            (probe-score:string
                                (if (= (take 2 score-entity-id) "T|")
                                    (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                                    score-entity-id
                                )
                            )
                            (fvt-id:string (ref-SCR::UR_SCR|ScoreFvtLink probe-score))
                        )
                        (UDC_FVT|SettleScorePlan
                            (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
                            score-entity-id
                            fvt-id
                            (URC_FvtRewardDptfIdsFromBundle fvt-id fvt-reward-bundle)
                        )
                    )
                )
                entity-ids
            )
        )
    )

    (defun URC_UserScoreTripleIsNonZero:bool (beneficiary-id:string pool-id:string score-id:string)
        @doc "Internal: true when SCR|T|UserScore base, boosted, or deb is > 0 for (beneficiary, pool, score)."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (or) false
                [
                    (> (ref-SCR::UR_U-SCR|UserScoreBaseScore beneficiary-id pool-id score-id) 0.0)
                    (> (ref-SCR::UR_U-SCR|UserScoreBoostedScore beneficiary-id pool-id score-id) 0.0)
                    (> (ref-SCR::UR_U-SCR|UserScoreDebScore beneficiary-id pool-id score-id) 0.0)
                ]
            )
        )
    )

    (defun URC_PreScoreWasNonZeroForScore:bool
        (pre-nz-flags:[object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}] score-id:string)
        @doc "Internal: lookup was-nz from pre-SCORE snapshot for one score-id."
        (fold (or) false
            (map
                (lambda (flag:object{AcquisitionSchemasV10.FVT|ScorePreNzFlag})
                    (if (= (at "score-id" flag) score-id)
                        (at "was-nz" flag)
                        false
                    )
                )
                pre-nz-flags
            )
        )
    )

    (defun URC_SettlePlanEmployedScoreIds:[string] (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
        @doc "Employed SCR score-ids for nz/unclaimed probes — triplet plans expand to bronze/silver/golden."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (entity-type:integer (at "score-entity-type" plan))
                (entity-id:string (at "score-entity-id" plan))
            )
            (if (= entity-type CT_SCORE_ENTITY_TRIPLET)
                [
                    (ref-SCR::UR_SCR|TripletBronzeScoreId entity-id)
                    (ref-SCR::UR_SCR|TripletSilverScoreId entity-id)
                    (ref-SCR::UR_SCR|TripletGoldenScoreId entity-id)
                ]
                [entity-id]
            )
        )
    )

    (defun URC_BuildPreScoreNzFlags:[object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}]
        (beneficiary-id:string pool-id:string settle-scores:[string])
        @doc "Pre-SCORE nz snapshot per employed score-id."
        (map
            (lambda (score-id:string)
                (UDC_FVT|ScorePreNzFlag score-id (URC_UserScoreTripleIsNonZero beneficiary-id pool-id score-id))
            )
            settle-scores
        )
    )

    (defun URC_StakeAnyPendingOnFvtRewardLine:bool
        (
            beneficiary-id:string
            fvt-id:string
            reward-dptf-id:string
            plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
        )
        @doc "Internal: true when user has pending-rewards > 0 on any employed score for (fvt, reward-dptf)."
        (fold (or) false
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (> (UR_FVT-RU|PendingRewards beneficiary-id fvt-id (at "score-entity-id" plan) reward-dptf-id) 0.0)
                )
                plans
            )
        )
    )

    (defun URC_SettleStakePendingIgnis:decimal (settle-scores:[string] distinct-fvts:[string])
        @doc "Internal: phase 2.1 settle IGNIS from precomputed lists (C_*StakeFlow / URHC_BuildStakeSettleBundle). \
            \ ignis|biggest × |settle-scores| + ignis|medium × Σ enabled-reward-count over distinct-fvts."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (medium:decimal (ref-IGNIS::UC_IgnisLeg "tier-medium"))
                (reward-tokens:integer
                    (fold (+) 0
                        ;; map: distinct FVT entities (sum enabled-reward-count for IGNIS medium leg)
                        (map
                            (lambda (fvt-id:string)
                                (try 0 (UR_FVT|EnabledRewardCount fvt-id))
                            )
                            distinct-fvts
                        )
                    )
                )
            )
            (+
                (* (dec (length settle-scores)) biggest)
                (* medium (dec reward-tokens))
            )
        )
    )

    (defun URC_BookStakeUnclaimedIgnis:decimal (distinct-fvts:[string])
        @doc "Internal: IGNIS for XI_BookStakeUnclaimedCounts — ignis|medium × |distinct-fvts|."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (* (ref-IGNIS::UC_IgnisLeg "tier-medium") (dec (length distinct-fvts)))
        )
    )

    (defun URC_CheckpointStakeRpsIgnis:decimal ()
        @doc "Internal: IGNIS for XI_CheckpointStakeRps — flat 2 × ignis|biggest."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
            )
            (* 2.0 (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
        )
    )

    (defun URC_FvtMemberDebNeedsFix:bool
        (fvt-id:string user-id:string score-entity-type:integer score-entity-id:string)
        @doc "True iff (user, member) is deb-stale — the exact condition XI_FixUserMemberDeb acts on. Shared by \
            \ the sweep scan so scan and fix never disagree. \
            \ CHANGED 2026-10-08: this used to return false for TRUE triplets, on the premise that their lanes \
            \ were deb-INDEPENDENT. That premise died with the lane fix — every triplet weight is now a deb-score \
            \ — and leaving the exemption would have made a true triplet the one member kind a DEB change could \
            \ never refresh. The exemption is therefore gone and ALL members are deb-based."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (triplet:bool (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
            )
            (if triplet
                (fold (or) false
                    [ (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id)) (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id))
                      (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)) (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                      (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id)) (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id)) ])
                (ref-SCR::URC_U-SCR|UserScoreDebStale user-id (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id) score-entity-id))
        )
    )

    (defun URC_FvtUserHasStaleMemberIn:bool (fvt-id:string user-id:string members:[string])
        @doc "True iff the user has ≥1 deb-stale member among the PRE-COMPUTED `members` (the FVT's enabled \
            \ score-entity-ids — user-INVARIANT). Lets a bulk scan compute the member list ONCE and reuse it for \
            \ every present user, instead of re-scanning FVT|T|ScoreEntityLink per user (the accidental \
            \ O(users × member-table) blow-up). Per-member work is point reads only."
        (fold (or) false
            (map
                (lambda (m:string) (URC_FvtMemberDebNeedsFix fvt-id user-id (UR_FVT-SEL|ScoreEntityType fvt-id m) m))
                members))
    )

    (defun URC_FvtUserHasStaleMember:bool (fvt-id:string user-id:string)
        @doc "True iff the user has ≥1 deb-stale member in the FVT. Single-user convenience (does one member \
            \ scan); BULK callers must use URC_FvtUserHasStaleMemberIn with a hoisted member list."
        (URC_FvtUserHasStaleMemberIn fvt-id user-id (URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
    )

    (defun URC_FvtUserStaleMemberCountIn:integer (fvt-id:string user-id:string members:[string])
        @doc "Count of the user's deb-stale members among the PRE-COMPUTED `members` — the 2e forced-fix \
            \ increment. Hoisted-member twin of URC_FvtUserStaleMemberCount (no per-user member re-scan)."
        (fold (+) 0
            (map
                (lambda (m:string) (if (URC_FvtMemberDebNeedsFix fvt-id user-id (UR_FVT-SEL|ScoreEntityType fvt-id m) m) 1 0))
                members))
    )

    (defun URC_FvtSweepTotalPresent:integer (score-ids:[string])
        @doc "Total present holders across every FVT member employing the swept boost-class = the paginated \
            \ recompute-set size for CC_SweepBegin. Read-only; sweep-in-progress keeps URH_FvtPresentUsers fixed \
            \ across the CC-batch's txs. FVT-local twin of MTX-AQP::URC_SweepTotalPresent (the defpact's copy) — \
            \ both fold the SAME URH_FvtPresentUsers, so they agree by construction."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (fold (+) 0
                (map
                    (lambda (sid:string) (length (URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids))
        )
    )

    (defun UR_FVT-AF|FeePerMille:integer (fvt-id:string score-entity-id:string)
        @doc "A delegation member's operator fee-per-mille (0 when unset ⇒ no split)."
        (with-default-read FVT|T|AgencyFee (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"fee-per-mille" : 0} {"fee-per-mille" := f} f)
    )

    (defun UR_FVT-AF|Operator:string (fvt-id:string score-entity-id:string)
        @doc "A delegation member's operator konto (BAR when unset)."
        (with-default-read FVT|T|AgencyFee (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"operator-konto" : BAR} {"operator-konto" := o} o)
    )

    (defun UR_FVT-QS|Mode:string (fvt-id:string dptf-id:string)
        @doc "A MULTIPLET_BASE reward's quality-split mode (HOMOGENEOUS when unset ⇒ unchanged lane→one-token routing)."
        (with-default-read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id)
            {"mode" : CT_REWARD_MODE_HOMOGENEOUS} {"mode" := m} m)
    )

    (defun UR_FVT-QS|BronzeSplit:[integer] (fvt-id:string dptf-id:string)
        @doc "Heterogeneous bronze-lane split [to-t0 to-t1 to-t2] per-mille."
        (at "bronze-split" (read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id) ["bronze-split"]))
    )

    (defun UR_FVT-QS|SilverSplit:[integer] (fvt-id:string dptf-id:string)
        @doc "Heterogeneous silver-lane split [to-t0 to-t1 to-t2] per-mille."
        (at "silver-split" (read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id) ["silver-split"]))
    )

    (defun UR_FVT-QS|GoldSplit:[integer] (fvt-id:string dptf-id:string)
        @doc "Heterogeneous gold-lane split [to-t0 to-t1 to-t2] per-mille."
        (at "gold-split" (read FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id) ["gold-split"]))
    )

    (defun URH_FvtPresentUsers:[string] (fvt-id:string)
        @doc "HEAVY (one `select` over the small purpose-built presence table): all ouronet-ids currently marked \
            \ present in this FVT. Used by the fresh/checked inject + anchor sweeps to enumerate an FVT's users \
            \ without scanning RPS|User. Stale `true` rows are harmless (consumer no-ops on zero-weight)."
        (map (at "ouronet-id")
            (select FVT|T|UserPresence ["ouronet-id"]
                (and? (where "fvt-id" (= fvt-id)) (where "is-present" (= true)))
            )
        )
    )

    (defun URH_FVT-RG|EnabledRewardRows:[string] (fvt-id:string)
        @doc "Expensive read: enabled reward dptf-ids for one fvt-id (FVT|T|RPS|Global.reward-enabled true). \
            \ Prefer URH_FVT|SettleFvtRewardBundle when resolving multiple distinct FVTs in one tx."
        (map
            (lambda (row:object)
                (at "dptf-id" row)
            )
            (select FVT|T|RPS|Global ["dptf-id"]
                (and?
                    (where "fvt-id" (= fvt-id))
                    (where "reward-enabled" (= true))
                )
            )
        )
    )

    (defun URH_FVT|SettleFvtRewardBundle:[object{AcquisitionSchemasV10.FVT|SettleFvtRewards}] (distinct-fvts:[string])
        @doc "Expensive read: ONE select on FVT|T|RPS|Global for all distinct-fvts, then group to SettleFvtRewards rows. \
            \ Not N× URH_FVT-RG|EnabledRewardRows — single table pass per C_*StakeFlow."
        (let
            (
                (flat-rows:[object]
                    (if (= (length distinct-fvts) 0)
                        []
                        (select FVT|T|RPS|Global ["fvt-id" "dptf-id"]
                            (and?
                                (where "reward-enabled" (= true))
                                (where "fvt-id" (lambda (fid:string) (contains fid distinct-fvts)))
                            )
                        )
                    )
                )
            )
            ;; map: distinct FVT entities → object{AcquisitionSchemasV10.FVT|SettleFvtRewards} (filter flat-rows; no second select)
            (map
                (lambda (fvt-id:string)
                    (UDC_FVT|SettleFvtRewards fvt-id
                        (map
                            (lambda (row:object)
                                (at "dptf-id" row)
                            )
                            (filter
                                (lambda (row:object)
                                    (= (at "fvt-id" row) fvt-id)
                                )
                                flat-rows
                            )
                        )
                    )
                )
                distinct-fvts
            )
        )
    )

    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string)
        @doc "Expensive read: enabled score-entity-ids for one FVT — inject/collect ghost-TV lazy sync scope."
        (map
            (lambda (row:object)
                (at "score-entity-id" row)
            )
            (select FVT|T|ScoreEntityLink ["score-entity-id"]
                (and?
                    (where "fvt-id" (= fvt-id))
                    (where "enabled" (= true))
                )
            )
        )
    )

    (defun URHC_BuildInjectScorePlans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}] (fvt-id:string)
        @doc "Enabled ScoreEntityLinks on FVT × enabled reward dptf-ids — ghost TVL lazy-sync scope."
        (let
            (
                (reward-dptf-ids:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
                (score-entity-ids:[string] (URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
            )
            (map
                (lambda (score-entity-id:string)
                    (UDC_FVT|SettleScorePlan
                        (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
                        score-entity-id
                        fvt-id
                        reward-dptf-ids
                    )
                )
                score-entity-ids
            )
        )
    )

    (defun URHC_BuildStakeSettleBundle:object
        (pool-id:string beneficiary-id:string)
        @doc "Internal: one URH_FVT|SettleFvtRewardBundle per C_*StakeFlow pass — reuse in phases 2.1, 2.35, and 2.4. \
            \ pre-nz-flags snapshot beneficiary nz state before SCORE."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                ;;
                (employed-ids:[string] (ref-AQP::URC_PoolActiveScoreIds pool-id))
                (settle-scores:[string] (URC_SettleEligibleEmployedScores employed-ids))
                (distinct-fvts:[string] (URC_SettleDistinctFvtLinks settle-scores))
                (fvt-reward-bundle:[object{AcquisitionSchemasV10.FVT|SettleFvtRewards}] (URH_FVT|SettleFvtRewardBundle distinct-fvts))
                (settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}] (URC_SettleScorePlanRows settle-scores fvt-reward-bundle))
                (pre-nz-flags:[object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}]
                    (URC_BuildPreScoreNzFlags beneficiary-id pool-id settle-scores)
                )
                ;; M2/#11: pre-SCORE live deb-weight per settled member, so phase 4.6 can delta the vault
                ;; total-deb mirror over only the touched members (no scan).
                (pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}]
                    (map
                        (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                            {"fvt-id"            : (at "fvt-id" plan)
                            ,"score-entity-type" : (at "score-entity-type" plan)
                            ,"score-entity-id"   : (at "score-entity-id" plan)
                            ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight
                                                       (at "score-entity-type" plan) (at "score-entity-id" plan))}
                        )
                        settle-plans
                    )
                )
            )
            (UDC_FVT|StakeSettleBundle settle-scores distinct-fvts settle-plans pre-nz-flags pre-member-debs)
        )
    )

    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string)
        @doc "HEAVY sweep scan (M3 #12): the FVT's present users who have ≥1 deb-stale member — the exact set that \
            \ CC_Inject / the MTX|n|C_Inject defpact / CCp_InjectFixChunk must fix before injecting. Computes the \
            \ FVT's enabled members ONCE and reuses it across every present user (was O(users × ScoreEntityLink \
            \ scan) — the per-user re-scan a 50-user scale probe measured at ~2M gas; now O(scan + users))."
        (let
            (
                (members:[string] (URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
            )
            (filter (lambda (u:string) (URC_FvtUserHasStaleMemberIn fvt-id u members)) (URH_FvtPresentUsers fvt-id))
        )
    )

    (defun URCi_Inject:object{IgnisCollectorV4.OutputCumulator} (op-key:string fvt-id:string output:[string])
        @doc "Gas leg (konto = FVT owner) for the inject family. The ops sharing it have \
            \ DIFFERENT component costs (CC_Inject 21 / CC_InjectStream 5 / \
            \ CC_InjectFinalize 7 / MTX-AQP|2|CC_Inject 11), so the caller passes its \
            \ TALOS OP KEY down through the XE_/XI_ inject boundary."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice op-key "aqp-inject")
                (UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
        ))

    (defun URC_StakeScoreDeltaSum:decimal (pool-id:string)
        @doc "Phase-4 leg: Σ SCORE.URC_StakeScoreDeltaIgnisUnit over POOL.URC_PoolActiveScoreIds (raw, ungated)."
        (fold (+) 0.0
            (map (lambda (sid:string) (AQP-SCORE.URC_StakeScoreDeltaIgnisUnit sid))
                 (AQP-POOL.URC_PoolActiveScoreIds pool-id)))
    )

    (defun UEV_TrueFungibleStakeOwnerAccount (owner-id:string)
        @doc "Recipe cap: owner-id must be an activated Ouronet account (signer proof in AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists owner-id)
        )
    )

    (defun UEV_TrueFungibleStakeBeneficiaryAccount (beneficiary-id:string)
        @doc "Recipe cap: beneficiary must exist and be an activated standard (non-principal) Ouronet account."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::UEV_EnforceAccountExists beneficiary-id)
            (ref-DALOS::UEV_EnforceAccountType beneficiary-id false)
        )
    )

    (defun UEV_TrueFungibleStakeNotReserved (dptf-id:string)
        @doc "Recipe cap §4a: reject R| reserved leg — not covered by TFT::C_Transfer in phase 1."
        (enforce (not (= (take 2 dptf-id) "R|")) "Reserved DPTF (R|) cannot be staked")
    )

    (defun UEV_AddRewardLinkContext
        (fvt-id:string reward-dptf-id:string reward-kind:string multiplet-family-id:string)
        @doc "C_AddRewardLink admission: one RPS|Global row per (fvt, dptf). multiplet-family-id BAR = plain-only metadata; \
            \ F|… registers ladder for triplet-anchor collect (score anchors still plain). Kind derived in C_AddRewardLink."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                ;;
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
            )
            (enforce
                (not (URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id))
                "Reward link row already exists for this FVT and DPTF"
            )
                        (if (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE)
                (let ((ignore:bool true))
                ;;FIXED 2026-09-12: the BAR check is HOISTED out of the fold below.
                ;;`fold` takes an already-built list, so every element is evaluated before `and` ever
                ;;runs (verified: (fold (and) true [false (enforce false "X")]) raises X). The third
                ;;element, `UR_FVT-MF|Active`, is a bare `read` of FVT|T|MultipletFamily -- so a BAR
                ;;family id aborted with `No value found in table ... for key: |` before the enforce
                ;;below could be consulted, and the sentence written for exactly that input never
                ;;arrived. Being false in element ONE saved nothing, which is the whole trap.
                ;;Checking it first, on its own, is what makes both messages reachable.
                (enforce
                    (!= multiplet-family-id BAR)
                    "MULTIPLET_BASE reward requires a MultipletFamily id, not BAR"
                )
                (enforce
                    (fold (and) true
                        [
                            (URC_MultipletFamilyExists multiplet-family-id)
                            (UR_FVT-MF|Active multiplet-family-id)
                            (= reward-dptf-id (UR_FVT-MF|Token0Id multiplet-family-id))
                        ]
                    )
                    "MULTIPLET_BASE reward requires active MultipletFamily with reward-dptf-id = token-0-id"
                ))
                ;;THE ELSE-ARM IS "NOT A LADDER", AND IT NOW HAS TWO INHABITANTS. It used to read
                ;;"must be PLAIN", which was the same statement as "not MULTIPLET_BASE" while PLAIN
                ;;was the only other kind. DOMINANCE_SPLIT makes those two different sentences, and
                ;;the one that is still true is the one about the FAMILY: a non-ladder lane of any
                ;;kind carries BAR, because a family id only means anything to the ladder collect.
                (enforce
                    (and
                        (or (= reward-kind CT_REWARD_KIND_PLAIN)
                            (= reward-kind CT_REWARD_KIND_DOMINANCE_SPLIT))
                        (= multiplet-family-id BAR))
                    "A non-ladder lane must be PLAIN or DOMINANCE_SPLIT with multiplet-family-id BAR"
                )
            )
            ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L2980 (moved verbatim, not dropped)
            (let ((pin:string (UR_FVT|DsaFamilyId fvt-id)))
                (enforce
                    (fold (or) false
                        [
                            (= pin BAR)
                            (= reward-kind CT_REWARD_KIND_PLAIN)
                            (= multiplet-family-id pin)
                        ]
                    )
                    "Delegation vault: every MULTIPLET_BASE lane must use the family the vault was defined with"
                )
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DPTF::UEV_id reward-dptf-id)
        )
    )

    (defun UEV_QualitySplitContext
        (fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        @doc "C_SetQualitySplit admission: the reward link must exist and be MULTIPLET_BASE with an active family \
            \ (the split only means anything for a triplet ladder). mode in {HOMOGENEOUS, HETEROGENEOUS}. In \
            \ HETEROGENEOUS mode each lane row is [to-t0 to-t1 to-t2] of exactly 3 non-negative per-mille weights \
            \ summing to 1000; HOMOGENEOUS ignores the rows. Owner-gated."
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                ;;
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
                (heterogeneous:bool (= mode CT_REWARD_MODE_HETEROGENEOUS))
            )
            ;; 1) the reward link must exist and be a MULTIPLET_BASE triplet ladder
            (enforce (URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            ;;FIXED 2026-09-12, same shape as UEV_AddRewardLinkContext above: the reward-kind test is
            ;;HOISTED out of the fold. A PLAIN link carries a BAR family id, and the fold's third
            ;;element hard-reads FVT|T|MultipletFamily with it -- so a PLAIN link aborted on the raw
            ;;table key instead of being told it is not a MULTIPLET ladder.
            (enforce
                (= (UR_FVT-RG|RewardKind fvt-id reward-dptf-id) CT_REWARD_KIND_MULTIPLET_BASE)
                "Quality split requires a MULTIPLET_BASE reward"
            )
            (enforce
                (fold (and) true
                    [
                        (URC_MultipletFamilyExists (UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                        (UR_FVT-MF|Active (UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                    ]
                )
                "Quality split requires a MULTIPLET_BASE reward with an active MultipletFamily"
            )
            ;; 2) mode is one of the two known modes
            (enforce
                (or (= mode CT_REWARD_MODE_HOMOGENEOUS) heterogeneous)
                "mode must be HOMOGENEOUS or HETEROGENEOUS"
            )
            ;; 3) in heterogeneous mode each lane row = 3 non-negative per-mille weights summing to 1000
            (if heterogeneous
                (enforce
                    (fold (and) true
                        [
                            (UC_PerMilleRow bronze-split)
                            (UC_PerMilleRow silver-split)
                            (UC_PerMilleRow gold-split)
                        ]
                    )
                    "Each lane split must be [to-t0 to-t1 to-t2] non-negative per-mille summing to 1000"
                )
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
        )
    )

    (defun WI_FvtRewardAggregate:string
        (fvt-id:string row:object{AcquisitionSchemasV10.FVT|RewardAggregate})
        @doc "Insert FVT|T|RewardAggregate row (issue only) — reward aggregates (#75 B' Stage 1)."
        (require-capability (SECURE))
        (insert FVT|T|RewardAggregate fvt-id row)
    )

    (defun WU_Fvt|DsaUnitScore:string (fvt-id:string dsa-unit-score:integer)
        @doc "Write the DSA unit-score mirror (PureV41). Set ONCE by C_DefineDelegationVault."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"dsa-unit-score": dsa-unit-score})
    )
    (defun WU_Fvt|DsaFamilyId:string (fvt-id:string dsa-family-id:string)
        @doc "Write the DSA lane pin (PureV39). Set ONCE by C_DefineDelegationVault; nothing \
            \ clears it, because a delegation vault does not stop being one. require SECURE."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"dsa-family-id": dsa-family-id})
    )
    (defun WU_Fvt|OwnerKonto:string
        (fvt-id:string owner-konto:string)
        @doc "Update owner-konto on FVT|T."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"owner-konto": owner-konto})
    )

    (defun WU_Fvt|TotalGhostTvlWeight:string
        (fvt-id:string total-ghost-tvl-weight:decimal)
        @doc "Update total-ghost-tvl-weight (farm S) on FVT|T."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"total-ghost-tvl-weight": total-ghost-tvl-weight})
    )

    (defun WU_Fvt|TotalDebScore:string
        (fvt-id:string total-deb-score:decimal)
        @doc "Update total-deb-score mirror on FVT|T (vault/treasury inject denominator reporting)."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"total-deb-score": total-deb-score})
    )

    (defun WU_Fvt|EarningLegCount:string
        (fvt-id:string earning-leg-count:integer)
        @doc "Update earning-leg-count on FVT|T -- the `(user, member)` legs that receive a share of \
            \ the next accrual. Written at the stake/unstake membership transition, never derived."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"earning-leg-count": earning-leg-count})
    )

    (defun WU_Fvt|EnabledRewardCount:string
        (fvt-id:string enabled-reward-count:integer)
        @doc "Update enabled-reward-count on FVT|T."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"enabled-reward-count": enabled-reward-count})
    )

    (defun WU_Fvt|MemberLinkCount:string
        (fvt-id:string member-link-count:integer)
        @doc "Update member-link-count on FVT|T (C_AddScoreEntity / SetMosaic gate)."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"member-link-count": member-link-count})
    )

    (defun WU_Fvt|Mosaic:string
        (fvt-id:string mosaic:bool)
        @doc "Update mosaic on FVT|T (C_SetMosaic only when no member links)."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"mosaic": mosaic})
    )

    (defun WU2_Fvt|MosaicPolicy:string
        (fvt-id:string mosaic:bool membership-mode:string)
        @doc "Update mosaic and membership-mode together (C_SetMosaic)."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"mosaic": mosaic, "membership-mode": membership-mode})
    )

    (defun WU_Fvt|MembershipMode:string
        (fvt-id:string membership-mode:string)
        @doc "Lock membership-mode on first non-mosaic admission."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"membership-mode": membership-mode})
    )

    (defun WU_Fvt|SplitMode:string
        (fvt-id:string split-mode:string)
        @doc "Update the farm reward-split mode on FVT|T (C_SetSplitMode; farm-only, freely mutable)."
        (require-capability (SECURE))
        (update FVT|T|RewardAggregate fvt-id {"split-mode": split-mode})
    )

    (defun WI_ScoreEntityLink:string
        (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.FVT|ScoreEntityLink})
        @doc "Insert FVT|T|ScoreEntityLink full row (C_AddScoreEntity admission)."
        (require-capability (SECURE))
        (insert FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) row)
    )

    (defun WU_ScoreEntityLink|Enabled:string
        (fvt-id:string score-entity-id:string enabled:bool)
        @doc "Update enabled on FVT|T|ScoreEntityLink."
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"enabled": enabled})
    )

    (defun WU_MemberCounts:string (fvt-id:string enabled-count:integer disabled-count:integer)
        @doc "Set both member counters. `write`, not `update`: the row does not exist for any FVT \
            \ predating this table, and the first membership change after the upgrade must \
            \ create it rather than abort."
        (require-capability (SECURE))
        (write FVT|T|MemberCounts fvt-id
            { "enabled-count" : enabled-count
            , "disabled-count" : disabled-count
            , "fvt-id" : fvt-id })
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_BumpMemberCounts:string (fvt-id:string d-enabled:integer d-disabled:integer)
        @doc "Move both counters by a delta each. ONE function for every site that changes \
            \ membership or enablement, so the pair can only ever be moved together."
        (require-capability (SECURE))
        (let
            (
                (c:object{AcquisitionSchemasV10.FVT|MemberCounts} (UR_FVT-MC|Counts fvt-id))
            )
            (WU_MemberCounts fvt-id
                (+ (at "enabled-count" c) d-enabled)
                (+ (at "disabled-count" c) d-disabled))
        )
    )

    (defun WU_FarmTemplate:string
        (fvt-id:string row:object{AcquisitionSchemasV10.FVT|FarmTemplate})
        @doc "Write the farm template (CC_LatchFarmTemplate). `write`, NOT `insert`: the first \
            \ version used insert and argued a row could only exist if the gate was bypassed. \
            \ False -- C_ClearFarmTemplate BLANKS the row (Pact cannot delete), so a cleared farm \
            \ still has one, and re-latching died on \"Value already found while in Insert mode\". \
            \ The invariant is `exemplar-id = BAR`, not \"no row\"."
        (require-capability (SECURE))
        (write FVT|T|FarmTemplate fvt-id row)
    )

    (defun WU_FarmTemplate|Clear:string (fvt-id:string)
        @doc "Return the farm to unlatched. BLANKED TO THE SENTINEL, NOT DELETED, because Pact \
            \ cannot delete a row -- so \"unlatched\" has two representations (no row, or \
            \ exemplar-id BAR) which UR_FVT-TPL|Template unifies into one. That unification is \
            \ why URC_FvtIzLatched is a named function rather than an inline comparison."
        (require-capability (SECURE))
        (with-read FVT|T|FarmTemplate fvt-id { "fvt-id" := f }
            (write FVT|T|FarmTemplate fvt-id
                { "exemplar-id"       : BAR, "score-entity-type" : 0
                , "precision"         : 0,   "mx-frozen"         : 0.0
                , "mx-sleeping"       : 0.0, "mx-hibernated"     : 0.0
                , "boosted"           : false, "deb-boost"       : false
                , "fvt-id"            : f }))
    )

    (defun WU_PendingMember:string
        (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.FVT|PendingMember})
        @doc "Write a pending registration (C_RegisterScoreEntity, stranger branch). \
            \ \
            \ `write`, NOT `insert`, AND THE SAME MISTAKE WAS MADE TWICE. This shipped with \
            \ `insert`, on the false premise that a key is written once. Pact CANNOT DELETE A \
            \ ROW, so `WU_PendingMember|Clear` blanks to the BAR sentinel and the key \
            \ SURVIVES -- so re-registering a score that was once rejected or withdrawn died \
            \ on *Value already found while in Insert mode*. \
            \ \
            \ ITS SIBLING `WU_FarmTemplate` HAD THE IDENTICAL BUG, found and fixed the same \
            \ way during PureV44: clear blanks, re-latch died on insert. That one was caught \
            \ because a test re-latched. This one survived V44 because nothing ever dropped a \
            \ pending row -- V44 wired the only drop to the admit path, and an admitted score \
            \ can never be re-registered, so the collision was UNREACHABLE. The insert bug and \
            \ the missing exit were one omission wearing two faces. \
            \ \
            \ Found 2026-11-26 by `farm-mixed-scores` <<FT-33>>, the first assertion that ever \
            \ rejected a registration and then re-registered it."
        (require-capability (SECURE))
        (write FVT|T|PendingMember (UCk_FarmPending fvt-id score-entity-id) row)
    )

    (defun WU_PendingMember|Clear:string (fvt-id:string score-entity-id:string)
        @doc "Clear a pending registration -- on admission, or on the registrant withdrawing it. \
            \ Blanked to the BAR sentinel rather than deleted (Pact has no row delete), which \
            \ `URC_FvtPendingExists` reads as absent exactly like a row that never existed."
        (require-capability (SECURE))
        (write FVT|T|PendingMember (UCk_FarmPending fvt-id score-entity-id)
            { "registrant"        : BAR, "score-entity-type" : 0
            , "swpair"            : BAR, "ghost-weight"      : 0.0
            , "fvt-id"            : fvt-id, "score-entity-id" : score-entity-id })
    )

    (defun WU_ScoreEntityLink|GhostTvlWeight:string
        (fvt-id:string score-entity-id:string ghost-tvl-weight:decimal)
        @doc "Update ghost-tvl-weight (W_i) on FVT|T|ScoreEntityLink."
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"ghost-tvl-weight": ghost-tvl-weight})
    )

    (defun WU_ScoreEntityLink|TotalLaneWeight:string
        (fvt-id:string score-entity-id:string total-lane-weight:decimal)
        @doc "Update total-lane-weight (farm-triplet Level-1 divisor Σ w-user) on FVT|T|ScoreEntityLink."
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"total-lane-weight": total-lane-weight})
    )

    (defun WU_ScoreEntityLink|Capture:string
        (fvt-id:string score-entity-id:string capture-units:decimal capture-weight:decimal oracle-ts:time)
        @doc "DSA: set an agency's capture fields (ideal capacity, uptime-adjusted actual, last-oracle timestamp) on FVT|T|ScoreEntityLink."
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"capture-units": capture-units, "capture-weight": capture-weight, "oracle-ts": oracle-ts})
    )

    (defun WU_ScoreEntityLink|Delegation:string
        (fvt-id:string score-entity-id:string delegation:bool)
        @doc "DSA: flip a member to (or from) a delegation agency on FVT|T|ScoreEntityLink."
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id) {"delegation": delegation})
    )

    (defun WW_MemberUserWeight:string
        (user-id:string fvt-id:string score-entity-id:string contrib-weight:decimal)
        @doc "Upsert farm-triplet per-user Level-1 weight snapshot (w-user at last stake/unstake)."
        (require-capability (SECURE))
        (write FVT|T|MemberUserWeight (UCk_MemberUserWeight user-id fvt-id score-entity-id)
            {"contrib-weight"          : contrib-weight
            ,"user-id"                 : user-id
            ,"fvt-id"                  : fvt-id
            ,"score-entity-id"         : score-entity-id})
    )

    (defun WU_MemberVault|AvailableRewards:string
        (fvt-id:string score-entity-id:string dptf-id:string available-rewards:decimal)
        @doc "Set member mini-vault available-rewards (upsert; preserves unclaimed-count)."
        (require-capability (SECURE))
        (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards"       : available-rewards
            ,"unclaimed-count"         : (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id dptf-id)
            ,"dormant-claim-count"     : (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
            ,"fvt-id"                  : fvt-id
            ,"score-entity-id"         : score-entity-id
            ,"dptf-id"                 : dptf-id})
    )

    (defun WU_MemberVault|UnclaimedCount:string
        (fvt-id:string score-entity-id:string dptf-id:string direction:bool)
        @doc "Increment (true) / decrement (false, floored at 0) the member mini-vault unclaimed-count (upsert)."
        (require-capability (SECURE))
        (let
            (
                (old-uc:integer (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id dptf-id))
            )
            (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
                {"unclaimed-count"     : (if direction (+ old-uc 1) (if (> old-uc 0) (- old-uc 1) 0))
                ,"dormant-claim-count" : (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
                ,"available-rewards"   : (UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
                ,"fvt-id"              : fvt-id
                ,"score-entity-id"     : score-entity-id
                ,"dptf-id"             : dptf-id})
        )
    )

    (defun WW_UserPresence:string (fvt-id:string ouronet-account:string is-present:bool)
        @doc "Upsert the user's presence flag for this FVT (SECURE). Add-only true on stake; recomputed false on \
            \ the unstake that drops the user's last position."
        (require-capability (SECURE))
        (write FVT|T|UserPresence (UCk_UserPresence fvt-id ouronet-account)
            {"is-present"  : is-present
            ,"fvt-id"      : fvt-id
            ,"ouronet-id"  : ouronet-account})
    )

    (defun WU_FvtForcedFixCount|Add:string (fvt-id:string dptf-id:string user-id:string n:integer)
        @doc "Add n forced-fixes to (fvt, reward lane, user) — called by the enforced inject when it un-stales the \
            \ user's scores. No-op when n≤0. Upsert (SECURE)."
        (require-capability (SECURE))
        (if (<= n 0)
            "no forced fixes to record"
            (write FVT|T|ForcedFixCount (UCk_ForcedFixCount fvt-id dptf-id user-id)
                {"count"    : (+ (UR_FVT-FFC|Count fvt-id dptf-id user-id) n)
                ,"fvt-id"   : fvt-id
                ,"dptf-id"  : dptf-id
                ,"user-id"  : user-id})
        )
    )

    (defun WU_FvtForcedFixCount|Zero:string (fvt-id:string dptf-id:string user-id:string)
        @doc "Zero the forced-fix count for (fvt, reward lane, user) after the penalty has been charged at collect (SECURE)."
        (require-capability (SECURE))
        (write FVT|T|ForcedFixCount (UCk_ForcedFixCount fvt-id dptf-id user-id)
            {"count"    : 0
            ,"fvt-id"   : fvt-id
            ,"dptf-id"  : dptf-id
            ,"user-id"  : user-id})
    )

    (defun WI_MultipletFamily:string
        (multiplet-family-id:string row:object{AcquisitionSchemasV10.FVT|MultipletFamily})
        @doc "Insert FVT|T|MultipletFamily full row (C_IssueMultipletFamily only)."
        (require-capability (SECURE))
        (insert FVT|T|MultipletFamily multiplet-family-id row)
    )

    (defun WI_RpsGlobal:string
        (fvt-id:string dptf-id:string row:object{AcquisitionSchemasV10.FVT|RPS|Global})
        @doc "Insert FVT|T|RPS|Global full row (C_AddRewardLink admission)."
        (require-capability (SECURE))
        (insert FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) row)
    )

    (defun WU_RpsGlobal|RewardEnabled:string
        (fvt-id:string dptf-id:string reward-enabled:bool)
        @doc "Update reward-enabled on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"reward-enabled": reward-enabled})
    )


    (defun WU_RpsGlobal|MinInjectAmount:string
        (fvt-id:string dptf-id:string min-inject-amount:decimal)
        @doc "Update min-inject-amount on FVT|T|RPS|Global. Gates FUTURE injections only — it is \
            \ checked at the door and touches no accrued state, so a change re-settles nothing."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"min-inject-amount": min-inject-amount})
    )

    (defun WU_RpsGlobal|CurrentRps:string
        (fvt-id:string dptf-id:string current-rps:decimal)
        @doc "Update current-rps (Tier-2 G) on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"current-rps": current-rps})
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_DomOpenEpoch:integer (fvt-id:string reward-dptf-id:string)
        @doc "Opens the next dominance epoch and returns it; 0 on every other lane kind. Bumped \
            \ BEFORE the rows are written, so it always names the newest row. require SECURE."
        (require-capability (SECURE))
        (if (!= (UR_FVT-RG|RewardKind fvt-id reward-dptf-id) CT_REWARD_KIND_DOMINANCE_SPLIT)
            0
            (let
                (
                    (e:integer (+ 1 (UR_FVT-RG|Epoch fvt-id reward-dptf-id)))
                )
                (WU_RpsGlobal|Epoch fvt-id reward-dptf-id e)
                e
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by URC_FarmInjectDenominatorFresh
    (defun XI_DomScalar:decimal (fvt-id:string)
        @doc "THE FVT VALUE V -- the dominance DENOMINATOR, not the dominance point. \
            \ FARM: fresh staked-STOA sum, floored at CT_DOM_FARM_FLOOR. VAULT: fresh PRE-DEB \
            \ BOOSTED total (base + boost) across enabled members, no floor. CT_DOM_NO_POINT \
            \ when below either floor, which is the sentinel AQP-DOM reads to mean `no \
            \ dominance point existed for this inject`. \
            \ THE NAME IS WRONG AND CANNOT BE FIXED, so read this instead of it. It is declared \
            \ on AcquisitionRewardPerShareV16, which is LIVE, and a deployed Pact interface \
            \ cannot be edited -- not its signatures and not its text. Changing the name would \
            \ bump the interface and cascade through AQP-FVT (86 references), AQP-EVCT, \
            \ TS02-C3 and two AppReads, for a rename. The signature is unchanged, so every \
            \ caller and the interface itself are untouched; only what the number MEANS moved. \
            \ WHY V AND NOT g, 2026-12-03. The dominance point g and its 800-permille ceiling \
            \ are BOTH functions of V through ladders that live in AQP-DOM, so AQP-DOM derives \
            \ both at write time from this one primitive (see AQP-DOM::XE_WriteEpoch). Sending \
            \ g would have meant sending the ceiling too, and XI_DomRecord's parameter list is \
            \ frozen at seven by the same live interface. \
            \ PRE-DEB BOOSTED ON VAULTS, owner ruling 2026-12-03, replacing the RAW base of \
            \ 2026-11-30. It must agree with URC_UserDominanceFigure's vault branch: a base \
            \ denominator under a boosted numerator inflates every holder's apparent share."
        (let*
            (
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
                (farm:bool (= (UR_FVT|FvtClass fvt-id) 0))
                (ids:[string] (if farm [] (URH_FvtEnabledScoreEntityIdsForFvt fvt-id)))
                (v:decimal
                    (if farm
                        (URC_FarmInjectDenominatorFresh fvt-id)
                        ;;FRESH, NOT the FVT|T|RewardAggregate `total-base-score` column: nothing
                        ;;maintains that field, so it reads as its insert value for ever and the
                        ;;vault branch returned NO_POINT always. See AQP-DOM.URHC_SumMemberBaseScores.
                        (ref-DOM::URHC_SumMemberBoostedScores ids
                            (map (lambda (s:string) (UR_FVT-SEL|ScoreEntityType fvt-id s)) ids))))
                (floor-v:decimal (if farm CT_DOM_FARM_FLOOR 0.0))
            )
            ;;The sentinel is applied HERE and not in AQP-DOM because the floor is CLASS-
            ;;SPECIFIC and AQP-DOM cannot see an FVT's class. Downstream both derivations take
            ;;a 0.0 floor and agree on a negative V, so the g/cap pair can never half-exist.
            ;;Only the CLASS floor is applied here. AQP-DOM applies its own CT_DOM_MIN_VALUE
            ;;to whatever survives, so a vault at V = 0.0 still answers NO_POINT downstream
            ;;without this module mirroring a second threshold it does not own.
            (if (< v floor-v) CT_DOM_NO_POINT v)
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_DomRecord:string
        (fvt-id:string reward-dptf-id:string score-entity-id:string epoch:integer
         g:decimal drps:decimal rps-after:decimal)
        @doc "Record one index movement in the lane's history. No-op at epoch 0. \
            \ <score-entity-id> = the MEMBER on a farm, the lane sentinel on a vault. SECURE. \
            \ <g> NOW CARRIES V, THE FVT VALUE, AND THE NAME IS A LIE THAT CANNOT BE FIXED. \
            \ PACT CHECKS PARAMETER NAMES when a module implements an interface -- renaming \
            \ this to `fvt-value` was tried on 2026-12-03 and the module stopped loading with \
            \ `does not correctly implement the function XI_DomRecord`. \
            \ AcquisitionRewardPerShareV16 is LIVE and a deployed interface cannot be edited, \
            \ so the name is frozen for as long as V15 is; the alternative was bumping it and \
            \ cascading through AQP-FVT (86 references), AQP-EVCT, TS02-C3 and two AppReads to \
            \ rename one argument. \
            \ AQP-DOM derives the dominance point AND its 800-permille ceiling from this \
            \ number; see AQP-DOM::XE_WriteEpoch for why one primitive crosses the module \
            \ boundary instead of two derivatives."
        (require-capability (SECURE))
        (if (= epoch 0)
            "not a dominance lane"
            (let
                (
                    (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
                )
                (ref-DOM::XE_WriteEpoch fvt-id reward-dptf-id score-entity-id epoch drps
                    rps-after g)
            )
        )
    )

    (defun WU_RpsUser|BelowSettle:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string
         below-share:decimal last-epoch:integer)
        @doc "Set below-share AND last-epoch together -- below-share only means 'the Raw share \
            \ banked up to last-epoch'. WRITES not updates (see WU_RpsUser|PendingRewards)."
        (require-capability (SECURE))
        (write FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|User
                (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id)
                (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                last-epoch below-share
                user-id fvt-id score-entity-id dptf-id))
    )

    (defun WU_RpsGlobal|Epoch:string
        (fvt-id:string dptf-id:string epoch:integer)
        @doc "Update the lane's dominance epoch counter on FVT|T|RPS|Global. Bumped once per \
            \ inject on a DOMINANCE_SPLIT lane, BEFORE the history rows for that epoch are \
            \ written, so the stored value always names the newest row that exists. Never \
            \ touched on any other lane kind."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"epoch": epoch})
    )

    (defun WU_RpsGlobal|AvailableRewards:string
        (fvt-id:string dptf-id:string available-rewards:decimal)
        @doc "Update available-rewards on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"available-rewards": available-rewards})
    )

    (defun WU_RpsGlobal|DormantClaimCount:string
        (fvt-id:string dptf-id:string dormant-claim-count:integer)
        @doc "Update dormant-claim-count on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id)
            {"dormant-claim-count": dormant-claim-count})
    )

    (defun WU_MemberVault|UnclaimedCountSet:string
        (fvt-id:string score-entity-id:string dptf-id:string unclaimed-count:integer)
        @doc "SET the member mini-vault unclaimed-count to an absolute value (upsert, preserving the \
            \ rest of the row). The accrual restore needs a SET, not the +/-1 that \
            \ `WU_MemberVault|UnclaimedCount` performs."
        (require-capability (SECURE))
        (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards"   : (UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
            ,"unclaimed-count"     : unclaimed-count
            ,"dormant-claim-count" : (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
            ,"fvt-id"              : fvt-id
            ,"score-entity-id"     : score-entity-id
            ,"dptf-id"             : dptf-id})
    )

    (defun WU_MemberVault|DormantClaimCount:string
        (fvt-id:string score-entity-id:string dptf-id:string dormant-claim-count:integer)
        @doc "Update dormant-claim-count on FVT|T|MemberVault (upsert, preserving the row)."
        (require-capability (SECURE))
        (write FVT|T|MemberVault (UCk_RpsMember fvt-id score-entity-id dptf-id)
            {"available-rewards"   : (UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
            ,"unclaimed-count"     : (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id dptf-id)
            ,"dormant-claim-count" : dormant-claim-count
            ,"fvt-id"              : fvt-id
            ,"score-entity-id"     : score-entity-id
            ,"dptf-id"             : dptf-id})
    )

    (defun WU_SEL|EarningUserCount:string
        (fvt-id:string score-entity-id:string earning-user-count:integer)
        @doc "Update earning-user-count on FVT|T|ScoreEntityLink."
        (require-capability (SECURE))
        (update FVT|T|ScoreEntityLink (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"earning-user-count": earning-user-count})
    )

    (defun WU_RpsGlobal|UnclaimedCount:string
        (fvt-id:string dptf-id:string unclaimed-count:integer)
        @doc "Update unclaimed-count on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"unclaimed-count": unclaimed-count})
    )

    (defun WU_RpsGlobal|ZombieRewards:string
        (fvt-id:string dptf-id:string zombie-rewards:decimal)
        @doc "Set zombie-rewards (escrow-on-empty limbo balance) on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"zombie-rewards": zombie-rewards})
    )

    (defun WU_RpsGlobal|RoyaltyRewards:string
        (fvt-id:string dptf-id:string royalty-rewards:decimal)
        @doc "DSA: set royalty-rewards (the uptime-shortfall custody pool) on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"royalty-rewards": royalty-rewards})
    )

    (defun WU_RpsGlobal|StreamCount:string
        (fvt-id:string dptf-id:string stream-count:integer)
        @doc "Set stream-count (live stream positions on this lane) on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"stream-count": stream-count})
    )

    (defun WU_RpsGlobal|StreamLastRelease:string
        (fvt-id:string dptf-id:string stream-last-release:time)
        @doc "Set stream-last-release (shared lane drip checkpoint) on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"stream-last-release": stream-last-release})
    )

    (defun WU_RpsGlobal|StreamUnreleased:string
        (fvt-id:string dptf-id:string stream-unreleased:decimal)
        @doc "Set stream-unreleased (custodied-but-not-yet-dripped total) on FVT|T|RPS|Global."
        (require-capability (SECURE))
        (update FVT|T|RPS|Global (UCk_RpsGlobal fvt-id dptf-id) {"stream-unreleased": stream-unreleased})
    )

    (defun WW_RpsStream:string
        (fvt-id:string dptf-id:string position:integer row:object{AcquisitionSchemasV10.FVT|RPS|Stream})
        @doc "Upsert a FVT|T|RPS|Stream row (add-stream + drip compaction rewrite; overwrites a stale pruned slot)."
        (require-capability (SECURE))
        (write FVT|T|RPS|Stream (UCk_RpsStream fvt-id dptf-id position) row)
    )

    (defun WI_RpsMember:string
        (fvt-id:string score-entity-id:string dptf-id:string row:object{AcquisitionSchemasV10.FVT|RPS|Member})
        @doc "Insert FVT|T|RPS|Member full row (phase 2.1 ensure path)."
        (require-capability (SECURE))
        (insert FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id) row)
    )

    (defun WW_RpsMember:string
        (fvt-id:string score-entity-id:string dptf-id:string row:object{AcquisitionSchemasV10.FVT|RPS|Member})
        @doc "Upsert full FVT|T|RPS|Member row (Tier-2 settle paths)."
        (require-capability (SECURE))
        (write FVT|T|RPS|Member (UCk_RpsMember fvt-id score-entity-id dptf-id) row)
    )

    (defun WI_RpsUser:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string row:object{AcquisitionSchemasV10.FVT|RPS|User})
        @doc "Insert FVT|T|RPS|User full row (phase 2.1 ensure path)."
        (require-capability (SECURE))
        (insert FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id) row)
    )

    (defun WU_RpsUser|LastRps:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string last-rps:decimal)
        @doc "Set last-rps on FVT|T|RPS|User. WRITES rather than UPDATES, and the asymmetry \
            \ that removes is the whole point -- see WU_RpsUser|PendingRewards below."
        (require-capability (SECURE))
        (write FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|User last-rps (UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
                (UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id dptf-id)
                (UR_FVT-RU|BelowShare user-id fvt-id score-entity-id dptf-id)
                user-id fvt-id score-entity-id dptf-id))
    )

    (defun WU_RpsUser|PendingRewards:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string pending-rewards:decimal)
        @doc "Set pending-rewards on FVT|T|RPS|User. WRITES rather than UPDATES, because \
            \ UR_FVT-RU|RpsUser READS this row via with-default-read at 0.0: a lane added after \
            \ a user staked priced correctly for every reader with no row for the write side to \
            \ update, and the update aborted the whole collect. C_AddRewardLink cannot backfill \
            \ (unbounded in present stakers), and 0.0 is the checkpoint such a holder has, so \
            \ carrying the sibling over at its read-side default invents no entitlement. Fixed \
            \ in the two field writers -- the ONLY updates on this table -- so every caller is \
            \ covered by construction. Live 2026-10-26; [6.3] <<TX-AQP-C02L>>."
        (require-capability (SECURE))
        (write FVT|T|RPS|User (UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
            (UDC_FVT|RPS|User (UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id) pending-rewards
                (UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id dptf-id)
                (UR_FVT-RU|BelowShare user-id fvt-id score-entity-id dptf-id)
                user-id fvt-id score-entity-id dptf-id))
    )

    (defun WU_AgencyFee:string (fvt-id:string score-entity-id:string operator-konto:string fee-per-mille:integer)
        @doc "Write a delegation member's operator + fee mirror. require SECURE."
        (require-capability (SECURE))
        (write FVT|T|AgencyFee (UCk_ScoreEntityLink fvt-id score-entity-id)
            {"operator-konto" : operator-konto, "fee-per-mille" : fee-per-mille})
    )

    (defun WI_QualitySplit:string
        (fvt-id:string dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        @doc "Write a reward's quality-split config (mode + 3-lane matrix). require SECURE."
        (require-capability (SECURE))
        (write FVT|T|QualitySplit (UCk_RpsGlobal fvt-id dptf-id)
            {"mode"         : mode
            ,"bronze-split" : bronze-split
            ,"silver-split" : silver-split
            ,"gold-split"   : gold-split
            ,"fvt-id"       : fvt-id
            ,"dptf-id"      : dptf-id})
    )

    ;;Protection: Class 1 — Innate protection offered by WU2_Fvt|MosaicPolicy
    (defun XI_SetMosaic:string
        (fvt-id:string mosaic:bool)
        @doc "Under SECURE (FVT|C>SET-MOSAIC): update mosaic; reset membership-mode to BAR."
        (WU2_Fvt|MosaicPolicy fvt-id mosaic CT_MEMBERSHIP_MODE_BAR)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|SplitMode
    (defun XI_SetSplitMode:string
        (fvt-id:string split-mode:string)
        @doc "Under SECURE (FVT|C>SET-SPLIT-MODE): update the farm reward-split mode (SPLIT|STAKED | SPLIT|TVL)."
        (WU_Fvt|SplitMode fvt-id split-mode)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|OwnerKonto
    (defun XI_RotateOwnership:string
        (fvt-id:string new-owner-konto:string)
        @doc "Under SECURE (FVT|C>ROTATE-OWNERSHIP-FVT): update owner-konto only."
        ;; SECURE: granted by WU_Fvt|OwnerKonto (underlying W_).
        (WU_Fvt|OwnerKonto fvt-id new-owner-konto)
    )

    ;;Protection: Class 1 — Innate protection offered by WI_ScoreEntityLink,
    ;;Protection:          WU_Fvt|MemberLinkCount, XI_BumpMemberCounts,
    ;;Protection:          WU_Fvt|MembershipMode, WU_Fvt|TotalGhostTvlWeight,
    ;;Protection:          WU_Fvt|TotalDebScore
    (defun XI_AddScoreEntity:string
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        @doc "Under SECURE: insert enabled ScoreEntityLink; farm adds W_i to S; lock membership-mode when non-mosaic."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (WI_ScoreEntityLink fvt-id score-entity-id
                (UDC_FVT|ScoreEntityLink score-entity-type 0 true swpair ghost-weight 0.0 false 0.0 0.0 STREAM_EPOCH fvt-id score-entity-id)
            )
            (WU_Fvt|MemberLinkCount fvt-id (+ (UR_FVT|MemberLinkCount fvt-id) 1))
            ;; The enabled counter moves on the same line as the link count, so the
            ;; invariant cannot be broken by adding a member and forgetting the counters.
            (XI_BumpMemberCounts fvt-id 1 0)
            (if (and (not (UR_FVT|Mosaic fvt-id)) (= (UR_FVT|MembershipMode fvt-id) CT_MEMBERSHIP_MODE_BAR))
                (WU_Fvt|MembershipMode fvt-id
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (if (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id)
                            CT_MEMBERSHIP_MODE_TRUE_TRIPLET
                            CT_MEMBERSHIP_MODE_STANDARD_TRIPLET)
                        CT_MEMBERSHIP_MODE_SCORE))
                fvt-id)
            (if (= (UR_FVT|FvtClass fvt-id) 0)
                (WU_Fvt|TotalGhostTvlWeight fvt-id (+ (UR_FVT|TotalGhostTvlWeight fvt-id) ghost-weight))
                ;; M2/#11: vault/treasury — add the new member's LIVE deb-weight to the total-deb mirror
                ;; (0 for a fresh member; nonzero if its scores already carry deb).
                (WU_Fvt|TotalDebScore fvt-id
                    (+ (UR_FVT|TotalDebScore fvt-id)
                       (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id))))
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_LatchFarmTemplate:string
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Under SECURE: snapshot <score-entity-id>'s shape as this farm's template. SNAPSHOT, \
            \ NOT A POINTER -- `exemplar-id` is provenance and is never read back, because two \
            \ of the exemplar's fields can still move after this runs."
        (require-capability (SECURE))
        (let
            (
                (f:object (URC_ScoreEntityTemplateFields score-entity-type score-entity-id))
            )
            (WU_FarmTemplate fvt-id
                { "exemplar-id"       : score-entity-id
                , "score-entity-type" : (at "score-entity-type" f)
                , "precision"         : (at "precision" f)
                , "mx-frozen"         : (at "mx-frozen" f)
                , "mx-sleeping"       : (at "mx-sleeping" f)
                , "mx-hibernated"     : (at "mx-hibernated" f)
                , "boosted"           : (at "boosted" f)
                , "deb-boost"         : (at "deb-boost" f)
                , "fvt-id"            : fvt-id })
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_ClearFarmTemplate:string (fvt-id:string)
        @doc "Under SECURE: return the farm to unlatched."
        (require-capability (SECURE))
        (WU_FarmTemplate|Clear fvt-id)
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_RegisterPending:string
        (fvt-id:string score-entity-id:string registrant:string
         score-entity-type:integer swpair:string ghost-weight:decimal)
        @doc "Under SECURE: record a score its owner has offered to this farm. `swpair` and \
            \ `ghost-weight` are carried because they were RESOLVED at registration and the \
            \ admission write must use the same pair the gate validated."
        (require-capability (SECURE))
        (WU_PendingMember fvt-id score-entity-id
            { "registrant"        : registrant
            , "score-entity-type" : score-entity-type
            , "swpair"            : swpair
            , "ghost-weight"      : ghost-weight
            , "fvt-id"            : fvt-id
            , "score-entity-id"   : score-entity-id })
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_DropPending:string (fvt-id:string score-entity-id:string)
        @doc "Under SECURE: clear a registration, on admission or on withdrawal."
        (require-capability (SECURE))
        (WU_PendingMember|Clear fvt-id score-entity-id)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_ScoreEntityLink|Enabled,
    ;;Protection:          XI_BumpMemberCounts, WU_Fvt|TotalGhostTvlWeight,
    ;;Protection:          WU_Fvt|TotalDebScore, WU_RpsGlobal|DormantClaimCount,
    ;;Protection:          WU_Fvt|EarningLegCount
    (defun XI_ToggleScoreEntityLink:string
        (fvt-id:string score-entity-id:string enabled:bool)
        @doc "Under SECURE (FVT|C>TOGGLE-SCORE-ENTITY-LINK): flip enabled; farm adjusts S by ±W_i on change."
        ;; SECURE: granted by WU_ScoreEntityLink|Enabled and WU_Fvt|TotalGhostTvlWeight (underlying W_).
        (let
            (
                (prev-enabled:bool (UR_FVT-SEL|Enabled fvt-id score-entity-id))
                (w:decimal (UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id))
                (fvt-class:integer (UR_FVT|FvtClass fvt-id))
                (changed:bool (!= enabled prev-enabled))
                (delta:decimal
                    (if (and (= fvt-class 0) changed)
                        (if enabled w (- 0.0 w))
                        0.0
                    )
                )
                ;; M2/#11: vault/treasury total-deb mirror ± the member's LIVE deb-weight on enable/disable
                (deb-delta:decimal
                    (if (and (!= fvt-class 0) changed)
                        (let
                            (
                                (d:decimal
                                    (URC_ScoreEntityMemberDebWeight
                                        (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id) score-entity-id))
                            )
                            (if enabled d (- 0.0 d))
                        )
                        0.0
                    )
                )
            )
            (WU_ScoreEntityLink|Enabled fvt-id score-entity-id enabled)
            ;; Counters move with the flag, guarded by `changed`: a no-op toggle must not
            ;; move them, or re-disabling an already-disabled member drives enabled negative.
            (if changed
                (if enabled
                    (XI_BumpMemberCounts fvt-id 1 -1)
                    (XI_BumpMemberCounts fvt-id -1 1))
                "unchanged")
            (if (!= delta 0.0)
                (WU_Fvt|TotalGhostTvlWeight fvt-id (+ (UR_FVT|TotalGhostTvlWeight fvt-id) delta))
                fvt-id
            )
            (if (!= deb-delta 0.0)
                (WU_Fvt|TotalDebScore fvt-id (+ (UR_FVT|TotalDebScore fvt-id) deb-delta))
                fvt-id
            )
            ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L3809 (moved verbatim, not dropped)
            (if changed
                (let
                    (
                        (n:integer (UR_FVT-SEL|EarningUserCount fvt-id score-entity-id))
                    )
                    (if (= n 0)
                        "no earning legs on this member -- nothing to reclassify"
                        (let
                            (
                                ;;`[string]`, not rows -- the reader returns the enabled lanes'
                                ;;reward-dptf-ids directly.
                                (lanes:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
                            )
                            (map
                                (lambda (lane:string)
                                    (let
                                        (
                                            (d:integer (UR_FVT-RG|DormantClaimCount fvt-id lane))
                                        )
                                        (WU_RpsGlobal|DormantClaimCount fvt-id lane
                                            (if enabled
                                                (if (> d n) (- d n) 0)
                                                (+ d n)))
                                    )
                                )
                                lanes
                            )
                            ;;T8 disable: the legs stop earning. T9 enable: they earn again.
                            (WU_Fvt|EarningLegCount fvt-id
                                (let ((e:integer (UR_FVT|EarningLegCount fvt-id)))
                                    (if enabled (+ e n) (if (> e n) (- e n) 0))))
                        )
                    )
                )
                "link state unchanged -- counters untouched"
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WI_MultipletFamily
    (defun XI_IssueMultipletFamily:string
        (
            token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string
        )
        @doc "Under SECURE (FVT|C>ISSUE-MULTIPLET-FAMILY): insert active MultipletFamily row."
        (let
            (
                (family-id:string (UCk_MultipletFamily token-0-id token-1-id token-2-id))
            )
            (WI_MultipletFamily family-id
                (UDC_FVT|MultipletFamily token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id 3 true family-id)
            )
            family-id
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WI_RpsGlobal,
    ;;Protection:          WU_Fvt|EnabledRewardCount
    (defun XI_AddRewardLink:string
        (fvt-id:string reward-dptf-id:string segmentation:bool reward-kind:string
         multiplet-family-id:string below-dptf-id:string above-dptf-id:string)
        @doc "Under SECURE (FVT|C>ADD-REWARD-LINK): insert reward-enabled RPS|Global; +1 enabled-reward-count."
        ;; SECURE: granted by WI_RpsGlobal and WU_Fvt|EnabledRewardCount (underlying W_).
        (WI_RpsGlobal fvt-id reward-dptf-id
            ;; A NEW LANE IS BORN AT THE DEFAULT FLOOR, which is why `C_AddRewardLink` needed no new
            ;; parameter: an owner who never thinks about a minimum still gets one.
            (UDC_FVT|RPS|Global true 0.0 0.0 0 0 0.0 segmentation reward-kind multiplet-family-id 0 STREAM_EPOCH 0.0 0.0 CT_DEFAULT_MIN_INJECT 0 below-dptf-id above-dptf-id fvt-id reward-dptf-id)
        )
        (WU_Fvt|EnabledRewardCount fvt-id (+ (UR_FVT|EnabledRewardCount fvt-id) 1))
        fvt-id
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsGlobal|MinInjectAmount
    (defun XI_SetMinInjectAmount:string
        (fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        @doc "Under SECURE (FVT|C>SET-MIN-INJECT-AMOUNT): set this lane's injection floor. \
            \ Freely re-settable and affects FUTURE injections only — it gates the amount at the \
            \ door and touches no accrued state, so there is nothing to re-settle on a change."
        ;; SECURE: granted by WU_RpsGlobal|MinInjectAmount (underlying W_).
        (WU_RpsGlobal|MinInjectAmount fvt-id reward-dptf-id min-inject-amount)
        fvt-id
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsGlobal|RewardEnabled,
    ;;Protection:          WU_Fvt|EnabledRewardCount
    (defun XI_ToggleRewardLink:string
        (fvt-id:string reward-dptf-id:string enabled:bool)
        @doc "Under SECURE (FVT|C>TOGGLE-REWARD-LINK): flip reward-enabled; ±1 enabled-reward-count on change."
        ;; SECURE: granted by WU_RpsGlobal|RewardEnabled and WU_Fvt|EnabledRewardCount (underlying W_).
        (let
            (
                (prev-enabled:bool (UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id))
                (count-delta:integer (if (= enabled prev-enabled) 0 (if enabled 1 -1)))
            )
            (WU_RpsGlobal|RewardEnabled fvt-id reward-dptf-id enabled)
            (if (!= count-delta 0)
                (WU_Fvt|EnabledRewardCount fvt-id (+ (UR_FVT|EnabledRewardCount fvt-id) count-delta))
                fvt-id
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by
    ;;Protection:          XI_1|SyncFarmGhostTvlForEmployedScores
    (defun XI_SyncFarmGhostTvlForInject:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string)
        @doc "Tier 0 inject prelude: farm ghost-TVL lazy sync when needed."
        ;; SECURE: granted by XI_1|SyncFarmGhostTvlForEmployedScores (underlying W_).
        (if (= (UR_FVT|FvtClass fvt-id) 0)
            (XI_1|SyncFarmGhostTvlForEmployedScores (URHC_BuildInjectScorePlans fvt-id))
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_TransferRewardDptfFromVault:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "PHASE 1.1 collect — plain TFT or MULTIPLET_BASE lane split (Coil/Curl via ATSU). \
            \ `collector` is the REWARD SUBJECT: its claimable amount is computed, its lanes are \
            \ read, and every payout leg credits it. `patron` only pays IGNIS and is deliberately \
            \ unused here -- the cumulator is built by the caller. \
            \ \
            \ THE SPLIT WAS HALF-DONE FOR ONE COMMIT AND IT IS WORTH KNOWING WHY. Band 3 first \
            \ renamed only the final `C_Transfer` target, leaving the payout computed from `patron` \
            \ and paid to `collector` -- compute one account's rewards, credit another's. It was \
            \ harmless only because every call site still passed the same value twice. The gate did \
            \ not catch it and could not: no ownership enforce disappeared, so AUTH-SURFACE.md was \
            \ clean, and the assertion count was unchanged because no test varies the two. A \
            \ mechanical invariant proves authorisation did not WEAKEN; it says nothing about \
            \ whether a rename is SEMANTICALLY COMPLETE. Seven call sites had to move, not one."
        (require-capability (SECURE))
        (let
            (
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (reward-kind:string (UR_FVT-RG|RewardKind fvt-id reward-dptf-id))
                (payout:decimal (URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id))
            )
            ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L3965 (moved verbatim, not dropped)
            (if (<= payout 0.0)
                (UC_EmptyOc)
                (if (and (= reward-kind CT_REWARD_KIND_MULTIPLET_BASE) (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                    (let
                        (
                            (mf-id:string (UR_FVT-RG|MultipletFamilyId fvt-id reward-dptf-id))
                            (lanes:object (URC_ComputeTripletLanes collector pool-id score-entity-id))
                            (lane-b:decimal (at "lane-b" lanes))
                            (lane-s:decimal (at "lane-s" lanes))
                            (lane-g:decimal (at "lane-g" lanes))
                            (w-total:decimal (at "w-user" lanes))
                            (token-0:string (UR_FVT-MF|Token0Id mf-id))
                            (ats-01:string (UR_FVT-MF|Ats01Id mf-id))
                            (ats-12:string (UR_FVT-MF|Ats12Id mf-id))
                            (prec:integer (ref-DPTF::UR_Decimals token-0))
                            ;; Round B: HETEROGENEOUS ⇒ each lane splits across all 3 ladder tokens per the matrix
                            (mode:string (UR_FVT-QS|Mode fvt-id reward-dptf-id))
                            (amt-b:decimal (if (> w-total 0.0) (floor (* payout (/ lane-b w-total)) prec) 0.0))
                            (amt-s:decimal (if (> w-total 0.0) (floor (* payout (/ lane-s w-total)) prec) 0.0))
                            (amt-g:decimal (- payout (+ amt-b amt-s)))
                            (fund-sg:decimal (+ amt-s amt-g))
                        )
                        ;;MOVED 2026-10-26: the two ATS viability probes used to live in the binding
                        ;;group ABOVE, which Pact evaluates in full before this branch is taken --
                        ;;so the HETEROGENEOUS path paid for three CoilData derivations it then
                        ;;discarded, because it routes by the split matrix and never reads amt-s or
                        ;;amt-g as lane amounts. They are now inside the branch that uses them.
                        (if (= mode CT_REWARD_MODE_HETEROGENEOUS)
                            ;; heterogeneous: each lane → all 3 ladder tokens per the FVT|QualitySplit matrix
                            (XI_1|HeterogeneousLaneRoute patron collector fvt-id reward-dptf-id mf-id amt-b amt-s amt-g prec)
                            ;; homogeneous (default): bronze → token-0 raw, silver → token-1, gold → token-2.
                            ;;ONE pre-fund of the whole payout, then Coil(amt-s+amt-g) on ats-01 and
                            ;;Coil(remainder) on ats-12 -- a Curl being a double Coil, Coil/Coil lands in
                            ;;the same place for one fewer token-0 hop, one fewer mint and one fewer
                            ;;derivation, using only the existing ATSU API.
                            (if (<= fund-sg 0.0)
                                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                    [
                                        (if (> payout 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 payout true) (UC_EmptyOc))
                                    ]
                                    []
                                )
                                (let
                                    (
                                        ;; #10 precision fallback: when a tiny amount's pool-index result rounds
                                        ;; below token precision to 0, SKIP that hop — the collector keeps the
                                        ;; portion as token-0 (already funded by the single pre-fund above).
                                        (h-all:object{AutostakeV4.CoilData}
                                            (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund-sg))
                                        ;;the token-1 the collector KEEPS, from amt-s ALONE: the pre-merge
                                        ;;Coil(amt-s) figure, bit for bit. amt-g is the dust-free remainder of
                                        ;;the lane split and so carries the merge rounding.
                                        (rbt1-keep:decimal
                                            (if (> amt-s 0.0)
                                                (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 amt-s))
                                                0.0))
                                    )
                                    (let
                                        (
                                            (rbt1-id:string (at "rbt-id" h-all))
                                            (rbt1-ladder:decimal (- (at "rbt-amount" h-all) rbt1-keep))
                                            ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L4036 (moved verbatim, not dropped)
                                            (hop1:bool (> (at "rbt-amount" h-all) 0.0))
                                            (hop2:bool
                                                (and (> rbt1-ladder 0.0)
                                                     (> (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder)) 0.0)))
                                        )
                                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                                            [
                                                (let ((t0:decimal (if hop1 amt-b payout)))
                                                    (if (> t0 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 t0 true) (UC_EmptyOc)))
                                                (if hop1 (ref-ATSU::XB_Coil patron AQP|SC_NAME AQP|SC_NAME ats-01 token-0 fund-sg) (UC_EmptyOc))
                                                (let ((r1:decimal (if hop2 rbt1-keep (at "rbt-amount" h-all))))
                                                    (if (and hop1 (> r1 0.0)) (ref-TFT::C_Transfer patron AQP|SC_NAME collector rbt1-id r1 true) (UC_EmptyOc)))
                                                (if hop2 (ref-ATSU::XB_Coil patron AQP|SC_NAME collector ats-12 rbt1-id rbt1-ladder) (UC_EmptyOc))
                                            ]
                                            []
                                        )
                                    )
                                )
                            )
                        )
                    )
                    ;;THE THIRD KIND PAYS IN TWO TOKENS, so it cannot be a transfer of the lane
                    ;;token. Burn the lane token, mint the two splitees -- see XI_1|DominanceSplitPay.
                    (if (= reward-kind CT_REWARD_KIND_DOMINANCE_SPLIT)
                        (XI_1|DominanceSplitPay patron collector pool-id fvt-id score-entity-type
                            score-entity-id reward-dptf-id payout)
                        (ref-TFT::C_Transfer patron AQP|SC_NAME collector reward-dptf-id payout true)
                    )
                )
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by XI_1|BookCollectUnclaimed
    (defun XI_BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string
         reward-dptf-id:string payout:decimal)
        @doc "Tier 0 collect unclaimed wrapper. `payout` is what PHASE 5 actually paid -- see \
            \ `XI_1|BookCollectUnclaimed` for why it must be threaded rather than re-read."
        ;; SECURE: granted by XI_1|BookCollectUnclaimed (underlying W_).
        (XI_1|BookCollectUnclaimed patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_MemberVault|UnclaimedCount
    (defun XI_1|BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator}
        (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string
         reward-dptf-id:string payout:decimal)
        @doc "PHASE 3.1 collect — coin step 3 · XI_URV|UpdateUnclaimedCount false when user-supply=0; \
            \ FVT adapt: deb-score=0 on this score."
        ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L4093 (moved verbatim, not dropped)
        (let
            (
                (deb:decimal (URC_ScoreEntityUserWeight patron fvt-id pool-id score-entity-type score-entity-id))
                ;;THE PAYOUT IS PASSED IN, AND BOTH ALTERNATIVES WERE TRIED AND MEASURED WRONG. `pending-rewards`
                ;;is only the BANKED part of a claim, so it reads 0 for a still-staked holder. Re-reading
                ;;`URC_CollectClaimableRewards` is wrong for a subtler reason: PHASE 5 has already decremented
                ;;available-rewards, so for the LAST claimant the re-read returns 0 and the retirement silently
                ;;does not fire. The condition must be the figure PHASE 5 ITSELF used, threaded from the caller
                ;;-- also the only version that cannot drift from what was actually paid.
                ;;Full note: rps-design-notes.md 10
            )
            ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L4115 (moved verbatim, not dropped)
            (if (> payout 0.0)
                (do
                    ;;T3: the leg no longer has a positive claimable.
                    (XI_2|BumpRpsGlobalUnclaimed fvt-id reward-dptf-id false)
                    ;; #10 Tier-1: and the same, one tier down, so the member sweep sees it too.
                    (WU_MemberVault|UnclaimedCount fvt-id score-entity-id reward-dptf-id false)
                    ;;T4: if it was OWED-BUT-NOT-EARNING, it leaves the dormant set as well.
                    (if (= deb 0.0)
                        (do
                            (XI_2|BumpRpsGlobalDormant fvt-id reward-dptf-id false)
                            (XI_2|BumpMemberVaultDormant fvt-id score-entity-id reward-dptf-id false)
                        )
                        true
                    )
                )
                true
            )
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|TotalDebScore
    (defun XI_SyncFvtTotalDebMirrors:object{IgnisCollectorV4.OutputCumulator}
        (pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}])
        @doc "After SCORE phase 4 (M2/#11): INCREMENTALLY update each touched vault/treasury member's FVT \
            \ total-deb-score mirror by (new live deb-weight − pre-SCORE deb-weight). No `keys` scan — only the \
            \ members settled this tx are touched (bounded). Farm members are skipped (ghost-tvl / split-at-inject). \
            \ Sequential map accumulates correctly when several members share one FVT."
        ;; SECURE: granted by WU_Fvt|TotalDebScore (underlying W_).
        (map
            (lambda (m:object{AcquisitionSchemasV10.FVT|MemberPreDeb})
                (let
                    (
                        (fvt-id:string (at "fvt-id" m))
                    )
                    (if (= (UR_FVT|FvtClass fvt-id) 0)
                        true
                        (let
                            (
                                (new-deb:decimal
                                    (URC_ScoreEntityMemberDebWeight (at "score-entity-type" m) (at "score-entity-id" m)))
                                (delta:decimal (- new-deb (at "pre-deb" m)))
                            )
                            (if (!= delta 0.0)
                                (WU_Fvt|TotalDebScore fvt-id (+ (UR_FVT|TotalDebScore fvt-id) delta))
                                true)
                        )
                    )
                )
            )
            pre-member-debs
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_ScoreEntityLink|TotalLaneWeight,
    ;;Protection:          WW_MemberUserWeight
    (defun XI_SyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}])
        @doc "Phase 4.6 — after SCORE: for each TRUE-triplet member (any FVT class) the staker touched, \
            \ re-snapshot the user's Level-1 weight (live w-user) and adjust ScoreEntityLink.total-lane-weight \
            \ by (new − old). Mirrors the read-old-at-2.3 / write-after-SCORE ordering XI_SyncFvtTotalDebMirrors \
            \ relies on. Non-true-triplet and singular members are skipped (they use the maintained SCR total-deb). \
            \ CHANGED 2026-10-08: the live weight it snapshots is now Σ of the legs' deb-scores, and both the Tier-1 \
            \ numerator and the Tier-2 divisor read that basis DIRECTLY. So this keeps the columns truthful but is \
            \ no longer load-bearing for payouts — which is why the lane defect needed no corrective admin tx."
        ;; SECURE: granted by WU_ScoreEntityLink|TotalLaneWeight / WW_MemberUserWeight (underlying W_).
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (let
                        (
                            (fvt-id:string (at "fvt-id" plan))
                            (score-entity-type:integer (at "score-entity-type" plan))
                            (score-entity-id:string (at "score-entity-id" plan))
                        )
                        (if (and (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id))
                            ;; silver-id's own AQP pool is the lane basis (matches the retired scan), independent
                            ;; of whichever leg triggered this settle.
                            (let
                                (
                                    (silver-pool:string
                                        (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)))
                                )
                                (let
                                    (
                                        (new-cw:decimal
                                            (floor (URC_TripletUserLaneWeightLive beneficiary-id silver-pool score-entity-id) CT_FVT_RPS_PREC))
                                        (old-cw:decimal (UR_FVT-MUW|ContribWeight beneficiary-id fvt-id score-entity-id))
                                    )
                                    (do
                                        (WU_ScoreEntityLink|TotalLaneWeight fvt-id score-entity-id
                                            (+ (UR_FVT-SEL|TotalLaneWeight fvt-id score-entity-id) (- new-cw old-cw)))
                                        (WW_MemberUserWeight beneficiary-id fvt-id score-entity-id new-cw)
                                    )
                                )
                            )
                            true
                        )
                    )
                )
                settle-plans
            )
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by WW_UserPresence
    (defun XI_MarkFvtPresence:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string distinct-fvts:[string])
        @doc "Phase 4.7 — mark the staker present in every FVT this stake touched (add-only, idempotent `true`). \
            \ `distinct-fvts` is already computed by the settle bundle, so this is a bounded set of point-writes, \
            \ no scan. Over-marking is harmless: the sweep no-ops on a zero-weight user, and the unstake path \
            \ recomputes `false` when the user's last position in an FVT is dropped."
        ;; SECURE: granted by WW_UserPresence (underlying W_).
        (map (lambda (fvt-id:string) (WW_UserPresence fvt-id beneficiary-id true)) distinct-fvts)
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by WW_UserPresence
    (defun XI_RecomputeFvtPresence:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string distinct-fvts:[string])
        @doc "Phase 4.7 (UNSTAKE side) — for each FVT this unstake touched, recompute the user's membership across \
            \ ALL of that FVT's score-entities (URC_FvtUserStillPresent) and write the result. Flips is-present → \
            \ false exactly when this unstake dropped the user's LAST position in the FVT; stays true if the user \
            \ is still in via another pool/score. HEAVY (a member enumeration per touched FVT), but unstake is a \
            \ user-paced path and the presence table is the price of a scan-free sweep. Runs after phase 4/4.6."
        ;; SECURE: granted by WW_UserPresence (underlying W_).
        (map
            (lambda (fvt-id:string)
                (WW_UserPresence fvt-id beneficiary-id (URC_FvtUserStillPresent fvt-id beneficiary-id)))
            distinct-fvts
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by XI_MarkFvtPresence,
    ;;Protection:          XI_RecomputeFvtPresence
    (defun XI_SyncFvtPresence:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string distinct-fvts:[string] direction:bool)
        @doc "Phase 4.7 dispatcher: STAKE (direction=true) → add-only mark present; UNSTAKE (false) → recompute \
            \ membership and flip to false when the last position is gone. Keeps the stake path a cheap point-write \
            \ while making the boolean truthful on withdrawal."
        (if direction
            (XI_MarkFvtPresence beneficiary-id distinct-fvts)
            (XI_RecomputeFvtPresence beneficiary-id distinct-fvts)
        )
    )

    ;;Protection: Class 1 — Innate protection offered by XI_ReleaseStream
    (defun XI_RpsPreScore:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle})
        @doc "RPS prelude orchestrator — ghost TVL sync, ensure rows, bank pending at OLD deb (UrStoa UpdatePendingRewards block)."
        ;; SECURE: granted by XI_1|SyncFarmGhostTvlForEmployedScores / XI_1|EnsureScoreRewardRows / XI_1|BankScorePendingRewards (underlying W_).
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (settle-scores:[string] (at "settle-scores" settle-bundle))
                (distinct-fvts:[string] (at "distinct-fvts" settle-bundle))
                (settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}] (at "settle-plans" settle-bundle))
            )
            ;; PHASE 2.0 — DRIP every affected reward lane FIRST (checkpoint) so the ghost-TVL / Tier-2 settle and
            ;; the per-user banking below run against the now-current index (streamed rewards vest up to `now`).
            ;; Uses the plans' own reward-dptf-ids (no extra scan); a lane shared by two plans is dripped twice —
            ;; the 2nd drip is a no-op (elapsed 0). No-op entirely when no lane on the plan carries a live stream.
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (map (lambda (reward-dptf-id:string) (XI_ReleaseStream (at "fvt-id" plan) reward-dptf-id))
                         (at "reward-dptf-ids" plan)))
                settle-plans)
            (XI_1|SyncFarmGhostTvlForEmployedScores settle-plans)
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (do
                        (XI_1|EnsureScoreRewardRows beneficiary-id plan)
                        (XI_1|BankScorePendingRewards beneficiary-id pool-id plan)
                    )
                )
                settle-plans
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_SettleStakePendingIgnis settle-scores distinct-fvts)
                AQP|SC_NAME
                trigger
                [pool-id "phase-2-rps-prelude"]
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by XI_2|EnsureRpsMemberRow
    (defun XI_1|EnsureScoreRewardRows
        (beneficiary-id:string plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
        @doc "Phase 2.2 — UrStoa ≡ insert UrStoaVaultUser when account absent (IzAccount false)."
        ;; SECURE: granted by XI_2|EnsureRpsMemberRow (underlying W_).
        (let
            (
                (fvt-id:string (at "fvt-id" plan))
                (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
            )
            (map
                (lambda (reward-dptf-id:string)
                    (if (UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id)
                        ;; USER ROW DELIBERATELY NOT ENSURED: inserting at last-rps = L_i
                        ;; is right for a newcomer and a silent total loss on a lane added
                        ;; after the stake. 2.3 writes it at 0.0 and banks; 2.4 checkpoints.
                        (XI_2|EnsureRpsMemberRow fvt-id score-entity-id reward-dptf-id)
                        true
                    )
                )
                reward-dptf-ids
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by XI_2|SettleMemberTier2,
    ;;Protection:          XI_2|BankUserTier1Pending
    (defun XI_1|BankScorePendingRewards
        (beneficiary-id:string pool-id:string plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
        @doc "Phase 2.3 — UrStoa ≡ XI_URV|UpdatePendingRewards (bank at OLD deb × ΔL_i)."
        ;; SECURE: granted by XI_2|SettleMemberTier2 / XI_2|BankUserTier1Pending (underlying W_).
        (let
            (
                (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                (fvt-id:string (at "fvt-id" plan))
                (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
            )
            (map
                (lambda (reward-dptf-id:string)
                    (if (UR_FVT-RG|RewardEnabled fvt-id reward-dptf-id)
                        (do
                            (XI_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
                            (XI_2|BankUserTier1Pending beneficiary-id pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                        )
                        true
                    )
                )
                reward-dptf-ids
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_ScoreEntityLink|GhostTvlWeight,
    ;;Protection:          WU_Fvt|TotalGhostTvlWeight
    (defun XI_1|SyncFarmGhostTvlForEmployedScores:object{IgnisCollectorV4.OutputCumulator}
        (score-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}])
        @doc "Core ghost-TVL sync (phase 2.1 / inject / collect): SWP→FVT reconcile per object{AcquisitionSchemasV10.FVT|SettleScorePlan}. \
            \ Caller builds plans once with reward-dptf-ids from a single URH_FVT|SettleFvtRewardBundle — no URD in child XI. \
            \ Per row: read SWP::UR_StoaValue via swpair; if W_live ≠ W_cached settle Tier-2 at old W_i, \
            \ write ghost-tvl-weight, adjust FVT|T.total-ghost-tvl-weight. \
            \ Stake/unstake (XI_RpsPreScore) and tier-0 inject/collect wrappers call this."
        ;; SECURE: granted by XI_2|SettleMemberTier2, WU_ScoreEntityLink|GhostTvlWeight, WU_Fvt|TotalGhostTvlWeight (underlying W_).
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            ;; map: employed score plans (farm ghost-TVL reconcile per score × FVT link)
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (let
                        (
                            (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                            (fvt-id:string (at "fvt-id" plan))
                            (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
                        )
                        (if
                            (fold (and) true
                                [
                                    ;;CANNOT PROTECT: `fold` evaluates every conjunct eagerly, and
                                    ;;UR_FVT|FvtClass below is a bare `read` of FVT|T|RewardAggregate
                                    ;;— so a plan carrying a BAR fvt-id aborts in that read and takes
                                    ;;the WHOLE batch settle with it, which is the opposite of what
                                    ;;this check was written to do (skip the entry). Latent today:
                                    ;;the plan builder does not emit BAR. Flagged by
                                    ;;REPL/_foldeager.py; see REPL/modules/AQP.repl <<AQP-G31>>.
                                    (!= score-entity-id BAR)
                                    (!= fvt-id BAR)
                                    (= (UR_FVT|FvtClass fvt-id) 0)
                                    (UR_FVT-SEL|Enabled fvt-id score-entity-id)
                                    ;; DSA delegation members ride the class-0 farm code but have no LP swpair ("|",
                                    ;; ghost 0) — their inject weight is CAPTURE, not ghost-TVL. Skip the SWP sync.
                                    (not (UR_FVT-SEL|Delegation fvt-id score-entity-id))
                                ]
                            )
                            (let
                                (
                                    (swpair:string (UR_FVT-SEL|Swpair fvt-id score-entity-id))
                                    (W-live:decimal (ref-SWP::UR_StoaValue swpair))
                                    (W-cached:decimal (UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id))
                                )
                                (if (= W-live W-cached)
                                    true
                                    (let
                                        (
                                            (delta-W:decimal (- W-live W-cached))
                                            (S:decimal (UR_FVT|TotalGhostTvlWeight fvt-id))
                                        )
                                        (map
                                            (lambda (reward-dptf-id:string)
                                                (XI_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
                                            )
                                            reward-dptf-ids
                                        )
                                        (WU_ScoreEntityLink|GhostTvlWeight fvt-id score-entity-id W-live)
                                        (WU_Fvt|TotalGhostTvlWeight fvt-id (+ S delta-W))
                                        true
                                    )
                                )
                            )
                            true
                        )
                    )
                )
                score-plans
            )
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by WI_RpsMember
    (defun XI_2|EnsureRpsMemberRow
        (fvt-id:string score-entity-id:string reward-dptf-id:string)
        @doc "Internal (phase 2.1 · depth 2 · 2.0]): ensure FVT|T|RPS|Member row for (fvt, score, reward DPTF); insert when absent."
        ;; SECURE: granted by WI_RpsMember (underlying W_).
        (if (not (URC_FvtRpsMemberRowExists fvt-id score-entity-id reward-dptf-id))
            (WI_RpsMember fvt-id score-entity-id reward-dptf-id
                (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id reward-dptf-id)
            )
            true
        )
    )


    ;;Protection: Class 1 — Innate protection offered by WI_RpsMember, WW_RpsMember,
    ;;Protection:          XI_DomRecord, WU_MemberVault|AvailableRewards,
    ;;Protection:          WU_RpsUser|PendingRewards
    (defun XI_1|FarmSplitInject:decimal
        (fvt-id:string reward-dptf-id:string amount:decimal S:decimal
         dom-epoch:integer dom-v:decimal)
        @doc "Split-at-inject (audit LP redesign / Stage 2): distribute <amount> across enabled FARM members by \
            \ their FRESH staked STOA value (member-slice = amount x W_i / S), advancing each member's Tier-1 \
            \ index L_i (member-deb-rps) by member-slice / total-deb — or parking in pending-member-rewards when \
            \ the member has value but no stakers (total-deb = 0). No global G: farms distribute at inject, not \
            \ via a Tier-2 accumulator. Mirrors XI_2|SettleMemberTier2's row math with member-slice in place of earned. \
            \ DSA: a delegation member's W_i is its EFFECTIVE capture (uptime-adjusted, 0 if expired), while S sums \
            \ IDEAL capacity (capture-units); the per-member gap floor(amount×(ideal−W_i)/S) is the uptime shortfall, \
            \ accumulated and RETURNED so the caller routes it to the royalty pool (0 for every normal member, whose \
            \ ideal == W_i)."
        ;; SECURE: granted by WI_RpsMember / WW_RpsMember (underlying W_).
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (member-ids:[string] (URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                (reward-prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
            )
            (fold
                (lambda (royalty-acc:decimal score-entity-id:string)
                    (do
                        (if (not (URC_FvtRpsMemberRowExists fvt-id score-entity-id reward-dptf-id))
                            (WI_RpsMember fvt-id score-entity-id reward-dptf-id
                                (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id reward-dptf-id)
                            )
                            true
                        )
                        (let
                            (
                                (score-entity-type:integer (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id))
                                (swpair:string (UR_FVT-SEL|Swpair fvt-id score-entity-id))
                                (delegation:bool (UR_FVT-SEL|Delegation fvt-id score-entity-id))
                                ;; W_i (numerator): delegation ⇒ effective capture (uptime-adjusted, 0 if expired); else staked value
                                (w-i:decimal
                                    (if delegation
                                        (URC_MemberEffectiveCapture fvt-id score-entity-id)
                                        (URC_MemberLevel2Weight fvt-id score-entity-type score-entity-id swpair)))
                                ;; ideal capacity: delegation ⇒ capture-units; else == W_i (so its gap is 0)
                                ;;DERIVED (PureV42), and this one failed SILENTLY rather than
                                ;;loudly: `royalty-i = amount * (ideal-i - w-i) / S`, so a stale
                                ;;ideal of 0 against a live w-i of 19 makes the shortfall
                                ;;NEGATIVE. It must come from the same place `w-i` does, or the
                                ;;two can disagree about one quantity.
                                (ideal-i:decimal
                                    (if delegation (URC_MemberEffectiveCaptureUnits fvt-id score-entity-id) w-i))
                                (member-slice:decimal (floor (/ (* amount w-i) S) reward-prec))
                                ;; uptime shortfall for this member (0 for a normal member; ideal-i == w-i)
                                (royalty-i:decimal (floor (/ (* amount (- ideal-i w-i)) S) reward-prec))
                                (total-deb:decimal (URC_ScoreEntityMemberTier2Divisor fvt-id score-entity-type score-entity-id))
                                ;; DSA operator fee: split the member-slice — the member index L_i advances by the
                                ;; NET (1−fee) so EVERY staker accrues net, and the whole fee slice is credited
                                ;; DIRECT to the operator's pending ⇒ operator earns own-share + fee (effective
                                ;; own + fee·Σdelegators), delegators (1−fee), conserved. Only when a delegation
                                ;; member has an operator fee AND live stakers (total-deb>0). Fee never touches a
                                ;; stored weight, so a fee change reprices only the NEXT inject (O(1)).
                                (operator:string (if delegation (UR_FVT-AF|Operator fvt-id score-entity-id) BAR))
                                (fee-per-mille:integer
                                    (if (fold (and) true [delegation (!= operator BAR) (> total-deb 0.0)])
                                        (UR_FVT-AF|FeePerMille fvt-id score-entity-id)
                                        0))
                                (member-slice-fee:decimal
                                    (if (> fee-per-mille 0)
                                        (floor (/ (* member-slice (dec fee-per-mille)) 1000.0) reward-prec)
                                        0.0))
                                (member-slice-net:decimal (- member-slice member-slice-fee))
                                (g-i:decimal (UR_FVT-RM|LastFarmRpsG fvt-id score-entity-id reward-dptf-id))
                                (L-i:decimal (UR_FVT-RM|MemberDebRps fvt-id score-entity-id reward-dptf-id))
                                (ptr:decimal (UR_FVT-RM|PendingMemberRewards fvt-id score-entity-id reward-dptf-id))
                                (L-i-work:decimal
                                    (if (and (> total-deb 0.0) (> ptr 0.0))
                                        (+ L-i (floor (/ ptr total-deb) CT_FVT_RPS_PREC))
                                        L-i
                                    )
                                )
                                (ptr-work:decimal
                                    (if (and (> total-deb 0.0) (> ptr 0.0)) 0.0 ptr)
                                )
                                (new-li:decimal
                                    (if (> total-deb 0.0)
                                        (+ L-i-work (floor (/ member-slice-net total-deb) CT_FVT_RPS_PREC))
                                        L-i-work
                                    )
                                )
                                (new-ptr:decimal
                                    (if (and (= total-deb 0.0) (> member-slice-net 0.0))
                                        (floor (+ ptr-work member-slice-net) reward-prec)
                                        ptr-work
                                    )
                                )
                            )
                            (WW_RpsMember fvt-id score-entity-id reward-dptf-id
                                (UDC_FVT|RPS|Member g-i new-li new-ptr fvt-id score-entity-id reward-dptf-id)
                            )
                            ;; DOMINANCE_SPLIT only. A FARM's index is PER MEMBER, so the row is
                            ;; too -- a lane-level delta would replay every farm user against the
                            ;; whole farm's index. Delta spans the ptr flush (§11).
                            (XI_DomRecord fvt-id reward-dptf-id score-entity-id dom-epoch dom-v
                                (- new-li L-i) new-li)
                            ;; #10 credit: this member's routed slice enters its mini-vault (Tier-1 dust sweep).
                            ;; The FULL slice enters (net rides L_i, fee rides operator pending) so paid == routed.
                            (WU_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id
                                (+ (UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id) member-slice)
                            )
                            ;; DSA operator fee: credit the whole fee slice DIRECT to the operator's pending
                            ;; (survives deb refresh — pending is a free additive term, never scaled by weight).
                            ;; No row pre-creation: this used to ensure the row at L_i, so an
                            ;; operator who is ALSO a staker here forfeited their own Tier-1
                            ;; accrual to receive a fee. WU_ writes at the read-side default,
                            ;; harmless when deb is 0 and correct when it is not.
                            (if (> member-slice-fee 0.0)
                                (WU_RpsUser|PendingRewards operator fvt-id score-entity-id reward-dptf-id
                                    (+ (UR_FVT-RU|PendingRewards operator fvt-id score-entity-id reward-dptf-id) member-slice-fee))
                                true
                            )
                            ;; thread the uptime-shortfall accumulator (royalty-i is 0 for a normal member)
                            (+ royalty-acc royalty-i)
                        )
                    )
                )
                0.0
                member-ids
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WI_RpsMember, WW_RpsMember,
    ;;Protection:          WU_MemberVault|AvailableRewards
    (defun XI_2|SettleMemberTier2:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Internal (phase 2.1 · depth 2 · 2a]): Tier-2 settle per reward DPTF on FVT|T|RPS|Member. \
            \ Farm: floor(W_i×(G−g_i), 48). Vault/Treasury: floor(D_i×(G−g_i), 48). Flush pending-member-rewards when deb > 0."
        ;; SECURE: granted by WI_RpsMember / WW_RpsMember (underlying W_).
        (do
            (if (not (URC_FvtRpsMemberRowExists fvt-id score-entity-id reward-dptf-id))
                (WI_RpsMember fvt-id score-entity-id reward-dptf-id
                    (UDC_FVT|RPS|Member 0.0 0.0 0.0 fvt-id score-entity-id reward-dptf-id)
                )
                true
            )
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    ;;
                    (fvt-class:integer (UR_FVT|FvtClass fvt-id))
                    (G:decimal (UR_FVT-RG|CurrentRps fvt-id reward-dptf-id))
                    (g-i:decimal (UR_FVT-RM|LastFarmRpsG fvt-id score-entity-id reward-dptf-id))
                    (total-deb:decimal (URC_ScoreEntityMemberTier2Divisor fvt-id score-entity-type score-entity-id))
                    (L-i:decimal (UR_FVT-RM|MemberDebRps fvt-id score-entity-id reward-dptf-id))
                    (ptr:decimal (UR_FVT-RM|PendingMemberRewards fvt-id score-entity-id reward-dptf-id))
                    (reward-prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                    (L-i-work:decimal
                        (if (and (> total-deb 0.0) (> ptr 0.0))
                            (+ L-i (floor (/ ptr total-deb) CT_FVT_RPS_PREC))
                            L-i
                        )
                    )
                    (ptr-work:decimal
                        (if (and (> total-deb 0.0) (> ptr 0.0)) 0.0 ptr)
                    )
                )
                (if (= G g-i)
                    (if (and (> total-deb 0.0) (> ptr 0.0))
                        (WW_RpsMember fvt-id score-entity-id reward-dptf-id
                            (UDC_FVT|RPS|Member g-i L-i-work ptr-work fvt-id score-entity-id reward-dptf-id)
                        )
                        true
                    )
                    (let
                        (
                            (weight:decimal (URC_ScoreEntityMemberWeight fvt-id score-entity-type score-entity-id))
                            (earned:decimal (floor (* weight (- G g-i)) CT_FVT_RPS_PREC))
                            (new-li:decimal
                                (if (> total-deb 0.0)
                                    (+ L-i-work (floor (/ earned total-deb) CT_FVT_RPS_PREC))
                                    L-i-work
                                )
                            )
                            (new-ptr:decimal
                                (if (and (= total-deb 0.0) (> earned 0.0))
                                    (floor (+ ptr-work earned) reward-prec)
                                    ptr-work
                                )
                            )
                        )
                        (WW_RpsMember fvt-id score-entity-id reward-dptf-id
                            (UDC_FVT|RPS|Member G new-li new-ptr fvt-id score-entity-id reward-dptf-id)
                        )
                        ;; #10 credit: vault Tier-2 earned enters this member's mini-vault (Tier-1 dust sweep)
                        (WU_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id
                            (+ (UR_FVT-MV|AvailableRewards fvt-id score-entity-id reward-dptf-id) earned)
                        )
                    )
                )
            )
            (UC_EmptyOc)
        )
    )

    (defun URHC_BelowShareOfPayout:decimal
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string payout:decimal)
        @doc "The BELOW-dominance part of <payout>: banked below-share + a replay of the epochs \
            \ this user has missed, CLAMPED to <payout> (the two are floored independently, and \
            \ without the clamp the ABOVE share could go negative). 0.0 on any other lane kind. \
            \ HEAVY (`URHC_`). See HANDOFF-vesta-dominance-lane §27."
        (let
            (
                (lane-epoch:integer (UR_FVT-RG|Epoch fvt-id reward-dptf-id))
            )
            (if (= lane-epoch 0)
                0.0
                (let*
                    (
                        (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                        (scope:string (if (= (UR_FVT|FvtClass fvt-id) 0) score-entity-id BAR))
                        (raw:decimal
                            (+ (UR_FVT-RU|BelowShare user-id fvt-id score-entity-id reward-dptf-id)
                               (ref-DOM::URHC_BelowShare fvt-id reward-dptf-id scope
                                   (UR_FVT-RU|LastEpoch user-id fvt-id score-entity-id reward-dptf-id)
                                   lane-epoch
                                   (URC_UserDominanceFigure user-id pool-id fvt-id score-entity-type score-entity-id)
                                   (URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id)
                                   (ref-DOM::URC_UserDominanceFactor user-id)
                                   (ref-DPTF::UR_Decimals reward-dptf-id))))
                    )
                    (if (> raw payout) payout raw)
                )
            )
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_1|DominanceSplitPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string payout:decimal)
        @doc "PHASE 1.1 for a DOMINANCE_SPLIT lane: the collector is NOT paid the lane token. \
            \ <payout> is BURNED from AQP custody and the ELITE-SCALED pair minted back. \
            \ \
            \ THE TWO SIDES NO LONGER BALANCE, AND THAT IS THE MECHANIC (owner, 2026-12-02). \
            \ What is burned is what the lane funded; what is minted is what the collector's \
            \ NATIVE elite AURYN entitles them to, which is up to 4.364785x more. The extra \
            \ The lane token is never held by anybody -- a collect converts it into the pair \
            \ in one breath, so `mint the top-up, then burn it` would be two writes with the \
            \ same net effect as minting more than was burned. The difference IS the top-up. \
            \ CONSERVATION STILL HOLDS, AGAINST THE SCALED TOTAL: below + above = payout x M, \
            \ each leg floored to the token's own precision. Since M >= 1.0 and the nominal \
            \ legs are already at that precision, each scaled leg is >= its nominal self, so \
            \ the bonus can never come out negative -- which is what lets XE_BumpMint take it \
            \ as a subtraction rather than guarding it. \
            \ \
            \ <payout> IS NOT THE COLLECTOR'S OWN ACCRUAL, AND THAT IS WHY THE ABOVE LEG IS \
            \ COMPUTED AND THE BELOW LEG SUBTRACTED, rather than the other way round. On a \
            \ LAST-CLAIMANT SWEEP -- URC_CollectClaimableRewards' gc = 1 branch, or mc = 1 on \
            \ a farm member -- <payout> is the whole lane remainder and EXCEEDS <own> by the \
            \ accumulated per-inject floor dust. Deriving `above` as `payout - below` therefore \
            \ put every unit of that dust into CONDENSED, for a staker who might be entirely \
            \ beneath their Dominance Point. Owner ruling, 2026-12-02: \
            \ \
            \   `the last claimant sweep dust always has to be claimed as the below token, \
            \    not the above token` \
            \ \
            \ So `above-base` is the collector's OWN above-dominance share, read off <own>, and \
            \ `raw-base = payout - above-base` absorbs the dust by construction. The two sum to \
            \ <payout> exactly, so conservation is unchanged. \
            \ IT IS NOT MERELY KINDER, IT IS THE SAFE DIRECTION: Raw reaches C_MintFrozenVesta \
            \ at up to 2.25x where Condensed reaches only C_MintBlessedVesta at 1:1, so dust in \
            \ the Raw leg is worth MORE to the collector and is bounded by the dust itself -- \
            \ while treating a sweep's whole remainder as above-dominance would have charged \
            \ the longest-staying staker for the lane's rounding. \
            \ OFF A SWEEP NOTHING CHANGES: payout = own, so above-base = payout - own-below and \
            \ raw-base = own-below, bit for bit what the previous form computed. And at \
            \ M = 1.0 the whole function reduces EXACTLY to the pre-multiplier behaviour. \
            \ See DEFECT-LEDGER 8.62. \
            \ WHY M IS SAMPLED HERE AND NOT STORED PER EPOCH: the lane's epoch rows carry one \
            \ account-free scalar each, which is what keeps inject O(1) in stakers. Storing a \
            \ per-account multiplier per epoch would scale the lane with its users -- the one \
            \ thing this design exists not to do. The cost is that a long unsettled window is \
            \ scaled at the multiplier held AT COLLECT; see SPEC-vesta-elite-capacity.md §5. \
            \ Mint credits the EXECUTOR, so AQP mints to itself then transfers. No role grant \
            \ needed (autonomic; TX-DE2E-00). require SECURE. §27."
        (require-capability (SECURE))
        (let*
            (
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-DOM:module{AcquisitionDominanceV3} AQP-DOM)
                (below:string (UR_FVT-RG|BelowDptfId fvt-id reward-dptf-id))
                (above:string (UR_FVT-RG|AboveDptfId fvt-id reward-dptf-id))
                (prec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                ;; the elite capacity multiplier M, read from the collector's NATIVE elite AURYN
                (m:decimal (ref-DOM::URC_UserEliteMultiplier collector))
                ;; the collector's OWN accrual -- NOT <payout>. Recomputed rather than threaded
                ;; because this is PHASE 1.1, before any settle, so it is bit for bit the figure
                ;; URC_CollectClaimableRewards derived one frame up, from the same reader.
                (own:decimal
                    (URC_UserOwnClaimable collector pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
                ;; the ABOVE leg is the collector's own above-dominance share and NOTHING ELSE
                (own-above:decimal
                    (- own (URHC_BelowShareOfPayout collector pool-id fvt-id score-entity-type
                               score-entity-id reward-dptf-id own)))
                ;; clamped so <raw-base> cannot go negative if a sweep ever pays LESS than own
                (above-base:decimal (if (> own-above payout) payout own-above))
                ;; ...so the SWEEP DUST falls to BELOW by subtraction. Owner ruling 2026-12-02:
                ;; "the last claimant sweep dust always has to be claimed as the below token".
                (raw-base:decimal (- payout above-base))
                ;; and the same split, scaled
                (raw:decimal (floor (* raw-base m) prec))
                (above-amt:decimal (floor (* above-base m) prec))
            )
            ;; the lane-token ledger: nominal funded, elite bonus, and the two legs minted.
            ;; BEFORE the movements, so a failure anywhere below rolls the row back with them.
            (ref-DOM::XE_BumpMint reward-dptf-id payout
                (- (+ raw above-amt) payout) raw above-amt)
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    ;; 1. the lane token leaves existence -- a DOMINANCE_SPLIT lane's reward
                    ;;    token is an emission CARRIER, not a holding: nobody is meant to hold it
                    (ref-DPTF::C_Burn patron AQP|SC_NAME reward-dptf-id payout)
                    ;; 2. the BELOW share, minted then handed over
                    (if (> raw 0.0) (ref-DPTF::C_Mint patron AQP|SC_NAME below raw false) (UC_EmptyOc))
                    (if (> raw 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector below raw true) (UC_EmptyOc))
                    ;; 3. and the ABOVE share. Both guards matter: a user wholly on one side of the
                    ;;    Dominance Point makes the other amount exactly 0, and minting zero of a
                    ;;    token is a write that says nothing and still bills.
                    (if (> above-amt 0.0) (ref-DPTF::C_Mint patron AQP|SC_NAME above above-amt false) (UC_EmptyOc))
                    (if (> above-amt 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector above above-amt true) (UC_EmptyOc))
                ]
                []
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsUser|BelowSettle
    (defun XI_DomBankBelow:string
        (user-id:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string new-pending:decimal)
        @doc "Bank the RAW share of this user's accrual. No-op off a DOMINANCE_SPLIT lane. \
            \ ONE IMPLEMENTATION, SHARED WITH COLLECT: the share itself is URHC_BelowShareOfPayout, \
            \ the same function XI_1|DominanceSplitPay pays from and URC_LiveClaimableSplit \
            \ previews. Settle and collect cannot disagree about a user's split because there is \
            \ no second copy of the arithmetic to drift. \
            \ <new-pending> is the figure just banked, and the share is clamped to it. \
            \ require SECURE (granted by WU_RpsUser|BelowSettle)."
        (let
            (
                (lane-epoch:integer (UR_FVT-RG|Epoch fvt-id reward-dptf-id))
            )
            (if (= lane-epoch 0)
                "not a dominance lane"
                (WU_RpsUser|BelowSettle user-id fvt-id score-entity-id reward-dptf-id
                    (URHC_BelowShareOfPayout user-id pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id new-pending)
                    lane-epoch)
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsUser|PendingRewards
    (defun XI_2|BankUserTier1Pending:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Internal (phase 2.1 · depth 2 · 2b]): bank user pending at OLD deb — UrStoa XI_URV|UpdatePendingRewards. \
            \ Does not advance last-rps (phase 2.4 XI_CheckpointStakeRps)."
        ;; SECURE: granted by WU_RpsUser|PendingRewards (underlying W_).
        (do
            (let
                (
                    ;;
                    (deb-old:decimal (URC_ScoreEntityUserWeight beneficiary-id fvt-id pool-id score-entity-type score-entity-id))
                    (new-pending:decimal (URC_UserTier1AvailableRewards beneficiary-id fvt-id score-entity-id reward-dptf-id deb-old))
                )
                (WU_RpsUser|PendingRewards beneficiary-id fvt-id score-entity-id reward-dptf-id new-pending)
                ;; DOMINANCE_SPLIT only: bank the Raw share of the SAME accrual, at the SAME old
                ;; deb, in the same breath. Keeping the two writes adjacent is what guarantees
                ;; below-share can never describe a different accrual than pending-rewards does.
                (XI_DomBankBelow beneficiary-id pool-id fvt-id score-entity-type score-entity-id
                    reward-dptf-id new-pending)
            )
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FixUserMemberDeb:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Single-member convenience: scans the FVT's reward rows once, then delegates to XI_FixUserMemberDebIn."
        (require-capability (SECURE))
        (XI_FixUserMemberDebIn user-id fvt-id score-entity-type score-entity-id (URH_FVT-RG|EnabledRewardRows fvt-id))
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FixUserMemberDebIn:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-rows:[string])
        @doc "FIX one (user, member) settling over PRE-COMPUTED `reward-rows` (the FVT's enabled reward-dptf ids — \
            \ batch-invariant), so a chunk fix scans FVT|T|RPS|Global ONCE, not per (user × member). \
            \ Iff the member is deb-based (singular or NON-true triplet) AND stale for this \
            \ user — (1) SETTLE the user's pending at the OLD deb across ALL of the FVT's enabled reward-dptfs and \
            \ advance each last-rps to its current index (settle-before-weight-change MUST cover every stream, \
            \ because the deb-score is shared across streams); (2) refresh the SCORE deb-score(s) to the live \
            \ Elite-DEB (each triplet leg at its OWN aqpool-link); (3) resync the FVT total-deb mirror by the \
            \ member delta; (4) for a TRUE triplet, re-snapshot its lanes so the maintained columns track the new \
            \ deb (the PAYING weight is read live, so this is bookkeeping, not a payout input). \
            \ No-op only when fresh — the old 'or a TRUE triplet (deb-independent lanes)' exemption is gone as \
            \ of 2026-10-08, since triplet weights are deb-scores now. Does NOT pay out. \
            \ NOTE: assumes the user's RPS|User rows exist for every enabled reward-dptf (ensured at stake); a \
            \ reward-dptf enabled AFTER the user staked is a known edge (ensure-rows-first) — TODO."
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (triplet:bool (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (bronze-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id) score-entity-id))
                (silver-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id) score-entity-id))
                (golden-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id) score-entity-id))
                ;; settle basis pool: singular -> its own; triplet -> silver leg (URC_ weight ignores pool for triplets)
                (member-pool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id))
            )
            (if (URC_FvtMemberDebNeedsFix fvt-id user-id score-entity-type score-entity-id)
                (let
                    (
                        (pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}]
                            [ {"fvt-id"            : fvt-id
                              ,"score-entity-type" : score-entity-type
                              ,"score-entity-id"   : score-entity-id
                              ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)} ])
                    )
                    ;; 1. settle EVERY reward stream at OLD deb, then advance its last-rps to the current index
                    (map
                        (lambda (rdptf:string)
                            (do
                                (XI_2|BankUserTier1Pending user-id member-pool fvt-id score-entity-type score-entity-id rdptf)
                                (WU_RpsUser|LastRps user-id fvt-id score-entity-id rdptf
                                    (URC_FvtTier1IndexRps fvt-id score-entity-id rdptf))))
                        reward-rows)
                    ;; 2. refresh the SCORE deb-score(s) to live (each triplet leg at its OWN pool)
                    (if triplet
                        (map
                            (lambda (sid:string) (ref-SCR::XE_RefreshUserScoreDeb user-id (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                            [ bronze-id silver-id golden-id ])
                        (ref-SCR::XE_RefreshUserScoreDeb user-id member-pool score-entity-id))
                    ;; 3. resync the FVT total-deb mirror by the member delta
                    (XI_SyncFvtTotalDebMirrors pre-member-debs)
                    ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L4852 (moved verbatim, not dropped)
                    (if (and triplet (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id))
                        (XI_SyncTripletLaneWeights user-id
                            [(UDC_FVT|SettleScorePlan score-entity-type score-entity-id fvt-id [])])
                        (UC_EmptyOc))
                )
                (UC_EmptyOc)
            )
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_SweepRecomputeUserMember:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string swept-boost-class-id:string)
        @doc "Single-holder convenience: scans the FVT's reward rows once, then delegates to XI_SweepRecomputeUserMemberIn."
        (require-capability (SECURE))
        (XI_SweepRecomputeUserMemberIn user-id fvt-id score-entity-type score-entity-id swept-boost-class-id (URH_FVT-RG|EnabledRewardRows fvt-id))
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_SweepRecomputeUserMemberIn:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string swept-boost-class-id:string reward-rows:[string])
        @doc "Re-score sweep per-holder recompute settling over PRE-COMPUTED `reward-rows` (batch-invariant) — a \
            \ sweep chunk scans FVT|T|RPS|Global once, not per holder. \
            \ [orig] for one (user, member) after an anchor in `swept-boost-class-id` \
            \ was removed/re-priced GLOBALLY. Order matters: (1) SETTLE every reward stream at the OLD weight + \
            \ advance last-rps (banks pending before any weight change); then dispatch — TRUE triplet (deb- \
            \ independent) → (2t) refold the Level-1 lanes at the live promile; deb-based (singular / non-true \
            \ triplet) → (2) REFOLD the holder's aggregate-promile for the swept class (ANK — the DEEPER recompute \
            \ XI_FixUserMemberDeb omits, since a DEF change makes the stored aggregate stale), (3) refresh the SCORE \
            \ deb-score(s) at the new aggregate, (4) resync the FVT total-deb mirror. Reuses the SAME leaf primitives \
            \ as the deb-fix, re-ordered to insert the aggregate refold. NO 2e penalty (owner-initiated, D4). \
            \ require SECURE."
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (triplet:bool (= score-entity-type CT_SCORE_ENTITY_TRIPLET))
                (triplet-true:bool (and (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletTrueTriplet score-entity-id)))
                (silver-id:string (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET) (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id) score-entity-id))
                ;; settle basis pool: singular → its own; triplet → silver leg (URC_ weight ignores pool for triplets)
                (member-pool:string (ref-SCR::UR_SCR|ScoreAqpoolLink silver-id))
            )
            ;; 1. settle EVERY reward stream at OLD weight, then advance its last-rps to the current index
            (map
                (lambda (rdptf:string)
                    (do
                        (XI_2|BankUserTier1Pending user-id member-pool fvt-id score-entity-type score-entity-id rdptf)
                        (WU_RpsUser|LastRps user-id fvt-id score-entity-id rdptf
                            (URC_FvtTier1IndexRps fvt-id score-entity-id rdptf))))
                reward-rows)
            ;; 2. refold the holder's aggregate-promile for the swept class — EVERY member kind needs it, because
            ;;    the promile is what SCORE multiplies the base by to get the boost part. Must precede the refresh.
            (ref-ANK::XE_RecomputeUserBoostAggregates user-id [swept-boost-class-id])
            ;; CHANGED 2026-10-08: there used to be a `triplet-true` fork here that refolded ONLY the lanes for a
            ;; true triplet and skipped the SCORE deb refresh, because lanes were computed from base × promile and
            ;; owed nothing to deb. Lanes ARE the legs' deb-scores now, so skipping the refresh would leave the
            ;; swept class's boost part stale in the very rows the weight is read from. One path for everyone.
            (let
                (
                    (pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}]
                        [ {"fvt-id"            : fvt-id
                          ,"score-entity-type" : score-entity-type
                          ,"score-entity-id"   : score-entity-id
                          ,"pre-deb"           : (URC_ScoreEntityMemberDebWeight score-entity-type score-entity-id)} ])
                )
                ;; 3. refresh the SCORE deb-score(s) at the new aggregate (triplet legs at their OWN pools)
                (if triplet
                    (map
                        (lambda (sid:string) (ref-SCR::XE_RefreshUserScoreDeb user-id (ref-SCR::UR_SCR|ScoreAqpoolLink sid) sid))
                        [ (ref-SCR::UR_SCR|TripletBronzeScoreId score-entity-id) silver-id (ref-SCR::UR_SCR|TripletGoldenScoreId score-entity-id) ])
                    (ref-SCR::XE_RefreshUserScoreDeb user-id member-pool score-entity-id))
                ;; 4. resync the FVT total-deb mirror by the member delta
                (XI_SyncFvtTotalDebMirrors pre-member-debs)
                ;; 5. TRUE triplet: re-snapshot the maintained lane columns at the refreshed deb (bookkeeping).
                (if triplet-true
                    (XI_SyncTripletLaneWeights user-id
                        [(UDC_FVT|SettleScorePlan score-entity-type score-entity-id fvt-id [])])
                    true)
            )
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FixUserFvtDebIn:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string members:[string] reward-rows:[string])
        @doc "Fix the user's stale deb-based members among PRE-COMPUTED `members`, settling over PRE-COMPUTED \
            \ `reward-rows` — both batch-invariant, so a chunk fix scans FVT|T|ScoreEntityLink AND FVT|T|RPS|Global \
            \ ONCE, not once per user/member. require SECURE."
        (require-capability (SECURE))
        (map
            (lambda (member-id:string)
                (XI_FixUserMemberDebIn user-id fvt-id (UR_FVT-SEL|ScoreEntityType fvt-id member-id) member-id reward-rows))
            members)
        (UC_EmptyOc)
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FixUserFvtDeb:object{IgnisCollectorV4.OutputCumulator}
        (user-id:string fvt-id:string)
        @doc "Fix ALL of a user's stale deb-based members in the FVT. Single-user convenience (one member scan); \
            \ bulk callers use XI_FixUserFvtDebIn with a hoisted member list."
        (require-capability (SECURE))
        (XI_FixUserFvtDebIn user-id fvt-id (URH_FvtEnabledScoreEntityIdsForFvt fvt-id) (URH_FVT-RG|EnabledRewardRows fvt-id))
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FixUserFvtDebPenalized:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string user-id:string)
        @doc "ENFORCED-INJECT variant: fix ALL the user's stale members (XI_FixUserFvtDeb) AND record the 2e \
            \ forced-fix count on (fvt, reward-dptf, user) = how many members were stale (counted BEFORE the fix). \
            \ The user pays that × RATE non-discountable IGNIS at his next collect of this lane. Self-fixing at \
            \ collect (PHASE 6) uses plain XI_FixUserFvtDeb and is NOT penalized. require SECURE."
        (require-capability (SECURE))
        (XI_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id user-id (URH_FvtEnabledScoreEntityIdsForFvt fvt-id) (URH_FVT-RG|EnabledRewardRows fvt-id))
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FixUserFvtDebPenalizedIn:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string user-id:string members:[string] reward-rows:[string])
        @doc "Hoisted twin of XI_FixUserFvtDebPenalized: count + fix the user's stale members among PRE-COMPUTED \
            \ `members`, settling over PRE-COMPUTED `reward-rows` (count + fix + settle all reuse the ONE member \
            \ list AND ONE reward-rows list — no per-user re-scan). require SECURE."
        (require-capability (SECURE))
        (let
            (
                (n:integer (URC_FvtUserStaleMemberCountIn fvt-id user-id members))
            )
            (XI_FixUserFvtDebIn user-id fvt-id members reward-rows)
            (WU_FvtForcedFixCount|Add fvt-id reward-dptf-id user-id n)
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_DistributeInjectAmount:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Escrow-aware distribution of `amount` (already in AQP|SC_NAME custody) to the CURRENT stakers of one \
            \ reward lane — the shared PHASE 2+3 core used by BOTH an instant inject (XI_FvtInjectCore) and a stream \
            \ drip (XI_ReleaseStream), so a streamed release is IDENTICAL to an instant inject of the same amount. \
            \ FLUSH (divisor > 0): R_eff = amount + zombie; FARM split-at-inject over fresh S, VAULT/TREASURY \
            \ G += R_eff / deb-sum; available-rewards += R_eff; zombie → 0. ESCROW (divisor 0, no stakers): hold \
            \ `amount` as zombie-rewards, touch nothing else (kept out of the M1 last-claimant sweep). require SECURE."
        (require-capability (SECURE))
        (let
            (
                (zombie:decimal (UR_FVT-RG|ZombieRewards fvt-id reward-dptf-id))
                ;;FRESH FOR BOTH CLASSES SINCE 2026-12-05. The vault/treasury branch read
                ;;`URC_InjectDenominator` -- a delta-maintained mirror that had drifted on 4 of
                ;;7 live lanes, stranding 83% of every injection into BloodshedTreasury. The
                ;;farm branch was already fresh; the lesson had been learned on one branch and
                ;;never carried to the other. See rps-design-notes.md 24.
                (denominator:decimal (URC_InjectDenominatorFresh fvt-id))
            )
            (if (> denominator 0.0)
                ;; FLUSH — distribute amount + any escrowed zombie to the CURRENT stakers.
                (let*
                    (
                        (eff:decimal (+ amount zombie))
                        ;; DOMINANCE_SPLIT only; 0/0.0 otherwise. In the FLUSH branch on purpose:
                        ;; an ESCROW inject moves no index and must not burn an epoch (§23).
                        (dom-epoch:integer (XI_DomOpenEpoch fvt-id reward-dptf-id))
                        ;;V, not g -- AQP-DOM derives the point and its ceiling from it.
                        (dom-v:decimal (if (= dom-epoch 0) 0.0 (XI_DomScalar fvt-id)))
                    )
                    (let
                        (
                            ;; farm split RETURNS the DSA uptime shortfall (0 for a normal farm); vault/treasury has none.
                            (royalty:decimal
                                (if (= (UR_FVT|FvtClass fvt-id) 0)
                                    (XI_1|FarmSplitInject fvt-id reward-dptf-id eff denominator dom-epoch dom-v)
                                    (let
                                        (
                                            (gained:decimal (UC_ComputeInjectGainedRps eff denominator))
                                            (old-g:decimal (UR_FVT-RG|CurrentRps fvt-id reward-dptf-id))
                                        )
                                        (WU_RpsGlobal|CurrentRps fvt-id reward-dptf-id (+ old-g gained))
                                        ;; VAULT/TREASURY: one shared index, so ONE history row per
                                        ;; inject under the lane sentinel -- O(1) in members.
                                        (XI_DomRecord fvt-id reward-dptf-id BAR dom-epoch dom-v
                                            gained (+ old-g gained))
                                        0.0)
                                )
                            )
                        )
                        ;; available-rewards enters G only NOW (the flush) — bump by R_eff MINUS the DSA uptime
                        ;; shortfall (royalty is 0 for a normal farm / vault ⇒ the full R_eff, exactly as before).
                        (WU_RpsGlobal|AvailableRewards fvt-id reward-dptf-id
                            (+ (UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id) (- eff royalty)))
                        ;; DSA: the uptime shortfall accrues to the royalty pool (custodied, out of available / G /
                        ;; the M1 last-claimant sweep). Skip the write when there is none (non-delegation / full uptime).
                        (if (> royalty 0.0)
                            (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id
                                (+ (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id) royalty))
                            "no royalty")
                        ;; zombie fully consumed by this flush (skip the write when there was none).
                        (if (> zombie 0.0)
                            (WU_RpsGlobal|ZombieRewards fvt-id reward-dptf-id 0.0)
                            "no escrow to clear")
                    )
                )
                ;; ESCROW — no stakers (divisor 0): park `amount` in limbo, available-rewards untouched.
                (WU_RpsGlobal|ZombieRewards fvt-id reward-dptf-id (+ zombie amount))
            )
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_ReleaseStream:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string)
        @doc "The DRIP / checkpoint for one reward lane. Releases the vested-since-last-drip slice of every active \
            \ stream and distributes it via XI_DistributeInjectAmount (so a stream === an instant inject of that \
            \ slice; a zero-weight interval escrows to zombie). Per stream: rel = min(rate * elapsed, amount - \
            \ released), or the exact remainder once finished (flush → zero dust). Survivors are compacted to \
            \ positions 1..k; finished streams are pruned (freeing slots). Fast no-op when stream-count = 0. \
            \ require SECURE (writes G / available-rewards / the stream ledger)."
        (require-capability (SECURE))
        (let
            (
                (count:integer (UR_FVT-RG|StreamCount fvt-id reward-dptf-id))
            )
            (if (= count 0)
                (UC_EmptyOc)                                        ;; fast path — no stream on this lane
                (let*
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                        (now:time (at "block-time" (chain-data)))
                        (last:time (UR_FVT-RG|StreamLastRelease fvt-id reward-dptf-id))
                        ;; released amounts must be conformant to the reward token's precision — rate*elapsed is a
                        ;; high-precision product, so FLOOR each slice to the token's decimals (the finish-flush later
                        ;; releases amount-released, recovering the accumulated crumbs → exact per-stream conservation).
                        (reward-dec:integer (ref-DPTF::UR_Decimals reward-dptf-id))
                        ;; walk positions 1..count → { total released this drip, survivor rows (released advanced) }
                        (walk:object
                            (fold
                                (lambda (acc:object idx:integer)
                                    (let*
                                        (
                                            (s:object{AcquisitionSchemasV10.FVT|RPS|Stream} (UR_FVT-RS|Stream fvt-id reward-dptf-id idx))
                                            (remaining:decimal (- (at "amount" s) (at "released" s)))
                                            (finished:bool (>= now (at "finish" s)))
                                            (rel:decimal
                                                (if finished
                                                    remaining                             ;; exact-remainder flush
                                                    (let
                                                        (
                                                            (by-rate:decimal (floor (* (at "rate" s) (diff-time now last)) reward-dec))
                                                        )
                                                        (if (> by-rate remaining) remaining by-rate)
                                                    )))
                                        )
                                        { "total" : (+ (at "total" acc) rel)
                                        , "keep"  :
                                            (if finished
                                                (at "keep" acc)                           ;; pruned — freed slot
                                                (+ (at "keep" acc)
                                                   [ (UDC_FVT|RPS|Stream (at "rate" s) (at "finish" s) (at "amount" s)
                                                        (+ (at "released" s) rel) fvt-id reward-dptf-id idx) ]))
                                        }
                                    )
                                )
                                { "total" : 0.0, "keep" : [] }
                                (enumerate 1 count)
                            )
                        )
                        (total:decimal (at "total" walk))
                        (survivors:[object{AcquisitionSchemasV10.FVT|RPS|Stream}] (at "keep" walk))
                        (k:integer (length survivors))
                    )
                    ;; 1. distribute the released slice (also flushes escrowed zombie; zero-weight interval → zombie)
                    (if (> total 0.0) (XI_DistributeInjectAmount fvt-id reward-dptf-id total) (UC_EmptyOc))
                    ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L5133 (moved verbatim, not dropped)
                    (if (> total 0.0) (XI_2|RestoreUnclaimedFromCounts fvt-id reward-dptf-id) (UC_EmptyOc))
                    ;; 2. rewrite survivors compacted to positions 1..k (position field re-stamped)
                    (if (> k 0)
                        (map
                            (lambda (i:integer)
                                (let
                                    (
                                        (r:object{AcquisitionSchemasV10.FVT|RPS|Stream} (at i survivors))
                                    )
                                    (WW_RpsStream fvt-id reward-dptf-id (+ i 1)
                                        (UDC_FVT|RPS|Stream (at "rate" r) (at "finish" r) (at "amount" r)
                                            (at "released" r) fvt-id reward-dptf-id (+ i 1)))
                                ))
                            (enumerate 0 (- k 1)))
                        "no survivors")
                    ;; 3. update the lane cursor
                    (WU_RpsGlobal|StreamCount fvt-id reward-dptf-id k)
                    (WU_RpsGlobal|StreamUnreleased fvt-id reward-dptf-id
                        (- (UR_FVT-RG|StreamUnreleased fvt-id reward-dptf-id) total))
                    (WU_RpsGlobal|StreamLastRelease fvt-id reward-dptf-id now)
                    (UC_EmptyOc)
                )
            )
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FvtInjectCore:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "THE single inject-CORE for ALL FVT classes — the ONLY place inject writes exist. C_Inject, CC_Inject \
            \ and the MTX|n|C_Inject defpact terminal step all route through here (one code path to audit/fix). \
            \ (1) custody transfer R injector→AQP|SC_NAME; (2) escrow-aware distribute over the divisor — FARM \
            \ (class 0): S = fresh split-at-inject value-sum, distribute (amount + zombie) across members via \
            \ XI_1|FarmSplitInject; VAULT/TREASURY: divisor = maintained total-deb-score mirror, G += (amount + \
            \ zombie) / divisor. FLUSH (divisor > 0): available-rewards += (amount + zombie), zombie→0. ESCROW \
            \ (divisor = 0, no stakers): hold `amount` as zombie-rewards, available-rewards untouched; \
            \ (3) GAS|INJECT cumulator. Freshness is a CALLER concern: C_Inject is the naive path (distributes over \
            \ the CURRENT divisor); CC_Inject / the defpact FIX every stale member first so the divisor is live. \
            \ require SECURE. UrStoa ≡ XI_URV|UpdateVaultRPS/Supply."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                    ;;===>PHASE 0=== drip pending streams first (checkpoint) so an instant amount distributes on top of
                    ;; a freshly-released lane — a live stream + an instant inject in the same tx compose correctly.
                    (XI_ReleaseStream fvt-id reward-dptf-id)
                    ;;===>PHASE 1=== custody transfer · UrStoa ≡ C_Transfer / C_Transmit
                    (ref-TFT::C_Transfer patron injector AQP|SC_NAME reward-dptf-id amount true)
                    ;;===>PHASE 2+3=== escrow-aware distribute + available-rewards (shared with the stream drip).
                    ;; Reward tokens are ALREADY in custody. XI_DistributeInjectAmount handles both the FLUSH
                    ;; (divisor > 0 → farm split-at-inject / vault G bump, available-rewards += R_eff, zombie→0) and
                    ;; the ESCROW-on-empty case (divisor 0 → hold `amount` as zombie, kept out of the M1 sweep).
                    (XI_DistributeInjectAmount fvt-id reward-dptf-id amount)
                    ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L5201 (moved verbatim, not dropped)
                    (XI_2|RestoreUnclaimedFromCounts fvt-id reward-dptf-id)
                    (URCi_Inject op-key fvt-id [fvt-id reward-dptf-id (format "{}" [amount])])
                ]
                []
            )
        )
    )

    ;;Enforce: derived-in-flight -- the slot count is checked AFTER PHASE 0's drip has pruned finished
    ;;          streams. The value does not exist before this function runs, so no caller-side capability
    ;;          can see it; a finished stream frees its slot only once the drip prunes it.
    ;;Protection: Class 2 — SECURE
    (defun XIv_FvtAddStream:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        @doc "Streamed inject CORE (linear vesting). (0) DRIP pending streams (checkpoint + prune finished → free \
            \ slots); (0b) enforce a free stream slot on the POST-DRIP count under the FVT owner konto's Elite-tier \
            \ cap; (1) custody-transfer `amount` injector→AQP|SC_NAME (held, invisible to available-rewards until \
            \ dripped); (2) append a stream at the next compacted position (rate = amount/duration, finish = \
            \ now+duration, released 0) and bump the lane cursor (stream-count, stream-unreleased += amount, \
            \ stream-last-release = now). NO distribution here — later drips release it linearly. require SECURE."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (owner-konto:string (UR_FVT|OwnerKonto fvt-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            ;; PHASE 0 — drip (checkpoint + prune finished streams) so the shared last-release is `now` before we add
            (let
                (
                    (drip-oc:object{IgnisCollectorV4.OutputCumulator} (XI_ReleaseStream fvt-id reward-dptf-id))
                )
                ;; PHASE 0b — slot-cap on the POST-DRIP count (Elite tier of the FVT owner konto, D5)
                ;;UNTESTABLE-EXTERNALLY: XIv_FvtAddStream sits behind (require-capability (SECURE)),
                ;;and SECURE cannot be acquired from outside this module -- so no REPL negative test
                ;;can reach this line. The guard is LIVE on the in-module path; it is NOT dead code.
                (enforce (< (UR_FVT-RG|StreamCount fvt-id reward-dptf-id) (URC_MaxStreamLanes owner-konto))
                    "FVT|Stream: stream slots full for this owner's Elite tier — use a direct (instant) inject")
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        drip-oc
                        ;; PHASE 1 — custody transfer `amount` into AQP|SC_NAME (held until dripped)
                        (ref-TFT::C_Transfer patron injector AQP|SC_NAME reward-dptf-id amount true)
                        ;; PHASE 2 — append the stream at the next compacted position + bump the lane cursor
                        (let*
                            (
                                (count:integer (UR_FVT-RG|StreamCount fvt-id reward-dptf-id))
                                (now:time (at "block-time" (chain-data)))
                                (new-pos:integer (+ count 1))
                            )
                            (WW_RpsStream fvt-id reward-dptf-id new-pos
                                (UDC_FVT|RPS|Stream (/ amount (dec duration)) (add-time now duration) amount 0.0
                                    fvt-id reward-dptf-id new-pos))
                            (WU_RpsGlobal|StreamCount fvt-id reward-dptf-id new-pos)
                            (WU_RpsGlobal|StreamUnreleased fvt-id reward-dptf-id
                                (+ (UR_FVT-RG|StreamUnreleased fvt-id reward-dptf-id) amount))
                            (WU_RpsGlobal|StreamLastRelease fvt-id reward-dptf-id now)
                            (UC_EmptyOc)
                        )
                        ;; PHASE 3 — GAS (same lane event as an instant inject)
                        (URCi_Inject op-key fvt-id [fvt-id reward-dptf-id (format "{}" [amount])])
                    ]
                    []
                )
            )
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FvtSweepRecomputeChunk:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string score-entity-id:string swept-boost-class-id:string users:[string])
        @doc "Intra-module chunk: recompute a chunk of holders on one (fvt, member) after the swept anchor's global \
            \ removal — per user runs XI_SweepRecomputeUserMember (settle → aggregate/lane refold → deb + mirror). \
            \ NO fund movement, NO 2e penalty (owner sweep, D4). require SECURE. Shared by the intra-module client \
            \ CC_SweepRevokeAnchor and the cross-module wrapper XE_FvtSweepRecomputeChunk."
        (require-capability (SECURE))
        (let
            (
                (reward-rows:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
            )
            ;; DRIP each reward lane once (checkpoint) before the recompute loop → holders settle at now's index
            (map (lambda (d:string) (XI_ReleaseStream fvt-id d)) reward-rows)
            (map
                (lambda (u:string)
                    (XI_SweepRecomputeUserMemberIn u fvt-id (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id) score-entity-id swept-boost-class-id reward-rows))
                users)
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_FvtSweepRecomputeWindow:integer
        (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer)
        @doc "Recompute holders whose GLOBAL flattened index — present users concatenated across score-ids in \
            \ order — falls in [win-lo, win-hi). Per score, slice its present users to the window overlap and run \
            \ one XI_FvtSweepRecomputeChunk. sweep-in-progress makes URH_FvtPresentUsers order deterministic across \
            \ the CC-batch's txs, so (drop offset) pages without re-processing. Returns holders recomputed. The \
            \ intra-module (require SECURE) twin of MTX-AQP::XI_SweepRecomputeWindow (which forwards the SAME \
            \ per-member work via XE_FvtSweepRecomputeChunk) — both funnel through XI_FvtSweepRecomputeChunk, so \
            \ the defun+gate and defpact paths recompute identically. require SECURE."
        (require-capability (SECURE))
        (at "processed"
            (fold
                (lambda (acc:object sid:string)
                    (let
                        (
                            (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                            (seen-before:integer (at "seen" acc))
                            (fvt:string (ref-SCR::UR_SCR|ScoreFvtLink sid))
                            (member:string
                                (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid))
                        )
                        (let
                            (
                                (users:[string] (URH_FvtPresentUsers fvt))
                            )
                            (let
                                (
                                    (seen-after:integer (+ seen-before (length users)))
                                    (lo:integer (if (> win-lo seen-before) win-lo seen-before))
                                )
                                (let
                                    (
                                        (hi:integer (if (< win-hi seen-after) win-hi seen-after))
                                    )
                                    (if (> hi lo)
                                        (let
                                            (
                                                (slice:[string] (take (- hi lo) (drop (- lo seen-before) users)))
                                            )
                                            (XI_FvtSweepRecomputeChunk fvt member boost-class-id slice)
                                            {
                                            "seen"
                                            :
                                            seen-after,
                                            "processed"
                                            :
                                            (+ (at "processed" acc) (length slice))
                                            }
                                        )
                                        {"seen": seen-after, "processed": (at "processed" acc)})
                                )
                            )
                        )
                    ))
                {"seen": 0, "processed": 0}
                score-ids))
    )

    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|EarningLegCount

    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|EarningLegCount
    (defun XI_2|BumpFvtEarningLegs (fvt-id:string direction:bool)
        @doc "Internal (depth 2]): +/-1 on `FVT|RewardAggregate.earning-leg-count`, floored at 0."
        ;; SECURE: granted by WU_Fvt|EarningLegCount (underlying W_).
        (let
            (
                (old-c:integer (UR_FVT|EarningLegCount fvt-id))
            )
            (WU_Fvt|EarningLegCount fvt-id
                (if direction (+ old-c 1) (if (> old-c 0) (- old-c 1) 0)))
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_SEL|EarningUserCount
    (defun XI_2|BumpSelEarningUsers (fvt-id:string score-entity-id:string direction:bool)
        @doc "Internal (depth 2]): +/-1 on `FVT|ScoreEntityLink.earning-user-count`, floored at 0."
        ;; SECURE: granted by WU_SEL|EarningUserCount (underlying W_).
        (let
            (
                (old-c:integer (UR_FVT-SEL|EarningUserCount fvt-id score-entity-id))
            )
            (WU_SEL|EarningUserCount fvt-id score-entity-id
                (if direction (+ old-c 1) (if (> old-c 0) (- old-c 1) 0)))
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsGlobal|DormantClaimCount
    (defun XI_2|BumpRpsGlobalDormant (fvt-id:string reward-dptf-id:string direction:bool)
        @doc "Internal (depth 2]): +/-1 on the lane's `dormant-claim-count`, floored at 0."
        ;; SECURE: granted by WU_RpsGlobal|DormantClaimCount (underlying W_).
        (let
            (
                (old-c:integer (UR_FVT-RG|DormantClaimCount fvt-id reward-dptf-id))
            )
            (WU_RpsGlobal|DormantClaimCount fvt-id reward-dptf-id
                (if direction (+ old-c 1) (if (> old-c 0) (- old-c 1) 0)))
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_MemberVault|DormantClaimCount
    (defun XI_2|BumpMemberVaultDormant
        (fvt-id:string score-entity-id:string reward-dptf-id:string direction:bool)
        @doc "Internal (depth 2]): +/-1 on the member mini-vault's `dormant-claim-count`, floored at 0."
        ;; SECURE: granted by WU_MemberVault|DormantClaimCount (underlying W_).
        (let
            (
                (old-c:integer (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id reward-dptf-id))
            )
            (WU_MemberVault|DormantClaimCount fvt-id score-entity-id reward-dptf-id
                (if direction (+ old-c 1) (if (> old-c 0) (- old-c 1) 0)))
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsGlobal|UnclaimedCount
    (defun XI_2|RestoreUnclaimedFromCounts:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string)
        @doc "ACCRUAL (T1 inject · T2 stream release): reset this lane's `unclaimed-count` to the number of \
            \ legs that now have a positive claimable -- `earning-leg-count + dormant-claim-count`. \
            \ O(1), WHICH IS WHY THE SECOND COUNTER EXISTS: two point reads and one write, so inject does \
            \ not scale with the number of legs. T2 IS NOT OPTIONAL -- a streamed lane's claimables go \
            \ positive with no injection at all. \
            \ AND IT REFUSES TO RESTORE A ZERO OVER A POSITIVE STORED COUNT. Both counters read 0 on a row \
            \ that predates them, so an unguarded restore would write 0 over a lane whose legs are still \
            \ owed and the next collect would sweep the WHOLE lane to one account -- the one irreversible \
            \ direction. Skipping leaves the stored over-count: the sweep stalls, dust is RETAINED, and the \
            \ figure corrects itself at the next stake. \
            \ Full note: rps-design-notes.md 16"
        ;; SECURE: granted by WU_RpsGlobal|UnclaimedCount (underlying W_).
        ;;RETURNS AN EMPTY CUMULATOR, not the writer's string: this runs as a PHASE inside the
        ;;inject and drip cumulator chains, which are typed `[object{OutputCumulator}]`. It bills
        ;;nothing of its own -- three reads and a write, already covered by the op's own price.
        (let
            (
                (restored:integer
                    (+ (UR_FVT|EarningLegCount fvt-id)
                       (UR_FVT-RG|DormantClaimCount fvt-id reward-dptf-id)))
                (stored:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
            )
            ;;NEVER write a 0 over a positive stored count -- see the @doc. Both branches are
            ;;`:string` because the writer is, and an `if` must unify.
            (if (and (= restored 0) (> stored 0))
                (format "unclaimed-count left at {} -- S1 counters not yet repaired on {}|{}"
                    [stored fvt-id reward-dptf-id])
                (WU_RpsGlobal|UnclaimedCount fvt-id reward-dptf-id restored))
        )
        (UC_EmptyOc)
    )

    ;;Protection: Class 1 — Innate protection offered by WU_MemberVault|UnclaimedCountSet
    (defun XI_2|RestoreMemberUnclaimedFromCounts
        (fvt-id:string score-entity-id:string reward-dptf-id:string)
        @doc "ACCRUAL, tier 1: the member mini-vault twin of `XI_2|RestoreUnclaimedFromCounts` -- \
            \ `unclaimed-count := earning-user-count + dormant-claim-count` for one member on one lane. \
            \ \
            \ CARRIES THE SAME ZERO REFUSAL, for the same reason and with the same bound: before \
            \ the 2026-11-10 repair reaches a row, both counters read 0 on a pre-existing member row, \
            \ and writing that 0 over a positive stored count would arm the tier-1 `mc == 1` sweep \
            \ on a member whose users are still owed. OuroLpFarm is the one live farm and the one \
            \ lane measured holding tier-1 dust, so this is the branch that would actually fire."
        ;; SECURE: granted by WU_MemberVault|UnclaimedCount (underlying W_).
        (let
            (
                (restored:integer
                    (+ (UR_FVT-SEL|EarningUserCount fvt-id score-entity-id)
                       (UR_FVT-MV|DormantClaimCount fvt-id score-entity-id reward-dptf-id)))
                (stored:integer (UR_FVT-MV|UnclaimedCount fvt-id score-entity-id reward-dptf-id))
            )
            ;;NEVER write a 0 over a positive stored count -- see the @doc. Both branches are
            ;;`:string` because the writer is, and an `if` must unify.
            (if (and (= restored 0) (> stored 0))
                (format "member unclaimed-count left at {} -- S1 counters not yet repaired on {}|{}|{}"
                    [stored fvt-id score-entity-id reward-dptf-id])
                (WU_MemberVault|UnclaimedCountSet fvt-id score-entity-id reward-dptf-id restored))
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsGlobal|UnclaimedCount
    (defun XI_2|BumpRpsGlobalUnclaimed
        (fvt-id:string reward-dptf-id:string direction:bool)
        @doc "Internal (phase 2.35 · depth 2]): increment/decrement FVT|T|RPS|Global.unclaimed-count (UrStoa XI_URV|UpdateUnclaimedCount)."
        ;; SECURE: granted by WU_RpsGlobal|UnclaimedCount (underlying W_).
        (let
            (
                (old-uc:integer (UR_FVT-RG|UnclaimedCount fvt-id reward-dptf-id))
                (new-uc:integer
                    (if direction
                        (+ old-uc 1)
                        (if (> old-uc 0) (- old-uc 1) 0)
                    )
                )
            )
            (WU_RpsGlobal|UnclaimedCount fvt-id reward-dptf-id new-uc)
        )
    )

    ;;Protection: Class 1 — Innate protection offered by XI_2|BumpFvtEarningLegs,
    ;;Protection:          XI_2|BumpRpsGlobalDormant, XI_2|BumpSelEarningUsers,
    ;;Protection:          XI_2|BumpMemberVaultDormant
    (defun XI_1|BookUnclaimedForFvtRewardLine
        (
            beneficiary-id:string
            pool-id:string
            fvt-id:string
            reward-dptf-id:string
            plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
            pre-nz-flags:[object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}]
        )
        @doc "Internal (phase 2.35 · depth 1]): one (fvt, reward-dptf) unclaimed transition — OR was/is across pool employed scores on that fvt."
        ;; SECURE: granted by XI_2|BumpRpsGlobalUnclaimed (underlying W_).
        (let
            (
                (was-claimant:bool
                    (fold (or) false
                        (map
                            (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                                (fold (or) false
                                    (map
                                        (lambda (score-id:string)
                                            (URC_PreScoreWasNonZeroForScore pre-nz-flags score-id)
                                        )
                                        (URC_SettlePlanEmployedScoreIds plan)
                                    )
                                )
                            )
                            plans
                        )
                    )
                )
                (is-claimant:bool
                    (fold (or) false
                        (map
                            (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                                (fold (or) false
                                    (map
                                        (lambda (score-id:string)
                                            (URC_UserScoreTripleIsNonZero beneficiary-id pool-id score-id)
                                        )
                                        (URC_SettlePlanEmployedScoreIds plan)
                                    )
                                )
                            )
                            plans
                        )
                    )
                )
                (any-pending:bool
                    (URC_StakeAnyPendingOnFvtRewardLine beneficiary-id fvt-id reward-dptf-id plans)
                )
            )
            ;;RATIONALE: ARCHITECTURE/RPS-RATIONALE.md#L5552 (moved verbatim, not dropped)
            (if (and (not was-claimant) is-claimant)
                ;;T7: a new earning leg. No claim yet.
                (XI_2|BumpFvtEarningLegs fvt-id true)
                (if (and was-claimant (not is-claimant))
                    (do
                        ;;T5/T6: the leg stops earning either way.
                        (XI_2|BumpFvtEarningLegs fvt-id false)
                        ;;T5: it exits OWED -> it becomes DORMANT, so the next accrual still counts
                        ;;it. This is the case a reset to `nzs` loses, and losing it makes the count
                        ;;read LOW -- `= 1` fires while this account is still owed and the sweeper
                        ;;takes its rewards. The canonical `coin` vault removed its own `nzs` reset
                        ;;for exactly this reason, and says so twice in its live source.
                        ;;T6: a clean exit (nothing pending) leaves nothing to collect and nothing
                        ;;to count.
                        (if any-pending
                            (XI_2|BumpRpsGlobalDormant fvt-id reward-dptf-id true)
                            true
                        )
                    )
                    true
                )
            )
            ;; #10 Tier-1: the SAME claimant transition, but per MEMBER (plan), drives that member's mini-vault
            ;; unclaimed-count — so the member sweep knows when its last user is collecting.
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (let
                        (
                            (m-entity:string (at "score-entity-id" plan))
                            (m-sids:[string] (URC_SettlePlanEmployedScoreIds plan))
                            (m-was:bool
                                (fold (or) false
                                    (map (lambda (sid:string) (URC_PreScoreWasNonZeroForScore pre-nz-flags sid)) m-sids)))
                            (m-is:bool
                                (fold (or) false
                                    (map (lambda (sid:string) (URC_UserScoreTripleIsNonZero beneficiary-id pool-id sid)) m-sids)))
                            (m-pending:bool
                                (> (UR_FVT-RU|PendingRewards beneficiary-id fvt-id m-entity reward-dptf-id) 0.0))
                        )
                        ;;THE SAME THREE TRANSITIONS, ONE TIER DOWN, and the member tier is NOT
                        ;;optional: the member branch of the sweep (`mc == 1`) is FARM-ONLY and the
                        ;;chain has exactly one farm -- `OuroLpFarm`, measured holding 27 sub-units
                        ;;of stranded dust with zero collectable legs. Fixing only the global
                        ;;counter would leave the one aggregator where tier-1 dust actually forms
                        ;;still unable to sweep it.
                        (if (and (not m-was) m-is)
                            (XI_2|BumpSelEarningUsers fvt-id m-entity true)
                            (if (and m-was (not m-is))
                                (do
                                    (XI_2|BumpSelEarningUsers fvt-id m-entity false)
                                    (if m-pending
                                        (XI_2|BumpMemberVaultDormant fvt-id m-entity reward-dptf-id true)
                                        true
                                    )
                                )
                                true))
                    )
                )
                plans
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by XI_1|BookUnclaimedForFvtRewardLine
    (defun XI_BookStakeUnclaimedCounts:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle})
        @doc "Internal (C_*StakeFlow phase 2.35 · depth 0]): RPS|Global unclaimed-count after SCORE (UrStoa XI_URV|UpdateUnclaimedCount). \
            \ Once per (fvt-id, reward-dptf-id) per tx — OR was/is claimant across employed scores on that fvt in this pool. \
            \ Decrement only when user leaves claimant set and has no pending on that reward line. \
            \ IGNIS interactor = AQP|SC_NAME."
        ;; SECURE: granted by XI_1|BookUnclaimedForFvtRewardLine (underlying W_).
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (distinct-fvts:[string] (at "distinct-fvts" settle-bundle))
                (settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}] (at "settle-plans" settle-bundle))
                (pre-nz-flags:[object{AcquisitionSchemasV10.FVT|ScorePreNzFlag}] (at "pre-nz-flags" settle-bundle))
            )
            ;; map: distinct FVT entities — one unclaimed pass per fvt × enabled reward lines
            (map
                (lambda (fvt-id:string)
                    (let
                        (
                            (plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}]
                                (filter
                                    (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                                        (= (at "fvt-id" plan) fvt-id)
                                    )
                                    settle-plans
                                )
                            )
                            (reward-dptf-ids:[string] (at "reward-dptf-ids" (at 0 plans)))
                        )
                        (map
                            (lambda (reward-dptf-id:string)
                                (XI_1|BookUnclaimedForFvtRewardLine
                                    beneficiary-id pool-id fvt-id reward-dptf-id plans pre-nz-flags
                                )
                            )
                            reward-dptf-ids
                        )
                    )
                )
                distinct-fvts
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_BookStakeUnclaimedIgnis distinct-fvts)
                AQP|SC_NAME
                trigger
                [pool-id beneficiary-id "book-unclaimed"]
            )
        )
    )

    ;;Protection: Class 1 — Innate protection offered by WU_RpsUser|LastRps
    (defun XI_CheckpointStakeRps:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle})
        @doc "Internal (C_*StakeFlow phase 2.4 · depth 0]): advance last-rps to NEW L_i after SCORE deb mutation (UrStoa XI_URV|UpdateUserRPS). \
            \ settle-bundle from URHC_BuildStakeSettleBundle (same scope as phase 2.1; no second URD). \
            \ Only existing FVT|T|RPS|User rows are updated. \
            \ IGNIS interactor = AQP|SC_NAME (pool vault receiver). Returns checkpoint IGNIS OC."
        ;; SECURE: granted by WU_RpsUser|LastRps (underlying W_).
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (checkpoint-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}] (at "settle-plans" settle-bundle))
            )
            ;; map: employed score plans (same scope as phase 2.1 settle)
            (map
                (lambda (plan:object{AcquisitionSchemasV10.FVT|SettleScorePlan})
                    (let
                        (
                            (fvt-id:string (at "fvt-id" plan))
                            (score-entity-type:integer (at "score-entity-type" plan))
                (score-entity-id:string (at "score-entity-id" plan))
                            (reward-dptf-ids:[string] (at "reward-dptf-ids" plan))
                        )
                        ;; map: reward DPTF lines — advance last-rps to NEW L_i on existing user rows only
                        (map
                            (lambda (reward-dptf-id:string)
                                (if (URC_FvtRpsUserRowExists beneficiary-id fvt-id score-entity-id reward-dptf-id)
                                    (WU_RpsUser|LastRps beneficiary-id fvt-id score-entity-id reward-dptf-id
                                        (URC_FvtTier1IndexRps fvt-id score-entity-id reward-dptf-id)
                                    )
                                    true
                                )
                            )
                            reward-dptf-ids
                        )
                    )
                )
                checkpoint-plans
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_CheckpointStakeRpsIgnis)
                AQP|SC_NAME
                trigger
                [pool-id beneficiary-id]
            )
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_1|HeterogeneousLaneRoute:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string fvt-id:string reward-dptf-id:string mf-id:string amt-b:decimal amt-s:decimal amt-g:decimal prec:integer)
        @doc "Heterogeneous MULTIPLET_BASE collect: split EACH lane amount across the 3 ladder tokens per the \
            \ FVT|QualitySplit matrix (per-mille rows), aggregate the 3 tokens, then pay the WHOLE payout to \
            \ the collector in ONE token-0 transfer and ladder it with Coil(total-t1+total-t2) on ats-01 then \
            \ Coil(remainder) on ats-12. A Curl is a double Coil, so Coil/Coil reaches the same place for one \
            \ fewer token-0 hop, mint and CoilData derivation. The token-1 KEPT by the collector is still \
            \ derived from total-t1 alone, so it is the pre-merge figure bit for bit. \
            \ TAKES BOTH patron AND collector, and they are not interchangeable: one parameter used as both \
            \ the IGNIS payer and the payout recipient billed a sponsored collector for their own gas. \
            \ require SECURE. \
            \ Full note: rps-design-notes.md 20"
        (require-capability (SECURE))
        (let
            (
                (ref-TFT:module{TrueFungibleTransferV4} TFT)
                (ref-ATSU:module{AutostakeUsageV5} ATSU)
                (ref-ATS:module{AutostakeV4} ATS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (bs:[integer] (UR_FVT-QS|BronzeSplit fvt-id reward-dptf-id))
                (ss:[integer] (UR_FVT-QS|SilverSplit fvt-id reward-dptf-id))
                (gs:[integer] (UR_FVT-QS|GoldSplit fvt-id reward-dptf-id))
                (token-0:string (UR_FVT-MF|Token0Id mf-id))
                (ats-01:string (UR_FVT-MF|Ats01Id mf-id))
                (ats-12:string (UR_FVT-MF|Ats12Id mf-id))
                ;; per-lane token-0/token-1 slices (per-mille); token-2 is the remainder, aggregated below
                (b0:decimal (floor (/ (* amt-b (dec (at 0 bs))) 1000.0) prec))
                (b1:decimal (floor (/ (* amt-b (dec (at 1 bs))) 1000.0) prec))
                (s0:decimal (floor (/ (* amt-s (dec (at 0 ss))) 1000.0) prec))
                (s1:decimal (floor (/ (* amt-s (dec (at 1 ss))) 1000.0) prec))
                (g0:decimal (floor (/ (* amt-g (dec (at 0 gs))) 1000.0) prec))
                (g1:decimal (floor (/ (* amt-g (dec (at 1 gs))) 1000.0) prec))
                (total-t0:decimal (+ b0 (+ s0 g0)))
                (total-t1:decimal (+ b1 (+ s1 g1)))
                (total-t2:decimal (- (+ amt-b (+ amt-s amt-g)) (+ total-t0 total-t1)))
                (fund-12:decimal (+ total-t1 total-t2))
                ;;ONE pre-fund. The two legs used to be two C_Transfer calls of the SAME token in
                ;;the SAME direction (AQP -> collector), which is one transfer leg bought twice.
                (payout-all:decimal (+ total-t0 fund-12))
            )
            ;;A Curl IS a double Coil, so the ladder does not need C_Curl: Coil(total-t1+total-t2)
            ;;on ats-01 mints the collector's token-1 for the WHOLE laddering amount, and a second
            ;;Coil on ats-12 ladders the part that is owed as token-2. That removes one token-0
            ;;hop into ats-01, one DPTF mint and one CoilData derivation per collect, using only
            ;;the existing ATSU API -- no new ATSU surface, so ATSU|C>COIL still fires per hop and
            ;;the coil identity is preserved by the cap that was always going to run.
            (if (<= fund-12 0.0)
                ;;token-0 only (quality split routes nothing to the ladder): one transfer, no coil.
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        (if (> payout-all 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 payout-all true) (UC_EmptyOc))
                    ]
                    []
                )
                (let
                    (
                        ;;hop-1 CoilData on the whole laddering amount -- also the hop-1 viability
                        ;;probe, so the derivation is bought once and used twice.
                        (h-all:object{AutostakeV4.CoilData}
                            (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 fund-12))
                        ;;the token-1 the collector KEEPS, derived from total-t1 ALONE -- i.e. the
                        ;;same figure the old Coil(total-t1) leg paid out, bit for bit. The merge's
                        ;;rounding therefore lands on the ladder leg below, never on the keep.
                        (rbt1-keep:decimal
                            (if (> total-t1 0.0)
                                (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-01 token-0 total-t1))
                                0.0))
                    )
                    (let
                        (
                            (rbt1-id:string (at "rbt-id" h-all))
                            (rbt1-ladder:decimal (- (at "rbt-amount" h-all) rbt1-keep))
                            ;;COILS AS AQP|SC_NAME -- the same change as the homogeneous branch, for the
                            ;;same reason, and it has to be the SAME change: these two are one ladder
                            ;;expressed twice, and a fix applied to one of them is a divergence.
                            ;;<total-t0> is this branch's kept token-0 share, where the homogeneous
                            ;;branch calls it <amt-b>. The skip branches carry the whole payout for the
                            ;;reason stated there.
                            (hop1:bool (> (at "rbt-amount" h-all) 0.0))
                            (hop2:bool
                                (and (> rbt1-ladder 0.0)
                                     (> (at "rbt-amount" (ref-ATS::URC_RewardBearingTokenAmounts ats-12 rbt1-id rbt1-ladder)) 0.0)))
                        )
                        (ref-IGNIS::UDC_ConcatenateOutputCumulators
                            [
                                (let ((t0:decimal (if hop1 total-t0 payout-all)))
                                    (if (> t0 0.0) (ref-TFT::C_Transfer patron AQP|SC_NAME collector token-0 t0 true) (UC_EmptyOc)))
                                (if hop1 (ref-ATSU::XB_Coil patron AQP|SC_NAME AQP|SC_NAME ats-01 token-0 fund-12) (UC_EmptyOc))
                                (let ((r1:decimal (if hop2 rbt1-keep (at "rbt-amount" h-all))))
                                    (if (and hop1 (> r1 0.0)) (ref-TFT::C_Transfer patron AQP|SC_NAME collector rbt1-id r1 true) (UC_EmptyOc)))
                                (if hop2 (ref-ATSU::XB_Coil patron AQP|SC_NAME collector ats-12 rbt1-id rbt1-ladder) (UC_EmptyOc))
                            ]
                            []
                        )
                    )
                )
            )
        )
    )

    ;;Protection: Class 2 — SECURE
    (defun XI_NormalizeRoyalty:object (patron:string reward-dptf-id:string amount:decimal)
        @doc "IGNIS pre-normalization for a royalty disposal: if the royalty leg is IGNIS, COMPRESS it to OURO in \
            \ AQP|SC_NAME custody (OUROBOROS::XB_Compress, 98.5%) and return {token: OURO, amount: OURO-received, \
            \ oc: compress-cumulator}; else return {token, amount, oc: empty} unchanged. The disposal then moves \
            \ the normalized token — IGNIS can be neither withdrawn nor fueled as a token, so it is always \
            \ converted first. require SECURE (the disposal cap holds P|SECURE-CALLER + P|RPS|REMOTE-GOV, so the \
            \ IGNIS custody legs inside XB_Compress are authorized)."
        (require-capability (SECURE))
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (if (= reward-dptf-id (ref-DALOS::UR_IgnisID))
                (let
                    (
                        (ref-ORBR:module{OuroborosV4} OUROBOROS)
                    )
                    {"token"  : (ref-DALOS::UR_OuroborosID)
                    ,"amount" : (at 0 (ref-ORBR::URCv_Compress amount))
                    ,"oc"     : (ref-ORBR::XB_Compress patron AQP|SC_NAME amount)}
                )
                {"token" : reward-dptf-id, "amount" : amount, "oc" : (UC_EmptyOc)}
            )
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>SWEEP-FIX
    (defun XE_FvtFixUserChunk:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string reward-dptf-id:string users:[string])
        @doc "Forward (MTX-AQP defpact step): FIX a chunk of stale stakers in the FVT (settle + refresh + \
            \ mirror-resync per user; each fresh member no-ops), recording the 2e forced-fix count per user on \
            \ `reward-dptf-id` (the injected lane). NO fund movement. Caller passes `take N` of \
            \ URH_FvtStalePresentUsers. Computes the FVT's enabled members ONCE and reuses it across the chunk (no \
            \ per-user FVT|T|ScoreEntityLink re-scan). P|UEV_IMC + FVT|XE>SWEEP-FIX (composes SECURE)."
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-FIX fvt-id)
            (let
                (
                    (members:[string] (URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
                    (reward-rows:[string] (URH_FVT-RG|EnabledRewardRows fvt-id))
                )
                ;; DRIP each reward lane once (checkpoint) before the fix loop → users settle at now's index
                (map (lambda (d:string) (XI_ReleaseStream fvt-id d)) reward-rows)
                (map (lambda (u:string) (XI_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) users)
            )
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>SWEEP-FIX
    (defun XE_SweepSyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string fvt-id:string score-entity-id:string)
        @doc "Forward (re-score sweep): re-snapshot a TRUE-triplet member's Level-1 lane weight for this holder at \
            \ the LIVE promile (after an anchor change) and delta-adjust ScoreEntityLink.total-lane-weight — the \
            \ triplet analogue of ANK::XE_RecomputeUserBoostAggregates / SCR::XE_RefreshUserScoreDeb. Self-no-ops \
            \ for non-true-triplet / \
            \ singular members (XI_SyncTripletLaneWeights guards on the true-triplet flag). NO fund movement; the \
            \ sweep defpact bills IGNIS. P|UEV_IMC + FVT|XE>SWEEP-FIX (composes SECURE)."
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-FIX fvt-id)
            (XI_SyncTripletLaneWeights beneficiary-id
                [(UDC_FVT|SettleScorePlan (UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id) score-entity-id fvt-id [])])
            (UC_EmptyOc)
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>SWEEP-FIX
    (defun XE_FvtSweepRecomputeChunk:object{IgnisCollectorV4.OutputCumulator}
        (fvt-id:string score-entity-id:string swept-boost-class-id:string users:[string])
        @doc "Forward (re-score sweep defpact — cross-module): recompute a CHUNK of holders on one (fvt, member). \
            \ Thin P|UEV_IMC + FVT|XE>SWEEP-FIX (composes SECURE) wrapper over XI_FvtSweepRecomputeChunk. Caller passes \
            \ `take N` of the member's present users. Paged by MTX-AQP::MTX|2|C_SweepRevokeAnchor (XI_SweepRecomputeWindow)."
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-FIX fvt-id)
            (XI_FvtSweepRecomputeChunk fvt-id score-entity-id swept-boost-class-id users)
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetExternalOracle:string (on:bool)
        @doc "DSA (module admin): set the GLOBAL external-oracle switch. Preserves the current oracle-validity. \
            \ P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
                {"oracle-validity" : DSA_ORACLE_TTL} {"oracle-validity" := v}
                (write FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY {"external-oracle" : on, "oracle-validity" : v})
            )
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetOracleValidity:string (seconds:integer)
        @doc "DSA (module admin): set the GLOBAL oracle-validity window (seconds). Preserves the current \
            \ external-oracle switch. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (with-default-read FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY
                {"external-oracle" : true} {"external-oracle" := x}
                (write FVT|T|DsaOracleConfig FVT|DSA-ORACLE-KEY {"external-oracle" : x, "oracle-validity" : seconds})
            )
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetAgencyFee:string (fvt-id:string score-entity-id:string operator-konto:string fee-per-mille:integer)
        @doc "DSA: set/update a delegation member's operator + fee (mirrored from DSA|Agency so the inject settle \
            \ reads it locally). Set at open + on a fee change. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_AgencyFee fvt-id score-entity-id operator-konto fee-per-mille)
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetMemberDelegation:string (fvt-id:string score-entity-id:string delegation:bool)
        @doc "DSA: flip a member to (or from) a delegation agency. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_ScoreEntityLink|Delegation fvt-id score-entity-id delegation)
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetDsaVaultPins:string (fvt-id:string dsa-family-id:string dsa-unit-score:integer)
        @doc "DSA: pin BOTH of the vault-level constants RPS needs -- the multiplet family every \
            \ reward lane must use (PureV39) and the unit score capture is derived against \
            \ (PureV41). Written ONCE, by C_DefineDelegationVault, and never cleared -- a vault \
            \ does not stop being a delegation vault. \
            \ \
            \ ONE WRITER FOR BOTH, renamed from `XE_SetDsaFamily` when the second arrived. Two \
            \ entrypoints writing two halves of one definition is two things a future define \
            \ can call one of. \
            \ \
            \ IT LIVES IN RPS BECAUSE THE CHECK DOES. `UEV_AddRewardLinkContext` is in this \
            \ module and `DSA|T|Template` is four modules later, so a pin stored where it reads \
            \ best would have been unreadable where it is enforced. See the field's own note in \
            \ 00_AQP-SCHEMAS. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            ;;===> BAR IN MEANS "FLAT" ON DISK, translated here and only here. The client API is
            ;;     "pass BAR for a vault that pays flat", which is the natural thing for a manager
            ;;     to supply; the STORED value must still differ from BAR, because on disk BAR
            ;;     already means "not a delegation vault" for all fourteen pre-V39 rows. One
            ;;     writer, so the two meanings cannot drift apart. See CT_DSA_FLAT.
            (WU_Fvt|DsaFamilyId fvt-id
                (if (= dsa-family-id BAR) CT_DSA_FLAT dsa-family-id))
            (WU_Fvt|DsaUnitScore fvt-id dsa-unit-score)
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetMemberCapture:string (fvt-id:string score-entity-id:string capture-units:decimal capture-weight:decimal oracle-ts:time)
        @doc "DSA: set an agency's capture fields — the values the inject reads (numerator = capture-weight, \
            \ denominator term = capture-units, 25h expiry = oracle-ts). Recomputed by DSA on delegator \
            \ stake/unstake or an oracle write. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_ScoreEntityLink|Capture fvt-id score-entity-id capture-units capture-weight oracle-ts)
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>ADMIT-DELEGATION
    (defun XE_AdmitDelegationMember:string (fvt-id:string triplet-id:string operator:string)
        @doc "DSA: admit an OPERATOR-owned triplet as a delegation agency member on a class-0 DSA vault FVT — \
            \ vault-like (swpair \"|\", ghost 0; inject weight = capture). Creates the three SCR fvt-links + inserts \
            \ the ScoreEntityLink via the same write path as C_AddScoreEntity, but validated by \
            \ FVT|XE>ADMIT-DELEGATION (operator ownership, LP-farm rules skipped). DSA flips `delegation` on via \
            \ XE_SetMemberDelegation after this. P|UEV_IMC + FVT|XE>ADMIT-DELEGATION."
        (P|UEV_IMC)
        (with-capability (FVT|XE>ADMIT-DELEGATION fvt-id triplet-id operator)
            (let
                (
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                )
                ;;===> ONE CALL AND A DERIVED TYPE, both PureV39. This was three literal
                ;;     XE_CreateFvtLink calls and a hardcoded CT_SCORE_ENTITY_TRIPLET -- and the
                ;;     hardcoded type is the worse half: a single score admitted here would have
                ;;     been INSERTED AS A TRIPLET, after which every collect dispatching on
                ;;     score-entity-type (`URC_IzLadderLeg`, `UEV_CollectContext`,
                ;;     `URC_ScoreEntityUserWeight`) would read it as three rungs and hard-read a
                ;;     SCR|T|Triplet row that was never written.
                (ref-SCR::XE_CreateFvtLinksForEntity triplet-id fvt-id)
                (XI_AddScoreEntity fvt-id (ref-SCR::URC_ScoreEntityType triplet-id) triplet-id "|" 0.0)
            )
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>DISPOSE-ROYALTY
    (defun XE_WithdrawRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string reward-dptf-id:string destination:string)
        @doc "DSA royalty disposal (WITHDRAW): zero the royalty pool (reward-dptf) of <fvt-id>, IGNIS-normalize it \
            \ to OURO if needed, and move the whole balance OUT of the AQP pool-vault custody (AQP|SC_NAME) to \
            \ <destination> via TFT. P|UEV_IMC + FVT|XE>DISPOSE-ROYALTY (composes P|SECURE-CALLER + P|RPS|REMOTE-GOV \
            \ for the AQP custody leg). Returns the (compress + transfer) OutputCumulator. Owner authorization is \
            \ enforced upstream in DSA's A_ shell."
        (P|UEV_IMC)
        (with-capability (FVT|XE>DISPOSE-ROYALTY fvt-id reward-dptf-id)
            (let
                (
                    (ref-TFT:module{TrueFungibleTransferV4} TFT)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (royalty:decimal (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                )
                (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id 0.0)
                (let
                    (
                        (norm:object (XI_NormalizeRoyalty patron reward-dptf-id royalty))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (at "oc" norm)
                          (ref-TFT::C_Transfer patron AQP|SC_NAME destination (at "token" norm) (at "amount" norm) true) ]
                        [destination])
                )
            )
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>DISPOSE-ROYALTY
    (defun XE_BurnRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string reward-dptf-id:string)
        @doc "DSA royalty disposal (BURN): zero the royalty pool (reward-dptf) of <fvt-id>, IGNIS-normalize it to \
            \ OURO if needed, and BURN the whole balance in place from the AQP pool-vault custody (AQP|SC_NAME — \
            \ which holds the autonomic burn role via DALOS UR_AutonomicRoles; FVT is a registered DPTF IMC caller). \
            \ P|UEV_IMC + FVT|XE>DISPOSE-ROYALTY. Returns the (compress + burn) OutputCumulator."
        (P|UEV_IMC)
        (with-capability (FVT|XE>DISPOSE-ROYALTY fvt-id reward-dptf-id)
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (royalty:decimal (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                )
                (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id 0.0)
                (let
                    (
                        (norm:object (XI_NormalizeRoyalty patron reward-dptf-id royalty))
                    )
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (at "oc" norm)
                          (ref-DPTF::C_Burn patron AQP|SC_NAME (at "token" norm) (at "amount" norm)) ]
                        [reward-dptf-id])
                )
            )
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>DISPOSE-ROYALTY
    (defun XE_FuelRoyalty:object{IgnisCollectorV4.OutputCumulator}
        (patron:string fvt-id:string reward-dptf-id:string swpair:string)
        @doc "DSA royalty disposal (FUEL): zero the royalty pool (reward-dptf) of <fvt-id>, IGNIS-normalize it to \
            \ OURO if needed, and FUEL <swpair> with the whole balance from the AQP pool-vault custody — adds \
            \ liquidity WITHOUT minting LP (SWPLC::C_Fuel), boosting LP value. The NORMALIZED token must be one of \
            \ the swpair's tokens; the fuel amount goes in its slot, 0 in the others. P|UEV_IMC + FVT|XE>DISPOSE-ROYALTY \
            \ (P|RPS|REMOTE-GOV custody authority). FVT is a registered SWPLC IMC caller. Returns the (compress + \
            \ fuel) OutputCumulator."
        (P|UEV_IMC)
        (with-capability (FVT|XE>DISPOSE-ROYALTY fvt-id reward-dptf-id)
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPLC:module{SwapperLiquidityClientV4} SWPLC)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (royalty:decimal (UR_FVT-RG|RoyaltyRewards fvt-id reward-dptf-id))
                )
                (WU_RpsGlobal|RoyaltyRewards fvt-id reward-dptf-id 0.0)
                (let
                    (
                        (norm:object (XI_NormalizeRoyalty patron reward-dptf-id royalty))
                        (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
                    )
                    (enforce (contains (at "token" norm) pool-tokens) "Normalized royalty token is not a token of the swpair")
                    (ref-IGNIS::UDC_ConcatenateOutputCumulators
                        [ (at "oc" norm)
                          (ref-SWPLC::C_Fuel patron AQP|SC_NAME swpair
                              (map (lambda (t:string) (if (= t (at "token" norm)) (at "amount" norm) 0.0)) pool-tokens)
                              true true) ]
                        [reward-dptf-id])
                )
            )
        )
    )

    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_BankScorePendingRewards:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string plan:object)
        @doc "Forward (stake/unstake/collect flow): bank the beneficiary's pending per-score rewards for \
            \ <pool-id> into the claimable ledger following <plan> (the pre-computed settle plan). P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (do
                (XI_1|BankScorePendingRewards beneficiary-id pool-id plan)
                (UC_EmptyOc)
            )
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_BookStakeUnclaimedCounts:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle})
        @doc "Forward (stake/unstake/collect flow): book the beneficiary's unclaimed-reward counts for \
            \ <pool-id> from <settle-bundle> so later collects settle the correct outstanding units. P|UEV_IMC + RPS|XE>WRITE. \
            \ \
            \ MERGED 2026-11-09 from two live duplicates (`XE_XI_` twin, functionally \
            \ identical). The survivor takes the TYPED `settle-bundle`, so a malformed \
            \ one is refused at the module boundary. Full note: rps-design-notes.md 15"
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_BookStakeUnclaimedCounts beneficiary-id pool-id settle-bundle)
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_CheckpointStakeRps:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle})
        @doc "Forward (stake/unstake/collect flow): checkpoint the beneficiary's reward-per-share (RPS) baseline \
            \ for <pool-id> from <settle-bundle> so subsequent accrual is measured from the new stake state. P|UEV_IMC + RPS|XE>WRITE. \
            \ \
            \ MERGED 2026-11-09 from two live duplicates (`XE_XI_` twin, functionally \
            \ identical). The survivor takes the TYPED `settle-bundle`, so a malformed \
            \ one is refused at the module boundary. Full note: rps-design-notes.md 15"
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_CheckpointStakeRps beneficiary-id pool-id settle-bundle)
        )
    )
    ;;{5-XE}  FORWARD ENTRYPOINTS (writer wrappers for FVT)
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FvtRewardAggregate:string (fvt-id:string row:object{AcquisitionSchemasV10.FVT|RewardAggregate})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_FvtRewardAggregate fvt-id row)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_QualitySplit:string (fvt-id:string dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_QualitySplit fvt-id dptf-id mode bronze-split silver-split gold-split)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RpsGlobal:string (fvt-id:string dptf-id:string row:object{AcquisitionSchemasV10.FVT|RPS|Global})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_RpsGlobal fvt-id dptf-id row)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_ScoreEntityLink:string (fvt-id:string score-entity-id:string row:object{AcquisitionSchemasV10.FVT|ScoreEntityLink})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WI_ScoreEntityLink fvt-id score-entity-id row)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FvtForcedFixCount|Zero:string (fvt-id:string dptf-id:string user-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_FvtForcedFixCount|Zero fvt-id dptf-id user-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_MemberVault|AvailableRewards:string (fvt-id:string score-entity-id:string dptf-id:string available-rewards:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_MemberVault|AvailableRewards fvt-id score-entity-id dptf-id available-rewards)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun A_RepairLanePot:string
        (patron:string executor:string fvt-id:string reward-dptf-id:string available-rewards:decimal)
        @doc "ONE-SHOT, ADMIN: set a reward lane's available-rewards to a measured figure. \
            \ MOVES NO TOKENS -- the transfer is a plain DPTF op the owner makes unaided. What \
            \ no other door can do is credit the BOOK without advancing the index; an inject \
            \ raises pot AND claims by the same amount, so it funds a lane and cannot repair \
            \ one. Written for OuroLpFarm|OURO, 2026-12-05: -156.499164994671775788496640 \
            \ against 35.187742843094325223904884 outstanding, repaired to the latter after the \
            \ owner sent 191.686907837766101012401524 into AQP|SC_NAME. Ships in the SAME round \
            \ as UC_CapToPot, repair FIRST -- the cap funds nothing from a negative pot. \
            \ The check is REPL/tools/_lanesolvency.py, before and after. \
            \ Full note: rps-design-notes.md 23"
        (with-capability (GOV|REPAIR-LANE-POT executor fvt-id reward-dptf-id available-rewards)
            (WU_RpsGlobal|AvailableRewards fvt-id reward-dptf-id available-rewards)
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RpsGlobal|AvailableRewards:string (fvt-id:string dptf-id:string available-rewards:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsGlobal|AvailableRewards fvt-id dptf-id available-rewards)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RpsUser|LastRps:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string last-rps:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsUser|LastRps user-id fvt-id score-entity-id dptf-id last-rps)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RpsUser|BelowSettle:string
        (user-id:string fvt-id:string score-entity-id:string dptf-id:string
         below-share:decimal last-epoch:integer)
        @doc "Forward: restate the DOMINANCE_SPLIT pair. COLLECT calls it with 0.0 -- zeroing \
            \ pending WITHOUT below-share leaves a Raw share for an accrual already paid, which \
            \ the next settle's clamp would let through. See HANDOFF-vesta-dominance-lane §20."
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsUser|BelowSettle user-id fvt-id score-entity-id dptf-id below-share last-epoch)
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RpsUser|PendingRewards:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string pending-rewards:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (WU_RpsUser|PendingRewards user-id fvt-id score-entity-id dptf-id pending-rewards)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_2|SettleMemberTier2:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_2|SettleMemberTier2 fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_AddRewardLink:string (fvt-id:string reward-dptf-id:string segmentation:bool reward-kind:string multiplet-family-id:string below-dptf-id:string above-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_AddRewardLink fvt-id reward-dptf-id segmentation reward-kind multiplet-family-id below-dptf-id above-dptf-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_AddScoreEntity:string (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_AddScoreEntity fvt-id score-entity-type score-entity-id swpair ghost-weight)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_BookCollectUnclaimed:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string payout:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_BookCollectUnclaimed patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FixUserFvtDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserFvtDeb user-id fvt-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FixUserFvtDebPenalizedIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string user-id:string members:[string] reward-rows:[string])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id user-id members reward-rows)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FixUserFvtDebIn:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string user-id:string members:[string] reward-rows:[string])
        @doc "NON-penalized fix that takes the HOISTED member/reward-row lists — the plain twin of \
            \ XE_FixUserFvtDebPenalizedIn, added 2026-10-23 for the non-owner inject branch. \
            \ Without it that branch had to call XE_FixUserFvtDeb, which re-derives both lists \
            \ INSIDE itself (two heavy selects per user), costing 2N heavy reads against the owner \
            \ branch's 2. Same fix, same absence of a forced-fix count; only the scans are shared."
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserFvtDebIn user-id fvt-id members reward-rows)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_SetMinInjectAmount:string (fvt-id:string reward-dptf-id:string min-inject-amount:decimal)
        @doc "Set the lane's per-injection floor. Owner authority is proven by the caller's \
            \ FVT|C>SET-MIN-INJECT-AMOUNT, exactly as every other reward-link setter here."
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SetMinInjectAmount fvt-id reward-dptf-id min-inject-amount)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FixUserMemberDeb:object{IgnisCollectorV4.OutputCumulator} (user-id:string fvt-id:string score-entity-type:integer score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FixUserMemberDeb user-id fvt-id score-entity-type score-entity-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FvtAddStream:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XIv_FvtAddStream op-key patron injector fvt-id reward-dptf-id amount duration)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FvtInjectCore:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string injector:string fvt-id:string reward-dptf-id:string amount:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FvtInjectCore op-key patron injector fvt-id reward-dptf-id amount)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_FvtSweepRecomputeWindow:integer (score-ids:[string] boost-class-id:string win-lo:integer win-hi:integer)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_FvtSweepRecomputeWindow score-ids boost-class-id win-lo win-hi)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_IssueMultipletFamily:string (token-0-id:string
            token-1-id:string
            token-2-id:string
            ats-0-1-id:string
            ats-1-2-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_IssueMultipletFamily token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_ReleaseStream:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ReleaseStream fvt-id reward-dptf-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RotateOwnership:string (fvt-id:string new-owner-konto:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_RotateOwnership fvt-id new-owner-konto)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RpsPreScore:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string pool-id:string settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle})
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_RpsPreScore beneficiary-id pool-id settle-bundle)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_SetMosaic:string (fvt-id:string mosaic:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SetMosaic fvt-id mosaic)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_SetSplitMode:string (fvt-id:string split-mode:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SetSplitMode fvt-id split-mode)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_SyncFvtPresence:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string distinct-fvts:[string] direction:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SyncFvtPresence beneficiary-id distinct-fvts direction)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_SyncFvtTotalDebMirrors:object{IgnisCollectorV4.OutputCumulator} (pre-member-debs:[object{AcquisitionSchemasV10.FVT|MemberPreDeb}])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SyncFvtTotalDebMirrors pre-member-debs)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_SyncTripletLaneWeights:object{IgnisCollectorV4.OutputCumulator} (beneficiary-id:string settle-plans:[object{AcquisitionSchemasV10.FVT|SettleScorePlan}])
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_SyncTripletLaneWeights beneficiary-id settle-plans)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_ToggleRewardLink:string (fvt-id:string reward-dptf-id:string enabled:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ToggleRewardLink fvt-id reward-dptf-id enabled)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_ToggleScoreEntityLink:string (fvt-id:string score-entity-id:string enabled:bool)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ToggleScoreEntityLink fvt-id score-entity-id enabled)
        )
    )
    ;;FARM TEMPLATES. Every gate lives in AQP-FVT, where the rest of admission lives; these five
    ;;are the write halves and carry no `enforce` of their own by design (StoicSyntax: an XE_
    ;;body after UEV_IMC is writes only).
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RecomputeMemberCounts:string (fvt-id:string)
        @doc "Recompute both counters from the membership itself and write them. \
            \ \
            \ THE SCAN IS LEGAL HERE and illegal in the admission gate, which is the asymmetry \
            \ this whole design turns on: this runs at the top of its own client function, not \
            \ underneath another module's capability, so the database is not in the read-only \
            \ mode that AQP-BOOT's `GOV|AQP_BOOT_ADMIN` imposes. `CC_LatchStreamEligible` scans \
            \ from the same position and has been green in the gate for weeks. \
            \ \
            \ IT IS THE BACKFILL AND THE REPAIR, both. Every FVT that predates this table reads \
            \ 0/0 against a non-zero member-link-count, so the coherence check fails and the \
            \ farm gate refuses until this has run -- fail-closed rather than trusting a number \
            \ it can prove wrong. Running it once per FVT after the round IS the backfill. \
            \ Running it later is the repair if anything ever drifts. And because it DERIVES \
            \ rather than adjusts, its result does not depend on the counters having been right \
            \ before -- which is what makes a drifted mirror recoverable instead of fatal."
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (let
                (
                    (enabled:integer (length (URH_FvtEnabledScoreEntityIdsForFvt fvt-id)))
                )
                (WU_MemberCounts fvt-id enabled
                    (- (UR_FVT|MemberLinkCount fvt-id) enabled))
            )
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_LatchFarmTemplate:string
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_LatchFarmTemplate fvt-id score-entity-type score-entity-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_ClearFarmTemplate:string (fvt-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_ClearFarmTemplate fvt-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_RegisterPending:string
        (fvt-id:string score-entity-id:string registrant:string
         score-entity-type:integer swpair:string ghost-weight:decimal)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_RegisterPending fvt-id score-entity-id registrant
                score-entity-type swpair ghost-weight)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_DropPending:string (fvt-id:string score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_DropPending fvt-id score-entity-id)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          RPS|XE>WRITE
    (defun XE_TransferRewardDptfFromVault:object{IgnisCollectorV4.OutputCumulator} (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        (P|UEV_IMC)
        (with-capability (RPS|XE>WRITE)
            (XI_TransferRewardDptfFromVault patron collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
)

(create-table P|T)
(create-table P|MT)
(create-table FVT|T|RPS|Global)
(create-table FVT|T|RPS|Member)
(create-table FVT|T|RPS|User)
(create-table FVT|T|RPS|Stream)
(create-table FVT|T|MemberUserWeight)
(create-table FVT|T|MemberVault)
(create-table FVT|T|ForcedFixCount)
(create-table FVT|T|RewardAggregate)
(create-table FVT|T|ScoreEntityLink)
(create-table FVT|T|MultipletFamily)
(create-table FVT|T|UserPresence)
(create-table FVT|T|AgencyFee)
(create-table FVT|T|QualitySplit)
(create-table FVT|T|DsaOracleConfig)
;;NEW TABLES, 2026-11-25. ACTIVE here because every .pact is self-contained and the REPL
;;builds from scratch. ON CHAIN THEY NEED A HAND TRANSACTION: _deploybundle strips create-table
;;for a module that already exists, so the round's upgrade will NOT create these and the first
;;template read would abort with "Table ... not found". Same slot PureV41 used for its backfill.
(create-table FVT|T|MemberCounts)
(create-table FVT|T|FarmTemplate)
(create-table FVT|T|PendingMember)
