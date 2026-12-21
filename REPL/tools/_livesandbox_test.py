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


# ── THE HEAL LOOP MUST NOT EAT THE CHAIN WHEN A *STEP* FAILS ─────────────────────────────────
#
# Added 2026-12-19, after one refused step dismantled the sandbox. The loop blames the module at
# the failing line and retries — right for a ROUND, whose transactions are their own `.pact`
# files, so an error in `_chain.pact` really is a live module failing to load. CHAIN mode breaks
# that equivalence: a step calls INTO a live module, whose source IS `_chain.pact`, so an
# ordinary `enforce` refusal is indistinguishable from a broken module.
#
# Measured: `UEV_Glyph` with a bad account excluded `U|DALOS`, then `DALOS`, `IGNIS`, `BRD`,
# `INFO-ZERO` in cascade, and the run reported `Cannot find module: ouronet-ns.IGNIS` — true of
# the sandbox it had just taken apart, and silent about the real refusal. With the guard: the
# real message, and 18 exclusions (the pre-existing broken-on-chain set) instead of 24+.
_GUARD = "if chain_spec is not None and re.search(r'--- \\[\\d+/\\d+ \u00b7 ', combined):"
check("chain mode stops healing once a STEP has run", _GUARD in _MAIN, True)
# THE GUARD MUST PRECEDE THE EXCLUDE BRANCH, or it cannot prevent anything.
check("and it is checked BEFORE the exclusion",
      _MAIN.index(_GUARD) < _MAIN.index("owner = module_at_line(spans,"), True)
# THE SIGNAL IS THE STEP BANNER, emitted only by `build_chain_replay` and only after the virtual
# chain has loaded. If that format changes, this guard goes blind — so pin the emitter too.
_TX = open(os.path.join(HERE, "_txchain.py"), encoding="utf8").read()
check("the banner this keys on is still what the chain replay emits",
      '--- [{n}/{len(spec.steps)} \u00b7 {label}] ---' in _TX, True)




# ── THE DATABASE IS CAPTURED, NOT REQUESTED ──────────────────────────────────────────────────
#
# Added 2026-12-19. Hydration used to be driven ENTIRELY by the chain spec's `hydrate` list, and
# every miss cost a four-minute run to learn ONE table name — while reporting something that
# named neither hydration nor the table (the policy-table case surfaced as "None of the guards
# passed"). The doctrine it rested on, "a tool that pulled everything would be unusable", had
# never been measured. Measured: 246 tables / 98,246 rows, of which FOUR tables hold 88%; the
# rest is 11,404 rows, and an 8 MB virtual chain parses in 2.0s. So the cap is per-table and the
# default sits in the chain's own empty band (nothing between 1,574 and 15,771 rows).
check("hydration no longer keys off the caller's `hydrate` list",
      "chain_spec.hydrate" not in _MAIN, True)
check("every table of every module is discovered, from source already in hand",
      "for _t in re.findall(r\"\\(deftable" in _MAIN, True)
check("the per-table cap is a measured default, overridable",
      "maxrows = 2_000" in _MAIN and '"--maxrows" in sys.argv' in _MAIN, True)
# A DEFERRED TABLE MUST BE NAMED. A silent cap is the same class of defect as the hydrate list:
# the operator cannot tell a table that was skipped from one that was empty.
check("a table over the cap is named on screen, not silently dropped",
      "hydrate: DEFERRED" in _MAIN, True)
# THE KEY LIST *IS* THE ROW COUNT, so no separate counting pass can drift from the fetch.
check("the cap is applied to the key list the fetch itself uses",
      "if _cap and len(_ks) > _cap:" in _MAIN, True)

# ── ALL NAMESPACES, BECAUSE THE CHAIN HAS MORE THAN ONE ──────────────────────────────────────
#
# UNITY — the staking money of StoaChain — lives in `stoa-ns`, and its `P|MT` holds exactly the
# one policy row the IMC gate reads. Capture has handled foreign namespaces since
# `foreign_closure()`; hydration did not, so a chain touching UNITY failed on that gate one
# namespace over from the one just fixed.
check("hydration iterates foreign namespaces too",
      "for _fns, _got in sorted(foreign.items()):" in _MAIN, True)
# `present` holds THIS namespace's surviving modules, so matching a foreign module against it
# drops the file — paying every fetch and seeding nothing.
check("a foreign hydration file is never filtered against this namespace's module set",
      'if m_.startswith("F:") or _owner(m_) in present' in _MAIN, True)

