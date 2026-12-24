#!/usr/bin/env python3
"""Carry `_pricesync.py --check`'s two prose figures into IGNIS-PRICING.md.

`_pricesync.py` is fatal in the gate and requires the ONE hand-written pricing document to quote
two numbers the generator computes:

    the tally line     `N exact  ·  N floor  ·  2 STOA-only  ·  N exempt  ·  N unresolved  ·  N unpriced`
    the client total   `**N** Talos client functions carry a price; **N** carry no row`

Both move whenever an entrypoint is added, deleted or re-priced -- which is every round that
touches the client surface. The check prints the expected tally VERBATIM and the expected total
in parentheses, so both are mechanically derivable and there is no judgement in applying them.

WHY A TOOL. Doing this by hand costs a gate run per round and gets the two figures out of step
with each other, because the tally and the total are reported by different lines of the same
check and it is easy to fix one and re-run. The PROSE AROUND them stays hand-written: this
touches only the two generated figures, never the sentences that explain them.
"""
import os, re, subprocess, sys

ROOT = "/home/ancientbox/ClaudeWS/OuroborosNetwork/_onchain/Ouronet"
DOC = os.path.join(ROOT, "OuronetInformational/IGNIS-PRICING/IGNIS-PRICING.md")


def check():
    return subprocess.run(["python3", "REPL/tools/_pricesync.py", "--check"], cwd=ROOT,
                          capture_output=True, text=True).stdout


def main():
    out = check()
    if "do not match their generator" not in out:
        print("pricing prose: clean")
        return 0
    s = open(DOC, encoding="utf-8").read()
    o = s

    m = re.search(r'expected line: (.+)', out)
    if m:
        tally = m.group(1).strip()
        s = re.sub(r'^\d+ exact  ·  \d+ floor  ·  \d+ STOA-only  ·  \d+ exempt  ·  '
                   r'\d+ unresolved  ·  \d+ unpriced$', tally, s, flags=re.M)

    t = re.search(r"client-function total \((\d+)\)", out)
    if t:
        total = t.group(1)
        # the "carry no row" half is the sheet's UNPRICED count, which the tally line also states
        u = re.search(r'·  (\d+) unpriced', s)
        unpriced = u.group(1) if u else None
        if unpriced:
            s = re.sub(r'\*\*\d+\*\* Talos client functions carry a price; \*\*\d+\*\* carry no row',
                       f'**{total}** Talos client functions carry a price; **{unpriced}** carry no row', s)

    if s == o:
        print("pricing prose: nothing substitutable -- fix by hand:\n" +
              "\n".join(l for l in out.splitlines() if "DRIFT" in l or "expected" in l))
        return 1
    open(DOC, "w", encoding="utf-8").write(s)
    out2 = check()
    ok = "do not match their generator" not in out2
    print("pricing prose: " + ("clean" if ok else "still drifted:\n" +
          "\n".join(l for l in out2.splitlines() if "DRIFT" in l or "expected" in l)))
    return 0 if ok else 1


sys.exit(main())
