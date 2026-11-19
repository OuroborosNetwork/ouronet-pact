#!/usr/bin/env python3
"""Emit and verify the PureV28 hand-deploy round -- the Blessed `B|` special true-fungible.

WHAT THIS ROUND IS. A fourth special variant beside Frozen, Reserved and Sleeping: a freely
transferable wrapper carrying a FLAT 25% fee that is INNATE (written at issuance, refused by
`UEV_FeeIsMutable` at all four fee doors) and a transfer role that can NEVER be granted
(`UEV_TransferRoleIsMutable`), because a tax on a token nobody may move collects from nobody.
Refused by SWP and ATS, ADMITTED by AQP. See the round's `why` in `_deploybundle.py`.

WHY IT RUNS THE PLANNER SCOPED rather than lifting transactions out of `Deploy/1_Pure/`:
`blessing-link` is a new FIELD on `DPTF|PropertiesSchema` and the owner's instruction was to
build the variant as if it had always existed, so the cascade closed at 38 interfaces. That is
73 of the deploy chain's 81 modules -- but it is NOT all 81, and the 8 it leaves out are not a
rounding error: the 13 Stage-1 utilities bar `U|VST`, `01_DALOS`, `04_BRD`, `14_SWPT`, four
DPDC sub-modules, `00_AQP-SCHEMAS` and `02_KBunnies` name no bumped interface and are
byte-identical to the last shipped checkpoint (verified both ways -- `round_modules()` misses
them and `git diff` against the checkpoint is empty for all 21). Shipping them would redeploy
unchanged code, and `00_AQP-SCHEMAS.pact` in particular would try to re-send the already-live
`AcquisitionSchemasV5` and ABORT its whole transaction.

THE DANCE, AND WHY IT IS AUTOMATED. `_deploybundle.py --write` ALWAYS writes to
`Deploy/1_Pure/` + `MANIFEST.md` regardless of `--round`, so a scoped write OVERWRITES the full
chain's generated artefacts that `_gate.py`'s fatal `_deploybundle.py --check` expects. So:
back up `Deploy/`, clear the slate, run scoped, copy the output out, restore the backup, and
VERIFY `--check` is clean again before claiming success. Skipping the restore leaves the gate
permanently red. The dance is imported from `_purev10.py` rather than re-implemented, because a
second copy of it is a second thing that can forget to restore.

    python3 REPL/tools/_purev28.py --plan    # what the scoped planner bins, no writes
    python3 REPL/tools/_purev28.py --write   # emit Deploy/PureV28/
    python3 REPL/tools/_purev28.py --check   # does Deploy/PureV28/ match the sources?
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV28")
ROUND_NAME = "2026-11-v28-blessed"

_spec = importlib.util.spec_from_file_location(
    "_purev10", os.path.join(os.path.dirname(os.path.abspath(__file__)), "_purev10.py"))
_v10 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_v10)
_v10.ROUND_NAME = ROUND_NAME            # retarget the shared dance at THIS round
_v10.ROUND_FOLDER = DEST                # and scope the manifest's manual section to this folder


def scoped():
    """The scoped round's emitted transactions, renumbered 01..NN for this folder.

    THE MANIFEST IS RETURNED TOO, and `_purev25.py` threw it away. `Deploy/PureV27/` carries a
    `MANIFEST-round.md` that was copied out by hand afterwards, which means the one document
    stating the round's gas, order and manual steps had no generator and no check -- the exact
    shape of artefact this repo keeps finding stale. Emitting it from the same scoped run that
    produced the transactions costs nothing and cannot disagree with them.
    """
    files, manifest = _v10._run_scoped_round()
    return ({f"{i:02d}_deploy.pact": body
             for i, body in enumerate(files.values(), start=1)}, manifest)


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "--plan"
    files, manifest = scoped()
    total = sum(len(b.encode("utf8")) for b in files.values())

    if mode == "--plan":
        for n, b in files.items():
            mods = re.findall(r'^\(module\s+(\S+)', b, re.M)
            ifaces = re.findall(r'^\(interface\s+(\S+)', b, re.M)
            print(f"  {n}  {len(b.encode('utf8')):>8,} B   "
                  f"interfaces={ifaces or '-'}  modules={mods}")
        print(f"  TOTAL {total:,} B across {len(files)} transaction(s)")
        return 0

    if mode == "--write":
        os.makedirs(DEST, exist_ok=True)
        for n, b in files.items():
            io.open(os.path.join(DEST, n), "w", encoding="utf8").write(b)
        io.open(os.path.join(DEST, "MANIFEST-round.md"), "w", encoding="utf8").write(manifest)
        print(f"wrote {DEST} -- {len(files)} transaction(s), {total:,} bytes, "
              f"+ MANIFEST-round.md")
        return 0

    if mode == "--check":
        bad = []
        for n, b in files.items():
            p = os.path.join(DEST, n)
            if not os.path.isfile(p):
                bad.append(f"MISSING  {n}")
            elif io.open(p, encoding="utf8").read() != b:
                bad.append(f"STALE    {n}")
        extra = [f for f in os.listdir(DEST)
                 if re.match(r"^\d+_deploy\.pact$", f) and f not in files]
        bad += [f"ORPHAN   {f}" for f in extra]
        mp = os.path.join(DEST, "MANIFEST-round.md")
        if not os.path.isfile(mp):
            bad.append("MISSING  MANIFEST-round.md")
        elif io.open(mp, encoding="utf8").read() != manifest:
            bad.append("STALE    MANIFEST-round.md")
        if bad:
            print("PureV28 round is STALE against the sources:")
            for x in bad:
                print("   " + x)
            print("\nRegenerate with:  python3 REPL/tools/_purev28.py --write")
            return 1
        print(f"PureV28: clean -- {len(files)} transaction(s), {total:,} bytes, "
              f"matches the sources")
        return 0

    sys.exit(__doc__)


if __name__ == "__main__":
    sys.exit(main())
