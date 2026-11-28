#!/usr/bin/env python3
"""Emit and verify the PureV49 hand-deploy round -- THE LEGS GET NUMBERS YOU CAN READ.

Three corrections to what V48 shipped, none of them economic. The money each leg delivers is
byte-for-byte what V48 computes; what changes is whether an operator can READ what happened,
and whether a normal state kills a run.

1] LEGS RENUMBERED 1..7 IN SETTLEMENT ORDER. They were 0..6 in ROW order with the treasury
transfer at position 1 while being settled sixth, so a healthy run printed `leg 0, 2, 3, 4, 5,
1, 6`. Row order is settlement order now, and `UCv_EmissionLegIndex` is the single place a leg
NUMBER becomes a list INDEX -- it also bounds-checks, which `(at leg ...)` never did.

2] THE NO-OP SAYS WHICH NO-OP IT IS. `A_OuroMinterStageTwoStepZero` reports "has not started"
versus "already minted, N leg(s) still owed" instead of returning `[]` on three firings in
four. The math core `A_OuroMinterStageTwo_Mint` is UNCHANGED and still returns its eight
numbers -- that list is the transparent arithmetic and the REPL asserts on it.

3] AN EMPTY STOICISM DRAIN SOURCE IS A NO-OP. `coin.C_Transmit` refuses zero, so every firing
between daily fills aborted the run. It returns 0.0 now and still EVICTS, because eviction pays
rewards already accrued. A MISSING source still fails loudly -- the guard is on the balance,
not on the account.

WHY THIS FILE EXISTS, inherited from `_purev48` and still earning it: a round's composition is
the thing most able to be wrong with nothing saying so. `EXPECTED` is checked in BOTH
directions. The UNEXPECTED direction is the one that matters here -- `08_U_DALOS.pact` shipped
in V48 and must NOT ship again: nothing in this round touches `UC_StageTwoEmissionSplit`, the
leg list was reordered in DSP's own `UDC_EmissionLegs`, and a redeploy of it would be a 
transaction that looks thorough and changes nothing.
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV49")
ROUND_NAME = "2026-11-v49-leg-numbering-and-noop-sentences"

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
    # ONE MODULE. `DispenserV5` is a NEW interface and IS emitted alongside it, in the same
    # transaction, which is why the bump costs nothing beyond this file.
    #
    # `08_U_DALOS.pact` IS DELIBERATELY ABSENT and is the reason this check is worth running:
    # it was in V48 for a real body change, V49 touches none of it, and a planner that pulled
    # it back in would ship a transaction that reads like diligence and alters nothing.
    "03_DSP+.pact",             # DispenserV4 -> V5; legs 1..7, no-op sentences, Stoicism guard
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
        sys.exit("PureV49: the emitted module set does not match EXPECTED. "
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
            print("\nPureV49 is STALE. Regenerate: python3 REPL/tools/_purev49.py --write")
            return 1
        print(f"PureV49: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
