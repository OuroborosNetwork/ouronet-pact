# StoicSyntax — Prefix Denominations (single source of truth)

<!-- purpose: Every prefix decoded left-to-right, plus the patron/executor canon and the archive-mode spec. -->

> **This is the authoritative registry of every function/capability name prefix in the Ouronet
> Pact codebase.** It is an **addendum to `StoicSyntax.md`** and supersedes the inline prefix
> tables there. **Any change to the prefix vocabulary is made HERE first**, then propagated.
> The syntax-highlighting / colouring agent colours **by the families in this file** — refer it
> here directly.

---

## 1. The composition rule

A name is `PREFIX_Name` (or `PREFIX_Scope|Name`). The prefix is read left-to-right:

- **UPPERCASE letters = the operation class** — what side-effect / cost class the function is.
  `U` utility · `C` compute · `R` read · `H` heavy (scan) · `D` data · `E`/`V` enforce/validate · `W` write.
- **lowercase letters = a specialization role** appended to the class:
  - `k` → the compute produces a **composite table Key** (`concat` fields with `BAR`).
  - `x` → the function is an **auxiliary** (a private helper of the function directly ABOVE it).
  - `v` → **validating** — the function's `enforce` is an intrinsic, unavoidable part of its own single
    job (a shape/domain guard on the computation itself — e.g. "these amounts must sum positive and none
    may be negative" as part of computing whether they're balanced), **not** business/client validation
    that belongs in a separate `UEV_*`/defcap. Legitimate on `UC_`/`UR_`/`URC_`/`URDC_` — `UCv_`/`URv_`/
    `URCv_`/`URDCv_` — where every other real caller does not already guarantee the property, so the check is
    reachable and not tautological (deleting it would be wrong), but relocating it to a caller-side
    `UEV_*` would mean duplicating the identical check at every real call site instead of once, in the
    one place all real paths already share. Introduced 2026-08-24 (SWP audit L56) — retroactively also
    covers the `U|LST` bounds-guard exception from v1.9.0/§6.1 (L41), now a named category instead of an
    ad-hoc carve-out.
  - **Three ways a `v` is EARNED** (any one suffices; all are re-checked every run):
    1. **derived-value** — an `enforce` reads a name bound by this function's own `let`. Relocating
       duplicates the derivation. (`UCv_SplitBalanceWithBooleans` enforces on `split`/`big-chunk`.)
    2. **own-dispatch** — the `enforce` is the domain guard on this function's own `cond`, and that
       `cond` has a **fall-through default**. Delete the guard and an out-of-domain input silently
       returns the default instead of failing — the guard is what makes the dispatch total.
       (`URv_TotalRaised` / `URv_Funds` / `URv_GetVerumChain`.)
    3. **call-site count** — relocating would copy the check into N > 1 call sites.
       **REPL suites count as call sites**: a test that calls the function directly and asserts its
       failure message depends on the check being inline, and moving it breaks that test.
       (This is also why "0 callers" must be measured over `.repl` too — `UCv_Percent` had zero
       `.pact` callers and was almost deleted, while `REPL/modules/UTILITIES.repl` asserts both its
       value and its failure message.)

  - **THE `v` MUST BE EARNED, AND RE-EARNED — check it, do not assume it.** A `v` variant exists
    because the `enforce` was judged *optimally* placed inline. That judgement is mechanical and
    must be applied to **every** `UCv_`/`URv_`/`URCv_`/`URDCv_` when written and whenever its call
    graph changes:

    > **Relocating the check to a `UEV_*`/defcap is "complicated" EXACTLY when it results in MORE
    > CODE.** More code → the check stays inline and the `v` is justified. Same or less code → it
    > moves, and the `v` is not warranted.

    In practice the test is the **real caller count**: one call site means relocating costs one
    check and removes one, so the `v` is unjustified; many call sites mean relocating duplicates
    the identical check N times, so it stays. Two further disqualifiers, both from §1's own
    wording: a check every caller **already guarantees** is tautological (delete it, do not
    rename), and a check the defcap **also** performs is a duplicate — and the inline copy will
    shadow the defcap's, killing it (measured: `DEMIPAD::UR_Funds` made `C>WITHDRAW`'s type
    `enforce` provably dead). Enforced by `REPL/tools/_conformance.py` `[v-role-justified]`.

  - ~~`cap`~~ → **RETIRED 2026-08-31.** A function that installs a capability now uses the **`CAP_`** prefix —
    a defcap-installing enforce is exactly what `CAP_` denotes — so it folds into the **ENFORCE / Validate**
    family and drops the former `URCcap_` specialization and its own colour. (History: introduced 2026-08-30,
    DEMIPAD audit #17L, for the launchpad's no-signature "slippage-off" payment setup, as a `URC_` that
    `install-capability`s instead of returning cap-description strings; retired on the 7-class colour
    consolidation — it is extremely rare and `CAP_` fits it perfectly.)
  - `i` → the function **emits an IGNIS cost** — a `URCi_` cost reader (a `URC_` specialization). Pure, no
    `enforce`; a **leaf** returns a cost cumulator (`object{IgnisCollectorV1.OutputCumulator}`) or fair-price
    `decimal`, a **composer** totals a `C_`/`CC_`/`A_`. Unlike `cap` it has **no** side effect — it is the
    single **cost source** both the exec path (billing) and INFO (preview) call, so the two can never drift.
    Introduced 2026-08-30 (Phase 1.1 URCi cost architecture). Colour: its **own** family (COST).
  - lowercase markers may stack (rare): `UCkx_` = a key-building auxiliary.
- **`|` = a module/table scope** inside the *name* part, not the prefix
  (`UR_SCR|ScoreOwnerKonto` = a `UR_` reader scoped to the `SCR` tables;
  `DPNF|C_Create` = the `C_` client class scoped under the `DPNF` module wrapper).

**Positioning:** an `…x` auxiliary is placed **immediately below** the function that consumes it.

**Bare prefix (no name).** A name that is **just the class prefix with no `_Name` after it** — the class letters
alone, the `_` separator dropped because there's nothing to separate — e.g. `UR`, `P|A`, `UEV` — is a valid name
and is coloured by its class exactly like the full form (`UR`→READ, `P|A`→ADMIN, `P|UEV`→ENFORCE). ⟨COLOUR⟩ The
classifier matches a segment that equals a prefix **minus its trailing `_`**, so both `UR_Name` and the bare
`UR` resolve to the same family. (Added 2026-09-03.)

**Honesty rule:** the prefix reflects the function's **own** nature and its **heaviest reachable
branch**, never its caller's class. A pure-compute helper used by a `URC_` is still `UC` (→ `UCx_`),
because it does no reads. A conditionally-heavy function takes the heavy prefix (`URHC_`) — but we
**design those out** (make definition/aggregate data point-readable) rather than ship them.

---

## 2. Canonical prefix registry

### Unprotected utility (callable without a capability — safe by construction)

| Prefix | Class | Meaning | On execution path? | Colour family |
|--------|-------|---------|--------------------|---------------|
| `UC_`   | compute | Pure compute on arguments only — **no table reads, no `enforce`**\* | yes | **COMPUTE** |
| `UCk_`  | compute·key | Pure compute that builds a **composite table key** (`concat […BAR…]`) | yes | **COMPUTE** |
| `UCx_`  | compute·aux | Pure-compute **auxiliary** of the function above it | yes | **COMPUTE** (dim) |
| `UCv_`  | compute·validating | `UC_` whose `enforce` is intrinsic to its own computation (§1 `v`) — not business validation | yes | **COMPUTE** |
| `UR_`   | read | **Point** read (single row/field by key) | yes | **READ** |
| `URv_`  | read·validating | `UR_` whose `enforce` is intrinsic to its own read (§1 `v`) — a domain guard on the key or the row it just fetched, not business validation | yes | **READ** |
| `URC_`  | read+compute | Point read **+ derive** (no `enforce`) | yes | **READ** |
| `URCx_` | read+compute·aux | `URC_` **auxiliary** | yes | **READ** (dim) |
| `URCv_` | read+compute·validating | `URC_` whose `enforce` is intrinsic to its own computation (§1 `v`) | yes | **READ** |
| ~~`URCcap_`~~ | *removed → `CAP_`* | **Removed 2026-08-31.** A cap-installing helper uses the **`CAP_`** prefix (Validate/ENFORCE) — installing a defcap is what `CAP_` denotes. (Was a `URC_` that `install-capability`s instead of returning cap strings — the no-signature client-side payment setup; UI-called, so still interface-declared as `CAP_`.) | yes | **ENFORCE** |
| `URCi_` | read+compute·cost | **Cost-emitting** reader (§1 `i` = IGNIS cost). Pure, **no `enforce`**; a **leaf** returns an IGNIS cost cumulator (`object{IgnisCollectorV1.OutputCumulator}`) or a native fair-price `decimal`, a **composer** totals a `C_`/`CC_`/`A_`. The single source both the exec path (billing) **and** INFO (preview) call, so they cannot drift. Cross-module ones belong in the interface | yes | **COST** |
| `URU_`  | read·upgrade | Read helper for **version-upgrade / migration** paths | admin only | **READ** (dim) |
| `URH_`  | heavy-read | **Scan** read (`select` / `keys`) — expensive/unbounded | **NO — off-path only** | **HEAVY-READ ⚠** |
| `URHx_` | heavy-read·aux | `URH_` **auxiliary** | **NO** | **HEAVY-READ ⚠** (dim) |
| `URHC_` | heavy-read+compute | Scan read **+ derive** | **NO — off-path only** | **HEAVY-READ ⚠** |
| `URHCx_`| heavy-read+compute·aux | `URHC_` **auxiliary** | **NO** | **HEAVY-READ ⚠** (dim) |
| `UEV_`  | enforce | Read **+ `enforce`** — may abort the tx | yes | **ENFORCE** |
| `CAP_`  | enforce·ownership | Account-ownership `enforce` (UEV-like, ownership-specific) | yes | **ENFORCE** |
| `UDC_`  | construct | **Data constructor** — named object builder (no reads, no enforce) | yes | **CONSTRUCT** |
| `UM_`   | migrate   | **Utility Migrate** — the ONLY reader permitted to WRITE: persists a schema backfill, declares it in the name. Parked; zero exist (§7.19) | yes | **WRITE** |
| `UDCx_` | construct·aux | `UDC_` **auxiliary** | yes | **CONSTRUCT** (dim) |
| `CT_`   | constant | Constant accessor — wraps a shared `defconst` / utility constant | yes | **CONSTANT** |

> **`URCi_` — IMPLEMENTED (Phase 1.1, 2026-08-30).** The **cost-emitting** reader family for the URCi
> cost architecture (spec `IGNIS-PRICING/IGNIS-PRICING.md` § 5; the `i` = IGNIS cost). A **leaf** `URCi_` returns
> an IGNIS cost cumulator (`object{IgnisCollectorV1.OutputCumulator}`) or a native fair-price `decimal`;
> a **composer** `URCi_` totals a `C_`/`CC_`/`A_`. It is the **single source** both the exec path
> (billing) and INFO (preview) call, so the two can never drift. Lives **in the module it prices** —
> except sub-IGNIS modules (only DALOS), whose `URCi_` live in **IGNIS** (the pre-Talos cost hub, since
> DALOS deploys below IGNIS and cannot construct cumulators). First landed: `DALOS|URCi_*` in IGNIS (9
> client ops); rolling out module-by-module in deploy order (DPTF next). Own **COST** colour family.

### Protected (locked inside the module — reached by clients only via Talos)

| Prefix | Class | Meaning | Colour family |
|--------|-------|---------|---------------|
| `AU_` | admin·update | **Admin Update** — schema/data migration only (force existing rows onto a newly-added field), admin-mode only; placed immediately before `A_`. Codifies the pre-existing `AHU`/`AUP_*` pattern (see `StoicSyntax.md` § 6.2, v1.10.0) | **RECIPE** |
| `A_`   | admin | Admin-key mutation recipe — **standard** (its execution tree hits **no** heavy read) | **RECIPE** |
| `AA_`  | admin·heavy | Admin recipe whose **execution tree hits a heavy scan somewhere** (`URH_*`/`URHC_*`/`URD_*`), **at any depth** — see the transitive rule below | **RECIPE** |
| `Ap_`  | admin·parallel | **Hydra** parallel-slice admin — fed one slice of a `URH_*` dirty-read plan, order-independent, retryable, fired in parallel; its own tree hits **no** heavy read | **RECIPE** |
| `AAp_` | admin·heavy·parallel | Hydra parallel-slice admin whose tree still hits a heavy read (tolerated; hoist the read into the preflight and demote to `Ap_` when possible) | **RECIPE** |
| `C_`   | client | Client entrypoint — builds IGNIS cumulators, returns `OutputCumulator`; **cannot be invoked from its own module**; **standard** (its execution tree hits **no** heavy read) | **RECIPE** |
| `CC_`  | client·heavy | Client recipe whose **execution tree hits a heavy scan somewhere** (`URH_*`/`URHC_*`/`URD_*`), **at any depth** — see the transitive rule below | **RECIPE** |
| `Cp_`  | client·parallel | **Hydra** parallel-slice client — fed one slice of a `URH_*` dirty-read plan, order-independent, retryable, fired in parallel; its own tree hits **no** heavy read | **RECIPE** |
| `CCp_` | client·heavy·parallel | Hydra parallel-slice client whose tree still hits a heavy read (tolerated; prefer to demote to `Cp_`) | **RECIPE** |
| `XI_` | protected·internal | Internal-only protected write/orchestration | **PROTECTED** |
| `XE_` | protected·external | For **external** modules only (forward-module entrypoint; opens `UEV_IMC`) | **PROTECTED** |
| `XB_` | protected·both | Both internal and external | **PROTECTED** |

> **Recipe axes — weight × mode (two orthogonal notations, so they never blur).** A user recipe (`C_`
> client / `A_` admin) carries two independent properties, each with its **own** notation so the base
> letter stays stable and the band still reads as a band:
> - **weight** → **letter-doubling**: `C`→`CC`, `A`→`AA`. Single = **standard**; doubled = **heavy**.
>   **Canonical (transitive) rule:** a recipe is **heavy** iff **anywhere in its executing tree — at any
>   depth, in any callee (`XI_`/`XE_`/`XB_`/nested `C_`/…) — a heavy scan (`URH_*` / `URHC_*` / `URD_*` /
>   `URDC_*`) is hit.** The value of `CC_` is exactly this at-a-glance signal: you see the doubled letter and
>   know a heavy read is reached *somewhere* in the execution, without opening the tree. (It is **not** a
>   textual "does this body literally call `URH_`" test — it is the whole reachable call graph.)
> - **mode** → a lowercase **`p` suffix**, present **only** when the recipe is a **Hydra parallel slice**:
>   `Cp_`, `CCp_`, `Ap_`, `AAp_`. Absent = solo/standalone.
>
> Read order is `[C|CC][p]_` (weight, then mode): `CCp_` = "heavy client, parallel". Bare `C_`/`CC_`/`A_`/`AA_`
> are unchanged, so the change is additive.
>
> **The Hydra pattern** (a first-class execution shape, distinct from `defpact`). A `defpact` is a
> **sequential** many-transaction op (ordered continuation state). A **Hydra** op is the **parallel**
> counterpart — work too big for one transaction that decomposes into **order-independent** slices fired
> concurrently. Anatomy:
> 1. **Preflight** — a `URH_*` / `URHC_*` dirty-read (run off-chain by the UI) enumerates + partitions the
>    total work into capacity-bounded slices. This is the **only** heavy read in a well-formed Hydra flow,
>    and its sliced output is the *input* to the slice functions.
> 2. **Slices** — `Cp_` / `Ap_` (or `CCp_` / `AAp_` if a slice still needs an internal heavy read). Each is
>    fed one slice as arguments, is idempotent-per-slice and retryable, and is submitted **in parallel**.
> 3. **Bracket (optional)** — a `C_`/`CC_` **begin** (freeze state) and **finalize** (nuke / unfreeze); these
>    are single ordered transactions, not slices.
>
> **CORRECTION 2026-09-14 — two shapes wear the `p`, and only one of them is parallel.** A red-team
> pass over every `Cp_`/`CCp_`/`Ap_`/`AAp_` in the tree found exactly three, and they do not agree:
>
> | function | argument | actual shape |
> |---|---|---|
> | `DPTF::Cp_WipeSlice`, `DPOF::Cp_WipeSlice` | an explicit `removable-nonces-obj` **slice** | fed-slice — order-independent, parallel-safe, exactly as described above |
> | `AQP-FVT::CCp_SweepRecomputeChunk` | a chunk **size** | **cursor pager** — it reads `FVT\|SweepProgress`, computes its own window `[offset, min(offset+chunk, total))`, and advances the cursor |
>
> The sweep chunk is therefore **strictly sequential**: it is not "fed one slice", and two of them
> cannot be fired concurrently as independent units of work — the second reads the cursor the first
> advanced. Its own `@doc` is honest about this ("PAGE a paginated re-score sweep … advancing the
> cursor"); it is this page that overstated the contract.
>
> **Why the distinction is load-bearing rather than pedantic.** The prefix is the only thing a client
> author reads before deciding whether they may submit N of these at once. For a fed-slice they may;
> for a pager the concurrency buys nothing and the mental model is wrong. Nothing about the sweep is
> unsafe — `FVT\|C>SWEEP-DRAIN` bounds `chunk` to `(0, SWEEP-CHUNK-MAX]`, so the cursor cannot be
> driven backwards, and completion is enforced by `offset` reaching `total` before any pool unfreezes.
> The defect is in the promise, not the code.
>
> **If a third shape appears, give it its own letter.** Overloading `p` to mean "multi-transaction"
> rather than "parallel" is how this drifted.
>
> Canonical Hydra families: deb-unstale, anchor-sweep, vacate/drain. Migration candidates: wipes and
> oversized multi-transfers (a transfer whose leg set exceeds one tx). The **cost preview** falls out for
> free: each Hydra op gets `…|INFO_<Op>Full` (from the preflight plan → grand total + slice breakdown) and
> `…|INFO_<Op>Slice` (from the slice's own args → that batch's exact cost).

### Writers (raw persistence — one write site each, gated on a home `SECURE`)

| Prefix | Class | Meaning | Colour family |
|--------|-------|---------|---------------|
| `WI_`  | write·insert | `insert` writer | **WRITE** |
| `WU_`  | write·update | `update` writer (`WU2_` / `WU3_` / `WU4_` = multi-field update variants) | **WRITE** |
| `WW_`  | write·upsert | `write` (upsert) writer | **WRITE** |

### Structural / governance / policy (standardized boilerplate — self-explanatory)

| Prefix | Meaning | Colour family |
|--------|---------|---------------|
| `GOV`, `GOV\|*` | Governance capabilities + keyset/keys | **STRUCTURAL** (dim) |
| `P\|*` | Policy capabilities + policy-registry functions (IMC guard registry) | **STRUCTURAL** (dim) |
| `SECURE` | The home secure-compose leaf capability (guards writers) | **STRUCTURAL** (dim) |
| `UEV_IMC` | The inter-module-call gate (special `UEV_`; opens every `C_`/`CC_`/`X` entrypoint) | **STRUCTURAL** (dim) |

> \* **Documented exception (StoicSyntax.md § 6.1, v1.9.0):** `U|LST`'s bounds-guard helpers
> (`UC_ReplaceAt`, `UC_RemoveItemAt`, `UC_LE`, `UC_FE`) and any `UC_*` calling them stay `UC_*` and are
> excluded from renaming — their `enforce` guards the computation's own list/string shape (index-in-
> bounds, not-empty), not a business/domain decision.

