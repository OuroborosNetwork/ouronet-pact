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
| module hash | `nL1QeJJlkJoY8iHft3jTJLuYxcdY05GsQKqHyfpK_ng` |
| deployed size | 21,758 characters |
| implements | `OuronetPolicyV2`, `AcquisitionDominanceV3` |
| repository source | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact` |

**Tables it owns** — 4

`DOM|T|Epoch`, `DOM|T|Mint`, `P|MT`, `P|T`

**Capabilities** — 7

`DOM|XE>BUMP-MINT`, `DOM|XE>WRITE-EPOCH`, `GOV`, `GOV|DOM_ADMIN`, `P|DOM|CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** — 49, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URHC_` heavy derived reads | 3 | a scan, then derivation | `URHC_BelowShare`, `URHC_SumMemberBaseScores`, `URHC_SumMemberBoostedScores` |
| `URH_` heavy reads | 1 | a scan -- expensive by construction | `URH_EpochWindow` |
| `URC_` derived reads | 10 | read and derive; no enforce | `URC_EliteBearer`, `URC_MintExpansion`, `URC_ScoreBoostedTotal`, `URC_ScoreEntityUserBaseWeight`, `URC_ScoreEntityUserBoostedWeight`, `URC_TripletUserBaseSum` …+4 |
| `UCv_` pure compute (validating) | 3 | compute with an intrinsic guard | `UCv_DominanceBaseThreshold`, `UCv_FrozenMultiplier`, `UCv_SleepingMultiplier` |
| `UCk_` pure compute (key) | 1 | builds a composite table key | `UCk_Epoch` |
| `UC_` pure compute | 7 | arguments only -- no reads, no enforce | `UC_BelowFromEpochs`, `UC_DominanceCap`, `UC_DominanceDebFactor`, `UC_DominanceScalar`, `UC_EliteMultiplier`, `UC_EpochRowCap` …+1 |
| `UR_` readers | 7 | table reads; no enforce, no writes | `UR_Epoch`, `UR_EpochRpsAfter`, `UR_Mint`, `UR_MintAboveMinted`, `UR_MintBasePaid`, `UR_MintBelowMinted` …+1 |
| `WI_` writers (insert) | 2 | one write site each | `WI_Epoch`, `WI_Mint` |
| `XE_` protected (external) | 2 | for other modules; opens with the IMC gate | `XE_BumpMint`, `XE_WriteEpoch` |
| `P|` policy | 9 | inter-module authorisation | `P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`, `P|Info` …+3 |
| *(unclassified)* | 4 | carries no StoicSyntax prefix | `CT_Bar`, `GOV|Demiurgoi`, `UDC_DOM|Epoch`, `UDC_DOM|Mint` |

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **schemas** in the repository only: `DOM|Epoch`, `DOM|Mint`
> - **functions** on chain only: `URHC_BelowShare`, `URHC_SumMemberBaseScores`, `URHC_SumMemberBoostedScores`, `URH_EpochWindow`
> - **functions** in the repository only: `URC_BelowShare`, `URC_EpochWindow`, `URC_SumMemberBaseScores`, `URC_SumMemberBoostedScores`

**Capabilities** -- 7

`DOM|XE>BUMP-MINT`, `DOM|XE>WRITE-EPOCH`, `GOV`, `GOV|DOM_ADMIN`, `P|DOM|CALLER`, `P|SECURE-CALLER`, `SECURE`

**Functions** -- 49, grouped by what the prefix promises

*Heavy derived reads* (3) — scan and derive -- OFF the execution path

`URHC_BelowShare`, `URHC_SumMemberBaseScores`, `URHC_SumMemberBoostedScores`

*Heavy reads* (1) — scan a table -- OFF the execution path, cost grows with data

`URH_EpochWindow`

*Derived reads* (10) — read and compute; no enforce

`URC_EliteBearer`, `URC_MintExpansion`, `URC_ScoreBoostedTotal`, `URC_ScoreEntityUserBaseWeight`, `URC_ScoreEntityUserBoostedWeight`, `URC_TripletUserBaseSum`, `URC_TripletUserBoostedSum`, `URC_UserDominanceFactor`, `URC_UserEliteMultiplier`, `URC_UserScoreBoostedTotal`

*Point reads* (8) — one row or field by key

`P|UR_IMP`, `UR_Epoch`, `UR_EpochRpsAfter`, `UR_Mint`, `UR_MintAboveMinted`, `UR_MintBasePaid`, `UR_MintBelowMinted`, `UR_MintBonusMinted`

*Validators* (1) — read and enforce; failure aborts

`P|UEV_IMC`

*Constructors* (2) — build objects

`UDC_DOM|Epoch`, `UDC_DOM|Mint`

*Pure compute (guarded)* (3) — compute with a guard intrinsic to the computation

`UCv_DominanceBaseThreshold`, `UCv_FrozenMultiplier`, `UCv_SleepingMultiplier`

*Pure compute* (7) — arguments only; no reads, no enforce

`UC_BelowFromEpochs`, `UC_DominanceCap`, `UC_DominanceDebFactor`, `UC_DominanceScalar`, `UC_EliteMultiplier`, `UC_EpochRowCap`, `UC_MaxSleepYears`

*Admin* (5) — admin-key mutations

`P|A_Add`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (2) — callable by other modules only

`XE_BumpMint`, `XE_WriteEpoch`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Governance* (1) — keysets and protocol constants

`GOV|Demiurgoi`

*Unclassified* (4) — no known prefix -- worth asking why

`CT_Bar`, `UCk_Epoch`, `WI_Epoch`, `WI_Mint`
<!-- @end:module-page:AQP-DOM -->

## Traps

_To be written._
