#!/usr/bin/env python3
"""Emit and verify the PureV41 hand-deploy round -- CAPTURE IS DERIVED, NOT REMEMBERED.

OWNER, 2026-11-25: "How the hell is Ancients Weight 0, when i have 19 nodes worth of
quintesence?" It was a bug, not a chore.

WHAT WAS WRONG. Inject divides by a delegation member's capture WEIGHT, stored on
`FVT|ScoreEntityLink`. `XE_SetMemberCapture` has exactly ONE caller (`XI_ApplyCapture`), which
has exactly TWO (`C_OracleWrite`, `C_RecomputeCapture`). Neither is a stake -- while
`URC_CaptureUnits`'s own @doc claimed capture was "refreshed on a stake, an unstake or an oracle
write". A documented behaviour with no implementation.

MEASURED ON MAINNET: `AncientHoldings` held 384,562 quintessence = 19 LIVE units, stored
capture-weight 0, and a 10 OURO injection divided by zero weight and landed ENTIRELY in the
lane's escrow -- available 0, current-rps 0, zombie 10, claimable 0. Nothing failed and nobody
earned.

WHY IT HID. Only one configuration exposes it: a vault with the oracle OFF and no reporter.
Every DSA test opens an agency and then WRITES AN ORACLE, so the stored column was never 0 when
capture was read. PureV37 fixed the OFF branch of `URC_CaptureUnits` -- the reader DSA exposes
to clients -- and left `URC_MemberEffectiveCapture`, the numerator inject divides by, reading the
mirror. Two readers of one quantity; the round fixed the one that is DISPLAYED, not the one that
PAYS.

THE FIX IS NOT MORE WRITERS. Wiring the stake path would make the @doc true and leave the shape
intact: a mirror of a MOVING quantity, correct until the next path nobody wires. With the oracle
OFF the numerator is now DERIVED on every read -- floor(Q / unit-score) -- so a stake earns from
the moment it lands and there is nothing to refresh, forget or repair.

MIRROR THE CONSTANT, DERIVE THE VARIABLE. RPS already reads AQP-SCORE in 68 places and can sum Q
itself. The one thing it could not reach is `unit-score`, four modules forward in DSA|Template,
so that is mirrored into `FVT|RewardAggregate` -- safe for the exact reason the old mirror was
not: it is `[.]` FIXED AT DEFINE and cannot drift.

THE ORACLE PATH IS UNTOUCHED. With the oracle ON the numerator is capped by the attested `nodes`
and scaled by the attested `uptime`, both in DSA|Agency, reaching RPS only through an oracle
write -- a path that refreshes itself by definition, with an expiry that already zeroes a member
whose reporter has gone quiet.

    interfaces bumped to a fixed point: AcquisitionSchemasV7->V8,
    AcquisitionRewardPerShareV11->V12, AcquisitionScoresV11->V12, AcquisitionVacateV9->V10.

    ONE TABLE REPAIR. `FVT|T|RewardAggregate` gains `dsa-unit-score`, and the reader is
    `contains`-guarded so every read is correct before the backfill runs. It still wants doing:
    unrepaired, the one live delegation vault mirrors 0 and `URC_MemberEffectiveCapture` divides
    by nothing -- which is the very state this round exists to end.

    python3 REPL/tools/_purev41.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV41")
ROUND_NAME = "2026-11-v41-capture-is-derived"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
EXPECTED = {
    # The schema interface that started the cascade -- one new field on FVT|RewardAggregate.
    "00_AQP-SCHEMAS.pact",
    # Every module naming those schemas: the whole AQP family. 04_RPS carries the actual fix.
    "01_ANK.pact", "02_SCORE.pact", "03_AQP.pact", "04_RPS.pact", "04b_RPSC.pact",
    "05_FVT.pact", "06_VCT.pact", "07_MTX-AQP.pact", "08_DSA.pact", "08b_EVCT.pact",
    "09_AQP-INFO.pact",
    # Talos + citizen consumers of the bumped interfaces.
    #
    # `01_TS02-C1.pact` AND `03_DSP+.pact` ARE DELIBERATELY ABSENT, and both were in PureV39's
    # set. Grepping all seven interface names: TS02-C1 names only `AcquisitionPoolsV5` and DSP+
    # only `TalosStageTwo_ClientThreeV13` -- neither of which this round bumps. Copying a
    # previous round's module list is exactly the mistake this EXPECTED set exists to catch, and
    # it caught it.
    "04_TS02-C3.pact", "04_AQP-BOOT.pact",
    # AppReads -- modref renames only.
    "13_O-UI-THIRTEEN.pact", "14_O-UI-FOURTEEN.pact", "15_O-UI-FIFTEEN.pact",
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
        sys.exit("PureV41: the emitted module set does not match EXPECTED. "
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
            print("\nPureV41 is STALE. Regenerate: python3 REPL/tools/_purev38.py --write")
            return 1
        print(f"PureV41: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
