# The khronoton-core engine

<!-- purpose: what @ancientpantheon/khronoton-core actually is and does -- schedule math, tick engine, server automaton layer, the six seams, exactly-once firing. -->

Source: `node_modules/@ancientpantheon/khronoton-core/README.md` (v0.27.1) in the AncientHoldings
hub repo (`Z:\StoaChain\_hub\AncientHoldings`), plus the package's own `dist/` for anything the
README only summarises. "Khronoton" is the package; "Cronoton" is what the Hub calls one
scheduled row/transaction built on it — same word, the Hub's is just the older spelling that
predates the package extraction.

## What it is, in one sentence

A **headless, framework-agnostic scheduler**: pure 7-mode schedule math (`computeNextFire`) plus
an injectable tick engine (`tickOnce`) plus an optional `/server` automaton layer that adds
signing, chain submission and a database-backed store — **no database, no job queue, no
framework, no chain SDK bundled**. The host (the Hub) injects all of that through named seams.

## The 7 schedule modes

| Mode | Config fields | Fires |
|---|---|---|
| `daily-at-utc` | `hours: number[]`, `minute: number` | each listed UTC hour, every day |
| `every-n-minutes` | `startDate` (ISO), `intervalMinutes` | every N minutes, anchored to `startDate` |
| `weekly` | `daysOfWeek: number[]` (0-6), `hour`, `minute` | the given UTC time on each listed weekday |
| `monthly` | `daysOfMonth: number[]` (1-31), `hour`, `minute` | the given UTC time on each listed day of month |
| `cron-expression` | `expression` | 5-field UTC cron (in-tree parser — no `@macro`, no seconds field, no `L`/`W`/`#`) |
| `one-time` | `fireAt` (ISO) | exactly once, then terminal |
| `several-times-per-day` | `times: {hour,minute}[]` | each listed UTC time, every day |

`computeNextFire(mode, config, now)` is TOTAL (never throws on a valid triple; a malformed config
throws `InvalidScheduleConfigError`), MONOTONIC (a later `now` never yields an earlier next-fire),
and PURE (`now` is always explicit — no `Date.now()`, no randomness). Every cronoton JSON in this
repo uses `daily-at-utc`; `OuroMinterStageTwoV2` uses `hours: [0, 6, 12, 18]` — four firings a
day, because the DSP-side design (see `WORKED-EXAMPLES.md`) makes three of the four a cheap no-op
and the fourth the real mint, so firing more often costs almost nothing and buys faster recovery
if a firing fails partway.

## The tick engine (root import)

`tickOnce(now, deps)` walks due rows and fires each once, via three injected hooks:

| Hook | Signature | Role |
|---|---|---|
| `loadDue` | `(now) => TickRow[]` | which rows are due |
| `enqueueFire` | `(row) => void` | dispatch the fire |
| `persistNextFire` | `(id, nextDate, firedAt) => void` | durably advance |

**Enqueue strictly before persist**, and persist runs only after enqueue succeeds — a crash
between the two re-fires on the next tick rather than dropping it. Each row is processed in its
own `try` (one bad row is skipped, not the batch). A batch cap (`maxBatch`, default 100) bounds
one tick; overflow rows stay due for next tick, in neither `firedIds` nor `skippedIds`.
**Both hooks must be synchronous** — an `async` hook's returned Promise is neither awaited nor
error-handled, silently voiding the enqueue-before-persist guarantee.

## The `/server` automaton layer

```ts
import {
  installSchema, codexCronotonTickOnce, processDueManualBatchesOnce,
  startKhronotonLoop, executeCodexTransaction,
  registerServerResolver, fireByServerResolver,
} from '@ancientpantheon/khronoton-core/server';
```

### The six seams the Hub injects

