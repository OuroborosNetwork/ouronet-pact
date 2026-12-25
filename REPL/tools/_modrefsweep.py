#!/usr/bin/env python3
"""_modrefsweep.py -- convert in-module DOT calls to DYNAMIC MODULE REFERENCES (`::`).

    python3 REPL/tools/_modrefsweep.py                      report every site, per file
    python3 REPL/tools/_modrefsweep.py FILE                 report one file
    python3 REPL/tools/_modrefsweep.py FILE --apply          rewrite it

WHY. Owner ruling 2026-12-05, the Stoic Canon: "within a module code, there are no dot calls to
another module, this is forbidden ... the only functions that are not called with `::` are the
module's own existing functions." A `.` call is a QUALIFIED NAME REFERENCE -- Pact resolves it at
the CALLER's deploy time and copies the callee's transitive dependency closure into the caller's
module data. A `::` call is a MODREF, dispatched at runtime through the interface.

Both of the costs are measured, not argued:

  DEPLOY GAS, linear in the CALLEE's size (identical one-line caller, callee 5 -> 120 functions):
      callee fns      5       20       60      120
      with `.`      677    2,030    5,664   11,147      <- 38x at 120
      with `::`     294      295      295      296      <- flat
  HASH PINNING. The inlined copy carries the callee's hash, so upgrading the callee alone makes
  the caller abort: "Execution aborted, hash not blessed for module". PureV64 shipped 04_RPS.pact
  alone and killed staking plus all thirteen evictor steps in exactly this way.

TWO STRATEGIES, CHOSEN PER SITE, AND THE CHOICE IS ABOUT SCOPE SAFETY.

  (A) EXTEND AN EXISTING MODREF `let`. Most functions already open with
          (let ((ref-DALOS:module{OuronetDalosV5} DALOS) ...) body)
      so the binding is added there and the call is rewritten. Minimal diff, house style.

  (B) LOCAL `let` AT THE CALL SITE:  (RPS.f a) -> (let ((ref-RPS:module{I} RPS)) (ref-RPS::f a))
      Used when (A) is unsafe. Pact's plain `let` bindings CANNOT SEE EACH OTHER -- only `let*`
      can -- so a site sitting INSIDE the binding list of the very `let` we would extend cannot
      reference the ref we just added there. That is not hypothetical: `MTX|2|C_Inject` step 1
      bound `ref-IGNIS`, `ref-FVT`, `stale` and `iz-owner` in ONE list, with two dot calls among
      the value expressions. (A) there produces an unbound-variable error at load. Strategy (B)
      is valid in any expression position, so it is the fallback and never the other way round.

A ref is only added to a `let` when EVERY existing binding in that list is itself a modref
binding -- a list that mixes refs and values may be feeding later work this tool cannot see.
"""
import argparse, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "REPL", "tools"))
from _pactlex import balanced

TOPS = ("1_SOVEREIGN", "2_CITIZEN")
DOT = re.compile(r'(?<![A-Za-z0-9|_.\-"])([A-Z][A-Za-z0-9|_-]{1,18})\.([A-Z][A-Za-z0-9|_-]+)')
BIND = re.compile(r'\(ref-([A-Za-z0-9|_-]+):module\{([A-Za-z0-9|_-]+)\}\s+([A-Za-z0-9|_-]+)\)')


def strip_code(s):
    """Blank out string literals and `;;` comments so scans see CODE only."""
    o, i, n = [], 0, len(s)
    while i < n:
        c = s[i]
        if c == '"':
            o.append(" "); i += 1
            while i < n and s[i] != '"':
                step = 2 if s[i] == "\\" else 1
                o.append(" " * step); i += step
            o.append(" "); i += 1
        elif c == ";":
            while i < n and s[i] != "\n":
                o.append(" "); i += 1
        else:
            o.append(c); i += 1
    return "".join(o)


def tree_files():
    out = []
    for t in TOPS:
        for dp, _, fns in os.walk(os.path.join(ROOT, t)):
            out += [os.path.join(dp, f) for f in fns if f.endswith(".pact")]
    return sorted(out)


