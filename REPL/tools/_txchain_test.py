#!/usr/bin/env python3
"""Unit tests for `_txchain.py`'s THREADING and PARSING -- where a wrong answer is silent.

    python3 REPL/tools/_txchain_test.py

WHY THESE AND NOT A REPLAY TEST. The replay needs a virtual chain and the `pact` binary; running
the tool exercises it. What running it does NOT catch is the two pure functions whose failures
produce a confident, plausible, wrong result -- and both failed exactly that way on 2026-12-18,
on their first run:

  thread     substituted the braces but not the surrounding QUOTES, turning
               (SWP|C_SetFee "{{swpair}}" 0.3)
             into
               (SWP|C_SetFee "(sim-scratch.get "swpair")" 0.3)
             which is a string literal followed by a syntax error -- and, had the argument been
             in a position where a bare call parsed, would have threaded nothing while looking
             threaded. Same bug, same fix, as OuronetUI's own `threadOne`.

  parse_run  anchored its markers with `^`, but Pact's `print` WRAPS OUTPUT IN QUOTES, so no line
             starts with `@@STEP`. It matched zero rows while the markers sat plainly in the
             output, and reported a chain that ran fine as one that "did not run" -- the worst
             direction for this to fail in, because NOT REACHED is what a real abort looks like.

Every case below is one of those, reduced, plus the invariants that make a green chain result
mean something.
"""
import importlib.util, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))


def _imp(name, path):
    sp = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(sp)
    sys.modules[name] = m
    sp.loader.exec_module(m)
    return m


tx = _imp("txchain_under_test", os.path.join(HERE, "_txchain.py"))

FAILS = []


def check(label, got, want):
    if got != want:
        FAILS.append(f"{label}\n     got:  {got!r}\n     want: {want!r}")
        print(f"  FAIL  {label}")
    else:
        print(f"  ok    {label}")


def check_raises(label, fn):
    try:
        fn()
    except Exception:
        print(f"  ok    {label}")
        return
    FAILS.append(f"{label}\n     expected a refusal, got none")
    print(f"  FAIL  {label}")


print("thread -- the quotes are part of the placeholder")
check("a QUOTED placeholder becomes a bare call, quotes consumed",
      tx.thread('(F "{{sp}}" 0.3)', {"sp"})[0],
      '(F (sim-scratch.get "sp") 0.3)')
check("a BARE placeholder also resolves (non-string argument position)",
      tx.thread("(F {{n}})", {"n"})[0],
      '(F (sim-scratch.get "n"))')
check("both forms in one step, independently",
      tx.thread('(F "{{a}}" {{b}})', {"a", "b"})[0],
      '(F (sim-scratch.get "a") (sim-scratch.get "b"))')
check("the SAME name twice is threaded at both sites",
      tx.thread('(F "{{a}}" "{{a}}")', {"a"})[0],
      '(F (sim-scratch.get "a") (sim-scratch.get "a"))')
check("code with no placeholder is returned untouched",
      tx.thread('(F "literal")', {"a"})[0], '(F "literal")')
check_raises("an UNCAPTURED name is refused, never left in place",
             lambda: tx.thread('(F "{{missing}}")', {"sp"}))

print("\nthread -- the negative control: brace-only substitution was the bug")
# If this ever stops producing the broken form, the comment in `thread` has stopped describing a
# reachable mistake and both should be revisited together.
broken = '(F "{{sp}}" 0.3)'.replace("{{sp}}", '(sim-scratch.get "sp")')
check("brace-only replacement leaves the call INSIDE a string literal",
      broken, '(F "(sim-scratch.get "sp")" 0.3)')

print("\nsigs_form -- scoped and unscoped are different signatures")
check("a signer with no caps signs UNSCOPED (empty cap list)",
      tx.sigs_form([{"key": "A"}]),
      '(env-sigs [{"key": "A", "caps": []}])')
check("a signer WITH caps is scoped to exactly those",
      tx.sigs_form([{"key": "B", "caps": ['(ns.M.CAP "x")']}]),
      '(env-sigs [{"key": "B", "caps": [(ns.M.CAP "x")]}])')
check("no signers at all emits nothing, rather than an empty env-sigs",
      tx.sigs_form([]), None)

print("\nparse_run -- Pact's print wraps output in quotes")
spec = tx.ChainSpec("ns", [
    {"label": "one", "code": "1"},
    {"label": "two", "code": "2"},
    {"label": "three", "code": "3"},
])
out = '"@@STEP 1 POOL-abc"\n"@@GAS 1 39"\n"@@STEP 2 used POOL-abc"\n"@@GAS 2 10"\n'
rows = tx.parse_run(out, spec)
check("a step that printed is ok with its real result", (rows[0]["ok"], rows[0]["result"]),
      (True, "POOL-abc"))
