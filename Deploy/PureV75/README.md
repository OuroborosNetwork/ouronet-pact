# PureV75 — the pool that was worth something and said it was worth nothing

**1 transaction, 1 module, 0 interface bumps, no new table, no backfill, no migration, no init.**

> **Nothing in this round must run at a particular moment, and nothing outside it must run at
> all.** There is no `MANUAL` step, no repair and no table creation. Send `01` and the round is
> complete.

| # | file | bytes | exec gas | what it ships |
|---|---|---:|---:|---|
| 01 | `01_deploy.pact` | 44,242 | 84,932 | `TS01-C3` — `SWP\|C_IssueStable` and `SWP\|C_IssueWeighted` now write `stoa-value` at issuance |

Comfortably inside the 2,000,000 limit on exec **and** size: at 44 KB the seventh-power size
charge is ~100 gas, which is the regime where small transactions are nearly free.

`TalosStageOne_ClientThreeV6` is **already live and unchanged**, so this ships MODULE-ONLY — the
generator stripped the interface and commented out both `create-table` forms, because the tables
exist and `create-table` would abort the whole transaction.

---

## 1 — What was wrong

Ten code paths can change a pool. **Nine of them maintain `stoa-value`; the tenth creates the
pool.**

`SWP|C_Fuel`, all five `Add*Liquidity`, `RemoveLiquidity`, `Firestarter` and the swaps each carry
the identical one-liner:

```pact
(ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
```

Issuance never did. Not as a judgement call — WSTOA worth arrived **later than issuance did**, so
every site that maintains the field was written for a pool that already existed, and the create
path was never given the line. The schema records the consequence without flagging it as a
defect:

```pact
stoa-value:decimal   ;;[M] STOA amount attributed to this pool; 0.0 at issue
```

**The pool was never worthless. The field was just never written.** Measured on mainnet against a
freshly issued OURO/WSTOA pair:

| | |
|---|---|
| reserves | `[100.0, 100.0]` |
| `URC_PoolValue` | **1,819.217382956400000000000000** |
| stored `stoa-value` | **0.0** |

## 2 — Why a dormant field mattered

It is not cosmetic, and it is not a reporting figure. `stoa-value` **is** an LP farm member's
ghost weight:

```pact
(defun URC_InjectDenominator:decimal (fvt-id:string)
    (if (= (UR_FVT|FvtClass fvt-id) 0)
        (UR_FVT|TotalGhostTvlWeight fvt-id)     ; <- sum of members' stoa-values
        (UR_FVT|TotalDebScore fvt-id)))
```

`RPS::URC_ResolveScoreEntityGhostWeight` reads the field, and the sum of those weights is the
**denominator of the farm's reward split**. So registration enforces:

```pact
(enforce (fold (and) true [(= silver-lp-denom common-denom) (> ghost-weight 0.0)])
    "Farm triplet: lp-denominator and ghost weight required")
```

That enforce is **right** — a zero-weight member would earn nothing and, as the only member,
divide by zero. The data was wrong. Consequence: **a freshly issued pool could never be offered
to a farm.** Not intermittently; deterministically, from a message that names neither the field
nor the fact that something else had to happen to the pool first.

**It took a chained simulation against live state to find it.** The failure is transaction **14**
of a 14-step pool-issuance flow in which every individual transaction is valid and only the
*sequence* is not. No REPL fixture reaches it (fixtures build farms whose members have already
traded) and no single `/local` reaches it (the pool must exist first). It was found by the
live-chain simulator, at step 14, after the thirteen before it succeeded.

## 3 — The fix

Two sites, because `SWP|C_IssueStandard` is a thin alias whose entire body is
`(SWP|C_IssueStable patron executor pool-tokens fee-lp -1.0 p)`:

```pact
(let ((swpair:string (at 0 (at "output" ico))))
    (ref-SWP::XE_UpdateStoaValue swpair
        (at 0 (ref-SWPI::URC_PoolValue swpair))))
```

Byte-identical in shape to the nine existing call sites. No new mechanism, no new reader.

**Placed LAST, after `XB_DynamicFuelSTOA`, deliberately.** That call can move STOA through pools,
so a value written before it would be a figure the same transaction then invalidated. The other
nine sites have no such neighbour; here the rule that matters is that the stored value is the one
true at the **end** of the transaction.

## 4 — Why this is safe on the create path, which is the whole question

Writing value at issuance implies an ordering — the first pool must contain WSTOA for anything to
be valued against. That is the owner's own objection, and it is already encoded.

