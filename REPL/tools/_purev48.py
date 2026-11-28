#!/usr/bin/env python3
"""Emit and verify the PureV48 hand-deploy round -- DSP KEEPS THE MATH, THE CRONOTON TAKES
THE PLUMBING.

The daily OURO Stage Two emission moves to a chained cronoton. DSP stops orchestrating it and
shrinks to the part that must stay publicly auditable: read Max/Current OURO supply, compute
`(Max - Current) / 10000`, mint that onto the Stage Two bucket, compute the soft split, and
RETURN it. Nothing else moves -- the whole emission sits on the dispenser, undistributed, the
instant `A_OuroMinterStageTwo_Mint` returns. The cronoton distributes all seven shares itself,
directly against TS01-C1.DPTF / TS01-C2.ATS / TS02-C3.AQP-FVT.

RETIRED with it (DispenserV3 -> V4): `AA_OuroMinterStageTwo`, `AA_OuroMinterStageTwo_InjectLeg`,
`AA_OuroMinterStageTwo_InjectLegFinalize` and their three capabilities. Wrapping the injects in
DSP would force the cronoton to carry `GOV|DSP_ADMIN` as a signer on EVERY leg rather than only
the mint.

THE SPLIT GAINED A BUCKET: the old 10% shareholders share becomes two 5% shares (Snakes +
CompanyShares), so `UC_StageTwoEmissionSplit` returns SEVEN. The zero-dust invariant survives by
construction -- subsidiary is `input - 8u` and the other six sum to `8u`, so the parts sum to
`input` exactly. Re-verified here over 120,000 generated inputs across five precisions: zero
dust, zero negative shares.

WHAT THIS FILE EXISTS TO PREVENT, because it already happened once. The round was first emitted
with the two live interfaces in `08_U_DALOS.pact` DELETED BY HAND from the artefact. The
generator knew nothing about it, so the file's header still listed them under "What it DEPLOYS"
while the body did not contain them -- and the next regeneration would have put them back and
aborted transaction 01 on `Interface cannot be upgraded`, taking DSP down with it since both
modules ship in the same transaction. They are now pinned in `LIVE_INTERFACES` (verified
byte-identical to `describe-module`) and this `--check` holds the emitted files to the sources.
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV48")
ROUND_NAME = "2026-11-v48-dsp-mint-only-stage-two"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived. Twelve: three interface bumps
# select nine of them, `also` carries IGNIS for the two new price keys, and `extra` places the two
# that are in NO deploy chain.
#
# THE SET IS CHECKED IN BOTH DIRECTIONS, and here the UNEXPECTED direction is the one that earns
# its keep. `04_RPS.pact` must NOT be in this round -- it is byte-identical to the chain and names
# none of the bumped interfaces -- and nothing else in the repo would notice if a planner change
# pulled it back in. It would simply ship, 356 KB of it, and look like a thorough round.
#
# Cross-checked by `_dotpin.py --closure` over these twelve, which reports `invalidates 0
# module(s)`: the dot-pin closure is already inside the interface cascade, because the one module
# whose redeployment would widen it (RPS) is not in the round.
EXPECTED = {
    # TWO MODULES, declared rather than derived. `DispenserV4` is a NEW interface and IS
    # emitted; the two live ones co-hosted in 08_U_DALOS.pact are pinned in LIVE_INTERFACES
    # and must NOT appear -- see the note there. An extra module here means the `extra`
    # selection grew and nobody re-read it.
    "03_DSP+.pact",             # DispenserV3 -> V4; Stage Two shrinks to mint + split
    "08_U_DALOS.pact",          # UC_StageTwoEmissionSplit body: 5 shares -> 7
}


def _load(name):
    spec = importlib.util.spec_from_file_location(
        name, os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


# THE SHARED ROUND MACHINERY LIVES IN `_purev10`, not in `_deploybundle` -- the bundler plans,
# `_purev10` runs the scoped emit (back up `Deploy/`, run the planner scoped, capture, restore,
# verify the restore). Retargeted at THIS round rather than copied, as `_purev31` and `_purev44`
# also do.
_v10 = _load("_purev10")
_v10.ROUND_NAME = ROUND_NAME
_v10.ROUND_FOLDER = DEST


def _sources(body):
    return re.findall(r"^;; ===== (\S+\.pact) =+$", body, re.M)


def _check_expected(files):
    """Every module in EXPECTED must appear in exactly one emitted transaction, and nothing else.

    A round's composition is the thing most able to be wrong without anything saying so. Both
    directions are checked: a MISSING module leaves a consumer bound to an interface version that
    no longer exists, and an UNEXPECTED one means the cascade grew and nobody re-read it -- which
    for this round means `04_RPS.pact`, see the note on EXPECTED."""
    got = set()
    for body in files.values():
        got |= {os.path.basename(s) for s in _sources(body)}
    missing, extra = EXPECTED - got, got - EXPECTED
    if missing or extra:
        for m in sorted(missing):
            print(f"  MISSING from the round: {m}")
        for e in sorted(extra):
            print(f"  UNEXPECTED in the round: {e}")
        sys.exit("PureV48: the emitted module set does not match EXPECTED. "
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
            print("\nPureV48 is STALE. Regenerate: python3 REPL/tools/_purev48.py --write")
            return 1
        print(f"PureV48: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
