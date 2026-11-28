# SPEC — the OURO daily emission distribution engine

**Settled 2026-11-28** after a long design conversation (owner + agent). This is the build
spec: what to write, in what order, and the reasoning behind each decision that is NOT
obvious. Read §0 first — it is the list of ideas that were tried and rejected, and every one
of them will look attractive again to whoever reads this cold.

---

## 0. REJECTED DESIGNS, AND WHY — read before proposing a change

**0.1 Use the khronoton `ouronet.aqp-inject` built-in for the emission legs.**
Rejected. A built-in owns its transaction and carries no author Pact, so the ledger write
cannot be atomic with the payment. A separate recording step is unsafe: `runs-driver.ts:648`
sets `canReplan = (mode === "planner")`, so a failed `mode:'single'` step kills the whole RUN
with no retry; the next firing restarts at step 0 and would pay the leg TWICE. The built-in is
still used for `aqp-unstall` (§4) and for flows that need no recording (Stoicism).

**0.2 Record the inject inside the sovereign core (`record:bool` / a tag on `CC_Inject`).**
Rejected as unnecessary, not as wrong. It exists to let a non-DSP caller produce a trustworthy
record. DSP is the caller for every recorded inject, so it ticks its own table. This would
have cost an `AcquisitionFarmsVaultsTreasuriesV10 → V11` bump and an **8-module** cascade
(`05_FVT`, `04_TS02-C3`, `07_MTX-AQP`, `06_VCT`, `08b_EVCT`, `08_DSA`, `15_O-UI-FIFTEEN`,
`03_DSP+`) for nothing we do not already get for free.

**0.3 Two counters (DSP `expected` vs a sovereign `actual cumulative`).**
Rejected — the owner found the flaw. The counters have different SCOPES: `expected` counts
emission shares, `actual` counts every inject by that injector. One stray inject from DSP-S2
and an owed leg reads as paid. Silent underpay.

**0.4 Derive "was this paid" from chain state (vault rewards, dispenser balance).**
Rejected. Inject is PERMISSIONLESS, so a third party injecting into the same lane contaminates
any cumulative. Dispenser-balance inference works only because failures truncate the leg
sequence, cannot distinguish two legs of equal amount, and breaks the moment anyone touches
the bucket. Self-ticking legs make it unnecessary.

**0.5 A verification step that checks the inject legs ran.**
Rejected. Pact CANNOT READ EVENTS, so a later step has no on-chain way to see that an inject
happened — only the balance inference of 0.4. Legs that tick themselves remove the need.

**0.6 On-chain probe (read staleness, then pick `CC_InjectFinalize` vs `CC_Inject`).**
Rejected, MEASURED. The scan costs more than it saves:

| | gas |
|---|---:|
| `URH_FvtStalePresentUsers` alone | 83,483 |
| `CC_InjectFinalize`, clean vault | 147,762 |
| `CC_Inject`, clean vault | 228,021 |

Branch = 83,483 + 147,762 = **231,245** vs `CC_Inject` **228,021**. A net loss. The probe is
only worth doing OFF-chain, which is exactly why the built-in exists — and why we accept
paying ~80k/leg for not using it.

**0.7 Unstall-then-`CC_InjectFinalize` to capture the cheap path.**
Rejected — race. A user can go stale between the unstall step and the inject step, and
`CC_InjectFinalize` REFUSES on any staleness, so the leg aborts. `CC_Inject` repairs inline
and is immune. See §4.

**0.8 IGNIS is not a factor.** `02_IGNIS.pact:2091` — collection is skipped entirely when
`patron == GOV|DALOS|SC_NAME`. "Gasless patron" means the gas station pays STOA gas AND no
IGNIS is collected. Do not optimise for IGNIS on this path.

---

## 1. THE MINT STEP (chained step 0)

One transaction. When it returns, **DSP-S2 holds every token for distribution, in its final
form and final amount.** Nothing downstream converts anything.

1. `DPTF|C_Mint` the daily OURO onto DSP-S2.
2. Compute the **quantitative split** (7 shares, all in OURO) — `UC_StageTwoEmissionSplit`.
3. **COIL** every share whose destination lane is AURYN (Snakes 5% + Subsidiary 20% = 25%).
4. Write the emission row, including the **qualitative split** (§2).

The fuel is NOT performed here. It is the LAST leg (§3).

### COIL AT MINT — why

The AURYN legs deliver AURYN. If the coil happened at inject time, a leg settled hours or days
late would convert at a drifted index and silently under-deliver. Fixing the rate at mint makes
a late leg deliver exactly what was owed, however late it runs.

### FUEL LAST — OWNER RULING, 2026-11-28, and the reasoning is deliberate

