# PureV31 — UNITY reaches chain

**Generated** by `python3 REPL/tools/_purev31.py --write`. Do not hand-edit the `NN_deploy.pact`
files; regenerate. `--check` diffs them against the sources and is how you know this folder is
not stale.

## The one thing that is different about this round

It deploys into **two namespaces with two different chain targets**, and the file numbering says
which is which:

| file | namespace | target | contents |
|---|---|---|---|
| `00_deploy.pact` | `stoa-ns` | **EVERY CHAIN** | `StoaPolicyV1`, `StoaAccountReaderV1`, `UnityMakerV1`, `UnityVestaVaultV1`, `UnityWrapV1`, the `UNITY` module, **and its eleven `create-table` calls, ACTIVE** |
| `01`–`14_deploy.pact` | `ouronet-ns` | **CHAIN 0 ONLY** | `DALOS` + the 22-module interface cascade + the `O-UI-FOURTEEN` AppRead |

Native Unity is a **coin**: balances, escrow and the volumetric fee exist on every chain, so
`UNITY` belongs on every chain. The Ouronet cake is chain 0. A transaction that mixed them would
be unexecutable in both directions — sent everywhere it deploys Ouronet twenty times; sent to
chain 0 it leaves Unity absent on nine chains while `coin` there is expected to mint it.

**The generated full chain DID mix them**, which is how this was noticed:
`Deploy/1_Pure/02_deploy.pact` carries UNITY's three interfaces, the `UNITY` module *and*
`02_IGNIS.pact` in one transaction. The planner bins by gas and bytes and has no concept of a
deploy target, so nothing was going to tell us. The seam is now **asserted** —
`_purev31.py::_check_seam` fails the build if any transaction contains both a `0_Stoa` source and
an Ouronet one, if there is not exactly one `stoa-ns` transaction, or if it is not first.

## RESOLVED 2026-11-22 — file 00 now loads on a chain with no Ouronet at all

This section used to say **BLOCKING**. It was: `UNITY` named seven `ouronet-ns` constructs, and
Pact resolves a module name when it **compiles**, so the module could not be deployed on the
nine non-home chains. Measured then, measured again now — these are the facts the fix had to
satisfy, kept because every one of them is a trap someone will re-enter:

```
chain  0:  ouronet-ns=OK   DALOS/PolicyV2 -> OK  DALOS-present
chain  1:  ouronet-ns=OK   DALOS/PolicyV2 -> ERR Cannot find module: ouronet-ns.OuronetPolicyV2
chain  2:  ouronet-ns=OK   DALOS/PolicyV2 -> ERR Cannot find module: ouronet-ns.OuronetPolicyV2
chain  5:  ouronet-ns=OK   DALOS/PolicyV2 -> ERR Cannot find module: ouronet-ns.OuronetPolicyV2
```

The `ouronet-ns` **namespace** is on every chain; its interfaces and modules are on chain 0
alone, because `OuronetPolicyV2` and `OuronetDalosV3` are declared *inside* `01_DALOS.pact`.
Every **Stoa**-side prerequisite — all four `stoa-ns` fungible interfaces, the master keysets,
`coin` — was already live on chain 5. Only Ouronet was ever missing.

### Three things that do NOT work, each verified rather than reasoned about

1. **Gating the call.** A reference reached only inside `(if (= chain-id "0") …)` still aborts
   the deploy: `Module ouronet-ns has no such member: DALOS`. There is no runtime check that
   can rescue a load-time name. *This is the one most likely to be tried again.*
2. **Commenting out the `implements` ("virtual implements").** UNITY loads without it and so do
   its consumers — then a consumer's `(ref:module{ouronet-ns.OuronetPolicyV2} stoa-ns.UNITY)`
   bind dies at **call** time: `Runtime typecheck failure, argument is modref, but expected
   type module{…}`. Conformance is checked on the **value**, not on whether the function names
   line up. All four sovereign consumers call exactly one thing on that modref — `P|A_AddIMP` —
   so every `P|A_DefineUnity` transaction would abort **after** a green deploy round.
3. **Splitting UNITY into UNITY + UNITY-UVV.** Rejected by the owner: cross-chain transfer needs
   the module byte-identical on every chain, and two bodies cannot be.

### What was done

