# UNITY

> **PROSE NOT YET WRITTEN.** This page currently carries only its generated
> enumeration. What this module is *for*, how it works and what has bitten
> people are written by hand and are missing.

## What it is for

_To be written._

## Where it sits

_To be written._

## What it owns, and what it exposes

<!-- @generated:module-page:UNITY -->
**On chain**

| | |
|---|---|
| module hash | `Gs9S3tzD1EZvrcFNpAdUel4devrytWjC6ivhneWBAO8` |
| deployed size | 197,198 characters |
| implements | `StoaPolicyV1`, `fungible-v1`, `fungible-xchain-v1`, `stoic-fungible-v1`, `stoic-bulk-fungible-v2`, `UnityMakerV1`, `UnityVestaVaultV1`, `UnityWrapV1` |
| repository source | `0_Stoa/unity/01_UNITY.pact` |

**Tables it owns** — 11

`LocalSupply`, `P|MT`, `P|T`, `UNITY|CriticalIMP`, `UNITY|FeeTally`, `UNITY|SealTable`, `UVV|Dalos`, `UVV|Epoch`, `UVV|Vault`, `UVV|VaultUser`, `coin-table`

**Schemas** — 8

`UVV|DalosSchema`, `UVV|EpochSchema`, `UVV|UserSchema`, `UVV|VaultSchema`, `UnityFeeTallySchema`, `UnitySealSchema`, `coin-schema`, `crosschain-schema`

**Capabilities** — 25

`BULK_TRANSFER_DETAIL`, `BULK_TRANSFER_DETAIL_ANEW`, `BULK_TRANSFER_DETAIL_HYBRID`, `BULK|X>SPEND`, `CREDIT`, `DEBIT`, `GOVERNANCE`, `GOV|STOA_MASTERS`, `ROTATE`, `SECURE`, `TRANSFER`, `TRANSFER_BULK`, `TRANSFER_XCHAIN`, `TRANSFER_XCHAIN_RECD`, `TRANSMIT`, `TRANSMIT_BULK`, `UNITY|ESCROW`, `UNITY|WRAP`, `UNITY|XE>MINT`, `UPDATE-LOCAL-SUPPLY`, `UVV|COLLECT`, `UVV|INJECT`, `UVV|NATIVE-AUTOMATIC`, `UVV|SYNC`, `X_TRANSFER`

**Functions** — 152, grouped by what their prefix promises