> **Not prefixes — module/table scopes.** Tokens like `DPTF`, `DPOF`, `DPSF`, `DPNF`, `DPDC`,
> `DALOS`, `SWP`, `ATS`, `VST`, `AQP`, `ANK`, `SCR`, `FVT`, `MTX`, `IGNIS`, `DEMIPAD`, `PYTHIA`,
> `CODEX`, `GLYPH`, … are **module / table names**, not function classes. They appear after a `|`
> as a scope, or as a Talos wrapper stem (`MODULE|C_Name`). Colour the **class token**, not the scope.

---

## 2.1 Sweep rulings (2026-09-01) — canon additions from the whole-codebase StoicSyntax sweep

Owner-ratified during the #90 sweep. These **extend / amend** §1–§2 (authoritative):

**New prefixes**
- **`INFO_`** — **Information reader**, a specialization of the **READ / URC** family (coloured as READ/URC).
  A preview reader returning `object{OuronetInfoV1.ClientInfo}` that wraps a `URCi_` cost source into a
  UI cost + description preview. Pure read+derive, **no `enforce`**. Canonical form `INFO_MODULE|Op`.
  **Supersedes** the legacy `MODULE|INFO_Op`, bare `INFO_Op`, and the interim `URC_MODULE|Op` INFO
  spellings — all migrate to **`INFO_MODULE|Op`**.
- **`REPL_`** — **repl-test-only helper**. Exists solely for `.repl` harnesses and is **stripped from the
  mainnet deploy**. Off the production surface; excluded from the interface. Not a production class.

**Scope form — prefix-first is canonical (supersedes module-first).** Every module/entity-scoped name is
`PREFIX_MODULE|Name`: the class prefix **leads**, then the entity scope, then the name — for EVERY class,
**including the Talos recipe wrappers**: `DPNF|C_Create` → `C_DPNF|Create`, `SPARK|C_Acquire` →
`C_SPARK|Acquire`, `MTX|2|C_Inject` → `C_MTX|2|Inject`. The earlier `MODULE|PREFIX_Name` Talos form is
retired. Multi-segment scopes keep their pipes (`C_MTX|2|Inject`).

### Submodules — the scope as an ARRANGEMENT unit (owner convention, written down 2026-12-05)

**What a submodule is.** *"Submodules are a convention of mine where we group stuff within a
module as if it were its own module. So it's an arrangement syntax."* (owner) The scope segment
of a name — the `URV` in `XI_URV|Credit`, the `STOA` in `STOA|C_Collect` — names a **submodule**:
a cluster of definitions that belong together and are read as a unit. `coin` and the Unity
modules are the reference users of it.

**It is PURELY organisational, and this is the part that must not be misread.** Pact has no
nested-module construct at all — the parser's own error lists what a module body may hold:
`[import, defun, defcap, defconst, defschema, deftable, defpact, bless, implements]`. There is no
`module`. So a submodule gives **no encapsulation, no separate governance, no separate hash and
no access control**. `URV|` members are reachable from every other line of the module exactly as
if the pipe were an underscore. Treat it as a filing system, never as a boundary.

**Naming is prefix-first, as above:** `PREFIX_SCOPE|Name`. The class leads, the submodule follows.

**ARRANGEMENT — and the two axes genuinely compete.** The canonical module order in `CLAUDE.md`
is by CLASS band (schemas → constants → capabilities C1–C4 → functions, true `UC_` first). Order
by submodule instead and every class band shatters; order by class and **every submodule is
scattered down the file**, which is what makes the convention feel undocumented — the canon as
written actively disperses it. Measured across `1_SOVEREIGN`: ordering is class-first in practice,
and only `09_TFT.pact` reads as cleanly grouped by submodule, and only because each of its scopes
happens to use a single class.

**The rule, therefore, is CLASS primary and SUBMODULE secondary:** inside a class block, all
members of one submodule stay **contiguous**, under their own labelled sub-banner, and the
submodules appear in a consistent order across blocks. That keeps the canonical band order intact
while making each submodule readable as a run rather than a scatter.

**Current conformance, measured 2026-12-05: 591 scope-blocks, 193 breaks tree-wide — 67.3%
already contiguous** (`1_SOVEREIGN` alone is 446 / 181; the citizen tree adds 147 / 12).
Enforced by `REPL/tools/_submodules.py --check`, pinned as a RATCHET at 193 so the gate blocks a
regression today instead of waiting for a clean sweep — the lesson from `canon_check.py`, which
was never wired in and quietly accumulated 64 non-canonical files.** So this is existing practice that drifted for want of a check, not a new rule. The
worst offenders are `01_INFO-TWO.pact` (11 scope-blocks, 88 breaks), `03_DPDC-C.pact` (24) and
`04_RPS.pact` (13). `tools/canon_check.py` orders by class and is blind to the scope axis, which
is precisely why the drift was invisible.

**Suffix stacking.** Lowercase specialization markers stack freely: `x`→`xx` (aux-of-aux, e.g. `UCxx_`) and
combine across roles (`URCi`+`x` = `URCix_`, a cost-reader auxiliary). The prefix still reflects the
function's own nature; extra `x` layers say "helper of the helper above."

**Numeric quantifiers.**
- **Recipe steps** — a recipe may carry a numeric step: `A01_`…`A11_` = `A_` admin executed in ordered
  steps (same class as `A_`; the number is sequence, not a new prefix).
- **Write arity** — `W{I,U,W}<n>_`, `<n>` = fields touched in one op: `WU2_`=2 updates … `WU7_`=7. Extends
  the former WU2/3/4 to any `<n>`.

**Structural-payload scope = `GOV`.** The smart-account branding/governor payloads formerly written bare
(`DALOS|Info`, `SWP|Info`, `TALOS|Gassless`, `DALOS|VirtualGasData`, `DALOS|EmptyOutputCumulatorV2`) take
their **real class prefix**, scoped under **`GOV`**: `UDC_GOV|Info`, `…_GOV|Gassless`, etc.

**Variant scope `STOA-PID`.** SWP liquidity/swap functions taking an explicit `stoa-pid` (STOA price in
USD) arg keep their real class and carry `STOA-PID` as a variant scope: `XI_STOA-PID|Swap`,
`C_STOA-PID|AddStandardLiquidity`, `URC_STOA-PID|LpToIgnis` (kept because a plain twin exists, e.g.
`XI_Swap`). The "`stoa-pid` = STOA price in USD" fact lives in each `@doc`.

**Corrections applied during the sweep.** `X_` (bare) → the correct one of `XI_/XE_/XB_` by reach; `XII_` →
`XI_` (typo); `NS_` → `CT_` (namespace constants). The §3 migrations plus `URCcap_→CAP_` and `AUP_→AU_`
are applied.

---

## 2.16 EVENTS AND OUTPUT STRINGS (owner rulings, 2026-10-06)

Two rulings from the same observation: the owner issued a score, opened the transaction in the
block explorer, and could not tell from it either **what had happened** or **what had been
created**. Both were conventions the tree mostly followed and nothing enforced — which is the
condition under which a convention silently stops being true.

### 2.16.1 ONE USER FUNCTION, ONE EVENTED CAPABILITY

> *"Only the main capability of a given User function (either `C_` or `A_`) must be evented, not
> its internal capability. If more evented capabilities appear on explorer, it poisons the well."*

**`@event` belongs on the MAIN capability of a `C_` / `A_` entrypoint, and nowhere else.** An
`XI_` / `XE_` / `XB_` capability — one composed into that main capability, or entered by a forward
module — **must not** carry `@event`.

The reason is that a transaction's event list is the only machine-readable account of what it did.
One operation that emits two events is indistinguishable, to anything reading the chain, from two
operations. Indexers double-count, explorers show a user an action they did not take, and a
downstream consumer that filters on the inner event sees a subset of reality that happens to look
complete. The inner capability has no independent existence — it cannot be acquired except through
the outer one — so its event carries no information the outer event does not already carry.

**Measured at the ruling, 2026-10-06: 376 evented capabilities in `1_SOVEREIGN`, 8 violations
across 4 modules** — `02_SCORE` ×4 (`SCR|XI>ISSUE-SCORE`, `SCR|XE>CREATE-AQPOOL-LINK`,
`SCR|XE>REVOKE-AQPOOL-LINK`, `SCR|XE>CREATE-FVT-LINK`), plus `ANK|XE>SWEEP-REVOKE`,
`FVT|XE>DISPOSE-ROYALTY`, `SWPI|XE>ISSUE-WRITE`, `IGNIS|XB>COMPRESS`. So 368 were already right;
this codifies what the tree overwhelmingly did.

`IGNIS|XB>COMPRESS` is the clearest illustration of the harm: it is the internal twin of
`IGNIS|C>COMPRESS`, which is correctly evented as a `C_Compress` main cap. With both evented, an
indexer counting compressions **double-counts every one a module performs internally**.

**Three things that look like violations and are not.**

**A `@doc` that mentions `@event` is not an `@event`.** The first scan for this ruling reported 10
violations; two were `AQP|XE>TRUE-FUNGIBLE-POOL-CUSTODY` and `AQP|XE>SET-BENEFICIARY-DPTF-ANK-SYNC`,
whose `@doc` ends *"Not @event — P|UEV_IMC on XE entry."* A substring search matched the prose that
documents compliance and reported it as the breach. **Match a standalone `@event` metadata line**
(`^\s*@event\s*$`), never the bare token.

The **`|S>` band** (`DPTF|S>CONTROL`, `ATS|S>SYPHON`, `SWP|S>WEIGHTS`, …) is an older spelling of
`|C>` — these ARE main capabilities, entered directly by their `C_`. A scan keyed on `|C>` alone
reports roughly forty false positives. Classify by **what enters the capability**, not by its name.

**Citizen modules are out of scope**, per the 2026-09-26 ruling that citizen modules may construct
functions as they please. `DSP|*`, `STOAICO|*`, `CUSTODIANS|ACQUIRE`, `SNAKES|ACQUIRE` are not
violations.

**Corollary — raw `enforce` in a capability.** The same inspection found
`SCR|C>ISSUE-SF-SCORE-DEFINITION` carrying an inline `(enforce (fold (and) true [...]) "...")`.
The §1 combining rule says *how* to write a multi-condition enforce; it does not say a capability
is where one belongs. **A multi-condition validation gets its own `UEV_*`** — the capability calls
it by name. The tree already does this on the NF side (`UEV_NonFungibleScoreDefinition`) while the
SF side left it inline, so the SF path was the deviation, not the NF one.

### 2.16.2 AN ISSUANCE MUST RETURN THE ID IT CREATED

> *"ALWAYS when issuing an entity that has an ID, that id must be properly shown in the output
> string, so that I know what the hell I emitted."*

**When a user-facing function creates an entity that receives a GENERATED id, the returned string
must contain that id.** Reporting the human name the caller typed does not satisfy this: the name
is an *input*, already known to whoever sent the transaction, and the id is the only thing the
transaction actually produced.

```pact
;; WRONG -- reports the stem the caller typed; the real id was WonderCoach-nK4O_C00so9w
(format "Successfully issued SemiFungible Score {} for owner {}." [score-name executor])

;; RIGHT -- the pattern the pool/anchor/triplet/FVT wrappers already use
(format "Successfully issued Acquisition Pool {} (class {} for asset {})." [pool-id aqp-class asset-id])
```

The test is **not** "is a name present" but **"can the caller address the thing afterwards?"**
Every subsequent operation on a score takes `score-id`; if the issuing transaction never printed
it, the only way to recover it is to scan the chain for what you just made.

**This binds the CORE as much as the Talos wrapper.** A wrapper can only report an id the core
hands back. Measured 2026-10-06: the score path already threaded it
(`URCi_IssueScore executor [score-id]`), so that fix was presentational; the DPSF/DPNF set path
computed `set-class`, used it, and discarded it into an empty cumulator output — so **surfacing
the id was a core change**. When adding an issuance, put the id in the `OutputCumulator`'s
`output` list at the point of creation, whether or not today's caller formats it.

**Measured at the ruling: 11 violations across 291 Talos wrappers that return a format string**
(5 score issuers in `04_TS02-C3`, 6 set definers in `01_TS02-C1` / `02_TS02-C2`). All in Stage 2;
Stage 1 Talos was clean.

**A deterministic id is not a generated one.** `C_MakeFragments` reports `nonce` while the fragment
is `-nonce` — mechanically derivable, so not a violation. Judge by whether the caller can compute
the id from what was printed.

## 2.15 WHAT "PROTECTED" MEANS (owner ruling, 2026-09-20)

**Protection means LOCKING OUT.** A function is protected when something must have been *granted
above it* for it to run at all. Everything else is validation, and validation is not protection.

| form | what it does | protection? |
|---|---|---|
| `(require-capability (C))` | refuses unless a caller already granted `C` | **YES** — this is the only shape that locks out |
| `(P\|UEV_IMC)` | enforces the tx satisfies a registered inter-module guard | **YES** — an enforce that refuses |
| `(with-capability (C) …)` | ACQUIRES `C`, running its body as validation | **no** — nobody is turned away |
| `(with-capability (SECURE) …)` | acquires a capability whose body is literally `true` | **no, and not even validation** |

`SECURE` is `(defcap SECURE () true)` in every module. Verified 2026-09-20 across IGNIS, DALOS,
TFT and DPTF. Acquiring it asserts nothing.

### The five protection classes, stated precisely (owner refinement, 2026-09-20)

| class | shape |
|---|---|
| 1 | **innate** — protected by something it composes; the annotation NAMES the one-hop protectors |
| 2 | **SECURE** — `require-capability (SECURE)`. *Not* the `with-capability` form |
| 3 | **custom** — a purpose-built `require-capability` |
| 4 | **IMC** — `P\|UEV_IMC`, and that is the whole lock |
| 5 | **IMC + custom** — `P\|UEV_IMC` followed **DIRECTLY** by `(with-capability (CAP) …)` wrapping the body, where `CAP` is **not** a trivial `true` capability |

**"Directly" is structural, not textual.** The `with-capability` must be the next form. One reached
through a `let`, an `if`, or any other wrapper is not the function's gate — it is something the
function *does* once the gate has already let it in.

`XE_CollectIgnis` is the worked example. It is `(P|UEV_IMC)` then a `(let …)`, and its capabilities
sit inside nested `if` branches that **may not run at all**. It was annotated Class 5 naming three
of them; it is **Class 4**, and the IMC is its entire lock. Describing a conditional as a gate is
the same error as describing an acquisition as a lock.

**Applying the precise definition reclassified 50 functions** from Class 5 to Class 4 — from
157/60 to 107/110. None of them lost protection; they never had the second lock the annotation
claimed.

### Why this matters more than it sounds

A `with-capability (SOME_CAP)` *does* run that capability's logic, so it can be doing real
validation work. The error is calling it protection: the caller was never refused entry, it just
had its arguments checked on the way past. Write it down as validation and the next reader knows
which question it answers.

**Consequence for the `;;Protection:` annotations.** A Class 5 line reading
*"IMC + Custom: IGNIS|C>COLLECT, IGNIS|C>DC"* overstates: the IMC is the gate, and those two are
acquired *after* it has already passed. They are part of the function's behaviour, not its lock.
The annotation is generated, so the wording is fixed in `_xprotect.py` rather than by hand.

