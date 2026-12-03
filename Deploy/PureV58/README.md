# PureV58 — the delegation guard

**5 transactions, 10 modules. No interface bump, no table, no backfill, no manual step.**

## What was wrong

`RPS::URC_ProjectedIndexAdvance` handed `UR_FVT-SEL|Swpair` straight to
`URC_MemberLevel2Weight`. **A delegation member has no swpair** — the reader answers the `|`
sentinel — so the call read `SWP|Pairs` under key `|`, which does not exist, and **aborted the
whole read** rather than skipping a row:

```
No value found in table ouronet-ns.SWP_SWP|Pairs for key: |
```

**What it reached.** `URC_LiveClaimable` calls it on every farm leg, so this was never confined
to one display: `AQP-EVCT::URHC_BuildEvictPlans` is built on `URC_LiveClaimable`, and so is every
claimable figure the UI reads. `CustodiansVault-ps_bB-76OYCJ` is a class-0 farm whose **five
members are all delegations**, so for that vault nothing worked at all. Confirmed against
mainnet before the fix:

```
(ouronet-ns.AQP-EVCT.URHC_BuildEvictPlans "CustodiansVault-ps_bB-76OYCJ")
  → No value found in table ouronet-ns.SWP_SWP|Pairs for key: |
```

## The fix — a substitution, not a new branch

`URC_MemberFarmWeight` **already is** that branch. It was factored out on 2026-12-03 so every
caller would decide identically, and its own `@doc` predicts this exact abort. Two callers were
moved to it; this third kept an inline copy.

```pact
;; before
(w-i:decimal (URC_MemberLevel2Weight fvt-id score-entity-type score-entity-id
                                     (UR_FVT-SEL|Swpair fvt-id score-entity-id)))
;; after
(w-i:decimal (URC_MemberFarmWeight fvt-id score-entity-type score-entity-id))
```

## It was a partition bug before it was a crash

The `S` this divides by is `URC_FarmInjectDenominatorFresh` — **a fold over
`URC_MemberFarmWeight`**. A numerator built from a different expression than the denominator's
own terms stops the member slices summing to the injected amount. On a farm with no delegation
member the two forms agree and nothing shows; mix one in, or change either branch, and they
diverge **silently in the ratio while both halves look right**. Same shape as DEFECT-LEDGER 8.60,
same remedy: one expression, reached by every caller.

## How it was found, and what now finds it

The **`VaultRewardsEvictor` cronoton**, whose 13th step is that vault — not a test. No REPL suite
builds a delegation farm member, because that needs a full DSA agency (issue, admit, link, stake).

`REPL/tools/_delegationguard.py` is the answer and is **gate-fatal**: it refuses any
`URC_MemberLevel2Weight` call taking `UR_FVT-SEL|Swpair` inline, anywhere in RPS, so the *next*
such site fails the gate instead of a vault. Mutation-checked by restoring the shipped
expression — it names the line and the enclosing function.

## Also carried

`AQP-DOM::URC_ScoreEntityUserBaseWeight`'s `@doc` still called itself *"the dominance numerator"*
and stated the 2026-11-30 *"boosts buy yield, not dominance"* ruling as general. PureV56 reversed
it for **vaults** (pre-DEB boosted, base + boost); it is the **farm** half only. Queued in
`SPEC-vesta-elite-capacity.md` §9 rather than shipped alone — a comment is not worth a round's
churn on its own, and this round redeploys AQP-DOM anyway.

## The round

| tx | bytes |
|---|---|
| 01 | 63,929 |
| 02 | 330,948 |
| 03 | 328,529 |
| 04 | 207,654 |
| 05 | 146,287 |

Ten modules; **eight are present only for the DOT-PIN CLOSURE** (`_dotpin.py --closure
RPS,AQP-DOM`, verbatim). A dot call resolves at the **caller's** deploy time, so a caller pinned
to RPS's superseded hash aborts the moment the callee touches its own tables — and reports
success until then.

Gate green: 42,318 assertions.

## After it lands

```bash
python3 REPL/tools/_liveinterfaces.py --seal PureV58   # will confirm ZERO interfaces — correct here
python3 REPL/tools/_registrylive.py --record
```

Then **drop `2026-12-v58-delegation-guard` from `PENDING` in `REPL/tools/_cutround.py`.**

No registry republish is needed — no entrypoint signature changed. Re-run the cronoton's dry run:
step 13 should stop aborting. **Steps 1–8 will still fail** on the planner's own shape mismatch,
which is a `@ancientpantheon/khronoton-core` fix and not this round's.
