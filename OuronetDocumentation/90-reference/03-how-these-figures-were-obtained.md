# How these figures were obtained

Every number in this documentation was computed, not remembered. This file carries the command
behind each one so any figure can be re-derived rather than trusted.

The rule exists for a specific reason: three separate rounds of this project found published
figures that had gone stale while **every document agreed with every other one**. Internal
consistency is not evidence. Re-running a command is.

Measured 2026-09-27 against the deployed tree. Re-measured 2026-10-12 after the
interface-membership sweep (StoicSyntax-Prefixes.md §5, owner ruling) added 302 `defun` stubs
to 38 interfaces across 36 sovereign modules -- the only two figures below it moved are `lines`
and `defun`; the rest were unaffected because the sweep adds interface declarations only.

**RE-MEASURED 2026-12-19, and this time EVERY command on this page was re-run rather than the
two the gate names.** `_docsfigures.py` had been failing on `defun` and `lines` for days, and
fixing only those two would have left this page in the state it is a warning about: a set of
figures where some were just checked and the rest merely sit beside them looking checked. What
moved: `lines` 149,206 -> **146,848** (146,903 since PureV75, 151,840 today -- see the notes below; the current figure is named here so this transition record reads as a deliberate comparison rather than a stale copy), `defun` 10,238 -> **10,242** (10,500 today, via 10,246 at the AQP LONG/SHORT split -- named here for the same reason as `lines` above), `defschema` 226 -> **227**,
`deftable` 252 -> **253**, module forms 101 -> **105** (104 distinct), interface forms
100 -> **106**, and the whole deploy-round block below. What did NOT move: `defcap` 1,081 (1,092 today),
`defpact` 6, source files 111.

**RE-MEASURED 2026-12-20 (PureV75).** `lines` **146,848 -> 146,903** (151,840 today), and
nothing else moved:
`defun` 10,242 (10,500 today), `defcap` 1,081 (1,092 today), `defschema` 227 (229 today), `deftable` 253 (257
today), source files 111 all unchanged.
The round adds no definition of any kind -- it adds two three-line writes and the comment block
that explains them, to `1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact`. Recorded as its own line
rather than by editing the 2026-12-19 figures above, because those record a TRANSITION
(`149,206 -> 146,848`, and the figure is 151,840 today) and overwriting the right-hand side
would delete the measurement instead of
superseding it. The +55 is also smaller than it first was: the rationale was written out at BOTH
issuance sites (+86) and then condensed to one canonical block plus a pointer, because a 40-line
justification duplicated verbatim in two adjacent functions is a thing that drifts.

**RE-MEASURED 2026-12-21 (the AQP LONG/SHORT lane split, FIRST HALF).** `lines`
**146,903 -> 147,034** (151,840 today), `defun` **10,242 -> 10,246** (10,500 today), `defschema`
**227 -> 228** (229 today), `deftable` **253 -> 254** (257 today). What did NOT move at this
point: `defcap` 1,081 (1,092 today), `defpact` 6, source files 111 (112 today) — the first half
added no module and no capability. The current figure is named beside each superseded one for the
reason the `lines` row above gives: so the transition reads as a deliberate comparison rather
than a stale copy.

The four `defun` forms are three implementations plus one interface declaration:
`UR_FVT-RG|EnabledRewardLanes` (point-read twin of the lane scan),
`URC_FVT|SettleFvtRewardBundleShort` (point-read twin of the settle bundle) and `WW_RpsLanes`
(the writer that maintains them), with the first also declared on
`AcquisitionRewardPerShareV18`. The schema and table are `FVT|RPS|Lanes` / `FVT|T|RPS|Lanes`.

**RE-MEASURED 2026-12-21 (the SECOND HALF — `AQP-STAKE`, the score-entity index, PureV76).**
`lines` **147,034 -> 147,894** (151,840 today), `defun` **10,246 -> 10,285** (10,500 today),
`defcap` **1,081 -> 1,092**,
`defschema` **228 -> 229**, `deftable` **254 -> 257**, source files **111 -> 112**. `defpact` 6
unchanged.

