#!/usr/bin/env python3
"""_submodules.py -- is each SUBMODULE kept contiguous inside its class block?

    python3 REPL/tools/_submodules.py            per-module report
    python3 REPL/tools/_submodules.py --check    fail if the break count ROSE (gate)

WHAT A SUBMODULE IS. Owner convention, written down 2026-12-05 in `StoicSyntax-Prefixes.md`:
"Submodules are a convention of mine where we group stuff within a module as if it were its own
module. So it's an arrangement syntax." The scope segment of a scoped name is the submodule --
`URV` in `XI_URV|Credit`, `STOA` in `STOA|C_Collect`. `coin` and the Unity modules use it.

IT IS ARRANGEMENT ONLY. Pact has NO nested-module construct -- the parser lists what a module
body may hold and `module` is not in it -- so a submodule carries no encapsulation, no separate
governance and no access control. This tool checks filing, not safety.

WHY A SEPARATE TOOL FROM `canon_check.py`. There are TWO competing arrangement axes and
`canon_check` only knows one. The canonical band order is by CLASS (schemas -> constants ->
caps C1-C4 -> functions, `UC_` first); ordering by submodule instead would shatter every band.
So class is primary and submodule is SECONDARY: inside one class block, a submodule's members
must sit together. `canon_check` orders by class and is blind to the scope axis -- which is
exactly why this drift was invisible for as long as it has existed.

WHY A RATCHET RATHER THAN A PASS/FAIL. Measured at introduction: 591 scope-blocks, 193 breaks,
67.3% contiguous (tree-wide). A tool that simply failed would have to stay out of the gate until all 181 are
fixed, and a check outside the gate is a check nobody runs -- this repo already learned that from
`canon_check.py`, which has NEVER been wired in and had accumulated 64 non-canonical files
unnoticed. Pinning the current count means the gate blocks a REGRESSION today and the number can
only be driven down. Lower the pin whenever you fix some; the tool prints the new value.
"""
import argparse, collections, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "REPL", "tools"))
from _pactlex import balanced

# Pinned 2026-12-05 at the TREE-WIDE figure. MUST ONLY GO DOWN.
# 193, not 181: the first measurement globbed `1_SOVEREIGN` only (446 blocks / 181 breaks) and
# the citizen tree adds 147 blocks / 12 breaks. Same mistake `_executorplan.py` made against the
# citizen Talos -- a scoped scan reported as a tree-wide number. The scope of a baseline has to
# be stated or the next person re-derives a different one and calls the tool wrong.
BASELINE = 193

# Longest-first, so `URCi` is not eaten by `URC`, nor `AA` by `A`.
PREFIXES = ("URCix", "URCi", "URCv", "URCx", "URHC", "URC", "URH", "URD", "UDCx", "UDC",
            "UEV", "UCv", "UC", "UR", "CAP", "AAp", "AA", "Ap", "CCp", "CC", "Cp",
            "XIv", "XI", "XE", "XB", "INFO", "REPL", "GOV", "A", "C", "P", "X")
PRE_RE = re.compile(r'^(' + "|".join(PREFIXES) + r')_(.+)$')
DEF_RE = re.compile(r'\(def(?:un|cap|const|pact|schema|table)\s+([A-Za-z0-9|_+.-]+)')


def code_only(s):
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


def split_name(name):
    """(class, submodule) for a scoped name, else (class, None)."""
    if "|" not in name:
        m = PRE_RE.match(name)
        return (m.group(1) if m else "?"), None
    head = name.split("|")[0]
    m = PRE_RE.match(head)
    if m:                                  # canonical prefix-first: PREFIX_SCOPE|Name
        return m.group(1), m.group(2)
    return "?", head                       # legacy module-first: SCOPE|PREFIX_Name


def tree():
    out = []
    for top in ("1_SOVEREIGN", "2_CITIZEN"):
        for dp, _, fns in os.walk(os.path.join(ROOT, top)):
            out += [os.path.join(dp, f) for f in fns if f.endswith(".pact")]
    return sorted(out)


def scan():
    rows, tot = [], collections.Counter()
    for p in tree():
        s = code_only(io.open(p, encoding="utf8").read())
        for mm in re.finditer(r'^\(module\s+([A-Za-z0-9|_-]+)', s, re.M):
            e = balanced(s, mm.start())
            if e < 0:
                continue
            per = collections.defaultdict(list)
            for d in DEF_RE.finditer(s[mm.start():e + 1]):
                cl, sc = split_name(d.group(1))
                if sc:
                    per[cl].append(sc)
            blocks = breaks = 0
            detail = []
            for cl, seq in per.items():
                runs = collections.Counter()
                prev = None
                for sc in seq:
                    if sc != prev:
                        runs[sc] += 1
                    prev = sc
                blocks += len(runs)
                b = sum(runs.values()) - len(runs)
                breaks += b
                if b:
                    detail.append((cl, b, [k for k, v in runs.items() if v > 1]))
            if blocks:
                rows.append((os.path.relpath(p, ROOT), mm.group(1), blocks, breaks, detail))
                tot["blocks"] += blocks; tot["breaks"] += breaks
    return rows, tot


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    rows, tot = scan()
    rows.sort(key=lambda r: -r[3])
    if not a.check:
        print("SUBMODULE CONTIGUITY -- a scope's members must sit together inside its class block")
        for rel, mod, blocks, breaks, detail in rows:
            if not breaks:
                continue
            print(f"  {rel:<52}{mod:<14} blocks {blocks:>3}  breaks {breaks:>3}")
            for cl, b, scs in sorted(detail, key=lambda x: -x[1]):
                print(f"       {cl + '_':<8} {b:>3} break(s)   split submodule(s): {', '.join(sorted(scs))}")
    pct = 100 * (1 - tot["breaks"] / tot["blocks"]) if tot["blocks"] else 100
    print(f"\nsubmodules: {tot['blocks']} scope-block(s), {tot['breaks']} break(s) "
          f"-- {pct:.1f}% contiguous   (pinned baseline {BASELINE})")
    if a.check:
        if tot["breaks"] > BASELINE:
            sys.exit(f"!! submodule contiguity REGRESSED: {tot['breaks']} break(s) > "
                     f"baseline {BASELINE}. Keep each submodule's members together inside "
                     f"its class block, or justify and raise the pin deliberately.")
        if tot["breaks"] < BASELINE:
            print(f"   improved -- lower BASELINE in _submodules.py to {tot['breaks']}")
        print("submodules: clean -- contiguity has not regressed.")


if __name__ == "__main__":
    main()
