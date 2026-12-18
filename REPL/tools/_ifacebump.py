#!/usr/bin/env python3
"""_ifacebump.py -- mechanically close an interface-membership gap for one module.

Companion to `_ifacemembership.py` (ground truth for WHAT is missing). This tool does the
MECHANICAL part of closing a gap, so 307 hand-written declarations across 36 modules is not
307 chances to mistype a signature:

  1. Finds the module's OWN co-located interface (the one declared in the SAME FILE -- house
     convention confirmed throughout this tree: "Deploy: load THIS file -- interface(s) + module
     ship together"). A module implementing OTHER, SHARED interfaces too (`OuronetPolicyV2`,
     `DemiourgosPactDigitalCollectibles`, `BrandingUsagePrimaryV2`, ...) never gets gap functions
     routed there -- those are structural/cross-module contracts defined elsewhere, not this
     module's own glossary.
  2. For each missing function, extracts its REAL signature (return type + full parameter list,
     VERBATIM including original multi-line formatting) from the module body by paren-balanced
     parsing -- not regex-guessing a reformatted stub, so a multi-line param list transplants
     exactly as the module already wrote it.
  3. Bumps the co-located interface's version suffix by exactly one (`FooV1` -> `FooV2`), inserts
     the new stubs under a dated banner comment, changes the module's `(implements FooV1)` to
     `(implements FooV2)`.
  4. Finds EVERY OTHER file in the tree holding `module{FooV1}` or `object{FooV1.Schema}` and
     rewrites it to `FooV2` -- this is NOT optional: once the module's `implements` clause drops
     V1, a consumer still typed `module{FooV1}` fails to type-check (the module no longer
     implements that interface at all), so a missed consumer is a hard break, not a stale read.

WHAT THIS TOOL DOES NOT DO: decide which modules to bump (that's `_ifacemembership.py`'s scan),
or compute deploy order / dot-pin re-pin cascades (`_deploybundle.py` / `_dotpin.py` already do
that correctly and this tool does not duplicate it). It also does not touch READER-band gaps
differently from RECIPE-band ones -- both get the same treatment, since StoicSyntax-Prefixes.md
Sec5's "must appear" corollary names both.

usage:
  python3 REPL/tools/_ifacebump.py --module AQP-FVT              preview the bump, do not write
  python3 REPL/tools/_ifacebump.py --module AQP-FVT --write       apply it
  python3 REPL/tools/_ifacebump.py --list                         which modules have a gap, and
                                                                    what their bumped interface
                                                                    name would be
  python3 REPL/tools/_ifacebump.py --bump VestingV4 [--write]     bump an interface whose CONTENT
                                                                    changed (no membership gap):
                                                                    header + implements +
                                                                    every consumer. Adds no stubs.
"""
import re, sys, os, glob, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HERE = os.path.dirname(os.path.abspath(__file__))

_spec = importlib.util.spec_from_file_location("ifm", os.path.join(HERE, "_ifacemembership.py"))
ifm = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ifm)

DATE_BANNER = "2026-10-12"


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def write(path, text):
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


def find_matching_paren(text, start):
    """Paren-balanced scan respecting both string literals AND `;` line comments. The comment
    skip was missing originally -- fine for a `defun` header's own param list (rarely spans a
    full-line comment) but WRONG once called on something as long as a whole interface body
    (`own_schema_names`, below): banner comments and prose routinely contain an unbalanced `(` or
    `)` in plain English ("e.g. (not that" ...), which silently corrupted the depth count and
    raised a spurious "unbalanced parens" on a file that parses fine."""
    depth = 0
    i = start
    n = len(text)
    while i < n:
        c = text[i]
        if c == '"':
            i += 1
            while i < n and text[i] != '"':
                if text[i] == "\\":
                    i += 1
                i += 1
        elif c == ";":
            while i < n and text[i] != "\n":
                i += 1
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError(f"unbalanced parens from {start}")


def bumped_name(iface):
    m = re.match(r"^(.*?)V(\d+)$", iface)
    if not m:
        raise ValueError(f"interface {iface!r} has no trailing Vn suffix to bump")
    base, n = m.group(1), int(m.group(2))
    return f"{base}V{n + 1}"


