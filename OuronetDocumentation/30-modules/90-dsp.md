# DSP

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:DSP -->
**On chain**

| | |
|---|---|
| module hash | `P1mKpD8pq4-GJ_TIjuoxI0IduYVfSz9x2wlKjDfmf8Y` |
| deployed size | 112,132 characters |
| implements | `OuronetPolicyV2`, `DispenserV13` |
| repository source | `2_CITIZEN/Stage_Z/03_DSP+.pact` |

**Tables it owns** — 11

`IgnisDistribution`, `IgnisDistribution|Config`, `IgnisDistribution|Cursor`, `OuroEmission`, `OuroEmission|Cursor`, `P|MT`, `P|T`, `VestaEmission`, `VestaEmission|Cursor`, `VestaForge|Config`, `VestaForge|Ledger`

**Schemas** — 12

`EmissionLeg|Schema`, `IgnisDistributionLeg|Schema`, `IgnisDistribution|ConfigSchema`, `IgnisDistribution|CursorSchema`, `IgnisDistribution|Schema`, `OuroEmission|CursorSchema`, `OuroEmission|Schema`, `VestaEmissionLeg|Schema`, `VestaEmission|CursorSchema`, `VestaEmission|Schema`, `VestaForge|ConfigSchema`, `VestaForge|LedgerSchema`

**Capabilities** — 26

`DSP|C>MINT-BLESSED-VESTA`, `DSP|C>MINT-FROZEN-VESTA`, `DSP|C>MINT-SLEEPING-VESTA`, `DSP|C>MINT-VESTA`, `DSP|CUSTODIANS-DRAIN`, `DSP|GOV`, `DSP|IGNIS-DISTRIBUTOR-CONFIG`, `DSP|IGNIS-DISTRIBUTOR-RECORD`, `DSP|IGNIS-DISTRIBUTOR-SETTLE`, `DSP|OURO-EMISSION`, `DSP|S2-GOV`, `DSP|STAGE-ONE-MINTER`, `DSP|STAGE-TWO-FLOW`, `DSP|STAGE-TWO-MINT`, `DSP|STAGE-TWO-SETTLE`, `DSP|STOICISM-FLOW`, `DSP|STOICISM-MINTER`, `DSP|VESTA-FORGE-CONFIG`, `DSP|VESTA-FORGE-GOV`, `DSP|VESTA-MINTER-RECORD`, `DSP|VESTA-MINTER-SETTLE`, `GOV`, `GOV|DSP_ADMIN`, `P|DRG`, `P|DSP|CALLER`, `SECURE`