**This is the first of the three re-measurements in which `defcap` and `source files` moved**, and
both move for the same reason: a NEW MODULE. `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact`
is the 112th file, and its six capabilities — the governance pair, `P|AQP-STAKE|CALLER`, and the
three client `C>` caps — are the six new `defcap` forms. The three new `deftable` forms are
`AQP-STAKE`'s own `P|T` and `P|MT` policy tables plus `RPS.FVT|T|ScoreEntities`; the one new
`defschema` is `FVT|ScoreEntities`.

A new module is therefore the one kind of change that moves EVERY figure on this page at once,
which is worth knowing before reading a drift report: four simultaneous near-misses look like a
documentation failure and are one commit.

**RE-MEASURED 2026-12-21 (the EIGHT stake/unstake twins, folded into PureV76).** `lines`
**147,894 -> 148,611** (151,840 today), `defun` **10,285 -> 10,326 (10,500 today)**. What did NOT move: `defcap` 1,092,
`defschema` 229, `deftable` 257, `defpact` 6, source files 112 — the fold adds no module, no
capability and no storage, which is the whole point of it.

The **41** new `defun` forms are 3 `XE_*StakeFlowWithBundle` doors on AQP-FVT, 8 `C_` twins plus
3 shared `XI_1|` recipes on AQP-STAKE, and 8 wrappers on TS02-C3 — **22 implementations** — with
19 of them also DECLARED on an interface (`AcquisitionFarmsVaultsTreasuriesV16` ×3,
`AcquisitionStakeV1` ×8, `TalosStageTwo_ClientThreeV21` ×8). That 22-and-19 split is the caveat
below in miniature: a `defun` FORM is not a distinct function.

Nothing was deleted, which is the point worth recording: both LONG readers remain. This is the
DUAL doctrine from `pact5/STORAGE-PATTERNS.md` — a set stored BOTH ways, with the client choosing
— so the line count grows by design rather than by accretion.

Added as its own dated line for the reason the 2026-12-20 entry gives: the block above records a
TRANSITION, and overwriting its right-hand side would delete a measurement instead of superseding
it.

---

## The size of the system

Run from the Pact repo root. **Scope is `1_SOVEREIGN` + `2_CITIZEN`** — the sandboxes
(`0_Stoa/`, `00_KadenaSandbox/`, `00_StoaSandbox/`) and `0_Sample/` are excluded, which is why
these figures are smaller than `OuronetInformational/MODULE-INDEX.md`'s. That file counts the
whole tree and reports 152 modules, 433 schemas and 423 tables. Both are correct at their own
scope; quoting one with the other's label is the mistake to avoid.

> Note the near-collision that USED to wait here: MODULE-INDEX reports **423 tables** and the
> registry reported **423 client entrypoints** — two unrelated quantities that were equal.
> **As of 2026-10-05 the entrypoint count is 427 and they have diverged.** The trap sprang in
> the most useful way possible: anyone who had filed "423" as one fact about Ouronet now holds
> one number that is still right and one that is not, with nothing in the number to say which.
> MODULE-INDEX still reports 423 tables; that half did not move.

