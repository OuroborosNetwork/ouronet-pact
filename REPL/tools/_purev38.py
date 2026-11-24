#!/usr/bin/env python3
"""Emit and verify the PureV38 hand-deploy round -- SELF-SERVICE DELEGATION AGENCIES.

AN OPERATOR CAN NOW OPEN AN AGENCY BY THEMSELVES. Until this round they could not, and the
blocker was authority, not plumbing: an agency needs its own acquisition pool (a SHARED pool
deadlocks -- `dsa-two-agencies.repl` <<2A-3>>), and `AQP|C>ISSUE-POOL` is gated on
CAP_AqpAssetOwner while `AQP|C>ADD-SCORE` is gated on CAP_PoolOwner, which resolves FROM THE
ASSET. Measured on mainnet: the governor of every class-3 DHOC pool IS the DHOC owner. So steps
1 and 3 of opening an agency could only ever be performed by the vault owner.

THE OPERATOR NOW PAYS WITH A LOCK INSTEAD OF OWNERSHIP. `XE_IssueDelegationPool` is the one
exception to asset ownership, reachable only behind P|UEV_IMC and only from the Talos open flow,
which ends on the TERMINAL `UEV_OpenGate` -- so a short stake reverts the pool along with
everything else, and an agency pool cannot exist without an agency that paid for it. The pool
records its operator as OWNER (one branch in `URC_AqpOwnerKonto`, which every pool-owner gate
already reads), and a FLOOR the operator may never withdraw below.

CLOSE / REOPEN, BECAUSE AN FVT LINK IS FOREVER. `fvt-link` is written once and never re-pointed,
so a closed agency's scores can NEVER be re-admitted. Closing therefore DISABLES the member and
zeroes the floor; reopening re-enables and re-stamps it, REUSING the pool and the triplet. That
is not an economy -- a cycling attacker would otherwise add three permanent fvt-links per cycle
to a vault whose score-entity count is exactly what the open flow's stake leg scans, making
every future open dearer for everyone. `DSA|T|OperatorAgency` caps it at one agency per
(vault, operator), ever.

VACATE STAYS LEGAL and skips the operator's own legs -- it drives XE_ApplyCollectableStakeDelta
directly and so never meets the unstake-path floor check; filtering at the leg source is what
keeps the lock from being bypassable in one call by the person it binds.

    nine interfaces bumped, to fixpoint (`_ifacecascade.py`):
      AcquisitionSchemasV5->V6   AcquisitionPoolsV4->V5   AcquisitionScoresV9->V10
      AcquisitionRewardPerShareV9->V10   AcquisitionVacateV7->V8   DsaV6->V7
      TalosStageTwo_ClientThreeV10->V11  (+ the two seed bumps they carried)

    TABLE REPAIRS REQUIRED -- new fields on EXISTING rows, which `with-default-read` does NOT
    cover (it defaults an absent ROW, not an absent FIELD). Every reader added this round uses
    `with-default-read` so it is correct BEFORE the backfill runs, but the backfill still wants
    doing: AQP|T|Pool gains delegation-fvt / delegation-operator / delegation-floor, and
    DSA|T|Agency gains closed / display-name.

    THOSE TWO REPAIRS SHIP AS TWO HAND-WRITTEN FILES IN THE ROUND FOLDER, and the split is
    load-bearing rather than tidy. `12_create-table.pact` cannot run in the REPL at all (the
    REPL builds its tables from the current schema, so the `create-table` aborts), and while the
    backfill was co-hosted in that same file it could not be EXECUTED by any assertion either --
    only read. Split, `13_backfill.pact` is loaded TWICE by `dsa-two-agencies.repl`
    <<2A-28>>..<<2A-31>> against a chain holding a live delegation pool, and that is what caught
    the defect: the sweep wrote BAR / BAR / 0.0 over every pool UNCONDITIONALLY. A second run
    after one agency existed would have erased its operator, its fvt-link and its floor --
    reverting the pool's governor to the asset owner while the staked collateral stayed locked
    and unguarded -- and zeroed `closed` on every wound-down agency. It now ASKS first
    (`(= {} (read tbl k ["field"]))`, the predicate PureV28's repair established on chain), so
    idempotence is a property of the code instead of of the operator's memory.

    python3 REPL/tools/_purev38.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV38")
ROUND_NAME = "2026-11-v38-self-service-agencies"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
EXPECTED = {
    # the interface that started the cascade -- three new fields on AQP|Schema, two on DSA|Agency,
    # and the new DSA|OperatorAgency row shape
    "00_AQP-SCHEMAS.pact",
    # every module naming those schemas, i.e. the whole AQP family, plus the two that name the
    # bumped Pools/Scores/RPS/Vacate interfaces
    "01_ANK.pact", "02_SCORE.pact", "03_AQP.pact", "04_RPS.pact", "04b_RPSC.pact",
    "05_FVT.pact", "06_VCT.pact", "07_MTX-AQP.pact", "08_DSA.pact", "08b_EVCT.pact",
    "09_AQP-INFO.pact",
    # Talos: the new CC_IssueAgency / C_CloseAgency / C_ReopenAgency wrappers
    "01_TS02-C1.pact", "04_TS02-C3.pact",
    # citizen consumers of the bumped Talos interface
    "03_DSP+.pact", "04_AQP-BOOT.pact",
    # AppReads -- modref renames only, no behaviour change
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
        sys.exit("PureV38: the emitted module set does not match EXPECTED. "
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
            print("\nPureV38 is STALE. Regenerate: python3 REPL/tools/_purev38.py --write")
            return 1
        print(f"PureV38: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