def catalogue():
    """(interface names, module names, module -> its declared surface, module -> its interface)."""
    ifn, mods, ifsrc, impl = set(), set(), {}, {}
    for p in tree_files():
        s = strip_code(io.open(p, encoding="utf8").read())
        for m in re.finditer(r'^\(interface\s+([A-Za-z0-9|_-]+)', s, re.M):
            ifn.add(m.group(1))
            e = balanced(s, m.start())
            ifsrc[m.group(1)] = s[m.start():e + 1] if e > 0 else ""
        for m in re.finditer(r'^\(module\s+([A-Za-z0-9|_-]+)', s, re.M):
            mods.add(m.group(1))
            e = balanced(s, m.start())
            impl[m.group(1)] = re.findall(r'\(implements\s+([A-Za-z0-9|_-]+)',
                                          s[m.start():e + 1] if e > 0 else "")
    return ifn, mods, ifsrc, impl


def iface_for(callee, fn, ifsrc, impl):
    """The interface of `callee` that DECLARES `fn`, or None -- then it must be added first."""
    for i in impl.get(callee, []):
        if i == "OuronetPolicyV2" or i.startswith("stoa"):
            continue
        src = ifsrc.get(i, "")
        # A declared member is not always a defun. An interface may declare a `defconst`, and
        # a constant IS reachable through a modref as long as it is not APPLIED -- `r::KC`
        # returns the value, `(r::KC)` raises "Cannot apply value to non-closure". Matching
        # defuns only made the tool report `RPS.CT_DEFAULT_MIN_INJECT` as still blocked AFTER
        # the bump had already declared it, which would have driven a second, pointless bump.
        # `NAME:` would REQUIRE a return type, and plenty of declarations have none --
        # `(defun C_Collect (patron:string account:string))`, `(defun A_BunnyRGBSet (...))`.
        # Matching on the colon reported both as undeclared after their interfaces had just
        # been authored to declare them.
        if (re.search(r'\(defun\s+' + re.escape(fn) + r'(?![A-Za-z0-9|_+-])', src)
                or re.search(r'\(defconst\s+' + re.escape(fn) + r'(?![A-Za-z0-9|_+-])', src)):
            return i
    return None


def house_names():
    """callee -> the ref name the tree ALREADY uses for it, by majority.

    Derived rather than invented: the tree spells AQP-SCORE's ref `ref-SCR` and AQP-FVT's
    `ref-FVT`, which no rule produces from the module name. Guessing `ref-AQP-SCORE` would be
    correct Pact and wrong house style, and style here is a hard requirement.
    """
    from collections import Counter
    tally = {}
    for p in tree_files():
        for nm, _if, mod in BIND.findall(strip_code(io.open(p, encoding="utf8").read())):
            tally.setdefault(mod, Counter())[nm] += 1
    return {mod: c.most_common(1)[0][0] for mod, c in tally.items()}


def own_modules(src):
    return set(re.findall(r'^\(module\s+([A-Za-z0-9|_-]+)', src, re.M))


def sites_in(path, ifn, mods, ifsrc, impl):
    """Every in-module dot-call site: (start, end_of_name, callee, fn, iface_or_None)."""
    raw = io.open(path, encoding="utf8").read()
    code = strip_code(raw)
    mine = own_modules(code)
    out = []
    for m in DOT.finditer(code):
        callee, fn = m.group(1), m.group(2)
        if callee in ifn or callee not in mods or callee in mine:
            continue
        out.append((m.start(), m.end(), callee, fn, iface_for(callee, fn, ifsrc, impl)))
    return raw, code, out


