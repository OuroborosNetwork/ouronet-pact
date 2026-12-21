# HANDOFF — the AQP LONG/SHORT lane split and the `AQP-STAKE` module

**Status: PLANNED, not started.** Opened 2026-12-21 on owner instruction, after the canon it
implements was written into [`pact5/STORAGE-PATTERNS.md`](../pact5/STORAGE-PATTERNS.md). Read that
first — this document applies it to one body of work and does not restate it.

Owner decisions already taken:
- **Phase 2 directly** — build BOTH variants (`CC_` LONG + `C_` SHORT) in one programme, not the
  in-place conversion first.
- **If a new module is needed, name it `AQP-<name>`.** *"we did mistake last time and we remained
  with RPS named module."*
- **CONFIRMED 2026-12-21: the module is `AQP-STAKE`.** *"yes the name of the module is okay."*
- **CONFIRMED 2026-12-21: the lane ceiling is 49** — *"7 by 7 maximum 49 reward lanes per FVT."*
- **Unburden FVT where possible**; only what is tied to FVT's own table WRITES must stay behind.

---

## 1. WHY A NEW MODULE — measured, not assumed

A Pact deploy transaction is charged `exec + size`, where the size charge grows as the **seventh
power** of transaction bytes (`gas_size(S) ≈ 95_225 × (S_KB/256)^7`, fitted from the wallet's two
calibration points and validated at 768 KB → 208M vs the stated 202.5M). A module cannot be split
across transactions, so **a module's source size is capped by what one transaction can carry.**

Exec gas re-measured 2026-12-21 via `cd REPL && PATH=$HOME/.local/bin:$PATH pact _deploygas.repl`
(the figures in `MODULE-SIZING.md` are from 2026-09-17 and are all now LOW by 20–30%):

| module | bytes | exec gas | max bytes @ 2M | **HEADROOM** |
|---|---:|---:|---:|---:|
| `AQP-VCT` | 212,063 | 224,452 | 398,154 | 186,091 |
| **`RPS`** | **263,436** | **407,263** | **392,022** | **128,586** |
| `AQP-POOL` | 286,750 | 261,582 | 396,954 | 110,204 |
| `AQP-SCORE` | 362,251 | 294,915 | 395,858 | 33,607 |
| **`AQP-FVT`** | **380,826** | **312,597** | **395,269** | **14,443** |

> **`AQP-FVT` has 14,443 bytes of headroom — about 140 lines.**

The SHORT twins of its eight client stake entrypoints, with their `URCi_` previews and interface
declarations, duplicate a surface measured at **31,447 bytes**. It does not fit, and it is not
close. **A new module is required.** `RPS`'s 128 KB of headroom is real and is where the SHORT
table and readers go; it is not where client entrypoints belong.

### 1.1 Why the name matters permanently

**A module's name on chain is immutable.** `RPS` cannot be renamed to `AQP-RPS` — the only route is
to deploy a differently-named module and migrate all 17+ of its tables, because a deployed module
cannot be removed in Pact (see the DPMF archive-mode precedent). That is why the 2026 naming miss
is permanent, and why the new module's name must be right on the first deploy.

Every sibling is `AQP-*`: `AQP-POOL`, `AQP-SCORE`, `AQP-ANK`, `AQP-RPSC`, `AQP-FVT`, `AQP-VCT`,
`AQP-DSA`, `AQP-EVCT`, `AQP-DOM`, `AQP-INFO`, `MTX-AQP`. Only `RPS` is not.

> **PROPOSED NAME: `AQP-STAKE`, in `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact`.**
> Mirrors the existing `04_RPS` / `04b_RPSC` pairing and sorts immediately after `05_FVT`, which is
> also its deploy order (it calls into FVT).
> **Confirm this name before a single line is written — it cannot be changed after deploy.**

### 1.2 What the move does to FVT

Moving the client stake surface OUT of FVT is not a side effect, it is a second win:

```
AQP-FVT today                 380,826 B   headroom  14,443
  − client stake surface      −31,447 B
AQP-FVT after                 349,379 B   headroom ~46,000   (and exec gas drops too)
AQP-STAKE                      ~63,000 B  = moved 31,447 + SHORT twins ~31,500
```

