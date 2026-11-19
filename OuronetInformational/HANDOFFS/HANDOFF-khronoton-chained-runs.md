# HANDOFF — Chained Khronoton runs (multi-step, fan-out, barrier)

**For:** the `@ancientpantheon/khronoton-core` repo
(`/home/ancientbox/ClaudeWS/AncientPantheon/constructors/Khronoton/packages/khronoton-core`, v0.12.0)
**Written:** 2026-11-18, from a read of the engine source, not from its docs.
**Driving job:** the daily Stoicism reward pipeline (below). The second consumer is
`DSP::AA_OuroMinterStageTwo`, a longer chain of the same shape.

---

## 0. The job this exists for

```
Step A   drain k:1b440c72… → the dispenser's STOA address, wrap STOA → WSTOA     1 tx
Step B   inject the StoicismVault with the dispenser's WSTOA balance             1 tx, or N legs
Step C   evict the vault's rewards                                               1 tx, or N legs
```

Sequential between steps; **within** B and C the fallback may be several transactions. A step is
complete only when **every** leg has confirmed; a run must re-loop over missed legs before
advancing. Individual steps must be firable standalone for testing.

**The two fan-outs are not the same kind, and this is load-bearing:**

| step | fallback | mode |
|---|---|---|
| **B** inject | `AQP-FVT\|CCp_InjectFixChunk` × n → `CC_InjectFinalize` | **SERIAL** — a cursor pager; it computes its own window from stored progress. Firing n at once corrupts the offset. |
| **C** evict | `AQP-EVCT\|AAp_EvictMultiRewards` × n, from `URHC_BuildEvictSlicePlan` | **PARALLEL** — fed disjoint slices, order-independent. |

Build only the parallel mode and the inject fallback is silently wrong — wrong in the way that
corrupts a cursor rather than erroring. (For `OuroMinterStageTwo` the four inject legs *are*
parallel, because they are four different vaults. Both modes are needed.)

---

## 1. THE BLOCKING FINDING — the tick cannot await a chained run

This is not a data-model problem and it must be settled before anything else is designed.

`src/server/loop.ts:46-68` runs one `setInterval` guarded by a single closure boolean:

```ts
let running = false;
const handle = setInterval(async () => {
  if (running) return;          // a prior pass is still in flight — do NOT stack
  running = true;
  try { await runTick(new Date(), ctx); await runManualBatch(new Date(), ctx); }
  ...
```

and `src/server/tick.ts:140` awaits the fire **inline**:

```ts
const result = await fireByServerResolver(definition, row, { ... });
```

which awaits `listenWithTimeout` — default **`LISTEN_TIMEOUT_MS = 300_000`, five minutes**
(`seams.ts:290`, applied `executor.ts:344`).

**Therefore: four evict legs awaited serially freeze the entire scheduler for twenty minutes.**
Not just that cronoton — every cronoton, plus the manual-batch processor, because `running`
guards the whole pass.

So a chained run **cannot** be implemented as "a longer `await` inside the tick". The engine has
to stop awaiting confirmation and start *polling* it across ticks. Everything in §3 follows from
that single inversion.

**The enabler is already there.** `executor.ts:412-423` derives the request key from the signed
transaction *before* submission:

```ts
const derivedRequestKey = typeof signedAny.hash === "string" ? signedAny.hash : null;
```

and `:425-441` already treats "submitted but listen unavailable" as a recoverable state (the 504
path, REQ-23). So submit-without-await is a small change to an existing seam, not a new concept.

---

## 2. What exists, and what does not

**Reusable as-is:** `CodexTxDefinition` (`types.ts:83-99`) is exactly the right unit for a *leg* —
one pactCode, one payload, one signer set, one gas config. `executeCodexTransaction` fire/simulate.
`fireByServerResolver` as the universal dispatch point. The `claimDueCodexCronoton` conditional-
UPDATE pattern (`store/claim.ts:108-156`) is the correct template for a per-leg claim. The
resolver registry (`resolvers.ts:90-104`) is the correct template for a planner registry.
`ensureColumn` (`schema.ts:122-128`) is the only migration primitive and is adequate.

