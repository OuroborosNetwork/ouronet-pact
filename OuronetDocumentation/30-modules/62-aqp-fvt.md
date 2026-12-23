# AQP-FVT

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:AQP-FVT -->
**On chain**

| | |
|---|---|
| module hash | `BCz9hXtwOPecOQ-DxZeM_GrANejbZ_QOB2VaoNbCjFw` |
| deployed size | 173,708 characters |
| implements | `OuronetPolicyV2`, `AcquisitionFarmsVaultsTreasuriesV16` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact` |

**Tables it owns** — 5

`FVT|T`, `FVT|T|SweepProgress`, `FVT|T|VacateFreeze`, `P|MT`, `P|T`

**Capabilities** — 48

`FVT|C>ADD-REWARD-LINK`, `FVT|C>ADD-SCORE-ENTITY`, `FVT|C>ADMIT-SCORE-ENTITY`, `FVT|C>CLEAR-FARM-TEMPLATE`, `FVT|C>CLEAR-POOL-SWEEP`, `FVT|C>COLLECT`, `FVT|C>COLLECTABLE-STAKE-FLOW`, `FVT|C>CONTROL-FVT`, `FVT|C>INJECT`, `FVT|C>INJECT-FIX`, `FVT|C>INJECT-STREAM`, `FVT|C>ISSUE-FROM-LATCHED-TEMPLATE`, `FVT|C>ISSUE-FVT`, `FVT|C>ISSUE-MULTIPLET-FAMILY`, `FVT|C>LATCH-FARM-TEMPLATE`, `FVT|C>LATCH-STREAM-ELIGIBLE`, `FVT|C>ORTO-FUNGIBLE-STAKE-FLOW`, `FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY`, `FVT|C>REASSIGN-ORTO-BENEFICIARY`, `FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY`, `FVT|C>RECOMPUTE-MEMBER-COUNTS`, `FVT|C>REGISTER-SCORE-ENTITY`, `FVT|C>REJECT-SCORE-ENTITY`, `FVT|C>RELEASE-SPECIAL-CUSTODIAL`, `FVT|C>ROTATE-OWNERSHIP-FVT`, `FVT|C>SET-COMMON-DENOMINATOR`, `FVT|C>SET-MIN-INJECT-AMOUNT`, `FVT|C>SET-MOSAIC`, `FVT|C>SET-QUALITY-SPLIT`, `FVT|C>SET-SPLIT-MODE`, `FVT|C>SWEEP-DRAIN`, `FVT|C>SWEEP-REVOKE`, `FVT|C>TOGGLE-REWARD-LINK`, `FVT|C>TOGGLE-SCORE-ENTITY-LINK`, `FVT|C>TRUE-FUNGIBLE-STAKE-FLOW`, `FVT|C>UNSTALE-ALL`, `FVT|C>UNSTALE-MY-SCORES`, `FVT|C>UNSTALED`, `FVT|C>WITHDRAW-SCORE-ENTITY`, `FVT|XE>EVICT-BULK-PAY`, `FVT|XE>EVICT-REWARD`, `FVT|XE>SWEEP-BRACKET`, `GOV`, `GOV|FVT_ADMIN`, `P|FVT|CALLER`, `P|FVT|REMOTE-GOV`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 161, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 10 | returns what an operation will charge | `URCi_ClearPoolSweep`, `URCi_Issue`, `URCi_IssueMultipletFamily`, `URCi_IssueStoa`, `URCi_LatchStreamEligible`, `URCi_ReassignCollectableStakeBeneficiary` …+4 |
| `URH_` heavy reads | 3 | a scan -- expensive by construction | `URH_FvtEnabledScoreEntityIdsForFvt`, `URH_FvtPresentUsers`, `URH_FvtStalePresentUsers` |
| `URC_` derived reads | 10 | read and derive; no enforce | `URC_CollectClaimableRewards`, `URC_CollectPoolId`, `URC_EvictLegMustNotBulk`, `URC_FarmTemplateBoostShape`, `URC_FarmTemplateBuildable`, `URC_PoolEmployedScoresFvtStakeReady` …+4 |
| `UEV_` validators | 18 | read and enforce; may abort the transaction | `UEV_AddScoreEntityContext`, `UEV_AddScoreEntityContextFor`, `UEV_AddScoreEntityScoreContext`, `UEV_AddScoreEntityScoreContextFor`, `UEV_AddScoreEntityTripletContext`, `UEV_AddScoreEntityTripletContextFor` …+12 |
| `UC_` pure compute | 2 | arguments only -- no reads, no enforce | `UC_EmptyOc`, `UC_NameFromScoreId` |
| `WI_` writers (insert) | 1 | one write site each | `WI_Fvt` |
| `WU_` writers (update) | 2 | one write site each | `WU_FvtSweepProgress`, `WU_FvtVacateFreeze` |
| `XI_` protected (internal) | 14 | this module only | `XI_AdmitMember`, `XI_CollectDrip`, `XI_CollectForcedFixPenalty`, `XI_CollectPay`, `XI_CollectPayNoMove`, `XI_CollectableStakePhases` …+8 |
| `XE_` protected (external) | 16 | for other modules; opens with the IMC gate | `XE_CollectableStakeFlowWithBundle`, `XE_EvictBulkPay`, `XE_EvictDrip`, `XE_EvictPay`, `XE_EvictPayNoMove`, `XE_OrtoFungibleStakeFlowWithBundle` …+10 |
| `XB_` protected (both) | 1 | internal and external | `XB_FvtInject` |
| `CCp_` client recipe (heavy) | 5 | multi-transaction, reaches a scan | `CCp_InjectFixChunk`, `CCp_ReleaseSpecialCustodial`, `CCp_StakeSpecialCustodial`, `CCp_SweepRecomputeChunk`, `CCp_UnstaleAll` |
| `CC_` client (heavy) | 11 | client entrypoint; reaches a scan | `CC_ClearPoolSweep`, `CC_CollectableStakeFlow`, `CC_Inject`, `CC_InjectFinalize`, `CC_OrtoFungibleStakeFlow`, `CC_ReassignCollectableStakeBeneficiary` …+5 |
| `Cp_` client recipe | 1 | multi-transaction | `Cp_FvtFixSlice` |
| `C_` client | 25 | reached via Talos, never called directly | `C_AddRewardLink`, `C_AddScoreEntity`, `C_AdmitScoreEntity`, `C_ClearFarmTemplate`, `C_Collect`, `C_Control` …+19 |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 33 | carries no StoicSyntax prefix | `CT_AqpScName`, `CT_Bar`, `GOV|Demiurgoi`, `UDC_FVT|RewardAggregate`, `UDC_FVT|Schema`, `UEV_FVT|PoolReleasable` …+27 |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **capabilities** on chain only: `FVT|C>INJECT-FIX`, `FVT|C>LATCH-STREAM-ELIGIBLE`, `FVT|C>UNSTALE-ALL`, `FVT|C>UNSTALE-MY-SCORES`
> - **functions** on chain only: `CC_Inject`, `CC_InjectFinalize`, `CCp_InjectFixChunk`, `CCp_UnstaleAll`, `C_LatchStreamEligible`, `C_UnstaleMyScores`, `Cp_FvtFixSlice`, `UEV_DriftLockedScoreEntity`
> - **functions** in the repository only: `C_Inject`, `REPL_BootstrapLane`, `REPL_BootstrapTreasury`, `REPL_BootstrapVault`

**Capabilities** -- 48

`FVT|C>ADD-REWARD-LINK`, `FVT|C>ADD-SCORE-ENTITY`, `FVT|C>ADMIT-SCORE-ENTITY`, `FVT|C>CLEAR-FARM-TEMPLATE`, `FVT|C>CLEAR-POOL-SWEEP`, `FVT|C>COLLECT`, `FVT|C>COLLECTABLE-STAKE-FLOW`, `FVT|C>CONTROL-FVT`, `FVT|C>INJECT`, `FVT|C>INJECT-FIX`, `FVT|C>INJECT-STREAM`, `FVT|C>ISSUE-FROM-LATCHED-TEMPLATE`, `FVT|C>ISSUE-FVT`, `FVT|C>ISSUE-MULTIPLET-FAMILY`, `FVT|C>LATCH-FARM-TEMPLATE`, `FVT|C>LATCH-STREAM-ELIGIBLE`, `FVT|C>ORTO-FUNGIBLE-STAKE-FLOW`, `FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY`, `FVT|C>REASSIGN-ORTO-BENEFICIARY`, `FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY`, `FVT|C>RECOMPUTE-MEMBER-COUNTS`, `FVT|C>REGISTER-SCORE-ENTITY`, `FVT|C>REJECT-SCORE-ENTITY`, `FVT|C>RELEASE-SPECIAL-CUSTODIAL`, `FVT|C>ROTATE-OWNERSHIP-FVT`, `FVT|C>SET-COMMON-DENOMINATOR`, `FVT|C>SET-MIN-INJECT-AMOUNT`, `FVT|C>SET-MOSAIC`, `FVT|C>SET-QUALITY-SPLIT`, `FVT|C>SET-SPLIT-MODE`, `FVT|C>SWEEP-DRAIN`, `FVT|C>SWEEP-REVOKE`, `FVT|C>TOGGLE-REWARD-LINK`, `FVT|C>TOGGLE-SCORE-ENTITY-LINK`, `FVT|C>TRUE-FUNGIBLE-STAKE-FLOW`, `FVT|C>UNSTALE-ALL`, `FVT|C>UNSTALE-MY-SCORES`, `FVT|C>UNSTALED`, `FVT|C>WITHDRAW-SCORE-ENTITY`, `FVT|XE>EVICT-BULK-PAY`, `FVT|XE>EVICT-REWARD`, `FVT|XE>SWEEP-BRACKET`, `GOV`, `GOV|FVT_ADMIN`, `P|FVT|CALLER`, `P|FVT|REMOTE-GOV`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 161, grouped by what the prefix promises

*Cost readers* (10) — price an operation; the exec path and the preview both call these

`URCi_ClearPoolSweep`, `URCi_Issue`, `URCi_IssueMultipletFamily`, `URCi_IssueStoa`, `URCi_LatchStreamEligible`, `URCi_ReassignCollectableStakeBeneficiary`, `URCi_ReassignOrtoStakeBeneficiary`, `URCi_ReassignTrueFungibleStakeBeneficiary`, `URCi_ReleaseSpecialCustodial`, `URCi_UnstaleMyScores`

*Heavy reads* (4) — scan a table -- OFF the execution path, cost grows with data

`URH_FVT|ActiveSweepCoversPool`, `URH_FvtEnabledScoreEntityIdsForFvt`, `URH_FvtPresentUsers`, `URH_FvtStalePresentUsers`

*Derived reads* (10) — read and compute; no enforce

`URC_CollectClaimableRewards`, `URC_CollectPoolId`, `URC_EvictLegMustNotBulk`, `URC_FarmTemplateBoostShape`, `URC_FarmTemplateBuildable`, `URC_PoolEmployedScoresFvtStakeReady`, `URC_ResolvePoolScoreId`, `URC_ResolveScoreEntitySwpair`, `URC_ScoreClassMatchesFvtClass`, `URC_ScoreEntityRungTemplateFields`

*Point reads* (22) — one row or field by key

`P|UR_IMP`, `UR_FVT-FFC|Count`, `UR_FVT-MV|AvailableRewards`, `UR_FVT-RG|AvailableRewards`, `UR_FVT-RG|MinInjectAmount`, `UR_FVT-RG|RewardEnabled`, `UR_FVT-RG|RewardKind`, `UR_FVT-SEL|ScoreEntityType`, `UR_FVT|CanChangeOwner`, `UR_FVT|CanUpgrade`, `UR_FVT|CommonDenominator`, `UR_FVT|Fvt`, `UR_FVT|FvtClass`, `UR_FVT|FvtId`, `UR_FVT|MembershipMode`, `UR_FVT|Mosaic`, `UR_FVT|OracleOn`, `UR_FVT|OwnerKonto`, `UR_FVT|StreamEligible`, `UR_FVT|SweepActive`, `UR_FVT|SweepProgress`, `UR_FVT|VacateFrozen`

*Validators* (20) — read and enforce; failure aborts

`P|UEV_IMC`, `UEV_AddScoreEntityContext`, `UEV_AddScoreEntityContextFor`, `UEV_AddScoreEntityScoreContext`, `UEV_AddScoreEntityScoreContextFor`, `UEV_AddScoreEntityTripletContext`, `UEV_AddScoreEntityTripletContextFor`, `UEV_CollectContext`, `UEV_DriftLockedScoreEntity`, `UEV_ExecutorIzFvtOwner`, `UEV_FVT|PoolReleasable`, `UEV_FarmMembershipOk`, `UEV_FarmTemplateExemplarUniform`, `UEV_InjectContext`, `UEV_IssueMultipletFamilyContext`, `UEV_RewardLinkShape`, `UEV_SetCommonDenominatorContext`, `UEV_SetMosaicContext`, `UEV_StreamEligibleMemberOk`, `UEV_StreamParams`

*Constructors* (2) — build objects

`UDC_FVT|RewardAggregate`, `UDC_FVT|Schema`

*Pure compute* (2) — arguments only; no reads, no enforce

`UC_EmptyOc`, `UC_NameFromScoreId`

*Heavy recipes* (5) — multi-transaction, reaches a heavy read

`CCp_InjectFixChunk`, `CCp_ReleaseSpecialCustodial`, `CCp_StakeSpecialCustodial`, `CCp_SweepRecomputeChunk`, `CCp_UnstaleAll`

*Recipes* (1) — multi-transaction, no heavy read

`Cp_FvtFixSlice`

*Client entry (heavy)* (11) — reaches a heavy read somewhere in its tree

`CC_ClearPoolSweep`, `CC_CollectableStakeFlow`, `CC_Inject`, `CC_InjectFinalize`, `CC_OrtoFungibleStakeFlow`, `CC_ReassignCollectableStakeBeneficiary`, `CC_ReassignOrtoStakeBeneficiary`, `CC_ReassignTrueFungibleStakeBeneficiary`, `CC_SweepBegin`, `CC_SweepRevokeAnchor`, `CC_TrueFungibleStakeFlow`

*Client entry* (25) — builds the bill; reachable only through Talos

`C_AddRewardLink`, `C_AddScoreEntity`, `C_AdmitScoreEntity`, `C_ClearFarmTemplate`, `C_Collect`, `C_Control`, `C_InjectStream`, `C_Issue`, `C_IssueMultipletFamily`, `C_IssueScoreFromLatchedTemplate`, `C_LatchFarmTemplate`, `C_LatchStreamEligible`, `C_RecomputeMemberCounts`, `C_RegisterScoreEntity`, `C_RejectScoreEntity`, `C_RotateOwnership`, `C_SetCommonDenominator`, `C_SetMinInjectAmount`, `C_SetMosaic`, `C_SetQualitySplit`, `C_SetSplitMode`, `C_ToggleRewardLink`, `C_ToggleScoreEntityLink`, `C_UnstaleMyScores`, `C_WithdrawScoreEntity`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (16) — callable by other modules only

`XE_CollectableStakeFlowWithBundle`, `XE_EvictBulkPay`, `XE_EvictDrip`, `XE_EvictPay`, `XE_EvictPayNoMove`, `XE_OrtoFungibleStakeFlowWithBundle`, `XE_ReassignCollectableBeneficiaryWithBundles`, `XE_ReassignOrtoBeneficiaryWithBundles`, `XE_ReassignTrueFungibleBeneficiaryWithBundles`, `XE_RefreshCollectableStakeAnchors`, `XE_RefreshTrueFungibleStakeAnchors`, `XE_SetFvtOracleOn`, `XE_SetFvtVacateFrozen`, `XE_SweepBegin`, `XE_SweepEnd`, `XE_TrueFungibleStakeFlowWithBundle`

*Internal + external* (1) — callable both ways

`XB_FvtInject`

*Internal writes* (15) — this module only; writes under a capability

`XI_1|CollectPayCore`, `XI_AdmitMember`, `XI_CollectDrip`, `XI_CollectForcedFixPenalty`, `XI_CollectPay`, `XI_CollectPayNoMove`, `XI_CollectableStakePhases`, `XI_Control`, `XI_IssueFvt`, `XI_LatchStreamEligible`, `XI_OrtoStakePhases`, `XI_RefreshCollectableStakeAnchors`, `XI_RefreshTrueFungibleStakeAnchors`, `XI_SetCommonDenominator`, `XI_TrueFungibleStakePhases`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (9) — no known prefix -- worth asking why

`CT_AqpScName`, `CT_Bar`, `WI_Fvt`, `WU2_Fvt|Control`, `WU_FvtSweepProgress`, `WU_FvtVacateFreeze`, `WU_Fvt|CommonDenominator`, `WU_Fvt|OracleOn`, `WU_Fvt|StreamEligible`
<!-- @end:module-page:AQP-FVT -->

## Traps

_To be written._
