#!/usr/bin/env python3
"""Emit and verify the PureV45 hand-deploy round -- TWO EXITS FROM THE PENDING QUEUE.

The farm OWNER declines a standing registration (`AQP-FVT|C_RejectScoreEntity`); the REGISTRANT
withdraws their own (`AQP-FVT|C_WithdrawScoreEntity`). Two `URCi_` cost readers, two `INFO_`
previews, two Talos wrappers, two IGNIS price keys at 7.0 each.

WHAT V44 GOT WRONG, because that is the round and not a footnote to it. V44 built the
pending-registration queue -- `FVT|T|PendingMember`, `XE_DropPending`, `URC_FvtPendingExists` --
and wired the drop to exactly ONE caller: the inside of ADMIT. So the only exit from the queue
was ACCEPTANCE. A registration the farm owner did not want sat in the table forever with no form
that could remove it, the registrant could not take it back, and could not even replace it,
because `URC_FvtPendingExists` stays true. A one-way door called a queue.

AND NOTHING FAILED, which is why it shipped. The row is inert -- it grants no membership and
earns nothing -- so no balance is wrong and no assertion goes red. What is wrong is that a
STRANGER can write a permanent row into another account's farm and neither party can clear it.
That is a griefing surface, not a bug, and the only test that could have caught it is one that
asks "what removes this?" rather than "does this work?".

TWO CAPABILITIES, NOT ONE, and the asymmetry is the design. `FVT|C>REJECT-SCORE-ENTITY`
authorises the FARM OWNER. `FVT|C>WITHDRAW-SCORE-ENTITY` authorises the STORED REGISTRANT read
off the pending row -- NOT the score's current owner, because the two can differ: a score can
change hands between registering and withdrawing and the row records who OFFERED it. Keying on
present ownership would let a new owner cancel an offer they never made, and would strand the row
in the one case where withdrawing matters most.

NEITHER RE-RUNS THE MEMBERSHIP GATE, deliberately. Admission WRITES a member so it re-runs the
template rule, the counter coherence check and the ownership test; a rejection only CLEARS a row
that grants nothing. A registration that has STOPPED qualifying -- the farm latched to another
shape, the score was re-rated -- is precisely the one an owner most wants gone, so gating the
rejection on it would strand it forever. That would be the V44 defect, repeated through a guard.

NO NEW TABLES, SO NO `99_` HAND TRANSACTION. Both clients write through V44's `XE_DropPending`
into `FVT|T|PendingMember`, which is on chain as of V44. `_livetables.py --check` stays clean on
its own. Said out loud because V44 is the nearest template and it carries TWO hand transactions:
copying them forward would re-create live tables and abort the transaction that carried them.

04_RPS.pact DOES NOT SHIP, and that is the load-bearing absence. Every piece of state these two
clients touch is RPS's -- the table, the `XE_DropPending` writer, `UR_FVT-PND|Registrant`,
`URC_FvtPendingExists` -- and all four were already on `AcquisitionRewardPerShareV14` at V44. So
RPS is byte-identical to the chain and names none of the three bumped interfaces. EXPECTED below
is what makes that absence checkable: at 356 KB, RPS is one busy round from forcing the module
split no cap change can substitute for, and shipping it for nothing is not free.

THREE INTERFACES, CASCADE CLOSED IN ONE PASS -- verified, not assumed, because V44 needed two.
`AcquisitionRewardCostsV3` -> V4, `AcquisitionFarmsVaultsTreasuriesV9` -> V10,
`TalosStageTwo_ClientThreeV14` -> V15. No interface anywhere NAMES any of the three, as
`module{...}` or as `object{....Schema}`, so there is no second order. V44's first pass bumped
five and `--check` refused: `AcquisitionVacateV10` and `AcquisitionScoresV12` named
`AcquisitionSchemasV9`, so their own bytes changed. Here the three are named only by MODULES.

AQP-INFO IS ANCHORED BEHIND TS02-C3, which is the trap V44 hit and recorded. It dot-calls
TS02-C3, and by file path `03_AQP/09_` sorts BEFORE `3_Talos/04_` -- so a path-ordered round
would have AQP-INFO pin a TS02-C3 the same round then replaces, and the deploy would report
success. `_dotpin.py --cover 2026-11-v45-pending-exits` reads the round back out of `ROUNDS` and
checks membership AND order; run that, not the planned order.

    python3 REPL/tools/_purev45.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV45")
ROUND_NAME = "2026-11-v45-pending-exits"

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
    "02_IGNIS.pact",            # the two new client price keys -- UC_IgnisComponents fails fast
    # ADDED after the round was first scoped: <<FT-33>> found `WI_PendingMember` using `insert`
    # against a table whose clear only BLANKS (Pact cannot delete a row), so re-registering a
    # rejected score died on "Value already found while in Insert mode". Fixed to `write` as
    # `WU_PendingMember`. The RPS interface declares no `W*_` writers, so V14 does NOT bump --
    # RPS ships as a module only, and its 8 dot-pin dependants were already in this round.
    "04_RPS.pact",              # WU_PendingMember: insert -> write
    "04b_RPSC.pact",            # 2 URCi_ cost readers           (AcquisitionRewardCostsV4)
    "05_FVT.pact",              # 2 capabilities, 2 clients      (…FarmsVaultsTreasuriesV10)
    "06_VCT.pact", "07_MTX-AQP.pact", "08_DSA.pact", "08b_EVCT.pact",
    "09_AQP-INFO.pact",         # 2 INFO_ previews -- anchored AFTER TS02-C3, it dot-calls it
    "04_TS02-C3.pact",          # 2 Talos wrappers               (TalosStageTwo_ClientThreeV15)
    "04_AQP-BOOT.pact", "03_DSP+.pact",
    "15_O-UI-FIFTEEN.pact",     # cascade; in no deploy chain -> `extra`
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
        sys.exit("PureV45: the emitted module set does not match EXPECTED. "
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
            print("\nPureV45 is STALE. Regenerate: python3 REPL/tools/_purev45.py --write")
            return 1
        print(f"PureV45: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
