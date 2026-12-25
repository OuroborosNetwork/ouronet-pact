;; net: v1   ·   dev: v2   ;; AcquisitionScoresV4 -> V5 (2026-10-25): the drift-lock latch --
;; drift-locked field, UR_SCR|ScoreDriftLocked, C_LockScoreDrift, URCi_LockScoreDrift and
;; AA_MigrateDriftLocked. Carried by the V14 round, whose AQP-SCHEMAS bump redeploys the whole
;; AQP family anyway, so the cascade is paid once for both.
;; PRIOR: AcquisitionScoresV2 -> V2 (2026-10-06): five URH_ definition-inspection
;; readers added. The bump was affordable only because the canon sweep already redeploys all ten
;; modules that name the interface; on its own it would not have been worth the cascade.
(interface AcquisitionScoresV18
    @doc "Interface for the AQP scoring layer. Declares readers for score config/totals, \
        \ per-(account,pool,score) user weights, SF nonce weights, and NF trait/class \
        \ definitions with revision nonces; stake-weight URC_ deltas; XE_ hooks for \
        \ aqpool/fvt links and applying stake deltas; and \
        \ C_Issue/C_Control/C_CreateBoostLink/C_IssueTriplet/score-definition and \
        \ score-model client entrypoints returning IGNIS OutputCumulators."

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
    ;;
    (defun P|UEV_IMC ())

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
    ;; [UC]  compute
    (defun UCk_UserScore:string (ouronet-account:string pool-id:string score-id:string))
    (defun UCk_SFScore:string (score-id:string dpsf-id:string nonce:integer))
    (defun UCk_NFScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string dpnf-nonce-class:integer))
    (defun UCk_SFDefRevision:string (score-id:string dpsf-id:string))
    (defun UCk_NFDefRevision:string (score-id:string dpnf-id:string))
    (defun UCk_NFTraitKeys:string (score-id:string dpnf-id:string))
    (defun UCk_Triplet:string (bronze-score-id:string silver-score-id:string golden-score-id:string))
    ;;ALLOCATION ARITHMETIC — V80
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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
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
    ;; [URH] heavy-read
    ;;
    (defun URH_SCR|AllScoreIds:[string] ())
    ;; Definition inspection — a score names no asset, it names DEFINITIONS keyed to one.
    ;; These five are the only way to read back which assets a score was defined against,
    ;; and therefore the only way to detect a definition written against the wrong asset
    ;; (which saves cleanly and then scores 0 forever). V2 addition, 2026-10-06.
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV12.SCR|SF|Schema}] (score-id:string dpsf-id:string))
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|TraitSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|ClassSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|ScoreDefinedSemiFungibles:[string] (score-id:string))
    (defun URH_SCR|ScoreDefinedNonFungibles:[string] (score-id:string))
    ;;
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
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
    ;;ALLOCATION READERS — V80
    (defun UR_DebAllocation:object{AcquisitionSchemasV12.SCR|DebAllocation} (ouronet-account:string))
    (defun URC_DebSlots:[string] (ouronet-account:string))
    (defun URC_DebSlotCapacityOf:integer (ouronet-account:string))
    (defun URC_DebAllocated:bool (ouronet-account:string score-entity-id:string))
    (defun UR_BoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation} (ouronet-account:string boost-class-id:string))
    (defun URC_BoostSlots:[string] (ouronet-account:string boost-class-id:string))
    (defun URC_BoostAllocated:bool (ouronet-account:string boost-class-id:string score-entity-id:string))
    (defun URC_ScoreEntityIdOf:string (score-id:string))
    ;;{5.4}  Validate [UEV/CAP]
    ;; [UEV] enforce
    (defun UEV_NonFungibleScoreDefinition
        (score-id:string dpnf-id:string trait-score-values:[decimal] trait-keys:[string] trait-values:[string] dpnf-nonce-classes:[integer])
    )
    (defun UEV_ScoreEntityExists (score-entity-id:string))
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;; [XE]
    ;;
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
    ;;FORWARD ISSUANCE — the primitives AQP-FVT composes into one latched build. See the block
    ;;above their definitions for why they are XE_ and why they return a cumulator they do not
    ;;collect: deploy order puts 02_SCORE before 04_RPS, so this module can never read a farm
    ;;template, and the module that can (AQP-FVT) had no issuance it could call.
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
    ;;ALLOCATION FORWARD ENTRIES — V80
    (defun XE_ReconcileDeb:string (ouronet-account:string))
    (defun XE_AutoAllocate:string (ouronet-account:string score-id:string boost-class-id:string))
    ;;{5.7}  User [A/C]
    (defun C_SetDebSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string position:integer score-entity-id:string))
    (defun C_SetBoostSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string boost-class-id:string position:integer score-entity-id:string))
    ;; [C]   client
    ;;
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


    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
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

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun UEV_ScoreNotCritical (score-id:string))

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
    (defun URC_StakeScoreDeltaIgnisUnit:decimal (score-id:string))
)
(module AQP-SCORE GOV
    @doc "AQP-SCORE — sovereign acquisition scoring for AQP pools. Owns global score configuration and totals (SCR|T|Score), per (ouronet-account, pool-id, score-id) user triples (SCR|T|UserScore), semi-fungible nonce weights (SCR|T|SF|Score) and SF DefRevision, and non-fungible definitions on SCR|T|NF|TraitScore vs SCR|T|NF|ClassScore with NF DefRevision split into global-, trait-, and class-revision nonces so trackers and URCX stake math can gate expensive selects. \
        \ Public surface: AcquisitionScoresV7 reads and stake-weight URC_*; Talos-facing C_* builds IGNIS (and STOA where applicable) and acquires client caps; XI_* performs table writes under require-capability (SECURE / SCR|XI>*); XE_* is for forward modules and likewise does not enforce — the guarding defcap or C_* owns validation and enforce. UCx_ / URCx_ helpers exist only as operands inside URC_* stake deltas. \
        \ Implements OuronetPolicyV2 and AcquisitionScoresV7."

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;; REPL: REPL/Stage_02/[6.2.2]_AQP-SCORE.repl — intra-tx groups TX-SCORE-nn · mm in ;;==== … ==== lines (mm = 01.. within each begin-tx).
    ;;
    (implements OuronetPolicyV2)
    (implements AcquisitionScoresV18)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;(implements DemiourgosPactDigitalCollectibles-UtilityPrototype)
    ;;
    (defconst GOV|MD_AQP-SCORE                          (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|AQP-SCORE_ADMIN)))
    (defcap GOV|AQP-SCORE_ADMIN ()                      (enforce-guard GOV|MD_AQP-SCORE))
    ;;{G5}  functions
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
    (defcap P|AQP-SCORE|CALLER ()
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|AQP-SCORE|CALLER))
        (compose-capability (SECURE))
    )
    ;;{P5}  functions
    (defun P|Info ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        (with-capability (GOV|AQP-SCORE_ADMIN)
            (write P|T policy-name
                {"policy" : policy-guard}
            )
        )
    )
    (defun P|A_AddIMP (policy-guard:guard)
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
        (with-capability (GOV|AQP-SCORE_ADMIN)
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
        (with-capability (GOV|AQP-SCORE_ADMIN)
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
        @doc "No IMP registration, and that is a MEASURED conclusion rather than an omission. \
            \ \
            \ This module bills -- `C_Issue*Score` all end on IGNIS' STOA collector, which became \
            \ `P|UEV_IMC`-gated on 2026-09-20. It still needs no guard of its own in IGNIS' IMP, \
            \ because every one of those call sites is a plain `C_` reached through TS02-C3, and \
            \ `P|UEV_IMC` is DEPTH-INVARIANT: the `P|TALOS-SUMMONER` capability TS02-C3 acquires \
            \ at the top is still in scope when the collector is reached. TS02-C3's guard is \
            \ registered; this module's would be a second answer to a question already answered. \
            \ \
            \ That is not free to add. `P|UEV_IMC` -> `U|G::UEV_Any` maps `UC_Try` over the WHOLE \
            \ guard list with no short-circuit, so every entry in IGNIS' IMP costs gas on EVERY \
            \ billed operation on the chain. A redundant registration is a permanent tax. \
            \ \
            \ WHAT WOULD CHANGE THIS: a billing call site inside a `defpact` step. A step arrives \
            \ in its own transaction via `continue-pact` with an EMPTY capability scope and \
            \ inherits nothing -- which is exactly what caught MTX-SWP. If one is ever added here, \
            \ this module needs its own guard registered, or that step must acquire `P|AQP-SCORE|CALLER` \
            \ itself. Verified 2026-09-20 by `REPL/tools/_impdiff.py`: this registration never \
            \ landed in the genesis chain and the full gate was green regardless."
        true
    )
    (defun P|A_DefineUnity ()
        @doc "Registers THIS module as a trusted inter-module caller of UNITY. The one \
            \ registration this module does need, and the reason `P|A_Define` above still \
            \ registers nothing. \
            \ \
            \ WHY NOT RELY ON DEPTH-INVARIANCE, LIKE THE IGNIS CASE DOES. `P|A_Define`'s \
            \ argument is sound and still holds for IGNIS: a billed `C_` is reached through \
            \ TS02-C3, whose `P|TALOS-SUMMONER` is still in scope at any depth, so a second \
            \ guard would be a permanent gas tax for an answer already given. The same \
            \ argument does NOT cover UNITY, for the reason that doc itself names as the thing \
            \ that would change it: a `defpact` STEP arrives in its own transaction with an \
            \ EMPTY capability scope and inherits nothing. `XB_UVV|Sync` fires from \
            \ `XI_2|ApplySingularUserScoreDelta`, which sits under `XE_RefreshUserScoreDeb` -- \
            \ reachable from MTX-AQP's inject defpact. Relying on inheritance there means a \
            \ stake or an inject that happens to arrive by defpact aborts the WHOLE \
            \ transaction with \"None of the guards passed\", on a path no unit test of either \
            \ module alone exercises. \
            \ \
            \ AND THE TAX IS NOT THE SAME TAX. IGNIS' chain is walked on every billed \
            \ operation on the chain; UNITY's is walked only when something calls into the \
            \ Vesta Vault. One extra entry there costs gas on vault calls and nowhere else. \
            \ \
            \ SIGNED BY A STOA MASTER, NOT BY OURONET, which is the other reason it cannot \
            \ ride `P|A_Define`: UNITY lives in `stoa-ns` and gates `P|A_AddIMP` on \
            \ `GOV|STOA_MASTERS`. Folding it in would put a STOA signing requirement on every \
            \ policy definition in every deploy and every fixture."
        (let
            (
                (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
                (mg:guard (create-capability-guard (P|AQP-SCORE|CALLER)))
            )
            (ref-P|UNITY::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst BAR                                       (CT_Bar))
    ;;SLEEPING-LP DURATION SCALE. `mx-sleeping` is a CEILING reached only by a full-term lock,
    ;;not a flat factor — a one-day sleep and a 25-year sleep earning the same multiplier is
    ;;gameable, and that is what these three exist to end.
    ;;
    ;;The horizon is the CONTRACT's, quoted not chosen: `VST|C>SLEEP` enforces
    ;;`UEV_MilestoneWithTime 0 duration 1 788400000` under the comment ";;Limit <Sleep> to 25
    ;;Years", and `U|VST` repeats the figure. 788,400,000 / 300 = 2,628,000 EXACTLY, so a
    ;;"month" here is derived from the bound (30.42 days) rather than assumed to be 30 days —
    ;;300 x 30 days is 24.66 years and would not reach the ceiling.
    (defconst CT_SLEEP_MAX_SECONDS:decimal               788400000.0)
    (defconst CT_SLEEP_MONTHS:integer                    300)
    (defconst CT_SLEEP_MONTH_SECONDS:decimal             2628000.0)
    ;;HIBERNATION RUNS FOUR TIMES AS LONG AS SLEEP, and both land on the same month.
    ;;`VST|C>HIBERNATE` bounds `dayz` to [1, 36500] -- 100 years -- while `VST|C>SLEEP` bounds its
    ;;duration to 788,400,000 seconds, 25 years. Dividing each by CT_SLEEP_MONTH_SECONDS gives
    ;;300.0 and 1200.0 EXACTLY, which is why one month constant serves both curves and neither
    ;;needs an epsilon at full term.
    ;;Scaling hibernation on the 300-month sleep curve instead would make a 25-year hibernation
    ;;earn the identical ceiling to a 100-year one -- a milder version of the very flattening
    ;;this whole mechanism exists to remove.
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
    ;;CANONICAL MULTIPLIER DEFAULTS. Owner ruling; named here because until 2026-10-10 they
    ;;existed ONLY as worked examples inside docstrings while issuance hard-coded 2.0/1.0/1.0.
    ;;A default that lives in prose is not a default -- every class but 0 shipped values the
    ;;owner had never chosen, and nothing could detect the divergence because there was no
    ;;constant to compare against.
    ;;
    ;;THE THREE ARE NOT INDEPENDENT. The sleeping interval is 0.999 so that it splits in THREE
    ;;exactly (0.333), which `UC_MxSleepIntervalOk` enforces; the frozen interval is 1.998,
    ;;exactly DOUBLE it, which is the floor `UC_MxOrderingOk` enforces. Hibernation is flat at
    ;;1.0 because it asks no commitment. Change one and the other two stop being the defaults
    ;;for the same reason -- recompute, do not edit in place.
    (defconst CT_MX_HIBERNATED_DEFAULT:decimal          1.0)
    (defconst CT_MX_SLEEPING_DEFAULT:decimal            1.999)
    (defconst CT_MX_FROZEN_DEFAULT:decimal              2.998)
    (defconst CT_SCORE_MODEL_SINGLE:integer             1)
    (defconst CT_SCORE_MODEL_TRIPLET:integer            3)
    (defconst EOC                                       (CT_EmptyCumulator))
    (defconst AQP|SC_NAME                               (CT_AqpScName))
    ;;{3.2}  schemas
    ;;
    ;;1] SCR|T|Score
    ;;2] SCR|T|UserScore
    ;;
    ;;3] SCR|T|SF|Score
    ;;4] SCR|T|NF|TraitScore
    ;;5] SCR|T|NF|ClassScore
    ;;
    ;;Monotonic revision per (score-id, DPDC collection): bump only when a
    ;;row in SCR|T|SF|Score or SCR|T|NF|TraitScore / SCR|T|NF|ClassScore changes for that pair. AQP
    ;;trackers compare applied-def-revision-nonce to SCR|T|SF|DefRevision.revision-nonce /
    ;;6] SCR|T|SF|DefRevision
    ;;7] SCR|T|NF|DefRevision
    ;;7b] SCR|T|NF|TraitKeys — the DISTINCT trait-keys that have any definition for (score-id, dpnf-id).
    ;; Segregated from SCR|NF|DefRevision so the hot revision-nonce reads stay lean; this row is read ONLY on the
    ;; model-1 trait stake path, where it drives bounded point reads (kills the select). Bounded by the collection's
    ;; trait schema (grows with distinct trait-keys, not nonces or values), so it stays small.
    ;;8] SCR|T|Triplet
    ;;{3.3}  tables
    ;;
    (deftable SCR|T|Score:{AcquisitionSchemasV12.SCR|Schema})                         ;;1] Key = <Score-ID>
    (defschema SCR|SleepStake
        @doc "THE TIME A SLEEPING OR HIBERNATING LOCK HAD LEFT WHEN IT WAS STAKED, so the unstake \
            \ can give back exactly what the stake awarded. One row per nonce. \
            \ \
            \ WHY THE REMAINING TIME AND NOT THE WEIGHT. The weight is PER SCORE -- the stake maps \
            \ over every employed score, and each has its own `mx` ceiling and its own precision, \
            \ so one nonce carries up to seven different awarded weights. The remaining time is a \
            \ property of the LOCK alone, identical for all of them, so one decimal serves every \
            \ score and each recomputes its own figure exactly. That is what lets this be keyed \
            \ `<DPOF-ID> | <Nonce>` -- the same key DPOF itself uses for nonce data -- instead of \
            \ by (score, pool, account, nonce), which is seven times the rows for the same answer. \
            \ \
            \ WHY NOT ON DPOF'S OWN NONCE ROW, which would cost no new rows at all and was the \
            \ owner's preference. `DPOF|NonceElement` is declared inside `DpofUdcV2`, a DEPLOYED \
            \ interface (Deploy/1_Pure/03), and a Pact interface cannot be changed -- so adding a \
            \ field means `DpofUdcV3`, and `DpofUdcV2` is named inside the interface regions of \
            \ `02_TS01-C1.pact` and `02_INFO-ONE+.pact` too, which makes it an interface-to- \
            \ interface cascade on a Stage-1 module that RPS and VCT both dot-call. Measured, not \
            \ assumed. The nonce metadata chain was the other candidate and is ruled out \
            \ separately: `11_VST.pact:946` reads its LAST element and `:1275` prices off its \
            \ LENGTH, so appending breaks vesting and overcharges holders. \
            \ \
            \ NO AMOUNT FIELD, BECAUSE A NONCE MOVES WHOLE. `AQP::XE_OrtoFungibleTransfer` is \
            \ `DPOF::C_Transfer whole nonces` -- an ownership move, not a balance split -- so a \
            \ staked nonce is staked entirely and comes back entirely. There are no tranches to \
            \ pro-rate between, which is why one timestamp per nonce is exact rather than an \
            \ approximation. \
            \ \
            \ WRITTEN ON STAKE ONLY, NEVER CLEARED ON UNSTAKE, and that is deliberate. Every \
            \ employed score reverses against this row in the same transaction; if the first one \
            \ to finish cleared it, the rest would read 0.0 and reverse the wrong amount -- a bug \
            \ that would only ever surface on a pool with more than one score. \
            \ \
            \ AND THE ROW CAN NEVER GO STALE, because the nonce it describes cannot come back. \
            \ Unsleeping burns the batch in its entirety, and `DPOF::XI_DebitNonces` takes a \
            \ fully-debited nonce OUT OF CIRCULATION by setting its supply to -1.0 -- there is no \
            \ separate disable flag, that negative supply IS the retirement, and `nonces-used` \
            \ only ever counts up so the number is never reissued. So each row is written once, \
            \ read until the position is released, and then refers to something that cannot exist \
            \ again. Pact has no row delete; leaving it is both the cheapest and the safest option."
        remaining-at-stake:decimal          ;;seconds the lock had left at the moment of staking
    )
    (deftable SCR|T|UserScore:{AcquisitionSchemasV12.SCR|UserSchema})                 ;;2] Key = <Ouronet-Account> | <Pool-ID> | <Score-ID>
    (deftable SCR|T|SleepStake:{SCR|SleepStake})                                            ;;Key = <DPOF-ID> | <Nonce>
    (deftable SCR|T|SF|Score:{AcquisitionSchemasV12.SCR|SF|Schema})                   ;;3] Key = <Score-ID> | <DPSF-ID> | <Nonce>
    (deftable SCR|T|NF|TraitScore:{AcquisitionSchemasV12.SCR|NF|TraitSchema})         ;;4] Key = <Score-ID> | <DPNF-ID> | <Trait-Key> | <Trait-Value>
    (deftable SCR|T|NF|ClassScore:{AcquisitionSchemasV12.SCR|NF|ClassSchema})         ;;5] Key = <Score-ID> | <DPNF-ID> | <DPNF-Nonce-Class>
    (deftable SCR|T|SF|DefRevision:{AcquisitionSchemasV12.SCR|SF|DefRevision})        ;;6] Key = <Score-ID> | <DPSF-ID>
    (deftable SCR|T|NF|DefRevision:{AcquisitionSchemasV12.SCR|NF|DefRevision})        ;;7] Key = <Score-ID> | <DPNF-ID>
    (deftable SCR|T|NF|TraitKeys:{AcquisitionSchemasV12.SCR|NF|TraitKeys})            ;;7b] Key = <Score-ID> | <DPNF-ID>
    (deftable SCR|T|Triplet:{AcquisitionSchemasV12.SCR|Triplet})                      ;;8] Key = <Triplet-ID>
    (deftable SCR|T|ScoreEntityModel:{AcquisitionSchemasV12.SCR|ScoreEntityModel})    ;;9] Key = <Model-ID>
    (deftable SCR|T|DebAllocation:{AcquisitionSchemasV12.SCR|DebAllocation})         ;;10] Key = <Ouronet-Account>
    (deftable SCR|T|BoostAllocation:{AcquisitionSchemasV12.SCR|BoostAllocation})      ;;11] Key = <Ouronet-Account> | <Boost-Class-ID>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    (defcap SCR|XE>REFRESH-USER-SCORE-DEB (ouronet-account:string pool-id:string score-id:string)
        @doc "Forward (AQP-FVT collect / inject sweep): recompute a user's stored deb-score at the current live \
            \ Elite-DEB (M3 deb-staleness backstop). Benign — no fund movement, just a recompute; the CALLER must \
            \ have settled the user's pending at the OLD deb-score first (RPS settle-before-weight-change). \
            \ Composes SECURE."
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>NUKE-SCORE-FOR-VACATE (score-id:string)
        @doc "Forward (AQP-VCT finalize): vacate-v2 §5 nuke of one employed score — bulk-zero the aggregate totals \
            \ + nzs and bump vacate-generation (lazily invalidating every per-user row). Only reached from \
            \ C_FinalizeVacate, which is pool-owner gated and requires nns==0 (the pool is verified empty and \
            \ every beneficiary already settled during the drain). Composes SECURE. \
            \ \
            \ REFUSED FOR THE CRITICAL SCORE, and this is the ONE place the nuke has to be \
            \ told about UNITY. Every ordinary weight change reaches UNITY through \
            \ `XI_2|ApplySingularUserScoreDelta`, the single writer of the per-user row. The \
            \ nuke is the documented exception: it bulk-zeroes the aggregates and bumps \
            \ `vacate-generation` so per-user rows read 0 LAZILY, without a single per-user \
            \ write -- so it changes every participant's weight while passing through that \
            \ choke point zero times. \
            \ \
            \ WHAT WOULD HAPPEN WITHOUT THIS. AQP's side would read all zero while UNITY's \
            \ vault still carried the full weight of every staker, and the vault would go on \
            \ paying Unity against a participant list AQP no longer believes in. Nothing would \
            \ abort, nothing would drift-check, and no later stake would repair it -- a lazy \
            \ invalidation leaves nothing to re-push. \
            \ \
            \ SO THE ANSWER IS \"EJECT FIRST\", the same rule the owner set for managing a \
            \ critical score at all: `A_UVV|EjectScore` retires the link in UNITY (O(1), by \
            \ closing the epoch), and then the pool may be vacated normally. Choosing to \
            \ REFUSE rather than to call UNITY here is deliberate: a vacate is a heavy admin \
            \ operation and making it silently unlink a live Unity payout would be a surprise \
            \ with real money behind it."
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
    ;;{C2}  Simple
    ;;{C3}  Composed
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
        @doc "Core issuance authorisation for SCR|T|Score: validates score-name, owner, class, lp-denominator, multipliers, \
            \ nft-score-model. sft-equality is not a cap parameter (boolean; applied at insert only). score-id \
            \ from score-name (UDC_Makeid); can-upgrade and can-change-owner default true at insert. Composed from \
            \ each SCR|C>ISSUE-* client capability."
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
            )
            ;;1]Validate <score-class>, <mx-frozen>, <mx-sleeping>, <mx-hibernated> and <nft-score-model>
            (enforce
                (fold (and) true
                    [
                        (>= score-class 0)
                        (<= score-class 4)
                        (>= precision 3)
                        (<= precision 24)
                        ;;AT LEAST 1.0, NOT MERELY POSITIVE (owner ruling 2026-10-10: "no
                        ;;multiplier may be set below 1.0"). These were `> 0.0`, which admitted
                        ;;0.5 -- a multiplier that PENALISES the holder for using the very
                        ;;instrument the score exists to reward, and silently, since the figure
                        ;;reads like a weight. It was also INCONSISTENT with the setter:
                        ;;`SCR|C>UPDATE-MULTIPLIERS` has always enforced `>= 1.0`, so a value
                        ;;could be ISSUED that could never be UPDATED to. 1.0 means "weight this
                        ;;exactly like the native token", which is the floor the model needs.
                        (>= mx-frozen 1.0)
                        (>= mx-sleeping 1.0)
                        (>= mx-hibernated 1.0)
                        (UC_MxSleepIntervalOk mx-sleeping)
                        (fold (or) false [(= nft-score-model -1) (= nft-score-model 0) (= nft-score-model 1)])
                    ]
                )
                "Invalid precision, score-class, nft-score-model, or a multiplier below 1.0"
            )
            ;;2]Validate <lp-denominator>: class 0 requires non-BAR native DPTF id; classes 1-4 require BAR
            (enforce
                (if (= score-class 0)
                    (!= lp-denominator BAR)
                    (= lp-denominator BAR)
                )
                "lp-denominator must be non-BAR for class 0 and BAR for classes 1-4"
            )
            ;;3]Validate <score-name>
            (ref-U|ATS::UEV_AutostakeIndex score-name)
            ;;4]Validate <owner-konto> Ownership and that is Standard Ouronet Account
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (ref-DALOS::UEV_EnforceAccountType owner-konto false)
            ;;5]Validate <mx-frozen>, <mx-sleeping>, <mx-hibernated> as fee decimals (DALOS UEV_Fee)
            (ref-U|DALOS::UEV_Fee mx-frozen)
            (ref-U|DALOS::UEV_Fee mx-sleeping)
            (ref-U|DALOS::UEV_Fee mx-hibernated)
            (if (= score-class 0)
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    )
                    (ref-DPTF::UEV_id lp-denominator)
                )
                true
            )
            (compose-capability (SECURE))
        )
    )
    ;;ALLOCATION CAPABILITIES — V80.
    ;;
    ;;AUTHORISATION BEFORE VALIDATION, which is the 2026-09-14 ruling and matters here: if the
    ;;"does this entity exist" check ran first, a stranger aiming at a non-existent id would be
    ;;refused by the ARGUMENT guard and the ownership gate would never be reached -- so a test
    ;;proving "a stranger was refused" would prove nothing, and deleting the ownership gate would
    ;;not fail it. Ownership is asserted FIRST, every time.
    (defcap SCR|C>SET-DEB-SLOT (ouronet-account:string position:integer score-entity-id:string)
        @doc "Set one DEB slot. Owner of the account; the position must be within the capacity the \
            \ CURRENT Elite tier grants; and -- owner ruling -- a slot may only be set to a score \
            \ entity that EXISTS. BAR is permitted and means `clear this slot`."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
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
        @doc "Set one boost slot for one class. Owner of the account; position 0..6; the entity \
            \ must EXIST and must link to THAT class, because an entity boosted by a class it is \
            \ not linked to would take a promile that can never apply to it."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "Forward-module allocation writes (XE_ReconcileDeb, XE_AutoAllocate). The real gate \
            \ is P|UEV_IMC on the defun; this exists to compose SECURE, exactly as the other \
            \ XE> capabilities in this module do."
        (compose-capability (SECURE))
    )
    (defcap SCR|C>ISSUE-LIQUIDITY-SCORE
        (owner-konto:string score-name:string precision:integer lp-denominator:string mx-frozen:decimal mx-sleeping:decimal)
        @doc "Issue LP score (score-class 0). Caller supplies lp-denominator, mx-frozen and mx-sleeping; mx-hibernated CT_MX_HIBERNATED_DEFAULT (1.0), sft-equality true, nft-score-model -1."
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 0 lp-denominator mx-frozen mx-sleeping CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-TRUE-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer mx-frozen:decimal)
        @doc "Issue DPTF score (score-class 1). Caller supplies mx-frozen; mx-sleeping CT_MX_SLEEPING_DEFAULT (1.999), mx-hibernated 1.0. \
            \ BREAKING vs the 1.0 sleeping default this carried until 2026-10-10: the caller must now \
            \ supply mx-frozen >= 2.998, because the ordering floor is computed against the sleeping \
            \ ceiling. The old 1.0 was not a decision -- it meant a class-1 pool's Z|/H| satellites \
            \ earned NO sleeping bonus, which stopped being right when PureV6 made them score at all."
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 1 BAR mx-frozen CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-ORTO-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer mx-sleeping:decimal mx-hibernated:decimal)
        @doc "Issue DPOF score (score-class 2), including special-token variants. Caller supplies mx-sleeping and mx-hibernated; \
            \ mx-frozen DERIVED as (UC_MxFrozenFloor mx-sleeping), which is 2.998 at the default \
            \ sleeping ceiling and can never contradict it; sft-equality true; nft-score-model -1. \
            \ A DPOF cannot be frozen at all, so the field is inert here -- but a constant 2.0 would \
            \ have made issuance FAIL for any mx-sleeping above 1.5 by tripping the ordering floor."
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 2 BAR (UC_MxFrozenFloor mx-sleeping) mx-sleeping mx-hibernated -1)
        )
    )
    (defcap SCR|C>ISSUE-SEMI-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer sft-equality:bool)
        @doc "Issue DPSF score (score-class 3). Caller supplies sft-equality; multipliers default CT_MX_* (2.998 / 1.999 / 1.0); nft-score-model -1."
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 3 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT -1)
        )
    )
    (defcap SCR|C>ISSUE-NON-FUNGIBLE-SCORE
        (owner-konto:string score-name:string precision:integer nft-score-model:integer)
        @doc "Issue DPNF score (score-class 4). Caller supplies nft-score-model; multipliers default CT_MX_* (2.998 / 1.999 / 1.0); sft-equality true."
        @event
        (compose-capability
            (SCR|XI>ISSUE-SCORE score-name owner-konto precision 4 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT nft-score-model)
        )
    )
    (defcap SCR|C>ROTATE-OWNERSHIP-SCORE (score-id:string new-owner-konto:string)
        @doc "Rotate SCR|T|Score owner-konto: current-owner ownership, can-change-owner true, new owner standard account, \
            \ new ≠ current. Composes SECURE for XI write; C_RotateOwnership builds IGNIS cumulator."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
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
        @doc "Update can-upgrade and can-change-owner: owner-konto ownership and current can-upgrade true. Composes SECURE for XI write; C_Control builds IGNIS cumulator."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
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
        @doc "Drive ONE holder's stored base for (pool, score) to EXACTLY 0.0. The reverse of the \
            \ re-rate: where `SCR|XE>APPLY-RAW-BASE-DELTA` repairs a score the pool still employs, \
            \ this retires one the pool has STOPPED employing. \
            \ \
            \ EACH LAYER ENFORCES WHAT IT CAN SEE, which is why this gate looks weaker than it is. \
            \ The condition that separates a drain from a re-rate is whether the score still \
            \ occupies a POOL SLOT -- and the slots are AQP-POOL's columns, in a module that \
            \ deploys AFTER this one and cannot be read from here at all. So this capability \
            \ proves the half it owns (the score really is linked to that pool, so the row is not \
            \ an unrelated pair) and `AQP|C>DRAIN-SCORE-SLICE` proves the half it owns (the score \
            \ is no longer slotted). Duplicating either check in the other module would mean \
            \ guessing at state across a deploy boundary. \
            \ \
            \ WHY THE ROWS OUTLIVE THE LINK. `C_RevokeScore` clears the pool slot and the score's \
            \ aqpool-link, but it CANNOT clear the holders -- there is no bound on how many there \
            \ are, so it would be an unbounded write in one transaction. Every holder therefore \
            \ keeps a base for a score that no longer scores anything, and that base still counts \
            \ in the score's totals and its `nzs-count`. Draining is how those rows are retired, \
            \ in parallel slices, after the fact. \
            \ \
            \ NO DELTA ARGUMENT, DELIBERATELY: the target is 0.0 by definition, so the caller has \
            \ nothing to get wrong and nothing to lie about. Compare the re-rate entrypoint, where \
            \ the figure has to be supplied and therefore has to be floor-checked."
        ;;NOT @event (owner ruling, 2026-10-06, StoicSyntax-Prefixes.md Sec2): only the MAIN
        ;;capability of a C_/A_ entrypoint is evented. This carried one until 2026-11-18,
        ;;when a sweep found FIVE X-band capabilities still evented -- none of them among
        ;;the eight the ruling's own sweep fixed, because that sweep was done by hand and
        ;;never mechanised. `_conformance.py` now carries `evented-x-band` so the next one
        ;;cannot accumulate silently.
        (enforce
            (= (UR_SCR|ScoreAqpoolLink score-id) pool-id)
            "Score is not linked to that pool"
        )
        (compose-capability (SECURE))
    )
    (defcap SCR|XE>APPLY-RAW-BASE-DELTA
        (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal)
        @doc "Apply an ARBITRARY signed base delta to one (account, pool, score) row. \
            \ \
            \ THIS IS THE MOST POWERFUL WRITE IN THE MODULE and the gate is deliberately narrow. \
            \ Every other base change is DERIVED from an amount the caller actually moved; this one \
            \ is the number itself, so a wrong caller rewrites a holder's weight directly. It exists \
            \ because the back-fill cannot be expressed any other way: the correct new base is a \
            \ function of the POOL TRACKER, which AQP-SCORE deploys before and cannot read. \
            \ \
            \ THE RESULT MAY NOT GO NEGATIVE, and that enforce is the point of this capability. \
            \ The ordinary stake path deliberately carries no such clamp — its invariant is \
            \ SYMMETRY ('a full unstake reverses exactly and nets to 0'), and a clamp there would \
            \ MASK the add-score defect rather than fix it. Here there is no symmetry to appeal to: \
            \ the caller supplies a figure, so the floor has to be checked rather than argued. \
            \ \
            \ The score must be EMPLOYED BY THE POOL it is being written against — a delta applied \
            \ to a (pool, score) pair the chain does not relate is a row nothing will ever reverse."
        ;;NOT @event (owner ruling, 2026-10-06, StoicSyntax-Prefixes.md Sec2): only the MAIN
        ;;capability of a C_/A_ entrypoint is evented. This carried one until 2026-11-18,
        ;;when a sweep found FIVE X-band capabilities still evented -- none of them among
        ;;the eight the ruling's own sweep fixed, because that sweep was done by hand and
        ;;never mechanised. `_conformance.py` now carries `evented-x-band` so the next one
        ;;cannot accumulate silently.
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
        @doc "Re-set a score's frozen/sleeping multipliers. Score owner; both values valid fees; the \
            \ frozen/sleeping ordering invariant; and NO frozen or sleeping position may exist yet. \
            \ \
            \ THE EMPTINESS GATE IS TEMPORARY AND IS THE REASON THIS IS SAFE TODAY. The owner's \
            \ standing decision is that multipliers ARE mutable and a change triggers a parallel \
            \ re-rate of every affected stake. That sweep is NOT in this round. Until it ships, a \
            \ change is permitted only where it cannot corrupt anything, and that condition is \
            \ precise rather than cautious: \
            \     URC_SignedBaseDeltaForDptfLpStake -> (if native-or-frozen 1.0 (mx-frozen ...)) \
            \ a NATIVE stake multiplies by 1.0 and never reads `mx`. So while no frozen or sleeping \
            \ leg exists, no accumulated base delta anywhere used the value being changed, nothing \
            \ can fail to reverse on unstake, and no holder is grandfathered. Native stakers — of \
            \ which the live chain has three — are untouched either way. \
            \ \
            \ THE GATE ITSELF IS NOT IN THIS CAPABILITY, and that is a deploy-order fact rather than \
            \ an oversight: the condition is about POOL POSITIONS, and AQP-POOL deploys AFTER \
            \ AQP-SCORE — this module cannot read that tracker at all. It is enforced one layer up, \
            \ in `AQP-POOL::C_UpdateScoreMultipliers`, which can see both the tracker and this \
            \ module. What lives here is what this module can prove: ownership, fee validity and \
            \ the ordering invariant. \
            \ WITHOUT THE GATE the danger is NOT stale weights, which is what it looks like. The base is \
            \ an accumulated SIGNED delta whose own doc promises 'a full unstake reverses exactly \
            \ and nets to 0'. Stake 100 at x2, change to x3, unstake 100: the row goes to -100 and \
            \ the global total with it. Deb-staleness does not compare `mx`, so nothing would \
            \ report it. Lift this gate in the same round that lands the re-rate sweep, not before."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id))
            (ref-U|DALOS::UEV_Fee mx-frozen)
            (ref-U|DALOS::UEV_Fee mx-sleeping)
            (ref-U|DALOS::UEV_Fee mx-hibernated)
            ;;`mx-hibernated` IS SETTABLE AS OF 2026-10-10, and before that it was not settable at
            ;;all -- issuance hard-coded 1.0 for every class but 2 and no setter existed. That was
            ;;survivable only while special satellites scored nothing; now that they weigh like
            ;;the native token times their multiplier, an owner who wants to reward a hibernating
            ;;variant has to be able to say so.
            ;;
            ;;IT TAKES NO ORDERING CONSTRAINT, unlike the frozen/sleeping pair. `UC_MxOrderingOk`
            ;;exists because a freeze out-ranks a sleep: both are commitments and the irreversible
            ;;one must pay more. Hibernation is not a commitment in that sense -- it can be
            ;;unstaked freely and exited by paying a fee -- so there is no rank to preserve
            ;;between it and the other two, and inventing one would forbid configurations the
            ;;owner is entitled to choose.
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
        @doc "Set whether an equity collection's RAW SHARE (nonce 1) carries weight on this score. \
            \ Score owner, score EMPTY, score not drift-locked. Composes SECURE for the XI write; \
            \ C_SetSingleShareWeight builds the IGNIS cumulator. \
            \ \
            \ TWO-WAY, UNLIKE deb-boost, AND GATED THE SAME. It can be turned on and off; what it \
            \ cannot do is move while anyone is staked. It is a WEIGHT INPUT, and the owner ruling \
            \ of 2026-11-08 on those is absolute -- a weight change does not re-value positions \
            \ already staked, so the pool employing the score must VACATE first. Without \
            \ `nzs-count = 0` this reintroduces exactly the defect that round fixed: \
            \ `URC_SignedBaseDeltaForDpsfStake` reads the definition LIVE on both the stake and the \
            \ unstake leg, so a flag flipped between them leaves `floor(W_old x a) - floor(W_new x a)` \
            \ on the row forever, as weight for a position nobody holds. \
            \ \
            \ DRIFT LATCH: a locked score promised its holders that no input to their weight can \
            \ move. This is such an input, so a locked score refuses outright."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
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
        @doc "One-time deb-boost: score owner, deb-boost currently false. Composes SECURE for XI write; C_EnableDebBoost builds IGNIS cumulator."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (deb-boost:bool (UR_SCR|ScoreDebBoost score-id))
            )
            ;; M4 #13: only settable while the score is EMPTY (no stakers) — vacate to reconfigure a live score.
            ;; DRIFT LATCH: a locked score promised it cannot drift, and deb-boost is one of the two
            ;; things that would make it drift again. The latch is one-way, so this refusal is final.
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
        @doc "Permanently latch a score as drift-proof. Score owner; one-way; refused unless the \
            \ score is ALREADY provably drift-free -- deb-boost false AND boost-class-link BAR. \
            \ \
            \ WHY THOSE TWO AND NOTHING ELSE. They are the only inputs to a stored weight that can \
            \ move without the holder restaking: deb comes from the holder's Elite tier, and the \
            \ boost promile comes from the linked BOOST CLASS. With deb-boost off and no class \
            \ link, the promile short-circuits to 0.0 and ANK is never consulted, so the weight is \
            \ arithmetically frozen between stakes. \
            \ \
            \ A DIRTY SCORE CAN NEVER BE LOCKED -- NOT 'NOT YET'. CORRECTED 2026-10-25: this said \
            \ 'vacate and reconfigure if you need to clear deb-boost or a class link first', which \
            \ is FALSE and offered a remedy that does not exist. Both inputs are irreversible by \
            \ their own field tags -- deb-boost is [.t] (one-way to true, sole writer \
            \ XI_EnableDebBoost) and boost-class-link is [..] (fixed once set). Nothing clears \
            \ either, and vacating does not: vacate drains POSITIONS, it does not rewrite score \
            \ CONFIG. So the choice is PERMANENT and MUTUALLY EXCLUSIVE per score: a score may \
            \ carry deb/boost-class, or it may serve a streaming FVT, never both. To move a \
            \ boosted score's purpose you must issue a NEW score. Composes SECURE for the XI write."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            ;; 1. AUTHORISATION FIRST (owner ruling 2026-09-14). A score that can still drift is
            ;;the NORMAL state, so validating before this gate would refuse owner and stranger
            ;;alike on the business rule and leave the ownership check unreachable -- a shadowed
            ;;gate is indistinguishable from an absent one from the outside.
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            ;; 2. Then the property the latch asserts.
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
        @doc "Write SCR|T|SF|Score definitions for multiple nonces. Enforces score ownership, score exists, \
            \ sft-equality false, nonce/value list shape, nonce existence (including fragmented negative nonces), \
            \ and value precision from score precision. Composes SECURE for XI writes."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (ref-DPDC-F:module{DpdcFragmentsV4} DPDC-F)
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (precision:integer (UR_SCR|ScorePrecision score-id))
                (l1:integer (length nonces))
            )
            ;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
            ;;hard read of the same subject raises before it can say so. Not actionable in isolation --
            ;;it is one of SEVEN AQP guards sharing one root cause and one blocker: the readers are
            ;;shared with the INFO_ previews, and `Stage_02/[6.5]_AQP-INFO.repl` is DELIBERATELY
            ;;fixture-free (it passes "SCR-x"/"DPNF-x" to all 83 AQP readers because AQP prices are
            ;;argument-independent) and PINS those aborts. Defaulting a shared reader turns a pinned
            ;;expect-failure red. Full reasoning at 02_SCORE.pact's SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
            ;;and DEFECT-LEDGER G-37..G-41 + 7.2b; 7.3 records the same blocker for RT-K-007's preview half.
            (UEV_SemiFungibleScoreDefinition score-id dpsf-id nonces nonce-score-values)
            ;;RE-ISSUE IS A RECONFIGURATION, AND IT MOVES AN ACCUMULATOR. A class-3 base is an
            ;;accumulated SIGNED delta: `URC_SignedBaseDeltaForDpsfStake` is ONE function with a
            ;;`direction` flag and it reads this definition LIVE on BOTH legs. Change a weight
            ;;between a stake and its unstake and the reversal stops cancelling -- the row keeps
            ;;`floor(W_old x a) - floor(W_new x a)` forever, unbounded in magnitude AND IN SIGN, as
            ;;weight for a position nobody holds, and that row is the denominator of every reward
            ;;split on the score.
            ;;
            ;;THE SAME GATE THE THREE RECONFIGURATION SIBLINGS ALREADY CARRY. `SCR|C>ENABLE-DEB-
            ;;BOOST-SCORE`, `SCR|C>CREATE-BOOST-CLASS-LINK-SCORE` and `SCR|C>CREATE-BOOST-LINK-
            ;;SCORE` all refuse unless `nzs-count = 0` -- "vacate to reconfigure". The per-nonce
            ;;WEIGHTS, which are the input the base is computed FROM, were the one member of that
            ;;family without it. Owner ruling 2026-11-08: a weight change does not re-value
            ;;positions already staked, so the score must be empty before it can move.
            ;;
            ;;AND THE DRIFT LATCH, which was the sharper gap. `SCR|C>LOCK-SCORE-DRIFT` is fully
            ;;built -- field, reader, writer, entrypoint, `URCi_`, migration -- and promises holders
            ;;that no input to their weight can move. Not one definition writer consulted it, so a
            ;;score carrying the strongest promise the module makes about weights could still
            ;;accumulate the residue above. Belt and braces with the clause before it, deliberately:
            ;;the latch is the promise, the emptiness check is the mechanism, and a future arm that
            ;;relaxes one must not silently relax the other.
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
                            ;; L7 #19: precision-conform AND non-negative — a negative SF nonce score mangles rewards.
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
        @doc "Trait-mode NF score definitions: delegates validation to UEV_NonFungibleScoreDefinition (empty dpnf-nonce-classes); \
            \ composes SCR|XI>X_ISSUE-NF-SCORE-DEFINITION."
        @event
        (UEV_NonFungibleScoreDefinition score-id dpnf-id trait-score-values trait-keys trait-values [])
        (compose-capability (SCR|XI>X_ISSUE-NF-SCORE-DEFINITION score-id dpnf-id))
    )
    (defcap SCR|C>ISSUE-NF-SET-SCORE-DEFINITION
        (score-id:string dpnf-id:string dpnf-nonce-classes:[integer] class-score-values:[decimal])
        @doc "Set-mode NF score definitions: delegates validation to UEV_NonFungibleScoreDefinition (empty trait keys/values); \
            \ composes SCR|XI>X_ISSUE-NF-SCORE-DEFINITION."
        @event
        (UEV_NonFungibleScoreDefinition score-id dpnf-id class-score-values [] [] dpnf-nonce-classes)
        (compose-capability (SCR|XI>X_ISSUE-NF-SCORE-DEFINITION score-id dpnf-id))
    )
    (defcap SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
        (score-id:string dpnf-id:string)
        @doc "Common checks for NF score definition issuance: score owner, dpnf exists, score row id match, \
            \ score-class 4 (DPNF). Composes SECURE for XI writes."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (score-row-id:string (UR_SCR|ScoreScoreId score-id))
                (score-class:integer (UR_SCR|ScoreClass score-id))
            )
            ;;ONLY THE CLASS CONJUNCT IS LIVE. <score-row-id> is the row's OWN id field, read with
            ;;<score-id> as the key -- so (= score-row-id score-id) is a tautology for every
            ;;well-formed row, and for a MISSING row UR_SCR|ScoreScoreId has already aborted on
            ;;"row not found" above. It can therefore never be false in practice, and the "must
            ;;exist ... with matching score-id" half of the message can never be the reason a
            ;;caller is rejected. Kept as a data-integrity assertion against a corrupt write
            ;;(same disposition as DPDC-S::UEV_SetClass's (= set-class sc)); (= score-class 4)
            ;;is the conjunct that actually rejects callers.
            ;;EXAMINED under `_eagerlet --produced`, 2026-09-16. This message DOES claim existence
            ;;("score must exist"), which is the signature the mode looks for -- but it is not
            ;;actionable here, for two measured reasons:
            ;;  1] THIS IS NOT THE FIRST RAISER. A caller never reaches this line with a missing
            ;;     score: UEV_NonFungibleScoreDefinition runs first and opens with
            ;;     (UR_SCR|ScorePrecision score-id), a bare read. Defaulting the reader beneath THIS
            ;;     guard would change nothing any caller sees.
            ;;  2] THE READER IS SHARED WITH THE PREVIEW, AND THE PREVIEW'S ABORT IS PINNED. Both
            ;;     halves reach UR_SCR|ScoreOwnerKonto. `Stage_02/[6.5]_AQP-INFO.repl` pins the
            ;;     preview aborting on an unknown score as a FINDING, and that suite is DELIBERATELY
            ;;     fixture-free -- it passes "SCR-x"/"DPNF-x" to all 83 AQP readers on the principle
            ;;     that AQP prices are argument-independent. Defaulting the shared reader turns that
            ;;     pinned expect-failure red. Ledgered as G-38, with the class at G-37..G-41 / 7.2b;
            ;;     7.3 records the same blocker for RT-K-007's preview half.
            ;;Unlike RT-K-007 there is also no purpose-built guard being silenced: SCORE has no
            ;;existence validator at all, and "must exist" is one conjunct of a compound message
            ;;whose other half is the tautology documented immediately below.
            ;;PRODUCED-TRIAGED: examined, not actionable -- reasons immediately above.
            (enforce
                (and (= score-row-id score-id) (= score-class 4))
                "Invalid score/dpnf: score must exist as DPNF (class 4) with matching score-id"
            )
            ;;GUARDED ONCE, HERE, AND NOT IN THE TWO ENTRY CAPS. `SCR|C>ISSUE-NF-SCORE-DEFINITION`
            ;;(trait mode) and `SCR|C>ISSUE-NF-SET-SCORE-DEFINITION` (set mode) both
            ;;`compose-capability` this one, so a single clause covers both and duplicating it in
            ;;each would be two copies of one rule free to drift apart.
            ;;RE-ISSUE IS A RECONFIGURATION, AND IT MOVES AN ACCUMULATOR. A class-4 base is an
            ;;accumulated SIGNED delta: `URC_SignedBaseDeltaForDpnfStake` is ONE function with a
            ;;`direction` flag and it reads this definition LIVE on BOTH legs. Change a weight
            ;;between a stake and its unstake and the reversal stops cancelling -- the row keeps
            ;;`floor(W_old x a) - floor(W_new x a)` forever, unbounded in magnitude AND IN SIGN, as
            ;;weight for a position nobody holds, and that row is the denominator of every reward
            ;;split on the score.
            ;;
            ;;THE SAME GATE THE THREE RECONFIGURATION SIBLINGS ALREADY CARRY. `SCR|C>ENABLE-DEB-
            ;;BOOST-SCORE`, `SCR|C>CREATE-BOOST-CLASS-LINK-SCORE` and `SCR|C>CREATE-BOOST-LINK-
            ;;SCORE` all refuse unless `nzs-count = 0` -- "vacate to reconfigure". The per-nonce
            ;;WEIGHTS, which are the input the base is computed FROM, were the one member of that
            ;;family without it. Owner ruling 2026-11-08: a weight change does not re-value
            ;;positions already staked, so the score must be empty before it can move.
            ;;
            ;;AND THE DRIFT LATCH, which was the sharper gap. `SCR|C>LOCK-SCORE-DRIFT` is fully
            ;;built -- field, reader, writer, entrypoint, `URCi_`, migration -- and promises holders
            ;;that no input to their weight can move. Not one definition writer consulted it, so a
            ;;score carrying the strongest promise the module makes about weights could still
            ;;accumulate the residue above. Belt and braces with the clause before it, deliberately:
            ;;the latch is the promise, the emptiness check is the mechanism, and a future arm that
            ;;relaxes one must not silently relax the other.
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
        @doc "One-time boost-class-link on SCR|T|Score: slot BAR, score owner, boost-class-id not BAR, BoostClass exists and active in AQP-ANK. Composes SECURE."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
            )
            ;; M4 #13: settable/re-settable only while the score is EMPTY (nzs-count = 0). One-time slot check
            ;; dropped — reconfigure after a vacate; XI moves the class link-count (old class −1, new class +1).
            ;; DRIFT LATCH: the class link IS the boost-promile drift vector — see
            ;; SCR|C>LOCK-SCORE-DRIFT. A locked score may never acquire one.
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
        @doc "One-time boost-link: slot BAR, score owner, boost score exists, boost ≠ self, boost-id non-BAR. Composes SECURE."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (boost-row-sid:string (UR_SCR|ScoreScoreId boost-score-id))
            )
            ;; M4 #13: re-settable only while the score is EMPTY (nzs-count = 0). One-time slot check dropped.
            ;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
            ;;hard read of the same subject raises before it can say so. Not actionable in isolation --
            ;;it is one of SEVEN AQP guards sharing one root cause and one blocker: the readers are
            ;;shared with the INFO_ previews, and `Stage_02/[6.5]_AQP-INFO.repl` is DELIBERATELY
            ;;fixture-free (it passes "SCR-x"/"DPNF-x" to all 83 AQP readers because AQP prices are
            ;;argument-independent) and PINS those aborts. Defaulting a shared reader turns a pinned
            ;;expect-failure red. Full reasoning at 02_SCORE.pact's SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
            ;;and DEFECT-LEDGER G-37..G-41 + 7.2b; 7.3 records the same blocker for RT-K-007's preview half.
            (enforce
                (fold (and) true
                    [
                        (!= boost-score-id BAR)
                        (!= boost-score-id score-id)
                        (= boost-row-sid boost-score-id)
                        (= (UR_SCR|ScoreNzsCount score-id) 0)
                        ;; DRIFT LATCH. boost-link is NOT itself a drift vector today: with
                        ;; boost-class-link BAR the promile is 0.0 and this field is never consulted.
                        ;; It is refused on a locked score anyway, deliberately — the lock is a
                        ;; permanent promise, and leaving one half of the boost topology writable
                        ;; means any future change to how boost-link is consumed silently breaks
                        ;; every score already locked. Freezing the whole topology keeps the
                        ;; guarantee statable in one sentence.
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
        @doc "Issue one immutable SCR|T|Triplet row T|bronze|silver|golden and mark all three scores triplet=true. \
            \ Any three distinct scores of the same score-class and owner may bundle; boost topology is not required (true-triplet flag records boost-anchored shape). \
            \ Duplicate combo fails at WI_Triplet insert; each score may belong to at most one triplet. Composes SECURE."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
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
            ;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
            ;;hard read of the same subject raises before it can say so. Not actionable in isolation --
            ;;it is one of SEVEN AQP guards sharing one root cause and one blocker: the readers are
            ;;shared with the INFO_ previews, and `Stage_02/[6.5]_AQP-INFO.repl` is DELIBERATELY
            ;;fixture-free (it passes "SCR-x"/"DPNF-x" to all 83 AQP readers because AQP prices are
            ;;argument-independent) and PINS those aborts. Defaulting a shared reader turns a pinned
            ;;expect-failure red. Full reasoning at 02_SCORE.pact's SCR|XI>X_ISSUE-NF-SCORE-DEFINITION
            ;;and DEFECT-LEDGER G-37..G-41 + 7.2b; 7.3 records the same blocker for RT-K-007's preview half.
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
        @doc "One-time aqpool-link: slot BAR, score owner, pool-id non-BAR. Pool/score pairing rules live in forward modules (e.g. AQP)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (aqpool-link:string (UR_SCR|ScoreAqpoolLink score-id))
            )
            ;;UNREACHABLE via its only caller. XE_CreateAqpoolLink is called from exactly one
            ;;place -- AQP::C_AddScore -- and that body runs inside
            ;;(with-capability (AQP|C>ADD-SCORE ...)), whose cap calls UEV_AddScorePoolAndScore
            ;;FIRST. That validator already enforces (= aqpool-link BAR) and rejects with "Invalid
            ;;score-id for pool assignment ...", pinned in REPL/modules/AQP.repl <<AQP-G19>>.
            ;;Verified by calling C_AddScore on an already-linked score: the AQP message comes
            ;;back, never this one. Kept as cross-module defence-in-depth -- SCORE must not trust
            ;;a forward module -- but it is not coverage.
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
        @doc "Clear aqpool-link: slot must equal pool-id, score owner. Pool revoke guards live in forward modules (e.g. AQP)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (owner-konto:string (UR_SCR|ScoreOwnerKonto score-id))
                (aqpool-link:string (UR_SCR|ScoreAqpoolLink score-id))
            )
            ;;UNREACHABLE via its only caller, for the same reason as the CREATE twin above:
            ;;AQP::C_RevokeScore validates through UEV_RevokeScorePoolAndScore inside
            ;;(with-capability (AQP|C>REVOKE-SCORE ...)) before reaching XE_RevokeAqpoolLink, and
            ;;answers with "score-id is not assigned to pool" -- pinned in <<AQP-G19>>.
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
        @doc "One-time fvt-link: slot BAR, score owner, fvt-id non-BAR. FVT membership rules live in forward modules (e.g. FVT)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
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
        @doc "Forward (AQP-POOL): class-0 LP stake/unstake via DPTF LP (native or frozen). Validates account, pool–score link, SWP pair vs lp-denominator, amount precision."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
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
        @doc "Forward (AQP-POOL): class-0 LP stake/unstake via sleeping orto (Z|) DPOF LP. \
            \ Validates account, pool–score link, SWP pair vs lp-denominator, whole-nonce amounts. \
            \ dpof-id is the Z| sleeping orto collection; native LP resolved via URC_StakeLpTokenToNativeLpDptf in UEV_LpStakeScoreContext."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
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
                        ;;`nonce-amounts` is not a client argument. TS02-C3's CC_StakeOrtoFungible
                        ;;derives it with `DPOF::UR_NoncesSupplies dpof-id nonces`, which folds
                        ;;`UR_NonceSupply id element` -- the SAME reader this enforce compares against.
                        ;;So through the only client, `q` IS `(UR_NonceSupply dpof-id n)` and this is
                        ;;a self-comparison: true for every input.
                        ;;CONTRAST with the DPNF twin at :1282, which looked identical and is NOT:
                        ;;that client derives from `UR_AccountNoncesSupplies` (PER-ACCOUNT), so a
                        ;;zero is constructible there. One word in the reader name is the whole
                        ;;difference between a tautology and a live guard -- worth the care.
                        ;;Kept as defence-in-depth for a future caller that supplies its own amounts.
                        ;;Pinned by REPL/Stage_02/[6.5.1]_AQP-INFO-GROUNDTRUTH.repl <<TX-INFO-GT>>,
                        ;;which asserts the tautology so this annotation cannot rot silently.
                        ;;UNREACHABLE via its only caller, same category as :995, :1021 and :1282.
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
        @doc "Forward (AQP-POOL): class-1 DPTF stake/unstake (non-LP). Validates account, pool–score link, score-class 1, DPTF id + amount. \
            \ native-or-frozen selects multiplier 1.0 vs score mx-frozen (same convention as LP DPTF leg). \
            \ Alignment of dptf-id with the pool's canonical asset-id is enforced by the composing AQP-POOL path before this cap is installed."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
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
        @doc "Forward (AQP-POOL): class-2 DPOF stake/unstake (native circulating nonces). Sum of nonce amounts × 1.0 at score precision; pool asset vs dpof-id enforced upstream. \
            \ Nonce custody validated in AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY before this cap (post-custody nonces sit on AQP|SC_NAME)."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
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
        @doc "Forward (AQP-POOL): SPECIAL DPOF leg (`Z|` sleeping / `H|` hibernating) on a score of class 1 or 2. sleeping-or-hibernating true → `mx-sleeping`, duration-weighted; false → `mx-hibernated`, FLAT. \
            \ Nonce custody validated upstream in AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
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
        @doc "Forward (AQP-POOL): class-3 DPSF stake/unstake. Validates account, pool–score link, score-class 3, DPDC id + nonces (sleeping collection leg: second arg true to UEV_id / UEV_Nonce)."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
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
        @doc "Forward (AQP-POOL): class-4 DPNF stake/unstake (native collection). Validates account, pool–score link, score-class 4, DPDC nonces."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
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
                        ;;`nonce-amounts` is not a client argument: TS02-C3's NFT stake derives it
                        ;;from DPDC::UR_AccountNoncesSupplies, the owner's real holdings. For an NFT
                        ;;that is 1 when held and 0 when not -- so the only way to reach a zero here
                        ;;is for the owner not to hold the nonce, and DPDC::UEV_NonceQuantityInclusion
                        ;;(02_DPDC.pact:1253) already checks the NFT's HOLDER IDENTITY upstream, which
                        ;;for an NFT is the same fact. Measured: re-staking a just-staked nonce returns
                        ;;DPDC's "doesnt hold NFT ..." and never this message.
                        ;;Kept as cross-module defence-in-depth -- SCORE must not trust a forward
                        ;;module -- and pinned by REPL/Stage_02/[6.4]_AQP-EXHAUSTIVE-DPNF.repl
                        ;;<<TX-AQP-NF01>>, which goes red if that upstream check is ever relaxed.
                        ;;UNREACHABLE via its only caller, same category as :995 and :1021 above.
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
        @doc "Define a SINGLE score-entity model. Enforces: patron account exists, the model-id (from model-name) \
            \ is free, and nonces/values are the same NON-empty length. Composes SECURE for the model write."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "Combine three SINGLE models into a TRIPLET score-entity model. Enforces: patron exists, model-id \
            \ free, the three sub-models all exist AND are single. Composes SECURE for the model write."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
    ;;
    (defcap SCR|C>ISSUE-SCORE-FROM-MODEL (patron:string owner-konto:string model-id:string)
        @doc "FACTORY authorisation: issue a score entity conforming to <model-id>, owned by owner-konto. Enforces \
            \ the model exists; composes SECURE. The per-score SCR|XI>ISSUE-SCORE + the SCR|C>ISSUE-TRIPLET combine \
            \ are acquired INLINE by the factory as it issues each score."
        @event
        (enforce (URC_ScoreEntityModelExists model-id) "Model must exist")
        (compose-capability (SECURE))
    )
    ;;{C4}  Ownership [gold]

    ;;<=========================================================================>
    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun CT_Bar ()
        @doc "Returns CT_BAR constant."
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
        @doc "Resolves AQP|SC_NAME from canonical AQP-ANK via interface ref."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (ref-ANK::GOV|AQP|SC_NAME)
        )
    )
    ;; [UDC] construct
    ;;
    ;; Early UDC: SCR|UserSchema constructor is required before UR_U-SCR|UserScore (with-default-read default object).
    (defun UDC_SCR|UserSchema:object{AcquisitionSchemasV12.SCR|UserSchema}
        (a:decimal b:decimal c:decimal c1:decimal c2:decimal g:integer d:string e:string f:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|UserSchema}. c1=base-deb-score, c2=boosted-deb-score (M3); \
            \ g=stamped-generation (vacate-v2 §5)."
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
        @doc "Constructor for URC_SingularUserScoreDeltaFromSignedUserBase result (named user + aggregate deltas)."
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
    ;;
    (defun UDC_SCR|Schema:object{AcquisitionSchemasV12.SCR|Schema}
        (a:string b:bool c:bool d:string e:string f:string g:string v:bool w:string h:bool h2:bool i:integer j:decimal k:decimal l:decimal l1:decimal l2:decimal m:integer m2:integer n:integer o:string p:decimal q:decimal r:decimal s:bool t:integer u:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|Schema}: every schema field is an explicit argument (use for custom UDC wrappers). l1=total-base-deb-score, l2=total-boosted-deb-score (M3); m2=vacate-generation (vacate-v2 §5)."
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
        ;;NOT A PARAMETER, DELIBERATELY. `single-share-weight` is TRUE at issue for every score
        ;;without exception -- it is changed afterwards, through `C_SetSingleShareWeight`, and only
        ;;with the score vacated. Giving it an argument would widen this constructor's arity for
        ;;every caller to pass the one value it is always allowed to have at this point.
        ,"single-share-weight"  : true
        ,"nft-score-model"      : t
        ,"score-id"             : u}
    )
    (defun UDC_SCR|SF|Schema:object{AcquisitionSchemasV12.SCR|SF|Schema}
        (a:decimal b:string c:string d:integer)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|SF|Schema}."
        {"nonce-score-value" : a
        ,"score-id"          : b
        ,"dpsf-id"           : c
        ,"nonce"             : d}
    )
    (defun UDC_SCR|SF|DefRevision:object{AcquisitionSchemasV12.SCR|SF|DefRevision}
        (a:integer b:string c:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|SF|DefRevision}."
        {"revision-nonce" : a
        ,"score-id"       : b
        ,"dpsf-id"        : c}
    )
    (defun UDC_SCR|NF|TraitSchema:object{AcquisitionSchemasV12.SCR|NF|TraitSchema}
        (a:decimal b:string c:string d:string e:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|NF|TraitSchema}: trait-score-value, score-id, dpnf-id, trait-key, trait-value."
        {"trait-score-value" : a
        ,"score-id"          : b
        ,"dpnf-id"           : c
        ,"trait-key"         : d
        ,"trait-value"       : e}
    )
    (defun UDC_SCR|NF|ClassSchema:object{AcquisitionSchemasV12.SCR|NF|ClassSchema}
        (a:decimal b:string c:string d:integer)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|NF|ClassSchema}: trait-score-value, score-id, dpnf-id, dpnf-nonce-class."
        {"trait-score-value"  : a
        ,"score-id"           : b
        ,"dpnf-id"            : c
        ,"dpnf-nonce-class"   : d}
    )
    (defun UDC_SCR|NF|DefRevision:object{AcquisitionSchemasV12.SCR|NF|DefRevision}
        (ga:integer tr:integer cl:integer score-id:string dpnf-id:string)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|NF|DefRevision}: global, trait, class revision nonces plus keys."
        {"global-revision-nonce" : ga
        ,"trait-revision-nonce"  : tr
        ,"class-revision-nonce"  : cl
        ,"score-id"              : score-id
        ,"dpnf-id"               : dpnf-id}
    )
    (defun UDC_SCR|Triplet:object{AcquisitionSchemasV12.SCR|Triplet}
        (bronze-score-id:string silver-score-id:string golden-score-id:string triplet-category:string triplet-id:string true-triplet:bool)
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|Triplet}."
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
        @doc "Core constructor for object{AcquisitionSchemasV12.SCR|ScoreEntityModel}."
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
    ;;{5.2}  Compute [UC]
    ;; [UC]  compute
    ;;ALLOCATION ARITHMETIC — V80. The allocation row is stored tier-banded (one object per Elite
    ;;band) because that mirrors the `<major>.<minor>` display a holder actually sees. All the
    ;;LOGIC works on the flat 50-slot list, so these two converters are the only place the banded
    ;;shape is known, and every caller below reasons about `(index 0..49)` instead of
    ;;`(band, subtier)`. Keeping the conversion in one pair is what stops off-by-one band
    ;;arithmetic appearing in six places.
    (defun UC_DebSlotCapacity:integer (tier-major:integer tier-minor:integer)
        @doc "How many score entities an Elite tier may have DEB-boosted: `1 + small tier`. \
            \ Tier 0.x grants the base slot alone; 1.1 grants 2; 7.7 grants 1 + 49 = 50. \
            \ Pure arithmetic on the tier pair -- the tier itself is read by the caller."
        (if (< tier-major 1)
            1
            (+ 1 (+ (* (- tier-major 1) 7) tier-minor))
        )
    )
    (defun UC_SubtieredToList:[string] (band:object{AcquisitionSchemasV12.SCR|SubtieredIds})
        @doc "One Elite band object -> its seven slots, in subtier order."
        [ (at "st1" band) (at "st2" band) (at "st3" band) (at "st4" band)
          (at "st5" band) (at "st6" band) (at "st7" band) ]
    )
    (defun UC_ListToSubtiered:object{AcquisitionSchemasV12.SCR|SubtieredIds} (l:[string])
        @doc "Seven slots -> one Elite band object. Caller guarantees the length."
        { "st1" : (at 0 l) ,"st2" : (at 1 l) ,"st3" : (at 2 l) ,"st4" : (at 3 l)
         ,"st5" : (at 4 l) ,"st6" : (at 5 l) ,"st7" : (at 6 l) }
    )
    (defun UC_DebAllocationToList:[string] (row:object{AcquisitionSchemasV12.SCR|DebAllocation})
        @doc "The allocation row -> a flat 50-slot list, index 0 = the base slot, 1..49 the tier \
            \ bands in order. Every allocation decision below is taken on this list."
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
        @doc "A flat 50-slot list -> the allocation row, with `active` recounted from the list \
            \ rather than carried -- so the count can never disagree with the slots."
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
        @doc "The boost-allocation row -> its seven slots, in order."
        [ (at "e1" row) (at "e2" row) (at "e3" row) (at "e4" row)
          (at "e5" row) (at "e6" row) (at "e7" row) ]
    )
    (defun UC_ListToBoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation} (l:[string])
        @doc "Seven slots -> the boost-allocation row, `active` recounted from the list."
        { "e1" : (at 0 l) ,"e2" : (at 1 l) ,"e3" : (at 2 l) ,"e4" : (at 3 l)
         ,"e5" : (at 4 l) ,"e6" : (at 5 l) ,"e7" : (at 6 l)
         ,"active" : (length (filter (lambda (s:string) (!= s BAR)) l)) }
    )
    (defun UC_SlotListSet:[string] (l:[string] position:integer value:string)
        @doc "Replace one slot. Caller has already bounds-checked `position`."
        (+ (take position l) (+ [value] (drop (+ position 1) l)))
    )
    (defun UC_FirstFreeSlot:integer (l:[string] capacity:integer)
        @doc "Index of the first BAR slot WITHIN capacity, or -1 when there is none. `-1` is the \
            \ signal auto-population uses to mean `do nothing` -- a full allocation never evicts \
            \ to make room (owner ruling 2026-12-23)."
        (let
            (
                (free:[integer]
                    (filter (lambda (i:integer) (= (at i l) BAR)) (enumerate 0 (- capacity 1))))
            )
            (if (= 0 (length free)) -1 (at 0 free))
        )
    )
    (defun UC_TruncateSlots:[string] (l:[string] capacity:integer)
        @doc "Everything at or beyond `capacity` is cleared to BAR -- the DOWNWARD RECONCILIATION \
            \ a tier drop forces. Owner: a 7.7 holder falling to 1.1 simply loses the surplus, \
            \ no questions asked; they may re-allocate what remains afterwards."
        (map (lambda (i:integer) (if (< i capacity) (at i l) BAR))
             (enumerate 0 (- (length l) 1)))
    )
    (defun UCk_BoostAllocation:string (ouronet-account:string boost-class-id:string)
        @doc "Composite key for SCR|T|BoostAllocation: account | boost-class."
        (concat [ouronet-account BAR boost-class-id])
    )
    (defun UCk_UserScore:string (ouronet-account:string pool-id:string score-id:string)
        @doc "Composite key for SCR|T|UserScore: account | pool | score."
        (concat [ouronet-account BAR pool-id BAR score-id])
    )
    (defun UCk_SFScore:string (score-id:string dpsf-id:string nonce:integer)
        @doc "Composite key for SCR|T|SF|Score: score-id | dpsf-id | nonce."
        (concat [score-id BAR dpsf-id BAR (format "{}" [nonce])])
    )
    (defun UCk_NFScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string dpnf-nonce-class:integer)
        @doc "Legacy composite NF key: score-id | dpnf-id | trait-key | trait-value | dpnf-nonce-class (kept for interface compatibility)."
        (concat [score-id BAR dpnf-id BAR trait-key BAR trait-value BAR (format "{}" [dpnf-nonce-class])])
    )
    (defun UCk_NFTraitScore:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Composite key for SCR|T|NF|TraitScore: score-id | dpnf-id | trait-key | trait-value."
        (concat [score-id BAR dpnf-id BAR trait-key BAR trait-value])
    )
    (defun UCk_NFClassScore:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        @doc "Composite key for SCR|T|NF|ClassScore: score-id | dpnf-id | dpnf-nonce-class."
        (concat [score-id BAR dpnf-id BAR (format "{}" [dpnf-nonce-class])])
    )
    (defun UCk_SFDefRevision:string (score-id:string dpsf-id:string)
        @doc "Composite key for SCR|T|SF|DefRevision: score-id | dpsf-id."
        (concat [score-id BAR dpsf-id])
    )
    (defun UCk_NFTraitKeys:string (score-id:string dpnf-id:string)
        @doc "Composite key for SCR|T|NF|TraitKeys: score-id | dpnf-id."
        (concat [score-id BAR dpnf-id])
    )
    (defun UCk_NFDefRevision:string (score-id:string dpnf-id:string)
        @doc "Composite key for SCR|T|NF|DefRevision: score-id | dpnf-id."
        (concat [score-id BAR dpnf-id])
    )
    (defun UCk_Triplet:string (bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Composite key for SCR|T|Triplet: T | bronze | silver | golden."
        (UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)
    )
    (defun UC_MxForRemaining:decimal
        (mx-ceiling:decimal remaining-seconds:decimal cap-months:integer)
        @doc "The multiplier a time-locked batch earns, from the time its lock has left. THE one \
            \ copy of that rule. \
            \ \
            \ SLEEPING DECAYS, HIBERNATION DOES NOT, and the asymmetry is what the two \
            \ instruments promise (owner ruling 2026-10-10). A sleeping batch is held under POOL \
            \ CUSTODY until it matures and its holder cannot leave, so the rate is scaled by the \
            \ term committed -- the ceiling only at full term, ~1.0 for a short one. A \
            \ hibernating batch may be unstaked at any moment with no penalty, and leaving \
            \ hibernation itself already costs a decaying burn fee, so the impatience is priced \
            \ elsewhere; weighting it down again would charge twice. Flat `mx-ceiling`, whatever \
            \ the term. \
            \ \
            \ `cap-months` IS THE DISCRIMINATOR, not a separate flag, because it already names \
            \ the instrument: 300 for sleep, `CT_HIBERNATE_MONTHS` (1200) for hibernation. One \
            \ argument cannot disagree with itself. \
            \ \
            \ PURE, so it can be read from either clock -- the live one at stake time or the \
            \ stamped one at reversal (see `URC_SCR|SleepingLegWeight`). That is the whole point \
            \ of factoring it out: the two sides must apply the SAME rule to DIFFERENT times, \
            \ and before this they applied two rules that merely happened to agree."
        (if (= cap-months CT_HIBERNATE_MONTHS)
            mx-ceiling
            (UC_MxAtMonths
                mx-ceiling
                (UC_DecayMonthsRemaining remaining-seconds cap-months)
                cap-months)
        )
    )
    (defun UC_MxFrozenFloor:decimal (mx-sleeping:decimal)
        @doc "The SMALLEST frozen multiplier legal beside this sleeping ceiling: the frozen \
            \ interval must be at least DOUBLE the sleeping one, so (mx-frozen - 1) >= 2*(mx-sleeping - 1), \
            \ which rearranges to mx-frozen >= 2*mx-sleeping - 1. The default pair sits exactly on \
            \ it: 1.999 -> 2.998. \
            \ EXTRACTED so the floor is computed in ONE place. It is both the predicate below and \
            \ the class-2 frozen DEFAULT, and those two had no way to disagree only by accident."
        (- (* 2.0 mx-sleeping) 1.0)
    )
    (defun UC_MxSleepIntervalOk:bool (mx-sleeping:decimal)
        @doc "The sleeping interval (mx-sleeping - 1) must divide into THREE exactly at fee \
            \ precision -- 0.999 -> 0.333, the default. Owner ruling. \
            \ \
            \ WORKED IN WHOLE UNITS OF 0.0001, NOT BY DIVIDING. `UEV_Fee` already refuses anything \
            \ finer than 4 decimals, so the interval times 10000 is an exact integer and `mod` on \
            \ it is exact. Testing `(= (* 3.0 (/ i 3.0)) i)` instead would ask a float-division \
            \ round-trip to be exact, which is the kind of check that passes on the values you \
            \ tried and fails on one you did not. \
            \ \
            \ A ZERO INTERVAL PASSES, and must: mx-sleeping 1.0 means 'no sleeping bonus', which \
            \ is a legitimate configuration and is what every class-3/4 score on chain carries. \
            \ Refusing it would make eleven live scores permanently un-updatable."
        (= (mod (round (* (- mx-sleeping 1.0) 10000.0)) 3) 0)
    )
    (defun UC_MxOrderingOk:bool (mx-frozen:decimal mx-sleeping:decimal)
        @doc "Frozen must out-rank sleeping by at least as much as sleeping out-ranks plain staking: \
            \     mx-frozen >= (2 x mx-sleeping) - 1 \
            \ so a 2.2 sleeping ceiling forces frozen >= 3.4, and 1.999 forces >= 2.998. \
            \ WHY THE SPREAD AND NOT MERELY `>`: a freeze is IRREVERSIBLE — there is no unfreeze \
            \ anywhere in the tree, and `C_RepurposeFrozen` is an admin migration, not a way back. \
            \ Sleeping is a timed lock that always ends. If frozen merely edged ahead, the \
            \ permanent surrender of an asset would be worth a rounding error more than a lock \
            \ that expires, and nobody would ever freeze. The ordering has to be worth something. \
            \ Owner ruling 2026-10-09."
        (>= mx-frozen (UC_MxFrozenFloor mx-sleeping))
    )
    (defun UC_DecayMonthsRemaining:integer (remaining-seconds:decimal cap-months:integer)
        @doc "Whole months of lock still to run, 0..cap-months. The shared scale behind every \
            \ duration-weighted multiplier; `UC_SleepMonthsRemaining` is this at the 300-month \
            \ sleep cap and hibernation uses it at 1200. See that wrapper for why it ROUNDS."
        (let
            (
                (m:integer (round (/ remaining-seconds CT_SLEEP_MONTH_SECONDS)))
            )
            (if (< m 0) 0 (if (> m cap-months) cap-months m))
        )
    )
    (defun UC_MxAtMonths:decimal (mx-ceiling:decimal months:integer cap-months:integer)
        @doc "The multiplier a lock of `months` earns against `mx-ceiling` on a `cap-months` scale. \
            \ MULTIPLIES BEFORE DIVIDING so that `months = cap-months` returns `mx-ceiling` \
            \ EXACTLY for any ceiling and any cap — see `UC_SleepMxAtMonths` for why that matters."
        (+ 1.0 (/ (* months (- mx-ceiling 1.0)) (dec cap-months)))
    )
    (defun UC_SleepMonthsRemaining:integer (remaining-seconds:decimal)
        @doc "Whole months of lock still to run, 0-300, for the sleeping-LP multiplier scale. \
            \ ROUNDS rather than floors, and that is the whole reason this is its own function. \
            \ A holder who sleeps for three years and stakes an hour later has 35.9996 months \
            \ left; flooring hands them the 35-month rate for a 36-month lock, and every sleep \
            \ would be quietly short-changed by the delay between the two transactions. Rounding \
            \ carries half a month of tolerance in both directions and needs no epsilon — the \
            \ most a boundary can be gamed for is half a month, which at a 1.2 spread is 0.002x. \
            \ Clamped both ends: a matured nonce is 0 (no bonus, and negative is meaningless), \
            \ and nothing exceeds the 25-year horizon the chain itself refuses to go past."
        (let
            (
                (m:integer (round (/ remaining-seconds CT_SLEEP_MONTH_SECONDS)))
            )
            (if (< m 0) 0 (if (> m CT_SLEEP_MONTHS) CT_SLEEP_MONTHS m))
        )
    )
    ;;NOTE both sleep-named helpers keep their own bodies rather than delegating: they are pinned
    ;;by 13 assertions in [6.2.2] TX-SCORE-16 and the generalised pair above is the SAME arithmetic
    ;;at a parameterised cap, so the two forms check each other.
    (defun UC_SleepMxAtMonths:decimal (mx-ceiling:decimal months:integer)
        @doc "The multiplier a lock of `months` earns against a ceiling of `mx-ceiling`. \
            \ MULTIPLIES BEFORE DIVIDING, which is not a style choice: computing a per-month step \
            \ first and multiplying by the month count accumulates error and would force the \
            \ ceiling to be divisible by 300 to land exactly. This form cancels the 300 at full \
            \ term, so `months = 300` returns `mx-ceiling` EXACTLY for any ceiling — verified on \
            \ chain 2026-10-09 for both 1.999 and 2.2. That is what lets the ceiling be any \
            \ 4-decimal `UEV_Fee` value with no divisibility rule, and it is why the per-month \
            \ increment (0.00333 for a 1.999 ceiling) never has to be stored at 5 decimals — it \
            \ only ever exists inside this expression."
        (+ 1.0 (/ (* months (- mx-ceiling 1.0)) (dec CT_SLEEP_MONTHS)))
    )
    (defun UC_ComputeTripletId:string (bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Pure: canonical triplet id T|bronze|silver|golden."
        (concat ["T" BAR bronze-score-id BAR silver-score-id BAR golden-score-id])
    )
    ;;
    ;; URH_NF|TraitRows / URH_NF|ClassRows (full SCR|T|NF|TraitScore / ClassScore selects) REMOVED (#FP0) — the
    ;; model-1 stake-path weight now point-reads: class by the nonce's class, traits by the SCR|T|NF|TraitKeys
    ;; aggregate. No scan on the execution path.
    ;; URH_S-DEF|SFScoreRows (full SCR|T|SF|Score select) REMOVED — the stake-path SF definition weight now
    ;; point-reads per staked nonce (URCx_SfStakeDefinitionWeightedRawWeight), so no scan sits on the execution path.
    ;; URH_UserScoreStakerAccounts (farm-triplet Tier-2 denominator scan) RETIRED — audit H5/LP redesign.
    ;; The farm-triplet Level-1 divisor is now a maintained snapshot aggregate (FVT ScoreEntityLink.total-lane-weight,
    ;; point-read), so the O(stakers) select over SCR|T|UserScore is gone. No callers remain.
    (defun UCx_StakeEqualNativeUnitRawWeight:decimal (nonces:[integer] nonce-amounts:[integer])
        @doc "Shared SFT equal-weight (sft-equality true) and NFT model -1: sum_i amount_i × (1.0 if nonce_i ≥ 0 else 0.001)."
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
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
    ;;ALLOCATION READERS — V80. `with-default-read` throughout: an account that has never
    ;;allocated has no row, and that is the normal state, not an error. The default is an
    ;;all-BAR allocation, which reads as "DEB applies to nothing", which is correct.
    (defun UR_DebAllocation:object{AcquisitionSchemasV12.SCR|DebAllocation} (ouronet-account:string)
        @doc "This account's DEB allocation row; an all-BAR default when it has never allocated."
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
        @doc "This account's DEB allocation as the flat 50-slot list."
        (UC_DebAllocationToList (UR_DebAllocation ouronet-account))
    )
    (defun URC_DebSlotCapacityOf:integer (ouronet-account:string)
        @doc "How many DEB slots this account's CURRENT Elite tier grants -- read live from DALOS, \
            \ never stored. A stored capacity would be one more thing that can go stale, which is \
            \ the defect this whole design exists to remove."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (UC_DebSlotCapacity
                (ref-DALOS::UR_Elite-Tier-Major ouronet-account)
                (ref-DALOS::UR_Elite-Tier-Minor ouronet-account))
        )
    )
    (defun URC_DebAllocated:bool (ouronet-account:string score-entity-id:string)
        @doc "Does this account's DEB multiply this score ENTITY? A triplet is held by its \
            \ triplet-id, so a rung resolves through UR_SCR|ScoreTripletId before asking. \
            \ FALSE means the entity is multiplied by 1.0 -- not boosted, not broken. \
            \ \
            \ CAPACITY IS APPLIED AT READ TIME, AND THAT IS WHAT REMOVES A WHOLE MODULE. \
            \ Only the slots WITHIN the capacity the account's CURRENT Elite tier grants are \
            \ consulted. A tier that FALLS therefore stops boosting the surplus IMMEDIATELY, \
            \ with nothing to notify and nothing to reconcile -- which matters because the \
            \ tier changes in DALOS, Stage 1, where AQP cannot be called from. The first \
            \ design answered that with a `TS02-C4` orchestrator re-exposing twelve \
            \ Elite-touching client ops purely to append a reconcile leg. Reading the cap \
            \ instead makes all of that unnecessary: there is no window in which a stale \
            \ capacity is believed, because no capacity is ever stored. \
            \ \
            \ `XI_ReconcileDeb` is kept, but it is now TIDY-UP rather than correctness -- it \
            \ clears the dormant slots so the row and the UI agree. A tier that rises again \
            \ relights whatever is still in the row, which is the friendly answer and costs \
            \ nothing to allow."
        (contains score-entity-id
            (take (URC_DebSlotCapacityOf ouronet-account) (URC_DebSlots ouronet-account)))
    )
    (defun UR_BoostAllocation:object{AcquisitionSchemasV12.SCR|BoostAllocation}
        (ouronet-account:string boost-class-id:string)
        @doc "This account's boost allocation for ONE class; an all-BAR default when unset."
        (with-default-read SCR|T|BoostAllocation (UCk_BoostAllocation ouronet-account boost-class-id)
            { "e1":BAR ,"e2":BAR ,"e3":BAR ,"e4":BAR ,"e5":BAR ,"e6":BAR ,"e7":BAR ,"active":0 }
            { "e1":=a1 ,"e2":=a2 ,"e3":=a3 ,"e4":=a4 ,"e5":=a5 ,"e6":=a6 ,"e7":=a7 ,"active":=ac }
            { "e1":a1 ,"e2":a2 ,"e3":a3 ,"e4":a4 ,"e5":a5 ,"e6":a6 ,"e7":a7 ,"active":ac }
        )
    )
    (defun URC_BoostSlots:[string] (ouronet-account:string boost-class-id:string)
        @doc "This account's seven boost slots for one class, in order."
        (UC_BoostAllocationToList (UR_BoostAllocation ouronet-account boost-class-id))
    )
    (defun URC_BoostAllocated:bool
        (ouronet-account:string boost-class-id:string score-entity-id:string)
        @doc "Does this account's aggregate promile in THIS class boost THIS entity? FALSE means \
            \ prom resolves to 0.0 for it -- no boost, which is a value, not a failure."
        (contains score-entity-id (URC_BoostSlots ouronet-account boost-class-id))
    )
    (defun URC_ScoreEntityIdOf:string (score-id:string)
        @doc "The ENTITY a score id belongs to: its triplet-id when it is a rung, otherwise \
            \ itself. Allocation is per entity and a triplet is ONE entity (owner ruling), so \
            \ every allocation question routes through this."
        (let
            (
                (tr:string (UR_SCR|ScoreTripletId score-id))
            )
            (if (= tr BAR) score-id tr)
        )
    )
    (defun URC_NFTraitKeysList:[string] (score-id:string dpnf-id:string)
        @doc "The distinct defined trait-keys for (score-id, dpnf-id); [] when none defined. Point read \
            \ (with-default-read) — the model-1 trait stake path reads this once, then point-reads each key's score."
        (with-default-read SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : []}
            {"trait-keys" := tk}
            tk)
    )
    (defun UR_SCR|Score:object{AcquisitionSchemasV12.SCR|Schema} (score-id:string)
        @doc "Reads full score definition row from SCR|T|Score."
        (read SCR|T|Score score-id)
    )
    (defun UR_SCR|ScoreOwnerKonto:string (score-id:string)
        @doc "Reads owner-konto from score row."
        (at "owner-konto" (read SCR|T|Score score-id ["owner-konto"]))
    )
    (defun UR_SCR|ScoreCanUpgrade:bool (score-id:string)
        @doc "Reads can-upgrade from score row."
        (at "can-upgrade" (read SCR|T|Score score-id ["can-upgrade"]))
    )
    (defun UR_SCR|ScoreCanChangeOwner:bool (score-id:string)
        @doc "Reads can-change-owner from score row."
        (at "can-change-owner" (read SCR|T|Score score-id ["can-change-owner"]))
    )
    (defun UR_SCR|ScoreBoostClassLink:string (score-id:string)
        @doc "Reads boost-class-link from score row."
        (at "boost-class-link" (read SCR|T|Score score-id ["boost-class-link"]))
    )
    (defun UR_SCR|ScoreBoostLink:string (score-id:string)
        @doc "Reads boost-link from score row."
        (at "boost-link" (read SCR|T|Score score-id ["boost-link"]))
    )
    (defun UR_SCR|ScoreAqpoolLink:string (score-id:string)
        @doc "Reads aqpool-link from score row."
        (at "aqpool-link" (read SCR|T|Score score-id ["aqpool-link"]))
    )
    (defun UR_SCR|ScoreFvtLink:string (score-id:string)
        @doc "Reads fvt-link from score row."
        (at "fvt-link" (read SCR|T|Score score-id ["fvt-link"]))
    )
    (defun UR_SCR|ScoreTriplet:bool (score-id:string)
        @doc "Reads triplet flag from score row."
        (at "triplet" (read SCR|T|Score score-id ["triplet"]))
    )
    (defun UR_SCR|ScoreTripletId:string (score-id:string)
        @doc "Reads triplet-id from score row; BAR when score is not in any triplet."
        (at "triplet-id" (read SCR|T|Score score-id ["triplet-id"]))
    )
    (defun UR_SCR|ScoreDebBoost:bool (score-id:string)
        @doc "Reads deb-boost from score row."
        (at "deb-boost" (read SCR|T|Score score-id ["deb-boost"]))
    )
    (defun UR_SCR|ScoreDriftLocked:bool (score-id:string)
        @doc "Reads drift-locked from score row -- the permanent 'this score cannot drift' latch."
        (at "drift-locked" (read SCR|T|Score score-id ["drift-locked"]))
    )
    (defun UR_SCR|ScorePrecision:integer (score-id:string)
        @doc "Reads precision (decimal places for user score weights) from score row."
        (at "precision" (read SCR|T|Score score-id ["precision"]))
    )
    (defun UR_SCR|ScoreTotalBaseScore:decimal (score-id:string)
        @doc "Reads total-base-score from score row."
        (at "total-base-score" (read SCR|T|Score score-id ["total-base-score"]))
    )
    (defun UR_SCR|ScoreTotalBoostedScore:decimal (score-id:string)
        @doc "Reads total-boosted-score from score row."
        (at "total-boosted-score" (read SCR|T|Score score-id ["total-boosted-score"]))
    )
    (defun UR_SCR|ScoreTotalDebScore:decimal (score-id:string)
        @doc "Reads total-deb-score from score row."
        (at "total-deb-score" (read SCR|T|Score score-id ["total-deb-score"]))
    )
    (defun UR_SCR|ScoreTotalBaseDebScore:decimal (score-id:string)
        @doc "Reads total-base-deb-score (Σ base×deb) from score row (M3)."
        (at "total-base-deb-score" (read SCR|T|Score score-id ["total-base-deb-score"]))
    )
    (defun UR_SCR|ScoreTotalBoostedDebScore:decimal (score-id:string)
        @doc "Reads total-boosted-deb-score (Σ boost×deb) from score row (M3)."
        (at "total-boosted-deb-score" (read SCR|T|Score score-id ["total-boosted-deb-score"]))
    )
    (defun UR_SCR|ScoreNzsCount:integer (score-id:string)
        @doc "Reads nzs-count from score row."
        (at "nzs-count" (read SCR|T|Score score-id ["nzs-count"]))
    )
    (defun UR_SCR|ScoreVacateGeneration:integer (score-id:string)
        @doc "Reads vacate-generation from score row (vacate-v2 §5 lazy-invalidation counter)."
        (at "vacate-generation" (read SCR|T|Score score-id ["vacate-generation"]))
    )
    (defun UR_SCR|ScoreClass:integer (score-id:string)
        @doc "Reads score-class from score row."
        (at "score-class" (read SCR|T|Score score-id ["score-class"]))
    )
    (defun UR_SCR|ScoreLpDenominator:string (score-id:string)
        @doc "Reads lp-denominator from score row."
        (at "lp-denominator" (read SCR|T|Score score-id ["lp-denominator"]))
    )
    (defun UR_SCR|ScoreMxFrozen:decimal (score-id:string)
        @doc "Reads mx-frozen multiplier from score row."
        (at "mx-frozen" (read SCR|T|Score score-id ["mx-frozen"]))
    )
    (defun UR_SCR|ScoreMxSleeping:decimal (score-id:string)
        @doc "Reads mx-sleeping multiplier from score row."
        (at "mx-sleeping" (read SCR|T|Score score-id ["mx-sleeping"]))
    )
    (defun UR_SCR|ScoreMxHibernated:decimal (score-id:string)
        @doc "Reads mx-hibernated multiplier from score row."
        (at "mx-hibernated" (read SCR|T|Score score-id ["mx-hibernated"]))
    )
    (defun UR_SCR|ScoreSftEquality:bool (score-id:string)
        @doc "Reads sft-equality from score row."
        (at "sft-equality" (read SCR|T|Score score-id ["sft-equality"]))
    )
    (defun UR_SCR|SingleShareWeight:bool (score-id:string)
        @doc "Does nonce 1 -- the RAW SHARE of an equity collection -- carry weight on this score. \
            \ \
            \ EQUITY COLLECTIONS ONLY. Every score carries the field because the schema is one \
            \ shape, but it is consulted in exactly one place: the equity branch of \
            \ `URC_SignedBaseDeltaForDpsfStake`. true = a raw share counts its 1 share; false = it \
            \ counts nothing and only the package nonces 2-8 score. \
            \ \
            \ IT IS THE ONLY THING THAT CAN MAKE TWO SCORES OVER THE SAME COLLECTION DISAGREE. \
            \ CompanySharesTreasury counts raw shares; SnakesTreasury must count only aggregated \
            \ packages; both employ scores over the same equity asset. \
            \ \
            \ KEY-TESTED, AND THE DEFAULT IS THE WHOLE MIGRATION. The field was added 2026-11-10 to \
            \ a schema whose rows already exist, and NOTHING defaults an absent COLUMN -- not \
            \ `with-default-read`, which defaults an absent ROW, and not `try`, which does not \
            \ catch it at all (both measured; see REPL/modules/S1-UNCLAIMED.repl <<TX-S1-COL>> and \
            \ the 16h chain halt that taught it). Reading the row and testing `contains` is the \
            \ only form that survives. Absent reads TRUE, which is exactly how every score issued \
            \ before this field already behaves -- so no backfill transaction is needed and the \
            \ column is written the first time the flag is actually set."
        ;;READ THE ROW, THEN TEST FOR THE KEY. Do not bind it, do not `at` it, do not `try` it.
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
        @doc "Reads nft-score-model from score row."
        (at "nft-score-model" (read SCR|T|Score score-id ["nft-score-model"]))
    )
    (defun UR_SCR|ScoreScoreId:string (score-id:string)
        @doc "Reads score-id field from score row (row key should match)."
        (at "score-id" (read SCR|T|Score score-id ["score-id"]))
    )
    ;;
    (defun UCk_SleepStake:string (dpof-id:string nonce:integer)
        @doc "Key for SCR|T|SleepStake: dpof | nonce -- the same pair DPOF keys its own nonce data \
            \ by, because this records a fact about the LOCK and not about any staker or score."
        (concat [dpof-id BAR (int-to-str 10 nonce)])
    )
    (defun UR_SCR|SleepRemainingAtStake:decimal (dpof-id:string nonce:integer)
        @doc "The seconds this lock had left when it was staked, or 0.0 when nothing recorded it. \
            \ \
            \ ZERO IS THE SAFE DEFAULT, not a failure: it yields a multiplier of 1.0 -- the plain \
            \ rate -- so a nonce staked before this ledger existed, or one reached by some path \
            \ that never recorded a stake, gives back exactly what an unweighted stake would have \
            \ awarded. Erring toward 1.0 can only ever under-credit, never leave phantom weight."
        (with-default-read SCR|T|SleepStake (UCk_SleepStake dpof-id nonce)
            {"remaining-at-stake" : 0.0} {"remaining-at-stake" := r} r)
    )
    (defun URC_SCR|SleepingLegWeight:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal]
         cap-months:integer from-ledger:bool)
        @doc "The weight a set of sleeping/hibernating batches is worth: \
            \ Σ over nonces of `floor(amount × UC_MxForRemaining(...), precision)`. \
            \ \
            \ ONE FUNCTION FOR THREE QUESTIONS, which is the point. The stake asks what to \
            \ credit, the unstake asks what to give back, and the re-rate sweep asks what the \
            \ leg should contribute. If those were three expressions they could drift, and a \
            \ reversal that disagreed with its credit leaves the difference on the holder's base \
            \ forever as weight for a position nobody holds -- unrecoverably, once the position \
            \ is gone. \
            \ \
            \ `from-ledger` SELECTS THE CLOCK, AND ONLY THE CLOCK. False reads the batch's LIVE \
            \ remaining term (release-date minus now) and is what the STAKE uses; true reads the \
            \ term stamped at stake time in `SCR|T|SleepStake` and is what the UNSTAKE and the \
            \ SWEEP use. Those are genuinely different times and collapsing them would be wrong \
            \ in both directions -- a stake cannot read a stamp that does not exist yet, and a \
            \ reversal must not re-read a clock that has moved on. The RULE applied to them is \
            \ identical, and that is what makes a round trip net to zero. \
            \ \
            \ FLOORED PER NONCE, matching the ledger: each batch is a separate award at its own \
            \ rate, so each is rounded on its own. Flooring the total instead would make the \
            \ reversal disagree with the credit by up to (nonces - 1) units in the last place. \
            \ The SIGN is applied by the callers, outside the floor -- CT_SIGNED_FLOOR_NOTE."
        (let
            (
                ;;no DPOF modref here: the live-clock read moved into
                ;;`URC_SCR|LiveRemainingTerm`, which binds its own.
                (p:integer (UR_SCR|ScorePrecision score-id))
                ;;`mx-ceiling`, not `ceiling` -- the latter shadows a Pact native and the
                ;;loader refuses it outright.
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
        @doc "How much of a batch's lock is left RIGHT NOW: release-date minus block time. The \
            \ figure the STAKE weighs against, and the figure `XI_SleepStakeRecord` stamps in the \
            \ same transaction -- so what is credited and what is stored are the same number by \
            \ construction rather than by coincidence. \
            \ \
            \ A batch carrying NO metadata yields 0.0, i.e. the plain 1.0 rate: a weighting input \
            \ is the wrong place to abort a stake. A nonce that does not EXIST still aborts in \
            \ DPOF's reader, and that boundary is pinned by `[6.2.17]` <<TX-RERATE-03>> -- the \
            \ empty-metadata branch is for a nonce that exists carrying none, which is a \
            \ different thing."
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
        @doc "`URC_SCR|SleepingLegWeight` from the LEDGER -- what these slots were credited, and \
            \ therefore what an unstake must give back and what the sweep's target must contain. \
            \ Kept as a named wrapper because \"what is held\" is the question those two callers \
            \ are actually asking; the clock choice is an implementation detail of the answer."
        (URC_SCR|SleepingLegWeight score-id dpof-id nonces nonce-amounts cap-months true)
    )
    (defun URC_SCR|SleepingLegHeldMultiplier:decimal
        (score-id:string dpof-id:string nonce:integer cap-months:integer)
        @doc "The multiplier ALONE a single sleeping/hibernating batch earns, from the LEDGER \
            \ clock -- `UC_MxForRemaining` on its own, no amount folded in and no sum across \
            \ nonces. \
            \ \
            \ EXISTS BECAUSE THE BLENDED WEIGHT IS NOT INVERTIBLE: `URC_SCR|SleepingLegWeight` \
            \ floors `amount x multiplier` per nonce, and amount is almost never a round number, \
            \ so a caller that only has the blended figure (e.g. a display wanting to show \"this \
            \ batch earns 2.4x\" beside its amount) cannot recover the rate from it. A prior \
            \ private attempt at exactly this (`URC_DecayedMxForNonce`) was deleted 2026-10-10 \
            \ for being a SECOND implementation of the decay rule, not because the capability \
            \ wasn't wanted -- this one calls the same `UC_MxForRemaining` every weight reader \
            \ already calls, so there is still only one rule. \
            \ \
            \ HELD, NOT LIVE: matches `URC_SCR|SleepingLegHeldWeight`'s clock on purpose -- the \
            \ figure this explains IS the held (credited) weight, not some hypothetical live one \
            \ that would disagree with what the position is actually earning right now."
        (UC_MxForRemaining
            (if (= cap-months CT_HIBERNATE_MONTHS)
                (UR_SCR|ScoreMxHibernated score-id)
                (UR_SCR|ScoreMxSleeping score-id))
            (UR_SCR|SleepRemainingAtStake dpof-id nonce)
            cap-months)
    )
    (defun UR_U-SCR|UserScore:object{AcquisitionSchemasV12.SCR|UserSchema} (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads the EFFECTIVE full user score row from SCR|T|UserScore. Vacate-v2 §5 lazy invalidation: if \
            \ the row's stamped-generation is behind the score's current vacate-generation (a fast-vacate has \
            \ nuked this score since the row was written), the VALUE fields read as 0 (stale) while IDENTITY \
            \ (account/pool/score) is preserved; a fresh stake re-stamps the row live. Absent rows read as \
            \ zero via the UDC default. NOTE: honours vacate-generation via a second point read (SCR|T|Score) \
            \ — the read+select is deliberate; kept UR-named as an extended staleness-default of the with- \
            \ default-read. While no pool has been fast-vacated, stamped==current everywhere so this is inert."
        ;; 1] the score's current generation (safe default 0 when the score row is somehow absent)
        (let
            ((score-gen:integer
                (with-default-read SCR|T|Score score-id
                    {"vacate-generation" : 0} {"vacate-generation" := vg} vg)))
            (with-default-read SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id)
                ;; absent row: fresh zero stamped at the current generation (never stale)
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
                ;; 2] stale (row-gen < score-gen) -> zeroed values, identity preserved, re-stamped to current gen
                (if (< g score-gen)
                    (UDC_SCR|UserSchema 0.0 0.0 0.0 0.0 0.0 score-gen oa pid sid)
                    (UDC_SCR|UserSchema b bb d bd bbd g oa pid sid)))
        )
    )
    (defun UR_U-SCR|UserScoreBaseScore:decimal (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads base-score from user score row."
        (at "base-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBoostedScore:decimal (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads boosted-score from user score row."
        (at "boosted-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads deb-score from user score row."
        (at "deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBaseDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads base-deb-score (base×deb) from user score row (M3)."
        (at "base-deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreBoostedDebScore:decimal (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads boosted-deb-score (boost×deb) from user score row (M3)."
        (at "boosted-deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    ;; URC_U-SCR|UserScoreDebStale MOVED (2026-10-09) to sit directly after
    ;; URC_SingularUserScoreDeltaFromSignedUserBase, which it now delegates to. It cannot stay here:
    ;; Pact resolves within a module in definition order, and the function it calls is defined below.
    (defun UR_U-SCR|UserScoreOuronetAccount:string (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads ouronet-account from user score row."
        (at "ouronet-account" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScorePoolId:string (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads pool-id from user score row."
        (at "pool-id" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun UR_U-SCR|UserScoreScoreId:string (ouronet-account:string pool-id:string score-id:string)
        @doc "Reads score-id from user score row."
        (at "score-id" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
    )
    (defun URH_SCR|PoolScoreIdsWithHolders:[string] (pool-id:string)
        @doc "HEAVY (one select over SCR|T|UserScore). Every DISTINCT score-id that some account \
            \ still carries a NONZERO effective base for in pool-id, first-seen order. \
            \ \
            \ THE INPUT TO FINDING ORPHANS. Subtract the pool's EMPLOYED scores from this and what \
            \ is left are the (pool, score) pairs that still hold weight for a score the pool no \
            \ longer scores -- the rows `C_RevokeScore` could not clear, because the number of \
            \ holders is unbounded and clearing them is not one transaction's work. \
            \ \
            \ READ FROM THE SCORE TABLE AND NOT THE TRACKER, which is the point: a revoked score \
            \ has no tracker rows to find it by, and no pool slot either. The user-score ROWS are \
            \ the only surviving record that the pair ever existed, and they keep their own \
            \ `pool-id` and `score-id` -- so this is the one read that can still see them. \
            \ \
            \ EFFECTIVE, NOT STORED: filtered through `UR_U-SCR|UserScoreBaseScore`, which honours \
            \ `vacate-generation`, so rows a fast-vacate already retired read 0.0 and do not \
            \ appear. A drain must not resurrect a vacated row in order to zero it."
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
        @doc "HEAVY (one select over SCR|T|UserScore). Every account carrying a NONZERO EFFECTIVE \
            \ base on (pool-id, score-id), first-seen order. \
            \ \
            \ THE ONLY WAY TO SEE A ROW THE TRACKER CANNOT. Every sweep in this system enumerates \
            \ holders from the AQP POOL TRACKER, which means a user-score row whose position has \
            \ gone to zero while its base did not is invisible to all of them — nothing lists it, \
            \ so nothing can ever repair it. That state is reachable: `C_AddScore` writes a signed \
            \ delta against a score the holder never staked into, which is how a base below zero \
            \ was measured on the deployed chain. The back-fill unions this list with the tracker's \
            \ so an orphaned row is driven to its true target of 0.0 instead of being skipped. \
            \ \
            \ EFFECTIVE, NOT STORED: the filter reads through `UR_U-SCR|UserScoreBaseScore`, which \
            \ honours `vacate-generation`. A row a fast-vacate has already invalidated reads 0.0 and \
            \ is therefore NOT returned — a sweep must not resurrect what a vacate retired."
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
    ;;
    (defun UR_S-DEF|SFScore:object{AcquisitionSchemasV12.SCR|SF|Schema} (score-id:string dpsf-id:string nonce:integer)
        @doc "Reads full DPSF nonce score definition row."
        (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce))
    )
    (defun UR_S-DEF|SFScoreNonceScoreValue:decimal (score-id:string dpsf-id:string nonce:integer)
        @doc "Reads nonce-score-value from SF score row; returns 0.0 when the row is absent."
        (with-default-read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce)
            (UDC_SCR|SF|Schema 0.0 score-id dpsf-id nonce)
            {"nonce-score-value" := nonce-score-value}
            nonce-score-value
        )
    )
    (defun UR_S-DEF|SFScoreScoreId:string (score-id:string dpsf-id:string nonce:integer)
        @doc "Reads score-id from SF score row."
        (at "score-id" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["score-id"]))
    )
    (defun UR_S-DEF|SFScoreDpsfId:string (score-id:string dpsf-id:string nonce:integer)
        @doc "Reads dpsf-id from SF score row."
        (at "dpsf-id" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["dpsf-id"]))
    )
    (defun UR_S-DEF|SFScoreNonce:integer (score-id:string dpsf-id:string nonce:integer)
        @doc "Reads nonce key field from SF score row."
        (at "nonce" (read SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) ["nonce"]))
    )
    ;;
    (defun UR_N-DEF|NFTraitScore:object{AcquisitionSchemasV12.SCR|NF|TraitSchema} (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Reads full trait-mode NF score definition row."
        (read SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitScoreValue:decimal (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Reads trait-score-value from SCR|T|NF|TraitScore row."
        (at "trait-score-value" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreScoreId:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Reads score-id from SCR|T|NF|TraitScore row."
        (at "score-id" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreDpnfId:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Reads dpnf-id from SCR|T|NF|TraitScore row."
        (at "dpnf-id" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitKey:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Reads trait-key from SCR|T|NF|TraitScore row."
        (at "trait-key" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    (defun UR_N-DEF|NFTraitScoreTraitValue:string (score-id:string dpnf-id:string trait-key:string trait-value:string)
        @doc "Reads trait-value from SCR|T|NF|TraitScore row."
        (at "trait-value" (UR_N-DEF|NFTraitScore score-id dpnf-id trait-key trait-value))
    )
    ;;
    (defun UR_N-DEF|NFClassScore:object{AcquisitionSchemasV12.SCR|NF|ClassSchema} (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        @doc "Reads full class-mode NF score definition row."
        (read SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreTraitScoreValue:decimal (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        @doc "Reads trait-score-value (class weight) from SCR|T|NF|ClassScore row."
        (at "trait-score-value" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreScoreId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        @doc "Reads score-id from SCR|T|NF|ClassScore row."
        (at "score-id" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreDpnfId:string (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        @doc "Reads dpnf-id from SCR|T|NF|ClassScore row."
        (at "dpnf-id" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    (defun UR_N-DEF|NFClassScoreNonceClass:integer (score-id:string dpnf-id:string dpnf-nonce-class:integer)
        @doc "Reads dpnf-nonce-class from SCR|T|NF|ClassScore row."
        (at "dpnf-nonce-class" (UR_N-DEF|NFClassScore score-id dpnf-id dpnf-nonce-class))
    )
    ;;
    (defun UR_S-DEF-REV|SFDefRevision:object{AcquisitionSchemasV12.SCR|SF|DefRevision} (score-id:string dpsf-id:string)
        @doc "Reads SF definition revision row for (score-id, dpsf-id)."
        (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id))
    )
    (defun UR_S-DEF-REV|SFDefRevisionRevisionNonce:integer (score-id:string dpsf-id:string)
        @doc "Reads revision-nonce from SF def-revision row; returns 0 when row is absent."
        (with-default-read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id)
            (UDC_SCR|SF|DefRevision 0 score-id dpsf-id)
            {"revision-nonce" := revision-nonce}
            revision-nonce
        )
    )
    (defun UR_S-DEF-REV|SFDefRevisionScoreId:string (score-id:string dpsf-id:string)
        @doc "Reads score-id from SF def-revision row."
        (at "score-id" (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) ["score-id"]))
    )
    (defun UR_S-DEF-REV|SFDefRevisionDpsfId:string (score-id:string dpsf-id:string)
        @doc "Reads dpsf-id from SF def-revision row."
        (at "dpsf-id" (read SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) ["dpsf-id"]))
    )
    ;;
    (defun UR_N-DEF-REV|NFDefRevision:object{AcquisitionSchemasV12.SCR|NF|DefRevision} (score-id:string dpnf-id:string)
        @doc "Reads NF definition revision row for (score-id, dpnf-id)."
        (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id))
    )
    (defun UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce:integer (score-id:string dpnf-id:string)
        @doc "Reads global-revision-nonce; returns 0 when row is absent."
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"global-revision-nonce" := global-revision-nonce}
            global-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionTraitRevisionNonce:integer (score-id:string dpnf-id:string)
        @doc "Reads trait-revision-nonce; returns 0 when row is absent."
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"trait-revision-nonce" := trait-revision-nonce}
            trait-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionClassRevisionNonce:integer (score-id:string dpnf-id:string)
        @doc "Reads class-revision-nonce; returns 0 when row is absent."
        (with-default-read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id)
            (UDC_SCR|NF|DefRevision 0 0 0 score-id dpnf-id)
            {"class-revision-nonce" := class-revision-nonce}
            class-revision-nonce
        )
    )
    (defun UR_N-DEF-REV|NFDefRevisionScoreId:string (score-id:string dpnf-id:string)
        @doc "Reads score-id from NF def-revision row."
        (at "score-id" (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) ["score-id"]))
    )
    (defun UR_N-DEF-REV|NFDefRevisionDpnfId:string (score-id:string dpnf-id:string)
        @doc "Reads dpnf-id from NF def-revision row."
        (at "dpnf-id" (read SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) ["dpnf-id"]))
    )
    ;;
    (defun UR_SCR|Triplet:object{AcquisitionSchemasV12.SCR|Triplet} (triplet-id:string)
        @doc "Reads full triplet bundle row."
        (read SCR|T|Triplet triplet-id)
    )
    (defun UR_SCR|TripletBronzeScoreId:string (triplet-id:string)
        @doc "Reads bronze-score-id from triplet row."
        (at "bronze-score-id" (read SCR|T|Triplet triplet-id ["bronze-score-id"]))
    )
    (defun UR_SCR|TripletSilverScoreId:string (triplet-id:string)
        @doc "Reads silver-score-id from triplet row."
        (at "silver-score-id" (read SCR|T|Triplet triplet-id ["silver-score-id"]))
    )
    (defun UR_SCR|TripletGoldenScoreId:string (triplet-id:string)
        @doc "Reads golden-score-id from triplet row."
        (at "golden-score-id" (read SCR|T|Triplet triplet-id ["golden-score-id"]))
    )
    (defun UR_SCR|TripletCategory:string (triplet-id:string)
        @doc "Reads triplet-category from triplet row."
        (at "triplet-category" (read SCR|T|Triplet triplet-id ["triplet-category"]))
    )
    (defun UR_SCR|TripletId:string (triplet-id:string)
        @doc "Reads triplet-id from triplet row (identity check)."
        (at "triplet-id" (read SCR|T|Triplet triplet-id ["triplet-id"]))
    )
    (defun UR_SCR|TripletTrueTriplet:bool (triplet-id:string)
        @doc "Reads true-triplet flag (boost-anchored bundle) from triplet row."
        (at "true-triplet" (read SCR|T|Triplet triplet-id ["true-triplet"]))
    )
    (defun URC_TripletExists:bool (triplet-id:string)
        @doc "True when SCR|T|Triplet row exists (with-default-read; no keys scan)."
        (with-default-read SCR|T|Triplet triplet-id
            (UDC_SCR|Triplet BAR BAR BAR BAR BAR false)
            { "bronze-score-id" := bronze-score-id }
            (!= bronze-score-id BAR)
        )
    )
    (defun URC_ScoreExists:bool (score-id:string)
        @doc "PureV39 — true when a SCR|T|Score row exists. The SINGULAR twin of \
            \ URC_TripletExists, and it did not exist before this round: every reader of that \
            \ table is a bare `read`, so nothing could ASK whether a score was there without \
            \ aborting if it was not. \
            \ \
            \ It is needed wherever a score id arrives from OUTSIDE and a validator must give \
            \ its own refusal rather than Pact's. `UEV_AgencyMatchesTemplate` is the first such \
            \ caller: told a score-entity id that names nothing, it reached \
            \ UR_SCR|ScoreAqpoolLink and answered \
            \   \"No value found in table ouronet-ns.AQP-SCORE_SCR|T|Score for key: NOSUCH…\" \
            \ in place of the sentence admission had written for exactly that input. \
            \ \
            \ `try`-based rather than `with-default-read`, matching RPS.URC_MultipletFamilyExists: \
            \ a defaulting read needs a full default row, and this needs no field at all -- only \
            \ whether the row answers."
        (let
            (
                (trial (try false (read SCR|T|Score score-id)))
            )
            (if (= (typeof trial) "bool") false true)
        )
    )
    ;;<=========================================================================>
    ;; SCORE-ENTITY SHAPE, ANSWERED ONCE (PureV39)
    ;;
    ;; A score ENTITY is either a TRIPLET (three bundled rungs) or a SINGLE score, and before
    ;; this round every consumer that cared asked the question by hand -- four of them in the
    ;; DSA delegation path alone, each hardcoding `triplet`:
    ;;
    ;;   RPS   FVT|XE>ADMIT-DELEGATION   read bronze/silver/golden, authority on SILVER
    ;;   RPS   XE_AdmitDelegationMember  three XE_CreateFvtLink calls, type pinned to TRIPLET
    ;;   DSA   C_AdmitAgency             reuse index keyed off SILVER's aqpool
    ;;   DSA   UEV_AgencyMatchesTemplate anchor rung chosen inline
    ;;
    ;; OWNER RULING, 2026-11-24: "triplet was a case of our current vault design ... But triplet
    ;; is not the only allowed. it can be single, doublet, triplet, quadruplet, whatever, but the
    ;; point is all agencies must have the same asset same template employed."
    ;;
    ;; FOUR HAND-WRITTEN BRANCHES WOULD BE FOUR THINGS TO KEEP IN STEP, and the symptom of drift
    ;; is not a crash: it is a single-score agency that is admitted but whose fvt-link is never
    ;; written, or whose authority is checked against the wrong score. So the shape lives HERE,
    ;; in the module that owns SCR|T|Triplet and SCR|T|Score, and the consumers ask.
    ;;
    ;; DOUBLETS AND QUADRUPLETS DO NOT EXIST, and that is a contract limit rather than an
    ;; omission in these four functions: CT_SCORE_MODEL_SINGLE (1) and CT_SCORE_MODEL_TRIPLET (3)
    ;; are the only entity types, `SCR|Triplet` has exactly three NAMED slots, and
    ;; `SCR|ScoreEntityModel` exactly three sub-model fields. Arbitrary N is a schema and table
    ;; redesign across SCORE, RPS and FVT. These readers return a LIST precisely so that the
    ;; consumers above do not have to change again if that day comes.
    ;;<=========================================================================>
    (defun URC_ScoreEntityExists:bool (score-entity-id:string)
        @doc "True when <score-entity-id> names EITHER an issued triplet or an issued single \
            \ score. The question a validator must ask before any other, because every other \
            \ reader of these two tables is a bare read."
        (or (URC_TripletExists score-entity-id) (URC_ScoreExists score-entity-id))
    )
    (defun URC_ScoreEntityType:integer (score-entity-id:string)
        @doc "CT_SCORE_MODEL_TRIPLET (3) for an issued triplet, CT_SCORE_MODEL_SINGLE (1) \
            \ otherwise. NOTE the asymmetry: a id naming NOTHING answers 1, because the triplet \
            \ table is the only one consulted. Callers that must distinguish \"single\" from \
            \ \"absent\" use URC_ScoreEntityExists -- do not read a 1 here as proof of existence."
        (if (URC_TripletExists score-entity-id)
            CT_SCORE_MODEL_TRIPLET
            CT_SCORE_MODEL_SINGLE
        )
    )
    (defun URC_ScoreEntityAnchorId:string (score-entity-id:string)
        @doc "THE RUNG THAT CARRIES THE AUTHORITY: a triplet's owner and aqpool link live on \
            \ SILVER; a single score carries its own. Every ownership and pool question about \
            \ an entity resolves through this one id, so the two shapes share one code path. \
            \ Answers the id unchanged for anything that is not an issued triplet."
        (if (URC_TripletExists score-entity-id)
            (UR_SCR|TripletSilverScoreId score-entity-id)
            score-entity-id
        )
    )
    (defun URC_ScoreEntityMemberIds:[string] (score-entity-id:string)
        @doc "The score ids an entity is made of -- [bronze silver golden] for a triplet, \
            \ [score-id] for a single. The set an admission must fvt-link, and the set it must \
            \ first find unlinked. A LIST rather than three readers so a consumer written \
            \ against it is already correct for any future arity."
        (if (URC_TripletExists score-entity-id)
            [ (UR_SCR|TripletBronzeScoreId score-entity-id)
              (UR_SCR|TripletSilverScoreId score-entity-id)
              (UR_SCR|TripletGoldenScoreId score-entity-id) ]
            [score-entity-id]
        )
    )
    (defun URC_ScoreEntityFvtLinksAllBar:bool (score-entity-id:string)
        @doc "True when EVERY member score of the entity is still unlinked to any FVT. \
            \ \
            \ `fold (and)` over a MAPPED list is safe here where it is a trap elsewhere: \
            \ `fold` does not short-circuit, so every element is evaluated -- and every element \
            \ is a read of a row whose existence the caller has already established via \
            \ URC_ScoreEntityExists. Nothing in the list can abort on a missing row."
        (fold (and) true
            (map (lambda (sid:string) (= (UR_SCR|ScoreFvtLink sid) BAR))
                 (URC_ScoreEntityMemberIds score-entity-id)))
    )
    (defun URC_ModelCollectableId:string (model-id:string)
        @doc "THE ASSET A MODEL SCORES, for either shape. A SINGLE model names its collectable \
            \ directly; a TRIPLET model stores BAR and names it on its BRONZE sub-model \
            \ (00_AQP-SCHEMAS: \"single: the DPSF id the definition scores. triplet: BAR\"). \
            \ \
            \ That asymmetry was spelled out inline in two places -- TS02-C3's CC_IssueAgency, \
            \ to tell the pool which asset it is for, and DSA's UEV_AgencyMatchesTemplate, to \
            \ tell an agency whether it stands on the right one. Two copies of a rule where one \
            \ decides what gets BUILT and the other decides what gets ACCEPTED is the pairing \
            \ that must not drift: they would disagree by admitting a thing they had just made."
        (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
            (at "collectable-id" (UR_SCR|ScoreEntityModel model-id))
            (at "collectable-id" (UR_SCR|ScoreEntityModel
                (at "bronze-model-id" (UR_SCR|ScoreEntityModel model-id))))
        )
    )
    (defun URC_ModelScoreClass:integer (model-id:string)
        @doc "The score class a model's scores carry, from the same rung URC_ModelCollectableId \
            \ reads -- a TRIPLET model's own score-class is 0 and means nothing."
        (if (= (UR_SCR|ModelEntityType model-id) CT_SCORE_MODEL_SINGLE)
            (at "score-class" (UR_SCR|ScoreEntityModel model-id))
            (at "score-class" (UR_SCR|ScoreEntityModel
                (at "bronze-model-id" (UR_SCR|ScoreEntityModel model-id))))
        )
    )
    (defun URC_ModelMemberScoreIds:[string] (model-id:string agency-name:string)
        @doc "The score ids C_IssueScoreFromModel WILL mint for <agency-name> under <model-id>: \
            \ [<name>] for a single model, [<name>Bronze <name>Silver <name>Golden] for a \
            \ triplet. Needed BEFORE the factory runs, because the pool must employ each score \
            \ and C_AddScore takes ids. \
            \ \
            \ IT IS A SECOND COPY OF THE FACTORY'S NAMING RULE and there is no way to make it \
            \ the first: the factory mints from per-rung SUB-MODELS this reader has no use for, \
            \ so sharing one list would mean returning a shape neither caller wants. Kept in \
            \ the SAME FILE as the factory so the two are read together, and pinned against it \
            \ by assertion for BOTH shapes rather than by construction -- `dsa-grand-tour` \
            \ <<GT-12c>>. A naming rule that drifts here does not abort: it employs the pool \
            \ with ids nothing minted, and the agency opens with scores no delegator can reach."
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
        @doc "The score-ENTITY id C_IssueScoreFromModel will return for <agency-name>: the one \
            \ score id for a single model, UC_ComputeTripletId of the three for a triplet. \
            \ Derived from URC_ModelMemberScoreIds, so the entity id and the ids the pool \
            \ employs cannot be computed from different naming rules."
        (let ((ids:[string] (URC_ModelMemberScoreIds model-id agency-name)))
            (if (= (length ids) 1)
                (at 0 ids)
                (UC_ComputeTripletId (at 0 ids) (at 1 ids) (at 2 ids))
            )
        )
    )
    (defun URC_TripletCategoryForClass:string (score-class:integer)
        @doc "Maps score-class to triplet-category band: LP | VAULT_TF | TREASURY_SF_NF | INVALID."
        (cond
            ((= score-class 0) "LP")
            ((or (= score-class 1) (= score-class 2)) "VAULT_TF")
            ((or (= score-class 3) (= score-class 4)) "TREASURY_SF_NF")
            "INVALID"
        )
    )
    (defun URC_TripletCategoryMatchesFvtClass:bool (triplet-category:string fvt-class:integer)
        @doc "FVT admission: LP↔0, VAULT_TF↔1, TREASURY_SF_NF↔2."
        (or
            (and (= triplet-category "LP") (= fvt-class 0))
            (or
                (and (= triplet-category "VAULT_TF") (= fvt-class 1))
                (and (= triplet-category "TREASURY_SF_NF") (= fvt-class 2))
            )
        )
    )
    (defun URC_IsTrueTriplet:bool (id0:string id1:string id2:string)
        @doc "True when exactly one score has BAR boost-link and the other two boost-link to that score id (boost-anchored / lane-ready bundle)."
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
        @doc "SFT non-equal mode (POINT READS only — no stake-path scan): revision-nonce 0 => 0; else per staked \
            \ nonce point-read its SF definition score via UR_S-DEF|SFScoreNonceScoreValue (0.0 when the nonce is \
            \ undefined) x fragment scale (0.001 for negative/fragment nonces, else 1.0) x nonce-amount, summed. \
            \ Auxiliary of URC_SignedBaseDeltaForDpsfStake; bounded by the staked-nonce count."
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
        @doc "NFT score model 0 only: sum_i amount_i × full nonce score. Uses DPDC-S URC_N|Score — the CANONICAL \
            \ full score of a nonce, which already applies the Set-class score-multiplier (set nonces, DPDC #15H), \
            \ the -1.0 unscored sentinel, and the fragment (/1000) scaling for negative nonces. Floored at 0 (L7 \
            \ #19) as a backstop so an unscored/negative result never contributes negative stake weight. (A set \
            \ nonce staked to a model-1/-1 score is unaffected — those never read the native score.)"
        (let
            (
                (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
                ;;
                (l1:integer (length nonces))
            )
            (fold
                (lambda (acc:decimal idx:integer)
                    (let
                        (
                            (n:integer (at idx nonces))
                            (q:integer (at idx nonce-amounts))
                            ;; DPDC #15H: URC_N|Score is the FULL score (raw × set-class multiplier, + sentinel +
                            ;; fragment /1000), so a Set nonce is scored with its multiplier applied. L7 #19 floor:
                            ;; clamp to 0 so an unscored/negative result never yields negative stake weight.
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
        @doc "NFT model 1 (#FP0 — POINT READS only, no stake-path scan): global-revision-nonce 0 => 0. Else per \
            \ staked nonce: class-part point-reads the nonce's class def (with-default-read => 0; 0 when class-rev 0); \
            \ trait-part reads the (score,dpnf) TraitKeys aggregate once, then for each defined key the nonce carries \
            \ point-reads its (key,value) trait def (with-default-read => 0; 0 when trait-rev 0). base = class + trait, \
            \ fragment-scaled (/1000) on negative nonces, x amount. Bounded by staked-nonce count x distinct-trait-keys. \
            \ Auxiliary of URC_SignedBaseDeltaForDpnfStake."
        (let
            (
                (g:integer (UR_N-DEF-REV|NFDefRevisionGlobalRevisionNonce score-id dpnf-id))
            )
            (if (= g 0)
                0.0
                (let
                    (
                        (ref-DPDC:module{DpdcV4} DPDC)
                        ;;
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
    ;; RETIRED from the Level-1 base path (audit H1 / fix #7): LP score is now the stable LP AMOUNT, not this
    ;; reserve-dependent value. No callers remain. Kept pending the Level-2 decision (LP-SCORING-REDESIGN.md §6.3
    ;; G1): relocate to FVT inject-time valuation, or remove. Do NOT reintroduce it into per-user scoring.
    (defun URC_LpAmountToLpDenominatorEquivalent:decimal
        (lp-id:string lp-amount:decimal lp-denominator:string)
        @doc "Class-0: maps staked LP amount into lp-denominator token units (e.g. OURO). \
            \ Pro-rata break via SWPL against current SWP reserves for the pair behind native lp-id; \
            \ F|/Z| stripped by URC_StakeLpTokenToNativeLpDptf. Pair must list lp-denominator (UEV_LpStakeScoreContext)."
        (if (= lp-amount 0.0)
            0.0
            (let
                (
                    (ref-SWP:module{SwapperV5} SWP)
                    (ref-SWPL:module{SwapperLiquidityV4} SWPL)
                    ;;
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
        @doc "SWP|LP rows use native LP DPTF ids; S|, W|, P| native LP prefixes pass through \
            \ unchanged. \
            \ \
            \ BOTH F| (FROZEN) AND Z| (SLEEPING) ARE RESOLVED VIA THE REAL LINK, NOT A PREFIX \
            \ STRIP. Neither special leg's id is \"F|\"/\"Z|\" + the native id -- each is a \
            \ SEPARATELY minted token with its own independently block-hash-derived suffix \
            \ (confirmed on a live pair: native `...LP-6D_MJJXmhuz3`, frozen \
            \ `F|...LP-_MYr9VcKUkBx`, sleeping `Z|...LP-jGB01kZvL4bh` -- three different \
            \ suffixes). `drop 2 lp-id` matches no real DPTF/DPOF for a genuine special leg, for \
            \ either prefix. Live proof for Z|: staking the frozen leg of a real pool was \
            \ refused with \"Invalid dptf-id: leg does not match pool canonical asset\" (the \
            \ F| case, fixed first); fixing only that left the Z| case to abort differently one \
            \ call later, with \"No value found in table ... SWP|LP for key: Z|...\" -- this \
            \ function's own `drop 2` output never being a real key in that table either. \
            \ DEFECT-LEDGER. \
            \ \
            \ Both now resolve through a REAL bidirectional link instead: `frozen-link` \
            \ (`DPTF::UR_Frozen`) is written both ways by `DPTF::XE_UpdateSpecialTrueFungible`'s \
            \ `XI_UpdateFrozen`, the same lookup `URCv_CoreDptf` already uses in reverse. \
            \ `sleeping-link` turns out to ALSO be written both ways -- just in two DIFFERENT \
            \ functions of the SAME name in two DIFFERENT modules, which is what hid it: \
            \ `DPTF::XE_UpdateSleeping` writes the native row's forward pointer (dptf -> dpof), \
            \ while `DPOF::XI_UpdateSleeping` separately writes the DPOF's OWN row with the \
            \ reverse pointer (dpof -> dptf) in the exact same transaction. So `DPOF::UR_Sleeping \
            \ lp-id` (NOT `DPTF::UR_Sleeping`, a different function on a different module that \
            \ only goes forward) IS the native parent -- already proven in exactly this role by \
            \ `URC_StakeOrtoFungibleDpofMatchesPool` (`03_AQP.pact`), which reads the identical \
            \ link to admit a sleeping leg onto a class-0/1 pool."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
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
        @doc "Signed base delta (score precision) for one DPTF LP stake leg; shared by LP-stake cap and XE forwarder. \
            \ Level-1 = LP AMOUNT x mx (audit H1 / fix #7): the user's score is the STABLE staked LP amount, NOT its \
            \ fluctuating STOA value — so a full unstake reverses exactly and nets to 0 (no negative base, no clamp). \
            \ STOA valuation happens only at FVT inject (Level-2), never stored here. lp-id kept for signature stability."
        (let
            (
                (mxlp:decimal (if native-or-frozen 1.0 (UR_SCR|ScoreMxFrozen score-id)))
                (raw-weight:decimal (* lp-amount mxlp))
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            ;;SIGN OUTSIDE THE FLOOR, AND THIS IS NOT COSMETIC -- see CT_SIGNED_FLOOR_NOTE.
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    ;;`URC_DecayedMxForNonce` and `URC_SleepingMxForNonce` WERE HERE and are gone (2026-10-10).
    ;;They were the stake side's private copy of the weighting rule -- derive a batch's multiplier
    ;;from the LIVE metadata -- while the unstake and the re-rate sweep read
    ;;`URC_SCR|SleepingLegHeldWeight`, which derives it from the stored term. Two implementations
    ;;of one rule, agreeing only for as long as nobody changed either, and the owner's ruling that
    ;;hibernation uses a FLAT multiplier is exactly the change that would have split them.
    ;;Deleted rather than left unused: an unreferenced weighting function in a sovereign module is
    ;;an invitation to call it, and calling it is how the two sides drift apart again.
    (defun URC_SignedBaseDeltaForOrtoLpStake:decimal
        (score-id:string lp-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        @doc "Signed user-base delta for one sleeping-orto LP leg. Level-1 = Σ over batches of \
            \ AMOUNT x that batch's OWN multiplier (audit H1 / fix #7 keeps the stable staked amount, \
            \ NOT STOA value, so a full unstake nets to 0). STOA valuation is Level-2 only. \
            \ PER NONCE, AND IT WAS NOT. This summed every nonce-amount FIRST and applied one \
            \ `mx-sleeping` to the total, which is structurally incapable of expressing what sleeping \
            \ now means: a position is a set of batches with DIFFERENT maturities, and a nonce is not \
            \ splittable, so each one earns its own rate. Collapsing them first did not merely lose \
            \ precision — it discarded the input the rate depends on before the rate was computed. \
            \ lp-id kept for signature stability."
        ;;ONE EXPRESSION FOR BOTH DIRECTIONS, and that is what guarantees a round trip nets to
        ;;zero. This used to compute the credit here from the LIVE multiplier
        ;;(`URC_SleepingMxForNonce`) while the unstake read `URC_SCR|SleepingLegHeldWeight` --
        ;;two implementations of one rule, agreeing only while nobody changed either. They were
        ;;about to stop agreeing: hibernation went FLAT on 2026-10-10, and this side would have
        ;;carried on decaying it. The difference would have stayed on the holder's base forever
        ;;as weight for a position nobody holds.
        ;;
        ;;THE LEDGER ROW EXISTS BY THE TIME THIS RUNS -- `XI_SleepStakeRecord` is called FIRST by
        ;;the writers, which is a deliberate reorder. It stamps `diff-time(release-date, now)`,
        ;;exactly the figure the live reader derived, so the number is unchanged; what changed is
        ;;that there is now a single place it comes from. Per-nonce flooring and the
        ;;sign-outside-the-floor rule (CT_SIGNED_FLOOR_NOTE) both live in that function now.
        ;;THE CLOCK FOLLOWS THE DIRECTION, and getting this wrong is the single most expensive
        ;;mistake available in this file. A STAKE is priced from the LIVE remaining term -- the
        ;;commitment being made now -- and `XI_SleepStakeRecord` stamps that same figure. An
        ;;UNSTAKE must reverse THE STAMP, never the live clock, because by the time a position
        ;;comes out its lock has run down: reversing at today's rate gives back LESS than was
        ;;credited and strands the difference on the holder's base forever, as weight for a
        ;;position nobody holds. Owner's instruction: "no more no less".
        ;;
        ;;THIS WAS BRIEFLY COLLAPSED INTO ONE CLOCK and `[6.4]` <<TX-AQP-CL06>> caught it within
        ;;the hour: a 5.0 batch credited at the 2.0 ceiling reversed at 1.0 and left exactly 5.0
        ;;behind. The rule is shared (`UC_MxForRemaining`); the clock is not, and must not be.
        (* (URC_SCR|SleepingLegWeight
               score-id lp-id nonces nonce-amounts CT_SLEEP_MONTHS (not direction))
           (if direction 1.0 -1.0))
    )
    (defun URC_SignedBaseDeltaForDptfStake:decimal
        (score-id:string dptf-id:string dptf-amount:decimal native-or-frozen:bool direction:bool)
        @doc "Signed base delta (score precision) for one class-1 DPTF stake leg; same mx rule as URC_SignedBaseDeltaForDptfLpStake (native vs frozen). \
            \ Shared by SCR|XE>UPDATE-STAKE-DPTF and XI_1|UpdateScoreDataForTrueFungible."
        (let
            (
                (mx:decimal (if native-or-frozen 1.0 (UR_SCR|ScoreMxFrozen score-id)))
                (raw-weight:decimal (* dptf-amount mx))
                (p:integer (UR_SCR|ScorePrecision score-id))
            )
            ;;SIGN OUTSIDE THE FLOOR, AND THIS IS NOT COSMETIC -- see CT_SIGNED_FLOOR_NOTE.
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForDpofStake:decimal
        (score-id:string dpof-id:string nonces:[integer] nonce-amounts:[decimal] direction:bool)
        @doc "Signed base delta for class-2 native DPOF leg: sum(nonce-amounts) × 1.0 at score precision. Shared by SCR|XE>UPDATE-STAKE-DPOF."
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
            ;;SIGN OUTSIDE THE FLOOR, AND THIS IS NOT COSMETIC -- see CT_SIGNED_FLOOR_NOTE.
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
        @doc "Signed base delta for one SPECIAL DPOF leg (sleeping `Z|` or hibernating `H|`), at \
            \ score precision. \
            \ \
            \ SLEEPING is duration-weighted: Σ over batches of AMOUNT × that batch's own rate, \
            \ `mx-sleeping` as a ceiling reached only at the full 300-month term. The batch is \
            \ held under POOL CUSTODY until it matures, so the rate prices the term committed. \
            \ \
            \ HIBERNATION is FLAT -- `mx-hibernated` exactly, whatever the term (owner ruling \
            \ 2026-10-10). A hibernating position may be unstaked at any moment with no penalty, \
            \ and leaving hibernation itself already costs a decaying burn fee, so the holder has \
            \ paid for that freedom elsewhere; weighting them down for it would charge twice. \
            \ \
            \ IT DELEGATES RATHER THAN RE-SPELLING EITHER RULE. `URC_SCR|SleepingLegHeldWeight` \
            \ is what the unstake and the re-rate sweep read, so the stake must use the same \
            \ expression or the reversal can disagree with the credit -- unrecoverably, once the \
            \ position is gone. The split lives there, keyed on `cap-months`."
        (let
            (
                ;;`p` and the ceiling moved INTO `URC_SCR|SleepingLegHeldWeight` with the rest of
                ;;the weighting; binding them here as well would resolve two reads for nothing and
                ;;invite a second, divergent formula to grow around them.
                (cap-months:integer
                    (if sleeping-or-hibernating CT_SLEEP_MONTHS CT_HIBERNATE_MONTHS)
                )
            )
            ;;PER NONCE, AND IT WAS NOT -- the identical defect the class-0 sleeping LP leg carried.
            ;;This read `sum-amounts x mx-ceiling`: every batch collected the FULL ceiling no matter
            ;;how little time it had left, so a holder could hibernate for one day, stake, and earn
            ;;the rate a hundred-year commitment pays. The sum is now taken AFTER weighting,
            ;;because a nonce is not splittable and each batch therefore earns its own rate;
            ;;collapsing the amounts first discarded the input the rate depends on before the
            ;;rate was computed. The old `sum-amounts` binding is gone with it.
            ;;FLOORED PER NONCE, for the same reason as the sleeping LP leg: the awarded-weight
            ;;ledger records each slot separately, so the base must move by the same Sum of
            ;;floor() the ledger stores. See URC_SignedBaseDeltaForOrtoLpStake.
            ;;SIGN OUTSIDE THE FLOOR -- see CT_SIGNED_FLOOR_NOTE.
            ;;THE STAKE READS THE SAME FUNCTION THE UNSTAKE WILL. It used to compute the weight
            ;;here with `URC_DecayedMxForNonce`, which was a second copy of the rule and so free
            ;;to drift from the reversal -- and it DID drift the moment hibernation went flat:
            ;;this side would still have decayed it while the other side did not, and the
            ;;difference would have stayed on the holder's base forever as weight for a position
            ;;nobody holds. One expression, two directions.
            ;;
            ;;THE LEDGER ROW IS WRITTEN AFTER THIS, in the same transaction
            ;;(`XI_SleepStakeRecord`), and that ordering is what makes the delegation exact: the
            ;;reader defaults a missing row to 0.0 remaining, which for sleeping yields the plain
            ;;1.0 rate -- the same figure the live metadata gives for a batch with nothing left --
            ;;and for hibernation the term is not read at all. So the credit computed here and the
            ;;weight read back later are the same number by construction.
            ;;CLOCK FOLLOWS DIRECTION -- see the sleeping-LP sibling for why, and for the test
            ;;that caught it. `cap-months` carries which instrument this is, so the
            ;;flat-vs-decaying split stays decided in one place.
            (*
                (URC_SCR|SleepingLegWeight
                    score-id dpof-id nonces nonce-amounts cap-months (not direction))
                (if direction 1.0 -1.0))
        )
    )
    (defun URCx_EquityShareRawWeight:decimal
        (single-share-unit:decimal dpsf-id:string nonces:[integer] nonce-amounts:[integer])
        @doc "Share-weighted raw weight for an EQUITY (shareholder) collection: sum_i amount_i x the \
            \ SHARE VALUE of nonce_i, read LIVE from EQUITY. \
            \ \
            \ WHY THIS IS COMPUTED AND NOT DEFINED. An equity collection's nonce 1 is a raw share and \
            \ nonces 2-8 are package tiers worth `tcs-in-millions x [100 200 500 1000 2000 5000 10000]` \
            \ shares each, where `tcs-in-millions` is the collection's TOTAL nonce-1 supply over a \
            \ million. A tier therefore keeps its PERCENTAGE meaning and changes its ABSOLUTE share \
            \ value whenever the company's share count moves. \
            \ \
            \ AND TODAY IT CANNOT MOVE. Stated plainly because the opposite was written here first and \
            \ was wrong: C_IssueShareholderCollection mints exactly 1,000,000 nonce-1 shares and grants \
            \ <role-add-quantity> to <dpdc> ALONE; the only two paths that use it \
            \ (EQUITY::XI_MakePackageShares / XI_ConvertPackageShares) credit PACKAGE nonces, never \
            \ nonce 1, and Make/Break route shares through <dpdc> as ESCROW rather than minting -- \
            \ which is why URC_CombineCapacity reads 400,000 and not 450,000 after a 100,000-share \
            \ Make. So URC_SharesPerMillion is [100 200 500 1000 2000 5000 10000] on every equity \
            \ collection in existence, and a stored table would not be stale YET. \
            \ \
            \ TWO REASONS TO COMPUTE ANYWAY. The variable share count is a STATED REQUIREMENT (owner, \
            \ 2026-10-07, 'as the company increases or decreases shares'), and the point of deriving \
            \ NOW is that adding EQUITY's own share-issuance path later must not force a re-settling \
            \ of every score already issued -- which is exactly the migration a stored table would \
            \ demand, silently, on rows nobody would think to re-read. And present-tense, independent \
            \ of any future: a definition table has to be WRITTEN, per score x per collection x per \
            \ nonce, and every one of those writes is a chance to enter a wrong number -- the failure \
            \ mode the Bloodshed/Nosferatu/Bunnies settling round spent a day on. There is nothing \
            \ here to write. \
            \ \
            \ WEIGHT IS IN SHARES, so packaging is weight-NEUTRAL: 500 raw shares and one tier-3 \
            \ package are the same stake, which is the property that makes the score fair across \
            \ holders who package differently. \
            \ \
            \ POINT READS ONLY -- one EQUITY read per staked nonce, no scan, so this stays URC-light \
            \ like its two siblings. Nonces 2-8 map to tiers 1-7; anything else scores 0 rather than \
            \ aborting, because an equity collection cannot have other nonces and a stake path is the \
            \ wrong place to discover that it does. \
            \ \
            \ NONCE 1 -- THE RAW SHARE -- IS WORTH `single-share-unit`, PASSED IN. It is 1.0 when the \
            \ employing score has `single-share-weight` true and 0.0 when it does not, and the SCORE \
            \ is what decides: CompanySharesTreasury counts raw shares, SnakesTreasury counts only \
            \ aggregated packages, and both weigh the SAME collection. \
            \ \
            \ IT IS A PARAMETER RATHER THAN A SCORE READ so this stays a pure `URCx_` compute over \
            \ its arguments -- no table read inside a per-nonce fold, no dependence on the score row \
            \ existing, and the two cases are directly testable by passing 1.0 and 0.0. The caller, \
            \ `URC_SignedBaseDeltaForDpsfStake`, resolves it once from the score."
        (let
            (
                (ref-EQUITY:module{EquityV7} EQUITY)
                ;;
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
        @doc "Signed base delta for class-3 DPSF (score precision). THREE branches, and the first is \
            \ decided by the ASSET rather than by the score: \
            \ \
            \   EQUITY collection -> URCx_EquityShareRawWeight, the live share value. \
            \   sft-equality true -> UCx_StakeEqualNativeUnitRawWeight, every unit counts 1. \
            \   sft-equality false -> URCx_SfStakeDefinitionWeightedRawWeight (revision 0 => 0; else \
            \                        per-nonce point-read, undefined nonce => 0). \
            \ \
            \ WHICH BRANCH is still keyed on the ASSET, deliberately: a shareholder collection is \
            \ weighted in SHARES and there is no way to issue a score that weights it any other way. \
            \ That part has not changed and should not. \
            \ \
            \ CORRECTED 2026-11-10 -- this paragraph used to continue `keying it on a score field \
            \ would have made the correct behaviour something an operator must remember`, and used \
            \ that to argue the equity branch should carry NO score setting at all. The argument \
            \ assumed one collection means one weighting. It does not. CompanySharesTreasury counts \
            \ RAW SHARES; SnakesTreasury must count only AGGREGATED PACKAGES; both employ scores over \
            \ the SAME equity collection. An asset-keyed rule cannot express that, so `single-share- \
            \ weight` now decides whether nonce 1 carries its share -- the one score setting the \
            \ equity branch reads, and the only thing that can make two scores over one collection \
            \ disagree. Everything else about the branch stays asset-decided. \
            \ All three branches are point-read/compute only — statically light (URC), no stake-path scan."
        (let
            (
                (ref-EQUITY:module{EquityV7} EQUITY)
                ;;
                (sft-equality:bool (UR_SCR|ScoreSftEquality score-id))
                (raw-weight:decimal
                    (if (ref-EQUITY::URC_IzEquitySemiFungible dpsf-id)
                        ;;THE SCORE'S OWN ANSWER FOR THE RAW SHARE, resolved HERE so the fold
                        ;;above stays a pure compute over its arguments (URCx_, no table read).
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
            ;;SIGN OUTSIDE THE FLOOR, AND THIS IS NOT COSMETIC -- see CT_SIGNED_FLOOR_NOTE.
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    (defun URC_SignedBaseDeltaForDpnfStake:decimal
        (score-id:string dpnf-id:string nonces:[integer] nonce-amounts:[integer] direction:bool)
        @doc "Signed base delta for class-4 DPNF (score precision): model -1 uses UCx_StakeEqualNativeUnitRawWeight; \
            \ model 0 uses URCx_DpnfModelZeroDpdcNativeRawWeight; model 1 uses URCx_DpnfModelOneScrDefinitionRawWeight. \
            \ All three are point-read/compute only — statically light (URC), no stake-path scan (#FP0)."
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
            ;;SIGN OUTSIDE THE FLOOR, AND THIS IS NOT COSMETIC -- see CT_SIGNED_FLOOR_NOTE.
            (* (floor raw-weight p) (if direction 1.0 -1.0))
        )
    )
    ;; URC_NFClassScoreFromRows / URC_NFTraitScoreFromRows (searched the selected def-row lists) REMOVED (#FP0) —
    ;; the model-1 weight now point-reads class + trait scores directly, so there are no row-lists to search.
    (defun URC_HubsFirstScoreIds:[string] (score-ids:[string])
        @doc "Reorders a pool's employed score-ids so every HUB (boost-link = BAR) is applied before any \
            \ ADDITIVE SATELLITE, preserving relative order within each group. \
            \ ADDED 2026-10-09, and the defect it closes is an ordering one. A satellite's boost is computed \
            \ against the HUB's user base, read from the hub's row — so whether that row has already absorbed \
            \ the stake being processed decides the answer. The order came from `URC_PoolActiveScoreIds`, which \
            \ is documented as 'primary through septenary order': the pool's SLOT order, chosen by whoever \
            \ configured the pool and unrelated to which leg is the hub. Hub early meant the satellite saw the \
            \ post-stake base, hub late meant it saw the pre-stake one, and nothing anywhere stated which. \
            \ Making hubs strictly first means the hub base a satellite reads is ALWAYS the post-stake base, so \
            \ `base-for-boost` can be that figure outright instead of trying to anticipate it."
        (+ (filter (lambda (sid:string) (=  (UR_SCR|ScoreBoostLink sid) BAR)) score-ids)
           (filter (lambda (sid:string) (!= (UR_SCR|ScoreBoostLink sid) BAR)) score-ids))
    )
    (defun URC_SingularUserScoreDeltaFromSignedUserBase:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta}
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        @doc "Core singular user-score step: from one signed user-base delta already at score precision (e.g. LP weight × mx after URC_SignedBaseDeltaForDptfLpStake / URC_SignedBaseDeltaForOrtoLpStake / URC_SignedBaseDeltaForDptfStake / DPOF|DPSF|DPNF stake URC_*), \
            \ compute new user base/boosted/deb, nz-delta, and global deltas. When boost-link ≠ BAR and boost-class-link ≠ BAR (foreign anchor + ANK promile), \
            \ user base-score is always 0: the foreign row owns canonical base, and this row is an ADDITIVE BOOSTING SATELLITE — its boost part is the FOREIGN \
            \ base × this score's own aggregate promile, and deb multiplies that part (README_SCORE.md). Otherwise user base is ob + signed. \
            \ OWNER RULING 2026-10-08: no foreign-base subtraction. The pre-M3 'store only the surplus over the foreign base' rule was arithmetically dead \
            \ — boosted/deb clamped to 0 unless prom x deb > 1000 permille — so every satellite read 0. See DEFECT-LEDGER true-triplet entry."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                ;;
                (scr:object{AcquisitionSchemasV12.SCR|Schema} (UR_SCR|Score score-id))
                (p:integer (at "precision" scr))
                (bcl:string (at "boost-class-link" scr))
                (bl:string (at "boost-link" scr))
                (db-boost:bool (at "deb-boost" scr))
                ;;
                (old-u:object{AcquisitionSchemasV12.SCR|UserSchema} (UR_U-SCR|UserScore ouronet-account pool-id score-id))
                (ob:decimal (at "base-score" old-u))
                (obb:decimal (at "boosted-score" old-u))
                (od:decimal (at "deb-score" old-u))
                (od-bd:decimal (at "base-deb-score" old-u))
                (od-bbd:decimal (at "boosted-deb-score" old-u))
                ;;
                (local-base-raw:decimal (floor (+ ob signed-user-base-delta) p))
                (foreign-boost-base:bool 
                    ;; boost-link ≠ self: enforced at SCR|C>CREATE-BOOST-LINK-SCORE (boost-score-id must differ from score-id).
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
                ;;ALLOCATION-GATED, V80. `prom` and `deb` used to be read UNCONDITIONALLY, which
                ;;is what made every holder's stored deb-score drift the instant either input moved
                ;;out of band -- and therefore what forced a 2.1M-gas scan before every inject.
                ;;They now apply ONLY to entities the account has ALLOCATED. An unallocated entity
                ;;takes prom 0.0 and deb 1.0: not boosted, which is a VALUE, not a failure.
                ;;Because the allocation is bounded, every allocated row can be refreshed eagerly
                ;;when an input moves -- so nothing can be stale and nothing needs detecting.
                (entity-id:string (URC_ScoreEntityIdOf score-id))
                (prom:decimal
                    (if (or (= bcl BAR)
                            (not (URC_BoostAllocated ouronet-account bcl entity-id)))
                        0.0
                        (ref-ANK::UR_UB|AggregatePromile ouronet-account bcl)
                    )
                )
                ;; AN ADDITIVE SATELLITE BOOSTS OFF THE HUB'S BASE, FULL STOP.
                ;; This read `(floor (+ foreign-base-ref signed-user-base-delta) p)` — the hub's stored base
                ;; plus THIS score's own stake delta — which tried to anticipate a hub row that had not been
                ;; written yet. Two things were wrong with it. It double-counted whenever the hub was applied
                ;; FIRST (measured in `[6.4]`: hub base 400, boost base 500, a 50-permille booster paying 25
                ;; instead of 20), and even hub-LAST it added the SATELLITE's delta, which is the LP weight times
                ;; the SATELLITE's multiplier — a different scale from the hub's whenever the two multipliers
                ;; differ. `URC_HubsFirstScoreIds` now guarantees the hub is written first, so the stored
                ;; figure IS the post-stake base and no anticipation is needed. Owner's arithmetic, 2026-10-08:
                ;; "10% out of 100 is 10 bronze score times 2x deb means 20 bronze score".
                (base-for-boost:decimal
                    (if (= bl BAR)
                        local-base-raw
                        (if (= bcl BAR)
                            local-base-raw
                            foreign-base-ref
                        )
                    )
                )
                ;; M3: boost is ADDITIVE. boosted-score is the boost PART (base×promile/1000), not a replacement
                ;; of base; deb is the alpha-omega end multiplier on the (base + boost) sum. So the final weight is
                ;; deb-score = (base + boost)×deb — base is never dropped. As of 2026-10-08 this is the ONLY path:
                ;; the foreign-boost-link branch no longer subtracts the foreign base (it double-subtracted, because
                ;; boost-part is ALREADY the increment), so an additive satellite stores foreign-base×prom/1000×deb.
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
                ;; Additive-satellite rows need NO special case: new-user-base-score is already 0 for them, so
                ;; normal-pre-deb = boost-part = foreign-base×prom/1000 and normal-deb = that × Elite-DEB. Exactly
                ;; the owner's model: "staking an LP gives 0 in a satellite without the necessary booster present".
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
                ;; M3 decomposition: split the final deb-score into base×deb and boost×deb. boosted-deb absorbs
                ;; the rounding so base-deb + boosted-deb == deb-score exactly (works for the foreign-surplus case
                ;; too, where new-user-base-score = 0 ⇒ base-deb = 0, boosted-deb = the whole surplus deb-score).
                (new-user-base-deb-score:decimal
                    (if db-boost
                        (floor (* new-user-base-score (ref-DALOS::UR_Elite-DEB ouronet-account)) p)
                        new-user-base-score))
                (new-user-boosted-deb-score:decimal (- new-user-deb-score new-user-base-deb-score))
                (delta-global-base-deb-score:decimal (- new-user-base-deb-score od-bd))
                (delta-global-boosted-deb-score:decimal (- new-user-boosted-deb-score od-bbd))
            )
            (UDC_SCR|SingularUserScoreDelta
                ;; 1 — User base-score after update: 0 when foreign boost-link + boost-class (additive satellite); else floor(ob + signed, p).
                new-user-base-score
                ;; 2 — User boosted = the boost PART (base-for-boost×prom/1000); for an additive satellite that base is the FOREIGN one.
                new-user-boosted-score
                ;; 3 — User deb column (final = (base+boost)×deb); for an additive satellite base is 0, so it is boost×deb.
                new-user-deb-score
                ;; 3b/3c — M3 decomposition of the deb column: base×deb and boost×deb (sum to deb-score).
                new-user-base-deb-score
                new-user-boosted-deb-score
                ;; 4 — Change to SCR|T|Score.nzs-count: -1 if user went from any non-zero triple to all zeros, +1 if reverse, else 0.
                nz-delta
                ;; 5 — Amount to add to SCR|T|Score.total-base-score (new user base − previous user base), floored at score precision in XI.
                delta-global-base-score
                ;; 6 — Amount to add to SCR|T|Score.total-boosted-score (new user boosted − previous user boosted).
                delta-global-boosted-score
                ;; 7 — Amount to add to SCR|T|Score.total-deb-score (new user deb − previous user deb).
                delta-global-deb-score
                ;; 7b/7c — Amounts to add to SCR|T|Score.total-base-deb-score / total-boosted-deb-score.
                delta-global-base-deb-score
                delta-global-boosted-deb-score
            )
        )
    )
    (defun URC_U-SCR|UserScoreDebStale:bool (ouronet-account:string pool-id:string score-id:string)
        @doc "Staleness: true when the stored deb-score is not what the LIVE rates would produce right now. \
            \ Only deb-boost scores can go stale (deb doesn't apply otherwise). Point reads only, no scan. \
            \ WIDENED 2026-10-09, AND IT WAS A REAL HOLE. It used to compare the stored deb-score against \
            \ `(base + STORED boosted) x live-Elite-DEB` — reading the stored boost while recomputing only the \
            \ tier. So it detected a DEB change and was BLIND to a BOOSTER change: revoke or re-price an anchor \
            \ and the affected rows kept a boosted-score computed at the old promile, with nothing reporting \
            \ them stale and `XE_RefreshUserScoreDeb` no-opping on them. \
            \ That hole was MASKED for true triplets, because their lane weights read the promile live — so the \
            \ stale row was never the thing being paid from. Making lanes read the stored deb-scores (2026-10-08) \
            \ removed the mask and `[6.2.7] TX-SWEEP01` failed immediately: total-lane-weight did not refold \
            \ after a sweep, 220 -> 220. The defect was older than the change that exposed it. \
            \ It now asks the ONE function that decides what a row should hold, with a zero base delta. Comparing \
            \ against a reimplementation of that formula is what let the two drift apart in the first place, so \
            \ there is deliberately no second copy of it here. \
            \ THE SHORT-CIRCUIT ALSO HAD TO WIDEN, and this is the half that actually bit. It was \
            \ `(not ScoreDebBoost)` alone — 'only deb-boost scores can go stale' — which is false for any score \
            \ carrying a BOOSTER CLASS, because its boost part moves when the booster does whether or not a tier \
            \ multiplies it. `[6.2.7] TX-SWEEP01` is exactly that score: SilverSnakePower has deb-boost FALSE and \
            \ a booster class, and after the sweep dropped its promile 100 -> 0 it still held boosted 20 against \
            \ base 200 while reporting FRESH. A row is incapable of drifting only when NEITHER input can move it: \
            \ no tier AND no booster class, leaving a base that is rewritten by the stake that changes it."
        (if (and (not (UR_SCR|ScoreDebBoost score-id))
                 (= (UR_SCR|ScoreBoostClassLink score-id) BAR))
            false
            (!= (at "deb-score" (UR_U-SCR|UserScore ouronet-account pool-id score-id))
                (at "new-user-deb-score"
                    (URC_SingularUserScoreDeltaFromSignedUserBase ouronet-account pool-id score-id 0.0)))
        )
    )

    (defun URC_StakeScoreDeltaIgnisUnit:decimal (score-id:string)
        @doc "IGNIS for one score row update in stake phase 2.3]: flat ignis|biggest per score + surcharges: \
            \ +ignis|biggest if deb-boost enabled; +ignis|biggest if boost-class-link ≠ BAR; +ignis|biggest if boost-link ≠ BAR; \
            \ +2×ignis|biggest if score-class 0 (LP)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
        @doc "Internal: TF stake ico4 — one employed score row IGNIS (URC_StakeScoreDeltaIgnisUnit). \
            \ IGNIS interactor = AQP|SC_NAME (pool vault receiver)."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
        @doc "True when dpof-id is sleeping (Z|) or hibernating (H|) orto leg — selects SCR|XE>UPDATE-STAKE-DPOF-SPECIAL vs native DPOF."
        (contains (take 2 dpof-id) ["Z|" "H|"])
    )
    (defun URC_OrtoDpofUsesSleepingMultiplier:bool (dpof-id:string)
        @doc "True for Z| legs (mx-sleeping); false for H| legs (mx-hibernated). Native dpof-id is unused on non-special path."
        (not (= (take 2 dpof-id) "H|"))
    )
    ;;
    (defun URC_ScoreEntityModelExists:bool (model-id:string)
        @doc "True when a score-entity model row exists."
        (with-default-read SCR|T|ScoreEntityModel model-id {"model-id" : BAR} {"model-id" := m} (!= m BAR))
    )
    (defun UR_SCR|ScoreEntityModel:object{AcquisitionSchemasV12.SCR|ScoreEntityModel} (model-id:string)
        @doc "Reads the full score-entity model row."
        (read SCR|T|ScoreEntityModel model-id)
    )
    (defun UR_SCR|ModelEntityType:integer (model-id:string)
        @doc "Reads a model's entity-type (single = 1 | triplet = 3)."
        (at "entity-type" (read SCR|T|ScoreEntityModel model-id ["entity-type"]))
    )
    ;; [URH] heavy-read
    ;;
    ;;
    ;; Reads follow schema order: (1) SCR|Schema (2) SCR|UserSchema (3) SCR|SF|Schema (4) SCR|NF|TraitSchema (5) SCR|NF|ClassSchema (6) SF DefRevision (7) NF DefRevision
    ;;
    (defun URH_SCR|AllScoreIds:[string] ()
        @doc "Returns all row keys from SCR|T|Score."
        (keys SCR|T|Score)
    )
    ;;
    ;; DEFINITION INSPECTION (slots 3-7 above). A score carries NO asset-id of its own —
    ;; identity is Score -> aqpool-link -> Pool -> asset-id (SCR|Schema @doc). What a score
    ;; DOES carry is a set of per-asset weight definitions, keyed (score-id, asset-id, ...).
    ;; Nothing enumerated them, so an owner could not read back what they had written, and a
    ;; definition written against the wrong asset-id is INVISIBLE: it is structurally valid,
    ;; it never errors, and an undefined nonce scores 0 rather than failing. These five make
    ;; that set readable.
    ;;
    ;; IN THE INTERFACE (AcquisitionScoresV2, 2026-10-06) so AQP-POOL can reach them by modref.
    ;; They started module-only -- the only consumer was the UI, which reads them as a TOP-LEVEL
    ;; client dot-call, and the interface bump would have forced a lockstep redeploy of all ten
    ;; modules naming V1 just to ship a read-only view. Two things changed that: the canon sweep
    ;; redeploys those ten anyway, so the cascade became free; and AQP-POOL now needs
    ;; URH_SCR|ScoreDefined* to refuse employing a score whose definitions name a different asset
    ;; (UEV_ScoreDefinitionsMatchPoolAsset), which a dot-call could not do -- it would pin this
    ;; module's hash and abort with "hash not blessed" on the next upgrade (REPL/tools/_dotpin.py).
    ;;
    ;;3] SCR|SF|Schema — the per-nonce weight table for one (score, DPSF) pair.
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV12.SCR|SF|Schema}]
        (score-id:string dpsf-id:string)
        @doc "Returns every SCR|T|SF|Score row for <score-id> and <dpsf-id>, ascending by nonce. \
            \ Empty list = no definition written for that pair. Note an ABSENT nonce is not the \
            \ same as a zero one to a reader, but IS the same at stake time: \
            \ URCx_SfStakeDefinitionWeightedRawWeight scores an undefined nonce as 0."
        (sort ["nonce"]
            (select SCR|T|SF|Score
                (and?
                    (where "score-id" (= score-id))
                    (where "dpsf-id" (= dpsf-id))
                )
            )
        )
    )
    ;;4] SCR|NF|TraitSchema — the trait weight table for one (score, DPNF) pair (model 1).
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|TraitSchema}]
        (score-id:string dpnf-id:string)
        @doc "Returns every SCR|T|NF|TraitScore row for <score-id> and <dpnf-id>, ordered by \
            \ trait-key then trait-value. Only consulted when nft-score-model = 1; a trait-key \
            \ no staked nonce carries contributes nothing, so this is the list to compare \
            \ against the collection's real metadata."
        (sort ["trait-key" "trait-value"]
            (select SCR|T|NF|TraitScore
                (and?
                    (where "score-id" (= score-id))
                    (where "dpnf-id" (= dpnf-id))
                )
            )
        )
    )
    ;;5] SCR|NF|ClassSchema — the nonce-class weight table for one (score, DPNF) pair (model 1).
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV12.SCR|NF|ClassSchema}]
        (score-id:string dpnf-id:string)
        @doc "Returns every SCR|T|NF|ClassScore row for <score-id> and <dpnf-id>, ascending by \
            \ dpnf-nonce-class. Class 0 = all native NFTs; >0 = a specific AQP-ANK set class."
        (sort ["dpnf-nonce-class"]
            (select SCR|T|NF|ClassScore
                (and?
                    (where "score-id" (= score-id))
                    (where "dpnf-id" (= dpnf-id))
                )
            )
        )
    )
    ;;6] SCR|SF|DefRevision — which DPSF collections this score has defined weights for.
    (defun URH_SCR|ScoreDefinedSemiFungibles:[string] (score-id:string)
        @doc "Returns the DPSF-IDs for which <score-id> holds any SF definition. This is the \
            \ answer to 'what assets did I define this score against?' — the score itself \
            \ names none. Compare against the employing pool's asset-id: any id here that is \
            \ not the pool's canonical asset is a DEAD definition."
        (map (at "dpsf-id")
            (select SCR|T|SF|DefRevision ["dpsf-id"]
                (where "score-id" (= score-id))
            )
        )
    )
    ;;7] SCR|NF|DefRevision — which DPNF collections this score has defined weights for.
    (defun URH_SCR|ScoreDefinedNonFungibles:[string] (score-id:string)
        @doc "Returns the DPNF-IDs for which <score-id> holds any NF trait or class definition. \
            \ Same dead-definition comparison as the SF reader above."
        (map (at "dpnf-id")
            (select SCR|T|NF|DefRevision ["dpnf-id"]
                (where "score-id" (= score-id))
            )
        )
    )
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
    (defun URCi_IssueScore:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string])
        @doc "IGNIS cost for the 5 score-issue ops: the issue-score deterrence PLUS the op's \
            \ component cost, konto = the new score's owner. One component key is EXACT here \
            \ because all five (Liquidity/TrueFungible/OrtoFungible/SemiFungible/NonFungible) \
            \ are 28.0; if they ever diverge this reader must take the op key, as the anchor \
            \ reader does."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_IssueTrueFungibleScore" "issue-score")
                owner-konto (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueScoreStoa:decimal ()
        @doc "STOA cost for score-issue: the deterrence expressed in DOLLARS, converted at the live \
            \ STOA price by UC_StoaPrice (issue-score = $10 => 100 STOA). Previously read the raw \
            \ 'smart' usage price (0.02), a pre-rehaul STOA amount that was never \
            \ dollar-denominated and so ignored the peg entirely."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UC_StoaPrice "issue-score")
        ))
    (defun URCi_RotateOwnership:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_RotateScoreOwnership on the (pre-rotate) score owner \
            \ — deter(auth) + components, like every other module's RotateOwnership."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_RotateScoreOwnership" "auth")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_Control:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_ControlScore on the score owner — deter(setup) + \
            \ components, like every other module's Control."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_ControlScore" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_CreateScoreBoostClassLink — deter(setup) + components. \
            \ SETUP tier: linking a score to a boost class is a configuration change. NOTE the \
            \ asymmetry with revoke-boost (500, owner-priced) — if creating a link should carry \
            \ its own deterrent, that is an owner call, not a convention one."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CreateScoreBoostClassLink" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_CreateScoreBoostLink — deter(setup) + components."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CreateScoreBoostLink" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_SetSingleShareWeight — deter(setup) + components."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_SetSingleShareWeight" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_EnableDebBoost — deter(setup) + components."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_EnableDebBoost" "setup")
                (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator} (score-id:string)
        @doc "Cost preview for AQP-SCR|C_LockScoreDrift — deter(setup) + components."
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
        @doc "Cost preview for AQP-SCR|C_SetDebSlot — deter(small) + components."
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
        @doc "Cost preview for AQP-SCR|C_SetBoostSlot — deter(small) + components."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_SetBoostSlot" "small")
                ouronet-account (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (silver-score-id:string output:[string])
        @doc "GAS|ISSUE-TRIPLET, konto = the silver score's owner."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_IssueTriplet" "issue-triplet")
                (UR_SCR|ScoreOwnerKonto silver-score-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string nonces:[integer])
        @doc "IGNIS = |nonces| x UsagePrice('ignis|big'), konto = score owner."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV5} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length nonces)) (r::UC_IgnisLeg "tier-big")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string trait-keys:[string])
        @doc "IGNIS = |trait-keys| x UsagePrice('ignis|biggest'), konto = score owner."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV5} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length trait-keys)) (r::UC_IgnisLeg "tier-biggest")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string dpnf-nonce-classes:[integer])
        @doc "IGNIS = |nonce-classes| x UsagePrice('ignis|biggest'), konto = score owner."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (d:module{OuronetDalosV5} DALOS)
            )
            (r::UDC_ConstructOutputCumulator (* (dec (length dpnf-nonce-classes)) (r::UC_IgnisLeg "tier-biggest")) (UR_SCR|ScoreOwnerKonto score-id) (r::URC_IsVirtualGasZero) [])
        ))
    (defun URCi_IssueScoreModel:object{IgnisCollectorV4.OutputCumulator}
        (op-key:string patron:string output:[string])
        @doc "Shared by IssueSingleScoreModel / IssueScoreFromModel: same issue-score-model \
            \ deterrence, but their component costs DIFFER (16 vs 69), so the caller passes its \
            \ TALOS OP KEY. CombineTripletScoreModel split off to URCi_CombineTripletModel \
            \ (owner-priced 100, 2026-09-05)."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice op-key "issue-score-model")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_CombineTripletModel:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string])
        @doc "Owner-priced (2026-09-05) combine-triplet deter (100 ignis) via the central IGNIS \
            \ IG|DETER map — split from URCi_IssueScoreModel so the shared 500 tier stays put."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-SCR|C_CombineTripletScoreModel" "combine-triplet")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    ;;{5.4}  Validate [UEV/CAP]
    ;; [UEV] enforce
    (defun UEV_LpStakeScoreContext
        (ouronet-account:string pool-id:string score-id:string lp-id:string)
        @doc "LP stake paths: standard account exists; score class 0; aqpool-link equals pool-id; native LP row whose pair lists lp-denominator."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-SWP:module{SwapperV5} SWP)
                ;;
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
        @doc "Class-1 DPTF (non-LP) stake paths: account exists and is non-principal; aqpool-link equals pool-id; score-class 1. \
            \ Pool asset-id vs staked dptf-id is validated in AQP-POOL before composing this module's XE_* (see SCR|XE>UPDATE-STAKE-DPTF @doc)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "Class-2 DPOF (non-LP) stake paths: account exists and is non-principal; aqpool-link equals pool-id; score-class 2. \
            \ Pool asset-id vs staked dpof-id is validated in AQP-POOL before composing this module's XE_* (see SCR|XE>UPDATE-STAKE-DPOF @doc)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "SPECIAL DPOF (`Z|` / `H|`) stake paths: account exists and is non-principal; \
            \ aqpool-link equals pool-id; score-class is 1 OR 2. \
            \ \
            \ SEPARATE FROM `UEV_DpofStakeScoreContext`, which pins class 2 exactly and is right \
            \ to: a NATIVE DPOF can only ever be an aqp-class-2 pool's own asset. A special leg \
            \ is the other shape -- `URC_StakeOrtoFungibleDpofMatchesPool` admits `Z|`/`H|` \
            \ satellites on aqp-class 1, and `UEV_AddScorePoolAndScore` forces a pool's scores to \
            \ share its class, so the score reaching this is class 1. Class 2 stays accepted \
            \ because the sibling rule has always named it, even though class-2 admission \
            \ refuses special legs today -- narrowing it to 1 would encode an admission rule in \
            \ the wrong module. \
            \ \
            \ CLASS 0 NEVER ARRIVES HERE: a sleeping LP leg is written by \
            \ `XI_1|UpdateScoreDataForOrtoFungibleLP`, which has its own context validator. \
            \ Keeping 0 out is deliberate -- an LP score reaching the special writer would weigh \
            \ an LP amount against `mx-sleeping` without the LP denominator, which is a different \
            \ number that nothing would report."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "Class-3 DPSF (semi-fungible) stake paths: account exists and is non-principal; aqpool-link equals pool-id; score-class 3. \
            \ Pool asset-id vs staked dpsf-id is validated in AQP-POOL before composing this module's XE_* (see SCR|XE>UPDATE-STAKE-DPSF @doc)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "Class-4 DPNF (non-fungible) stake paths: account exists and is non-principal; aqpool-link equals pool-id; score-class 4. \
            \ Pool asset-id vs staked dpnf-id is validated in AQP-POOL before composing this module's XE_* (see SCR|XE>UPDATE-STAKE-DPNF @doc)."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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
        @doc "Validates inputs for NF score definition issuance. Dispatches to UEV_NonFungibleScoreDefinitionTrait or \
            \ UEV_NonFungibleScoreDefinitionSet after UEV_IzNonFungibleScoreDefinitionTraitBranch. score-id supplies precision."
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
        @doc "True when caller selected trait-mode: non-empty trait-keys and empty dpnf-nonce-classes. \
            \ Enforces exactly one active branch (trait xor set)."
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
        @doc "Trait-mode NF score definition validation: first-nonce metadata, list alignment, trait-value bounds, score precision."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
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
                                    (>= trait-score-value 0.0)   ;; L7 #19: forbid negative NF trait scores (mangles rewards)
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
        @doc "SF score-definition shape validation: score row exists under its own id, sft-equality \
            \ is false (per-nonce weights are only legal then), nonce/value lists are non-empty and \
            \ aligned, and no input nonce exceeds the collection's nonces-used. \
            \ \
            \ EXTRACTED FROM SCR|C>ISSUE-SF-SCORE-DEFINITION, 2026-10-06 (StoicSyntax 2.16.1). It was \
            \ a raw `enforce (fold (and) true [...])` sitting inline in the capability. The NF side \
            \ already factored the identical shape into UEV_NonFungibleScoreDefinition* -- so the SF \
            \ path was the deviation, and this makes the two agree. Behaviour and message are \
            \ unchanged: the same five predicates, the same string, the same reads in the same order, \
            \ which matters because [6.5]_AQP-INFO.repl is fixture-free and PINS the aborts these \
            \ shared readers raise on a nonexistent score."
        (let
            (
                (ref-U|INT:module{OuronetIntegersV2} U|INT)
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-EQUITY:module{EquityV7} EQUITY)
                ;;
                (l1:integer (length nonces))
                (l2:integer (length nonce-score-values))
            )
            ;;AN EQUITY COLLECTION HAS NO DEFINABLE WEIGHTS, so writing some is refused rather than
            ;;stored. Its nonces are weighted by LIVE share value in
            ;;URC_SignedBaseDeltaForDpsfStake, which branches on the asset and never consults this
            ;;table -- so rows written here would validate, cost the fee, and be read by nothing.
            ;;That is the exact dead-definition shape this system keeps producing, and here it is
            ;;preventable: the asset alone decides, so the refusal needs no judgement.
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
        @doc "Set-mode NF score definition validation: nonce-class list vs class-score-values alignment, bounds vs UR_SetClassesUsed, precision."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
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
                                    (>= v 0.0)   ;; L7 #19: forbid negative NF set-class scores (mangles rewards)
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
    ;;{5.5}  Write [W]
    ;; [WW]  whole-row write — ALLOCATION, V80
    (defun WW_DebAllocation:string
        (ouronet-account:string row:object{AcquisitionSchemasV12.SCR|DebAllocation})
        @doc "Upsert the whole DEB allocation row. WHOLE-row on purpose: every caller derives the \
            \ row from the flat 50-slot list, where `active` is recounted, so a partial update \
            \ could not keep that count honest."
        (require-capability (SECURE))
        (write SCR|T|DebAllocation ouronet-account row)
    )
    (defun WW_BoostAllocation:string
        (ouronet-account:string boost-class-id:string
         row:object{AcquisitionSchemasV12.SCR|BoostAllocation})
        @doc "Upsert the whole boost allocation row for one class."
        (require-capability (SECURE))
        (write SCR|T|BoostAllocation (UCk_BoostAllocation ouronet-account boost-class-id) row)
    )
    ;; [W]   write
    ;; Nine blocks — one per deftable (table order). Within each block: WI → WW → WU → WU2+ (only when needed).
    ;; WU lists every schema field: defun when used; comment when [.], select key, or mutates via WW_*.
    ;;
    (defun WI_Score:string
        (score-id:string row:object{AcquisitionSchemasV12.SCR|Schema})
        @doc "Insert SCR|T|Score full row (issue only)."
        (require-capability (SECURE))
        (insert SCR|T|Score score-id row)
    )
    ;; WW_Score — not used: issue path is WI_Score; other paths use WU_*.
    (defun WU_Score|OwnerKonto:string
        (score-id:string owner-konto:string)
        @doc "Update owner-konto on SCR|T|Score."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"owner-konto": owner-konto})
    )
    (defun WU2_Score|Control:string
        (score-id:string can-upgrade:bool can-change-owner:bool)
        @doc "Update can-upgrade and can-change-owner on SCR|T|Score."
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    (defun WU_Score|DebBoost:string
        (score-id:string)
        @doc "Set deb-boost true on SCR|T|Score (irreversible)."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"deb-boost": true})
    )
    (defun WU_Score|SingleShareWeight:string
        (score-id:string flag:bool)
        @doc "Set single-share-weight on SCR|T|Score. REVERSIBLE, unlike deb-boost -- the gate is \
            \ that the score must be empty, not that the move is one-way."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"single-share-weight": flag})
    )
    (defun WU_Score|DriftLocked:string
        (score-id:string)
        @doc "Set drift-locked true on SCR|T|Score (irreversible)."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"drift-locked": true})
    )
    (defun WU_Score|SleepStake:string (dpof-id:string nonce:integer remaining-at-stake:decimal)
        @doc "Record the time a lock had left at the moment it was staked. require SECURE."
        (require-capability (SECURE))
        (write SCR|T|SleepStake (UCk_SleepStake dpof-id nonce)
            {"remaining-at-stake" : remaining-at-stake})
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Score|SleepStake
    (defun XI_SleepStakeRecord:string (dpof-id:string nonces:[integer] direction:bool)
        @doc "On a STAKE, stamp each nonce with the time its lock has left right now. On an \
            \ unstake, do nothing at all. \
            \ \
            \ THE ASYMMETRY IS THE WHOLE DESIGN. Every employed score reverses against these rows \
            \ in the same transaction, so clearing them on unstake would leave whichever score ran \
            \ second reading 0.0 and giving back the wrong amount -- a bug that would only appear \
            \ on pools with more than one score. Leaving the row costs nothing (Pact cannot delete \
            \ rows regardless) and a re-stake overwrites it. A stale row is never read, because \
            \ reading it requires a live position. \
            \ \
            \ IDEMPOTENT WITHIN A STAKE: all N scores stamp the same nonce with the same figure in \
            \ the same transaction, so whichever order they run in the result is identical. \
            \ require SECURE."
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
        @doc "Set all three stake multipliers on SCR|T|Score. ALL TOGETHER, never one at a time: \
            \ frozen and sleeping are bound by an ordering invariant, so a lone write could land \
            \ between two legal states on a value the other one depends on. `mx-hibernated` has \
            \ no such partner, but it travels with them because one setter means one validation \
            \ site -- a second entrypoint for the independent value would be a second place for \
            \ the 1.0 floor to be forgotten."
        (require-capability (SECURE))
        (update SCR|T|Score score-id
            {"mx-frozen"      : mx-frozen
            ,"mx-sleeping"    : mx-sleeping
            ,"mx-hibernated"  : mx-hibernated})
    )
    (defun WU_Score|BoostClassLink:string
        (score-id:string boost-class-id:string)
        @doc "Set boost-class-link on SCR|T|Score."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"boost-class-link": boost-class-id})
    )
    (defun WU_Score|BoostLink:string
        (score-id:string boost-score-id:string)
        @doc "Set boost-link on SCR|T|Score."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"boost-link": boost-score-id})
    )
    (defun WU_Score|AqpoolLink:string
        (score-id:string pool-id:string)
        @doc "Set aqpool-link on SCR|T|Score."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"aqpool-link": pool-id})
    )
    (defun WU_Score|FvtLink:string
        (score-id:string fvt-id:string)
        @doc "Set fvt-link on SCR|T|Score."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"fvt-link": fvt-id})
    )
    (defun WU2_Score|TripletMembership:string
        (score-id:string triplet-id:string)
        @doc "Set triplet true and triplet-id on score (C_IssueTriplet only; immutable thereafter)."
        (require-capability (SECURE))
        (update SCR|T|Score score-id {"triplet": true, "triplet-id": triplet-id})
    )
    (defun WU3_Score|VaultTotals:string
        (score-id:string scr:object{AcquisitionSchemasV12.SCR|Schema} d:object{AcquisitionSchemasV12.SCR|SingularUserScoreDelta})
        @doc "Apply aggregate total-base/total-boosted/total-deb deltas on SCR|T|Score at score precision."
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
        @doc "Apply nz-delta to SCR|T|Score.nzs-count."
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
        @doc "Vacate-v2 §5 finalize nuke: bulk-zero the score's aggregate totals (base/boosted/deb + M3 splits) \
            \ and nzs-count, and bump vacate-generation (+1). The generation bump lazily invalidates EVERY \
            \ per-user SCR|T|UserScore row for this score (they read as 0 until re-stake). One update; only the \
            \ finalize reaches this, gated pool-side on nns==0."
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
    ;; WU_Score|Triplet — not used at issue; set via WU2_Score|TripletMembership at C_IssueTriplet only.
    ;; WU_Score|TripletId — mutates via WU2_Score|TripletMembership.
    ;; WU_Score|Precision — not mutable [.]
    ;; WU_Score|ScoreClass — not mutable [.]
    ;; WU_Score|LpDenominator — not mutable [.]
    ;; WU_Score|MxFrozen — not mutable [.]
    ;; WU_Score|MxSleeping — not mutable [.]
    ;; WU_Score|MxHibernated — not mutable [.]
    ;; WU_Score|SftEquality — not mutable [.]
    ;; WU_Score|NftScoreModel — not mutable [.]
    ;; WU_Score|ScoreId — select key; WU not needed.
    ;;
    ;; WI_UserScore — not used: first row touch is WW_UserScore (upsert path).
    (defun WW_UserScore:string
        (ouronet-account:string pool-id:string score-id:string row:object{AcquisitionSchemasV12.SCR|UserSchema})
        @doc "Upsert full SCR|T|UserScore row for (account, pool, score)."
        (require-capability (SECURE))
        (write SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id) row)
    )
    ;; WU_UserScore|BaseScore — not used: mutates via WW_UserScore (full row).
    ;; WU_UserScore|BoostedScore — not used: mutates via WW_UserScore (full row).
    ;; WU_UserScore|DebScore — not used: mutates via WW_UserScore (full row).
    ;; WU_UserScore|OuronetAccount — select key; WU not needed.
    ;; WU_UserScore|PoolId — select key; WU not needed.
    ;; WU_UserScore|ScoreId — select key; WU not needed.
    ;;
    ;; WI_SFScore — not used: first row touch is WW_SFScore (upsert path).
    (defun WW_SFScore:string
        (score-id:string dpsf-id:string nonce:integer row:object{AcquisitionSchemasV12.SCR|SF|Schema})
        @doc "Upsert SCR|T|SF|Score nonce definition row."
        (require-capability (SECURE))
        (write SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) row)
    )
    ;; WU_SFScore|NonceScoreValue — not used: mutates via WW_SFScore (full row).
    ;; WU_SFScore|ScoreId — select key; WU not needed.
    ;; WU_SFScore|DpsfId — select key; WU not needed.
    ;; WU_SFScore|Nonce — select key; WU not needed.
    ;;
    ;; WI_NFTraitScore — not used: first row touch is WW_NFTraitScore (upsert path).
    (defun WW_NFTraitScore:string
        (score-id:string dpnf-id:string trait-key:string trait-value:string row:object{AcquisitionSchemasV12.SCR|NF|TraitSchema})
        @doc "Upsert SCR|T|NF|TraitScore trait definition row."
        (require-capability (SECURE))
        (write SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value) row)
    )
    ;; WU_NFTraitScore|TraitScoreValue — not used: mutates via WW_NFTraitScore (full row).
    ;; WU_NFTraitScore|ScoreId — select key; WU not needed.
    ;; WU_NFTraitScore|DpnfId — select key; WU not needed.
    ;; WU_NFTraitScore|TraitKey — select key; WU not needed.
    ;; WU_NFTraitScore|TraitValue — select key; WU not needed.
    ;;
    ;; WI_NFClassScore — not used: first row touch is WW_NFClassScore (upsert path).
    (defun WW_NFClassScore:string
        (score-id:string dpnf-id:string dpnf-nonce-class:integer row:object{AcquisitionSchemasV12.SCR|NF|ClassSchema})
        @doc "Upsert SCR|T|NF|ClassScore class definition row."
        (require-capability (SECURE))
        (write SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class) row)
    )
    ;; WU_NFClassScore|TraitScoreValue — not used: mutates via WW_NFClassScore (full row).
    ;; WU_NFClassScore|ScoreId — select key; WU not needed.
    ;; WU_NFClassScore|DpnfId — select key; WU not needed.
    ;; WU_NFClassScore|NonceClass — select key; WU not needed.
    ;;
    ;; WI_SFDefRevision — not used: first row touch is WW_SFDefRevision (upsert path).
    (defun WW_SFDefRevision:string
        (score-id:string dpsf-id:string row:object{AcquisitionSchemasV12.SCR|SF|DefRevision})
        @doc "Upsert SCR|T|SF|DefRevision row."
        (require-capability (SECURE))
        (write SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) row)
    )
    ;; WU_SFDefRevision|RevisionNonce — not used: mutates via WW_SFDefRevision (full row).
    ;; WU_SFDefRevision|ScoreId — select key; WU not needed.
    ;; WU_SFDefRevision|DpsfId — select key; WU not needed.
    ;;
    ;; WI_NFDefRevision — not used: first row touch is WW_NFDefRevision (upsert path).
    (defun WW_NFDefRevision:string
        (score-id:string dpnf-id:string row:object{AcquisitionSchemasV12.SCR|NF|DefRevision})
        @doc "Upsert SCR|T|NF|DefRevision row."
        (require-capability (SECURE))
        (write SCR|T|NF|DefRevision (UCk_NFDefRevision score-id dpnf-id) row)
    )
    (defun WW_NFTraitKeys:string
        (score-id:string dpnf-id:string trait-keys:[string])
        @doc "Upsert SCR|T|NF|TraitKeys with the DISTINCT defined trait-keys for (score-id, dpnf-id)."
        (require-capability (SECURE))
        (write SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : trait-keys, "score-id" : score-id, "dpnf-id" : dpnf-id})
    )
    ;; WU_NFDefRevision|GlobalRevisionNonce — not used: mutates via WW_NFDefRevision (full row).
    ;; WU_NFDefRevision|TraitRevisionNonce — not used: mutates via WW_NFDefRevision (full row).
    ;; WU_NFDefRevision|ClassRevisionNonce — not used: mutates via WW_NFDefRevision (full row).
    ;; WU_NFDefRevision|ScoreId — select key; WU not needed.
    ;; WU_NFDefRevision|DpnfId — select key; WU not needed.
    ;;
    (defun WI_Triplet:string
        (triplet-id:string row:object{AcquisitionSchemasV12.SCR|Triplet})
        @doc "Insert SCR|T|Triplet full row (C_IssueTriplet only)."
        (require-capability (SECURE))
        (insert SCR|T|Triplet triplet-id row)
    )
    (defun WI_ScoreEntityModel:string (model-id:string row:object{AcquisitionSchemasV12.SCR|ScoreEntityModel})
        @doc "Insert a score-entity model row. require SECURE."
        (require-capability (SECURE))
        (insert SCR|T|ScoreEntityModel model-id row)
    )
    ;;{5.6}  Aux/X
    ;; --- ALLOCATION, V80 · XI (internal) → XE (forward) → C (client) ---
    ;;
    ;;THE WHOLE POINT, IN ONE PLACE. These are what make a score INCAPABLE of going stale.
    ;;`XI_ReconcileDeb` runs whenever the account's Elite tier may have moved and `XI_AutoAllocate*`
    ;;whenever the account touches a boostable score. Together they keep the allocation a TRUE
    ;;statement about the current tier at all times -- so `deb` and `prom` can be applied
    ;;unconditionally to allocated entities and 1.0 / 0.0 to everything else, with nothing left to
    ;;detect, page, or repair.
    ;;Protection: Class 2 — SECURE
    (defun XI_SetDebSlot:string (ouronet-account:string position:integer score-entity-id:string)
        @doc "Write ONE slot of the DEB allocation. Bounds and existence are the caller's to \
            \ enforce -- SCR|C>SET-DEB-SLOT does both."
        (require-capability (SECURE))
        (WW_DebAllocation ouronet-account
            (UC_ListToDebAllocation
                (UC_SlotListSet (URC_DebSlots ouronet-account) position score-entity-id)))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_ReconcileDeb:string (ouronet-account:string)
        @doc "DOWNWARD RECONCILIATION. Clear every slot at or beyond the capacity the account's \
            \ CURRENT tier grants. Fires wherever the tier may have moved -- a 7.7 holder who \
            \ falls to 1.1 loses 48 allocations here, no questions asked (owner ruling). \
            \ A no-op when the tier rose or held, which is the common case."
        (require-capability (SECURE))
        (WW_DebAllocation ouronet-account
            (UC_ListToDebAllocation
                (UC_TruncateSlots (URC_DebSlots ouronet-account)
                                  (URC_DebSlotCapacityOf ouronet-account))))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_AutoAllocateDeb:string (ouronet-account:string score-entity-id:string)
        @doc "Put this entity in the first FREE slot within capacity, if it is not already held \
            \ and there is room. When the allocation is full NOTHING happens -- the entity simply \
            \ is not DEB-boosted. It NEVER evicts to make room: silent eviction would change \
            \ somebody's rewards while they were doing something else (owner ruling)."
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
    ;;Protection: Class 2 — SECURE
    (defun XI_SetBoostSlot:string
        (ouronet-account:string boost-class-id:string position:integer score-entity-id:string)
        @doc "Write ONE slot of a boost-class allocation."
        (require-capability (SECURE))
        (WW_BoostAllocation ouronet-account boost-class-id
            (UC_ListToBoostAllocation
                (UC_SlotListSet (URC_BoostSlots ouronet-account boost-class-id)
                                position score-entity-id)))
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_AutoAllocateBoost:string
        (ouronet-account:string boost-class-id:string score-entity-id:string)
        @doc "First free boost slot for this class, same rules as DEB: never evicts, does nothing \
            \ when full. The bound is a flat seven -- it is not tier-derived, so there is no \
            \ reconciliation counterpart."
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
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>ALLOCATE
    (defun XE_ReconcileDeb:string (ouronet-account:string)
        @doc "Forward entry for the Elite path: reconcile this account's DEB allocation against \
            \ its CURRENT tier. Called by TS02-C4 immediately after any Elite-Auryn movement, \
            \ because ELITE is Stage 1 and cannot reach up into AQP itself."
        (P|UEV_IMC)
        (with-capability (SCR|XE>ALLOCATE)
            (XI_ReconcileDeb ouronet-account)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>ALLOCATE
    (defun XE_AutoAllocate:string
        (ouronet-account:string score-id:string boost-class-id:string)
        @doc "Forward entry for the stake path: auto-populate BOTH allocations for the entity this \
            \ score belongs to. Idempotent and silent when full. `boost-class-id` BAR skips the \
            \ boost half. Resolves the rung to its ENTITY first -- a triplet occupies one slot."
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
    ;; [XI]
    ;;
    ;; Depth: C_* → XI_* (depth 0) → XI_1|* … ; XE_* / XB_* → XI_1|* (depth 1) → XI_2|* …
    ;; Blocks follow map order (entry first, then children, then shared leaves).
    ;;
    ;; --- Block A · C_* lifecycle writers ---
    ;;   C_Issue / C_RotateOwnership / C_Control / C_EnableDebBoost
    ;;     └ XI_Issue / XI_RotateOwnership / XI_Control / XI_EnableDebBoost
    ;;   C_IssueSemiFungibleScoreDefinition → XI_IssueSemiFungibleScoreDefinition
    ;;   C_IssueNonFungible* → XI_IssueNonFungibleScoreDefinitionCore
    ;;   C_CreateBoost* → XI_CreateBoostClassLink / XI_CreateBoostLink
    ;;
    ;;Protection: Class 3 — Custom: SCR|XI>ISSUE-SCORE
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
        @doc "Inserts SCR|T|Score under SCR|XI>ISSUE-SCORE (cap omits sft-equality). score-id from UDC_Makeid(score-name); \
            \ can-upgrade and can-change-owner true; links BAR; triplet false / triplet-id BAR; deb-boost false; totals zero. Write only — no OutputCumulator; C_Issue* builds IGNIS."
        (require-capability
            (SCR|XI>ISSUE-SCORE
                score-name owner-konto precision score-class
                lp-denominator mx-frozen mx-sleeping mx-hibernated nft-score-model
            )
        )
        ;; SECURE: granted by WI_Score (underlying W_).
        (let
            (
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                ;;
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
    ;;Protection: Class 1 — Innate protection offered by WU_Score|OwnerKonto
    (defun XI_RotateOwnership:string
        (score-id:string new-owner-konto:string)
        @doc "Under SECURE (from SCR|C>ROTATE-OWNERSHIP-SCORE): update owner-konto only. Write only; C_RotateOwnership builds IGNIS cumulator."
        ;; SECURE: granted by WU_Score|OwnerKonto (underlying W_).
        (WU_Score|OwnerKonto score-id new-owner-konto)
    )
    ;;Protection: Class 1 — Innate protection offered by WU2_Score|Control
    (defun XI_Control:string
        (score-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @doc "Under SECURE (from SCR|C>CONTROL-SCORE): update can-upgrade and can-change-owner only. Write only; C_Control builds IGNIS cumulator."
        ;; SECURE: granted by WU2_Score|Control (underlying W_).
        (WU2_Score|Control score-id new-can-upgrade new-can-change-owner)
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Score|DebBoost
    (defun XI_EnableDebBoost:string
        (score-id:string)
        @doc "Under SECURE (from SCR|C>ENABLE-DEB-BOOST-SCORE): set deb-boost true only. Write only; C_EnableDebBoost builds IGNIS cumulator."
        ;; SECURE: granted by WU_Score|DebBoost (underlying W_).
        (WU_Score|DebBoost score-id)
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Score|SingleShareWeight
    (defun XI_SetSingleShareWeight:string
        (score-id:string flag:bool)
        @doc "Under SECURE (from SCR|C>SET-SINGLE-SHARE-WEIGHT): set single-share-weight only. \
            \ Write only; C_SetSingleShareWeight builds the IGNIS cumulator."
        ;; SECURE: granted by WU_Score|SingleShareWeight (underlying W_).
        (WU_Score|SingleShareWeight score-id flag)
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Score|DriftLocked
    (defun XI_LockScoreDrift:string
        (score-id:string)
        @doc "Under SECURE (from SCR|C>LOCK-SCORE-DRIFT): set drift-locked true only. Write only; \
            \ C_LockScoreDrift builds the IGNIS cumulator."
        ;; SECURE: granted by WU_Score|DriftLocked (underlying W_).
        (WU_Score|DriftLocked score-id)
    )
    ;;Protection: Class 3 — Custom: SCR|C>ISSUE-TRIPLET
    (defun XI_IssueTriplet:string
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Under SCR|C>ISSUE-TRIPLET: insert triplet row (true-triplet from boost topology) and mark all three scores triplet=true. Write only."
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
    ;;Protection: Class 1 — Innate protection offered by WW_SFScore, WW_SFDefRevision
    (defun XI_IssueSemiFungibleScoreDefinition:string
        (score-id:string dpsf-id:string nonces:[integer] nonce-score-values:[decimal])
        @doc "Under SECURE (from SCR|C>ISSUE-SF-SCORE-DEFINITION): write SCR|T|SF|Score rows and increment SF DefRevision once per call."
        ;; SECURE: granted by WW_SFScore and WW_SFDefRevision (underlying W_).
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
    ;;Protection: Class 1 — Innate protection offered by WW_NFTraitScore, WW_NFClassScore,
    ;;Protection:          WW_NFTraitKeys, WW_NFDefRevision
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
        @doc "Under SECURE (from SCR|XI>X_ISSUE-NF-SCORE-DEFINITION): invoked from C_IssueNonFungibleScoreDefinition \
            \ (trait-mode true) or C_IssueNonFungibleSetScoreDefinition (trait-mode false). Writes SCR|T|NF|TraitScore or SCR|T|NF|ClassScore rows \
            \ and bumps NF DefRevision global plus trait-only or class-only counter."
        ;; SECURE: granted by WW_NFTraitScore / WW_NFClassScore and WW_NFDefRevision (underlying W_).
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
            ;; #FP0: on trait defs, distinct-merge this batch's trait-keys into the SCR|T|NF|TraitKeys aggregate
            ;; (off-path, cheap) so the model-1 stake path point-reads by these keys instead of scanning the def table.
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
    ;; Link fields [..] on SCR|Schema: XI under SECURE from SCR|C>*; XE from forward modules (P|UEV_IMC + SCR|XE>*).
    ;;Protection: Class 1 — Innate protection offered by XE_UnbumpBoostClassScoreLinks,
    ;;Protection:          WU_Score|BoostClassLink, XE_BumpBoostClassScoreLinks
    (defun XI_CreateBoostClassLink:string
        (score-id:string boost-class-id:string)
        @doc "Under SECURE: (re)set boost-class-link + move the ANK BoostClass score-link count (H4 #9 revoke lock). \
            \ M4 #13: if re-pointing (the score already linked a DIFFERENT class), −1 the OLD class first so its \
            \ revoke lock releases, then +1 the new. Only reachable when the score is empty (nzs-count = 0, enforced \
            \ in the cap). Write only; C_CreateBoostClassLink builds IGNIS cumulator."
        ;; SECURE: granted by WU_Score|BoostClassLink (underlying W_).
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (old-class:string (UR_SCR|ScoreBoostClassLink score-id))
            )
            ;; #13: release the old class's count when re-pointing (−1 old, +1 new below). old == new ⇒ net 0;
            ;; old == BAR ⇒ nothing to release. Always unbump a non-BAR old so the counter stays exact.
            (if (!= old-class BAR)
                (ref-ANK::XE_UnbumpBoostClassScoreLinks old-class score-id)
                "no prior class link to release")
            (WU_Score|BoostClassLink score-id boost-class-id)
            ;; #9: register the (new) link so AQP-ANK locks revoke of the class's anchors while employed.
            ;; Reverse index (sweep phase 1): the class's score-links set now includes score-id.
            (ref-ANK::XE_BumpBoostClassScoreLinks boost-class-id score-id)
        )
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Score|BoostLink
    (defun XI_CreateBoostLink:string
        (score-id:string boost-score-id:string)
        @doc "Under SECURE: set boost-link only. Write only; C_CreateBoostLink builds IGNIS cumulator."
        ;; SECURE: granted by WU_Score|BoostLink (underlying W_).
        (WU_Score|BoostLink score-id boost-score-id)
    )
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-LP-STAKE-DPTF-LP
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
        @doc "Internal (XE_ApplyTrueFungibleStakeDelta · depth 1]): class-0 LP stake/unstake write leg."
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
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-STAKE-DPTF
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
        @doc "Internal (XE_ApplyTrueFungibleStakeDelta · depth 1]): class-1 DPTF stake/unstake write leg."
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
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-LP-STAKE-ORTO-LP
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
        @doc "Internal (future XE_* · depth 1]): sleeping orto LP (Z|) stake/unstake write leg."
        (with-capability
            (SCR|XE>UPDATE-LP-STAKE-ORTO-LP
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts direction
            )
            ;;THE UNSTAKE REVERSES THE LEDGER, NOT THE LIVE MULTIPLIER, and that asymmetry is the
            ;;whole point. A sleeping multiplier is a function of the time the lock has LEFT, so by
            ;;the time a position comes out it is smaller than it was going in -- recomputing the
            ;;reversal would give back LESS than was taken and leave the difference on the base as
            ;;weight for a position nobody holds. `SCR|T|SleepStake` records what was awarded;
            ;;this gives back exactly that. Owner's instruction: "no more no less".
            ;;
            ;;THE LEDGER IS STAMPED FIRST, and the comment here used to say the opposite -- "the
            ;;delta is bound first ... because the unstake delta READS the rows this is about to
            ;;change. Reversed, it would reverse the wrong amount." That reasoning was already
            ;;false when it was written: `XI_SleepStakeRecord` does NOTHING on an unstake, by
            ;;design, so there were never rows for it to change in the direction the comment was
            ;;worried about.
            ;;
            ;;Stamping first is what lets the stake and the unstake read ONE function
            ;;(`URC_SCR|SleepingLegHeldWeight`) instead of two implementations of one rule. The
            ;;recorder is idempotent within a transaction and writes the same figure the live
            ;;metadata would give, so the credited number does not change -- only where it comes
            ;;from does.
            (do
                (XI_SleepStakeRecord dpof-id nonces direction)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                    (URC_SignedBaseDeltaForOrtoLpStake
                        score-id dpof-id nonces nonce-amounts direction))
            )
        )
    )
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-STAKE-DPOF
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
        @doc "Internal (future XE_* · depth 1]): class-2 DPOF stake/unstake write leg."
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
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-STAKE-DPOF-SPECIAL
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
        @doc "Internal (future XE_* · depth 1]): class-2 special DPOF stake/unstake write leg."
        (with-capability
            (SCR|XE>UPDATE-STAKE-DPOF-SPECIAL
                ouronet-account pool-id score-id dpof-id nonces nonce-amounts sleeping-or-hibernating direction
            )
            ;;SAME LEDGER AND SAME ORDER as the sleeping LP leg above: stamp the term, then weigh
            ;;from the stamp, so the credit and its eventual reversal are one expression.
            ;;
            ;;IT MATTERS MORE ON THIS LEG, because this one carries BOTH instruments. A sleeping
            ;;batch decays over 300 months and a hibernating one does not decay at all, so a
            ;;second copy of the weighting here would have to reproduce that split -- and the
            ;;moment it got it wrong, the reversal would disagree with the credit and the
            ;;difference would stay on the base as weight for a position nobody holds.
            ;;`URC_SCR|SleepingLegHeldWeight` owns the split; this passes it the scale and nothing
            ;;else.
            (do
                (XI_SleepStakeRecord dpof-id nonces direction)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                    (URC_SignedBaseDeltaForSpecialDpofStake
                        score-id dpof-id nonces nonce-amounts sleeping-or-hibernating direction))
            )
        )
    )
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-STAKE-DPSF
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
        @doc "Internal (future XE_* · depth 1]): class-3 DPSF stake/unstake write leg."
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
    ;;Protection: Class 3 — Custom: SCR|XE>UPDATE-STAKE-DPNF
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
        @doc "Internal (future XE_* · depth 1]): class-4 DPNF stake/unstake write leg."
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
    ;;Protection: Class 3 — Custom: P|AQP-SCORE|CALLER
    (defun XI_2|ApplySingularUserScoreDelta:string
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        @doc "PHASE 4 orchestrator — UrStoa 2.2 + 2.3 NZS: 4.2 user → 4.1 vault → 4.3 nzs per score row. \
            \ V80: AUTO-ALLOCATION RUNS FIRST ON A REAL DELTA, and both the order and the \
            \ condition are load-bearing — see the notes below."
        ;; SECURE: granted by WW_UserScore, WU3_Score|VaultTotals, WU_Score|NzsCount (underlying W_).
        ;;AUTO-ALLOCATION, BEFORE THE DELTA IS COMPUTED. V80.
        ;;
        ;;`URC_SingularUserScoreDeltaFromSignedUserBase` now consults the allocation to decide
        ;;whether deb and prom apply. If allocation ran AFTER it, a first stake would compute an
        ;;UNBOOSTED row, write it, and only then allocate -- leaving the stored score wrong until
        ;;something else happened to refresh it, which is exactly the class of silent drift this
        ;;design exists to remove. So it runs first and the delta sees its own effect.
        ;;
        ;;Idempotent and silent: already-allocated is a no-op, and a full allocation does NOT
        ;;evict to make room -- the entity simply is not boosted (owner ruling 2026-12-23).
        ;;
        ;;ONLY ON A REAL DELTA, AND THIS CONDITION IS NOT AN OPTIMISATION. A zero delta is a
        ;;REFRESH -- `XE_RefreshUserScoreDeb` passes 0.0, and every eager resettle in V80 bottoms
        ;;out there. Auto-allocating on a refresh makes EXPLICIT DE-ALLOCATION IMPOSSIBLE: the
        ;;user clears a slot, the Talos wrapper resettles the displaced entity to make the stored
        ;;weight honest, that resettle refreshes the score, and the refresh puts the entity
        ;;straight back into the first free slot. Measured exactly that way -- the de-allocation
        ;;assertion read back the entity it had just cleared.
        ;;
        ;;So auto-population belongs to STAKING, which is what it was always described as: a
        ;;position being created or resized. A refresh changes no position and must not express
        ;;an opinion about which entities the holder wants boosted.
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
                ;;THE VAULT, READ INLINE RATHER THAN THROUGH A LOCAL READER. A one-line
                ;;`UR_` wrapper around this would be an unprotected reader, and by the §5
                ;;membership rule an unprotected reader belongs in AcquisitionScoresV8 -- which
                ;;means V9 and a cascade through every consumer of a widely-named interface, to
                ;;publish a function that forwards one call. Two inline bindings are cheaper
                ;;than a deployed interface revision and say exactly the same thing.
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            ;;NO `do` WRAPPER. A Pact `let` body takes any number of forms and returns the last,
            ;;so `(do ...)` around them buys nothing -- `XI_UVV|SetScore` in the UNITY module is
            ;;the same shape without one. Removed 2026-11-21 (owner); the three writes and the
            ;;mirror below run in exactly the order they are written, as they did before.
            (WW_UserScore ouronet-account pool-id score-id
                (UDC_SCR|UserSchema
                    (at "new-user-base-score" d)
                    (at "new-user-boosted-score" d)
                    (at "new-user-deb-score" d)
                    (at "new-user-base-deb-score" d)
                    (at "new-user-boosted-deb-score" d)
                    ;; vacate-v2 §5: stamp the row with the score's current vacate-generation. A later
                    ;; fast-vacate bumps the score's generation, lazily invalidating this row until re-stake.
                    (at "vacate-generation" scr)
                    ouronet-account
                    pool-id
                    score-id
                )
            )
            (WU3_Score|VaultTotals score-id scr d)
            (WU_Score|NzsCount score-id scr d)
            ;;UNITY MIRROR. If <score-id> is the CRITICAL score -- the one bound to the
            ;;Unity Vesta Vault -- push this account's NEW ABSOLUTE weight into the vault.
            ;;
            ;;HERE AND NOWHERE ELSE, AND THAT IS THE WHOLE DESIGN. This function is the
            ;;only caller of `WW_UserScore`, `WU3_Score|VaultTotals` and `WU_Score|NzsCount`
            ;;-- "there is exactly one piece of code that knows how a base is written", as
            ;;`XE_ApplyRawBaseDelta`'s own doc puts it. So one insertion covers stake,
            ;;unstake, drain, re-rate and the lazy deb refresh, through all seven
            ;;`XI_1|UpdateScoreDataFor*` legs and all three `XE_Apply*StakeDelta` entries.
            ;;Hooking the stake paths individually would have been seven sites to keep in
            ;;step and would still have missed the three that are not stakes.
            ;;
            ;;ABSOLUTE, NOT A DELTA. `new-user-deb-score` is the post-write total, so a
            ;;missed call is self-correcting on the next one; a missed delta is wrong for
            ;;ever. It also makes the invariant checkable from outside: UNITY's
            ;;`UR_UVV|VaultScore` must equal this module's `total-deb-score` for the linked
            ;;score, always -- and it starts equal, because a Score cannot be made critical
            ;;unless its nzs-count and deb total are both zero.
            ;;
            ;;THE *DEB* SCORE, AND NOT THE BOOSTED ONE. Measured: a 100-unit stake on an
            ;;unboosted class-1 score leaves base 100, deb 100 and BOOSTED 0.0 -- "boosted"
            ;;is populated only where a boost-class or boost link exists, so mirroring it
            ;;would have pushed zero for every ordinary staker, and an equality assertion
            ;;against it would have passed as 0.0 == 0.0 while measuring nothing. Deb is
            ;;also the RIGHT quantity on the merits: it is the share basis this subsystem
            ;;pays its own rewards against -- RPS mirrors `total-deb-score` into the FVT --
            ;;so a staker's share of Unity matches their share of pool rewards, including
            ;;whatever DEB boost the score owner has configured.
            ;;
            ;;THE `if` IS NOT A VALIDATION. `XI_` must not enforce, and this does not: a
            ;;non-critical score takes the empty branch and nothing is refused.
            (if (ref-UVV::UR_UVV|IzScoreCritical score-id)
                ;;`P|AQP-SCORE|CALLER` IS WHAT SATISFIES UNITY'S GATE. `XB_UVV|Sync` opens
                ;;with `P|UEV_IMC`, which is satisfied from the CALL STACK, and
                ;;`P|A_DefineUnity` registered a capability guard over exactly this
                ;;capability. Acquiring it here rather than inheriting a Talos capability
                ;;from above is deliberate -- see that function's doc for the defpact step
                ;;that arrives with an empty scope and inherits nothing.
                (with-capability (P|AQP-SCORE|CALLER)
                    (ref-UVV::XB_UVV|Sync ouronet-account (at "new-user-deb-score" d)))
                ""
            )
        )
    )
    ;;Protection: Class 2 — SECURE
    (defun XI_IssueOneFromModel:string (owner-konto:string single-model-id:string score-name:string)
        @doc "Issue ONE SF score (class 3) named <score-name> + its SF definition from a SINGLE model, owned by \
            \ owner-konto. Returns the score-id (UDC_Makeid score-name). require SECURE; acquires SCR|XI>ISSUE-SCORE \
            \ for the score insert (the SF definition write runs under the already-granted SECURE)."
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
                ;;ANCHORS IN DELEGATION VAULTS (2026-09-19). The model's boost class is applied HERE,
                ;;at issue, so every score minted from it carries the vault's rule. Before this, the
                ;;link could only be set afterwards by the score's OWNER -- the agency operator --
                ;;which meant a delegation vault could not guarantee its own scoring: an agency was
                ;;free to skip the anchor or point somewhere else, and two agencies on one vault
                ;;could score by different rules. The vault admin defines behaviour; the agency
                ;;opens under it. BAR = no boost class, which is what every pre-existing model has.
                (if (!= (at "boost-class-id" m) BAR)
                    (WU_Score|BoostClassLink score-id (at "boost-class-id" m))
                    true)
                score-id
            )
        )
    )
    ;; [XE]
    ;;
    ;; --- Block B · Stake user-score delta (UrStoa phases 4.1 + 4.2 + 4.3) ---
    ;;   XE_ApplyTrueFungibleStakeDelta / XE_ApplyOrtoFungibleStakeDelta
    ;;     └ XI_2|ApplySingularUserScoreDelta
    ;;          ├ WW_UserScore                 UrStoa ≡ UpdateUserScore
    ;;          ├ WU3_Score|VaultTotals        UrStoa ≡ UpdateVaultScore
    ;;          └ WU_Score|NzsCount            UrStoa ≡ UpdateNZS
    ;;
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_ApplyTrueFungibleStakeDelta:object{IgnisCollectorV4.OutputCumulator}
        (pool-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool employed-ids:[string] native-leg:bool)
        @doc "UrStoa phases 2.2.1 + 2.2.2 + 2.3.1 per employed score (TF). P|UEV_IMC only."
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
                (score-ocs:[object{IgnisCollectorV4.OutputCumulator}]
                    ;; map: employed pool scores (class 0 LP vs class 1 DPTF write leg per score)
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
                        ;; HUBS FIRST -- see URC_HubsFirstScoreIds. Pool SLOT order decided a
                        ;; satellite's boost base before this.
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>DRAIN-BASE
    (defun XE_DrainBase:string
        (ouronet-account:string pool-id:string score-id:string)
        @doc "Forward (AQP-POOL drain sweep): retire ONE holder's base for a score the pool has \
            \ stopped employing, by applying the delta that lands it on exactly 0.0. \
            \ \
            \ IDEMPOTENT BY CONSTRUCTION: the delta is `0 - current`, read HERE, so a holder who \
            \ has already been drained contributes 0.0 and nothing moves. That is what makes a \
            \ replayed or overlapping slice harmless and the sweep parallel. \
            \ \
            \ Goes through `XI_2|ApplySingularUserScoreDelta` like every other base change, so the \
            \ user row, the score's vault totals and `nzs-count` are retired together by the one \
            \ writer that knows how. A second writer that zeroed the row directly would leave the \
            \ totals claiming weight that no holder carries. \
            \ P|UEV_IMC + SCR|XE>DRAIN-BASE."
        (P|UEV_IMC)
        (with-capability (SCR|XE>DRAIN-BASE ouronet-account pool-id score-id)
            (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id
                (- 0.0 (UR_U-SCR|UserScoreBaseScore ouronet-account pool-id score-id)))
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>APPLY-RAW-BASE-DELTA
    (defun XE_ApplyRawBaseDelta:string
        (ouronet-account:string pool-id:string score-id:string signed-base-delta:decimal)
        @doc "Forward (AQP-POOL back-fill / re-rate): apply a computed signed base delta to one \
            \ (account, pool, score) row, through the SAME write path every stake uses. \
            \ \
            \ A DELTA, NOT AN ABSOLUTE WRITE, and that is the whole design. `XI_2|ApplySingular…` \
            \ maintains the user row, the score's vault totals and the nz-score count together; a \
            \ second writer that set the base directly would have to reproduce all three and would \
            \ be free to disagree with the first. The caller computes the TARGET from the tracker \
            \ and passes (target - current), so there is exactly one piece of code that knows how a \
            \ base is written. \
            \ \
            \ IDEMPOTENT BY CONSTRUCTION AT THE CALLER: re-running a slice recomputes the same \
            \ target, so the second delta is 0 and nothing moves. That is what makes the sweep \
            \ parallel-safe. P|UEV_IMC + SCR|XE>APPLY-RAW-BASE-DELTA."
        (P|UEV_IMC)
        (with-capability (SCR|XE>APPLY-RAW-BASE-DELTA ouronet-account pool-id score-id signed-base-delta)
            (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id signed-base-delta)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|C>UPDATE-MULTIPLIERS
    (defun XE_SetScoreMultipliers:string
        (score-id:string mx-frozen:decimal mx-sleeping:decimal mx-hibernated:decimal)
        @doc "Forward (AQP-POOL): re-set this score's frozen/sleeping multipliers. \
            \ THE CALLER OWNS THE EMPTINESS CHECK and cannot be checked from here — the condition is \
            \ about pool positions and AQP-POOL deploys after this module. What IS enforced here is \
            \ everything this module can prove on its own: score ownership, both values valid fees, \
            \ and `mx-frozen >= 2*mx-sleeping - 1`. P|UEV_IMC + SCR|C>UPDATE-MULTIPLIERS."
        (P|UEV_IMC)
        (with-capability (SCR|C>UPDATE-MULTIPLIERS score-id mx-frozen mx-sleeping mx-hibernated)
            (WU_Score|Multipliers score-id mx-frozen mx-sleeping mx-hibernated)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_RefreshUserScoreDeb:string
        (ouronet-account:string pool-id:string score-id:string)
        @doc "Forward (AQP-FVT): M3 deb-staleness backstop. If this user's score deb is stale (Elite-DEB changed \
            \ since the score was last checkpointed), refresh the stored deb-score to the CURRENT live deb and \
            \ delta the score totals — done via a 0-base-delta apply (recompute at live deb/promile, no base \
            \ change). No-op when already fresh. The CALLER (collect/inject) MUST have settled the user's pending \
            \ at the OLD deb-score first. P|UEV_IMC + SCR|XE>REFRESH-USER-SCORE-DEB."
        (P|UEV_IMC)
        (if (URC_U-SCR|UserScoreDebStale ouronet-account pool-id score-id)
            (with-capability (SCR|XE>REFRESH-USER-SCORE-DEB ouronet-account pool-id score-id)
                (XI_2|ApplySingularUserScoreDelta ouronet-account pool-id score-id 0.0))
            "score deb already fresh — no refresh"
        )
    )
    ;;<=========================================================================>
    ;;{F?}  FORWARD ISSUANCE — the primitives AQP-FVT composes into one latched build
    ;;
    ;;WHY THESE EXIST, AND WHY THEY ARE XE_ RATHER THAN A SECOND SET OF CLIENTS.
    ;;
    ;;`AQP-FVT::C_IssueScoreFromLatchedTemplate` builds, in ONE transaction, the exact score
    ;;entity a latched farm will admit -- triplet or single, with its boost wiring. It must live
    ;;in AQP-FVT because DEPLOY ORDER forbids the alternative: 02_SCORE deploys BEFORE 04_RPS, so
    ;;this module cannot read a farm template at all. FVT is the first module that can see both.
    ;;
    ;;FVT therefore needs issuance it can CALL. It had none: of this module's 24 XE_ functions
    ;;not one issues, links or triplets. These five close that, and they are deliberately THIN --
    ;;each one acquires the SAME capability its C_ sibling does, so every gate (ownership, slot
    ;;emptiness, drift lock, class activity) runs identically whichever door is used. A second
    ;;validation path is the thing this file cannot afford.
    ;;
    ;;THEY RETURN THEIR CUMULATOR AND COLLECT NOTHING. That is what lets the caller charge ONCE:
    ;;`UDC_ConcatenateOutputCumulators` sums them and the single parent cumulator is what Talos
    ;;collects -- the same shape `XE_ApplyTrueFungibleStakeDelta` already uses for its per-score
    ;;legs. Owner, 2026-12-04: *"one single function with a single ignis collect event that is
    ;;the sum of all ignis cumulators of the transactions it is making."*
    ;;
    ;;STOA IS STILL COLLECTED PER COMPONENT, and that is not an inconsistency. IGNIS is the
    ;;virtual-chain fee the cumulator carries; the STOA usage price is a separate charge each
    ;;issuance pays on its own, exactly as it does through the C_ door.
    ;;<=========================================================================>
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|C>ISSUE-LIQUIDITY-SCORE
    (defun XE_IssueLiquidityScore:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-name:string precision:integer lp-denominator:string
         mx-frozen:decimal mx-sleeping:decimal)
        @doc "Forward (AQP-FVT): issue ONE score-class-0 (LP) score and return its cumulator. \
            \ Same capability and same write as C_IssueLiquidityScore; `mx-hibernated` is \
            \ CT_MX_HIBERNATED_DEFAULT because an LP score has no parameter for it."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-LIQUIDITY-SCORE executor score-name precision lp-denominator
                mx-frozen mx-sleeping)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 0 lp-denominator mx-frozen mx-sleeping
                    CT_MX_HIBERNATED_DEFAULT true -1)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|C>CREATE-BOOST-CLASS-LINK-SCORE
    (defun XE_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string boost-class-id:string)
        @doc "Forward (AQP-FVT): link <score-id> to an ACTIVE boost class. \
            \  \
            \ THE CLASS NEED NOT BE OWNED BY ANYONE IN PARTICULAR, and that is the chain's rule rather \
            \ than a relaxation introduced here: SCR|C>CREATE-BOOST-CLASS-LINK-SCORE enforces \
            \ `UR_BC|Active` on the class and CAP_EnforceAccountOwnership on the SCORE's owner. \
            \ `farm-mixed-scores` records a belief that an operator \"would first have to obtain a \
            \ boost-class link from its owner\" and calls it a hard barrier; measured against the \
            \ capability, no such gate exists."
        (P|UEV_IMC)
        (with-capability (SCR|C>CREATE-BOOST-CLASS-LINK-SCORE score-id boost-class-id)
            (XI_CreateBoostClassLink score-id boost-class-id)
        )
        (URCi_CreateBoostClassLink score-id)
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|C>CREATE-BOOST-LINK-SCORE
    (defun XE_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator}
        (score-id:string boost-score-id:string)
        @doc "Forward (AQP-FVT): point <score-id>'s boost at another score -- the SATELLITE half of a \
            \ true triplet. Re-settable only while the score is empty, like the class link."
        (P|UEV_IMC)
        (with-capability (SCR|C>CREATE-BOOST-LINK-SCORE score-id boost-score-id)
            (XI_CreateBoostLink score-id boost-score-id)
        )
        (URCi_CreateBoostLink score-id)
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator}
        (executor:string score-id:string)
        @doc "Forward (AQP-FVT): switch on the elite-tier multiplier for <score-id>. ONE-WAY -- there \
            \ is no C_DisableDebBoost, which is why the caller only reaches this when the latched \
            \ template says `deb-boost` is true."
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>ENABLE-DEB-BOOST-SCORE score-id)
            (XI_EnableDebBoost score-id)
        )
        (URCi_EnableDebBoost score-id)
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|C>ISSUE-TRIPLET
    (defun XE_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Forward (AQP-FVT): bundle three issued scores into one triplet and return its \
            \ cumulator. Same capability as C_IssueTriplet, which already forces one owner \
            \ and one score-class across the three."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-TRIPLET executor bronze-score-id silver-score-id golden-score-id)
            (XI_IssueTriplet executor bronze-score-id silver-score-id golden-score-id)
        )
        (URCi_IssueTriplet silver-score-id
            [(UC_ComputeTripletId bronze-score-id silver-score-id golden-score-id)]
        )
    )

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>NUKE-SCORE-FOR-VACATE
    (defun XE_NukeScoreForVacate:string
        (score-id:string)
        @doc "Forward (AQP-VCT): vacate-v2 §5 finalize nuke of ONE employed score — bulk-zero the aggregates + \
            \ nzs and bump vacate-generation (lazily invalidating all per-user rows). The CALLER (C_FinalizeVacate) \
            \ has settled every beneficiary's rewards during the drain and verified nns==0 (pool empty), so there \
            \ is nothing left to preserve. P|UEV_IMC + SCR|XE>NUKE-SCORE-FOR-VACATE."
        (P|UEV_IMC)
        (with-capability (SCR|XE>NUKE-SCORE-FOR-VACATE score-id)
            (WU_Score|Nuke score-id))
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
        @doc "UrStoa phases 2.2.1 + 2.2.2 + 2.3.1 per employed score (OF). P|UEV_IMC only."
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                                    ;;SPECIAL LEGS SCORE ON EVERY CLASS THAT CAN HOLD THEM, not
                                    ;;just on score-class 2 -- owner ruling 2026-10-10: "special
                                    ;;token satelites must behave like the native token plus their
                                    ;;designated multiplier."
                                    ;;
                                    ;;THIS BRANCH USED TO BE `(= sc 2)` AND EVERYTHING ELSE FELL
                                    ;;THROUGH TO AN `"of-skip"` ZERO, which composed with two
                                    ;;other rules into a silent dead end:
                                    ;;  - `UEV_AddScorePoolAndScore` enforces
                                    ;;    `score-class == aqp-class`, so a class-1 pool employs
                                    ;;    only class-1 scores;
                                    ;;  - `URC_StakeOrtoFungibleDpofMatchesPool` lets aqp-class 1
                                    ;;    ADMIT `Z|`/`H|` satellites while aqp-class 2 admits
                                    ;;    native DPOF only.
                                    ;;So every sleeping or hibernating SATELLITE moved, was
                                    ;;tracked, and earned NOTHING -- and the score-class-2 special
                                    ;;path that did the weighting was unreachable from any client.
                                    ;;Neither fact was stated anywhere; they only appear when the
                                    ;;three rules are read together.
                                    ;;
                                    ;;THE LEGITIMATE ZERO IS NOT HERE AND NEVER WAS. An additive
                                    ;;boosting satellite in a true triplet contributes no base by
                                    ;;design, and that is enforced downstream in
                                    ;;`URC_SingularUserScoreDeltaFromSignedUserBase` (boost-link
                                    ;;and boost-class-link both non-BAR => user base 0). Routing
                                    ;;these legs through the normal machinery therefore preserves
                                    ;;that zero exactly, rather than re-deriving it here where it
                                    ;;could disagree.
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
                                            ;;A NATIVE DPOF ON A NON-CLASS-2 SCORE, which admission
                                            ;;cannot produce: aqp-class 0 takes `Z|` LP only and
                                            ;;aqp-class 1 takes `Z|`/`H|` satellites only, so a
                                            ;;native leg here means the pool is class 2 and so is
                                            ;;the score. Kept as a zero rather than an abort
                                            ;;because this is a WRITE leg mid-transaction, and the
                                            ;;guard that should refuse it lives in the admission
                                            ;;cap where a refusal costs the caller nothing.
                                            (ref-IGNIS::UDC_ConstructOutputCumulator
                                                0.0 AQP|SC_NAME trigger [score-id "of-skip"]
                                            )
                                        )
                                    )
                                )
                            )
                        )
                        ;; HUBS FIRST -- see URC_HubsFirstScoreIds. Pool SLOT order decided a
                        ;; satellite's boost base before this.
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
        @doc "UrStoa SCORE triple per employed score (DPSF class-3 or DPNF class-4 per son). P|UEV_IMC only."
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                        ;; HUBS FIRST -- see URC_HubsFirstScoreIds. Pool SLOT order decided a
                        ;; satellite's boost base before this.
                        (URC_HubsFirstScoreIds employed-ids)
                    )
                )
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators score-ocs [])
        )
    )
    ;;
    ;; --- Block C · Link-field XE (leaf writes · no XI children) ---
    ;;   XE_CreateAqpoolLink / XE_RevokeAqpoolLink / XE_CreateFvtLink
    ;;
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>CREATE-AQPOOL-LINK
    (defun XE_CreateAqpoolLink:string
        (score-id:string pool-id:string)
        @doc "Forward entry (e.g. AQP-POOL): P|UEV_IMC; SCR|XE>CREATE-AQPOOL-LINK validates BAR + ownership; write aqpool-link only."
        (P|UEV_IMC)
        (with-capability (SCR|XE>CREATE-AQPOOL-LINK score-id pool-id)
            (WU_Score|AqpoolLink score-id pool-id)
        )
        pool-id
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>REVOKE-AQPOOL-LINK
    (defun XE_RevokeAqpoolLink:string
        (score-id:string pool-id:string)
        @doc "Forward entry (e.g. AQP-POOL): P|UEV_IMC; SCR|XE>REVOKE-AQPOOL-LINK validates aqpool-link = pool-id + ownership; clear to BAR."
        (P|UEV_IMC)
        (with-capability (SCR|XE>REVOKE-AQPOOL-LINK score-id pool-id)
            (WU_Score|AqpoolLink score-id BAR)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          SCR|XE>CREATE-FVT-LINK
    (defun XE_CreateFvtLink:string
        (score-id:string fvt-id:string)
        @doc "Forward entry (e.g. AQP-FVT): P|UEV_IMC; SCR|XE>CREATE-FVT-LINK validates BAR + ownership; write fvt-link only."
        (P|UEV_IMC)
        (with-capability (SCR|XE>CREATE-FVT-LINK score-id fvt-id)
            (WU_Score|FvtLink score-id fvt-id)
        )
        fvt-id
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_CreateFvtLinksForEntity:string
        (score-entity-id:string fvt-id:string)
        @doc "PureV39 — link EVERY member score of a score entity to <fvt-id>: three rungs for a \
            \ triplet, one for a single score. P|UEV_IMC; each write is validated by \
            \ SCR|XE>CREATE-FVT-LINK exactly as the singular entrypoint above, so this adds no \
            \ authority -- it adds the LOOP, in the module that knows how long it is. \
            \ \
            \ RPS's XE_AdmitDelegationMember used to spell this as three literal XE_CreateFvtLink \
            \ calls against bronze/silver/golden. That is correct and unextendable: a \
            \ single-score agency admitted through it would have had NO fvt-link written for its \
            \ one score -- not an abort, a silently half-admitted member whose rewards route \
            \ nowhere. Calling it here keeps the count and the shape together."
        (P|UEV_IMC)
        (map (lambda (sid:string) (XE_CreateFvtLink sid fvt-id))
             (URC_ScoreEntityMemberIds score-entity-id))
        fvt-id
    )
    ;;{5.7}  User [A/C]
    ;; --- ALLOCATION CLIENTS, V80 ---
    ;;
    ;;TWO CLIENT FUNCTIONS, NOT FOUR. Clearing is `set this slot to BAR` rather than a separate
    ;;entrypoint: one code path, one capability, one price, and no way for set and clear to drift
    ;;apart. BAR is already the free marker everywhere else in this module.
    (defun C_SetDebSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string position:integer score-entity-id:string)
        @doc "Allocate (or clear, with BAR) one of this account's DEB slots. Capacity is \
            \ `1 + small Elite tier`, so `position` must be inside what the CURRENT tier grants, \
            \ and the entity must EXIST. \
            \ \
            \ WHY A USER WOULD CALL THIS. Slots auto-populate as scores are touched, first free \
            \ first; once full nothing is evicted automatically. A holder with more boostable \
            \ entities than slots uses this to choose WHICH ones their DEB multiplies. \
            \ \
            \ Executor: PROVEN DIRECTLY. SCR|C>SET-DEB-SLOT opens on \
            \ (CAP_EnforceAccountOwnership executor) before any argument guard runs."
        (P|UEV_IMC)
        (with-capability (SCR|C>SET-DEB-SLOT executor position score-entity-id)
            (XI_SetDebSlot executor position score-entity-id)
        )
        (URCi_SetDebSlot executor [score-entity-id])
    )
    (defun C_SetBoostSlot:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string boost-class-id:string position:integer
         score-entity-id:string)
        @doc "Allocate (or clear, with BAR) one of this account's seven boost slots for ONE \
            \ boost class. The bound is a flat seven per class -- owner: \"with the Custodians OG \
            \ it can boost up to 7 triplets, which means on up to 7 agencies you get boosted; \
            \ the 8th gets no boost.\" \
            \ \
            \ Executor: PROVEN DIRECTLY, as C_SetDebSlot."
        (P|UEV_IMC)
        (with-capability (SCR|C>SET-BOOST-SLOT executor boost-class-id position score-entity-id)
            (XI_SetBoostSlot executor boost-class-id position score-entity-id)
        )
        (URCi_SetBoostSlot executor [boost-class-id score-entity-id])
    )
    ;;
    ;; [C]   client
    ;;
    ;;Issue by score-class (SCR|T|Score / SCR|Schema)
    (defun UEV_ScoreNotCritical (score-id:string)
        @doc "REFUSES while <score-id> is CRITICAL -- bound to the Unity Vesta Vault. The \
            \ management lock. \
            \ \
            \ THE RULE, IN ONE SENTENCE: a critical score's DEFINITION is frozen while it is \
            \ critical; to manage it, eject it from the vault first. Ejection is O(1) on \
            \ UNITY's side -- it closes the reward epoch rather than walking participants -- \
            \ so \"eject, change, re-link\" is a cheap sequence and not a punishment. \
            \ \
            \ ONE RULE IN ONE PLACE, CALLED FROM EVERY GATE THAT MUTATES A DEFINITION. The \
            \ alternative was thirteen copies of the same two lines, which is thirteen chances \
            \ for one to be forgotten when a fourteenth gate is added. \
            \ \
            \ WHAT IT NEWLY PROTECTS, AND WHAT IT MERELY REINFORCES -- worth separating, \
            \ because a check that only duplicates an existing one is a check nobody \
            \ maintains. MEASURED BY RUNNING THE GATES (<<UL-30..41>>), not by reading them, \
            \ because the first version of this list was written from a static read and was \
            \ WRONG about three of them: \
            \ \
            \   NEWLY PROTECTED -- `CONTROL-SCORE`, `ISSUE-TRIPLET` and `UPDATE-MULTIPLIERS`, \
            \   which carry no emptiness guard of their own in this module. \
            \   `UPDATE-MULTIPLIERS` is the one that matters: multipliers ARE a weight input, \
            \   and its only emptiness guard lives in ANOTHER MODULE's client body \
            \   (`AQP::UEV_AQP|ScoreMxChangeSafe`), so this module's defcap would not notice \
            \   if that call were ever refactored away. \
            \ \
            \   UNREACHABLE DEFENCE-IN-DEPTH -- the aqpool-link pair. I first listed these as \
            \   newly protected, on the reasoning that revoking the pool link un-employs the \
            \   score so nothing pushes weights to UNITY again while the vault stays pointed \
            \   at it. The reasoning is right and the claim was wrong: AQP-POOL refuses both \
            \   `C_RevokeScore` and `C_AddScore` in its OWN validators, before this defcap is \
            \   composed -- which is exactly what `SCR|XE>REVOKE-AQPOOL-LINK`'s own doc \
            \   already said -- UNREACHABLE via its only caller. The calls were measured. The \
            \   checks stay, against a future caller that does not validate first, and \
            \   <<UL-31>>/<<UL-32>> pin the pool-side messages so that the day one does, those \
            \   assertions go red and say why. `CREATE-FVT-LINK` is the same shape. \
            \ \
            \   REINFORCED -- the remaining WEIGHT-INPUT gates, which already refuse unless \
            \   `nzs-count` is 0 AND the score is not drift-locked \
            \   (`SET-SINGLE-SHARE-WEIGHT`, `ENABLE-DEB-BOOST`, both boost links, the SF and \
            \   NF definition revisions). Those are genuinely safe today; the lock gives a \
            \   clearer refusal and one fewer thing to reason about. \
            \ \
            \ IT DOES NOT ASSUME CLASS 1. Only class-1 scores can currently be made critical, \
            \ but that rule lives in `TS02-C3::AQP-SCR|A_MakeScoreCritical`, not here -- so the \
            \ SF and NF definition gates get the check too. A module that assumed a restriction \
            \ enforced somewhere else would acquire a silent hole the day that restriction was \
            \ relaxed. \
            \ \
            \ ROTATING OWNERSHIP IS THE ONE EXCEPTION and `SCR|C>ROTATE-OWNERSHIP-SCORE` does \
            \ NOT call this. It moves no weight and changes no weight basis; it changes who may \
            \ manage a score that, while critical, cannot be managed anyway. Blocking it would \
            \ mean a critical score whose owner loses their key can never be recovered without \
            \ first ejecting -- an admin act on a different module, for a problem that is not \
            \ UNITY's. (ENGINEERING POSITION, not an owner ruling.) \
            \ \
            \ CALLED AFTER THE OWNERSHIP GATE, EVERY TIME, and that ordering is the 2026-09-14 \
            \ ruling applied: a non-owner must still be refused BY THE OWNERSHIP GATE, so that \
            \ deleting that gate would turn a test red rather than leave it green. Put this \
            \ first and every ownership check behind it becomes unreachable for exactly the \
            \ scores anyone would test with."
        (let
            (
                ;;READ FROM UNITY, NOT MIRRORED HERE. A local `critical:bool` column would be a
                ;;second source of truth for a fact UNITY owns, and the two would disagree the
                ;;first time a link or an ejection failed to write both.
                (ref-UVV:module{stoa-ns.UnityVestaVaultV1} stoa-ns.UNITY)
            )
            (enforce (not (ref-UVV::UR_UVV|IzScoreCritical score-id))
                (format
                    "Score {} is CRITICAL -- it is linked to the Unity Vesta Vault and its definition is frozen. Eject it from the vault first."
                    [score-id]))
        )
    )
    (defun UEV_ScoreEntityExists (score-entity-id:string)
        @doc "A slot may only be set to a score entity that EXISTS (owner ruling 2026-12-23). An \
            \ entity is either a TRIPLET id or a single SCORE id, so both tables are consulted -- \
            \ `with-default-read` on each, because an absent row is the thing being tested for \
            \ and must not abort before the verdict is reached."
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
        @doc "BINDS <executor> to <score-id>'s owner-konto. \
            \ \
            \ Eight entrypoints of this module reach CAP_EnforceAccountOwnership on \
            \ (UR_SCR|ScoreOwnerKonto score-id) -- a DERIVED account that names no actor, \
            \ HANDOFF 4g. This supplies the other half: that the account the caller NAMED is \
            \ that owner. \
            \ \
            \ THE MODULE WAS ALREADY WRITING THE ANSWER DOWN AND THROWING IT AWAY. Every one of \
            \ those eight defuns bound (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) in its \
            \ own `let` and never read it -- eight dead bindings, all of the SAME expression, \
            \ all reported by _deadbind. That is what 4g looks like from the inside: the \
            \ derived actor is so obviously the subject of the operation that somebody bound it \
            \ by reflex, and nothing in the signature had anywhere to put it. \
            \ (patron/executor canon 2.2, indirect route named, 2026-09-22.)"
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
        @doc "Create score-class 0 (LP). Costs GAS|ISSUE-SCORE IGNIS and UR_UsagePrice \"smart\" STOA from patron."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-LIQUIDITY-SCORE executor score-name precision lp-denominator mx-frozen mx-sleeping)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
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
        @doc "Create score-class 1 (DPTF). Costs GAS|ISSUE-SCORE IGNIS and UR_UsagePrice \"smart\" STOA from patron."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-TRUE-FUNGIBLE-SCORE executor score-name precision mx-frozen)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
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
        @doc "Create score-class 2 (DPOF, including special tokens). Caller sets mx-sleeping and mx-hibernated; mx-frozen defaults 2.0. \
            \ Costs GAS|ISSUE-SCORE IGNIS and UR_UsagePrice \"smart\" STOA from patron."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-ORTO-FUNGIBLE-SCORE executor score-name precision mx-sleeping mx-hibernated)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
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
        @doc "Create score-class 3 (DPSF). Costs GAS|ISSUE-SCORE IGNIS and UR_UsagePrice \"smart\" STOA from patron."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-SEMI-FUNGIBLE-SCORE executor score-name precision sft-equality)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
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
        @doc "Create score-class 4 (DPNF). Costs GAS|ISSUE-SCORE IGNIS and UR_UsagePrice \"smart\" STOA from patron."
        (P|UEV_IMC)
        (with-capability (SCR|C>ISSUE-NON-FUNGIBLE-SCORE executor score-name precision nft-score-model)
            (let
                (
                    (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    ;;
                    (score-id:string (ref-U|DALOS::UDC_Makeid score-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueScoreStoa))
                (XI_Issue score-name executor precision 4 BAR CT_MX_FROZEN_DEFAULT CT_MX_SLEEPING_DEFAULT CT_MX_HIBERNATED_DEFAULT true nft-score-model)
                (URCi_IssueScore executor [score-id])
            )
        )
    )
    ;;Management (SCR|Schema)
    (defun C_RotateOwnership:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string score-id:string)
        @doc "Transfers score ownership to <executee>. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>ROTATE-OWNERSHIP-SCORE reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Sets a score's can-upgrade and can-change-owner flags. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>CONTROL-SCORE reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CONTROL-SCORE score-id new-can-upgrade new-can-change-owner)
            (XI_Control score-id new-can-upgrade new-can-change-owner)
        )
        (URCi_Control score-id)
    )
    ;;Post-issuance: only C_EnableDebBoost (deb-boost defaults false). Multipliers, sft-equality, nft-score-model, links [..] set at issue.
    (defun C_CreateBoostClassLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string boost-class-id:string)
        @doc "Links a score to a BoostClass. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>CREATE-BOOST-CLASS-LINK-SCORE reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CREATE-BOOST-CLASS-LINK-SCORE score-id boost-class-id)
            (XI_CreateBoostClassLink score-id boost-class-id)
        )
        (URCi_CreateBoostClassLink score-id)
    )
    (defun C_CreateBoostLink:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string boost-score-id:string)
        @doc "Links a score to a boosting score. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>CREATE-BOOST-LINK-SCORE reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>CREATE-BOOST-LINK-SCORE score-id boost-score-id)
            (XI_CreateBoostLink score-id boost-score-id)
        )
        (URCi_CreateBoostLink score-id)
    )
    (defun C_EnableDebBoost:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string)
        @doc "Turns deb-boost on -- irreversible. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>ENABLE-DEB-BOOST-SCORE reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>ENABLE-DEB-BOOST-SCORE score-id)
            (XI_EnableDebBoost score-id)
        )
        (URCi_EnableDebBoost score-id)
    )
    (defun C_SetSingleShareWeight:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string flag:bool)
        @doc "Sets whether an equity collection's RAW SHARE (nonce 1) carries weight on this score. \
            \ Reversible; refuses unless the score is empty and not drift-locked. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- SCR|C>SET-SINGLE-SHARE-WEIGHT reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)), ownership of a \
            \ DERIVED account that names no actor (HANDOFF 4g), and UEV_ExecutorIzScoreOwner binds \
            \ the declared executor to that same owner. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>SET-SINGLE-SHARE-WEIGHT score-id flag)
            (XI_SetSingleShareWeight score-id flag)
        )
        (URCi_SetSingleShareWeight score-id)
    )
    (defun C_LockScoreDrift:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string score-id:string)
        @doc "Permanently marks a score as drift-proof -- irreversible, and a PRECONDITION for the \
            \ FVT-level streaming latch. \
            \ \
            \ A locked score's stored weights cannot move between stakes, which is what makes a \
            \ time-streamed inject honest: C_InjectStream divides by the stored total-deb mirror \
            \ and pays against stored per-member deb for the stream's whole duration, with no fix \
            \ loop and no freshness enforce. See SCR|C>LOCK-SCORE-DRIFT for why deb-boost and \
            \ boost-class-link are the exact two conditions. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>LOCK-SCORE-DRIFT reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (UEV_ExecutorIzScoreOwner executor score-id)
        (with-capability (SCR|C>LOCK-SCORE-DRIFT score-id)
            (XI_LockScoreDrift score-id)
        )
        (URCi_LockScoreDrift score-id)
    )
    (defun C_IssueTriplet:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string bronze-score-id:string silver-score-id:string golden-score-id:string)
        @doc "Bundles three issued scores into one triplet T|bronze|silver|golden. Costs \
            \ GAS|ISSUE-TRIPLET IGNIS. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- SCR|C>ISSUE-TRIPLET resolves it in \
            \ place. The capability binds (= executor owner-konto) inside its compound enforce \
            \ AND separately runs (CAP_EnforceAccountOwnership owner-konto) on the same derived \
            \ account, so both halves of HANDOFF 4g are already present: the authority is \
            \ proven and the actor is named against it. This is the one entrypoint in the \
            \ module that needed neither a binder nor a rename -- it was written correctly \
            \ before the canon existed. \
            \ \
            \ Its dead (owner-konto (UR_SCR|ScoreOwnerKonto silver-score-id)) let-binding was \
            \ removed at the same turn: the capability reads the BRONZE score's owner and \
            \ enforces the three are identical, so this second read of a different score was \
            \ both unused and, had anything ever read it, redundant. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
        @doc "Writes per-nonce score values for a semi-fungible. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>ISSUE-SF-SCORE-DEFINITION reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Writes per-trait score values for a non-fungible. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|XI>X_ISSUE-NF-SCORE-DEFINITION reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Writes per-set-class score values for a non-fungible. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|XI>X_ISSUE-NF-SCORE-DEFINITION reaches \
            \ (CAP_EnforceAccountOwnership (UR_SCR|ScoreOwnerKonto score-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzScoreOwner \
            \ binds the declared executor to that same owner. It REPLACES a dead \
            \ (owner-konto (UR_SCR|ScoreOwnerKonto score-id)) binding that this function \
            \ computed and discarded. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Define a SINGLE score-entity model (the scoring spec for one score + its SF definition). model-id \
            \ from model-name (UDC_Makeid). P|UEV_IMC + SCR|C>ISSUE-SINGLE-SCORE-MODEL. Bills GAS|ISSUE-SCORE-MODEL."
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
        @doc "Combine three SINGLE models into a TRIPLET score-entity model. model-id from model-name. \
            \ P|UEV_IMC + SCR|C>COMBINE-TRIPLET-SCORE-MODEL. Bills GAS|ISSUE-SCORE-MODEL."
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
        @doc "FACTORY: issue a score entity conforming to <model-id>, owned by <executor>, named <agency-name>. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. SCR|C>ISSUE-SCORE-FROM-MODEL proves only \
            \ that the model exists. Each score the factory mints goes through the same-module \
            \ XI_IssueOneFromModel, which acquires SCR|XI>ISSUE-SCORE, and THAT runs \
            \ CAP_EnforceAccountOwnership on the owner -- the executor. FORWARDED cannot see it \
            \ because the hop is internal, so the route is stated here. \
            \ single → 1 SF score named agency-name + its definition; triplet → 3 sub-scores named \
            \ agency-name+Bronze/Silver/Golden (from the sub single-models) + XI_IssueTriplet. agency-name must be a \
            \ valid, globally-unique score-name (collision ⇒ rejected). Returns the (score | triplet) id in \
            \ output[0]. P|UEV_IMC + SCR|C>ISSUE-SCORE-FROM-MODEL (composes SECURE). Bills GAS|ISSUE-SCORE-MODEL."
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

(create-table P|T)
(create-table P|MT)
;;
(create-table SCR|T|Score)
(create-table SCR|T|UserScore)
(create-table SCR|T|SleepStake)
(create-table SCR|T|SF|Score)
(create-table SCR|T|NF|TraitScore)
(create-table SCR|T|NF|ClassScore)
(create-table SCR|T|SF|DefRevision)
(create-table SCR|T|NF|DefRevision)
(create-table SCR|T|NF|TraitKeys)
(create-table SCR|T|Triplet)
(create-table SCR|T|ScoreEntityModel)
(create-table SCR|T|DebAllocation)
(create-table SCR|T|BoostAllocation)