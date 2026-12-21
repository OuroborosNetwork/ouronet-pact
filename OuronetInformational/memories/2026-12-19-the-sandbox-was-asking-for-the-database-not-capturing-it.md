# 2026-12-19 — The sandbox was ASKING FOR the database, not capturing it

Owner, on why the chained simulator kept dying:

> "when the module are captured over which the simulation runs, their whole tables with their
>  current values, all are captured over. that is the hydration needed when capturing happens.
>  so this tells me the capture isnt done properly when constructing the sandboxed 'blockchain'
>  database"

Correct, and the root was a written doctrine in `_livesandbox.py` called **"ASKED FOR, NEVER
ASSUMED"**: hydration was driven entirely by the chain spec's `hydrate` list, justified by

> "the right answer differs by two orders of magnitude — `SWP` is 21 rows and an AQP score table
>  can hold tens of thousands. A tool that pulled 'everything' would be unusable on exactly the
>  chains that need it most."

**Nobody had measured it.** That sentence is the whole lesson: it is plausible, it is specific, it
cites real tables, and it is the opposite of what the chain says.

## The measurement that inverted the doctrine

Every `deftable` on the live chain, 2026-12-19:

| | |
|---|---|
| tables | 246 |
| total rows | 98,246 |
| **empty** | **81 tables** |
| 1–10 rows | 107 tables |
| 11–100 | 33 · 101–1k | 18 |
| **>1,000 rows** | **7 tables** |

and **four tables hold 88% of every row on the chain**:

```
36,089  DPDC.DPNF|T|AccountSupplies      17,491  AQP-POOL.AQP|T|DPNFTracker
17,491  AQP-POOL.AQP|T|BenDpnfNonceTotal 15,771  DPDC.DPNF|T|Nonces
```

The distribution is **concentrated, not spread**. Everything else is 11,404 rows — about a minute
of fetching. And the REPL was never the constraint: an **8 MB virtual chain parses and loads in
2.0 s**, so the four-minute run is network, the same network the sources already use.

Measured end to end after the change: **166 tables · 11,455 rows · 2 namespaces · 50 modules ·
204 s**, which is FASTER than the old partial runs, because the old path was re-downloading
module source to resolve column types (`RPS` alone is ~300 KB) — `live_source`'s cache is now
primed from the sources the sandbox already fetched.

## Why the old doctrine could never have worked

A caller cannot enumerate the rows its own entrypoints will touch, because it cannot enumerate
their transitive call path. `SWP|C_IssueStandard` descends through a dozen modules and reads rows
from several more; the caller named five. Each miss cost a **full run to learn ONE table name**,
and the failure named neither hydration nor the table:

- an un-hydrated policy table surfaced as **"None of the guards passed"** (`P|UEV_IMC` enforces
  `UEV_GuardOfAny` over `P|MT`, and `UEV_Any []` fails exactly that way)
- a missing row surfaced as a bare `No value found in table … for key: …`

Getting the list wrong did not degrade a run, it **destroyed** it. A sandbox is supposed to be a
clone of the chain's database; a clone is not something you request field by field.

**The cap is measured, not guessed.** `--maxrows` defaults to 2,000 because the chain has nothing
between 1,574 and 15,771 rows, so it sits in an empty band; `0` means no cap. A deferred table is
NAMED with its size and served by the on-demand row heal. Those four are per-account indexes, so
a simulation only ever wants a handful of their rows.

## Capturing everything exposed that the ENCODER was broken — five ways, all invisible before

This is the second lesson: **opt-in coverage hides encoder bugs in proportion to how little it
covers.** Capture went from ~5 tables to 242, and five defects surfaced that no prior run could
have reached, because nobody had ever asked for a table containing the shape.

| # | defect | how it presented |
|---|---|---|
| 1 | `pact_lit` stripped the LEADING bracket of `[integer]` only, yielding `integer]`, which matches no leaf case | *"untyped integer 8 — schema not resolved"* — named the schema, so it read as a hydration-scope problem |
| 2 | `{"time"}` and `{"timep"}` collapsed to `(time "…")`, which parses whole seconds ONLY | *"time default format parse failure"* — no table, column or row named |
| 3 | a modref (`{"refName", "refSpec"}`) emitted as a plain object | *"schema mismatch. Expected: `module{stoa-ns.StoaAccountReaderV1}`"* |
| 4 | the schema field regex offered `[scalar]` OR `object{X}` OR `scalar` — **never a list of objects**, so `legs:[object{…}]` matched nothing and was DROPPED FROM THE MAP | *"schema not resolved"* — **and resolution had SUCCEEDED**, silently losing one field. This one gap caused ALL ELEVEN exclusions |
| 5 | a nested unqualified schema was looked up in the MODULE when its parent was declared in the INTERFACE | *"nonce-data.ignis: untyped integer 50"* |

**#4 is the one to remember: a missing key and an untyped key are indistinguishable downstream.**
The error message blamed the thing that had worked.

