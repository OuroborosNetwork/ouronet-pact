;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 10 of 19
;; This is STEP 10 of 20 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-9 must have run first, including the init steps between deploys.
;; 1 source file(s), 334,408 gas measured in the REPL gas model, 199,615 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
;;
;; TOTAL: 1 interface(s), 1 module(s), 15 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
;;      interface  AcquisitionScoresV18
;;      module     AQP-SCORE
;;      table      P|T
;;      table      P|MT
;;      table      SCR|T|Score
;;      table      SCR|T|UserScore
;;      table      SCR|T|SleepStake
;;      table      SCR|T|SF|Score
;;      table      SCR|T|NF|TraitScore
;;      table      SCR|T|NF|ClassScore
;;      table      SCR|T|SF|DefRevision
;;      table      SCR|T|NF|DefRevision
;;      table      SCR|T|NF|TraitKeys
;;      table      SCR|T|Triplet
;;      table      SCR|T|ScoreEntityModel
;;      table      SCR|T|DebAllocation
;;      table      SCR|T|BoostAllocation
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact ============
(interface AcquisitionScoresV18
    @doc "Interface for the AQP scoring layer. Declares readers for score config/totals, \
        \ per-(account,pool,score) user weights, SF nonce weights, and NF trait/class \
        \ definitions with revision nonces; stake-weight URC_ deltas; XE_ hooks for \
        \ aqpool/fvt links and applying stake deltas; and \
        \ C_Issue/C_Control/C_CreateBoostLink/C_IssueTriplet/score-definition and \
        \ score-model client entrypoints returning IGNIS OutputCumulators."
    (defun P|UEV_IMC ())
    (defun UCk_UserScore:string (ouronet-account:string pool-id:string score-id:string))
    (defun UCk_SFScore:string (score-id:string dpsf-id:string nonce:integer))
    (defun UCk_NFScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string dpnf-nonce-class:integer))
    (defun UCk_SFDefRevision:string (score-id:string dpsf-id:string))
    (defun UCk_NFDefRevision:string (score-id:string dpnf-id:string))
    (defun UCk_NFTraitKeys:string (score-id:string dpnf-id:string))
    (defun UCk_Triplet:string (bronze-score-id:string silver-score-id:string golden-score-id:string))
    (defun UC_DebSlotCapacity:integer (tier-major:integer tier-minor:integer))
    (defun UC_SubtieredToList:[string] (band:object{AcquisitionSchemasV12.SCR|SubtieredIds}))
    (defun UC_ListToSubtiered:object{AcquisitionSchemasV12.SCR|SubtieredIds} (l:[string]))
    (defun UC_DebAllocationToList:[string] (row:object{AcquisitionSchemasV12.SCR|DebAllocation}))
    (defun UC_ListToDebAllocation:object{AcquisitionSchemasV12.SCR|DebAllocation} (l:[string]))
    (defun UC_BoostAllocationToList:[string] (row:object{AcquisitionSchemasV12.SCR|BoostAllocation}))
    (defun UC_ListToBoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation} (l:[string]))
    (defun UC_SlotListSet:[string] (l:[string] position:integer value:string))
    (defun UC_FirstFreeSlot:integer (l:[string] capacity:integer))
    (defun UC_TruncateSlots:[string] (l:[string] capacity:integer))
    (defun UCk_BoostAllocation:string (ouronet-account:string boost-class-id:string))
    (defun UR_SCR|ScoreOwnerKonto:string (score-id:string))
    (defun UR_SCR|ScoreCanUpgrade:bool (score-id:string))
    (defun UR_SCR|ScoreCanChangeOwner:bool (score-id:string))
    (defun UR_SCR|ScoreBoostClassLink:string (score-id:string))
    (defun UR_SCR|ScoreBoostLink:string (score-id:string))
    (defun UR_SCR|ScoreAqpoolLink:string (score-id:string))
    (defun UR_SCR|ScoreFvtLink:string (score-id:string))
    (defun UR_SCR|ScoreDebBoost:bool (score-id:string))
    (defun UR_SCR|ScoreDriftLocked:bool (score-id:string))
    (defun UR_SCR|ScorePrecision:integer (score-id:string))
    (defun UR_SCR|ScoreTotalBaseScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalBoostedScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalDebScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalBaseDebScore:decimal (score-id:string))
    (defun UR_SCR|ScoreTotalBoostedDebScore:decimal (score-id:string))
    (defun UR_SCR|ScoreNzsCount:integer (score-id:string))
    (defun UR_SCR|ScoreVacateGeneration:integer (score-id:string))
    (defun UR_SCR|ScoreClass:integer (score-id:string))
    (defun UR_SCR|ScoreLpDenominator:string (score-id:string))
    (defun UR_SCR|ScoreMxFrozen:decimal (score-id:string))
    (defun UR_SCR|ScoreMxSleeping:decimal (score-id:string))
    (defun UR_SCR|ScoreMxHibernated:decimal (score-id:string))
    (defun UR_SCR|ScoreSftEquality:bool (score-id:string))
    (defun UR_SCR|SingleShareWeight:bool (score-id:string))
    (defun UR_SCR|ScoreNftScoreModel:integer (score-id:string))
    (defun UR_SCR|ScoreScoreId:string (score-id:string))
    (defun UR_U-SCR|UserScoreBaseScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreBoostedScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreDebScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreBaseDebScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreBoostedDebScore:decimal (ouronet-account:string pool-id:string score-id:string))
    (defun URC_U-SCR|UserScoreDebStale:bool (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreOuronetAccount:string (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScorePoolId:string (ouronet-account:string pool-id:string score-id:string))
    (defun UR_U-SCR|UserScoreScoreId:string (ouronet-account:string pool-id:string score-id:string))
    (defun UR_S-DEF|SFScoreNonceScoreValue:decimal (score-id:string dpsf-id:string nonce:integer))
    (defun UR_S-DEF|SFScoreScoreId:string (score-id:string dpsf-id:string nonce:integer))
    (defun UR_S-DEF|SFScoreDpsfId:string (score-id:string dpsf-id:string nonce:integer))
    (defun UR_S-DEF|SFScoreNonce:integer (score-id:string dpsf-id:string nonce:integer))
    (defun UR_N-DEF|NFTraitScoreTraitScoreValue:decimal (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreScoreId:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreDpnfId:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreTraitKey:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFTraitScoreTraitValue:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UR_N-DEF|NFClassScoreTraitScoreValue:decimal (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_N-DEF|NFClassScoreScoreId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_N-DEF|NFClassScoreDpnfId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_N-DEF|NFClassScoreNonceClass:integer (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UR_S-DEF-REV|SFDefRevisionRevisionNonce:integer (score-id:string dpsf-id:string))
    (defun UR_S-DEF-REV|SFDefRevisionScoreId:string (score-id:string dpsf-id:string))
    (defun UR_S-DEF-REV|SFDefRevisionDpsfId:string (score-id:string dpsf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce:integer (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce:integer (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionClassRevisionNonce:integer (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionScoreId:string (score-id:string dpnf-id:string))
    (defun UR_N-DEF-REV|NFDefRevisionDpnfId:string (score-id:string dpnf-id:string))
    (defun UR_SCR|TripletBronzeScoreId:string (triplet-id:string))
    (defun UR_SCR|TripletSilverScoreId:string (triplet-id:string))
    (defun UR_SCR|TripletGoldenScoreId:string (triplet-id:string))
    (defun UR_SCR|TripletCategory:string (triplet-id:string))
    (defun UR_SCR|TripletId:string (triplet-id:string))
    (defun UR_SCR|TripletTrueTriplet:bool (triplet-id:string))
    (defun UR_SCR|ScoreTriplet:bool (score-id:string))
    (defun UR_SCR|ScoreTripletId:string (score-id:string))
    (defun URC_TripletExists:bool (triplet-id:string))
    (defun URC_ScoreExists:bool (score-id:string))
    (defun URC_ScoreEntityExists:bool (score-entity-id:string))
    (defun URC_ScoreEntityType:integer (score-entity-id:string))
    (defun URC_ScoreEntityAnchorId:string (score-entity-id:string))
    (defun URC_ScoreEntityMemberIds:[string] (score-entity-id:string))
    (defun URC_ScoreEntityFvtLinksAllBar:bool (score-entity-id:string))
    (defun URC_ModelCollectableId:string (model-id:string))
    (defun URC_ModelScoreClass:integer (model-id:string))
    (defun URC_ModelMemberScoreIds:[string] (model-id:string agency-name:string))
    (defun URC_ModelEntityId:string (model-id:string agency-name:string))
    (defun URC_TripletCategoryMatchesFvtClass:bool (triplet-category:string fvt-class:integer))
    (defun URC_SignedBaseDeltaForDpnfStake:decimal (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool))
    (defun URC_IsTrueTriplet:bool (id0:string id1:string id2:string))
    (defun URH_SCR|AllScoreIds:[string] ())
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV12.SCR|SF|Schema}] (score-id:string dpsf-id:string))
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|TraitSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|ClassSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|ScoreDefinedSemiFungibles:[string] (score-id:string))
    (defun URH_SCR|ScoreDefinedNonFungibles:[string] (score-id:string))
    (defun URCi_IssueScore:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string]))
    (defun URCi_IssueScoreStoa:decimal ())
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (score-id:string))
    (defun URCi_SetDebSlot:object{IgnisCollectorV4.OutputCumulator} (ouronet-account:string output:[string]))
    (defun URCi_SetBoostSlot:object{IgnisCollectorV4.OutputCumulator} (ouronet-account:string output:[string]))
    (defun URCi_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (silver-score-id:string output:[string]))
    (defun URCi_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string nonces:[integer]))
    (defun URCi_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string trait-keys:[string]))
    (defun URCi_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string dpnf-nonce-classes:[integer]))
    (defun URCi_IssueScoreModel:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string output:[string]))
    (defun URCi_CombineTripletModel:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun UR_DebAllocation:object{AcquisitionSchemasV12.SCR|DebAllocation} (ouronet-account:string))
    (defun URC_DebSlots:[string] (ouronet-account:string))
    (defun URC_DebSlotCapacityOf:integer (ouronet-account:string))
    (defun URC_DebAllocated:bool (ouronet-account:string score-entity-id:string))
    (defun UR_BoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation} (ouronet-account:string boost-class-id:string))
    (defun URC_BoostSlots:[string] (ouronet-account:string boost-class-id:string))
    (defun URC_BoostAllocated:bool (ouronet-account:string boost-class-id:string score-entity-id:string))
    (defun URC_ScoreEntityIdOf:string (score-id:string))
    (defun UEV_NonFungibleScoreDefinition
        (score-id:string dpnf-id:string trait-score-values:[decimal] trait-keys:[string] trait-values:[string] dpnf-nonce-classes:[integer])
    )
    (defun UEV_ScoreEntityExists (score-entity-id:string))
    (defun XE_CreateAqpoolLink:string
        (score-id:string pool-id:string)
    )
    (defun XE_RevokeAqpoolLink:string
        (score-id:string pool-id:string)
    )
    (defun XE_CreateFvtLink:string
        (score-id:string fvt-id:string)
    )
    (defun XE_CreateFvtLinksForEntity:string
        (score-entity-id:string fvt-id:string)
    )
    (defun XE_ApplyTrueFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool employed-ids:[string] native-leg:bool)
    )
    (defun XE_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal))
    (defun XE_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string boost-class-id:string))
    (defun XE_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string boost-score-id:string))
    (defun XE_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (executor:string score-id:string))
    (defun XE_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string))
    (defun XE_RefreshUserScoreDeb:string (ouronet-account:string pool-id:string score-id:string))
    (defun XE_NukeScoreForVacate:string (score-id:string))
    (defun XE_ApplyOrtoFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool employed-ids:[string])
    )
    (defun XE_ApplyCollectableStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
            employed-ids:[string]
        )
    )
    (defun XE_ReconcileDeb:string (ouronet-account:string))
    (defun XE_AutoAllocate:string (ouronet-account:string score-id:string boost-class-id:string))
    (defun C_SetDebSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string position:integer score-entity-id:string))
    (defun C_SetBoostSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string boost-class-id:string position:integer score-entity-id:string))
    (defun C_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
    )
    (defun C_IssueTrueFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
    )
    (defun C_IssueOrtoFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
    )
    (defun C_IssueSemiFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
    )
    (defun C_IssueNonFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string executee:string score-id:string))
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool))
    (defun C_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string boost-class-id:string))
    (defun C_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string boost-score-id:string))
    (defun C_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string))
    (defun C_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string flag:bool))
    (defun C_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string score-id:string))
    (defun C_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
    )
    (defun C_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
    )
    (defun C_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
    )
    (defun C_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
    )
    (defun C_IssueSingleScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
    )
    (defun C_CombineTripletScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
    )
    (defun C_IssueScoreFromModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-id:string agency-name:string)
    )
    (defun XE_ApplyRawBaseDelta:string (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal))
    (defun XE_DrainBase:string (ouronet-account:string pool-id:string score-id:string))
    (defun XE_SetScoreMultipliers:string (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal))
    (defun UC_ComputeTripletId:string (bronze-score-id:string silver-score-id:string golden-score-id:string))
    (defun UC_DecayMonthsRemaining:integer (remaining-seconds:decimal cap-months:integer))
    (defun UC_MxAtMonths:decimal (mx-ceiling:decimal months:integer cap-months:integer))
    (defun UC_MxForRemaining:decimal (mx-ceiling:decimal remaining-seconds:decimal cap-months:integer))
    (defun UC_MxFrozenFloor:decimal (mx-sleeping:decimal))
    (defun UC_MxOrderingOk:bool (mx-frozen:decimal mx-sleeping:decimal))
    (defun UC_MxSleepIntervalOk:bool (mx-sleeping:decimal))
    (defun UC_SleepMonthsRemaining:integer (remaining-seconds:decimal))
    (defun UC_SleepMxAtMonths:decimal (mx-ceiling:decimal months:integer))
    (defun UCk_NFClassScore:string (score-id:string dpnf-id:string dpnf-nonce-class:integer))
    (defun UCk_NFTraitScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string))
    (defun UCk_SleepStake:string (dpof-id:string nonce:integer))
    (defun UEV_DpnfStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DpofSpecialStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DpofStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DpsfStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_DptfStakeScoreContext (ouronet-account:string pool-id:string score-id:string))
    (defun UEV_ExecutorIzScoreOwner (executor:string score-id:string))
    (defun UEV_IzNonFungibleScoreDefinitionTraitBranch:bool (trait-keys:[string] dpnf-nonce-classes:[integer]))
    (defun UEV_LpStakeScoreContext (ouronet-account:string pool-id:string score-id:string lp-id:string))
    (defun UEV_NonFungibleScoreDefinitionSet (dpnf-id:string precision:integer dpnf-nonce-classes:[integer] class-score-values:[decimal]))
    (defun UEV_NonFungibleScoreDefinitionTrait (dpnf-id:string precision:integer trait-keys:[string] trait-values:[string] trait-score-values:[decimal]))
    (defun UEV_SemiFungibleScoreDefinition (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal]))
    (defun URH_SCR|PoolScoreIdsWithHolders:[string] (pool-id:string))
    (defun URH_SCR|ScoreHolderAccounts:[string] (pool-id:string score-id:string))
    (defun UR_SCR|ModelEntityType:integer (model-id:string))
    (defun UR_SCR|SleepRemainingAtStake:decimal (dpof-id:string nonce:integer))
    (defun UEV_ScoreNotCritical (score-id:string))
    (defun URC_StakeScoreDeltaIgnisUnit:decimal (score-id:string))
)
(module AQP-SCORE GOV
    (implements OuronetPolicyV2)
    (implements AcquisitionScoresV18)
    (defconst GOV|MD_AQP-SCORE                          (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|AQP-SCORE_ADMIN)))
    (defcap GOV|AQP-SCORE_ADMIN ()                      (enforce-guard GOV|MD_AQP-SCORE))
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
    (defcap P|AQP-SCORE|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|AQP-SCORE|CALLER))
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
        (with-capability (GOV|AQP-SCORE_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        (with-capability (GOV|AQP-SCORE_ADMIN)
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
        (with-capability (GOV|AQP-SCORE_ADMIN)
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
        (with-capability (GOV|AQP-SCORE_ADMIN)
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
        true
    )
    (defun P|A_DefineUnity ()
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|AQP-SCORE|CALLER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )
    (defconst BAR                                       (CT_Bar))
    (defconst CT_SLEEP_MAX_SECONDS:decimal               788400000.0)
    (defconst CT_SLEEP_MONTHS:integer                    300)
    (defconst CT_SLEEP_MONTH_SECONDS:decimal             2628000.0)
    (defconst CT_HIBERNATE_MONTHS:integer                1200)
    (defconst CT_SIGNED_FLOOR_NOTE:string
        "Every URC_SignedBaseDeltaFor*Stake function floors the MAGNITUDE and applies the \
        \ direction sign afterwards, never the other way round. The reason is the invariant the \
        \ whole maintained-delta architecture rests on: A FULL UNSTAKE MUST REVERSE EXACTLY AND \
        \ NET TO 0. \
        \ \
        \ `floor` rounds toward NEGATIVE INFINITY, so flooring after the sign rounds a credit \
        \ DOWN and a debit AWAY FROM ZERO. For a weight that does not fit the score precision \
        \ that leaves one unit in the last place behind on every stake/unstake cycle: \
        \ \
        \   floor(+300.3333333, 6) = +300.333333 \
        \   floor(-300.3333333, 6) = -300.333334   -> the pair sums to -0.000001 \
        \ \
        \ The residue is SIGNED and always negative, so it accumulates: repeated cycles walk a \
        \ holder's base below zero and walk the score's `total-base` down with it, and nothing \
        \ reports it because deb-staleness never compares a base against its own history. \
        \ \
        \ IT WAS UNREACHABLE UNTIL DURATION-WEIGHTING ARRIVED, which is why the old form looked \
        \ correct for so long: every multiplier used to be a flat 2.0 or 1.0, products were exact \
        \ at score precision, and the floor never bit. A per-month multiplier is 1 + m*(c-1)/300, \
        \ which for almost every m is a non-terminating decimal -- so the fix had to land in the \
        \ same change that introduced the division. Pinned by [6.2.17] TX-RERATE-03." 
    )
    (defconst GAS|ISSUE-SCORE                       (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-score")))
    (defconst GAS|ISSUE-TRIPLET                     (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-triplet")))
    (defconst GAS|ISSUE-SCORE-MODEL                 (let ((ref-IGNIS:module{IgnisCollectorV4} IGNIS)) (ref-IGNIS::UC_IgnisDeter "issue-score-model")))
    (defconst CT_MX_HIBERNATED_DEFAULT:decimal          1.0)
    (defconst CT_MX_SLEEPING_DEFAULT:decimal            1.999)
    (defconst CT_MX_FROZEN_DEFAULT:decimal              2.998)
    (defconst CT_SCORE_MODEL_SINGLE:integer             1)
    (defconst CT_SCORE_MODEL_TRIPLET:integer            3)
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    (deftable SCR|T|Score:{AcquisitionSchemasV12.SCR|Schema})                         
    (defschema SCR|SleepStake
        remaining-at-stake:decimal          
    )
    (deftable SCR|T|UserScore:{AcquisitionSchemasV12.SCR|UserSchema})                 
    (deftable SCR|T|SleepStake:{SCR|SleepStake})                                            
    (deftable SCR|T|SF|Score:{AcquisitionSchemasV12.SCR|SF|Schema})                   
    (deftable SCR|T|NF|TraitScore:{AcquisitionSchemasV12.SCR|NF|TraitSchema})         
    (deftable SCR|T|NF|ClassScore:{AcquisitionSchemasV12.SCR|NF|ClassSchema})         
    (deftable SCR|T|SF|DefRevision:{AcquisitionSchemasV12.SCR|SF|DefRevision})        
    (deftable SCR|T|NF|DefRevision:{AcquisitionSchemasV12.SCR|NF|DefRevision})        
    (deftable SCR|T|NF|TraitKeys:{AcquisitionSchemasV12.SCR|NF|TraitKeys})            
    (deftable SCR|T|Triplet:{AcquisitionSchemasV12.SCR|Triplet})                      
    (deftable SCR|T|ScoreEntityModel:{AcquisitionSchemasV12.SCR|ScoreEntityModel})    
    (deftable SCR|T|DebAllocation:{AcquisitionSchemasV12.SCR|DebAllocation})         
    (deftable SCR|T|BoostAllocation:{AcquisitionSchemasV12.SCR|BoostAllocation})      
    (defcap SECURE ()
        true
    )
    (defcap SCR|XE>REFRESH-USER-SCORE-DEB (ouronet-account:string pool-id:string score-id:string)
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>NUKE-SCORE-FOR-VACATE (score-id:string)
        (let
            (
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (enforce (not (ref-UVV::UR_UVV|IzScoreCritical score-id))
                (format
                    "Score {} is CRITICAL -- it is linked to the Unity Vesta Vault. Eject it from the vault before vacating the pool."
                    [score-id]))
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XI>ISSUE-SCORE
        (
            score-name:string
            owner-konto:string
            precision:integer
            score-class:integer
            lp-denominator:string
            mx-frozen:decimal
            mx-sleeping:decimal
            mx-hibernated:decimal
            nft-score-model:integer
        )
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
            )
            (enforce
                (fold (and) true
                    [
                        (>= score-class 0)
                        (<= score-class 4)
                        (>= precision 3)
                        (<= precision 24)
                        (>= mx-frozen 1.0)
                        (>= mx-sleeping 1.0)
                        (>= mx-hibernated 1.0)
                        (UC_MxSleepIntervalOk mx-sleeping)
                        (fold (or) false [(= nft-score-model -1) (= nft-score-model 0) (= nft-score-model 1)])
                    ]
                )
                "Invalid precision, score-class, nft-score-model, or a multiplier below 1.0"
            )
            (enforce
                (if (= score-class 0)
                    (!= lp-denominator BAR)
                    (= lp-denominator BAR)
                )
                "lp-denominator must be non-BAR for class 0 and BAR for classes 1-4"
            )
            (ref-U|ATS::UEV_AutostakeIndex score-name)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DALOS::UEV_EnforceAccountType owner-konto false)
            (ref-U|DALOS::UEV_Fee mx-frozen)
            (ref-U|DALOS::UEV_Fee mx-sleeping)
            (ref-U|DALOS::UEV_Fee mx-hibernated)
            (if (= score-class 0)
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                    )
                    (ref-DPTF::UEV_id lp-denominator)
                )
                true
            )
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>SET-DEB-SLOT (ouronet-account:string position:integer score-entity-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (cap:integer (URC_DebSlotCapacityOf ouronet-account))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership ouronet-account)
            (enforce (fold (and) true
                [ (>= position 0)
                  (< position cap)
                  (or (= score-entity-id BAR) (UEV_ScoreEntityExists score-entity-id))
                  (or (= score-entity-id BAR)
                      (not (URC_DebAllocated ouronet-account score-entity-id))) ])
                (format "Invalid DEB slot {} or entity {} for {} (capacity {})"
                        [position score-entity-id ouronet-account cap]))
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>SET-BOOST-SLOT
        (ouronet-account:string boost-class-id:string position:integer score-entity-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership ouronet-account)
        )
        (enforce (fold (and) true
            [ (>= position 0)
              (< position 7)
              (or (= score-entity-id BAR) (UEV_ScoreEntityExists score-entity-id))
              (or (= score-entity-id BAR)
                  (not (URC_BoostAllocated ouronet-account boost-class-id score-entity-id))) ])
            (format "Invalid boost slot {} or entity {} for {} class {}"
                    [position score-entity-id ouronet-account boost-class-id]))
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>ALLOCATE ()
        (compose-capability (SECURE))
    )
    (defcap SCR|C>ISSUE-LIQUIDITY-SCORE
        (owner-konto:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 0 lp-denominator mx-frozen mx-sleeping CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-TRUE-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer mx-frozen:decimal)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 1 BAR mx-frozen CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-ORTO-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 2 BAR (UC_MxFrozenFloor mx-sleeping) mx-sleeping mx-hibernated -1)
        )
    )
    (defcap SCR|C>ISSUE-SEMI-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer sft-equality:bool)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 3 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-NON-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer nft-score-model:integer)
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 4 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT nft-score-model)
        )
    )
    (defcap SCR|C>ROTATE-OWNERSHIP-SCORE (score-id:string new-owner-konto:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-now:string (UR_SCR|ScoreOwnerKonto score-id))
                (can-change-owner:bool (UR_SCR|ScoreCanChangeOwner score-id))
            )
            (enforce
                (and can-change-owner (!= new-owner-konto owner-now))
                "Score owner rotation requires can-change-owner true and a distinct new owner-konto"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-now)
            (ref-DALOS::UEV_EnforceAccountType new-owner-konto false)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>CONTROL-SCORE (score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (can-upgrade:bool (UR_SCR|ScoreCanUpgrade score-id))
            )
            (enforce can-upgrade "Score control requires can-upgrade true")
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>DRAIN-BASE
        (ouronet-account:string pool-id:string score-id:string)
        (enforce
            (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
            "Score is not linked to that pool"
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>APPLY-RAW-BASE-DELTA
        (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal)
        (let
            (
                (current:decimal (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id score-id))
            )
            (enforce
                (>= (+ current signed-base-delta) 0.0)
                (format "Base would go negative: {} + {} on score {}" [current signed-base-delta score-id])
            )
        )
        (enforce
            (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
            "Score is not employed by that pool"
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>UPDATE-MULTIPLIERS
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id))
            (ref-U|DALOS::UEV_Fee mx-frozen)
            (ref-U|DALOS::UEV_Fee mx-sleeping)
            (ref-U|DALOS::UEV_Fee mx-hibernated)
            (enforce
                (fold (and) true
                    [ (>= mx-frozen 1.0)
                      (>= mx-sleeping 1.0)
                      (>= mx-hibernated 1.0)
                      (UC_MxSleepIntervalOk mx-sleeping)
                      (UC_MxOrderingOk mx-frozen mx-sleeping) ])
                "every multiplier must be >= 1.0, (mx-sleeping - 1) must divide by 3 exactly, and mx-frozen >= 2*mx-sleeping - 1"
            )
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>SET-SINGLE-SHARE-WEIGHT (score-id:string flag:bool)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "The score must have no stakers (nzs-count = 0) -- vacate to reconfigure -- and must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ENABLE-DEB-BOOST-SCORE (score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (deb-boost:bool (UR_SCR|ScoreDebBoost score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (not deb-boost)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "Deb-boost must be off, the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>LOCK-SCORE-DRIFT (score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce
                (fold (and) true
                    [
                        (not (UR_SCR|ScoreDriftLocked score-id))
                        (not (UR_SCR|ScoreDebBoost score-id))
                        (= (UR_SCR|ScoreBoostClassLink score-id) BAR)
                    ]
                )
                "SCR|C>LOCK-SCORE-DRIFT: already locked, or the score can still drift -- deb-boost must be off and boost-class-link must be BAR"
            )
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-SF-SCORE-DEFINITION
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-F:module{DpdcFragmentsV4} DPDC-F)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (precision:integer (UR_SCR|ScorePrecision score-id))
                (l1:integer (length nonces))
            )
            (UEV_SemiFungibleScoreDefinition score-id dpsf-id nonces nonce-score-values)
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (abs-nonce:integer (abs nonce))
                            (nonce-score-value:decimal (at idx nonce-score-values))
                        )
                        (ref-DPDC::UEV_Nonce dpsf-id true abs-nonce)
                        (if (< nonce 0)
                            (ref-DPDC-F::UEV_IzNonceFragmented dpsf-id true abs-nonce)
                            true
                        )
                        (enforce
                            (and (= (floor nonce-score-value precision) nonce-score-value) (>= nonce-score-value 0.0))
                            (format
                                "Nonce score value {} must be non-negative and match score precision {}"
                                [nonce-score-value precision]
                            )
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-NF-SCORE-DEFINITION
        (score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        @event
        (UEV_NonFungibleScoreDefinition score-id dpnf-id trait-score-values trait-keys trait-values [])
        (compose-capability (SCR|XI>X_ISSUE-NF-SCORE-DEFINITION score-id dpnf-id))
    )
    (defcap SCR|C>ISSUE-NF-SET-SCORE-DEFINITION
        (score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        @event
        (UEV_NonFungibleScoreDefinition score-id dpnf-id class-score-values [] [] dpnf-nonce-classes)
        (compose-capability (SCR|XI>X_ISSUE-NF-SCORE-DEFINITION score-id dpnf-id))
    )
    (defcap SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
        (score-id:string dpnf-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (score-row-id:string (UR_SCR|ScoreScoreId score-id))
                (score-class:integer (UR_SCR|ScoreClass score-id))
            )
            (enforce
                (and (= score-row-id score-id) (= score-class 4))
                "Invalid score/dpnf: score must exist as DPNF (class 4) with matching score-id"
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DPDC::UEV_id dpnf-id false)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>CREATE-BOOST-CLASS-LINK-SCORE (score-id:string boost-class-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (!= boost-class-id BAR)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "boost-class-id must be non-BAR, the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and the score must not be drift-locked"
            )
            (enforce (ref-ANK::UR_BC|Active boost-class-id) "BoostClass must be active")
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>CREATE-BOOST-LINK-SCORE (score-id:string boost-score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (boost-row-sid:string (UR_SCR|ScoreScoreId boost-score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (!= boost-score-id BAR)
                        (!= boost-score-id score-id)
                        (= boost-row-sid boost-score-id)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        (not (UR_SCR|ScoreDriftLocked score-id))
                    ]
                )
                "SCR|C>CREATE-BOOST-LINK-SCORE: boost-score-id must exist, be non-BAR, not equal this score-id (no self-link); the score must have no stakers (nzs-count = 0) — vacate to reconfigure — and must not be drift-locked"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|C>ISSUE-TRIPLET
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto bronze-score-id))
                (bronze-row-sid:string (UR_SCR|ScoreScoreId bronze-score-id))
                (silver-row-sid:string (UR_SCR|ScoreScoreId silver-score-id))
                (golden-row-sid:string (UR_SCR|ScoreScoreId golden-score-id))
                (bronze-owner:string (UR_SCR|ScoreOwnerKonto bronze-score-id))
                (silver-owner:string (UR_SCR|ScoreOwnerKonto silver-score-id))
                (golden-owner:string (UR_SCR|ScoreOwnerKonto golden-score-id))
                (class-b:integer (UR_SCR|ScoreClass bronze-score-id))
                (class-s:integer (UR_SCR|ScoreClass silver-score-id))
                (class-g:integer (UR_SCR|ScoreClass golden-score-id))
                (cat:string (URC_TripletCategoryForClass class-b))
            )
            (enforce
                (fold (and) true
                    [
                        (= bronze-row-sid bronze-score-id)
                        (= silver-row-sid silver-score-id)
                        (= golden-row-sid golden-score-id)
                        (!= bronze-score-id silver-score-id)
                        (!= bronze-score-id golden-score-id)
                        (!= silver-score-id golden-score-id)
                        (= executor owner-konto)
                        (= bronze-owner owner-konto)
                        (= silver-owner owner-konto)
                        (= golden-owner owner-konto)
                        (= class-b class-s)
                        (= class-s class-g)
                        (!= cat "INVALID")
                        (not (UR_SCR|ScoreTriplet bronze-score-id))
                        (not (UR_SCR|ScoreTriplet silver-score-id))
                        (not (UR_SCR|ScoreTriplet golden-score-id))
                    ]
                )
                "SCR|C>ISSUE-TRIPLET: executor must be the scores' owner; scores must exist, be distinct, same owner and score-class, valid category, not already in a triplet"
            )
            (if (= class-b 0)
                (enforce
                    (and
                        (= (UR_SCR|ScoreLpDenominator bronze-score-id)
                           (UR_SCR|ScoreLpDenominator silver-score-id))
                        (= (UR_SCR|ScoreLpDenominator silver-score-id)
                           (UR_SCR|ScoreLpDenominator golden-score-id))
                    )
                    "LP triplet requires identical lp-denominator on all three scores"
                )
                true
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical bronze-score-id)
            (UEV_ScoreNotCritical silver-score-id)
            (UEV_ScoreNotCritical golden-score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>CREATE-AQPOOL-LINK (score-id:string pool-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (aqpool-link:string (UR_SCR|ScoreAqpoolLink score-id))
            )
            (enforce
                (and (= aqpool-link BAR) (!= pool-id BAR))
                "Aqpool link slot must be unset and pool-id must be non-BAR"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>REVOKE-AQPOOL-LINK (score-id:string pool-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (aqpool-link:string (UR_SCR|ScoreAqpoolLink score-id))
            )
            (enforce
                (and (= aqpool-link pool-id) (!= pool-id BAR))
                "Aqpool link must match pool-id and pool-id must be non-BAR"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>CREATE-FVT-LINK (score-id:string fvt-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (fvt-link:string (UR_SCR|ScoreFvtLink score-id))
            )
            (enforce
                (and (= fvt-link BAR) (!= fvt-id BAR))
                "FVT link slot must be unset and fvt-id must be non-BAR"
            )
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (UEV_ScoreNotCritical score-id)
            (compose-capability (SECURE))
        )
    )
    (defcap SCR|XE>UPDATE-LP-STAKE-DPTF-LP
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            lp-id:string
            lp-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-DPTF::UEV_id lp-id)
            (ref-DPTF::UEV_Amount lp-id lp-amount)
            (UEV_LpStakeScoreContext ouronet-account pool-id score-id lp-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-LP-STAKE-ORTO-LP
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true
                    [
                        (= l1 l2)
                        (> l1 0)
                    ]
                )
                "orto LP stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPOF::UEV_id dpof-id)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:decimal (at idx nonce-amounts))
                        )
                        (ref-DPOF::UEV_Amount dpof-id q)
                        (enforce (= q (ref-DPOF::UR_NonceSupply dpof-id n)) "orto LP stake requires whole nonce supply")
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_LpStakeScoreContext ouronet-account pool-id score-id dpof-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPTF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dptf-id:string
            dptf-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
            )
            (ref-DPTF::UEV_id dptf-id)
            (ref-DPTF::UEV_Amount dptf-id dptf-amount)
            (UEV_DptfStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPOF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "DPOF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPOF::UEV_id dpof-id)
            (map
                (lambda (idx:integer)
                    (ref-DPOF::UEV_Amount dpof-id (at idx nonce-amounts))
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpofStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPOF-SPECIAL
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            sleeping-or-hibernating:bool
            direction:bool
        )
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "special DPOF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPOF::UEV_id dpof-id)
            (map
                (lambda (idx:integer)
                    (ref-DPOF::UEV_Amount dpof-id (at idx nonce-amounts))
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpofSpecialStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPSF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpsf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "DPSF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPDC::UEV_id dpsf-id true)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                        )
                        (ref-DPDC::UEV_Nonce dpsf-id true n)
                        (enforce (> q 0) "DPSF stake nonce amount must be positive")
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpsfStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>UPDATE-STAKE-DPNF
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpnf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length nonces))
                (l2:integer (length nonce-amounts))
            )
            (enforce
                (fold (and) true [(= l1 l2) (> l1 0)])
                "DPNF stake score update: nonces and nonce-amounts must have equal positive length"
            )
            (ref-DPDC::UEV_id dpnf-id false)
            (map
                (lambda (idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                        )
                        (ref-DPDC::UEV_Nonce dpnf-id false n)
                        (enforce (> q 0) "DPNF stake nonce amount must be positive")
                    )
                )
                (enumerate 0 (- l1 1))
            )
            (UEV_DpnfStakeScoreContext ouronet-account pool-id score-id)
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>ISSUE-SINGLE-SCORE-MODEL
        (patron:string executor:string model-name:string score-class:integer nonces:[integer] nonce-score-values:[decimal])
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (ref-DALOS::UEV_EnforceAccountExists patron)
            (enforce (not (URC_ScoreEntityModelExists (ref-U|DALOS::UDC_Makeid model-name))) "Model id already exists")
            (enforce (and (= (length nonces) (length nonce-score-values)) (> (length nonces) 0))
                "nonces and nonce-score-values must be the same non-empty length")
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>COMBINE-TRIPLET-SCORE-MODEL
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (ref-DALOS::UEV_EnforceAccountExists patron)
            (enforce (not (URC_ScoreEntityModelExists (ref-U|DALOS::UDC_Makeid model-name))) "Model id already exists")
            (enforce
                (fold (and) true
                    [(URC_ScoreEntityModelExists bronze-model-id)
                     (URC_ScoreEntityModelExists silver-model-id)
                     (URC_ScoreEntityModelExists golden-model-id)])
                "The three sub-models must all exist")
            (enforce
                (fold (and) true
                    [(= (UR_SCR|ModelEntityType bronze-model-id) CT_SCORE_MODEL_SINGLE)
                     (= (UR_SCR|ModelEntityType silver-model-id) CT_SCORE_MODEL_SINGLE)
                     (= (UR_SCR|ModelEntityType golden-model-id) CT_SCORE_MODEL_SINGLE)])
                "The three sub-models must all be single")
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|C>ISSUE-SCORE-FROM-MODEL (patron:string owner-konto:string model-id:string)
        @event
        (enforce (URC_ScoreEntityModelExists model-id) "Model must exist")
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
    (defun UDC_SCR|UserSchema:object{AcquisitionSchemasV12.SCR|UserSchema}
        (a:decimal b:decimal c:decimal c1:decimal c2:decimal g:integer d:string e:string f:string)
        {"base-score"           : a
        ,"boosted-score"        : b
        ,"deb-score"            : c
        ,"base-deb-score"       : c1
        ,"boosted-deb-score"    : c2
        ,"stamped-generation"   : g
        ,"ouronet-account"      : d
        ,"pool-id"              : e
        ,"score-id"             : f}
    )
    (defun UDC_SCR|SingularUserScoreDelta:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta}
        (
            new-user-base-score:decimal
            new-user-boosted-score:decimal
            new-user-deb-score:decimal
            new-user-base-deb-score:decimal
            new-user-boosted-deb-score:decimal
            nz-delta:integer
            delta-global-base-score:decimal
            delta-global-boosted-score:decimal
            delta-global-deb-score:decimal
            delta-global-base-deb-score:decimal
            delta-global-boosted-deb-score:decimal
        )
        {"new-user-base-score"              : new-user-base-score
        ,"new-user-boosted-score"           : new-user-boosted-score
        ,"new-user-deb-score"               : new-user-deb-score
        ,"new-user-base-deb-score"          : new-user-base-deb-score
        ,"new-user-boosted-deb-score"       : new-user-boosted-deb-score
        ,"nz-delta"                         : nz-delta
        ,"delta-global-base-score"          : delta-global-base-score
        ,"delta-global-boosted-score"       : delta-global-boosted-score
        ,"delta-global-deb-score"           : delta-global-deb-score
        ,"delta-global-base-deb-score"      : delta-global-base-deb-score
        ,"delta-global-boosted-deb-score"   : delta-global-boosted-deb-score}
    )
    (defun UDC_SCR|Schema:object{AcquisitionSchemasV12.SCR|Schema}
        (a:string b:bool c:bool d:string e:string f:string g:string v:bool w:string h:bool h2:bool i:integer j:decimal k:decimal l:decimal l1:decimal l2:decimal m:integer m2:integer n:integer o:string p:decimal q:decimal r:decimal s:bool t:integer u:string)
        {"owner-konto"          : a
        ,"can-upgrade"          : b
        ,"can-change-owner"     : c
        ,"boost-class-link"     : d
        ,"boost-link"           : e
        ,"aqpool-link"          : f
        ,"fvt-link"             : g
        ,"triplet"              : v
        ,"triplet-id"           : w
        ,"deb-boost"            : h
        ,"drift-locked"         : h2
        ,"precision"            : i
        ,"total-base-score"     : j
        ,"total-boosted-score"  : k
        ,"total-deb-score"      : l
        ,"total-base-deb-score"    : l1
        ,"total-boosted-deb-score" : l2
        ,"nzs-count"            : m
        ,"vacate-generation"    : m2
        ,"score-class"          : n
        ,"lp-denominator"       : o
        ,"mx-frozen"            : p
        ,"mx-sleeping"          : q
        ,"mx-hibernated"        : r
        ,"sft-equality"         : s
        ,"single-share-weight"  : true
        ,"nft-score-model"      : t
        ,"score-id"             : u}
    )
    (defun UDC_SCR|SF|Schema:object{AcquisitionSchemasV12.SCR|SF|Schema}
        (a:decimal b:string c:string d:integer)
        {"nonce-score-value" : a
        ,"score-id"          : b
        ,"dpsf-id"           : c
        ,"nonce"             : d}
    )
    (defun UDC_SCR|SF|DefRevision:object{AcquisitionSchemasV12.SCR|SF|DefRevision}
        (a:integer b:string c:string)
        {"revision-nonce" : a
        ,"score-id"       : b
        ,"dpsf-id"        : c}
    )
    (defun UDC_SCR|NF|TraitSchema:object{AcquisitionSchemasV12.SCR|NF|TraitSchema}
        (a:decimal b:string c:string d:string e:string)
        {"trait-score-value" : a
        ,"score-id"          : b
        ,"dpnf-id"           : c
        ,"trait-key"         : d
        ,"trait-value"       : e}
    )
    (defun UDC_SCR|NF|ClassSchema:object{AcquisitionSchemasV12.SCR|NF|ClassSchema}
        (a:decimal b:string c:string d:integer)
        {"trait-score-value"  : a
        ,"score-id"           : b
        ,"dpnf-id"            : c
        ,"dpnf-nonce-class"   : d}
    )
    (defun UDC_SCR|NF|DefRevision:object{AcquisitionSchemasV12.SCR|NF|DefRevision}
        (ga:integer tr:integer cl:integer score-id:string dpnf-id:string)
        {"global-revision-nonce" : ga
        ,"trait-revision-nonce"  : tr
        ,"class-revision-nonce"  : cl
        ,"score-id"              : score-id
        ,"dpnf-id"               : dpnf-id}
    )
    (defun UDC_SCR|Triplet:object{AcquisitionSchemasV12.SCR|Triplet}
        (bronze-score-id:string silver-score-id:string golden-score-id:string triplet-category:string triplet-id:string true-triplet:bool)
        {"bronze-score-id"  : bronze-score-id
        ,"silver-score-id"  : silver-score-id
        ,"golden-score-id"  : golden-score-id
        ,"triplet-category" : triplet-category
        ,"triplet-id"       : triplet-id
        ,"true-triplet"     : true-triplet}
    )
    (defun UDC_SCR|ScoreEntityModel:object{AcquisitionSchemasV12.SCR|ScoreEntityModel}
        (entity-type:integer score-class:integer collectable-id:string precision:integer
         nonces:[integer] nonce-score-values:[decimal] boost-class-id:string
         bronze-model-id:string silver-model-id:string golden-model-id:string model-id:string)
        {"entity-type"        : entity-type
        ,"score-class"        : score-class
        ,"collectable-id"     : collectable-id
        ,"precision"          : precision
        ,"nonces"             : nonces
        ,"nonce-score-values" : nonce-score-values
        ,"boost-class-id"     : boost-class-id
        ,"bronze-model-id"    : bronze-model-id
        ,"silver-model-id"    : silver-model-id
        ,"golden-model-id"    : golden-model-id
        ,"model-id"           : model-id}
    )
    (defun UC_DebSlotCapacity:integer (tier-major:integer tier-minor:integer)
        (if (< tier-major 1)
            1
            (+ 1 (+ (* (- tier-major 1) 7) tier-minor))
        )
    )
    (defun UC_SubtieredToList:[string] (band:object{AcquisitionSchemasV12.SCR|SubtieredIds})
        [ (at "st1" band) (at "st2" band) (at "st3" band) (at "st4" band)
          (at "st5" band) (at "st6" band) (at "st7" band) ]
    )
    (defun UC_ListToSubtiered:object{AcquisitionSchemasV12.SCR|SubtieredIds} (l:[string])
        { "st1" : (at 0 l) ,"st2" : (at 1 l) ,"st3" : (at 2 l) ,"st4" : (at 3 l)
         ,"st5" : (at 4 l) ,"st6" : (at 5 l) ,"st7" : (at 6 l) }
    )
    (defun UC_DebAllocationToList:[string] (row:object{AcquisitionSchemasV12.SCR|DebAllocation})
        (+ [ (at "base-id" row) ]
            (fold (+) []
                [ (UC_SubtieredToList (at "tier-one-ids" row))
                  (UC_SubtieredToList (at "tier-two-ids" row))
                  (UC_SubtieredToList (at "tier-three-ids" row))
                  (UC_SubtieredToList (at "tier-four-ids" row))
                  (UC_SubtieredToList (at "tier-five-ids" row))
                  (UC_SubtieredToList (at "tier-six-ids" row))
                  (UC_SubtieredToList (at "tier-seven-ids" row)) ]))
    )
    (defun UC_ListToDebAllocation:object{AcquisitionSchemasV12.SCR|DebAllocation} (l:[string])
        { "base-id"        : (at 0 l)
         ,"tier-one-ids"   : (UC_ListToSubtiered (take 7 (drop 1 l)))
         ,"tier-two-ids"   : (UC_ListToSubtiered (take 7 (drop 8 l)))
         ,"tier-three-ids" : (UC_ListToSubtiered (take 7 (drop 15 l)))
         ,"tier-four-ids"  : (UC_ListToSubtiered (take 7 (drop 22 l)))
         ,"tier-five-ids"  : (UC_ListToSubtiered (take 7 (drop 29 l)))
         ,"tier-six-ids"   : (UC_ListToSubtiered (take 7 (drop 36 l)))
         ,"tier-seven-ids" : (UC_ListToSubtiered (take 7 (drop 43 l)))
         ,"active"         : (length (filter (lambda (s:string) (!= s BAR)) l)) }
    )
    (defun UC_BoostAllocationToList:[string] (row:object{AcquisitionSchemasV12.SCR|BoostAllocation})
        [ (at "e1" row) (at "e2" row) (at "e3" row) (at "e4" row)
          (at "e5" row) (at "e6" row) (at "e7" row) ]
    )
    (defun UC_ListToBoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation} (l:[string])
        { "e1" : (at 0 l) ,"e2" : (at 1 l) ,"e3" : (at 2 l) ,"e4" : (at 3 l)
         ,"e5" : (at 4 l) ,"e6" : (at 5 l) ,"e7" : (at 6 l)
         ,"active" : (length (filter (lambda (s:string) (!= s BAR)) l)) }
    )
    (defun UC_SlotListSet:[string] (l:[string] position:integer value:string)
        (+ (take position l) (+ [value] (drop (+ position 1) l)))
    )
    (defun UC_FirstFreeSlot:integer (l:[string] capacity:integer)
        (let
            (
                (free:[integer]
                    (filter (lambda (i:integer) (= (at i l) BAR)) (enumerate 0 (- capacity 1))))
            )
            (if (= 0 (length free)) -1 (at 0 free))
        )
    )
    (defun UC_TruncateSlots:[string] (l:[string] capacity:integer)
        (map (lambda (i:integer) (if (< i capacity) (at i l) BAR))
             (enumerate 0 (- (length l) 1)))
    )
    (defun UCk_BoostAllocation:string (ouronet-account:string boost-class-id:string)
        (concat [ouronet-account BAR boost-class-id])
    )
    (defun UCk_UserScore:string (ouronet-account:string pool-id:string score-id:string)
        (concat [ouronet-account BAR pool-id BAR score-id])
    )
    (defun UCk_SFScore:string (score-id:string dpsf-id:string nonce:integer)
        (concat [score-id BAR dpsf-id BAR (format "{}" [nonce])])
    )
    (defun UCk_NFScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string dpnf-nonce-class:integer)
        (concat [score-id BAR dpnf-id BAR trait-key BAR trait-value BAR (format "{}" [dpnf-nonce-class])])
    )
    (defun UCk_NFTraitScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (concat [score-id BAR dpnf-id BAR trait-key BAR trait-value])
    )
    (defun UCk_NFClassScore:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (concat [score-id BAR dpnf-id BAR (format "{}" [dpnf-nonce-class])])
    )
    (defun UCk_SFDefRevision:string (score-id:string dpsf-id:string)
        (concat [score-id BAR dpsf-id])
    )
    (defun UCk_NFTraitKeys:string (score-id:string dpnf-id:string)
        (concat [score-id BAR dpnf-id])
    )
    (defun UCk_NFDefRevision:string (score-id:string dpnf-id:string)
        (concat [score-id BAR dpnf-id])
    )
    (defun UCk_Triplet:string (bronze-score-id:string silver-score-id:string golden-score-id:string)
        (UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)
    )
    (defun UC_MxForRemaining:decimal
        (mx-ceiling:decimal remaining-seconds:decimal cap-months:integer)
        (if (= cap-months CT_HIBERNATE_MONTHS)
            mx-ceiling
            (UC_MxAtMonths
                mx-ceiling
                (UC_DecayMonthsRemaining remaining-seconds cap-months)
                cap-months)
        )
    )
    (defun UC_MxFrozenFloor:decimal (mx-sleeping:decimal)
        (- (* 2.0 mx-sleeping) 1.0)
    )
    (defun UC_MxSleepIntervalOk:bool (mx-sleeping:decimal)
        (= (mod (round (* (- mx-sleeping 1.0) 10000.0)) 3) 0)
    )
    (defun UC_MxOrderingOk:bool (mx-frozen:decimal mx-sleeping:decimal)
        (>= mx-frozen (UC_MxFrozenFloor mx-sleeping))
    )
    (defun UC_DecayMonthsRemaining:integer (remaining-seconds:decimal cap-months:integer)
        (let
            (
                (m:integer (round (/ remaining-seconds CT_SLEEP_MONTH_SECONDS)))
            )
            (if (< m 0) 0 (if (> m cap-months) cap-months m))
        )
    )
    (defun UC_MxAtMonths:decimal (mx-ceiling:decimal months:integer cap-months:integer)
        (+ 1.0 (/ (* months (- mx-ceiling 1.0)) (dec cap-months)))
    )
    (defun UC_SleepMonthsRemaining:integer (remaining-seconds:decimal)
        (let
            (
                (m:integer (round (/ remaining-seconds CT_SLEEP_MONTH_SECONDS)))
            )
            (if (< m 0) 0 (if (> m CT_SLEEP_MONTHS) CT_SLEEP_MONTHS m))
        )
    )
    (defun UC_SleepMxAtMonths:decimal (mx-ceiling:decimal months:integer)
        (+ 1.0 (/ (* months (- mx-ceiling 1.0)) (dec CT_SLEEP_MONTHS)))
    )
    (defun UC_ComputeTripletId:string (bronze-score-id:string silver-score-id:string golden-score-id:string)
        (concat ["T" BAR bronze-score-id BAR silver-score-id BAR golden-score-id])
    )
    (defun UCx_StakeEqualNativeUnitRawWeight:decimal (nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (l1:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (+ acc
                        (*
                            (dec (at idx nonce-amounts))
                            (if (< (at idx nonces) 0)
                                0.001
                                1.0
                            )
                        )
                    )
                )
                0.0
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun UR_DebAllocation:object{AcquisitionSchemasV12.SCR|DebAllocation} (ouronet-account:string)
        (let
            (
                (empty:object{AcquisitionSchemasV12.SCR|SubtieredIds}
                    { "st1":BAR ,"st2":BAR ,"st3":BAR ,"st4":BAR ,"st5":BAR ,"st6":BAR ,"st7":BAR })
            )
            (with-default-read SCR|T|DebAllocation ouronet-account
                { "base-id"        : BAR
                 ,"tier-one-ids"   : empty ,"tier-two-ids"   : empty
                 ,"tier-three-ids" : empty ,"tier-four-ids"  : empty
                 ,"tier-five-ids"  : empty ,"tier-six-ids"   : empty
                 ,"tier-seven-ids" : empty ,"active"         : 0 }
                { "base-id"        := b    ,"tier-one-ids"   := t1 ,"tier-two-ids"   := t2
                 ,"tier-three-ids" := t3   ,"tier-four-ids"  := t4 ,"tier-five-ids"  := t5
                 ,"tier-six-ids"   := t6   ,"tier-seven-ids" := t7 ,"active"         := a }
                { "base-id":b ,"tier-one-ids":t1 ,"tier-two-ids":t2 ,"tier-three-ids":t3
                 ,"tier-four-ids":t4 ,"tier-five-ids":t5 ,"tier-six-ids":t6
                 ,"tier-seven-ids":t7 ,"active":a }
            )
        )
    )
    (defun URC_DebSlots:[string] (ouronet-account:string)
        (UC_DebAllocationToList (UR_DebAllocation ouronet-account))
    )
    (defun URC_DebSlotCapacityOf:integer (ouronet-account:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (UC_DebSlotCapacity
                (ref-DALOS::UR_Elite-Tier-Major ouronet-account)
                (ref-DALOS::UR_Elite-Tier-Minor ouronet-account))
        )
    )
    (defun URC_DebAllocated:bool (ouronet-account:string score-entity-id:string)
        (contains score-entity-id
            (take (URC_DebSlotCapacityOf ouronet-account) (URC_DebSlots ouronet-account)))
    )
    (defun UR_BoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation}
        (ouronet-account:string boost-class-id:string)
        (with-default-read SCR|T|BoostAllocation (UCk_BoostAllocation ouronet-account boost-class-id)
            { "e1":BAR ,"e2":BAR ,"e3":BAR ,"e4":BAR ,"e5":BAR ,"e6":BAR ,"e7":BAR ,"active":0 }
            { "e1":=a1 ,"e2":=a2 ,"e3":=a3 ,"e4":=a4 ,"e5":=a5 ,"e6":=a6 ,"e7":=a7 ,"active":=ac }
            { "e1":a1 ,"e2":a2 ,"e3":a3 ,"e4":a4 ,"e5":a5 ,"e6":a6 ,"e7":a7 ,"active":ac }
        )
    )
    (defun URC_BoostSlots:[string] (ouronet-account:string boost-class-id:string)
        (UC_BoostAllocationToList (UR_BoostAllocation ouronet-account boost-class-id))
    )
    (defun URC_BoostAllocated:bool
        (ouronet-account:string boost-class-id:string score-entity-id:string)
        (contains score-entity-id (URC_BoostSlots ouronet-account boost-class-id))
    )
    (defun URC_ScoreEntityIdOf:string (score-id:string)
        (let
            (
                (tr:string (UR_SCR|ScoreTripletId score-id))
            )
            (if (= tr BAR) score-id tr)
        )
    )
    (defun URC_NFTraitKeysList:[string] (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : []}
            {"trait-keys" := tk}
            tk)
    )
    (defun UR_SCR|Score:object{AcquisitionSchemasV12.SCR|Schema} (score-id:string)
        (read SCR|T|Score score-id)
    )
    (defun UR_SCR|ScoreOwnerKonto:string (score-id:string)
        (at "owner-konto" (read SCR|T|Score score-id ["owner-konto"]))
    )
    (defun UR_SCR|ScoreCanUpgrade:bool (score-id:string)
        (at "can-upgrade" (read SCR|T|Score score-id ["can-upgrade"]))
    )
    (defun UR_SCR|ScoreCanChangeOwner:bool (score-id:string)
        (at "can-change-owner" (read SCR|T|Score score-id ["can-change-owner"]))
    )
    (defun UR_SCR|ScoreBoostClassLink:string (score-id:string)
        (at "boost-class-link" (read SCR|T|Score score-id ["boost-class-link"]))
    )
    (defun UR_SCR|ScoreBoostLink:string (score-id:string)
        (at "boost-link" (read SCR|T|Score score-id ["boost-link"]))
    )
    (defun UR_SCR|ScoreAqpoolLink:string (score-id:string)
        (at "aqpool-link" (read SCR|T|Score score-id ["aqpool-link"]))
    )
    (defun UR_SCR|ScoreFvtLink:string (score-id:string)
        (at "fvt-link" (read SCR|T|Score score-id ["fvt-link"]))
    )
    (defun UR_SCR|ScoreTriplet:bool (score-id:string)
        (at "triplet" (read SCR|T|Score score-id ["triplet"]))
    )
    (defun UR_SCR|ScoreTripletId:string (score-id:string)
        (at "triplet-id" (read SCR|T|Score score-id ["triplet-id"]))
    )
    (defun UR_SCR|ScoreDebBoost:bool (score-id:string)
        (at "deb-boost" (read SCR|T|Score score-id ["deb-boost"]))
    )
    (defun UR_SCR|ScoreDriftLocked:bool (score-id:string)
        (at "drift-locked" (read SCR|T|Score score-id ["drift-locked"]))
    )
    (defun UR_SCR|ScorePrecision:integer (score-id:string)
        (at "precision" (read SCR|T|Score score-id ["precision"]))
    )
    (defun UR_SCR|ScoreTotalBaseScore:decimal (score-id:string)
        (at "total-base-score" (read SCR|T|Score score-id ["total-base-score"]))
    )
    (defun UR_SCR|ScoreTotalBoostedScore:decimal (score-id:string)
        (at "total-boosted-score" (read SCR|T|Score score-id ["total-boosted-score"]))
    )
    (defun UR_SCR|ScoreTotalDebScore:decimal (score-id:string)
        (at "total-deb-score" (read SCR|T|Score score-id ["total-deb-score"]))
    )
    (defun UR_SCR|ScoreTotalBaseDebScore:decimal (score-id:string)
        (at "total-base-deb-score" (read SCR|T|Score score-id ["total-base-deb-score"]))
    )
    (defun UR_SCR|ScoreTotalBoostedDebScore:decimal (score-id:string)
        (at "total-boosted-deb-score" (read SCR|T|Score score-id ["total-boosted-deb-score"]))
    )
    (defun UR_SCR|ScoreNzsCount:integer (score-id:string)
        (at "nzs-count" (read SCR|T|Score score-id ["nzs-count"]))
    )
    (defun UR_SCR|ScoreVacateGeneration:integer (score-id:string)
        (at "vacate-generation" (read SCR|T|Score score-id ["vacate-generation"]))
    )
    (defun UR_SCR|ScoreClass:integer (score-id:string)
        (at "score-class" (read SCR|T|Score score-id ["score-class"]))
    )
    (defun UR_SCR|ScoreLpDenominator:string (score-id:string)
        (at "lp-denominator" (read SCR|T|Score score-id ["lp-denominator"]))
    )
    (defun UR_SCR|ScoreMxFrozen:decimal (score-id:string)
        (at "mx-frozen" (read SCR|T|Score score-id ["mx-frozen"]))
    )
    (defun UR_SCR|ScoreMxSleeping:decimal (score-id:string)
        (at "mx-sleeping" (read SCR|T|Score score-id ["mx-sleeping"]))
    )
    (defun UR_SCR|ScoreMxHibernated:decimal (score-id:string)
        (at "mx-hibernated" (read SCR|T|Score score-id ["mx-hibernated"]))
    )
    (defun UR_SCR|ScoreSftEquality:bool (score-id:string)
        (at "sft-equality" (read SCR|T|Score score-id ["sft-equality"]))
    )
    (defun UR_SCR|SingleShareWeight:bool (score-id:string)
        (let
            (
                (row:object (read SCR|T|Score score-id))
            )
            (if (contains "single-share-weight" row)
                (at "single-share-weight" row)
                true)
        )
    )
    (defun UR_SCR|ScoreNftScoreModel:integer (score-id:string)
        (at "nft-score-model" (read SCR|T|Score score-id ["nft-score-model"]))
    )
    (defun UR_SCR|ScoreScoreId:string (score-id:string)
        (at "score-id" (read SCR|T|Score score-id ["score-id"]))
    )
    (defun UCk_SleepStake:string (dpof-id:string nonce:integer)
        (concat [dpof-id BAR (int-to-str 10 nonce)])
    )
    (defun UR_SCR|SleepRemainingAtStake:decimal (dpof-id:string nonce:integer)
        (with-default-read SCR|T|SleepStake (UCk_SleepStake dpof-id nonce)
            {"remaining-at-stake" : 0.0} {"remaining-at-stake" := r} r)
    )
    (defun URC_SCR|SleepingLegWeight:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal]
         cap-months:integer from-ledger:bool)
        (let
            (
                (p:integer (UR_SCR|ScorePrecision score-id))
                (mx-ceiling:decimal
                    (if (= cap-months CT_HIBERNATE_MONTHS)
                        (UR_SCR|ScoreMxHibernated score-id)
                        (UR_SCR|ScoreMxSleeping score-id)))
            )
            (fold (+) 0.0
                (zip
                    (lambda (n:integer q:decimal)
                        (floor
                            (* q (UC_MxForRemaining
                                     mx-ceiling
                                     (if from-ledger
                                         (UR_SCR|SleepRemainingAtStake dpof-id n)
                                         (URC_SCR|LiveRemainingTerm dpof-id n))
                                     cap-months))
                            p))
                    nonces
                    nonce-amounts))
        )
    )
    (defun URC_SCR|LiveRemainingTerm:decimal (dpof-id:string nonce:integer)
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (meta:[object] (ref-DPOF::UR_NonceMetaData dpof-id nonce))
            )
            (if (= (length meta) 0)
                0.0
                (diff-time (at "release-date" (at 0 meta)) (at "block-time" (chain-data)))
            )
        )
    )
    (defun URC_SCR|SleepingLegHeldWeight:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] cap-months:integer)
        (URC_SCR|SleepingLegWeight score-id dpof-id nonces nonce-amounts cap-months true)
    )
    (defun URC_SCR|SleepingLegHeldMultiplier:decimal
        (score-id:string dpof-id:string nonce:integer cap-months:integer)
        (UC_MxForRemaining
            (if (= cap-months CT_HIBERNATE_MONTHS)
                (UR_SCR|ScoreMxHibernated score-id)
                (UR_SCR|ScoreMxSleeping score-id))
            (UR_SCR|SleepRemainingAtStake dpof-id nonce)
            cap-months)
    )
    (defun UR_U-SCR|UserScore:object{AcquisitionSchemasV12.SCR|UserSchema} (ouronet-account:string pool-id:string score-id:string)
        (let
            ((score-gen:integer
                (with-default-read SCR|T|Score score-id
                    {"vacate-generation" : 0} {"vacate-generation" := vg} vg)))
            (with-default-read SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id)
                (UDC_SCR|UserSchema 0.0 0.0 0.0 0.0 0.0 score-gen ouronet-account pool-id score-id)
                {"base-score"        := b
                ,"boosted-score"    := bb
                ,"deb-score"        := d
                ,"base-deb-score"   := bd
                ,"boosted-deb-score" := bbd
                ,"stamped-generation" := g
                ,"ouronet-account"  := oa
                ,"pool-id"          := pid
                ,"score-id"         := sid}
                (if (< g score-gen)
                    (UDC_SCR|UserSchema 0.0 0.0 0.0 0.0 0.0 score-gen oa pid sid)
                    (UDC_SCR|UserSchema b bb d bd bbd g oa pid sid)))
        )
    )
    (defun UR_U-SCR|UserScoreBaseScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "base-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBoostedScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "boosted-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBaseDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "base-deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBoostedDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        (at "boosted-deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreOuronetAccount:string (ouronet-account:string pool-id:string score-id:string)
        (at "ouronet-account" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScorePoolId:string (ouronet-account:string pool-id:string score-id:string)
        (at "pool-id" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreScoreId:string (ouronet-account:string pool-id:string score-id:string)
        (at "score-id" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun URH_SCR|PoolScoreIdsWithHolders:[string] (pool-id:string)
        (fold
            (lambda (acc:[string] row:object)
                (let
                    (
                        (sid:string (at "score-id" row))
                    )
                    (if (or (contains sid acc)
                            (= (UR_U-SCR|UserScoreBaseScore (at "ouronet-account" row) pool-id sid) 0.0))
                        acc
                        (+ acc [sid])
                    )
                )
            )
            []
            (select SCR|T|UserScore ["ouronet-account" "score-id"] (where "pool-id" (= pool-id)))
        )
    )
    (defun URH_SCR|ScoreHolderAccounts:[string] (pool-id:string score-id:string)
        (filter
            (lambda (account:string)
                (!= (UR_U-SCR|UserScoreBaseScore account pool-id score-id) 0.0)
            )
            (fold
                (lambda (acc:[string] row:object)
                    (let
                        (
                            (a:string (at "ouronet-account" row))
                        )
                        (if (contains a acc) acc (+ acc [a]))
                    )
                )
                []
                (select SCR|T|UserScore ["ouronet-account"]
                    (and?
                        (where "pool-id" (= pool-id))
                        (where "score-id" (= score-id))
                    )
                )
            )
        )
    )
    (defun UR_S-DEF|SFScore:object{AcquisitionSchemasV12.SCR|SF|Schema} (score-id:string dpsf-id:string nonce:integer)
        (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce))
    )
    (defun UR_S-DEF|SFScoreNonceScoreValue:decimal (score-id:string dpsf-id:string nonce:integer)
        (with-default-read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce)
            (UDC_SCR|SF|Schema 0.0 score-id dpsf-id nonce)
            {"nonce-score-value" := nonce-score-value}
            nonce-score-value
        )
    )
    (defun UR_S-DEF|SFScoreScoreId:string (score-id:string dpsf-id:string nonce:integer)
        (at "score-id" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["score-id"]))
    )
    (defun UR_S-DEF|SFScoreDpsfId:string (score-id:string dpsf-id:string nonce:integer)
        (at "dpsf-id" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["dpsf-id"]))
    )
    (defun UR_S-DEF|SFScoreNonce:integer (score-id:string dpsf-id:string nonce:integer)
        (at "nonce" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["nonce"]))
    )
    (defun UR_N-DEF|NFTraitScore:object{AcquisitionSchemasV12.SCR|NF|TraitSchema} (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (read SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitScoreValue:decimal (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "trait-score-value" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreScoreId:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "score-id" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreDpnfId:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "dpnf-id" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitKey:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "trait-key" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitValue:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        (at "trait-value" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFClassScore:object{AcquisitionSchemasV12.SCR|NF|ClassSchema} (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (read SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreTraitScoreValue:decimal (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "trait-score-value" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreScoreId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "score-id" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreDpnfId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "dpnf-id" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreNonceClass:integer (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        (at "dpnf-nonce-class" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_S-DEF-REV|SFDefRevision:object{AcquisitionSchemasV12.SCR|SF|DefRevision} (score-id:string dpsf-id:string)
        (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id))
    )
    (defun UR_S-DEF-REV|SFDefRevisionRevisionNonce:integer (score-id:string dpsf-id:string)
        (with-default-read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id)
            (UDC_SCR|SF|DefRevision 0 score-id dpsf-id)
            {"revision-nonce" := revision-nonce}
            revision-nonce
        )
    )
    (defun UR_S-DEF-REV|SFDefRevisionScoreId:string (score-id:string dpsf-id:string)
        (at "score-id" (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) ["score-id"]))
    )
    (defun UR_S-DEF-REV|SFDefRevisionDpsfId:string (score-id:string dpsf-id:string)
        (at "dpsf-id" (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) ["dpsf-id"]))
    )
    (defun UR_N-DEF-REV|NFDefRevision:object{AcquisitionSchemasV12.SCR|NF|DefRevision} (score-id:string dpnf-id:string)
        (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id))
    )
    (defun UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce:integer (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"global-revision-nonce" := global-revision-nonce}
            global-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce:integer (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"trait-revision-nonce" := trait-revision-nonce}
            trait-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionClassRevisionNonce:integer (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"class-revision-nonce" := class-revision-nonce}
            class-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionScoreId:string (score-id:string dpnf-id:string)
        (at "score-id" (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) ["score-id"]))
    )
    (defun UR_N-DEF-REV|NFDefRevisionDpnfId:string (score-id:string dpnf-id:string)
        (at "dpnf-id" (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) ["dpnf-id"]))
    )
    (defun UR_SCR|Triplet:object{AcquisitionSchemasV12.SCR|Triplet} (triplet-id:string)
        (read SCR|T|Triplet triplet-id)
    )
    (defun UR_SCR|TripletBronzeScoreId:string (triplet-id:string)
        (at "bronze-score-id" (read SCR|T|Triplet triplet-id ["bronze-score-id"]))
    )
    (defun UR_SCR|TripletSilverScoreId:string (triplet-id:string)
        (at "silver-score-id" (read SCR|T|Triplet triplet-id ["silver-score-id"]))
    )
    (defun UR_SCR|TripletGoldenScoreId:string (triplet-id:string)
        (at "golden-score-id" (read SCR|T|Triplet triplet-id ["golden-score-id"]))
    )
    (defun UR_SCR|TripletCategory:string (triplet-id:string)
        (at "triplet-category" (read SCR|T|Triplet triplet-id ["triplet-category"]))
    )
    (defun UR_SCR|TripletId:string (triplet-id:string)
        (at "triplet-id" (read SCR|T|Triplet triplet-id ["triplet-id"]))
    )
    (defun UR_SCR|TripletTrueTriplet:bool (triplet-id:string)
        (at "true-triplet" (read SCR|T|Triplet triplet-id ["true-triplet"]))
    )
    (defun URC_TripletExists:bool (triplet-id:string)
        (with-default-read SCR|T|Triplet triplet-id
            (UDC_SCR|Triplet BAR BAR BAR BAR BAR false)
            { "bronze-score-id" := bronze-score-id }
            (!= bronze-score-id BAR)
        )
    )
    (defun URC_ScoreExists:bool (score-id:string)
        (let
            (
                (trial (try false (read SCR|T|Score score-id)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    (defun URC_ScoreEntityExists:bool (score-entity-id:string)
        (or (URC_TripletExists score-entity-id) (URC_ScoreExists score-entity-id))
    )
    (defun URC_ScoreEntityType:integer (score-entity-id:string)
        (if (URC_TripletExists score-entity-id)
            CT_SCORE_MODEL_TRIPLET
            CT_SCORE_MODEL_SINGLE
        )
    )
    (defun URC_ScoreEntityAnchorId:string (score-entity-id:string)
        (if (URC_TripletExists score-entity-id)
            (UR_SCR|TripletSilverScoreId score-entity-id)
            score-entity-id
        )
    )
    (defun URC_ScoreEntityMemberIds:[string] (score-entity-id:string)
        (if (URC_TripletExists score-entity-id)
            [ (UR_SCR|TripletBronzeScoreId score-entity-id)
              (UR_SCR|TripletSilverScoreId score-entity-id)
              (UR_SCR|TripletGoldenScoreId score-entity-id) ]
            [score-entity-id]
        )
    )
    (defun URC_ScoreEntityFvtLinksAllBar:bool (score-entity-id:string)
        (fold (and) true
            (map (lambda (sid:string) (= (UR_SCR|ScoreFvtLink sid) BAR))
                 (URC_ScoreEntityMemberIds score-entity-id)))
    )
    (defun URC_ModelCollectableId:string (model-id:string)
        (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
            (at "collectable-id" (UR_SCR|ScoreEntityModel model-id))
            (at "collectable-id" (UR_SCR|ScoreEntityModel
                (at "bronze-model-id" (UR_SCR|ScoreEntityModel model-id))))
        )
    )
    (defun URC_ModelScoreClass:integer (model-id:string)
        (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
            (at "score-class" (UR_SCR|ScoreEntityModel model-id))
            (at "score-class" (UR_SCR|ScoreEntityModel
                (at "bronze-model-id" (UR_SCR|ScoreEntityModel model-id))))
        )
    )
    (defun URC_ModelMemberScoreIds:[string] (model-id:string agency-name:string)
        (let ((ref-U|DALOS:module{UtilityDalosV2} U|DALOS))
            (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
                [ (ref-U|DALOS::UDC_Makeid agency-name) ]
                [ (ref-U|DALOS::UDC_Makeid (concat [agency-name "Bronze"]))
                  (ref-U|DALOS::UDC_Makeid (concat [agency-name "Silver"]))
                  (ref-U|DALOS::UDC_Makeid (concat [agency-name "Golden"])) ]
            )
        )
    )
    (defun URC_ModelEntityId:string (model-id:string agency-name:string)
        (let ((ids:[string] (URC_ModelMemberScoreIds model-id agency-name)))
            (if (= (length ids) 1)
                (at 0 ids)
                (UC_ComputeTripletId (at 0 ids) (at 1 ids) (at 2 ids))
            )
        )
    )
    (defun URC_TripletCategoryForClass:string (score-class:integer)
        (cond
            ((= score-class 0) "LP")
            ((or (= score-class 1) (= score-class 2)) "VAULT_TF")
            ((or (= score-class 3) (= score-class 4)) "TREASURY_SF_NF")
            "INVALID"
        )
    )
    (defun URC_TripletCategoryMatchesFvtClass:bool (triplet-category:string fvt-class:integer)
        (or
            (and (= triplet-category "LP") (= fvt-class 0))
            (or
                (and (= triplet-category "VAULT_TF") (= fvt-class 1))
                (and (= triplet-category "TREASURY_SF_NF") (= fvt-class 2))
            )
        )
    )
    (defun URC_IsTrueTriplet:bool (id0:string id1:string id2:string)
        (let
            (
                (boost0:string (UR_SCR|ScoreBoostLink id0))
                (boost1:string (UR_SCR|ScoreBoostLink id1))
                (boost2:string (UR_SCR|ScoreBoostLink id2))
            )
            (or
                (and (= boost0 BAR) (and (= boost1 id0) (= boost2 id0)))
                (or
                    (and (= boost1 BAR) (and (= boost0 id1) (= boost2 id1)))
                    (and (= boost2 BAR) (and (= boost0 id2) (= boost1 id2)))
                )
            )
        )
    )
    (defun URCx_SfStakeDefinitionWeightedRawWeight:decimal
        (score-id:string dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (rev:integer (UR_S-DEF-REV|SFDefRevisionRevisionNonce score-id dpsf-id))
            )
            (if (= rev 0)
                0.0
                (fold
                    (lambda (acc:decimal idx:integer)
                        (let
                            (
                                (nonce:integer (at idx nonces))
                                (nonce-amount:integer (at idx nonce-amounts))
                            )
                            (+ acc
                                (*
                                    (dec nonce-amount)
                                    (*
                                        (UR_S-DEF|SFScoreNonceScoreValue score-id dpsf-id nonce)
                                        (if (< nonce 0) 0.001 1.0)
                                    )
                                )
                            )
                        )
                    )
                    0.0
                    (enumerate 0 (- (length nonces) 1))
                )
            )
        )
    )
    (defun URCx_DpnfModelZeroDpdcNativeRawWeight:decimal
        (dpnf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
                (l1:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                            (full-unit-score:decimal (ref-DPDC-S::URC_N|Score dpnf-id false n))
                            (unit-score:decimal (if (< full-unit-score 0.0) 0.0 full-unit-score))
                        )
                        (+ acc (* (dec q) unit-score))
                    )
                )
                0.0
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun URCx_DpnfModelOneScrDefinitionRawWeight:decimal
        (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (g:integer (UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce score-id dpnf-id))
            )
            (if (= g 0)
                0.0
                (let
                    (
                        (ref-DPDC:module{DpdcV4} DPDC)
                        (class-rev:integer (UR_N-DEF-REV|NFDefRevisionClassRevisionNonce score-id dpnf-id))
                        (trait-rev:integer (UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce score-id dpnf-id))
                        (trait-keys:[string]
                            (if (= trait-rev 0) [] (URC_NFTraitKeysList score-id dpnf-id))
                        )
                    )
                    (fold
                        (lambda (acc:decimal idx:integer)
                            (let
                                (
                                    (n:integer (at idx nonces))
                                    (q:integer (at idx nonce-amounts))
                                    (class-nonce:integer (if (< n 0) (abs n) n))
                                    (class-part:decimal
                                        (if (= class-rev 0)
                                            0.0
                                            (with-default-read SCR|T|NF|ClassScore
                                                (UCk_NFClassScore score-id dpnf-id
                                                    (ref-DPDC::UR_NonceClass dpnf-id false class-nonce))
                                                {"trait-score-value" : 0.0}
                                                {"trait-score-value" := csv}
                                                csv)
                                        )
                                    )
                                    (nonce-meta:object
                                        (ref-DPDC::UR_N|RawMetaData (ref-DPDC::UR_NonceData dpnf-id false n)))
                                    (trait-part:decimal
                                        (fold
                                            (lambda (tacc:decimal k:string)
                                                (if (contains k nonce-meta)
                                                    (+ tacc
                                                        (with-default-read SCR|T|NF|TraitScore
                                                            (UCk_NFTraitScore score-id dpnf-id k (at k nonce-meta))
                                                            {"trait-score-value" : 0.0}
                                                            {"trait-score-value" := tsv}
                                                            tsv))
                                                    tacc))
                                            0.0
                                            trait-keys)
                                    )
                                    (base-score:decimal (+ class-part trait-part))
                                    (unit-score:decimal
                                        (if (< n 0) (/ base-score 1000.0) base-score))
                                )
                                (+ acc (* (dec q) unit-score))
                            )
                        )
                        0.0
                        (enumerate 0 (- (length nonces) 1))
                    )
                )
            )
        )
    )
    (defun URC_LpAmountToLpDenominatorEquivalent:decimal
        (lp-id:string lp-amount:decimal lp-denominator:string)
        (if (= lp-amount 0.0)
            0.0
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                    (native-lp:string (URC_StakeLpTokenToNativeLpDptf lp-id))
                    (swpair:string (ref-SWP::UR_GetLpSwpair native-lp))
                    (denom-pos:integer (ref-SWP::URv_PoolTokenPosition swpair lp-denominator))
                    (break-amounts:[decimal] (ref-SWPL::URC_LpBreakAmounts swpair lp-amount))
                )
                (at denom-pos break-amounts)
            )
        )
    )
    (defun URC_StakeLpTokenToNativeLpDptf:string (lp-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (p2:string (take 2 lp-id))
            )
            (if (= p2 "F|")
                (ref-DPTF::UR_Frozen lp-id)
                (if (= p2 "Z|")
                    (ref-DPOF::UR_Sleeping lp-id)
                    lp-id
                )
            )
        )
    )
    (defun URC_SignedBaseDeltaForDptfLpStake:decimal
        (score-id:string lp-id:string lp-amount:decimal native-or-frozen:bool direction:bool)
        (let
            (
                (mxlp:decimal (if native-or-frozen 1.0 (UR_SCR|ScoreMxFrozen score-id)))
                (raw-weight:decimal (* lp-amount mxlp))
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForOrtoLpStake:decimal
        (score-id:string lp-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (* (URC_SCR|SleepingLegWeight
               score-id lp-id nonces nonce-amounts CT_SLEEP_MONTHS (not direction))
           (if direction 1.0 -1.0))
    )
    (defun URC_SignedBaseDeltaForDptfStake:decimal
        (score-id:string dptf-id:string dptf-amount:decimal native-or-frozen:bool direction:bool)
        (let
            (
                (mx:decimal (if native-or-frozen 1.0 (UR_SCR|ScoreMxFrozen score-id)))
                (raw-weight:decimal (* dptf-amount mx))
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForDpofStake:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        (let
            (
                (sum-amounts:decimal
                    (fold
                        (lambda (acc:decimal q:decimal) (+ acc q))
                        0.0
                        nonce-amounts
                    )
                )
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor sum-amounts p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForSpecialDpofStake:decimal
        (
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            sleeping-or-hibernating:bool
            direction:bool
        )
        (let
            (
                (cap-months:integer
                    (if sleeping-or-hibernating CT_SLEEP_MONTHS CT_HIBERNATE_MONTHS)
                )
            )
            (*
                (URC_SCR|SleepingLegWeight
                    score-id dpof-id nonces nonce-amounts cap-months (not direction))
                (if direction 1.0 -1.0))
        )
    )
    (defun URCx_EquityShareRawWeight:decimal
        (single-share-unit:decimal dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        (let
            (
                (ref-EQUITY:module{EquityV7} EQUITY)
                (l:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                            (unit:decimal
                                (if (= n 1)
                                    single-share-unit
                                    (if (and (>= n 2) (<= n 8))
                                        (dec (ref-EQUITY::URC_SingleSharePerMillions dpsf-id (- n 1)))
                                        0.0
                                    )
                                )
                            )
                        )
                        (+ acc (* (dec q) unit))
                    )
                )
                0.0
                (enumerate 0 (- l 1))
            )
        )
    )
    (defun URC_SignedBaseDeltaForDpsfStake:decimal
        (score-id:string dpsf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let
            (
                (ref-EQUITY:module{EquityV7} EQUITY)
                (sft-equality:bool (UR_SCR|ScoreSftEquality score-id))
                (raw-weight:decimal
                    (if (ref-EQUITY::URC_IzEquitySemiFungible dpsf-id)
                        (URCx_EquityShareRawWeight
                            (if (UR_SCR|SingleShareWeight score-id) 1.0 0.0)
                            dpsf-id nonces nonce-amounts)
                        (if sft-equality
                            (UCx_StakeEqualNativeUnitRawWeight nonces nonce-amounts)
                            (URCx_SfStakeDefinitionWeightedRawWeight score-id dpsf-id nonces nonce-amounts)
                        )
                    )
                )
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForDpnfStake:decimal
        (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        (let
            (
                (model:integer (UR_SCR|ScoreNftScoreModel score-id))
                (raw-weight:decimal
                    (if (= model -1)
                        (UCx_StakeEqualNativeUnitRawWeight nonces nonce-amounts)
                        (if (= model 0)
                            (URCx_DpnfModelZeroDpdcNativeRawWeight dpnf-id nonces nonce-amounts)
                            (URCx_DpnfModelOneScrDefinitionRawWeight score-id dpnf-id nonces nonce-amounts)
                        )
                    )
                )
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_HubsFirstScoreIds:[string] (score-ids:[string])
        (+ (filter (lambda (sid:string) (=  (UR_SCR|ScoreBoostLink sid) BAR)) score-ids)
           (filter (lambda (sid:string) (!= (UR_SCR|ScoreBoostLink sid) BAR)) score-ids))
    )
    (defun URC_SingularUserScoreDeltaFromSignedUserBase:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta}
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (scr:object{AcquisitionSchemasV12.SCR|Schema} (UR_SCR|Score score-id))
                (p:integer (at "precision" scr))
                (bcl:string (at "boost-class-link" scr))
                (bl:string (at "boost-link" scr))
                (db-boost:bool (at "deb-boost" scr))
                (old-u:object{AcquisitionSchemasV12.SCR|UserSchema} (UR_U-SCR|UserScore ouronet-account pool-id score-id))
                (ob:decimal (at "base-score" old-u))
                (obb:decimal (at "boosted-score" old-u))
                (od:decimal (at "deb-score" old-u))
                (od-bd:decimal (at "base-deb-score" old-u))
                (od-bbd:decimal (at "boosted-deb-score" old-u))
                (local-base-raw:decimal (floor (+ ob signed-user-base-delta) p))
                (foreign-boost-base:bool 
                    (!= bl BAR)
                )
                (foreign-base-ref:decimal
                    (if foreign-boost-base
                        (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id bl)
                        0.0
                    )
                )
                (additive-satellite-row:bool (and foreign-boost-base (!= bcl BAR)))
                (new-user-base-score:decimal
                    (if additive-satellite-row
                        0.0
                        local-base-raw
                    )
                )
                (entity-id:string (URC_ScoreEntityIdOf score-id))
                (prom:decimal
                    (if (or (= bcl BAR)
                            (not (URC_BoostAllocated ouronet-account bcl entity-id)))
                        0.0
                        (ref-ANK::UR_UB|AggregatePromile ouronet-account bcl)
                    )
                )
                (base-for-boost:decimal
                    (if (= bl BAR)
                        local-base-raw
                        (if (= bcl BAR)
                            local-base-raw
                            foreign-base-ref
                        )
                    )
                )
                (boost-part:decimal
                    (if (= bcl BAR)
                        0.0
                        (floor (* base-for-boost (/ prom 1000.0)) p)
                    )
                )
                (normal-pre-deb:decimal (+ new-user-base-score boost-part))
                (normal-deb:decimal
                    (if (and db-boost (URC_DebAllocated ouronet-account entity-id))
                        (floor (* normal-pre-deb (ref-DALOS::UR_Elite-DEB ouronet-account)) p)
                        normal-pre-deb
                    )
                )
                (new-user-boosted-score:decimal boost-part)
                (new-user-deb-score:decimal normal-deb)
                (was-nz:bool
                    (fold (or) false [(> ob 0.0) (> obb 0.0) (> od 0.0)])
                )
                (is-nz:bool
                    (fold (or) false
                        [
                            (> new-user-base-score 0.0)
                            (> new-user-boosted-score 0.0)
                            (> new-user-deb-score 0.0)
                        ]
                    )
                )
                (nz-delta:integer
                    (if (and was-nz (not is-nz))
                        -1
                        (if (and (not was-nz) is-nz)
                            1
                            0
                        )
                    )
                )
                (delta-global-base-score:decimal (- new-user-base-score ob))
                (delta-global-boosted-score:decimal (- new-user-boosted-score obb))
                (delta-global-deb-score:decimal (- new-user-deb-score od))
                (new-user-base-deb-score:decimal
                    (if db-boost
                        (floor (* new-user-base-score (ref-DALOS::UR_Elite-DEB ouronet-account)) p)
                        new-user-base-score))
                (new-user-boosted-deb-score:decimal (- new-user-deb-score new-user-base-deb-score))
                (delta-global-base-deb-score:decimal (- new-user-base-deb-score od-bd))
                (delta-global-boosted-deb-score:decimal (- new-user-boosted-deb-score od-bbd))
            )
            (UDC_SCR|SingularUserScoreDelta
                new-user-base-score
                new-user-boosted-score
                new-user-deb-score
                new-user-base-deb-score
                new-user-boosted-deb-score
                nz-delta
                delta-global-base-score
                delta-global-boosted-score
                delta-global-deb-score
                delta-global-base-deb-score
                delta-global-boosted-deb-score
            )
        )
    )
    (defun URC_U-SCR|UserScoreDebStale:bool (ouronet-account:string pool-id:string score-id:string)
        (if (and (not (UR_SCR|ScoreDebBoost score-id))
                 (= (UR_SCR|ScoreBoostClassLink score-id) BAR))
            false
            (!= (at "deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
                (at "new-user-deb-score"
                    (URC_SingularUserScoreDeltaFromSignedUserBase ouronet-account pool-id score-id 0.0)))
        )
    )
    (defun URC_StakeScoreDeltaIgnisUnit:decimal (score-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (highest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (c:integer (UR_SCR|ScoreClass score-id))
                (bcc:string (UR_SCR|ScoreBoostClassLink score-id))
                (bl:string (UR_SCR|ScoreBoostLink score-id))
                (deb:bool (UR_SCR|ScoreDebBoost score-id))
            )
            (fold (+) 0.0
                [
                    highest
                    (if deb highest 0.0)
                    (if (!= bcc BAR) highest 0.0)
                    (if (!= bl BAR) highest 0.0)
                    (if (= c 0) (* 2.0 highest) 0.0)
                ]
            )
        )
    )
    (defun URC_StakeScoreDeltaIgnisCumulator:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (ref-IGNIS::UDC_ConstructOutputCumulator
                (URC_StakeScoreDeltaIgnisUnit score-id)
                AQP|SC_NAME
                trigger
                [score-id]
            )
        )
    )
    (defun URC_OrtoDpofIsSpecialLeg:bool (dpof-id:string)
        (contains (take 2 dpof-id) ["Z|" "H|"])
    )
    (defun URC_OrtoDpofUsesSleepingMultiplier:bool (dpof-id:string)
        (not (= (take 2 dpof-id) "H|"))
    )
    (defun URC_ScoreEntityModelExists:bool (model-id:string)
        (with-default-read SCR|T|ScoreEntityModel model-id {"model-id" : BAR} {"model-id" := m} (!= m BAR))
    )
    (defun UR_SCR|ScoreEntityModel:object{AcquisitionSchemasV12.SCR|ScoreEntityModel} (model-id:string)
        (read SCR|T|ScoreEntityModel model-id)
    )
    (defun UR_SCR|ModelEntityType:integer (model-id:string)
        (at "entity-type" (read SCR|T|ScoreEntityModel model-id ["entity-type"]))
    )
    (defun URH_SCR|AllScoreIds:[string] ()
        (keys SCR|T|Score)
    )
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV12.SCR|SF|Schema}]
        (score-id:string dpsf-id:string)
        (sort ["nonce"]
            (select SCR|T|SF|Score
                (and?
                    (where "score-id" (= score-id))
                    (where "dpsf-id" (= dpsf-id))
                )
            )
        )
    )
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|TraitSchema}]
        (score-id:string dpnf-id:string)
        (sort ["trait-key" "trait-value"]
            (select SCR|T|NF|TraitScore
                (and?
                    (where "score-id" (= score-id))
                    (where "dpnf-id" (= dpnf-id))
                )
            )
        )
    )
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|ClassSchema}]
        (score-id:string dpnf-id:string)
        (sort ["dpnf-nonce-class"]
            (select SCR|T|NF|ClassScore
                (and?
                    (where "score-id" (= score-id))
                    (where "dpnf-id" (= dpnf-id))
                )
            )
        )
    )
    (defun URH_SCR|ScoreDefinedSemiFungibles:[string] (score-id:string)
        (map (at "dpsf-id")
            (select SCR|T|SF|DefRevision ["dpsf-id"]
                (where "score-id" (= score-id))
            )
        )
    )
    (defun URH_SCR|ScoreDefinedNonFungibles:[string] (score-id:string)
        (map (at "dpnf-id")
            (select SCR|T|NF|DefRevision ["dpnf-id"]
                (where "score-id" (= score-id))
            )
        )
    )
    (defun URCi_IssueScore:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_IssueTrueFungibleScore" "issue-score")
                owner-konto (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueScoreStoa:decimal ()
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UC_StoaPrice "issue-score")
        ))
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_RotateScoreOwnership" "auth")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_ControlScore" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CreateScoreBoostClassLink" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CreateScoreBoostLink" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_SetSingleShareWeight" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_EnableDebBoost" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_LockScoreDrift" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_SetDebSlot:object{IgnisCollectorV4.OutputCumulator}
        (ouronet-account:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_SetDebSlot" "small")
                ouronet-account (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_SetBoostSlot:object{IgnisCollectorV4.OutputCumulator}
        (ouronet-account:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_SetBoostSlot" "small")
                ouronet-account (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (silver-score-id:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_IssueTriplet" "issue-triplet")
                (UR_SCR|ScoreOwnerKonto silver-score-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string nonces:[integer])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV4} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length nonces)) (r::UC_IgnisLeg "tier-big")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string trait-keys:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV4} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length trait-keys)) (r::UC_IgnisLeg "tier-biggest")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string dpnf-nonce-classes:[integer])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV4} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length dpnf-nonce-classes)) (r::UC_IgnisLeg "tier-biggest")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice op-key "issue-score-model")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_CombineTripletModel:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CombineTripletScoreModel" "combine-triplet")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun UEV_LpStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string lp-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-SWP:module{SwapperV5} SWP)
                (native-lp:string (URC_StakeLpTokenToNativeLpDptf lp-id))
                (lp-denom:string (UR_SCR|ScoreLpDenominator score-id))
                (swpair:string (ref-SWP::UR_GetLpSwpair native-lp))
                (pool-tokens:[string] (ref-SWP::UR_PoolTokens swpair))
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 0)
                        (contains lp-denom pool-tokens)
                    ]
                )
                "LP stake score context: pool-id, score-class, or LP pair vs lp-denominator mismatch"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DptfStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 1)
                    ]
                )
                "DPTF stake score context: pool-id must match aqpool-link and score-class must be 1 (true fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpofStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 2)
                    ]
                )
                "DPOF stake score context: pool-id must match aqpool-link and score-class must be 2 (orto fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpofSpecialStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (sc:integer (UR_SCR|ScoreClass score-id))
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (or (= sc 1) (= sc 2))
                    ]
                )
                "special DPOF stake score context: pool-id must match aqpool-link and score-class must be 1 or 2"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpsfStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 3)
                    ]
                )
                "DPSF stake score context: pool-id must match aqpool-link and score-class must be 3 (semi-fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_DpnfStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string)
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
                        (= (UR_SCR|ScoreClass score-id) 4)
                    ]
                )
                "DPNF stake score context: pool-id must match aqpool-link and score-class must be 4 (non-fungible score)"
            )
            (ref-DALOS::UEV_EnforceAccountExists ouronet-account)
            (ref-DALOS::UEV_EnforceAccountType ouronet-account false)
        )
    )
    (defun UEV_NonFungibleScoreDefinition
        (
            score-id:string
            dpnf-id:string
            trait-score-values:[decimal]
            trait-keys:[string]
            trait-values:[string]
            dpnf-nonce-classes:[integer]
        )
        (let
            (
                (precision:integer (UR_SCR|ScorePrecision score-id))
                (trait-mode:bool (UEV_IzNonFungibleScoreDefinitionTraitBranch trait-keys dpnf-nonce-classes))
            )
            (if trait-mode
                (UEV_NonFungibleScoreDefinitionTrait dpnf-id precision trait-keys trait-values trait-score-values)
                (UEV_NonFungibleScoreDefinitionSet dpnf-id precision dpnf-nonce-classes trait-score-values)
            )
        )
    )
    (defun UEV_IzNonFungibleScoreDefinitionTraitBranch:bool
        (trait-keys:[string] dpnf-nonce-classes:[integer])
        (let
            (
                (l1:integer (length trait-keys))
                (l2:integer (length dpnf-nonce-classes))
            )
            (enforce
                (fold (or) false
                    [
                        (and (> l1 0) (= l2 0))
                        (and (= l1 0) (> l2 0))
                    ]
                )
                "NF score definition requires exactly one branch: non-empty trait-keys (trait) or non-empty dpnf-nonce-classes (set)"
            )
            (> l1 0)
        )
    )
    (defun UEV_NonFungibleScoreDefinitionTrait
        (dpnf-id:string precision:integer trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length trait-keys))
                (l2:integer (length trait-values))
                (l3:integer (length trait-score-values))
                (meta-data:object
                    (ref-DPDC::UR_N|RawMetaData
                        (ref-DPDC::UR_NativeNonceData dpnf-id false 1)
                    )
                )
            )
            (enforce
                (fold (and) true
                    [
                        (> l1 0)
                        (= l1 l2)
                        (= l1 l3)
                    ]
                )
                "Invalid trait definition inputs: trait key/value/score lists must be non-empty and aligned"
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (trait-key:string (at idx trait-keys))
                            (trait-value:string (at idx trait-values))
                            (trait-score-value:decimal (at idx trait-score-values))
                            (l4:integer (length trait-value))
                            (iz-key-present:bool (contains trait-key meta-data))
                        )
                        (enforce
                            (fold (and) true
                                [
                                    iz-key-present
                                    (>= l4 2)
                                    (<= l4 256)
                                    (= (floor trait-score-value precision) trait-score-value)
                                    (>= trait-score-value 0.0)   
                                ]
                            )
                            (format
                                "Invalid DPNF trait definition (key={}, value={}, score={}, precision={})"
                                [trait-key trait-value trait-score-value precision]
                            )
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun UEV_SemiFungibleScoreDefinition
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-EQUITY:module{EquityV7} EQUITY)
                (l1:integer (length nonces))
                (l2:integer (length nonce-score-values))
            )
            (enforce
                (not (ref-EQUITY::URC_IzEquitySemiFungible dpsf-id))
                "Equity (shareholder) collections are weighted by live share value and take no score definitions"
            )
            (enforce
                (fold (and) true
                    [
                        (= (UR_SCR|ScoreScoreId score-id) score-id)
                        (not (UR_SCR|ScoreSftEquality score-id))
                        (> l1 0)
                        (= l1 l2)
                        (<= (if (> l1 0) (ref-U|INT::UEV_MaxInteger nonces) 0)
                            (ref-DPDC::UR_NoncesUsed dpsf-id true))
                    ]
                )
                "Invalid score/dpsf inputs: score must exist, sft-equality false, nonce/value lists aligned, and max nonce <= DPDC nonces-used"
            )
        )
    )
    (defun UEV_NonFungibleScoreDefinitionSet
        (dpnf-id:string precision:integer dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (l1:integer (length dpnf-nonce-classes))
                (l2:integer (length class-score-values))
                (classes-used:integer (ref-DPDC::UR_SetClassesUsed dpnf-id false))
            )
            (enforce
                (fold (and) true
                    [
                        (> l1 0)
                        (= l1 l2)
                    ]
                )
                "Invalid set NF score definition inputs: nonce-class and score value lists must be non-empty and aligned"
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nc:integer (at idx dpnf-nonce-classes))
                            (v:decimal (at idx class-score-values))
                        )
                        (enforce
                            (fold (and) true
                                [
                                    (>= nc 0)
                                    (<= nc classes-used)
                                    (= (floor v precision) v)
                                    (>= v 0.0)   
                                ]
                            )
                            (format
                                "Invalid DPNF set score definition (nonce-class={}, value={}, precision={})"
                                [nc v precision]
                            )
                        )
                    )
                )
                (enumerate 0 (- l1 1))
            )
        )
    )
    (defun WW_DebAllocation:string
        (ouronet-account:string row:object{AcquisitionSchemasV12.SCR|DebAllocation})
        (require-capability (SECURE))
        (write SCR|T|DebAllocation ouronet-account row)
    )
    (defun WW_BoostAllocation:string
        (ouronet-account:string boost-class-id:string
         row:object{AcquisitionSchemasV12.SCR|BoostAllocation})
        (require-capability (SECURE))
        (write SCR|T|BoostAllocation (UCk_BoostAllocation ouronet-account boost-class-id) row)
    )
    (defun WI_Score:string
        (score-id:string row:object{AcquisitionSchemasV12.SCR|Schema})
        (require-capability (SECURE))
        (insert SCR|T|Score score-id row)
    )
    (defun WU_Score|OwnerKonto:string
        (score-id:string owner-konto:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"owner-konto": owner-konto})
    )
    (defun WU2_Score|Control:string
        (score-id:string can-upgrade:bool can-change-owner:bool)
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    (defun WU_Score|DebBoost:string
        (score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"deb-boost": true})
    )
    (defun WU_Score|SingleShareWeight:string
        (score-id:string flag:bool)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"single-share-weight": flag})
    )
    (defun WU_Score|DriftLocked:string
        (score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"drift-locked": true})
    )
    (defun WU_Score|SleepStake:string (dpof-id:string nonce:integer remaining-at-stake:decimal)
        (require-capability (SECURE))
        (write SCR|T|SleepStake (UCk_SleepStake dpof-id nonce)
            {"remaining-at-stake" : remaining-at-stake})
    )
    (defun XI_SleepStakeRecord:string (dpof-id:string nonces:[integer] direction:bool)
        (if direction
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    (now:time (at "block-time" (chain-data)))
                )
                (do
                    (map
                        (lambda (n:integer)
                            (let
                                (
                                    (meta:[object] (ref-DPOF::UR_NonceMetaData dpof-id n))
                                )
                                (WU_Score|SleepStake dpof-id n
                                    (if (= (length meta) 0)
                                        0.0
                                        (diff-time (at "release-date" (at 0 meta)) now)))
                            )
                        )
                        nonces)
                    "sleep-stake times recorded"
                )
            )
            "unstake: nothing to record"
        )
    )
    (defun WU_Score|Multipliers:string
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"mx-frozen"      : mx-frozen
            ,"mx-sleeping"    : mx-sleeping
            ,"mx-hibernated"  : mx-hibernated})
    )
    (defun WU_Score|BoostClassLink:string
        (score-id:string boost-class-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"boost-class-link": boost-class-id})
    )
    (defun WU_Score|BoostLink:string
        (score-id:string boost-score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"boost-link": boost-score-id})
    )
    (defun WU_Score|AqpoolLink:string
        (score-id:string pool-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"aqpool-link": pool-id})
    )
    (defun WU_Score|FvtLink:string
        (score-id:string fvt-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"fvt-link": fvt-id})
    )
    (defun WU2_Score|TripletMembership:string
        (score-id:string triplet-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"triplet": true, "triplet-id": triplet-id})
    )
    (defun WU3_Score|VaultTotals:string
        (score-id:string scr:object{AcquisitionSchemasV12.SCR|Schema} d:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta})
        (require-capability (SECURE))
        (let
            (
                (p:integer (at "precision" scr))
                (fresh:object{AcquisitionSchemasV12.SCR|Schema} (UR_SCR|Score score-id))
                (old-tb:decimal (at "total-base-score" fresh))
                (old-tbst:decimal (at "total-boosted-score" fresh))
                (old-td:decimal (at "total-deb-score" fresh))
                (old-tbd:decimal (at "total-base-deb-score" fresh))
                (old-tbbd:decimal (at "total-boosted-deb-score" fresh))
            )
            (update SCR|T|Score score-id
                {"total-base-score"         : (floor (+ old-tb (at "delta-global-base-score" d)) p)
                ,"total-boosted-score"      : (floor (+ old-tbst (at "delta-global-boosted-score" d)) p)
                ,"total-deb-score"          : (floor (+ old-td (at "delta-global-deb-score" d)) p)
                ,"total-base-deb-score"     : (floor (+ old-tbd (at "delta-global-base-deb-score" d)) p)
                ,"total-boosted-deb-score"  : (floor (+ old-tbbd (at "delta-global-boosted-deb-score" d)) p)}
            )
        )
    )
    (defun WU_Score|NzsCount:string
        (score-id:string scr:object{AcquisitionSchemasV12.SCR|Schema} d:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta})
        (require-capability (SECURE))
        (let
            (
                (old-nzs:integer (at "nzs-count" scr))
                (new-nzs:integer (+ old-nzs (at "nz-delta" d)))
            )
            (update SCR|T|Score score-id {"nzs-count": new-nzs})
        )
    )
    (defun WU_Score|Nuke:string
        (score-id:string)
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"total-base-score"         : 0.0
            ,"total-boosted-score"      : 0.0
            ,"total-deb-score"          : 0.0
            ,"total-base-deb-score"     : 0.0
            ,"total-boosted-deb-score"  : 0.0
            ,"nzs-count"                : 0
            ,"vacate-generation"        : (+ (at "vacate-generation" (read SCR|T|Score score-id ["vacate-generation"])) 1)})
    )
    (defun WW_UserScore:string
        (ouronet-account:string pool-id:string score-id:string row:object{AcquisitionSchemasV12.SCR|UserSchema})
        (require-capability (SECURE))
        (write SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id) row)
    )
    (defun WW_SFScore:string
        (score-id:string dpsf-id:string nonce:integer row:object{AcquisitionSchemasV12.SCR|SF|Schema})
        (require-capability (SECURE))
        (write SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) row)
    )
    (defun WW_NFTraitScore:string
        (score-id:string dpnf-id:string trait-key:string trait-value:string row:object{AcquisitionSchemasV12.SCR|NF|TraitSchema})
        (require-capability (SECURE))
        (write SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value) row)
    )
    (defun WW_NFClassScore:string
        (score-id:string dpnf-id:string dpnf-nonce-class:integer row:object{AcquisitionSchemasV12.SCR|NF|ClassSchema})
        (require-capability (SECURE))
        (write SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class) row)
    )
    (defun WW_SFDefRevision:string
        (score-id:string dpsf-id:string row:object{AcquisitionSchemasV12.SCR|SF|DefRevision})
        (require-capability (SECURE))
        (write SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) row)
    )
    (defun WW_NFDefRevision:string
        (score-id:string dpnf-id:string row:object{AcquisitionSchemasV12.SCR|NF|DefRevision})
        (require-capability (SECURE))
        (write SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) row)
    )
    (defun WW_NFTraitKeys:string
        (score-id:string dpnf-id:string trait-keys:[string])
        (require-capability (SECURE))
        (write SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : trait-keys, "score-id" : score-id, "dpnf-id" : dpnf-id})
    )
    (defun WI_Triplet:string
        (triplet-id:string row:object{AcquisitionSchemasV12.SCR|Triplet})
        (require-capability (SECURE))
        (insert SCR|T|Triplet triplet-id row)
    )
    (defun WI_ScoreEntityModel:string (model-id:string row:object{AcquisitionSchemasV12.SCR|ScoreEntityModel})
        (require-capability (SECURE))
        (insert SCR|T|ScoreEntityModel model-id row)
    )
    (defun XI_SetDebSlot:string (ouronet-account:string position:integer score-entity-id:string)
        (require-capability (SECURE))
        (WW_DebAllocation ouronet-account
            (UC_ListToDebAllocation
                (UC_SlotListSet (URC_DebSlots ouronet-account) position score-entity-id)))
    )
    (defun XI_ReconcileDeb:string (ouronet-account:string)
        (require-capability (SECURE))
        (WW_DebAllocation ouronet-account
            (UC_ListToDebAllocation
                (UC_TruncateSlots (URC_DebSlots ouronet-account)
                                  (URC_DebSlotCapacityOf ouronet-account))))
    )
    (defun XI_AutoAllocateDeb:string (ouronet-account:string score-entity-id:string)
        (require-capability (SECURE))
        (if (URC_DebAllocated ouronet-account score-entity-id)
            "already allocated"
            (let
                (
                    (slots:[string] (URC_DebSlots ouronet-account))
                    (cap:integer (URC_DebSlotCapacityOf ouronet-account))
                )
                (let
                    (
                        (free:integer (UC_FirstFreeSlot slots cap))
                    )
                    (if (= free -1)
                        "no free slot -- entity is not deb-boosted"
                        (XI_SetDebSlot ouronet-account free score-entity-id)
                    )
                )
            )
        )
    )
    (defun XI_SetBoostSlot:string
        (ouronet-account:string boost-class-id:string position:integer score-entity-id:string)
        (require-capability (SECURE))
        (WW_BoostAllocation ouronet-account boost-class-id
            (UC_ListToBoostAllocation
                (UC_SlotListSet (URC_BoostSlots ouronet-account boost-class-id)
                                position score-entity-id)))
    )
    (defun XI_AutoAllocateBoost:string
        (ouronet-account:string boost-class-id:string score-entity-id:string)
        (require-capability (SECURE))
        (if (URC_BoostAllocated ouronet-account boost-class-id score-entity-id)
            "already allocated"
            (let
                (
                    (free:integer
                        (UC_FirstFreeSlot (URC_BoostSlots ouronet-account boost-class-id) 7))
                )
                (if (= free -1)
                    "no free slot -- entity is not boosted by this class"
                    (XI_SetBoostSlot ouronet-account boost-class-id free score-entity-id)
                )
            )
        )
    )
    (defun XE_ReconcileDeb:string (ouronet-account:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>ALLOCATE)
            (XI_ReconcileDeb ouronet-account)
        )
    )
    (defun XE_AutoAllocate:string
        (ouronet-account:string score-id:string boost-class-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>ALLOCATE)
            (let
                (
                    (entity:string (URC_ScoreEntityIdOf score-id))
                )
                (XI_AutoAllocateDeb ouronet-account entity)
                (if (= boost-class-id BAR)
                    "no boost class"
                    (XI_AutoAllocateBoost ouronet-account boost-class-id entity))
            )
        )
    )
    (defun XI_Issue:string
        (
            score-name:string
            owner-konto:string
            precision:integer
            score-class:integer
            lp-denominator:string
            mx-frozen:decimal
            mx-sleeping:decimal
            mx-hibernated:decimal
            sft-equality:bool
            nft-score-model:integer
        )
        (require-capability
            (SCR|XI>ISSUE-SCORE
                score-name owner-konto precision score-class
                lp-denominator mx-frozen mx-sleeping mx-hibernated nft-score-model
            )
        )
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
            )
            (WI_Score score-id
                (UDC_SCR|Schema
                    owner-konto true true
                    BAR BAR BAR BAR
                    false BAR
                    false false
                    precision
                    0.0 0.0 0.0 0.0 0.0 0 0
                    score-class lp-denominator mx-frozen mx-sleeping mx-hibernated
                    sft-equality nft-score-model
                    score-id
                )
            )
        )
    )
    (defun XI_RotateOwnership:string
        (score-id:string new-owner-konto:string)
        (WU_Score|OwnerKonto score-id new-owner-konto)
    )
    (defun XI_Control:string
        (score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (WU2_Score|Control score-id new-can-upgrade new-can-change-owner)
    )
    (defun XI_EnableDebBoost:string
        (score-id:string)
        (WU_Score|DebBoost score-id)
    )
    (defun XI_SetSingleShareWeight:string
        (score-id:string flag:bool)
        (WU_Score|SingleShareWeight score-id flag)
    )
    (defun XI_LockScoreDrift:string
        (score-id:string)
        (WU_Score|DriftLocked score-id)
    )
    (defun XI_IssueTriplet:string
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (require-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id))
        (let
            (
                (class:integer (UR_SCR|ScoreClass bronze-score-id))
                (cat:string (URC_TripletCategoryForClass class))
                (triplet-id:string (UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id))
                (is-true:bool (URC_IsTrueTriplet bronze-score-id silver-score-id golden-score-id))
            )
            (WI_Triplet triplet-id
                (UDC_SCR|Triplet bronze-score-id silver-score-id golden-score-id cat triplet-id is-true)
            )
            (WU2_Score|TripletMembership bronze-score-id triplet-id)
            (WU2_Score|TripletMembership silver-score-id triplet-id)
            (WU2_Score|TripletMembership golden-score-id triplet-id)
            triplet-id
        )
    )
    (defun XI_IssueSemiFungibleScoreDefinition:string
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (let
            (
                (revision-nonce:integer (UR_S-DEF-REV|SFDefRevisionRevisionNonce score-id dpsf-id))
            )
            (map
                (lambda
                    (idx:integer)
                    (let
                        (
                            (nonce:integer (at idx nonces))
                            (nonce-score-value:decimal (at idx nonce-score-values))
                        )
                        (WW_SFScore score-id dpsf-id nonce
                            (UDC_SCR|SF|Schema nonce-score-value score-id dpsf-id nonce)
                        )
                    )
                )
                (enumerate 0 (- (length nonces) 1))
            )
            (WW_SFDefRevision score-id dpsf-id
                (UDC_SCR|SF|DefRevision (+ revision-nonce 1) score-id dpsf-id)
            )
        )
    )
    (defun XI_IssueNonFungibleScoreDefinitionCore:string
        (
            score-id:string
            dpnf-id:string
            trait-mode:bool
            trait-keys:[string]
            trait-values:[string]
            trait-score-values:[decimal]
            dpnf-nonce-classes:[integer]
            set-score-values:[decimal]
        )
        (let
            (
                (g:integer (UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce score-id dpnf-id))
                (tr:integer (UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce score-id dpnf-id))
                (cl:integer (UR_N-DEF-REV|NFDefRevisionClassRevisionNonce score-id dpnf-id))
            )
            (if trait-mode
                (map
                    (lambda
                        (idx:integer)
                        (let
                            (
                                (trait-key:string (at idx trait-keys))
                                (trait-value:string (at idx trait-values))
                                (trait-score-value:decimal (at idx trait-score-values))
                            )
                            (WW_NFTraitScore score-id dpnf-id trait-key trait-value
                                (UDC_SCR|NF|TraitSchema trait-score-value score-id dpnf-id trait-key trait-value)
                            )
                        )
                    )
                    (enumerate 0 (- (length trait-keys) 1))
                )
                (map
                    (lambda
                        (idx:integer)
                        (let
                            (
                                (nc:integer (at idx dpnf-nonce-classes))
                                (trait-score-value:decimal (at idx set-score-values))
                            )
                            (WW_NFClassScore score-id dpnf-id nc
                                (UDC_SCR|NF|ClassSchema trait-score-value score-id dpnf-id nc)
                            )
                        )
                    )
                    (enumerate 0 (- (length dpnf-nonce-classes) 1))
                )
            )
            (if trait-mode
                (WW_NFTraitKeys score-id dpnf-id
                    (distinct (+ (URC_NFTraitKeysList score-id dpnf-id) trait-keys))
                )
                "class-mode: no trait-keys aggregate update"
            )
            (WW_NFDefRevision score-id dpnf-id
                (if trait-mode
                    (UDC_SCR|NF|DefRevision (+ g 1) (+ tr 1) cl score-id dpnf-id)
                    (UDC_SCR|NF|DefRevision (+ g 1) tr (+ cl 1) score-id dpnf-id)
                )
            )
        )
    )
    (defun XI_CreateBoostClassLink:string
        (score-id:string boost-class-id:string)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (old-class:string (UR_SCR|ScoreBoostClassLink score-id))
            )
            (if (!= old-class BAR)
                (ref-ANK::XE_UnbumpBoostClassScoreLinks old-class score-id)
                "no prior class link to release")
            (WU_Score|BoostClassLink score-id boost-class-id)
            (ref-ANK::XE_BumpBoostClassScoreLinks boost-class-id score-id)
        )
    )
    (defun XI_CreateBoostLink:string
        (score-id:string boost-score-id:string)
        (WU_Score|BoostLink score-id boost-score-id)
    )
    (defun XI_1|UpdateScoreDataForTrueFungibleLP:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            lp-id:string
            lp-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-LP-STAKE-DPTF-LP
                ouronet-account pool-id score-id lp-id lp-amount native-or-frozen direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDptfLpStake score-id lp-id lp-amount native-or-frozen direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForTrueFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dptf-id:string
            dptf-amount:decimal
            native-or-frozen:bool
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPTF
                ouronet-account pool-id score-id dptf-id dptf-amount native-or-frozen direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDptfStake score-id dptf-id dptf-amount native-or-frozen direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForOrtoFungibleLP:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-LP-STAKE-ORTO-LP
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts direction
            )
            (do
                (XI_SleepStakeRecord dpof-id nonces direction)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                    (URC_SignedBaseDeltaForOrtoLpStake
                        score-id dpof-id nonces nonce-amounts direction))
            )
        )
    )
    (defun XI_1|UpdateScoreDataForOrtoFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPOF
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDpofStake score-id dpof-id nonces nonce-amounts direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForSpecialOrtoFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            sleeping-or-hibernating:bool
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPOF-SPECIAL
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts sleeping-or-hibernating direction
            )
            (do
                (XI_SleepStakeRecord dpof-id nonces direction)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                    (URC_SignedBaseDeltaForSpecialDpofStake
                        score-id dpof-id nonces nonce-amounts sleeping-or-hibernating direction))
            )
        )
    )
    (defun XI_1|UpdateScoreDataForSemiFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpsf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPSF
                ouronet-account pool-id score-id dpsf-id nonces nonce-amounts direction
            )
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDpsfStake score-id dpsf-id nonces nonce-amounts direction)
            )
        )
    )
    (defun XI_1|UpdateScoreDataForNonFungible:string
        (
            ouronet-account:string
            pool-id:string
            score-id:string
            dpnf-id:string
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
        )
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPNF ouronet-account pool-id score-id dpnf-id nonces nonce-amounts direction)
            (XI_2|ApplySingularUserScoreDelta
                ouronet-account
                pool-id
                score-id
                (URC_SignedBaseDeltaForDpnfStake score-id dpnf-id nonces nonce-amounts direction)
            )
        )
    )
    (defun XI_2|ApplySingularUserScoreDelta:string
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        (if (= signed-user-base-delta 0.0)
            "refresh -- no auto-allocation"
            (let
                (
                    (entity:string (URC_ScoreEntityIdOf score-id))
                )
                (XI_AutoAllocateDeb ouronet-account entity)
                (if (= (UR_SCR|ScoreBoostClassLink score-id) BAR)
                    "no boost class"
                    (XI_AutoAllocateBoost ouronet-account (UR_SCR|ScoreBoostClassLink score-id)
                                          entity))))
        (let
            (
                (scr:object{AcquisitionSchemasV12.SCR|Schema} (UR_SCR|Score score-id))
                (d:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta}
                    (URC_SingularUserScoreDeltaFromSignedUserBase ouronet-account pool-id score-id signed-user-base-delta)
                )
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (WW_UserScore ouronet-account pool-id score-id
                (UDC_SCR|UserSchema
                    (at "new-user-base-score" d)
                    (at "new-user-boosted-score" d)
                    (at "new-user-deb-score" d)
                    (at "new-user-base-deb-score" d)
                    (at "new-user-boosted-deb-score" d)
                    (at "vacate-generation" scr)
                    ouronet-account
                    pool-id
                    score-id
                )
            )
            (WU3_Score|VaultTotals score-id scr d)
            (WU_Score|NzsCount score-id scr d)
            (if (ref-UVV::UR_UVV|IzScoreCritical score-id)
                (with-capability (P|AQP-SCORE|CALLER)
                    (ref-UVV::XB_UVV|Sync ouronet-account (at "new-user-deb-score" d)))
                ""
            )
        )
    )
    (defun XI_IssueOneFromModel:string (owner-konto:string single-model-id:string score-name:string)
        (require-capability (SECURE))
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (m:object{AcquisitionSchemasV12.SCR|ScoreEntityModel} (UR_SCR|ScoreEntityModel single-model-id))
            )
            (let
                (
                    (prec:integer (at "precision" m))
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                )
                (with-capability (SCR|XI>ISSUE-SCORE score-name owner-konto prec 3 BAR
                                     CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
                    (XI_Issue score-name owner-konto prec 3 BAR
                        CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT false -1))
                (XI_IssueSemiFungibleScoreDefinition score-id (at "collectable-id" m) (at "nonces" m) (at "nonce-score-values" m))
                (if (!= (at "boost-class-id" m) BAR)
                    (WU_Score|BoostClassLink score-id (at "boost-class-id" m))
                    true)
                score-id
            )
        )
    )
    (defun XE_ApplyTrueFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool employed-ids:[string] native-leg:bool)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (score-id:string)
                            (if (= (UR_SCR|ScoreClass score-id) 0)
                                (do
                                    (XI_1|UpdateScoreDataForTrueFungibleLP
                                        beneficiary-id pool-id score-id dptf-id amount native-leg direction
                                    )
                                    (URC_StakeScoreDeltaIgnisCumulator score-id)
                                )
                                (do
                                    (XI_1|UpdateScoreDataForTrueFungible
                                        beneficiary-id pool-id score-id dptf-id amount native-leg direction
                                    )
                                    (URC_StakeScoreDeltaIgnisCumulator score-id)
                                )
                            )
                        )
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    (defun XE_DrainBase:string
        (ouronet-account:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>DRAIN-BASE ouronet-account pool-id score-id)
            (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                (- 0.0 (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id score-id)))
        )
    )
    (defun XE_ApplyRawBaseDelta:string
        (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|XE>APPLY-RAW-BASE-DELTA ouronet-account pool-id score-id signed-base-delta)
            (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id signed-base-delta)
        )
    )
    (defun XE_SetScoreMultipliers:string
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>UPDATE-MULTIPLIERS score-id mx-frozen mx-sleeping mx-hibernated)
            (WU_Score|Multipliers score-id mx-frozen mx-sleeping mx-hibernated)
        )
    )
    (defun XE_RefreshUserScoreDeb:string
        (ouronet-account:string pool-id:string score-id:string)
        (P|UEV_IMC)
        (if (URC_U-SCR|UserScoreDebStale ouronet-account pool-id score-id)
            (with-capability (SCR|XE>REFRESH-USER-SCORE-DEB ouronet-account pool-id score-id)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id 0.0))
            "score deb already fresh — no refresh"
        )
    )
    (defun XE_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string
         mx-frozen:decimal mx-sleeping:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-LIQUIDITY-SCORE executor score-name precision lp-denominator
                mx-frozen mx-sleeping)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 0 lp-denominator mx-frozen mx-sleeping
                    CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun XE_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string boost-class-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>CREATE-BOOST-CLASS-LINK-SCORE score-id boost-class-id)
            (XI_CreateBoostClassLink score-id boost-class-id)
        )
        (URCi_CreateBoostClassLink score-id)
    )
    (defun XE_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string boost-score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>CREATE-BOOST-LINK-SCORE score-id boost-score-id)
            (XI_CreateBoostLink score-id boost-score-id)
        )
        (URCi_CreateBoostLink score-id)
    )
    (defun XE_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator}
        (executor:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>ENABLE-DEB-BOOST-SCORE score-id)
            (XI_EnableDebBoost score-id)
        )
        (URCi_EnableDebBoost score-id)
    )
    (defun XE_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id)
            (XI_IssueTriplet executor bronze-score-id silver-score-id golden-score-id)
        )
        (URCi_IssueTriplet silver-score-id
            [(UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)]
        )
    )
    (defun XE_NukeScoreForVacate:string
        (score-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>NUKE-SCORE-FOR-VACATE score-id)
            (WU_Score|Nuke score-id))
    )
    (defun XE_ApplyOrtoFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            dpof-id:string
            nonces:[integer]
            nonce-amounts:[decimal]
            direction:bool
            employed-ids:[string]
        )
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (sleeping-or-hibernating:bool (URC_OrtoDpofUsesSleepingMultiplier dpof-id))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (score-id:string)
                            (let
                                (
                                    (sc:integer (UR_SCR|ScoreClass score-id))
                                )
                                (if (= sc 0)
                                    (do
                                        (XI_1|UpdateScoreDataForOrtoFungibleLP
                                            beneficiary-id pool-id score-id dpof-id nonces nonce-amounts direction
                                        )
                                        (URC_StakeScoreDeltaIgnisCumulator score-id)
                                    )
                                    (if (URC_OrtoDpofIsSpecialLeg dpof-id)
                                        (do
                                            (XI_1|UpdateScoreDataForSpecialOrtoFungible
                                                beneficiary-id pool-id score-id dpof-id nonces nonce-amounts
                                                sleeping-or-hibernating direction
                                            )
                                            (URC_StakeScoreDeltaIgnisCumulator score-id)
                                        )
                                        (if (= sc 2)
                                            (do
                                                (XI_1|UpdateScoreDataForOrtoFungible
                                                    beneficiary-id pool-id score-id dpof-id nonces nonce-amounts direction
                                                )
                                                (URC_StakeScoreDeltaIgnisCumulator score-id)
                                            )
                                            (ref-IGNIS::UDC_ConstructOutputCumulator
                                                0.0 AQP|SC_NAME trigger [score-id "of-skip"]
                                            )
                                        )
                                    )
                                )
                            )
                        )
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    (defun XE_ApplyCollectableStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (
            pool-id:string
            beneficiary-id:string
            collectable-id:string
            son:bool
            nonces:[integer]
            nonce-amounts:[integer]
            direction:bool
            employed-ids:[string]
        )
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (target-class:integer (if son 3 4))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    (map
                        (lambda (score-id:string)
                            (if (= (UR_SCR|ScoreClass score-id) target-class)
                                (if son
                                    (do
                                        (XI_1|UpdateScoreDataForSemiFungible
                                            beneficiary-id pool-id score-id collectable-id nonces nonce-amounts direction
                                        )
                                        (URC_StakeScoreDeltaIgnisCumulator score-id)
                                    )
                                    (do
                                        (XI_1|UpdateScoreDataForNonFungible
                                            beneficiary-id pool-id score-id collectable-id nonces nonce-amounts direction
                                        )
                                        (URC_StakeScoreDeltaIgnisCumulator score-id)
                                    )
                                )
                                (ref-IGNIS::UDC_ConstructOutputCumulator
                                    0.0 AQP|SC_NAME trigger [score-id "collectable-skip"]
                                )
                            )
                        )
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    (defun XE_CreateAqpoolLink:string
        (score-id:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>CREATE-AQPOOL-LINK score-id pool-id)
            (WU_Score|AqpoolLink score-id pool-id)
        )
        pool-id
    )
    (defun XE_RevokeAqpoolLink:string
        (score-id:string pool-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>REVOKE-AQPOOL-LINK score-id pool-id)
            (WU_Score|AqpoolLink score-id BAR)
        )
    )
    (defun XE_CreateFvtLink:string
        (score-id:string fvt-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|XE>CREATE-FVT-LINK score-id fvt-id)
            (WU_Score|FvtLink score-id fvt-id)
        )
        fvt-id
    )
    (defun XE_CreateFvtLinksForEntity:string
        (score-entity-id:string fvt-id:string)
        (P|UEV_IMC)
        (map (lambda (sid:string) (XE_CreateFvtLink sid fvt-id))
             (URC_ScoreEntityMemberIds score-entity-id))
        fvt-id
    )
    (defun C_SetDebSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string position:integer score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>SET-DEB-SLOT executor position score-entity-id)
            (XI_SetDebSlot executor position score-entity-id)
        )
        (URCi_SetDebSlot executor [score-entity-id])
    )
    (defun C_SetBoostSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string boost-class-id:string position:integer
         score-entity-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>SET-BOOST-SLOT executor boost-class-id position score-entity-id)
            (XI_SetBoostSlot executor boost-class-id position score-entity-id)
        )
        (URCi_SetBoostSlot executor [boost-class-id score-entity-id])
    )
    (defun UEV_ScoreNotCritical (score-id:string)
        (let
            (
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (enforce (not (ref-UVV::UR_UVV|IzScoreCritical score-id))
                (format
                    "Score {} is CRITICAL -- it is linked to the Unity Vesta Vault and its definition is frozen. Eject it from the vault first."
                    [score-id]))
        )
    )
    (defun UEV_ScoreEntityExists (score-entity-id:string)
        (let
            (
                (iz-triplet:bool
                    (with-default-read SCR|T|Triplet score-entity-id
                        { "triplet-id" : BAR } { "triplet-id" := i } (!= i BAR)))
                (iz-score:bool
                    (with-default-read SCR|T|Score score-entity-id
                        { "owner-konto" : BAR } { "owner-konto" := o } (!= o BAR)))
            )
            (enforce (or iz-triplet iz-score)
                (format "Score Entity {} does not exist" [score-entity-id]))
        )
    )
    (defun UEV_ExecutorIzScoreOwner (executor:string score-id:string)
        (let
            (
                (owner:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            (enforce (= executor owner)
                (format "Executor {} is not Score {}'s owner; owner is {}" [executor score-id owner]))
        )
    )
    (defun C_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-LIQUIDITY-SCORE executor score-name precision lp-denominator mx-frozen mx-sleeping)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 0 lp-denominator mx-frozen mx-sleeping CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueTrueFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-frozen:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-TRUE-FUNGIBLE-SCORE executor score-name precision mx-frozen)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 1 BAR mx-frozen CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueOrtoFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-ORTO-FUNGIBLE-SCORE executor score-name precision mx-sleeping mx-hibernated)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 2 BAR (UC_MxFrozenFloor mx-sleeping) mx-sleeping mx-hibernated true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueSemiFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer sft-equality:bool)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SEMI-FUNGIBLE-SCORE executor score-name precision sft-equality)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 3 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT sft-equality -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_IssueNonFungibleScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer nft-score-model:integer)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-NON-FUNGIBLE-SCORE executor score-name precision nft-score-model)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 4 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT true nft-score-model)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ico:object{IgnisCollectorV4.OutputCumulator} (URCi_RotateOwnership score-id))
            )
            (with-capability (SCR|C>ROTATE-OWNERSHIP-SCORE score-id executee)
                (XI_RotateOwnership score-id executee)
            )
            ico
        )
    )
    (defun C_Control:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CONTROL-SCORE score-id new-can-upgrade new-can-change-owner)
            (XI_Control score-id new-can-upgrade new-can-change-owner)
        )
        (URCi_Control score-id)
    )
    (defun C_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string boost-class-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CREATE-BOOST-CLASS-LINK-SCORE score-id boost-class-id)
            (XI_CreateBoostClassLink score-id boost-class-id)
        )
        (URCi_CreateBoostClassLink score-id)
    )
    (defun C_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string boost-score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CREATE-BOOST-LINK-SCORE score-id boost-score-id)
            (XI_CreateBoostLink score-id boost-score-id)
        )
        (URCi_CreateBoostLink score-id)
    )
    (defun C_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>ENABLE-DEB-BOOST-SCORE score-id)
            (XI_EnableDebBoost score-id)
        )
        (URCi_EnableDebBoost score-id)
    )
    (defun C_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string flag:bool)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>SET-SINGLE-SHARE-WEIGHT score-id flag)
            (XI_SetSingleShareWeight score-id flag)
        )
        (URCi_SetSingleShareWeight score-id)
    )
    (defun C_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string)
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>LOCK-SCORE-DRIFT score-id)
            (XI_LockScoreDrift score-id)
        )
        (URCi_LockScoreDrift score-id)
    )
    (defun C_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id)
                (XI_IssueTriplet executor bronze-score-id silver-score-id golden-score-id)
            )
            (URCi_IssueTriplet silver-score-id
                [(UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)]
            )
        )
    )
    (defun C_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (big:decimal (ref-IGNIS::UC_IgnisLeg "tier-big"))
                (how-many:decimal (dec (length nonces)))
                (price:decimal (* how-many big))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-SF-SCORE-DEFINITION score-id dpsf-id nonces nonce-score-values)
                (XI_IssueSemiFungibleScoreDefinition score-id dpsf-id nonces nonce-score-values)
            )
            (URCi_IssueSemiFungibleScoreDefinition score-id nonces)
        )
    )
    (defun C_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string trait-keys:[string] trait-values:[string] trait-score-values:[decimal])
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (how-many:decimal (dec (length trait-keys)))
                (price:decimal (* how-many biggest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-NF-SCORE-DEFINITION score-id dpnf-id trait-keys trait-values trait-score-values)
                (XI_IssueNonFungibleScoreDefinitionCore
                    score-id dpnf-id true trait-keys trait-values trait-score-values [] []
                )
            )
            (URCi_IssueNonFungibleScoreDefinition score-id trait-keys)
        )
    )
    (defun C_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (biggest:decimal (ref-IGNIS::UC_IgnisLeg "tier-biggest"))
                (how-many:decimal (dec (length dpnf-nonce-classes)))
                (price:decimal (* how-many biggest))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (with-capability (SCR|C>ISSUE-NF-SET-SCORE-DEFINITION score-id dpnf-id dpnf-nonce-classes class-score-values)
                (XI_IssueNonFungibleScoreDefinitionCore
                    score-id dpnf-id false [] [] [] dpnf-nonce-classes class-score-values
                )
            )
            (URCi_IssueNonFungibleSetScoreDefinition score-id dpnf-nonce-classes)
        )
    )
    (defun C_IssueSingleScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string score-class:integer collectable-id:string precision:integer nonces:[integer] nonce-score-values:[decimal] boost-class-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SINGLE-SCORE-MODEL patron executor model-name score-class nonces nonce-score-values)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (model-id:string (ref-U|DALOS::UDC_Makeid model-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_ScoreEntityModel model-id
                    (UDC_SCR|ScoreEntityModel CT_SCORE_MODEL_SINGLE score-class collectable-id precision nonces nonce-score-values boost-class-id BAR BAR BAR model-id))
                (URCi_IssueScoreModel "AQP-SCR|C_IssueSingleScoreModel" patron [model-id])
            )
        )
    )
    (defun C_CombineTripletScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-name:string bronze-model-id:string silver-model-id:string golden-model-id:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>COMBINE-TRIPLET-SCORE-MODEL patron executor model-name bronze-model-id silver-model-id golden-model-id)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (model-id:string (ref-U|DALOS::UDC_Makeid model-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (WI_ScoreEntityModel model-id
                    (UDC_SCR|ScoreEntityModel CT_SCORE_MODEL_TRIPLET 0 BAR 0 [] [] BAR bronze-model-id silver-model-id golden-model-id model-id))
                (URCi_CombineTripletModel patron [model-id])
            )
        )
    )
    (defun C_IssueScoreFromModel:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string model-id:string agency-name:string)
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SCORE-FROM-MODEL patron executor model-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (let
                    (
                        (result-id:string
                            (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
                                (XI_IssueOneFromModel executor model-id agency-name)
                                (let
                                    (
                                        (m:object{AcquisitionSchemasV12.SCR|ScoreEntityModel} (UR_SCR|ScoreEntityModel model-id))
                                    )
                                    (let
                                        (
                                            (b:string (XI_IssueOneFromModel executor (at "bronze-model-id" m) (concat [agency-name "Bronze"])))
                                            (s:string (XI_IssueOneFromModel executor (at "silver-model-id" m) (concat [agency-name "Silver"])))
                                            (g:string (XI_IssueOneFromModel executor (at "golden-model-id" m) (concat [agency-name "Golden"])))
                                        )
                                        (with-capability (SCR|C>ISSUE-TRIPLET executor b s g)
                                            (XI_IssueTriplet executor b s g))
                                        (UC_ComputeTripletId b s g)
                                    )
                                )
                            )
                        )
                    )
                    (URCi_IssueScoreModel "AQP-SCR|C_IssueScoreFromModel" patron [result-id])
                )
            )
        )
    )
)


;; --- tables for 02_SCORE.pact (15 defined) ---
;; UPGRADE MODE: this module is assumed already deployed, so its
;; tables already exist and (create-table) would ABORT the whole
;; transaction. They are listed here, commented, for reference.
;; If any of these is NEW since the last deploy, uncomment JUST it.
;; (create-table P|T)
;; (create-table P|MT)
;; (create-table SCR|T|Score)
;; (create-table SCR|T|UserScore)
;; (create-table SCR|T|SleepStake)
;; (create-table SCR|T|SF|Score)
;; (create-table SCR|T|NF|TraitScore)
;; (create-table SCR|T|NF|ClassScore)
;; (create-table SCR|T|SF|DefRevision)
;; (create-table SCR|T|NF|DefRevision)
;; (create-table SCR|T|NF|TraitKeys)
;; (create-table SCR|T|Triplet)
;; (create-table SCR|T|ScoreEntityModel)
;; (create-table SCR|T|DebAllocation)
;; (create-table SCR|T|BoostAllocation)