| was | is | effect |
|---|---|---|
| `implements ouronet-ns.OuronetPolicyV2` | `implements stoa-ns.StoaPolicyV1` | a faithful 115-line mirror — 2 schemas, 8 functions, same field names — in a namespace that is on every chain |
| `ref-U|G::UEV_Any` ×2 | local `UEV_Any` + `UC_Try` | 8 lines copied; `U|G` **and** `OuronetGuardsV2` leave the dependency list entirely |
| `ouronet-ns.DALOS` ×3 | `(UR_UVV|Dalos)` — a **stored modref** typed `module{stoa-ns.StoaAccountReaderV1}` | a modref held in a table is a RUNTIME value; such a module loads with the implementing module absent (verified) |
| — | `DALOS` gains `(implements stoa-ns.StoaAccountReaderV1)` | what makes DALOS assignable to that slot. It already implemented `stoa-ns.gas-payer-v1`, so this is routine. `OuronetDalosV3` is untouched, so **nothing cascades** — DALOS simply redeploys |
| five UVV entrypoints ungated | `(UEV_UVV|ChainZero)` first | the nine parallel vaults become unwritable; same shape as `coin`'s `UEV_ChainZero` |

**UNITY now names zero `ouronet-ns` anything**, and loads before every Ouronet module rather
than after DALOS. The REPL load order was reversed to match — `deploy-stoa-interfaces.repl` then
`deploy-unity.repl` at the very top of `deploy-stage01.repl`.

**Why a stored modref rather than a parameter.** Passing DALOS in would also remove the
load-time name — but `UR_AccountGuard` decides who **owns** a claim and `UR_AccountStoa` decides
where it is **paid**. A caller-supplied module could answer both dishonestly. Registration is an
admin act under `GOV|STOA_MASTERS`.

**Why not ship `OuronetDalosV3` to the nine chains.** It would work, and it was declined
(owner, 2026-11-22): Ouronet declarations on chains that hold no Ouronet state is a boundary
blurred for one module's convenience. `StoaAccountReaderV1` declares the three functions
actually used — 3 lines against 262.

### One setup step this creates

`UNITY.A_UVV|RegisterDalos(ouronet-ns.DALOS)`. It is **step 1 of `15_setup.pact`**, not a
separate thing to remember — see that section.

## Order

Strictly `00` → `15`, and `15` is the SETUP transaction, not a deploy. **Do not infer the order from the old numbering** — it shifted when DALOS
joined and UNITY moved to the front.

| file | bytes | contents |
|---|---|---|
| `00` | 235,591 | `StoaPolicyV1` `StoaAccountReaderV1` `UnityMakerV1` `UnityVestaVaultV1` `UnityWrapV1` **`UNITY`** |
| `01` | 93,664 | `DALOS` |
| `02` | 318,243 | `TFT` `StoaLiquidStakingV4` `LIQUID` `OUROBOROS` `TS01-A` `TalosStageOne_ClientTwoV6` `TS01-C2` |
| `03` | 290,848 | `TS01-C3` `INFO-ONE` |
| `04` | 97,143 | `AOZ` `DEMIPAD` |
| `05` | 345,992 | `AcquisitionScoresV9` `AQP-SCORE` |
| `06` | 254,661 | `AQP-POOL` |
| `07` | 325,169 | `RPS` |
| `08` | 46,714 | `AQP-RPSC` |
| `09` | 316,429 | `AQP-FVT` |
| `10` | 281,522 | `AQP-VCT` `MTX-AQP` `AQP-DSA` |
| `11` | 209,878 | `TalosStageTwo_ClientThreeV10` `TS02-C3` |
| `12` | 34,470 | `DEMIPAD-SPARK` |
| `13` | 148,731 | `AcquisitionPoolBootV3` `AQP-BOOT` |
| `14` | 90,335 | `DSP` `O-UI-FOURTEEN` |
| `15` | 6,807 | **SETUP** — six state-writing calls, ~51,563 gas, three signers. Not a deploy. |

Three constraints that are not just convention:

1. **`00` before `01`.** `DALOS` implements `stoa-ns.StoaAccountReaderV1`, which `00` deploys.
   This edge is new, and it is the reason `00` is no longer merely "first by preference".
2. **`00` before `02`.** `02` carries `TFT` and `LIQUID`, which name `UnityWrapV1`.
3. **`05` (AQP-SCORE) before `11` (TS02-C3) before `13` (AQP-BOOT).** The usual Stage-2 order;
   `break_before` in the round entry pins every boundary above so the packer cannot re-flow it.

