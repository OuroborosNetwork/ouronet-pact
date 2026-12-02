#!/usr/bin/env python3
"""Classify every tool in the tree into FAMILIES, so the auxiliary code can be seen at once.

    python3 REPL/tools/_toolfamilies.py            # table
    python3 REPL/tools/_toolfamilies.py --json     # for the UI

THE QUESTION THIS ANSWERS, asked by the owner on 2026-12-02: "these scripts that im always
running after deploy pipeline, arent these also sort of part of the gate?"

NO -- AND THE REASON IS STRUCTURAL RATHER THAN HISTORICAL. The gate must run OFFLINE. `CLAUDE.md`
states it outright about `_registrylive.py`: it "cannot join the gate because the gate must run
offline". A check that asks the chain cannot be deterministic, cannot run without a network, and
would make a green gate depend on a node being up. So the post-deploy scripts are a SECOND
family, deliberately outside the gate, and the gate's offline-ness is what they exist to
compensate for: the gate proves the repo is self-consistent, the probes prove the CHAIN agrees
with it. Neither can do the other's job.

THE FAMILIES ARE DERIVED, NOT LISTED. Everything below is computed by reading the tools: who
`_gate.py` shells out to, who imports the RPC client or offers `--probe`, who offers `--write`.
A hand-kept list of 166 tools is a thing that drifts the first time someone forgets a line --
the same argument `_skillindex.py` settles for guidance documents and `_toolindex.py` for the
tool index itself.
"""
import io
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DIRS = ("REPL/tools", "tools", "OuronetInformational/tools", "scripts")


def _read(p):
    try:
        return io.open(p, encoding="utf8", errors="replace").read()
    except OSError:
        return ""


def inventory():
    gate_src = _read(os.path.join(ROOT, "REPL", "tools", "_gate.py"))
    in_gate = set(re.findall(r'"tools/(_[a-z0-9]+)\.py"', gate_src))

    out = []
    for d in DIRS:
        full = os.path.join(ROOT, d)
        if not os.path.isdir(full):
            continue
        for f in sorted(os.listdir(full)):
            if not f.endswith(".py"):
                continue
            stem = f[:-3]
            src = _read(os.path.join(full, f))
            doc = ""
            m = re.search(r'^"""(.*?)(?:\n|""")', src, re.S)
            if m:
                doc = m.group(1).strip()[:160]
            chain = bool(re.search(r'import _registry|from _registry|requests\.|urllib', src))
            probe = '"--probe"' in src
            write = '"--write"' in src
            check = '"--check"' in src
            apply_ = '"--apply"' in src
            # FAMILY IS THE FIRST TRUE ONE, and the order encodes the real hierarchy: being run
            # BY the gate is the strongest fact about a tool (it is load-bearing for every
            # commit), then whether it touches the network (which is why it cannot be).
            if stem in in_gate:
                fam = "gate"
            elif chain or probe:
                fam = "chain"
            elif write:
                fam = "generator"
            else:
                fam = "analyser"
            out.append({"name": stem, "dir": d, "family": fam, "doc": doc,
                        "lines": src.count("\n") + 1,
                        "bytes": len(src.encode("utf8")),
                        "in_gate": stem in in_gate,
                        "chain": chain, "probe": probe,
                        "write": write, "check": check, "apply": apply_})
    return out


def main():
    inv = inventory()
    if "--json" in sys.argv:
        fams = {}
        for t in inv:
            fams[t["family"]] = fams.get(t["family"], 0) + 1
        print(json.dumps({"total": len(inv), "families": fams,
                          "lines": sum(t["lines"] for t in inv), "tools": inv},
                         ensure_ascii=False))
        return 0
    order = ["gate", "chain", "generator", "analyser"]
    why = {
        "gate": "RUN BY _gate.py -- offline, deterministic, fatal on every commit",
        "chain": "ASKS THE CHAIN -- cannot join the gate, which must run offline",
        "generator": "WRITES a tracked artefact (--write); the gate diffs what they produce",
        "analyser": "read-only measurement; run by hand when a question needs an answer",
    }
    print(f"auxiliary code: {len(inv)} tool(s), "
          f"{sum(t['lines'] for t in inv):,} lines across {len(DIRS)} directories\n")
    for fam in order:
        ts = [t for t in inv if t["family"] == fam]
        print(f"{fam.upper():<10} {len(ts):>3}   {why[fam]}")
    print()
    for fam in order:
        ts = [t for t in inv if t["family"] == fam]
        if not ts:
            continue
        print(f"-- {fam} ({len(ts)}) " + "-" * 60)
        for t in ts:
            flags = "".join([
                "G" if t["in_gate"] else ".", "C" if t["chain"] else ".",
                "P" if t["probe"] else ".", "W" if t["write"] else ".",
                "K" if t["check"] else ".", "A" if t["apply"] else "."])
            print(f"   {t['name']:<26} {flags}  {t['lines']:>5}L  {t['doc'][:70]}")
    print("\n  flags: G=in gate  C=chain client  P=--probe  W=--write  K=--check  A=--apply")
    return 0


if __name__ == "__main__":
    sys.exit(main())
