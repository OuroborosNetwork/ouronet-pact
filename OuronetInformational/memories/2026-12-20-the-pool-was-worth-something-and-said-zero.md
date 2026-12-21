# 2026-12-20 — the pool was worth something and the field said zero

**PureV75.** `stoa-value` was `0.0` on every freshly issued SWP pool, because issuance was the
**one pool-creating path of ten that never wrote it**. Found by the live-chain simulator at
transaction **14** of a 14-step chain. Three lessons worth carrying, and only one of them is about
pools.

---

## 1 — "Nine sites do X and the tenth does not" is a shape, not an accident

`SWP|C_Fuel`, all five `Add*Liquidity`, `RemoveLiquidity`, `Firestarter` and the swaps each carry
the identical one-liner:

```pact
(ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))
```

Issuance did not — because **WSTOA worth arrived later than issuance did**, so every site that
maintains the field was written for a pool that already existed. The create path was never given
the line, and the schema recorded the symptom as if it were a specification:

```pact
stoa-value:decimal   ;;[M] STOA amount attributed to this pool; 0.0 at issue
```

**A comment that describes a defect in the indicative mood stops anyone from reading it as one.**
"0.0 at issue" is true, is a bug, and reads like a design decision. Measured: reserves
`[100.0 100.0]` → `URC_PoolValue` **1,819.2174**, stored `stoa-value` **0.0**. The pool was never
worthless; the field was never written.

**Generalisable check:** when a field is maintained from N call sites, ask whether the CREATE path
is one of them. A field added after the creator exists will not be in it, and nothing about the
field's own code looks wrong.

## 2 — The failure was reachable only by chaining transactions against live state

`stoa-value` **is** an LP farm member's ghost weight: `URC_InjectDenominator` makes the sum of
those weights the DENOMINATOR of the farm's reward split, so registration enforces
`(> ghost-weight 0.0)`. That enforce is RIGHT — a zero-weight sole member divides by zero. The
data was wrong.

So a brand-new pool could **never** be offered to a farm. Deterministically, from a message
naming neither the field nor the prerequisite: *"Farm triplet: lp-denominator and ghost weight
required"*.

**No REPL fixture reaches it** (fixtures build farms whose members have already traded, so the
field is populated by the nine maintaining sites). **No single `/local` reaches it** (the pool
must exist first). Every individual transaction in the flow is valid; only the SEQUENCE is not.
This is the concrete case for simulating a chain of transactions against the real database rather
than a built fixture.

## 3 — An assertion in a gate-EXCLUDED file is written, counted, and never run

The pin was first written into `[6.2+3]_DPTF-SWP_Issuance-Only.repl`, which `_gate.py` excludes
(*"ALTERNATIVE to [6.2]+[6.3]"*). It passed in `Z.repl` and would have shipped looking verified.

**The numbers said so and were nearly missed:**

| | |
|---|---|
| distinct assertions **written** | 8,602 → **8,604** |
| assertions **executed** per gate run | 45,161 → **45,161** |

A written-but-not-executed assertion has exactly that signature. Mirrored into `[6.3]_SWP.repl`,
which `ZALL` runs. The gate's own exclusion list already warns of this — *"an excluded file that
breaks is indistinguishable from an excluded file that works"* — and the same sentence applies to
one that merely never runs.

**Rule: after adding an assertion, check that the EXECUTED count moved, not just the written one.**

## 4 — The test whose power came from the defect

Fixing this turned `[6.3]_SWP.repl` `#27M/M13` red — an adversarial proof that a swap refreshes
only the pool it actually swapped. The failing assertion was its **anti-vacuity guard**:

```pact
(expect "poolQ's true value is genuinely nonzero and differs from its cached default
         (guards against a vacuous pass if Q's real value were 0.0)"
    true (!= fresh-Q-after cached-Q-after))
```

Measured after the fix:

```
poolP (swapped)        cached-before 2999.475  cached-after 7498.688  fresh 7498.688
poolQ (never touched)  cached-before 2999.475  cached-after 2999.475  fresh 2999.475
```

**The guard's power was supplied by the bug.** Both pools sat at `0.0` against a true ~2,999.475,
so `fresh != cached` was free — and it bought a real property: a spurious refresh of poolQ would
have written non-zero over `0.0` and been caught. With the field correct, poolQ's recompute equals
its cache and the check is false for a pool behaving perfectly.

Resolved by restating the guard as what it always meant — **poolQ's cached value is genuinely
non-zero**, which would have FAILED before PureV75 and is therefore not a tautology — plus one
that restores discrimination: the two pools were issued identical and equal, and exactly one must
have moved.

**And what is genuinely lost was written into the file rather than papered over:** a bug
refreshing BOTH pools writes 2,999.475 over 2,999.475 and is undetectable at this fixture, because
the two pools hold identical values by construction. That is a property of the FIXTURE. Deleting
the guard would have hidden it; closing the gap needs the two pools issued at different sizes.

**Generalisable:** when a fix turns an old assertion red, ask whether the assertion was measuring
the thing it claims or was riding on the defect. The second is common and looks exactly like the
first.

## 5 — No backfill was owed, and only the chain could say so

The 2026-12-01 ruling is that every schema change owes a repair, and this fix values only pools
issued hereafter — so a pool already at `0.0` would be stranded for ever. Asked the chain:

```
SWP|Pools -> P2..P7, S2..S7   (12 category rows)
  P3 : ['W|SSTOA-…|OURO-…|WSTOA-…']   stoa-value 2,688,538.74
  11 others : ['|']                    <- BAR sentinel, i.e. empty
```

**Exactly one pool exists on mainnet** and swaps have kept its value current. Nothing stranded, no
repair transaction. Note the corollary: the chain is sitting at precisely the bootstrap condition
the fix depends on — the anchor exists and holds WSTOA — so every pool issued after values through
the graph it anchors.

## 6 — `--diff` reports nothing, and that is correct rather than reassuring

`_livemodules.py --diff` does **not** list `TS01-C3`: the round changes two bodies and adds no
function, capability or constant. The documented understatement. The round was scoped from the
MODIFICATION, per the parity model. Checked the tree's other uncommitted `.pact` files before
assuming: `04_RPS.pact` (+214 lines) and `01_UNITY.pact` are **comment-only**; `01_DALOS.pact` is
PureV74, sealed the day before.