def extract_defconst(module_text, name):
    """-> the module's whole `(defconst NAME:type value)` form, verbatim, or None.

    ADDED 2026-12-05. A dot-called member is not always a defun: of the names that block `::`
    conversion, several are CONSTANTS -- `RPS.BAR`, `RPS.CT_DEFAULT_MIN_INJECT`,
    `AQP-POOL.AQP|SC_NAME`, `DALOS.GOV|MD_DALOS`. An interface may declare a `defconst`, and
    unlike a defun it carries its VALUE, so the stub is the form copied whole and the module
    keeps its identical copy.

    And a constant reached through a modref must NOT be applied:
        (r::KC)  -> "Cannot apply value to non-closure"
        r::KC    -> 7
    So a converted call site is bare `ref-X::CONST`, never parenthesised. A comment in
    `04_AQP-BOOT.pact` asserted the flat opposite -- "a defconst is not reachable through a
    module reference" -- and a constant was duplicated locally on the strength of it.
    """
    m = re.search(r"\(defconst\s+" + re.escape(name) + r"(?![A-Za-z0-9|_+-])", module_text)
    if not m:
        return None
    end = find_matching_paren(module_text, m.start())
    return module_text[m.start():end + 1]


def extract_signature(module_text, fn_name):
    """-> (rettype_suffix_or_'', param_text_verbatim) by paren-balanced parse, or None."""
    pat = re.compile(r"\(defun\s+" + re.escape(fn_name) + r"(:[A-Za-z0-9_.\[\]{}|]+)?\s*\(")
    m = pat.search(module_text)
    if not m:
        return None
    rettype = m.group(1) or ""
    paren_start = m.end() - 1
    paren_end = find_matching_paren(module_text, paren_start)
    param_text = module_text[paren_start : paren_end + 1]
    return rettype, param_text


# Interfaces that are SHARED structural contracts, never the target of a RECIPE/READER gap even
# when co-located with a module's own interface (DALOS hosts OuronetPolicyV2's declaration
# because DALOS deploys first, not because DALOS's own gaps belong there; same shape for
# OuronetInfoV2/IGNIS, BrandingUsage*/the branding-usage modules, DemiourgosPactDigitalCollectibles
# /the AQP family). Excluded from candidacy UNLESS a function's own signature explicitly
# references it (checked first, below) -- that would be a real, not a structural, dependency.
KNOWN_SHARED = {
    "OuronetPolicyV2", "OuronetInfoV2", "DemiourgosPactDigitalCollectibles",
    "BrandingUsagePrimaryV2", "BrandingUsageSecondaryV2", "BrandingUsageTertiaryV2", "stoa",
}

# Per-function manual routing for the handful of cases where a module has TWO of its OWN
# (non-shared) co-located interfaces and the function's signature carries no explicit
# `OtherIface.Schema` reference to resolve it automatically. Decided by reading each function's
# body/purpose directly (see HANDOFF-interface-membership-sweep.md for the reasoning) --
# NOT guessed, and refuses outright (plan() raises) if a function needs this and isn't listed.
MANUAL_ROUTE = {
    ("ATS", "UR_Properties"): "AutostakeV3",
    # `05_DPTF.pact` hosts TWO interfaces -- BrandingUsagePrimaryV3 beside
    # DemiourgosPactTrueFungibleV3 -- and these take only a bare `id:string`, so there is no
    # type reference to route on. Both belong to the true-fungible surface: the Blessed <B|>
    # special-link guards, and the refusal that makes a Blessed token's fee innate. Branding
    # has nothing to do with either.
    ("DPTF", "UEV_Blessing"): "DemiourgosPactTrueFungibleV3",
    ("DPTF", "UEV_FeeIsMutable"): "DemiourgosPactTrueFungibleV3",
    ("DPTF", "UR_Blessing"): "DemiourgosPactTrueFungibleV3",
    ("DPTF", "URC_HasBlessing"): "DemiourgosPactTrueFungibleV3",
    ("PYTHIA", "UC_AutonomousConsumerLane"): "PythiaV5",
    ("PYTHIA", "UC_MaxDay"): "PythiaLedgerV3",
    ("PYTHIA", "UC_PythDayOrdinal"): "PythiaLedgerV3",
    ("PYTHIA", "UCk_PythDaily"): "PythiaLedgerV3",
    ("PYTHIA", "UDC_AKY|Unregistered"): "PythiaV5",
    ("PYTHIA", "UDC_AKY|WithRegisteredFlag"): "PythiaV5",
    ("PYTHIA", "UDC_DLK|Unregistered"): "PythiaV5",
    ("PYTHIA", "UDC_DLK|WithRegisteredFlag"): "PythiaV5",
    ("PYTHIA", "UDC_DualLinkView"): "PythiaV5",
    ("PYTHIA", "UEV_DualPairForLink"): "PythiaV5",
    ("PYTHIA", "UEV_DualPairReadyForActivate"): "PythiaV5",
    ("PYTHIA", "UEV_ExecutorIsHalfOwner"): "PythiaV5",
    ("PYTHIA", "UEV_ValidateCompositeDualLinkKey"): "PythiaV5",
    ("PYTHIA", "UR_PythDailyExists"): "PythiaLedgerV3",
}