**Functions** — 135, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCv_` derived reads (validating) | 3 | read + derive, with an intrinsic guard | `URCv_OuroEmissionRange`, `URCv_VestaFrozenOutput`, `URCv_VestaSleepingOutput` |
| `URC_` derived reads | 34 | read and derive; no enforce | `URC_DailyKOSON`, `URC_DailyOURO`, `URC_Gassless`, `URC_IgnisDistributionFirstUnsettled`, `URC_IgnisDistributionLastRecorded`, `URC_IgnisDistributionLastSettled` …+28 |
| `UEV_` validators | 3 | read and enforce; may abort the transaction | `UEV_VestaForgeConfigured`, `UEV_VestaFrozenTier`, `UEV_VestaSleepYears` |
| `UDC_` constructors | 5 | named object constructors | `UDC_EmissionLeg`, `UDC_EmissionLegs`, `UDC_IgnisDistributionLegs`, `UDC_VestaEmissionLegs`, `UDC_VestaForgeLedger` |
| `UCv_` pure compute (validating) | 2 | compute with an intrinsic guard | `UCv_EmissionLegIndex`, `UCv_IgnisDistributionLegIndex` |
| `UC_` pure compute | 10 | arguments only -- no reads, no enforce | `UC_DailyOuroEmission`, `UC_EmissionDay`, `UC_EmissionDayFirstBlock`, `UC_IgnisDistributionDay`, `UC_IgnisDistributionSplit`, `UC_KosonicAutostakeSplit` …+4 |
| `UR_` readers | 23 | table reads; no enforce, no writes | `UR_IgnisDistributionDay`, `UR_IgnisDistributionLeg`, `UR_IgnisDistributionLegs`, `UR_IgnisDistributionMaxDaily`, `UR_IgnisDistributionMinThreshold`, `UR_OuroEmissionDay` …+17 |
| `WI_` writers (insert) | 1 | one write site each | `WI_VestaForgeLedger` |
| `XI_` protected (internal) | 6 | this module only | `XI_MarkIgnisDistributionLeg`, `XI_MarkOuroEmissionLeg`, `XI_MarkVestaEmissionLeg`, `XI_RecordIgnisDistribution`, `XI_RecordOuroEmission`, `XI_RecordVestaEmission` |
| `AA_` admin (heavy) | 8 | admin key; reaches a scan somewhere in its tree | `AA_CustodiansDrainStep`, `AA_IgnisDistributorFullFlow`, `AA_IgnisDistributorLeg`, `AA_OuroMinterStageTwoFullFlow`, `AA_OuroMinterStageTwoLeg`, `AA_StoicismFullRewardFlow` …+2 |
| `A_` admin | 15 | admin-key mutations | `A_IgnisDistributorRecord`, `A_IgnisDistributorStepZero`, `A_KosonMinterStageOne`, `A_KosonMinterStageOne_1of3`, `A_KosonMinterStageOne_2of3`, `A_KosonMinterStageOne_3of3` …+9 |
| `C_` client | 4 | reached via Talos, never called directly | `C_MintBlessedVesta`, `C_MintFrozenVesta`, `C_MintSleepingVesta`, `C_MintVesta` |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 12 | carries no StoicSyntax prefix | `CT_Namespace`, `GOV|CST1|SC_NAME`, `GOV|CST2|SC_NAME`, `GOV|CSTKey`, `GOV|CST|PBL`, `GOV|DSP-S2|PBL` …+6 |

> Repository and chain agree on every declared shape.

**Capabilities** -- 26

`DSP|C>MINT-BLESSED-VESTA`, `DSP|C>MINT-FROZEN-VESTA`, `DSP|C>MINT-SLEEPING-VESTA`, `DSP|C>MINT-VESTA`, `DSP|CUSTODIANS-DRAIN`, `DSP|GOV`, `DSP|IGNIS-DISTRIBUTOR-CONFIG`, `DSP|IGNIS-DISTRIBUTOR-RECORD`, `DSP|IGNIS-DISTRIBUTOR-SETTLE`, `DSP|OURO-EMISSION`, `DSP|S2-GOV`, `DSP|STAGE-ONE-MINTER`, `DSP|STAGE-TWO-FLOW`, `DSP|STAGE-TWO-MINT`, `DSP|STAGE-TWO-SETTLE`, `DSP|STOICISM-FLOW`, `DSP|STOICISM-MINTER`, `DSP|VESTA-FORGE-CONFIG`, `DSP|VESTA-FORGE-GOV`, `DSP|VESTA-MINTER-RECORD`, `DSP|VESTA-MINTER-SETTLE`, `GOV`, `GOV|DSP_ADMIN`, `P|DRG`, `P|DSP|CALLER`, `SECURE`

**Functions** -- 135, grouped by what the prefix promises

*Derived reads* (34) — read and compute; no enforce

`URC_DailyKOSON`, `URC_DailyOURO`, `URC_Gassless`, `URC_IgnisDistributionFirstUnsettled`, `URC_IgnisDistributionLastRecorded`, `URC_IgnisDistributionLastSettled`, `URC_IgnisDistributionLegExecuted`, `URC_IgnisDistributionOutstanding`, `URC_IgnisDistributionRecorded`, `URC_IgnisDistributionSettled`, `URC_OuroEmissionDue`, `URC_OuroEmissionFirstUnsettled`, `URC_OuroEmissionLastMinted`, `URC_OuroEmissionLastSettled`, `URC_OuroEmissionLegExecuted`, `URC_OuroEmissionOutstanding`, `URC_OuroEmissionRecorded`, `URC_OuroEmissionSettled`, `URC_VestaEmissionFirstUnsettled`, `URC_VestaEmissionLastRecorded`, `URC_VestaEmissionLastSettled`, `URC_VestaEmissionLegExecuted`, `URC_VestaEmissionLegExists`, `URC_VestaEmissionOutstanding`, `URC_VestaEmissionRecorded`, `URC_VestaEmissionSettled`, `URC_VestaForgeIds`, `URC_VestaForgeInputBurned`, `URC_VestaForgeNativeMinted`, `URC_VestaForgeUplift`, `URC_VestaFrozenOutputSafe`, `URC_VestaMaxSleepYears`, `URC_VestaNativePrecision`, `URC_VestaSleepingOutputSafe`

*Point reads* (24) — one row or field by key

`P|UR_IMP`, `UR_IgnisDistributionDay`, `UR_IgnisDistributionLeg`, `UR_IgnisDistributionLegs`, `UR_IgnisDistributionMaxDaily`, `UR_IgnisDistributionMinThreshold`, `UR_OuroEmissionDay`, `UR_OuroEmissionLeg`, `UR_OuroEmissionLegs`, `UR_VestaBlessedMinted`, `UR_VestaCondensedBurned`, `UR_VestaCondensedId`, `UR_VestaEmissionDay`, `UR_VestaEmissionLeg`, `UR_VestaEmissionLegs`, `UR_VestaForgeConfig`, `UR_VestaForgeLedger`, `UR_VestaFrozenMinted`, `UR_VestaNativeId`, `UR_VestaPlainMinted`, `UR_VestaPrimalId`, `UR_VestaRawBurned`, `UR_VestaRawId`, `UR_VestaSleepingMinted`

*Validators* (4) — read and enforce; failure aborts

`P|UEV_IMC`, `UEV_VestaForgeConfigured`, `UEV_VestaFrozenTier`, `UEV_VestaSleepYears`

*Constructors* (5) — build objects

`UDC_EmissionLeg`, `UDC_EmissionLegs`, `UDC_IgnisDistributionLegs`, `UDC_VestaEmissionLegs`, `UDC_VestaForgeLedger`

*Pure compute (guarded)* (2) — compute with a guard intrinsic to the computation

`UCv_EmissionLegIndex`, `UCv_IgnisDistributionLegIndex`

*Pure compute* (10) — arguments only; no reads, no enforce

`UC_DailyOuroEmission`, `UC_EmissionDay`, `UC_EmissionDayFirstBlock`, `UC_IgnisDistributionDay`, `UC_IgnisDistributionSplit`, `UC_KosonicAutostakeSplit`, `UC_OuroCeiling`, `UC_StageTwoEmission`, `UC_VestaEmissionDay`, `UC_VestaForgeOutput`

*Client entry* (4) — builds the bill; reachable only through Talos

`C_MintBlessedVesta`, `C_MintFrozenVesta`, `C_MintSleepingVesta`, `C_MintVesta`

*Admin (heavy)* (8) — admin mutation reaching a heavy read

`AA_CustodiansDrainStep`, `AA_IgnisDistributorFullFlow`, `AA_IgnisDistributorLeg`, `AA_OuroMinterStageTwoFullFlow`, `AA_OuroMinterStageTwoLeg`, `AA_StoicismFullRewardFlow`, `AA_VestaMinterFullFlow`, `AA_VestaMinterLeg`

*Admin* (20) — admin-key mutations

`A_IgnisDistributorRecord`, `A_IgnisDistributorStepZero`, `A_KosonMinterStageOne`, `A_KosonMinterStageOne_1of3`, `A_KosonMinterStageOne_2of3`, `A_KosonMinterStageOne_3of3`, `A_OuroMinterStageOne`, `A_OuroMinterStageTwoStepZero`, `A_OuroMinterStageTwo_Mint`, `A_SetIgnisDistributionLimits`, `A_SetVestaTokens`, `A_StoicismMinter`, `A_StoicismRewardFlowStepOne`, `A_VestaMinterRecord`, `A_VestaMinterStepZero`, `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*Internal writes* (6) — this module only; writes under a capability

`XI_MarkIgnisDistributionLeg`, `XI_MarkOuroEmissionLeg`, `XI_MarkVestaEmissionLeg`, `XI_RecordIgnisDistribution`, `XI_RecordOuroEmission`, `XI_RecordVestaEmission`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (11) — keysets and protocol constants

`GOV|CST1|SC_NAME`, `GOV|CST2|SC_NAME`, `GOV|CSTKey`, `GOV|CST|PBL`, `GOV|DSP-S2|PBL`, `GOV|DSP-S2|SC_NAME`, `GOV|DSP1|SC_NAME`, `GOV|DSP2|SC_NAME`, `GOV|DSPKey`, `GOV|DSP|PBL`, `GOV|Demiurgoi`

*Unclassified* (5) — no known prefix -- worth asking why

`CT_Namespace`, `URCv_OuroEmissionRange`, `URCv_VestaFrozenOutput`, `URCv_VestaSleepingOutput`, `WI_VestaForgeLedger`
<!-- @end:module-page:DSP -->

## Traps

_To be written._
