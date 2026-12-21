# PureV76 — the scan that cost 40,000 gas to answer a question about four rows

**9 transactions. 16 modules, 1 of them NEW. 9 interface bumps, 1 of them NEW. 2 new tables,
both backfilled in the transaction that creates them. And ELEVEN cheap client twins — the whole
stake family, not just the reassigns.**

> **SEND IN THIS ORDER.** Six of the nine are generated (`01`–`06`); three are hand-written and
> interleaved (`03b`, `05b`, `06b`). **`03b` must land between `03` and `04`** — nothing fails at
> deploy time if you skip it, and the first symptom is an inject dividing by a zero denominator.

| # | file | bytes | exec gas | size gas | total | what it ships |
|---|---|---:|---:|---:|---:|---|
| 00 | `00_VERIFY_short-indexes.pact` | 4,645 | — | — | — | **READ ONLY, `/local`.** Run before `03b` (expect: every FVT disagrees) and after (expect: zero). |
| 01 | `01_deploy.pact` | 312,059 | 468,157 | 322,573 | 790,730 | `AcquisitionSchemasV11`, `AcquisitionScoresV17` + `AQP-ANK`, `AQP-SCORE` |
| 02 | `02_deploy.pact` | 174,189 | 301,676 | 5,446 | 307,122 | `AcquisitionDominanceV4` + `AQP-POOL`, `AQP-DOM` |
| 03 | `03_deploy.pact` | 304,171 | 536,069 | 269,647 | 805,716 | `AcquisitionRewardPerShareV18` + **`RPS`** (the two new `deftable`s), `AQP-RPSC` |
| **03b** | `03b_MANUAL_create-and-backfill-short-indexes.pact` | 12,434 | ~100,000 | 0 | ~100,000 | **`create-table` ×2 AND the backfill, one transaction.** |
| 04 | `04_deploy.pact` | 332,553 | 576,376 | 503,497 | **1,079,873** | `AcquisitionFarmsVaultsTreasuriesV16`, `AcquisitionVacateV14`, **`AcquisitionStakeV1`** + `AQP-FVT`, **`AQP-STAKE`**, `AQP-VCT` |
| 05 | `05_deploy.pact` | 262,492 | 473,562 | 96,113 | 569,675 | `AcquisitionRewardEvictionV6`, `TalosStageTwo_ClientThreeV21` + `MTX-AQP`, `AQP-DSA`, `AQP-EVCT`, `TS02-C3` |
| **05b** | `05b_INIT_imc-aqp-stake.pact` | 3,217 | small | 0 | small | **The two IMC seats `AQP-STAKE` needs.** |
| 06 | `06_deploy.pact` | 306,897 | ≥161,893 | 287,025 | ≥448,918 | `AQP-INFO`, `AQP-BOOT`, `DSP` |
| **06b** | `06b_APPREADS_OuronetUI.pact` | 59,615 | 44,546 | 2 | 44,548 | `O-UI-FOURTEEN`, `O-UI-FIFTEEN` — **hand-written, interfaces stripped** |

**The largest transaction is `04` at 1,079,873 of 2,000,000 — 54%.** Nothing is near the ~395 KB
per-transaction ceiling, and the packer balanced the round rather than minimising its count: `02`
at 174 KB costs 5,446 in size charges while `04` at 332 KB costs 503,497, which is the
seventh-power curve doing what it does.

`06`'s exec figure is a **floor, not a total**. `Deploy/MANIFEST.md` sums the measured
`Costs {} GAS` echoes, and `AQP-INFO` and `AQP-BOOT` have none in `_deploygas.repl` — so 161,893
is `DSP` alone. Saying so is better than quoting a number that looks complete.

---

## 1 — What was wrong

Nothing. This round buys speed, and the measurement is the whole argument.

Measured on mainnet, 2026-12-21:

| | |
|---|---|
| `(keys ouronet-ns.RPS.FVT\|T\|RPS\|Global)` | **~40,000 gas** |
| the same scan for an FVT **that does not exist** | **40,028 gas** |
| a point read of the same answer | **~7 gas + 0.15 per byte** |

**The charge is opening the table, not reading it.** A `select` over thirty rows and a `select`
over thirty thousand cost nearly the same, and a `select` that finds nothing costs *more* than one
that finds four.

A beneficiary reassign cost **296,834 gas**, and **80,062 of it was two such scans** — both
answering questions with tiny answers: *"which reward tokens does this farm pay?"* (four, on
mainnet's `OuroLpFarm`) and *"which score entities does it employ?"*

## 2 — What this round does

Two denormalised indexes, maintained at write time beside counters RPS **already** keeps:

```
FVT|T|RPS|Lanes        fvt-id -> [enabled reward-dptf-id]      replaces a select on FVT|T|RPS|Global
FVT|T|ScoreEntities    fvt-id -> [enabled score-entity-id]     replaces a select on FVT|T|ScoreEntityLink
```

**They are not the same kind of thing, and that distinction drives the whole round's ordering.**

`FVT|T|RPS|Lanes` backs an **opt-in twin**: nothing reads it unless a caller picks the SHORT
variant, and `URH_FVT-RG|EnabledRewardRows` is kept as the oracle the REPL suite compares against.

`FVT|T|ScoreEntities` is a **straight replacement**. The module's own internal consumers —
`URC_InjectDenominatorFresh`, `URC_FarmInjectDenominatorFresh`, `URC_FvtUserStillPresent`,
`URHC_BuildInjectScorePlans` and five more — now read the index, because that scan has **no
crossover at all** (the index wins until roughly ten thousand entities on one farm) and it was the
last real scan reachable from `XI_*StakePhases`.

### The measured result

```
[6.2.4]_AQP-FVT.repl  <<TX-FVT-11b-GAS>>    SHORT 53,164    LONG 133,224    saved 80,060
```

Within **26 gas** of the 80,062 predicted from the two scans. A **60% cut** on the reassign, and
it lands on every stake and unstake in the system.

## 2b — The whole stake family got a cheap twin, not just the reassigns

**The first cut of this round delivered SHORT variants for the three REASSIGNS only** — which
left the other half of Elite Dispersal, *staking*, with no cheap path at all. Folded in on
2026-12-21 rather than deferred to a V77, because none of the three interfaces involved
(`AcquisitionStakeV1`, `AcquisitionFarmsVaultsTreasuriesV16`, `TalosStageTwo_ClientThreeV21`) is
live yet — so they are edited in place and the cascade is paid **once**.

**One reader explained all eleven, and that is why it was small.** Measured across the whole
static call graph:

```
TS02-C3.AQP-POOL|CC_StakeTrueFungible                 1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeTrueFungible               1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_StakeOrtoFungible                 1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeOrtoFungible               1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_StakeSemiFungibleCollectable      1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeSemiFungibleCollectable    1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_StakeNonFungibleCollectable       1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeNonFungibleCollectable     1   URHC_BuildStakeSettleBundle
```

**Every stake-family entrypoint reaches exactly ONE heavy reader, and it is the same one.**
Nothing else in any of those trees scans, because `XI_*StakePhases` already reaches zero after the
score-entity index landed. So the doubled prefix was honest, and removing it is a one-call lift
rather than a rewrite.

**Three doors, eight entrypoints.** Stake and unstake are the same recipe with `direction`
flipped; DPSF and DPNF the same recipe with `son` flipped:

| AQP-FVT door | serves |
|---|---|
| `XE_TrueFungibleStakeFlowWithBundle` | `C_{Stake,Unstake}TrueFungible` |
| `XE_OrtoFungibleStakeFlowWithBundle` | `C_{Stake,Unstake}OrtoFungible` |
| `XE_CollectableStakeFlowWithBundle` | `C_{Stake,Unstake}{Semi,Non}FungibleCollectable` |

A stake takes **one** bundle where a reassign takes two — the only structural difference from the
reassign doors. Routing eight entrypoints through three shared `XI_1|` recipes is deliberate: a
future edit that puts a scan back under any of them turns `_heavy.py --check` red on **all eight
at once**.

```
[6.2.4]_AQP-FVT.repl  <<TX-FVT-11d-GAS>>   SHORT 54,642   LONG 94,598   saved 39,956
```

**42% off a stake.** Half the reassign's 80,060, and exactly as predicted: a stake settles one
beneficiary and removes one scan; a reassign settles two and removes two.

`_heavy.py --check` reports `single-reaches-heavy 0` with all 22 new entrypoints in the graph, and
`<<TX-FVT-11d>>` drives the real client path in **both directions** and asserts the fixture tree
is restored to the byte — the stake, the unstake and both gas probes net to zero by construction.

## Why the per-leg price is the whole point

Elite Dispersal fans one amount across every standard Ouronet account holding ≥ 1.0 **total**
Elite Auryn. Measured on mainnet 2026-12-21:

```
accounts total 237 · standard 224 · holding Elite Auryn > 0  221 · holding >= 1.0  220
```

So **one dispersal is 220 transactions.** StoaChain mines ~1.84M gas per 30-second block, so the
leg price is not a line item — it is the **wall clock**:

| | per leg | legs per block | 220 legs |
|---|---:|---:|---:|
| reassign LONG | 133,224 | ~13 | ~8.5 min |
| reassign SHORT | 53,164 | ~34 | ~3.5 min |
| stake LONG | 94,598 | ~19 | ~5.8 min |
| stake SHORT | 54,642 | ~33 | ~3.4 min |

## 3 — `AQP-STAKE`, and why a new module

Arithmetic, not preference. `AQP-FVT` had **14,443 bytes** of headroom at a measured 312,597 exec
gas against a ~395 KB per-transaction ceiling, and the seventh-power size charge means its next
30 KB would have cost it roughly **900,000 gas**.

The new module carries **only** the eleven SHORT `C_` twins — three reassigns and eight
stake/unstakes. **The money code is not duplicated** — every variant converges on the same six
`XE_*WithBundle(s)` doors on AQP-FVT, which take the already-built bundles, so the authorisation
stays where it belongs and only the *bundle choice* moves.

`_heavy.py --check` reports `single-reaches-heavy 0` for all three, so the `C_` prefix is honest
rather than aspirational. Deploy cost: **17,611 gas.**

> **The name is permanent and was chosen with that in mind.** Every sibling is `AQP-*`; only `RPS`
> is not, and `04_RPS.pact` carries a banner saying it should have been `AQP-RPS` and no longer
> can be — a module name on chain is immutable and a deployed module cannot be removed. That is
> why `AQP-STAKE` was confirmed before a line was written.

## 4 — Three ordering constraints, in the order they bite

**One — `03b` must land between `03` and `04`, and this is the one that can lose money.**

`03` upgrades `RPS`, which **declares** the two new `deftable`s, so `03b` cannot run earlier. `04`
upgrades `AQP-FVT`, whose paths read the index through RPS, so `03b` must not run later.

An empty `FVT|T|ScoreEntities` does not degrade; it **lies**. Every reader is
`with-default-read`, `[]` is indistinguishable from *"this farm employs nobody"*,
`URC_InjectDenominatorFresh` over `[]` folds to `0.0`, and the inject divides by a zero
denominator — the injection goes to escrow and nobody earns. **That is the 2026-11-25
`dsa-capture-units` failure exactly**, where an agency stood at 384,562 quintessence and 19 live
units and the money went silently nowhere.

The `03 → 04` gap is already a window in which no AQP client path can complete, and that is
structural rather than lucky: the deployed `AQP-FVT`, `VCT`, `DSA`, `EVCT` and `TS02-C3` all name
`AcquisitionRewardPerShareV17`, and a modref naming V17 cannot bind to a module that now
implements V18. The cascade makes the cluster atomic in effect. **`03b` is the one step inside
that window that writes.**

**Two — the create and the backfill are one transaction, deliberately.** Demonstrated in the REPL
before it was written that way:

```pact
(begin-tx)
(module M GOV ... (deftable T:{S}) (deftable T2:{S2}) ...)   ;; upgrade
;; (create-table T)                                          ;; suppressed, exists
(create-table T2)
(acquire-module-admin M)
(map (lambda (k:string) (write M.T2 k {...})) (keys M.T))     ;; backfill
(commit-tx)                                                  ;; Load successful
```

So **there is never a block in which the table exists and is empty.** A separate backfill
transaction would have left exactly that window.

**Three — `05b` must land after `05`.** It names `ouronet-ns.AQP-STAKE.P|AQP-STAKE|CALLER` (on
chain at `04`) and `ouronet-ns.TS02-C3.P|TALOS-SUMMONER` (on chain at `05`). Both resolve at
execution time, so sending it early fails loudly rather than registering the wrong thing.
Skipping it is harmless to everything that exists today: the three new wrappers abort on
`P|UEV_IMC` and every existing client keeps using the LONG twins.

## 5 — `acquire-module-admin` is required in `03b`, and V68's precedent omits it

A top-level `create-table` on another module's table **in a later transaction** aborts with

```
Module admin necessary for operation but has not been acquired: RPS
```

unless `acquire-module-admin` ran first. It is **not** required when the `create-table` rides in
the same transaction as the module definition, which is why the generated files never carry it.

`Deploy/PureV68/02_MANUAL_create-legweight-table.pact` has the bare form with no acquisition, and
`FVT|T|RPS|LegWeight` is live with 864 rows — so either the operator added the line at send time
or the node accepted it. Neither is something to rely on. The line costs nothing and removes the
question.

## 6 — The interface cascade: 9 bumps, and two of them were found by tools, not by reading

```
AcquisitionSchemasV10            -> V11
AcquisitionScoresV16             -> V17
AcquisitionRewardPerShareV17     -> V18
AcquisitionVacateV13             -> V14
AcquisitionRewardEvictionV5      -> V6
AcquisitionDominanceV3           -> V4     (the four misprefixed readers)
AcquisitionFarmsVaultsTreasuriesV15 -> V16 (the three new XE_ doors)
TalosStageTwo_ClientThreeV20     -> V21    (the three new wrappers)
AcquisitionStakeV1                         (NEW)
```

**The first estimate was 17 files. `_ifacebump.py` found 73**, then 47 more for the ninth bump —
the first count had been source-only, and the REPL suites bind the same interfaces and would have
been left unable to load.

**`AcquisitionFarmsVaultsTreasuriesV16` was not in the plan at all.** The three new
`XE_Reassign*WithBundles` doors were declared on the LIVE V15, and `_liveinterfaces.py --check`
refused the round:

```
EMITTED BUT LIVE  AcquisitionFarmsVaultsTreasuriesV15  (PureV76/04_deploy.pact)
    It is ALREADY on chain, and Pact cannot upgrade an interface even to an
    identical body. THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING.
SIGNATURES DIFFER  [tree +3 member(s) vs live]
    Live and tree disagree on member signatures: this needs a VERSION BUMP.
```

That is the **PureV26 outage**, which died at transaction 01 with `Interface cannot be upgraded:
ouronet-ns.AcquisitionAnchorsV3` and deployed nothing. It is now 0 emitted-but-already-live, 0
needing a bump, probe dated 2026-12-21.

## 7 — Two things the generator cannot emit, and one it emits wrong

**`06b` is hand-written** because the OuronetUI AppReads modules are **in no deploy chain** — they
load from `REPL/modules/APPREADS-OuronetUI.repl`, a test harness, so no generated batch carries
them. Neither module changed; both **bind** interfaces that did, so their deployed copies stop
being able to call AQP-SCORE and RPS the moment `01` lands. Their own interfaces (`OUiFourteenV3`,
`OUiFifteenV2`) are **stripped**, because both are live and re-emitting either aborts the whole
transaction.

**`AQP-INFO` is anchored, not cascaded.** It names five of this round's bumps and only re-points
modrefs, so `--diff` reports it shape-identical — the exact understatement
`HOW-DEPLOY-ROUNDS-WORK.md` warns about. It has no position in a chain it was never globbed into,
so the round entry **anchors** it after `TS02-C3`.

**And the bundler shipped `AQP-STAKE`'s own tables commented out.** It suppresses `create-table`
per MODULE using a list of new modules, and a module absent from that list is treated as an
upgrade. `AQP-STAKE` would have loaded, implemented its interface, passed every signature check,
and **died on its first `P|A_AddIMP`**. Registered in `NEW_MODULES`; `P|T` and `P|MT` are now
active in `04`.

## 8 — What is pinned, and what the pins cost to make trustworthy

**30 new assertions**, and three of them exist because an earlier version of the same test was
worthless.

| group | what it proves |
|---|---|
| `<<AQP-SHORT-001..009>>` | both halves agree **as sets** across every fixture FVT, with TOTALS as well as per-FVT equality |
| `<<AQP-ML-001..007>>` | a **three-lane** farm whose index is written **backwards**, plus a **revoked** lane and a **disabled** member |
| `<<AQP-BD-001..006>>` | the two settle-bundle **builders** are interchangeable, field by field |
| `<<AQP-BF-001..006>>` | `03b`'s grouping expressions, **character for character**, against the same tree |
| `<<TX-FVT-11b>>`, `<<TX-FVT-11b-GAS>>` | the real reassign client path end to end, and that it is cheaper |
| `<<TX-FVT-11d>>`, `<<TX-FVT-11d-GAS>>` | the real stake AND unstake client path, net zero by construction |

**The first oracle passed against a deliberately broken reader.** Every organic fixture FVT holds
exactly one lane, and the sabotage was guarded on `length > 1`, so nothing fired. It was replaced
with a count equality over the whole tree, re-sabotaged, and confirmed red on four assertions
naming all seventeen farms.

**`<<AQP-BF-*>>` exists because `03b` is the one producer no assertion could otherwise reach.** It
is a top-level transaction, so `_conformance.py` cannot see it, `_heavy.py` cannot see it, and no
suite loads it — while being the only thing that will ever populate the rows already on mainnet.

**`<<AQP-ML-006/007>>` exist because the `enabled` filters had never been exercised against a
population where they could drop anything.** Until a revoked lane and a disabled member were
inserted, a backfill that forgot the filter entirely would have passed everything else unchanged.

### One real defect, found by the suite rather than by review

Index maintenance in `XI_ToggleScoreEntityLink` was nested inside the `(= n 0)` counter branch, so
a member toggled while carrying **no earning users** — the normal case for one just enabled —
updated the counters and not the index. The end-of-suite oracle stayed **green** throughout,
because a later toggle with earning users repaired the row.

**A denormalised index must be maintained on every state change, not on every state change that
also happens to move a counter.**

### And one expensive lesson about fixtures

The gas test originally **staked 60 OURO and reassigned 25** inside the shared fixture tree. It
broke two money assertions in suites it has nothing to do with:

```
[6.2.18]_AQP-EVICT  <<TX-EVICT-01b>>  paid 28.5 where its siblings paid 28.8
[6.2.5]_AQP-VCT     <<TX-VCT-TF01b>>  restored 1,567,400.49 instead of 1,567,375.49
```

**The VCT delta was exactly the 25.** Four hypotheses were chased through the module source before
the test diff was read — the SHORT index was even temporarily reverted to the LONG scan, and both
failures **survived that**, which is what finally said *"not the reader"*. A fixture that mutates
shared state is indistinguishable from a regression in whatever runs next, and it points the
investigation at the production code first.

It now moves weight that is **already there** and moves it back, with the restoration asserted to
the byte.

## 9 — The 49 ceiling

`CT_MAX_REWARD_LANES = 49` (owner, 7×7), enforced in `UEV_AddRewardLinkContext` against the
per-FVT counter RPS **already** maintains at write time — no new read.

It bounds the **enabled set, not the rows.** Pact cannot delete, so a revoked lane keeps its row
forever with `reward-enabled: false`; a farm may accumulate more than 49 rows over its life and
stay legal. Pinned by `<<AQP-SHORT-005>>`.

**One known edge, stated rather than papered over:** the ceiling binds the door users come
through, not every door that exists. `XE_RpsGlobal` writes a lane row without passing through
`UEV_AddRewardLinkContext`. Today its only callers are AQP-FVT's three `REPL_Bootstrap*` fixtures,
so nothing can reach it — but it is an `XE_`, so an IMC-registered module could reach it
tomorrow.

## 10 — Four readers corrected out of the heavy band

`AQP-DOM`'s `URH_EpochWindow`, `URHC_BelowShare`, `URHC_SumMemberBaseScores` and
`URHC_SumMemberBoostedScores` carried the **scan** band and **none of them contains a `select`, a
`keys` or a `fold-db`**. They are `URC_` now, carried by `AcquisitionDominanceV4`.

`StoicSyntax-Prefixes.md` defines `URH_` as *"Scan read (`select`/`keys`) —
expensive/unbounded"*, which is **two properties joined by a slash**:

| | count | cost |
|---|---|---|
| a `select` | bounded (one call) | **40,000 flat** |
| `URC_EpochWindow` | **unbounded** (any epoch span) | **~7 gas per epoch** |

A hundred epochs is ~700 gas. One scan is forty thousand. Treating them as one cost class put four
non-scanning functions in the heavy band and inflated the declared heaviness of every entrypoint
that reaches them — the stake path read as **8** heavy readers when only **one** was a real scan.

`URC_EpochWindow`'s unboundedness is **real and is not fixed here**; it is recorded in the module,
because the prefix system has no marker for *cheap per unit, unbounded in count*. **That needs a
ruling, and it is the one open question this round leaves behind.**

## 11 — After the deploy

```bash
# 1. send 01 .. 06b in order, with 03b and 05b in their slots
# 2. re-run 00_VERIFY_short-indexes.pact as /local   -> expect 0 disagreements, both halves
python3 REPL/tools/_liveinterfaces.py --probe
python3 REPL/tools/_liveinterfaces.py --seal PureV76
python3 REPL/tools/_livemodules.py   --probe
python3 REPL/tools/_tableevidence.py --probe      # should report BOTH queue entries STALE
python3 REPL/tools/_registrylive.py  --record
python3 REPL/tools/_docspages.py     --write      # AQP-STAKE gets its page only once DEPLOYED
python3 REPL/tools/_publishprep.py   --write
```

`_docspages.py` builds one page per **deployed** module, read from `_livemodules.py`'s probe — so
`AQP-STAKE` has no documentation page today and that is correct rather than an omission. It appears
as module 104 the first time the probe sees it on chain, which is also the cheapest confirmation
that the module actually landed.

`_tableevidence.py` reporting the two `SHIPPING` entries as **stale** is the confirmation that the
tables exist. That is the mechanism working as designed: every entry ever written to that queue
has been removed by its own staleness report, **none by anybody remembering**.

Then drop `2026-12-v76-aqp-short-long` from `PENDING` in `_cutround.py`. A sealed round must never
be re-cut — regenerating it from a moved tree would rewrite what was actually sent.