def own_schema_names(text, iface_name):
    """Schemas declared INSIDE this interface's own body (`defschema` between its header and
    closing paren). Needed because a signature extracted from the MODULE body always qualifies
    such a schema (`object{Iface.Schema}` -- required outside the interface), but CLAUDE.md's
    "Same-interface object types" rule requires the UNQUALIFIED form (`object{Schema}`) once the
    same text is pasted back INSIDE that interface -- interfaces load before module schemas
    exist, and self-qualifying is also simply wrong syntax-wise once relocated."""
    m = re.search(rf"^\(interface\s+{re.escape(iface_name)}\b", text, re.M)
    if not m:
        return set()
    close = find_matching_paren(text, m.start())
    body = text[m.start():close]
    return set(re.findall(r"\(defschema\s+([A-Za-z0-9_|-]+)", body))


def unqualify_own_schema(s, iface_name, schemas):
    for sch in schemas:
        s = re.sub(rf"\bobject\{{{re.escape(iface_name)}\.{re.escape(sch)}\}}",
                    f"object{{{sch}}}", s)
    return s


def co_located_interfaces(path, ifaces):
    """Every one of `ifaces` that is declared in THIS SAME FILE (a module may co-locate more
    than one of its own interfaces, e.g. ATS/AutostakeV3 + AutostakeComputerV2)."""
    t = read(path)
    declared_here = set(re.findall(r"^\(interface\s+([A-Za-z0-9_]+)", t, re.M))
    return sorted({i for i in ifaces if i in declared_here})


def route(module_name, fn_name, rettype, params, candidates):
    """Which candidate interface owns this one function."""
    explicit = [c for c in candidates if f"{c}." in rettype or f"{c}." in params]
    if len(explicit) == 1:
        return explicit[0]
    non_shared = [c for c in candidates if c not in KNOWN_SHARED]
    if len(non_shared) == 1:
        return non_shared[0]
    if (module_name, fn_name) in MANUAL_ROUTE:
        target = MANUAL_ROUTE[(module_name, fn_name)]
        if target not in candidates:
            raise SystemExit(f"{module_name}.{fn_name}: MANUAL_ROUTE target {target!r} is not "
                              f"even a candidate ({candidates}) -- stale override, fix it")
        return target
    raise SystemExit(
        f"{module_name}.{fn_name}: cannot resolve which of {candidates} owns this -- no explicit "
        f"type reference, more than one non-shared candidate, and no MANUAL_ROUTE entry. "
        f"Read the function and add one.")


