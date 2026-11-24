#!/usr/bin/env python3
"""Emit and verify the PureV40 hand-deploy round -- CHOOSE HOW MUCH OF AN SFT NONCE TO STAKE.

OWNER RULING, 2026-11-24: "its high time for the update to the pact code, that alows staking a
specific amount of your existing SFTs (of a given nonce), just like the unstake, instead of
staking them all."

THE ASYMMETRY WAS ONE LINE IN ONE WRAPPER, which is why this round is three modules and not ten.
`CC_CollectableStakeFlow` has taken `nonce-amounts` in BOTH directions since it was written;
`FVT|C>COLLECTABLE-STAKE-FLOW` makes no whole-balance assumption; the @event capability already
carried the amounts; unstake has always been caller-supplied. The entire rule was

    (nonce-amounts (UR_AccountNoncesSupplies executor collectable-id true nonces))

run in the Talos wrapper on the caller's behalf.

THREE SITES RAN IT, AND THE TWO NOBODY ASKED ABOUT MATTER MORE. Besides the DPSF stake wrapper,
both agency-open legs derived it -- `CC_OpenAgency` and `CC_ReopenAgency`, hence `CC_IssueAgency`
which calls the first. An operator clearing a 10,000-quintessence gate therefore staked EVERY
fragment of whichever nonces reached it. The delegation floor is the GATE rather than the stake,
so the excess was always withdrawable -- but only in a second transaction, after the whole
holding had already moved.

NOTHING NEW GUARDS THE AMOUNT, deliberately: `DPDC-T::C_Transfer` -> `XI_DebitSFT` refuses an
amount the holder does not have, naming the account and the nonce. A balance check in the Talos
wrapper would be a reader that can disagree with the ledger it is checking.

WHAT IS DELIBERATELY ABSENT, both checked rather than assumed:
  DPNF -- `03_DPDC-C.pact` records `son=FALSE with amount != 1` as UNREACHABLE. A non-fungible
  nonce carries 1, so there is no amount to choose.
  DPOF -- NOT the same defect, and "fixing" it would have broken an asset model. Stake AND
  unstake both poll `UR_NoncesSupplies`, a reader that takes no account at all, because
  `XI_TransferWholeNonces` is how DPOF moves: "Move whole <nonces> from <sender> to <receiver>".
  A DPOF nonce is the indivisible unit of ownership. DPSF's transfer takes amounts, which is what
  makes it divisible and makes this round possible.

PROVEN BY `dsa-two-agencies` <<2A-41>>..<<2A-44>>. The second assertion could not have been
written before this round: staking the whole balance leaves nothing to stake twice, so the
accumulate path had never been executed by anything.

    one interface bumped: TalosStageTwo_ClientThreeV12 -> V13 (cascade walks to a fixed point in
    zero further bumps -- nothing else names it at interface level).

    NO SCHEMA CHANGE, NO TABLE REPAIR, NO BACKFILL. Signatures only.

    python3 REPL/tools/_purev40.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV40")
ROUND_NAME = "2026-11-v40-choose-your-stake"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
EXPECTED = {
    # The ONLY module whose source changed: three Talos wrappers gained a `nonce-amounts` /
    # `stake-amounts` parameter, and the interface they are declared in bumped with them.
    "04_TS02-C3.pact",
    # Citizen consumers of the bumped Talos interface. AQP-BOOT also changed BODY -- its Step 14
    # now passes the whole balance explicitly, which is what that bootstrap always did.
    "03_DSP+.pact", "04_AQP-BOOT.pact",
    # AppReads + AQP-INFO -- modref renames only, no behaviour change. AQP-INFO must load BEHIND
    # TS02-C3 (it calls into it) and is unreachable by the planner, so it rides as an anchored
    # extra exactly as in V38/V39.
    "09_AQP-INFO.pact",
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
        sys.exit("PureV40: the emitted module set does not match EXPECTED. "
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
            print("\nPureV40 is STALE. Regenerate: python3 REPL/tools/_purev38.py --write")
            return 1
        print(f"PureV40: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