def modref_let_for(code, pos):
    """Innermost `let` that is SAFE to extend for a site at `pos`.

    Safe means: every binding already in the list is a modref binding, and `pos` lies in the
    let's BODY rather than inside the binding list itself. The second condition is the whole
    point -- see the module docstring on `MTX|2|C_Inject` step 1.
    Returns (binding_list_start, binding_list_end, {callee: refname}) or None.
    """
    best = None
    for m in re.finditer(r'\(let\*?\s*\(', code):
        lend = balanced(code, m.start())
        if lend < 0 or not (m.start() < pos < lend):
            continue
        blist = code.index("(", m.end() - 1)
        bend = balanced(code, blist)
        if bend < 0 or pos <= bend:       # site is INSIDE the binding list -> unsafe
            continue
        inner = code[blist + 1:bend]
        forms = [f for f in re.finditer(r'\(', inner)]
        binds = BIND.findall(inner)
        # every top-level binding must be a modref binding
        depth, tops = 0, 0
        for ch in inner:
            if ch == "(":
                if depth == 0:
                    tops += 1
                depth += 1
            elif ch == ")":
                depth -= 1
        if tops != len(binds):
            continue
        if best is None or blist > best[0]:
            best = (blist, bend, {mod: nm for nm, _i, mod in binds})
    return best


def enclosing_let(code, pos):
    """Innermost `(let ...)` form containing `pos`, as (start, end_exclusive).

    Strategy C wraps THIS form in a modref `let`, which is the shape the tree already uses --
    `MTX|2|C_Inject` step 0 opens with a modref-only `let` and nests the value `let` inside it.
    One added binding then serves every site in the whole binding list, where strategy B would
    have emitted a separate inline `let` per site and blown the 88-92 char line budget.
    """
    best = None
    for m in re.finditer(r'\(let\*?\s*\(', code):
        e = balanced(code, m.start())
        if e < 0 or not (m.start() < pos < e):
            continue
        if best is None or m.start() > best[0]:
            best = (m.start(), e + 1)
    return best


def head_span(code, pos):
    """Span of the call form whose head is the name starting at `pos`, or None."""
    i = pos - 1
    while i >= 0 and code[i] in " \t\r\n":
        i -= 1
    if i < 0 or code[i] != "(":
        return None
    e = balanced(code, i)
    return (i, e + 1) if e > 0 else None


def body_start(raw, code, st, en):
    """Where a definition's BODY begins: after the parameter list and all metadata.

    `@doc`, `@event` and `@managed` are metadata and Pact requires them BEFORE the body, so a
    `let` wrapper must open after them. Returns None when no parameter list can be found.
    """
    m = re.compile(r'\((?:defun|defcap|defpact)\s+[A-Za-z0-9|_+-]+:?[^\s(]*\s*').match(code, st)
    if not m:
        return None
    i = m.end()
    if i >= len(code) or code[i] != "(":
        return None
    i = balanced(code, i)              # end of the parameter list
    if i < 0:
        return None
    i += 1
    while True:                        # skip metadata forms, in any order
        j = i
        while j < en and code[j] in " \t\r\n":
            j += 1
        if code.startswith("@doc", j):
            k = raw.find('"', j)
            if k < 0:
                return None
            k += 1
            while k < len(raw) and raw[k] != '"':
                k += 2 if raw[k] == "\\" else 1
            i = k + 1; continue
        if code.startswith("@event", j):
            i = j + len("@event"); continue
        if code.startswith("@managed", j):
            i = j + len("@managed")
            while i < en and code[i] in " \t":
                i += 1
            while i < en and code[i] not in "(\n":   # optional manager args
                i += 1
            continue
        return j
    return None


