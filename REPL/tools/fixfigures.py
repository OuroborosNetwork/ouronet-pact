#!/usr/bin/env python3
"""Carry a cross-cutting `_docsfigures.py` figure into the documentation PROSE.

The sibling of `fixround.py`, for the same reason: the figure is GENERATED from the tree, quoted
in a dozen prose sentences, `_docsfigures.py --check` is fatal in the gate, and there is no
`--write` -- so every source edit that moves `wc -l` leaves the gate red and the repair is a hand
sweep across a dozen files. That sweep is what went wrong once already.

IT DOES NOT GUESS WHICH NUMBER IS THE FIGURE, and that is the whole design. The first cut of this
tool found the stale value by PROXIMITY -- any comma-grouped number of the same digit-count within
a tolerance of the new one. Its own dry run caught it about to rewrite

    OuronetDocumentation/30-modules/66-aqp-info.md:23
    | deployed size | 142,191 characters |

which is AQP-INFO's deployed module size, not the tree's line count, and is 1,162 away from it by
coincidence. That is DEFECT-LEDGER 8.54 reproduced by the tool written to prevent it. So the old
value is now a REQUIRED ARGUMENT: the caller states the pair, the tool rewrites exact matches
only, and nothing is inferred.

TWO GUARDS ON TOP, both from 8.54:
  - a match immediately followed by `%` is NEVER a tree inventory. The file is SKIPPED WHOLE and
    reported, for a human to split by hand.
  - every change prints its containing LINE in dry-run mode, so a wrong pair is visible rather
    than inferred. `--apply` is required to write (CLAUDE.md).

    python3 REPL/tools/fixfigures.py --from 143,333 --to 143,353
    python3 REPL/tools/fixfigures.py --from 143,333 --to 143,353 --apply
    python3 REPL/tools/fixfigures.py --check        # just name the drifted figures and exit
"""
import io
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOCS = os.path.join(ROOT, "OuronetDocumentation")


def report():
    """What `_docsfigures.py --check` says is drifted. The checker is the only authority on the
    NEW value; it cannot tell us the old one when it reports ABSENT, which is why `--from`
    exists."""
    out = subprocess.run([sys.executable, os.path.join(ROOT, "REPL", "tools", "_docsfigures.py"),
                          "--check"], cwd=ROOT, capture_output=True, text=True).stdout
    rows = []
    for m in re.finditer(r"^\s*ABSENT\s+(.+?)\s{2,}([\d,]+)\s", out, re.M):
        rows.append(("ABSENT", m.group(1).strip(), m.group(2), None))
    for m in re.finditer(r"^\s*NEAR-MISS\s+(.+?): tree says ([\d,]+), prose carries ([\d,]+)",
                         out, re.M):
        rows.append(("NEAR-MISS", m.group(1).strip(), m.group(2), m.group(3)))
    return rows


def main():
    rows = report()
    if "--check" in sys.argv or ("--from" not in sys.argv and "--to" not in sys.argv):
        if not rows:
            print("figures: no drift")
            return 0
        for kind, label, new, old in rows:
            if old:
                print("  %-10s %-28s tree %s, prose %s   -> "
                      "fixfigures.py --from %s --to %s" % (kind, label, new, old, old, new))
            else:
                print("  %-10s %-28s tree says %s; prose carries an older value this tool "
                      "cannot infer -- pass it with --from" % (kind, label, new))
        print("\n  A NEAR-MISS names the stale value, so the command is printed above.")
        print("  An ABSENT does not: find it (git log -p, or the previous run) and state it.")
        return 0

    try:
        old = sys.argv[sys.argv.index("--from") + 1]
        new = sys.argv[sys.argv.index("--to") + 1]
    except (ValueError, IndexError):
        print("usage: fixfigures.py --from OLD --to NEW [--apply]")
        return 2
    if old == new:
        print("figures: --from and --to are the same value")
        return 2
    apply = "--apply" in sys.argv

    changed = skipped = 0
    for root, _d, files in os.walk(DOCS):
        for f in sorted(files):
            if not f.endswith(".md"):
                continue
            p = os.path.join(root, f)
            s = io.open(p, encoding="utf-8").read()
            if old not in s:
                continue
            rel = os.path.relpath(p, ROOT)
            if re.search(re.escape(old) + r"\s*%", s):
                print("  SKIP  %s -- %s is suffixed by %%; split it by hand" % (rel, old))
                skipped += 1
                continue
            for i, ln in enumerate(s.split("\n"), 1):
                if old in ln:
                    print("  %s:%d\n      %s" % (rel, i, ln.strip()[:120]))
            if apply:
                io.open(p, "w", encoding="utf-8").write(s.replace(old, new))
            changed += 1
    print("\nfigures: %s %d file(s) %s -> %s, %d skipped"
          % ("rewrote" if apply else "would rewrite", changed, old, new, skipped))
    if not apply:
        print("  READ THE LINES ABOVE before applying -- a wrong --from silently rewrites a")
        print("  DIFFERENT quantity, which is exactly DEFECT-LEDGER 8.54.")
        print("  Then re-run with --apply.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
