# Server resolvers — where "hub-specific data" enters a cronoton

<!-- purpose: the server-resolver mechanism -- a named, Hub-registered hook that fills a cronoton's payload from the Hub's OWN database at fire time, and settles the Hub's ledger after a successful on-chain fire. This is the answer to "integrator unique data points." -->

Source: `lib/codex-cronoton/server-resolvers.ts` + `lib/codex-cronoton/stoicism-mint.ts` in the
AncientHoldings hub repo, read 2026-11-29.

## The problem this solves

A cronoton's `pactCode` is authored ONCE, statically, and stored in the Hub's `codex_cronotons`
table. Most data a step needs (an amount, a target account) comes from either a literal in the
Pact code, a signer's own argument, or a prior step's yield (`CHAINED-STRUCTURE.md`). None of
those can express *"today's list of eligible accounts and how much each gets, computed from the
Hub's own application database"* — that data doesn't exist on-chain and isn't known until fire
time. A **server resolver** is the seam for exactly this: a named hook, registered in the Hub's
own TypeScript, consulted by the cronoton tick AT FIRE TIME, that reads the Hub's database,
computes values, and merges them into the fired transaction's `payload` — then, after a
successful on-chain fire, writes back to the Hub's own ledger so the two stay in sync.

A cronoton opts in by setting `serverResolver: "<name>"` (`ChainCommitBody`/`CodexTxDefinition`'s
`serverResolver` field) to a name registered via `registerServerResolver(name, resolver)`. The
cronoton's OWN `pact_code`/`payload`/`signers`/`gasPayer`/`config` fields are still required and
still stored (they're the single-tx template every row needs structurally), but a resolver-bound
cronoton's payload gets EXTRA keys merged in at fire time that the stored row never carries.

## The two kinds

### `kind: 'single-tx'` — the stoicism-mint model

```ts
export interface SingleTxResolver {
  kind: 'single-tx';
  resolve(dep?: DbDep): StoicismMintResolution;  // { plan, payload }
  settle(plan: MintPlanEntry[], opts?: SettleOpts): void;
}
```

Fills designated payload keys from live server data, merges into ONE `CodexTxDefinition`, fires
ONE transaction, then settles the server ledger. Dispatched through `fireWithServerResolver`:
**resolve → simulate-guard → fire → settle.**

- **resolve** reads the Hub's own tables and returns a `plan` (what will be recorded) plus a
  `payload` (what gets merged into the fired transaction's env-data).
- **An empty plan is not a postpone.** If resolve finds nothing to do, the wrapper still fires
  the (now-empty) transaction — for stoicism-mint, the on-chain contract accepts empty `[] []`
  and publishes a "nothing to mint" record, producing an audit trail for the day rather than
  silently skipping it.
- **Safety guard, not optional**: one `simulate` confirms the resolved transaction actually
  lands at today's volume BEFORE firing. A failed simulate, or gas over `SINGLE_TX_GAS_GUARD`
  (1,600,000), POSTPONES — the fire is skipped this tick, logged, and will be reattempted next
  due tick. Never silently truncates or splits.
- **settle runs only after a successful fire**, and a settlement failure AFTER a successful
  mint NEVER marks the fire failed — the mint already landed on-chain; settlement is logged as
  needing attention and is idempotent/retryable on its own.
- **Idempotency is keyed on the ON-CHAIN TRANSACTION** (`(account, requestKey)`), not the
  calendar day — a lesson from a real incident (2026-06-11) where a per-day-only key collided
  with an unrelated same-day row and silently skipped settling a real mint that landed later.

### `kind: 'multi-tx'` — the pool-payout model

```ts
export interface MultiTxResolver {
  kind: 'multi-tx';
  run(opts: unknown): Promise<unknown>;  // owns its own fire cardinality + guard
}
```

A net-new orchestrator that does N independent fires (one transfer + one request key PER
WORKER, not batched) plus its own reconciliation guard before signing. Dispatched via
`dispatchMultiTxResolver(name, opts)`, NOT through the single-tx merge path — a multi-tx name
routed through `fireWithServerResolver` is refused (postponed) rather than merged. The
orchestrator **never throws**; every chain/settle failure is captured into its own returned
summary, which `adaptMultiTxSummary` turns into one observable `FireResult` (`ok: true` on
completion — completion, not success-of-every-leg; per-leg detail rides in `rawResult`).

## How the fire-time dispatcher routes (`fireByServerResolver`)

1. No `serverResolver` set → ordinary executor `fire`, unchanged pass-through.
2. `serverResolver` registered as `multi-tx` → `dispatchMultiTxResolver`, adapted to a
   `FireResult`. A throw becomes a postponed result, never an aborted tick.
3. `serverResolver` registered as `single-tx` (or unregistered — postponed with "unknown server
   resolver") → `fireWithServerResolver`'s resolve→guard→fire→settle path.

## Worked example: `stoicism-mint`

`lib/codex-cronoton/stoicism-mint.ts`, registered at module-eval time:

```ts
registerServerResolver('stoicism-mint', {
  kind: 'single-tx',
  resolve: resolveStoicismMintPlan,
  settle: settleStoicismMint,
});
```

`resolveStoicismMintPlan` runs one SQL query against the Hub's own `stoicism_accounts` table
(every account with `current_dec >= 1` AND a verified profile/node stamp), floors each eligible
balance to an integer, and returns:

```ts
{
  plan: [{ account, minted }, ...],            // what settle() will apply
  payload: {
    'stoicism-values': [{ decimal: 'N.0' }, ...],  // merged into the fired tx's env-data
    'stoicism-targets': [account, ...],            // index-aligned with stoicism-values
  },
}
```

The cronoton's OWN stored `pactCode` just reads those two payload keys (e.g.
`(A_StoicismMinter (read-list "stoicism-values") (read-list "stoicism-targets"))` shape) — it
has NO knowledge of SQL, eligibility rules, or the Hub's schema. All of that lives entirely in
`resolve`, server-side, in TypeScript. `settle` then moves each minted amount from
`current_dec` → `redeemed_dec` and writes an audit row, keyed for idempotency on
`(account, requestKey)`.

## Building a new server resolver

1. Decide single-tx or multi-tx by shape: one transaction that needs Hub data filled in → single-tx;
   N independent fires with their own cardinality/guard → multi-tx.
2. Write `resolve(dep?)` / `settle(plan, opts?)` (single-tx) or `run(opts)` (multi-tx) in a new
   module under `lib/codex-cronoton/`, following `stoicism-mint.ts`'s shape.
3. Call `registerServerResolver('<name>', {...})` at module-eval time so the registry is
   populated before the worker tick ever consults it.
4. Author the cronoton's own `pactCode` to read ONLY the payload keys your `resolve` promises to
   fill — never hardcode Hub-specific values into the Pact itself; that's what the resolver is
   for.
5. Set `serverResolver: "<name>"` on the cronoton. The Hub's `ChainedBuilder` surfaces a "Server
   resolver" select (since khronoton-core 0.22.0) so this can be edited in the packaged UI rather
   than a legacy editor — the select renders a `⟳ <resolver>` pill on the always-visible title row
   (since 0.23.0) so it's visible without switching tabs.
6. **A resolver and real chain steps are not mutually exclusive by design** — some resolvers
   (pool-payout) really are multi-tx cross-chain flows, not placeholder single transactions.