**Does not exist anywhere in the package:** run/step/leg tables or columns; step ordering or a run
cursor; per-leg confirmation state beyond `FireTxKey.ok?`; "all legs confirmed" gating; resume
over missed legs; retry/backoff; any cross-tick in-flight state or claim lease; per-form
capability attachment within one transaction; any caller of `createRunningFire` /
`appendFireTxKeys` / `finalizeFire` (they are exported seams with **zero call sites**); schema
versioning.

**Three current behaviours are incompatible with chained runs and must change:**

1. **`tick.ts:22-32` — "Single attempt, no retry, no backoff, NO auto-pause. Exactly ONE fire row
   per fire."** A chained run is by definition many transactions and must resume. This policy is
   correct for one-shot fires and must be *scoped to them*, not deleted.
2. **`resolvers.ts:203-214` — `adaptMultiTxSummary` always reports `ok: true`.** A multi-tx
   orchestrator's failure is currently invisible to fire history. A chained run that cannot report
   a failed leg is worse than no chained run.
3. **`handlers/execute.ts:200-203` — `executeNow` returns `202 { queued: true }` for a `multi-tx`
   row and never fires.** Today you cannot manually fire a multi-tx cronoton at all.

---

## 3. The upgrade, in dependency order

### Phase 0 — non-blocking submit (the keystone)

Add a third executor mode beside `simulate` and `fire`:

* **`submit`** — build, sign, pre-flight, submit, return `{ requestKey, chainId, networkId }`.
  **Does not await confirmation.**
* Add `ChainClient.pollRequestKeys?(keys, chainId)` to the seam (`seams.ts`), implemented in
  `src/blockchain/stoachain.ts` the way `preflightRead` and `getBlockGasLimit` already are
  (`stoachain.ts:128-146`). Kadena's `/poll` returns many keys in one call, which matters: a
  10-leg step must cost one request per tick, not ten.

`fire` stays exactly as it is. One-shot cronotons keep their current semantics and their current
tests.

### Phase 1 — persistence

Two new tables, appended to `SCHEMA_SQL`. No versioning work is needed: every statement is
`CREATE TABLE IF NOT EXISTS`, so fresh installs and upgrades take the identical path, which is the
property `schema.ts:108-121` already relies on.

```
codex_cronoton_runs
  id PK · codex_cronoton_id FK CASCADE · fire_id FK (the owning fire row)
  status            'planning'|'awaiting'|'advancing'|'succeeded'|'failed'|'abandoned'
  step_index INTEGER · step_count INTEGER
  started_at · modified_at · deadline_at · attempt INTEGER
  context_json      (carried between steps — e.g. the amount wrapped in step A)

codex_cronoton_run_legs
  id PK · run_id FK CASCADE · step_index INTEGER · leg_index INTEGER
  status            'pending'|'submitted'|'confirmed'|'failed'
  request_key · chain_id · definition_json · error_message
  submitted_at · confirmed_at · attempt INTEGER
```

Indexes: `(status, modified_at)` on runs for the driver's due-query; `(run_id, step_index, status)`
on legs for the barrier test.

**A leg row is written BEFORE its transaction is submitted.** This is the same enqueue-before-
persist discipline the pure tick already uses (`tick.ts:98-99`), one level down, and it is what
makes a crash recoverable: on restart the driver sees `submitted` legs with request keys and
polls them instead of re-sending.

### Phase 2 — the decision logic, pure

The package's stated preference is that decision logic lives in `src/server/pure/*.ts` with plain
input/output tests and no DB (see `runtime-args.ts`, `capability.ts`). Follow it:

```ts
// src/server/pure/run-advance.ts
export function advanceRun(
  run: RunState, legs: LegState[], now: Date, policy: RunPolicy
): RunAction[]    // 'submit-leg' | 'poll' | 'advance-step' | 'replan-step' | 'fail-run' | 'wait'
```

Everything interesting is decidable here with no I/O: is the barrier met, which legs are missing,
has the deadline passed, is this step serial (submit one, wait) or parallel (submit all). Make the
`mode` of a step an input, so serial-vs-parallel is one branch in a pure function with a test for
each rather than two code paths.