FVT stops being the module in the danger band, and the new module starts with ~330 KB of room.

---

## 2. WHAT MOVES — the 24 members, measured

From `05_FVT.pact`, the eight client entrypoints plus their `URCi_` cost previews plus their
interface declarations, **31,447 bytes**:

| | |
|---|---|
| `CC_TrueFungibleStakeFlow` · `CC_OrtoFungibleStakeFlow` · `CC_CollectableStakeFlow` | the three stake flows |
| `CC_ReassignTrueFungibleStakeBeneficiary` · `CC_ReassignOrtoStakeBeneficiary` · `CC_ReassignCollectableStakeBeneficiary` | the three reassigns |
| `CCp_StakeSpecialCustodial` · `CCp_ReleaseSpecialCustodial` | the two Hydra custodial recipes |
| their `URCi_*` previews (8) and interface declarations (12) | |

Each gains a SHORT twin: `C_` for the six, `Cp_` for the two.

### 2.1 The consequence that makes this a refactor, not a move

A `defcap` is module-scoped and `XI_` is module-private. So:

1. **The caps move with their entrypoints.** Checked `FVT|C>REASSIGN-ORTO-BENEFICIARY`: its body is
   argument `enforce`s plus `DALOS` calls through a modref — **portable as-is**. The other seven
   must be checked the same way before this is costed as done.
2. **`XI_*StakePhases` must become `XE_*StakePhases`.** They write FVT's tables, so they stay in
   FVT; but a different module now calls them, so each needs `P|UEV_IMC` + a `with-capability` on
   an `FVT|XE>…` cap, and `AQP-STAKE` needs a registered IMP guard. This is the canonical Ouronet
   forward-module pattern and is the single largest piece of unestimated work in this plan.
3. **Talos (`04_TS02-C3.pact`) re-points** its wrappers from `AQP-FVT` to `AQP-STAKE`, and gains
   wrappers for the eight new SHORT entrypoints. It must deploy AFTER `AQP-STAKE`.

### 2.2 The transitive-heaviness trap — READ THIS BEFORE PROMISING A `C_`

`CC_` heaviness is **static reachability over the whole call graph**, not runtime behaviour. Each of
the six entrypoints statically reaches **14 distinct heavy readers**, of which the lane readers are
two:

```
URHC_BelowShare · URHC_BelowShareOfPayout · URHC_SumMemberBaseScores
URHC_SumMemberBoostedScores · URH_EpochWindow · URH_AS-Keys
URH_AQP|BenDpnfActiveNonceSupplies · URH_AQP|BenDpsfActiveNonceSupplies
URH_FvtPresentUsers · URH_FvtStalePresentUsers · URH_FvtEnabledScoreEntityIdsForFvt
URHC_BuildStakeSettleBundle · URH_FVT|SettleFvtRewardBundle · URH_FVT-RG|EnabledRewardRows
```

Executed cost is far smaller (~2 scans of a 296,834-gas reassign — the rest are branches a given
call does not take), **but the prefix answers the static question** and `_heavy.py --check` is the
gate. A `C_` twin is only honest once its tree reaches NO heavy reader.

### 2.3 SCOPED 2026-12-21 — the 14 readers collapse to SIX distinct scans

| scanned table | reached via | bounded? | verdict |
|---|---|---|---|
| `FVT\|T\|RPS\|Global` | `SettleFvtRewardBundle`, `EnabledRewardRows` | **≤49 by the new ceiling** | **SHORT** — this plan |
| `FVT\|T\|ScoreEntityLink` | `FvtEnabledScoreEntityIdsForFvt` | score entities per FVT — small in practice, **no ceiling exists** | **SHORT candidate**, needs a bound first |
| `FVT\|T\|UserPresence` | `FvtPresentUsers`, `FvtStalePresentUsers` | **every user of a farm — UNBOUNDED BY DESIGN** | **stays LONG** |
| `AQP\|T\|BenDpnfNonceTotal` | `BenDpnfActiveNonceSupplies` | every nonce of a beneficiary | **stays LONG** |
| `AQP\|T\|BenDpsfNonceTotal` | `BenDpsfActiveNonceSupplies` | same | **stays LONG** |
| DPDC `URH_AS-Keys` (`if`-dispatched) | via DPDC | — | **stays LONG** |

