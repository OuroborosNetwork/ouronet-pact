#!/usr/bin/env python3
"""Emit and verify the PureV30 hand-deploy round -- de-event the five X-band capabilities.

WHAT THIS ROUND IS. The smallest kind of round there is: five `@event` lines removed from five
`XI_`/`XE_`/`XB_` capabilities, three module bodies changed, NO interface and NO schema touched.
There is no cascade, no repair transaction, and no pinning work beyond the interfaces co-hosted
in the three files (which are live and already pinned from V28/V29).

WHY IT IS WORTH A ROUND OF ITS OWN. Owner ruling 2026-10-06: only the MAIN capability of a
`C_`/`A_` entrypoint may be evented. An inner capability cannot be acquired except through its
outer one, so its event adds no information -- while making one operation look like two to every
indexer reading the chain. Found by the owner on an explorer: one eviction emitted EIGHT identical
`FVT|XE>EVICT-REWARD` events. A scan found five violations, NONE of them among the eight the
ruling's own hand sweep fixed six weeks earlier. See the round's `why` in `_deploybundle.py`.

THE DANCE, AND WHY IT IS AUTOMATED. `_deploybundle.py --write` ALWAYS writes `Deploy/1_Pure/` +
`MANIFEST.md` regardless of `--round`, so a scoped write OVERWRITES the full chain's generated
artefacts that `_gate.py`'s fatal `_deploybundle.py --check` expects. Back up, clear, run scoped,
copy out, restore, VERIFY `--check` is clean again. Imported from `_purev10.py` rather than
re-implemented, because a second copy of the dance is a second thing that can forget to restore.

    python3 REPL/tools/_purev30.py --plan    # what the scoped planner bins, no writes
    python3 REPL/tools/_purev30.py --write   # emit Deploy/PureV30/
    python3 REPL/tools/_purev30.py --check   # does Deploy/PureV30/ match the sources?
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV30")
ROUND_NAME = "2026-11-v30-evented-x-band"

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
            print("PureV30 round is STALE against the sources:")
            for x in bad:
                print("   " + x)
            print("\nRegenerate with:  python3 REPL/tools/_purev30.py --write")
            return 1
        print(f"PureV30: clean -- {len(files)} transaction(s), {total:,} bytes, "
              f"matches the sources")
        return 0

    sys.exit(__doc__)


if __name__ == "__main__":
    sys.exit(main())
