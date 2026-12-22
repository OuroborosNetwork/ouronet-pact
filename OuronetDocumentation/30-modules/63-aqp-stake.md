# AQP-STAKE

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:AQP-STAKE -->
**On chain**

| | |
|---|---|
| module hash | `LuOdVN3Ko8ICChoBvM5z98jWwp2tLJ_y48w9l4UV344` |
| deployed size | 12,863 characters |
| implements | `OuronetPolicyV2`, `AcquisitionStakeV1` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact` |

**Tables it owns** — 2

`P|MT`, `P|T`

**Capabilities** — 6

`GOV`, `GOV|STAKE_ADMIN`, `P|AQP-STAKE|CALLER`, `P|DT`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 27, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 3 | returns what an operation will charge | `URCi_ReassignCollectableStakeBeneficiary`, `URCi_ReassignOrtoStakeBeneficiary`, `URCi_ReassignTrueFungibleStakeBeneficiary` |
| `C_` client | 11 | reached via Talos, never called directly | `C_ReassignCollectableStakeBeneficiary`, `C_ReassignOrtoStakeBeneficiary`, `C_ReassignTrueFungibleStakeBeneficiary`, `C_StakeNonFungibleCollectable`, `C_StakeOrtoFungible`, `C_StakeSemiFungibleCollectable` …+5 |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 4 | carries no StoicSyntax prefix | `GOV|Demiurgoi`, `XI_1|CollectableStakeFlow`, `XI_1|OrtoFungibleStakeFlow`, `XI_1|TrueFungibleStakeFlow` |

> Repository and chain agree on every declared shape.

**Capabilities** -- 6

`GOV`, `GOV|STAKE_ADMIN`, `P|AQP-STAKE|CALLER`, `P|DT`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 27, grouped by what the prefix promises

*Cost readers* (3) — price an operation; the exec path and the preview both call these

`URCi_ReassignCollectableStakeBeneficiary`, `URCi_ReassignOrtoStakeBeneficiary`, `URCi_ReassignTrueFungibleStakeBeneficiary`

*Point reads* (1) — one row or field by key

`P|UR_IMP`

*Validators* (1) — read and enforce; failure aborts

`P|UEV_IMC`

*Client entry* (11) — builds the bill; reachable only through Talos

`C_ReassignCollectableStakeBeneficiary`, `C_ReassignOrtoStakeBeneficiary`, `C_ReassignTrueFungibleStakeBeneficiary`, `C_StakeNonFungibleCollectable`, `C_StakeOrtoFungible`, `C_StakeSemiFungibleCollectable`, `C_StakeTrueFungible`, `C_UnstakeNonFungibleCollectable`, `C_UnstakeOrtoFungible`, `C_UnstakeSemiFungibleCollectable`, `C_UnstakeTrueFungible`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*Internal writes* (3) — this module only; writes under a capability

`XI_1|CollectableStakeFlow`, `XI_1|OrtoFungibleStakeFlow`, `XI_1|TrueFungibleStakeFlow`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`
<!-- @end:module-page:AQP-STAKE -->

## Traps

_To be written._