#### The four DOM readers are MISPREFIXED — traced 2026-12-21

`URHC_BelowShare`, `URHC_SumMemberBaseScores`, `URHC_SumMemberBoostedScores` and
`URH_EpochWindow` contain **no `select`, no `keys`, no `fold-db`**. Read in full:

- `URH_EpochWindow` — `(map (lambda (e) (UR_Epoch …)) (enumerate (+ from-epoch 1) to-epoch))`.
  A bounded range of **point reads**.
- `URHC_SumMemberBaseScores` / `…BoostedScores` — `fold`/`zip` over the **caller-supplied**
  `score-entity-ids` list, point reads through a modref.
- `URHC_BelowShare` — calls `URH_EpochWindow` and folds the result.

They are `URC_`-class: read + derive over a bounded, caller-supplied set. **Four of the fourteen
edges are not heavy at all**, and removing them is a RENAME, not a refactor.

**WHY THEY GOT THE PREFIX, AND THE CANON GAP IT EXPOSES.** `StoicSyntax-Prefixes.md` defines
`URH_` as *"**Scan** read (`select` / `keys`) — expensive/unbounded"*, which is **two different
properties joined by a slash**. `URH_EpochWindow` is *unbounded in count* (an arbitrary epoch
span) while doing **point reads at ~7 gas each**; a `select` is *bounded in count* and costs
**~40,000 flat**. A hundred epochs is ~700 gas; one scan is forty thousand. Treating these as the
same cost class is what put four non-scanning functions into the heavy band and inflated the
heaviness of every entrypoint that reaches them.

**This needs an owner ruling before the rename happens** — it changes what `CC_` means, it moves
`_heavy.py`'s definition, and `URH_EpochWindow`'s unboundedness is a real (if much cheaper) risk
that the prefix was honestly trying to flag. Proposal: split the band — `URH_` for **scans**
(flat 40k), a separate marker for **unbounded point-read loops** (cheap per unit, unbounded in
count). Not done here.

**THE CONSEQUENCE, AND IT IS THE CENTRAL RISK OF PHASE 2.** Three of the six scans are over
genuinely unbounded sets and can never become SHORT. They are nevertheless *statically reachable*
from every stake entrypoint — **but they do not EXECUTE on the stake branch**, proven by
measurement: a real reassign cost 296,834 gas containing only ~2 scans. Four more would have added
160,000.

So the `C_` twin cannot be produced by swapping readers. **It requires CUTTING THE STATIC EDGES** —
the light path must not mention those functions at all, which means `XI_*StakePhases` must itself
split into light and heavy forms before an honest `C_` exists. Budget that, or the twins will be
`CC_` wearing a `C_` name and `_heavy.py --check` will say so.

**Therefore the twin programme is 14 readers, not 2.** Each of the twelve others needs either a
SHORT form or a branch-pruned light path. **This must be scoped per-reader before build starts**;
it is the difference between a two-week job and a two-day one, and the plan is not costed until it
is done.

---

## 3. THE SHORT TABLE (in `RPS` — 128 KB headroom)

```pact
(defschema FVT|RPS|Lanes          ;; in AcquisitionSchemasV11
    fvt-id:string
    lanes:[string])               ;; enabled reward dptf-ids
(deftable FVT|T|RPS|Lanes:{AcquisitionSchemasV11.FVT|RPS|Lanes})   ;; Key = <fvt-id>
```

**Maintenance goes INSIDE the write layer, never at the call sites** — only two `W_` functions can
change membership, and putting it there covers the `XE_RpsGlobal` path an outside module calls:

| | |
|---|---|
| `WI_RpsGlobal` | insert a lane → append to the index if `reward-enabled` |
| `WU_RpsGlobal\|RewardEnabled` | toggle → add or remove |