### Phase 3 — the driver

`advanceInFlightRunsOnce(now, ctx)`, added to `startKhronotonLoop` beside `runTick` and
`runManualBatch`. Per pass it must do **bounded** work: claim a batch of runs with the same
conditional-UPDATE pattern as `claimDueCodexCronoton`, poll their outstanding legs in **one**
`pollRequestKeys` call per chain, apply `advanceRun`'s actions, submit what it says to submit, and
return. No awaits on confirmation anywhere.

The tick's job for a chained cronoton becomes: claim as today, create the run + step-0 legs,
submit them, record a `running` fire (`createRunningFire` finally gets its caller), return.

### Phase 4 — SHIP TWO BUILT-INS. The planner registry is how, not what.

> **THE DELIVERABLE IS TWO EMBEDDED BUILT-INS — `ouronet.aqp-inject` and `ouronet.aqp-evict` —
> carrying the leg-construction logic ALREADY SETTLED AND PROVEN IN OuronetUI.** Owner decision,
> 2026-11-18: *"bake into the Khronoton, directly the Inject and Evict logic we have on Ouronet
> and KNOW it works … the user uses the built in, and simply adds as input the pool or whatever
> simpler input the inject and evict needs."*
>
> A generic planner registry is the **mechanism underneath them**, not an alternative to them.
> Build the registry because the built-ins need somewhere to live and because the next built-in
> should cost nothing — but a release that ships the registry and leaves operators to author
> their own splits has not delivered this feature.

**Why built-in rather than configured, and it is not operator convenience.** Leg construction is
precisely the part that must not be re-derived per cronoton. An operator pasting Pact code has to
pick the right split shape **every time**, and the failure mode of getting it wrong is not an
error — it is overlapping slices (double payment) or a corrupted cursor. OuronetUI already gets
this right, in production, with a UI that shows the operator which shape fits. **Port that logic;
do not rewrite it.** Two implementations of a slice split is two chances to overlap.

**Why a config DSL cannot do it either.** Building legs means: call a preflight reader → receive a
plan object → map its rows into N distinct payloads. That is a program. A DSL for it grows
forever, becomes a language nobody tests, and fails the same way — a mis-split that submits
overlapping slices.

The **registered planner** is the pattern the package already has for resolvers
(`registerServerResolver`, `resolvers.ts:97`; `pyth-flush` is referenced by name from a row and
the operator never writes its logic). The two built-ins are simply planners the package ships
with:

```ts
export interface StepPlanner {
  readonly name: string;                       // "aqp-evict-slices"
  readonly mode: "parallel" | "serial-then-finalize";
  plan(ctx: PlanCtx): Promise<{ legs: CodexTxDefinition[]; finalize?: CodexTxDefinition }>;
}
registerStepPlanner(planner)   // mirrors registerServerResolver
listStepPlanners()             // mirrors listServerResolvers — drives the Builder dropdown
```

The operator-authored part stays declarative and stays in the Builder UI. With a built-in that is
the WHOLE of it — no Pact, no split configuration, no gas threshold to pick:

```
step 1: { builtin: "ouronet.aqp-inject",
          aggregator: "StoicismVault-VbI5pmK2CWEf",
          lane: "WSTOA-8Nh-JO8JO4F5",
          executor: "<account>",
          amount: { from: "step0.wrapped" },
          gasless: true }
```

A raw step stays available for anything no built-in covers, and only that case needs the escape
hatch:

```
step 1: { single: <pactCode>, onOverGuard: { planner: "aqp-inject-fix", params: { chunk: 307 } } }
```

**`plan()` must read live chain state every time it is called, never cache its first plan.** That
single rule is what makes re-looping over missed legs correct: after 3 of 4 evict legs land, a
re-plan naturally returns only the beneficiaries still owed, because the chain already reflects
the three that paid.

**Where the split decision is made.** The hook exists: `resolvers.ts:327-334` simulates, compares
against `singleTxGasGuard` (default `1_600_000`, `seams.ts:294`) and currently *postpones* with

