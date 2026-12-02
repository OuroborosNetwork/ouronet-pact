# AQP-DOM

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:AQP-DOM -->
**On chain**

| | |
|---|---|
| module hash | `lbxspwV8P4caEs0fiRau_qtvSn7_GDycypEFByUW3aQ` |
| deployed size | 31,610 characters |
| implements | `OuronetPolicyV2`, `AcquisitionDominanceV1` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact` |

**Tables it owns** — 3

`DOM|T|Epoch`, `P|MT`, `P|T`

**Capabilities** — 6

`DOM|XE>WRITE-EPOCH`, `GOV`, `GOV|DOM_ADMIN`, `P|DOM|CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 29, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URHC_` heavy derived reads | 2 | a scan, then derivation | `URHC_BelowShare`, `URHC_SumMemberBaseScores` |
| `URH_` heavy reads | 1 | a scan -- expensive by construction | `URH_EpochWindow` |
| `URC_` derived reads | 3 | read and derive; no enforce | `URC_ScoreEntityUserBaseWeight`, `URC_TripletUserBaseSum`, `URC_UserTierFactor` |
| `UCv_` pure compute (validating) | 3 | compute with an intrinsic guard | `UCv_DominanceBaseThreshold`, `UCv_FrozenMultiplier`, `UCv_SleepingMultiplier` |
| `UCk_` pure compute (key) | 1 | builds a composite table key | `UCk_Epoch` |
| `UC_` pure compute | 4 | arguments only -- no reads, no enforce | `UC_BelowFromEpochs`, `UC_DominanceScalar`, `UC_DominanceTierFactor`, `UC_MaxSleepYears` |
| `UR_` readers | 2 | table reads; no enforce, no writes | `UR_Epoch`, `UR_EpochRpsAfter` |
| `WI_` writers (insert) | 1 | one write site each | `WI_Epoch` |
| `XE_` protected (external) | 1 | for other modules; opens with the IMC gate | `XE_WriteEpoch` |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 2 | carries no StoicSyntax prefix | `GOV|Demiurgoi`, `UDC_DOM|Epoch` |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **schemas** in the repository only: `DOM|Epoch`, `DOM|Mint`
> - **tables** in the repository only: `DOM|T|Mint`
> - **capabilities** in the repository only: `DOM|XE>BUMP-MINT`
> - **functions** on chain only: `UC_DominanceTierFactor`, `URC_UserTierFactor`
> - **functions** in the repository only: `CT_Bar`, `UC_DominanceDebFactor`, `UC_EliteMultiplier`, `UDC_DOM|Mint`, `URC_EliteBearer`, `URC_MintExpansion`, `URC_UserDominanceFactor`, `URC_UserEliteMultiplier`

**Capabilities** -- 6

`DOM|XE>WRITE-EPOCH`, `GOV`, `GOV|DOM_ADMIN`, `P|DOM|CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 29, grouped by what the prefix promises

*Heavy derived reads* (2) — scan and derive -- OFF the execution path

`URHC_BelowShare`, `URHC_SumMemberBaseScores`

*Heavy reads* (1) — scan a table -- OFF the execution path, cost grows with data

`URH_EpochWindow`

*Derived reads* (3) — read and compute; no enforce

`URC_ScoreEntityUserBaseWeight`, `URC_TripletUserBaseSum`, `URC_UserTierFactor`

*Point reads* (3) — one row or field by key

`P|UR_IMP`, `UR_Epoch`, `UR_EpochRpsAfter`

*Validators* (1) — read and enforce; failure aborts

`P|UEV_IMC`

*Constructors* (1) — build objects

`UDC_DOM|Epoch`

*Pure compute (guarded)* (3) — compute with a guard intrinsic to the computation

`UCv_DominanceBaseThreshold`, `UCv_FrozenMultiplier`, `UCv_SleepingMultiplier`

*Pure compute* (4) — arguments only; no reads, no enforce

`UC_BelowFromEpochs`, `UC_DominanceScalar`, `UC_DominanceTierFactor`, `UC_MaxSleepYears`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (1) — callable by other modules only

`XE_WriteEpoch`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (2) — no known prefix -- worth asking why

`UCk_Epoch`, `WI_Epoch`
<!-- @end:module-page:AQP-DOM -->

## Traps

_To be written._