The other eleven `WU_RpsGlobal|*` touch `current-rps`, `epoch`, `available-rewards`, … and cannot
affect the set. **Verified: those are the only three call sites in the tree.**

Readers, both keeping their exact signatures:

| reader | call sites | verdict |
|---|---|---|
| `URH_FVT-RG\|EnabledRewardRows` | 12 | **SHORT only.** Crossover is ~10,000 lanes on ONE farm — unreachable. |
| `URH_FVT\|SettleFvtRewardBundle` | stake/unstake/reassign | **DUAL.** Crossover ~200 distinct FVTs in one tx. |

### 3.0 Lanes ARE revocable, and the ceiling counts the ENABLED ones

`XI_ToggleRewardLink` flips `reward-enabled` either way, so a lane can be revoked and re-added.
**Pact cannot delete a row**, so a revoked lane remains in `FVT|T|RPS|Global` as
`reward-enabled: false` forever. Two consequences:

- The SHORT index holds **only enabled** lanes, so the **49 ceiling is on the enabled set**, not on
  the rows. An FVT may accumulate more than 49 rows over its life and still be legal.
- `FVT|T|RPS|Global` grows monotonically. That costs the LONG scan ~12 gas per thousand rows —
  negligible — which is a further argument that the 40,000 is the table-open charge, not the data.

**THE PRECEDENT IS ALREADY IN THE MODULE.** `XI_ToggleRewardLink` and `XI_AddRewardLink` already
maintain `UR_FVT|EnabledRewardCount` — a **per-FVT aggregate kept at write time**, which is exactly
the §10.2 pattern applied to the *count* of this very set. The SHORT index is the same pattern
applied to the *list*, in the same two write paths, beside a counter that already works.

**CEILING = 49 (owner, 2026-12-21).** Enforce in the `W_` layer against the existing
`UR_FVT|EnabledRewardCount` — no new read is needed. **No ceiling exists today**; the nearest
precedent is `URC_MaxStreamLanes`, which is tiered per owner-konto, so a flat 49 is a deliberate
simplification rather than the house style.

### 3.1 Backfill

30 rows on mainnet today. A one-shot `A_` that scans once (40k, acceptable once) and writes the
index per FVT. This is the step `Deploy/MANIFEST.md` cannot emit; it is hand-written, and **the
index is wrong until it runs**, so it must be in the same round, immediately after the RPS deploy.

---

## 4. THE INTERFACE CASCADE — measured to fixpoint

`AcquisitionSchemasV10 → V11` propagates to exactly five interfaces:

| interface | → | file |
|---|---|---|
| `AcquisitionSchemasV10` | `V11` | `00_AQP-SCHEMAS.pact` |
| `AcquisitionScoresV16` | `V17` | `02_SCORE.pact` |
| `AcquisitionRewardPerShareV17` | `V18` | `04_RPS.pact` |
| `AcquisitionVacateV13` | `V14` | `06_VCT.pact` |
| `AcquisitionRewardEvictionV5` | `V6` | `08b_EVCT.pact` |

Plus a **new** interface for `AQP-STAKE`.

**17 existing files carry references and must redeploy**, four changing `implements`:

```
VCT 176 refs · FVT 158 · RPS 156 · AQP 81 · SCORE 67 · ANK 66 · DSA 53 · AQP-INFO 52
RPSC 47 · TS02-C3 44 · EVCT 16 · DOM 7 · MTX-AQP 6 · AQP-SCHEMAS 1
+ O-UI-FOURTEEN 7 · O-UI-FIFTEEN 4 · AQP-BOOT 1
```

Three of those are not ordinary sovereign modules and are the ones that get forgotten:

- **`04_TS02-C3.pact`** — a **Talos**. The client path and the gas station.
- **`O-UI-FOURTEEN` / `O-UI-FIFTEEN`** — **AppReads, in NO deploy chain.** They load from
  `modules/APPREADS-OuronetUI.repl`, so no generated batch carries them. Add by hand or they go
  stale against an interface they no longer match, silently.
- **`04_AQP-BOOT.pact`** — citizen.