# ── THE SOURCE CACHE IS PRIMED, NOT REFETCHED ────────────────────────────────────────────────
#
# `schema_types` resolves a column's declared type out of module source via `live_source`, which
# asks the CHAIN. Every one of those sources is already in memory here. Unprimed, a full capture
# re-downloads the source of every module it seeds — `RPS` alone is ~300 KB.
check("live_source is primed from the sources already fetched",
      "lt._SRC.setdefault((_pns, _pn), _psrc)" in _MAIN, True)

# ── A TYPED LIST COLUMN MUST KEEP ITS DECLARED TYPE ──────────────────────────────────────────
#
# `pact_lit` stripped only the LEADING bracket of `[integer]`, yielding `integer]`, which matches
# no leaf case — so EVERY typed list column fell through to the untyped path and an integral
# value in one was REFUSED as "untyped integer ... schema not resolved". The symptom named the
# schema, so it was read as a hydration-scope problem rather than a parser bug; it is what
# `ATS|Pairs.c-array[][]` failed on.
_LT_SRC = open(os.path.join(HERE, "_livetables.py"), encoding="utf8").read()
_sp_lt = importlib.util.spec_from_file_location("_livetables", os.path.join(HERE, "_livetables.py"))
LT = importlib.util.module_from_spec(_sp_lt)
sys.modules["_livetables"] = LT
_sp_lt.loader.exec_module(LT)
check("[integer] keeps its element type", LT.pact_lit([{"int": 8}], "r", "[integer]", None), "[8]")
check("[[integer]] keeps it one level down",
      LT.pact_lit([[{"int": 8}], [{"int": 9}]], "r", "[[integer]]", None), "[[8] [9]]")
# THE CASE THAT RAISED: an integral value in a `[decimal]` column. A Pact decimal literal must
# carry a point or it parses as an integer and the row's own type check rejects it.
check("an integral value in a [decimal] column emits a decimal literal",
      LT.pact_lit([5], "r", "[decimal]", None), "[5.0]")

# ── A SUB-SECOND TIMESTAMP CANNOT BE WRITTEN AS `(time "...")` ───────────────────────────────
#
# The wire already distinguishes them -- `{"time": ...}` whole seconds, `{"timep": ...}`
# fractional -- and the emitter collapsed both to `(time "<as-is>")`. The `time` native parses
# ONLY `%Y-%m-%dT%H:%M:%SZ`, so a microsecond-precise row aborted the entire replay with
# "time default format parse failure", naming no table, column or row. Invisible while hydration
# was opt-in; fatal the moment the whole database is captured (`BRD|BrandingTable.genesis`).
#
# `parse-time` is NOT the fix -- `%.6N`, `%N` and `%v` all fail to parse `.676206` in Pact 5.
# `add-time` is, and it is exact: `diff-time` on the result returns `0.676206`.
check("a whole-second time stays a plain literal",
      LT.pact_lit({"time": "2026-02-24T23:48:31Z"}), '(time "2026-02-24T23:48:31Z")')
check("a fractional time becomes add-time, preserving the microseconds",
      LT.pact_lit({"timep": "2026-02-24T23:48:31.676206Z"}),
      '(add-time (time "2026-02-24T23:48:31Z") 0.676206)')
# AN ALL-ZERO FRACTION IS NOT A FRACTION. `(add-time t 0.0)` would be correct but pointlessly
# noisy, and `0.` is not a Pact literal at all -- so it must collapse, not merely survive.
check("an all-zero fraction collapses back to a plain literal",
      LT.pact_lit({"timep": "2026-07-10T03:09:53.000000Z"}), '(time "2026-07-10T03:09:53Z")')
check("a short fraction is not zero-padded or truncated",
      LT.pact_lit({"timep": "2026-12-01T21:59:55.25Z"}),
      '(add-time (time "2026-12-01T21:59:55Z") 0.25)')

