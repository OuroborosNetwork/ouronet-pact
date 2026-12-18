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

print()
if FAILS:
    print(f"{len(FAILS)} FAILURE(S):\n")
    for f in FAILS:
        print("  - " + f)
    sys.exit(1)
print("all _txchain checks pass")
