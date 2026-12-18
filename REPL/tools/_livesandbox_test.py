#!/usr/bin/env python3
"""Unit tests for `_livesandbox.py`'s SCANNING, which is where every wrong answer came from.

    python3 REPL/tools/_livesandbox_test.py

WHY THESE AND NOT A REPLAY TEST. The replay needs a chain and the `pact` binary; it is exercised
by running the tool. What cannot be exercised that way -- because it fails SILENTLY and plausibly
-- is the three pure functions that decide load order and read failures. On 2026-10-24 each of
them produced a confident, wrong, chain-level conclusion:

  deps_of        omitted direct qualified calls, so AQP-INFO sorted BEFORE AQP-SCORE and the load
                 failed with "Module AQP-SCORE has no such member: URCi_RotateOwnership" -- which
                 reads as a missing function. It was a missing EDGE. Live AQP-SCORE defines it.
  strip_noise    was a regex and mis-paired quotes across Pact's `\\` doc-string continuation, so
                 prose counted as code. One false AQP-ANK -> AQP-POOL edge made the graph cyclic
                 and nearly produced a design built around "cycles are inherent in live state".
  error_origin   did not exist: a bare search for `_chain.pact:\\d+` matched STACK FRAMES, so a
                 failure in the round's own file was blamed on a live module, excluded, blamed on
                 the next frame, and so on -- 20+ modules reported "broken on chain" from one
                 round-level error.

Every case below is one of those, reduced.
"""
import importlib.util, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
_sp = importlib.util.spec_from_file_location("_livesandbox", os.path.join(HERE, "_livesandbox.py"))
LS = importlib.util.module_from_spec(_sp)
sys.modules["_livesandbox"] = LS
_sp.loader.exec_module(LS)

FAILED = []


def check(name, got, want):
    if got == want:
        print(f"  ok   {name}")
    else:
        print(f"  FAIL {name}\n         got:  {got!r}\n         want: {want!r}")
        FAILED.append(name)


# ---- strip_noise ---------------------------------------------------------------------------
print("strip_noise")

check("drops a `;` comment",
      LS.strip_noise("(defun f ()) ;; calls AQP-POOL.foo\n").strip(),
      "(defun f ())")

check("collapses a plain string",
      LS.strip_noise('(enforce x "mentions AQP-POOL.foo")'),
      '(enforce x "")')

# THE REGRESSION. This is the repo's @doc convention, and the regex version mis-paired these
# quotes and left the prose behind -- manufacturing the one edge that made the graph cyclic.
CONTINUED = '''(defun f ()
    @doc "first clause \\
         \\ second clause via AQP-POOL.something \\
         \\ third clause"
    (+ 1 2)
)'''
check("a `\\`-continued @doc leaks NOTHING (the false-cycle regression)",
      "AQP-POOL" in LS.strip_noise(CONTINUED),
      False)

check("...while real code around it survives",
      "(+ 1 2)" in LS.strip_noise(CONTINUED),
      True)

check("an escaped quote inside a string does not end it",
      "SECRET" in LS.strip_noise('(x "a \\" SECRET b") (y)'),
      False)


# ---- deps_of -------------------------------------------------------------------------------
print("deps_of")