> `"postponed: gas ${gasUsed} exceeds single-tx guard ${guard} (multi-tx split deferred)"`

Replace the postpone with "invoke this step's planner". The parenthesis in that message is this
feature, and somebody already left the marker.

A note worth carrying: **simulate answers *whether*, the planner answers *how*.** A simulate that
aborts on gas gives no information about how to split; the Ouronet preflight readers
(`URHC_BuildEvictSlicePlan`, `URH_EvictInventory`, `URHC_EvictLegCount`) return the slices
directly. Prefer asking the chain for a plan over inferring one from a failure.

#### The two built-ins, specified

```
BUILT-IN  ouronet.aqp-inject
  aggregator   fvt-id          e.g. StoicismVault-VbI5pmK2CWEf
  reward lane  reward-dptf-id  e.g. WSTOA-8Nh-JO8JO4F5
  executor     the account whose tokens move
  amount       literal | <- previous step | <- executor's balance of the lane token
  gasless      [ ]  (see below)
  fits         TS02-C3::AQP-FVT|CC_Inject (patron executor fvt-id reward-dptf-id amount)
  does not     AQP-FVT|CCp_InjectFixChunk (patron fvt-id reward-dptf-id chunk)  x n, SERIAL
               -> AQP-FVT|CC_InjectFinalize (patron executor fvt-id reward-dptf-id amount)

BUILT-IN  ouronet.aqp-evict
  aggregator   fvt-id
  executor     the aggregator's owner
  gasless      [ ]
  shape        full | chain (DEFAULT) | packed
  plan         AQP-EVCT::URHC_BuildEvictSlicePlan / URH_EvictInventory / URHC_EvictLegCount
```

**Evict has THREE shapes, and the UI already recommends the one that is safe by construction.**
Taken from OuronetUI's own evict planner, which is the reference implementation and should be
PORTED rather than re-derived:

| shape | UI's own verdict |
|---|---|
| FULL — 1 TX | stalenessproof, **gas-limited** |
| **CHAIN — 1 TX PER LEG** | **recommended**, *safe by construction* — *"one drip and one payment each, so no transaction can approach the gas ceiling however large the aggregator is"*. A stale leg bounces (which is the §5.5 re-plan case). |
| SLICE — PACKED | *"measured, not guaranteed"*, **all-or-nothing** — one stale leg aborts the whole slice |

CHAIN is the degenerate case of the fed-slice entrypoint with one leg per slice, so it uses the
same `AAp_EvictMultiRewards` call. **Default to CHAIN.**

#### The gasless toggle — what it actually is

It is **argument 0**, not a different function. `XE_CollectIgnis` tests exactly one thing:

```pact
(iz-gassles-patron:bool (= patron (ref-DALOS::GOV|DALOS|SC_NAME)))
(if (and (!= ignis-sum 0.0) (not iz-gassles-patron)) ...collect... )
```

So the toggle swaps `patron` for `DALOS|SC_NAME` on the same Talos entrypoint. This is exactly
what `DSP` does: `AQP-FVT|CC_Inject GASLESS-PATRON S2-BUCKET|SC_NAME fvt-id lane amount`.

**THE AUTOMATON MUST HOLD THE DALOS KEY. Corrected 2026-11-18 — an earlier draft of this
reasoning claimed the gasless patron needs no key, which is wrong.** Owner: *"when selecting
whatever patron, the ownership of that patron must be checked. ALWAYS. by definition."* And it is
— `IGNIS::UEV_Patron`:

```pact
(if (ref-DALOS::UR_AccountType patron)                          ;; a smart account?
    (do
        (enforce (= patron DALOS|SC_NAME) "Only the DALOS Account can be a Smart Patron")
        (ref-DALOS::CAP_EnforceAccountOwnership DALOS|SC_NAME))  ;; ownership REQUIRED
    (ref-DALOS::CAP_EnforceAccountOwnership patron))             ;; standard: ownership too
```

Two guards, not one: only DALOS may be a smart patron, **and** you must prove you own it. So the
gasless path needs **two** signatures — the DALOS key (as patron) and the executor's key (the
account whose tokens move). They are different accounts and the builder must treat them as such.

