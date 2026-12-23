# MTX-AQP

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:MTX-AQP -->
**On chain**

| | |
|---|---|
| module hash | `sEToQp7Gjcw3LK8U-7jYSKLLjpp7FQY6xkBWahv7BSI` |
| deployed size | 16,600 characters |
| implements | `OuronetPolicyV2`, `AqpMtxV2` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact` |

**Tables it owns** — 2

`P|MT`, `P|T`

**Capabilities** — 9

`GOV`, `GOV|MTX-AQP_ADMIN`, `MTX-AQP|C>INJECT`, `MTX-AQP|C>SWEEP-REVOKE`, `P|DT`, `P|MTX-AQP|CALLER`, `P|MTX-AQP|REMOTE-GOV`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 16, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URC_` derived reads | 1 | read and derive; no enforce | `URC_SweepTotalPresent` |
| `XI_` protected (internal) | 1 | this module only | `XI_SweepRecomputeWindow` |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 5 | carries no StoicSyntax prefix | `CT_Bar`, `CT_EmptyCumulator`, `C_2|Inject`, `C_2|SweepRevokeAnchor`, `GOV|Demiurgoi` |

**Multi-transaction (`defpact`)** — `MTX|2|C_Inject`, `MTX|2|C_SweepRevokeAnchor`

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **capabilities** on chain only: `MTX-AQP|C>INJECT`
> - **functions** on chain only: `C_2|Inject`
> - **pacts** on chain only: `MTX|2|C_Inject`

**Capabilities** -- 9

`GOV`, `GOV|MTX-AQP_ADMIN`, `MTX-AQP|C>INJECT`, `MTX-AQP|C>SWEEP-REVOKE`, `P|DT`, `P|MTX-AQP|CALLER`, `P|MTX-AQP|REMOTE-GOV`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 16, grouped by what the prefix promises

*Derived reads* (1) — read and compute; no enforce

`URC_SweepTotalPresent`

*Point reads* (1) — one row or field by key

`P|UR_IMP`

*Validators* (1) — read and enforce; failure aborts

`P|UEV_IMC`

*Client entry* (2) — builds the bill; reachable only through Talos

`C_2|Inject`, `C_2|SweepRevokeAnchor`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*Internal writes* (1) — this module only; writes under a capability

`XI_SweepRecomputeWindow`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (2) — no known prefix -- worth asking why

`CT_Bar`, `CT_EmptyCumulator`
<!-- @end:module-page:MTX-AQP -->

## Traps

_To be written._
