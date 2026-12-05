;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 16 of 23
;; This is STEP 16 of 24 in the full sequence (see Deploy/MANIFEST.md).
;; Steps 1-15 must have run first, including the init steps between deploys.
;; 1 source file(s), 347,555 gas measured in the REPL gas model, 293,707 bytes
;;
;; Source files in this transaction, IN ORDER (do not reorder):
;;   1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
;;
;; TOTAL: 1 interface(s), 1 module(s), 5 table(s)
;; What it DEPLOYS, in load order:
;;   -- 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact
;;      interface  AcquisitionFarmsVaultsTreasuriesV12
;;      module     AQP-FVT
;;      table      P|T
;;      table      P|MT
;;      table      FVT|T
;;      table      FVT|T|VacateFreeze
;;      table      FVT|T|SweepProgress
;;
;; Paste this whole file as ONE transaction. It needs the Ouronet admin signature
;; and the `ouronet-ns` namespace, which the first line sets.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; ===== 1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact ==============
(interface AcquisitionFarmsVaultsTreasuriesV12
    @doc "Interface for the AQP reward-distribution layer (Farms/Vaults/Treasuries). \
        \ Declares readers for FVT config, member score-entity links, RPS (reward-per-share) \
        \ global/member/user/stream accumulators, and per-user presence/weight state; UC_ \
        \ key builders; and the CC_*StakeFlow, CC_Inject/InjectStream/InjectFinalize, \
        \ CC_Collect, CC_SweepRevokeAnchor/SweepBegin, CC_UnstaleMyScores and FVT config C_ \
        \ entrypoints returning IGNIS OutputCumulators."
    (defun GOV|Demiurgoi ())
    (defun UCk_ScoreEntityLink:string (fvt-id:string score-entity-id:string))
    (defun UCk_RpsGlobal:string (fvt-id:string dptf-id:string))
    (defun UCk_RpsMember:string (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UCk_RpsUser:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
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
    (defun C_IssueScoreFromLatchedTemplate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string base-name:string))
    (defun CC_LatchFarmTemplate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string))
    (defun C_ClearFarmTemplate:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string))
    (defun C_RegisterScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string))
    (defun C_AdmitScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun C_RejectScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun C_WithdrawScoreEntity:object{IgnisCollectorV4.OutputCumulator} (patron:string executor:string fvt-id:string score-entity-id:string))
    (defun UEV_FarmMembershipOk (fvt-id:string score-entity-type:integer score-entity-id:string))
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
    (defun URC_FvtUserStillPresent:bool (fvt-id:string user-id:string))
    (defun URC_InjectDenominator:decimal (fvt-id:string))
    (defun URC_LiveClaimable:decimal (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string dptf-id:string))
    (defun URC_MemberEffectiveCapture:decimal (fvt-id:string score-entity-id:string))
    (defun URC_MemberLevel2Weight:decimal (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string))
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string))
    (defun URC_ScoreEntityUserWeight:decimal (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string))
    (defun URC_StakeScoreDeltaSum:decimal (pool-id:string))
    (defun URC_StreamStatus:object (fvt-id:string dptf-id:string))
    (defun URC_UserTier1AvailableRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string deb-user:decimal))
    (defun URCi_CollectFull:decimal (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string))
    (defun URH_FvtEnabledScoreEntityIdsForFvt:[string] (fvt-id:string))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string))
    (defun UR_ExternalOracle:bool ())
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-QS|BronzeSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|GoldSplit:[integer] (fvt-id:string dptf-id:string))
    (defun UR_FVT-QS|Mode:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|CurrentRps:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|RoyaltyRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|StreamUnreleased:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|UnclaimedCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT-RG|DormantClaimCount:integer (fvt-id:string dptf-id:string))
    (defun UR_FVT|EarningLegCount:integer (fvt-id:string))
    (defun UR_FVT-SEL|EarningUserCount:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT-MV|DormantClaimCount:integer (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RG|ZombieRewards:decimal (fvt-id:string dptf-id:string))
    (defun UR_FVT-RM|LastFarmRpsG:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RM|MemberDebRps:decimal (fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|LastRps:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-RU|PendingRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string))
    (defun UR_FVT-SEL|CaptureUnits:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|CaptureWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Delegation:bool (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Enabled:bool (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|GhostTvlWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|OracleTs:time (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|Swpair:string (fvt-id:string score-entity-id:string))
    (defun UR_FVT-SEL|TotalLaneWeight:decimal (fvt-id:string score-entity-id:string))
    (defun UR_FVT-UP|IsPresent:bool (fvt-id:string ouronet-account:string))
    (defun UR_FVT|EnabledRewardCount:integer (fvt-id:string))
    (defun UR_FVT|FvtClass:integer (fvt-id:string))
    (defun UR_FVT|MembershipMode:string (fvt-id:string))
    (defun UR_FVT|Mosaic:bool (fvt-id:string))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string))
    (defun UR_FVT|SplitMode:string (fvt-id:string))
    (defun UR_FVT|StreamEligible:bool (fvt-id:string))
    (defun UR_FVT|TotalDebScore:decimal (fvt-id:string))
    (defun UR_FVT|TotalGhostTvlWeight:decimal (fvt-id:string))
    (defun UR_OracleValidity:integer ())
    (defun CC_ClearPoolSweep:object{IgnisCollectorV4.OutputCumulator} (patron:string pool-id:string))
    (defun CC_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator} (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string))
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
)
(module AQP-FVT GOV
    @doc "THE FARM TEMPLATE GATE -- one predicate, called from every client function that can \
            \ put a member into a farm: C_AddScoreEntity, C_RegisterScoreEntity, \
            \ C_AdmitScoreEntity, and the enable branch of C_ToggleScoreEntityLink. \
            \ \
            \ IN THE `C_` BODIES, NOT THE DEFCAPS, and the exception is forced. The unlatched \
            \ branch needs the enabled-member count, and a `select` inside a defcap acquired \
            \ under another module's capability is refused -- measured: AQP-BOOT Step 11 aborted \
            \ with \"Operation disallowed in read-only or sys-only mode\". (FVT|C>LATCH-STREAM- \
            \ ELIGIBLE scans in a defcap and works, because it is acquired at the top of its own \
            \ C_ -- the rule is about the nesting.) COST: a door added later does not inherit \
            \ this. The four doors are listed above; a fifth must call it explicitly. \
            \ \
            \ TWO STATES. LATCHED: the candidate must match the pinned shape. UNLATCHED: the farm \
            \ must have NO enabled member -- which is what forces the latch to happen while there \
            \ is still exactly one member to take the template from. Disabling the lone member \
            \ returns the farm to that branch, which is the escape hatch for a wrong first pick."
    (implements OuronetPolicyV2)
    (implements AcquisitionFarmsVaultsTreasuriesV12)
    (defconst GOV|MD_FVT                                (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                                      (compose-capability (GOV|FVT_ADMIN)))
    (defcap GOV|FVT_ADMIN ()                            (enforce-guard GOV|MD_FVT))
    (defun GOV|Demiurgoi ()
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Remote governor for AQP|SC_NAME vault TFT legs (inject/collect). Registered on AQP-POOL P|T as FVT|RemoteAqpGov."
        true
    )
    (defcap P|SECURE-CALLER ()
        (compose-capability (P|FVT|CALLER))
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
        @doc "Registers <policy-guard> as a trusted inter-module caller of this module. \
            \ IDEMPOTENT: a guard already in the chain is left alone rather than appended \
            \ a second time. See OuronetPolicyV2 for why that is load-bearing."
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
        @doc "Revokes <policy-guard> from this module's guard chain. Removes EVERY occurrence, so \
            \ it doubles as the cleanup for duplicates left behind by the pre-idempotence append. \
            \ Refuses to drop this module's own SECURE seed -- see OuronetPolicyV2."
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
        @doc "Replaces this module's whole guard chain in one write -- the recovery hatch. \
            \ Deduplicates, and enforces that the module's own SECURE seed survives: without it \
            \ the module can no longer reach its own P|UEV_IMC-gated functions."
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
        @doc "Post-deploy (AQP-BOOT Step 0): FVT SECURE on AQP-SCORE + AQP-POOL IMP; \
            \ P|FVT|CALLER on TFT/DPOF/DPDC-T; FVT|RemoteAqpGov on AQP-POOL for inject/collect vault legs. \
            \ Vacate recipes live in AQP-VCT."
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
    (deftable FVT|T:{AcquisitionSchemasV10.FVT|Schema})                               
    (deftable FVT|T|VacateFreeze:{AcquisitionSchemasV10.FVT|VacateFreeze})            
    (deftable FVT|T|SweepProgress:{AcquisitionSchemasV10.FVT|SweepProgress})          
    (defcap SECURE ()
        true
    )
    (defcap FVT|C>RELEASE-SPECIAL-CUSTODIAL
        (patron:string pool-id:string executee:string dpof-id:string nonce:integer staked:decimal)
        @doc "Release a MATURED custodial sleeping position: dissolve the batch and pay the staker \
            \ its native counterpart. Patron pays IGNIS; composes SECURE. \
            \ \
            \ PERMISSIONLESS, AND THAT IS A GUARANTEE RATHER THAN A CONVENIENCE. A custodial stake \
            \ records `AQP|SC_NAME` in the tracker's owner column, which is what stops the staker \
            \ exiting early -- but it also means the staker cannot trigger the exit themselves, \
            \ because they do not own the pool's account. If release needed the pool owner's \
            \ signature, an absent owner could hold somebody's matured LP indefinitely. So anyone \
            \ may call it, and nobody can profit from doing so: the native tokens go to the \
            \ BENEFICIARY recorded in the tracker, never to the caller. \
            \ \
            \ MATURITY IS NOT CHECKED HERE as the authority -- `VST|XE>UNSLEEP` enforces it, by \
            \ the same `nonce-supply = culled-amount` test a user's own unsleep must pass. \
            \ Duplicating \
            \ it would be a second copy free to disagree, and the transaction is atomic, so an \
            \ early attempt unwinds the score and the tracker and then aborts on the real gate, \
            \ leaving nothing behind. One gate, in the module that owns the lock. \
            \ \
            \ What IS checked here is that there is a custodial position to release at all: a \
            \ tracker row keyed to the POOL as owner, carrying a positive balance."
        @event
        (enforce
            (> staked 0.0)
            "No custodial sleeping position for that (pool, dpof, nonce, beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV3} DPOF)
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
        @doc "Redirect who EARNS from an already-staked orto position -- including a sleeping \
            \ batch still inside its maturity lock -- without unstaking and restaking it. \
            \ <owner> stays the tracker owner throughout; only the beneficiary column moves. \
            \ \
            \ REPLACES `FVT|C>REASSIGN-CUSTODIAL-BENEFICIARY`, 2026-10-11 owner ruling. Custody \
            \ is retired: the staker never stops being the tracker owner, so a maturing sleeping \
            \ position already has an exit -- the owner's OWN ordinary unstake, once the lock \
            \ expires. What this adds is the thing an unstake cannot do: change who earns \
            \ WITHOUT waiting for maturity and without moving the asset at all. \
            \ \
            \ THE OWNER'S WORDS, verbatim: \"i am the owner of the staked batch, while \
            \ specifying a beneficiary (me or someone else) ... allowing switching directly for \
            \ the beneficiary while the batch is staked.\" \
            \ \
            \ NO TRANSFER-ROLE CHECK, and that is a consequence of the model rather than an \
            \ omission. The predecessor needed one because its release paid the NATIVE \
            \ counterpart to whoever was beneficiary at maturity -- a deferred delivery of the \
            \ asset. Here the asset NEVER goes to the beneficiary: `XE_OrtoFungibleTransfer` \
            \ always returns a position to `transfer-sender`, which is fixed to <owner> on every \
            \ ordinary unstake regardless of who held the beneficiary column. Reassignment is \
            \ therefore pure score/earnings bookkeeping with no claim on the underlying asset, \
            \ so the token's transfer rules have nothing to say about it. \
            \ \
            \ SIGNED BY THE OWNER, not the current beneficiary -- the owner is who is entitled to \
            \ decide who earns, exactly as they decide it at the original stake."
        @event
        (enforce
            (> staked 0.0)
            "No position for that (pool, dpof, nonce, owner, current beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "The same in-place switch as `FVT|C>REASSIGN-ORTO-BENEFICIARY`, for a staked NFT \
            \ (son=false) or SFT (son=true) nonce. Collectables carry no maturity lock at all -- \
            \ this exists purely because redirecting earnings without an unstake/restake round \
            \ trip is useful on its own, not because anything here is time-locked."
        @event
        (enforce
            (> staked 0)
            "No position for that (pool, collectable, nonce, owner, current beneficiary)"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Redirect part or all of who EARNS from an already-staked true-fungible position -- \
            \ native or its frozen counterpart -- without unstaking and restaking it. <owner> \
            \ stays the tracker owner throughout; only the beneficiary column moves, and only for \
            \ <amount> of it. \
            \ \
            \ THE TF COUNTERPART OF `FVT|C>REASSIGN-ORTO-BENEFICIARY`, with one real difference: \
            \ a TF position carries no nonce, so there is no natural all-or-nothing unit to move. \
            \ <amount> is bounded by the CURRENT tracker balance AND the cross-pool rollup for \
            \ <current-beneficiary> -- both checked here because `move-asset` false (in \
            \ `XI_TrueFungibleStakePhases`) skips the transfer leg that would otherwise enforce \
            \ sufficiency on an ordinary unstake. \
            \ \
            \ NO TRANSFER-ROLE CHECK, same reasoning as the OF cap: the asset never goes to the \
            \ beneficiary on an ordinary TF unstake either -- it always returns to <owner> -- so \
            \ reassignment is pure score/earnings bookkeeping with no claim on the underlying \
            \ asset. \
            \ \
            \ SIGNED BY THE OWNER, not the current beneficiary -- the owner is who is entitled to \
            \ decide who earns, exactly as they decide it at the original stake."
        @event
        (enforce
            (fold (and) true [(> amount 0.0) (<= amount staked) (<= amount rollup)])
            "Invalid amount: must be positive and not exceed the current staked/rollup balance"
        )
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Lift a pool's sweep freeze and return it to trading. Patron pays IGNIS; composes \
            \ SECURE. The real condition is `UEV_FVT|PoolReleasable`, enforced in the client body \
            \ because it scans. PERMISSIONLESS: there is no authority to grant -- the pool reopens \
            \ because the work is provably done, and anybody may be the one to notice, including a \
            \ holder who wants to exit a frozen pool."
        @event
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ISSUE-FVT
        (fvt-name:string owner-konto:string fvt-class:integer common-denominator:string)
        @doc "Issue one FVT|T row: autostake fvt-name, owner, class 0..2, farm common-denominator or vault/treasury \"|\". Composes SECURE for XI_IssueFvt."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "Rotate FVT owner-konto: current owner, can-change-owner true, distinct new standard account. Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Update FVT can-upgrade and can-change-owner: owner ownership and current can-upgrade true. Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Farm-only: set common-denominator before any ScoreEntityLink rows. Owner + can-upgrade. Composes SECURE."
        @event
        (UEV_ExecutorIzFvtOwner executor fvt-id)
        (UEV_SetCommonDenominatorContext fvt-id common-denominator)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>SET-MOSAIC (executor:string fvt-id:string mosaic:bool)
        @doc "Toggle mosaic membership policy when FVT has zero ScoreEntityLink rows. Owner + can-upgrade. Composes SECURE."
        @event
        (UEV_ExecutorIzFvtOwner executor fvt-id)
        (UEV_SetMosaicContext fvt-id mosaic)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ADD-SCORE-ENTITY
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal)
        @doc "The FVT OWNER admits their OWN score (type 1) or triplet (type 3). Composes SECURE. \
            \ \
            \ UNCHANGED BY THE 2026-11-25 FARM WORK, deliberately. This is the only path for a \
            \ vault or a treasury, and it stays what it always was: the owner, adding something \
            \ they own. `claimant = fvt-owner` below is what makes that explicit now that the \
            \ context gate takes the claimant as a parameter. A stranger's score reaches a FARM \
            \ through FVT|C>REGISTER-SCORE-ENTITY and FVT|C>ADMIT-SCORE-ENTITY instead."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Recompute an FVT's member counters. PERMISSIONLESS -- no executor, no ownership. The \
            \ counters gate admission and fail CLOSED, so a drifted farm would be stuck until one \
            \ account acted; the repair derives and writes what it found, so the worst a stranger \
            \ can do is make them correct. Same shape as DSA|C>RECOMPUTE-CAPTURE. \
            \ EXISTS ONLY TO PUT A CAPABILITY IN SCOPE: without one, RPS's P|UEV_IMC refuses with \
            \ \"None of the guards passed\" -- the forward module's gate needs the calling module's \
            \ guard live, which a bare defun body does not provide."
        @event
        (compose-capability (SECURE))
    )
    (defcap FVT|C>ISSUE-FROM-LATCHED-TEMPLATE (executor:string fvt-id:string base-name:string)
        @doc "Build the entity a latched farm admits. Composes SECURE.\
            \ \
            \ THE EXECUTOR IS THE *BUILDER*, NOT THE FARM OWNER -- the whole point is that a stranger\
            \ with an LP can produce an admissible score without asking anyone. So there is no\
            \ `UEV_ExecutorIzFvtOwner` here, unlike every other capability in this block; what is\
            \ enforced is ownership of the account that will OWN the scores, which is the same account\
            \ every AQP-SCORE issuance gate checks one level down.\
            \ \
            \ THE FARM MUST BE LATCHED *AND* CAPTURED, and those are two different states. A farm\
            \ latched before the boost half existed is latched and uncaptured, and has no honest\
            \ default for which boost class a rung should carry -- so it is refused by name rather\
            \ than built wrong and admitted."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
            (enforce (!= base-name "") "A score needs a name")
            (compose-capability (SECURE))
        )
    )
    (defcap FVT|C>LATCH-FARM-TEMPLATE (executor:string fvt-id:string)
        @doc "Pin this farm's template from its ONE enabled member. Composes SECURE. \
            \ THE EXEMPLAR IS NOT A PARAMETER: it is whatever single member the farm has enabled, \
            \ so an unsatisfiable template is unconstructible. EXACTLY ONE enabled member -- at \
            \ zero there is nothing to copy, and at two or more UEV_FarmMembershipOk should \
            \ already have refused, so reaching here means something upstream is wrong. \
            \ NOT ALREADY LATCHED: changing a template under members who were admitted against \
            \ the old one goes through C_ClearFarmTemplate, which demands the farm be empty."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Return a farm to unlatched so a different exemplar can be pinned. Composes SECURE. \
            \ ONLY WHILE NO MEMBER IS ENABLED (owner ruling): clearing under live members would \
            \ leave them admitted against a template that no longer exists, and the next latch \
            \ could pin a shape they do not match -- the farm would then refuse to re-enable its \
            \ own members. Disable everything, clear, add or re-enable the new exemplar, latch."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "A POOL OPERATOR offers their OWN score to somebody else's FARM. Composes SECURE. \
            \ FARMS ONLY -- a vault/treasury is single-user and has no business taking a \
            \ stranger's score; `fvt-class = 0` is enforced here so the refusal names the reason. \
            \ EVERY ADMISSION GATE RUNS HERE, not at admission (owner ruling), so the farm owner \
            \ accepts something already known to be admissible. The CLAIMANT IS THE EXECUTOR: you \
            \ may register your own score and nobody else's, and the signature check beside it is \
            \ what makes that a fact rather than a claim about a string."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "The FARM OWNER accepts a standing registration. Composes SECURE. \
            \ THE GATES RE-RUN: between register and admit the score can have been linked to a \
            \ different FVT (`fvt-link` is [..]), the farm can have been cleared and re-latched, \
            \ and the score's owner can have changed ([Mu]). A pending row records that the gates \
            \ passed WHEN IT WAS WRITTEN, which is not the same claim as now. The claimant is the \
            \ STORED REGISTRANT: the owner signs, but the score must still belong to whoever \
            \ offered it."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "The FARM OWNER declines a standing registration, dropping the pending row. \
            \ Composes SECURE. \
            \ \
            \ NO MEMBERSHIP GATE RUNS HERE, and that is the difference from ADMIT. Admission \
            \ WRITES a member, so it re-runs every check; a rejection only clears a row that \
            \ grants nothing. Re-running the gates would be worse than useless: a registration \
            \ that has since STOPPED qualifying is exactly the one an owner most wants to \
            \ clear, and gating the rejection on it would strand the row forever. \
            \ \
            \ A REJECTION IS NOT A BAN. The row is dropped and the registrant may apply again \
            \ -- there is no deny-list, by design, because one would need an unbounded table \
            \ nobody can clear. What stops a resubmission loop is that each attempt costs the \
            \ REGISTRANT the IGNIS."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            (enforce (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id)
                "No standing registration for this score on this farm")
        )
        (compose-capability (SECURE))
    )
    (defcap FVT|C>WITHDRAW-SCORE-ENTITY (executor:string fvt-id:string score-entity-id:string)
        @doc "The REGISTRANT withdraws their own standing registration. Composes SECURE. \
            \ \
            \ THE EXECUTOR MUST BE THE STORED REGISTRANT, not the score's current owner. The \
            \ two can differ: a score can change hands between registering and withdrawing, \
            \ and the row records who OFFERED it. Keying on present ownership would let a new \
            \ owner cancel an offer they never made, and would strand the row when the \
            \ registrant no longer owns the score -- the case where withdrawing matters most."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Permanently latch an FVT as eligible to open TIME-STREAMED injects. FVT owner; \
            \ one-way; HEAVY -- it scans every enabled member and requires each to be drift-locked. \
            \ \
            \ WHY THE SCAN IS THE POINT. CC_InjectStream divides by the STORED total-deb mirror and \
            \ pays each member against their STORED deb for the stream's whole duration, with no \
            \ fix loop and no freshness enforce; a mis-split is never corrected retroactively \
            \ (memories/2026-10-23 §4). Proving the membership cannot drift is therefore a \
            \ precondition for honest streaming, and it is paid ONCE here rather than at every \
            \ drip -- where nobody could afford it. \
            \ \
            \ A LATCH, NOT A MODE. It cannot be unset, and from here on \
            \ UEV_StreamEligibleMemberOk refuses any drift-capable member at admission and at \
            \ re-enable, so the proof cannot be invalidated after the fact. An FVT with NO enabled \
            \ member latches vacuously -- which is harmless, because the first member it admits \
            \ must then itself be drift-locked. Composes SECURE for the XE write."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
                (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id)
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
        @doc "Issue one FVT|T|MultipletFamily reward ladder. Distinct tokens and ATS pairs; family id unused. Composes SECURE."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (UEV_IssueMultipletFamilyContext token-0-id token-1-id token-2-id ats-0-1-id ats-1-2-id)
        (compose-capability (SECURE))
    )
    (defcap FVT|C>TOGGLE-SCORE-ENTITY-LINK
        (executor:string fvt-id:string score-entity-type:integer score-entity-id:string enabled:bool)
        @doc "Toggle ScoreEntityLink.enabled; farm adjusts S. FVT owner. Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Insert FVT|T|RPS|Global with reward-enabled true. FVT owner; issued reward DPTF. Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-RPS::UEV_AddRewardLinkContext fvt-id (at 0 reward-dptf-ids) reward-kind multiplet-family-id)
        (compose-capability (SECURE))
    )
    )
    (defcap FVT|C>SET-QUALITY-SPLIT
        (executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
        @doc "Set a MULTIPLET_BASE reward's quality-split mode + heterogeneous matrix. FVT owner. Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-RPS::UEV_QualitySplitContext fvt-id reward-dptf-id mode bronze-split silver-split gold-split)
        (compose-capability (SECURE))
    )
    )
    (defcap FVT|C>SET-SPLIT-MODE (executor:string fvt-id:string split-mode:string)
        @doc "Set the farm reward-split mode (D1-G2): SPLIT|STAKED (participation) | SPLIT|TVL (pool-size). Farm \
            \ (class 0) only; FVT owner; FREELY mutable (no cooldown) — a change re-weights only FUTURE injects \
            \ (RPS is checkpoint-based, past rewards untouched). Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Set one lane's minimum injection. FVT owner. Composes SECURE. \
            \ AUTHORISATION FIRST, then the business rules (owner ruling 2026-09-14): a floor that \
            \ is already correct is the normal state, so validating before authorising would turn \
            \ every refusal into the SAME refusal and leave the owner gate untestable."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Toggle RPS|Global.reward-enabled; ±1 enabled-reward-count on flip. FVT owner. Composes SECURE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "THE RESULT OF AN UN-STALING, for every path that performs one. ONE event per \
            \ transaction, carrying how much work actually happened: \
            \   `op`          the entrypoint that did it (CC_Inject, CCp_UnstaleAll, ...) \
            \   `subject`     the fvt-id, or the anchor-id for a booster sweep, or the caller for \
            \                 the self-service path -- whatever the un-staling was scoped to \
            \   `lane`        the reward token, or the boost class for a sweep, BAR when neither \
            \   `fixed-count` HOW MANY were actually refreshed -- not how many were asked for \
            \   `penalized`   whether the 2e forced-fix count was recorded against them \
            \ Event-only: it guards nothing, is never acquired with with-capability, and `emit-event` \
            \ is its sole use. \
            \ \
            \ WHY IT EXISTS, 2026-10-27: every un-staling write runs through RPS|XE>WRITE, which composes \
            \ SECURE and carries NO @event, and the operation capabilities that DO fire announce the \
            \ REQUEST (the page size asked for) and not the RESULT. EMITTED EVEN WHEN `fixed-count` IS 0, \
            \ deliberately -- an event that fires only on the expensive path leaves the cheap path looking \
            \ like the broken one. \
            \ Full note: fvt-design-notes.md 26"
        @event
        true
    )
    (defcap FVT|C>INJECT
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "Inject reward DPTF into FVT RPS (UrStoa URV|INJECT). Farm: S>0; vault/treasury: total-deb-score>0; reward-enabled. \
            \ Composes P|SECURE-CALLER + P|FVT|REMOTE-GOV for TFT custody to AQP|SC_NAME."
        @event
        (UEV_InjectContext patron fvt-id reward-dptf-id amount)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|C>INJECT-STREAM
        (patron:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        @doc "Inject a reward DPTF as a TIME-STREAM (linear vesting over `duration` seconds). Same reward context \
            \ as an instant inject (UEV_InjectContext: not vacate-frozen, reward-enabled, patron/amount valid) plus \
            \ the count-independent stream-param guard (UEV_StreamParams: duration bounds + min rate). The slot-cap \
            \ (Elite-tier concurrent-stream limit on the FVT owner konto) is enforced in XIv_FvtAddStream AFTER the \
            \ drip. Composes the same P|SECURE-CALLER + P|FVT|REMOTE-GOV as an inject (TFT custody to AQP|SC_NAME)."
        @event
        (UEV_InjectContext patron fvt-id reward-dptf-id amount)
        (UEV_StreamParams reward-dptf-id amount duration)
        (enforce (UR_FVT|StreamEligible fvt-id)
            "FVT is not stream-eligible: the owner must latch it (AQP-FVT|CC_LatchStreamEligible) after making every member drift-locked — use an instant inject instead, which fixes staleness inline")
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|C>INJECT-FIX (patron:string fvt-id:string reward-dptf-id:string chunk:integer)
        @doc "Protects a paginated enforced-fresh inject FIX chunk (CCp_InjectFixChunk) — the scalable prelude to \
            \ CC_InjectFinalize, for stale sets exceeding one tx. Validates the SAME reward context as an inject \
            \ (not vacate-frozen, reward link row exists + enabled) minus the amount, so a fix pass is always tied \
            \ to a real reward link (the fix force-refreshes stale stakers + records the 2e penalty, exactly as \
            \ the MTX|2|C_Inject defpact does). `chunk` is bounded by the loose INJECT-FIX-CHUNK-MAX backstop (the \
            \ UI sizes it by simulation; the node gas meter is the real ceiling). Composes P|SECURE-CALLER for the \
            \ intra-module fix + the cross-module XE_RefreshUserScoreDeb into AQP-SCORE. `patron` retained for \
            \ symmetry / the event."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Protects the OWNER-run mass deb-unstale (CCp_UnstaleAll): the FVT entity owner force-refreshes up to \
            \ `chunk` currently-stale present stakers to make the entity INJECTION-READY, WITHOUT injecting. Uses \
            \ the SAME penalized fix as an inject's fix-phase (ref-RPS::XE_FixUserFvtDebPenalizedIn records the 2e forced-fix \
            \ count on (fvt, reward-dptf, user) → the user reimburses it in non-discountable IGNIS at his next \
            \ collect of this lane), so a standalone prep and a real inject tag stale users identically. Validates \
            \ the SAME reward context as an inject (not vacate-frozen, reward link row exists + enabled) minus the \
            \ amount, plus the `chunk` bound. Unlike the permissionless inject-fix (part of a billed inject flow), \
            \ this standalone op is OWNER-GATED — only the FVT owner may pre-unstale their own entity. Composes \
            \ P|SECURE-CALLER for the intra-module fix + the cross-module XE_RefreshUserScoreDeb into AQP-SCORE."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Protects the single-tx re-score sweep (CC_SweepRevokeAnchor). Composes P|SECURE-CALLER so SECURE is \
            \ granted for the intra-module recompute (XI_*) AND FVT's registered SECURE guard is satisfied for the \
            \ cross-module XE calls into AQP-ANK (aggregate refold + swept anchor removal) and AQP-POOL (freeze) — \
            \ FVT is in both IMPs (P|A_Define). The anchor owner (= anchored-asset owner) is enforced inside \
            \ ANK|XE>SWEEP-REVOKE; the EXECUTOR is pinned to that SAME authority here, at the FRONT of the \
            \ flow, via ANK's shared disjunction helper rather than a second copy of the rule -- the downstream \
            \ check is only reached after pools are frozen and the anchor revoked."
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
        @doc "Collect accrued rewards for patron on one score-entity × reward DPTF. Composes P|SECURE-CALLER + P|FVT|REMOTE-GOV."
        @event
        (UEV_CollectContext patron fvt-id score-entity-type score-entity-id reward-dptf-id)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defcap FVT|XE>SWEEP-BRACKET (anchor-id:string)
        @doc "Forward (paginated MTX|n|C_SweepRevokeAnchor defpact): authorize the sweep BRACKET — freeze/unfreeze \
            \ every affected pool and the one-shot swept-revoke of the anchor. Composes P|SECURE-CALLER so FVT's \
            \ SECURE guard is satisfied for the cross-module XE calls into AQP-POOL (freeze) and AQP-ANK (revoke); \
            \ the anchor owner (= anchored-asset owner) is enforced inside ANK|XE>SWEEP-REVOKE."
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>SWEEP-DRAIN (patron:string anchor-id:string chunk:integer)
        @doc "Protects a paginated re-score sweep CHUNK (CCp_SweepRecomputeChunk). The sweep was authorized + the \
            \ anchor swept-revoked at CC_SweepBegin (owner enforced in ANK|XE>SWEEP-REVOKE); a chunk only COMPLETES \
            \ the already-committed recompute under the freeze, so it re-checks the cursor is ACTIVE (honest \
            \ completion — re-enforcing owner per chunk is unnecessary; premature unfreeze is impossible because \
            \ the body unfreezes only when offset reaches total). `chunk` is bounded by the loose gas backstop \
            \ SWEEP-CHUNK-MAX — the UI sizes the real chunk by simulation, the node gas meter is the real \
            \ enforcement. Composes P|SECURE-CALLER for the intra-module recompute + cross-module XE calls."
        @event
        (enforce (UR_FVT|SweepActive anchor-id) "No active sweep for this anchor")
        (enforce (and (> chunk 0) (<= chunk SWEEP-CHUNK-MAX))
            "Sweep chunk out of range — the UI sizes it by simulation, the gas meter is the real ceiling")
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>UNSTALE-MY-SCORES (executor:string)
        @doc "User SELF-SERVICE deb-unstale (CC_UnstaleMyScores): the caller refreshes THEIR OWN stale scores \
            \ across the listed FVTs — settle pending at the old deb, refresh the score deb to the live Elite-DEB, \
            \ resync the FVT total-deb mirror — NON-penalized (contrast the inject's forced fix, which bills the \
            \ 2e penalty; self-service is deliberately the cheaper path so users proactively unstale). Auth = \
            \ account ownership of `executor`: you may only unstale your OWN scores, and refreshing your deb to the \
            \ live value is always safe. RENAMED FROM `patron` 2026-09-22: the parameter was the ACTOR all along -- \
            \ its ownership is what this capability enforces -- and a patron is who PAYS, which the gas station lets \
            \ be somebody else entirely. One word, two roles, and the split now has a name for each. \
            \ live value is always safe (no fund movement — pending is banked, not paid). Composes P|SECURE-CALLER \
            \ for the intra-module fix + the cross-module XE_RefreshUserScoreDeb into AQP-SCORE."
        @event
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
        )
        (compose-capability (P|SECURE-CALLER))
    )
    (defcap FVT|C>TRUE-FUNGIBLE-STAKE-FLOW
        (pool-id:string owner-id:string beneficiary-id:string dptf-id:string amount:decimal direction:bool)
        @doc "TrueFungible stake/unstake recipe (direction=true stake, false unstake). \
            \ Composes SECURE for FVT XI_* phases. \
            \ Input validation: numbered matrix in cap body below. \
            \ Phase 1 transfer/custody/balance: AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "OrtoFungible stake/unstake recipe (direction=true stake, false unstake). \
            \ Whole-nonce DPOF::C_Transfer only — no Transmit / partial segmentation on stake. \
            \ Four phases — no ANK leg (anchors are TF/SF/NF only; DPOF stake does not move anchor balances). \
            \ Phase 1 custody: AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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
        @doc "DPDC collectable stake/unstake recipe. son=true DPSF (class-3 pool); son=false DPNF (class-4 pool). \
            \ Phase 1 custody: AQP|XE>COLLECTABLE-POOL-CUSTODY."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
    (defun UDC_FVT|Schema:object{AcquisitionSchemasV10.FVT|Schema}
        (
            can-upgrade:bool
            can-change-owner:bool
            common-denominator:string
            oracle-on:bool
            stream-eligible:bool
            fvt-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV10.FVT|Schema} (identity/config). oracle-on (DSA toggle) passes through. \
            \ owner-konto/mosaic/membership-mode/split-mode moved to FVT|RewardAggregate (#75 B' Stage 2b)."
        {"can-upgrade"              : can-upgrade
        ,"can-change-owner"         : can-change-owner
        ,"common-denominator"       : common-denominator
        ,"oracle-on"                : oracle-on
        ,"stream-eligible"          : stream-eligible
        ,"fvt-id"                   : fvt-id}
    )
    (defun UDC_FVT|RewardAggregate:object{AcquisitionSchemasV10.FVT|RewardAggregate}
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
        @doc "Constructor for object{AcquisitionSchemasV10.FVT|RewardAggregate} — fvt-class + entity config the reward engine owns + reward aggregates (#75 B' Stage 1/2). \
            \ `dsa-family-id` is the PureV39 DSA lane pin: BAR for an ordinary aggregator, the \
            \ multiplet family every lane on a delegation vault must use."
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
    (defun UCk_ScoreEntityLink:string (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UCk_ScoreEntityLink fvt-id score-entity-id)
    )
    (defun UCk_RpsGlobal:string (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UCk_RpsGlobal fvt-id dptf-id)
    )
    (defun UCk_RpsMember:string (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UCk_RpsMember fvt-id score-entity-id dptf-id)
    )
    (defun UCk_RpsUser:string (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UCk_RpsUser user-id fvt-id score-entity-id dptf-id)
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
    (defun UR_FVT|Fvt:object{AcquisitionSchemasV10.FVT|Schema} (fvt-id:string)
        @doc "Reads full FVT definition row from FVT|T."
        (read FVT|T fvt-id)
    )
    (defun UR_FVT|CanUpgrade:bool (fvt-id:string)
        @doc "Reads can-upgrade from FVT row."
        (at "can-upgrade" (read FVT|T fvt-id ["can-upgrade"]))
    )
    (defun UR_FVT|CanChangeOwner:bool (fvt-id:string)
        @doc "Reads can-change-owner from FVT row."
        (at "can-change-owner" (read FVT|T fvt-id ["can-change-owner"]))
    )
    (defun UR_FVT|VacateFrozen:bool (fvt-id:string)
        @doc "True when the FVT is frozen for a pool vacate (blocks collect + inject). Default false (unset)."
        (with-default-read FVT|T|VacateFreeze fvt-id
            {"frozen": false}
            {"frozen":= frozen}
            frozen
        )
    )
    (defun UR_FVT|SweepProgress:object{AcquisitionSchemasV10.FVT|SweepProgress} (anchor-id:string)
        @doc "The paginated re-score sweep cursor for anchor-id; defaults to an inactive empty cursor when no \
            \ sweep is open. Module-only (returns a module schema)."
        (with-default-read FVT|T|SweepProgress anchor-id
            {"total": 0, "offset": 0, "active": false}
            {"total" := t, "offset" := o, "active" := a}
            {"total": t, "offset": o, "active": a}
        )
    )
    (defun UR_FVT|SweepActive:bool (anchor-id:string)
        @doc "True while a paginated re-score sweep is open for anchor-id (gates CCp_SweepRecomputeChunk; blocks a \
            \ double CC_SweepBegin)."
        (at "active" (UR_FVT|SweepProgress anchor-id))
    )
    (defun UR_FVT|CommonDenominator:string (fvt-id:string)
        @doc "Reads common-denominator from FVT row."
        (at "common-denominator" (read FVT|T fvt-id ["common-denominator"]))
    )
    (defun UR_FVT|StreamEligible:bool (fvt-id:string)
        @doc "The streaming latch: may this FVT open a TIME-STREAMED inject. One-way to true, \
            \ owner-set, and true only once every enabled member was proven drift-locked. \
            \ CC_InjectStream refuses while false; the instant CC_Inject path ignores it entirely, \
            \ because that path fixes staleness inline and needs no such promise."
        (at "stream-eligible" (read FVT|T fvt-id ["stream-eligible"]))
    )
    (defun UR_FVT|OracleOn:bool (fvt-id:string)
        @doc "DSA: does the node/uptime oracle govern capture on this FVT? false ⇒ capture = units, uptime ≡ 1000, no expiry."
        (at "oracle-on" (read FVT|T fvt-id ["oracle-on"]))
    )
    (defun UR_FVT|FvtId:string (fvt-id:string)
        @doc "Reads fvt-id field from FVT row."
        (at "fvt-id" (read FVT|T fvt-id ["fvt-id"]))
    )
    (defun URC_MaxStreamLanes:integer (account:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_MaxStreamLanes account)
    )
    (defun URC_ScoreClassMatchesFvtClass:bool (fvt-class:integer score-class:integer)
        @doc "Admission rule: farm↔LP(0), vault↔TF/OF(1/2), treasury↔SF/NF(3/4). \
            \ Score classes are 0=LP 1=DPTF 2=DPOF 3=DPSF 4=DPNF; FVT classes 0=Farm \
            \ 1=Vault 2=Treasury. CORRECTED 2026-09-19 (owner ruling): this used to read \
            \ vault↔1/3/4 and treasury↔2, i.e. it admitted COLLECTABLES into the vault and \
            \ sent ORTOFUNGIBLES to the treasury -- the two swapped. It disagreed with \
            \ URC_TripletCategoryMatchesFvtClass (VAULT_TF↔1, TREASURY_SF_NF↔2), which was \
            \ right, and nothing caught it because AQP-BOOT Step8 issued its four entities \
            \ NAMED Treasury at class 1, so the broken rule was exactly what let them work."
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
        @doc "Farm class-0: SWP pair from native LP (score) or silver-score pool (triplet); vault/treasury |."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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
        @doc "Pool id for collect/settle SCR reads: score pool or triplet silver pool."
        (let 
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_SCORE)
                (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)
                (ref-SCR::UR_SCR|ScoreAqpoolLink
                    (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id)
                )
            )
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
        @doc "Cost preview for AQP-FVT|CC_LatchStreamEligible, billed to the FVT owner. HEAVY: the \
            \ latch scans every enabled member, so the price carries the scan."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_LatchStreamEligible" "setup")
                (ref-RPS::UR_FVT|OwnerKonto fvt-id) (r::URC_IsVirtualGasZero) output)
        ))
    (defun URCi_IssueStoa:decimal ()
        @doc "STOA cost for FVT-issue: the deterrence expressed in DOLLARS, converted at the live \
            \ STOA price by UC_StoaPrice (issue-fvt = $10 => 100 STOA). Previously read the raw \
            \ 'smart' usage price (0.02), a pre-rehaul STOA amount that was never \
            \ dollar-denominated and so ignored the peg entirely."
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
        @doc "GAS|UNSTALE gas leg (konto = patron); exec concats it with the per-fvt unstale walk."
        (let
            (
                (r:module{IgnisCollectorV4} IGNIS)
            )
            (r::UDC_ConstructOutputCumulator
                (r::UC_IgnisPrice "AQP-FVT|CC_UnstaleMyScores" "unstale")
                patron (r::URC_IsVirtualGasZero) output)
        ))
    (defun UEV_ExecutorIzFvtOwner (executor:string fvt-id:string)
        @doc "Enforces that <executor> IS the FVT's owner konto -- the SAME value every UEV_*Context \
            \ helper resolves and key-checks, read through the same RPS reader so the two cannot \
            \ disagree. It does NOT replace those gates: they prove the signer holds the owner's \
            \ key, this proves the named actor IS that owner. Both are needed -- a sovereign FVT's \
            \ owner can be a SMART account whose key a human holds, so the key check passes for an \
            \ account the caller never names (see 01_ANK, 2026-09-20)."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (enforce (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (format "Executor {} is not the owner of FVT {} (owner is {})"
                    [executor fvt-id (ref-RPS::UR_FVT|OwnerKonto fvt-id)]))
        )
    )
    (defun UEV_SetMosaicContext (fvt-id:string mosaic:bool)
        @doc "C_SetMosaic: owner, can-upgrade, zero member-link-count."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Enforces that a score ENTITY is permanently drift-proof. For a singular score (type 1) \
            \ that is its own drift-locked latch; for a TRIPLET (type 3) it is all THREE legs, \
            \ because a triplet member's weight is the sum of its legs and one drifting leg moves \
            \ the whole member. See AQP-SCORE's SCR|C>LOCK-SCORE-DRIFT for what the latch proves."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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
        @doc "The membership half of the streaming invariant: while an FVT is stream-eligible, every \
            \ member it carries must be drift-locked, so admitting or re-enabling a drift-capable \
            \ one is refused. On an FVT that is NOT latched this is a no-op -- the latch is opt-in \
            \ and costs an un-latched aggregator nothing. \
            \ \
            \ This is what makes the invariant LOCALLY checkable: the latch proves it once over the \
            \ membership that existed then, and this keeps it true for every membership change \
            \ afterwards -- no reverse index, no cross-module lock, nothing reaching into assets \
            \ the FVT owner does not own."
        (if (UR_FVT|StreamEligible fvt-id)
            (UEV_DriftLockedScoreEntity score-entity-type score-entity-id)
            true
        )
    )
    (defun UEV_FarmMembershipOk
        (fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "THE FARM TEMPLATE GATE -- one predicate, called from every CLIENT FUNCTION that \
            \ can put a member into a farm: C_AddScoreEntity, C_RegisterScoreEntity, \
            \ C_AdmitScoreEntity, and the enable branch of C_ToggleScoreEntityLink. \
            \ \
            \ CALLED FROM THE `C_` BODIES AND NOT FROM THE DEFCAPS, and the exception is forced: the \
            \ unlatched branch needs the ENABLED-MEMBER COUNT, which is a `select`, and PACT REFUSES A \
            \ TABLE SCAN INSIDE A DEFCAP acquired in a nested capability context (MEASURED). THE COST: \
            \ a FIFTH door added later does NOT inherit this gate -- it must call this explicitly. \
            \ \
            \ BOTH SITES OR NEITHER -- guarding admission alone is walked around in three steps (add a \
            \ conforming score, disable it, enable a non-conforming one), which is why \
            \ `UEV_StreamEligibleMemberOk` sits beside it. CLASS 0 ONLY: a vault or treasury is \
            \ single-user by construction, so there is nobody to protect it from. \
            \ \
            \ TWO STATES, and the unlatched one is the subtle half: \
            \   LATCHED    the candidate must match the pinned shape. \
            \   UNLATCHED  the farm must have NO enabled member yet -- which is what forces the latch \
            \              to happen while there is still exactly one member to take the template FROM. \
            \ Disabling the lone member returns the farm to the first branch, the escape hatch for a \
            \ wrong first pick -- available right up until the latch. \
            \ Full note: fvt-design-notes.md 23"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (if (or (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    (!= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR))
                true
                (if (ref-RPS::URC_FvtIzLatched fvt-id)
                    (enforce
                        (= (ref-RPS::URC_FarmTemplateFields fvt-id)
                           (ref-RPS::URC_ScoreEntityTemplateFields score-entity-type score-entity-id))
                        "Farm template: this score's shape does not match the one this farm was latched to")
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
        @doc "The original four-argument gate, preserved: claimant = the FVT owner. \
            \ KEPT AS A WRAPPER rather than resignatured because adding `claimant` broke TWENTY- \
            \ TWO direct call sites across five REPL suites -- assertions that call the validator \
            \ straight to reach ONE enforce. Pact turns the arity mismatch into a partial \
            \ application, so each died with \"Expected Pact Value, got closure\": a type error \
            \ standing where a named refusal used to be. Those assertions pin WHICH enforce \
            \ fires; rewriting them to pass an owner they do not care about would re-baseline \
            \ what they prove. `_callarity.py` catches this class and was not consulted."
        (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id swpair ghost-weight
            (RPS.UR_FVT|OwnerKonto fvt-id))
    )
    (defun UEV_AddScoreEntityScoreContext
        (fvt-id:string score-id:string swpair:string ghost-weight:decimal)
        @doc "Four-argument twin of UEV_AddScoreEntityScoreContextFor: claimant = the FVT owner."
        (UEV_AddScoreEntityScoreContextFor fvt-id score-id swpair ghost-weight
            (RPS.UR_FVT|OwnerKonto fvt-id))
    )
    (defun UEV_AddScoreEntityTripletContext
        (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal)
        @doc "Four-argument twin of UEV_AddScoreEntityTripletContextFor: claimant = the FVT owner."
        (UEV_AddScoreEntityTripletContextFor fvt-id triplet-id swpair ghost-weight
            (RPS.UR_FVT|OwnerKonto fvt-id))
    )
    (defun UEV_AddScoreEntityContextFor
        (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string ghost-weight:decimal claimant:string)
        @doc "Unified admission context: type 1 = score rules; type 3 = triplet rules + SCR fvt-links. \
            \ \
            \ <claimant> IS THE ACCOUNT THAT MUST OWN THE SCORE, and it is a PARAMETER rather than \
            \ `fvt-owner` because three different parties can legitimately be offering a score to \
            \ an FVT and the rest of this gate is identical for all three: \
            \ \
            \   C_AddScoreEntity        claimant = the FVT OWNER adding their own score (vaults, \
            \                           treasuries, and a farm owner's own LP) -- the original \
            \                           behaviour, unchanged. \
            \   C_RegisterScoreEntity   claimant = the REGISTRANT, a pool operator offering their \
            \                           own LP score to somebody else's farm. \
            \   C_AdmitScoreEntity      claimant = the stored registrant, re-checked because a \
            \                           score can be linked elsewhere between register and admit. \
            \ \
            \ Parameterising it is what stops the farm path from needing a SECOND copy of the \
            \ structural rules, which is the duplication this subsystem has paid for repeatedly. \
            \ \
            \ SIGNATURE ENFORCEMENT IS NOT HERE. It moved to the capabilities, where authorisation \
            \ belongs: at admission the FARM OWNER signs while the SCORE belongs to the registrant, \
            \ so a `CAP_EnforceAccountOwnership claimant` inside this gate would make admission \
            \ impossible."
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
        @doc "Validates the context for linking a SCORE entity to <fvt-id>: score-owner matches FVT-owner, \
            \ membership mode admits scores (or mosaic), no pre-existing link, score class matches FVT class, \
            \ correct <swpair>, and the class-0 farm rule (lp-denominator = common-denominator + positive \
            \ ghost-weight) vs the vault/treasury rule (swpair | + zero ghost-weight). Enforces FVT-owner ownership."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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
        @doc "Validates the context for linking a TRIPLET entity to <fvt-id>: triplet is issued with a category \
            \ matching the FVT class, membership mode admits the triplet kind (true vs standard, or mosaic), \
            \ silver-owner matches FVT-owner, no pre-existing link, silver has an aqpool link, all three \
            \ (bronze/silver/golden) score fvt-links are BAR, correct <swpair>, and the class-0 farm vs \
            \ vault/treasury weight rule. Enforces FVT-owner ownership."
        (let ((ref-SCR:module{AcquisitionScoresV15} AQP-SCORE))
            (enforce (ref-SCR::URC_TripletExists triplet-id) "Triplet must be issued in AQP-SCORE"))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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
        @doc "C_IssueMultipletFamily: distinct issued DPTF ids, distinct ATS pairs; ATS ladder must match Coil/Curl chain. \
            \ BOTH ATS PAIRS MUST HAVE HIBERNATION OFF, and that is a CORRECTNESS gate rather than a \
            \ preference: the collect ladder can only ever use Coil/Curl, whose own capabilities refuse \
            \ on hibernation, and their hibernated counterparts (Brumate / Constrict) take a `dayz` \
            \ lockup argument no collect can supply. A family built over a hibernated pair is not merely \
            \ suboptimal, it is UNCOLLECTABLE. Checked here, at family issue, because that is the one \
            \ place the operator names the pairs. \
            \ \
            \ NOT SUFFICIENT, AND THE GAP IS STRUCTURAL: ATS|S>CONTROL -> XI_Control can switch \
            \ hibernation ON afterwards, and the symmetric guard is NOT reachable across the \
            \ Stage-1 / Stage-2 deploy boundary. Recorded, not attempted. \
            \ Full note: fvt-design-notes.md 29"
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "C_Inject: patron account, issued reward DPTF, reward-enabled row, positive amount. \
            \ Escrow-on-empty: the inject denominator is NO LONGER required to be positive — a zero-denominator \
            \ inject (no stakers) is accepted and its amount is held as zombie-rewards (limbo), to be distributed \
            \ by the next non-zero inject. The zero/non-zero split is handled in XI_FvtInjectCore (farm S and \
            \ vault deb-sum are both computed there); this defcap only validates the token + amount + row."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "Count-INDEPENDENT part of the streamed-inject guard (defcap-safe — no post-drip state): duration in \
            \ [STREAM_MIN_DURATION, STREAM_MAX_DURATION] and a minimum release rate amount/duration >= \
            \ STREAM_MIN_UPS * 10^(-reward-decimals) (precision-normalized via exact integer pow, so the floor is \
            \ uniform across token decimals; 1e-5/sec for a 12-dp token). The count-DEPENDENT slot-cap check lives \
            \ in XIv_FvtAddStream AFTER the drip — a finished stream frees its slot only once the drip prunes it."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "CC_Collect: dispatch by score-entity-type; MULTIPLET_BASE triplet collect requires matching global."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "C_SetCommonDenominator: farm only, can-upgrade, no ScoreEntityLinks yet, valid DPTF id."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        (fvt-id:string row:object{AcquisitionSchemasV10.FVT|Schema})
        @doc "Insert FVT|T full row (issue only)."
        (require-capability (SECURE))
        (insert FVT|T fvt-id row)
    )
    (defun WU2_Fvt|Control:string
        (fvt-id:string can-upgrade:bool can-change-owner:bool)
        @doc "Update can-upgrade and can-change-owner on FVT|T."
        (require-capability (SECURE))
        (update FVT|T fvt-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    (defun WU_Fvt|CommonDenominator:string
        (fvt-id:string common-denominator:string)
        @doc "Update common-denominator on FVT|T."
        (require-capability (SECURE))
        (update FVT|T fvt-id {"common-denominator": common-denominator})
    )
    (defun WU_FvtVacateFreeze:string (fvt-id:string frozen:bool)
        @doc "Set the FVT vacate-frozen flag on FVT|T|VacateFreeze (write = upsert; reader defaults false)."
        (require-capability (SECURE))
        (write FVT|T|VacateFreeze fvt-id {"frozen": frozen})
    )
    (defun WU_FvtSweepProgress:string (anchor-id:string total:integer offset:integer active:bool)
        @doc "Upsert the paginated re-score sweep cursor on FVT|T|SweepProgress (write = upsert; reader defaults \
            \ to an inactive empty cursor). SECURE."
        (require-capability (SECURE))
        (write FVT|T|SweepProgress anchor-id {"total": total, "offset": offset, "active": active})
    )
    (defun WU_Fvt|OracleOn:string
        (fvt-id:string oracle-on:bool)
        @doc "DSA: toggle the node/uptime oracle on this FVT."
        (require-capability (SECURE))
        (update FVT|T fvt-id {"oracle-on": oracle-on})
    )
    (defun WU_Fvt|StreamEligible:string
        (fvt-id:string)
        @doc "Set stream-eligible true on FVT|T (irreversible)."
        (require-capability (SECURE))
        (update FVT|T fvt-id {"stream-eligible": true})
    )
    (defun XI_IssueFvt:string
        (fvt-id:string fvt-class:integer owner-konto:string common-denominator:string)
        @doc "Under SECURE (FVT|C>ISSUE-FVT): insert FVT|T row with zeroed aggregates and enabled-reward-count 0."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Under SECURE (FVT|C>LATCH-STREAM-ELIGIBLE): set stream-eligible true only. The proof \
            \ that every enabled member is drift-locked is enforced in that defcap, not here."
        (WU_Fvt|StreamEligible fvt-id)
    )
    (defun XI_Control:string
        (fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @doc "Under SECURE (FVT|C>CONTROL-FVT): update can-upgrade and can-change-owner."
        (WU2_Fvt|Control fvt-id new-can-upgrade new-can-change-owner)
        fvt-id
    )
    (defun XI_SetCommonDenominator:string
        (fvt-id:string common-denominator:string)
        @doc "Under SECURE (FVT|C>SET-COMMON-DENOMINATOR): update farm common-denominator."
        (WU_Fvt|CommonDenominator fvt-id common-denominator)
    )
    (defun XI_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        @doc "Internal (CC_TrueFungibleStakeFlow phase 3.1 · depth 0]): read post-ico1 BenDptfTotal balance, \
            \ call backward ANK promile refresh + AQP last-ank-sync-count bump; concat IGNIS OCs. \
            \ require-capability (SECURE) only — backward XE_* use P|UEV_IMC / domain caps."
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Internal (CC_CollectableStakeFlow phase 3]): ANK promile refresh — DPSF (son=true) or DPNF (son=false)."
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Sweep bracket BEGIN (paginated MTX|n|C_SweepRevokeAnchor): freeze every affected pool (stake + collect \
            \ blocked) then remove the anchor globally (swept-revoke — skips the #9 score-link lock). Mirrors steps \
            \ 1-2 of the single-tx CC_SweepRevokeAnchor. P|UEV_IMC + FVT|XE>SWEEP-BRACKET (P|SECURE-CALLER)."
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-BRACKET anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Sweep bracket END (paginated MTX|n|C_SweepRevokeAnchor terminal step): unfreeze every affected pool. \
            \ The anchor was already swept-revoked in XE_SweepBegin; the reverse index is unchanged so score-ids \
            \ still resolve. P|UEV_IMC + FVT|XE>SWEEP-BRACKET (P|SECURE-CALLER)."
        (P|UEV_IMC)
        (with-capability (FVT|XE>SWEEP-BRACKET anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (score-ids:[string]
                        (ref-ANK::UR_BC|ScoreLinks (ref-ANK::UR_ANK|BoostClassId anchor-id)))
                )
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                (format "Sweep ended for anchor {}: unfroze {} affected pool(s)." [anchor-id (length score-ids)])
            )
        )
    )
    (defun XE_SetFvtVacateFrozen:string (fvt-id:string frozen:bool)
        @doc "AQP-VCT begin/finalize: set this FVT's vacate-frozen flag (blocks collect + inject during a pool \
            \ vacate). Called once per the vacating pool's employed-score FVTs. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_FvtVacateFreeze fvt-id frozen)
        )
    )
    (defun XE_SetFvtOracleOn:string (fvt-id:string oracle-on:bool)
        @doc "DSA: toggle this FVT's node/uptime oracle (off ⇒ capture = units, uptime ≡ 1000, no expiry). P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_Fvt|OracleOn fvt-id oracle-on)
        )
    )
    (defun XE_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        @doc "Forward (stake/unstake flow): recompute the beneficiary's true-fungible stake-anchor values for \
            \ <dptf-id> after a stake delta, keeping the anchor aggregates in sync with the live stake. P|UEV_IMC + SECURE."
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
        @doc "Forward (stake/unstake flow): recompute the beneficiary's collectable (SF/NF) stake-anchor values \
            \ for <collectable-id>'s <nonces>/<nonce-amounts> in <direction> (stake vs unstake), keeping the \
            \ anchor aggregates in sync with the live nonce stake. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RefreshCollectableStakeAnchors
                beneficiary-id collectable-id son nonces nonce-amounts direction
            )
        )
    )
    (defun XB_FvtInject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "THE single authorized inject entry — usable BOTH internally (C_Inject delegates here) and externally \
            \ (the MTX|n|C_Inject defpact terminal step calls it cross-module), hence `XB`. Just the auth wrapper: \
            \ P|UEV_IMC + FVT|C>INJECT (validates + composes SECURE) around the one XI_FvtInjectCore. Any FVT class \
            \ (farm/vault/treasury); the core branches on class. Distributes over the CURRENT divisor — enforced- \
            \ fresh callers (CC_Inject / the defpact) fix stale members BEFORE calling. Replaces the former \
            \ XE_FvtInject: after the class-guard removal (N2) it was byte-identical to C_Inject's body, so the two \
            \ collapsed onto this one XB entry."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (ref-RPS::XE_FvtInjectCore "MTX-AQP|2|CC_Inject" patron executor fvt-id reward-dptf-id amount)
        )
    )
    )
    (defun C_Issue:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-name:string fvt-class:integer common-denominator:string)
        @doc "Create a new FVT (Farm | Vault | Treasury), owned by <executor>. GAS|ISSUE-FVT + \
            \ smart STOA from patron; returns fvt-id in output. \
            \ \
            \ Executor: ENFORCED DIRECTLY. FVT|C>ISSUE-FVT closes with \
            \ (CAP_EnforceAccountOwnership owner-konto) on the parameter itself, after the \
            \ class / name-freshness / common-denominator checks. A RENAME AND A REORDER: the \
            \ account was always proven and always the actor, it simply sat third, behind the \
            \ name, where the canon puts the executor second. \
            \ \
            \ The ownership gate is pinned by [6.2.2] <<TX-SCORE-13>>, which is worth reading \
            \ as a model: it walks the two SHADOWING guards first (an out-of-range class, then \
            \ a wrong denominator) to prove they are NOT what refuses, and only then reaches \
            \ the keyset failure naming the victim. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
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
        @doc "Transfer FVT owner-konto. Validation in FVT|C>ROTATE-OWNERSHIP-FVT; medium IGNIS on pre-rotate owner. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named -- FVT|C>ROTATE-OWNERSHIP-FVT resolves it \
            \ IN PLACE. The capability binds (= executor owner-now) and separately runs \
            \ CAP_EnforceAccountOwnership owner-now on that same derived account, so both halves \
            \ of HANDOFF 4g are already present: the authority is proven and the actor is named \
            \ against it. Executee: <executee> receives ownership and is only type-validated -- \
            \ acted upon, needing no signature. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Set can-upgrade and can-change-owner on FVT. Medium IGNIS on owner-konto."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Farm-only: set common-denominator before any ScoreEntityLinks. GAS|SET-COMMON-DENOMINATOR on owner."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Toggle mosaic membership policy when FVT has no ScoreEntityLink rows. GAS|SET-MOSAIC on owner."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Set the farm reward-split mode (D1-G2): SPLIT|STAKED (participation, default) | SPLIT|TVL (pool-size). \
            \ Farm owner; FREELY mutable (no cooldown) — a change re-weights only FUTURE injects (RPS is \
            \ checkpoint-based, past rewards untouched). GAS|SET-SPLIT-MODE on owner."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Register score (type 1) or triplet (type 3) on FVT; insert ScoreEntityLink; SCR fvt-links. GAS|ADD-SCORE-ENTITY."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (swpair:string (URC_ResolveScoreEntitySwpair score-entity-type score-entity-id fvt-class))
                (ghost-weight:decimal (RPS.URC_ResolveScoreEntityGhostWeight score-entity-type score-entity-id fvt-class swpair))
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
            (with-capability (FVT|C>ADD-SCORE-ENTITY executor fvt-id score-entity-type score-entity-id swpair ghost-weight)
                (XI_AdmitMember fvt-id score-entity-type score-entity-id swpair ghost-weight)
            )
            (ref-RPSC::URCi_AddScoreEntity fvt-id [fvt-id score-entity-id])
        )
    )
    )
    (defun XI_AdmitMember:string
        (fvt-id:string score-entity-type:integer score-entity-id:string
         swpair:string ghost-weight:decimal)
        @doc "Under SECURE: the ADMISSION WRITE -- SCR fvt-links for every rung, then the \
            \ membership row. \
            \ \
            \ ONE COPY, THREE CALLERS (C_AddScoreEntity, the owner branch of \
            \ C_RegisterScoreEntity, C_AdmitScoreEntity). Factored out the day the second and \
            \ third appeared rather than after they drifted: `XE_CreateFvtLink` must be called \
            \ once per RUNG for a triplet and once for a single, and that is precisely the kind \
            \ of three-line rule that gets copied and then fixed in only one place."
        (require-capability (SECURE))
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Recompute this FVT's enabled/disabled member counters from its membership. \
            \ HEAVY -- it scans. GAS|RECOMPUTE-MEMBER-COUNTS. \
            \ \
            \ PERMISSIONLESS, deliberately, and modelled on AQP-DSA|C_RecomputeCapture. The \
            \ counters gate admission and FAIL CLOSED when incoherent, so if only the FVT owner \
            \ could repair them a drifted farm would be bricked for everyone until that one \
            \ account acted. Nothing here is privileged: it derives both numbers from the \
            \ membership and writes what it found, so the worst a stranger can do is make them \
            \ CORRECT. \
            \ \
            \ IT IS ALSO THE BACKFILL. Every FVT predating FVT|T|MemberCounts reads 0/0 against \
            \ a non-zero member-link-count; calling this once per FVT after the round is what \
            \ initialises them."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>RECOMPUTE-MEMBER-COUNTS patron fvt-id)
                (ref-RPS::XE_RecomputeMemberCounts fvt-id)
            )
            (ref-RPSC::URCi_RecomputeMemberCounts fvt-id [fvt-id])
        )
    )
    (defun URC_FarmTemplateBuildable:bool (fvt-id:string)
        @doc "Can a matching score be BUILT for this farm? Latched, and the exemplar the \
            \ template was taken from is still named. \
            \ \
            \ THIS USED TO ASK WHETHER A BOOST SNAPSHOT HAD BEEN TAKEN, and the snapshot is \
            \ gone -- see `URC_FarmTemplateBoostShape`. The consequence is the point: both \
            \ live farms answered FALSE under the old question and had to be re-latched \
            \ before anyone could build for them. They answer TRUE now, with no migration \
            \ and no owner action."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (and (ref-RPS::URC_FvtIzLatched fvt-id)
                 (!= (ref-RPS::UR_FVT-TPL|ExemplarId fvt-id) BAR))
        )
    )
    (defun URC_FarmTemplateBoostShape:object (fvt-id:string)
        @doc "The boost wiring a new member must reproduce, read LIVE off the latched \
            \ EXEMPLAR, slot by slot: `rung-boost-classes`, `rung-deb-boosts`, \
            \ `rung-precisions`, `rung-mx-frozens`, `rung-mx-sleepings`, `hub-slot`. \
            \ \
            \ DERIVED, NOT SNAPSHOTTED, AND THE SPLIT WITH THE TEMPLATE IS DELIBERATE. \
            \ `FVT|FarmTemplate` snapshots the ADMISSION rule and must keep doing so -- its \
            \ own doc says why: the exemplar's boost-class link and deb-boost `can still \
            \ move once`, so a template that re-read them would silently change what the \
            \ farm admits. CONSTRUCTION is the opposite case. What this builds is checked \
            \ against that snapshot at admission anyway, so reading live is SELF-CORRECTING: \
            \ if the exemplar has drifted, the caller is refused at admission instead of \
            \ being handed a score built from a stale capture that also fails. \
            \ \
            \ RUNG BY RUNG, WHICH IS WHERE THIS DIFFERS FROM THE TEMPLATE BESIDE IT. \
            \ `URC_ScoreEntityTemplateFields` compares anchor-to-anchor and reads `boosted` \
            \ as a boolean; neither is enough to REBUILD. Measured on OuroLpFarm's exemplar: \
            \ the three rungs are identical in precision and multipliers and differ in \
            \ exactly two things -- their boost CLASS (Bronze/Silver/GoldenSnakePower, three \
            \ distinct anchor classes over the same Snake Bunnies NFT) and their boost LINK \
            \ (bronze and golden point at silver; silver is BAR). Both are invisible to the \
            \ template. \
            \ \
            \ `hub-slot` IS DERIVED, NOT STORED ON THE SCORE. It is the index whose \
            \ boost-link is BAR -- the rung the others point at. A single score has none."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        (patron:string executor:string fvt-id:string base-name:string)
        @doc "Build, in ONE transaction, the score entity this latched farm will admit.\
            \ \
            \ THE KNOWLEDGE BARRIER, REMOVED. A pool operator wanting to join a farm had to work out\
            \ for themselves whether it wants a TRIPLET or a single score, at what precision and\
            \ multipliers, carrying which boost classes, in which hub/satellite shape -- and the chain\
            \ does not check most of that, so a wrong guess is ACCEPTED and merely underperforms. Owner,\
            \ 2026-12-04: *\"This removes the knowledge barrier for the liqudity pool owner, what the\
            \ fuck kind of score do i need to create to participate. The UI does the construction.\"*\
            \ It is built here instead, from what the farm itself stored.\
            \ \
            \ IT LIVES IN AQP-FVT AND IT CANNOT LIVE IN AQP-SCORE. 02_SCORE deploys BEFORE 04_RPS, so\
            \ that module can never read a farm template; this is the first module that sees both. The\
            \ issuance primitives it composes are AQP-SCORE XE_ functions added for exactly this.\
            \ \
            \ ONE IGNIS EVENT, SUMMED FROM THE PARTS. Every primitive returns its own cumulator and\
            \ collects nothing; `UDC_ConcatenateOutputCumulators` folds them into the single cumulator\
            \ Talos collects -- the same shape `AQP-SCORE::XE_ApplyTrueFungibleStakeDelta` already uses.\
            \ Owner: *\"a single ignis collect event that is the sum of all ignis cumulators of the\
            \ transactions it is making.\"*\
            \ \
            \ THE RUNG SUFFIXES ARE Bronze/Silver/Golden AND THE BASE NAME IS SHARED, which is how a\
            \ triplet already reads on chain: `UDC_Makeid` appends the SAME prev-block-hash to all three\
            \ in one transaction, so only the name distinguishes them. Measured on the live exemplar --\
            \ `T|AncientHoldingsBronze-zYrSXr1F0TUa|...Silver-zYrSXr1F0TUa|...Golden-zYrSXr1F0TUa`.\
            \ \
            \ THE BOOST WIRING IS READ LIVE OFF THE EXEMPLAR, not from a snapshot beside the template.\
            \ `URC_FarmTemplateBoostShape` explains the split; the short version is that what this\
            \ builds is checked against the template at admission anyway, so a drifted exemplar refuses\
            \ there rather than here. NO RE-LATCH IS NEEDED -- both live farms build today."
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>ISSUE-FROM-LATCHED-TEMPLATE executor fvt-id base-name)
                (let*
                    (
                        (cap:object (URC_FarmTemplateBoostShape fvt-id))
                        (triplet:bool
                            (= (at "score-entity-type" (ref-RPS::URC_FarmTemplateFields fvt-id))
                               CT_SCORE_ENTITY_TRIPLET))
                        (den:string (UR_FVT|CommonDenominator fvt-id))
                        (names:[string]
                            (if triplet
                                [ (+ base-name "Bronze")
                                  (+ base-name "Silver")
                                  (+ base-name "Golden") ]
                                [ base-name ]))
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
                            [ (ref-SCR::UC_ComputeTripletId (at 0 ids) (at 1 ids) (at 2 ids)) ]
                            ids))
                )
            )
        )
    )
    (defun CC_LatchFarmTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        @doc "Pin this farm's template from its ONE enabled member. HEAVY -- the gate scans the \
            \ membership. GAS|LATCH-FARM-TEMPLATE."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>LATCH-FARM-TEMPLATE executor fvt-id)
                (let
                    (
                        (exemplar:string
                            (at 0 (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id)))
                    )
                    (ref-RPS::XE_LatchFarmTemplate fvt-id
                        (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id exemplar) exemplar)
                )
            )
            (ref-RPSC::URCi_LatchFarmTemplate fvt-id [fvt-id])
        )
    )
    (defun C_ClearFarmTemplate:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string)
        @doc "Return a farm to unlatched so a different exemplar can be pinned. Needs every \
            \ member disabled. GAS|CLEAR-FARM-TEMPLATE."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Offer a score you OWN to a FARM. GAS|REGISTER-SCORE-ENTITY. \
            \ \
            \ ONE FRONT DOOR, TWO OUTCOMES, and which one you get is decided by WHO YOU ARE: \
            \ \
            \   registrant IS the farm owner   admitted in THIS transaction. Owner ruling: \
            \                                  \"if someone registers a score and the ownership \
            \                                  of the fvt is verified, it should automatically \
            \                                  be admitted in same function.\" \
            \   registrant is anyone else      a pending row; the farm owner decides later. \
            \ \
            \ THE BRANCH CHOOSES A CAPABILITY, IT DOES NOT CHOOSE WHETHER TO CHECK. Each of \
            \ FVT|C>ADD-SCORE-ENTITY and FVT|C>REGISTER-SCORE-ENTITY authorises its own path \
            \ completely and unconditionally. That matters: StoicSyntax warns that an \
            \ authorisation nested inside an `if` becomes CONDITIONAL, and this repo has \
            \ silently converted an unconditional gate into a conditional one that way before. \
            \ Putting the `if` OUTSIDE the `with-capability` -- rather than an `if` around a \
            \ `compose-capability` inside one cap -- means neither branch can weaken the other. \
            \ \
            \ `UR_FVT|OwnerKonto` is CHAIN STATE, not an argument, so the branch cannot be \
            \ steered by the caller; and both branches enforce signature ownership of their own \
            \ principal."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "The FARM OWNER accepts a standing registration. GAS|ADMIT-SCORE-ENTITY. \
            \ \
            \ `swpair` and `ghost-weight` come from the PENDING ROW rather than being re-resolved: \
            \ they were computed when the operator registered, and the admission write must use \
            \ the same pair the gate validated. Re-resolving here would make the two able to \
            \ disagree -- the gate approving one weight and the row recording another."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
            (let
                (
                    (pending:object{AcquisitionSchemasV10.FVT|PendingMember}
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
        @doc "The FARM OWNER declines a standing registration. GAS|REJECT-SCORE-ENTITY. \
            \ \
            \ THE ROW WAS CLEARABLE FROM THE DAY IT EXISTED AND NOTHING CLEARED IT. PureV44 \
            \ shipped `XE_DropPending` with exactly ONE caller -- inside admit -- so a \
            \ registration the owner did not want sat in `FVT|T|PendingMember` forever. The \
            \ owner noticed (2026-11-26) while asking whether the pending table was needed at \
            \ all; it is, for reasons recorded on `FVT|C>REGISTER-SCORE-ENTITY`, but a table \
            \ whose only exit is acceptance is a one-way door wearing a queue's clothes."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "The REGISTRANT withdraws their own standing registration. \
            \ GAS|WITHDRAW-SCORE-ENTITY. \
            \ \
            \ THE OTHER HALF OF THE SAME GAP. Without it a pool operator who applied to the \
            \ wrong farm, or changed their mind, could only wait for an owner who may never \
            \ answer -- and the row keeps `URC_FvtPendingExists` true, so re-registering the \
            \ same score on the same farm is refused by `FVT|C>REGISTER-SCORE-ENTITY`. The \
            \ registrant could therefore be locked out of their own correction. \
            \ \
            \ EXECUTOR PROOF (StoicSyntax §2.2, the route named here because it is indirect): \
            \ FVT|C>WITHDRAW-SCORE-ENTITY reads the STORED registrant off the pending row, \
            \ enforces `(= executor registrant)`, and then runs \
            \ CAP_EnforceAccountOwnership registrant -- so the executor is proven both equal \
            \ to a value the caller cannot choose and owned by whoever signed."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Turn ScoreEntityLink.enabled on/off; farm adjusts S when toggling. GAS|TOGGLE-SCORE-ENTITY-LINK."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Issue one chain-wide MultipletFamily reward ladder F|t0|t1|t2."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "The token list must match the kind of lane being asked for. \
            \ PLAIN / MULTIPLET_BASE: exactly ONE token -- the lane pays what was injected. \
            \ DOMINANCE_SPLIT: exactly THREE and DISTINCT -- [lane below above]. The lane token is \
            \ BURNED at collect and the other two MINTED, so a repeat among them would have one \
            \ collect burn and mint the same token in the same breath. \
            \ NO MULTIPLET FAMILY alongside it: a ladder lane pays up to three tokens by QUALITY, a \
            \ dominance lane pays two by STAKE POSITION. Both answer 'which token', and there is no \
            \ combined semantics -- so the combination is refused rather than resolved. \
            \ FARMS AND VAULTS ONLY (owner ruling, 2026-12-01): a TREASURY (class 2) is never \
            \ injected on a dominance lane, so it has no dominance point to split on. \
            \ AND ALL THREE MUST BE **NEW** TOKENS (owner ruling, 2026-12-02): none of them may \
            \ carry an LP or Special prefix, and none may already be a reward or reward-bearing \
            \ token of an Autostake pair. A collect burns the lane token and mints the two \
            \ splitees in amounts AQP decides -- scaled by the collector's elite multiplier, so \
            \ unbounded above the nominal -- and no token whose supply already means something \
            \ to another mechanism survives that. See CT_DOM_FORBIDDEN_PREFIXES."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (n:integer (length reward-dptf-ids))
            )
            (if (not dominance-split)
                (enforce (= n 1)
                    "A reward link takes exactly ONE token unless it is dominance-split")
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV4} DPTF)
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
        @doc "Register one reward lane on FVT (single RPS|Global row). \
            \ <reward-dptf-ids> IS A LIST BECAUSE A LANE MAY PAY IN MORE THAN ONE TOKEN. Normally \
            \ exactly one. When <dominance-split> is true it is three -- [lane below above] -- and \
            \ the lane BURNS the first at collect and MINTS the other two, divided at each user's \
            \ Dominance Point. Shape enforced by UEV_RewardLinkShape. \
            \ multiplet-family-id BAR for plain tokens; F|t0|t1|t2 when the lane token is family \
            \ token-0. A lane cannot be both a ladder and a split. \
            \ NO ROLE SETUP IS NEEDED for the split: AQP|SC_NAME holds AUTONOMIC mint and burn on \
            \ every token (UR_AutonomicRoles, in DALOS), pinned by TX-DE2E-00 with controls. \
            \ WHICH IS EXACTLY WHY THE THREE MUST BE NEW TOKENS. Autonomic roles mean AQP can \
            \ mint and burn ANY token without a grant, so the only thing standing between a \
            \ mis-armed lane and an LP token's share accounting is UEV_RewardLinkShape's prefix \
            \ and Autostake refusals. There is no second gate further down the path."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Toggle reward-enabled; ±1 enabled-reward-count on flip. GAS|TOGGLE-REWARD-LINK on owner."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Set the per-injection FLOOR on one reward lane. FVT owner only. \
            \ Freely re-settable and affects FUTURE injections only — it is checked at the door by \
            \ UEV_InjectContext and touches no accrued state, so raising or lowering it re-settles \
            \ nothing and cannot disturb a running stream. \
            \ Every lane starts at CT_DEFAULT_MIN_INJECT, so this refines a floor rather than \
            \ creating one — a lane is never unprotected while its owner has not thought about it."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Round B: set a MULTIPLET_BASE reward's quality-split MODE + heterogeneous MATRIX. HOMOGENEOUS (default \
            \ when unset) routes each quality lane to its one ladder token (bronze->t0, silver->t1, gold->t2). \
            \ HETEROGENEOUS routes each lane across ALL 3 ladder tokens per its [to-t0 to-t1 to-t2] per-mille row \
            \ (each row sums to 1000). FVT owner; O(1) reprice (no per-delegator recompute). GAS|SET-QUALITY-SPLIT."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "HEAVY (`CC_`). Permanently latches this FVT as eligible to open TIME-STREAMED injects, \
            \ after proving every enabled member is drift-locked. FVT owner; irreversible. \
            \ \
            \ WHAT IT BUYS. CC_InjectStream refuses on an un-latched FVT. The reason is in \
            \ FVT|C>LATCH-STREAM-ELIGIBLE: a stream divides by the stored total-deb mirror and pays \
            \ against stored per-member deb for its whole duration, with no fix loop and no \
            \ freshness enforce, and a mis-split is never corrected retroactively. Latching pays \
            \ for that proof ONCE instead of at every drip. \
            \ \
            \ WHAT IT COSTS THE OWNER AFTERWARDS. From here on this FVT admits and re-enables only \
            \ drift-locked members (UEV_StreamEligibleMemberOk), so a score carrying deb-boost or a \
            \ boost class can never join it. That is the trade: a streaming aggregator gives up \
            \ drift-capable membership permanently. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. FVT|C>LATCH-STREAM-ELIGIBLE reaches \
            \ (CAP_EnforceAccountOwnership (RPS.UR_FVT|OwnerKonto fvt-id)) -- ownership of a \
            \ DERIVED account that names no actor, HANDOFF 4g -- and UEV_ExecutorIzFvtOwner binds \
            \ the declared executor to that same owner. (patron/executor canon 2.2.)"
        (P|UEV_IMC)
        (with-capability (FVT|C>LATCH-STREAM-ELIGIBLE executor fvt-id)
            (XI_LatchStreamEligible fvt-id)
        )
        (URCi_LatchStreamEligible fvt-id [fvt-id])
    )
    (defun CC_InjectStream:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal duration:integer)
        @doc "Inject a reward DPTF as a TIME-STREAM — the DELAYED inject path (any FVT class): `amount` vests \
            \ LINEARLY over `duration` seconds (1h..365d) and whoever is staked during each slice earns that slice \
            \ (late stakers included). duration = 0 is not accepted here — use C_Inject for an instant inject. \
            \ Streams are independent + overlap (no merge), capped per the FVT owner konto's Elite tier; a full \
            \ lane accepts only instant injects until a stream finishes. Delegates to XIv_FvtAddStream under \
            \ FVT|C>INJECT-STREAM (validate + custody + SECURE). UI: URC_LiveClaimable / URC_StreamStatus show \
            \ real-time accrual. See Audit/STREAMED-INJECT-DESIGN.md. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. FVT|C>INJECT-STREAM validates the CONTEXT \
            \ only. The executor's tokens are debited by XE_FvtAddStream, which bottoms out \
            \ in (TFT::C_Transfer patron executor AQP|SC_NAME reward-dptf-id amount) -- the \
            \ custody leg, whose capability opens on CAP_EnforceAccountOwnership. Renamed from \
            \ <injector>, which was already the right account under a local word. \
            \ (patron/executor canon 2.2, 2026-09-22.)"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-STREAM patron fvt-id reward-dptf-id amount duration)
            (ref-RPS::XE_FvtAddStream "AQP-FVT|CC_InjectStream" patron executor fvt-id reward-dptf-id amount duration)
        )
    )
    )
    (defun CC_Inject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
        @doc "HEAVY (R3 `CC_`) enforced-FRESH inject for ANY FVT class (farm/vault/treasury) — see the INJECT \
            \ FUNCTION MATRIX above C_Inject. Before injecting, SCAN the FVT's present users (`URH_FvtStalePresentUsers` \
            \ — one select over the purpose-built presence table, populated for every class at stake) and FIX every \
            \ stale member (settle-at-old-deb across all streams → refresh SCORE deb → resync via XI_FixUserFvtDeb), so \
            \ the distribution reflects LIVE debs and is fair to every current staker. Atomic: fixing the whole scanned \
            \ set leaves ZERO stale — NO second scan. Why farms need this too: a farm's Tier-1 denominator S is always \
            \ fresh (ref-RPS::URC_FarmInjectDenominatorFresh), BUT its Tier-2 per-member L_i-advance divisor is the maintained \
            \ SCR|ScoreTotalDebScore mirror, which goes deb-stale for singular / non-true-triplet members (e.g. a \
            \ mosaic farm carrying a singular score) exactly like a vault — the fix un-stales it (true-triplet members \
            \ no-op before 2026-10-08; true triplets are deb-based now). Same authorization as C_Inject (FVT|C>INJECT). For spike loads that exceed \
            \ one tx, use the MTX|n|C_Inject defpact (MTX-AQP). UrStoa ≡ C_URV|Inject with a pre-fresh divisor. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. FVT|C>INJECT validates the CONTEXT only. \
            \ The executor's tokens are debited by XE_FvtInjectCore, which bottoms out in \
            \ (TFT::C_Transfer patron executor AQP|SC_NAME reward-dptf-id amount). Renamed from \
            \ <injector>. (patron/executor canon 2.2, 2026-09-22.)"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
                                (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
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
        @doc "HYDRA FED SLICE — refresh exactly the LISTED stale members of an FVT, so a stale set \
            \ can be cleared in PARALLEL instead of one page at a time. \
            \ \
            \ WHY THIS EXISTS ALONGSIDE `CCp_InjectFixChunk`: that one takes a chunk SIZE and does \
            \ `take chunk` of the shared stale list, so two transactions sent at once take the SAME \
            \ first N users -- duplicate work AND the 2e forced-fix penalty recorded TWICE, which \
            \ overcharges the holder. It is safe only if you never fan it out, and nothing says so. \
            \ \
            \ THIS ONE TAKES THE ACCOUNTS: the caller reads `URH_FvtStalePresentUsers`, splits it into \
            \ DISJOINT slices and sends them together. AND IT FILTERS TO CURRENTLY-STALE INSIDE THE \
            \ TRANSACTION, which is what makes an OVERLAPPING or REPLAYED slice harmless rather than \
            \ expensive -- a user another slice already refreshed reads fresh here and is skipped, so no \
            \ second penalty is recorded. That filter is the whole difference between 'parallel' and \
            \ 'parallel and safe'. \
            \ \
            \ THE STALENESS ITSELF IS NOT A FREEZE: a stale member only mis-states reward SHARES, never \
            \ the base, and `CC_InjectFinalize` enforces that NO stale present user remains before any \
            \ reward is injected. Holders are never trapped. \
            \ \
            \ Same capability and same price as `CCp_InjectFixChunk` -- identical work, identical \
            \ authority, only the slice SHAPE differs. EXECUTORLESS BY DESIGN (canon 2.2): the accounts \
            \ named are subjects of a refresh, not signatories. \
            \ Full note: fvt-design-notes.md 27"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-FIX patron fvt-id reward-dptf-id (length users))
            (let
                (
                    (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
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
        @doc "PAGE the enforced-fresh inject's FIX phase — the scalable prelude to CC_InjectFinalize, the defun+gate \
            \ twin of the fixed 2-step MTX|2|C_Inject defpact, for stale sets exceeding one tx. Fixes up to `chunk` \
            \ CURRENTLY-stale present users (settle at old deb + refresh to live + resync mirror, recording the 2e \
            \ forced-fix count — same penalized fix as the single-tx CC_Inject and the defpact). No cursor: the \
            \ stale set SHRINKS as it is fixed (fixed users read fresh, so they drop out of URH_FvtStalePresentUsers) \
            \ — repeat until none remain, then CC_InjectFinalize. P|UEV_IMC + FVT|C>INJECT-FIX (reward context + chunk \
            \ bound). Between-tx staleness from external Elite-DEB moves is re-caught by the next scan; finalize \
            \ enforces zero-stale at inject."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
                        (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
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
        @doc "FINALIZE a paginated enforced-fresh inject: enforce that NO stale present user remains (the prior \
            \ CCp_InjectFixChunk pages made the divisor live), then inject on the fresh divisor via the shared \
            \ XI_FvtInjectCore — identical outcome to the single-tx CC_Inject and the MTX|2|C_Inject defpact terminal \
            \ step. The zero-stale gate is the enforced-fresh guarantee at the moment of inject (a heavy scan, so it \
            \ lives in the body, not the defcap). P|UEV_IMC + FVT|C>INJECT (same auth as any inject). \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. Same route as CC_Inject -- the debit is \
            \ XE_FvtInjectCore's (TFT::C_Transfer patron executor AQP|SC_NAME ...). Renamed \
            \ from <injector>. (patron/executor canon 2.2, 2026-09-22.)"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "OWNER-run mass deb-unstale: force-refresh up to `chunk` CURRENTLY-stale present stakers of `fvt-id` to \
            \ make the entity INJECTION-READY, WITHOUT injecting — the inject's FIX phase (CCp_InjectFixChunk) decoupled \
            \ from the inject. Same penalized fix (XI_FixUserFvtDebPenalizedIn: settle at old deb → refresh to live → \
            \ resync mirror, recording the 2e forced-fix count on this lane, which the user reimburses in IGNIS at his \
            \ next collect), so pre-unstaling tags stale users EXACTLY as a real inject would. No cursor: fixed users \
            \ read fresh and drop out of URH_FvtStalePresentUsers, so the stale set SHRINKS — repeat until none remain, \
            \ then a cheap light C_Inject (or CC_Inject) runs on the fresh divisor. When NO present staker is stale it \
            \ is a cheap no-op reporting `all up to date`. OWNER-GATED (contrast the permissionless inject-fix). \
            \ P|UEV_IMC + FVT|C>UNSTALE-ALL (owner + reward context + chunk bound). Not IGNIS-billed (gas-station \
            \ subsidised like the inject-fix pages; cost is recovered from the fixed users' 2e)."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
                        (members:[string] (ref-RPS::URH_FvtEnabledScoreEntityIdsForFvt fvt-id))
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
        @doc "HEAVY (R3 CC_) single-tx RE-SCORE SWEEP that RETIRES an EMPLOYED anchor (H4 half-2). Freezes the \
            \ affected pools, removes the anchor globally (swept-revoke — skips the #9 score-link lock), recomputes \
            \ EVERY present holder on every affected FVT member (settle → aggregate/lane refold → deb refresh → \
            \ mirror), then unfreezes. Owner-initiated: the anchor owner (= the anchored-asset owner) signs; CAP_Owner \
            \ is enforced inside ANK|XE>SWEEP-REVOKE. Scans the boost-class reverse index (ANK::UR_BC|ScoreLinks) × \
            \ each score's present users — bounded by score DEFINITIONS × stakers. For staker sets exceeding one tx, \
            \ use the paginated MTX-AQP::MTX|2|C_SweepRevokeAnchor defpact (mirrors CC_Inject → MTX|2|C_Inject). Lives in \
            \ AQP-FVT (earliest module that can call ANK/SCR/POOL/FVT + owns the recompute). P|UEV_IMC + \
            \ FVT|C>SWEEP-REVOKE. `patron` is retained for symmetry / future IGNIS."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "OPEN a paginated defun+gate re-score sweep — the scalable twin of CC_SweepRevokeAnchor (single-tx) \
            \ and MTX|2|C_SweepRevokeAnchor (fixed 2-step defpact). Mirrors steps 1-2 of the single-tx: FREEZE every \
            \ affected pool then swept-revoke the anchor globally (skips the #9 score-link lock), then records the \
            \ frozen recompute-set size in an offset-0 cursor. Recompute is deferred to repeated CCp_SweepRecomputeChunk \
            \ calls under the held freeze; the finalizing chunk unfreezes. Use this + chunking when the holder set \
            \ exceeds one tx; for small sets prefer the single-tx CC_SweepRevokeAnchor. Owner-initiated (the anchor \
            \ owner signs; CAP_Owner enforced inside ANK|XE>SWEEP-REVOKE). P|UEV_IMC + FVT|C>SWEEP-REVOKE."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (enforce (not (UR_FVT|SweepActive anchor-id)) "A sweep is already in progress for this anchor")
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Cost of lifting a pool's sweep freeze. Priced as sweep maintenance rather than a \
            \ settings change: it is the last step of a job anybody may finish."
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
        @doc "Total IGNIS IFP of `CCp_ReleaseSpecialCustodial` — the two legs the release actually \
            \ runs: the orto phase chain in the UNSTAKE direction over the single nonce, plus \
            \ `VST::XE_Unsleep` dissolving the batch. \
            \ \
            \ IT LIVES HERE RATHER THAN IN AQP-INFO because VST is reached by MODREF from this \
            \ module. A preview that dot-called `VST.URCi_Unsleep` would PIN VST's body into the \
            \ reader (`_dotpin.py`), putting AQP-INFO into VST's redeploy cascade forever and \
            \ quoting a stale price after any VST upgrade. Threading it through the module that \
            \ already holds the modref costs nothing and keeps the price beside the client that \
            \ charges it, so the two cannot drift. \
            \ \
            \ `AQP|SC_NAME` is the unsleeper and the tracker owner, not the beneficiary: the pool \
            \ is what holds a custodial position, and the native asset is sent on to the staker."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "Stake SLEEPING batches into a pool under POOL CUSTODY: the batches move from \
            \ <executor>, but the tracker records `AQP|SC_NAME` as their owner. \
            \ \
            \ ONE COLUMN IS THE WHOLE DIFFERENCE from an ordinary orto stake, and it buys the \
            \ property the owner asked for: \\\"the asset goes to aqp and aqp would stake it ... the \
            \ writings to the ownership tables are slightly different such that it appears the \
            \ staker is the aqp itself instead of the user.\\\" Because the tracker's owner column is \
            \ what `CAP_StakeOwner` checks, naming the pool there makes an early user exit fail \
            \ with no new guard at all -- the existing ownership check does it. \
            \ \
            \ THE STAKER IS NOT DISPOSSESSED, they are time-locked. `executee` is recorded as the \
            \ beneficiary, so every score, reward and claim accrues to them exactly as on an \
            \ ordinary stake; and `CCp_ReleaseSpecialCustodial` is PERMISSIONLESS, so once the \
            \ lock matures anyone can trigger the exit and the native tokens can only go to them. \
            \ The pool gains the right to hold the position to term, and nothing else. \
            \ \
            \ Runs the same phase chain as the ordinary flow (`XI_OrtoStakePhases`), so the score, \
            \ RPS and presence bookkeeping cannot drift between the two paths."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Release a MATURED custodial sleeping position: unwind the score and tracker, dissolve \
            \ the batch, and send the native counterpart to the staker. Permissionless. \
            \ \
            \ THE EXIT THE OWNER SPECIFIED: \\\"Unstake in this case where the AQP is staker of the \
            \ sleeping nonce is only allowed when the nonce sleeping period expired. And in this \
            \ case the AQP unsleeps it, in which case it gets the native lp, and transfer the user \
            \ the native lp.\\\" \
            \ \
            \ FOUR THINGS HAPPEN, IN THIS ORDER, and the order matters: \
            \ \
            \ 1] the SCORE unwind reverses the AWARDED-WEIGHT LEDGER, not a recomputation. A \
            \    sleeping multiplier shrinks as the lock runs down, so by maturity it has decayed \
            \    to the plain rate -- recomputing would give back less than was credited and leave \
            \    the difference as weight for a position nobody holds. `SCR|T|SleepStake` recorded \
            \    what was awarded; the unwind returns exactly that, and the base nets to zero. \
            \ 2] the TRACKER row is drained, which is what makes the position gone. \
            \ 3] `VST::XE_Unsleep` dissolves the batch -- burning the whole supply RETIRES the \
            \    nonce to supply -1.0, so nothing dangling is left for the ledger row to describe. \
            \ 4] the native tokens land on <executee>, never on the caller. \
            \ \
            \ Phase 1.1 is SKIPPED (`move-asset` false): the batch is owned by the pool and is \
            \ bound for VST, not back to the owner column's account. \
            \ \
            \ MATURITY IS ENFORCED BY VST, in `VST|XE>UNSLEEP`, by the same test a user's own \
            \ unsleep must pass. An early call unwinds and then aborts on that gate; the \
            \ transaction is atomic so nothing is left half-done. \
            \ EXECUTORLESS BY DESIGN (canon 2.2): no authority is exercised -- a matured lock is \
            \ released on a fact, and the recipient is read from the tracker, not supplied."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Total IGNIS IFP of `CC_ReassignOrtoStakeBeneficiary`: the orto phase chain run \
            \ TWICE over the single nonce -- once to vacate <current-beneficiary>'s weight, once \
            \ to credit <new-beneficiary>. \
            \ \
            \ BOTH RUNS ARE PRICED AT FULL RATE. The asset does not move (`move-asset` false \
            \ gates phase 1.1 only), but everything else does: two tracker writes, two settle \
            \ bundles, two score-delta passes over every employed score, two checkpoint writes. \
            \ `URCi_OrtoFungibleStakeFlow` prices the transfer leg direction-INDEPENDENTLY, so \
            \ the quote carries a move that will not happen, twice -- deliberately not netted \
            \ out, because an under-quote leaves the caller short at execution."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id owner current-beneficiary dpof-id [nonce] false)
               (ref-RPSC::URCi_OrtoFungibleStakeFlow
                   pool-id owner new-beneficiary dpof-id [nonce] true))
        ))
    (defun CC_ReassignOrtoStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string)
        @doc "Redirect a staked orto position's EARNINGS from <current-beneficiary> to \
            \ <new-beneficiary>. <owner> stays the tracker owner throughout; the asset does not move; a \
            \ sleeping leg still inside its maturity lock stays exactly as locked. \
            \ \
            \ TWO PHASE-CHAIN RUNS WITH THE ASSET PINNED, which is the whole implementation. \
            \ `move-asset` false gates phase 1.1 and nothing else, so an UNSTAKE run vacating \
            \ <current-beneficiary> and a STAKE run crediting <new-beneficiary> together migrate the \
            \ tracker row, the score weight on every employed score, the FVT presence flags, the triplet \
            \ lane weights and both parties' RPS checkpoints -- with `tracker-owner` fixed to <owner> in \
            \ BOTH runs, never `AQP|SC_NAME`. \
            \ \
            \ THE OUTGOING BENEFICIARY IS SETTLED BEFORE THE WEIGHT LEAVES, because the unstake run \
            \ carries its own settle bundle. Running the legs the other way round would hand those \
            \ unclaimed rewards to the new beneficiary. \
            \ \
            \ THE NEW BENEFICIARY IS RE-RATED TO THE TERM REMAINING NOW -- a NAMED, DOCUMENTED \
            \ CONSEQUENCE of reusing the stake/unstake machinery: the stake run re-stamps \
            \ `SCR|T|SleepStake`, so a 25-year lock with ten years left re-rates to the fifteen-year \
            \ rate. The position and its maturity date are never lost; only the WEIGHT rebases, and only \
            \ ever toward 1.0, never past the original ceiling. \
            \ \
            \ Talos shell → AQP-FVT::CC_ReassignOrtoStakeBeneficiary. \
            \ Full note: fvt-design-notes.md 25"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Total IGNIS IFP of `CC_ReassignCollectableStakeBeneficiary` -- the collectable \
            \ phase chain run twice, same shape as the orto pricer above."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_CollectableStakeFlow
                   pool-id owner current-beneficiary collectable-id son [nonce] [nonce-amount] false)
               (ref-RPSC::URCi_CollectableStakeFlow
                   pool-id owner new-beneficiary collectable-id son [nonce] [nonce-amount] true))
        ))
    (defun CC_ReassignCollectableStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string)
        @doc "The NFT/SFT counterpart of `CC_ReassignOrtoStakeBeneficiary` -- same two-run, \
            \ asset-pinned mechanism, over `XI_CollectableStakePhases` instead of the orto chain. \
            \ Collectables carry no maturity lock, so this is purely a convenience: redirect \
            \ earnings without an unstake/restake round trip. son=true DPSF, son=false DPNF. \
            \ \
            \ Talos shell → AQP-FVT::CC_ReassignCollectableStakeBeneficiary."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Total IGNIS IFP of `CC_ReassignTrueFungibleStakeBeneficiary`: the TF phase chain \
            \ run TWICE over the same <amount> -- once to vacate <current-beneficiary>'s weight, \
            \ once to credit <new-beneficiary>. \
            \ \
            \ BOTH RUNS ARE PRICED AT FULL RATE, same reasoning as \
            \ `URCi_ReassignOrtoStakeBeneficiary`: the asset does not move, but the tracker write, \
            \ the rollup bump, the anchor refresh, the settle bundle, the score-delta pass and the \
            \ checkpoint all run twice, so the quote is not netted against the direction that \
            \ never happens."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
            )
            (+ (ref-RPSC::URCi_TrueFungibleStakeFlow
                   pool-id owner current-beneficiary dptf-id amount false)
               (ref-RPSC::URCi_TrueFungibleStakeFlow
                   pool-id owner new-beneficiary dptf-id amount true))
        ))
    (defun CC_ReassignTrueFungibleStakeBeneficiary:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string)
        @doc "Redirect PART OR ALL of a staked true-fungible position's EARNINGS from \
            \ <current-beneficiary> to <new-beneficiary>. <owner> stays the tracker owner throughout; \
            \ the asset does not move. Works on either leg of a pool's canonical asset -- native or its \
            \ `F|` frozen counterpart -- since <dptf-id> is a free parameter. \
            \ \
            \ PARTIAL BY DESIGN, unlike the OF/collectable reassigns: a TF position carries no nonce, so \
            \ <amount> may be any value up to the current (pool, dptf-id, owner, current-beneficiary) \
            \ balance. \
            \ \
            \ NAMED `CC_`, NOT `CCp_` (StoicSyntax-Prefixes.md 2.2 'Recipe axes'): `p` means a Hydra \
            \ parallel SLICE of a preflight-partitioned sweep, which this is not. `CC` IS earned, by \
            \ `URHC_BuildStakeSettleBundle` below. \
            \ \
            \ TWO PHASE-CHAIN RUNS WITH THE ASSET PINNED: `move-asset` false gates phase 1.1 and nothing \
            \ else, so an UNSTAKE-shaped vacate run and a STAKE-shaped credit run together migrate the \
            \ tracker row, the cross-pool rollup, the ANK anchor promile, the score weight on every \
            \ employed score and both parties' RPS checkpoints -- with <owner> fixed in BOTH runs. THE \
            \ OUTGOING BENEFICIARY IS SETTLED BEFORE THE WEIGHT LEAVES, at the weight actually held. \
            \ \
            \ Talos shell → AQP-FVT::CC_ReassignTrueFungibleStakeBeneficiary. \
            \ Full note: fvt-design-notes.md 24"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Lift a pool's `sweep-in-progress` freeze and return it to trading. \
            \ \
            \ LIVES IN AQP-FVT RATHER THAN AQP-POOL, and that placement is the point. The freeze \
            \ is ONE boolean with TWO owners -- the re-rate/drain work in AQP-POOL and the anchor \
            \ member recompute here -- and only this module can see both. Written in AQP-POOL (03) \
            \ it could not read this sweep cursor (05) at all, so it would have lifted an anchor \
            \ sweep's freeze mid-run and broken a completeness guarantee that module never knew \
            \ existed. The first draft of this release did exactly that. \
            \ \
            \ PERMISSIONLESS AND EXECUTORLESS BY DESIGN (canon 2.2): nothing is being authorised, \
            \ only noticed. `UEV_FVT|PoolReleasable` is what proves it."
        (P|UEV_IMC)
        (UEV_FVT|PoolReleasable pool-id)
        (with-capability (FVT|C>CLEAR-POOL-SWEEP patron pool-id)
            (let
                (
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                )
                (ref-AQP::XE_SetSweepInProgress pool-id false)
            )
        )
        (URCi_ClearPoolSweep
            [(format "Pool {} released: no re-rate, drain or anchor-sweep work remains." [pool-id])])
    )
    (defun CCp_SweepRecomputeChunk:string
        (patron:string anchor-id:string chunk:integer)
        @doc "PAGE a paginated re-score sweep: recompute the next `chunk` holders over the GLOBAL flattened present \
            \ set [offset, min(offset+chunk, total)), advancing the cursor. When the window reaches `total` the set \
            \ is exhausted, so this chunk also UNFREEZES every affected pool and closes the cursor (completeness is \
            \ ENFORCED — pools cannot unfreeze until offset reaches total). Idempotent recompute funnels through the \
            \ SAME XI_FvtSweepRecomputeChunk as the single-tx and defpact paths. `chunk` is the UI's simulated slice \
            \ size (bounded by the loose SWEEP-CHUNK-MAX backstop). P|UEV_IMC + FVT|C>SWEEP-DRAIN (active-gated)."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-DRAIN patron anchor-id chunk)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                    (cursor:object{AcquisitionSchemasV10.FVT|SweepProgress} (UR_FVT|SweepProgress anchor-id))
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
        @doc "User SELF-SERVICE deb-unstale: the caller refreshes THEIR OWN stale scores across `fvt-ids` — per \
            \ FVT, XI_FixUserFvtDeb settles the caller's pending at the OLD deb, refreshes each score deb to the \
            \ live Elite-DEB, and resyncs the FVT total-deb mirror. NON-penalized (self-service is the cheap path; \
            \ only inject-forced fixes bill the 2e penalty). Each member already fresh (or a true triplet) no-ops, \
            \ so passing a whole FVT only touches its stale members. Single-tx and bounded (a user's own FVT set is \
            \ small — no pagination needed). The UI finds the list via URC_FvtUserHasStaleMember per FVT the user \
            \ stakes. No fund movement (pending is banked, not paid). P|UEV_IMC + FVT|C>UNSTALE-MY-SCORES (owner)."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "The pool a score-entity's rewards are measured at. A TRIPLET resolves through its \
            \ SILVER leg -- the three legs each own a pool, and silver is the one the collect path has \
            \ always used. Lifted out of <CC_Collect>'s let so the evict path derives it identically."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
            )
            (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)
            )
        )
    )
    (defun XI_CollectDrip:string
        (fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "PHASE 0 of a collect or an eviction: drip the lane, then pre-settle a farm member. \
            \ Runs FIRST so the payout, the farm pre-settle and the PHASE-4 last-rps advance all see \
            \ rewards vested up to `now`. No-op when the lane carries no live stream. \
            \ \
            \ SEPARATE FROM <XI_CollectPay> because the claimable ENFORCE sits between them: a streamed \
            \ lane reads zero before this runs, so checking earlier would refuse exactly the streamed \
            \ collects that are legitimate -- and an <XI_> must not enforce, so the check cannot live \
            \ in here either. The caller drips, enforces, then pays."
        (require-capability (SECURE))
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "PHASES 1-6 of a collect, plus the <URCi_Collect> billing leg -- the whole payment, \
            \ shared verbatim by <CC_Collect> and by the eviction path. <collector> is the REWARD \
            \ SUBJECT: its claimable is computed, its lanes are read, and every payout leg credits it. \
            \ <patron> only pays IGNIS. \
            \ \
            \ <move> IS THE ONLY THING THE TWO CALLERS DISAGREE ABOUT, and it exists so there is ONE \
            \ copy of this phase list rather than two. False omits PHASE 1 -- the token movement -- and \
            \ nothing else: the bulked eviction path pays every leg in a single \
            \ <TFT::C_MultiBulkTransfer> at the end instead of one transfer each. OMITTING PHASE 1 \
            \ LEAVES THE VAULT ACCOUNTING INTACT, which is why this is a flag and not a fork: PHASE 5 \
            \ re-reads <URC_CollectClaimableRewards> itself and decrements the global and member \
            \ available-rewards from that read. PHASE 1 moves tokens; it books nothing. \
            \ \
            \ WHAT A CALLER MUST STILL DO WHEN <move> IS FALSE: read the payout with \
            \ <RPS::URC_CollectClaimableRewards> BEFORE calling this, and pay it afterwards. The read \
            \ has to happen per leg and IN ORDER -- see <AQP-EVCT::XI_EvictLegs> for why hoisting every \
            \ read to the front silently strands a lane's dust. \
            \ \
            \ PHASE 7 IS NOT HERE. Only a self-collect charges the inject-forced-fix penalty; eviction \
            \ zeroes it. Leaving it outside makes that a property of which function the caller calls, \
            \ not of a boolean it passes. \
            \ Full note: fvt-design-notes.md 28"
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
                (ref-RPSC:module{AcquisitionRewardCostsV4} AQP-RPSC)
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
        @doc "A collect that MOVES the tokens -- the shape <CC_Collect> and the unbulked eviction \
            \ path both use. Signature deliberately unchanged when the core gained its <move> flag, \
            \ so the self-collect path has exactly the call it always had."
        (require-capability (SECURE))
        (XI_1|CollectPayCore patron collector pool-id fvt-id score-entity-type score-entity-id
            reward-dptf-id true)
    )
    (defun XI_CollectPayNoMove:object{IgnisCollectorV4.OutputCumulator}
        (patron:string collector:string pool-id:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        @doc "A collect that books everything and MOVES NOTHING -- the bulked eviction path, which \
            \ pays every leg at the end in one <TFT::C_MultiBulkTransfer>. \
            \ \
            \ THE CALLER OWES THE PAYMENT. This settles the vault and the user's position exactly \
            \ as a paying collect does, so a caller that forgets to transfer afterwards has \
            \ CONSUMED a claimable and paid nobody. Only <AQP-EVCT::XI_EvictLegs> calls it, and \
            \ the equivalence test is what proves it pays the same total as the per-leg path."
        (require-capability (SECURE))
        (XI_1|CollectPayCore patron collector pool-id fvt-id score-entity-type score-entity-id
            reward-dptf-id false)
    )
    (defcap FVT|XE>EVICT-REWARD
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Reward EVICTION of one (beneficiary x score-entity x reward-lane) leg, authorised by the \
            \ FVT OWNER rather than by the beneficiary. \
            \ \
            \ THE CONTRAST WITH FVT|C>COLLECT IS THE POINT. That capability validates the CONTEXT and \
            \ proves NO account, because CC_Collect proves the CLAIMANT separately -- only the claimant \
            \ may trigger its own claim. Eviction inverts the actor: the owner acts FOR a beneficiary \
            \ who is not present to sign, so the authority moved to the owner konto and the beneficiary \
            \ is an EXECUTEE -- acted upon, needing no signature. That is why it is safe for no \
            \ ownership check to run on it. \
            \ \
            \ AUTHORISATION BEFORE VALIDATION (owner ruling 2026-09-14). A business rule placed first \
            \ shadows the gate behind it, and a red-team test then proves nothing -- delete the gate and \
            \ the test still passes. So the owner is proven before UEV_CollectContext runs. \
            \ \
            \ Composes the SAME two policies as FVT|C>COLLECT: P|SECURE-CALLER for the RPS phases and \
            \ P|FVT|REMOTE-GOV for the AQP|SC_NAME custody legs the payout moves through."
        (UEV_ExecutorIzFvtOwner evictor fvt-id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (UEV_CollectContext evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defun XE_EvictDrip:string
        (evictor:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Forward (AQP-EVCT): PHASE 0 of an eviction leg -- the same XI_CollectDrip a self-collect \
            \ runs. Separate from XE_EvictPay because the caller must check the claimable BETWEEN them: \
            \ a streamed lane reads zero before the drip, and an XE_ may not enforce."
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (XI_CollectDrip fvt-id score-entity-type score-entity-id reward-dptf-id)
        )
    )
    (defun XE_EvictPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        @doc "Forward (AQP-EVCT): PHASES 1-6 of an eviction leg plus the billing leg -- XI_CollectPay \
            \ verbatim, so the beneficiary receives exactly what a self-collect would pay them. \
            \ \
            \ AND IT ZEROES THE FORCED-FIX COUNT. Owner ruling, 2026-10-29: an evicted user never pays \
            \ the inject-forced-fix penalty, because with an automaton evicting daily they might never \
            \ self-collect -- the count would grow unpayable and a deterrent would become a trap. The \
            \ zeroing is HERE rather than in the caller so it cannot be forgotten: no eviction path \
            \ pays without clearing it. The penalty still bites the user who is unstaled by an inject \
            \ and then collects for themselves, which is the behaviour the charge exists for. \
            \ \
            \ AFTER the payment, mirroring where PHASE 7 sits in CC_Collect."
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "The PAYMENT half of a bulked eviction: one multi-bulk transfer out of AQP|SC_NAME \
            \ covering every plain leg the caller has already booked. \
            \ \
            \ IT LIVES HERE AND NOT IN AQP-EVCT, and that is a deployment fact rather than a \
            \ preference. AQP-EVCT holds NO remote-governor capability, deliberately -- its own \
            \ note explains that every payout leg runs inside this module under \
            \ `P|FVT|REMOTE-GOV`, so AQP-EVCT needs no entry on AQP-POOL's policy table and no \
            \ governor rotation on AQP|SC_NAME. That rotation is *\"the single most expensive step \
            \ a new AQP module can otherwise incur, since that rotation REPLACES the guard set and \
            \ a botched one would strip collect and vacate of their vault authority too.\"* Moving \
            \ the bulk transfer into AQP-EVCT would have bought a gas saving with exactly that. \
            \ \
            \ NOT LEG-SCOPED, because a bulk spans every lane at once -- which is why it is a \
            \ sibling of FVT|XE>EVICT-REWARD rather than a reuse of it. It proves the same owner \
            \ and composes the same two policies; what it drops is the per-leg collect context, \
            \ which each leg already proved when it was booked."
        (UEV_ExecutorIzFvtOwner evictor fvt-id)
        (let
            (
                (ref-DALOS:module{OuronetDalosV3} DALOS)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (ref-DALOS::CAP_EnforceAccountOwnership (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        )
        (compose-capability (P|SECURE-CALLER))
        (compose-capability (P|FVT|REMOTE-GOV))
    )
    (defun XE_EvictBulkPay:object{IgnisCollectorV4.OutputCumulator}
        (patron:string evictor:string fvt-id:string executee-array:[[string]] id-lst:[string]
         transfer-amount-array:[[decimal]])
        @doc "Forward (AQP-EVCT): ONE multi-bulk transfer paying every plain leg of an eviction, \
            \ out of AQP|SC_NAME. One outer element per reward lane. \
            \ \
            \ THE CALLER HAS ALREADY BOOKED EVERY LEG through `XE_EvictPayNoMove`, which settles \
            \ the vault and the user's position but moves nothing. So this call is not optional \
            \ and not reorderable: skip it and the claimables are consumed with nobody paid. \
            \ \
            \ THE RECEIVER LISTS MUST ALREADY BE MERGED BY ACCOUNT -- `DPTF|C>X-BULK-TRANSFER` \
            \ refuses a repeated receiver, and one beneficiary holding two score entities on one \
            \ lane is two legs and one receiver. `AQP-EVCT::UC_EvictBulkArrays` is what merges \
            \ them, and it sums rather than overwrites."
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
    (defun URC_EvictLegIsLadder:bool
        (fvt-id:string score-entity-type:integer reward-dptf-id:string)
        @doc "Does this leg pay through the MULTIPLET ladder rather than a plain transfer? \
            \ \
            \ THE BULKED EVICTION PATH BRANCHES ON THIS, and the rule lives here because this is \
            \ where the branch it mirrors lives: <RPS::XI_TransferRewardDptfFromVault> takes the \
            \ Coil/Curl route on exactly `(MULTIPLET_BASE lane AND TRIPLET score entity)` and the \
            \ plain `TFT::C_Transfer` on everything else. Two copies of that condition would be \
            \ two things to keep in step, and the symptom of drift would be a leg paid twice or \
            \ not at all. \
            \ \
            \ A LADDER LEG CANNOT BE BULKED and that is not a limitation of the bulk primitive. \
            \ It does not transfer: it MINTS through ATS hops into the ladder's token-1 and \
            \ token-2, with per-beneficiary split amounts. There is no receiver list that \
            \ expresses it."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (and
                (= (ref-RPS::UR_FVT-RG|RewardKind fvt-id reward-dptf-id) CT_REWARD_KIND_MULTIPLET_BASE)
                (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
            )
        )
    )
    (defun XE_EvictPayNoMove:decimal
        (patron:string evictor:string beneficiary:string fvt-id:string score-entity-type:integer
         score-entity-id:string reward-dptf-id:string)
        @doc "Forward (AQP-EVCT): <XE_EvictPay> with the token movement withheld -- it books the \
            \ whole leg and RETURNS THE AMOUNT the caller now owes the beneficiary. \
            \ \
            \ IT RETURNS A DECIMAL RATHER THAN A CUMULATOR, and that is the documented-return rule \
            \ (StoicSyntax 19.4) rather than an oversight: the bulked path needs the figure, and a \
            \ caller that ignored it would have consumed a claimable and paid nobody. A cumulator \
            \ return would let that compile. There is no IGNIS leg to carry either -- the payment \
            \ this leg would have billed is billed once, by the multi-bulk transfer at the end. \
            \ \
            \ THE READ IS TAKEN BEFORE THE BOOKING, IN THE SAME CALL, and that ordering is the \
            \ whole correctness argument. <URC_CollectClaimableRewards> carries a LAST-CLAIMANT \
            \ SWEEP: when the lane's unclaimed count reaches 1 the final claimant is paid the \
            \ entire remaining available-rewards, dust included. PHASE 3 decrements that count. So \
            \ the amount is only correct if it is read at this leg's turn, after every earlier leg \
            \ has booked and before this one does -- which is exactly where it is read here. \
            \ Hoisting the reads of a whole batch to the front would show every leg a count that \
            \ never reaches 1, pay out the floored figures, and strand the lane's dust forever. \
            \ \
            \ ZEROES THE FORCED-FIX COUNT like <XE_EvictPay>, for the same owner ruling: an evicted \
            \ user never pays the inject-forced-fix penalty."
        (P|UEV_IMC)
        (with-capability (FVT|XE>EVICT-REWARD evictor fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "PHASE 7 of a SELF-collect only: the inject-forced-fix penalty, then the count is \
            \ zeroed. SEPARATE from <XI_CollectPay> because the EVICTION path does not charge it. \
            \ \
            \ Owner ruling, 2026-10-29: eviction zeroes the count without billing it. With an automaton \
            \ evicting daily a user might never self-collect, so an accumulating penalty would grow \
            \ unpayable and the deterrent would become a trap. It still bites the user who IS unstaled \
            \ by an inject and then collects for themselves."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
                            (ref-DALOS:module{OuronetDalosV3} DALOS)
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
        @doc "Collect reward DPTF — phases 0 → 5 — see canonical collect map above. UrStoa ≡ C_URV|Collect."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV3} DALOS)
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
        @doc "Core TF stake/unstake recipe. Phases 1 -> 2 -> 3 -> 4 -> 5, see the canonical map above. \
            \ \
            \ Executor: PROVEN INDIRECTLY, and named. Phase 1 hands <executor> to AQP-POOL's \
            \ custody leg (AQP|XE>*-POOL-CUSTODY), which is where the asset actually moves and \
            \ where the account is proven. <executor> WAS the actor all along; it now says so, \
            \ and sits where the canon puts it. <executor> is passed to `XI_TrueFungibleStakePhases` \
            \ as its `owner-id`, which hands it to `AQP::XE_TrueFungibleTransfer`, whose \
            \ `AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY` reaches `CAP_StakeOwner` on it -- the route the \
            \ extraction moved the name behind, exactly as for `CC_OrtoFungibleStakeFlow` beside it. \
            \ Executee: the account whose stake POSITION is created or reduced. It is validated \
            \ (UEV_StakeBeneficiaryAccount) and never consulted -- an owner may stake on a \
            \ beneficiary's behalf, which is the whole reason the two are separate parameters. \
            \ (patron/executor canon 2.2, 2026-09-22.) \
            \ \
            \ EXTRACTED into `XI_TrueFungibleStakePhases`, 2026-10-12, mirroring the OF/collectable \
            \ extractions: `CC_ReassignTrueFungibleStakeBeneficiary` runs the same phase chain \
            \ TWICE with the asset pinned instead of carrying its own copy."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>TRUE-FUNGIBLE-STAKE-FLOW pool-id executor executee dptf-id amount direction)
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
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
            settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        )
        @doc "The TF stake/unstake phase chain, extracted so the ordinary flow and \
            \ `CC_ReassignTrueFungibleStakeBeneficiary` run the same code instead of two copies \
            \ of it -- mirroring `XI_OrtoStakePhases` exactly. \
            \ \
            \ `move-asset` -- a reassignment never moves the underlying asset (the position stays \
            \ in <owner-id>'s name throughout), so phase 1.1 is skipped and the caller runs this \
            \ TWICE with <amount> pinned: once with `direction` false to vacate the OUTGOING \
            \ beneficiary, once true to credit the INCOMING one. <owner-id> is the same account on \
            \ BOTH runs, never a pool account -- TF has no custodial variant, so this parameter \
            \ exists only to keep the shape identical to its OF sibling. \
            \ \
            \ EVERY OTHER PHASE IS UNCHANGED: the per-pool tracker, the cross-pool beneficiary \
            \ rollup, the RPS prelude, the ANK anchor refresh, the SCORE unwind and the checkpoint \
            \ all behave identically whether the call came from an ordinary stake/unstake or a \
            \ reassignment. \
            \ require SECURE, via the capability each caller already holds."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Core OrtoFungible stake/unstake recipe. Phases 1 → 2 → 3 → 4 → 5 — see canonical map above. \
            \ OF: phase 1.3 and 3.x are N/A (comment-only in ICO list). \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route has to be named here because the static \
            \ trace can no longer see it. `executor` is passed to `XI_OrtoStakePhases` as its \
            \ `transfer-sender`, which hands it to `AQP::XE_OrtoFungibleTransfer`, whose \
            \ `AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY` reaches `CAP_StakeOwner` on it. The proof is \
            \ unchanged from before the phase chain was extracted -- what changed is that the \
            \ parameter is RENAMED at the helper boundary, so `_executorenforced.py` loses the \
            \ name and reported this as unproven. Registered there with this route. (canon 2.2.)"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW pool-id executor executor executee dpof-id nonces nonce-amounts direction)
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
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
            settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        )
        @doc "The ORTO stake/unstake phase chain, extracted so the ordinary flow and the CUSTODIAL \
            \ recipes run the same code instead of three copies of it. \
            \ \
            \ TWO PARAMETERS ARE WHAT CUSTODY NEEDED, and they are deliberately separate. \
            \ `tracker-owner` vs `transfer-sender` -- the ordinary flow passes the SAME account for \
            \ both, because the staker is the holder; a custodial stake does not, and THAT SPLIT IS the \
            \ custody mechanism, because the tracker key is what `CAP_StakeOwner` checks on an unstake. \
            \ `move-asset` -- a custodial RELEASE must not hand the batch back to the account in the \
            \ owner column, because that account is the pool, so phase 1.1 is skipped and the caller \
            \ dissolves through `VST::XE_Unsleep`. \
            \ \
            \ EVERY OTHER PHASE IS UNCHANGED, which is the point: a custodial position is an ordinary \
            \ position with a different name in one column. \
            \ require SECURE, via the capability each caller already holds. \
            \ Full note: fvt-design-notes.md 30"
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Core DPDC collectable stake/unstake recipe. Phases 1 → 2 → 3 → 4 → 5 — see canonical map above. \
            \ son=true DPSF (phase 3.2); son=false DPNF (phase 3.3). Phase 1.3 N/A. \
            \ \
            \ EXECUTOR: proven INDIRECTLY, and the route has to be named here because the static \
            \ trace can no longer see it, exactly as for `CC_OrtoFungibleStakeFlow` beside it. \
            \ `executor` is passed to `XI_CollectableStakePhases` as its `transfer-sender`, which \
            \ hands it to `AQP::XE_CollectableTransfer`, whose `AQP|XE>COLLECTABLE-POOL-CUSTODY` \
            \ reaches `CAP_StakeOwner` on it. Registered with this route. (canon 2.2.)"
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
            )
            (P|UEV_IMC)
        (with-capability
            (FVT|C>COLLECTABLE-STAKE-FLOW
                pool-id executor executee collectable-id son nonces nonce-amounts direction
            )
            (let
                (
                    (settle-beneficiary:string executee)
                    (settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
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
            settle-bundle:object{AcquisitionSchemasV10.FVT|StakeSettleBundle}
        )
        @doc "Extracted from `CC_CollectableStakeFlow`, mirroring `XI_OrtoStakePhases` exactly: \
            \ the ordinary flow passes `tracker-owner = transfer-sender = executor`; \
            \ `CC_ReassignCollectableStakeBeneficiary` passes the real owner for both and runs \
            \ this twice with `move-asset` false to migrate a position's earnings in place. \
            \ require SECURE, via the capability each caller already holds."
        (require-capability (SECURE))
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV16} RPS)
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
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_CollectClaimableRewards patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
    )
    (defun URC_FvtUserStillPresent:bool (fvt-id:string user-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_FvtUserStillPresent fvt-id user-id)
    )
    (defun URC_InjectDenominator:decimal (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_InjectDenominator fvt-id)
    )
    (defun URC_LiveClaimable:decimal (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_LiveClaimable user-id fvt-id pool-id score-entity-type score-entity-id dptf-id)
    )
    (defun URC_MemberEffectiveCapture:decimal (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_MemberEffectiveCapture fvt-id score-entity-id)
    )
    (defun URC_MemberLevel2Weight:decimal (fvt-id:string score-entity-type:integer score-entity-id:string swpair:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_MemberLevel2Weight fvt-id score-entity-type score-entity-id swpair)
    )
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_PoolEmployedScoresFvtStakeReady pool-id)
    )
    (defun URC_ScoreEntityUserWeight:decimal (user-id:string fvt-id:string pool-id:string score-entity-type:integer score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_ScoreEntityUserWeight user-id fvt-id pool-id score-entity-type score-entity-id)
    )
    (defun URC_StakeScoreDeltaSum:decimal (pool-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_StakeScoreDeltaSum pool-id)
    )
    (defun URC_StreamStatus:object (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (AQP-RPSC.URC_StreamStatus fvt-id dptf-id)
    )
    (defun URC_UserTier1AvailableRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string deb-user:decimal)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URC_UserTier1AvailableRewards user-id fvt-id score-entity-id dptf-id deb-user)
    )
    (defun URCi_CollectFull:decimal (patron:string collector:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (AQP-RPSC.URCi_CollectFull patron collector fvt-id score-entity-type score-entity-id reward-dptf-id)
    )
    (defun URH_FVT|ActiveSweepCoversPool:bool (pool-id:string)
        @doc "HEAVY. True when some ANCHOR sweep is still open over a boost class whose scores \
            \ include one employed by pool-id -- i.e. this pool's freeze is being held by a member \
            \ recompute that has not finished. \
            \ \
            \ WHY THE POOL FREEZE NEEDS BOTH OWNERS TO AGREE BEFORE IT LIFTS. `sweep-in-progress` \
            \ is ONE boolean on the pool row and TWO unrelated jobs set it: the re-rate/drain work \
            \ in AQP-POOL, and the anchor member-recompute here -- whose completeness guarantee is \
            \ precisely that pools cannot unfreeze until `offset` reaches `total`. A release that \
            \ checked only the re-rate side would lift an anchor sweep's freeze mid-run: stakes \
            \ would land against half-recomputed member weights, and the recompute set captured at \
            \ BEGIN would stop being bounded. \
            \ \
            \ AQP-POOL CANNOT ASK THIS QUESTION -- it deploys at 03 and this cursor lives at 05. \
            \ That is the entire reason this reader, and the release that uses it, live here."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-SCR:module{AcquisitionScoresV15} AQP-SCORE)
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
        @doc "HEAVY. Refuses to lift a pool's sweep freeze unless BOTH owners of that freeze are \
            \ finished: no outstanding re-rate or drain work in AQP-POOL, and no open anchor sweep \
            \ covering the pool here. \
            \ \
            \ BOTH SCANS ARE BOUND BEFORE THE `enforce`, which is not a style choice -- Pact \
            \ evaluates an `enforce` CONDITION in read-only mode and refuses a table scan there, \
            \ with \"Operation disallowed in read-only or sys-only mode\"."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV5} AQP-POOL)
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
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URH_FvtEnabledScoreEntityIdsForFvt fvt-id)
    )
    (defun URH_FvtPresentUsers:[string] (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URH_FvtPresentUsers fvt-id)
    )
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.URH_FvtStalePresentUsers fvt-id)
    )
    (defun UR_ExternalOracle:bool ()
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_ExternalOracle)
    )
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-FFC|Count fvt-id dptf-id user-id)
    )
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
    )
    (defun UR_FVT-QS|BronzeSplit:[integer] (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-QS|BronzeSplit fvt-id dptf-id)
    )
    (defun UR_FVT-QS|GoldSplit:[integer] (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-QS|GoldSplit fvt-id dptf-id)
    )
    (defun UR_FVT-QS|Mode:string (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-QS|Mode fvt-id dptf-id)
    )
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|AvailableRewards fvt-id dptf-id)
    )
    (defun UR_FVT-RG|CurrentRps:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|CurrentRps fvt-id dptf-id)
    )
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|RewardEnabled fvt-id dptf-id)
    )
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|MinInjectAmount fvt-id dptf-id)
    )
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|RewardKind fvt-id dptf-id)
    )
    (defun UR_FVT-RG|RoyaltyRewards:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|RoyaltyRewards fvt-id dptf-id)
    )
    (defun UR_FVT-RG|StreamCount:integer (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|StreamCount fvt-id dptf-id)
    )
    (defun UR_FVT-RG|StreamUnreleased:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|StreamUnreleased fvt-id dptf-id)
    )
    (defun UR_FVT-RG|UnclaimedCount:integer (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|UnclaimedCount fvt-id dptf-id)
    )
    (defun UR_FVT-RG|DormantClaimCount:integer (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split). The lane's OWED-BUT-NOT-\
            \ EARNING legs -- the half of the S1 accrual restore that a stake-side count cannot see."
        (RPS.UR_FVT-RG|DormantClaimCount fvt-id dptf-id)
    )
    (defun UR_FVT|EarningLegCount:integer (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split). `(user, member)` legs that \
            \ receive a share of the next accrual."
        (RPS.UR_FVT|EarningLegCount fvt-id)
    )
    (defun UR_FVT-SEL|EarningUserCount:integer (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split). Tier-1 earning users on \
            \ one member."
        (RPS.UR_FVT-SEL|EarningUserCount fvt-id score-entity-id)
    )
    (defun UR_FVT-MV|DormantClaimCount:integer (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split). Tier-1 dormant legs."
        (RPS.UR_FVT-MV|DormantClaimCount fvt-id score-entity-id dptf-id)
    )
    (defun UR_FVT-RG|ZombieRewards:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RG|ZombieRewards fvt-id dptf-id)
    )
    (defun UR_FVT-RM|LastFarmRpsG:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RM|LastFarmRpsG fvt-id score-entity-id dptf-id)
    )
    (defun UR_FVT-RM|MemberDebRps:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RM|MemberDebRps fvt-id score-entity-id dptf-id)
    )
    (defun UR_FVT-RU|LastRps:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RU|LastRps user-id fvt-id score-entity-id dptf-id)
    )
    (defun UR_FVT-RU|PendingRewards:decimal (user-id:string fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-RU|PendingRewards user-id fvt-id score-entity-id dptf-id)
    )
    (defun UR_FVT-SEL|CaptureUnits:decimal (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|CaptureUnits fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|CaptureWeight:decimal (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|CaptureWeight fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|Delegation:bool (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|Delegation fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|Enabled:bool (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|Enabled fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|GhostTvlWeight:decimal (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|GhostTvlWeight fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|OracleTs:time (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|OracleTs fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|Swpair:string (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|Swpair fvt-id score-entity-id)
    )
    (defun UR_FVT-SEL|TotalLaneWeight:decimal (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-SEL|TotalLaneWeight fvt-id score-entity-id)
    )
    (defun UR_FVT-UP|IsPresent:bool (fvt-id:string ouronet-account:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT-UP|IsPresent fvt-id ouronet-account)
    )
    (defun UR_FVT|EnabledRewardCount:integer (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|EnabledRewardCount fvt-id)
    )
    (defun UR_FVT|FvtClass:integer (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|FvtClass fvt-id)
    )
    (defun UR_FVT|MembershipMode:string (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|MembershipMode fvt-id)
    )
    (defun UR_FVT|Mosaic:bool (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|Mosaic fvt-id)
    )
    (defun UR_FVT|OwnerKonto:string (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|OwnerKonto fvt-id)
    )
    (defun UR_FVT|SplitMode:string (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|SplitMode fvt-id)
    )
    (defun UR_FVT|TotalDebScore:decimal (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|TotalDebScore fvt-id)
    )
    (defun UR_FVT|TotalGhostTvlWeight:decimal (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_FVT|TotalGhostTvlWeight fvt-id)
    )
    (defun UR_OracleValidity:integer ()
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (RPS.UR_OracleValidity)
    )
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