**Measured, so the scale is known rather than feared:** 141 `X_`/`W_` functions use
`require-capability (SECURE)` — a genuine lock. 40 use the `with-capability` form, and **every one
of those also carries an IMC gate or another `require-capability`**. The number relying *solely*
on the no-op form is **0**. The codebase was sound; the vocabulary was not.

## 2.2 THE PATRON / EXECUTOR / EXECUTEE CANON (owner ruling, 2026-09-20)

**Every `A_`, `AA_`, `C_` and `CC_` function takes `patron:string executor:string` as its first
two parameters. No exceptions.** This is a construction rule for the MODULE; what Talos does with
those two parameters is what separates an admin path from a client path.

### POSITION IS CANON, not just presence (owner ruling, 2026-09-20)

```
1st   patron      ALWAYS
2nd   executor    ALWAYS
3rd   executee    ALWAYS, when one exists
```

The roles occupy fixed slots. A function whose executor sits fourth is **not** conforming, even
though it has one. This is what makes the surface readable without reading: the first three
arguments of any entrypoint answer *who pays*, *who acts*, and *who it is done to*, in that order,
every time.

It also has a cost worth stating plainly: Pact arguments are POSITIONAL, so reordering a signature
rewrites **every call site**. `C_Transfer (id sender receiver amount method)` becomes
`C_Transfer (patron executor executee id amount method)` — the parameters do not merely gain a
name, they move.

### The three roles

| role | what it is | ownership enforcement |
|---|---|---|
| **`patron`** | the account that PAYS | **always, and directly**, via the gas-collection path |
| **`executor`** | the account that ACTS | **always**, directly *or indirectly* — if indirect, the path MUST be named in the function's `@doc` |
| **`executee`** | the account the execution is **bestowed upon** | **conditionally** — the conditions MUST be named in the function's `@doc` |

`executee` is the third-party/auxiliary role. It is not always present, and when it is present its
ownership is not always required. A **transfer** is the canonical case:

```pact
(C_Transfer patron sender receiver amount method)
;;            ^      ^      ^
;;        patron  executor  executee
```

— where the receiver needs an ownership check **only when `method` is true AND the receiver is a
smart Ouronet account**. That condition belongs in the `@doc`, not in a reader's head.

### WHY THE EXECUTOR IS UNCONDITIONAL — the attribution rule (owner ruling, 2026-09-21)

**Every `A_` and `C_` function names an executor. No exceptions.** The executor is *the Ouronet
account performing the execution* — and the reason it is unconditional is not authorisation, it is
**attribution**:

> Making every function have one, we can clearly see which account triggered the execution.

Read that as the design goal it is. Ouronet's ledger should be able to answer **"who did what"**
for every operation it ever performed, by reading the operation's own arguments. A function with no
executor is one the ledger cannot attribute, and there is no such thing as an operation nobody
performed.

**The executor requirement is ORTHOGONAL to every other check, and never replaced by one.** An
operation may additionally require ownership of other accounts, a raw `enforce-guard`, a keyset, a
module `GOV|*_ADMIN` — any of these, several of these. **None of them removes the need to name an
executor**, because none of them answers the attribution question. A keyset says *this was
permitted*; it does not say *by whom*, and several people may hold one key.

So **even an admin must supply an Ouronet account.** `A_` and `C_` are named for the two kinds of
*user* — Admin and Client — and both are users.

#### The consequence: an Ouronet account is the price of entry

There are exactly **two doors** into the system:

| door | needs an Ouronet account? | |
|---|---|---|
| the **normal paths** — every `A_` / `C_`, i.e. everything through Talos | **yes, always** | attribution holds |
| **direct module governance** — the `GOV\|*_ADMIN` keys, applied to the module itself | no | outside the canon; this is the escape hatch, and it is *supposed* to be one |

Which means: **before anything can be done on Ouronet, the actor must have an Ouronet account.**
Admin included. From a cold start the first act is therefore *deploying an account* — through the
**administrative path, which is gasless** — and only then does the normal surface become usable.

#### The base case: account creation, and why it is NOT an exception (owner ruling, 2026-09-21)

Account deployment looks like the one place the rule must break. If the account being created were
the **executee**, who is the executor? There is no prior account to name.

**The account being created IS the executor, and it proves itself.** The guard it will be governed
by is supplied in the call and enforced in the same transaction — so whoever deploys an account
must sign for the guard that account will answer to. That is the *same proof* `UEV_StandardAccOwn`
performs on an account that already exists (`enforce-guard account-guard`), with the same key. The
guard simply travels with the call, because at creation there is nowhere else it could come from.

```pact
(defcap DALOS|C>DEPLOY-STANDARD-OURONET-ACCOUNT (account:string guard:guard stoa:string)
    (ref-U|G::UEV_Any [guard (create-capability-guard (GOV))])   ;; FIRST, before the format guards
    …
```

`UEV_Any` is **enforce-ONE** — *"will succeed if at least one guard in GUARDS is successfully
enforced"*. Two elements, and both matter:

| element | what it is |
|---|---|
| `guard` | the account proving itself — the normal path |
| `(create-capability-guard (GOV))` | **the governance door, in-line** — module `GOV` may create an account without its guard being signed, which is how genesis bootstraps the very first one |

So the second door named above is not a hole in the rule, it is the rule's own base case, written
into the capability. Genesis (`REPL/Stage_01/[2.1]_Dalos.repl`) calls `DALOS.A_Deploy*Account`
directly on the module rather than through Talos, and that is why it can.

**This is load-bearing and is pinned.** `REPL/modules/DALOS-ADMIN.repl` `<<DALOS-G4b>>` drives a
deploy whose guard the caller does not hold and requires the refusal to come from `UEV_Any` — and,
by pairing it with a deploy whose guard the caller *does* hold, shows the guard check runs **before**
the format guards. Without it, dropping that first list element would make account creation
unauthenticated *and* make this section false, silently.

**This is the frame for the whole patron/executor/executee structure.** Three roles, three
questions, and each is answered by naming an account rather than by inspecting a signature list:

| | question it answers |
|---|---|
| `patron` | **who paid for this?** |
| `executor` | **who did this?** |
| `executee` | **who was it done to?** |

#### An UNENFORCED executor is worse than none

The corollary, and the one that makes this a hard rule rather than a documentation convention:
**the executor is only an audit trail if its ownership is enforced.** A parameter nobody checks is
a parameter the caller chooses freely — so an entrypoint that takes `executor` and never proves it
does not record who acted, it records **whoever the caller felt like naming**, and the event it
emits can implicate an account that was nowhere near the transaction.

That is strictly worse than having no executor at all, because a missing one is visibly missing
while a decorative one looks like attribution. An admin op authorised purely by a `GOV|*_ADMIN`
keyset is exactly where this goes wrong: the key already opened the door, so the executor feels
like a label, and a label is what it becomes.

So for every `A_`/`C_`, one of these must be true and **checkable**:

1. `CAP_EnforceAccountOwnership executor` (or a `UEV_Executor*` binder) runs in the function or in
   a capability it acquires; **or**
2. the enforcement is reached indirectly and the route is **named in the `@doc`** — e.g.
   `TFT::C_Transmute`, whose executor is proven by
   `XI_Transmute -> DPTF::XB_DebitTrueFungible -> DPTF|C>DEBIT -> CAP_EnforceAccountOwnership`.

Enforced by `REPL/tools/_executorenforced.py`, which is `_modulecomplete.py`'s check 7: a module's
turn is not done while it holds an executor nobody proves.

### Talos is where the two paths diverge

| | module signature | Talos wrapper |
|---|---|---|
| **`C_`** | `(patron executor …)` | passes the **caller's** patron through — customness preserved |
| **`A_`** | `(patron executor …)` | takes **no patron**; supplies `GASLESS-PATRON` itself |

An `A_` is therefore gasless **not because it skips collection**. Its collection runs exactly as a
`C_`'s does — it is simply served by the one account `IGNIS::C_Collect` exempts. *The path is
preserved, not removed.* A Talos `A_` variant with caller-chosen customness could be written; we
deliberately do not, which is precisely why `patron` disappears from the wrapper's signature.

**Consequence for Talos:** whatever permissions the gasless patron needs in order to satisfy each
`A_`'s gates must be granted **in Talos**. The capability that proves the gasless patron's
ownership is the same capability that proves the admin gating — one mechanism, two jobs.

### PATRONLESS ≠ GASLESS (owner correction, 2026-09-20)

These are two different things and conflating them produces wrong signatures:

| | meaning |
|---|---|
| **gasless** | a patron IS definable and present; the **gasless patron** is supplied, so collection runs and collects zero. The path exists. |
| **patronless** | **no patron is needed at all** — there is no patron *at that moment*. The parameter must NOT be added. |

**Account deployment is patronless BY DESIGN.** `C_DeploySmartAccount` / `A_DeployStandardAccount`
create the account; there is nobody to pay yet, because the payer is what is being made. In these
functions **the account being deployed IS the executor** — it is the subject of its own creation.

```pact
(defun C_DeploySmartAccount (executor:string guard:guard stoa:string sovereign:string public:string))
;;                           ^^^^^^^^ the account being deployed. NO patron.
```

**The IGNIS source functions are the same shape** — sublimate / compress, the operations that
*generate* virtual gas or compress it back to its source. They cannot take a patron because they
are the thing a patron would be paid from. **Round these up explicitly; do not assume the list.**

A function being patronless is a **design fact to be discovered and recorded**, never a default
for "I could not find a patron".

### EXECUTORLESS — the collector primitives (inferred 2026-09-20, NOT an owner ruling)

A third shape, distinct from both patronless and gasless, found while sweeping `02_IGNIS`:

```pact
(defun C_Collect (patron:string input-output-cumulator:object{...}))
(defun STOA|C_Collect (sender:string amount:decimal))
```

These **are** the collection. Charging the named account is their entire job, so there is no
separate actor to name — an executor here would be a second word for the same account. They keep
`patron` and take no executor.

Two consequences:
- the `STOA|C_Collect*` family's `sender` / `payer` **is the patron** and should be renamed to it —
  the current names read like a transfer's sender, which is exactly what they are not;
- `IGNIS::C_TransferDalosFuel` is the odd one out in this file: it is a genuine **transfer** of the
  gas source, so it is patronless with `sender` = executor and `receiver` = executee.

**SUPERSEDED 2026-09-21 — and the category is gone twice over.** It was an engineering inference,
never an owner ruling, and the owner has now ruled the other way: *every* `A_`/`C_` names an
executor, no exceptions (see the attribution rule above). It is moot in any case, because the
functions it described **were reclassified out of the `A_`/`C_` band entirely** on 2026-09-20 —
`C_Collect` and the `STOA|C_Collect*` family became `XE_CollectIgnis` / `XE_CollectStoa` /
`XB_Collect*` behind `P|UEV_IMC`, and an `X_` is outside this canon to begin with.

Both routes reach the same place, which is worth noticing: a category invented to explain functions
that did not fit their own prefix was describing **a naming error, not a shape**. `EXECUTORLESS` is
kept as an empty tombstone in `_executorplan.py` so the name cannot be quietly revived; the section
is kept here for the same reason. Contrast `PATRONLESS`, which IS an owner ruling and IS a real
shape — there genuinely is no payer at the moment an account is deployed or IGNIS is created.

### EXECUTEE IS RARE

Observably it appears **only in transfer functions** (`patron sender receiver` → patron / executor
/ executee). Do not go looking for a third role elsewhere; if one seems to appear, check the body
before promoting a parameter to third position.

### `P|` POLICY FUNCTIONS ARE EXEMPT (owner ruling, 2026-09-20)

Anything denominated `P|` — `P|A_Define`, `P|A_Add`, `P|A_AddIMP`, … — is **out of scope for this
canon and must be left exactly as it is**. They are not client functions. They are **setup**
functions with admin characteristics: deploy-time policy and inter-module-guard registration, run
by the admin, with special permissions.

That is what the `P|` denomination exists to signal, and it is why the exemption is safe to state
as a blanket rule rather than a per-function judgement: the prefix already carries the meaning.
`P|A_Define` takes no parameters at all — there is nothing to pay for and nobody to act upon.

**126 functions.** A tool that counts them as non-conforming is measuring the wrong surface.

### `sender` / `receiver` → `executor` / `executee` (owner ruling, 2026-09-21)

**In an ENTRYPOINT signature, wherever the pair `sender` / `receiver` appears, they become
`executor` / `executee`.** A transfer is the canonical three-role case and it is named like one:

```pact
(defun C_Transfer (patron:string executor:string executee:string id:string ...))
```

**Internal functions and capabilities KEEP `sender` / `receiver`.** Parameter names are local, and
those layers are where the domain meaning belongs — `DPOF|C>TRANSFER` still enforces ownership of
its `sender`, `XI_Transfer` still moves from `sender` to `receiver`. Only the client-facing
signature adopts the role vocabulary, because that is the surface the canon exists to make
readable without reading.

This settles the one sub-question left open when the canon was written. The canon's own worked
example shows `(C_Transfer patron sender receiver amount method)` with the roles annotated
beneath, while its Naming section lists `sender` among the bespoke names that "all become
`executor`". The example was illustrating POSITION, not endorsing the names.

Applies to every transfer surface: TFT, DPTF, DPOF, DPDC-T.

### Naming

The executor is **usually the second parameter after the patron**, and across this codebase it has
been given a different bespoke name almost every time: `kickstarter`, `curler`, `coiler`, `fueler`,
`swaper`, `sender`, `owner-konto`, `injector`, `collector`, `account`. **All of them become
`executor`.** A function that has no executor parameter gains one.

### Why "always two ownerships"

1. **`patron`** — proven by the collection path itself.
2. **`executor`** — proven directly, or indirectly through a derived-owner gate; the indirect
   route is only acceptable if it is *written down in the function*.
3. **`executee`** — proven when the operation's own rules demand it, documented per function.

A function that cannot state where its executor's ownership is proven does not satisfy this canon,
even if it happens to be safe.

### ADMIN OPS HAVE AN EXECUTOR TOO — the corollary, worked through (owner ruling, 2026-09-21)

*A special case of the attribution rule above, kept because it is where the question first came up
and because "it only flips a boolean" is the most tempting place to skip the executor.*

**An `A_` that merely toggles a switch still takes an `executor`, and that executor is the Ouronet
account performing the execution** — enforced directly, *in addition to* whatever key or guard the
operation already requires. The two checks are separate and both run:

- the **governing key/guard** answers *may this be done at all?*
- the **executor's ownership** answers *who did it?*

Any account may be the executor, provided the transaction also satisfies the governing check. So
this adds no authority — anyone who can pass the admin gate could pass it under any executor name
— and that is the point: **it costs nothing and it buys an audit trail.** "The dispo was cleared"
becomes "account X cleared it", on-chain, in the event.

The alternative, an admin op with no executor, is indistinguishable in the ledger from any other
admin op: the only identity recorded is a key that several people may hold and that says nothing
about which of them acted.

### Self / foreign entrypoint pairs (owner ruling, 2026-09-21)

When the core takes `(patron executor executee)` but the overwhelmingly common case is
`executor = executee`, Talos exposes **two named doors over the one core function**:

```pact
(defun MOD|C_DoThing        (patron:string executor:string))                      ;; self
(defun MOD|C_DoThingForeign (patron:string executor:string executee:string))      ;; delegated
```

The self door passes the executor twice. The reason to split rather than make every caller write
the same account twice is that **a two-argument call cannot be got wrong the way a three-argument
call can** — and the self case is the one real users make.

The foreign door **grants no authority the self door does not**: both ownerships are enforced, so
anyone able to sign for the executee could simply have been the executor. What it adds is the
audit trail, exactly as in the admin ruling above. Its use case is narrow and worth writing into
the `@doc` when you build one — the owner's was *"friend is stranded, left me his ownership, and
wants me to clear it for him, he can't have access to internet."*

Applied first to `TFT::C_ClearDispo` → `DPTF|C_ClearDispo` / `DPTF|C_ClearDispoForeign`.

**Do not reach for this pair by default.** It is right when the two roles are genuinely the same
account almost always; it is wrong when they are usually different, where one three-role
entrypoint is clearer than two.

## 3. Migration mapping (old → new)

The heavy-read letter changed from `D` (which collided with `D`=Data in `UDC_`, and was not
mnemonic) to **`H` = Heavy**; the key/auxiliary role letters moved to **lowercase**. Rename is a
mechanical, prefix-anchored find/replace. Colour **both spellings the same** until the rename lands.

| Old | New | Reason |
|-----|-----|--------|
| `URD_`   | `URH_`   | `D`→`H` (Heavy); frees `D` to mean only Data |
| `URDC_`  | `URHC_`  | same |
| `URDX_`  | `URHx_`  | `D`→`H`; auxiliary marker → lowercase |
| `URDCX_` | `URHCx_` | same |
| `UCK_`   | `UCk_`   | Key role marker → lowercase |
| `UCX_`   | `UCx_`   | auxiliary marker → lowercase |
| `URCX_`  | `URCx_`  | auxiliary marker → lowercase |
| `UDCX_`  | `UDCx_`  | auxiliary marker → lowercase |

**Reclassify while renaming:** any `URCX_` / `UCX_` that does **no** table read is pure compute →
it becomes **`UCx_`**, not `URCx_` (e.g. `URCX_StakeEqualNativeUnitRawWeight` → `UCx_…`).

---

## 4. Colour families (for the highlighting agent)