check("its gas is the per-step figure, not a running total", rows[0]["gas"], 39)
check("the second step's gas is its own", rows[1]["gas"], 10)
check("a step that never printed is UNKNOWN, not failed", rows[2]["ok"], None)
check("every declared step is reported, run or not", len(rows), 3)

print("\nparse_run -- the negative control: anchoring was the bug")
check("an unquoted-anchored search finds nothing in quoted output",
      len([l for l in out.splitlines() if l.startswith("@@STEP")]), 0)

print("\nparse_run -- an ERROR ECHO must not be read as a result")
# Pact echoes the SOURCE of a failing form, and the source contains the marker because the marker
# lives in the `format` template. Matching the marker anywhere reported that echo as the step's
# result while the step had actually failed -- a green row over a red transaction.
echo = ('"@@STEP 1 fine"\n"@@GAS 1 7"\n'
        '  66 | (print (format "@@STEP 2 {}" [(boom)]))\n')
rows2 = tx.parse_run(echo, tx.ChainSpec("ns", [{"code": "1"}, {"code": "2"}]))
check("the real print is read", (rows2[0]["ok"], rows2[0]["result"]), (True, "fine"))
check("the echoed SOURCE of the failing step is NOT", rows2[1]["ok"], None)

print("\nChainSpec -- a step with no code is refused at construction")
check_raises("empty step", lambda: tx.ChainSpec("ns", [{"label": "x"}]))

print("\nbuild_chain_replay -- the shape the sandbox needs")
spec2 = tx.ChainSpec("ns", [
    {"label": "mint", "code": "(M)", "capture": {"name": "id", "expr": "(at 0 RESULT)"}},
    {"label": "use", "code": '(U "{{id}}")'},
], signers=[{"key": "A"}])
repl = tx.build_chain_replay(spec2, [";; chain"])
check("gas metering is enabled, or every figure would be a zero that looks measured",
      '(env-gasmodel "table")' in repl, True)
check("gas is zeroed PER transaction, so a figure is per-step",
      repl.count("(env-gas 0)"), 2)
check("each step is its own transaction", repl.count("(begin-tx"), 3)   # +1 scratchpad
check("the capture writes through the scratchpad",
      '(sim-scratch.put "id" (at 0 __r))' in repl, True)
check("the consumer reads it back rather than carrying a baked literal",
      '(U (sim-scratch.get "id"))' in repl, True)
check("the signer set is emitted once per step", repl.count("(env-sigs"), 2)

print("\nparse_run -- the FAILING step is named, and its reason travels with it")
# Added 2026-12-19, after a chain whose FIRST step failed reached the operator as
# "0 passed, 14 never reached" with no cause anywhere on the screen. TWO defects made that one
# sentence: `parse_run` marked a FAILED step `None` -- indistinguishable from never-reached --
# and the REPL's own error was captured by `_livesandbox.py` and then discarded. The error text
# sat in the buffer the whole time; reading it meant re-running the generated script by hand.
failspec = tx.ChainSpec("ns", [{"label": "one", "code": "1"},
                               {"label": "two", "code": "2"},
                               {"label": "three", "code": "3"}])
failout = ('"@@STEP 1 fine"\n"@@GAS 1 12"\n'
           "_replay.repl:71:31: Module ouronet-ns.DALOS has no such member: UR_Nope\n"
           " 71 | (print ...)\n"
           "Load failed\n")
frows = tx.parse_run(failout, failspec)
check("the step that reported is still ok", frows[0]["ok"], True)
# THE CORRECTION ITSELF. A chain stops at its first abort, so the first step that did not report
# is the one that FAILED -- not an unknown. Called unknown, it said "the chain never started"
# about a chain that started and was refused.
check("the first non-reporting step is FAILED, not unknown", frows[1]["ok"], False)
check("and it carries the REPL's own error", "no such member" in str(frows[1]["result"]), True)
check("steps after the break are still UNKNOWN -- they genuinely did not run",
      frows[2]["ok"], None)

print("\nparse_run -- over-attribution is the mirror defect, and is guarded")
# If nothing went wrong in the REPL, a step that did not report is still unknown. Blaming it
# would be the old bug pointing the other way.
quiet = tx.parse_run('"@@STEP 1 ok"\n', tx.ChainSpec("ns", [{"code": "1"}, {"code": "2"}]))
check("no error in the output means no step is blamed", quiet[1]["ok"], None)

print("\nreplay_error -- the one line that was being thrown away")
check("a located Pact error is extracted, carets and all discarded",
      tx.replay_error("_replay.repl:71:31: Module X has no such member: Y\n 71 | (...)"),
      "Module X has no such member: Y  [_replay.repl:71]")
