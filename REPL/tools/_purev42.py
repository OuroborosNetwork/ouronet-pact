#!/usr/bin/env python3
"""Emit and verify the PureV42 hand-deploy round -- THE OTHER THREE READERS.

PureV41 fixed ONE of FOUR readers of the same stale mirror, and the injection went on escrowing.

MEASURED ON MAINNET the day after V41 shipped: numerator 19, DENOMINATOR 0, 22 OURO in escrow.
`XI_DistributeInjectAmount` branches on `denominator > 0`, and `URC_FarmInjectDenominatorFresh`
-- which has FRESH in its name -- was still reading the stored mirror for a delegation member.

V41's own write-up said "two readers of one quantity; V37 fixed the one that is DISPLAYED, not
the one that PAYS", and then fixed one of the three that remained:

    URC_MemberEffectiveCapture       the numerator          -- fixed by V41
    URC_FarmInjectDenominatorFresh   flush or escrow        -- stale, silent, fatal
    ideal-i in the split             the royalty shortfall  -- stale, and WORSE
    URC_15|EffectiveCapture          what the screen says   -- a HAND COPY of the rule

THE IDEAL IS THE DANGEROUS ONE: royalty-i = amount * (ideal-i - w-i) / S. A stale ideal of 0
against a live weight of 19 makes that NEGATIVE -- no abort, no escrow, just a wrong number in
the royalty pot. The escrow bug at least stopped the money.

ONE FUNCTION PER QUESTION. `URC_MemberEffectiveCaptureUnits` answers "ideal" the way
`URC_MemberEffectiveCapture` answers "weight". The denominator and the split both ask it, and
`O-UI-FIFTEEN` stops re-implementing and asks too.

THE TEST TOOK THREE ATTEMPTS TO MEAN ANYTHING, which is this round's real lesson. Version one
asserted the denominator was non-zero and stayed GREEN under the V41 mutation -- an earlier block
in the same file runs the permissionless recompute, so the mirror was never 0 there. That is the
ORIGINAL blind spot ("every test opens an agency and then writes an oracle") one level over.
Version two zeroed ONE member's mirror and stayed green too: the denominator SUMS members and
this vault has two, while mainnet has one. Version three zeroes every member and asserts the
denominator EQUALS the derived sum rather than merely being positive.

    one interface bumped: AcquisitionRewardPerShareV12 -> V13. No further cascade.

    NO SCHEMA CHANGE, NO TABLE REPAIR, NO BACKFILL -- V41's mirror is already in place and
    correct. This round only stops three readers consulting the wrong column.

    python3 REPL/tools/_purev42.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV42")
ROUND_NAME = "2026-11-v42-the-other-three-readers"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
EXPECTED = {
    # RPS carries the fix: one new derived reader, and two call sites repointed at it.
    "04_RPS.pact",
    # The only other modules that NAME AcquisitionRewardPerShareV13 -- verified by grep rather
    # than carried over from V41's list, which is how the AQP-INFO anchor broke: TS02-C3 does not
    # name this interface, so it is not in the round and cannot anchor anything.
    "05_FVT.pact", "08b_EVCT.pact",
    # 15_O-UI-FIFTEEN stops re-implementing the rule and calls RPS; 14 is a modref rename.
    "14_O-UI-FOURTEEN.pact", "15_O-UI-FIFTEEN.pact",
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
        sys.exit("PureV42: the emitted module set does not match EXPECTED. "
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
            print("\nPureV42 is STALE. Regenerate: python3 REPL/tools/_purev38.py --write")
            return 1
        print(f"PureV42: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
