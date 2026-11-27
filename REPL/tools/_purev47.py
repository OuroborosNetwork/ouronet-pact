#!/usr/bin/env python3
"""Emit and verify the PureV47 hand-deploy round -- LATCH SCOPE, AND TWO READS THAT LIED.

THREE CORRECTIONS V46 LEFT BEHIND. None changes a signature, so there are no interface bumps and
the three modules ship as modules.

ONE -- A DELEGATION VAULT COULD BUY AN INERT LATCH. `FVT|C>LATCH-FARM-TEMPLATE` admitted on
`fvt-class = 0` alone, while `UEV_FarmMembershipOk` -- the only reader of a farm template --
returns EARLY on `dsa-family-id != BAR`, because a delegation vault has its own template
(`DSA|Template`). A delegation vault IS class 0. So the latch succeeded, charged, wrote a
template, and nothing ever read it. An inert latch is worse than a refused one: it reports
protection that is not there. Latch and clear now carry the SAME PAIR the membership gate does.

MEASURED ON MAINNET, 2026-11-27: of 14 live aggregators exactly three are class 0 --
`OuroLpFarm` and `SilverStoaLpFarm` (both BAR, both already latched) and `CustodiansVault`
(`F|OURO-...|AURYN-...|ELITEAURYN-...`, UNLATCHED). The one aggregator the old gate would have
let through was the delegation vault, and it was the only class-0 row still latchable.

AND THE TEST IS ATTRIBUTABLE BY MESSAGE, which it had to be. The grand-tour vault has ZERO
members, so the OLD code refused the latch anyway -- four checks later, at the enabled-member
count. A test asserting only that it fails would have passed against the unfixed module and
proved nothing. `Kursan/dsa-grand-tour.repl` <<GT-12b>> asserts the FAMILY message; delete the
guard and it fails with "...ONE enabled member..." instead. Verified both ways.

REACH, STATED HONESTLY: OuronetUI never offered this. `VaultsMgmt` derives `isFarm` from
`aggregatorKind(fvtClass, dsaFamilyId)`, so a delegated vault renders no Latch button and
`latchBlockedReason` refuses it regardless. The gap was reachable only by calling the Talos
entrypoint DIRECTLY, and the cost fell on the caller. Defence in depth on a public entrypoint,
not a live exposure -- it rides a round carrying two real fixes rather than justifying its own.

TWO -- `DEMIPAD.URC_Acquire` WAS LYING AND SOMETHING BELIEVED IT. It returned `coin.TRANSFER`
cap descriptions for legs V46 moved to the unmanaged `C_Transmit`, and its @doc called them
"the cap descriptions the UI must SIGN". `sparkBuy.ts` read it, parsed them, attached them
SCOPED -- and a scoped signature cannot satisfy the bare `enforce-guard` that
`C_Transmit -> X_TRANSFER -> DEBIT` reaches.

IT BIT ONLY SEPARATED KEYS, which is worse than biting everyone. `sparkBuy` also passes an
UNSCOPED `guardAccount`, and `SparkSale.tsx` sets `guardKeyPairs = payerKeyPairs` when the payer
key and the DALOS guard key coincide -- the ordinary self-custody setup. There the unscoped signer
carried the stoa account's own key and satisfied the guard INCIDENTALLY, so the buy worked. Only
an account whose payer key DIFFERS from its guard key was refused: invisible to anyone testing
with one key, which is how it reached mainnet. The read now returns `[]`; its signature is kept because deleting it
cascades through `DemiourgosLaunchpadV3` and four citizen launchpad interfaces.

THREE -- the last `install-capability` tombstone (`C_UnwrapUrStoa`) and `UC_SlippageFactor`'s
@doc, which still described padding caps that no longer exist.

WHAT THIS ROUND DELIBERATELY DOES NOT BUY. `UC_SlippageFactor` does NOT gain the non-negative
guard `[5.3]_Launchpad.repl` reports as a finding: a `UC_` takes no `enforce`, so the guard means
`UCv_`, which bumps `DemiourgosLaunchpadV3` and churns five modules. With the per-leg caps gone a
negative slippage shrinks `max-cost` and the buy merely FAILS rather than under-authorising -- a
UX trap, and the UI already clamps to [0, 50]. Recorded, not bought.
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV47")
ROUND_NAME = "2026-11-v47-latch-scope-and-stale-reads"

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
    # THREE MODULES, declared rather than derived, and the EMPTY directions matter as much as
    # the full one. No interface bumps, so nothing is selected by cascade -- every entry here
    # is in `also`, and anything else appearing is a planner change pulling in a module that
    # has no reason to ship.
    "12_LIQUID.pact",           # last install-capability tombstone (C_UnwrapUrStoa)
    "00_Demipad.pact",          # URC_Acquire -> []; UC_SlippageFactor @doc
    "05_FVT.pact",              # latch/clear gain the dsa-family-id = BAR guard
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
        sys.exit("PureV47: the emitted module set does not match EXPECTED. "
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
            print("\nPureV47 is STALE. Regenerate: python3 REPL/tools/_purev47.py --write")
            return 1
        print(f"PureV47: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
