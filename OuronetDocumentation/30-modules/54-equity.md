# EQUITY

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:EQUITY -->
**On chain**

| | |
|---|---|
| module hash | `DPAkmT4LFLgh_9hhHCaDTzGzzzVDSH1M_pYIrsa3fT8` |
| deployed size | 75,096 characters |
| implements | `OuronetPolicyV2`, `EquityV6` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/11_EQUITY+.pact` |

**Tables it owns** — 2

`P|MT`, `P|T`

**Capabilities** — 14

`EQUITY|C>BREAK`, `EQUITY|C>COMPANY-ACT`, `EQUITY|C>CONVERT`, `EQUITY|C>ISSUE-SHARES`, `EQUITY|C>MAKE`, `EQUITY|C>RETIRE-SHARES`, `EQUITY|C>ROTATE-CREATOR`, `GOV`, `GOV|EQUITY_ADMIN`, `P|EQUITY|CALLER`, `P|EQUITY|REMOTE-GOV`, `P|GOV-CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 53, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 2 | returns what an operation will charge | `URCi_IssueShareholderCollection`, `URCi_MorphPackageShares` |
| `URC_` derived reads | 9 | read and derive; no enforce | `URC_CombineCapacity`, `URC_EscrowHeld`, `URC_IzEquitySemiFungible`, `URC_MakeSharePackage`, `URC_PackageConstant`, `URC_RequiredEscrow` …+3 |
| `UEV_` validators | 11 | read and enforce; may abort the transaction | `UEV_Convert`, `UEV_CreatorRotation`, `UEV_EquitySemiFungibleID`, `UEV_EscrowBacked`, `UEV_ExecutorIzCompanyCreator`, `UEV_Morph` …+5 |
| `UC_` pure compute | 4 | arguments only -- no reads, no enforce | `UC_Convert`, `UC_Description`, `UC_Name`, `UC_ShareSplit` |
| `UR_` readers | 1 | table reads; no enforce, no writes | `UR_TierSupplies` |
| `CAP_` ownership gates | 1 | account-ownership enforcement | `CAP_EquityCreator` |
| `XI_` protected (internal) | 6 | this module only | `XI_BreakPackageShares`, `XI_ConvertPackageShares`, `XI_IssueShares`, `XI_MakePackageShares`, `XI_RetireShares`, `XI_RotateCompanyCreator` |
| `C_` client | 8 | reached via Talos, never called directly | `C_IssueShareholderCollection`, `C_IssueShares`, `C_MorphPackageShares`, `C_RetireShares`, `C_RotateCompanyCreator`, `C_SetCompanyBranding` …+2 |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 2 | carries no StoicSyntax prefix | `CT_Bar`, `GOV|Demiurgoi` |

> Repository and chain agree on every declared shape.

**Capabilities** -- 14

`EQUITY|C>BREAK`, `EQUITY|C>COMPANY-ACT`, `EQUITY|C>CONVERT`, `EQUITY|C>ISSUE-SHARES`, `EQUITY|C>MAKE`, `EQUITY|C>RETIRE-SHARES`, `EQUITY|C>ROTATE-CREATOR`, `GOV`, `GOV|EQUITY_ADMIN`, `P|EQUITY|CALLER`, `P|EQUITY|REMOTE-GOV`, `P|GOV-CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 53, grouped by what the prefix promises

*Cost readers* (2) — price an operation; the exec path and the preview both call these

`URCi_IssueShareholderCollection`, `URCi_MorphPackageShares`

*Derived reads* (9) — read and compute; no enforce

`URC_CombineCapacity`, `URC_EscrowHeld`, `URC_IzEquitySemiFungible`, `URC_MakeSharePackage`, `URC_PackageConstant`, `URC_RequiredEscrow`, `URC_ShareMillions`, `URC_SharesPerMillion`, `URC_SingleSharePerMillions`

*Point reads* (2) — one row or field by key

`P|UR_IMP`, `UR_TierSupplies`

*Validators* (12) — read and enforce; failure aborts

`P|UEV_IMC`, `UEV_Convert`, `UEV_CreatorRotation`, `UEV_EquitySemiFungibleID`, `UEV_EscrowBacked`, `UEV_ExecutorIzCompanyCreator`, `UEV_Morph`, `UEV_RetireFloor`, `UEV_RetireHolding`, `UEV_ShareAmountsForMaking`, `UEV_ShareMillions`, `UEV_SharePackageTier`

*Pure compute* (4) — arguments only; no reads, no enforce

`UC_Convert`, `UC_Description`, `UC_Name`, `UC_ShareSplit`

*Ownership checks* (1) — account-ownership enforcement

`CAP_EquityCreator`

*Client entry* (8) — builds the bill; reachable only through Talos

`C_IssueShareholderCollection`, `C_IssueShares`, `C_MorphPackageShares`, `C_RetireShares`, `C_RotateCompanyCreator`, `C_SetCompanyBranding`, `C_TogglePauseShares`, `C_UpgradeCompanyBranding`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*Internal writes* (6) — this module only; writes under a capability

`XI_BreakPackageShares`, `XI_ConvertPackageShares`, `XI_IssueShares`, `XI_MakePackageShares`, `XI_RetireShares`, `XI_RotateCompanyCreator`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (1) — no known prefix -- worth asking why

`CT_Bar`
<!-- @end:module-page:EQUITY -->

## Traps

_To be written._
