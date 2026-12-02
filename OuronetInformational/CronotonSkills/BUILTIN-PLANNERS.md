# Built-in planner catalogue

<!-- purpose: every registered khronoton-core built-in, its params, and standalone-vs-composable -- the "mode: planner" steps a chained cronoton can use instead of hand-written pactCode. -->

Source: `node_modules/@ancientpantheon/khronoton-core/dist/builtins/descriptors.js` and
`dist/server/planners/*.js` in the AncientHoldings hub repo, read 2026-11-29. `KNOWN_PLANNERS`
(`lib/codex-cronoton/chain-step-model.ts`) lists the 5 standalone names the Hub's builder UI
offers for a `mode: "planner"` step; the 2 `*-transmit` built-ins are composable-only (no
standalone runtime planner — see below) and aren't in that list, but can still be hand-authored
as a Case-1 bare call per `GAS-STATION-CASES.md` without needing a planner at all.

## Standalone (`mode: "planner"`, `plannerName`, `plannerParams`)

A standalone built-in is a **decision procedure**, not a static expression — it live-probes chain
state and decides what Pact to run, possibly fanning out into more than one leg. None of these
three has a `toFragment` (no static preview of the exact Pact); their own `preview()` gives a
one-line summary instead.

### `ouronet.aqp-inject`

Injects a reward amount into an FVT patron's balance. Tries the cheap `CC_InjectFinalize` path
first, falls back to the heavier inline-repair `CC_Inject` when that fails.

| param | type | required | notes |
|---|---|---|---|
| `fvtId` | string | yes | |
| `patronAccount` | string | yes | |
| `executor` | glyph-account | yes | **MUST be a glyph account** (`Ѻ.…`/`Σ.…`), never `k:` — DPTF balances are keyed by `(token-id, Ouronet glyph account)`, so a `k:` account has no balance row and the inject would always revert. Fixed in 0.16.0 after this exact bug reverted every real inject. |
| `rewardDptfId` | string | yes | |
| `amount` | decimal | yes | |

A refused `CC_InjectFinalize` that fails *specifically for exceeding the gas ceiling* (not any
other reason) throws a distinguishable `InjectRequiresUnstallError` — the signal to insert an
`ouronet.aqp-unstall` step before this one, not to fan this one step out itself (its own fix loop
is already one atomic transaction; the engine submits a step's legs in parallel, which would race
an unconfirmed fix-slice against the finalize).

### `ouronet.aqp-evict`

Evicts all outstanding rewards for an FVT patron. Tries one `CC_FullEvictRewards` transaction
first, fans out to one `CC_EvictSingleReward` leg per plan entry only when the single transaction
can't fit the block's gas ceiling.

| param | type | required |
|---|---|---|
| `fvtId` | string | yes |
| `patronAccount` | string | yes |

### `ouronet.aqp-unstall`

Repairs stale present users for an FVT via `CCp_FvtFixSlice`, fanning out one leg per gas-probed
batch. **Repairs staleness only — never moves funds.** This is the step `OuroMinterStageTwoV2`
runs immediately before every inject leg (see `WORKED-EXAMPLES.md`).

| param | type | required |
|---|---|---|
| `fvtId` | string | yes |
| `patronAccount` | string | yes |
| `rewardDptfId` | string | yes |

**Fixed in khronoton-core 0.26.0**: all three standalone planners previously called core Pact
modules DIRECTLY, which fails the gas station two independent ways (no payable-module whitelist
match at all, and no calling module on a direct exec) — confirmed by a live 13-step dry run where
every `aqp-unstall` leg failed "Failed to buy gas." Every write leg now routes through
`TS02-C3` (Talos) with a `<Module>|<Entrypoint>` literal — i.e., these planners now EMIT Case-1
bare calls themselves, which is why they're safe to use post-0.26.0 even though the original
Ouronet handoff for this project (pre-0.26.0) warned against them for emitting "header-less forms"
— that warning described the OLD behaviour and is now stale; see `WORKED-EXAMPLES.md` for the
full reconciliation. The SAME release also fixed every plan-read in `unstall.ts`/`evict.ts`/
`stoa-wrap.ts`/`stoa-unwrap.ts` inheriting the step's AUTO-gas config and running the full
buy-gas pipeline on a pure read; they now use a new `dirtyReadPlan` helper (unsigned, zero-signer,
never `preflightRead`-eligible).

## Composable (`toFragment`, for splicing into a hand-written Case-3 `let` block)

