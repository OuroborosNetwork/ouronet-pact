# RPS

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:RPS -->
**On chain**

| | |
|---|---|
| module hash | `TA7kQjCWMAivfOG5zesbX4VEV2fjD4RPOfGCj0dqaXs` |
| deployed size | 230,920 characters |
| implements | `OuronetPolicyV2`, `AcquisitionRewardPerShareV18` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact` |

**Tables it owns** — 22

`FVT|T|AgencyFee`, `FVT|T|DsaOracleConfig`, `FVT|T|FarmTemplate`, `FVT|T|ForcedFixCount`, `FVT|T|MemberCounts`, `FVT|T|MemberUserWeight`, `FVT|T|MemberVault`, `FVT|T|MultipletFamily`, `FVT|T|PendingMember`, `FVT|T|QualitySplit`, `FVT|T|RPS|Global`, `FVT|T|RPS|Lanes`, `FVT|T|RPS|LegWeight`, `FVT|T|RPS|Member`, `FVT|T|RPS|Stream`, `FVT|T|RPS|User`, `FVT|T|RewardAggregate`, `FVT|T|ScoreEntities`, `FVT|T|ScoreEntityLink`, `FVT|T|UserPresence`, `P|MT`, `P|T`

**Schemas** — 1

`FVT|RPS|LegWeight`

**Capabilities** — 12

`FVT|XE>ADMIT-DELEGATION`, `FVT|XE>DISPOSE-ROYALTY`, `FVT|XE>SWEEP-FIX`, `GOV`, `GOV|REPAIR-LANE-POT`, `GOV|RPS_ADMIN`, `P|RPS|CALLER`, `P|RPS|REMOTE-GOV`, `P|SECURE-CALLER`, `RPS|FEE>UNSTALED`, `RPS|XE>WRITE`, `SECURE`

**Functions** — 400, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 1 | returns what an operation will charge | `URCi_Inject` |
| `URHC_` heavy derived reads | 3 | a scan, then derivation | `URHC_BuildInjectScorePlans`, `URHC_BuildStakeSettleBundle`, `URHC_LaneCountersCoherent` |
| `URH_` heavy reads | 4 | a scan -- expensive by construction | `URH_FvtEnabledScoreEntityIdsForFvt`, `URH_FvtPendingIdsForFvt`, `URH_FvtPresentUsers`, `URH_FvtStalePresentUsers` |
| `URC_` derived reads | 66 | read and derive; no enforce | `URC_BelowShareOfPayout`, `URC_BookStakeUnclaimedIgnis`, `URC_BuildPreScoreNzFlags`, `URC_BuildStakeSettleBundleShort`, `URC_CheckpointStakeRpsIgnis`, `URC_CollectClaimableRewards` …+60 |
| `UEV_` validators | 5 | read and enforce; may abort the transaction | `UEV_AddRewardLinkContext`, `UEV_QualitySplitContext`, `UEV_TrueFungibleStakeBeneficiaryAccount`, `UEV_TrueFungibleStakeNotReserved`, `UEV_TrueFungibleStakeOwnerAccount` |
| `UCk_` pure compute (key) | 10 | builds a composite table key | `UCk_FarmPending`, `UCk_ForcedFixCount`, `UCk_MemberUserWeight`, `UCk_MultipletFamily`, `UCk_RpsGlobal`, `UCk_RpsMember` …+4 |
| `UC_` pure compute | 8 | arguments only -- no reads, no enforce | `UC_AgencyEliteIndex`, `UC_AgencyFeeLegalValue`, `UC_CapToPot`, `UC_ComputeInjectGainedRps`, `UC_EmptyOc`, `UC_GasPrice` …+2 |
| `UR_` readers | 2 | table reads; no enforce, no writes | `UR_ExternalOracle`, `UR_OracleValidity` |
| `WI_` writers (insert) | 7 | one write site each | `WI_FvtRewardAggregate`, `WI_MultipletFamily`, `WI_QualitySplit`, `WI_RpsGlobal`, `WI_RpsMember`, `WI_RpsUser` …+1 |
| `WU_` writers (update) | 4 | one write site each | `WU_AgencyFee`, `WU_FarmTemplate`, `WU_MemberCounts`, `WU_PendingMember` |
| `WW_` writers (upsert) | 6 | one write site each | `WW_FvtScoreEntities`, `WW_MemberUserWeight`, `WW_RpsLanes`, `WW_RpsMember`, `WW_RpsStream`, `WW_UserPresence` |
| `XI_` protected (internal) | 43 | this module only | `XI_AddRewardLink`, `XI_AddScoreEntity`, `XI_BookCollectUnclaimed`, `XI_BookStakeUnclaimedCounts`, `XI_BumpMemberCounts`, `XI_CheckpointStakeRps` …+37 |
| `XE_` protected (external) | 48 | for other modules; opens with the IMC gate | `XE_AddRewardLink`, `XE_AddScoreEntity`, `XE_AdmitDelegationMember`, `XE_BankScorePendingRewards`, `XE_BookCollectUnclaimed`, `XE_BookStakeUnclaimedCounts` …+42 |
| `A_` admin | 1 | admin-key mutations | `A_RepairLanePot` |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 183 | carries no StoicSyntax prefix | `CT_AqpScName`, `CT_Bar`, `GOV|Demiurgoi`, `UDC_FVT|MultipletFamily`, `UDC_FVT|RPS|Global`, `UDC_FVT|RPS|Member` …+177 |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **functions** on chain only: `WU_FvtForcedFixCount|Add`, `WU_FvtForcedFixCount|Zero`, `XE_FixUserFvtDeb`, `XE_FixUserFvtDebIn`, `XE_FixUserFvtDebPenalizedIn`, `XE_FixUserMemberDeb`, `XE_FvtFixUserChunk`, `XE_FvtForcedFixCount|Zero`
> - **functions** in the repository only: `XE_ResettleUserBoostClass`, `XE_ResettleUserDebAllocation`, `XE_ResettleUserEntity`, `XI_ResettleUserBoostClass`, `XI_ResettleUserDebAllocation`, `XI_ResettleUserEntity`, `XI_ResettleUserMemberIn`

**Capabilities** -- 12

`FVT|XE>ADMIT-DELEGATION`, `FVT|XE>DISPOSE-ROYALTY`, `FVT|XE>SWEEP-FIX`, `GOV`, `GOV|REPAIR-LANE-POT`, `GOV|RPS_ADMIN`, `P|RPS|CALLER`, `P|RPS|REMOTE-GOV`, `P|SECURE-CALLER`, `RPS|FEE>UNSTALED`, `RPS|XE>WRITE`, `SECURE`

**Functions** -- 400, grouped by what the prefix promises

*Cost readers* (1) — price an operation; the exec path and the preview both call these

`URCi_Inject`

*Heavy derived reads* (3) — scan and derive -- OFF the execution path

`URHC_BuildInjectScorePlans`, `URHC_BuildStakeSettleBundle`, `URHC_LaneCountersCoherent`

*Heavy reads* (6) — scan a table -- OFF the execution path, cost grows with data

`URH_FVT-RG|EnabledRewardRows`, `URH_FVT|SettleFvtRewardBundle`, `URH_FvtEnabledScoreEntityIdsForFvt`, `URH_FvtPendingIdsForFvt`, `URH_FvtPresentUsers`, `URH_FvtStalePresentUsers`

*Derived reads* (67) — read and compute; no enforce

`URC_BelowShareOfPayout`, `URC_BookStakeUnclaimedIgnis`, `URC_BuildPreScoreNzFlags`, `URC_BuildStakeSettleBundleShort`, `URC_CheckpointStakeRpsIgnis`, `URC_CollectClaimableRewards`, `URC_CollectShortfall`, `URC_ComputeTripletLanes`, `URC_DelegationQuintessence`, `URC_FVT|SettleFvtRewardBundleShort`, `URC_FarmInjectDenominatorFresh`, `URC_FarmTemplateFields`, `URC_FvtEnabledMemberCount`, `URC_FvtExists`, `URC_FvtHasEnabledRewardToken`, `URC_FvtHasScoreEntityLinks`, `URC_FvtIzLatched`, `URC_FvtMemberCountsCoherent`, `URC_FvtMemberDebNeedsFix`, `URC_FvtPendingExists`, `URC_FvtResolveClass`, `URC_FvtRewardDptfIdsFromBundle`, `URC_FvtRpsGlobalRowExists`, `URC_FvtRpsMemberRowExists`, `URC_FvtRpsUserRowExists`, `URC_FvtScoreEntityLinkRowExists`, `URC_FvtSweepTotalPresent`, `URC_FvtTier1IndexRps`, `URC_FvtUserHasStaleMember`, `URC_FvtUserHasStaleMemberIn`, `URC_FvtUserStaleMemberCountIn`, `URC_FvtUserStillPresent`, `URC_InjectDenominator`, `URC_InjectDenominatorFresh`, `URC_LiveClaimable`, `URC_MaxStreamLanes`, `URC_MemberEffectiveCapture`, `URC_MemberEffectiveCaptureUnits`, `URC_MemberFarmWeight`, `URC_MemberLevel2Weight`, `URC_MemberStakedStoaValue`, `URC_MultipletFamilyExists`, `URC_PoolEmployedScoresFvtStakeReady`, `URC_PreScoreWasNonZeroForScore`, `URC_ProjectedIndexAdvance`, `URC_ReleasableToNow`, `URC_ResolveEmployedScoreEntity`, `URC_ResolveScoreEntityGhostWeight`, `URC_ScoreEntityMemberDebWeight`, `URC_ScoreEntityMemberTier2Divisor`, `URC_ScoreEntityMemberWeight`, `URC_ScoreEntityTemplateFields`, `URC_ScoreEntityUserWeight`, `URC_ScoreFvtStakeReady`, `URC_SettleDistinctFvtLinks`, `URC_SettleEligibleEmployedScores`, `URC_SettlePlanEmployedScoreIds`, `URC_SettleScorePlanRows`, `URC_SettleStakePendingIgnis`, `URC_StakeAnyPendingOnFvtRewardLine`, `URC_StakeScoreDeltaSum`, `URC_TripletUserDebSum`, `URC_TripletUserLaneWeightLive`, `URC_UserDominanceFigure`, `URC_UserOwnClaimable`, `URC_UserScoreTripleIsNonZero`, `URC_UserTier1AvailableRewards`

*Point reads* (99) — one row or field by key

`P|UR_IMP`, `UR_ExternalOracle`, `UR_FVT-AF|FeePerMille`, `UR_FVT-AF|Operator`, `UR_FVT-FFC|Count`, `UR_FVT-MC|Counts`, `UR_FVT-MF|Active`, `UR_FVT-MF|Ats01Id`, `UR_FVT-MF|Ats12Id`, `UR_FVT-MF|MultipletFamily`, `UR_FVT-MF|MultipletFamilyId`, `UR_FVT-MF|Rank`, `UR_FVT-MF|Token0Id`, `UR_FVT-MF|Token1Id`, `UR_FVT-MF|Token2Id`, `UR_FVT-MUW|ContribWeight`, `UR_FVT-MV|AvailableRewards`, `UR_FVT-MV|DormantClaimCount`, `UR_FVT-MV|UnclaimedCount`, `UR_FVT-PND|Pending`, `UR_FVT-PND|Registrant`, `UR_FVT-QS|BronzeSplit`, `UR_FVT-QS|GoldSplit`, `UR_FVT-QS|Mode`, `UR_FVT-QS|SilverSplit`, `UR_FVT-RG|AboveDptfId`, `UR_FVT-RG|AvailableRewards`, `UR_FVT-RG|BelowDptfId`, `UR_FVT-RG|CurrentRps`, `UR_FVT-RG|DormantClaimCount`, `UR_FVT-RG|DptfId`, `UR_FVT-RG|EnabledRewardLanes`, `UR_FVT-RG|Epoch`, `UR_FVT-RG|FvtId`, `UR_FVT-RG|MinInjectAmount`, `UR_FVT-RG|MultipletFamilyId`, `UR_FVT-RG|RewardEnabled`, `UR_FVT-RG|RewardKind`, `UR_FVT-RG|RoyaltyRewards`, `UR_FVT-RG|RpsGlobal`, `UR_FVT-RG|Segmentation`, `UR_FVT-RG|StreamCount`, `UR_FVT-RG|StreamLastRelease`, `UR_FVT-RG|StreamUnreleased`, `UR_FVT-RG|UnclaimedCount`, `UR_FVT-RG|ZombieRewards`, `UR_FVT-RM|DptfId`, `UR_FVT-RM|FvtId`, `UR_FVT-RM|LastFarmRpsG`, `UR_FVT-RM|MemberDebRps`, `UR_FVT-RM|PendingMemberRewards`, `UR_FVT-RM|RpsMember`, `UR_FVT-RM|ScoreEntityId`, `UR_FVT-RS|Stream`, `UR_FVT-RU|BelowLastEpochOf`, `UR_FVT-RU|BelowShare`, `UR_FVT-RU|BelowShareOf`, `UR_FVT-RU|DptfId`, `UR_FVT-RU|FvtId`, `UR_FVT-RU|LastEpoch`, `UR_FVT-RU|LastRps`, `UR_FVT-RU|MirroredWeight`, `UR_FVT-RU|PendingRewards`, `UR_FVT-RU|RpsUser`, `UR_FVT-RU|ScoreEntityId`, `UR_FVT-RU|UserId`, `UR_FVT-SEL|CaptureUnits`, `UR_FVT-SEL|CaptureWeight`, `UR_FVT-SEL|Delegation`, `UR_FVT-SEL|EarningUserCount`, `UR_FVT-SEL|Enabled`, `UR_FVT-SEL|FvtId`, `UR_FVT-SEL|GhostTvlWeight`, `UR_FVT-SEL|OracleTs`, `UR_FVT-SEL|ScoreEntityId`, `UR_FVT-SEL|ScoreEntityLink`, `UR_FVT-SEL|ScoreEntityType`, `UR_FVT-SEL|Swpair`, `UR_FVT-SEL|TotalLaneWeight`, `UR_FVT-TPL|ExemplarId`, `UR_FVT-TPL|Template`, `UR_FVT-UP|IsPresent`, `UR_FVT|DsaFamilyId`, `UR_FVT|DsaUnitScore`, `UR_FVT|EarningLegCount`, `UR_FVT|EnabledRewardCount`, `UR_FVT|EnabledScoreEntities`, `UR_FVT|FvtClass`, `UR_FVT|MemberLinkCount`, `UR_FVT|MembershipMode`, `UR_FVT|Mosaic`, `UR_FVT|OwnerKonto`, `UR_FVT|SplitMode`, `UR_FVT|TotalBaseScore`, `UR_FVT|TotalBoostedScore`, `UR_FVT|TotalDebScore`, `UR_FVT|TotalGhostTvlWeight`, `UR_FVT|TotalNzsCount`, `UR_OracleValidity`

*Validators* (6) — read and enforce; failure aborts

`P|UEV_IMC`, `UEV_AddRewardLinkContext`, `UEV_QualitySplitContext`, `UEV_TrueFungibleStakeBeneficiaryAccount`, `UEV_TrueFungibleStakeNotReserved`, `UEV_TrueFungibleStakeOwnerAccount`

*Constructors* (10) — build objects

`UDC_FVT|MultipletFamily`, `UDC_FVT|RPS|Global`, `UDC_FVT|RPS|Member`, `UDC_FVT|RPS|Stream`, `UDC_FVT|RPS|User`, `UDC_FVT|ScoreEntityLink`, `UDC_FVT|ScorePreNzFlag`, `UDC_FVT|SettleFvtRewards`, `UDC_FVT|SettleScorePlan`, `UDC_FVT|StakeSettleBundle`

*Pure compute* (8) — arguments only; no reads, no enforce

`UC_AgencyEliteIndex`, `UC_AgencyFeeLegalValue`, `UC_CapToPot`, `UC_ComputeInjectGainedRps`, `UC_EmptyOc`, `UC_GasPrice`, `UC_LegClaimBits`, `UC_PerMilleRow`

*Admin* (6) — admin-key mutations

`A_RepairLanePot`, `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (55) — callable by other modules only

