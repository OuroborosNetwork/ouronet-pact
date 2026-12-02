#!/usr/bin/env python3
"""Emit and verify the PureV51 hand-deploy round -- the IgnisDistributor cronoton.

ONE MODULE. `AA_IgnisDistributorLeg` daily-distributes the IGNIS pile sitting on
GOV|DALOS|SC_NAME (the gasless patron's own account): 70% to the CustodiansVault FVT, 30%
split five more ways following UC_StageTwoEmissionSplit's own ratios (minus custodians and
the Demiourgos Treasury transfer, Treasury's share folded evenly into the other five). The
floor (10,000) and ceiling (100,000) live in a table, not constants, seeded by a manual step
in this same round; the Autostake leg compresses to OURO (TS01-C2.ORBR|C_Compress) before
fueling Auryndex.

WHY THIS FILE EXISTS, inherited from `_purev48`/`_purev49`/`_purev50` and still earning it: a
round's composition is the thing most able to be wrong with nothing saying so. `EXPECTED` is
checked in BOTH directions. The UNEXPECTED direction is the one that matters here -- nothing
in this round touches `UC_StageTwoEmissionSplit` itself (IgnisDistributor only reads its
ratios as documented numbers, it does not call it), so `08_U_DALOS.pact` must NOT ship again,
and `05_FVT.pact` -- which only gained a documentation comment, no shape change -- must not
ship either.
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV51")
ROUND_NAME = "2026-11-v51-ignis-distributor"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived. One: the interface bump
# selects it, there is no new price key so no `also`, and nothing is placed outside the chain.
#
# THE SET IS CHECKED IN BOTH DIRECTIONS. `08_U_DALOS.pact` and `05_FVT.pact` must NOT be in
# this round -- both are byte-identical in SHAPE to the chain (FVT's own edit is a comment
# only) and name no bumped interface -- and nothing else in the repo would notice if a planner
# change pulled either back in. It would simply ship and look like diligence while changing
# nothing.
EXPECTED = {
    # ONE MODULE. `DispenserV7` is a bump of DSP's own co-located interface and IS emitted
    # alongside it, in the same transaction, which is why the bump costs nothing beyond this
    # file.
    "03_DSP+.pact",             # DispenserV6 -> V7; IgnisDistributor submodule
}


def _load(name):
    spec = importlib.util.spec_from_file_location(
        name, os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


# THE SHARED ROUND MACHINERY LIVES IN `_purev10`, not in `_deploybundle` -- the bundler plans,
# `_purev10` runs the scoped emit (back up `Deploy/`, run the planner scoped, capture, restore,
# verify the restore). Retargeted at THIS round rather than copied, as `_purev31`/`_purev44`/
# `_purev49`/`_purev50` also do.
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
    which for this round means `08_U_DALOS.pact` or `05_FVT.pact`, see the note on EXPECTED."""
    got = set()
    for body in files.values():
        got |= {os.path.basename(s) for s in _sources(body)}
    missing, extra = EXPECTED - got, got - EXPECTED
    if missing or extra:
        for m in sorted(missing):
            print(f"  MISSING from the round: {m}")
        for e in sorted(extra):
            print(f"  UNEXPECTED in the round: {e}")
        sys.exit("PureV51: the emitted module set does not match EXPECTED. "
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
            print("\nPureV51 is STALE. Regenerate: python3 REPL/tools/_purev51.py --write")
            return 1
        print(f"PureV51: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