# THE INTERFACE NAMES ARE BOUND ONCE AND INTERPOLATED, NOT SPELLED OUT PER CASE.
#
# `deps_of` only ever reports a name that is IN the universe it is given, so a fixture whose
# input names `OuronetDalosV4` while its universe declares `V3` tests nothing -- it asserts that
# an unknown name is dropped, which is a different function, and it reports the mismatch as a
# failure of modref extraction.
#
# THAT HAPPENED. A blanket `OuronetDalosV3` -> `V4` version rename swept the tree and hit this
# file: it rewrote the modref case's INPUT and left `UNI`/`IFACES` on V3, so "a modref needs BOTH
# the interface and the bound module" went red while modref extraction was perfectly correct.
# Found 2026-12-07, already in the working tree, and not in the gate -- so nothing had reported
# it. Interpolating from one binding makes the next such rename either hit every use or none.
DALOS_IFACE = "OuronetDalosV3"
BRD_IFACE = "BrandingV3"
UNI = {"AQP-SCORE", "AQP-POOL", "DALOS", "BRD", DALOS_IFACE, BRD_IFACE}
IFACES = {DALOS_IFACE, BRD_IFACE}
# A fixture that names an interface outside its own universe is inconsistent, and the symptom is
# a FALSE failure in the case below rather than an error here. So say so here.
assert DALOS_IFACE in UNI and DALOS_IFACE in IFACES, "fixture universe is inconsistent"

check("`implements` is an edge",
      LS.deps_of(f"(implements {DALOS_IFACE})", UNI, IFACES),
      {DALOS_IFACE})

check("a modref needs BOTH the interface and the bound module",
      LS.deps_of(f"(ref-DALOS:module{{{DALOS_IFACE}}} DALOS)", UNI, IFACES),
      {DALOS_IFACE, "DALOS"})

# THE REGRESSION that produced the "no such member" misdiagnosis.
check("a DIRECT QUALIFIED CALL is an edge (the AQP-INFO -> AQP-SCORE regression)",
      LS.deps_of("(AQP-SCORE.URCi_RotateOwnership score-id)", UNI, IFACES),
      {"AQP-SCORE"})

check("a qualified mention in PROSE is not an edge",
      LS.deps_of(';; Executes via AQP-SCORE.URCi_RotateOwnership.\n(+ 1 2)', UNI, IFACES),
      set())

check("a qualified mention in a @doc STRING is not an edge",
      LS.deps_of('@doc "Executes via AQP-POOL.foo."', UNI, IFACES),
      set())

check("names outside the live universe are ignored",
      LS.deps_of("(SomeThingElse.fn x)", UNI, IFACES),
      set())

check("a decimal literal is never mistaken for a qualified call",
      LS.deps_of("(enforce (>= amount 1.0) \"\")", UNI, IFACES),
      set())


# ---- error_origin --------------------------------------------------------------------------
print("error_origin")

# THE REGRESSION. The origin is the round's file; the `at(...)` frame names `_chain.pact`. A bare
# search for `_chain.pact:\d+` matched the FRAME and blamed a live module for the round's error.
TRACE = (
    '/x/Deploy/PureV13/04_deploy.pact:325:16: Error during database operation: Table X not found\n'
    ' 325 |                 (keys FVT|T|RPS|Global)\n'
    '  at(ouronet-ns.RPS.AA_MigrateMinInject.{h}):/x/Deploy/.livesandbox/_chain.pact:54235:1-9\n'
    'Load failed\n'
)
org = LS.error_origin(TRACE)
check("attributes to the ORIGIN file, not to a stack frame",
      os.path.basename(org[0]), "04_deploy.pact")
check("...and recovers the origin's line", org[1], 325)
check("...and the message", org[2].startswith("Error during database operation"), True)

check("a genuine in-chain failure IS attributed to _chain.pact",
      os.path.basename(LS.error_origin(
          '/x/_chain.pact:54235:109: Module AQP-SCORE has no such member: URCi_RotateOwnership\n'
      )[0]),
      "_chain.pact")

check("no Pact error at all -> None", LS.error_origin("all good\n"), None)


# ---- module_at_line ------------------------------------------------------------------------
print("module_at_line")
SPANS = [(1, 50, "DALOS"), (51, 120, "BRD"), (121, 200, "IGNIS")]
check("maps a line to its owning module", LS.module_at_line(SPANS, 60), "BRD")
check("boundary line belongs to its span", LS.module_at_line(SPANS, 121), "IGNIS")
check("a line past the end maps to nothing", LS.module_at_line(SPANS, 9999), None)