These four are NOT standalone `mode: "planner"` steps — they're a pure data layer producing a
Pact expression fragment + payload + required capability LINES to splice into a hand-composed
multi-step Case-3 transaction. Every account field is shape-guarded before being spliced into a
capability line or the executed source text itself (`ACCOUNT_SHAPE = /^[kc]:[A-Za-z0-9_-]+$/`,
`NAMESPACE_SHAPE`, literal-decimal checks) — a hardening pass after a review finding caught an
unvalidated field able to break out of its quoted slot and restructure a signed capability line.

### `ouronet.stoa-wrap` (composable)

Splices one `LQD|C_WrapStoa` call. `amount` may be a literal decimal OR an operator-authored Pact
expression (e.g. a prior leg's drained amount) — `allowExpr: true`.

| param | type | notes |
|---|---|---|
| `patronAccount` | account (`k:`/`c:`) | |
| `amount` | decimal, `allowExpr` | literal or expression |
| `amountCeiling` | decimal (literal only) | safe UPPER BOUND for the `coin.TRANSFER` capability — actual transfer may use less, never more |
| `namespace` | string | every real planner derives this from `ctx.runtime.namespace` at run time; this pure module has no runtime context, so it's an explicit param (`"ouronet-ns"`) |

Required cap line: `(coin.TRANSFER "<patron>" "c:ZNfuj3iZI83n7MUSKGuoXoSxFg1cyMxCzB3szUHVvrI" <amountCeiling>)`
— that `c:` address is the fixed, public, non-secret StoaChain **Autonomic LIQUIDPOT** system
account (confirmed against `ouronet-core/src/constants/ouronet.ts:44`), the counterparty every
wrap/unwrap manages against.

### `ouronet.stoa-unwrap` (composable)

Splices one `LQD|C_UnwrapStoa` call, optionally preceded by `coin.C_CreateAccount` when the
target doesn't exist yet.

| param | type | notes |
|---|---|---|
| `patronAccount` | account | |
| `amount` | decimal, `allowExpr` | |
| `amountCeiling` | decimal (literal) | |
| `targetAccount` | account | REPLACES the real planner's live `DALOS.UR_AccountKadena` resolve — no chain read here |
| `needsCreate` | enum `yes`/`no` | REPLACES the real planner's live `coin.get-balance` existence probe |
| `namespace` | string | |

`needsCreate: "yes"` REQUIRES a `k:`-prefixed `targetAccount` (account creation assumes a
single-key account) and prepends `(coin.C_CreateAccount (read-string "target") (read-keyset
"ks"))` with `ks = {keys: [<stripped pubkey>], pred: "keys-all"}`. Required cap line is
**LIQUIDPOT → target**, the REVERSE order from wrap's patron → LIQUIDPOT (confirmed by reading
`stoa-unwrap.ts` directly — don't assume symmetry).

### `ouronet.stoa-transmit` / `ouronet.urstoa-transmit` (composable-only — no standalone planner)

Splices one `coin.C_Transmit`/`coin.C_TransmitAnew` (or the `UR|`-prefixed UrStoa equivalents)
call. `coin.TRANSMIT`/`coin.UR|TRANSMIT` is an **UNMANAGED** capability — there is no ceiling
slack like `TRANSFER`'s. `capAmount` must be the operator's EXACT promised value for what the
spliced `amount` expression will evaluate to; a mismatch at execution time is a hard on-chain
revert, not a soft over-reservation.

| param | type | notes |
|---|---|---|
| `sender` / `receiver` | account | |
| `variant` | enum `transmit`/`transmit-anew` | `transmit-anew` also provisions the receiver's keyset |
| `amount` | decimal, `allowExpr` | |
| `capAmount` | decimal (literal) | EXACT, not a ceiling |
| `receiverPublicKey` | string, optional | required only for `transmit-anew` |

## Choosing standalone vs composable vs hand-written Case 1

- Need ONE bare call into `coin`/`TS*`/`DSP`/`STOAICO` with no decision logic? Hand-write the
  Case-1 call directly (`GAS-STATION-CASES.md`) — no planner needed at all.
- Need the SAME operation but with built-in staleness/gas-ceiling fallback logic the planner
  already encodes (inject/evict/unstall)? Use the standalone planner.
- Need to splice a wrap/unwrap/transmit INTO a larger hand-composed Case-3 `let` alongside other
  forms in one atomic transaction? Use the composable `toFragment` and merge its `requiredCaps`
  into your own signer capability lines.