```bash
# source files -- NOT modules; a file may hold an interface and a module together
find 1_SOVEREIGN 2_CITIZEN -name "*.pact" | wc -l                            # 113

# lines
find 1_SOVEREIGN 2_CITIZEN -name "*.pact" -exec cat {} + | wc -l             # 151,840

# definitions, by kind
for k in defun defcap defschema deftable defpact; do
  printf "%-10s %s\n" "$k" \
    "$(grep -rhoE "^\s*\($k " --include=*.pact 1_SOVEREIGN 2_CITIZEN | wc -l)"
done
# defun 10500 · defcap 1092 · defschema 232 · deftable 259 · defpact 6
#
# AND `defun` HAS NOW DRIFTED ON THIS LINE TOO (2026-12-25), which the note below predicted
# for `defcap` and did not expect to apply to itself. The reason is worth more than the
# correction: this is the ONLY place in the documentation that writes the count WITHOUT A
# THOUSANDS SEPARATOR. A sweep that updates `10,405` finds every other site and silently
# skips this one, so the figure survived two passes that were looking straight at it.
# `_docsfigures.py` caught it because its near-miss pattern accepts `[,]?` -- the checker
# was written to be spelling-agnostic and the greps were not.
#
# NOTE: `defun` AND `defcap` are now both gate-checked by _docsfigures.py, as of 2026-11-22.
# `defcap` was not, and it drifted THREE TIMES on this very line -- each time by a handful,
# against a tree that had moved. That is the hazard of an unchecked number sitting beside
# checked ones: it reads as though it were checked too, and nothing contradicts it. Both
# figures now carry a LABEL TEMPLATE in the tool, because a bare four-digit count is not
# distinctive enough for a presence check to mean anything. Re-run the loop, do not trust this.
#
# THE OLD DIGITS ARE GONE FROM THIS NOTE ON PURPOSE (2026-11-23). It used to quote the stale
# values, and once `defcap` became a tracked figure those illustrations began tripping the
# checker's own NEAR-MISS rule, which
# reads any number within 1% of a tracked figure as a stale copy. It is right to: a regex
# cannot tell an example from a leftover. A cautionary tale that fails the gate every time the
# count moves is a tale nobody keeps; the lesson survives without the digits.

# modules and interfaces -- count the FORMS, at column 0
grep -rhoE '^\(module [^ ]+'    --include=*.pact 1_SOVEREIGN 2_CITIZEN | wc -l          # 105
grep -rhoE '^\(module [^ ]+'    --include=*.pact 1_SOVEREIGN 2_CITIZEN \
  | awk '{print $2}' | sort -u | wc -l                                       # 104 distinct
grep -rhoE '^\(interface [^ )]+' --include=*.pact 1_SOVEREIGN 2_CITIZEN | wc -l         # 106
```

**Why 105 module forms but 104 names.** `2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact` declares
`(module CADUCEUS GOV` twice at column 0 — an abandoned section skeleton at line 1, the real
module at line 83. No live consequence: the file is a scaffold, excluded from the deploy round
with that reason recorded in `Deploy/MANIFEST.md`. It is mentioned because a figure that differs
from its neighbour by one invites the assumption of a miscount.

**CORRECTED 2026-09-27 — this file previously reported 68 interfaces, and the command printed
right beside the figure is what proves it wrong:**

```bash
grep -rloE "^\(interface " --include=*.pact 1_SOVEREIGN | wc -l             # 71
```

`-l` counts **files that contain a match**, not matches, and the scope omits `2_CITIZEN`. So 68
was "files in the sovereign tree holding at least one interface" wearing the label "interfaces".
The real figure is **106**. It reached the front page of the documentation.

This is the failure this whole file was written to prevent, and it happened anyway — inside the
file, one line below the rule. The lesson is not "be careful": it is that **a command sitting
next to a figure is not the same as a command that produced it.** Which is why the figures that
matter are now regenerated and diffed by a tool rather than transcribed — see `../MAINTAINING.md`.

**A caveat on `defun` 10,500.** Pact declares a function in the interface AND defines it in the
implementing module, so that count includes both. It is the number of `defun` FORMS in the tree,
which is what the command measures and what this documentation claims — not the number of
distinct callable functions. Where the distinct figure matters, the registry's 427 client
entrypoints is the honest one.

## The deploy round

```bash
ls Deploy/1_Pure/*.pact | wc -l                                              # 18 files
python3 REPL/tools/_deploybundle.py --check | grep 'module-deploy'           # 17 transactions
grep -hoE '^\(module [^ ]+'    Deploy/1_Pure/*.pact | awk '{print $2}' | sort -u | wc -l   # 82
grep -hoE '^\(interface [^ )]+' Deploy/1_Pure/*.pact | awk '{print $2}' | sort -u | wc -l   # 6
```

18 files, 17 module-deploy transactions, plus one MANUAL init step the tool numbers in sequence
with them (`deploy-stage02 · AQP-BOOT Step0 WireImcAndGovernor`) — so the printed plan runs to
18 numbered steps, of which 17 deploy anything. One file in the deploy chain is not part of the
current round (`00_DPMF.pact`, archive mode), which `_deploybundle.py` reports explicitly rather
than silently. The round carries 82 of the tree's 104 distinct module names; every exclusion is
listed with a reason under *"Modules in the tree that this plan does NOT deploy"* in
`Deploy/MANIFEST.md`.

