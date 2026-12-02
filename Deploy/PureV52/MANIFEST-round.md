# Ouronet deploy plan

**Generated** by `python3 REPL/tools/_deploybundle.py --write`. Do not hand-edit; regenerate.

- per-transaction gas budget: **1,700,000** (StoaChain block limit 2,000,000)
- module-deploy transactions: **10**
- modules deployed: **19**
- measured module gas: **2,532,112**

## Read this before deploying

**The gas figures are REPL figures.** They come from `env-gasmodel "table"`, the same model the chain uses, measured by running the deploy chain. They do **not** include per-transaction overhead or signature verification. The budget above leaves headroom for that, but the batches are a **proposal to validate on testnet**, not a guarantee.

**Order is the safety property.** A module may only reference modules already deployed. Nothing here has been reordered, and the numbered steps must be executed in the order given.

**The `INIT` steps are not generated.** Between runs of module deploys the chain performs initialisation -- registering inter-module policies, seeding constants, minting genesis supply. Those need signatures, keysets and transaction data that only you can supply, and some blocks in the REPL chain are sandbox fixtures that must **not** reach mainnet. Each is listed below with its source location so you can lift the real calls out of it. **Do not skip them:** a module deployed after an init step may depend on that step having run.

## Out-of-sequence transactions -- IN THIS FOLDER

These are real transactions that no generator can emit (a schema backfill, a config step). They ship **inside this round folder**, so everything this round needs is in one place. Each states its own position in its header.

- `11_MANUAL_register-aqp-dom-imc.pact`  
  &nbsp;&nbsp;**** RUN THIS ELEVENTH, after 10. WITHOUT IT EVERY DOMINANCE INJECT ABORTS. ****
- `12_MANUAL_create-vesta-forge-table.pact`  
  &nbsp;&nbsp;*OURONET -- CREATE THE VESTAFORGE CONFIG TABLE.  *** RUN THIS TWELFTH, after 11. ****
- `13_MANUAL_issue-and-arm-vesta-forge.pact`  
  &nbsp;&nbsp;**** RUN THIS THIRTEENTH, after 12. ONE TRANSACTION, AND IT HAS TO BE ONE. ****
- `14_MANUAL_add-primal-vesta-lanes.pact`  
  &nbsp;&nbsp;**** RUN THIS FOURTEENTH, after 13. ****
- `15_MANUAL_backfill-dominance-fields.pact`  
  &nbsp;&nbsp;**** RUN THIS FIFTEENTH, after 14. RE-SEND WITH ADVANCING OFFSETS UNTIL BOTH REPORT 0 WRITTEN. ****
- `16_MANUAL_backfill-preexisting-drift.pact`  
  &nbsp;&nbsp;**** RUN THIS SIXTEENTH. It depends on nothing in this round -- any position is correct. ****
- `17_MANUAL_set-unified-mining-index-multipliers.pact`  
  &nbsp;&nbsp;**** RUN THIS SEVENTEENTH, after 08. AND BEFORE ANY FROZEN OR SLEEPING POSITION EXISTS. ****
- `18_MANUAL_add-vestamaker-primal-lane.pact`  
  &nbsp;&nbsp;**** RUN THIS EIGHTEENTH, after 13. STANDALONE -- it can be sent on its own at any time. ****

**Nothing in `Deploy/2_Init/` belongs to this round.** That directory holds hand-authored steps from EARLIER rounds, and they are already applied. Do not work down it.

*(Coverage: 70 tree file(s) are not in this round. That is expected -- they name no bumped interface and are byte-identical to the last shipped checkpoint. They are NOT something to deploy; `_deploybundle.py --round <name> --check` lists them if you want the names.)*

## What was verified, and what was not

- **A generated batch loads.** `Deploy/06_deploy.pact` (13 utility modules) was loaded in the REPL on top of Stage 00 and succeeded, costing **183,034 gas** against the **183,286** predicted by summing the modules individually -- 0.14% apart. The concatenation is sound and the gas model is predictive.
- **The init barriers are real.** Loading batch 09 (DALOS) straight after batch 06 fails with `Cannot find keyset in database: 'ouronet-ns.dh_sc_dalos-keyset'` -- because step 7 defines it. That failure is the evidence that the numbered order must be followed and that init steps cannot be skipped or deferred.
- **Content is verbatim.** All 78 modules appear byte-for-byte in their batches; nothing was rewritten, reflowed or glued to a neighbour.
- **NOT verified: the full sequence end to end on a chain.** Only a testnet run can do that, because the init steps are not generated here.

