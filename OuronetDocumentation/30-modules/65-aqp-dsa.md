# AQP-DSA

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:AQP-DSA -->
**On chain**

| | |
|---|---|
| module hash | `lk5BJYTBPxKP2qTTVXKSCrPdGIaUXFeAp40dqH_IGU8` |
| deployed size | 98,552 characters |
| implements | `OuronetPolicyV2`, `DsaV8` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact` |

**Tables it owns** — 6

`DSA|T|Agency`, `DSA|T|OperatorAgency`, `DSA|T|OracleAuth`, `DSA|T|Template`, `P|MT`, `P|T`

**Capabilities** — 18

`DSA|A>ORACLE-WRITE`, `DSA|C>BURN-ROYALTY`, `DSA|C>CLOSE-AGENCY`, `DSA|C>DEFINE-VAULT`, `DSA|C>FUEL-ROYALTY`, `DSA|C>OPEN-AGENCY`, `DSA|C>RECOMPUTE-CAPTURE`, `DSA|C>REOPEN-AGENCY`, `DSA|C>SET-AGENCY-FEE`, `DSA|C>SET-ORACLE-AUTH`, `DSA|C>WITHDRAW-ROYALTY`, `GOV`, `GOV|DSA_ADMIN`, `P|DSA|CALLER`, `P|DSA|REMOTE-GOV`, `P|DT`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 79, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URCi_` cost readers | 13 | returns what an operation will charge | `URCi_BurnRoyalty`, `URCi_BurnRoyaltyFull`, `URCi_DefineDelegationVault`, `URCi_FuelRoyalty`, `URCi_FuelRoyaltyFull`, `URCi_IssueAgency` …+7 |
| `URC_` derived reads | 6 | read and derive; no enforce | `URC_AgencyQuintessence`, `URC_CaptureUnits`, `URC_DsaOpenGate`, `URC_DsaOperatorHasAgency`, `URC_DsaTemplateActive`, `URC_DsaTemplateExists` |
| `UEV_` validators | 2 | read and enforce; may abort the transaction | `UEV_AgencyMatchesTemplate`, `UEV_OpenGate` |
| `UCk_` pure compute (key) | 2 | builds a composite table key | `UCk_Agency`, `UCk_OperatorAgency` |
| `UC_` pure compute | 1 | arguments only -- no reads, no enforce | `UC_CaptureWeight` |
| `WI_` writers (insert) | 4 | one write site each | `WI_Agency`, `WI_OperatorAgency`, `WI_OracleAuth`, `WI_Template` |
| `WU_` writers (update) | 4 | one write site each | `WU_Agency-Closed`, `WU_Agency-DisplayName`, `WU_Agency-Fee`, `WU_Agency-Oracle` |
| `XI_` protected (internal) | 1 | this module only | `XI_ApplyCapture` |
| `A_` admin | 2 | admin-key mutations | `A_SetOracleValidity`, `A_ToggleExternalOracle` |
| `C_` client | 11 | reached via Talos, never called directly | `C_AdmitAgency`, `C_BurnRoyalty`, `C_CloseAgency`, `C_DefineDelegationVault`, `C_FuelRoyalty`, `C_OracleWrite` …+5 |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 24 | carries no StoicSyntax prefix | `CT_Bar`, `CT_EmptyCumulator`, `GOV|Demiurgoi`, `UDC_DSA|Agency`, `UDC_DSA|OperatorAgency`, `UDC_DSA|OracleAuth` …+18 |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **schemas** in the repository only: `DSA|AgencyAdmin`
> - **tables** in the repository only: `DSA|T|AgencyAdmin`
> - **capabilities** in the repository only: `DSA|C>SET-AGENCY-ADMIN-NAME`, `DSA|C>SET-AGENCY-SLOTS`
> - **functions** in the repository only: `C_SetAgencyAdminName`, `C_SetAgencySlots`, `UC_AgencyFeeFloor`, `UC_EliteIndex`, `UEV_AgencyFeeAllowed`, `UEV_DelegationPoolStamped`, `UEV_PoolAdmission`, `URC_AgencyAdmissionCap`

**Capabilities** -- 18

