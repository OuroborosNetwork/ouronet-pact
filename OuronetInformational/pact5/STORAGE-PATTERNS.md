# Pact storage architecture — the LONG and the SHORT of a set

**OWNER RULING, 2026-12-21. This is canon, and the names are the owner's.**

When you need *"the set of X for key K"* and must later read that set back, Pact gives you exactly
**two** ways to store it, with opposite cost profiles:

> **LONG** — one row per element, keyed `(K, element)`. Scales to any size. Reading the set back
> needs a **`select` / `keys` scan**.
>
> **SHORT** — one row per key K, holding the set as a **list column**. Reading the set back is a
> single **point read**. Writing it rewrites the whole list.

*"`long` stores per table key, for scale, the cost that it needs select, which is very bad for small
data sets, but helpful for big data sets. `short` stores per point key, but a list, scales badly, but
if the data set is small, it is very effective."* — owner, 2026-12-21.

Choosing wrong puts an unbounded scan on a hot path, or an unbounded list on a hot row. **Both
failure modes have already happened in this project**, and both are recorded below.

---

## The economics, MEASURED — not estimated

Every figure here was read from `node1.stoachain.com` on 2026-12-21, and the scan figure is
independently corroborated by `REPL/tools/_heavy.py`, which derived the same constant separately.

### A scan costs ~40,000 gas FLAT

```
(length (keys ouronet-ns.RPS.FVT|T|RPS|Global))    30 rows   →  40,002 gas
(keys   ouronet-ns.SWPT.SWPT|PathCache)             3 rows   →  40,001 gas
(read   …FVT|T|RPS|Global "<a key that does not exist>")     →  40,028 gas
```

**A scan for a key that does not exist costs the same as one that does.** `keys`, `select` and
`fold-db` all charge the same ~40,000 base; the per-row term is roughly **12 gas per thousand rows**
(`_heavy.py`: 40,001 at 50 rows, 40,000 at 500). The data is not what you are paying for. **You are
paying to open the table at all.**

The consequence people get backwards: **a LONG set does not get more expensive as it grows** in any
way that matters. It is expensive from its very first row.

### A point read costs ~7 gas plus ~0.15 gas per byte of row

```
SWPT|PathCache row       147 bytes  →   23 gas
FVT|T|RPS|Global row     492 bytes  →   66 gas     (the full 20-field row)
DALOS|Properties row   1,072 bytes  →  159 gas
```

Fitted slope between those points: **0.125 – 0.160 gas/byte**, base under ten.

### Therefore the crossover is further out than instinct says

| shape of the read | crossover |
|---|---|
| **one key** — "the set for K" | SHORT wins until roughly **10,000 elements** (`40,000 / 0.16 ≈ 250,000 bytes`) |
| **N keys in one transaction** — "the sets for K₁…Kₙ" | one scan covers all N at 40,000 flat; N point reads cost N × (7 + bytes). SHORT wins until roughly **200 keys** |

A 49-element list of 22-character ids is ~1,300 bytes ≈ **200 gas**, against 40,002 for the scan.
**Two hundred times cheaper.** Forty-nine is not "small enough to get away with"; it is three orders
of magnitude below the crossover.

---

## The axis that actually decides it is WRITE FREQUENCY, not size

Size is the obvious axis and it is the less important one. A row write re-serialises the **whole**
row, so a SHORT list is rewritten in full on every mutation.

**Ouronet has already been killed by this once.** NFT nonces were held per account as a SHORT list.
At ~15,000 elements — right at the measured crossover — *"it became that at a point i couldnt even
mint one single nonce"* (owner). The read cost was never the problem. **Every mint rewrote all
fifteen thousand elements**, so the cost compounded against the very operation causing the growth.
The fix was LONG: one row per nonce, which is the shape `DPNF|T|AccountSupplies` has today.

So the rule is not "is the set small" but:

> **SHORT is for sets that are read often and written rarely.**
> **LONG is for sets that are written often, or that have no ceiling.**