`05_deploy.pact` is **345,992 bytes**, just over the 345,000 advisory cap. It is `AQP-SCORE`
alone and a module cannot be split, so this is the known unavoidable-oversize case the cap
documents — same as `05_FVT` and `02_SCORE` in earlier rounds.

**`01` is DALOS and it is 93,664 bytes, not the 107,728 of its source.** The round ships it in
upgrade mode, which strips the `create-table` forms; that is correct for a module already on
chain and is why the figure looks short.

## `15_setup.pact` — the six state-writing steps, as ONE transaction

**It is GENERATED, like every other file here.** It used to be prose in this README under a
heading that began *"Not generated"*, which is how a required step becomes an optional one.

Files `00`–`14` deploy modules; not one of them writes a row. The six calls below are all rows —
a stored modref, four inter-module policy entries, a token definition — and **a round that lands
without them deploys clean and does not work.** Nothing reports that: every module is present,
every signature checks out, and then `XB_UVV|Sync` aborts on `row not found`, every
wrapped-Unity transfer aborts for want of TFT's IMP row, and there is no Unity DPTF at all.

| # | call | why |
|---|---|---|
| 1 | `stoa-ns.UNITY.A_UVV\|RegisterDalos(ouronet-ns.DALOS)` | the stored DALOS handle |
| 2 | `ouronet-ns.TFT.P\|A_DefineUnity` | `XE_SettleWrappedFee` — the burned fee's backing |
| 3 | `ouronet-ns.LIQUID.P\|A_DefineUnity` | `XE_WrapDeposit` / `XE_UnwrapWithdraw` — the peg |
| 4 | `ouronet-ns.TS02-C3.P\|A_DefineUnity` | `XE_UVV\|LinkScore` — the link orchestrator |
| 5 | `ouronet-ns.AQP-SCORE.P\|A_DefineUnity` | `XB_UVV\|Sync` — the score pusher |
| 6 | issue the Unity DPTF, volumetric fee, lock, write `unity-id` | the wrapper |

### One transaction, not six — measured

**51,563 gas of 2,000,000** (REPL table model, 2026-11-22): step 1 is **619**, steps 2–5 are
**6,498**, step 6 is **44,446**. At 2.6% of a block there is no reason to split it, and three
reasons not to — it is **atomic**, so there is no half-configured state to diagnose; the
**order cannot be got wrong** by a human sending things out of sequence; and it is **one signing
ceremony** rather than six.

### What must sign it — three signers, the only real cost of combining

| signer | for |
|---|---|
| a **STOA MASTER** | steps 1–5. `UNITY` gates `A_UVV\|RegisterDalos` and `P\|A_AddIMP` on `GOV\|STOA_MASTERS`, which Ouronet does not hold. None of the four `P\|A_DefineUnity` functions holds a capability of its own, so this is all they need. |
| the **Ouronet patron** | step 6 — owns the Unity DPTF |
| the **KDA payer** | step 6 — the usage-price split, **four** `coin.TRANSFER` capabilities |
| **DALOS module admin** | step 6 — `acquire-module-admin`; `unity-id` has no setter |

### The patron is transaction DATA, not a literal

```
"patron" : <the Ouronet account that will own the Unity DPTF>
```

The REPL runbook writes `KST.ANHD`, and **`KST` is a fixture module defined inside
`REPL/Stage_01/[0.0]_Starter.repl`** — it does not exist on chain and its address is a sandbox
value. Baking that in would issue the token to an account nobody controls.

### What the generator checks that no diff could

A deploy file is diffed against the module it carries, so a renamed function surfaces as a stale
artefact. **`15_setup.pact` calls across modules by name**, and a rename on the other side leaves
a file that regenerates identically, passes every diff, and aborts when sent. So
`_purev31.py::_check_setup_calls` resolves all **nine** `(defun …)` it depends on and is fatal on
a miss. Negative-tested against a renamed function and a deleted file.

### 1 — why the DALOS handle is a transaction at all

UNITY must be byte-identical on all ten chains, and Pact resolves a module NAME when it
compiles — so `ouronet-ns.DALOS` written in the module body is fatal at load on the nine chains
that have no DALOS, and **gating the call does not help**. UNITY therefore holds a stored
modref: the TYPE (`module{stoa-ns.StoaAccountReaderV1}`) resolves everywhere, and the VALUE is
a table row written once, on chain 0, by a transaction — where the literal `ouronet-ns.DALOS`
resolves perfectly well, because transaction code is compiled on the chain it runs on.