`XE_2|SettleMemberTier2`, `XE_AddRewardLink`, `XE_AddScoreEntity`, `XE_AdmitDelegationMember`, `XE_BankScorePendingRewards`, `XE_BookCollectUnclaimed`, `XE_BookStakeUnclaimedCounts`, `XE_BurnRoyalty`, `XE_CheckpointStakeRps`, `XE_ClearFarmTemplate`, `XE_DropPending`, `XE_FixUserFvtDeb`, `XE_FixUserFvtDebIn`, `XE_FixUserFvtDebPenalizedIn`, `XE_FixUserMemberDeb`, `XE_FuelRoyalty`, `XE_FvtAddStream`, `XE_FvtFixUserChunk`, `XE_FvtForcedFixCount|Zero`, `XE_FvtInjectCore`, `XE_FvtRewardAggregate`, `XE_FvtSweepRecomputeChunk`, `XE_FvtSweepRecomputeWindow`, `XE_IssueMultipletFamily`, `XE_LatchFarmTemplate`, `XE_MemberVault|AvailableRewards`, `XE_QualitySplit`, `XE_RecomputeMemberCounts`, `XE_RegisterPending`, `XE_ReleaseStream`, `XE_RotateOwnership`, `XE_RpsGlobal`, `XE_RpsGlobal|AvailableRewards`, `XE_RpsPreScore`, `XE_RpsUser|BelowSettle`, `XE_RpsUser|LastRps`, `XE_RpsUser|PendingRewards`, `XE_ScoreEntityLink`, `XE_SetAgencyFee`, `XE_SetDsaVaultPins`, `XE_SetExternalOracle`, `XE_SetMemberCapture`, `XE_SetMemberDelegation`, `XE_SetMinInjectAmount`, `XE_SetMosaic`, `XE_SetOracleValidity`, `XE_SetSplitMode`, `XE_SweepSyncTripletLaneWeights`, `XE_SyncFvtPresence`, `XE_SyncFvtTotalDebMirrors`, `XE_SyncTripletLaneWeights`, `XE_ToggleRewardLink`, `XE_ToggleScoreEntityLink`, `XE_TransferRewardDptfFromVault`, `XE_WithdrawRoyalty`

