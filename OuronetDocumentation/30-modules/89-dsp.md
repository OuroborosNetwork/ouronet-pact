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
| module hash | `PavG9oNdfRDtFVH2EA6jewhAx9zmPIxxK3xYvnXjxVU` |
| deployed size | 101,318 characters |
| implements | `OuronetPolicyV2`, `DispenserV6` |
| repository source | `2_CITIZEN/Stage_Z/03_DSP+.pact` |

**Tables it owns** — 4

`OuroEmission`, `OuroEmission|Cursor`, `P|MT`, `P|T`

**Schemas** — 3

`EmissionLeg|Schema`, `OuroEmission|CursorSchema`, `OuroEmission|Schema`

**Capabilities** — 15

`DSP|CUSTODIANS-DRAIN`, `DSP|GOV`, `DSP|OURO-EMISSION`, `DSP|S2-GOV`, `DSP|STAGE-ONE-MINTER`, `DSP|STAGE-TWO-FLOW`, `DSP|STAGE-TWO-MINT`, `DSP|STAGE-TWO-SETTLE`, `DSP|STOICISM-FLOW`, `DSP|STOICISM-MINTER`, `GOV`, `GOV|DSP_ADMIN`, `P|DRG`, `P|DSP|CALLER`, `SECURE`

**Functions** — 59, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCv_` derived reads (validating) | 1 | read + derive, with an intrinsic guard | `URCv_OuroEmissionRange` |
| `URC_` derived reads | 10 | read and derive; no enforce | `URC_DailyKOSON`, `URC_DailyOURO`, `URC_Gassless`, `URC_OuroEmissionDue`, `URC_OuroEmissionFirstUnsettled`, `URC_OuroEmissionLastMinted` …+4 |
| `UDC_` constructors | 2 | named object constructors | `UDC_EmissionLeg`, `UDC_EmissionLegs` |
| `UCv_` pure compute (validating) | 1 | compute with an intrinsic guard | `UCv_EmissionLegIndex` |
| `UC_` pure compute | 6 | arguments only -- no reads, no enforce | `UC_DailyOuroEmission`, `UC_EmissionDay`, `UC_EmissionDayFirstBlock`, `UC_KosonicAutostakeSplit`, `UC_OuroCeiling`, `UC_StageTwoEmission` |
| `UR_` readers | 3 | table reads; no enforce, no writes | `UR_OuroEmissionDay`, `UR_OuroEmissionLeg`, `UR_OuroEmissionLegs` |
| `XI_` protected (internal) | 2 | this module only | `XI_MarkOuroEmissionLeg`, `XI_RecordOuroEmission` |
| `AA_` admin (heavy) | 4 | admin key; reaches a scan somewhere in its tree | `AA_CustodiansDrainStep`, `AA_OuroMinterStageTwoFullFlow`, `AA_OuroMinterStageTwoLeg`, `AA_StoicismFullRewardFlow` |
| `A_` admin | 9 | admin-key mutations | `A_KosonMinterStageOne`, `A_KosonMinterStageOne_1of3`, `A_KosonMinterStageOne_2of3`, `A_KosonMinterStageOne_3of3`, `A_OuroMinterStageOne`, `A_OuroMinterStageTwoStepZero` …+3 |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 12 | carries no StoicSyntax prefix | `CT_Namespace`, `GOV|CST1|SC_NAME`, `GOV|CST2|SC_NAME`, `GOV|CSTKey`, `GOV|CST|PBL`, `GOV|DSP-S2|PBL` …+6 |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **schemas** in the repository only: `IgnisDistributionLeg|Schema`, `IgnisDistribution|ConfigSchema`, `IgnisDistribution|CursorSchema`, `IgnisDistribution|Schema`, `VestaEmissionLeg|Schema`, `VestaEmission|CursorSchema`, `VestaEmission|Schema`, `VestaForge|ConfigSchema`
> - **tables** in the repository only: `IgnisDistribution`, `IgnisDistribution|Config`, `IgnisDistribution|Cursor`, `VestaEmission`, `VestaEmission|Cursor`, `VestaForge|Config`
> - **capabilities** in the repository only: `DSP|C>FORGE-VESTA`, `DSP|IGNIS-DISTRIBUTOR-CONFIG`, `DSP|IGNIS-DISTRIBUTOR-RECORD`, `DSP|IGNIS-DISTRIBUTOR-SETTLE`, `DSP|VESTA-FORGE-CONFIG`, `DSP|VESTA-FORGE-GOV`, `DSP|VESTA-MINTER-RECORD`, `DSP|VESTA-MINTER-SETTLE`
> - **functions** in the repository only: `AA_IgnisDistributorFullFlow`, `AA_IgnisDistributorLeg`, `AA_VestaMinterFullFlow`, `AA_VestaMinterLeg`, `A_IgnisDistributorRecord`, `A_IgnisDistributorStepZero`, `A_SetIgnisDistributionLimits`, `A_SetVestaTokens`

**Capabilities** -- 15

`DSP|CUSTODIANS-DRAIN`, `DSP|GOV`, `DSP|OURO-EMISSION`, `DSP|S2-GOV`, `DSP|STAGE-ONE-MINTER`, `DSP|STAGE-TWO-FLOW`, `DSP|STAGE-TWO-MINT`, `DSP|STAGE-TWO-SETTLE`, `DSP|STOICISM-FLOW`, `DSP|STOICISM-MINTER`, `GOV`, `GOV|DSP_ADMIN`, `P|DRG`, `P|DSP|CALLER`, `SECURE`

**Functions** -- 59, grouped by what the prefix promises

*Derived reads* (10) — read and compute; no enforce

`URC_DailyKOSON`, `URC_DailyOURO`, `URC_Gassless`, `URC_OuroEmissionDue`, `URC_OuroEmissionFirstUnsettled`, `URC_OuroEmissionLastMinted`, `URC_OuroEmissionLastSettled`, `URC_OuroEmissionLegExecuted`, `URC_OuroEmissionOutstanding`, `URC_OuroEmissionSettled`

*Point reads* (4) — one row or field by key

`P|UR_IMP`, `UR_OuroEmissionDay`, `UR_OuroEmissionLeg`, `UR_OuroEmissionLegs`

*Validators* (1) — read and enforce; failure aborts

`P|UEV_IMC`

*Constructors* (2) — build objects

`UDC_EmissionLeg`, `UDC_EmissionLegs`

*Pure compute (guarded)* (1) — compute with a guard intrinsic to the computation

`UCv_EmissionLegIndex`

*Pure compute* (6) — arguments only; no reads, no enforce

`UC_DailyOuroEmission`, `UC_EmissionDay`, `UC_EmissionDayFirstBlock`, `UC_KosonicAutostakeSplit`, `UC_OuroCeiling`, `UC_StageTwoEmission`

*Admin (heavy)* (4) — admin mutation reaching a heavy read

`AA_CustodiansDrainStep`, `AA_OuroMinterStageTwoFullFlow`, `AA_OuroMinterStageTwoLeg`, `AA_StoicismFullRewardFlow`

*Admin* (14) — admin-key mutations

`A_KosonMinterStageOne`, `A_KosonMinterStageOne_1of3`, `A_KosonMinterStageOne_2of3`, `A_KosonMinterStageOne_3of3`, `A_OuroMinterStageOne`, `A_OuroMinterStageTwoStepZero`, `A_OuroMinterStageTwo_Mint`, `A_StoicismMinter`, `A_StoicismRewardFlowStepOne`, `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*Internal writes* (2) — this module only; writes under a capability

`XI_MarkOuroEmissionLeg`, `XI_RecordOuroEmission`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (11) — keysets and protocol constants

`GOV|CST1|SC_NAME`, `GOV|CST2|SC_NAME`, `GOV|CSTKey`, `GOV|CST|PBL`, `GOV|DSP-S2|PBL`, `GOV|DSP-S2|SC_NAME`, `GOV|DSP1|SC_NAME`, `GOV|DSP2|SC_NAME`, `GOV|DSPKey`, `GOV|DSP|PBL`, `GOV|Demiurgoi`

*Unclassified* (2) — no known prefix -- worth asking why

`CT_Namespace`, `URCv_OuroEmissionRange`
<!-- @end:module-page:DSP -->

## Traps

_To be written._