# ---- declares_a_deploy ----------------------------------------------------------------------
print("declares_a_deploy")

# THE REGRESSION, 2026-12-07. 24 queued function calls replayed as a round of ZERO deploys and
# the tool printed "ROUND OK -- 0 transaction(s) composed clean". A green verdict over an empty
# replay. This predicate is what separates "judgeable" from "skipped", so it decides whether the
# skip fires at all.
check("a module deploy is a deploy",
      LS.declares_a_deploy('(namespace "ouronet-ns")\n(module M GOV (defcap GOV () true))\n'), True)
check("an interface deploy is a deploy",
      LS.declares_a_deploy('(interface FooV1\n  (defun f:bool ())\n)\n'), True)

# THE CASE THAT CAUSED IT. An ordinary Talos call -- no module, no interface.
check("a plain function call is NOT a deploy",
      LS.declares_a_deploy(
          '(namespace "ouronet-ns")\n'
          '(ouronet-ns.TS02-C1.AQP-FVT|CC_Inject "patron" "exec" "FVT" "AURYN" 1.0)\n'), False)
check("a table creation is NOT a deploy",
      LS.declares_a_deploy('(create-table ouronet-ns.RPS.FVT|T|RPS|LegWeight)\n'), False)

# COLUMN 0 ONLY. An indented `(module` is inside something -- a doc string, a comment, a nested
# form -- and a real deploy is never indented. Counting one would make a data transaction look
# judgeable and put it back in the replay list.
check("an INDENTED (module is not a deploy",
      LS.declares_a_deploy('(print "see\n  (module M GOV ...) for the shape")\n'), False)
check("empty source is not a deploy", LS.declares_a_deploy(""), False)


# ── THE ORDER OF THE TWO GUARDS, which is where a working guard became unreachable ───────────
#
# `round_namespace()` SYS.EXITS when no file carries `(namespace "...")`. Only a DEPLOY file
# opens with that line. So a round of pure transactions -- exactly what the nothing-to-replay
# short-circuit exists to skip -- died on the way to it with
#
#     no (namespace "...") found in any file under /tmp/... -- cannot target a chain
#
# which reads as a malformed round rather than "not this tool's business". Reported from the UI
# 2026-12-08: a 28-transaction Talos-call manifest whose "Sequential Simulation" failed that way
# while chain-simulate composed clean.
#
# A guard placed AFTER the thing it guards against is not a guard. This asserts the source order
# directly, because that is the whole defect -- both pieces were correct in isolation.
_MAIN = open(os.path.join(HERE, "_livesandbox.py"), encoding="utf8").read()
# UPDATED 2026-12-18 for chain mode, which made the namespace expression a three-way: a chain
# spec carries its OWN namespace and needs no round at all. The PROPERTY under test is unchanged
# and is what the assertions follow -- the deploy question is still asked first, and
# `round_namespace` is still never reached for a round that deploys nothing. Matching on the
# anchor `ns = chain_spec.ns if` rather than on the whole expression keeps this pinned to the
# ordering it exists to protect instead of to the exact spelling of one line.
check("the deploy question is asked BEFORE the namespace is demanded",
      _MAIN.index("deploys_something = any(") < _MAIN.index("ns = chain_spec.ns if"),
      True)
check("a round that deploys nothing never demands a namespace",
      "round_namespace(round_dir) if (rfiles_pre and deploys_something) else \"\"" in _MAIN,
      True)
check("a CHAIN spec supplies its own namespace, so no round is demanded for one",
      "ns = chain_spec.ns if chain_spec else round_namespace(round_dir)" in _MAIN, True)
check("the short-circuit reads the SAME fact, so the two cannot disagree",
      "if rfiles_pre and not deploys_something:" in _MAIN, True)


print()
if FAILED:
    print(f"{len(FAILED)} FAILED: " + ", ".join(FAILED))
    sys.exit(1)
print("all _livesandbox scan tests pass")
