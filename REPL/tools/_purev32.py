#!/usr/bin/env python3
"""Emit and verify the PureV32 hand-deploy round -- the Unity wrap previews + the DSA fee floor.

WHAT THIS ROUND IS. Two things PureV31 left undone, and a demonstration of why `--diff` is not
the authority on a round's size.

    01_deploy.pact .. NN   ouronet-ns   chain 0 only -- 8 modules

  1] THE UNITY WRAP PREVIEWS. V31 put `LQD|C_WrapUnity` / `LQD|C_UnwrapUnity` on chain with no
     `INFO_` reader -- the only priced-but-unquotable entrypoints the registry has ever
     carried. OuronetUI skips both, so no cost can be shown before signing. LIQUID gains
     `URCi_WrapUnity` / `URCi_UnwrapUnity` (StoaLiquidStakingV4 -> V5, seven consumers) and
     INFO-ONE gains the two readers (InfoOneV5 -> V6, which nothing else names).
  2] THE DSA OPERATOR FEE FLOOR, 10 per-mille (1%) -> 1 (0.1%). Owner ruling 2026-11-22.

UNLIKE V31 THERE IS NO NAMESPACE SEAM. Every module here is `ouronet-ns` and chain-0 only, so
this tool carries no `_check_seam` and no file `00`. What it does carry instead is the check
V32's own composition demands:

THE SELECTION CHECK -- `_check_expected`. This round ships a module that the planner's own
selection CANNOT see. `AQP-DSA`'s only change is `DSA_FEE_MIN`, a `defconst`: no signature
moves, no interface is named, so it appears in neither the shape diff nor the interface
cascade. Planned without an explicit `extra` entry the round reported "modules needing
redeploy: 7" and silently omitted the module the round's second half is ABOUT -- the fee floor
would still read 10 on chain, Step 14 at 5 per-mille would still abort, and every check in the
repo would have been green. So the expected module set is declared here and diffed against
what was emitted. A round that loses a module fails the build.

    python3 REPL/tools/_purev32.py --plan    # what the scoped planner bins, no writes
    python3 REPL/tools/_purev32.py --write   # emit Deploy/PureV32/
    python3 REPL/tools/_purev32.py --check   # does Deploy/PureV32/ match the sources?
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV32")
ROUND_NAME = "2026-11-v32-previews-and-fee"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived -- see the docstring. Two of
# these are here for reasons the planner cannot infer:
#   08_DSA.pact        a `defconst` change: invisible to both shape diff and cascade
#   02_INFO-ONE+.pact  in the cascade AND shape-changed, so it would be selected anyway; listed
#                      for completeness because the round is small enough to state in full
EXPECTED = {
    "12_LIQUID.pact",        # + URCi_WrapUnity / URCi_UnwrapUnity   (StoaLiquidStakingV5)
    "02_INFO-ONE+.pact",     # + INFO_LIQUID|WrapUnity / |UnwrapUnity (InfoOneV6)
    "08_DSA.pact",           # DSA_FEE_MIN 10 -> 1                    (defconst only)
    "01_TS01-A.pact",        # cascade only
    "03_TS01-C2.pact",       # cascade only
    "04_TS01-C3.pact",       # cascade only
    "13_OUROBOROS.pact",     # cascade only
    "00_Demipad.pact",       # cascade only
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
        sys.exit("PureV32: the emitted module set does not match EXPECTED. "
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
            print("\nPureV32 is STALE. Regenerate: python3 REPL/tools/_purev32.py --write")
            return 1
        print(f"PureV32: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