Ten semantic families; related prefixes share a hue. `…x` / `…k` variants take the **same hue** as
their base, optionally **dimmed / desaturated / italic** to signal "specialization / auxiliary."

| Family | Prefixes | Intent of the colour |
|--------|----------|----------------------|
| **COMPUTE**    | `UC_ UCk_ UCx_` | cheap, pure, side-effect-free — calm/neutral |
| **READ**       | `UR_ URC_ URCx_ URU_` | bounded point reads — safe read hue |
| ~~**CAP-INSTALL**~~ | *removed → `CAP_`* | Folded into **ENFORCE** on 2026-08-31 — the cap-installing helper uses `CAP_` and never warranted its own hue (extremely rare). |
| **COST**       | `URCi_` | the IGNIS **cost layer** — leaf/composer cumulator readers that billing and preview share; its own "money" hue (e.g. gold), distinct from the HEAVY-READ warning |
| **HEAVY-READ ⚠** | `URH_ URHx_ URHC_ URHCx_` | **scan / expensive — must flinch**; off-path only (warning hue: amber/orange) |
| **ENFORCE**    | `UEV_ CAP_` | can abort the tx — alert hue (red family) |
| **CONSTRUCT**  | `UDC_ UDCx_` | object builders |
| **CONSTANT**   | `CT_` | constant accessors — muted |
| **WRITE**      | `WI_ WU_ WU2_ WU3_ WU4_ WW_` | persistence — distinct write hue |
| **RECIPE**     | `AU_ A_ AA_ Ap_ AAp_ C_ CC_ Cp_ CCp_` | client/admin entrypoints — strong/bold |
| **PROTECTED**  | `XI_ XE_ XB_` | protected orchestration — distinct band |
| **STRUCTURAL** | `GOV GOV\|* P\|* SECURE UEV_IMC` | standardized boilerplate — dim/grey |

---

## 5. Interface-membership rule

A module's interface is its **cross-module contract**. Because callers reach a module through a
typed reference (`ref-M:module{SomeInterface}` → `ref-M::fn`), **only functions declared in the
interface are callable from outside the module.** Therefore:

> **Every function is declared in the module's interface — EXCEPT the four kinds below, which are
> module-internal and must NOT appear in the interface:**
>
> 1. **`…x` auxiliaries** (`UCx_`, `URCx_`, `URHCx_`, `UDCx_`) — private helpers of the function above them.
> 2. **`W…` writers** (`WI_`, `WU_`, `WU2/3/4_`, `WW_`) — raw persistence, only ever called inside the module.
> 3. **`XI_`** — internal-only protected orchestration.
> 4. **Any function returning `object{Schema}` where `Schema` is defined in the *module* (not the interface)** —
>    a hard Pact load-order constraint: the interface loads before the module's schemas exist, so such a
>    return type cannot be declared there. (Ouronet keeps schemas in modules, so these stay module-only.)
>
> **Corollary — these MUST appear in the interface** (they are reachable from outside):
> `XE_` and `XB_` (external / both), `C_` / `CC_` / `A_` recipes, and all unprotected readers/validators/
> constructors/compute (`UR_`, `URC_`, `URH_`, `URHC_`, `UEV_`, `CAP_`, `UDC_`, `UC_`, `UCk_`)
> **unless** they hit exclusion #4 (module-schema return). (The cap-installing helper — formerly `URCcap_`,
> now a `CAP_` — is client-facing, the UI calls it to install the payment caps, so it is always
> interface-declared.)