**`_livemodules.py --diff` will understate this round by ~14 modules**, because a version-suffix
rename changes no function and the modules diff as identical while still being unable to bind. The
grep of the five bumped names IS the authority. This is the exact failure the V13 round made five
times.

---

## 5. TEST PLAN — what must be true before this ships

1. **Equivalence oracle, in the gate.** For every FVT, `SHORT lanes == LONG select`, **compared as
   a set** (LONG returns table order, SHORT insertion order). Must fail if either drifts.
2. **No consumer depends on lane ORDER.** Twelve call sites; unverified today. The `[6.2.x]` AQP
   suites are where this surfaces.
3. **Ceiling enforced.** A negative test that lane N+1 is refused by the `W_` layer.
4. **`_heavy.py --check` green** — no single-prefixed `C_` reaches a heavy read. This is what proves
   the twins are honest rather than renamed.
5. **`_dotpin.py --cover <round>` MANDATORY** — the dot-pin closure check that was never run on the
   round that took mainnet down on 2026-12-05.
6. **Full gate, not `Z.repl`.** Pricing changes (two new price keys per twin) require
   `python3 REPL/tools/_gate.py`; `Z.repl` skips `[6.1]_Cumulator.repl`'s 75 leg-level assertions.
7. **`INFO_` previews for every new priced entrypoint** — gate-enforced; a priced `C_` without one
   fails the registry gate.
8. **Gas regression pins.** Record the BEFORE baseline — **296,834 gas for a reassign, of which
   80,062 is the two lane scans** — and assert the AFTER in a REPL pin, so the win cannot silently
   regress.

---

## 5b. BUILT 2026-12-21 — the SHORT half, and what it does NOT yet cover

Landed in `RPS`, both LONG readers untouched (this is the DUAL doctrine, not a replacement):

| | |
|---|---|
| `AcquisitionSchemasV11.FVT\|RPS\|Lanes` | schema |
| `FVT\|T\|RPS\|Lanes` | table + `create-table` |
| `UR_FVT-RG\|EnabledRewardLanes` | SHORT twin of `URH_FVT-RG\|EnabledRewardRows` |
| `URC_FVT\|SettleFvtRewardBundleShort` | SHORT twin of `URH_FVT\|SettleFvtRewardBundle` |
| `WW_RpsLanes` | single-table writer, no enforce |
| `CT_MAX_REWARD_LANES = 49` | enforced in `UEV_AddRewardLinkContext` |
| maintained in | `XI_AddRewardLink`, `XI_ToggleRewardLink`, `XE_RpsGlobal` |

**Three conventions corrected the design, and all three were MEASURED rather than remembered:**
**0** `W_` writers in the tree enforce; **0** touch a second table; and the cascade is **73 files**,
not the 17 this document first recorded — `_ifacebump.py` found the REPL suites, which bind these
interfaces too and would have been left unable to load by a hand edit.

### Two things the oracle does NOT prove, stated rather than implied

1. **SET ORDER IS UNTESTED.** Every fixture FVT carries exactly ONE lane, and a one-element list
   is set-equal to itself whatever the order — so the order-independence claim in the reader's own
   docstring is not exercised. Mainnet's `OuroLpFarm` carries FOUR, so **the untested shape is the
   live one.** Pinned as `<<AQP-SHORT-006>>`, which asserts max-lanes-per-fixture is 1 and goes RED
   the day that changes. Closing it needs two separate `AQP-FVT|C_AddRewardLink` calls on one FVT;
   no suite does that today, and a dominance-split link does NOT count — it writes ONE row with
   `below-dptf-id`/`above-dptf-id` as FIELDS.

   This was found by sabotage, not by review: the first version of the oracle **passed against a
   SHORT reader deliberately broken to drop a lane**, because the sabotage was guarded on
   `length > 1` and no fixture reaches 2. The fix was a COUNT equality across the whole tree.

2. **THE CEILING BINDS THE PRODUCTION DOOR, NOT EVERY DOOR.** It sits in
   `UEV_AddRewardLinkContext`, which `XI_AddRewardLink` reaches; `XE_RpsGlobal` writes a lane row
   without passing through it. Harmless today — its only callers are `AQP-FVT`'s three
   `REPL_Bootstrap*` fixtures — but it is an `XE_`, so an IMC-registered module could add a 50th
   lane tomorrow. Not fixed, because the available fix is a check in the wrong layer
   (`RPS|XE>WRITE` is shared by many writers).

