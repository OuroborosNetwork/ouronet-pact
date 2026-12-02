#!/usr/bin/env python3
"""Emit and verify the PureV53 hand-deploy round -- the VestaMinter cronoton.

ONE MODULE. `AA_VestaMinterLeg` daily-mints Primal VESTA onto DSP1 (the standard dispenser;
PureV52/13 already granted it the Primal mint role) and injects it into five Standard Score
Aggregators -- UnityVault 6%, VestaMakerVault 13%, StoicismVault 20%, OuroLpFarm 27%,
SilverStoaLpFarm 34% of a 100-VESTA/day total. UnityVault's 6% releases at its own, later
genesis (block 1,000,000); before it the daily mint is 94 VESTA and the ledger row's own
`legs` list is 4 long, not 5.

WHY THIS FILE EXISTS, inherited from `_purev48` through `_purev51` and still earning it: a
round's composition is the thing most able to be wrong with nothing saying so. `EXPECTED` is
checked in BOTH directions. The UNEXPECTED direction is the one that matters here -- nothing
in this round touches the V52 cascade (AQP-SCHEMAS/SCORE/RPS/VCT, the forge module, or
AQP-FVT) a second time; this round only READS VestaForge's config and AQP-FVT's reward
links, it does not change either module's shape.
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV53")
ROUND_NAME = "2026-12-v53-vesta-minter"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived. One: the interface bump
# selects it, there is no new price key so no `also`, and nothing is placed outside the chain.
#
# THE SET IS CHECKED IN BOTH DIRECTIONS. None of the V52 cascade's own modules
# (00_AQP-SCHEMAS.pact, 02_SCORE.pact, 04_RPS.pact, 04b_RPSC.pact, 05_FVT.pact, 06_VCT.pact,
# 03b_DOM.pact, 04_TS02-C3.pact) may be in this round -- all are byte-identical in SHAPE to
# the chain and name no interface this round bumps. It would simply ship and look like
# diligence while changing nothing.
EXPECTED = {
    # ONE MODULE. `DispenserV9` is a bump of DSP's own co-located interface and IS emitted
    # alongside it, in the same transaction, which is why the bump costs nothing beyond this
    # file.
    "03_DSP+.pact",             # DispenserV8 -> V9; VestaMinter submodule
}


def _load(name):
    spec = importlib.util.spec_from_file_location(
        name, os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


# THE SHARED ROUND MACHINERY LIVES IN `_purev10`, not in `_deploybundle` -- the bundler plans,
# `_purev10` runs the scoped emit (back up `Deploy/`, run the planner scoped, capture, restore,
# verify the restore). Retargeted at THIS round rather than copied, as every `_purev*` round
# script since `_purev31` also does.
_v10 = _load("_purev10")
_v10.ROUND_NAME = ROUND_NAME
_v10.ROUND_FOLDER = DEST


def _sources(body):
    return re.findall(r"^;; ===== (\S+\.pact) =+$", body, re.M)


def _check_expected(files):
    """Every module in EXPECTED must appear in exactly one emitted transaction, and nothing else.

    A round's composition is the thing most able to be wrong without anything saying so. Both
    directions are checked: a MISSING module leaves a consumer bound to an interface version
    that no longer exists, and an UNEXPECTED one means the cascade grew and nobody re-read it --
    which for this round means any of the V52 cascade's own modules, see the note on EXPECTED."""
    got = set()
    for body in files.values():
        got |= {os.path.basename(s) for s in _sources(body)}
    missing, extra = EXPECTED - got, got - EXPECTED
    if missing or extra:
        for m in sorted(missing):
            print(f"  MISSING from the round: {m}")
        for e in sorted(extra):
            print(f"  UNEXPECTED in the round: {e}")
        sys.exit("PureV53: the emitted module set does not match EXPECTED. "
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
            print("\nPureV53 is STALE. Regenerate: python3 REPL/tools/_purev53.py --write")
            return 1
        print(f"PureV53: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