## Modules in the tree that this plan does NOT deploy

Checked deliberately, because a deploy plan that silently omits a module is the worst possible kind:

| module | why |
|---|---|
| `STAGE_01/0_Interfaces/{01_Utilities,02_Core,03_Talos}.pact`, `STAGE_02/0_Interfaces/{02_Core,03_Talos}.pact` | **empty** -- 0 code lines. Interfaces are now embedded in the module files that implement them. Nothing to deploy. |
| `2_CITIZEN/Stage_Z/01_DPL-UR.pact`, `02_EXPLORER.pact` | deployed by `deploy-stagezz.repl`, a separate chain, deliberately last. Not in this plan. |
| `2_CITIZEN/2_BloodshedMinter/*` (5), `3_NosferatuMinter/01_NOSFERATU.pact` | citizen minters, loaded only by the `[5.x]_Populate*` fixture suites. Deploy when minting, not as part of the core chain. |
| `2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact` | bridge scaffold; loaded only by its own module test. Not ready. |
| `STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact` | **DECIDED 2026-10-07: live, and deployed by hand.** This row read *"NEEDS A DECISION ... Either the deploy chain is missing it, or it is intentionally test-only"* -- it is neither. It is 1,405 lines of `INFO_` cost-preview code, referenced by 18 `.repl` files, **on mainnet since `Deploy/PureV3/08`**, and in `Deploy/PureV4/06` for the EquityV3 round. It is absent from `deploy-stage02.repl` and that is a gap in the FROM-SCRATCH chain, which matters only for a virgin deploy (a devnet bring-up would miss it). Add it there before the next from-scratch run; nothing is pending for mainnet. |

## Tables: already in the batches

Every `.pact` file in this tree is laid out `interface(s)` -> `module` -> its own `create-table` calls, which is the same shape you would paste by hand. A batch therefore emits **A-complete, then B-complete** -- `[ifaceA][moduleA][tablesA][ifaceB][moduleB][tablesB]` -- and never "module A, module B, then the tables of both". Nothing needs separating out. Verified by loading `Deploy/01_deploy.pact` (13 modules, 4+ tables) in one transaction.

## The AQP asset tree is NOT in this plan

`AQP-BOOT` exists to build the acquisition-pool asset tree, and it defines **thirteen** steps, `C_Step0` through `C_Step12`. **The deploy chain runs only `Step0`** (sequence step 92, wiring IMC policies and rotating the vault governor). Steps 1-12 -- the bunny set, the anchor classes, the core and subsidiary scores, the OURO LP triplet, the pools, the FVT entities, the multiplet family, the farm triplet and the reward links -- are **not deployed by anything here**.

Two things make those twelve steps a separate piece of work rather than more batches:

1. **Their arguments are threaded from earlier results.** `Step6` takes `boost-class-ids` produced by `Step3`; `Step11` takes a `farm-id` and three score ids produced by `Step7` and `Step4`. They cannot be pasted as literals until the preceding step has run and its ids are known, so this is an interactive sequence, not a file.
2. **No single file runs the whole sequence.** The fullest is `Stage_02/[6.2.9]_AQP-BOOT-FULL.repl` with nine of them (1,2,3,6,8,9,10,11,12). Steps 4 and 5 run in `triplet-collect-golden.repl` and `[6.2.2]_AQP-SCORE.repl`. There is no golden end-to-end ordering to copy.

### `C_Step7_CreatePoolsAndScores` has never been run successfully

Counted across the whole suite, per step, separating calls inside an `expect-failure` from real ones:

| step | successful runs | negative-only | |
|---|---:|---:|---|
| Step0-6, 8-12 | at least 1 each | — | fine |
| **Step7** | **0** | **6** | **never executed on its happy path** |