## 5c. BUILT AND CUT 2026-12-21 — `Deploy/PureV76`, and what the generator could not emit

**THE ROUND IS `PureV76`: 9 transactions, 16 modules (1 new), 9 interface bumps (1 new), 2 new
tables.** Six transactions are generated (`01`–`06`); three are hand-written and interleaved. Full
narrative, per-transaction gas and the post-deploy sequence are in `Deploy/PureV76/README.md`;
this section keeps only what a future round-builder needs.

### The bundler strips `create-table` per MODULE, and it bit twice in this round

**MEASURED, after `_deploybundle.py --write`:**

```
Deploy/PureV76/03_deploy.pact   ;; (create-table FVT|T|RPS|Lanes)        <- COMMENTED OUT
Deploy/PureV76/03_deploy.pact   ;; (create-table FVT|T|ScoreEntities)    <- COMMENTED OUT
Deploy/1_Pure/12_deploy.pact    ;; (create-table P|T) / (create-table P|MT)   <- AQP-STAKE's own
```

`RPS` is LIVE, so the bundler treats the whole module as an UPGRADE and strips every `create-table`
in it — right for the eighteen tables that exist, wrong for the two that do not. **Table novelty is
a per-TABLE property; the bundler decides it per-MODULE.**

And the same logic went wrong in the *other* direction for `AQP-STAKE`: a module ABSENT from
`NEW_MODULES` is treated as an upgrade, so the new module's own two policy tables shipped
suppressed. It would have loaded, implemented its interface, passed every signature check, and
**died on its first `P|A_AddIMP`.** Fixed by registering it in `NEW_MODULES`.

**THE FAILURE MODE IS THE DANGEROUS KIND: IT DOES NOT FAIL AT DEPLOY.** Confirmed against mainnet
rather than reasoned about:

```
(describe-table ouronet-ns.RPS.FVT|T|RPS|Global)    -> "EXISTS"                      102 gas
(describe-table ouronet-ns.RPS.FVT|T|RPS|Lanes)     -> "has no such member"
(describe-table ouronet-ns.RPS.FVT|T|ScoreEntities) -> "has no such member"
```

### The create and the backfill are ONE transaction, and that was tested before it was written

`03b_MANUAL_create-and-backfill-short-indexes.pact` carries both `create-table`s **and** both
backfills. The reason is that `FVT|T|ScoreEntities` is NOT an opt-in twin — this round points the
module's own internal consumers at it — so an empty index does not degrade, it **lies**: `[]` is
indistinguishable from "this farm employs nobody" and `URC_InjectDenominatorFresh` over `[]` folds
to `0.0`. A separate backfill transaction would leave a window of one or more blocks in which
exactly that is true.

Proven in the REPL first, and it is worth keeping because it is not obvious:

```pact
(begin-tx)
(module M GOV ... (deftable T:{S}) (deftable T2:{S2}) ...)   ;; upgrade
;; (create-table T)                                          ;; suppressed, exists
(create-table T2)
(acquire-module-admin M)
(map (lambda (k:string) (write M.T2 k {...})) (keys M.T))     ;; backfill
(commit-tx)                                                  ;; Load successful
```