def dotcall_gaps():
    """module -> {fn, ...} that another MODULE dot-calls but the callee does not declare.

    ADDED 2026-12-05 for the modref sweep. `_ifacemembership.py` answers a DIFFERENT question --
    "which functions must appear on an interface by StoicSyntax Sec5 band rules" -- and for RPS
    that is 4 functions, while 18 distinct RPS functions are reached by a DOT call from another
    module and declared nowhere. Those 18 are the ones that block `::` conversion, and the band
    scan cannot see them because being dot-called is not a band property.

    The two sets are UNIONED in `plan()` so an interface bumps ONCE and carries both. Bumping the
    same interface twice would mean two cascades over the same consumers for one round, and the
    second would be rewriting `module{FooV17}` to `module{FooV18}` days after the first.
    """
    import _modrefsweep as ms
    ms.CAT = ms.catalogue(); ms.NAMES = ms.house_names()
    ifn, mods, ifsrc, impl = ms.CAT
    out = {}
    for f in ms.tree_files():
        _raw, _code, sites = ms.sites_in(f, ifn, mods, ifsrc, impl)
        for _s, _e, callee, fn, iface in sites:
            if iface is None:
                out.setdefault(callee, set()).add(fn)
    return out


def tree_pact_files():
    out = []
    for top in ("1_SOVEREIGN", "2_CITIZEN"):
        for dp, _, fns in os.walk(os.path.join(ROOT, top)):
            out += [os.path.join(dp, f) for f in fns if f.endswith(".pact")]
    return sorted(out)


def declares_module(path, name):
    return re.search(r'^\(module\s+' + re.escape(name) + r'\b', read(path), re.M) is not None


def implemented_by(path, name):
    t = read(path)
    m = re.search(r'^\(module\s+' + re.escape(name) + r'\b', t, re.M)
    end = find_matching_paren(t, m.start())
    return re.findall(r'\(implements\s+([A-Za-z0-9|_-]+)', t[m.start():end])


def plan(module_name, extra=()):
    gaps = ifm.scan()
    g = gaps.get(module_name)
    if not g and extra:
        # dot-called-only: the band scan sees no gap, so synthesise the shape it would return
        hit = [f for f in tree_pact_files() if declares_module(f, module_name)]
        if not hit:
            return None
        g = {"file": os.path.relpath(hit[0], ROOT), "ifaces": implemented_by(hit[0], module_name),
             "recipe": set(), "reader": set()}
    if not g:
        return None
    path = os.path.join(ROOT, g["file"])
    text = read(path)
    candidates = co_located_interfaces(path, g["ifaces"])
    if not candidates:
        raise SystemExit(f"{module_name}: NO co-located interface among {g['ifaces']} -- "
                          f"its own interface must live in a DIFFERENT file, unsupported here")

    missing = sorted(set(g["recipe"]) | set(g["reader"]) | set(extra))
    by_iface = {}   # old_iface -> [(name, stub_line), ...]
    for name in missing:
        sig = extract_signature(text, name)
        if sig is None:
            const = extract_defconst(text, name)
            if const is None:
                raise SystemExit(f"{module_name}: {name} is neither a defun nor a defconst in "
                                 f"{path} -- module body scan and gap scan disagree, stop")
            target = candidates[0]
            by_iface.setdefault(target, []).append((name, "    " + const))
            continue
        rettype, params = sig
        target = candidates[0] if len(candidates) == 1 else route(
            module_name, name, rettype, params, candidates)
        own_schemas = own_schema_names(text, target)
        if own_schemas:
            rettype = unqualify_own_schema(rettype, target, own_schemas)
            params = unqualify_own_schema(params, target, own_schemas)
        stub = f"    (defun {name}{rettype} {params})"
        by_iface.setdefault(target, []).append((name, stub))

    bumps = []
    for old_iface, pairs in sorted(by_iface.items()):
        bumps.append({
            "old_iface": old_iface, "new_iface": bumped_name(old_iface),
            "missing": [n for n, _ in pairs], "stubs": [s for _, s in pairs],
        })
    return {"module": module_name, "path": path, "text": text, "bumps": bumps}


