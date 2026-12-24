# ELITE

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:ELITE -->
**On chain**

| | |
|---|---|
| module hash | `A2QkL0ucNNV1WZxQMSSX72WwRyLkaDgMdMsLn1t1rGM` |
| deployed size | 9,900 characters |
| implements | `OuronetPolicyV2`, `EliteV3` |
| repository source | `1_SOVEREIGN/STAGE_01/2_Core/07_ELITE.pact` |

**Tables it owns** — 3

`ELITE|T|Orchestration`, `P|MT`, `P|T`

**Schemas** — 1

`ELITE|Orchestration`

**Capabilities** — 5

`GOV`, `GOV|ELITE_ADMIN`, `P|ELITE|CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 19, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URC_` derived reads | 3 | read and derive; no enforce | `URC_DebWouldMove`, `URC_EliteAurynzSupply`, `URC_IzIdEA` |
| `UR_` readers | 1 | table reads; no enforce, no writes | `UR_OrchestrationLive` |
| `XE_` protected (external) | 2 | for other modules; opens with the IMC gate | `XE_UpdateElite`, `XE_UpdateEliteSingle` |
| `A_` admin | 1 | admin-key mutations | `A_SetOrchestrationLive` |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 3 | carries no StoicSyntax prefix | `CT_Bar`, `CT_Namespace`, `GOV|Demiurgoi` |

> Repository and chain agree on every declared shape.

**Capabilities** -- 5

`GOV`, `GOV|ELITE_ADMIN`, `P|ELITE|CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 19, grouped by what the prefix promises

*Derived reads* (3) — read and compute; no enforce

`URC_DebWouldMove`, `URC_EliteAurynzSupply`, `URC_IzIdEA`

*Point reads* (2) — one row or field by key

`P|UR_IMP`, `UR_OrchestrationLive`

*Validators* (1) — read and enforce; failure aborts

`P|UEV_IMC`

*Admin* (6) — admin-key mutations

`A_SetOrchestrationLive`, `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (2) — callable by other modules only

`XE_UpdateElite`, `XE_UpdateEliteSingle`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (2) — no known prefix -- worth asking why

`CT_Bar`, `CT_Namespace`
<!-- @end:module-page:ELITE -->

## Traps

_To be written._