**Only two paths need it:** `XB_UVV|Sync` (DALOS says whether the account is real) and
`C_UVV|Collect` (ownership, and the payout address). `XE_UVV|LinkScore` does **not** —
so a vault can be linked before the handle exists.

### 2-5 — why the policy rows are four and not three

| module | why it needs a row on UNITY's ordinary IMC chain |
|---|---|
| `TFT` | `XE_SettleWrappedFee` — the burned wrapped fee's native backing |
| `LIQUID` | `XE_WrapDeposit` / `XE_UnwrapWithdraw` — the peg |
| `TS02-C3` | `XE_UVV\|LinkScore` — the link orchestrator |
| `AQP-SCORE` | `XB_UVV\|Sync` — the score pusher |

AQP-SCORE needs its own row: `P|UEV_IMC` is depth-invariant, so the Talos guard covers an
ordinary stake — but a `defpact` step arrives with an EMPTY capability scope, and MTX-AQP's
inject defpact reaches the same choke point.

UNITY gates `P|A_AddIMP` on `GOV|STOA_MASTERS`, which Ouronet does not hold. That is why these
are separate transactions rather than folded into each module's `P|A_Define`.

### 6 — the Unity DPTF: issue it, then WRAP into it. Never mint.

The token itself is Ouronet state, not a module: a `C_IssueTrueFungible`, the `unity-id` write
to `DALOS|PropertiesTable`, `C_SetFee -1.0` (VOLUMETRIC), `C_DonateFees`, `C_ToggleFee true`,
`C_ToggleFeeLock true`. **Precision 12**, matching native Unity — a wrapper with more decimals
than its backing can hold a balance that cannot be redeemed.

**It must come last, and the reason is a measured failure.** `TFT::XI_CreditPrimaryFee` burns a
Unity fee and then calls `UNITY::XE_SettleWrappedFee`, which debits the wrap konto. A Unity DPTF
whose supply was MINTED rather than wrapped has no backing, so every transfer of it aborts —
thirteen suites went red proving exactly that. So the rule is: **the Unity DPTF's supply comes
only from `C_WrapUnity`.** Issue it, then wrap into it; never mint.

Until step 6 runs the branch is inert rather than broken: `UR_UnityID` returns BAR, which
matches no token, so every other DPTF's fee path is untouched.

## Explicitly not in this round

- **`coin`.** Unchanged, owner deferred 2026-11-21. `coin.coinbase` still does not call
  `XE_Mint`, so **no Unity is emitted by this round.** It stands the machinery up; it does not
  start the emission.
- The pre-existing `BLOODSHED-*` / `NOSFERATU` / `AQP-FVT` shape drift that
  `_livemodules.py --diff` also reports. Older than this work; not swept in.
- `A_SealImp`. Irreversible, and for the **critical chain only** — it does not freeze the score
  pusher or the link orchestrator, which ride the ordinary chain. Send it when the mint wiring is
  confirmed; there is no ordering trap.

## After the round lands — three entries must come OUT

Each of these is **wrong in the dangerous direction** once the chain has the round, and none of
them fails loudly on its own:

1. **`NEW_MODULES` in `_deploybundle.py`** — empty it. It is what keeps UNITY's ten
   `create-table` calls ACTIVE. Once UNITY is on chain those calls abort every transaction
   carrying it. (`_livetables.py --probe` returns *inconclusive* for a table whose module is
   absent, which is why this is a pin and not a probe result; after the deploy the probe can
   answer and the suppression becomes correct.)
2. **The nine `LIVE_INTERFACES` pins added for V31** stay — pinning is how a landed interface is
   recorded. But **the five bumped interfaces must be ADDED**: `AcquisitionScoresV9`,
   `TalosStageTwo_ClientThreeV10`, `AcquisitionPoolBootV3`, `StoaLiquidStakingV4`,
   `TalosStageOne_ClientTwoV6`. Forgetting this is what leaves the *next* round's co-hosted
   interfaces unpinned — it has happened three times.
3. **`SHIPPED.json`** — written by `python3 REPL/tools/_liveinterfaces.py --seal`, and only after
   the chain confirms every interface is live. `--check` skips a sealed round, because after a
   deploy all its interfaces are live, which is indistinguishable from a round whose bumps were
   forgotten.

Then `python3 REPL/tools/_registrylive.py --record`, which asks the chain and dates the registry
snapshot.