# ── A MODULE REFERENCE IS A NAME, NOT AN OBJECT ──────────────────────────────────────────────
#
# A `module{Iface}` column round-trips as `{"refName": {...}, "refSpec": [...]}` -- a perfectly
# well-formed OBJECT, so it never reached the "unrecognised shape" refusal; it fell into the
# generic object branch and was written out as a nested object. Pact rejected the row with
# "schema mismatch. Expected: {\"dalos\": module{stoa-ns.StoaAccountReaderV1}}". Found by
# `stoa-ns.UNITY.UVV|Dalos`, a CROSS-NAMESPACE modref -- so it could only appear once hydration
# covered namespaces other than its own.
check("a modref emits its qualified module name, unquoted",
      LT.pact_lit({"refName": {"name": "DALOS", "namespace": "ouronet-ns"},
                   "refSpec": [{"name": "OuronetDalosV3", "namespace": "ouronet-ns"}]}),
      "ouronet-ns.DALOS")
check("a root-namespace modref carries no dot",
      LT.pact_lit({"refName": {"name": "coin"}, "refSpec": []}), "coin")
# `refSpec` IS NOT PART OF THE VALUE -- it is derivable from the module, which is already in the
# virtual chain. Pinned so nobody "restores" it as an object field.
check("refSpec is dropped, not encoded",
      "refSpec" not in LT.pact_lit({"refName": {"name": "DALOS", "namespace": "ouronet-ns"},
                                    "refSpec": [{"name": "X", "namespace": "y"}]}), True)
_raised = False
try:
    LT.pact_lit({"refName": {"namespace": "x"}, "refSpec": []})
except Exception:
    _raised = True
check("a nameless modref is REFUSED, not guessed at", _raised, True)

# ── A HYDRATION FILE THAT WILL NOT LOAD IS DROPPED AND NAMED, NOT FATAL ──────────────────────
#
# Capture went from ~5 tables to 242, so meeting an unencodable value is roughly fifty times
# likelier -- and a fatal turns a parallel problem into a serial one (three such bugs cost three
# full runs, one table name each). Survivable ONLY because it is loud: an unseeded table reads
# as EMPTY, and a step over an empty table can SUCCEED with a zero.
check("a bad hydration file is dropped and retried",
      'startswith(("_hydrate_", "_policy_", "_row_"))' in _MAIN, True)
check("and it is resolved BEFORE the live-module exclusion",
      _MAIN.index('origin0 = error_origin(combined)')
      < _MAIN.index('owner = module_at_line(spans,'), True)
# THE LOUDNESS IS THE JUSTIFICATION. Both the per-drop line and the end-of-run summary must say
# that the table is empty rather than merely that a file was skipped.
check("the drop says the tables are EMPTY, not merely skipped",
      "its tables are EMPTY in this run" in _MAIN, True)
check("and it is repeated in a summary after the heal loop",
      "HYDRATION FILE(S) NOT SEEDED" in _MAIN, True)


# ── SCHEMA RESOLUTION IS STRUCTURAL AND RECURSIVE ────────────────────────────────────────────
#
# The field-type pattern offered `[scalar]` OR `object{X}` OR `scalar` -- never a LIST OF
# OBJECTS. So `legs:[object{VestaEmissionLeg|Schema}]` matched nothing and was DROPPED FROM THE
# MAP, which downstream is indistinguishable from "no declared type". That single gap accounted
# for ELEVEN excluded tables in the first full-database capture, every one of them reporting
# "schema not resolved" when resolution had in fact succeeded and silently lost a field.
check("a list-of-objects column keeps its element type",
      isinstance(LT._schema_fields("(defschema S legs:[object{X|Schema}])", "S"), dict)
      and LT._schema_fields("(defschema S legs:[object{X|Schema}])", "S").get("legs")
      == "[object{X|Schema}]", True)
check("a list-of-lists column survives the pattern too",
      LT._schema_fields("(defschema S c:[[integer]])", "S").get("c"), "[[integer]]")
# STRUCTURAL FORM: a dict for an object, a ONE-ELEMENT LIST for a list whose member carries the
# element type. That marker is what lets `pact_lit` keep typing a list's contents.
_src = ("(defschema Leg amount:decimal kind:string)"
        "(defschema S legs:[object{Leg}] meta:object{Leg} n:integer)")
_t = {f: LT._resolve_type(t, "ouronet-ns", _src, None, ())
      for f, t in LT._schema_fields(_src, "S").items()}