**One open item, narrow.** `UEV_Patron` is reached through `IGNIS|C>COLLECT`, which is acquired on
the COLLECTION path — and the gasless branch is the branch that skips collection. Whether
`UEV_Patron` runs in that branch is not determinable by reading and is worth a red-team assertion
in `REPL/RedTeam/[RT-I]_GasStation.repl` (call a Talos entrypoint with `patron = DALOS|SC_NAME`
and no DALOS signature; assert it refuses). Settle it before relying on the toggle unattended.

### Phase 5 — handlers and observability

* **Per-step standalone fire.** Most of this exists: `simulateCodexTx` already accepts an
  arbitrary envelope with no stored row (`handlers/execute.ts:141-180`), and
  `executeCodexTransaction` is exported directly. What is missing is a route addressing
  *a stored cronoton's step by index*: `POST /cronotons/:id/steps/:index/{simulate,fire}`.
* **Fix `executeNow`** so a chained row starts a run instead of returning `202 queued`.
* **Fix `adaptMultiTxSummary`** to report real failure.
* **Per-leg visibility.** `FireTxKey` (`types.ts:212-220`) has a hardcoded domain union
  `"burn"|"continuation"|"bulk"` and no step index. Either widen it or let the leg table be the
  record of truth and have fire history read from it. The latter is cleaner — `tx_keys_json` is an
  unordered de-duplicated bag (`store/fires.ts:162-163`) and was never meant to carry ordering.

### Phase 6 — the merge optimiser (RECOMMEND DEFERRING — see §M below)

---

## §M. On merging steps into one transaction

The idea: if A, B and C each fit, try `[[A1 A2] B C]` as one sponsored transaction.

**The Ouronet gas station does support it.** `DALOS::GAS_PAYER` (`01_DALOS.pact:408-510`) inspects
an `exec-code` array of top-level form strings and accepts three shapes: **Case 1** one form
(`(coin.C_`, `(ouronet-ns.TS`, `(ouronet-ns.DSP`, `(ouronet-ns.STOAICO.`), **Case 2** two
`(coin.C_` forms, **Case 3** `(namespace "ouronet-ns")` + `(TS01-C1.DPTF|C_Transmute …)` +
`(let …)`. The module calls Case 3 *"THE SPONSORED-LET PRODUCT, and it is a PRODUCT, not a leak …
Forms beyond index 2 are deliberately NOT inspected: they are what the payment BUYS."*

So this is a real, intended door. Case 1 also means **individual steps are already sponsorable**,
which is what the testing requirement needs.

**But three things make the merge a poor first investment:**

1. **Capabilities and env-data are per-TRANSACTION, not per-form.** `buildTransaction`
   (`executor.ts:186-199`) calls `addSigner(pub, capFn)` once per signer and the `PactBuilder`
   seam (`:101-112`) exposes no way to scope a capability to form #2. `definition.payload` is a
   flat record, one `addData` per key, shared by all forms — so two merged forms wanting a key of
   the same name collide. A merged transaction is one signature set, one capability set, one
   payload namespace.
2. **It costs 25 IGNIS minimum, by design.** Case 3's door is a `TFT::C_Transmute` donation with a
   floor that exists precisely so a sponsored merged transaction cannot be free and repeatable
   until the station drains.
3. **It converts N independent failures into one all-or-nothing abort**, and for a fan-out it
   *also* destroys the parallelism the fan-out existed to buy.

**Rule if it is built, and it is not a separate policy — it follows from one fact.** Owner,
2026-11-18: *"a step that fanned out, it fanned out BECAUSE it didn't fit itself inside 2 mil, so
there is no reason to concatenate in that case."* A fanned-out step has already proved it exceeds
a single transaction; merging it into one with its neighbours cannot fit by definition. So the
optimiser only ever considers **consecutive steps that each resolved to a single transaction**,
and needs no rule about fan-outs at all. And weigh the gain honestly — for a once-daily job the saving is a little
latency and a little gas overhead, against a new failure mode in the most safety-critical part of
the engine. Build phases 0–5, run the pipeline for a few weeks, then decide whether the merge is
worth it with real numbers.