*Internal writes* (59) — this module only; writes under a capability

`XI_1|BankScorePendingRewards`, `XI_1|BookCollectUnclaimed`, `XI_1|BookUnclaimedForFvtRewardLine`, `XI_1|EnsureScoreRewardRows`, `XI_1|FarmSplitInject`, `XI_1|HeterogeneousLaneRoute`, `XI_1|SyncFarmGhostTvlForEmployedScores`, `XI_2|AdoptLegWeight`, `XI_2|BankUserTier1Pending`, `XI_2|BumpSelEarningUsers`, `XI_2|EnsureRpsMemberRow`, `XI_2|ReclassifyLeg`, `XI_2|RestoreMemberUnclaimedFromCounts`, `XI_2|RestoreUnclaimedFromCounts`, `XI_2|SettleMemberTier2`, `XI_2|UnstaleAgencyFees`, `XI_AddRewardLink`, `XI_AddScoreEntity`, `XI_BookCollectUnclaimed`, `XI_BookStakeUnclaimedCounts`, `XI_BumpMemberCounts`, `XI_CheckpointStakeRps`, `XI_ClearFarmTemplate`, `XI_DistributeInjectAmount`, `XI_DomBankBelow`, `XI_DomOpenEpoch`, `XI_DomRecord`, `XI_DomScalar`, `XI_DropPending`, `XI_FixUserFvtDeb`, `XI_FixUserFvtDebIn`, `XI_FixUserFvtDebPenalized`, `XI_FixUserFvtDebPenalizedIn`, `XI_FixUserMemberDeb`, `XI_FixUserMemberDebIn`, `XI_FvtInjectCore`, `XI_FvtSweepRecomputeChunk`, `XI_FvtSweepRecomputeWindow`, `XI_IssueMultipletFamily`, `XI_LatchFarmTemplate`, `XI_MarkFvtPresence`, `XI_NormalizeRoyalty`, `XI_RecomputeFvtPresence`, `XI_RegisterPending`, `XI_ReleaseStream`, `XI_RotateOwnership`, `XI_RpsPreScore`, `XI_SetMinInjectAmount`, `XI_SetMosaic`, `XI_SetSplitMode`, `XI_SweepRecomputeUserMember`, `XI_SweepRecomputeUserMemberIn`, `XI_SyncFarmGhostTvlForInject`, `XI_SyncFvtPresence`, `XI_SyncFvtTotalDebMirrors`, `XI_SyncTripletLaneWeights`, `XI_ToggleRewardLink`, `XI_ToggleScoreEntityLink`, `XI_TransferRewardDptfFromVault`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (77) — no known prefix -- worth asking why