**`acquire-module-admin` IS REQUIRED and V68's precedent omits it.** A top-level `create-table` on
another module's table **in a later transaction** aborts with `Module admin necessary for operation
but has not been acquired: RPS`. It is NOT required when the `create-table` rides in the same
transaction as the module definition, which is why the generated files never carry it.
`Deploy/PureV68/02_MANUAL_create-legweight-table.pact` has the bare form, and
`FVT|T|RPS|LegWeight` is live with 864 rows — so either the operator added the line at send time or
the node accepted it. Neither is something to rely on.

### What the repo already enforced, and what it does not

**CORRECTED 2026-12-21 — THE SENTENCE THAT STOOD HERE WAS FALSE.** It read *"Nothing in the repo
can enforce that ordering, which is exactly why it is written here,"* followed by a paragraph
proposing a tool to close the gap. **The tool already exists.** `REPL/tools/_tableevidence.py` is
fatal in the gate and reported this on the FIRST run after the `deftable` was declared:

```
UNVERIFIED  RPS.FVT|T|RPS|Lanes -- its create-table is suppressed and no probe covers it
GATE FAILED: a suppressed create-table has no evidence the table exists.
```

Writing "nothing enforces this" ABOUT A THING THAT IS ENFORCED is worse than saying nothing: it
invites the next reader to build the check that exists, and it understates the guarantee they
already have. Resolved the way the tool prescribes — a `SHIPPING` entry queueing BOTH tables behind
the named deploy file, never by hand-editing the probe's own evidence. The queue is a claim with an
expiry: it reports itself STALE the first time a probe finds the table live, which is how all eight
previous entries were removed.

```
live tables: clean -- 246 suppressed create-table(s), 243 confirmed on chain, 3 queued for repair
```

**Three things remain outside any check, and they are in `README.md` and each file's own header
because nothing else can hold them:**

1. **The interleaving.** `_cutround.py --check-pending` diffs only `NN_deploy.pact` and
   `MANIFEST-round.md`, so the three hand-written transactions are invisible to it — exactly as
   V68's create-table and fourteen backfill sends were.
2. **That `03b` actually ran.** `00_VERIFY_short-indexes.pact` is the only thing that can answer
   this afterwards, and it must be run BEFORE as well, where it should report every FVT as a
   disagreement — that is the evidence it can fail.
3. **`AcquisitionFarmsVaultsTreasuriesV16`.** This bump was NOT in the plan; the three new
   `XE_Reassign*WithBundles` doors were declared on the LIVE V15, and `_liveinterfaces.py --check`
   refused the round with `EMITTED BUT LIVE ... THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING`.
   That is the PureV26 outage shape. **Run that check on every round; a cascade computed by
   reading is a cascade with a hole in it.**

### What `_livemodules.py --diff` does NOT say, and why the round is bigger than it

`AQP-INFO` names five of this round's bumps and only re-points modrefs, so `--diff` reports it
shape-identical. It is in NO deploy chain either, so it cannot go in `also` — the planner has no
position for a module it never globbed. It is **anchored** after `TS02-C3` via `extra`. The two
OuronetUI AppReads modules are in the same class and are carried by the hand-written
`06b_APPREADS_OuronetUI.pact`, with their own LIVE interfaces **stripped**.

---

## 5d. FOLDED IN 2026-12-21 — the EIGHT stake/unstake twins

**The first cut shipped SHORT variants for the three REASSIGNS only.** That left the other half of
the Elite Dispersal feature — staking — with no cheap path at all, which was not noticed until the
UI work asked *"which is the cheap stake entrypoint?"* and the answer was *there isn't one*.

**Folded into V76 rather than deferred to a V77**, because `AcquisitionStakeV1`,
`AcquisitionFarmsVaultsTreasuriesV16` and `TalosStageTwo_ClientThreeV21` are all **NOT LIVE** — so
per the versioning policy (*"new/active work stays on V1 until first mainnet deployment"*) they
are edited in place and the 9-interface cascade is paid **once** instead of twice.

**ONE READER EXPLAINED ALL ELEVEN.** Every stake-family entrypoint reaches exactly one heavy
reader and it is the same one, `URHC_BuildStakeSettleBundle` — because `XI_*StakePhases` already
reached zero after the score-entity index landed. So the doubled prefix was honest and removing it
is a one-call lift. **Count the DISTINCT readers before sizing a twin programme**: the first
estimate for the reassigns was fourteen and the measured answer was one.

| added | where |
|---|---|
| 3 × `XE_*StakeFlowWithBundle` | `AQP-FVT` — TrueFungible / OrtoFungible / Collectable |
| 8 × `C_{Stake,Unstake}*` | `AQP-STAKE`, over 3 shared `XI_1\|` recipes |
| 8 × `AQP-STAKE\|C_*` | `TS02-C3` |

A stake takes **one** bundle where a reassign takes two — the only structural difference. Eight
entrypoints over three recipes is deliberate: a scan reintroduced under any recipe turns
`_heavy.py --check` red on all eight at once.

```
[6.2.4] <<TX-FVT-11d-GAS>>   SHORT stake 54,642   LONG 94,598   saved 39,956   (42%)
```

Half the reassign's 80,060, exactly as predicted: one beneficiary settled means one scan removed.

**WHY THE PER-LEG PRICE IS THE POINT — Elite Dispersal.** Measured on mainnet 2026-12-21, **220 of
237** accounts hold ≥ 1.0 total Elite Auryn, so one dispersal is **220 transactions**. StoaChain
mines ~1.84M gas per 30-second block, so the leg price is the **wall clock**: ~13 LONG reassigns
per block against ~34 SHORT (≈8.5 min against ≈3.5 for 220 legs), and ~19 LONG stakes against ~33.

**`AQP-POOL|CC_*` stays untouched** — DUAL, not replacement — and nothing is reachable from the
client until the registry carries it: `buildCall` resolves argument order from
`@ouronet/talos-registry`, generated from `Deploy/OURONET-REGISTRY.json`, generated from the
CHAIN. `AQP-STAKE` appears in neither today.

## 6. ANSWERED — the four questions this document opened with

1. **Module name `AQP-STAKE`** — confirmed by the owner before a line was written, because it is
   immutable. `05b_STAKE.pact`, deploys after `05_FVT.pact`, 17,611 gas.
2. **Lane ceiling: 49** (owner, 7×7). `CT_MAX_REWARD_LANES`, enforced in
   `UEV_AddRewardLinkContext` against the per-FVT counter RPS already maintains at write time.
   It bounds the ENABLED set, not the rows.
3. **Per-reader scoping** — done, and the answer was much better than fourteen. Five of the
   fourteen were not scans at all (the four DOM readers plus `URHC_BelowShareOfPayout`, which only
   delegates), three die with the lane index, and the last real scan on the stake path
   (`FVT|T|ScoreEntityLink`) got the second index. **`XI_*StakePhases` now reaches ZERO heavy
   readers**, and `_heavy.py --check` reports `single-reaches-heavy 0` for all three new `C_`
   twins.
4. **Do the caps move cleanly?** — the question dissolved. **No capability moved.** The twins do
   not re-implement the operation; they build the SHORT bundle and hand it to
   `XE_Reassign*WithBundles` on AQP-FVT, which opens the SAME capability the LONG twin does. The
   money code is not duplicated, so there was nothing to port.

### Still open, and it is a RULING rather than a task

**The `URH_` band means two unrelated things.** `StoicSyntax-Prefixes.md` defines it as *"Scan read
(`select`/`keys`) — expensive/unbounded"*, which is two properties joined by a slash: a `select` is
bounded in count and costs 40,000 flat, while `URC_EpochWindow` is **unbounded in count** and costs
~7 gas per epoch. The four DOM readers were renamed because they do not scan; `URC_EpochWindow`'s
unboundedness is real and the prefix system has no marker for *cheap per unit, unbounded in count*.
Recorded in `03b_DOM.pact` where the function lives. **Proposal: split the band — `URH_` for scans,
a separate marker for unbounded point-read loops.**

**And one bound was not taken.** `FVT|T|ScoreEntityLink` has no ceiling, so the index it feeds is
unbounded in principle. It was converted anyway, because the SHORT form wins at every realistic
size and the LONG reader is kept — but a ceiling there would make the claim structural rather than
empirical.

## 7. VALIDATION THE OWNER WILL RUN

Add stake to the table, then a second BVST split to Elite Auryn owners, and compare against the
296,834-gas baseline on the same pool shape.

The REPL already measured the piece that baseline was built from:
`[6.2.4]_AQP-FVT.repl` `<<TX-FVT-11b-GAS>>` — **SHORT 53,164 · LONG 133,224 · saved 80,060**,
within 26 gas of the 80,062 predicted from the two scans.