Coiling BEFORE the fuel converts at the lower pre-fuel index, so the AURYN legs receive MORE
AURYN; the fuel then raises the index, and those vaults — now holding AURYN — participate in
the rise.

THAT IS THE INTENDED OUTCOME. The fuel is a distribution to EVERY AURYN holder, and a vault
that has just been paid in AURYN is one of them. Coiling after the fuel would hand the vault
exactly its OURO-value and exclude it from a distribution it is entitled to share in.

An earlier draft of this spec argued the opposite — that coiling pre-fuel is a "windfall" in
which the subsidiary captures part of the fuel. That framing assumed the correct outcome is
"the vault receives exactly X of value", which is an assumption, not a derivation. Owner
ruling: AURYN-paid vaults ride the fuel like any other holder. Fuel goes last.

---

## 2. THE EMISSION ROW — one per day

```pact
(defschema emission-leg
    @doc "ONE distribution obligation. `kind` discriminates how it is settled; `target` is \
        \ read according to kind: inject -> fvt-id, transfer -> ouronet account, fuel -> ats-id."
    kind:string          ;; "inject" | "transfer" | "fuel"
    rt-id:string         ;; the token ACTUALLY delivered (OURO, or AURYN post-coil)
    amount:decimal       ;; FINAL amount, in rt-id. Never re-derived downstream.
    target:string        ;; fvt-id / account / ats-id, by kind
    executed:bool)       ;; settled, in the same tx as the move
```

Carried on the existing `OuroEmission` row as `legs:[object{emission-leg}]`.

**A LIST, not `leg-one`...`leg-seven`.** Named fields cannot be iterated, so healing would need
seven hand-written branches and VestaMinter would need a new schema. With a list, outstanding
work is one expression:

```pact
(filter (lambda (l:object{emission-leg}) (not (at "executed" l))) legs)
```

`amount` is `decimal`, never `string` — khronoton's `findBadDecimalAmount` tripwire exists
because bare-integer amount strings are a real failure mode.

### The seven legs, in settlement order

| # | kind | target | share | token delivered |
|---|---|---|---|---|
| 1 | inject | CustodiansVault | 20% | OURO |
| 2 | transfer | Demiourgos treasury | 10% | OURO |
| 3 | inject | SnakesTreasury | 5% | **AURYN** (coiled at mint) |
| 4 | inject | CompanySharesTreasury | 5% | OURO |
| 5 | inject | OuroLpFarm | 20% | OURO |
| 6 | inject | SubsidiaryTreasury | 20% | **AURYN** (coiled at mint) |
| 7 | fuel | Auryndex ATS | 20% | OURO — **LAST** |

**LIVE LANES, read from mainnet 2026-11-28** (`URH_FVT-RG|EnabledRewardRows`):

| vault | enabled lanes |
|---|---|
| CustodiansVault | OURO |
| SnakesTreasury | **AURYN + OURO** |
| CompanySharesTreasury | OURO |
| OuroLpFarm | OURO + VST |
| SubsidiaryTreasury | **AURYN + WSTOA — no OURO lane** |

Subsidiary MUST be AURYN; it has no OURO lane. Snakes has BOTH lanes, and leg 3 is therefore a
policy choice: **OWNER RULING 2026-11-28 — Snakes is AURYN.** The mint coils **25%** (Snakes 5%
+ Subsidiary 20%), not 20%. The OURO lane added to Snakes on 2026-11-27 stays enabled but is
not used by the emission.

## 3. THE DISTRIBUTION LEGS — one chained step each

Every leg step is `mode:'single'` DSP Pact. Each step:

1. reads its own leg from the latest emission row;
2. **returns a no-op sentence if `executed` is already true** — there is NO skip mechanism in
   the engine (the `idempotent` column exists but `runs-driver.ts` / `run-advance.ts` never
   read it), so "skipping" means a cheap transaction that does nothing;
3. otherwise performs the move and sets `executed: true` **in the same transaction**.

That co-location is the entire safety property. A mark without a payment is impossible because
the payment is the form before it; a payment without a mark is impossible because they commit
together.

Injects use **`CC_Inject`** — never `CC_InjectFinalize` (§0.7).

---

## 4. UNSTALL STEPS — the built-in, used where it is irreplaceable

One `mode:'planner'` `ouronet.aqp-unstall` step **before each inject leg**. Its params are
static (`fvtId`, `patronAccount`, `rewardDptfId`) so nothing needs to be yielded.

- It FANS OUT — `pure/split-plan.js` probes and packs `CCp_FvtFixSlice` into disjoint,
  parallel-safe slices. This is the one thing Pact cannot do, and the only reason to use a
  built-in here.
- It emits **zero legs when the vault is clean**, so the cost on a clean day is one plan read.
- `CCp_FvtFixSlice` is used, never `CCp_InjectFixChunk`: the latter takes a chunk SIZE off a
  shared list, so parallel sends hit the same users and record the forced-fix penalty twice.

