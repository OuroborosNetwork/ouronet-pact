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

## 5c. THE ROUND NEEDS TWO HAND-WRITTEN TRANSACTIONS, AND THE GENERATOR CANNOT EMIT EITHER

**MEASURED 2026-12-21, after `_deploybundle.py --write`:**

```
Deploy/1_Pure/11_deploy.pact:5620:   ;; (create-table FVT|T|RPS|Lanes)      <- COMMENTED OUT
```

`RPS` is LIVE, so the bundler treats the whole module as an UPGRADE and strips every
`create-table` in it — correct for the twenty tables that already exist, and **wrong for the one
that does not.** Table novelty is a per-TABLE property; the bundler decides it per-MODULE. A live
module gaining a new table is invisible to that logic.

**THE FAILURE MODE IS THE DANGEROUS KIND: IT DOES NOT FAIL AT DEPLOY.** The round would install an
`RPS` whose `deftable FVT|T|RPS|Lanes` names storage the chain has never created. Nothing aborts.
The first failure is the first WRITE — i.e. the first time anyone adds or toggles a reward lane —
and by then the round is live and the deployer has moved on.

Confirmed against mainnet rather than reasoned about:

```
(describe-table ouronet-ns.RPS.FVT|T|RPS|Global)  -> "EXISTS"                        102 gas
(describe-table ouronet-ns.RPS.FVT|T|RPS|Lanes)   -> "has no such member"
```

`Deploy/TABLES.md` ALREADY carries the probe line for the new table and already states the rule:
*"`(create-table X)` fails if X already exists, and which tables exist is a property of the chain
that this repository cannot determine. So ask the chain."* The mechanism exists; what it cannot do
is write the transaction.

**REQUIRED, IN THIS ORDER:**

1. **`(create-table FVT|T|RPS|Lanes)`** — AFTER the `RPS` upgrade (the module must already declare
   the `deftable`) and BEFORE any lane write.
2. **The backfill** — one `A_` pass that reads `FVT|T|RPS|Global` and writes one `FVT|T|RPS|Lanes`
   row per FVT. **Until it runs, every SHORT read returns `[]` while the LONG read returns the
   real lanes** — the `with-default-read` default is indistinguishable from "this FVT pays
   nothing", so a settle would silently skip every lane rather than abort. 30 rows on mainnet
   today, so the pass itself is trivial; the ordering is not.

**DO NOT SHIP THE SHORT READERS TO ANY CALLER BEFORE BOTH HAVE RUN.**

**CORRECTED 2026-12-21 — THE SENTENCE THAT STOOD HERE WAS FALSE.** It read *"Nothing in the repo
can enforce that ordering, which is exactly why it is written here,"* followed by a paragraph
proposing a tool to close the gap. **The tool already exists.** `REPL/tools/_tableevidence.py` is
fatal in the gate and reported this on the FIRST run after the `deftable` was declared:

```
UNVERIFIED  RPS.FVT|T|RPS|Lanes -- its create-table is suppressed and no probe covers it
GATE FAILED: a suppressed create-table has no evidence the table exists.
```

It found by machine, in one run, what had taken a hand-written `describe-table` against mainnet to
notice — and unlike a line in a handoff, it will keep finding it for whoever comes next. Writing
"nothing enforces this" ABOUT A THING THAT IS ENFORCED is worse than saying nothing: it invites
the next reader to build the check that exists, and it understates the guarantee they already have.

**RESOLVED the way the tool prescribes**, not by hand-editing its registry — which its own header
forbids: *"The registry is EVIDENCE, not a wish: it is only ever written by `--probe`, which talks
to the chain. Editing it by hand to make the gate pass reintroduces exactly the assumption that
caused this."*

- `Deploy/PureV76/02_MANUAL_create-rps-lanes-table.pact` — the create-table, as its own
  transaction, for the reason the V68 and V51 precedents give.
- A `SHIPPING` entry in `_tableevidence.py` queueing the table **behind that named file**. The
  queue is a claim with an expiry, not a waiver: the entry reports itself STALE the first time a
  probe finds the table live. Seven previous entries were all removed by that staleness report
  rather than by anyone remembering.

`live tables: clean -- 245 suppressed create-table(s), 243 confirmed on chain, 2 queued for repair`

## 6. OPEN — must be answered before build

1. **Module name `AQP-STAKE`?** Immutable after deploy.
2. **Lane ceiling** for the `W_` layer: 7 / 10 / 49 / other.
3. **Per-reader scoping of the other 12 heavy readers** (§2.2) — the plan is not costed until done.
4. **Do the eight caps move cleanly?** One checked and portable; seven unchecked.

## 7. VALIDATION THE OWNER WILL RUN

Add stake to the table, then a second BVST split to Elite Auryn owners, and compare against the
296,834-gas baseline on the same pool shape.
