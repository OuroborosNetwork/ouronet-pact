#!/usr/bin/env python3
"""Emit and verify the PureV46 hand-deploy round -- OURONET STOPS MOVING NATIVE STOA
WITH A MANAGED CAPABILITY.

`coin.TRANSMIT` and `coin.TRANSFER` differ in exactly one word -- `@managed` -- and both compose
the same `X_TRANSFER`, whose `DEBIT` enforces `(enforce-guard (UR_Guard sender))`. THE SENDER IS
STILL PROVEN; what is given up is the amount BOUND. That bound is what made the managed path
unusable for a caller whose amount is COMPUTED: a managed capability must be installed with a
number, and `(get-balance ...)` has no number at signing time.

IT IS NOT ONLY WRAP/UNWRAP. `XB_MoveDalosFuel` sits at the bottom of the STOA COLLECTION path,
so every STOA-priced operation needed FOUR signed `coin.TRANSFER` caps at exact split amounts.
Changing the one mover removes all of them.

ALL 17 `install-capability` FORMS ARE DELETED, AND THAT IS NOT TIDYING. Measured 2026-11-26:
installing an UNSIGNED managed capability THROWS when the signer is unscoped -- precisely the
case this round enables. `DEMIPAD.CAP_Acquire` existed only to pre-install them and is now a
no-op; its SIGNATURE is kept because `DemiourgosLaunchpadV3` declares it and four citizen
launchpads call it.

NOT CHANGED: Unity wrap/unwrap (never touches `coin`) and the DPTF legs (no managed capability
and no transmit variant at all).

THE UI MUST FLIP AT THE SAME MOMENT. There is NO signature that works on both sides: a scoped
`coin.TRANSFER` works before and fails after; an unscoped signature fails before and works
after. Measured, not assumed.

WHAT THIS ROUND MISSED, recorded here because the next reader of this file is the person who
needs it: `sparkBuy.ts` was NOT flipped, so Spark purchases were refused until 2026-11-27, and
`DEMIPAD.URC_Acquire` kept returning the retired cap descriptions. Both are PureV47.

See `OuronetInformational/modules/stoa/native-movers.md`.
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV46")
ROUND_NAME = "2026-11-v46-unmanaged-native-movers"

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
    # FIVE MODULES, declared rather than derived, and the EMPTY directions matter as much as
    # the full one. No interface bumps, so nothing is selected by cascade -- every entry here
    # is in `also`, and anything else appearing is a planner change pulling in a module that
    # has no reason to ship.
    "01_DALOS.pact",            # migration -> C_Transmit; its install removed
    "02_IGNIS.pact",            # XB_MoveDalosFuel -> coin.C_Transmit (the whole STOA path)
    "12_LIQUID.pact",           # C_WrapUrStoa -> C_UR|Transmit; orphaned install removed
    "13_OUROBOROS.pact",        # orphaned install removed
    "00_Demipad.pact",          # donation fan-out x4 -> C_Transmit; CAP_Acquire emptied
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
        sys.exit("PureV46: the emitted module set does not match EXPECTED. "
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
            print("\nPureV46 is STALE. Regenerate: python3 REPL/tools/_purev46.py --write")
            return 1
        print(f"PureV46: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