**`URC_PoolValue` was written to value a pool that has never traded.** It branches on
`URC_LpCapacity = 0.0` and values from `UR_PoolGenesisSupplies` / `UR_GenesisWeigths` instead.

**`URC_WorthWSTOA` resolves in anchor order**, and cannot abort:

1. the id **is WSTOA** → returns `amount` directly — the anchor, needing nothing to exist
2. the id is SSTOA → via the index
3. the id is OURO → **guarded** on `(!= (UR_PrimordialPool) BAR)`
4. anything else → graph search to WSTOA, whose empty result is `0.0`, not an error:
   `(if (= (length ovs) 0) 0.0 (at 0 (take -1 ovs)))`

So a pool with no route to WSTOA writes `0.0` and behaves exactly as it does today. **No pool
becomes un-issuable**, and the deploy ordering is unchanged.

Verified by building the chain **from genesis** (`Z.repl` issues ~15 pools across all three
paths): `EXIT=0`, 0 failures.

## 5 — No backfill is owed, and that is measured

The 2026-12-01 ruling is that every schema change owes a repair, and this fix values only pools
issued **from now on** — so a pool already sitting at `0.0` would be stranded for ever. That is
the right question to ask, so it was asked of the chain:

```
SWP|Pools -> P2..P7, S2..S7   (12 category rows)
  P3 : ['W|SSTOA-8Nh-JO8JO4F5|OURO-8Nh-JO8JO4F5|WSTOA-8Nh-JO8JO4F5']
  all 11 others : ['|']        <- the BAR sentinel, i.e. empty
```

**The live chain holds exactly one pool**, the primordial, and its `stoa-value` is
**2,688,538.743757184645368452660143**, because swaps and liquidity have maintained it since.
Nothing is stranded, so there is no repair transaction.

Note what that also means: the chain is sitting at **precisely the bootstrap condition** in §4 —
the anchor exists and contains WSTOA — so every pool issued after this round values through the
graph it anchors.

## 6 — No bump, no cascade, no closure

- **No interface bump.** Both callees are already declared: `XE_UpdateStoaValue` on `SwapperV5`,
  `URC_PoolValue` on `SwapperIssueV5`. No signature changed, so `TalosStageOne_ClientThreeV6` is
  neither re-sent nor superseded — and a deployed interface can never be re-sent anyway.
- **No dot-pin closure.** `_dotpin.py --upgrade TS01-C3` → *"no module dot-calls it."*
  `--cover 2026-12-v75-issuance-stoa-value` → *"clean — the round contains its own closure."*
  The change itself adds only `ref-SWP::` / `ref-SWPI::` modref calls, so no new dot edge.
- **No init, no schema, no table work.** No function, capability or constant added or removed.

### A note for the next round-builder

**`_livemodules.py --diff` does not list `TS01-C3`, and that is correct rather than reassuring.**
`--diff` compares *shapes*, and this round adds no function, capability or constant — it changes
two bodies. The round was therefore scoped from the **modification**, as the parity model
requires, and not from the diff. If you are checking this round against `--diff` and finding
nothing, that is the documented understatement, not an empty round.

## 7 — How it is pinned, and why the pin is in two files

`<<SWP-ISSUE-STOAVALUE>>` asserts **two** things about the pool issued at `SWP|TX 04`:

1. the stored value is **non-zero**
2. it **equals** what `URC_PoolValue` derives right now

The second exists because `(> 0.0)` alone would pass on a stale or wrong number.

**Negative-tested.** Removing the fix and re-running turns both red:

```
FAILURE: stored stoa-value is NON-ZERO at issuance    expected: true, received: false
FAILURE: stored stoa-value EQUALS URC_PoolValue
         expected: 10666.892608973853458290058666, received: 0.0
```

The restore ran in the same command and the site count was re-counted afterwards, so the tree
could not be left patched.

**The assertion lives in BOTH `[6.3]_SWP.repl` and `[6.2+3]_DPTF-SWP_Issuance-Only.repl`, and
that duplication is deliberate.** It was written in `[6.2+3]` first — which is **excluded from
the gate** (*"ALTERNATIVE to [6.2]+[6.3]"*). An assertion living only there is written, counted,
and never executed by the gate. The counts said so and were nearly missed: distinct assertions
written went **8,602 → 8,604** while the **executed** count stayed at **45,161**. That is exactly
what a gate-invisible assertion looks like, and it is the same hazard the gate's own exclusion
list warns about — *"an excluded file that breaks is indistinguishable from an excluded file that
works."*
