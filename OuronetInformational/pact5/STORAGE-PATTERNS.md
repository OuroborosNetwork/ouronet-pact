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
2. **An equivalence oracle in the gate.** A REPL assertion that for every key, the SHORT list equals
   the LONG `select`, **compared as a set** — LONG returns table order, SHORT returns insertion
   order, and nothing may depend on that difference.
3. **A ceiling enforced in the `W_` layer.** If SHORT exists, the write layer must refuse the element
   that would take the list past its designed bound. The nonce incident is what an unenforced bound
   costs; a number in a comment is not a bound.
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