**SIX INTERFACES, NOT EIGHTY-FIVE, AND THAT IS NOT A MISCOUNT.** This figure fell by an order of
magnitude and the reason is worth stating, because "a from-scratch deploy of 82 modules carrying
6 interfaces" reads as a broken round. It is an UPGRADE round — `--check` prints
`table mode : upgrade` — so it re-sends module BODIES against interfaces that are already on
chain. Verified rather than assumed: `Deploy/LIVE-INTERFACES.json`, probed 2026-12-19, lists
**119** live interfaces, and the six the round still carries are exactly the ones that were not
yet among them when it was cut (`AcquisitionFarmsVaultsTreasuriesV15`, `StoaAccountReaderV1`,
`StoaPolicyV1`, `UnityMakerV2`, `UnityVestaVaultV1`, `UnityWrapV1`). A genuinely from-scratch
boot is `Deploy/MANIFEST.md`'s own plan, which is a different artefact with a different count —
see `OuronetInformational/HOW-DEPLOY-ROUNDS-WORK.md`, which exists because that distinction has
been got wrong before.

Hand-deployed batches live alongside: `Deploy/2_Init/` (8), `Deploy/3_Assets/` (16) and
`Deploy/PureV2/` (35, the one-at-a-time AppReads and upgrade transactions).

## The client surface

```bash
python3 -c "import json; r=json.load(open('Deploy/OURONET-REGISTRY.json')); \
  print(len(r['entrypoints']), 'entrypoints;', len(r['previews']), 'previews;', r['surfaceHash'])"
# 427 entrypoints; 432 previews; <a 16-hex surface hash>
```

**`surfaceHash` is deliberately NOT quoted as a figure in this documentation**, and the reason is
worth more than the value would be.

It is a sha256 over the whole `entrypoints` + `previews` body — which includes each entrypoint's
GHOST block, not just its callable signature. So it moves when an *example value* changes, with no
contract change at all. It moved **twice on 2026-09-27** — once for the ghost `use` tags, once for
fifteen added example values — with zero entrypoints changed and zero divergences reported in
either run. A figure that volatile, printed in prose, is stale within the day and teaches a reader
to distrust the neighbouring figures that are not.

Treat a moved `surfaceHash` as *"something in this artefact changed"*, never as *"the callable
surface changed"*. The **divergence count** answers that second question, and that is the number
worth reading:

```bash
python3 REPL/tools/_registry.py --probe | grep divergence     # 0 deployed/repo divergence(s)
```

The rule this illustrates generalises: **quote a figure only if it is stable enough to be worth
checking.** Everything else gets its command.

`Deploy/OURONET-REGISTRY.json` is GENERATED from the deployed contracts, not from the repo. It
is the authority for what is callable.

## Is that snapshot still true of the chain?

```bash
python3 REPL/tools/_registrylive.py          # 12 modules, 12 current, 0 drifted
```

This matters more than it looks. The registry's other guards compare the artefact to a **copy of
itself**; only this one asks the chain. A Pact module hash changes on any redeploy, so twelve
`describe-module` calls are a complete answer rather than a sample.

## The test suite

```bash
python3 REPL/tools/_gate.py                  # 26,128 assertions, GATE GREEN
```

The gate is the authority on the assertion count. `OuronetInformational/ARCHITECTURE/
REPL_SUITE_STATS.md` is generated from it and is diffed by the gate itself, so a figure quoted
from that file cannot silently drift.

## Per-module facts

`OuronetInformational/MODULE-INDEX.md` is generated from the tree and carries each module's
path, tables, functions and one-line purpose. Regenerate with the tool named in its own header
rather than editing it.

## Figures read from the chain

Anything describing live state — which pools exist, which recovery variants a pool offers, what
an operation costs — was read with an unsigned `/local` call at the time of writing. Those are
marked in place with the date, because unlike the figures above **they can change without anyone
editing a file.**

Example, the shape used throughout:

```
(ouronet-ns.ATS.UR_ToggleColdRecovery "SilverStoaPillar-O136CBn22ncY")   -> true
```

## If a figure here disagrees with the code

The code is right and this file is stale. Re-run the command, fix the number, and say in the
commit that it had drifted — a silently corrected figure teaches nobody how long it was wrong.