All six `Step7` sites are in `modules/DPDC.repl` and all six are `expect-failure`, exercising its four list-length guards with deliberately wrong-length arguments. The step that creates the six DH pools, the nine DH scores and the three OURO triplet scores has been proven only to **reject bad input**. Its success path is unexecuted anywhere in 25,035 assertions.

### Investigated 2026-09-18: the hand-rolled test DIVERGES from Step7

`TX-BOOT-07` and `07b` in `[6.2.9]_AQP-BOOT-FULL.repl` do not call `C_Step7`. They reproduce it by calling `AQP-POOL\|C_Issue` and `AQP-POOL\|C_AddScore` directly. So the **operations** are covered while the **deployment function that sequences them** is not -- and comparing the two line by line found them disagreeing:

| | DHBloodshed scores attached |
|---|---|
| `C_Step7` (and its own POOL MAP doc) | `Bloodshed` **and** `SubsidiaryBloodshed` |
| `TX-BOOT-07b` (the fixture) | `SubsidiaryBloodshed` only |

`Bloodshed` is one of the four CORE scores `C_Step4` creates. So the fixture every downstream assertion runs against differs from what a real deployment would produce, and nothing can see it because `C_Step7` is never executed.

**But the fix is not mechanical, and this needs an owner decision.** Attaching `Bloodshed` to its pool breaks `TX-BOOT-G1`, a P3.3 guard probe that uses the `Bloodshed` score **precisely because it is pool-less** in the fixture: with the link added it stops aborting in a table read and hits a different guard. Both cannot be right:

- **If `C_Step7` is correct**, the probe must pick a genuinely pool-less score, and the fixture has been wrong.
- **If the probe is correct**, `C_Step7` over-attaches and would wire mainnet differently from every test.

*An attempt to add a positive `C_Step7` execution as a rolled-back block got as far as satisfying `GOV\|AQP_BOOT_ADMIN`, then needed the `coin.TRANSFER` managed caps the pool issues charge -- which is why `TX-BOOT-07` carries that elaborate `env-sigs` block. It was reverted rather than left half-finished; the suite is green.*

**Do not deploy the asset tree until that is resolved.** The cheapest resolution is to extend `[6.2.9]_AQP-BOOT-FULL.repl` to run 4, 5 and 7 in place, which would also give the end-to-end ordering this plan cannot currently provide.

## The sequence

Read top to bottom. **`step`** is the position in the full sequence; **`file`** is the deploy file to paste, numbered `01`..`10` in the order you use them. Init steps have no file -- their source is given instead.

| step | file | what | gas | source |
|---:|:---:|---|---:|---|
| 1 | **01** | DEPLOY 2 modules: 00_AQP-SCHEMAS, 01_ANK | 172,896 | `Deploy/1_Pure/01_deploy.pact` |
| 2 | **02** | DEPLOY 1 modules: 02_SCORE | 288,984 | `Deploy/1_Pure/02_deploy.pact` |
| 3 | **03** | DEPLOY 2 modules: 03_AQP, 03b_DOM | 279,959 | `Deploy/1_Pure/03_deploy.pact` |
| 4 | **04** | DEPLOY 1 modules: 04_RPS | 377,501 | `Deploy/1_Pure/04_deploy.pact` |
| 5 | **05** | DEPLOY 1 modules: 04b_RPSC | 152,430 | `Deploy/1_Pure/05_deploy.pact` |
| 6 | **06** | DEPLOY 1 modules: 05_FVT | 347,555 | `Deploy/1_Pure/06_deploy.pact` |
| 7 | **07** | DEPLOY 3 modules: 06_VCT, 07_MTX-AQP, 08_DSA | 474,738 | `Deploy/1_Pure/07_deploy.pact` |
| 8 | **08** | DEPLOY 2 modules: 08b_EVCT, 04_TS02-C3 | 326,201 | `Deploy/1_Pure/08_deploy.pact` |
| 9 | **09** | DEPLOY 2 modules: 09_AQP-INFO, 04_AQP-BOOT | 0 | `Deploy/1_Pure/09_deploy.pact` |
| 10 | **10** | DEPLOY 4 modules: 03_DSP+, 05_STOAICO, 14_O-UI-FOURTEEN, 15_O-UI-FIFTEEN | 111,848 | `Deploy/1_Pure/10_deploy.pact` |