---

## 5. Failure, resume and concurrency — SETTLED by the owner, 2026-11-18

### 5.1 No automatic retry of a run. Ever.

**A failed run stays failed.** Status `failed`, step index and per-leg states recorded, and it
stops. Owner: *"let a failed chain be failed, and be done with it, and have proper logs to tell us
where it failed. Not retry blindly, which might get us into trouble."*

The motivating case is `DSP::AA_OuroMinterStageTwo`, which **mints**. Re-running the chain would
mint a second daily emission. No amount of cleverness makes that safe, so the engine must not try.

### 5.2 But RESUME-FROM-FAILED-STEP is the point of the run table

Re-running a chain and resuming one are different operations and only the first is dangerous.
What the owner already does by hand — *"I looked them up … and ended up firing them manually"* —
is a resume: the steps that landed stay landed, and only the failed step is re-attempted. The run
table turns that investigation into a button.

* **Automatic:** nothing. A failed run waits for a human.
* **Operator-triggered:** resume at `step_index`. Steps `< step_index` are never re-executed.

### 5.3 THE INVARIANT THAT MAKES RESUME SAFE FOR A MINT

> **A leg that has a request key is NEVER re-submitted — only polled.**

`executor.ts:412-423` derives the request key from the signed transaction *before* submission, so
there is no window in which a leg reached the chain and the engine does not know its key.
"Did this land?" therefore always has a definite answer and the engine never guesses.
Re-submission applies only to a leg with **no** request key, which by construction never reached
the chain.

This is not a retry policy. It is the property that lets a resume exist at all next to a mint, and
it must be enforced in the store layer, not left to a caller's discretion.

### 5.4 Two orthogonal properties, kept apart

| flag | what it describes | default |
|---|---|---|
| **`idempotent`** on a step | the OPERATION. `false` = mint-once; never auto-executed twice, and an operator resume past it requires explicit confirmation. | **`false`** — safest, and forces the author to decide once |
| transient vs permanent failure | THIS ATTEMPT. "no coin to drain" is permanent and a simulate says so cheaply; "a leg's gas was misjudged" is transient and a re-plan answers it. | derived, not stored |

Owner's worked example: `OuroMinterStageTwo` is **not** idempotent — it mints a fixed daily
emission. The Stoicism minter **is** — it mints whatever has piled up in the hub, so a missed day
is absorbed by the next run and nothing is done more than once.

### 5.5 A re-plan WITHIN a step is not a retry

If 3 of 4 evict legs confirm and one fails on gas, re-planning asks the chain who is still owed
and returns one smaller leg. Nobody is paid twice, because `plan()` reads live state (§4). Allow
this automatically, bounded to a small attempt count per step, and treat it as categorically
different from touching the chain twice. A step whose re-plans are exhausted fails the run per
§5.1.

### 5.6 Concurrency — SELF-blocking only

Owner: *"Blocking is done when self is still in flight. If another chained cronoton is in flight,
it must NOT block me."*

* A non-terminal run blocks a **new fire of the same cronoton**. Enforce with a unique index on
  `(codex_cronoton_id)` where status is non-terminal.
* **Different cronotons must overlap freely.** Note this is *not achievable today*:
  `loop.ts:53-58`'s single `running` boolean serialises the whole pass. It becomes true only once
  the non-blocking driver of Phase 0/3 exists — a reason to sequence Phase 0 first, not a
  conflict.
* Once a run settles, nothing is blocked. A run in flight now must not affect a fire two hours
  from now.

**The claim order bites here and must be handled explicitly.** `claimDueCodexCronoton`
(`store/claim.ts:108-156`) advances `next_fire_at` BEFORE the fire. So when a scheduled fire
arrives mid-run:

1. the schedule **still advances** — otherwise the row re-attempts on every tick in a tight loop;
2. **no run starts**;
3. a fire row is recorded with a specific reason — *"self in flight, run #N at step 2"* — so a
   skipped fire is visible rather than silent.

A 20-minute run on a 5-minute schedule will skip most fires. That is correct behaviour and it
should be loud.

### 5.7 Barrier deadline