So an `XE_`/`XB_` missing from the interface is a **bug** (it's callable from outside but undeclared);
a `URH_` reader used by the UI/another module belongs in the interface (subject to #4); a `URH_` reader
used only inside its own module does not.

**OWNER RULING, 2026-10-12 — this rule is MANDATORY, not a style preference, and the hedging
language elsewhere in this project's docs ("interfaces carry *nearly*/*almost* the full public
API") is WRONG and is being corrected wherever it appears (`CLAUDE.md`, `StoicSyntax.md`,
`MODULE_ARCHITECTURE.md`).** The owner's words, verbatim: *"it was agreed upon that all user
functions must sit in the module's interface by default, as a glossary of all the user/client
functions said module employs. So if you added new ones, or modified existing ones, the rule is
the module's interface must list them all, and that goes for all other such function types that
appear in the module's interface."*

This SUPERSEDES the conclusion (not the finding) of
`OuronetInformational/memories/2026-08-29-modref-interface-semantics.md`. That memory's empirical
result stands and is still true: Pact does not require interface membership for a modref call to
load or run — `module{Iface}` only enforces that the concrete module implements `Iface`'s
*declared* members, and calling an undeclared-but-present member works fine. What does NOT stand
is the policy drawn from it ("declare for enumeration convenience, NOT as a correctness
requirement" — read, in practice, as "therefore optional"). The reason the rule exists was never
about what Pact will run; it is that the interface is meant to be **the one place a reader can see
a module's whole callable surface without reading the module body** — and an undeclared function
breaks that promise regardless of whether Pact itself notices.

**Practical consequence: `REPL/tools/_modref.py`'s "Class A — implemented, not interface-declared"
is NOT "convention, not a defect."** It is exactly the gap this ruling closes. Measured
2026-10-12, before any fix: **30 such gaps**, concentrated in `AQP-FVT` (7), `TS02-C3` (12),
`AQP-POOL` (5), `AQP-BOOT` (4, citizen), `DSP` (1, citizen) and one pre-existing Stage-1 outlier,
`SWPI` (1, `A_RebuildGraph`, undeclared since before PureV2 and never caught because no tool
treated it as fatal). See `OuronetInformational/HANDOFFS/HANDOFF-interface-membership-sweep.md`
for the full worklist, the cascade each fix implies, and progress.

---

## 5.1 Canonical module structure & ORDER (and interface mirror)

**There is NO load-order constraint inside a module.** Pact resolves every intra-module reference
regardless of definition order, so a module's contents are ordered **purely by the canonical scheme
below** — the colour/strength order — never forced by dependency. The single exception is a genuine
*definition* dependency (a `defconst` that calls a `CT_` const-helper defun needs it defined *above*),
which lives in region 3 and takes precedence there. Everywhere else the order is free, so we **fix** it —
giving every module (and interface) one identical, deterministic shape.

**A module has FIVE code regions, in this order:**

1. **Governance** — the module governance capability (`GOV`) and its keyset/keys.
2. **Policy** — policy capabilities + policy-registry functions (`P|*`; the IMC guard registry).
3. **Schemas · tables · constants** — `defschema`, `deftable`, `defconst`; a `CT_` const-helper defun
   feeding a `defconst` stays here, directly **above** the const that uses it.
4. **Capabilities** — in bands **C1 → C2 → C3 → C4** (§5.2).
5. **Functions** — the prefixed functions, in the **canonical function order** (§5.1.1).

### 5.1.1 Canonical function order (region 5)

The seven classes in build order; **within each class strongest → lightest** (bold lead ▸ shades ▸
`…x` aux *italic* ▸ cost accent). This is exactly the colour order (§4/§6) **and** the write order:

| # | Class | Prefixes, in order |
|---|-------|--------------------|
| 1 | **Construct**     | `UDC_` · `UDCx_` |
| 2 | **Compute**       | `UC_` · `UCk_` · `UCv_` · `UCx_` · `UCkx_` |
| 3 | **Read**          | `URH_` · `URHC_` · `URHx_` · `URHCx_` · `UR_` · `URv_` · `URC_` · `URU_` · `URCv_` · `URCx_` · `URCi_` |
| 4 | **Validate**      | `UEV_` · `CAP_` |
| 5 | **Write**         | `WW_` · `WU_` · `WU2_` · `WU3_` · `WU4_` · `WI_` |
| 6 | **Aux/Protected** | `XI_` · `XE_` · `XB_` |
| 7 | **User**          | `AU_` · `A_` · `AA_` · `Ap_` · `AAp_` · `C_` · `CC_` · `Cp_` · `CCp_` |

Each `…x` auxiliary still sits **directly beneath the function it serves** (§1 positioning) — that
gluing wins over the class-internal rank when a concrete aux would otherwise float up to the class list.

### 5.1.2 Interface mirror

The interface observes the **same region order**, with these differences:

- **No region 1 (Governance)** and **no region 2 (Policy)**.
- **Region 3** — schemas + constants may appear, but **never `deftable`** (tables are module-only).
- **Region 4** — capabilities may appear (those that are part of the cross-module contract).
- **Region 5** — functions may appear in the canonical order, **minus the four excluded kinds** (§5:
  `…x` auxiliaries, `W…` writers, `XI_`, and any `object{module-schema}`-returning function).

So the interface's function order is the §5.1.1 order with exclusions dropped:
`UDC → UC/UCk/UCv → URH/URHC → UR/URC/URU/URCv/URCi → UEV/CAP → XE/XB → A…/C…`.

### 5.2 Capability bands (region 4)

Capabilities are written in four bands, in order **C1 → C2 → C3 → C4**, each with a **metallic** colour:

- **C1 — true / simple → bronze.** `true`-only capabilities (trivial/unconditional), **and** capabilities
  that compose **only** other simple-`true` capabilities.
- **C2 — custom, non-composing → silver.** Non-simple capabilities with their own custom body (enforce /
  reads / guards) that **compose no other capability**.
- **C3 — custom, composing → silver.** Non-simple capabilities that **also compose** other capabilities.
- **C4 — ownership / governance → gold.** Capabilities that prove **ownership or governance** of something
  (account-ownership, admin / governance authority) — the heaviest "authority" smell, so it sorts **last**.

> **Reorder (2026-08-31).** C3 and C4 swapped from the initial listing: **composed** caps are now **C3**
> (silver, grouped with C2), and **ownership / governance** caps are **C4** (gold), so the authority band
> closes the capability region. Colour: **C1 bronze · C2/C3 silver · C4 gold — all metallic** (rendered as
> a gradient-clipped brushed-metal sheen, distinct from the neutral silver used for type annotations).

**Colour rule — only GOLD needs a marker; bronze and silver are inferred.** You can't tell an ownership cap from
a plain custom cap by its body, so **gold** is the one band that must be declared. Everything else follows from the
body. Precedence, top to bottom:

1. **`true`-only body → BRONZE — and this WINS over everything below.** A `(defcap X (…) true)` whose body is the
   literal `true`, checked **after stripping `@doc`/`@model`/`@managed`/`@event` metadata and the arg list** — so
   `(defcap X () @doc "…" true)` is still bronze (the `@doc` must not hide the `true`). **Also bronze:** a cap whose
   body does nothing but `compose-capability` other **bronze** caps — composing only simple/`true` caps is still
   simple (resolved to a **fixpoint**). (A cap whose body *calls* a real function — e.g.
   `(CAP_EnforceAccountOwnership account)` — is **not** trivial.) **Bronze is strictly highest priority: a
   simple/`true` cap stays bronze EVEN inside the `;;{C4}` or the GOVERNANCE region — it does NOT go gold.**
2. **GOLD — *only if not bronze by rule 1* — when EITHER:** the cap is under `;;{C4}` (the region-4 authority
   cap sub-block), **OR** it is a **`GOV`-named capability inside the GOVERNANCE region** (any `;;{Gx}` marker).
   A non-trivial governance cap *is* authority, so a `GOV` / `GOV|…` cap in the governance block with real logic
   (or that composes a non-trivial cap) is GOLD — declared by placement + the `GOV` prefix, not inferable from
   the body alone.
3. **Anything else → SILVER** — a non-`true` cap that isn't a pure compose-of-bronze and is neither under
   `;;{C4}` nor a `GOV` cap in the governance region (e.g. a custom C2/C3 cap, or a **non-`GOV`** cap that
   happens to sit in the governance block).

So the **`;;{C1}` / `;;{C2}` / `;;{C3}` markers organise the file but do NOT drive the colour** — a C1 block holds
true caps (→ bronze) but a non-true cap sitting there is silver; C2/C3 are silver by construction.

> **Amendment (2026-09-02).** Bronze is now resolved to a **fixpoint FIRST**, then gold/silver are assigned to what
> remains. Three corrections, all so a *simple* cap can never masquerade as authority: (a) the literal-`true` test
> **ignores `@doc`/`@model`/`@managed`/`@event` metadata + the arg list** (an `@doc`'d true cap was wrongly
> rendering **gold** in the governance block — the reported bug); (b) bronze is **transitive** — a cap that only
> `compose-capability`s bronze caps is itself bronze; (c) bronze takes **strict precedence over the gold marker**
> (a `true`/simple cap under `;;{G2}`/`;;{C4}` stays bronze). The classifier now reads three signals: *does the body
> reduce to `true`?* · *does it only compose bronze caps?* · *(only if neither) is it under `;;{C4}`/`;;{G2}`?*

> **Amendment (2026-09-02b).** Governance-cap gold is **rule-based, not marker-number-based**: a **`GOV`-named**
> cap **inside the GOVERNANCE region** (under any `;;{Gx}` marker) that is **not** bronze (not trivial-`true`,
> not a pure compose-of-trivial) is **GOLD** — a non-trivial governance capability *is* authority. This fixes
> governance caps like `GOV|DALOS_ADMIN` / `GOV|GAP` / `GOV|MIGRATE`, which were mislabelled **silver**. A
> **non-`GOV`** cap in the block (or a custom cap outside `{C4}`) stays SILVER; trivial / compose-of-trivial
> stays BRONZE. So the two gold triggers the classifier now reads are: **`;;{C4}`**, or **(`GOV`-name ∧ inside
> the `;;{Gx}` GOVERNANCE region)**. (Supersedes the earlier "governance `;;{G2}` → gold" — gov caps are `;;{G4}`
> now anyway, per §7.2, and gold is driven by the GOV-name + region rule, not the marker number.)

### 5.2.1 The GOVERNANCE region (`;;GOVERNANCE`, sub-blocks G1–G3)

> **Superseded by §7.2 (G1..G5): `G1` constants · `G2` schemas · `G3` tables · `G4` capabilities · `G5`
> functions.** Governance **capabilities** are now `;;{G4}` (not `{G2}`), and they are **gold** by the rule in
> §5.2 (a `GOV`-named non-bronze cap in the GOVERNANCE region), not by the marker number. The table below is
> the historical 3-sub-block layout — keep for reference; follow §7.2.

The governance region at the top of a module has three marked sub-blocks:

| Marker | Contents | Colour |
|---|---|---|
| `;;{G1}` | governance **constants** (`defconst GOV\|…`) | **grey + BOLD** (grey like other constants, but bolded) |
| `;;{G2}` | governance **capabilities** | **gold** — *except* a true/simple one, which is **bronze** (the priority rule) |
| `;;{G3}` | governance **defuns** (all `GOV`-prefixed) | **grey** (STRUCTURAL — unchanged; correct as-is) |

Policy sub-blocks (`;;{P1}…{P4}`) and the schema/table/const blocks (`;;{1}…{3}`) mark regions the same way but
carry no cap band — a cap under them (rare) falls back to silver.

### 5.2.2 Foreign & uncategorisable → BLACK

Some names are pulled in from **other modules** (via a mod-ref, `ref-X::member`) or otherwise **don't follow
StoicSyntax** and can't be categorised. This module cannot know their band or nature, so they render **neutral
BLACK** — a **charcoal medallion with LIGHT text** (visible, but unmistakably "not one of ours"):

- **Foreign CAPABILITY** — a cap installed/required from another module, e.g. `install-capability
  (ref-coin::TRANSFER …)` → **black ANGLED medallion**. Angled because it *is* a capability; black because from
  outside we cannot know whether it is C1–C4 or what state it's in.
- **Foreign / non-conforming FUNCTION** — a call that matches no StoicSyntax prefix and is no Pact built-in, e.g.
  `ref-coin::get-balance`, `ref-coin::transfer` → **black ROUNDED medallion** (a pill, *not* plain text, so the
  "uncategorised / from outside" flag is impossible to miss). It's black because it doesn't follow the syntax —
  not merely because it's external.

Detection: after a `ref-X::member` split (`::` left default, §5), if the member matches **no** prefix **and** is
no built-in → it's foreign. **ALL-CAPS letters = a capability** (Pact convention: `TRANSFER`/`MINT`/`ROTATE`),
otherwise a **function**. Rare in practice — StoicSyntax modules are still recognised by prefix across the `::`
(e.g. `ref-U|ATS::UDC_Elite` stays yellow); only truly foreign/generic names (the `coin` interface, etc.) go black.

### 5.3 Body-statement order (deterministic when order is free)

Inside any body — a capability **or** a function — when the statements are **order-independent**, order them:

1. **Pact built-ins** first (`enforce`, `enforce-guard`, `at`, `read`, `map`, `fold`, …).
2. **Cross-module (mod-ref) calls** next — from the **most distant** module (deepest in the dependency
   stack) **up to the closest** (the module just below the one we are in).
3. **Same-module functions** last — in the **canonical function order** (§5.1.1).

A genuine data dependency **takes precedence** — this rule only fixes order when it is otherwise free,
making the written structure exact and deterministic across the whole codebase.

> **Amendment (2026-08-31).** Supersedes the prior bottom-up ordering: (a) a module is now defined as the
> five regions above; (b) **Construct (`UDC_`) now LEADS the function region** (was late, after `CAP_`),
> per the 7-class colour/build order; (c) "no intra-module load-order constraint" is made explicit —
> functions are ordered by canon, not dependency; (d) capability bands **C1–C4** and the **body-statement
> order** are now specified (they were referenced but undefined). The earlier worked reference
> `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_MTX-AQP.pact` predates the Construct-first order.

### 5.4 The block-marker skeleton (the full canonical layout)

Every module and interface is partitioned by **marker comments** — the machine-readable skeleton the sweep +
colouring agents read. Two forms:

- **Region header** — an ALL-CAPS comment: `;;GOVERNANCE`, `;;POLICY`, `;;SCHEMAS-TABLES-CONSTANTS`,
  `;;CAPABILITIES`, `;;FUNCTIONS`.
- **Sub-block marker** — a braced tag: `;;{G1}`, `;;{C4}`, `;;{F3}`, `;;{2}` … one per sub-block, in order.

**Canonical MODULE skeleton** (regions top-to-bottom; sub-blocks in the order shown):

```
(module NAME GOV
  ;;GOVERNANCE                     — the module's own governance, self-contained
    ;;{G1}   governance CONSTANTS   (defconst GOV|…)            → grey + BOLD
    ;;{G2}   governance CAPS        (defcap  GOV|…)             → gold  (bronze if a `true` body)
    ;;{G3}   governance DEFUNS      (defun   GOV|…)             → grey  (STRUCTURAL)
  ;;POLICY                          — IMC policy registry (present when the module has policies)
    ;;{P1}   policy capabilities · ;;{P2} policy tables (P|…) · ;;{P3} … · ;;{P4} policy consts + defuns (P|…)
  ;;SCHEMAS-TABLES-CONSTANTS
    ;;{1}    defschema …            → schemas
    ;;{2}    deftable  …            → tables            (interface: OMIT — tables are module-only)
    ;;{3}    defconst … + CT_ const-helper defuns
  ;;CAPABILITIES                    — bands, in order C1 → C2 → C3 → C4 (colour rule in §5.2)
    ;;{C1}  simple/true             ;;{C2} custom non-composing   ;;{C3} custom composing   ;;{C4} ownership/gov
  ;;FUNCTIONS                       — the prefixed functions, in the CANONICAL 7-class order (§5.1.1)
    ;;{F1} Construct [UDC]  · ;;{F2} Compute [UC] · ;;{F3} Read [UR/URC/URH/URCi] · ;;{F4} Validate [UEV/CAP]
    ;;{F5} Write [W]        · ;;{F6} Aux/Protected [X]  (sub-tiers X-A, X-C, X-<Table>) · ;;{F7} User [A] · ;;{F8} User [C]
)
```

**Ordering, at three scales** (all deterministic — see §5.1's "no intra-module load-order constraint"):
1. **Blocks** — the region + sub-block order above (Governance → Policy → Schemas/Tables/Consts → Capabilities →
   Functions; and within each, the sub-markers in the listed order).
2. **Within a block** — functions follow the **7-class order** (§5.1.1: Construct→Compute→Read→Validate→Write→
   Aux/Protected→User); each `…x` auxiliary sits directly beneath the function it serves (§1); capabilities go
   C1→C4; recipes by weight then mode (§2 recipe-axes).
3. **Within a prefix family** — strongest → lightest (bold lead ▸ shades ▸ aux italic ▸ cost), the exact 1–37
   sequence in §5.1.1 / §6.

**Canonical INTERFACE skeleton** — the same order, dropping what interfaces can't hold (§5.1.2): **no**
`;;GOVERNANCE`, **no** `;;POLICY`, **no** `;;{2}` tables; keeps `;;SCHEMAS-TABLES-CONSTANTS` (schemas + consts
only), `;;CAPABILITIES` (the ones in the contract), and `;;FUNCTIONS` **minus** the four excluded kinds (`…x`
aux, `W…` writers, `XI_`, and any `object{module-schema}` return).

> **Marker note (2026-08-31).** The `;;{Cx}`/`;;{Gx}`/`;;{Fx}`/`;;{Px}`/`;;{n}` markers are the source of truth
> the agents read: the **cap classifier** needs only `;;{C4}` and `;;{G2}` (gold — §5.2), the **G1** marker drives
> the bold-grey governance constants, and the **region order** drives the sweep. A real module's markers may be in
> a pre-sweep order (e.g. DALOS today lists functions `UR→URC→UEV→UDC→CAP→A→C→X→AUP`); the sweep re-lays them into
> the canonical order above, and the colourer is order-independent so it renders correctly either way.

---

**Two hard rules the colour should reinforce:**
1. **HEAVY-READ must be visually loud** — its entire reason to exist as a separate class is so a
   reviewer instantly sees a scan and checks it is **off the execution path** (never called from a
   `defcap` / `C_` / `X` / writer). Amber/orange, not a quiet blue.
2. **`…x` auxiliaries stay in their base family's hue** (dimmed) — they are not a new colour; they
   are "the helper of the coloured thing right above me."

---

## 6. Flat prefix index (hand-off list for the highlighter)

Every function/cap prefix, grouped by colour family. `_` marks the class boundary; `|` scopes and
module/table names are **not** prefixes (colour the class token, not the scope). Match **longest prefix
first** (e.g. `URHC_` before `URH_`, `URCi_` before `URC_` before `UR_`, `CC_` before `C_`, `AAp_` before `AA_`).

| Family | Prefixes (match longest-first) |
|--------|--------------------------------|
| **COMPUTE**      | `UCkx_` `UCk_` `UCx_` `UCv_` `UC_` |
| **READ**         | `URCx_` `URCv_` `URC_` `URU_` `URv_` `UR_` |
| ~~**CAP-INSTALL**~~  | *removed 2026-08-31 → `CAP_`* (folds into ENFORCE) |
| **COST**         | `URCi_` |
| **HEAVY-READ ⚠** | `URHCx_` `URHC_` `URHx_` `URH_` |
| **ENFORCE**      | `UEV_IMC` (structural, see below) · `UEV_` `CAP_` |
| **CONSTRUCT**    | `UDCx_` `UDC_` |
| **CONSTANT**     | `CT_` |
| **WRITE**        | `WI_` `WU4_` `WU3_` `WU2_` `WU_` `WW_` · `UM_` (migrate-on-read, §7.19) |
| **RECIPE**       | `AAp_` `AA_` `Ap_` `AU_` `A_` · `CCp_` `CC_` `Cp_` `C_` |
| **PROTECTED**    | `XI_` `XE_` `XB_` |
| **STRUCTURAL**   | `GOV` `GOV\|` `P\|` `SECURE` `UEV_IMC` |

**Lowercase specialization markers** (appended to a class, take the base hue, usually dimmed — except
`i`): `k` key-build · `x` auxiliary · `v` intrinsic-validating · ~~`cap`~~ **retired 2026-08-31 → use `CAP_`**
(ENFORCE) · `i` **IGNIS-cost-emitting (own COST hue)** · `p` Hydra-parallel-slice (on recipes) ·
doubled base letter (`CC`/`AA`) = heavy.

---

## §7. Canonical module skeleton — FULL settle (amendment 2026-09-02)

**Authoritative.** Supersedes the partial schemes in §5.1/§5.2/§5.2.1/§5.4 where they differ.
Source: `docs/STOICSYNTAX-MODULE-MARKERS-HANDOFF.md`. The empty-block start-point template is
[`canon.pact`](canon.pact). The highlighter reads these markers + composition — **markers are syntax, not decoration.**

### 7.1 Block order (per logical module UNIT)
A module *file* may hold several *logical units* (`coin` = 3; almost every Ouronet module = 1); a multi-unit
file repeats the whole skeleton once per unit. The optional **`@doc "…"` is the *module's* @doc** — module
metadata in the module header (right after `(module NAME GOV`), **one per logical unit**, sitting before block
`{0}`; it carries **no block marker**. *(The handoff's "per file" was a 1-module-per-file shorthand; it is the module @doc.)*

| # | Block | Contents |
|---|---|---|
| `{0}` | **IMPLEMENTERS** | only `(implements <interface>)` |
| `{#}` | **GASSTATION** | optional · **unnumbered** · rare (DALOS only) · named gas-payer surface · ⟨COLOUR⟩ **all caps GOLD** · omit entirely unless present |
| `{1}` | **GOVERNANCE** | sub-blocks G1..G5, all members `GOV|` |
| `{2}` | **POLICY** | sub-blocks P1..P5, all functions `P|`-led |
| `{3}` | **CST** | 3.1 constants · 3.2 schemas · 3.3 tables |
| `{4}` | **CAPABILITIES** | sub-blocks C1..C4 |
| `{5}` | **FUNCTIONS** | 7 classes, sub-blocks 5.1..5.7 |
| `{6}` | **REPL** | test-only `REPL_*`; **added only when present, DELETED at deploy, NOT in `canon.pact`** (no empty-6 to strip) |

Every block/sub-block is marked **even when empty** (except `{#}` and `{6}`, which are added only when present).

### 7.2 GOVERNANCE G1..G5 — **gov caps move `{G2}`→`{G4}`**
G1 constants (⟨COLOUR⟩ grey+BOLD) · G2 schemas · G3 tables (key-shape comment) · **G4 capabilities**
(⟨COLOUR⟩ GOLD unless bronze by composition; order class-1-first…class-4-last, no `{Cx}` markers in-block) ·
G5 functions (all `GOV|`). G5 **may optionally** carry per-need **custom sub-sub designators** — **arbitrary**
camelCase names, each on its own sub-sub line, present only if the module needs them. DALOS happens to use
`Keys` / `SmartContractNames` / `PublicKey`, but that is **only an example — not a mandatory or fixed set**;
a module may use any names it needs, or none. *This replaces the prior §5.2.1 "G1 const · G2 caps · G3 defuns".*
⟨COLOUR dep⟩ the classifier's gold-gov-cap check moves from `{G2}` to **`{G4}`**.

### 7.3 POLICY P1..P5 — `P|` leads
P1 const · P2 schemas · P3 tables (in use today) · P4 caps (none today) · P5 functions. **Every policy function
is `P|`-first then the normal StoicSyntax name**: `P|UR_IMP`, `P|A_AddIMP`, `P|UEV_IMC`.
- **Rename:** today's `A_P|AddIMP` → **`P|A_AddIMP`** (policy prefix leads); the **policy interface is rewritten** to match.
- ⟨COLOUR dep⟩ **new rule:** filter the leading `P|` (renders grey/structural) and colour the *remainder* by its
  real prefix — same as the `::` split and the `GOV|` grey.

### 7.4 CST — key-shape comments
3.3 tables: on the `deftable` line, a comment giving the **key shape** with `|` as the semantic component
separator: `<component>|<component>|<component>`. The `|` bar is the one canonical separator everywhere
(key shapes, `GOV|`/`P|`, `MODULE|MEMBER`).

### 7.5 CAPABILITIES C1..C4 (composition-based; composition wins over placement)
- **C1 · Trivial — ⟨BRONZE⟩**: body is `true` (metadata `@doc` ignored) **or** composes **only** bronze/C1
  caps (transitive) **with no other logic**. Bronze is resolved to a fixpoint FIRST and **wins even under a `{C4}` marker**.
- **C2 · Simple — silver**: own logic, composes **no** caps.
- **C3 · Composed — silver**: composes **≥1 non-bronze** cap (may compose a C4 cap and **still be C3**).
- **C4 · Ownership — ⟨GOLD⟩**: **non-composing**, body is **ONLY ownership/authority validation** (e.g. just
  `CAP_EnforceAccountOwnership`). A cap that enforces ownership **plus other logic/validation** is **not** C4
  (→ C2 if non-composing, C3 if composing). *Worked example (DALOS): `F>OWNER`,`F>GOV`→C4; `S>ROTATE-OA-SOVEREIGN`
  (CAP_ + extra validators)→C2; `C>DEPLOY-*` (compose SECURE + own logic)→C3; `SECURE`→C1.*
  `GOV|`-named caps sitting in the cap block relocate to the GOVERNANCE block.
- Silver ({C2}/{C3}) is inferred (not colour-bearing); `{C4}` and the GASSTATION block are the gold-bearing markers.

> **Amendment (2026-09-02c) — module-ref-qualified calls count as logic.** A cap that calls a validator/writer
> through a **module reference** — e.g. `(ref-DALOS::CAP_EnforceAccountOwnership ah)` or `(ref-X::UEV_… …)` —
> is doing **real work**; it is **not** trivial. The classifier (`tools/cap_band.py`) now strips an optional
> `word::` qualifier before matching the `CAP_`/`UEV_`/`UR*`/`W*`/`X*` token, so such caps are no longer seen
> as "composes-only-bronze, no logic". Effect: the client-cap idiom **`(compose-capability (SECURE))` + a
> `ref-X::CAP_EnforceAccountOwnership`** is now correctly **C3** (was mis-**C1**) — e.g. `AHU` across DALOS/DPTF/
> DPOF/ATS/SWP/DPDC, `IGNIS|C>DEBIT`/`C>CREDIT`, `ANK|C>UPDATE-*`; and non-composing pure-ownership caps that
> only call `ref-X::CAP_…` (e.g. `CODEX|STOICTAG-DALOS-OWNER`, `PYTHIA|OWNER`) are now correctly **C4**.

### 7.6 FUNCTIONS 5.1..5.7 (build order; strongest→lightest within each)
| Sub | Class | Prefixes (ordered) | Family colour |
|---|---|---|---|
| 5.1 | **Construct** | `CT_` (constant — **leads**, C<U) · `UDC_` · `UDCx_` | yellow |
| 5.2 | **Compute** | `UC_` · `UCk_` · `UCx_`/`UCkx_` | teal |
| 5.3 | **Read** | `UR_` · `URC_` · `URU_` · `URCx_` · `URH_`/`URHC_`(heavy) · `URCi_`(cost) · `INFO_` | tan/amber |
| 5.4 | **Validate** | `UEV_` · `CAP_` (a Validate **function**, not a `{C4}` cap) — **NB** the IMC spine enforce is a POLICY function `P|UEV_IMC` in `{P5}`, **not** here | red |
| 5.5 | **Write** | `WI_` · `WU_`/`WU2_`/`WU3_`/`WU4_` · `WW_` | magenta |
| 5.6 | **Aux/X** | `XI_` · `XE_` · `XB_` | purple |
| 5.7 | **User** | `A_`·`AA_`·`Ap_`·`AAp_`·`AU_` **then** `C_`·`CC_`·`Cp_`·`CCp_` | green |
Class order 1→7 is build order (Construct leads). *This replaces the earlier `{F1..F9}` numbering — functions
are now `{5.1..5.7}`; admin+client are one class (5.7), REPL is block `{6}`.*

### 7.7 Marker glyphs (Placement-Marker Registry)
- **BLOCK**: a rule line `;;<` + `=`×73 + `>` immediately followed by `;;{N}  NAME` (N ∈ `0 # 1 2 3 4 5 6`).
- **SUB-BLOCK**: `;;{tag}  label` — tags `G1..G5` · `P1..P5` · `3.1..3.3` · `C1..C4` · `5.1..5.7`.
- **SUB-SUB (variant / G5 designator)**: `;;  · label` (indented middle-dot; lighter than a sub-block).
- **REPL block `{6}` separator — DELIBERATELY DISTINCT**: an **X-rule** (not the `=` rule) so the strippable
  test block is trivially greppable/wipeable at deploy. Present **only when the block exists**:
  ```
  ;;<XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX>
  ;;{6}  REPL   —   TEST-ONLY · DELETE ON DEPLOY
  ;;<XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX>
  ```
  Deploy strip = delete from the `{6}` X-rule to the module close. Never emitted in `canon.pact`.
- All markers appear in canonical order; the sweep re-lays a file's markers to it.

### 7.8 Colour-bearing markers (keep classifier ↔ canon in lockstep)
`{C4}` (gold caps) · **`{G4}`** (gold gov caps — moved from `{G2}`) · `{G1}` (grey-bold gov constants) ·
the **GASSTATION block** (gold caps) · grey structural **`GOV|`** and **`P|`** prefix filters. Everything else
(`{C1..C3}`, `{P1..P5}`, `{3.1..3.3}`, block/variant separators) is organizational. When marker spellings are
finalized, notify the colouring maintainer so `{G4}` / GASSTATION / `P|`-filter land in the highlighter.

### 7.9 Scope
This pass = **complete rename + reorder + refactor of every Pact module AND interface** to this skeleton
(interfaces mirror the module: implementers, then GOV members, then POLICY, CST, caps, and all functions except
`XI_`/`W*_`, in the same order — and must be **complete**). **REPL test code has no canon** — written however
makes the test work.

### 7.10 Interface location & versioning (amendment 2026-09-02)

**Interfaces are co-located with the modules that use them — the `0_Interfaces/` pool is RETIRED.**

- **Home = first deploy-order implementer.** Each interface lives in the `.pact` file of the **first module
  (in deploy order) that `implements` it**, placed **above** the module form. Since deploy order already
  respects dependencies, the interface then deploys immediately ahead of the first module that needs it —
  self-ordering, nothing to hunt for. (Ex: `OuronetConstantsV*` → `U|CT`'s file; `OuronetDalosV*` → DALOS's
  file; `OuronetPolicyV*` (implemented by ~51 modules) → the earliest module that implements it.)
- **Multiple interfaces in one file** sit in **the order the module defines/uses them**, base-most first
  (interface→interface deps deploy first). Each carries its own `@doc` + the mirror skeleton.
- **Interface mirror** — an interface can't hold `deftable` or function bodies, so it mirrors its module's
  order for the members it *can* declare: constants, schemas, capability signatures, and function signatures —
  **all functions except `XI_` and `W*_`** (plus GOV/policy members, in the same order the module writes them).
  Interfaces must be **complete** (nothing a consumer needs is missing).
- **Deploy size** is measured **per interface** and **per module**, never per source file: if a co-located
  `interface + module` file is too big for one tx, deploy the interface first and the module as a second tx.
- **Retire the pool:** delete the `0_Interfaces/` files; git history preserves old versions.

**Versioning — dual `net:` / `dev:` comment, name = dev version.** Two comment lines sit immediately above
each interface (Kadena interfaces are **immutable**, so a modified interface must deploy under a new name — the
version stays in the name):
```
;; net: v5          ;; live on mainnet  (lags; bumped only when you deploy the update)
;; dev: v5          ;; in this repo      (== net when synced)
(interface OuronetDalosV5  …)            ;; consumers: (module{OuronetDalosV5})
```
- **Synced:** `net: v5` / `dev: v5`, interface `…V5`.
- **On modification:** bump `dev: v6`, rename `…V5 → …V6`, refactor **every** `module{…V5}` consumer to `…V6`
  (deliberate cascade — `dev:` now leads `net:`). `net:` unchanged.
- **On mainnet deploy:** set `net: v6`. Synced again.
- **Pre-first-deploy (today):** `net: —  (undeployed)`; keep each interface's **current** version number as
  `dev:` (V1…V12 as they stand — do **not** reset to V1). The #83 fresh redeploy records `dev:` as the initial `net:`.

### 7.11 Sweep rulings — CT_/gas-station/unprefixed helpers (amendment 2026-09-02)

- **`CT_` = the UDC-constant variant (variant A: keep the spelling).** `CT_` is recognized in canon as a
  **Construct-family constant** (the `c` = constant specialization of UDC). It **leads sub-block `{5.1}`**
  (order: `CT_` → `UDC_` → `UDCx_` — `C` sorts before `U`). No physical rename of the ~186 `CT_` functions /
  `OuronetConstantsV1`. (`defconst` VALUES stay in CST `{3.1}`; `CT_` ACCESSOR functions live in `{5.1}`.)
- **Gas-station `{#}` detection** = a module has a **`GAS_PAYER` capability** and/or a **`create-gas-payer-guard`
  function** (the `stoa-ns.gas-payer-v1` surface). Those two + `CT_VirtualGasData` form the `{#}` block;
  `create-gas-payer-guard` keeps its interface-mandated name. Only DALOS has one today.
- **Unprefixed scoped helpers → canonical prefixes** (reclassified this sweep):
  `‹MOD›|Info` (DALOS/LIQUID/SWP/SPARK/SNAKES/CUSTODIANS/KPAY/STOAICO) → **`CT_Info`** (constant info-key);
  `EmptyDispo` → **`UDC_EmptyDispo`**; `DALOS|EmptyOutputCumulatorV2` → **`UDC_EmptyOutputCumulatorV2`**
  (drop the DALOS scope — generic constructor in IGNIS); `DALOS|VirtualGasData` → **`CT_VirtualGasData`**
  ({#} gas block); `TALOS|Gassless` → **`URC_Gassless`**.

### 7.12 Interface markers (amendment 2026-09-02)
Interfaces carry the **same block-marker skeleton** as modules, minus the blocks
they can't hold: **no `{0}` implementers, no `{#}` gasstation, no `{6}` REPL, no
tables/bodies**. They mirror the module's order for what they *can* declare —
constants `{3.1}` · schemas `{3.2}`/`{G2}`/`{P2}` · cap signatures `{4}` ·
function signatures `{5.1..5.7}` (and `{G5}`/`{P5}`). Notably **`CAP_` is a Validate
FUNCTION → `{5.4}` with the `UEV_`s** (the old separate `[CAP]` group is gone). The
skeleton emitter (`tools/skeleton_emit.py`) sweeps `(interface …)` blocks the same
way it sweeps `(module …)`.

> **Amendment (2026-09-02c) — tables cannot exist in an interface.** An interface may declare **constants,
> schemas, capability headers, and function headers** — **never a `deftable`**. The emitter keeps the table
> sub-block markers (`{G3}` / `{3.3}` / `{P3}`) in interfaces for structural parallelism but annotates them
> `⟨cannot exist in an interface⟩` so the reader knows the slot can never hold a form. Module table blocks are
> left unannotated (tables are allowed there).

### 7.13 Enforcement & authoring (Phase 7 — the drift gate)

> **CORRECTED 2026-09-15 — this section called `tools/gate.sh` "the hard gate", and it is not.**
> The hard gate is **`python3 REPL/tools/_gate.py`**: 86 entrypoints, 21,519 assertions, plus the
> fatal static checks (`_figuresync`, `_pricesync`, `_toolpaths`, `_prefixsync`, `_conformance`,
> `_heavy`). `tools/gate.sh` runs `canon_check` and **`Z.repl`** — and `CLAUDE.md` says outright
> that *"`Z.repl` is the fast path, not the gate"*, since it skips `[6.1]_Cumulator.repl`'s 75
> leg-level pricing assertions among others. Two live documents each named a different thing "the
> hard gate", and the weaker one was the one being pointed at.
>
> Measured on 2026-09-15: **`tools/hooks/pre-commit` was not installed** in `.git/hooks`, so the
> canon check had never run on a commit; and `canon_check.py` **failed on 21 files**. Six of those
> were not drift at all — the classifier's `FN_CLASS` did not know `URv_`/`XIv_`/`XBv_`, the same
> variant-prefix blind spot that hid five ops from the price-sheet generator on the same day. With
> the vocabulary corrected, **15 files remain genuinely non-canonical** (mostly `defconst`
> placement), listed in `Audit/records/DEFECT-LEDGER.md`. `REPL/tools/_prefixsync.py --check`, now
> fatal in the gate, stops the vocabulary falling behind again.

Canon is now **self-enforcing** so future work can't silently drift (no re-sweep needed):
- **`tools/skeleton_emit.py`** — the *fixer*: re-lays any module/interface into canonical form.
  **WARNING (measured 2026-09-15): it is LOSSY for comments.** Across the 15 currently
  non-canonical files it moves 251 forms, deletes **0** of them, and **drops 24 comment
  lines** — every one an audit annotation recording a prior investigation (*"NEVER COMPOSED,
  and the asymmetry it would close is INTENTIONAL"*, *"TESTED, AND THE HYPOTHESIS WAS
  WRONG"*, *"NINE FVT|C>* defcaps were REMOVED here on 2026-09-10"*). The output loads and
  passes the gate, which is what makes it dangerous. **Do not run it blind on live core** —
  move the forms by hand carrying their commentary, or fix the emitter to keep comments
  attached to the form beneath them. `canon_check` now prints every line that would be lost.
- **`tools/cap_band.py`** — the composition-based cap classifier (C1–C4, §7.5).
- **`tools/canon_check.py`** — the *verifier*: runs the fixer in a temp copy and asserts the file is
  already canonical **up to blank lines** (blank spacing is cosmetic, not a canon rule). Exit 1 on any real
  drift (member re-ordered, wrong marker/band, unknown prefix, `CAP_` outside `{5.4}`, …).
- **`tools/gate.sh`** — a *convenience* runner: `canon_check` clean AND `Z.repl` green. It is **not**
  the hard gate (see the correction above); `Z.repl` is the fast path. Use `REPL/tools/_gate.py`.
- **`tools/hooks/pre-commit`** — blocks a commit whose staged `.pact` drift (install:
  `ln -sf ../../tools/hooks/pre-commit .git/hooks/pre-commit`).

**Writing a new module:** copy [`canon.pact`](canon.pact) as the start-point, fill the blocks, and run
`tools/gate.sh` before committing. Load this file (the canon) first. Citizen modules get the same gate.

**Colour maintainer sync:** when marker spellings change, tell the highlighter maintainer — current
colour-bearing markers are `{C4}` (gold caps), `{G4}` (gold gov caps), `{G1}` (grey-bold gov consts),
the GASSTATION block (gold caps), and the grey `GOV|`/`P|` structural-prefix filters.

### 7.14 Observational distancing (global alignment) — amendment 2026-09-02c
Every **single-line form** (`defconst` / one-line `defun` / one-line `defcap` / one-line `defschema`) opens its
**second part** — the value / body / `compose-capability` — at a **single global column, 0-based `56`** (the
`(` sits at the 57th character; 52 columns past the 4-space module indent). One size for **all modules** so the
bodies line up at the same mid-page column everywhere ("the red-line column"). Rules:
- Head ≤ column 54 → pad with spaces so the second part starts at column 56.
- Head reaches column 55+ (rare — the ~5 longest scoped names, up to 86 chars) → fall back to a **1-space gap**
  (or break the form onto multiple lines).
- Multi-line forms are untouched (only complete one-line forms are aligned).
- It is **whitespace-only** → the non-comment-char invariant still passes; the aligner lives in
  `skeleton_emit.py` (`ALIGN_COL = 56`, run on every emit) and is checked by `canon_check`. Tune by changing the
  one constant and re-emitting.

### 7.15 Module & interface `@doc` (mandatory) — amendment 2026-09-02c
**Every `(module …)` and every `(interface …)` must carry a `@doc`** immediately after the header line,
describing what the unit is and what it is for (house style: one continued string, phrase-broken with `\`…`\`).
Sovereign modules/interfaces are **required**; citizen `@doc` is **optional / need-basis**. `canon_check` flags
a module/interface with no `@doc` as a violation. (The emitter preserves an existing `@doc`; it does not invent
one — authoring is manual, after reading the unit.)

### 7.16 Vertical `let` / paren layout (human-readable close) — amendment 2026-09-03
Binding forms — `let`, `let*`, `with-capability`, `with-read`, `with-default-read`, `bind`, `with-capability`
recipes — are laid out **fully vertically**, exactly like any other function; **never** collapsed inline and
**never** with the trailing parens crammed onto one line. The closing parens are **de-indented one per line** so
each `)` sits directly under the form it closes (the "staircase" close), making the block human-readable.

**Canonical (the `UEV_Glyph` shape):**
```
(defun UEV_Glyph (account:string)
    (let
        (
            (ref-U|GLYPHS:module{UtilityDalosGlyphsV3} U|DALOS)
        )
        (ref-U|GLYPHS::GLYPH|UEV_DalosAccount account)
    )
)
```
- `let` on its own line; the binding-list `(` on its **own** indented line; **one binding per line**; the
  binding-list `)` on its own line; the body indented under it; then each closing `)` on its own line,
  dedenting to align with its opener.

**Non-canonical (forbidden):** `(let ((proto (UC_GuardProtocol g)))` with the body's trailing parens ending a
line as `… [proto]))))`  — inline binding list + crammed closer. Every real `let` must be expanded to the
staircase form above.

*Status:* rule recorded now; the **whole-codebase strip** of these inline/crammed `let` blocks is a tracked
to-do (a paren-layout normalizer pass — AST-level, beyond the current whitespace-only aligner). `canon_check`
does not yet flag it.

### 7.17 Entity-scope goes SCOPE-FIRST: `SCOPE|PREFIX_Name` — amendment 2026-09-03
A leading **CAPITALISED scope + `|`** ties a function to a **logical module / entity**, and it is placed
**BEFORE** the operation-class prefix — **`SCOPE|PREFIX_Name`**, never `PREFIX_SCOPE|Name`. The pre-bar caps
name the owning entity; everything after the `|` is the ordinary prefixed function name.

- **Canonical:** `STOA|C_Collect` (the STOA sub-entity's `C_Collect` client fn), `SWP|C_Swap`,
  `GOV|Demiurgoi`, `GOV|DALOS_ADMIN`, `P|UEV_IMC`, `P|UR_IMP`.
- **Fixed 2026-09-03:** IGNIS's `C_STOA|Collect` / `C_STOA|CollectWT` / `C_STOA|CollectWTEx` were **prefix-first
  (wrong)** → renamed to **`STOA|C_Collect` / `STOA|C_CollectWT` / `STOA|C_CollectWTEx`** (definitions in
  `IgnisCollectorV2` + IGNIS, and all ~48 call sites across 21 files).

**Contrast — a TABLE scope stays *after* the prefix, inside the name.** `UR_SCR|ScoreOwnerKonto` is a `UR_`
reader whose name is scoped to the `SCR` tables — the `SCR|` here is a table qualifier on the *name*, not an
owning entity, so it follows the prefix. Rule of thumb: **owning entity → scope-first (`ENTITY|C_Fn`);
table/name qualifier on a read → prefix-first (`UR_TABLE|Field`).**

> **⚠ Known wider inconsistency (open decision, not yet swept):** the **Talos client/admin wrappers** are
> pervasively **prefix-first** — `C_DPTF|Issue`, `C_DPNF|Create`, `A_DALOS|ToggleGAP`, … (441 wrappers). Under
> this rule those are the owning-entity form and *should* be scope-first (`DPTF|C_Issue`, `DPNF|C_Create`,
> `DALOS|A_ToggleGAP`). Sweeping them is a large rename touching every Talos module, interface, caller, and REPL
> suite — deferred to an explicit owner-approved pass, not done implicitly. Only the STOA violation is fixed here.

### 7.18 `X_` protection classes — the mandatory `;;Protection:` line — amendment 2026-09-10

**Owner ruling.** The layer contract is fixed:

1. **`W_` writers** (`WW_` / `WI_` / `WU_` and every numbered variant) are **`SECURE`-protected direct
   data writers — all of them, without exception** — and are called only from inside their own module.
2. **`X_` functions** (`XI_` / `XE_` / `XB_`) **aggregate** those writes when custom logic is needed.
   They are called by `C_` and `A_`.
3. Normally **no enforcement sits at the `X_` level** (no direct `UEV_*`). Compute and read functions
   may sit there, **including their validating (`UCv_` / `URv_` / `URCv_`) variants**.
4. An `X_` that needs validating is protected by a **`require-capability`**, and that capability is
   **composed into the main evented capability** the `C_` / `A_` already needs — which relocates the
   pure validators into the capability, where they belong.

**Therefore every `X_` function is protected, and in exactly one of five ways. This is the whole
list; there is no sixth.**

| Class | Name | What it means |
|-------|------|---------------|
| **1** | **Innate** | Protected by something it composes. **The protecting function(s) MUST be named.** |
| **2** | **SECURE** | `require-capability` / `with-capability` on `SECURE`. |
| **3** | **Custom** | A purpose-built capability. |
| **4** | **IMC** | `P|UEV_IMC` — which itself composes `SECURE`, so the function stays callable from within. |
| **5** | **IMC + Custom** | `P|UEV_IMC`, then `(with-capability (CUSTOM-CAP) …)`. |

> **Why Class 2 is absolute.** `SECURE` can be composed only from **within** the module, or from
> outside it with **module admin**. (The capability bug that allowed free external composition was
> fixed in the latest patch.) So everything protected by `SECURE` is protected, full stop.

#### The annotation — mandatory, one per `X_` function, no exceptions

Every `X_` definition carries a `;;Protection:` line **immediately above its `(defun`** (above, not
inside: §CLAUDE.md requires `@doc` to sit immediately after the parameter list).

```pact
;;Protection: Class 2 — SECURE
(defun XI_Issue (id:string account:string amount:decimal)
```
```pact
;;Protection: Class 1 — Innate protection offered by WI_RpsGlobal, WU_Fvt|EnabledRewardCount
(defun XI_AddRewardLink (…)
```

Exact forms:

| Class | Line |
|---|---|
| 1 | `;;Protection: Class 1 — Innate protection offered by <fn>[, <fn>…]` |
| 2 | `;;Protection: Class 2 — SECURE` |
| 3 | `;;Protection: Class 3 — Custom: <CAP>[, <CAP>…]` |
| 4 | `;;Protection: Class 4 — IMC (P\|UEV_IMC, which composes SECURE)` |
| 5 | `;;Protection: Class 5 — IMC + Custom: <CAP>[, <CAP>…]` |

#### Class 1 is a linked list, not a claim

A Class 1 line names **only the ONE-HOP protectors**. An auditor reading it walks to that function
and reads *its* `;;Protection:` line, and so on. This is why a Class 1 may legitimately name another
Class 1 — **the walk continues**. What must hold:

- **The chain TERMINATES** at a Class 2–5. A chain that cycles or dead-ends is a **bug**.
- **Every write path reaches a protector.** A Class 1 body may write directly — see the ruling below
  — but a branch that writes while reaching *no* protector at all is protected by nothing.

> **Owner ruling 2026-09-10 — a direct write inside a Class 1 body is NOT a bug, and order does not
> matter.** An earlier draft of this section claimed the opposite. It was wrong. *"Even if Class 1
> would do a direct write, and would be protected by another function, if the prerequisites for that
> function fail, so too would the direct write."* Pact transactions are atomic: when the delegated
> protector rejects, the whole transaction aborts and the earlier write is discarded with it. The
> write can never outlive the check that guards it.
>
> Verified empirically, both directions:
> * A protector that rejects **after** a direct write → the aborted tx discards the write.
> * The one escape hatch — swallowing the protector's failure with `try` so the tx still commits —
>   **cannot be built**: Pact rejects DB writes inside `try` with *"Operation disallowed in
>   read-only or sys-only mode"*.
>
> Beware the REPL artifact when re-testing this: **`expect-failure` catches the error, so the tx is
> never aborted and the write DOES persist** (REPL_TEST_ARCHITECTURE RULE 9). That artifact is what
> made the first run of this experiment appear to confirm the wrong rule.

*Measured 2026-09-10 across all **632** `X_` implementations: Class 1 = 107, Class 2 = 177,
Class 3 = 135, Class 4 = 57, Class 5 = 156, **UNCLASSIFIED = 0**. Every Class 1 chain terminates in
1–2 hops (93 at one hop, 14 at two). Separately, zero Class 1 functions write directly — so every
write is delegated to an already-protected callee. That is an observation about the code as it
stands, **not a rule**: a future Class 1 may write directly and still be correct.*

#### Enforcement

`REPL/tools/_xprotect.py` derives the class from source and `REPL/tools/_conformance.py` `[x-protection-declared]`
fails when a declared line is **missing**, or **disagrees** with what the source actually does. The
annotation is generated, never hand-written — a hand-edited line that drifts from the code is worse
than no line at all, because it reads as verified.

```bash
cd REPL && python3 tools/_xprotect.py            # class census
cd REPL && python3 tools/_xprotect.py --verify   # declared vs derived; non-zero on mismatch
cd REPL && python3 tools/_xprotect.py --write    # generate/refresh every annotation
```

### 7.19 `UM_` (Utility Migrate) — the ONLY reader allowed to write — amendment 2026-09-10

**Owner ruling.** A `UR_*` / `URC_*` / `UC_*` reader **must not write**. Where a schema migration
genuinely has to persist, it is spelled **`UM_*`** — *Utility Migrate* — so that the write is
visible in the name instead of hiding behind a reader's.

| Prefix | Meaning |
|---|---|
| `UM_*` | **Utility Migrate.** A read that also persists a schema backfill. Declares the write in its own name. Must carry a `@doc` stating which field it backfills and why the lazy form was chosen over a one-time `A_` migration. |

> **NARROWED BY §7.24 (owner ruling, 2026-11-10).** `UM_` covers a **lazy, per-row** backfill that
> fires on access. A **one-shot bulk migration is not a module function at all** — it is a
> top-level block in the fixup transaction, because Pact can never remove a definition from a
> deployed module and a spent migration is permanent dead surface. See §7.24.

#### Why a reader that writes is not a harmless optimisation

Found 2026-09-10: eight ATS readers (`UR_CanUpgrade`, `UR_Hibernate`, `UR_Royalty`,
`UR_PeakHibernatePromile`, `UR_HibernateDecay`, `UR_RewardTokens`, `UR_DirectRecoveryFee`,
`UR_ToggleDirectRecovery`) backfilled a missing field with a live `update`. Four distinct defects:

1. **It is an ungated write.** These were the **only 8 unprotected writing functions in the whole
   sovereign codebase** (of 504 that write). Anyone could call them and cause a table write.
2. **It is invisible to the `X_` protection sweep** (§7.18), which classifies `X*_` only. A writer
   wearing a reader's prefix is not in that population at all — the audit scheme cannot see it.
3. **It charges the caller gas for someone else's migration**, on a nominal read.
4. **It is fatal inside `try`.** Pact bans DB writes there (*"Operation is not allowed in read-only
   or system-only mode"*), and `(try false (UR_X key))` is this codebase's own row-existence probe,
   used across LIQUID, CODEX, DPOF, DPL-UR. Worse, that error is **not catchable** — it propagates
   and fails the whole transaction rather than returning the `try` default.

Both `ATSU::URC_MultiCull` and the citizen `DPL-UR::URC_0012_RecoveryPrimordial` reached these,
so a citizen *read* module could trigger a sovereign table write.

#### Status: canonised and PARKED — currently zero `UM_` functions exist

All known migrations are **complete**, verified against live StoaChain (chain 0) on 2026-09-10 via
the Pythia dirty-read gateway (`OuronetInformational/pythia-dirty-read-access.md`):

| Table | Rows | Fields probed | Cells | Backfill fired |
|---|---|---|---|---|
| `ATS\|Pairs` | 4 | 8 | 32 | **0** |
| `DPTF\|PropertiesTable` | 18 | 1 (`hibernation-link`) | 18 | **0** |
| `SWP\|Pairs` | 1 | 1 (`stoa-value`) | 1 | **0** |

**Method** — wrap each reader in `try`. Pact forbids DB writes inside `try`, so a row still needing
the backfill makes the call fail; a migrated row returns its value. **Calibrated with a live
negative control**: `coin.create-account` on chain 0 returned `"Write succeeded"` bare, and
`Operation is not allowed in read-only or system-only mode` inside `try`. Because that error
propagates rather than being caught, a single unmigrated row would have failed the **entire batch** —
all 51 cells returned `success`.

The three lazy backfills have therefore all been retired to plain `UR_` form: DPTF `#30M`,
SWP `#50L`, and ATS `#ATSm` (the 8 above). `UM_` exists for the **next** migration, not a current one.

#### Enforcement

`_conformance.py` `[UR-no-write]` fails any `UR_`/`URC_`/`UC_` containing `insert`/`update`/`write`;
`UM_` is the sanctioned exemption. Self-tested against the pre-fix ATS source: catches all 8.

### 7.20 `XIv_` / `XBv_` / `XEv_` — the `v` role reaches the protected band — amendment 2026-09-10

**Owner ruling.** The `v` role (§1) now extends to protected `X_` functions, with a strict order of
preference. An enforcement in an `X_` is a **last resort**, and when it is unavoidable it must be
**visible in the name**.

#### The order of preference — strive, in this order

1. **Move it out.** A **pure** enforcement — a call to `UEV_*` / `CAP_*`, or an `enforce` over the
   function's own **arguments** — does not belong in an `X_` at all. Relocate it to a `UEV_*`, or to
   a `UCv_`/`URv_`/`URCv_` where it is intrinsic to a computation.
2. **Put it in a capability.** Preferably the one the `X_` already requires, so the check sits in
   **one single place** and every caller inherits it by composing that capability — rather than
   being copied into each call site.
3. **Only if neither is optimal, keep it — and rename to `XIv_` / `XBv_` / `XEv_`.**

> **"Optimal" is the same test as §1, unchanged: relocating is "complicated" EXACTLY when it results
> in MORE CODE.** A check inside a function with 5 call sites becomes 5 lines when pushed to the
> callers — that is more code, so it stays and earns the `v`.

#### The `;;Enforce:` line — mandatory on every `v` variant of an `X_`

Like `;;Protection:` (§7.18), it sits **immediately above the `(defun`** and states *why* the check
could not be relocated, so an auditor never has to re-derive it:

The `;;Enforce:` block sits **above** the `;;Protection:` block, which stays adjacent to the
`(defun` — `_xprotect.py` locates the protection block by scanning up from the `defun`, so nothing
may come between them:

```pact
;;Enforce: read-and-write-in-one -- <fee-unlocks> is read here and written back incremented, so a
;;         defcap would have to re-read the same row.
;;Protection: Class 2 — SECURE
(defun XIv_IncrementFeeUnlocks (id:string)
```

Three recognised justifications (state the applicable one):
- **read-and-write-in-one** — the enforced value is read here and used to build the write; a defcap
  must re-read the same row.
- **derived-in-flight** — the value does not exist until an earlier phase of this same function has
  run, so no caller-side capability can see it (`RPS::XIv_FvtAddStream` checks a **post-drip** count).
- **N call sites** — relocating would duplicate the check N times. State N.

#### Exemption: the fail-closed `(enforce false)` backstop

`(enforce false …)` as the **default arm of an exhaustive `cond`/`if` chain** is NOT an enforcement
and does NOT earn a `v`. It is an assertion that the branch table is exhaustive — a defcap cannot
express it, because it does not know which branch ran. Worked example, `DPDC-C::XI_CreditOrDebitCollectables`
(DPDC Audit #23M): 16 branches each taking a different `require-capability`, and a default that must
hard-abort rather than fall through to the write with no capability checked at all.

**The exemption is narrow by design** — default arm of a branch chain only. `(enforce false)` anywhere
else is a real enforcement and is treated as one, so this cannot become a general escape hatch.

#### Enforcement

`_conformance.py` `[XI-no-enforce]` skips `Xv_` variants (they have declared themselves) and skips a
default-arm `(enforce false)`; `[x-enforce-declared]` requires the `;;Enforce:` line on every `Xv_`.

### 7.21 ARCHIVE MODE — how an obsolete module is retired — amendment 2026-09-21

**Owner ruling.** A superseded module is **not deleted**. A deployed module cannot be removed in
Pact, and its tables may hold history worth reading. It is **reduced** instead:

| | |
|---|---|
| **KEEP** | schemas, `deftable`s, constants, and every READ function — `UR_` `URC_` `URCv_` `URH_` `URD_` `URCi_` `UC_` `UCv_` `UDC_` `INFO_` `OI|` `CT_` |
| **DROP** | everything that CHANGES something — `A_` `AA_` `C_` `CC_` `XI_` `XE_` `XB_` `XIv_` `XBv_` `W_` `WW_` `AU_` `URU_` `P|A_` `UEV_` `CAP_` |
| **DROP** | every **gate capability** — any cap whose name carries `\|S>` `\|C>` `\|X>` `\|W>` |
| **DROP** | every `implements` clause |
| **KEEP** | `GOV` and `GOV|<MOD>_ADMIN` — **only** these |

Tool: `REPL/tools/_archivemode.py <file> --apply [--keep NAME]`.

**Capabilities: only GOVERNANCE survives.** A read-only module authorises nothing, so a
capability in it gates nothing. `P|*|CALLER` and `P|SECURE-CALLER` go with the rest — nothing
calls an archived module, so its inter-module caller guards protect a surface that no longer
exists. `GOV` and `GOV|<MOD>_ADMIN` stay for two reasons that are not style: `(module X GOV)`
**names** its governance capability, so Pact will not load the module without it, and that
capability still decides who may **upgrade** the archived module — live even when nothing calls
it. `SECURE` goes too *unless a surviving reader needs it as a **guard constructor*** — DPMF's
`P|UR_IMP` defaults to `(create-capability-guard (SECURE))`, which is a value, not a gate. That
is what `--keep` is for.

**THE GOVERNANCE CHAIN MUST SURVIVE, AND THE TOOL PROVES IT.** `(module X GOVCAP)` names the
capability that authorises replacing the module's code. Sever any link and the module is
**bricked** — it keeps running, it can never be changed again, and the only exit is deploying a
differently-named V2 and abandoning the original. That has happened before, on a Kadena module.
Archiving is precisely the act of deleting definitions in bulk, so it is the pass most likely to
do it.

`_archivemode.py` therefore walks the whole chain after every `--apply` and refuses to finish if
a link is missing:

```
(module DPMF GOV)
  -> (defcap GOV ()            (compose-capability (GOV|DPMF_ADMIN)))
  -> (defcap GOV|DPMF_ADMIN () (enforce-guard GOV|MD_DPMF))
  -> (defconst GOV|MD_DPMF     (keyset-ref-guard (GOV|Demiurgoi)))
  -> (defun GOV|Demiurgoi ...)
```

Two things that check got wrong before it worked, both worth knowing because they are the two
ways *any* such check fails. It first pushed only references that were **already defined**, so a
missing one was filtered out before it could be reported — **structurally incapable of failing**,
and it passed a copy with `GOV|DPMF_ADMIN` deleted. Then, once able to fail, it reported **14
sound modules as bricked**, all for `U|CT`: a governance function routinely binds a PEER module
(`(ref-U|CT:module{OuronetConstantsV2} U|CT)`) and neither alias nor target belongs to this file.
Validate such a check **in both directions** — it must go red on a real break and stay green on
the whole tree — or it is decoration either way.

**The module's OWN interface is BUMPED, not edited.** An interface is a published contract and a
deployed one cannot be changed, so the suffix advances by exactly one and the new version
declares only what survives — `DemiourgosPactMetaFungibleV7` (95 functions) → `...V8`
(2 schemas + 53 functions). The old version is removed from the SOURCE, not from the chain;
nothing can remove it from the chain and nothing needs to. `_archivemode.py`'s
`emit_interface()` generates it. Two rules bite while doing this: a schema defined in the SAME
interface is referenced **unqualified** (§7.10), and a reader returning a schema defined in the
MODULE stays module-only, because an interface loads before module schemas exist.

**Why the gate capabilities go.** A `MOD|C>OP` cap exists to authorise a write. Once every
consumer is gone it can never fire — and a gate guarding nothing *reads as protection*, which is
the same failure §7.18's Class-5 work was written to stop.

**Why dropping `implements` is the part with leverage.** It removes the module from every future
interface CASCADE. `DPMF` implemented `BrandingUsagePrimaryV2` alongside DPTF/DPOF/ATS/SWP, so
every branding signature change had to be carried into a module nobody calls. Archiving took that
cascade from five implementors to four, permanently.

**The interface gets archived too, not deleted.** `DemiourgosPactMetaFungibleV7` declared 95
functions and **2 schemas**. The functions went; the schemas stayed, because the surviving readers
return `object{Iface.Schema}` and those shapes are load-bearing. Deleting the interface outright
failed to compile — which is the check working. An interface left standing after its
implementation is gone is *worse* than clutter: it is the document a reader consults to learn what
a module offers, so it reads as verified and is false.

**The compiler is the oracle for this, and only for this.** An unresolved NAME inside a module is
a **load** error, so removing too much fails loudly and immediately — archive DPMF and the
compiler names the two validators its readers still needed (`UEV_id`, `UEV_NoncesToAccount`).
That is emphatically **not** true of call ARITY, which Pact resolves at RUNTIME; see
`REPL/tools/_callarity.py`. Two different removal mistakes, two different detectors.

**What archiving does NOT decide: whether the data exists.** `create-table` FAILS when a table
already exists, which is exactly why an UPGRADE source omits it. So a source with zero
`create-table` calls proves only that a FRESH boot has no storage — it says nothing about
mainnet, where an earlier version may have created those tables and filled them. Archive mode is
written to be correct either way: if the rows are there they stay readable; if not, nothing is
lost. Settle the question with `REPL/tools/_liveinventory.py --probe`, not by reading the source.


### 7.22 No client-facing string carries a full Ouronet account — amendment 2026-11-04

**Owner ruling.** Looking at an unstake result that ran off the edge of the Papyrus panel:

> *"You know how talos modules, all the time drop an output string describing the state of end
> result of the trasnction. Sometimes that end result string carries the whole string of an
> ouroent account which is the case here. However, we should set up a rule, and never use the
> full Ouronet Account string in such end result strings the talos modules outputs. We have a
> way to print instead a shortened versioned of it."*

The way already exists. `IGNIS::OI|UC_ShortAccount` — declared in `OuronetInfoV3`, defined at
`02_IGNIS.pact` — is `(take 5 account) + "..." + (take -3 account)`:

```pact
(let
    (
        (ref-I|OURONET:module{OuronetInfoV3} IGNIS)
        (sb:string (ref-I|OURONET::OI|UC_ShortAccount beneficiary-id))
    )
    (format "Unstaked {} DPNF nonces of {} from pool {} for {}."
            [(length nonces) collectable-id pool-id sb])
)
```

An Ouronet account is ~60 characters. Eighteen files already shorten; the rest render a string
no panel can show, and the reader cannot tell a truncation by CSS from a truncation by the
chain.

**SCOPE — RESULT STRINGS, NOT DIAGNOSTICS.** The rule covers what a *user* reads: `UDC_ClientInfo`
result lines, Talos `C_`/`A_` return strings, `INFO_` previews. It deliberately does **not** cover
`format` inside `enforce` / `enforce-one`. A refusal message is read by whoever is debugging it,
and the full account is the one thing identifying *which* account was refused — shortening there
removes the information the message exists to carry. Generalising the ruling past what it said
would cost more than it buys.

**ENFORCED, NOT REMEMBERED.** `REPL/tools/_shortaccount.py` reports every client-output `format`
passing a bare account identifier. Its vocabulary is **derived from the tree**, not declared: any
identifier the sources themselves ever pass to `UC_ShortAccount` is, by that code's own
testimony, an account — 42 names today, and the set extends itself as the sweep lands. A
hand-kept list would start drifting the day it was written, which is the failure mode CLAUDE.md
names for exactly this shape of rule. A small `SEED` covers the bootstrap hole derivation cannot
reach: a parameter that is an account and has never been shortened *anywhere* does not appear in
its own evidence.

**STATUS, 2026-11-04 — DONE, AND WIRED INTO THE GATE.** The census was 59 sites across 11 files;
all of them are swept and `_shortaccount.py` is fatal in `_gate.py`. 58 identifiers were rewritten
by script — 22 of them needing a `module{OuronetInfoV3}` modref added to the enclosing `let`,
which is sound because IGNIS implements that interface alongside `IgnisCollectorV4`
(`02_IGNIS.pact:250-252`) — and the last two, in `21_CODEX.pact` and `01_ANK.pact`, by hand,
because they had no `let` to bind into and introducing one is a structural change.

**THREE NUMBERS WERE WRONG BEFORE THE RIGHT ONE, AND EACH WAS CAUGHT BY A CHECK RATHER THAN BY
READING.** First 98: a flat scan of a `format`'s argument vector finds the identifier inside
`[(ref::OI|UC_ShortAccount executor)]`, so the checker flagged **39 sites that were already
correct** — including the exact shape this rule prescribes. The census looked plausible; the
tool's own negative test, asserting that a shortened site comes back clean, is what failed.

Then 64: `a`, harvested from a lambda binder in `12_O-UI-TWELVE.pact`, had entered the derived
vocabulary and would have flagged every `format` passing a variable called `a`.

Then 59 — of which **three were `UC_IdAccount` / `UC_AtspairAccount`**, `(format "{}{}{}" [id BAR
account])`, building composite TABLE KEYS. Shortening an account inside a key derivation silently
changes every key the system computes. **The rule as first written demanded that edit**, and
nothing but reading the call sites would have stopped it. Hence the no-letter exemption: a
message has words, a key builder is placeholders and a separator.

**VERIFIED — 29,536 assertions (23,917 positive, 5,619 negative), identical to the baseline on
the untouched tree, zero failures, 560.6s.** That is the gate, not the fast path.

**IT TOOK SEVEN GATE RUNS, AND THE FIRST SIX ARE THE LESSON.** A "verified" claim written into
this section earlier said *"29,536 green before and after"* when only the BEFORE had run: the
gate checks generated artefacts before it reaches a single REPL, it failed on one, and the run
was reported green from a `tail` whose exit code was its own and not the gate's. Three separate
results in this work were misread the same way, off a `tail` or an `echo`. Exit codes now go to
their own file.

Five artefacts cascaded off a 34-line Pact change, each discovered only when the previous one was
fixed: the pricing worksheet (`Ap_FlushUncollectedSlice` gaining a modref, `5 | 56` -> `6 | 58` —
proven to be this sweep's doing by stashing the change and re-checking, and IGNIS-EXEMPT so no
price moved), the Audit Book twice, the contract-line figure quoted in documentation PROSE
(132,756 -> 132,790, carried by `fixfigs.py`, which exists because a blanket replace once
corrupted a line-number list), and the documentation's module map.

None was a defect in the sweep; all five are this repository's cascade guards working exactly as
designed. The waste was in meeting them serially. **The gate invokes 42 checks before the first
REPL and the list is readable out of `_gate.py`** — running all 42 first is the one step that
would have replaced six runs with one, and it is what finally did.

**FOUR REPL ASSERTIONS HAD TO MOVE WITH THE SWEEP, AND AN ESTIMATE SAID ONE.** The estimate came
from grepping for `Unstaked|Staked|Transferred|Collected|Rotated`; the strings say *"rotated
succesfully"*, lower case, with the typo. Matching the COMPLETE format literal instead of a
fragment gives an exact answer — 3 literals, 4 sites — and found the one in
`modules/CONFORMANCE.repl`, which `Z.repl` does not run at all. Each now calls
`OI|UC_ShortAccount` inside the expectation rather than hardcoding a shortened literal, so they
cannot drift if the shortening format changes.

**THE RULE FOLLOWS THE STRING, NOT THE MODULE — and one core module was swept that should not
have been.** The owner read the deploy round and asked why `CODEX` was in a round he expected to
be Talos-only. `CODEX` is justified: `TS01-C4::CODEX|C_RegisterStoicTag` binds the core's result
and returns it verbatim, so the string a user reads is built in the core and there is nothing in
the Talos to shorten. The `INFO_` readers are justified for the same reason — they produce the
Zone 0 lines the Papyrus renders.

`AQP-ANK` was not. `XE_RecomputeUserBoostAggregates` is an inter-module `XE_` whose return value
`RPS.pact:3999` DISCARDS, so the sweep shortened a string that reaches nobody — and put a whole
module, and a whole deploy transaction, into a live-chain round for it. Reverted. The checker now
exempts protected `XI_`/`XE_`/`XB_` functions, which is what §7.22's own scope sentence
("what a *user* reads") always said and the first implementation did not enforce. The round went
from 9 modules in 6 transactions to 8 in 5.

**THE SWEEP DOES NOT REACH THE CHAIN UNTIL IT IS DEPLOYED.** `1_SOVEREIGN/` is at parity with
StoaChain by convention, and these are seven modules' worth of divergence awaiting a round.

### 7.23 A core `C_` does not compose the result string — Talos does — amendment 2026-11-04

**Owner ruling.** On reading a deploy round and finding a core module in it:

> *"C_ function in core modules must [not] output the end string, thats Talos module job. the core
> functions just supply the execution. Historically the talos module supplied the end result
> string."*

**THE PRECEDENT IS ALREADY LIVE AND IS THE SPECIFICATION.** `DALOS::C_ControlSmartAccount` is
declared in `OuronetDalosV3` with **no return type at all**:

```pact
(defun C_ControlSmartAccount
    (patron:string executor:string payable-as-smart-contract:bool
     payable-by-smart-contract:bool payable-by-method:bool)
)
```

and `TS01-C1::DALOS|C_ControlSmartAccount` calls it as a STATEMENT, bills, and composes the
sentence itself as its own last form:

```pact
(ref-DALOS::C_ControlSmartAccount patron executor …)
(ref-IGNIS::XE_CollectIgnis patron (ref-IGNIS::DALOS|URCi_ControlSmartAccount executor))
(format "Smart Ouronet Account {} controlled succesfully"
        [(ref-I|OURONET::OI|UC_ShortAccount executor)])
```

**THE TREE ALREADY AGREES, OVERWHELMINGLY.** Sovereign core `C_`/`CC_` return types, counted:

| count | return |
|---|---|
| **529** | `object{IgnisCollectorV4.OutputCumulator}` |
| **69** | none — the shape above |
| **20** | `:string` |
| 4 | other (`list`, royalty objects) |

So 598 of 622 already follow the canon. The `:string` twenty are the deviation, and **ten of them
compose a user-facing sentence as their return value**: `CODEX` ×4 (`C_RegisterStoicTag`,
`C_ReleaseStoicTag`, `C_RotateCodexGuard`, `C_RecordArweaveUpload`), `PYTHIA` ×4
(`C_DeployApolloPythiaApiKey`, `C_LinkDualApiKey`, `C_RevokeDualLink`,
`C_UpdateDualConsumerLane`), `FVT` ×2 (`CC_SweepBegin`, `CC_SweepRevokeAnchor`). The other ten
are the same names' interface declarations.

**WHY IT IS A RULE AND NOT A PREFERENCE.** A layer that both executes and narrates has two
audiences and serves the second badly. §7.22 is the proof: the sweep that shortened accounts in
client strings had to reach into `CODEX` — a CORE module — because the sentence a user reads for
a StoicTag registration is built there and `TS01-C4` passes it through verbatim. There was
nothing in the Talos to fix. One module ended up in a live-chain deploy round because a rule
about presentation had to be applied in a layer that should not have been presenting.

**THE SHAPE, EXACTLY:**

* the core `C_` loses its **SENTENCE**, not its ability to return. It may still hand back
  FACTS — that is what the 529 `OutputCumulator` returns are — and where the sentence needs a
  value only the execution can know, returning that value is the CORRECT shape rather than a
  concession. `FVT::CC_SweepBegin` is the case that settled it: its message reports how many
  holders were frozen, a number that exists only because the sweep ran. The alternatives were
  to have Talos repeat three chain reads the core had just performed, or to delete the number
  from the message. Both are worse than returning the integer.

  An earlier draft of this clause read *"its body ends on the work"*, which forbids that, and
  was an over-tightening of the ruling. The ruling is about the END STRING: a core that returns
  `:string` and composes a sentence is the violation; a core that returns an integer, an id or
  a cumulator is doing its job.

  So the `:string` return goes — in the **interface declaration and the implementation both** —
  and the body ends either on the work (the `with-capability` block, the `XI_` write) or on the
  fact the caller needs;
  `XI_` write), with no trailing message and no trailing `true`;
* the Talos wrapper calls it as a **statement**, bills, and composes the sentence as its own last
  form, shortening any account per §7.22;
* the interface **bumps** — a return type is part of the signature, so every consumer cascades.
  That cost is the reason this is done once, deliberately, as its own round.

**ENFORCED:** `REPL/tools/_coremessage.py`, fatal in `_gate.py`.

### 7.24 A FIXUP TRANSACTION IS NEVER A MODULE FUNCTION — amendment 2026-11-10

**Owner ruling.** One-shot migration and repair logic is written as a **top-level block in the
fixup transaction** — an `if`, a `let*`, bare calls, any non-module construction. It is **never**
added as a function on a module.

> *"We never use modules for fixup transactions, we use `if` or `let` blocks or separate similar
> non-module constructions."*

#### Why, and it is not a style preference

**Pact can never remove a definition from a deployed module.** Only a redeploy *without* it can.
So a one-shot migration added to a module is **permanent dead surface on every chain that module
lives on**, and the only way to retire it is to pay for a whole module deploy.

Measured on the V26 round, which did it **both ways in the same round**:

| | `coin` — top-level block | `RPS` — module function |
|---|---|---|
| where the repair lived | `(let* …)` after the module form in `00_deploy.pact` | `UM_FVT\|BackfillS1Counters` + `RPS\|UM>BACKFILL-S1` |
| dead surface left behind | **none** | **9,049 B**, on all chains, forever |
| cost to retire it | **0** | a full RPS redeploy — **725,729 gas** |

RPS was already at **86% of the 404,983-byte hard ceiling** and had forced the deploy byte cap up
three times in two days, so those 9 KB cost more as lost headroom than as gas.

#### How it works — the mechanism, measured rather than assumed

A top-level expression can read and write a module's own tables, because **module admin** reaches
it. Two forms, both verified:

1. **In the same transaction as the module upgrade.** Defining the module evaluates its
   governance, which grants module admin for the remainder of that transaction. `keys` and
   `update` on its tables then resolve from outside the module. This is what `00_deploy.pact`
   does, and it is why the upgrade and the repair are genuinely atomic.
2. **In a standalone transaction.** `(acquire-module-admin ouronet-ns.X)`, carrying the same
   governance signature the fixup already needs.

#### Two constraints that are load-bearing

- **A chain-scope guard goes FIRST.** If the module's readers enforce a chain (`UEV_ChainZero`
  and friends), the block must test `(at "chain-id" (chain-data))` *before* touching any of them.
  Chains outside the scope hold the TABLE and NO ROW, so an unguarded `update` fails with "row not
  found" — and because the repair rides inside the upgrade transaction, that failure takes the
  **module upgrade down with it** on every other chain, splitting the network across two module
  versions. Mutation-tested: removing the guard makes `00_deploy.pact` abort on chain 5.
- **Direct table writes bypass the `SECURE`-gated `WU_`/`XI_` writers**, so the block does not
  inherit whatever invariants those encode. Acceptable for an admin one-shot whose result is
  checked by a read-only audit function — but say so in the block rather than leaving it implied.

#### What legitimately STAYS on the module

A **read-only verification** function is not a migration and is permanent by design — `coin`'s
`URC_URV|VaultCounterAudit` recomputes all three counters from the user table and writes nothing,
which is what makes "the repair worked" checkable by anyone, at any time, forever. Keep those.

#### Relationship to §7.19 (`UM_`)

§7.19 stands, narrowed. `UM_` remains correct for a **lazy, per-row backfill** that fires on access
and has no single moment of completion. It is **not** for a one-shot bulk migration, which is what
this ruling covers. §7.19 asks a `UM_` `@doc` to justify "the lazy form over a one-time `A_`
migration"; the answer is now that a one-time migration is neither — it does not live on the
module at all.

#### It must still be gate-tested

Moving the logic out of the module moves it out of every suite that loads the module. Point the
tests at the **deploy artefact** instead: `REPL/CANARY-coin-upgrade.repl` `<<CANARY-02b>>` loads
`Deploy/PureV26/00_deploy.pact` itself, corrupts the counters first so the repair has something to
correct, and asserts the audit comes back healthy — so what the gate runs is byte-for-byte what
gets sent. `<<CANARY-03>>` loads the same artefact under `chain-id "5"` to prove the no-op branch.
An artefact that carries LOGIC and not just a module body must be generated and diffed too:
`REPL/tools/_coindeploy.py --check`, fatal in `_gate.py`.

**ENFORCED:** by review. The mechanical half — that the artefact matches its source — is
`_coindeploy.py --check`; the judgement half, that a one-shot never becomes a `defun`, is this
ruling.

#### RE-RULED 2026-12-01, because "ENFORCED: by review" is what failed

The ruling above is from 2026-11-10. **Twenty-one days later this repository added two more of
exactly what it forbids** — `RPS.AA_MigrateDominanceLane` and `AA_MigrateDominanceUser`, one-shot
schema backfills written as `defun`s on the module whose size table is quoted three paragraphs
up. The owner re-ruled it:

> *"migrating/backfilling must not be done by writing functions. because these function remain
> there forever filling the module space up, being useless afterwards. Instead migration always is
> done by aquiring module admin, and writing directly at the table level whatever there is that
> needs writing. this is cannon, this is how it needs to be done. because thats a one time fix,
> and we dont need to waste module space for this."*

Nothing in the rule changed. What changed is that it is now **mechanically enforced**:
`REPL/tools/_fixupcanon.py --check`, fatal in `_gate.py`. A rule whose enforcement line reads
"by review" is a rule with no enforcement, and this one has the receipts.

**Five were found and deleted** when the census was finally run — four of them predating the
original ruling, which is why they were never caught:

| module | definition | freed | confirmed spent against the chain |
|---|---|---:|---|
| `RPS` | `AA_MigrateMinInject` + `AA_MigrateDominanceLane` + `AA_MigrateDominanceUser` | **7,292 B** | 25/25 lane rows carry `min-inject-amount` |
| `AQP-FVT` | `AA_MigrateStreamEligible` | 1,176 B | 14/14 FVT rows carry `stream-eligible` |
| `AQP-SCORE` | `AA_MigrateDriftLocked` | 2,317 B | 31/31 score rows carry `drift-locked` |
| `STOAICO` | `A_MigrateGeneralFields` + `GOV|MIGRATE-GENERAL-FIELDS` | 4,026 B | the General row carries `distribution-round` |

**14,811 bytes**, of which 7,292 came out of `04_RPS.pact` — the largest transaction in the
PureV52 round, whose headroom went from 6,243 to 15,614 bytes as a direct result. *Deleting dead
migrations bought more room than any optimisation attempted on that file.*

**Each was confirmed SPENT before deletion**, by asking the chain rather than by reading the
deploy history: `_schemadrift.py --probe` counts, per (table, field), how many live rows lack it.
A migration whose field is present on every row has nothing left to do. Deleting one that had
*not* run would strand the rows for ever, since the only way back is another module deploy.

#### The form, written out once so it can be copied

Every backfill in `Deploy/` now has this shape, and `REPL/modules/MIGRATION-CANON.repl` is what
proves it:

```pact
(acquire-module-admin ouronet-ns.M)
(let*
    ( (all:[string] (keys ouronet-ns.M.T))
      (window:[string] (take 500 (drop 0 all)))
      (done:[integer]
        (map (lambda (k:string)
                (if (contains "new-field" (read ouronet-ns.M.T k))
                    0
                    (let ((_:string (update ouronet-ns.M.T k { "new-field" : <birth-default> })))
                      1)))
             window)))
    (format "backfill: {} of {} row(s) written; {} rows total."
        [(fold (+) 0 done) (length window) (length all)]))
```

Four properties, each load-bearing and each pinned by an assertion:

- **UNTYPED full-row `read` + `contains`.** The only one of four idioms that survives a row short
  a key — `MC-03`..`MC-07` measure all four: a projected `read T k ["f"]` aborts,
  `with-default-read` aborts (its default covers an absent ROW, never an absent FIELD),
  `try` cannot catch either, and the untyped read answers cleanly.
- **CONDITIONAL, therefore idempotent over a CUSTOMISED value.** `MC-19` moves a value off its
  default *first* and then re-runs the pass; an unconditional pass — which all three
  `Deploy/2_Init/` backfills were — fails it. Their own headers admitted the hazard in prose
  (*"would quietly reset a lane whose owner had already raised its floor"*); an assertion is
  cheaper than a warning.
- **WINDOWED, and an over-run is a no-op.** `take n (drop off …)` past the end yields an empty
  window rather than an error (`MC-25`), which is what makes *"re-send until it reports zero"* a
  safe instruction to give an operator.
- **The AUTHORITY IS NOT WEAKER than the `AA_` it replaces, it is stronger.** An `AA_` needed the
  admin *capability*; a direct table write needs **module admin**, i.e. the module's whole
  governance. `MC-08`..`MC-10` prove `keys`, `update` and `acquire-module-admin` are each refused
  without it. Assert this explicitly: a suite that signs and then checks the write landed would
  pass identically with the authorisation line deleted.

#### Two corrections to what this repository believed

1. **`HOW-DEPLOY-ROUNDS-WORK.md` item 6 said a migration "cannot be tested in the REPL — the
   harness builds tables fresh from the current schema, so a row that predates a field is not
   constructible there."** It is constructible, in three steps: deploy the module with the OLD
   schema, insert, redeploy with the NEW one. Pact does not rewrite stored rows on upgrade —
   which is the canon's entire premise — so what comes out is genuinely short a key.
   `MIGRATION-CANON.repl` does this over 383 rows. The belief that it was untestable is most of
   why these passes shipped untested.
2. **A one-shot migration is measurable, so measure it.** 383 rows of a faithful twin of
   `FVT|RPS|User` cost **62,676** gas cold under `env-gasmodel "table"` — 3% of StoaChain's
   2,000,000 — and **89,511** on a re-run, which is *more*, because the migrated rows are bigger
   and the reads dominate. "It reports zero" is a correctness property, not a cost saving.

**ENFORCED:** `REPL/tools/_fixupcanon.py --check`, fatal in `_gate.py`. It carries a registry of
accepted exceptions, each with a reason, and reports an entry whose definition no longer exists —
the `_patronslots.py` lesson, where five written excuses outlived their sites.