check("a list of objects resolves to [dict]", _t["legs"], [{"amount": "decimal", "kind": "string"}])
check("a nested object resolves to a dict", _t["meta"], {"amount": "decimal", "kind": "string"})
check("a scalar stays a string", _t["n"], "integer")
# AND THE EMITTER USES IT: a declared-decimal field inside a list of objects must carry a point.
check("an element of a list of objects is typed by its member schema",
      LT.pact_lit([{"amount": 13, "kind": "x"}], "r", [{"amount": "decimal", "kind": "string"}],
                  None),
      '[{"amount": 13.0, "kind": "x"}]')
# A SELF-REFERENTIAL SCHEMA MUST NOT RECURSE FOREVER. Schemas can be mutually referential in a
# module that models a tree; the guard yields `{}`, the honest "cannot type this".
check("a self-referential schema terminates",
      LT._resolve_type("object{S}", "ouronet-ns", "(defschema S kid:object{S})", None, ()),
      {"kid": {}})

# ── THE VALIDATOR AND THE EMITTER MUST DECIDE THE SAME WAY ───────────────────────────────────
#
# `encodable()` and `emit_repl()` each walked the row themselves and called `pact_lit` per field,
# so the undeclared-column filter -- added to the object branch -- applied to NESTED objects and
# never to a row, because no caller passed a row AS an object. A table then PASSED validation and
# FAILED at write. One helper now decides for both.
check("both paths go through one row encoder",
      _LT_SRC.count("encode_row(") >= 3, True)
# PACT NEVER REMOVES A STORED COLUMN. `DEMIPAD|T|Properties` holds six fields where its live
# interface declares four; `resident-lkda`/`resident-wkda` are survivors of a superseded shape.
check("an undeclared legacy column is dropped",
      LT.encode_row("M", "T", "k", {"a": {"int": 1}, "legacy": {"int": 2}}, {"a": "integer"},
                    ({}, [])),
      {"a": "1"})
check("and the drop is logged, never silent",
      any("DROPPED undeclared" in x for x in
          (lambda sk: (LT.encode_row("M", "T", "k", {"a": {"int": 1}, "legacy": {"int": 2}},
                                     {"a": "integer"}, sk), sk[1])[1])(({}, []))), True)
# AN UNRESOLVED SCHEMA MUST NOT EMPTY THE ROW. Every field looks undeclared when the map is
# empty, so the filter requires a NON-EMPTY map.
check("an unresolved schema keeps every field rather than dropping all of them",
      sorted(LT.encode_row("M", "T", "k", {"a": {"int": 1}, "b": {"int": 2}}, {}, ({}, []))),
      ["a", "b"])

# ── AN UNTAGGED NUMBER IS A DECIMAL, AND THAT IS MEASURED ────────────────────────────────────
#
# `pact_lit` used to REFUSE an untyped integer, on the ground that `5` is "a valid wire form for
# both 5 and 5.0". Measured across EVERY live table with a resolvable schema and a row:
#
#     165 tables, 12,641 typed numeric observations, ZERO counterexamples
#       declared `integer` -> wire-tagged {"int": n}   9,862 / 9,862
#       declared `decimal` -> NEVER int-tagged             0 / 2,779
#
# The refusal was not free: it excluded whole tables whose only fault was a column declared as a
# bare untyped `object`, which Pact itself does not type.
check("an untyped untagged number is read as a decimal", LT.pact_lit(400, "r", None, ({}, [])),
      "400.0")
check("and the inference is DECLARED, not taken quietly",
      any("INFERRED decimal" in x for x in
          (lambda sk: (LT.pact_lit(400, "r", None, sk), sk[1])[1])(({}, []))), True)
# THE DECLARED TYPE STILL OUTRANKS THE WIRE -- that is what keeps this safe, because a declared
# `integer` written as a decimal would be REJECTED by Pact's own type check rather than accepted.
check("a declared integer is still an integer", LT.pact_lit({"int": 5}, "r", "integer", None), "5")
check("a declared decimal is still a decimal", LT.pact_lit(5, "r", "decimal", None), "5.0")


