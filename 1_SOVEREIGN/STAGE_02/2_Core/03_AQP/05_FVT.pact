;; net: v1   ·   dev: v2   ;; AcquisitionFarmsVaultsTreasuriesV3 -> V4 (2026-10-25): the streaming
;; latch -- UR_FVT|StreamEligible, UEV_DriftLockedScoreEntity, UEV_StreamEligibleMemberOk,
;; CC_LatchStreamEligible, URCi_LatchStreamEligible. CC_InjectStream now refuses on an un-latched
;; FVT. PRIOR: bumped by the StoicSyntax refactor — deploy v2 then set net: v2
(interface AcquisitionFarmsVaultsTreasuriesV16
    @doc "Interface for the AQP reward-distribution layer (Farms/Vaults/Treasuries). \
        \ Declares readers for FVT config, member score-entity links, RPS (reward-per-share) \
        \ global/member/user/stream accumulators, and per-user presence/weight state; UC_ \
        \ key builders; and the CC_*StakeFlow, CC_Inject/InjectStream/InjectFinalize, \
        \ CC_Collect, CC_SweepRevokeAnchor/SweepBegin, CC_UnstaleMyScores and FVT config C_ \
        \ entrypoints returning IGNIS OutputCumulators."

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
    ;; [UC]  compute
    ;;
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
    ;;
    (defun UR_FVT|CanUpgrade:bool (fvt-id:string))
    (defun UR_FVT|CanChangeOwner:bool (fvt-id:string))
    (defun UR_FVT|VacateFrozen:bool (fvt-id:string))
    (defun UR_FVT|CommonDenominator:string (fvt-id:string))
    (defun UR_FVT|OracleOn:bool (fvt-id:string))
    (defun UR_FVT|FvtId:string (fvt-id:string))
    ;;
    ;;
    ;;
    ;;
    ;;
    (defun UR_FVT|SweepActive:bool (anchor-id:string))
    ;; [URH] heavy-read
    ;;
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
    (defun URCi_Issue:object{IgnisCollectorV4.OutputCumulator} (owner-konto:string output:[string]))
    (defun URCi_IssueStoa:decimal ())
    (defun URCi_IssueMultipletFamily:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_UnstaleMyScores:object{IgnisCollectorV4.OutputCumulator} (patron:string output:[string]))
    (defun URCi_LatchStreamEligible:object{IgnisCollectorV4.OutputCumulator} (fvt-id:string output:[string]))
    ;;{5.4}  Validate [UEV/CAP]
    ;;{5.5}  Write [W]
    ;;{5.6}  Aux/X
    ;; [XE]
    ;;REWARD EVICTION, 2026-10-29. The FVT owner runs a collect FOR a beneficiary who is not
    ;;signing, so these two exist instead of CC_Collect -- which enforces the claimant's own
    ;;ownership and therefore cannot serve. They call the SAME XI_CollectDrip / XI_CollectPay the
    ;;collect path calls, which is what makes the two paths identical by construction rather than
    ;;by test. TWO entrypoints, not one, because the claimable ENFORCE sits between them and an
    ;;XE_ may not enforce: AQP-EVCT drips, checks, then pays.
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
    ;; [XB]
    (defun XB_FvtInject:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string amount:decimal)
    )
    ;;{5.7}  User [A/C]
    (defun C_SetQualitySplit:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string reward-dptf-id:string mode:string bronze-split:[integer] silver-split:[integer] gold-split:[integer])
    )
    ;; [C]   client
    ;;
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
    ;;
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
    ;;FARM TEMPLATES + foreign-score admission (class-0 farms only).
    (defun CC_RecomputeMemberCounts:object{IgnisCollectorV4.OutputCumulator} (patron:string fvt-id:string))
    ;;THE BOOST HALF OF THE LATCH IS NOT STORED -- it is DERIVED from the exemplar the
    ;;template already records. Both return plain types, so both are declared here.
    (defun URC_FarmTemplateBuildable:bool (fvt-id:string))
    (defun URC_FarmTemplateBoostShape:object (fvt-id:string))
    ;;EVERY RUNG'S shape, for the admission gate and for the latch that makes it coherent.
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


    ;;<=====================================================================>
    ;;  #75 FACADE — reward-engine readers re-exported from RPS (see 04_RPS.pact)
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

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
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

    ;;<=========================================================================>
    ;; ADDED 2026-10-12 -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,
    ;; owner ruling). Every one of these was already live in the module body; this
    ;; closes the gap between what the module DOES and what its interface SAYS it does.
    ;;<=========================================================================>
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

    ;;<=========================================================================>
    ;;{0}  IMPLEMENTERS
    ;;
    (implements OuronetPolicyV2)
    (implements AcquisitionFarmsVaultsTreasuriesV16)

    ;;<=========================================================================>
    ;;{1}  GOVERNANCE
    ;;{G1}  constants
    ;(implements DemiourgosPactDigitalCollectibles-UtilityPrototype)
    ;;
    (defconst GOV|MD_FVT                                (keyset-ref-guard (GOV|Demiurgoi)))
    ;;{G2}  schemas
    ;;{G3}  tables
    ;;{G4}  capabilities
    (defcap GOV ()                                      (compose-capability (GOV|FVT_ADMIN)))
    (defcap GOV|FVT_ADMIN ()                            (enforce-guard GOV|MD_FVT))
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
    (deftable P|T:{OuronetPolicyV2.P|S})                      ;; Key = <policy-name>
    ;;  PURPOSE: Named keyset guards for this module (OuronetPolicyV2). Used by GOV|FVT_ADMIN and IMP registration.
    (deftable P|MT:{OuronetPolicyV2.P|MS})                     ;; Key = P|I (module-identity constant)
    ;;{P4}  capabilities
    ;;  PURPOSE: Multi-policy metadata — IMP guard list for cross-module capability checks.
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
        (with-capability (GOV|FVT_ADMIN)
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
                ;;
                (dg:guard (create-capability-guard (SECURE)))
                (ref-P|IGNIS:module{OuronetPolicyV2} IGNIS)
                (mg:guard (create-capability-guard (P|FVT|CALLER)))
                (rg:guard (create-capability-guard (P|FVT|REMOTE-GOV)))
            )
            ;; #75 B': FVT drives the RPS reward engine via RPS::XE_ — register FVT's SECURE guard on RPS IMP.
            (ref-P|RPS::P|A_AddIMP dg)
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
            ;; VST: the custodial sleeping release dissolves a MATURED batch the pool holds, through
            ;; VST::XE_Unsleep. This is AQP's FIRST reach into VST -- no module in the acquisition
            ;; family had ever called it -- and it exists because `C_Unsleep` refuses SMART executors
            ;; by design, so a pool holding a sleeping position could otherwise never release it.
            (ref-P|VST::P|A_AddIMP mg)
            (ref-P|IGNIS::P|A_AddIMP mg)
        )
    )

    ;;<=========================================================================>
    ;;{3}  CST
    ;;{3.1}  constants
    (defconst CT_FVT_RPS_PREC 48)
    (defconst FVT|DSA-ORACLE-KEY:string "GLOBAL")
    ;; --- Time-streamed inject (linear vesting release) — see Audit/STREAMED-INJECT-DESIGN.md ---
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
    ;; --- DSA (Delegated Staking Agencies) — see Audit/DSA-DELEGATED-STAKING-DESIGN.md ---
    (defconst DSA_ORACLE_TTL 90000
        "Oracle validity window in seconds (25h = a daily oracle write + 1h overlap, so there is never a gap \
       \ between last-write-expired and next-write). At inject, a delegation member whose last oracle write is \
       \ older than this (now − oracle-ts > DSA_ORACLE_TTL) captures NOTHING (effective weight 0 ⇒ its whole \
       \ share routes to the royalty pool). Only consulted when the FVT's oracle-on flag is set.")
    ;; --- Re-score sweep CC-batch gas backstop (loose ceiling + UI seed, mirrors the vacate cap philosophy) ---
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
    ;; --- Enforced-fresh inject CC-batch fix backstop (loose ceiling + UI seed; same philosophy) ---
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
    ;; M3 #12 2e — IGNIS charged per inject-forced deb-fix, at the user's next collect (non-discountable). Governance
    ;; param (placeholder); set ≥ the IGNIS cost of self-fixing one score so self-fixing is always cheaper. ~10 IGNIS.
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
    ;;
    ;; ================= THE IGNISDISTRIBUTOR SPLIT, documented here because this module =================
    ;; hosts the reward-link machinery for every FVT it touches. The split arithmetic itself lives in
    ;; 2_CITIZEN/Stage_Z/03_DSP+.pact (UC_IgnisDistributionSplit, [IgnisDistributor SubModule]) -- this is
    ;; a READER'S map of where the six shares of a daily IGNIS distribution land, not a second copy of
    ;; the math.
    ;;
    ;; SOURCE: GOV|DALOS|SC_NAME (DALOS's smart account, where every IGNIS protocol fee piles up).
    ;; 70% FLAT to the CustodiansVault FVT (a new ratio, not reused from the OURO emission's own 20%).
    ;; The remaining 30% follows UC_StageTwoEmissionSplit's OWN relative weights among its five OTHER
    ;; legs -- out of that split's 100: snakes 5, companyshares 5, farm 20, subsidiary 20, autostake 20
    ;; -- with its treasury leg (10, the Demiourgos transfer) DROPPED and redistributed evenly across
    ;; those five, then the whole group rescaled to fit the 30% Ignis gets:
    ;;
    ;;   CustodiansVault FVT        -- 70%          (IGNIS, direct inject)
    ;;   SnakesTreasury FVT         -- 1.875 + 0.75  = 2.625%  (IGNIS, direct inject)
    ;;   CompanySharesTreasury FVT  -- 1.875 + 0.75  = 2.625%  (IGNIS, direct inject)
    ;;   OuroLpFarm FVT             -- 7.5   + 0.75  = 8.25%   (IGNIS, direct inject)
    ;;   SubsidiaryTreasury FVT     -- 7.5   + 0.75  = 8.25%   (IGNIS, direct inject; absorbs all dust)
    ;;   Autostake (Auryndex pool)  -- 7.5   + 0.75  = 8.25%   (compressed to OURO first, then fueled --
    ;;                                                          TS01-C2.ORBR|C_Compress, NOT C_Sublimate,
    ;;                                                          which runs the opposite direction)
    ;;
    ;; NO Demiourgos Treasury LEG AT ALL for this flow -- its 10 (of the 100 UC_StageTwoEmissionSplit
    ;; shares) is the "+0.75%" folded into each of the other five, not a seventh destination.
    ;;
    ;; FIVE FVTS NEEDED A NEW IGNIS REWARD LANE for this (CustodiansVault, SnakesTreasury,
    ;; CompanySharesTreasury, OuroLpFarm, SubsidiaryTreasury) -- added once, by a manual deploy step
    ;; calling C_AddRewardLink per vault (same shape as AQP-BOOT's own C_Step12b precedent), enabled by
    ;; default on insert (XI_AddRewardLink), so no separate C_ToggleRewardLink call was needed.
    (defconst CT_REWARD_KIND_PLAIN                      "PLAIN")
    (defconst CT_REWARD_KIND_MULTIPLET_BASE             "MULTIPLET_BASE")
    ;;Third kind. Pinned against RPS's and AQP-RPSC's copies by the REPL suite -- a kind literal
    ;;duplicated and checked nowhere is how a lane silently stops matching its own collect.
    (defconst CT_REWARD_KIND_DOMINANCE_SPLIT            "DOMINANCE_SPLIT")
    ;;
    ;;A DOMINANCE_SPLIT LANE NEEDS THREE **NEW** TOKENS, AND THIS IS THE LIST THAT ENFORCES IT.
    ;;Owner ruling, 2026-12-02: "i think we should enforce these 3 tokens cannot be a part of any
    ;;autostake pair ... so they need to be new tokens. also LP tokens also cant be used for this."
    ;;
    ;;WHY: a dominance collect BURNS the lane token and MINTS the two splitees, in amounts AQP
    ;;decides -- scaled by the collector's elite multiplier, so unbounded above the nominal. Any
    ;;token whose supply is ALREADY load-bearing for another mechanism cannot survive that:
    ;;  S| W| P|  LP tokens. Supply IS the pool's share accounting; minting one dilutes every
    ;;            liquidity provider in the pool and nothing in SWP would ever know.
    ;;  F| R| B|  Frozen, Reservation and Blessed variants. Supply is backed 1:1 by natives
    ;;            escrowed on VST|SC_NAME; minting one creates a claim with nothing behind it.
    ;;
    ;;THE LIST IS COPIED FROM ATS|C>ISSUE (08_ATS.pact), WHICH REFUSES EXACTLY THESE SIX for a
    ;;pair's RT and RBT, for the same reason in a different mechanism -- "a Blessed token exists
    ;;to be held in a vault, not to back a pool". A dominance lane is the third mechanism to need
    ;;the rule and the second to state it; if a fourth appears the list should become a shared
    ;;constant rather than a third copy.
    (defconst CT_DOM_FORBIDDEN_PREFIXES:[string]        ["F|" "R|" "B|" "S|" "W|" "P|"])
    ;; Round B: a MULTIPLET_BASE triplet reward line can split each lane HOMOGENEOUSLY (each lane → one ladder
    ;; token: bronze→token-0, silver→token-1, gold→token-2) or HETEROGENEOUSLY (each lane → all 3 ladder tokens
    ;; per a stored per-mille matrix). Absent config ⇒ HOMOGENEOUS (unchanged behavior).
    (defconst CT_REWARD_MODE_HOMOGENEOUS                "HOMOGENEOUS")
    (defconst CT_REWARD_MODE_HETEROGENEOUS              "HETEROGENEOUS")
    (defconst CT_SCORE_ENTITY_SCORE                     1)
    (defconst CT_SCORE_ENTITY_TRIPLET                   3)
    ;;NO HUB. A single score is not a degenerate triplet with its hub at slot 0 -- it has no
    ;;hub relationship at all, and -1 says that rather than naming a slot that means nothing.
    (defconst CT_FVT_NO_HUB                             -1)
    (defconst CT_MEMBERSHIP_MODE_BAR                    "BAR")
    (defconst CT_MEMBERSHIP_MODE_SCORE                  "SCORE")
    (defconst CT_MEMBERSHIP_MODE_TRUE_TRIPLET           "TRUE-TRIPLET")
    (defconst CT_MEMBERSHIP_MODE_STANDARD_TRIPLET       "STANDARD-TRIPLET")
    ;; Farm reward-split modes (D1-G2). Level-2 W_i source at inject; per-farm, freely mutable.
    (defconst CT_SPLIT_MODE_STAKED                      "SPLIT|STAKED") ;; Variant 1 — participation (farm default): W_i = member STAKED value (RPS.URC_MemberStakedStoaValue)
    (defconst CT_SPLIT_MODE_TVL                         "SPLIT|TVL")    ;; Variant 2 — pool-size: W_i = whole swpair TVL (UR_StoaValue)
    (defconst CT_SPLIT_MODE_NA                          "|")            ;; sentinel — split-mode is farm-only; vaults/treasuries store this and never consult it
    ;;{3.2}  schemas
    ;;
    ;; duplicate copies of moved schemas (structural types referenced by staying FVT — #75 B' Stage 3)
    ;;{3.3}  tables
    ;;
    (deftable FVT|T:{AcquisitionSchemasV11.FVT|Schema})                               ;; Key = <FVT-ID>
      ;; Key = <FVT-ID>  (#75 B' Stage 1)
      ;; Key = <FVT-ID> | <Score-Entity-ID>
      ;; Key = <Multiplet-Family-ID>
                ;; Key = <FVT-ID> | <DPTF-ID>
                ;; Key = <FVT-ID> | <Score-Entity-ID> | <DPTF-ID>
                    ;; Key = <User-ID> | <FVT-ID> | <Score-Entity-ID> | <DPTF-ID>
                ;; Key = <FVT-ID> | <DPTF-ID> | <position 1..49>
    ;; Key = <User-ID> | <FVT-ID> | <Score-Entity-ID>
              ;; Key = <FVT-ID> | <Score-Entity-ID> | <DPTF-ID>
            ;; Key = <FVT-ID> | <Ouronet-ID>
        ;; Key = <FVT-ID> | <DPTF-ID> | <User-ID>
    ;;<=========================================================================>
    ;;THE LATCH'S BOOST HALF — kept in its OWN table, and in THIS module's schema space.
    ;;
    ;;WHAT IT IS FOR. `FVT|FarmTemplate` snapshots seven fields, and `boosted` among them is a
    ;;BOOLEAN -- presence of a boost-class link, never which one. For a TRIPLET it is read
    ;;ANCHOR-TO-ANCHOR, so the bronze and golden rungs are not examined at all. Both are
    ;;deliberate (the template's own @doc says so), and both mean the template cannot be used to
    ;;REBUILD the exemplar: it can say "something was boosted" and not what, nor in which slot.
    ;;
    ;;Owner, 2026-12-04: *"latching has to latch the whole score"*. This is that half.
    ;;
    ;;A SEPARATE TABLE, NOT THREE MORE COLUMNS, and the reason is the one `DSA|AgencyAdmin`
    ;;already records: a column added to a live table leaves every EXISTING row with an absent
    ;;FIELD, and `with-default-read` does not cover that -- it defaults an absent ROW. Both live
    ;;farms are already latched, so columns would have needed a backfill transaction. A missing
    ;;row here is a legitimate answer meaning "latched before the boost half existed", which is
    ;;exactly what those two rows are until their owners re-latch.
    ;;
    ;;AND IT KEEPS `AcquisitionSchemasV10` OUT OF THE CASCADE. That interface is named by ELEVEN
    ;;modules; this schema is module-local and named by one, so the round pays for AQP-SCORE and
    ;;AQP-FVT and nothing else.
    ;;
    (deftable FVT|T|VacateFreeze:{AcquisitionSchemasV11.FVT|VacateFreeze})            ;; Key = <FVT-ID>
    (deftable FVT|T|SweepProgress:{AcquisitionSchemasV11.FVT|SweepProgress})          ;; Key = <Anchor-ID>
      ;; Key = FVT|DSA-ORACLE-KEY (single global row)
                  ;; Key = <FVT-ID> | <Score-Entity-ID>
            ;; Key = <FVT-ID> | <DPTF-ID>

    ;;<=========================================================================>
    ;;{4}  CAPABILITIES
    ;;{C1}  Trivial [bronze]
    ;;
    (defcap SECURE ()
        true
    )
    ;;{C2}  Simple
    ;;{C3}  Composed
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
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
            )
            (ref-DALOS::UEV_EnforceAccountExists executee)
            ;;MATURITY, CHECKED HERE TOO -- A FAIL-FAST, NOT A SECOND RULE. `VST|XE>UNSLEEP` stays
            ;;authoritative; this asks the same question through VST'S OWN culling function, so there is
            ;;one rule with two call sites rather than two rules that could disagree. SLEEPING ONLY --
            ;;a custodial row can exist only for a `Z|` leg on an aqp-class-0 pool, so there is exactly
            ;;one metadata shape to read here.
            ;;Full note: fvt-design-notes.md 1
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
        ;;`P|SECURE-CALLER`, not bare `SECURE`: it composes BOTH, and the `P|FVT|CALLER` half is
        ;;what satisfies VST's `P|UEV_IMC` when the release calls `VST::XE_Unsleep`. VST has FVT's
        ;;caller guard registered (see P|A_AddIMPs below) -- a capability guard only passes while
        ;;the capability is actually held, so acquiring the wrong one here fails several frames
        ;;down inside `U|G::UEV_Any` with "None of the guards passed".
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
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            ;;the owner is the one entitled to redirect earnings -- not the current beneficiary,
            ;;who was only ever named a destination, never given the right to re-name one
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
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            ;;the owner is the one entitled to redirect earnings -- not the current beneficiary,
            ;;who was only ever named a destination, never given the right to re-name one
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-U|DALOS:module{UtilityDalosV2} U|DALOS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                ;; AUTHORISATION FIRST (owner ruling 2026-09-14), and it is HERE rather than
                ;; inside UEV_AddScoreEntityContext because that gate is now shared with two
                ;; paths where a DIFFERENT party signs.
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                ;; claimant = the FVT owner: on this path the thing being added is their own.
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
    (defcap FVT|C>ISSUE-FROM-LATCHED-TEMPLATE (executor:string fvt-id:string)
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
            \ than built wrong and admitted.\
            \ \
            \ THERE IS NO NAME PARAMETER, and the `(enforce (!= base-name \"\"))` that used to sit\
            \ here is gone with it. The names are the LATCHED ONES, read off the exemplar -- a\
            \ caller cannot supply one, so there is nothing left to validate."
        @event
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            ;; AUTHORISATION FIRST -- the builder owns the account the scores will belong to.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                ;; AUTHORISATION FIRST.
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    "Only a farm takes a template -- vaults and treasuries are single-user")
                ;;AND AN ORDINARY FARM, not merely class 0. A DELEGATION VAULT is also class 0
                ;;and has its OWN template (DSA|Template), so UEV_FarmMembershipOk returns early
                ;;on `dsa-family-id != BAR` and NEVER consults a farm template. Without this
                ;;line the latch SUCCEEDS, charges, writes a template -- and nothing ever reads
                ;;it. An inert latch is worse than a refused one: it reports protection that is
                ;;not there. Mirrors UEV_FarmMembershipOk's own pair of conditions exactly.
                (enforce (= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR)
                    "A delegation vault has its own template -- this is for ordinary farms")
                (enforce (not (ref-RPS::URC_FvtIzLatched fvt-id))
                    "This farm is already latched -- clear the template first, which needs it empty")
                ;; ONE NOTION OF "HOW MANY ARE ENABLED" across the three places that ask --
                ;; the admission gate, this, and the clear. The admission gate CANNOT scan
                ;; (read-only under module admin), so if this one scanned instead, the two
                ;; would be different questions that only look the same.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                )
                (UEV_ExecutorIzFvtOwner executor fvt-id)
                (ref-DALOS::CAP_EnforceAccountOwnership fvt-owner)
                ;;Same pair as the latch: a delegation vault can hold no farm template, so it
                ;;can have none to clear. Stated rather than left to the IzLatched check below,
                ;;which would refuse with a message about the wrong thing.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            ;; AUTHORISATION FIRST: the registrant signs for themselves.
            (ref-DALOS::CAP_EnforceAccountOwnership executor)
            (enforce (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                "Only a farm admits other accounts' scores -- vaults and treasuries are single-user")
            (enforce (not (ref-RPS::URC_FvtPendingExists fvt-id score-entity-id))
                "This score is already registered with this farm and awaiting a decision")
            ;; claimant = the executor: you may only offer what you own.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            (let
                (
                    (fvt-owner:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (registrant:string (ref-RPS::UR_FVT-PND|Registrant fvt-id score-entity-id))
                )
                ;; AUTHORISATION FIRST: only the farm owner decides.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
            )
            ;; AUTHORISATION FIRST -- only the farm owner declines.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            ;; 1. AUTHORISATION FIRST (owner ruling 2026-09-14). A vault whose members are not
            ;;yet drift-locked is the NORMAL state, so scanning before these gates would refuse
            ;;owner and stranger alike on the member check and leave BOTH ownership gates
            ;;unreachable -- the GOV|WIPE_ALL-TREASURY-DEBT shape, where a red-team test can
            ;;report "a non-owner was refused" truthfully while proving nothing. Hoisting also
            ;;means a stranger never pays for the heavy scan below.
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            ;; 2. Then one-way-ness, then the per-member proof the latch exists to pin.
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
        @doc "Issue one FVT|T|MultipletFamily reward ladder. Distinct tokens and ATS pairs; family id unused. Composes SECURE."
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
        @doc "Toggle ScoreEntityLink.enabled; farm adjusts S. FVT owner. Composes SECURE."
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
            ;; DRIFT INVARIANT on RE-ENABLE only: a member being switched back ON must still be
            ;; drift-locked if this FVT streams. Disabling is always allowed — removing a member
            ;; cannot break the promise.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            ;;UEV_RewardLinkShape is NOT here. It runs in C_AddRewardLink BEFORE the let that
            ;;destructures the list, because this capability is acquired after those bindings are
            ;;already evaluated -- see the note there. Not duplicated: it has exactly one site.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            ;; 1] farm-only + valid mode value (two boolean conditions → one enforce)
            (enforce
                (and (= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                     (or (= split-mode CT_SPLIT_MODE_STAKED) (= split-mode CT_SPLIT_MODE_TVL)))
                "Split-mode: farm (class 0) only, value must be SPLIT|STAKED or SPLIT|TVL")
            ;; 2] owner authorization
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
            )
            (UEV_ExecutorIzFvtOwner executor fvt-id)
            (ref-DALOS::CAP_EnforceAccountOwnership owner-konto)
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            ;; A FLOOR OF ZERO IS NOT A FLOOR -- it would restore the dust-injection hole this
            ;; field exists to close, so the floor itself has a floor.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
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
        ;; THE STREAMING LATCH. A stream pays against STORED weights for its whole duration with no
        ;; fix loop (see FVT|C>LATCH-STREAM-ELIGIBLE), so it is refused outright unless the owner has
        ;; proven the membership cannot drift. Streams opened before this shipped keep dripping --
        ;; the drip is not gated here -- but no NEW one may start on an un-latched FVT.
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
                (ref-DALOS:module{OuronetDalosV4} DALOS)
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
                (pool-class-ok:bool (ref-AQP::URC_StakeTrueFungiblePoolClassOk pool-id))
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (dptf-pool-ok:bool (ref-AQP::URC_StakeTrueFungibleDptfMatchesPool pool-id dptf-id))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
            )
            ;;1] pool-id
            ;;1a] pool-id must refer to issued AQP|T|Pool row — implicit (AQP-POOL URC_* reads pool-id key)
            ;;1b] aqp-class must be TF-stakeable (0 = LP, 1 = DPTF) — HERE
            (enforce pool-class-ok "Invalid pool-id: TF stake requires aqp-class 0 or 1")
            ;;1c] stake direction: stake-enabled + ≥1 employed score — HERE
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            ;;
            ;;4] dptf-id
            ;;4a] dptf-id must not be R| reserved leg — HERE
            ;;4b] dptf-id must be issued DPTF — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY (TFT::C_Transfer → DPTF::UEV_id)
            ;;4c] dptf-id must match pool canonical asset (native or F| frozen) — HERE
            (enforce dptf-pool-ok "Invalid dptf-id: leg does not match pool canonical asset")
            ;;
            ;;5] amount
            ;;5a] amount must be > 0 — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY (TFT::C_Transfer)
            ;;5b] amount must fit dptf-id decimal precision — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY (TFT::C_Transfer → DPTF::UEV_Amount)
            ;;
            ;;6] direction
            ;;6a] bool — no id validation required
            ;;6b] unstake (direction=false): tracker + rollup balance sufficiency — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY
            ;;
            ;;7] FVT reward pipeline (phase 2.1 / 2.4 — stake direction only)
            ;;7a] every employed score: fvt-link ≠ BAR, FVT issued, ScoreEntityLink enabled, ≥1 enabled reward DPTF — HERE
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                true
            )
            ;;2] owner-id
            ;;2a] owner-id must be an activated Ouronet account — HERE
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            ;;2b] tx sender must own owner-id — AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY (CAP_StakeOwner)
            ;;
            ;;3] beneficiary-id
            ;;3a] beneficiary must exist — HERE (DALOS::UEV_EnforceAccountExists)
            ;;3b] beneficiary must be activated standard (non-principal) account — HERE (DALOS::UEV_EnforceAccountType false)
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            ;;
            (ref-RPS::UEV_TrueFungibleStakeNotReserved dptf-id)
            ;;Items 8] transfer / custody and 9] admission-time-only are validated ELSEWHERE and are
            ;;deliberately not re-checked here; the UrStoa phase map lives above CC_TrueFungibleStakeFlow.
            ;;Full note: fvt-design-notes.md 2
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                ;;
                ;;THE TWO HALVES OF THE CUSTODY RULE -- HISTORICAL; custody is retired, see 4.
                ;;`mx-earning` = a `Z|` sleeping leg whose multiplier is scaled by the term still to run.
                ;;`custodial`  = the tracker owner column naming the pool instead of the staker.
                ;;Full note: fvt-design-notes.md 3
                (mx-earning:bool
                    (and (ref-SCR::URC_OrtoDpofIsSpecialLeg dpof-id)
                         (ref-SCR::URC_OrtoDpofUsesSleepingMultiplier dpof-id)))
                (custodial:bool (= tracker-owner AQP|SC_NAME))
                ;;THE MATURITY TEST, BOUND RATHER THAN INLINED IN THE `enforce`. Pact evaluates
                ;;an enforce CONDITION in read-only mode; a single-row read survives that but a
                ;;scan does not, and binding first is what the rest of this tree already does
                ;;(`stake-admission-ok` two lines down). Cheap insurance against the reader
                ;;growing a scan later -- which is exactly how `UEV_AQP|ScoreMxChangeSafe` broke.
                ;;
                ;;TRUE WHEN THERE IS NOTHING TO CHECK: a stake, or a leg that earns no duration
                ;;multiplier, is unconstrained by maturity.
                (all-matured:bool
                    (if (and (not direction) mx-earning)
                        (fold (and) true
                            (map (lambda (n:integer)
                                     (<= (ref-SCR::URC_SCR|LiveRemainingTerm dpof-id n) 0.0))
                                 nonces))
                        true))
                ;;
                (stake-admission-ok:bool (if direction (ref-AQP::URC_PoolStakeAdmissionOk pool-id) (ref-AQP::URC_PoolUnstakeAdmissionOk pool-id)))
                (fvt-ready:bool (if direction (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id) true))
                (l-n:integer (length nonces))
                (l-a:integer (length nonce-amounts))
            )
            ;;1] pool-id — stake direction: stake-enabled + ≥1 employed score
            (enforce stake-admission-ok "Invalid pool-id: pool stake disabled or has no employed scores")
            ;;3] beneficiary-id — M5: caller-supplied and authoritative BOTH directions (self OR foreign). The real
            ;;   (owner, beneficiary) tracker row is written on stake and removed on unstake; sufficiency for that exact
            ;;   row is enforced in AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY. No BAR sentinel / self-key derivation any more.
            ;;4] dpof-id — issued DPOF; pool leg match in AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY
            ;;5] nonces / nonce-amounts — equal positive length. L1 #16: no "amount == nonce supply" check —
            ;;   DPOF::C_Transfer moves WHOLE nonces (ignores amounts) and callers source amounts from
            ;;   UR_NoncesSupplies, so whole-nonce is a structural token-layer invariant, not a cap-level check.
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a)])
                "Invalid nonces / nonce-amounts: equal positive length required"
            )
            ;;6] direction — stake/unstake; unstake sufficiency in AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY
            ;;7] FVT reward pipeline — stake direction only
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                true
            )
            ;;8] CUSTODY IS RETIRED, REPLACED 2026-10-11 BY A MATURITY LOCK (owner ruling). The staker
            ;;   stays in the owner column and names a beneficiary; what holds a duration-multiplier
            ;;   position to term is an explicit refusal to unstake early, not a different name in one
            ;;   column. So the STAKE direction refuses `custodial` outright, and BOTH directions refuse
            ;;   an unmatured sleeping position. Two enforces rather than one combined, because a test
            ;;   can only tell two refusals apart by their MESSAGE.
            ;;Full note: fvt-design-notes.md 4
            (if direction
                (enforce (not custodial)
                    "Invalid stake path: pool custody is retired -- the staker owns the position and the maturity lock holds it to term")
                true
            )
            (enforce all-matured
                "A sleeping position that earns a duration multiplier cannot be unstaked before its release date")
            ;;2] owner-id — activated account; signer proof in AQP|XE>ORTO-FUNGIBLE-POOL-CUSTODY
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            ;;3a/3b] beneficiary must exist + be a standard account — BOTH directions (mirror TF flow cap).
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            ;;--- UrStoa canonical phases (no 1.3 / 3.x on OF — reserved no-op) ---
            ;; PHASE 1   1.1–1.2 AQP-POOL; 1.3 no-op
            ;; PHASE 2   FVT::XI_RpsPreScore
            ;; PHASE 3   3.1–3.3 no-op
            ;; PHASE 4   SCR::XE_ApplyOrtoFungibleStakeDelta
            ;; PHASE 5   5.1 unclaimed; 5.2 checkpoint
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                ;;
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
            ;; M5: beneficiary-id caller-supplied and authoritative BOTH directions (self OR foreign). The real
            ;; (owner, beneficiary) tracker + Ben rollup rows are written on stake and removed on unstake; sufficiency
            ;; for that exact row is enforced in AQP|XE>COLLECTABLE-POOL-CUSTODY. No BAR sentinel / self-key derivation.
            (enforce
                (fold (and) true [(> l-n 0) (= l-n l-a)])
                "Invalid nonces / nonce-amounts: equal positive length required"
            )
            (if direction
                (enforce fvt-ready "Invalid FVT reward pipeline: employed score missing enabled FVT ScoreEntityLink or reward DPTF")
                ;;UNSTAKE ONLY — THE AGENCY OPERATOR'S COLLATERAL LOCK.
                ;;A DSA agency pool exists because its operator does NOT own the asset; they paid
                ;;for the right to create it by locking quintessence in. This is the only moment
                ;;that bargain can be broken, so it is the only place it is checked. It is a
                ;;no-op for every ordinary pool and for every DELEGATOR on an agency pool -- see
                ;;AQP-POOL::UEV_DelegationFloorOk, which also explains why vacate stays legal.
                (ref-AQP::UEV_DelegationFloorOk pool-id owner-id collectable-id nonces nonce-amounts)
            )
            (ref-RPS::UEV_TrueFungibleStakeOwnerAccount owner-id)
            ;; beneficiary must exist + be a standard account — BOTH directions (mirror TF flow cap).
            (ref-RPS::UEV_TrueFungibleStakeBeneficiaryAccount beneficiary-id)
            (compose-capability (SECURE))
        )
    )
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
    ;;
    ;; [UDC] construct
    ;;
    ;;
    ;; Early UDC: constructors required before UR_* with-default-read default objects.
    (defun UDC_FVT|Schema:object{AcquisitionSchemasV11.FVT|Schema}
        (
            can-upgrade:bool
            can-change-owner:bool
            common-denominator:string
            oracle-on:bool
            stream-eligible:bool
            fvt-id:string
        )
        @doc "Core constructor for object{AcquisitionSchemasV11.FVT|Schema} (identity/config). oracle-on (DSA toggle) passes through. \
            \ owner-konto/mosaic/membership-mode/split-mode moved to FVT|RewardAggregate (#75 B' Stage 2b)."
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
        @doc "Constructor for object{AcquisitionSchemasV11.FVT|RewardAggregate} — fvt-class + entity config the reward engine owns + reward aggregates (#75 B' Stage 1/2). \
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
    ;; --- Phase 2.1 settle · ephemeral (no deftable / no UR) ---
    ;;{5.2}  Compute [UC]
    ;; [UC]  compute
    (defun UC_NameFromScoreId:string (score-id:string)
        @doc "The NAME an id was minted from -- `UDC_Makeid` output, reversed. \
            \ \
            \ `UDC_Makeid` returns <name>-<first 12 chars of prev-block-hash>, so the name is \
            \ everything but the last 13 characters. Used by C_IssueScoreFromLatchedTemplate to \
            \ reproduce a latched exemplar's names on a freshly-minted member. \
            \ \
            \ DO NOT REWRITE THIS AS A SPLIT ON \"-\". The hash is base64url and may itself contain \
            \ or begin with a dash -- both live farms prove it: `BronzeSnakePower--Q8MUmoWxOGW` has \
            \ a hash STARTING with one, and `OURO-8Nh-JO8JO4F5` has a name containing one. Splitting \
            \ on the separator gets both wrong; a fixed-width take gets both right. \
            \ \
            \ Same idiom as `U|ATS::UEV_AutostakeIndex` -- copied rather than reinvented."
        (take (- (length score-id) 13) score-id)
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
    ;; [URCi]   multi-leg STAKE/UNSTAKE flow ifp readers — relocated from AQP-INFO (byte-identical ifp sums).
    ;;   Mirror CC_*StakeFlow leg-for-leg; every leg gated by the virtual-gas toggle so toggle-on -> 0.
    ;;   Tier gates below reproduce the UsagePrice tier behind URC_IsVirtualGasZero);
    ;;   AQP-VCT's vacate readers reach them + the two score-delta sums cross-module. Leg map:
    ;;   IGNIS-PRICING/DECISION-LOG-DETAILED.md
    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    ;; [UR]  read
    ;; FVT|T|MemberVault  Key = <FVT-ID> | <Score-Entity-ID> | <DPTF-ID>  (Tier-1 dust sweep, M1/#10)
    ;;
    ;;
    ;;
    ;; Reads follow schema order: (1) FVT|Schema (2) ScoreEntityLink (3) MultipletFamily (4) RPS|Global (5) RPS|Member (6) RPS|User
    ;;
    (defun UR_FVT|Fvt:object{AcquisitionSchemasV11.FVT|Schema} (fvt-id:string)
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
    (defun UR_FVT|SweepProgress:object{AcquisitionSchemasV11.FVT|SweepProgress} (anchor-id:string)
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
    ;;
    ;;
    ;;
    ;;
    ;;
    ;;
    ;; --- Cap / stake-flow validation (cheap bools; no keys/select) ---
    ;; URH_FvtScoreEntityLinkKeysForFvt ((keys FVT|T|ScoreEntityLink) scan) RETIRED — M2/#11. Its only caller was
    ;; the vault inject-denominator scan, now replaced by the incrementally-maintained total-deb-score mirror.
    ;; URC_FvtVaultDebDenominator (vault inject divisor via keys-scan) RETIRED — M2/#11. The divisor is now the
    ;; maintained total-deb-score mirror (incrementally kept at stake/toggle/add, point-read at inject). No scan.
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
    ;; NOTE (audit LP redesign): URC_MemberStakedStoaValue above is the correct Level-2 primitive (staked value),
    ;; but it CANNOT be cached via this resolver + the ghost-TVL sync — staked value is base-dependent and the
    ;; sync runs at stake phase 2.1 (before the base updates at phase 4), while the inject defcap checks the
    ;; stale cached S. It must be computed FRESH at inject (split-at-inject, Stage 2). This resolver stays on the
    ;; old whole-pool value until then, so the accumulator/defcap keep working.
    (defun URC_ResolvePoolScoreId:string (score-entity-type:integer score-entity-id:string)
        @doc "Pool id for collect/settle SCR reads: score pool or triplet silver pool."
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
    ;; --- Phase 2.1 settle · lists, plans, IGNIS ---
    ;; --- Phase 2.35 unclaimed · IGNIS ---
    ;; --- Phase 2.4 checkpoint · IGNIS ---
    ;; --- Shared deb-staleness SCAN predicates (M3 #12 — scan + fix use the SAME predicate, cannot diverge) ---
    ;; FVT|T|AgencyFee  Key = <FVT-ID> | <Score-Entity-ID>  (DSA operator-fee mirror; Phase 5b)
    ;; FVT|T|QualitySplit  Key = <FVT-ID> | <DPTF-ID>  (DSA Round B heterogeneous split matrix)
    ;; [URH] heavy-read
    ;;
    ;; --- FVT|T|RPS|Global selects (stake hot path: one batched select via URH_FVT|SettleFvtRewardBundle) ---
    (defun URC_ScoreEntityRungTemplateFields:[object]
        (score-entity-type:integer score-entity-id:string)
        @doc "EVERY RUNG'S comparable shape -- one object per rung, in \
            \ `URC_ScoreEntityMemberIds`' own bronze/silver/golden order. The per-rung sibling \
            \ of `RPS::URC_ScoreEntityTemplateFields`, which answers for the ANCHOR alone. \
            \ \
            \ WHY IT EXISTS. `UEV_FarmMembershipOk` compared a triplet candidate ANCHOR TO \
            \ ANCHOR -- `URC_ScoreEntityTemplateFields` resolves a triplet through \
            \ `URC_ScoreEntityAnchorId` to SILVER -- so a candidate whose BRONZE or GOLDEN \
            \ diverged arbitrarily from the exemplar's was admitted exactly as readily as one \
            \ that matched, on every farm and by every call path. Nothing else covered it: \
            \ `UEV_AddScoreEntityTripletContextFor` checks the WIRING shape (true-triplet vs \
            \ standard) and `SCR|C>ISSUE-TRIPLET` checks owner, class, distinctness, category \
            \ and lp-denominator -- not ONE of the six fields compared here, and its own doc \
            \ says so: *any three distinct scores of the same score-class and owner may \
            \ bundle*. Owner ruling, 2026-12-15: \"the admission must check all the scores \
            \ within a triplet that they are correct\". \
            \ \
            \ SEVEN KEYS, AND `score-entity-type` IS THE ENTITY'S, NOT THE RUNG'S, so a rung \
            \ object is directly comparable to `URC_FarmTemplateFields`' output with neither \
            \ side rebuilt. A single score yields a ONE-element list whose sole member equals \
            \ `URC_ScoreEntityTemplateFields` exactly -- which is what keeps both shapes on one \
            \ code path instead of a branch per arity. \
            \ \
            \ HERE AND NOT IN RPS BESIDE ITS STORED COUNTERPART, deliberately. A modref call \
            \ resolves through the interface, so putting it in RPS would mean declaring it on \
            \ `AcquisitionRewardPerShareV17` and bumping it -- dragging the tree's largest \
            \ module (304 KB, 377K load gas) and its own in-flight divergence into a round that \
            \ does not need either. It reads only AQP-SCORE, which AQP-FVT already binds. \
            \ \
            \ `boosted` IS PRESENCE, NOT IDENTITY, for the reason the anchor reader gives: \
            \ OuroLpFarm's three rungs legitimately carry three DISTINCT boost classes \
            \ (Bronze/Silver/GoldenSnakePower over the same Snake Bunnies NFT), and demanding \
            \ the same class would make the template unsatisfiable by anyone but the exemplar's \
            \ owner."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
            )
            ;;DISPATCHED BY EXISTENCE, NOT BY THE TYPE ARGUMENT. `URC_ScoreEntityMemberIds`
            ;;answers [bronze silver golden] for an ISSUED triplet and [id] for anything else --
            ;;the same resolution `URC_ScoreEntityAnchorId` performs one rung deep. So a caller
            ;;that misreports `score-entity-type` gets the shape the CHAIN holds, while the type
            ;;it passed is carried into the object where the comparison can still see the lie.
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
    ;; [URCi]   cost readers — single source for exec billing + INFO preview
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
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
    ;; [URCi]   DSA royalty-disposal CUSTODY-move ifp readers — read-only mirror of the XE_*Royalty custody legs
    ;;   (the DSA A_*Royalty exec concats URCi_*Royalty gas leg with the FVT XE_*Royalty custody cumulator).
    ;;   The disposal amount/token are reconstructed from the live royalty pool balance + IGNIS-normalize decision.
    ;; [URCi/URC]   CC_Collect FULL-cost readers — read-only mirror of the reward-payout leg (XI_TransferRewardDptfFromVault:
    ;;   plain single TFT transfer, or a MULTIPLET_BASE triplet Coil/Curl ladder, homogeneous or heterogeneous) + the
    ;;   Phase-7 forced-fix penalty + GAS|COLLECT. The payout is derived on the CURRENT (pre-drip) claimable state —
    ;;   exact for un-streamed / settled lanes (see URCi_CollectFull residual note).
    ;;{5.4}  Validate [UEV/CAP]
    ;; [UEV] enforce
    (defun UEV_ExecutorIzFvtOwner (executor:string fvt-id:string)
        @doc "Enforces that <executor> IS the FVT's owner konto -- the SAME value every UEV_*Context \
            \ helper resolves and key-checks, read through the same RPS reader so the two cannot \
            \ disagree. It does NOT replace those gates: they prove the signer holds the owner's \
            \ key, this proves the named actor IS that owner. Both are needed -- a sovereign FVT's \
            \ owner can be a SMART account whose key a human holds, so the key check passes for an \
            \ account the caller never names (see 01_ANK, 2026-09-20)."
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
        @doc "C_SetMosaic: owner, can-upgrade, zero member-link-count."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                ;;
                (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                (can-upgrade:bool (UR_FVT|CanUpgrade fvt-id))
            )
            ;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): <can-upgrade> comes from a hard
            ;;read, so for an FVT that does not exist the raw table error fires before this line.
            ;;Left as is: this is a STATE claim about an FVT that exists. Telling a caller who named
            ;;a non-existent FVT that it "requires can-upgrade true" asserts the entity is real and
            ;;merely mis-configured, which is worse than saying the row was not found. Same
            ;;disposition as SWPLC's UEV_AddChilledLiquidity.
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
    (defun UEV_FarmTemplateExemplarUniform (score-entity-type:integer score-entity-id:string)
        @doc "A LATCHED FARM HAS ONE SHAPE, so the exemplar it is taken from must have one too: \
            \ every rung of a triplet exemplar must agree on all six compared fields. A single \
            \ score is one rung and passes trivially. \
            \ \
            \ WHY THE LATCH AND NOT THE ADMISSION. `FVT|FarmTemplate` snapshots ONE set of \
            \ fields -- taken from the anchor -- and the owner has ruled against widening it \
            \ (PureV63, on an earlier cut of the boost half: *\"we dont need a new table for \
            \ this ... only a single new field in the fvt properties\"*). So the snapshot stays \
            \ one shape and `UEV_FarmMembershipOk` holds every candidate rung to it. That is \
            \ only a coherent rule if the exemplar itself is uniform -- otherwise the farm's \
            \ OWN exemplar would fail its own template, and the farm could admit nothing and \
            \ re-enable nothing. REFUSED HERE rather than bricked there: the latch is the one \
            \ moment the condition is both knowable and fixable. \
            \ \
            \ NOT A RESTRICTION ON ANYTHING LIVE -- MEASURED 2026-12-15 against mainnet. Three \
            \ class-0 FVTs carry members; CustodiansVault is a DELEGATION vault \
            \ (`dsa-family-id != BAR`, and unlatched) which this gate never reaches, and of the \
            \ two latched farms `SilverStoaLpFarm` is a single score while `OuroLpFarm`'s three \
            \ rungs are IDENTICAL on all six -- precision 6, mx 2.998/1.999/1.0, boosted, \
            \ deb-boost. Tiering on the live farm is expressed through three DISTINCT boost \
            \ CLASSES, which this comparison reads as presence only. So both farms satisfy the \
            \ new rule as they stand and NEITHER needs re-latching."
        (let
            (
                (rungs:[object]
                    (URC_ScoreEntityRungTemplateFields score-entity-type score-entity-id))
            )
            ;;COMPARED TO SLOT 0 RATHER THAN PAIRWISE, which is the same relation with one read
            ;;of the list instead of two: equality is transitive, so "every rung equals bronze"
            ;;IS "all three agree". `fold (and)` does not short-circuit, so a divergence in
            ;;GOLDEN is seen even though BRONZE already matched itself.
            (enforce
                (fold (and) true
                    (map (lambda (rung:object) (= (at 0 rungs) rung)) rungs))
                "Farm template: a triplet exemplar's rungs must agree on precision, multipliers, boost presence and deb-boost before it can be latched")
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            ;; NOT CLASS 0 -> no template (vaults/treasuries are single-user). NOT AN ORDINARY
            ;; FARM either -> a DELEGATION VAULT is also class 0 and has its OWN template
            ;; (DSA|Template + UEV_AgencyMatchesTemplate); this gate over the same membership
            ;; would be a second one, and fatal, since such a vault accumulates many agencies.
            ;; An agency never reaches here (it enters via RPS.XE_AdmitDelegationMember), but
            ;; C_RegisterScoreEntity gates on fvt-class = 0 -- so without this line a stranger
            ;; could register an LP score into CustodiansVault. `dsa-family-id` is BAR for an
            ;; ordinary farm and is written before any agency exists.
            (if (or (!= (ref-RPS::UR_FVT|FvtClass fvt-id) 0)
                    (!= (ref-RPS::UR_FVT|DsaFamilyId fvt-id) BAR))
                true
                (if (ref-RPS::URC_FvtIzLatched fvt-id)
                    ;;EVERY RUNG, NOT THE ANCHOR. Until 2026-12-15 this compared
                    ;;`URC_ScoreEntityTemplateFields`, which resolves a triplet through
                    ;;`URC_ScoreEntityAnchorId` to SILVER ALONE -- so a candidate whose BRONZE or
                    ;;GOLDEN diverged arbitrarily from the exemplar's was admitted exactly as
                    ;;readily as one that matched, for every farm and by every call path.
                    ;;Nothing else covered it: `UEV_AddScoreEntityTripletContextFor` checks the
                    ;;WIRING shape (true-triplet vs standard) and `SCR|C>ISSUE-TRIPLET` checks
                    ;;owner/class/distinctness/lp-denominator -- not one of these six fields.
                    ;;Owner ruling, 2026-12-15: "the admission must check all the scores within a
                    ;;triplet that they are correct".
                    ;;`fold (and)` over a MAPPED list is safe here for the reason
                    ;;`URC_ScoreEntityFvtLinksAllBar` states: fold does not short-circuit, so
                    ;;every element is evaluated -- and every element is a read of a row the
                    ;;triplet itself names, so nothing in the list can abort on a missing row.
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
                        ;; FAIL CLOSED ON AN UNPROVEN COUNTER: `enabled + disabled =
                        ;; member-link-count` is the point-read cross-check. If it fails --
                        ;; never initialised, or drifted -- refuse rather than read a number
                        ;; we can prove wrong. That is the difference from V41/V42, where a
                        ;; stale mirror answered confidently. The repair is permissionless.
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
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (UEV_AddScoreEntityContextFor fvt-id score-entity-type score-entity-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        
        ))
    (defun UEV_AddScoreEntityScoreContext
        (fvt-id:string score-id:string swpair:string ghost-weight:decimal)
        @doc "Four-argument twin of UEV_AddScoreEntityScoreContextFor: claimant = the FVT owner."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (UEV_AddScoreEntityScoreContextFor fvt-id score-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        
        ))
    (defun UEV_AddScoreEntityTripletContext
        (fvt-id:string triplet-id:string swpair:string ghost-weight:decimal)
        @doc "Four-argument twin of UEV_AddScoreEntityTripletContextFor: claimant = the FVT owner."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (UEV_AddScoreEntityTripletContextFor fvt-id triplet-id swpair ghost-weight
                (ref-RPS::UR_FVT|OwnerKonto fvt-id))
        
        ))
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
            ;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
            ;;hard read of the same subject raises before it can say so. Not actionable in isolation --
            ;;one of SEVEN AQP guards sharing one root cause and one blocker.
            ;;Full note: fvt-design-notes.md 5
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
            ;; SIGNATURE ENFORCEMENT MOVED TO THE CAPABILITIES (2026-11-25) -- FVT|C>ADD-SCORE-ENTITY /
            ;; REGISTER / ADMIT each enforce the right party. Full note: fvt-design-notes.md 6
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
        ;;SHADOWED-GUARD FIX: "Triplet must be issued in AQP-SCORE" used to be the first enforce
        ;;INSIDE the inner let, under FIVE hard reads of SCR|T|Triplet keyed by <triplet-id>
        ;;(bronze/silver/golden score ids, category, true-triplet). Pact evaluates let bindings
        ;;eagerly, so a triplet that does not exist aborted on "row not found" and the guard was
        ;;unreachable for EVERY input. URC_TripletExists is a with-default-read written precisely
        ;;to answer for a missing row -- it simply never got the chance. Hoisted here.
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
            ;;(the existence check now runs ABOVE this let -- see the note on the defun.)
            (enforce (ref-SCR::URC_TripletCategoryMatchesFvtClass triplet-cat fvt-class) "Triplet category must match FVT class")
            ;;FOLD OVER `or`, NEVER A THREE-ARGUMENT `or` (owner ruling, 2026-09-12): Pact's `or` is
            ;;BINARY and raises `Attempted to apply a closure to too many arguments` on a third argument.
            ;;All three disjuncts are comparisons on already-bound locals, so `fold`'s lack of
            ;;short-circuiting is free. Pinned by REPL/Kursan/dsa-grand-tour.repl <<GT-16>> section 03.
            ;;Full note: fvt-design-notes.md 7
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
            ;;PRODUCED-TRIAGED (_eagerlet --produced, 2026-09-16): this message claims EXISTENCE, and a
            ;;hard read of the same subject raises before it can say so. Not actionable in isolation --
            ;;one of SEVEN AQP guards sharing one root cause and one blocker.
            ;;Full note: fvt-design-notes.md 5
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
            ;; SIGNATURE ENFORCEMENT MOVED TO THE CAPABILITIES (2026-11-25) -- FVT|C>ADD-SCORE-ENTITY /
            ;; REGISTER / ADMIT each enforce the right party. Full note: fvt-design-notes.md 6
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
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-ATS:module{AutostakeV4} ATS)
            )
            ;; FIRST, and deliberately so: hibernation is a property of the PAIR alone, the cheapest
            ;; check here, and a hard REACHABILITY gate -- ordering it first makes it isolable by a test.
            ;; The token guards below stay reachable for every non-hibernated input, which is the normal
            ;; case, so this hides nothing. Full note: fvt-design-notes.md 8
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
            ;; THE LANE'S OWN FLOOR. Sits AFTER the row-exists check because it reads that row. Defaults
            ;; to CT_DEFAULT_MIN_INJECT; owners raise it per lane. IT BINDS THE STREAM PATH TOO, for a
            ;; DIFFERENT reason (corrected 2026-10-25): instant injects are floored because the stale-fix
            ;; loop runs regardless of `amount`; streams are floored because one stream squats one of the
            ;; lane's 49 FVT|RPS|Stream slots for up to 365 days. Neither reason covers the other path.
            ;; Full note: fvt-design-notes.md 9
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
        @doc "CC_Collect: dispatch by score-entity-type; MULTIPLET_BASE triplet collect requires matching global."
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
                ;; the score's employing pool (triplet ⇒ silver leg's pool — mirrors CC_Collect's resolution)
                (pool-id:string
                    (if (= score-entity-type CT_SCORE_ENTITY_TRIPLET)
                        (ref-SCR::UR_SCR|ScoreAqpoolLink (ref-SCR::UR_SCR|TripletSilverScoreId score-entity-id))
                        (ref-SCR::UR_SCR|ScoreAqpoolLink score-entity-id)))
            )
            ;; sweep D3: collect is frozen while a re-score sweep runs on the pool (the aggregate-promile is in
            ;; flux; a mid-sweep collect on an unswept holder would refresh deb against a stale-high aggregate).
            (enforce (not (ref-AQP::UR_AQP|PoolSweepInProgress pool-id))
                "Collect is frozen while a re-score sweep is in progress on this pool")
            (enforce (not (UR_FVT|VacateFrozen fvt-id)) "FVT is frozen: a pool it serves is mid-vacate")
            (enforce (ref-RPS::URC_FvtRpsGlobalRowExists fvt-id reward-dptf-id) "Reward link row must exist")
            (enforce (ref-RPS::URC_FvtScoreEntityLinkRowExists fvt-id score-entity-id) "ScoreEntityLink row must exist")
            ;;NO `enabled` GATE HERE, AND THAT IS DELIBERATE (2026-11-09). `reward-enabled` and
            ;;`ScoreEntityLink.enabled` both mean "stops EARNING from new injections", not "cannot
            ;;COLLECT what was already earned" -- enforced here they stranded accrued rewards with no
            ;;escape hatch, because this same validator guards `FVT|XE>EVICT-REWARD`. Accrual is still
            ;;gated on the ACCRUAL paths: `UEV_InjectContext` enforces `UR_FVT-RG|RewardEnabled`, and the
            ;;settle set is filtered on `UR_FVT-SEL|Enabled`. The row-existence checks above are NOT
            ;;relaxed: a link that was never created has nothing accrued.
            ;;Full note: fvt-design-notes.md 10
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                ;;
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
    ;;{5.5}  Write [W]
    ;; [W]   write
    ;; Five blocks — one per deftable (table order). Within each block: WI → WW → WU → WU2+ (only when needed).
    ;; WU lists every schema field: defun when used; comment when [.], select key, or mutates via WW_*.
    ;;
    (defun WI_Fvt:string
        (fvt-id:string row:object{AcquisitionSchemasV11.FVT|Schema})
        @doc "Insert FVT|T full row (issue only)."
        (require-capability (SECURE))
        (insert FVT|T fvt-id row)
    )
    ;; WW_Fvt — not used: issue path is WI_Fvt; other paths use WU_*.
    ;; WU_Fvt|FvtClass — not mutable [.]
    (defun WU2_Fvt|Control:string
        (fvt-id:string can-upgrade:bool can-change-owner:bool)
        @doc "Update can-upgrade and can-change-owner on FVT|T."
        (require-capability (SECURE))
        (update FVT|T fvt-id
            {"can-upgrade": can-upgrade, "can-change-owner": can-change-owner}
        )
    )
    ;; WU_Fvt|CanUpgrade — not used: mutates via WU2_Fvt|Control.
    ;; WU_Fvt|CanChangeOwner — not used: mutates via WU2_Fvt|Control.
    (defun WU_Fvt|CommonDenominator:string
        (fvt-id:string common-denominator:string)
        @doc "Update common-denominator on FVT|T."
        (require-capability (SECURE))
        (update FVT|T fvt-id {"common-denominator": common-denominator})
    )
    ;; WU_Fvt|TotalBaseScore — not yet written in this module.
    ;; WU_Fvt|TotalBoostedScore — not yet written in this module.
    ;; WU_Fvt|TotalNzsCount — not yet written in this module.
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
    ;; WU_Fvt|FvtId — select key; WU not needed.
    ;;
    ;; FVT|T|MemberUserWeight  Key = <User-ID> | <FVT-ID> | <Score-Entity-ID>
    ;;
    ;;{5.6}  Aux/X
    ;; [XI]
    ;;
    ;;The two-tier RPS phase ledger -- 1] inject, 2]/3] stake/unstake, 4] collect, 5] SWP ghost-TVL
    ;;lazy sync -- and the Block L lifecycle XI map live in the note.
    ;;Full note: fvt-design-notes.md 11
    ;;Protection: Class 1 — Innate protection offered by WI_Fvt, XE_FvtRewardAggregate
    (defun XI_IssueFvt:string
        (fvt-id:string fvt-class:integer owner-konto:string common-denominator:string)
        @doc "Under SECURE (FVT|C>ISSUE-FVT): insert FVT|T row with zeroed aggregates and enabled-reward-count 0."
        ;; SECURE: granted by WI_Fvt (underlying W_).
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (WI_Fvt fvt-id
            (UDC_FVT|Schema true true common-denominator false false fvt-id)
        )
        (ref-RPS::XE_FvtRewardAggregate fvt-id
            ;; split-mode: farm (class 0) default participation; vault/treasury get the "|" sentinel (never read)
            (UDC_FVT|RewardAggregate fvt-class owner-konto true CT_MEMBERSHIP_MODE_BAR
                (if (= fvt-class 0) CT_SPLIT_MODE_STAKED CT_SPLIT_MODE_NA)
                ;;BAR — AN AGGREGATOR IS BORN STANDARD. A delegation vault is one only once
                ;;`C_DefineDelegationVault` writes the pin, and PureV39 refuses that on a vault
                ;;that already has members, so "delegated" is a property a vault is born with in
                ;;every case that matters rather than one it can acquire.
                ;;0 UNIT-SCORE for the same reason, PureV41: a standard aggregator has no
                ;;delegation template and therefore no unit score. It is written once, by
                ;;`C_DefineDelegationVault`, alongside the family pin.
                0.0 0.0 0.0 0.0 0 0 0 0 BAR 0 fvt-id)
        )
    )
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|StreamEligible
    (defun XI_LatchStreamEligible:string
        (fvt-id:string)
        @doc "Under SECURE (FVT|C>LATCH-STREAM-ELIGIBLE): set stream-eligible true only. The proof \
            \ that every enabled member is drift-locked is enforced in that defcap, not here."
        (WU_Fvt|StreamEligible fvt-id)
    )
    ;;Protection: Class 1 — Innate protection offered by WU2_Fvt|Control
    (defun XI_Control:string
        (fvt-id:string new-can-upgrade:bool new-can-change-owner:bool)
        @doc "Under SECURE (FVT|C>CONTROL-FVT): update can-upgrade and can-change-owner."
        ;; SECURE: granted by WU2_Fvt|Control (underlying W_).
        (WU2_Fvt|Control fvt-id new-can-upgrade new-can-change-owner)
        fvt-id
    )
    ;;Protection: Class 1 — Innate protection offered by WU_Fvt|CommonDenominator
    (defun XI_SetCommonDenominator:string
        (fvt-id:string common-denominator:string)
        @doc "Under SECURE (FVT|C>SET-COMMON-DENOMINATOR): update farm common-denominator."
        ;; SECURE: granted by WU_Fvt|CommonDenominator (underlying W_).
        (WU_Fvt|CommonDenominator fvt-id common-denominator)
    )
    ;;
    ;; --- Block D · Inject / Block E · Collect / Block A · phases 2.1, 4.5, 4.7 /
    ;;     Block B · phase 3 anchors --- the per-block XI call trees live in the note.
    ;; Full note: fvt-design-notes.md 12
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XI_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        @doc "Internal (CC_TrueFungibleStakeFlow phase 3.1 · depth 0]): read post-ico1 BenDptfTotal balance, \
            \ call backward ANK promile refresh + AQP last-ank-sync-count bump; concat IGNIS OCs. \
            \ require-capability (SECURE) only — backward XE_* use P|UEV_IMC / domain caps."
        (require-capability (SECURE))
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
    ;;
    ;; --- Block B′ · Phase 3 anchor refresh (CC_CollectableStakeFlow · 3.2 or 3.3 via son) ---
    ;;   XI_RefreshCollectableStakeAnchors
    ;;     ├ AQP-ANK::XE_UpdateSemiFungible* or XE_UpdateNonFungible*
    ;;     └ AQP-POOL::XB_SetBenCollectableAnkSyncCount
    ;;
    ;;Protection: Class 2 — SECURE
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
    ;;
    ;; --- Block B · Phase 2.35 unclaimed (C_*StakeFlow) ---
    ;;   XI_BookStakeUnclaimedCounts — map distinct-fvts × reward lines; child XI_2|BumpRpsGlobalUnclaimed.
    ;;
    ;; --- RPS post-SCORE (UrStoa unclaimed + checkpoint) ---
    ;;
    ;; --- Block C · checkpoint (C_*StakeFlow) ---
    ;;   XI_CheckpointStakeRps — nested map (score plan × reward line); no child XI_*.
    ;;
    ;; [XE]
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>SWEEP-BRACKET
    (defun XE_SweepBegin:string (anchor-id:string)
        @doc "Sweep bracket BEGIN (paginated MTX|n|C_SweepRevokeAnchor): freeze every affected pool (stake + collect \
            \ blocked) then remove the anchor globally (swept-revoke — skips the #9 score-link lock). Mirrors steps \
            \ 1-2 of the single-tx CC_SweepRevokeAnchor. P|UEV_IMC + FVT|XE>SWEEP-BRACKET (P|SECURE-CALLER)."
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
                ;; 1. FREEZE every affected pool (idempotent per shared pool)
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                ;; 2. REVOKE the anchor globally (swept — keeps scores linked; the paged recompute un-stales everyone)
                (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                (format "Sweep begun for anchor {}: froze {} affected pool(s), anchor swept-revoked." [anchor-id (length score-ids)])
            )
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>SWEEP-BRACKET
    (defun XE_SweepEnd:string (anchor-id:string)
        @doc "Sweep bracket END (paginated MTX|n|C_SweepRevokeAnchor terminal step): unfreeze every affected pool. \
            \ The anchor was already swept-revoked in XE_SweepBegin; the reverse index is unchanged so score-ids \
            \ still resolve. P|UEV_IMC + FVT|XE>SWEEP-BRACKET (P|SECURE-CALLER)."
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
    ;;
    ;; --- XE forwarders (AQP-VCT TF vacate composes stake/RPS primitives via IMC) ---
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetFvtVacateFrozen:string (fvt-id:string frozen:bool)
        @doc "AQP-VCT begin/finalize: set this FVT's vacate-frozen flag (blocks collect + inject during a pool \
            \ vacate). Called once per the vacating pool's employed-score FVTs. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_FvtVacateFreeze fvt-id frozen)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_SetFvtOracleOn:string (fvt-id:string oracle-on:bool)
        @doc "DSA: toggle this FVT's node/uptime oracle (off ⇒ capture = units, uptime ≡ 1000, no expiry). P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (WU_Fvt|OracleOn fvt-id oracle-on)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_RefreshTrueFungibleStakeAnchors:object{IgnisCollectorV4.OutputCumulator}
        (beneficiary-id:string dptf-id:string)
        @doc "Forward (stake/unstake flow): recompute the beneficiary's true-fungible stake-anchor values for \
            \ <dptf-id> after a stake delta, keeping the anchor aggregates in sync with the live stake. P|UEV_IMC + SECURE."
        (P|UEV_IMC)
        (with-capability (SECURE)
            (XI_RefreshTrueFungibleStakeAnchors beneficiary-id dptf-id)
        )
    )
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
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
    ;; [XB]
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|C>INJECT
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            (ref-RPS::XE_FvtInjectCore "MTX-AQP|2|CC_Inject" patron executor fvt-id reward-dptf-id amount)
        )
    )
    )
    ;;{5.7}  User [A/C]
    ;;
    ;; [C]   client
    ;; --- Lifecycle (FVT|T) ---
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
                    ;;
                    (fvt-id:string (ref-U|DALOS::UDC_Makeid fvt-name))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (ref-IGNIS::XE_CollectStoa patron (URCi_IssueStoa))
                (XI_IssueFvt fvt-id fvt-class executor common-denominator)
                (URCi_Issue executor [fvt-id])
            )
        )
    )
    ;;Management (FVT|Schema)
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
        @doc "Set can-upgrade and can-change-owner on FVT. Medium IGNIS on owner-konto."
        (let
            (
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                ;;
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
    ;; --- Score membership (FVT|T|ScoreEntityLink) ---
    (defun C_AddScoreEntity:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string fvt-id:string score-entity-type:integer score-entity-id:string)
        @doc "Register score (type 1) or triplet (type 3) on FVT; insert ScoreEntityLink; SCR fvt-links. GAS|ADD-SCORE-ENTITY."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (P|UEV_IMC)
            (let
                (
                    ;; ref-SCR removed 2026-11-25: its only use was the inline admission write,
                    ;; which moved to XI_AdmitMember.
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (fvt-class:integer (ref-RPS::UR_FVT|FvtClass fvt-id))
                    (owner-konto:string (ref-RPS::UR_FVT|OwnerKonto fvt-id))
                    (swpair:string (URC_ResolveScoreEntitySwpair score-entity-type score-entity-id fvt-class))
                    (ghost-weight:decimal (ref-RPS::URC_ResolveScoreEntityGhostWeight score-entity-type score-entity-id fvt-class swpair))
                    (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
                )
                (UEV_FarmMembershipOk fvt-id score-entity-type score-entity-id)
                (with-capability (FVT|C>ADD-SCORE-ENTITY executor fvt-id score-entity-type score-entity-id swpair ghost-weight)
                    ;; THE SHARED ADMISSION WRITE. Was spelled out here until 2026-11-25, when
                    ;; C_RegisterScoreEntity and C_AdmitScoreEntity became two more callers of the
                    ;; identical three-line rule; factored rather than copied twice more.
                    (XI_AdmitMember fvt-id score-entity-type score-entity-id swpair ghost-weight)
                )
                (ref-RPSC::URCi_AddScoreEntity fvt-id [fvt-id score-entity-id])
            )
        )
        
        ))
    ;;Protection: Class 2 — SECURE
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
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
                        ;;THE HUB IS WHICHEVER SLOT POINTS AT NOTHING -- AND ONLY A TRIPLET HAS
                        ;;ONE. A single score's boost-link is BAR too, so an unguarded search
                        ;;answers "slot 0" and claims a hub relationship where there are no
                        ;;satellites to hold it. Caught by <<FT-11b>>, which expected NO HUB and
                        ;;got 0: harmless to a builder that makes no links for a single score,
                        ;;and a standing invitation to one that reads this as a SHAPE.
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
            \ THE NAMES ARE THE LATCHED ONES, READ OFF THE EXEMPLAR. They are not built from a caller\
            \ string, and until 2026-12-14 they were: the function took a `base-name` and APPENDED\
            \ Bronze/Silver/Golden to it. Owner: *\"thats the idea behind the function, not a fucking\
            \ string concatenator.\"* The point of calling this instead of building a score by hand is\
            \ that the result is admissible BY CONSTRUCTION, and a name the caller invented cannot be.\
            \ \
            \ THE OLD CONVENTION WAS ALSO ORIENTED THE WRONG WAY for the farm it exists to serve. Its\
            \ @doc cited `T|AncientHoldingsBronze-zYrSXr1F0TUa|...` -- a SUFFIX exemplar -- and\
            \ generalised from it. The live triplet farm latches the opposite shape:\
            \ `OuroLpFarm-x_P-KU2bWWt9` -> `T|BronzeSnakePower--Q8MUmoWxOGW|Silver...|Golden...`,\
            \ which is a PREFIX. No `base-name` could ever have produced it, so the one farm this was\
            \ written for could never be built for. A naming convention inferred from a single example.\
            \ \
            \ THE SAME NAME IS CORRECT, AND THE ID STILL DIFFERS. `UDC_Makeid` appends the current\
            \ prev-block-hash, so a member built today carries the latched NAME and a fresh ID. Two\
            \ members built in the SAME BLOCK would derive the same id -- `WI_Score` uses `insert`, so\
            \ the second transaction ABORTS rather than overwriting; it is retried in the next block\
            \ against a different hash. That is why no uniqueness guard is needed here.\
            \ \
            \ THE BOOST WIRING IS READ LIVE OFF THE EXEMPLAR, not from a snapshot beside the template.\
            \ `URC_FarmTemplateBoostShape` explains the split; the short version is that what this\
            \ builds is checked against the template at admission anyway, so a drifted exemplar refuses\
            \ there rather than here. NO RE-LATCH IS NEEDED -- both live farms build today."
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
                        ;;THE TEMPLATE'S OWN ENTITY TYPE, read through the projection rather
                        ;;than off the row: `URC_FarmTemplateFields` is the one function that
                        ;;decides which fields COUNT as the shape, and reading the raw row here
                        ;;would be a second opinion about that.
                        (triplet:bool
                            (= (at "score-entity-type" (ref-RPS::URC_FarmTemplateFields fvt-id))
                               CT_SCORE_ENTITY_TRIPLET))
                        (den:string (UR_FVT|CommonDenominator fvt-id))
                        ;;SLOT NAMES, TAKEN FROM THE EXEMPLAR THE TEMPLATE NAMES. For a triplet
                        ;;the exemplar-id IS the triplet-id, so the three slot ids are read off
                        ;;the bundle row rather than parsed out of the composite string -- the
                        ;;readers already exist and a split would be a second opinion about a
                        ;;format AQP-SCORE owns.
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
                        ;;1] ISSUE EACH SLOT at the captured precision and multipliers.
                        (issued:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (ref-SCR::XE_IssueLiquidityScore patron executor (at i names)
                                    (at i (at "rung-precisions" cap)) den
                                    (at i (at "rung-mx-frozens" cap))
                                    (at i (at "rung-mx-sleepings" cap)))) slots))
                        ;;2] BOOST CLASS PER SLOT. A BAR capture means the exemplar carried
                        ;;none in that slot, which is a shape to reproduce, not one to fill in.
                        ;;
                        ;;`UDC_EmptyOutputCumulatorV2` IS THE SKIP, and the first draft used
                        ;;`UDC_ConcatenateOutputCumulators [] []` for it -- which folds an EMPTY
                        ;;chain and then indexes it: "Array index out of bounds. Length (0),
                        ;;Index (0)". It threw AFTER every write had already landed, so the
                        ;;score existed and only the cumulator was lost. Caught by <<FT-11d>>.
                        (classed:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (!= (at i (at "rung-boost-classes" cap)) BAR)
                                    (ref-SCR::XE_CreateBoostClassLink (at i ids)
                                        (at i (at "rung-boost-classes" cap)))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        ;;3] THE SATELLITE LINKS. Every slot that is NOT the hub points at it.
                        ;;A single score has no hub and makes none.
                        (linked:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (and triplet (!= i (at "hub-slot" cap)))
                                    (ref-SCR::XE_CreateBoostLink (at i ids)
                                        (at (at "hub-slot" cap) ids))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        ;;4] DEB BOOST PER SLOT, one-way and therefore only where captured.
                        (debbed:[object{IgnisCollectorV4.OutputCumulator}]
                            (map (lambda (i:integer)
                                (if (at i (at "rung-deb-boosts" cap))
                                    (ref-SCR::XE_EnableDebBoost executor (at i ids))
                                    (ref-IGNIS::UDC_EmptyOutputCumulatorV2))) slots))
                        ;;5] AND THE BUNDLE, for a triplet only.
                        (bundled:[object{IgnisCollectorV4.OutputCumulator}]
                            (if triplet
                                [ (ref-SCR::XE_IssueTriplet executor
                                      (at 0 ids) (at 1 ids) (at 2 ids)) ]
                                []))
                    )
                    ;;THE ONE CUMULATOR. Order follows the build so the IGNIS legs read in the
                    ;;order the work happened.
                    ;;
                    ;;`output` CARRIES EVERY ID THE NEXT STEPS NEED, ENTITY FIRST:
                    ;;  triplet -> [triplet-id, bronze-id, silver-id, golden-id]
                    ;;  single  -> [score-id]
                    ;;Position 0 is ALWAYS the score-ENTITY id -- what `C_RegisterScoreEntity`
                    ;;takes -- so a caller reading `(at 0 ...)` is right for both shapes. The
                    ;;rungs follow because `AQP-POOL|C_AddScore` takes ONE SCORE at a time and a
                    ;;triplet must be added rung by rung; a caller holding only the triplet id
                    ;;would have to re-read the bundle to get them.
                    ;;
                    ;;UNTIL 2026-12-14 THIS RETURNED THE ENTITY ID ALONE and Talos discarded even
                    ;;that, returning prose. Owner: the ids *"must be outputed, such that they can
                    ;;then be added to a pool and to a fvt"*. Widening `output` is price-neutral --
                    ;;`XE_CollectIgnis` bills off `cumulator-chain` and never reads this field.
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
        @doc "Pin this farm's template from its ONE enabled member. HEAVY -- the gate scans the \
            \ membership. GAS|LATCH-FARM-TEMPLATE."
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
                        ;;VALIDATED IN THE BODY AND NOT IN THE DEFCAP, for the reason
                        ;;UEV_FarmMembershipOk gives one function above: the exemplar is whatever
                        ;;the farm has ENABLED, which only the heavy scan above can answer, and
                        ;;Pact refuses a table scan inside a defcap acquired in a nested context.
                        ;;The defcap proves there is EXACTLY ONE enabled member; this proves that
                        ;;member is a shape a one-shape template can actually represent.
                        (UEV_FarmTemplateExemplarUniform set-type exemplar)
                        ;;ONE WRITE, AND THE BOOST HALF NEEDS NONE. The template records
                        ;;`exemplar-id`, and `URC_FarmTemplateBoostShape` derives the rung wiring
                        ;;from it on demand. An earlier cut snapshotted that wiring into a second
                        ;;table here; it was deleted because the field it would have duplicated
                        ;;already existed, and because a farm latched before the snapshot existed
                        ;;would have had to be RE-LATCHED before anyone could build for it.
                        (ref-RPS::XE_LatchFarmTemplate fvt-id set-type exemplar)
                    )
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            (with-capability (FVT|C>CLEAR-FARM-TEMPLATE executor fvt-id)
                ;;NOTHING ELSE TO CLEAR. The boost wiring was never stored, so clearing the
                ;;template clears it: `URC_FarmTemplateBoostShape` reads through `exemplar-id`,
                ;;and `URC_FarmTemplateBuildable` goes false the moment the latch does.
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
        @doc "The FARM OWNER accepts a standing registration. GAS|ADMIT-SCORE-ENTITY. \
            \ \
            \ `swpair` and `ghost-weight` come from the PENDING ROW rather than being re-resolved: \
            \ they were computed when the operator registered, and the admission write must use \
            \ the same pair the gate validated. Re-resolving here would make the two able to \
            \ disagree -- the gate approving one weight and the row recording another."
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
        @doc "Turn ScoreEntityLink.enabled on/off; farm adjusts S when toggling. GAS|TOGGLE-SCORE-ENTITY-LINK."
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
            ;; FARM TEMPLATE on RE-ENABLE. Switching a member OFF is always allowed -- removing
            ;; one cannot break the invariant -- but switching one back ON must still satisfy
            ;; whatever template is in force. Owner ruling: "the disabled score cannot be
            ;; re-enabled if it doesn't fit the latched template." Without this, the admission
            ;; gate is walked around in three steps: add a conforming score, disable it, enable
            ;; a non-conforming one.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
    ;; --- Reward token registration (FVT|T|RPS|Global) — atomic one row per reward DPTF ---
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
                    ;;THE SPLITEES MUST EXIST, AND ONLY THIS CHECKS THEM. UEV_AddRewardLinkContext
                    ;;validates the LANE token; nothing looked at the other two. A lane created
                    ;;naming a token that was never issued takes every inject happily and then
                    ;;fails at the FIRST USER'S COLLECT, on "DPTF ID ... does not exist", with the
                    ;;rewards already accrued and no way to pay them out. Caught by the end-to-end
                    ;;suite doing exactly that. The door is the cheap place to find it.
                    ;;AFTER the shape enforce, not before: indexing 1 and 2 needs the length first.
                    (ref-DPTF::UEV_id (at 1 reward-dptf-ids))
                    (ref-DPTF::UEV_id (at 2 reward-dptf-ids))
                    ;;ALL THREE MUST BE **NEW** TOKENS -- owner ruling, 2026-12-02. A collect
                    ;;burns the lane token and mints the two splitees in amounts AQP decides, so
                    ;;a token whose supply already means something to another mechanism cannot be
                    ;;used here. See CT_DOM_FORBIDDEN_PREFIXES for the six prefixes and why.
                    ;;
                    ;;PER TOKEN AND NOT FOLDED, deliberately: the message names the offender. A
                    ;;single combined enforce over three ids tells an arming caller that one of
                    ;;them is wrong and leaves them to work out which, and an arming call is made
                    ;;once with three freshly-issued ids that all look alike.
                    (map
                        (lambda (t:string)
                            (enforce
                                (not (contains (take 2 t) CT_DOM_FORBIDDEN_PREFIXES))
                                (format
                                    "A dominance-split lane cannot use {} -- LP and Special (F|/R|/B|) tokens have supply that already means something"
                                    [t])))
                        reward-dptf-ids)
                    ;;AND NOT ALREADY WIRED INTO AN AUTOSTAKE PAIR. O(1) per token and
                    ;;AUTHORITATIVE rather than conventional: DPTF itself records which atspairs
                    ;;a token is RT or RBT for, and restores the BAR sentinel when the last one is
                    ;;removed -- so URC_IzRT/URC_IzRBT stay accurate through a pair's whole life.
                    ;;No scan of ATS|Pairs, which is why this costs nothing to check at the door.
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
            ;;SHAPE IS CHECKED HERE AND NOT IN THE DEFCAP, and the reason is evaluation order.
            ;;The `let` below INDEXES the list -- (at 1 ...) and (at 2 ...) -- and Pact evaluates
            ;;let bindings BEFORE the body, so `with-capability` has not run yet when they are
            ;;reached. Leaving the check in the capability meant a one-element list with the flag
            ;;set died on "Array index out of bounds. Length (1), Index (1)" instead of saying
            ;;what was wrong. Same trap as the hoisted BAR check in RPS::UEV_AddRewardLinkContext:
            ;;a guard placed after the thing it guards is not a guard.
            (UEV_RewardLinkShape fvt-id reward-dptf-ids dominance-split multiplet-family-id)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                ;;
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
    ;;
    ;; UrStoa canonical inject / collect — phased model (00_StoaSandbox/coin.pact).
    ;; INJECT phases 0..4 and COLLECT phases 0..5, each mapped to the UrStoa coin step it mirrors
    ;; and the FVT function that implements it. Full note: fvt-design-notes.md 13
    ;;
    ;; INJECT FUNCTION MATRIX — C_Inject (NAIVE: the CURRENT, possibly deb-lagged divisor),
    ;; CC_Inject (FRESH: scan URH_FvtStalePresentUsers + FIX every stale member first; HEAVY)
    ;; and the MTX|2 defpact spike fallback all route through the ONE core XI_FvtInjectCore, and
    ;; all three serve all three classes. LIVE CLASS MAPPING: farm<->LP(0), vault<->TF/OF(1/2),
    ;; treasury<->SF/NF(3/4). Inject cost scales with MEMBER count, not staker count.
    ;; Full note: fvt-design-notes.md 14
    ;;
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
                        ;;===>PHASE 0 (CC)=== SCAN the FVT's STALE present users + FIX every stale member
                        ;; → fresh divisor. Atomic: fixing the whole scanned set ⟹ ZERO stale afterward
                        ;; (scan-cut, no re-scan).
                        ;;
                        ;; WHO PAYS FOR THE FIX DEPENDS ON WHO CAUSED IT (owner ruling, 2026-10-23). Injecting is
                        ;; PERMISSIONLESS, so the forced-fix count -- which the fixed user reimburses in IGNIS at
                        ;; HIS next collect -- is recorded ONLY when the FVT's OWN OWNER is the one injecting:
                        ;;
                        ;;   owner injects       → XE_FixUserFvtDebPenalizedIn  (fix + record the 2e)
                        ;;   anyone else injects → XE_FixUserFvtDeb             (fix, record NOTHING)
                        ;;
                        ;; NOT APPLIED to `CCp_FvtFixSlice` / `CCp_InjectFixChunk`, which are EXECUTORLESS BY DESIGN
                        ;; and still always penalize. THE NON-OWNER BRANCH IS HEAVIER ON PURPOSE -- do not
                        ;; "optimise" it: `XE_FixUserFvtDeb` re-derives members/reward-rows internally, and the
                        ;; hoisted-list variant would be a new interface member and the whole AQP cascade.
                        ;; Full note: fvt-design-notes.md 15
                        (let
                            (
                                (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                                (reward-rows:[string] (ref-RPS::UR_FVT-RG|EnabledRewardLanes fvt-id))
                                (iz-owner:bool (= executor (ref-RPS::UR_FVT|OwnerKonto fvt-id)))
                            )
                            ;; DRIP each reward lane once (checkpoint) before the fix loop → users settle at now's index
                            (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                            (let
                                (
                                    ;;BOUND ONCE, and it used to be read twice -- once inside each arm of the
                                    ;;`if` below. Only one arm runs, so it cost one read either way; binding it
                                    ;;is what makes the COUNT available to the event.
                                    (stale:[string] (ref-RPS::URH_FvtStalePresentUsers fvt-id))
                                )
                                (if iz-owner
                                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) stale)
                                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDeb u fvt-id)) stale)
                                )
                                ;;SAY WHAT PHASE 0 DID (added 2026-10-27). Every write in the fix loop goes through
                                ;;RPS|XE>WRITE, which composes SECURE and is NOT @event, so a ~98k gas swing between two
                                ;;injects carrying IDENTICAL events had no signal. EMITTED EVEN WHEN ZERO, deliberately:
                                ;;"phase 0 ran and found nothing" is the answer that settles the question.
                                ;;Full note: fvt-design-notes.md 16
                                (emit-event (FVT|C>UNSTALED "CC_Inject" fvt-id reward-dptf-id (length stale) iz-owner))
                            )
                            (UC_EmptyOc)
                        )
                        ;;===>PHASE 1-3=== inject on the now-FRESH divisor (shared core, also driven by the defpact)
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT-FIX patron fvt-id reward-dptf-id (length users))
            (let
                (
                    ;;hoisted ONCE for the whole slice -- the per-user re-scan is what a 50-user
                    ;;probe measured at ~2M gas (see URH_FvtStalePresentUsers)
                    (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                    (reward-rows:[string] (ref-RPS::UR_FVT-RG|EnabledRewardLanes fvt-id))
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
                        ;;DRIP each reward lane once before the fix loop so every user settles
                        ;;against the now-current index. No-op when no lane carries a stream.
                        (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                        (map
                            (lambda (u:string)
                                (ref-RPS::XE_FixUserFvtDebPenalizedIn
                                    fvt-id reward-dptf-id u members reward-rows))
                            batch)
                        ;;SAY WHAT THE SLICE DID. `batch` is `users` FILTERED to the actually-stale,
                        ;;so this is the refreshed count, not the listed count -- the distinction the
                        ;;acquired FVT|C>INJECT-FIX cannot make, since it carries (length users).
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
                        ;; hoist the FVT-invariant member + reward-row lists ONCE for the whole chunk (no per-user re-scan)
                        (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                        (reward-rows:[string] (ref-RPS::UR_FVT-RG|EnabledRewardLanes fvt-id))
                    )
                    ;; DRIP each reward lane ONCE (checkpoint) before the fix loop so every user settles against the
                    ;; now-current index (no time passes during the batch tx). No-op when no lane carries a stream.
                    (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                    ;; force-refresh this chunk of stale stakers (penalized); fixed users drop out of the stale set
                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) batch)
                    (let
                        (
                            (remaining:integer (- (length stale) (length batch)))
                        )
                        ;;The acquired FVT|C>INJECT-FIX carries `chunk` -- the page size ASKED FOR.
                        ;;This carries what the page actually refreshed.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>INJECT patron fvt-id reward-dptf-id amount)
            ;; enforced-fresh gate: refuse to inject while any present staker is stale (page CCp_InjectFixChunk first).
            ;; The URH_ scan (select) MUST be computed in a let, NOT inside the enforce — Pact evaluates an enforce
            ;; predicate in read-only/sys-only mode, where select is disallowed. Fires before XI_FvtInjectCore's
            ;; custody transfer, so an aborted finalize moves no funds.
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
                        ;; hoist the FVT-invariant member + reward-row lists ONCE for the whole chunk (no per-user re-scan)
                        (members:[string] (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id))
                        (reward-rows:[string] (ref-RPS::UR_FVT-RG|EnabledRewardLanes fvt-id))
                    )
                    ;; DRIP each reward lane ONCE (checkpoint) before the fix loop so every user settles against the
                    ;; now-current index (no time passes during the batch tx). No-op when no lane carries a stream.
                    (map (lambda (d:string) (ref-RPS::XE_ReleaseStream fvt-id d)) reward-rows)
                    ;; force-refresh this chunk of stale stakers (penalized — records the 2e forced-fix count); fixed
                    ;; users read fresh and drop out of the stale set.
                    (map (lambda (u:string) (ref-RPS::XE_FixUserFvtDebPenalizedIn fvt-id reward-dptf-id u members reward-rows)) batch)
                    (let
                        (
                            (remaining:integer (- (length stale) (length batch)))
                        )
                        ;;Emitted on BOTH arms, including the all-fresh one: "the owner ran
                        ;;unstale-all and there was nothing to do" is exactly the state an operator
                        ;;needs confirmed before injecting, and it is the arm whose cheapness would
                        ;;otherwise look like a failure.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>SWEEP-REVOKE patron executor anchor-id)
            (let
                (
                    (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                    (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                    ;;
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                    (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                )
                ;; 1. FREEZE every affected pool (stake + collect blocked) — idempotent per shared pool
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                ;; 2. REVOKE the anchor globally (swept — skips the #9 lock; the recompute below un-stales everyone)
                (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                ;; 3. RECOMPUTE every present holder on every affected member. URH_FvtPresentUsers (ALL present) not
                ;;    the stale subset: right after removal the aggregate is not yet refolded, so no holder reads as
                ;;    deb-stale yet; the per-user recompute no-ops for holders whose aggregate did not change.
                (map
                    (lambda (sid:string)
                        (ref-RPS::XE_FvtSweepRecomputeChunk
                            (ref-SCR::UR_SCR|ScoreFvtLink sid)
                            (if (ref-SCR::UR_SCR|ScoreTriplet sid) (ref-SCR::UR_SCR|ScoreTripletId sid) sid)
                            boost-class-id
                            (ref-RPS::URH_FvtPresentUsers (ref-SCR::UR_SCR|ScoreFvtLink sid))))
                    score-ids)
                ;; 4. UNFREEZE
                (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                ;;THE SINGLE-TX BOOSTER SWEEP. `fixed-count` is the EMPLOYING SCORE count, not a
                ;;holder count, and that is a deliberate limit rather than an oversight: step 3 maps
                ;;XE_FvtSweepRecomputeChunk over the scores and each call recomputes its own
                ;;present set without returning how many it touched, so a holder count is not
                ;;obtainable here without re-reading every present set a second time. The paginated
                ;;sibling CCp_SweepRecomputeChunk DOES report holders, because
                ;;XE_FvtSweepRecomputeWindow returns `n`. Read this event as "the sweep ran across
                ;;N employing scores"; read the chunked one for per-holder counts.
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
                    ;;
                    (boost-class-id:string (ref-ANK::UR_ANK|BoostClassId anchor-id))
                )
                (let
                    (
                        (score-ids:[string] (ref-ANK::UR_BC|ScoreLinks boost-class-id))
                    )
                    ;; 1. FREEZE every affected pool (stake + collect blocked) — idempotent per shared pool
                    (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) true)) score-ids)
                    ;; 2. REVOKE the anchor globally (swept — keeps scores linked; the paged recompute un-stales everyone)
                    (ref-ANK::XE_SweepRevokeAnchor anchor-id)
                    ;; 3. OPEN the cursor at offset 0 over the now-frozen recompute set
                    (let
                        (
                            (total:integer (ref-RPS::URC_FvtSweepTotalPresent score-ids))
                        )
                        (WU_FvtSweepProgress anchor-id total 0 true)
                        ;; THE FACT, NOT THE SENTENCE -- StoicSyntax-Prefixes.md 7.23. The frozen
                        ;; set size exists only because this ran, and `URC_FvtSweepTotalPresent`
                        ;; is a scan over every linked score. Handing the integer back is what
                        ;; lets the Talos narrate without paying for that scan twice.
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
                            ;;1-2] score + RPS unwind and tracker drain, WITHOUT returning the batch
                            (XI_OrtoStakePhases
                                patron pool-id AQP|SC_NAME AQP|SC_NAME executee dpof-id
                                [nonce] [staked] false false executee
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id executee))
                            ;;3-4] dissolve the matured batch; the native counterpart goes to the staker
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
                            ;;1] vacate the OUTGOING beneficiary: settle what they earned, then
                            ;;   take the weight and the tracker row off them. `move-asset` false
                            ;;   and `tracker-owner` is <owner> on BOTH legs -- the position was
                            ;;   never the pool's, so there is nothing for it to return to.
                            (XI_OrtoStakePhases
                                patron pool-id owner owner current-beneficiary dpof-id
                                [nonce] [staked] false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            ;;2] credit the INCOMING beneficiary, at today's remaining term, with
                            ;;   their own checkpoint opened.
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
        @doc "The NFT/SFT counterpart of `CC_ReassignOrtoStakeBeneficiary` -- same two-run, \
            \ asset-pinned mechanism, over `XI_CollectableStakePhases` instead of the orto chain. \
            \ Collectables carry no maturity lock, so this is purely a convenience: redirect \
            \ earnings without an unstake/restake round trip. son=true DPSF, son=false DPNF. \
            \ \
            \ Talos shell → AQP-FVT::CC_ReassignCollectableStakeBeneficiary."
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
                            ;;1] vacate <amount> of the OUTGOING beneficiary's weight: settle what
                            ;;   they earned on it, then move exactly <amount> off their tracker
                            ;;   row and rollup total. `move-asset` false and `owner-id` is <owner>
                            ;;   on BOTH legs -- the position was never the pool's.
                            (XI_TrueFungibleStakePhases
                                patron pool-id owner current-beneficiary dptf-id amount
                                false false current-beneficiary
                                (ref-RPS::URHC_BuildStakeSettleBundle pool-id current-beneficiary))
                            ;;2] credit the INCOMING beneficiary with the same <amount>, their own
                            ;;   checkpoint opened or extended.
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
        @doc "PAGE a paginated re-score sweep: recompute the next `chunk` holders over the GLOBAL flattened present \
            \ set [offset, min(offset+chunk, total)), advancing the cursor. When the window reaches `total` the set \
            \ is exhausted, so this chunk also UNFREEZES every affected pool and closes the cursor (completeness is \
            \ ENFORCED — pools cannot unfreeze until offset reaches total). Idempotent recompute funnels through the \
            \ SAME XI_FvtSweepRecomputeChunk as the single-tx and defpact paths. `chunk` is the UI's simulated slice \
            \ size (bounded by the loose SWEEP-CHUNK-MAX backstop). P|UEV_IMC + FVT|C>SWEEP-DRAIN (active-gated)."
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
                    ;;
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
                        ;; recompute the window [offset, win-hi) over the frozen global flattened present set
                        (let
                            (
                                (n:integer (ref-RPS::XE_FvtSweepRecomputeWindow score-ids boost-class-id offset win-hi))
                            )
                            ;;THE BOOSTER HALF of the un-stale family. A re-score sweep refreshes
                            ;;holders because a BOOST CLASS changed, not because their Elite-DEB
                            ;;drifted -- different cause, same invisibility: the acquired
                            ;;FVT|C>SWEEP-DRAIN carries `chunk`, the window size asked for, while `n`
                            ;;is the holders the window actually recomputed. `subject` is the ANCHOR
                            ;;being retired and `lane` the boost class, since neither a reward token
                            ;;nor an FVT scopes this op.
                            ;;NON-penalized: a sweep is owner-initiated upkeep and bills no 2e.
                            (emit-event (FVT|C>UNSTALED "CCp_SweepRecomputeChunk" anchor-id boost-class-id n false))
                            (if (>= win-hi total)
                                ;; FINAL chunk — recompute set exhausted: unfreeze every affected pool + close the cursor
                                (do
                                    (map (lambda (sid:string) (ref-AQP::XE_SetSweepInProgress (ref-SCR::UR_SCR|ScoreAqpoolLink sid) false)) score-ids)
                                    (WU_FvtSweepProgress anchor-id total total false)
                                    (format "Sweep chunk [{}→{}): recomputed {} holder(s) — set exhausted, anchor {} retired, {} pool(s) unfrozen." [offset win-hi n anchor-id (length score-ids)]))
                                ;; MORE remain — advance the cursor, freeze stays held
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
                        ;; fix ALL the caller's stale members across the listed FVTs (each fresh member no-ops)
                        (let
                            (
                                ;;COUNTED BEFORE THE FIX, because afterwards there is nothing left to
                                ;;count. `(length fvt-ids)` would be the REQUEST -- the same mistake
                                ;;the acquired FVT|C>UNSTALE-MY-SCORES makes by carrying only the
                                ;;caller -- so this asks which of the listed FVTs the caller was
                                ;;genuinely stale in. One read per listed FVT, and this op is
                                ;;documented as "single-tx and bounded (a user's own FVT set is
                                ;;small)", which is what makes that affordable.
                                (stale-in:[string]
                                    (filter (lambda (f:string) (ref-RPS::URC_FvtUserHasStaleMember f patron)) fvt-ids))
                            )
                            (map (lambda (fvt-id:string) (ref-RPS::XE_FixUserFvtDeb patron fvt-id)) fvt-ids)
                            ;;NON-penalized: self-service is the cheap path, only inject-forced fixes
                            ;;bill the 2e. `subject` is the CALLER here, not an FVT -- this op is
                            ;;scoped to a person across their FVTs, not to one entity.
                            (emit-event (FVT|C>UNSTALED "CC_UnstaleMyScores" executor BAR (length stale-in) false))
                            (UC_EmptyOc))
                        ;; GAS — the user pays for their own refresh
                        (URCi_UnstaleMyScores patron [(format "{}" [(length fvt-ids)])])
                    ]
                    []
                )
            )
        )
    )
    )
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;; THE COLLECT CORE, EXTRACTED 2026-10-29 -- so EVICTION runs the same code
    ;; ═══════════════════════════════════════════════════════════════════════════
    ;; <CC_Collect> opens with <CAP_EnforceAccountOwnership executor>, which an OWNER-triggered
    ;; eviction can never pass -- so the phases are split into three pieces both paths share, and
    ;; byte-for-byte identity becomes STRUCTURAL. THE SPLIT POINT IS THE ENFORCE, and it is
    ;; forced rather than chosen: the claimable check must run AFTER the drip and an <XI_> must
    ;; not enforce. PHASE 7 IS A THIRD PIECE because only self-collect charges it -- eviction
    ;; ZEROES the accumulated forced-fix penalty instead of billing it (owner ruling, 2026-10-29).
    ;; Full note: fvt-design-notes.md 17
    (defun URC_CollectPoolId:string (score-entity-type:integer score-entity-id:string)
        @doc "The pool a score-entity's rewards are measured at. A TRIPLET resolves through its \
            \ SILVER leg -- the three legs each own a pool, and silver is the one the collect path has \
            \ always used. Lifted out of <CC_Collect>'s let so the evict path derives it identically."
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
    ;;Protection: Class 2 — SECURE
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
    ;;Protection: Class 2 — SECURE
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (ref-RPSC:module{AcquisitionRewardCostsV5} AQP-RPSC)
                ;;THE DEFERRED REMAINDER, BOUND BEFORE ANY WRITE RUNS -- 0.0 on every solvent
                ;;lane, which is every lane every day.
                ;;
                ;;IT MUST BE READ HERE AND THREADED, NOT RE-DERIVED IN PHASE 2, and that is the
                ;;same trap `payout` is threaded into XE_BookCollectUnclaimed to avoid: PHASE 5
                ;;runs FIRST in this list and decrements available-rewards, so a shortfall
                ;;computed afterwards would measure the user's claim against a pot that has
                ;;already paid them. Worked through: own 100, pot 60 -> PHASE 5 pays the capped
                ;;60 and leaves the pot at 0 -> a re-derived shortfall reads 100 - 0 = 100 and
                ;;credits pending 100 on top of the 60 just paid. The cap would have INVENTED 60.
                (deferred:decimal
                    (ref-RPS::URC_CollectShortfall collector pool-id fvt-id score-entity-type
                        score-entity-id reward-dptf-id))
            )
            (ref-IGNIS::UDC_ConcatenateOutputCumulators
                [
                        ;;===>PHASE 0=== (audit LP redesign / Stage 2b) farm ghost-TVL sync REMOVED — L_i is
                        ;; advanced at inject (split-at-inject); the pre-settle above still flushes parked pending.
                        ;;
                        ;;===>PHASE 1=== coin step 1 · C_Transmit URV|KONTO→account
                        ;; PRE payout via URC_CollectClaimableRewards inside XI (post phase 0, pre reset)
                        ;;PHASE 1 IS THE ONLY LEG <move> GATES. False is the bulked eviction path,
                        ;;which pays every leg at the end in one multi-bulk transfer rather than
                        ;;one transfer each. Everything below still runs, in the same order.
                        (if move
                            (ref-RPS::XE_TransferRewardDptfFromVault patron collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                            (UC_EmptyOc))
                        ;;
                        ;;===>PHASE 5=== coin step 5 · XI_URV|UpdateVaultSupply false
                        ;; ICO slot before phase 2 so URC reads same pre-reset state as UrStoa available-rewards let
                        (let
                            (
                                (payout:decimal
                                    (ref-RPS::URC_CollectClaimableRewards collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
                                )
                                (ar:decimal (ref-RPS::UR_FVT-RG|AvailableRewards fvt-id reward-dptf-id))
                                (new-ar:decimal (- ar payout))
                                ;; #10 Tier-1: decrement the member mini-vault too. Clamp at 0 for the global-sweep
                                ;; case (payout = global available ≥ member available), which zeroes the member vault.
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
                            ;; SECURE: granted by WU_RpsGlobal|AvailableRewards / WU_MemberVault|AvailableRewards (underlying W_).
                            (ref-RPS::XE_RpsGlobal|AvailableRewards fvt-id reward-dptf-id new-ar)
                            (ref-RPS::XE_MemberVault|AvailableRewards fvt-id score-entity-id reward-dptf-id new-ma)
                            ;;
                            ;;===>PHASE 3=== coin step 3 · XI_URV|UpdateUnclaimedCount false
                            ;;STILL BEFORE PHASE 2 and STILL AFTER PHASE 5 (2026-09-14), and both halves are
                            ;;load-bearing: after the pending reset nothing could tell "retiring now" from "retired long
                            ;;ago", and PHASE 5's payout read consults the claimant count to decide whether this caller
                            ;;SWEEPS the lane. MOVED INSIDE PHASE 5's `let` on 2026-11-09 so it is HANDED `payout` -- it
                            ;;must not re-derive it, because PHASE 5 has already decremented available-rewards.
                            ;;Full note: fvt-design-notes.md 18
                            (ref-RPS::XE_BookCollectUnclaimed collector pool-id fvt-id score-entity-type score-entity-id reward-dptf-id payout)
                        )
                        ;;
                        ;;===>PHASE 2=== coin step 2 · XI_URV|ResetPendingRewards
                        (do
                            ;;NOT 0.0 -- THE UNPAID REMAINDER, WHICH IS 0.0 ON EVERY SOLVENT LANE.
                            ;;`URC_CollectClaimableRewards` is capped at what the lane actually
                            ;;holds (UC_CapToPot). Resetting pending to zero after a CAPPED payout
                            ;;would say "paid in full" about a payout that was not, and the
                            ;;difference would disappear from the holder's position -- the cap
                            ;;would protect the pot by robbing the user. This defers instead.
                            ;;
                            ;;`deferred` IS BOUND AT THE TOP, before PHASE 5 moves the pot -- see
                            ;;its binding for the arithmetic that goes wrong if it is re-derived.
                            ;; SECURE: granted by WU_RpsUser|PendingRewards (underlying W_).
                            (ref-RPS::XE_RpsUser|PendingRewards collector fvt-id score-entity-id reward-dptf-id
                                deferred)
                            ;; AND THE DOMINANCE PAIR WITH IT. below-share describes a share OF
                            ;; pending-rewards, so a pending reset that leaves it standing leaves a
                            ;; Raw share for an accrual already paid -- the next settle adds to it
                            ;; and the clamp lets the stale amount through as Raw. No-op on any
                            ;; lane that is not DOMINANCE_SPLIT (both values are already 0/0).
                            (ref-RPS::XE_RpsUser|BelowSettle collector fvt-id score-entity-id reward-dptf-id
                                0.0 (ref-RPS::UR_FVT-RG|Epoch fvt-id reward-dptf-id))
                            (UC_EmptyOc)
                        )
                        ;;
                        ;;===>PHASE 4=== coin step 4 · XI_URV|UpdateUserRPS (farm: L_i; vault/treasury: G)
                        (do
                            ;; SECURE: granted by WU_RpsUser|LastRps (underlying W_).
                            (ref-RPS::XE_RpsUser|LastRps collector fvt-id score-entity-id reward-dptf-id
                                (ref-RPS::URC_FvtTier1IndexRps fvt-id score-entity-id reward-dptf-id)
                            )
                            (UC_EmptyOc)
                        )
                        ;;
                        ;;===>PHASE 6=== (M3 #12 deb-staleness collect-backstop) delegate to the SHARED fix
                        ;; XI_FixUserMemberDeb: iff deb-based & stale, settle the patron's pending at OLD deb across
                        ;; ALL reward streams (the just-collected stream re-settles to 0 — its last-rps is already G;
                        ;; the OTHER streams get settled here, closing the multi-reward-dptf edge), refresh the SCORE
                        ;; deb-score(s) to live (each triplet leg at its OWN pool), and resync the FVT total-deb mirror
                        ;; by the member delta. Runs AFTER phases 1-4 so settle-before-weight-change holds. No-op only
                        ;; when fresh — since 2026-10-08 true triplets are deb-based and DO get fixed here.
                        (ref-RPS::XE_FixUserMemberDeb collector fvt-id score-entity-type score-entity-id)
                    (ref-RPSC::URCi_Collect fvt-id [fvt-id score-entity-id reward-dptf-id])
                ]
                []
            )
        )
    )
    ;;Protection: Class 2 — SECURE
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
    ;;Protection: Class 2 — SECURE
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
        ;;NOT @event (owner ruling, 2026-10-06, StoicSyntax-Prefixes.md Sec2): only the MAIN
        ;;capability of a C_/A_ entrypoint is evented. Full note: fvt-design-notes.md 19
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
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>EVICT-REWARD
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
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>EVICT-REWARD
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
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    ;;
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
        ;;NOT @event (owner ruling, 2026-10-06, StoicSyntax-Prefixes.md Sec2): only the MAIN
        ;;capability of a C_/A_ entrypoint is evented. Full note: fvt-design-notes.md 19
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
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>EVICT-BULK-PAY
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
    (defun URC_EvictLegMustNotBulk:bool
        (fvt-id:string score-entity-type:integer reward-dptf-id:string)
        @doc "Must this leg be paid ON ITS OWN rather than folded into a multi-bulk transfer? \
            \ \
            \ TRUE FOR TWO REWARD KINDS, AND BOTH FOR THE SAME REASON: the payout is not a \
            \ transfer of the lane token, so no receiver list can express it. \
            \ \
            \   MULTIPLET_BASE + TRIPLET -- mints through ATS hops, per-beneficiary amounts. \
            \   DOMINANCE_SPLIT         -- BURNS the lane token and mints TWO splitees, each \
            \     scaled by the collector's OWN elite multiplier M. Two tokens, per-account \
            \     amounts: a bulk transfer of one token cannot be it. \
            \ \
            \ RENAMED FROM `URC_EvictLegIsLadder`, AND THE OLD NAME IS WHY THIS WAS A DEFECT. \
            \ It asked \"is this a ladder leg?\" and was USED as \"may this be bulked?\" -- two \
            \ different questions that happened to agree while MULTIPLET_BASE was the only \
            \ non-transfer payout. When DOMINANCE_SPLIT arrived it answered the question it was \
            \ named for, correctly, and the wrong one silently. `08b_EVCT.pact` then bulked \
            \ every dominance leg and `XE_EvictBulkPay` handed beneficiaries the RAW LANE TOKEN. \
            \ \
            \ MEASURED ON MAINNET 2026-12-06: 74.495309220488 PVESTA in FIVE ordinary user \
            \ wallets -- a state only this path can produce, since every correct path burns the \
            \ lane token. Those holders were also UNDER-credited: M is applied only inside \
            \ `XI_1|DominanceSplitPay`, so they hold payout x 1 where they were owed payout x M \
            \ (177.60 of R/CVESTA at their measured multipliers). `DOM|T|Mint.base-paid` never \
            \ recorded any of it, which is how the supply stopped reconciling. \
            \ \
            \ THE INVARIANT THIS RESTORES: on a DOMINANCE_SPLIT lane no account may EVER receive \
            \ the lane token -- not by collect, not by per-leg evict, not by bulk evict. Pinned \
            \ by `modules/AQP-DOMINANCE-E2E.repl` <<DE2E-BULK>>, which was written to FAIL \
            \ against the old predicate and did: both stakers' lane-token balances rose by \
            \ exactly the injected 10.0 between them. \
            \ \
            \ THE NAME IS NOW THE QUESTION THE CALLER ACTUALLY ASKS, so the next reward kind \
            \ that pays in something other than a plain transfer has to be considered here \
            \ instead of being silently admitted."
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

    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|XE>EVICT-REWARD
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
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                    (pool-id:string (URC_CollectPoolId score-entity-type score-entity-id))
                )
                (let
                    (
                        ;;READ FIRST -- see the doc above. This is the figure PHASE 1 would have
                        ;;transferred, taken at the same instant PHASE 1 would have taken it.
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
    ;;Protection: Class 2 — SECURE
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                (trigger:bool (ref-IGNIS::URC_IsVirtualGasZero))
            )
            ;;===>PHASE 7=== (M3 #12 2e) inject-forced-fix penalty: `count × RATE` NON-discountable IGNIS,
            ;; then zero the count. Non-discount via gross-up (price = count×RATE / patron-discount → after
            ;; the uniform prime-time discount it lands at exactly count×RATE). The reward paid is untouched;
            ;; self-fixing (PHASE 6) is never penalized, so it stays the cheaper path. No-op when count = 0.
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
        @doc "Collect reward DPTF — phases 0 → 5 — see canonical collect map above. UrStoa ≡ C_URV|Collect."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (let
            (
                (ref-DALOS-X:module{OuronetDalosV4} DALOS)
            )
            ;;ATTRIBUTION + AUTHORISATION (canon 2.2, 2026-09-22). FVT|C>COLLECT validates the
            ;;CONTEXT -- pool not sweeping, FVT not vacate-frozen, reward token enabled, score
            ;;entity linked -- and proves NO account. The reward leaves the vault and is credited
            ;;to <executor>, so <executor> is the claimant and must sign for its own claim. The
            ;;patron/executor split is preserved and is the point: a sponsor may pay the gas,
            ;;but only the claimant may trigger the claim. An executor nobody checks would be
            ;;exactly the decorative attribution 4f rates worse than none.
            (ref-DALOS-X::CAP_EnforceAccountOwnership executor)
        )
        (with-capability (FVT|C>COLLECT patron fvt-id score-entity-type score-entity-id reward-dptf-id)
            (let
                (
                    (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                    (pool-id:string (URC_CollectPoolId score-entity-type score-entity-id))
                )
                ;; DRIP the collected lane FIRST (checkpoint) so the farm pre-settle, the payout
                ;; (ref-RPS::URC_CollectClaimableRewards) and the PHASE-4 last-rps advance all reflect streamed rewards
                ;; vested up to `now`. No-op when the lane carries no live stream.
                (XI_CollectDrip fvt-id score-entity-type score-entity-id reward-dptf-id)
                ;;NOTHING TO COLLECT IS A REFUSAL, NOT A NO-OP (owner ruling, 2026-10-28): a CORRECT zero was
                ;;allowed to BILL -- XI_TransferRewardDptfFromVault short-circuits a non-positive payout to an
                ;;empty cumulator, so the transaction succeeded while moving nothing.
                ;;HERE AND NOT IN THE DEFCAP, because <UEV_CollectContext> runs before XE_ReleaseStream and a
                ;;lane carrying a live stream has a claimable that is ZERO BEFORE THE DRIP. Not in the XI_
                ;;that already holds the value either: an <XI_> must not enforce. The cost is one extra URC
                ;;read over rows this transaction has already touched.
                ;;Full note: fvt-design-notes.md 20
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
    ;;
    ;; UrStoa canonical stake/unstake — phased model (00_StoaSandbox/coin.pact).
    ;; PHASE 1 custody (AQP-POOL) → 2 FVT RPS prelude at OLD deb/L_i → 3 anchors (AQP-ANK) →
    ;; 4 SCORE weight mutation → 5 FVT RPS post-SCORE. Flow slots: TF=1.1–1.3,3.1 |
    ;; OF=1.1–1.2 | DPDC=1.1–1.2 + 3.2 or 3.3. Full note: fvt-design-notes.md 21
    ;;
    ;; --- TF stake/unstake recipe (Talos client → CC_TrueFungibleStakeFlow) ---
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>TRUE-FUNGIBLE-STAKE-FLOW pool-id executor executee dptf-id amount direction)
            (let
                (
                    ;;IGNIS, AQP-POOL and AQP-SCORE moved WITH the phase chain into
                    ;;`XI_TrueFungibleStakePhases`; binding them here as well would resolve three
                    ;;module references for nothing, exactly as for `CC_OrtoFungibleStakeFlow` beside it.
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
    ;;Protection: Class 2 — SECURE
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        ;;===>PHASE 1===
                        ;; PHASE 1.1 — Custody transfer · UrStoa ≡ X_UR|Transfer
                        ;; SKIPPED on a reassignment: the asset stays in <owner-id>'s name.
                        (if move-asset
                            (ref-AQP::XE_TrueFungibleTransfer
                                patron pool-id owner-id beneficiary-id dptf-id amount direction)
                            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                        ;; PHASE 1.2 — Per-pool DPTFTracker · UrStoa ≡ N/A
                        (ref-AQP::XE_TrueFungiblePoolTracker
                            pool-id owner-id beneficiary-id dptf-id amount direction)
                        ;; PHASE 1.3 — Cross-pool BenDptfTotal rollup · UrStoa ≡ N/A (TF only)
                        (ref-AQP::XE_TrueFungibleBeneficiaryRollup
                            pool-id owner-id beneficiary-id dptf-id amount direction)
                        ;;
                        ;;===>PHASE 2===
                        ;; PHASE 2 — FVT RPS prelude at OLD deb (2.1→2.2→2.3)
                        (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                        ;;
                        ;;===>PHASE 3===
                        ;; PHASE 3.1 — DPTF anchor refresh · UrStoa ≡ N/A (TF only)
                        (XI_RefreshTrueFungibleStakeAnchors settle-beneficiary dptf-id)
                        ;; PHASE 3.2 — DPSF anchor slot · N/A (DPDC son=true)
                        ;; PHASE 3.3 — DPNF anchor slot · N/A (DPDC son=false)
                        ;;
                        ;;===>PHASE 4===
                        ;; PHASE 4 — SCORE vault + user + nzs
                        (ref-SCR::XE_ApplyTrueFungibleStakeDelta
                            pool-id settle-beneficiary dptf-id amount direction
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                            (ref-AQP::URC_DptfStakeIsNativeLeg dptf-id)
                        )
                        ;; PHASE 4.5 — Sync FVT|T total-deb-score mirror for vault inject denominator
                        (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                        ;; PHASE 4.6 — Re-snapshot farm-triplet Level-1 weights (maintained Σ w-user divisor)
                        (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                        ;; PHASE 4.7 — Presence: stake→add, unstake→recompute (flip false on last withdrawal)
                        (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                        ;;
                        ;;===>PHASE 5===
                        ;; PHASE 5.1 — RPS unclaimed-count · UrStoa ≡ UpdateUnclaimedCount
                        (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                        ;; PHASE 5.2 — RPS checkpoint last-rps · UrStoa ≡ UpdateUserRPS
                        (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                    ]
                    []
                )
        )
    )
    ;;
    ;; --- OF stake/unstake recipe (Talos ×4 → CC_OrtoFungibleStakeFlow) ---
    ;;   No phase 2.2 — ANK anchors are DPTF / DPSF / DPNF only; OF custody does not refresh promile.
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
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
            (P|UEV_IMC)
        (with-capability (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW pool-id executor executor executee dpof-id nonces nonce-amounts direction)
            (let
                (
                    ;;IGNIS, AQP-POOL and AQP-SCORE moved WITH the phase chain into
                    ;;`XI_OrtoStakePhases`; binding them here as well would resolve three module
                    ;;references for nothing. `_conformance.py`'s dead-modref-binding check caught
                    ;;them the moment the extraction landed.
                    ;;
                    ;; M5: executee is authoritative BOTH directions (stake and unstake). The caller supplies
                    ;; the real beneficiary on unstake too, so the exact (owner, beneficiary) tracker row is settled —
                    ;; no self-key derivation (which stranded non-self stakes). Sufficiency is enforced in the cap.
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
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_ReassignOrtoBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dpof-id:string nonce:integer
         current-beneficiary:string new-beneficiary:string
         bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
         bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        @doc "The Orto beneficiary reassignment, with BOTH settle bundles SUPPLIED by the \
            \ caller instead of built here. Identical in every other respect to \
            \ `CC_ReassignOrtoStakeBeneficiary`, which stays and still builds its own. \
            \ \
            \ WHY THE BUNDLES ARE PARAMETERS. The bundle is the ONLY part of this operation \
            \ where a LONG/SHORT choice is left -- one `select` over every reward lane in the \
            \ system covers N farms at ~40,000 gas FLAT, while N point reads cost about 200 \
            \ each, so the scan wins only above ~200 DISTINCT FARMS IN ONE TRANSACTION and the \
            \ index wins below it. Lifting the choice to the caller is what lets ONE \
            \ authorisation path serve both variants: `AQP-FVT::CC_` passes LONG bundles, \
            \ `AQP-STAKE::C_` passes SHORT ones, and the money-handling code below is the \
            \ SAME CODE either way rather than a second copy that can drift. \
            \ \
            \ THE AUTHORISATION STAYS HERE, and that is the reason this is a door rather than a \
            \ move. `FVT|C>REASSIGN-ORTO-BENEFICIARY` is this module|s capability; no other module \
            \ can acquire it. A caller reaches this through `P|UEV_IMC`, so it must hold a \
            \ registered inter-module guard -- it does not get to decide who owns the position."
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
                            ;;1] vacate the OUTGOING beneficiary, settled against the bundle the
                            ;;   caller built for THEM.
                            (XI_OrtoStakePhases
                                patron pool-id owner owner current-beneficiary dpof-id
                                [nonce] [staked] false false current-beneficiary bundle-out)
                            ;;2] credit the INCOMING beneficiary, settled against theirs.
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
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_ReassignTrueFungibleBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string dptf-id:string amount:decimal
         current-beneficiary:string new-beneficiary:string
         bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
         bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        @doc "Beneficiary reassignment with BOTH settle bundles SUPPLIED by the caller \
            \ instead of built here -- see `XE_ReassignOrtoBeneficiaryWithBundles` for the \
            \ full rationale. The authorisation, the capability and the two phase legs are \
            \ unchanged; only where the bundle comes from differs."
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
    ;;Protection: Class 4 — IMC (P|UEV_IMC, which composes SECURE)
    (defun XE_ReassignCollectableBeneficiaryWithBundles:object{IgnisCollectorV4.OutputCumulator}
        (patron:string owner:string pool-id:string collectable-id:string son:bool nonce:integer
         current-beneficiary:string new-beneficiary:string
         bundle-out:object{AcquisitionSchemasV11.FVT|StakeSettleBundle}
         bundle-in:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        @doc "Beneficiary reassignment with BOTH settle bundles SUPPLIED by the caller \
            \ instead of built here -- see `XE_ReassignOrtoBeneficiaryWithBundles` for the \
            \ full rationale. The authorisation, the capability and the two phase legs are \
            \ unchanged; only where the bundle comes from differs."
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
    ;;==========================================================================================
    ;;THE THREE STAKE/UNSTAKE DOORS, 2026-12-21 -- the same shape as the three reassign doors
    ;;above, and for the same reason.
    ;;
    ;;MEASURED FIRST: every one of the ELEVEN stake-family entrypoints -- four stakes, four
    ;;unstakes and three reassigns -- statically reaches EXACTLY ONE heavy reader, and it is the
    ;;same one: `URHC_BuildStakeSettleBundle`. Nothing else in the tree of any of them scans.
    ;;So the whole family becomes `C_`-able by lifting that ONE call to the caller, which is what
    ;;these doors do.
    ;;
    ;;THREE DOORS, EIGHT ENTRYPOINTS. Stake and unstake are the SAME flow with `direction`
    ;;flipped, and the two collectable kinds are the same flow with `son` flipped, so the eight
    ;;Talos wrappers map onto three recipes:
    ;;    CC_TrueFungibleStakeFlow   <- Stake/UnstakeTrueFungible
    ;;    CC_OrtoFungibleStakeFlow   <- Stake/UnstakeOrtoFungible
    ;;    CC_CollectableStakeFlow    <- Stake/Unstake{Semi,Non}FungibleCollectable
    ;;
    ;;ONE BUNDLE, NOT TWO. A reassign settles two beneficiaries and needs a bundle each; a stake
    ;;or unstake settles only `executee`, so these take one. That is the whole difference between
    ;;this block and the one above it.
    ;;
    ;;THE AUTHORISATION IS UNCHANGED AND STAYS HERE. Each door acquires the SAME
    ;;`FVT|C>*-STAKE-FLOW` capability its `CC_` sibling acquires, with the same arguments, and
    ;;reaches it through `P|UEV_IMC` -- so a caller must hold a registered inter-module guard.
    ;;The LONG `CC_` flows are untouched: this is the DUAL doctrine, not a replacement.
    ;;==========================================================================================
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|C>TRUE-FUNGIBLE-STAKE-FLOW
    (defun XE_TrueFungibleStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dptf-id:string
         amount:decimal direction:bool
         settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        @doc "The TrueFungible stake/unstake recipe with its settle bundle SUPPLIED by the \
            \ caller instead of built here. Identical in every other respect to \
            \ `CC_TrueFungibleStakeFlow`, which stays and still builds its own. \
            \ \
            \ `direction` carries both operations: true stakes, false unstakes -- exactly as on \
            \ the `CC_` sibling, so one door serves `AQP-STAKE|C_StakeTrueFungible` and \
            \ `AQP-STAKE|C_UnstakeTrueFungible` both. \
            \ \
            \ WHY THE BUNDLE IS A PARAMETER: it is the only part of this operation where a \
            \ LONG/SHORT choice is left. One `select` over every reward lane in the system \
            \ covers N farms at ~40,000 gas FLAT; N point reads cost about 200 each, so the \
            \ scan wins only above ~200 DISTINCT FARMS IN ONE TRANSACTION and the index wins \
            \ below it. Lifting the choice to the caller is what lets ONE authorisation path \
            \ serve both variants, with the money-handling code below being the SAME CODE \
            \ either way rather than a second copy that can drift."
        (P|UEV_IMC)
        (with-capability
            (FVT|C>TRUE-FUNGIBLE-STAKE-FLOW pool-id executor executee dptf-id amount direction)
            (XI_TrueFungibleStakePhases
                patron pool-id executor executee dptf-id amount
                direction true executee settle-bundle)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|C>ORTO-FUNGIBLE-STAKE-FLOW
    (defun XE_OrtoFungibleStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string dpof-id:string
         nonces:[integer] nonce-amounts:[decimal] direction:bool
         settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        @doc "The OrtoFungible stake/unstake recipe with its settle bundle SUPPLIED by the \
            \ caller -- see `XE_TrueFungibleStakeFlowWithBundle` for why the bundle is a \
            \ parameter and why the authorisation stays here. `direction` carries stake and \
            \ unstake both."
        (P|UEV_IMC)
        (with-capability
            (FVT|C>ORTO-FUNGIBLE-STAKE-FLOW
                pool-id executor executor executee dpof-id nonces nonce-amounts direction)
            (XI_OrtoStakePhases
                patron pool-id executor executor executee dpof-id nonces nonce-amounts
                direction true executee settle-bundle)
        )
    )
    ;;Protection: Class 5 — IMC is the gate; also acquires (validation, not protection):
    ;;Protection:          FVT|C>COLLECTABLE-STAKE-FLOW
    (defun XE_CollectableStakeFlowWithBundle:object{IgnisCollectorV4.OutputCumulator}
        (patron:string executor:string executee:string pool-id:string collectable-id:string
         son:bool nonces:[integer] nonce-amounts:[integer] direction:bool
         settle-bundle:object{AcquisitionSchemasV11.FVT|StakeSettleBundle})
        @doc "The DPDC collectable stake/unstake recipe with its settle bundle SUPPLIED by the \
            \ caller -- see `XE_TrueFungibleStakeFlowWithBundle` for why the bundle is a \
            \ parameter and why the authorisation stays here. \
            \ \
            \ TWO FLAGS, FOUR ENTRYPOINTS: `son=true` is DPSF and `son=false` is DPNF, and \
            \ `direction` is stake versus unstake -- so this one door serves all four of \
            \ `AQP-STAKE|C_{Stake,Unstake}{Semi,Non}FungibleCollectable`."
        (P|UEV_IMC)
        (with-capability
            (FVT|C>COLLECTABLE-STAKE-FLOW
                pool-id executor executee collectable-id son nonces nonce-amounts direction)
            (XI_CollectableStakePhases
                patron pool-id executor executor executee collectable-id son nonces
                nonce-amounts direction true executee settle-bundle)
        )
    )
    ;;Protection: Class 2 — SECURE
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
                (ref-AQP:module{AcquisitionPoolsV6} AQP-POOL)
                (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
            )
                (ref-IGNIS::UDC_ConcatenateOutputCumulators
                    [
                        ;;===>PHASE 1===
                        ;; PHASE 1.1 — Custody transfer · UrStoa ≡ X_UR|Transfer
                        ;; SKIPPED on a custodial release: the batch is owned by the pool and is
                        ;; bound for VST to be dissolved, not for the owner column's account.
                        (if move-asset
                            (ref-AQP::XE_OrtoFungibleTransfer
                                patron pool-id transfer-sender executee dpof-id nonces nonce-amounts direction)
                            (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                        ;; PHASE 1.2 — Per-pool DPOFTracker · UrStoa ≡ N/A
                        (ref-AQP::XE_OrtoFungiblePoolTracker
                            pool-id tracker-owner executee dpof-id nonces nonce-amounts direction)
                        ;; PHASE 1.3 — Beneficiary rollup slot · N/A (OF)
                        ;;
                        ;;===>PHASE 2===
                        ;; PHASE 2 — FVT RPS prelude at OLD deb (2.1→2.2→2.3)
                        (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                        ;;
                        ;;===>PHASE 3===
                        ;; PHASE 3.1 — DPTF anchor slot · N/A (OF)
                        ;; PHASE 3.2 — DPSF anchor slot · N/A (DPDC son=true)
                        ;; PHASE 3.3 — DPNF anchor slot · N/A (DPDC son=false)
                        ;;
                        ;;===>PHASE 4===
                        ;; PHASE 4 — SCORE vault + user + nzs
                        (ref-SCR::XE_ApplyOrtoFungibleStakeDelta
                            pool-id settle-beneficiary dpof-id nonces nonce-amounts direction
                            (ref-AQP::URC_PoolActiveScoreIds pool-id)
                        )
                        ;; PHASE 4.5 — Sync FVT|T total-deb-score mirror for vault inject denominator
                        (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                        ;; PHASE 4.6 — Re-snapshot farm-triplet Level-1 weights (maintained Σ w-user divisor)
                        (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                        ;; PHASE 4.7 — Presence: stake→add, unstake→recompute (flip false on last withdrawal)
                        (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                        ;;
                        ;;===>PHASE 5===
                        ;; PHASE 5.1 — RPS unclaimed-count · UrStoa ≡ UpdateUnclaimedCount
                        (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                        ;; PHASE 5.2 — RPS checkpoint last-rps · UrStoa ≡ UpdateUserRPS
                        (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                    ]
                    []
                )
        )
    )
    ;;
    ;; --- DPDC collectable stake/unstake recipe (Talos ×4 → CC_CollectableStakeFlow; son=true DPSF / false DPNF) ---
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
    ;;Protection: Class 2 — SECURE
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
        @doc "Extracted from `CC_CollectableStakeFlow`, mirroring `XI_OrtoStakePhases` exactly: \
            \ the ordinary flow passes `tracker-owner = transfer-sender = executor`; \
            \ `CC_ReassignCollectableStakeBeneficiary` passes the real owner for both and runs \
            \ this twice with `move-asset` false to migrate a position's earnings in place. \
            \ require SECURE, via the capability each caller already holds."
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
                    ;;===>PHASE 1===
                    ;; PHASE 1.1 — Custody transfer · UrStoa ≡ X_UR|Transfer. SKIPPED when the
                    ;; position does not move (an in-place beneficiary switch).
                    (if move-asset
                        (ref-AQP::XE_CollectableTransfer
                            patron pool-id transfer-sender executee collectable-id son nonces nonce-amounts direction)
                        (ref-IGNIS::UDC_ConstructOutputCumulator 0.0 AQP|SC_NAME false []))
                    ;; PHASE 1.2 — Per-pool DPSF/DPNF tracker · UrStoa ≡ N/A
                    (ref-AQP::XE_CollectablePoolTracker
                        pool-id tracker-owner executee collectable-id son nonces nonce-amounts direction)
                    ;; PHASE 1.3 — BenDpsf* / BenDpnf* cross-pool rollup · UrStoa ≡ N/A
                    (ref-AQP::XE_CollectableBeneficiaryRollup
                        pool-id tracker-owner executee collectable-id son nonces nonce-amounts direction)
                    ;;
                    ;;===>PHASE 2===
                    ;; PHASE 2 — FVT RPS prelude at OLD deb (2.1→2.2→2.3)
                    (ref-RPS::XE_RpsPreScore settle-beneficiary pool-id settle-bundle)
                    ;;
                    ;;===>PHASE 3===
                    ;; PHASE 3.1 — DPTF anchor slot · N/A (TF)
                    ;; PHASE 3.2 — DPSF anchor refresh · AQP-ANK::XE_UpdateSemiFungibleUserAnchorValues (son=true)
                    ;; PHASE 3.3 — DPNF anchor refresh · AQP-ANK::XE_UpdateNonFungibleUserAnchorValues (son=false)
                    (XI_RefreshCollectableStakeAnchors
                        settle-beneficiary collectable-id son nonces nonce-amounts direction)
                    ;;
                    ;;===>PHASE 4===
                    ;; PHASE 4 — SCORE vault + user + nzs
                    (ref-SCR::XE_ApplyCollectableStakeDelta
                        pool-id settle-beneficiary collectable-id son nonces nonce-amounts direction
                        (ref-AQP::URC_PoolActiveScoreIds pool-id)
                    )
                    ;; PHASE 4.5 — Sync FVT|T total-deb-score mirror for vault inject denominator
                    (ref-RPS::XE_SyncFvtTotalDebMirrors (at "pre-member-debs" settle-bundle))
                    ;; PHASE 4.6 — Re-snapshot farm-triplet Level-1 weights (maintained Σ w-user divisor)
                    (ref-RPS::XE_SyncTripletLaneWeights settle-beneficiary (at "settle-plans" settle-bundle))
                    ;; PHASE 4.7 — Presence: stake→add, unstake→recompute (flip false on last withdrawal)
                    (ref-RPS::XE_SyncFvtPresence settle-beneficiary (at "distinct-fvts" settle-bundle) direction)
                    ;;
                    ;;===>PHASE 5===
                    ;; PHASE 5.1 — RPS unclaimed-count · UrStoa ≡ UpdateUnclaimedCount
                    (ref-RPS::XE_BookStakeUnclaimedCounts settle-beneficiary pool-id settle-bundle)
                    ;; PHASE 5.2 — RPS checkpoint last-rps · UrStoa ≡ UpdateUserRPS
                    (ref-RPS::XE_CheckpointStakeRps settle-beneficiary pool-id settle-bundle)
                ]
                []
            )
        )
    )



    ;;<=====================================================================>
    ;;  #75 FACADE — thin delegating wrappers onto the RPS reward engine
    (defun URC_CollectClaimableRewards:decimal (patron:string pool-id:string fvt-id:string score-entity-type:integer score-entity-id:string reward-dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URC_CollectClaimableRewards patron pool-id fvt-id score-entity-type score-entity-id reward-dptf-id)
        
        ))
    (defun URC_PoolEmployedScoresFvtStakeReady:bool (pool-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URC_PoolEmployedScoresFvtStakeReady pool-id)
        
        ))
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
        @doc "HEAVY. Refuses to lift a pool's sweep freeze unless BOTH owners of that freeze are \
            \ finished: no outstanding re-rate or drain work in AQP-POOL, and no open anchor sweep \
            \ covering the pool here. \
            \ \
            \ BOTH SCANS ARE BOUND BEFORE THE `enforce`, which is not a style choice -- Pact \
            \ evaluates an `enforce` CONDITION in read-only mode and refuses a table scan there, \
            \ with \"Operation disallowed in read-only or sys-only mode\"."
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
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|EnabledScoreEntities fvt-id)
        
        ))
    (defun URH_FvtPresentUsers:[string] (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URH_FvtPresentUsers fvt-id)
        
        ))
    (defun URH_FvtStalePresentUsers:[string] (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::URH_FvtStalePresentUsers fvt-id)
        
        ))
    (defun UR_FVT-FFC|Count:integer (fvt-id:string dptf-id:string user-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-FFC|Count fvt-id dptf-id user-id)
        
        ))
    (defun UR_FVT-MV|AvailableRewards:decimal (fvt-id:string score-entity-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-MV|AvailableRewards fvt-id score-entity-id dptf-id)
        
        ))
    (defun UR_FVT-RG|AvailableRewards:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|AvailableRewards fvt-id dptf-id)
        
        ))
    (defun UR_FVT-RG|RewardEnabled:bool (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|RewardEnabled fvt-id dptf-id)
        
        ))
    (defun UR_FVT-RG|MinInjectAmount:decimal (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|MinInjectAmount fvt-id dptf-id)
        
        ))
    (defun UR_FVT-RG|RewardKind:string (fvt-id:string dptf-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-RG|RewardKind fvt-id dptf-id)
        
        ))
    (defun UR_FVT-SEL|ScoreEntityType:integer (fvt-id:string score-entity-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT-SEL|ScoreEntityType fvt-id score-entity-id)
        
        ))
    (defun UR_FVT|FvtClass:integer (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|FvtClass fvt-id)
        
        ))
    (defun UR_FVT|MembershipMode:string (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|MembershipMode fvt-id)
        
        ))
    (defun UR_FVT|Mosaic:bool (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|Mosaic fvt-id)
        
        ))
    (defun UR_FVT|OwnerKonto:string (fvt-id:string)
        @doc "Facade: delegates to the RPS reward engine (post-#75 split)."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (ref-RPS::UR_FVT|OwnerKonto fvt-id)
        
        ))

    ;;{6}  REPL
    ;; [REPL] dry-run helpers (not on the interface)
    ;;
    ;; --- REPL dry-run (GOV|FVT_ADMIN; not on AcquisitionFarmsVaultsTreasuriesV1) ---
    ;; Until C_Issue / C_AddScoreEntity / C_AddRewardLink are implemented.
    (defun REPL_BootstrapVault:string
        (fvt-id:string owner-konto:string score-id:string reward-dptf-id:string)
        @doc "REPL-only: insert class-1 vault + enabled ScoreEntityLink (type 1) + reward-enabled RPS|Global."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (with-capability (GOV|FVT_ADMIN)
                (let
                    (
                        (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    )
                    (with-capability (SECURE)
                        (WI_Fvt fvt-id
                            (UDC_FVT|Schema true true "|" false false fvt-id)
                        )
                        (ref-RPS::XE_FvtRewardAggregate fvt-id
                            (UDC_FVT|RewardAggregate 1 owner-konto true CT_MEMBERSHIP_MODE_BAR CT_SPLIT_MODE_NA 0.0 0.0 0.0 0.0 0 0 1 1 BAR 0 fvt-id)
                        )
                        (ref-RPS::XE_ScoreEntityLink fvt-id score-id
                            (ref-RPS::UDC_FVT|ScoreEntityLink CT_SCORE_ENTITY_SCORE 0 true "|" 0.0 0.0 false 0.0 0.0 STREAM_EPOCH fvt-id score-id)
                        )
                        (ref-RPS::XE_RpsGlobal fvt-id reward-dptf-id
                            (ref-RPS::UDC_FVT|RPS|Global true 0.0 0.0 0 0 0.0 false CT_REWARD_KIND_PLAIN BAR 0 STREAM_EPOCH 0.0 0.0 ref-RPS::CT_DEFAULT_MIN_INJECT 0 BAR BAR fvt-id reward-dptf-id)
                        )
                        (ref-SCR::XE_CreateFvtLink score-id fvt-id)
                    )
                    ;;UNREACHABLE BY A NEGATIVE TEST: a POST-CONDITION self-check, not an input guard -- no
                    ;;argument to this REPL-only helper can trip it. Full note: fvt-design-notes.md 22
                    (enforce (= (ref-SCR::UR_SCR|ScoreFvtLink score-id) fvt-id)
                        "REPL_BootstrapVault: SCR fvt-link not set after XE_CreateFvtLink")
                )
            )
            fvt-id
        )
        
        ))
    (defun REPL_BootstrapLane:string
        (fvt-id:string owner-konto:string reward-dptf-id:string)
        @doc "REPL-only: a class-1 vault AT A GIVEN ID carrying ONE reward-enabled lane, and NO \
            \ member score. \
            \ \
            \ THE SIBLING ABOVE CANNOT SERVE THIS CASE. `REPL_BootstrapVault` ends on \
            \ `XE_CreateFvtLink`, which enforces the score's own fvt-link is still unset -- one \
            \ score belongs to one FVT, forever. A fixture that has already wired every score it \
            \ owns has none left to lend, so standing up a SECOND vault at a different id is \
            \ impossible through that door however many scores exist. \
            \ \
            \ WHAT IT IS FOR. `DSP::UDC_EmissionLegs` targets the five LIVE mainnet vault ids, \
            \ hardcoded, because a vault id embeds the hash of the block it was created in and \
            \ cannot be re-derived afterwards. A sandbox has no such vaults, so without this the \
            \ emission suite could only assert the WIRING and would lose the balance-delta \
            \ assertions -- the ones that prove money actually moved. Those are the assertions \
            \ that would have caught the 2026-12-04 mainnet failure had they been pointed at the \
            \ real ids, so giving them up to fix that same bug would be the wrong trade. \
            \ \
            \ NO SCORE IS NEEDED FOR WHAT IT PROVES: an inject into a member-less lane credits \
            \ the lane and the suite reads `AvailableRewards + ZombieRewards`, which is the same \
            \ sum either way. It asserts money ARRIVED, not who can claim it."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (with-capability (GOV|FVT_ADMIN)
                    (with-capability (SECURE)
                        (WI_Fvt fvt-id
                            (UDC_FVT|Schema true true "|" false false fvt-id)
                        )
                        (ref-RPS::XE_FvtRewardAggregate fvt-id
                            (UDC_FVT|RewardAggregate 1 owner-konto true CT_MEMBERSHIP_MODE_BAR CT_SPLIT_MODE_NA 0.0 0.0 0.0 0.0 0 0 1 1 BAR 0 fvt-id)
                        )
                        (ref-RPS::XE_RpsGlobal fvt-id reward-dptf-id
                            (ref-RPS::UDC_FVT|RPS|Global true 0.0 0.0 0 0 0.0 false CT_REWARD_KIND_PLAIN BAR 0 STREAM_EPOCH 0.0 0.0 ref-RPS::CT_DEFAULT_MIN_INJECT 0 BAR BAR fvt-id reward-dptf-id)
                        )
                    )
                )
                fvt-id
            )
        
        ))
    (defun REPL_BootstrapTreasury:string
        (fvt-id:string owner-konto:string score-id:string reward-dptf-id:string)
        @doc "REPL-only: insert class-2 treasury + enabled ScoreEntityLink (type 1) + reward-enabled RPS|Global."
        (let ((ref-RPS:module{AcquisitionRewardPerShareV18} RPS))
            (let
                (
                    (ref-RPS:module{AcquisitionRewardPerShareV18} RPS)
                )
                (with-capability (GOV|FVT_ADMIN)
                (let
                    (
                        (ref-SCR:module{AcquisitionScoresV17} AQP-SCORE)
                    )
                    (with-capability (SECURE)
                        (WI_Fvt fvt-id
                            (UDC_FVT|Schema true true "|" false false fvt-id)
                        )
                        (ref-RPS::XE_FvtRewardAggregate fvt-id
                            (UDC_FVT|RewardAggregate 2 owner-konto true CT_MEMBERSHIP_MODE_BAR CT_SPLIT_MODE_NA 0.0 0.0 0.0 0.0 0 0 1 1 BAR 0 fvt-id)
                        )
                        (ref-RPS::XE_ScoreEntityLink fvt-id score-id
                            (ref-RPS::UDC_FVT|ScoreEntityLink CT_SCORE_ENTITY_SCORE 0 true "|" 0.0 0.0 false 0.0 0.0 STREAM_EPOCH fvt-id score-id)
                        )
                        (ref-RPS::XE_RpsGlobal fvt-id reward-dptf-id
                            (ref-RPS::UDC_FVT|RPS|Global true 0.0 0.0 0 0 0.0 false CT_REWARD_KIND_PLAIN BAR 0 STREAM_EPOCH 0.0 0.0 ref-RPS::CT_DEFAULT_MIN_INJECT 0 BAR BAR fvt-id reward-dptf-id)
                        )
                        (ref-SCR::XE_CreateFvtLink score-id fvt-id)
                    )
                    ;;UNREACHABLE BY A NEGATIVE TEST: a POST-CONDITION self-check, not an input guard -- no
                    ;;argument to this REPL-only helper can trip it. Full note: fvt-design-notes.md 22
                    (enforce (= (ref-SCR::UR_SCR|ScoreFvtLink score-id) fvt-id)
                        "REPL_BootstrapTreasury: SCR fvt-link not set after XE_CreateFvtLink")
                )
            )
            fvt-id
        )
        
        ))
)

(create-table P|T)
(create-table P|MT)
;;
(create-table FVT|T)                                            ;; Key = <FVT-ID>
(create-table FVT|T|VacateFreeze)                               ;; Key = <FVT-ID>
(create-table FVT|T|SweepProgress)                              ;; Key = <Anchor-ID>