| Seam | Role | Hub implementation |
|---|---|---|
| `KeyResolver` | pubkey → signing keypair (`getKeyPairByPublicKey`, `listCodexPubs`) | `lib/codex-cronoton/khronoton-key-resolver.ts` / `codex-key-resolver.ts` — both thin delegates to `createHeadlessKadenaResolver` from `@ancientpantheon/codex/ouronet`, reading the Hub's sealed codex |
| `ChainRuntime` | Pact builder, `createClient(url)`, gas helpers, `networkId`/`namespace`/`gasStationAccount` | `lib/codex-cronoton/khronoton-runtime.ts` — `createStoachainRuntime` against the Hub's co-located chainweb node over loopback, wrapped in a metering Proxy (reports to Pythia, never alters behaviour) |
| `Database` | `exec`, `prepare(...).run/get/all` | the Hub's own `better-sqlite3` handle |
| `onAudit` | one call per fire, `{action, result, targetKind, targetId, detail}` | the Hub's audit log |
| `resolveFireMode` | `(cronotonId) => 'test'\|'live'` | per-row override, `'live'` wins first |
| `Config` | 6 optional knobs (`tickIntervalMs`, `autoGasCeiling` default 2,000,000, `singleTxGasGuard` default 1,600,000, …) | defaults used unless the Hub overrides |

**There is no `gasPriceFloor` or `ttl` knob at the engine level** — the executor prices each fire
fresh from the LIVE network floor at build time (`creationTime`/`gasPrice` from one
`ChainRuntime.gasMeta(floorAnu)` call) plus the cronoton's own `gasPriceBufferAnu`, and uses each
cronoton's own `config.ttl` directly. A cronoton's stored `gasPrice` field is `@deprecated` —
read-only for migrating old rows, never used to price a fire.

### Exactly-once firing

Before firing, the tick issues an atomic conditional `UPDATE` that re-asserts the row is still
due and advances `next_fire_at` **in the same statement**; it only fires if that write actually
claimed the row (`changes === 1`). Two overlapping ticks on the same row → the second claim is a
no-op → no double-submit. No leader election needed.

### Single-tx-first, then chain (since 0.15.0)

A chained cronoton can declare `singleTxFirst`: one atomic Pact transaction that does everything
the whole chain would, tried FIRST. If it fits under the gas ceiling, it fires as one plain
one-shot transaction — cheapest and the only form a dry-run `simulate` can fully validate (see
`CHAINED-STRUCTURE.md` for why the chained fallback shows red in simulate for state-dependent
legs). If the single tx is refused SPECIFICALLY for being too expensive, the engine falls through
to the chained `steps[]` unchanged. Any OTHER simulate failure is a real error, never a silent
fallback. If it fires but genuinely reverts, that's recorded as a failed fire — Pact transactions
are atomic, so there is no partial-chain retry for a single-tx attempt.

### Planner steps and non-blocking chained runs (since 0.13.0/0.14.0)

A chained step can be `mode: "single"` (one composed Pact transaction, the five dials a
single-tx cronoton has: pactCode/config/payload/gasPayer/signers) or `mode: "planner"` (a
registered built-in — see `BUILTIN-PLANNERS.md` — identified by name plus free-form params). The
engine's own driver (`runs-driver.ts`) is non-blocking: `driveRunOnce`/`advanceInFlightRunsOnce`
decide submit/poll/advance/re-plan/fail purely from a run's and its legs' current state, with a
claim-before-submit mechanism closing a concurrency race.

A run can carry a value from one step to a later one via a flat, named **yield pool**: any step
declares `yieldAs: "<name>"`, and a later step's own stored payload/params can reference
`{"$yield": "<name>"}`, resolved transparently before that step executes. A `mode: "planner"`
step can return `{legs, yield}` instead of a bare leg array to produce a yield with **zero
changes** to any planner. See `CHAINED-STRUCTURE.md` for the exact JSON shape.

## What the package deliberately does NOT contain

Persistence, queues, timers, HTTP, or any framework binding — those stay in the Hub. No chain SDK
bundled either; `@stoachain/*` is an optional peer dependency the `/blockchain/stoachain` adapter
imports lazily, so installing the package pulls zero chain SDKs until you actually import a chain
adapter.

## Public observability (since 0.12.0)

Any cronoton can opt into a public, unauthenticated, read-only, TOKEN-gated view of its own
schedule/status/health/fire-history — off by default, flipped per-row by an admin. The sanitizing
projector never includes `pact_code`, `payload_json`, `signers_json`, `gas_payer_json`,
`server_resolver`, `created_by`, `config_json`, raw error text, or the internal row id. Not
relevant to authoring a cronoton, but relevant if asked to make one's status embeddable on a
public page.
