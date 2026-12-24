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
| module hash | `PMMAqQ79JnqeWSOce4ANALlTonrfNDU3FtVBkZMwTYI` |
| deployed size | 154,734 characters |
| implements | `OuronetPolicyV2`, `AcquisitionFarmsVaultsTreasuriesV17` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact` |

**Tables it owns** — 5

`FVT|T`, `FVT|T|SweepProgress`, `FVT|T|VacateFreeze`, `P|MT`, `P|T`

**Capabilities** — 44

`FVT|C>ADD-REWARD-LINK`, `FVT|C>ADD-SCORE-ENTITY`, `FVT|C>ADMIT-SCORE-ENTITY`, `FVT|C>CLEAR-FARM-TEMPLATE`, `FVT|C>CLEAR-POOL-SWEEP`, `FVT|C>COLLECT`, `FVT|C>COLLECTABLE-STAKE-FLOW`, `FVT|C>CONTROL-FVT`, `FVT|C>INJECT`, `FVT|C>INJECT-STREAM`, `FVT|C>ISSUE-FROM-LATCHED-TEMPLATE`, `FVT|C>ISSUE-FVT`, `FVT|C>ISSUE-MULTIPLET-FAMILY`, `FVT|C>LATCH-FARM-TEMPLATE`, `FVT|C>ORTO-FUNGIBLE-STAKE-FLOW`, `FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY`, `FVT|C>REASSIGN-ORTO-BENEFICIARY`, `FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY`, `FVT|C>RECOMPUTE-MEMBER-COUNTS`, `FVT|C>REGISTER-SCORE-ENTITY`, `FVT|C>REJECT-SCORE-ENTITY`, `FVT|C>RELEASE-SPECIAL-CUSTODIAL`, `FVT|C>ROTATE-OWNERSHIP-FVT`, `FVT|C>SET-COMMON-DENOMINATOR`, `FVT|C>SET-MIN-INJECT-AMOUNT`, `FVT|C>SET-MOSAIC`, `FVT|C>SET-QUALITY-SPLIT`, `FVT|C>SET-SPLIT-MODE`, `FVT|C>SWEEP-DRAIN`, `FVT|C>SWEEP-REVOKE`, `FVT|C>TOGGLE-REWARD-LINK`, `FVT|C>TOGGLE-SCORE-ENTITY-LINK`, `FVT|C>TRUE-FUNGIBLE-STAKE-FLOW`, `FVT|C>UNSTALED`, `FVT|C>WITHDRAW-SCORE-ENTITY`, `FVT|XE>EVICT-BULK-PAY`, `FVT|XE>EVICT-REWARD`, `FVT|XE>SWEEP-BRACKET`, `GOV`, `GOV|FVT_ADMIN`, `P|FVT|CALLER`, `P|FVT|REMOTE-GOV`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 146, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 8 | returns what an operation will charge | `URCi_ClearPoolSweep`, `URCi_Issue`, `URCi_IssueMultipletFamily`, `URCi_IssueStoa`, `URCi_ReassignCollectableStakeBeneficiary`, `URCi_ReassignOrtoStakeBeneficiary` …+2 |
| `URH_` heavy reads | 3 | a scan -- expensive by construction | `URH_FvtEnabledScoreEntityIdsForFvt`, `URH_FvtPresentUsers`, `URH_FvtStalePresentUsers` |
| `URC_` derived reads | 10 | read and derive; no enforce | `URC_CollectClaimableRewards`, `URC_CollectPoolId`, `URC_EvictLegMustNotBulk`, `URC_FarmTemplateBoostShape`, `URC_FarmTemplateBuildable`, `URC_PoolEmployedScoresFvtStakeReady` …+4 |
| `UEV_` validators | 16 | read and enforce; may abort the transaction | `UEV_AddScoreEntityContext`, `UEV_AddScoreEntityContextFor`, `UEV_AddScoreEntityScoreContext`, `UEV_AddScoreEntityScoreContextFor`, `UEV_AddScoreEntityTripletContext`, `UEV_AddScoreEntityTripletContextFor` …+10 |
| `UC_` pure compute | 2 | arguments only -- no reads, no enforce | `UC_EmptyOc`, `UC_NameFromScoreId` |
| `WI_` writers (insert) | 1 | one write site each | `WI_Fvt` |
| `WU_` writers (update) | 2 | one write site each | `WU_FvtSweepProgress`, `WU_FvtVacateFreeze` |
| `XI_` protected (internal) | 12 | this module only | `XI_AdmitMember`, `XI_CollectDrip`, `XI_CollectPay`, `XI_CollectPayNoMove`, `XI_CollectableStakePhases`, `XI_Control` …+6 |
| `XE_` protected (external) | 16 | for other modules; opens with the IMC gate | `XE_CollectableStakeFlowWithBundle`, `XE_EvictBulkPay`, `XE_EvictDrip`, `XE_EvictPay`, `XE_EvictPayNoMove`, `XE_OrtoFungibleStakeFlowWithBundle` …+10 |
| `CCp_` client recipe (heavy) | 3 | multi-transaction, reaches a scan | `CCp_ReleaseSpecialCustodial`, `CCp_StakeSpecialCustodial`, `CCp_SweepRecomputeChunk` |
| `CC_` client (heavy) | 9 | client entrypoint; reaches a scan | `CC_ClearPoolSweep`, `CC_CollectableStakeFlow`, `CC_OrtoFungibleStakeFlow`, `CC_ReassignCollectableStakeBeneficiary`, `CC_ReassignOrtoStakeBeneficiary`, `CC_ReassignTrueFungibleStakeBeneficiary` …+3 |
| `C_` client | 24 | reached via Talos, never called directly | `C_AddRewardLink`, `C_AddScoreEntity`, `C_AdmitScoreEntity`, `C_ClearFarmTemplate`, `C_Collect`, `C_Control` …+18 |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 31 | carries no StoicSyntax prefix | `CT_AqpScName`, `CT_Bar`, `GOV|Demiurgoi`, `UDC_FVT|RewardAggregate`, `UDC_FVT|Schema`, `UEV_FVT|PoolReleasable` …+25 |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **functions** in the repository only: `REPL_BootstrapLane`, `REPL_BootstrapTreasury`, `REPL_BootstrapVault`

**Capabilities** -- 44

`FVT|C>ADD-REWARD-LINK`, `FVT|C>ADD-SCORE-ENTITY`, `FVT|C>ADMIT-SCORE-ENTITY`, `FVT|C>CLEAR-FARM-TEMPLATE`, `FVT|C>CLEAR-POOL-SWEEP`, `FVT|C>COLLECT`, `FVT|C>COLLECTABLE-STAKE-FLOW`, `FVT|C>CONTROL-FVT`, `FVT|C>INJECT`, `FVT|C>INJECT-STREAM`, `FVT|C>ISSUE-FROM-LATCHED-TEMPLATE`, `FVT|C>ISSUE-FVT`, `FVT|C>ISSUE-MULTIPLET-FAMILY`, `FVT|C>LATCH-FARM-TEMPLATE`, `FVT|C>ORTO-FUNGIBLE-STAKE-FLOW`, `FVT|C>REASSIGN-COLLECTABLE-BENEFICIARY`, `FVT|C>REASSIGN-ORTO-BENEFICIARY`, `FVT|C>REASSIGN-TRUE-FUNGIBLE-BENEFICIARY`, `FVT|C>RECOMPUTE-MEMBER-COUNTS`, `FVT|C>REGISTER-SCORE-ENTITY`, `FVT|C>REJECT-SCORE-ENTITY`, `FVT|C>RELEASE-SPECIAL-CUSTODIAL`, `FVT|C>ROTATE-OWNERSHIP-FVT`, `FVT|C>SET-COMMON-DENOMINATOR`, `FVT|C>SET-MIN-INJECT-AMOUNT`, `FVT|C>SET-MOSAIC`, `FVT|C>SET-QUALITY-SPLIT`, `FVT|C>SET-SPLIT-MODE`, `FVT|C>SWEEP-DRAIN`, `FVT|C>SWEEP-REVOKE`, `FVT|C>TOGGLE-REWARD-LINK`, `FVT|C>TOGGLE-SCORE-ENTITY-LINK`, `FVT|C>TRUE-FUNGIBLE-STAKE-FLOW`, `FVT|C>UNSTALED`, `FVT|C>WITHDRAW-SCORE-ENTITY`, `FVT|XE>EVICT-BULK-PAY`, `FVT|XE>EVICT-REWARD`, `FVT|XE>SWEEP-BRACKET`, `GOV`, `GOV|FVT_ADMIN`, `P|FVT|CALLER`, `P|FVT|REMOTE-GOV`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 146, grouped by what the prefix promises

*Cost readers* (8) — price an operation; the exec path and the preview both call these

`URCi_ClearPoolSweep`, `URCi_Issue`, `URCi_IssueMultipletFamily`, `URCi_IssueStoa`, `URCi_ReassignCollectableStakeBeneficiary`, `URCi_ReassignOrtoStakeBeneficiary`, `URCi_ReassignTrueFungibleStakeBeneficiary`, `URCi_ReleaseSpecialCustodial`

*Heavy reads* (4) — scan a table -- OFF the execution path, cost grows with data

`URH_FVT|ActiveSweepCoversPool`, `URH_FvtEnabledScoreEntityIdsForFvt`, `URH_FvtPresentUsers`, `URH_FvtStalePresentUsers`

*Derived reads* (10) — read and compute; no enforce

`URC_CollectClaimableRewards`, `URC_CollectPoolId`, `URC_EvictLegMustNotBulk`, `URC_FarmTemplateBoostShape`, `URC_FarmTemplateBuildable`, `URC_PoolEmployedScoresFvtStakeReady`, `URC_ResolvePoolScoreId`, `URC_ResolveScoreEntitySwpair`, `URC_ScoreClassMatchesFvtClass`, `URC_ScoreEntityRungTemplateFields`

*Point reads* (21) — one row or field by key

`P|UR_IMP`, `UR_FVT-FFC|Count`, `UR_FVT-MV|AvailableRewards`, `UR_FVT-RG|AvailableRewards`, `UR_FVT-RG|MinInjectAmount`, `UR_FVT-RG|RewardEnabled`, `UR_FVT-RG|RewardKind`, `UR_FVT-SEL|ScoreEntityType`, `UR_FVT|CanChangeOwner`, `UR_FVT|CanUpgrade`, `UR_FVT|CommonDenominator`, `UR_FVT|Fvt`, `UR_FVT|FvtClass`, `UR_FVT|FvtId`, `UR_FVT|MembershipMode`, `UR_FVT|Mosaic`, `UR_FVT|OracleOn`, `UR_FVT|OwnerKonto`, `UR_FVT|SweepActive`, `UR_FVT|SweepProgress`, `UR_FVT|VacateFrozen`

*Validators* (18) — read and enforce; failure aborts

`P|UEV_IMC`, `UEV_AddScoreEntityContext`, `UEV_AddScoreEntityContextFor`, `UEV_AddScoreEntityScoreContext`, `UEV_AddScoreEntityScoreContextFor`, `UEV_AddScoreEntityTripletContext`, `UEV_AddScoreEntityTripletContextFor`, `UEV_CollectContext`, `UEV_ExecutorIzFvtOwner`, `UEV_FVT|PoolReleasable`, `UEV_FarmMembershipOk`, `UEV_FarmTemplateExemplarUniform`, `UEV_InjectContext`, `UEV_IssueMultipletFamilyContext`, `UEV_RewardLinkShape`, `UEV_SetCommonDenominatorContext`, `UEV_SetMosaicContext`, `UEV_StreamParams`

*Constructors* (2) — build objects

`UDC_FVT|RewardAggregate`, `UDC_FVT|Schema`

*Pure compute* (2) — arguments only; no reads, no enforce

`UC_EmptyOc`, `UC_NameFromScoreId`

*Heavy recipes* (3) — multi-transaction, reaches a heavy read

`CCp_ReleaseSpecialCustodial`, `CCp_StakeSpecialCustodial`, `CCp_SweepRecomputeChunk`

*Client entry (heavy)* (9) — reaches a heavy read somewhere in its tree

`CC_ClearPoolSweep`, `CC_CollectableStakeFlow`, `CC_OrtoFungibleStakeFlow`, `CC_ReassignCollectableStakeBeneficiary`, `CC_ReassignOrtoStakeBeneficiary`, `CC_ReassignTrueFungibleStakeBeneficiary`, `CC_SweepBegin`, `CC_SweepRevokeAnchor`, `CC_TrueFungibleStakeFlow`

*Client entry* (24) — builds the bill; reachable only through Talos

`C_AddRewardLink`, `C_AddScoreEntity`, `C_AdmitScoreEntity`, `C_ClearFarmTemplate`, `C_Collect`, `C_Control`, `C_Inject`, `C_InjectStream`, `C_Issue`, `C_IssueMultipletFamily`, `C_IssueScoreFromLatchedTemplate`, `C_LatchFarmTemplate`, `C_RecomputeMemberCounts`, `C_RegisterScoreEntity`, `C_RejectScoreEntity`, `C_RotateOwnership`, `C_SetCommonDenominator`, `C_SetMinInjectAmount`, `C_SetMosaic`, `C_SetQualitySplit`, `C_SetSplitMode`, `C_ToggleRewardLink`, `C_ToggleScoreEntityLink`, `C_WithdrawScoreEntity`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (16) — callable by other modules only

`XE_CollectableStakeFlowWithBundle`, `XE_EvictBulkPay`, `XE_EvictDrip`, `XE_EvictPay`, `XE_EvictPayNoMove`, `XE_OrtoFungibleStakeFlowWithBundle`, `XE_ReassignCollectableBeneficiaryWithBundles`, `XE_ReassignOrtoBeneficiaryWithBundles`, `XE_ReassignTrueFungibleBeneficiaryWithBundles`, `XE_RefreshCollectableStakeAnchors`, `XE_RefreshTrueFungibleStakeAnchors`, `XE_SetFvtOracleOn`, `XE_SetFvtVacateFrozen`, `XE_SweepBegin`, `XE_SweepEnd`, `XE_TrueFungibleStakeFlowWithBundle`

*Internal writes* (13) — this module only; writes under a capability

`XI_1|CollectPayCore`, `XI_AdmitMember`, `XI_CollectDrip`, `XI_CollectPay`, `XI_CollectPayNoMove`, `XI_CollectableStakePhases`, `XI_Control`, `XI_IssueFvt`, `XI_OrtoStakePhases`, `XI_RefreshCollectableStakeAnchors`, `XI_RefreshTrueFungibleStakeAnchors`, `XI_SetCommonDenominator`, `XI_TrueFungibleStakePhases`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (8) — no known prefix -- worth asking why

`CT_AqpScName`, `CT_Bar`, `WI_Fvt`, `WU2_Fvt|Control`, `WU_FvtSweepProgress`, `WU_FvtVacateFreeze`, `WU_Fvt|CommonDenominator`, `WU_Fvt|OracleOn`
<!-- @end:module-page:AQP-FVT -->

## Traps

_To be written._