Two more of the same family:

- **Hydration looked at ONE namespace.** `UNITY` lives in `stoa-ns` and its `P|MT` holds the one
  policy row the IMC gate reads. Capture had handled foreign namespaces since
  `foreign_closure()`; hydration had not — so the same gate failure reappeared one namespace over
  from the one just fixed. Found by a sweep that assumed `ouronet-ns` and got *"Module
  ouronet-ns.UNITY has no such member"* for all 12 of its tables.
- **The validator and the emitter decided differently.** `encodable()` and `emit_repl()` each
  walked the row and called `pact_lit` per field, so the undeclared-column filter — added to the
  object branch — applied to NESTED objects and never to a row, because no caller passed a row
  AS an object. A table PASSED validation and FAILED at write. **That is the defect; the failing
  table was the symptom.** One `encode_row()` now decides for both.

`parse-time` is NOT the fix for #2: measured against Pact 5, `%.6N`, `%N` and `%v` all fail to
parse `.676206`. `add-time` is, and it is exact — `diff-time` on the result returns `0.676206`.

## Two findings about the CHAIN, not the tool

**Seven legacy columns are live, and the repo's drift tool cannot see them.** Pact never removes a
stored column: rename a field, redeploy, and every pre-existing row keeps the old one for ever.

```
DEMIPAD|T|Ledger      iz-lkda, funds-lkda, total-lkda-raised, total-wkda-raised, funds-wkda
DEMIPAD|T|Properties  resident-lkda, resident-wkda
```

Six fields where live `DemiourgosLaunchpadV3.DEMIPAD|Properties` declares four — survivors of the
KDA→STOA rename. `_schemadrift.py` exists for exactly this and is GATE-FATAL, but it measures
only the **missing**-field direction (per-field missing count per table); it has no notion of an
EXTRA column. So this violates the 2026-12-01 ruling (*"everything that exists has to exist under
the new rules, as if they were created now"*) invisibly. Writing the declared shape removes them,
since `write` replaces the whole row — so repair is possible, but it is a deploy-round decision
and an owner call whether the check becomes gate-fatal.

**An untagged number is a DECIMAL, and that is now measured rather than feared.** `pact_lit`
refused an untyped integer on the ground that `5` is "a valid wire form for both `5` and `5.0`".
Across EVERY live table with a resolvable schema and at least one row:

```
165 tables · 12,641 typed numeric observations · ZERO counterexamples
  declared `integer` -> wire-tagged {"int": n}      9,862 / 9,862
  declared `decimal` -> NEVER int-tagged                0 / 2,779   (2,155 bare + 624 {"decimal"})
```

Pact tags every integer and never tags a decimal as one. The refusal was guarding an ambiguity
this encoding does not have, and it was not free — it excluded whole tables whose only fault was
a column declared as a bare untyped `object` (`DEMIPAD|T|Ledger.price.boost`), which Pact itself
does not type, so no amount of schema resolution could have saved it.

**Why overriding that safety call is defensible, stated for whoever revisits it.** A column with
a DECLARED type never reaches the inference — the declared branches outrank the wire — and if the
chain ever stopped tagging integers, a declared `integer` written as a decimal would be REJECTED
by Pact's own type check, loudly. The only values that reach it sit inside an untyped `object`,
where a wrong guess WOULD be silent, which is why each inference is written into the emitted
artefact by the same mechanism that declares a substituted guard. **Facts are measured; the
judgement is recorded.** It was acted on only after the FULL sweep — a 90-table sample showing
224/224 was deliberately not enough.

## The process lesson, which cost the owner five test cycles

Four defects were fixed in sequence, each revealed by the previous, **with the owner supplying
the test signal every time**. The cause was shipping a code path nobody had executed end to end
and then peeling it one layer per run:

1. a failed step reported as "never reached"  2. the REPL's error captured and discarded
3. the error matcher looked only at `.repl` origins, but chain failures originate in `_chain.pact`
4. the heal loop treated a refused transaction as a broken module and dismantled the sandbox
5. policy tables never hydrated → `UEV_Any []` → "None of the guards passed"

An unencodable value is therefore **no longer fatal**: the hydration file is DROPPED, NAMED, and
the run continues, so one pass reports every problem table instead of one per 3.5-minute run. It
is survivable only because it is loud — an unseeded table reads as EMPTY, and a step over an empty
table can SUCCEED with a zero, which is the "confidently wrong" outcome this tool refuses
everywhere else. The drop is printed when it happens AND summarised after the heal loop.

**`ChainSpec.hydrate` is still parsed and deliberately ignored.** Do not reintroduce a reader.

## Still open

- `_schemadrift.py` has no extra-column direction (above). Owner call.
- `REPL/tools/_livesandbox_test.py` and `_txchain_test.py` are **not run by `_gate.py`.** They are
  offline and pure, so nothing stops them joining it — and this session is the second time a check
  that nothing executes turned out to be no check at all.