A set written on the hot path belongs in LONG **no matter how small it is today**, because SHORT
makes the hot path pay for the whole history. A set read on the hot path and appended to by an
admin belongs in SHORT **even at a few hundred elements**, because LONG makes every read pay 40,000.

---

## The DUAL doctrine — when a dataset is stored BOTH ways

*"some data may use long only, some may be short only, some may be both to cover both situations.
The thing is when one becomes cheaper the other one is not in use — that is the cost of having both,
but it brings flexibility. Even if at one point in time only one is needed."* — owner, 2026-12-21.

When a set's realistic size **spans the crossover** — small for most tenants, potentially huge for
one — store it **both ways** and expose **two entrypoints**:

| variant | prefix | reads via | best when |
|---|---|---|---|
| **LONG** | **`CC_` / `AA_` / `CCp_` / `AAp_`** | `select` over the per-element table | the set is large |
| **SHORT** | **`C_` / `A_` / `Cp_` / `Ap_`** | point read of the list row | the set is small |

**The prefixes are not new and must not be invented for this.** The doubled prefix already means
*"this execution tree reaches a heavy read"* (`StoicSyntax-Prefixes.md` §, transitive rule). A LONG
variant reaches a scan, so it **is** heavy, so it **is** `CC_`. A SHORT variant reaches only point
reads, so it **is** `C_`. The doctrine does not extend the prefix system — it is the prefix system
telling the truth about two implementations of one operation.

**The client picks.** The UI simulates both and submits the cheaper. In practice it will choose the
SHORT variant essentially always; the LONG twin exists so that a tenant who crosses the threshold is
not stranded. *"99.999 percent the ui will choose the `C_` variant, and we have the `CC_` variant
just in case."*

### The four obligations that come with a DUAL pair

A second implementation of the same operation is a drift surface. It is only safe with all four:

1. **Both tables are maintained by the SAME `W_` functions.** Index maintenance goes **inside** the
   write layer, never at the call sites — then no caller can forget, including an `XE_` entrypoint
   an outside module calls. *(This is `StoicSyntax.md` §10.2's own prescription: "maintain it with
   `W_*` on each write".)*

   **MEASURED 2026-12-21, and the shape had to change.** A `W_` writer in this tree is
   **single-table by universal convention** (zero exceptions across the whole repository) and
   **zero** `W_` writers contain an `enforce`. So the index write cannot go inside the existing
   `W_`; it goes in a NEW single-table `W_` called from the `XI_` tier — which is the tier that
   already keeps per-FVT aggregates at write time (`WU_Fvt|EnabledRewardCount` sits one line
   away). The *principle* is right; the *location* is the `XI_`, not the existing writer.

   **1b. AND THE MAINTENANCE MUST BE UNCONDITIONAL — this is the one that bit.** In
   `XI_ToggleScoreEntityLink` the index write was nested inside the branch that updates the
   COUNTERS, which is skipped when the member has no earning users. A member toggled in that
   state — the normal case for one just enabled — moved the counters and not the index, and the
   two disagreed for the rest of the transaction. It surfaced as **money**, not as an abort:
   `[6.2.18]_AQP-EVICT` paid 28.5 where its siblings paid 28.8.

   **The end-of-suite equivalence oracle stayed GREEN the whole time**, because a later toggle
   with earning users repaired the row. *A denormalised index must be maintained on every state
   change, not on every state change that also happens to move a counter* — and obligation 2's
   oracle cannot see the difference, because it only looks at the end.
2. **An equivalence oracle in the gate.** A REPL assertion that for every key, the SHORT list equals
   the LONG `select`, **compared as a set** — LONG returns table order, SHORT returns insertion
   order, and nothing may depend on that difference.
3. **A ceiling enforced — but NOT in the `W_` layer.** If SHORT exists, something must refuse the
   element that would take the list past its designed bound. The nonce incident is what an
   unenforced bound costs; a number in a comment is not a bound.

   **CORRECTED 2026-12-21: it cannot live in `W_`, because no `W_` writer in this tree enforces
   anything.** Putting it there would be the first exception in the repository. It belongs in the
   `UEV_` the client path already runs — `UEV_AddRewardLinkContext` for the AQP lanes — tested
   against the counter the `XI_` tier already maintains, so the check costs no new read.

   **STATE THE SCOPE OF THE BOUND HONESTLY.** A ceiling in a `UEV_` binds the door users come
   through, not every door that exists: `XE_RpsGlobal` writes a lane row without passing through
   it. That is safe only while its callers are enumerable (three REPL fixtures), and it is an
   `XE_`, so that can change. Write the edge down rather than implying the bound is total.

   **AND SAY WHAT THE CEILING COUNTS.** Pact cannot delete a row, so a revoked element keeps its
   row forever with its flag false. `CT_MAX_REWARD_LANES = 49` bounds the **ENABLED SET**, not the
   rows — a farm may accumulate more than 49 rows over its life and stay legal.
4. **The SHORT variant's tree must be heavy-free TRANSITIVELY.** See the trap below — this is the
   expensive obligation and it is routinely underestimated.

### The trap: a `C_` twin is a claim about the WHOLE call graph

`CC_`/`AA_` heaviness is **static reachability**, not runtime behaviour — *"in any callee, at any
depth … not a textual test"*. So a SHORT twin cannot be produced by swapping one reader: **every**
heavy reader its tree can reach must become reachable only through short readers, or the twin is
still honestly `CC_` and the rename is a lie.

Measured on the AQP stake path, 2026-12-21: each of
`CC_ReassignOrtoStakeBeneficiary`, `CC_ReassignTrueFungibleStakeBeneficiary`,
`CC_ReassignCollectableStakeBeneficiary` and the three `CC_*StakeFlow` entrypoints statically
reaches **14 distinct heavy readers**, of which the lane readers are two. Executed cost tells a much
smaller story (~2 scans of a 296,834-gas reassign — the rest are branches a given call does not
take), but **the prefix answers the static question**, so a `C_` twin of those six is a fourteen-
reader programme, not a two-reader one. Price the twin before promising it.

**RE-MEASURED 2026-12-21, AND THE FOURTEEN WERE MOSTLY AN ARTEFACT — MEASURE THE WAY `_heavy.py`
DOES.** The script that produced "14" stripped `@doc` strings but **not `;;` comments**, and RPS is
full of comments naming heavy readers. Blanking comments and string literals the way `_heavy.py`
does gives **8**, and the 8 then decompose:

| | |
|---|---|
| not scans at all | **5** — the four `AQP-DOM` readers (bounded point-read loops wearing `URH_`) plus `URHC_BelowShareOfPayout`, which only delegates |
| removed by the lane index | **3** |
| the last real scan on the path | **1** — `URH_FvtEnabledScoreEntityIdsForFvt`, which got the second index |

**`XI_*StakePhases` then reaches ZERO heavy readers**, and `_heavy.py --check` reports
`single-reaches-heavy 0` for all three new `C_` twins. So the obligation is real and the *estimate*
was not: **do not scope this from a hand-rolled grep.** Use the gate's own tool, and read the
callees before believing a count — `URH_` is applied to things that do not scan.

### Before pricing the twin, COUNT THE DISTINCT READERS — they are usually one

**MEASURED 2026-12-21 across the whole AQP stake family — eleven entrypoints, four stakes, four
unstakes, three reassigns — EVERY ONE reaches exactly ONE heavy reader, and it is the SAME one.**

```
TS02-C3.AQP-POOL|CC_StakeTrueFungible                 1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeTrueFungible               1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_StakeOrtoFungible                 1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeOrtoFungible               1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_StakeSemiFungibleCollectable      1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeSemiFungibleCollectable    1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_StakeNonFungibleCollectable       1   URHC_BuildStakeSettleBundle
TS02-C3.AQP-POOL|CC_UnstakeNonFungibleCollectable     1   URHC_BuildStakeSettleBundle
```

So the whole family became single-prefixed by lifting **one call** to the caller. That is the
general shape and it is worth expecting: a family of entrypoints that share a recipe shares its
scans too, so the cost of de-heavying the family is the cost of de-heavying the recipe — **not**
the cost per entrypoint. Count the DISTINCT readers before quoting a programme size; the first
estimate for the reassigns was fourteen and the measured answer was one.

**THE CORRECT WAY TO COUNT, because getting it wrong is what produced the fourteen.** Blank `;;`
comments AND string literals before matching, exactly as `_heavy.py` does — a module that
documents its readers in prose will otherwise report every mentioned name as an edge. Then walk
the static graph transitively; do not grep a single body.

### And the twin does NOT duplicate the operation

The cheapest way to satisfy obligation 4 is to make the LONG/SHORT choice the **only** thing that
differs, and to lift it to the CALLER. In the AQP split, both variants call the same three
`XE_Reassign*WithBundles` doors on `AQP-FVT`, which take the already-built bundles as parameters.
One authorisation path, one copy of the money code, and the `C_` twin's own body is just the SHORT
builder plus the call.

**A second copy of the operation is the thing to avoid; a second copy of the BUNDLE BUILDER is
fine.** If the twin re-implements the write path, obligations 1–3 have to hold across two code
paths forever.

---

## Two hard riders on SHORT (unchanged, and still true)

1. **Give a SHORT list its own table.** Never co-locate a growing list on a row read for *other*
   reasons — every unrelated read of that row would then deserialize the list. *(Example:
   `SCR|T|NF|TraitKeys` was split out of `SCR|NF|DefRevision` so the hot revision-nonce reads stay
   lean.)*

2. **A scan belongs off the execution path unless it is the declared LONG variant.**
   `StoicSyntax.md` §10.2 bans `URH_*` / `URHC_*` / `URD_*` from caps, `C_*`, `X*` and anything
   gas-metered. The DUAL doctrine does not repeal that: it names the **one** exception — a scan may
   sit on the execution path when it *is* the LONG half of a declared pair, carried by a correctly
   doubled prefix, with a SHORT twin available. A scan on a single-prefixed `C_` remains a defect,
   and `_heavy.py --check` is the gate that says so.

---

## Worked example 1 — the NF trait keys (#FP0): LONG used where SHORT was right

Scoring a staked NFT by its traits needs *"which trait-keys have definitions for this
(score, dpnf)?"*. Pact cannot enumerate a nonce's metadata-object keys, so the code answered it with
a **`select` over the whole trait-def table on every stake** — LONG on a hot path, for a set that is
a collection's trait schema (≈7) and is written at definition-issuance only. Textbook SHORT.

Fixed with a dedicated `SCR|T|NF|TraitKeys` row keyed `score-id|dpnf-id`, distinct-appended
off-path. At stake, one point read yields the keys, then bounded point reads score them.

**Contrast — where LONG is correct in the same module:** vacate / sweep / collect scan the *staker*
set, which is genuinely unbounded, and they do it **paginated** through Hydra recipes. Those keep
the scan; that is LONG used correctly.

## Worked example 2 — the FVT reward lanes: the same error, still live

`FVT|T|RPS|Global` is keyed `(fvt-id, dptf-id)` — one row per reward lane. Reading *"which lanes
does this FVT pay?"* is therefore a `select`, in `URH_FVT-RG|EnabledRewardRows` (**12 call sites**)
and `URH_FVT|SettleFvtRewardBundle` (the stake / unstake / reassign path).

Measured 2026-12-21: the table holds **30 rows**, the scan costs **40,002 gas**, and a reassign pays
it **twice** — **80,062 of 296,834 gas, 27%**, to answer a question about four lanes.

A farm's lane set is small (≈4 today, a plausible ceiling in the tens) and is written only when a
reward token is registered or toggled. **Read constantly, written almost never — SHORT, by the rule
above.** The membership-changing surface is exactly two `W_` functions, `WI_RpsGlobal` and
`WU_RpsGlobal|RewardEnabled`, so obligation (1) is satisfiable in one module.

This is the first application of the DUAL doctrine: the LONG variants already exist and are already
correctly named `CC_`; the work is to add the SHORT table, maintain it in the `W_` layer, and add the
`C_` twins — subject to the transitive-heaviness trap above.


---

## Worked example 3 — the AQP split as it SHIPPED (PureV76, 2026-12-21)

Both indexes landed, and **they are not the same kind of thing** — which is the distinction that
decided the whole deploy round's ordering.

| | backs | status of the LONG reader |
|---|---|---|
| `FVT\|T\|RPS\|Lanes` | an **opt-in** twin — nothing reads it unless a caller picks SHORT | kept, and it is the oracle |
| `FVT\|T\|ScoreEntities` | a **straight replacement** — the module's own internal consumers read it | kept as the public reader and the oracle |

The second one has **no crossover at all** (the index wins until roughly ten thousand entities on
one farm), so it was converted outright per the "some data may use SHORT only" clause.

### The deploy consequence: an empty index does not degrade, it LIES

Every SHORT reader is `with-default-read` returning `[]`, and `[]` is indistinguishable from *"this
farm employs nobody"*. `URC_InjectDenominatorFresh` over `[]` folds to `0.0` and the inject divides
by a zero denominator — the money goes to escrow and nobody earns. That is the 2026-11-25
`dsa-capture-units` failure exactly.

**So the `create-table` and the backfill go in ONE transaction.** Tested before it was written that
way, and the result is not obvious:

```pact
(begin-tx)
(module M GOV ... (deftable T:{S}) (deftable T2:{S2}) ...)   ;; upgrade
;; (create-table T)                                          ;; suppressed, exists
(create-table T2)
(acquire-module-admin M)
(map (lambda (k:string) (write M.T2 k {...})) (keys M.T))     ;; backfill
(commit-tx)                                                  ;; Load successful
```

A module upgrade, a `create-table` and a direct admin `write` all succeed in a single transaction,
so **there is never a block in which the table exists and is empty.** A separate backfill
transaction leaves exactly that window.

Two riders, both demonstrated rather than assumed:

- **`acquire-module-admin` is REQUIRED** before a top-level `create-table` on another module's
  table **in a later transaction** (`Module admin necessary for operation but has not been
  acquired`). It is **not** required when the `create-table` rides in the module's own transaction,
  which is why generated deploy files never carry it.
- **The bundler suppresses `create-table` per MODULE, not per TABLE.** A live module gaining a new
  table ships it commented out; a NEW module absent from `NEW_MODULES` ships *all* of its tables
  commented out. Both fail at the first WRITE, not at deploy. `_tableevidence.py` is fatal in the
  gate and catches the first; `NEW_MODULES` is how you fix the second.

### Test the BACKFILL, not just the readers

A SHORT index has **two** producers: the maintenance path, and the one-shot backfill. The backfill
is a top-level transaction, so `_conformance.py` cannot see it, `_heavy.py` cannot see it, and no
suite loads it — while being the only thing that will ever populate the rows already on chain.

`modules/AQP.repl` `<<AQP-BF-001..006>>` runs the deploy transaction's grouping expressions
**character for character** against the same fixture tree and compares the rows it WOULD write to
the LONG readers. It needs no table that does not yet exist and leaves no state behind.

### Make the oracle fail before trusting it

The first version of the equivalence oracle **passed against a deliberately broken SHORT reader**,
because every organic fixture FVT holds exactly one lane and the sabotage was guarded on
`length > 1`. Three things fixed that, and all three are worth copying:

1. a **count equality over the whole tree** beside the per-key set equality — per-key equality
   cannot see a dropped element when every key holds one;
2. a **synthetic multi-element fixture written in REVERSED order**, which is what makes "compare as
   sets" a tested property instead of a comment;
3. a **revoked** element and a **disabled** one, so the `enabled` filters are exercised against a
   population where they can actually drop something. Without them, a backfill that omitted the
   filter entirely passed every other assertion.

---

# THE THREE EXECUTION SHAPES — owner ruling, 2026-12-21

> *"`select` and `keys` were never meant to be used transactionally."*

Everything above is about where data LIVES. This is about where the heavy read HAPPENS, and it is
the more important half. **A client function has three possible shapes, and only the first two are
acceptable by default.**

| | shape | the heavy read | usable from Execute Code alone? |
|---|---|---|---|
| **1** | **direct-short** | **does not happen** — an auxiliary table makes the answer a point read | **yes** |
| **2** | **auxiliary-short** | happens OFF CHAIN, as a `/local` dirty read; its result is fed in as arguments | **no** — needs the read first |
| **3** | **long** | happens INSIDE the transaction | yes, and that is its ONLY justification |

**Fan-out is orthogonal to all three.** Any of the shapes may fan into N transactions, and a
fanned call should still be short — **constructing a fan already requires an off-chain read**, so
the data needed to make the legs cheap has by definition already been fetched.

## Why `long` exists at all, and why that is its whole case

A `CC_`/`AA_` is justified by exactly one property: **it runs as ONE DIRECT TRANSACTION.** It can
be pasted into Execute Code and sent, with nothing fetched first. The auxiliary-short combination
— dirty read, then a `C_` fed with the result — cannot, because the first half is not a
transaction.

That is the entire argument for the long form. It is a *convenience of invocation*, not a
capability: **there is no question a long function can answer that the short pair cannot.**
So the long form is kept where the one-transaction property is worth paying ~40,000 gas per scan
for, and nowhere else.

## The target, in order of preference

1. **direct-short** — add the auxiliary table, maintain it in the `W_`/`XI_` layer, backfill it in
   the deploy round. Costs storage and a ceiling; buys a function that needs no help.
2. **auxiliary-short** — lift the heavy read to a parameter and let the caller supply it from a
   `/local`. **Costs nothing but a signature**, and needs no table, no ceiling and no backfill.
3. **long** — only where (1) and (2) are both genuinely unavailable, which in practice means
   never, because any heavy read can be hoisted to a parameter.

**AND BOTH MAY COEXIST.** Keeping the `CC_` beside its `C_` costs one function and preserves the
Execute-Code path; the DUAL doctrine above already describes how to keep the pair honest. What is
NOT acceptable is a client surface where the long form is the ONLY form.

## The precedent

**The smart-swap is auxiliary-short** and has been since it was built: the path search runs off
chain, and the execution is fed the route. Nobody would consider putting a path search inside the
swap transaction — and a `select` over a reward table is the same mistake with a smaller name.

**V76's `XE_*WithBundle(s)` doors are the auxiliary-short primitive**, and `AQP-STAKE`'s eleven
`C_` twins are direct-short built on top of them: the door takes the bundle as a parameter
(auxiliary), and the twin fills it from `FVT|T|RPS|Lanes` (direct). One mechanism serves both
shapes, which is why the door takes the bundle rather than a flag.

## What it is worth

Measured on the live OuroLpFarm eviction, 2026-12-21:

```
one table scan                    ~40,000 gas, FLAT   (mainnet and the REPL agree: 40,006)
753 legs x one scan each          ~30,000,000 gas
the same answer as a point read   ~7 gas + 0.15/byte
```

**The cost is not the data, it is OPENING THE TABLE** — a `select` returning four rows costs the
same as one returning forty thousand, and one returning NOTHING costs slightly more. That is why
the shape matters more than the size, and why a per-leg scan in a fanned campaign is the single
most expensive mistake available in this codebase.

Cheaper legs also mean **more legs per block**: StoaChain mines ~1.84M gas per 30-second block, so
halving a leg halves the wall-clock of the whole campaign.