`DSA|A>ORACLE-WRITE`, `DSA|C>BURN-ROYALTY`, `DSA|C>CLOSE-AGENCY`, `DSA|C>DEFINE-VAULT`, `DSA|C>FUEL-ROYALTY`, `DSA|C>OPEN-AGENCY`, `DSA|C>RECOMPUTE-CAPTURE`, `DSA|C>REOPEN-AGENCY`, `DSA|C>SET-AGENCY-FEE`, `DSA|C>SET-ORACLE-AUTH`, `DSA|C>WITHDRAW-ROYALTY`, `GOV`, `GOV|DSA_ADMIN`, `P|DSA|CALLER`, `P|DSA|REMOTE-GOV`, `P|DT`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 79, grouped by what the prefix promises

*Cost readers* (13) — price an operation; the exec path and the preview both call these

`URCi_BurnRoyalty`, `URCi_BurnRoyaltyFull`, `URCi_DefineDelegationVault`, `URCi_FuelRoyalty`, `URCi_FuelRoyaltyFull`, `URCi_IssueAgency`, `URCi_OpenAgency`, `URCi_OracleWrite`, `URCi_RecomputeCapture`, `URCi_SetAgencyFee`, `URCi_SetOracleAuth`, `URCi_WithdrawRoyalty`, `URCi_WithdrawRoyaltyFull`

*Heavy reads* (3) — scan a table -- OFF the execution path, cost grows with data

`URH_DSA|AgenciesOfOperator`, `URH_DSA|AgenciesOfVault`, `URH_DSA|AllVaultIds`

*Derived reads* (6) — read and compute; no enforce

`URC_AgencyQuintessence`, `URC_CaptureUnits`, `URC_DsaOpenGate`, `URC_DsaOperatorHasAgency`, `URC_DsaTemplateActive`, `URC_DsaTemplateExists`

*Point reads* (15) — one row or field by key

`P|UR_IMP`, `UR_DSA-AGN|Agency`, `UR_DSA-AGN|Closed`, `UR_DSA-AGN|DisplayName`, `UR_DSA-AGN|FeePerMille`, `UR_DSA-AGN|Nodes`, `UR_DSA-AGN|Operator`, `UR_DSA-AGN|Uptime`, `UR_DSA-OPA|PoolId`, `UR_DSA-OPA|ScoreEntityId`, `UR_DSA-ORA|Guard`, `UR_DSA-TMP|Active`, `UR_DSA-TMP|ModelId`, `UR_DSA-TMP|Template`, `UR_DSA-TMP|UnitScore`

*Validators* (3) — read and enforce; failure aborts

`P|UEV_IMC`, `UEV_AgencyMatchesTemplate`, `UEV_OpenGate`

*Constructors* (4) — build objects

`UDC_DSA|Agency`, `UDC_DSA|OperatorAgency`, `UDC_DSA|OracleAuth`, `UDC_DSA|Template`

*Pure compute* (1) — arguments only; no reads, no enforce

`UC_CaptureWeight`

*Client entry* (11) — builds the bill; reachable only through Talos

`C_AdmitAgency`, `C_BurnRoyalty`, `C_CloseAgency`, `C_DefineDelegationVault`, `C_FuelRoyalty`, `C_OracleWrite`, `C_RecomputeCapture`, `C_ReopenAgency`, `C_SetAgencyFee`, `C_SetOracleAuth`, `C_WithdrawRoyalty`

*Admin* (7) — admin-key mutations

`A_SetOracleValidity`, `A_ToggleExternalOracle`, `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*Internal writes* (1) — this module only; writes under a capability

`XI_ApplyCapture`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (12) — no known prefix -- worth asking why

`CT_Bar`, `CT_EmptyCumulator`, `UCk_Agency`, `UCk_OperatorAgency`, `WI_Agency`, `WI_OperatorAgency`, `WI_OracleAuth`, `WI_Template`, `WU_Agency-Closed`, `WU_Agency-DisplayName`, `WU_Agency-Fee`, `WU_Agency-Oracle`
<!-- @end:module-page:AQP-DSA -->

## Traps

_To be written._