def _rename_one_interface(text, old, new, stubs):
    text2, n = re.subn(
        rf"^\(interface\s+{re.escape(old)}\b", f"(interface {new}", text, count=1, flags=re.M)
    if n != 1:
        raise SystemExit(f"expected exactly 1 interface header match for {old}, got {n}")
    m = re.search(rf"^\(interface\s+{re.escape(new)}\b", text2, re.M)
    close = text2.find("\n)", m.end())
    if close == -1:
        raise SystemExit(f"could not find {new}'s closing paren")
    banner = (
        f"\n\n    ;;<=========================================================================>\n"
        f"    ;; ADDED {DATE_BANNER} -- interface-membership sweep (StoicSyntax-Prefixes.md Sec5,\n"
        f"    ;; owner ruling). Every one of these was already live in the module body; this\n"
        f"    ;; closes the gap between what the module DOES and what its interface SAYS it does.\n"
        f"    ;;<=========================================================================>\n"
    )
    insertion = banner + "\n".join(stubs)
    return text2[:close] + insertion + text2[close:]


def apply_module(p):
    """Apply EVERY bump for this module's file (it may touch more than one of its own
    co-located interfaces), write it once, then sweep the WHOLE tree for every renamed
    interface's consumers. Returns {old_iface: new_iface} and the set of touched consumer files."""
    text = p["text"]
    renames = {}
    for b in p["bumps"]:
        text = _rename_one_interface(text, b["old_iface"], b["new_iface"], b["stubs"])
        renames[b["old_iface"]] = b["new_iface"]

    for old, new in renames.items():
        # NOTE: count was previously 1, which is wrong whenever the literal text
        # "(implements OLD)" also appears inside an @doc string BEFORE the real structural
        # clause (e.g. "...math library (implements UtilitySwpV2). Defines...") -- the budget
        # of 1 gets spent on the textually-first (prose) hit and the real `(implements OLD)`
        # declaration below it is left stale, which is a silent hard-break (module no longer
        # implements OLD at all, so every `module{OLD}` consumer fails to type-check) that the
        # old `n != 1` check could not catch because exactly 1 substitution DID happen.
        # Replacing ALL occurrences is correct either way: a prose mention of the old name is
        # stale documentation and should say the new name too.
        text, n = re.subn(rf"\(implements\s+{re.escape(old)}\)", f"(implements {new})", text)
        if n < 1:
            raise SystemExit(f"{p['module']}: expected >=1 (implements {old}), got {n}")
        # a module may ALSO hold a self-modref (rare, but AcquisitionPoolsV1-style self-reference
        # patterns exist) -- module{OLD} inside the module's OWN file, same rewrite as elsewhere.
        text = re.sub(rf"\bmodule\{{{re.escape(old)}\}}", f"module{{{new}}}", text)
        # Schema names in this tree routinely carry `|` and `-` (DPTF|BalanceSchema,
        # DPDC-MNG|WipeSlicePlan, ...) -- `\w+` silently failed to match any of those, so
        # `object{OLD.Pipe|Named}` refs were never rewritten anywhere, module file or consumer.
        # And the qualified form is NOT always preceded by the `object` keyword -- a `deftable`
        # row-type annotation writes the bare form, `:{OLD.Schema}` (e.g.
        # `(deftable DPTF|BalanceTable:{OuronetDalosV2.DPTF|BalanceSchema})`), so anchoring on
        # `\bobject\{` missed every one of those. `{` cannot appear inside a Pact identifier, so
        # matching on the brace alone (no prefix requirement) is sufficient and safe.
        text = re.sub(rf"\{{{re.escape(old)}\.([A-Za-z0-9_|-]+)\}}", rf"{{{new}.\1}}", text)

    write(p["path"], text)

    touched = []
    patterns = (
        [os.path.join(ROOT, d, "**", "*.pact") for d in ("1_SOVEREIGN", "2_CITIZEN")]
        # REPL test/tool harnesses bind the SAME `module{Iface}` typed refs and are not deployed,
        # but they still have to PARSE -- a stale V1 ref aborts load the instant the module no
        # longer implements it. Excludes Deploy/ (generated, regenerated separately) and
        # Audit/ (frozen records).
        + [os.path.join(ROOT, "REPL", "**", "*.repl")]
    )
    for pat in patterns:
        for f in glob.glob(pat, recursive=True):
            if os.path.abspath(f) == os.path.abspath(p["path"]):
                continue
            t = read(f)
            t2 = t
            for old, new in renames.items():
                t2 = re.sub(rf"\bmodule\{{{re.escape(old)}\}}", f"module{{{new}}}", t2)
                t2 = re.sub(rf"\{{{re.escape(old)}\.([A-Za-z0-9_|-]+)\}}", rf"{{{new}.\1}}", t2)
            if t2 != t:
                write(f, t2)
                touched.append(os.path.relpath(f, ROOT))
    return renames, touched