**The race is handled by `CC_Inject`, not by the unstall step.** A user going stale between
the unstall and the inject is simply repaired inline by `CC_Inject`. The unstall step is a GAS
OPTIMISATION; the inject is the correctness backstop. Sizing: `CC_Inject` ≈
`199,096 + 5,189×n`, so ~350 users would have to go stale in the gap between two transactions
to threaten the 2M ceiling. Measured staleness across all five vaults, 2026-11-28: **one user**.

---

## 5. HEALING, AND THE 4×/DAY SCHEDULE

Every step fires on every run; there is no conditional execution. Behaviour per run:

- **New day** → mint step mints; every leg is outstanding and settles in order.
- **Same day, all legs executed** → every step no-ops. The run is GREEN and says so.
- **Same day, legs outstanding** → mint step does not mint; executed legs no-op; outstanding
  legs settle. **This is the healing path** and it needs no engine support, because each leg
  decides for itself.

A leg that failed because its earlier sibling failed is picked up by the next firing — four
chances a day. Because every amount is read from the row and never from a yield, a leg is
settleable hours or days later for exactly what was owed.

**Cost accepted deliberately** (owner ruling): 13 steps × 4 firings, mostly no-ops on a settled
day. Transaction count is not being optimised for.

---

## 6. WHAT IS NOT BUILT, AND WHAT WOULD CHANGE IT

The only khronoton feature that would improve this: **a planner parameter sourced from an
on-chain read at plan time** (e.g. `{"$read": "(…)"}` resolved by the `/local` the planner
already uses). That alone would let the inject legs move to the built-in — gaining the
off-chain probe, ~80k gas/leg — with **zero contract changes**, because the DSP ledger would
keep working exactly as it does. Until then the DSP legs stay.

See `Khronoton/docs/work/inject-fanout/HANDOFF.md`.

---

## 7. BUILD ORDER

1. `emission-leg` schema + `legs:[object{emission-leg}]` on `OuroEmission` (the table is new
   in V48 and undeployed, so the schema change is free).
2. Move COIL into the mint step (fuel stays a leg, LAST); write all 7 legs, none pre-ticked.
3. Rewrite `AA_OuroMinterStageTwoLeg` → read leg, no-op if executed, settle, tick.
4. Add a transfer-kind leg path (the Demiourgos treasury leg is no longer in the mint tx).
5. REPL: extend `TX-BOOT-S2LEDGER` for the no-op-when-executed path, the transfer leg, the
   AURYN leg, and a healing run.
6. Cronoton JSON: 1 mint + 5 unstall (planner) + 7 leg steps = 13 (see 7.1).
7. `_deploybundle.py --write`, `_purev48.py --write`, gate.

### 7.1 The 13 chained steps

| # | mode | what | no-ops when |
|---|---|---|---|
| 0 | single | MINT: mint OURO, split, coil AURYN shares, write the row + 7 legs | the day is already minted |
| 1 | planner | `aqp-unstall` CustodiansVault | zero legs when clean |
| 2 | single | leg 1 — inject OURO -> CustodiansVault, tick | `executed` already true |
| 3 | planner | `aqp-unstall` SnakesTreasury | zero legs when clean |
| 4 | single | leg 3 — inject -> SnakesTreasury, tick | `executed` already true |
| 5 | planner | `aqp-unstall` CompanySharesTreasury | zero legs when clean |
| 6 | single | leg 4 — inject OURO -> CompanySharesTreasury, tick | `executed` already true |
| 7 | planner | `aqp-unstall` OuroLpFarm | zero legs when clean |
| 8 | single | leg 5 — inject OURO -> OuroLpFarm, tick | `executed` already true |
| 9 | planner | `aqp-unstall` SubsidiaryTreasury | zero legs when clean |
| 10 | single | leg 6 — inject AURYN -> SubsidiaryTreasury, tick | `executed` already true |
| 11 | single | leg 2 — transfer OURO -> Demiourgos treasury, tick | `executed` already true |
| 12 | single | leg 7 — FUEL Auryndex with OURO, tick | `executed` already true |

Each unstall sits IMMEDIATELY BEFORE the inject it serves, so the window in which a user can
go stale between repair and inject is one transaction wide. `CC_Inject` closes that window
anyway (§4); the adjacency just keeps the inline repair small.

The transfer (11) and the fuel (12) carry no staleness, so they need no unstall step. The fuel
is last by owner ruling (§1).

**HOW A STEP NO-OPS.** There is no skip in the engine. A `single` step reads its leg and
returns a sentence without writing when `executed` is true; a `planner` step emits zero legs
when the vault is clean. Both still cost one transaction. On a fully settled day all 13 fire
and all 13 no-op, and the run is GREEN.
