#!/usr/bin/env python3
"""Emit and verify the PureV33 hand-deploy round -- one function body in AQP-DSA.

WHAT IT SHIPS. `URC_CaptureUnits` capped an agency's capture by `nodes` unconditionally, so a
vault running with oracling OFF -- no reporter, by design -- gave every agency
`min(stake capacity, 0)` = 0. They staked correctly, reported correct quintessence, and earned
nothing. The spec had the other branch from the start; globalising the per-FVT `oracle-on`
flag carried the expiry half and dropped the node-cap half.

    01_deploy.pact   ouronet-ns   chain 0 only -- AQP-DSA, nothing else

WHY THE EXPECTED SET IS DECLARED AND DIFFED. `--diff` does not list AQP-DSA, for the THIRD
distinct reason in three rounds: V32 was a `defconst`, this is a FUNCTION BODY. Shape
comparison sees names and signatures and neither moved, so the module reads identical to the
chain while computing a different answer. The round therefore cannot be derived -- it is
stated, and `_check_expected` fails the build in both directions if what is emitted drifts
from what was stated.

    python3 REPL/tools/_purev33.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV33")
ROUND_NAME = "2026-11-v33-dsa-capture"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived -- see the docstring. Two of
# these are here for reasons the planner cannot infer:
#   08_DSA.pact        a `defconst` change: invisible to both shape diff and cascade
#   02_INFO-ONE+.pact  in the cascade AND shape-changed, so it would be selected anyway; listed
#                      for completeness because the round is small enough to state in full
EXPECTED = {
    "08_DSA.pact",           # URC_CaptureUnits honours external-oracle; uptime 1000 when OFF
}


def _load(name):
    spec = importlib.util.spec_from_file_location(
        name, os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


# THE SHARED ROUND MACHINERY LIVES IN `_purev10`, not in `_deploybundle` -- the bundler plans,
# `_purev10` runs the scoped emit. Retargeted at THIS round rather than copied, which is also
# how `_purev31.py` does it.
_v10 = _load("_purev10")
_v10.ROUND_NAME = ROUND_NAME
_v10.ROUND_FOLDER = DEST


def _sources(body):
    return re.findall(r"^;; ===== (\S+\.pact) =+$", body, re.M)


def _check_expected(files):
    """Every module in EXPECTED must appear in exactly one emitted transaction, and nothing else.

    The round's composition is the thing most able to be wrong without anything saying so --
    see the docstring on `08_DSA.pact`. Both directions are checked: a MISSING module is the
    failure that shipped a wrong constant, and an UNEXPECTED one means the cascade grew and
    nobody re-read it."""
    got = set()
    for body in files.values():
        got |= {os.path.basename(s) for s in _sources(body)}
    missing, extra = EXPECTED - got, got - EXPECTED
    if missing or extra:
        for m in sorted(missing):
            print(f"  MISSING from the round: {m}")
        for e in sorted(extra):
            print(f"  UNEXPECTED in the round: {e}")
        sys.exit("PureV33: the emitted module set does not match EXPECTED. "
                 "Fix the round entry, or update EXPECTED and say why.")


def scoped():
    files, manifest = _v10._run_scoped_round()
    out, n = {}, 0
    for _, body in files.items():
        n += 1
        body = re.sub(r"^;; OURONET DEPLOY -- file \d+ of \d+$",
                      f";; OURONET DEPLOY -- file {n} of {len(files)}"
                      f"   ·   ouronet-ns   ·   CHAIN 0 ONLY",
                      body, count=1, flags=re.M)
        out[f"{n:02d}_deploy.pact"] = body
    _check_expected(out)
    return out, manifest


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "--plan"
    files, manifest = scoped()
    total = sum(len(b.encode("utf8")) for b in files.values())

    if mode == "--plan":
        for n in sorted(files):
            b = files[n]
            mods = re.findall(r'^\(module\s+(\S+)', b, re.M)
            ifaces = re.findall(r'^\(interface\s+(\S+)', b, re.M)
            print(f"  {n}  chain 0  {len(b.encode('utf8')):>8,} B   "
                  f"interfaces={ifaces or '-'}  modules={mods}")
        print(f"  TOTAL {total:,} B across {len(files)} transaction(s)")
        return 0

    if mode == "--write":
        os.makedirs(DEST, exist_ok=True)
        for n, b in files.items():
            io.open(os.path.join(DEST, n), "w", encoding="utf8").write(b)
        io.open(os.path.join(DEST, "MANIFEST-round.md"), "w", encoding="utf8").write(manifest)
        print(f"wrote {DEST} -- {len(files)} transaction(s), {total:,} bytes, + MANIFEST-round.md")
        return 0

    if mode == "--check":
        bad = []
        for n, b in files.items():
            p = os.path.join(DEST, n)
            if not os.path.isfile(p):
                bad.append(f"MISSING  {n}")
            elif io.open(p, encoding="utf8").read() != b:
                bad.append(f"STALE    {n}")
        bad += [f"ORPHAN   {f}" for f in os.listdir(DEST)
                if re.match(r"^\d+_deploy\.pact$", f) and f not in files]
        mp = os.path.join(DEST, "MANIFEST-round.md")
        if not os.path.isfile(mp):
            bad.append("MISSING  MANIFEST-round.md")
        elif io.open(mp, encoding="utf8").read() != manifest:
            bad.append("STALE    MANIFEST-round.md")
        if bad:
            for x in bad:
                print("  " + x)
            print("\nPureV33 is STALE. Regenerate: python3 REPL/tools/_purev33.py --write")
            return 1
        print(f"PureV33: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
