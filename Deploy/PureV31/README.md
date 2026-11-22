# PureV31 — UNITY reaches chain

**Generated** by `python3 REPL/tools/_purev31.py --write`. Do not hand-edit the `NN_deploy.pact`
files; regenerate. `--check` diffs them against the sources and is how you know this folder is
not stale.

## The one thing that is different about this round

It deploys into **two namespaces with two different chain targets**, and the file numbering says
which is which:

| file | namespace | target | contents |
|---|---|---|---|
| `00_deploy.pact` | `stoa-ns` | **EVERY CHAIN** | `UnityMakerV1`, `UnityVestaVaultV1`, `UnityWrapV1`, the `UNITY` module, **and its ten `create-table` calls, ACTIVE** |
| `01`–`13_deploy.pact` | `ouronet-ns` | **CHAIN 0 ONLY** | the 22-module interface cascade + the `O-UI-FOURTEEN` AppRead |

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

## BLOCKING, and it is about `0_Stoa/unity/01_UNITY.pact`, not about this folder

**File 00 cannot load on a chain that does not already have part of Ouronet.** Measured, not
reasoned about — loading the Stoa sandbox and then UNITY alone:

```
../0_Stoa/unity/01_UNITY.pact:3:0: Cannot find module:  ouronet-ns.OuronetPolicyV2
```

UNITY names seven `ouronet-ns` constructs, and Pact resolves a module reference at **load** time:

| named | what for | kind |
|---|---|---|
| `ouronet-ns.OuronetPolicyV2` (`P\|S`, `P\|MS`) | schema types of `P\|T`, `P\|MT`, `UNITY\|CriticalIMP` | interface |
| `ouronet-ns.OuronetGuardsV2` + `ouronet-ns.U\|G` | `UEV_Any` in `P\|UEV_IMC` and `P\|UEV_IMC-Critical` | **module** |
| `ouronet-ns.OuronetDalosV3` + `ouronet-ns.DALOS` | `UR_AccountGuard` / `UR_AccountStoa` in `UVV\|COLLECT`, `UVV\|SYNC`, `C_UVV\|Collect` | **module** |

And `OuronetPolicyV2` and `OuronetDalosV3` are both declared **inside `01_DALOS.pact`**, so they
cannot ship without the DALOS module, which in turn names six Stage-1 utilities. The honest size
of "make file 00 loadable on all twenty chains" as the code stands today:

```
13 Stage-1 utilities    215,809 B
01_DALOS.pact           107,728 B
UNITY + 3 interfaces    213,178 B
                      -----------
                        536,715 B   x 9 non-home chains
```

That is nine independent DALOS account registries, which is certainly not the intent.

MEASURED 2026-11-22, because this block first said "x 20 chains": StoaChain has **TEN** chains,
`0`-`9`, per `node2.stoachain.com/info` -- and `coin.VALID_CHAIN_IDS` agrees
(`(map (int-to-str 10) (enumerate 0 9))`, "10 Chains for STOA"). UNITY reads that constant
rather than copying it, so the module is right and only the prose was wrong.

**Three of the seven dependencies are shallow and two are not.** `UEV_Any` is a
"is any guard in this list satisfied" helper and the two policy schemas are shapes — all three
could be local to UNITY, removing `U|G`, `OuronetGuardsV2` and `OuronetPolicyV2` outright. What
does not dissolve is **DALOS**: the UVV resolves Ouronet accounts, and the UVV is part of the
UNITY module. So the choice is an owner's, not a packer's:

- **(a)** accept that `UNITY` is chain-0-only for now — file 00 deploys to chain 0 with the rest,
  and native Unity on chains 1-9 waits; or
- **(b)** split the module: the coin half (balances, transfer, escrow, fee, `XE_Mint`) standalone
  and all-chain, the UVV half chain 0. This is the shape the dependency list already has.

Until that is decided, **file 00 is correct and pasteable on chain 0** and is proven to load
there (`102,272` gas measured; a probe loading it as one transaction on top of
Stage 00 + utilities + DALOS succeeds).

## Order

Strictly `00` → `13`. Two constraints that are not just convention:

1. **`00` before `01`.** `01` carries `TFT` and `LIQUID`, which name `UnityWrapV1`.
2. **`04` (AQP-SCORE) before `10` (TS02-C3) before `12` (AQP-BOOT).** The usual Stage-2 order;
   `break_before` in the round entry pins these boundaries so the packer cannot re-flow them.

`04_deploy.pact` is **345,987 bytes**, just over the 345,000 advisory cap. It is `AQP-SCORE`
alone and a module cannot be split, so this is the known unavoidable-oversize case the cap
documents — same as `05_FVT` and `02_SCORE` in earlier rounds.

## Not generated: the four `P|A_DefineUnity` transactions

`_deploybundle.py` emits module deploys. The inter-module policy wiring is signed, hand-sent, and
**must come after both sides exist**:

| module | why it needs a row on UNITY's ordinary IMC chain |
|---|---|
| `TFT` | `XE_SettleWrappedFee` — the burned wrapped fee's native backing |
| `LIQUID` | `XE_WrapDeposit` / `XE_UnwrapWithdraw` — the peg |
| `TS02-C3` | `XE_UVV\|LinkScore` — the link orchestrator |
| `AQP-SCORE` | `XB_UVV\|Sync` — the score pusher |

**Four, not three.** AQP-SCORE needs its own row: `P|UEV_IMC` is depth-invariant, so the Talos
guard covers an ordinary stake — but a `defpact` step arrives with an EMPTY capability scope and
MTX-AQP's inject defpact reaches the same choke point.

**Each is signed by a STOA MASTER, not the Ouronet admin.** UNITY gates `P|A_AddIMP` on
`GOV|STOA_MASTERS`, which Ouronet does not hold. That is why these are separate transactions
rather than folded into `P|A_Define`. The REPL does them at
`REPL/Stage_02/[4.0]_Sovereign-Executor.repl` TX-01u — lift the real calls from there.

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