`CT_AqpScName`, `CT_Bar`, `UCk_FarmPending`, `UCk_ForcedFixCount`, `UCk_MemberUserWeight`, `UCk_MultipletFamily`, `UCk_RpsGlobal`, `UCk_RpsMember`, `UCk_RpsStream`, `UCk_RpsUser`, `UCk_ScoreEntityLink`, `UCk_UserPresence`, `WI_FvtRewardAggregate`, `WI_MultipletFamily`, `WI_QualitySplit`, `WI_RpsGlobal`, `WI_RpsMember`, `WI_RpsUser`, `WI_ScoreEntityLink`, `WU2_Fvt|MosaicPolicy`, `WU_AgencyFee`, `WU_FarmTemplate`, `WU_FarmTemplate|Clear`, `WU_FvtForcedFixCount|Add`, `WU_FvtForcedFixCount|Zero`, `WU_Fvt|DsaFamilyId`, `WU_Fvt|DsaUnitScore`, `WU_Fvt|EarningLegCount`, `WU_Fvt|EnabledRewardCount`, `WU_Fvt|MemberLinkCount`, `WU_Fvt|MembershipMode`, `WU_Fvt|Mosaic`, `WU_Fvt|OwnerKonto`, `WU_Fvt|SplitMode`, `WU_Fvt|TotalDebScore`, `WU_Fvt|TotalGhostTvlWeight`, `WU_MemberCounts`, `WU_MemberVault|AvailableRewards`, `WU_MemberVault|DormantClaimCount`, `WU_MemberVault|UnclaimedCount`, `WU_MemberVault|UnclaimedCountSet`, `WU_PendingMember`, `WU_PendingMember|Clear`, `WU_RpsGlobal|AvailableRewards`, `WU_RpsGlobal|CurrentRps`, `WU_RpsGlobal|DormantClaimCount`, `WU_RpsGlobal|Epoch`, `WU_RpsGlobal|MinInjectAmount`, `WU_RpsGlobal|RewardEnabled`, `WU_RpsGlobal|RoyaltyRewards`, `WU_RpsGlobal|StreamCount`, `WU_RpsGlobal|StreamLastRelease`, `WU_RpsGlobal|StreamUnreleased`, `WU_RpsGlobal|UnclaimedCount`, `WU_RpsGlobal|ZombieRewards`, `WU_RpsUser|BelowSettle`, `WU_RpsUser|LastRps`, `WU_RpsUser|PendingRewards`, `WU_RpsUser|Weight`, `WU_SEL|EarningUserCount`, `WU_ScoreEntityLink|Capture`, `WU_ScoreEntityLink|Delegation`, `WU_ScoreEntityLink|Enabled`, `WU_ScoreEntityLink|GhostTvlWeight`, `WU_ScoreEntityLink|TotalLaneWeight`, `WW_FvtScoreEntities`, `WW_MemberUserWeight`, `WW_RpsLanes`, `WW_RpsMember`, `WW_RpsStream`, `WW_UserPresence`, `XIv_1|DominanceSplitPay`, `XIv_2|BumpFvtEarningLegs`, `XIv_2|BumpMemberVaultDormant`, `XIv_2|BumpRpsGlobalDormant`, `XIv_2|BumpRpsGlobalUnclaimed`, `XIv_FvtAddStream`
<!-- @end:module-page:RPS -->

## Traps

_To be written._
