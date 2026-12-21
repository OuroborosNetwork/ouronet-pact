# A routine red gate hid three real failures behind it

**2026-12-19.** The gate had been red since 2026-12-18 on one thing: two cross-cutting figures
quoted in `OuronetDocumentation/` PROSE that the tree no longer supported. The checkpoint commit
of that date says so in its own message — *"THE GATE IS RED, ON ONE THING, AND IT NEEDS A HUMAN
WHO IS NOT ME"* — and names `_docsfigures.py`.

It was not one thing. `_gate.py` exits at the FIRST failure, so a check that fails early hides
every check after it. Correcting those two figures revealed **three further failures**, in
sequence, each of which had been invisible for exactly as long:

| order | what surfaced | pre-existing? |
|---|---|---|
| 1 | `_docsfigures.py` — `contract lines` and `defun count` stale in prose | yes, 1 day |
| 2 | **`_livetables.py --check` — THE MODE NO LONGER EXISTS** | yes, 1 day |
| 3 | `_conformance.py` — 126 violations (120 missing `;;Protection:`, 6 missing `;;Enforce:`) | yes |
| 4 | the assembled Audit Book stale against its chapter sources | caused by (1)'s fix |

## The one that matters: a gate-fatal check was DELETED and nothing could say so

`_livetables.py` was written on 2026-09-25 for one purpose, recorded in its own commit:
*"Eight tables were never created on mainnet; that is why token amounts are blank."*
`_deploybundle.py` comments out a module's `(create-table …)` calls when it believes the module
is already live; for round V1 that belief came from a two-entry hand-maintained list, 161
create-tables shipped commented, and eight were for tables that did not exist. The SWPT three
took every token price down with them — `SWPI::URC_TokenDollarPrice` reads the path cache, a
missing-table error is **not catchable**, so the True Fungibles and Orto Fungibles pages rendered
no amounts at all. `--probe` asked mainnet and wrote `Deploy/LIVE-TABLES.json`; `--check` was
offline and gate-fatal and required every suppressed create-table to be recorded as PRESENT.

On **2026-12-18** a session wrote a COMPLETELY DIFFERENT TOOL — live ROW hydration for the
virtual-chain sandbox — and gave it that filename. 560 insertions, 334 deletions. `--probe`,
`--check` and the `SHIPPING` queue went with the old contents. `_gate.py` kept calling
`_livetables.py --check`, and the new tool returns **2** on an unrecognised invocation, so the
step did not quietly pass — it became **permanently fatal**, and no one saw it for a day because
`_docsfigures.py` failed first.

**The half that was worse than the dead gate step.** `Deploy/LIVE-TABLES.json` is read by
`_deploybundle.py` and `_newcolumnsafety.py`, and `--probe` was its ONLY writer. So the evidence
two tools make decisions from had no way to be refreshed.

**Restored as `REPL/tools/_tableevidence.py`** (`git show 22b81407^:REPL/tools/_livetables.py`),
gate repointed. Renamed rather than restored in place: the new `_livetables.py` has real consumers
(`_livesandbox.py` invokes it, `SPEC-round-simulator.md` documents it), so taking the name back
would re-run the collision from the other side. On restore it reported
*"244 suppressed create-table(s), 243 confirmed on chain, 1 queued for repair"* — i.e. it had
real work to do the whole time.

## The lessons

1. **A FILENAME IS AN INTERFACE.** Two tools, two names. A new tool that reuses an existing
   tool's filename silently replaces every caller's contract, and `_toolpaths.py` cannot see it:
   the path still resolves, it is the MODE that is gone.
2. **"The gate is red on one thing" is never knowable while it is red.** `_gate.py` exits at the
   first failure, so the only honest statement is *"the gate is red on at least one thing, and
   what lies after it is unknown."* The 2026-12-18 message asserted the stronger claim, in good
   faith, and it was wrong by three.
3. **This is `_mocknet.py`'s own warning arriving from a different direction** — *a failure that
   is routine stops being read.* It did not stop being read because it was ignored; it stopped
   being read because it was FIRST.
4. **A tool whose `--check` is gate-fatal should fail LOUDLY on an unknown mode.** Returning 2
   with a docstring is correct for a human at a prompt and indistinguishable from a real finding
   to a gate. Worth considering: `_gate.py` could assert the mode exists before trusting the exit
   code.

## Also found, and NOT fixed — needs an owner ruling

`_xprotect.py --write` filled the 120 missing `;;Protection:` lines (comment-only; `Deploy/` is
byte-identical because comments are stripped at emit) and reported **one genuinely UNPROTECTED
`X_`**: `04_RPS.pact:2568 XI_DomScalar`. It is a **pure read** — it writes nothing, derives a
decimal from `UR_FVT|FvtClass` / `URH_FvtEnabledScoreEntityIdsForFvt` / a modref sum — so there
is no exploitable hole, but by the prefix canon it is not an `X_` at all. It should be `URHC_`
(it reaches a heavy scan).

**Not renamed, because it is declared in RPS's own interface**, and RPS's interface is the
186-function one that seven modules bind — so the rename is an interface bump plus the full
cascade plus a deploy round. One real in-module call site (`04_RPS.pact:3823`); the rest are REPL
references and two prose mentions in `03b_DOM.pact`. The generator's honest
`;;Protection: !! UNCLASSIFIED — no protection found` line now stands in the source, and
`_conformance.py` accepts it because the line AGREES with what the source does.