A step whose legs have not all confirmed by `deadline_at` does **not** silently continue. Poll
once more, then either re-plan (§5.5, if attempts remain) or fail the run (§5.1). The engine never
advances past an unconfirmed leg — that is the invariant the cross-cutting test in §6 exists to
pin.

---

## 6. Testing and publishing conventions (observed, follow them)

* **vitest**, no globals — every test imports `{ describe, it, expect, … }` from `"vitest"`
  explicitly (`vitest.config.ts:3-5`).
* **Co-located is the dominant convention** — ~70 of 76 spec files sit beside their source.
  `tests/` is reserved for cross-cutting invariant gates (`tests/double-fire.test.ts`,
  `tests/tick-invariants.test.ts`) and shared harnesses.
* **Store tests use a REAL in-memory better-sqlite3 DB**, not SQL-string mocks
  (`store/claim.test.ts:16-37`). The rationale is stated in that file: *"A mock that always
  reports `changes: 1` cannot prove the double-fire window is closed."* Any new leg-claim must be
  proved the same way, with the two-racing-claimers pattern.
* Where new tests go: DDL shape + idempotency → extend `src/server/schema.test.ts`;
  `src/server/store/runs.test.ts` co-located; `advanceRun` → `src/server/pure/run-advance.test.ts`;
  driver orchestration → `src/server/tick.test.ts`; and **one new cross-cutting gate**,
  `tests/chained-run-invariants.test.ts`, asserting *a run never advances while any leg of the
  current step is unconfirmed* — the analogue of the existing double-fire gate.
* **Publish**: tag `v<version>` must exactly match `packages/khronoton-core/package.json`, or
  `publish.yml` fails before npm is contacted. Doc gates check the README status line, the README
  version history and the CHANGELOG's first heading all name the version. Auth is OIDC trusted
  publishing; `npm publish` runs from the package directory, not `--workspace` from root.
  Working copy is at `0.12.0` with the latest tag `v0.9.0` — 0.10–0.12 are untagged, which is
  worth reconciling before cutting a release.

---

## 7. What the Ouronet side needs — nothing

Verified live, 2026-11-18. Every leg is already reachable and no new Pact is required:

| leg | route | state |
|---|---|---|
| drain | `coin.transfer` → the dispenser's attached STOA address | live |
| wrap | `TS01-C2::LQD\|C_WrapStoa` | wired in Talos (`03_TS01-C2.pact:142`) |
| inject | `TS02-C3::AQP-FVT\|CC_Inject` | live |
| inject paging | `AQP-FVT\|CCp_InjectFixChunk` → `CC_InjectFinalize` | live |
| evict | `AQP-EVCT\|AAp_EvictMultiRewards` | live |
| evict planning | `AQP-EVCT::URHC_BuildEvictSlicePlan` / `URH_EvictInventory` / `URHC_EvictLegCount` | live |

`LQD|C_WrapStoa` gates on `CAP_EnforceAccountOwnership` of the executor, which the DALOS
automaton's keys cover.

**Two amount rules that are not symmetrical, and both are deliberate:**

* **Wrap the EXACT drained amount**, not the account's balance — the dispenser's STOA address also
  carries fee float, and "sweep the balance" would eat it.
* **Inject the FULL WSTOA balance**, not the amount just wrapped — so that if wrap lands and
  inject dies, the next run sweeps the stranded WSTOA too. This is the Stage-Two precedent:
  *"the dispenser balance IS the carried state … self-correcting: if a later part fails, the funds
  sit and you retry."*

**One behaviour that will mislead monitoring:** if the vault has no eligible stakers,
`RPS::XI_DistributeInjectAmount` parks the money in `ZombieRewards` and `AvailableRewards` reads
**zero** after a fully successful inject. Watch `AvailableRewards + ZombieRewards`.

Measured 2026-11-18: `k:1b440c72…` held **262,613.4 STOA**; StoicismVault has **4 stakers**; the
lane's `min-inject-amount` is **1.0 WSTOA** (a sub-1.0 day is REFUSED by `CC_Inject`, so the
planner needs a roll-over branch rather than an exception).