| family | n | the promise | names |
|---|---:|---|---|
| `URH_` heavy reads | 1 | a scan -- expensive by construction | `URH_UnitySupplyAudit` |
| `URC_` derived reads | 1 | read and derive; no enforce | `URC_Emissions` |
| `UEV_` validators | 18 | read and enforce; may abort the transaction | `UEV_Account`, `UEV_AcrossChainID`, `UEV_Amount`, `UEV_Any`, `UEV_BulkFoldAmounts`, `UEV_BulkListShape` …+12 |
| `UDC_` constructors | 3 | named object constructors | `UDC_AccountData`, `UDC_AccountDetails`, `UDC_AcrossData` |
| `UCx_` pure compute (auxiliary) | 3 | a private helper of the function above it | `UCx_UnityLevel`, `UCx_UnityRunStep`, `UCx_UnityVolumetricPermile` |
| `UC_` pure compute | 18 | arguments only -- no reads, no enforce | `UC_CheckReserved`, `UC_Try`, `UC_UnityBlockTotal`, `UC_UnityBulkFees`, `UC_UnityEmission`, `UC_UnityEraDust` …+12 |
| `UR_` readers | 11 | table reads; no enforce, no writes | `UR_Balance`, `UR_BulkHybridTotal`, `UR_BulkTotal`, `UR_CriticalImpSealed`, `UR_Details`, `UR_Guard` …+5 |
| `CAP_` ownership gates | 1 | account-ownership enforcement | `CAP_Account` |
| `WI_` writers (insert) | 1 | one write site each | `WI_CoinTable` |
| `WW_` writers (upsert) | 6 | one write site each | `WW_CoinTable`, `WW_CriticalIMP`, `WW_FeeTally`, `WW_ImpChain`, `WW_LocalSupply`, `WW_SealTable` |
| `XI_` protected (internal) | 11 | this module only | `XI_BulkCreditAnew`, `XI_BulkCreditExisting`, `XI_BulkSpend`, `XI_BulkSpendHybrid`, `XI_Credit`, `XI_Debit` …+5 |
| `XE_` protected (external) | 4 | for other modules; opens with the IMC gate | `XE_Mint`, `XE_SettleWrappedFee`, `XE_UnwrapWithdraw`, `XE_WrapDeposit` |
| `A_` admin | 1 | admin-key mutations | `A_SealImp` |
| `C_` client | 13 | reached via Talos, never called directly | `C_BulkTransfer`, `C_BulkTransferAnew`, `C_BulkTransmit`, `C_BulkTransmitAnew`, `C_CreateAccount`, `C_HybridBulkTransmit` …+7 |
| `P|` policy | 12 | inter-module authorisation | `P|A_Add`, `P|A_AddCriticalIMP`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP` …+6 |
| *(unclassified)* | 48 | carries no StoicSyntax prefix | `A_UVV|EjectScore`, `A_UVV|RegisterDalos`, `C_UVV|Collect`, `C_UVV|Inject`, `CoinSupplyKey`, `TRANSFER-mgr` …+42 |

**Multi-transaction (`defpact`)** — `transfer-crosschain`, `transfer-crosschain-routed`

> **The repository differs from what is deployed.** Everything above describes the CHAIN, which is what a caller actually reaches. The difference is stated rather than resolved:
>
> - **capabilities** on chain only: `BULK_TRANSFER_DETAIL`, `BULK_TRANSFER_DETAIL_ANEW`, `BULK_TRANSFER_DETAIL_HYBRID`, `BULK|X>SPEND`, `TRANSFER`, `TRANSFER_BULK`, `TRANSFER_XCHAIN`, `TRANSFER_XCHAIN_RECD`
> - **capabilities** in the repository only: `BULK_TRANSFER_DETAIL:bool`, `BULK_TRANSFER_DETAIL_ANEW:bool`, `BULK_TRANSFER_DETAIL_HYBRID:bool`, `BULK|X>SPEND:bool`, `TRANSFER:bool`, `TRANSFER_BULK:bool`, `TRANSFER_XCHAIN:bool`, `TRANSFER_XCHAIN_RECD:bool`
> - **functions** in the repository only: `UR_ChainIds`, `UR_GuardOrSupplied`, `XE_MintBlock`, `XI_MintTo`

**Capabilities** -- 25

`BULK_TRANSFER_DETAIL`, `BULK_TRANSFER_DETAIL_ANEW`, `BULK_TRANSFER_DETAIL_HYBRID`, `BULK|X>SPEND`, `CREDIT`, `DEBIT`, `GOVERNANCE`, `GOV|STOA_MASTERS`, `ROTATE`, `SECURE`, `TRANSFER`, `TRANSFER_BULK`, `TRANSFER_XCHAIN`, `TRANSFER_XCHAIN_RECD`, `TRANSMIT`, `TRANSMIT_BULK`, `UNITY|ESCROW`, `UNITY|WRAP`, `UNITY|XE>MINT`, `UPDATE-LOCAL-SUPPLY`, `UVV|COLLECT`, `UVV|INJECT`, `UVV|NATIVE-AUTOMATIC`, `UVV|SYNC`, `X_TRANSFER`

**Functions** -- 152, grouped by what the prefix promises

*Heavy reads* (2) — scan a table -- OFF the execution path, cost grows with data

`URH_UVV|ScoreAudit`, `URH_UnitySupplyAudit`

*Derived reads* (4) — read and compute; no enforce

`URC_Emissions`, `URC_UVV|CeilingRps`, `URC_UVV|Claimable`, `URC_UVV|ClaimableExact`

*Point reads* (26) — one row or field by key

`P|UR_CriticalIMP`, `P|UR_IMP`, `UR_Balance`, `UR_BulkHybridTotal`, `UR_BulkTotal`, `UR_CriticalImpSealed`, `UR_Details`, `UR_Guard`, `UR_LocalCoinSupply`, `UR_Precision`, `UR_UVV|Dalos`, `UR_UVV|EpochCloseRps`, `UR_UVV|IzScoreCritical`, `UR_UVV|ScoreId`, `UR_UVV|User`, `UR_UVV|UserLastRps`, `UR_UVV|UserPending`, `UR_UVV|UserScore`, `UR_UVV|Vault`, `UR_UVV|VaultRps`, `UR_UVV|VaultScore`, `UR_UVV|VaultSupply`, `UR_UVV|ZombieRewards`, `UR_UnityEscrowBalance`, `UR_UnityFeeInjected`, `UR_UnityFeeTally`

*Validators* (21) — read and enforce; failure aborts

`P|UEV_IMC`, `P|UEV_IMC-Critical`, `UEV_Account`, `UEV_AcrossChainID`, `UEV_Amount`, `UEV_Any`, `UEV_BulkFoldAmounts`, `UEV_BulkListShape`, `UEV_BulkReceiversNotSender`, `UEV_BulkUniqueReceivers`, `UEV_BulkValidateReceivers`, `UEV_ChainZero`, `UEV_CoinPrecision`, `UEV_IzAccount`, `UEV_MngAmount`, `UEV_PureRotate`, `UEV_Reserved`, `UEV_Rotate`, `UEV_SenderWithReceiver`, `UEV_SufficientBalance`, `UEV_UVV|ChainZero`

*Constructors* (5) — build objects

`UDC_AccountData`, `UDC_AccountDetails`, `UDC_AcrossData`, `UDC_UVV|UserData`, `UDC_UVV|VaultData`

*Pure compute* (18) — arguments only; no reads, no enforce

`UC_CheckReserved`, `UC_Try`, `UC_UnityBlockTotal`, `UC_UnityBulkFees`, `UC_UnityEmission`, `UC_UnityEraDust`, `UC_UnityEraIndex`, `UC_UnityGeometricHeight`, `UC_UnityIndex`, `UC_UnityIzEraEnd`, `UC_UnityIzEraSeed`, `UC_UnityIzHomeChain`, `UC_UnityLocate`, `UC_UnityNetAmounts`, `UC_UnityPremine`, `UC_UnityTransferFee`, `UC_UnityVolumetricTax`, `UC_UnityWedgeValue`

*Ownership checks* (1) — account-ownership enforcement

`CAP_Account`

*Client entry* (15) — builds the bill; reachable only through Talos

`C_BulkTransfer`, `C_BulkTransferAnew`, `C_BulkTransmit`, `C_BulkTransmitAnew`, `C_CreateAccount`, `C_HybridBulkTransmit`, `C_RotateAccount`, `C_Transfer`, `C_TransferAcross`, `C_TransferAcrossRouted`, `C_TransferAnew`, `C_Transmit`, `C_TransmitAnew`, `C_UVV|Collect`, `C_UVV|Inject`

*Admin* (9) — admin-key mutations

`A_SealImp`, `A_UVV|EjectScore`, `A_UVV|RegisterDalos`, `P|A_Add`, `P|A_AddCriticalIMP`, `P|A_AddIMP`, `P|A_Define`, `P|A_RemoveIMP`, `P|A_SetIMP`

*External entry* (5) — callable by other modules only

`XE_Mint`, `XE_SettleWrappedFee`, `XE_UVV|LinkScore`, `XE_UnwrapWithdraw`, `XE_WrapDeposit`

*Internal + external* (1) — callable both ways

`XB_UVV|Sync`

*Internal writes* (15) — this module only; writes under a capability

`XI_BulkCreditAnew`, `XI_BulkCreditExisting`, `XI_BulkSpend`, `XI_BulkSpendHybrid`, `XI_Credit`, `XI_Debit`, `XI_UVV|Inject`, `XI_UVV|Receive`, `XI_UVV|SetScore`, `XI_UVV|Settle`, `XI_UnityDepart`, `XI_UnityEscrowAccrue`, `XI_UnityEscrowDrain`, `XI_UnitySettleFee`, `XI_UnitySpend`

*Policy* (2) — inter-module authorisation

`P|Info`, `P|UR`

*Unclassified* (28) — no known prefix -- worth asking why

`CoinSupplyKey`, `TRANSFER-mgr`, `TRANSFER_BULK-mgr`, `TRANSFER_XCHAIN-mgr`, `UCx_UnityLevel`, `UCx_UnityRunStep`, `UCx_UnityVolumetricPermile`, `WI_CoinTable`, `WU_CoinTable|Balance`, `WU_CoinTable|Guard`, `WW_CoinTable`, `WW_CriticalIMP`, `WW_FeeTally`, `WW_ImpChain`, `WW_LocalSupply`, `WW_SealTable`, `WW_UVV|Epoch`, `WW_UVV|User`, `WW_UVV|Vault`, `X_UpdateLocalSupply`, `create-account`, `details`, `enforce-unit`, `get-balance`, `precision`, `rotate`, `transfer`, `transfer-create`
<!-- @end:module-page:UNITY -->

## Traps

_To be written._