# A `.pact` ORIGIN COUNTS. This is the correction that mattered: a step calling into the virtual
# chain fails inside `_chain.pact`, not in the `.repl` that invoked it, so a `.repl`-only matcher
# skipped every real chain failure and reported "no located Pact error" instead.
check("a `_chain.pact` origin is matched too, not just `.repl`",
      tx.replay_error("/tmp/sbx/_chain.pact:98231:12: Insufficient balance\n"),
      "Insufficient balance  [_chain.pact:98231]")
# The heal loop retries, so earlier passes leave their errors behind; the LAST origin is the one
# that stopped the final run.
check("the LAST origin wins, because the heal loop leaves earlier ones in the buffer",
      tx.replay_error("_chain.pact:1:1: first\n_chain.pact:2:2: final\n"),
      "final  [_chain.pact:2]")
check("an unlocated abort hands back the tail rather than an apology",
      "something broke" in (tx.replay_error("noise\nsomething broke\nLoad failed\n") or ""),
      True)
check("a bare abort still says something rather than nothing",
      tx.replay_error("Load failed\n") is not None, True)
check("clean output yields no error", tx.replay_error('"all fine"\n'), None)

print("\nbuild_chain_replay -- a SUBSTITUTED guard must be satisfiable, or it is a false negative")
# `_livetables` replaces capability/user guards it cannot reconstruct with a placeholder keyset
# holding one key. That key was in no `env-sigs`, so every `enforce-guard` against a substituted
# column was a CERTAIN failure rather than the formality the tool advertises -- which made every
# smart-account flow, and every account carrying a `u:` composite custody guard, unsimulatable.
sub_on = tx.build_chain_replay(
    tx.ChainSpec("ns", [{"label": "a", "code": "1"}], substitute_guards=True), ["(boot)"])
check("the placeholder key can sign when substitution is on",
      tx.SUBSTITUTED_GUARD_KEY in sub_on, True)
sub_off = tx.build_chain_replay(
    tx.ChainSpec("ns", [{"label": "a", "code": "1"}], substitute_guards=False), ["(boot)"])
# A spec that opted OUT is testing real authorisation; a skeleton key would void exactly that.
check("and cannot when substitution is off", tx.SUBSTITUTED_GUARD_KEY in sub_off, False)
check("the constant matches `_livetables.SUB_KEY`, which is what it has to equal",
      'SUB_KEY = "' + tx.SUBSTITUTED_GUARD_KEY + '"'
      in open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                           "_livetables.py"), encoding="utf-8").read(), True)

# ── THE SCRATCHPAD MUST CARRY WHAT A STEP ACTUALLY RETURNS ───────────────────────────────────
#
# The slot was `v:string` with `put (k:string v:string)`, which assumes every captured value is a
# string. A Talos issuance returns a LIST: `TS01-C3.SWP|C_IssueStandard:list` hands back
# `[swpair token-lp ...]`, and the pool wizard captures the WHOLE list deliberately -- the pool
# queue reads `(at 0 ...)`, the farm tail reads `(at 1 ...)`, and a step may carry only ONE
# `capture`. Against a string slot that is an immediate
#
#     Runtime typecheck failure, argument is list, but expected type string
#
# at step 1 of 14 -- reported against `_replay.repl`, correctly (the fault was in the generated
# step, not in a live module) but naming the SCRATCHPAD'S type rather than the capture that
# overflowed it. Two halves of one feature, written against different assumptions about what a
# capture may hold, and nothing checked that they agreed.
#
# Measured in Pact: an untyped field round-trips a list intact -- `(at 1 (get "k"))` gives `y`
# for `["x" "y" "z"]` -- and leaves a plain string exactly as it was. Widening costs nothing.
check("the scratchpad slot is UNTYPED, so a list survives a transaction boundary",
      "(defschema slot v)" in tx.SCRATCH_SRC, True)
check("and `put` does not demand a string either",
      "(defun put (k:string v) " in tx.SCRATCH_SRC, True)
check("nor does `get` promise one",
      "(defun get (k:string) " in tx.SCRATCH_SRC, True)
# THE OLD SHAPE MUST NOT COME BACK. Re-adding `:string` reads like a tightening and is a
# 14-step outage.
check("no string annotation survives in the slot plumbing",
      "v:string" not in tx.SCRATCH_SRC and "get:string" not in tx.SCRATCH_SRC, True)

print()
if FAILS:
    print(f"{len(FAILS)} FAILURE(S):\n")
    for f in FAILS:
        print("  - " + f)
    sys.exit(1)
print("all _txchain checks pass")
