;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 10 of 17
;; This is STEP 10 of 18 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-9 must have run first, including the init steps between deploys.
;; 2 source file(s), 556,682 gas measured in the REPL gas model, 341,405 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact
;;
;; TOTAL: 2 interface(s), 2 module(s), 26 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact
;;      interface  AcquisitionScoresV17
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
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact ============
(interface AcquisitionScoresV17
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
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV11.SCR|SF|Schema}] (score-id:string dpsf-id:string))
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV11.SCR|NF|TraitSchema}] (score-id:string dpnf-id:string))
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV11.SCR|NF|ClassSchema}] (score-id:string dpnf-id:string))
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
    (defun URCi_IssueTriplet:object{IgnisCollectorV4.OutputCumulator} (silver-score-id:string output:[string]))
    (defun URCi_IssueSemiFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string nonces:[integer]))
    (defun URCi_IssueNonFungibleScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string trait-keys:[string]))
    (defun URCi_IssueNonFungibleSetScoreDefinition:object{IgnisCollectorV4.OutputCumulator} (score-id:string dpnf-nonce-classes:[integer]))
    (defun URCi_IssueScoreModel:object{IgnisCollectorV4.OutputCumulator} (op-key:string patron:string output:[string]))
    (defun URCi_CombineTripletModel:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun UEV_NonFungibleScoreDefinition
        (score-id:string dpnf-id:string trait-score-values:[decimal] trait-keys:[string] trait-values:[string] dpnf-nonce-classes:[integer])
    )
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
    (implements AcquisitionScoresV17)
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
    (deftable SCR|T|Score:{AcquisitionSchemasV11.SCR|Schema})                         
    (defschema SCR|SleepStake
        remaining-at-stake:decimal          
    )
    (deftable SCR|T|UserScore:{AcquisitionSchemasV11.SCR|UserSchema})                 
    (deftable SCR|T|SleepStake:{SCR|SleepStake})                                            
    (deftable SCR|T|SF|Score:{AcquisitionSchemasV11.SCR|SF|Schema})                   
    (deftable SCR|T|NF|TraitScore:{AcquisitionSchemasV11.SCR|NF|TraitSchema})         
    (deftable SCR|T|NF|ClassScore:{AcquisitionSchemasV11.SCR|NF|ClassSchema})         
    (deftable SCR|T|SF|DefRevision:{AcquisitionSchemasV11.SCR|SF|DefRevision})        
    (deftable SCR|T|NF|DefRevision:{AcquisitionSchemasV11.SCR|NF|DefRevision})        
    (deftable SCR|T|NF|TraitKeys:{AcquisitionSchemasV11.SCR|NF|TraitKeys})            
    (deftable SCR|T|Triplet:{AcquisitionSchemasV11.SCR|Triplet})                      
    (deftable SCR|T|ScoreEntityModel:{AcquisitionSchemasV11.SCR|ScoreEntityModel})    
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
    (defun UDC_SCR|UserSchema:object{AcquisitionSchemasV11.SCR|UserSchema}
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
    (defun UDC_SCR|SingularUserScoreDelta:object{AcquisitionSchemasV11.SCR|SingularUserScoreDelta}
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
    (defun UDC_SCR|Schema:object{AcquisitionSchemasV11.SCR|Schema}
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
    (defun UDC_SCR|SF|Schema:object{AcquisitionSchemasV11.SCR|SF|Schema}
        (a:decimal b:string c:string d:integer)
        {"nonce-score-value" : a
        ,"score-id"          : b
        ,"dpsf-id"           : c
        ,"nonce"             : d}
    )
    (defun UDC_SCR|SF|DefRevision:object{AcquisitionSchemasV11.SCR|SF|DefRevision}
        (a:integer b:string c:string)
        {"revision-nonce" : a
        ,"score-id"       : b
        ,"dpsf-id"        : c}
    )
    (defun UDC_SCR|NF|TraitSchema:object{AcquisitionSchemasV11.SCR|NF|TraitSchema}
        (a:decimal b:string c:string d:string e:string)
        {"trait-score-value" : a
        ,"score-id"          : b
        ,"dpnf-id"           : c
        ,"trait-key"         : d
        ,"trait-value"       : e}
    )
    (defun UDC_SCR|NF|ClassSchema:object{AcquisitionSchemasV11.SCR|NF|ClassSchema}
        (a:decimal b:string c:string d:integer)
        {"trait-score-value"  : a
        ,"score-id"           : b
        ,"dpnf-id"            : c
        ,"dpnf-nonce-class"   : d}
    )
    (defun UDC_SCR|NF|DefRevision:object{AcquisitionSchemasV11.SCR|NF|DefRevision}
        (ga:integer tr:integer cl:integer score-id:string dpnf-id:string)
        {"global-revision-nonce" : ga
        ,"trait-revision-nonce"  : tr
        ,"class-revision-nonce"  : cl
        ,"score-id"              : score-id
        ,"dpnf-id"               : dpnf-id}
    )
    (defun UDC_SCR|Triplet:object{AcquisitionSchemasV11.SCR|Triplet}
        (bronze-score-id:string silver-score-id:string golden-score-id:string triplet-category:string triplet-id:string true-triplet:bool)
        {"bronze-score-id"  : bronze-score-id
        ,"silver-score-id"  : silver-score-id
        ,"golden-score-id"  : golden-score-id
        ,"triplet-category" : triplet-category
        ,"triplet-id"       : triplet-id
        ,"true-triplet"     : true-triplet}
    )
    (defun UDC_SCR|ScoreEntityModel:object{AcquisitionSchemasV11.SCR|ScoreEntityModel}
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
    (defun URC_NFTraitKeysList:[string] (score-id:string dpnf-id:string)
        (with-default-read SCR|T|NF|TraitKeys (UCk_NFTraitKeys score-id dpnf-id)
            {"trait-keys" : []}
            {"trait-keys" := tk}
            tk)
    )
    (defun UR_SCR|Score:object{AcquisitionSchemasV11.SCR|Schema} (score-id:string)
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
    (defun UR_U-SCR|UserScore:object{AcquisitionSchemasV11.SCR|UserSchema} (ouronet-account:string pool-id:string score-id:string)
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
    (defun UR_S-DEF|SFScore:object{AcquisitionSchemasV11.SCR|SF|Schema} (score-id:string dpsf-id:string nonce:integer)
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
    (defun UR_N-DEF|NFTraitScore:object{AcquisitionSchemasV11.SCR|NF|TraitSchema} (score-id:string dpnf-id:string trait-key:string trait-value:string)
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
    (defun UR_N-DEF|NFClassScore:object{AcquisitionSchemasV11.SCR|NF|ClassSchema} (score-id:string dpnf-id:string dpnf-nonce-class:integer)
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
    (defun UR_S-DEF-REV|SFDefRevision:object{AcquisitionSchemasV11.SCR|SF|DefRevision} (score-id:string dpsf-id:string)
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
    (defun UR_N-DEF-REV|NFDefRevision:object{AcquisitionSchemasV11.SCR|NF|DefRevision} (score-id:string dpnf-id:string)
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
    (defun UR_SCR|Triplet:object{AcquisitionSchemasV11.SCR|Triplet} (triplet-id:string)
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
    (defun URC_SingularUserScoreDeltaFromSignedUserBase:object{AcquisitionSchemasV11.SCR|SingularUserScoreDelta}
        (ouronet-account:string pool-id:string score-id:string signed-user-base-delta:decimal)
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (scr:object{AcquisitionSchemasV11.SCR|Schema} (UR_SCR|Score score-id))
                (p:integer (at "precision" scr))
                (bcl:string (at "boost-class-link" scr))
                (bl:string (at "boost-link" scr))
                (db-boost:bool (at "deb-boost" scr))
                (old-u:object{AcquisitionSchemasV11.SCR|UserSchema} (UR_U-SCR|UserScore ouronet-account pool-id score-id))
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
                (prom:decimal
                    (if (= bcl BAR)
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
                    (if db-boost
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
    (defun UR_SCR|ScoreEntityModel:object{AcquisitionSchemasV11.SCR|ScoreEntityModel} (model-id:string)
        (read SCR|T|ScoreEntityModel model-id)
    )
    (defun UR_SCR|ModelEntityType:integer (model-id:string)
        (at "entity-type" (read SCR|T|ScoreEntityModel model-id ["entity-type"]))
    )
    (defun URH_SCR|AllScoreIds:[string] ()
        (keys SCR|T|Score)
    )
    (defun URH_SCR|SFScoreDefinition:[object{AcquisitionSchemasV11.SCR|SF|Schema}]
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
    (defun URH_SCR|NFTraitScoreDefinition:[object{AcquisitionSchemasV11.SCR|NF|TraitSchema}]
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
    (defun URH_SCR|NFClassScoreDefinition:[object{AcquisitionSchemasV11.SCR|NF|ClassSchema}]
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
    (defun WI_Score:string
        (score-id:string row:object{AcquisitionSchemasV11.SCR|Schema})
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
        (score-id:string scr:object{AcquisitionSchemasV11.SCR|Schema} d:object{AcquisitionSchemasV11.SCR|SingularUserScoreDelta})
        (require-capability (SECURE))
        (let
            (
                (p:integer (at "precision" scr))
                (fresh:object{AcquisitionSchemasV11.SCR|Schema} (UR_SCR|Score score-id))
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
        (score-id:string scr:object{AcquisitionSchemasV11.SCR|Schema} d:object{AcquisitionSchemasV11.SCR|SingularUserScoreDelta})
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
        (ouronet-account:string pool-id:string score-id:string row:object{AcquisitionSchemasV11.SCR|UserSchema})
        (require-capability (SECURE))
        (write SCR|T|UserScore (UCk_UserScore ouronet-account pool-id score-id) row)
    )
    (defun WW_SFScore:string
        (score-id:string dpsf-id:string nonce:integer row:object{AcquisitionSchemasV11.SCR|SF|Schema})
        (require-capability (SECURE))
        (write SCR|T|SF|Score (UCk_SFScore score-id dpsf-id nonce) row)
    )
    (defun WW_NFTraitScore:string
        (score-id:string dpnf-id:string trait-key:string trait-value:string row:object{AcquisitionSchemasV11.SCR|NF|TraitSchema})
        (require-capability (SECURE))
        (write SCR|T|NF|TraitScore (UCk_NFTraitScore score-id dpnf-id trait-key trait-value) row)
    )
    (defun WW_NFClassScore:string
        (score-id:string dpnf-id:string dpnf-nonce-class:integer row:object{AcquisitionSchemasV11.SCR|NF|ClassSchema})
        (require-capability (SECURE))
        (write SCR|T|NF|ClassScore (UCk_NFClassScore score-id dpnf-id dpnf-nonce-class) row)
    )
    (defun WW_SFDefRevision:string
        (score-id:string dpsf-id:string row:object{AcquisitionSchemasV11.SCR|SF|DefRevision})
        (require-capability (SECURE))
        (write SCR|T|SF|DefRevision (UCk_SFDefRevision score-id dpsf-id) row)
    )
    (defun WW_NFDefRevision:string
        (score-id:string dpnf-id:string row:object{AcquisitionSchemasV11.SCR|NF|DefRevision})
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
        (triplet-id:string row:object{AcquisitionSchemasV11.SCR|Triplet})
        (require-capability (SECURE))
        (insert SCR|T|Triplet triplet-id row)
    )
    (defun WI_ScoreEntityModel:string (model-id:string row:object{AcquisitionSchemasV11.SCR|ScoreEntityModel})
        (require-capability (SECURE))
        (insert SCR|T|ScoreEntityModel model-id row)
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
        (let
            (
                (scr:object{AcquisitionSchemasV11.SCR|Schema} (UR_SCR|Score score-id))
                (d:object{AcquisitionSchemasV11.SCR|SingularUserScoreDelta}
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
                (m:object{AcquisitionSchemasV11.SCR|ScoreEntityModel} (UR_SCR|ScoreEntityModel single-model-id))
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
                                        (m:object{AcquisitionSchemasV11.SCR|ScoreEntityModel} (UR_SCR|ScoreEntityModel model-id))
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


;; --- tables for 02_SCORE.pact (13 defined) ---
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
    (deftable AQP|T|Pool:{AcquisitionSchemasV11.AQP|Schema})                                  
    (deftable AQP|T|DPTFTracker:{AcquisitionSchemasV11.AQP|TrueFungibleTracker})              
    (deftable AQP|T|DPOFTracker:{AcquisitionSchemasV11.AQP|OrtoFungibleTracker})              
    (deftable AQP|T|DPSFTracker:{AcquisitionSchemasV11.AQP|SemiFungibleTracker})              
    (deftable AQP|T|DPNFTracker:{AcquisitionSchemasV11.AQP|NonFungibleTracker})               
    (deftable AQP|T|BenDptfTotal:{AcquisitionSchemasV11.AQP|BenDptfTotal})                    
    (deftable AQP|T|BenDpsfNonceTotal:{AcquisitionSchemasV11.AQP|BenDpsfNonceTotal})          
    (deftable AQP|T|BenDpnfNonceTotal:{AcquisitionSchemasV11.AQP|BenDpnfNonceTotal})          
    (deftable AQP|T|BenDpsfAnkMeta:{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta})                
    (deftable AQP|T|BenDpnfAnkMeta:{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta})                
    (deftable AQP|T|UserOccupancy:{AcquisitionSchemasV11.AQP|UserOccupancy})                  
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
    (defun UDC_AQP|TrueFungibleTracker:object{AcquisitionSchemasV11.AQP|TrueFungibleTracker}
        (bal:decimal pool-id:string dptf-id:string owner-id:string beneficiary-id:string)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dptf-id"          : dptf-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id}
    )
    (defun UDC_AQP|OrtoFungibleTracker:object{AcquisitionSchemasV11.AQP|OrtoFungibleTracker}
        (bal:decimal pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dpof-id"          : dpof-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|SemiFungibleTracker:object{AcquisitionSchemasV11.AQP|SemiFungibleTracker}
        (bal:decimal pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dpsf-id"          : dpsf-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|NonFungibleTracker:object{AcquisitionSchemasV11.AQP|NonFungibleTracker}
        (bal:decimal pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer)
        {"balance"          : bal
        ,"pool-id"          : pool-id
        ,"dpnf-id"          : dpnf-id
        ,"owner-id"         : owner-id
        ,"beneficiary-id"   : beneficiary-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|BenDptfTotal:object{AcquisitionSchemasV11.AQP|BenDptfTotal}
        (total:decimal sync-count:integer beneficiary-id:string dptf-id:string)
        {"total-balance"        : total
        ,"last-ank-sync-count"  : sync-count
        ,"beneficiary-id"       : beneficiary-id
        ,"dptf-id"              : dptf-id}
    )
    (defun UDC_AQP|BenDpsfNonceTotal:object{AcquisitionSchemasV11.AQP|BenDpsfNonceTotal}
        (amount:integer beneficiary-id:string dpsf-id:string nonce:integer)
        {"amount"           : amount
        ,"beneficiary-id"   : beneficiary-id
        ,"dpsf-id"          : dpsf-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|BenDpnfNonceTotal:object{AcquisitionSchemasV11.AQP|BenDpnfNonceTotal}
        (amount:integer beneficiary-id:string dpnf-id:string nonce:integer)
        {"amount"           : amount
        ,"beneficiary-id"   : beneficiary-id
        ,"dpnf-id"          : dpnf-id
        ,"nonce"            : nonce}
    )
    (defun UDC_AQP|BenDpsfAnkMeta:object{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta}
        (sync-count:integer active-nonce-count:integer beneficiary-id:string dpsf-id:string)
        {"last-ank-sync-count"  : sync-count
        ,"active-nonce-count"   : active-nonce-count
        ,"beneficiary-id"       : beneficiary-id
        ,"dpsf-id"              : dpsf-id}
    )
    (defun UDC_AQP|BenDpnfAnkMeta:object{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta}
        (sync-count:integer active-nonce-count:integer beneficiary-id:string dpnf-id:string)
        {"last-ank-sync-count"  : sync-count
        ,"active-nonce-count"   : active-nonce-count
        ,"beneficiary-id"       : beneficiary-id
        ,"dpnf-id"              : dpnf-id}
    )
    (defun UDC_AQP|UserOccupancy:object{AcquisitionSchemasV11.AQP|UserOccupancy}
        (unn:integer pool-id:string beneficiary-id:string)
        {"unn"                  : unn
        ,"pool-id"              : pool-id
        ,"beneficiary-id"       : beneficiary-id}
    )
    (defun UDC_AQP|Schema:object{AcquisitionSchemasV11.AQP|Schema}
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
    (defun UDC_AQP|DelegationSchema:object{AcquisitionSchemasV11.AQP|Schema}
        (aqp-class:integer asset-id:string aqp-id:string
         delegation-fvt:string delegation-operator:string delegation-floor:decimal)
        (+ {"delegation-fvt"      : delegation-fvt
           ,"delegation-operator" : delegation-operator
           ,"delegation-floor"    : delegation-floor}
           (UDC_AQP|Schema aqp-class asset-id aqp-id))
    )
    (defun UDC_AQP|SchemaWithScoreSlots:object{AcquisitionSchemasV11.AQP|Schema}
        (pool:object{AcquisitionSchemasV11.AQP|Schema}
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
    (defun UDC_AQP|SchemaWithScoreAtSlot:object{AcquisitionSchemasV11.AQP|Schema}
        (pool:object{AcquisitionSchemasV11.AQP|Schema} slot-index:integer score-id:string)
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
    (defun UR_AQP|Pool:object{AcquisitionSchemasV11.AQP|Schema} (pool-id:string)
        (read AQP|T|Pool pool-id)
    )
    (defun UR_AQP|PoolAqpClass:integer (pool-id:string)
        (at "aqp-class" (read AQP|T|Pool pool-id ["aqp-class"]))
    )
    (defun URC_AQP|ScoreMxChangeSafe:bool (score-id:string)
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
    (defun UR_AQP|DPTFTracker:object{AcquisitionSchemasV11.AQP|TrueFungibleTracker}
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
    (defun UR_AQP|BenDptfTotal:object{AcquisitionSchemasV11.AQP|BenDptfTotal}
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
    (defun UR_AQP|BenDpsfNonceTotal:object{AcquisitionSchemasV11.AQP|BenDpsfNonceTotal}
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
    (defun UR_AQP|BenDpsfAnkMeta:object{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta}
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
    (defun UR_AQP|BenDpnfNonceTotal:object{AcquisitionSchemasV11.AQP|BenDpnfNonceTotal}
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
    (defun UR_AQP|BenDpnfAnkMeta:object{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta}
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
    (defun UR_AQP|DPOFTracker:object{AcquisitionSchemasV11.AQP|OrtoFungibleTracker}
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
    (defun UR_AQP|DPSFTracker:object{AcquisitionSchemasV11.AQP|SemiFungibleTracker}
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
    (defun UR_AQP|DPNFTracker:object{AcquisitionSchemasV11.AQP|NonFungibleTracker}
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
        (pool-id:string row:object{AcquisitionSchemasV11.AQP|Schema})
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
        (pool-id:string dptf-id:string owner-id:string beneficiary-id:string row:object{AcquisitionSchemasV11.AQP|TrueFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPTFTracker (UCk_DPTFTracker pool-id dptf-id owner-id beneficiary-id) row)
    )
    (defun WW_DPOFTracker:string
        (pool-id:string dpof-id:string owner-id:string beneficiary-id:string nonce:integer row:object{AcquisitionSchemasV11.AQP|OrtoFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPOFTracker (UCk_DPOFTracker pool-id dpof-id owner-id beneficiary-id nonce) row)
    )
    (defun WW_DPSFTracker:string
        (pool-id:string dpsf-id:string owner-id:string beneficiary-id:string nonce:integer row:object{AcquisitionSchemasV11.AQP|SemiFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPSFTracker (UCk_DPSFTracker pool-id dpsf-id owner-id beneficiary-id nonce) row)
    )
    (defun WW_DPNFTracker:string
        (pool-id:string dpnf-id:string owner-id:string beneficiary-id:string nonce:integer row:object{AcquisitionSchemasV11.AQP|NonFungibleTracker})
        (require-capability (SECURE))
        (write AQP|T|DPNFTracker (UCk_DPNFTracker pool-id dpnf-id owner-id beneficiary-id nonce) row)
    )
    (defun WW_BenDptfTotal:string
        (beneficiary-id:string dptf-id:string row:object{AcquisitionSchemasV11.AQP|BenDptfTotal})
        (require-capability (SECURE))
        (write AQP|T|BenDptfTotal (UCk_BenDptfTotal beneficiary-id dptf-id) row)
    )
    (defun WU_BenDptfTotal|LastAnkSyncCount:string
        (beneficiary-id:string dptf-id:string row:object{AcquisitionSchemasV11.AQP|BenDptfTotal} sync-count:integer)
        (require-capability (SECURE))
        (update AQP|T|BenDptfTotal (UCk_BenDptfTotal beneficiary-id dptf-id)
            {"last-ank-sync-count": sync-count}
        )
    )
    (defun WW_BenDpsfNonceTotal:string
        (beneficiary-id:string dpsf-id:string nonce:integer row:object{AcquisitionSchemasV11.AQP|BenDpsfNonceTotal})
        (require-capability (SECURE))
        (write AQP|T|BenDpsfNonceTotal (UCk_BenDpsfNonceTotal beneficiary-id dpsf-id nonce) row)
    )
    (defun WW_BenDpnfNonceTotal:string
        (beneficiary-id:string dpnf-id:string nonce:integer row:object{AcquisitionSchemasV11.AQP|BenDpnfNonceTotal})
        (require-capability (SECURE))
        (write AQP|T|BenDpnfNonceTotal (UCk_BenDpnfNonceTotal beneficiary-id dpnf-id nonce) row)
    )
    (defun WW_BenDpsfAnkMeta:string
        (beneficiary-id:string dpsf-id:string row:object{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta})
        (require-capability (SECURE))
        (write AQP|T|BenDpsfAnkMeta (UCk_BenDpsfAnkMeta beneficiary-id dpsf-id) row)
    )
    (defun WU_BenDpsfAnkMeta|LastAnkSyncCount:string
        (beneficiary-id:string dpsf-id:string row:object{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta} sync-count:integer)
        (require-capability (SECURE))
        (write AQP|T|BenDpsfAnkMeta (UCk_BenDpsfAnkMeta beneficiary-id dpsf-id)
            (UDC_AQP|BenDpsfAnkMeta sync-count (at "active-nonce-count" row) beneficiary-id dpsf-id)
        )
    )
    (defun WW_BenDpnfAnkMeta:string
        (beneficiary-id:string dpnf-id:string row:object{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta})
        (require-capability (SECURE))
        (write AQP|T|BenDpnfAnkMeta (UCk_BenDpnfAnkMeta beneficiary-id dpnf-id) row)
    )
    (defun WU_BenDpnfAnkMeta|LastAnkSyncCount:string
        (beneficiary-id:string dpnf-id:string row:object{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta} sync-count:integer)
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
                (meta:object{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta} (UR_AQP|BenDpsfAnkMeta beneficiary-id dpsf-id))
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
                (meta:object{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta} (UR_AQP|BenDpnfAnkMeta beneficiary-id dpnf-id))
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
                        (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (row:object{AcquisitionSchemasV11.AQP|BenDptfTotal} (UR_AQP|BenDptfTotal beneficiary-id dptf-id))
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
                            (row:object{AcquisitionSchemasV11.AQP|BenDpsfAnkMeta} (UR_AQP|BenDpsfAnkMeta beneficiary-id collectable-id))
                        )
                        (WU_BenDpsfAnkMeta|LastAnkSyncCount beneficiary-id collectable-id row live-count)
                    )
                    (let
                        (
                            (row:object{AcquisitionSchemasV11.AQP|BenDpnfAnkMeta} (UR_AQP|BenDpnfAnkMeta beneficiary-id collectable-id))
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
                        (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                        (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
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