# ── THE CALL-GRAPH ENGINE: WHAT A SIMULATED FUNCTION ACTUALLY TOUCHES ────────────────────────
#
# Owner, 2026-12-19: *"for each function ... see what `::` calls it has, trace the `::` calls to
# each module, and for each function dig deeper until every `::` is resolved."* That is a
# DIFFERENT question from `deps_of`, which answers "what must load first" -- and chain mode was
# answering neither: its closure seeded from `rfiles_pre` (the ROUND directory), which is empty
# for a chain spec, so `if closure:` was False and the ENTIRE 550-name live surface loaded.
#
# BUG 1: THE LOCAL REF NAME IS NOT THE MODULE NAME. `(ref-FVT:module{...V14} AQP-FVT)` means
# `ref-FVT::X` dispatches into `AQP-FVT`. There IS no module named `FVT`, so guessing from the
# local name produces an edge to a module that does not exist -- indistinguishable from a module
# missing off the chain.
check("a modref binding resolves to the ACTUAL module, not the local name",
      LS.modref_bindings("(ref-FVT:module{AcquisitionFarmsV14} AQP-FVT)"), {"FVT": "AQP-FVT"})
check("several bindings in one source all resolve",
      LS.modref_bindings("(ref-DSA:module{DsaV10} AQP-DSA) (ref-IGNIS:module{IgnisV4} IGNIS)"),
      {"DSA": "AQP-DSA", "IGNIS": "IGNIS"})

# BUG 2: FOLLOWING ONLY `::` MISSES EVERYTHING BEHIND A WRAPPER. Live
# `TS01-C3.SWP|C_IssueStandard` contains no `::` whatever -- its entire body delegates to
# `SWP|C_IssueStable` in the SAME module. Tracing `::` alone reported that the chain's main
# entrypoint touches ONE module; the answer is 16.
_CG = ("(defun Wrap (a) (Inner a))"
       "(defun Inner (a) (let ((ref-DP:module{DptfV1} DPTF)) (ref-DP::UR_Balance a)))")
_m, _seen, _u = LS.callgraph_modules([("M", "Wrap")], {"M": _CG})
check("an intra-module delegation is followed, so a wrapper is not a dead end",
      _m, {"M", "DPTF"})
check("and the function behind the wrapper is actually visited",
      ("M", "Inner") in _seen, True)
# A PURE READER TOUCHES EXACTLY ITSELF. `ATS.UR_P-KEYS` is `(keys ATS|Pairs)` and nothing more --
# measured at 1 module, which is the evidence the trace is selective rather than trivially total.
_m2, _, _ = LS.callgraph_modules([("M", "Only")], {"M": "(defun Only () (keys T))"})
check("a self-contained reader touches one module", _m2, {"M"})
# AN UNRESOLVED REF IS RETURNED, NOT SWALLOWED -- under-reporting the module set is the one
# direction that yields a FAILED run rather than a slow one.
_m3, _, _u3 = LS.callgraph_modules([("M", "F")], {"M": "(defun F () (ref-GHOST::fn))"})
check("an unresolvable modref is reported", _u3, {"GHOST"})
# `defs_of` MUST WALK TO THE MATCHING PAREN, not regex the body: a body carries `object{X.Y}`
# and `[integer]`, whose brackets defeat a lazy match.
check("a nested body is captured whole",
      LS.defs_of("(defun F (a:object{X.Y}) (if a (g [1 2]) (h)))")["F"].endswith("(h)))"), True)
check("two definitions are separated, not merged",
      sorted(LS.defs_of("(defun A () 1)(defcap B () 2)")), ["A", "B"])

# ── CHAIN MODE SEEDS FROM THE STEPS, AND FROM FUNCTIONS NOT JUST MODULES ─────────────────────
check("chain mode seeds the closure from its steps",
      "if chain_spec is not None:" in _MAIN and "_fnseeds" in _MAIN, True)
check("the seed is (module, function) pairs, because the engine traces functions",
      "_fnseeds.add((_m.group(2), _m.group(3)))" in _MAIN, True)
# NARROW BY DEFAULT, GROW ON DEMAND. The call graph is a static over-approximation of runtime
# dispatch; anything it still misses must be ADDED from the full surface, never blamed on the
# module that named it (which is how twenty healthy modules once got reported broken).
check("the full live surface is kept so a miss can be added back",
      "all_sources = dict(sources)" in _MAIN, True)
check("a module missed by the closure is ADDED, not excluded",
      "closure: ADDING" in _MAIN, True)
check("and that branch runs BEFORE the step-banner guard, or it could never fire",
      _MAIN.index("_mfa = re.search") < _MAIN.index("--- \\[\\d+/\\d+ \u00b7 "), True)

print()
if FAILED:
    print(f"{len(FAILED)} FAILED: " + ", ".join(FAILED))
    sys.exit(1)
print("all _livesandbox scan tests pass")