def bump_content(iface, do_write=False):
    """Bump an interface whose CONTENT changed, with no membership gap to drive it.

    WHY THIS MODE EXISTS, and it is the second time it was needed. Everything above is driven by
    `_ifacemembership.py`: a function lives in the module body and is MISSING from the interface,
    so the tool adds a stub and bumps. That is one of two ways an interface changes. The other is
    that somebody edits it DIRECTLY -- declares a new member in canon position, reorders the
    regions, fixes a signature -- and there is then no "gap" for the membership scan to find,
    while the interface has still changed and Pact still cannot upgrade it.

    In V28 that was worked around by DELETING the declarations so the membership tool would
    report them as gaps, then letting it put them back. It worked, and it is a bad idea: the
    stubs come back under an "ADDED <date> -- interface-membership sweep" banner appended at the
    END of the interface, which is how `XE_Unsleep` ended up declared after the `C_` block in
    `VestingV4` -- class 6 after class 7, a canon violation introduced by the tool that was
    fixing a different problem. Hand-place the declaration, then use this.

    Does exactly the rename half of `apply_module`: the interface header, the `implements`
    clause, and every `module{Old}` / `{Old.Schema}` consumer in the sovereign + citizen trees
    and the REPL harnesses. It does NOT invent stubs -- the declarations are already where the
    author put them, which is the point."""
    new_name = bumped_name(iface)
    src = None
    for f in sorted(glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True)
                    + glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True)):
        if re.search(rf"^\(interface\s+{re.escape(iface)}\b", read(f), re.M):
            src = f
            break
    if src is None:
        raise SystemExit(f"bump: no file declares (interface {iface})")

    text = read(src)
    text, n = re.subn(rf"^\(interface\s+{re.escape(iface)}\b", f"(interface {new_name}",
                      text, count=1, flags=re.M)
    assert n == 1
    text = re.sub(rf"\(implements\s+{re.escape(iface)}\s*\)", f"(implements {new_name})", text)
    text = re.sub(rf"\bmodule\{{{re.escape(iface)}\}}", f"module{{{new_name}}}", text)
    text = re.sub(rf"\{{{re.escape(iface)}\.([A-Za-z0-9_|-]+)\}}", rf"{{{new_name}.\1}}", text)

    touched = [os.path.relpath(src, ROOT)]
    edits = {src: text}
    pats = ([os.path.join(ROOT, d, "**", "*.pact") for d in ("1_SOVEREIGN", "2_CITIZEN")]
            + [os.path.join(ROOT, "REPL", "**", "*.repl")])
    for pat in pats:
        for f in glob.glob(pat, recursive=True):
            if os.path.abspath(f) == os.path.abspath(src):
                continue
            a = read(f)
            b = re.sub(rf"\bmodule\{{{re.escape(iface)}\}}", f"module{{{new_name}}}", a)
            b = re.sub(rf"\{{{re.escape(iface)}\.([A-Za-z0-9_|-]+)\}}", rf"{{{new_name}.\1}}", b)
            b = re.sub(rf"\(implements\s+{re.escape(iface)}\s*\)", f"(implements {new_name})", b)
            if b != a:
                edits[f] = b
                touched.append(os.path.relpath(f, ROOT))

    print(f"{iface} -> {new_name}   ({len(touched)} file(s))")
    if not do_write:
        for f in touched[:12]:
            print(f"    {f}")
        if len(touched) > 12:
            print(f"    ... and {len(touched) - 12} more")
        print("  (preview -- pass --write to apply)")
        return new_name, touched
    for f, b in edits.items():
        write(f, b)

    # PROSE IS NOT REWRITTEN, AND SILENCE ABOUT THAT IS THE BUG.
    # The rewrites above are structural (`module{X}`, `{X.Schema}`, `(implements X)`). A module's
    # own @doc saying "implements VestingV4" is none of those, so it survives the bump and now
    # states a falsehood about the file it sits in -- measured on the first run of this mode,
    # VST's @doc claimed V4 while the module implemented V5. Rewriting prose automatically is
    # wrong (a doc may legitimately cite an old version as history), so report it and let the
    # author decide. An unreported leftover is how a doc drifts three versions behind, which is
    # exactly what the "NOT DECLARED IN VestingV2" annotation in that same file had done.
    left = []
    for f in sorted(edits):
        for i, line in enumerate(read(f).split("\n"), 1):
            if iface in line and "interface" not in line and f"module{{{iface}}}" not in line:
                left.append(f"{os.path.relpath(f, ROOT)}:{i}: {line.strip()[:88]}")
    if left:
        print(f"  {len(left)} unrewritten mention(s) of {iface} -- PROSE, check each:")
        for l in left[:10]:
            print(f"    {l}")
    return new_name, touched


