# AQP-RPSC

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:AQP-RPSC -->
**On chain**

| | |
|---|---|
| module hash | `hlT1vmBkBXk7IbL983hWiyhsZRnnZnUSddXs7NbQPb8` |
| deployed size | 48,097 characters |
| implements | `AcquisitionRewardCostsV5` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact` |

**Capabilities** — 2

`GOV`, `GOV|RPSC_ADMIN`

**Functions** — 43, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 26 | returns what an operation will charge | `URCi_AddRewardLink`, `URCi_AddScoreEntity`, `URCi_AdmitScoreEntity`, `URCi_BurnRoyaltyCustody`, `URCi_ClearFarmTemplate`, `URCi_Collect` …+20 |
| `URC_` derived reads | 13 | read and derive; no enforce | `URC_CollectForcedFixIgnis`, `URC_CollectLadderPreview`, `URC_CollectTransferLegIgnis`, `URC_CollectXferIgnis`, `URC_FvtHasAnyMemberLink`, `URC_FvtUserStaleMemberCount` …+7 |
| `UDC_` constructors | 1 | named object constructors | `UDC_LadderPreview` |
| *(unclassified)* | 3 | carries no StoicSyntax prefix | `CT_AqpScName`, `CT_Bar`, `GOV|Demiurgoi` |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **functions** on chain only: `URC_CollectForcedFixIgnis`

**Capabilities** -- 2

`GOV`, `GOV|RPSC_ADMIN`

**Functions** -- 43, grouped by what the prefix promises

*Cost readers* (26) — price an operation; the exec path and the preview both call these

`URCi_AddRewardLink`, `URCi_AddScoreEntity`, `URCi_AdmitScoreEntity`, `URCi_BurnRoyaltyCustody`, `URCi_ClearFarmTemplate`, `URCi_Collect`, `URCi_CollectFull`, `URCi_CollectableStakeFlow`, `URCi_Control`, `URCi_FuelRoyaltyCustody`, `URCi_InjectFull`, `URCi_LatchFarmTemplate`, `URCi_OrtoFungibleStakeFlow`, `URCi_RecomputeMemberCounts`, `URCi_RegisterScoreEntity`, `URCi_RejectScoreEntity`, `URCi_RotateOwnership`, `URCi_SetCommonDenominator`, `URCi_SetMosaic`, `URCi_SetQualitySplit`, `URCi_SetSplitMode`, `URCi_ToggleRewardLink`, `URCi_ToggleScoreEntityLink`, `URCi_TrueFungibleStakeFlow`, `URCi_WithdrawRoyaltyCustody`, `URCi_WithdrawScoreEntity`

*Derived reads* (13) — read and compute; no enforce

`URC_CollectForcedFixIgnis`, `URC_CollectLadderPreview`, `URC_CollectTransferLegIgnis`, `URC_CollectXferIgnis`, `URC_FvtHasAnyMemberLink`, `URC_FvtUserStaleMemberCount`, `URC_HeterogeneousLaneRouteIgnis`, `URC_LiveClaimableSplit`, `URC_StakeScoreDeltaSumForClasses`, `URC_StreamStatus`, `URC_TierBiggest`, `URC_TierFixed`, `URC_TierMedium`

*Constructors* (1) — build objects

`UDC_LadderPreview`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (2) — no known prefix -- worth asking why

`CT_AqpScName`, `CT_Bar`
<!-- @end:module-page:AQP-RPSC -->

## Traps

_To be written._
