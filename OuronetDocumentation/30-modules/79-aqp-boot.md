# AQP-BOOT

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:AQP-BOOT -->
**On chain**

| | |
|---|---|
| module hash | `RHhERnPvKWI3fkYN7D6vTe-kxTAWmq52aNPHRHgyOT4` |
| deployed size | 138,167 characters |
| implements | `AcquisitionPoolBootV3` |
| repository source | `2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact` |

**Capabilities** — 2

`GOV`, `GOV|AQP_BOOT_ADMIN`

**Functions** — 31, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `UEV_` validators | 1 | read and enforce; may abort the transaction | `UEV_BootStepState` |
| `CC_` client (heavy) | 2 | client entrypoint; reaches a scan | `CC_Step14_OpenCustodiansAgency`, `CC_Step20_SplitVestaEmission` |
| `C_` client | 27 | reached via Talos, never called directly | `C_IssueGenericEarningVault`, `C_Step0_WireImcAndGovernor`, `C_Step10_IssueMultipletFamily`, `C_Step11_WireFarmTriplet`, `C_Step12_AddFvtRewardLinks`, `C_Step12b_AddLateFvtRewardLinks` …+21 |
| *(unclassified)* | 1 | carries no StoicSyntax prefix | `GOV|Demiurgoi` |

> Repository and chain agree on every declared shape.

**Capabilities** -- 2

`GOV`, `GOV|AQP_BOOT_ADMIN`

**Functions** -- 31, grouped by what the prefix promises

*Validators* (1) — read and enforce; failure aborts

`UEV_BootStepState`

*Client entry (heavy)* (2) — reaches a heavy read somewhere in its tree

`CC_Step14_OpenCustodiansAgency`, `CC_Step20_SplitVestaEmission`

*Client entry* (27) — builds the bill; reachable only through Talos

`C_IssueGenericEarningVault`, `C_Step0_WireImcAndGovernor`, `C_Step10_IssueMultipletFamily`, `C_Step11_WireFarmTriplet`, `C_Step12_AddFvtRewardLinks`, `C_Step12b_AddLateFvtRewardLinks`, `C_Step13_CreateCustodiansVault`, `C_Step13a_ConfigureDsaOracleGlobals`, `C_Step13b_SetCustodiansOracleAuth`, `C_Step14b_WriteCustodiansOracle`, `C_Step15_CreateVestaPoolAndScores`, `C_Step16_CreateVestaVaults`, `C_Step17_CreateUnityVault`, `C_Step18_CreateSilverStoaLpFarm`, `C_Step19_AddLegacyVestaLanes`, `C_Step1_CreateBunnySet`, `C_Step2_CreateSnakePowerAnchorClasses`, `C_Step3_CreateBoosterAnchorClasses`, `C_Step4_CreateCoreScores`, `C_Step5_CreateSubsidiaryScores`, `C_Step6_CreateOuroLpTriplet`, `C_Step7_CreatePoolsAndScores`, `C_Step7b_CreateStoicismPool`, `C_Step8_IssueFvtEntities`, `C_Step8b_IssueLateFvtEntities`, `C_Step9_AddFvtScoreEntities`, `C_Step9b_AddLateFvtScoreEntities`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`
<!-- @end:module-page:AQP-BOOT -->

## Traps

_To be written._