def sovereign_gapped_modules():
    gaps = ifm.scan()
    return sorted((m for m, g in gaps.items() if "1_SOVEREIGN" in g["file"]),
                  key=lambda m: gaps[m]["file"])


def main():
    write_mode = "--write" in sys.argv

    if "--bump" in sys.argv:
        i = sys.argv.index("--bump")
        if i + 1 >= len(sys.argv):
            raise SystemExit("--bump needs an interface name, e.g. --bump VestingV4")
        bump_content(sys.argv[i + 1], write_mode)
        return 0

    if "--list" in sys.argv:
        for mname in sovereign_gapped_modules():
            g = ifm.scan()[mname]
            try:
                p = plan(mname)
                tag = ", ".join(f"{b['old_iface']}->{b['new_iface']} ({len(b['missing'])})"
                                 for b in p["bumps"])
            except SystemExit as e:
                tag = f"ERROR: {e}"
            print(f"  {mname:16} {g['file']:58} "
                  f"{len(g['recipe'])+len(g['reader']):3} gap(s) -> {tag}")
        return 0

    if "--all" in sys.argv:
        modules = sovereign_gapped_modules()
        all_renames = {}
        for mname in modules:
            p = plan(mname)
            print(f"{p['module']}:")
            for b in p["bumps"]:
                print(f"   {b['old_iface']} -> {b['new_iface']}  ({len(b['missing'])} stub(s))")
            if write_mode:
                renames, touched = apply_module(p)
                all_renames.update(renames)
                print(f"   wrote {p['path']}, touched {len(touched)} consumer file(s)")
        if write_mode:
            print(f"\n{len(modules)} module(s), {len(all_renames)} interface(s) bumped.")
        else:
            print("\n(preview only -- pass --write to apply)")
        return 0

    if "--module" not in sys.argv:
        print(__doc__)
        return 0
    mname = sys.argv[sys.argv.index("--module") + 1]
    # `--dotcalls` unions in every function another MODULE reaches by a DOT call and this one
    # does not declare. Those are what block `::` conversion, and the band scan cannot see them.
    extra = dotcall_gaps().get(mname, set()) if "--dotcalls" in sys.argv else set()
    p = plan(mname, extra)
    if p is None:
        print(f"{mname}: no gap found (nothing to do)")
        return 0

    print(f"{p['module']}  ({p['path']})")
    for b in p["bumps"]:
        print(f"  {b['old_iface']} -> {b['new_iface']}  ({len(b['missing'])} stub(s))")
        for s in b["stubs"]:
            print(f"   {s}")

    if write_mode:
        renames, touched = apply_module(p)
        print(f"\n  wrote {p['path']}")
        print(f"  rewrote {len(touched)} consumer(s): {', '.join(touched) if touched else '(none)'}")
    else:
        print("\n  (preview only -- pass --write to apply)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
