#!/usr/bin/env python3
"""Emit and verify the PureV35 hand-deploy round -- the three DSA enumerators.

    01_deploy.pact   ouronet-ns   chain 0 -- AQP-DSA (+ DsaV5) and TS02-C3

THE DELEGATED SCREENS HAVE NOTHING TO ASK. OuronetUI's `Delegated Score Aggregators` area is
built -- four levels of navigation, the components, and `AgencyRow`/`DelegationView` written to
BE a reader's return contract -- and it renders "No reader answers this yet". That is
`NOT_YET_READABLE` in `src/lib/aqp/source.ts`, and it is telling the truth.

ONLY ENUMERATION IS MISSING, which is what kept this to one module. Every FIELD is already
readable (`UR_DSA-TMP|*`, `UR_DSA-AGN|*`, `URC_CaptureUnits`, `URC_MemberEffectiveCapture`,
`UR_FVT-SEL|OracleTs`, `UR_OracleValidity`, `UR_ExternalOracle`, `UR_FVT|OracleOn`); `openGate`
is not stored at all, it is `unit-score / 2`. But all three DSA tables are KEYED and `AQP-DSA`
declared ZERO `URH_`, so nothing outside the module could discover a vault or an agency and
every working reader was unreachable for want of an id.

    URH_DSA|AllVaultIds        ()                  bare `(keys …)`, as URH_ANK|AllAnchorIds
    URH_DSA|AgenciesOfVault    (fvt-id)            select+where, as URH_AQP|Dp*StakesBy*
    URH_DSA|AgenciesOfOperator (operator-konto)    the cross-vault "Mine to run" cut

They live in the MODULE, not the read module: `O-UI-THIRTEEN` records why a cross-module `keys`
must be quarantined in an uncalled `URH_` (needs `--allowReadsInLocal`, cannot sit in a `try`,
and `_conformance.py` tolerates it only with zero callers), while a module's own scan is freely
composable by modref.

CASCADE: `DsaV4 -> DsaV5`, FIRST-ORDER ONLY. Two files name it -- `08_DSA.pact` and
`04_TS02-C3.pact` -- and all eleven references in TS02-C3 are inside the module (it opens at
line 497), so `TalosStageTwo_ClientThreeV10` never named DsaV4 and nothing bumps transitively.
`_ifacecascade.py` (derived seed) reports 0 live interfaces drifted.

    python3 REPL/tools/_purev35.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV35")
ROUND_NAME = "2026-11-v35-dsa-enumerators"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
EXPECTED = {
    "08_DSA.pact",      # the three URH_ enumerators + DsaV4 -> DsaV5
    "04_TS02-C3.pact",  # 11 modrefs renamed to DsaV5 -- no behaviour change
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
        sys.exit("PureV35: the emitted module set does not match EXPECTED. "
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
            print("\nPureV35 is STALE. Regenerate: python3 REPL/tools/_purev35.py --write")
            return 1
        print(f"PureV35: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