def rewrite(path, apply=False, verbose=True):
    """ONE span replacement per definition. That is the whole design, and it is a bug fix.

    The first version did two passes: rewrite every call head, then insert the `let`s. Rewriting
    `RPS.f` as `ref-RPS::f` LENGTHENS the text, so every offset computed before that pass was
    stale by the time the second pass ran -- and the second pass inserted a `let` wrapper into
    the middle of a string literal, producing
        "DSA vault not defined or ina(let ((ref-RPS:module{...} RPS))\n      ctive")
    which is syntactically valid Pact and semantically nonsense. Nothing short of loading the
    module would have caught it.

    So: for each top-level definition that dot-calls anything, compute ONE replacement for its
    whole body -- heads rewritten AND the `let` opened -- from the ORIGINAL text, then apply the
    replacements last-first. No offset outlives the edit that would invalidate it. A `defpact` is
    handled per STEP, because each step is its own scope.
    """
    ifn, mods, ifsrc, impl = CAT
    raw = io.open(path, encoding="utf8").read()
    code = strip_code(raw)
    mine = own_modules(code)

    def hits(seg_code):
        out = []
        for m in DOT.finditer(seg_code):
            c, f = m.group(1), m.group(2)
            if c in ifn or c not in mods or c in mine:
                continue
            out.append((m.start(), m.end(), c, f, iface_for(c, f, ifsrc, impl)))
        return out

    all_hits = hits(code)
    blocked = sorted({(c, f) for _s, _e, c, f, i in all_hits if i is None})
    scopes = []                        # (start, end) of each scope to wrap
    for m in re.finditer(r'^\s*\((defun|defcap|defpact)\s', raw, re.M):
        st = raw.index("(", m.start())
        en = balanced(code, st)
        if en < 0:
            continue
        if m.group(1) == "defpact":
            for sm in re.finditer(r'\(step(?:-with-rollback)?\s', code[st:en]):
                ss = st + sm.start()
                se = balanced(code, ss)
                if se > 0:
                    scopes.append((ss + len("(step"), se))   # inside the step form
        else:
            bs = body_start(raw, code, st, en)
            if bs is not None:
                scopes.append((bs, en))
    scopes = [(a_, b_) for a_, b_ in scopes if any(a_ <= h[0] and h[1] <= b_ for h in all_hits)]
    scopes.sort()
    keep = [sc for i, sc in enumerate(scopes)
            if not any(j != i and o[0] <= sc[0] and sc[1] <= o[1] for j, o in enumerate(scopes))]

    plan = []
    for a_, b_ in keep:
        inner = [h for h in all_hits if a_ <= h[0] and h[1] <= b_ and h[4] is not None]
        if not inner:
            continue
        plan.append((a_, b_, inner))
    nconv = sum(len(p[2]) for p in plan)
    if verbose:
        print(os.path.relpath(path, ROOT))
        print(f"   sites {len(all_hits)}   convertible {nconv}   scopes wrapped {len(plan)}"
              f"   blocked {len(blocked)}")
        for c, f in blocked:
            print(f"      BLOCKED  {c}.{f}   (not on {c}'s interface -- add + bump first)")
    if not apply or not plan:
        return len(all_hits), nconv, blocked

    out = raw
    for a_, b_, inner in sorted(plan, key=lambda x: -x[0]):
        seg = raw[a_:b_]
        for st, en, c, f, i in sorted(inner, key=lambda x: -x[0]):
            ref = "ref-" + NAMES.get(c, c)
            assert seg[st - a_:en - a_] == f"{c}.{f}", "offset drift"
            seg = seg[:st - a_] + f"{ref}::{f}" + seg[en - a_:]
        need = {}
        for _s, _e, c, _f, i in inner:
            need[c] = ("ref-" + NAMES.get(c, c), i)
        ls = out.rfind("\n", 0, a_) + 1
        ind = raw[ls:a_]
        ind = ind if ind.strip() == "" else "        "
        binds = " ".join(f"({r}:module{{{i}}} {c})" for c, (r, i) in sorted(need.items()))
        body = seg.strip("\n").replace("\n", "\n    ")
        # `a_` already sits just after the newline + indentation of the body's first line, so
        # prefixing another newline would leave a blank line (with trailing spaces) after @event.
        out = (out[:a_] + f"(let ({binds})\n{ind}    {body}\n{ind})" + out[b_:])
    io.open(path, "w", encoding="utf8").write(out)
    return len(all_hits), nconv, blocked


def main():
    global CAT, NAMES
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="*")
    ap.add_argument("--apply", action="store_true")
    a = ap.parse_args()
    CAT = catalogue()
    NAMES = house_names()
    targets = [os.path.join(ROOT, f) if not os.path.isabs(f) else f for f in a.files] or tree_files()
    T = [0, 0, 0]
    for p in targets:
        n, e, b = rewrite(p, a.apply, verbose=True)
        if n:
            T[0] += n; T[1] += e; T[2] += len(b)
    print(f"\nTOTAL sites {T[0]}   converted {T[1]}   blocked {T[2]}"
          + ("   (APPLIED)" if a.apply else "   (dry run -- pass --apply)"))


if __name__ == "__main__":
    main()
