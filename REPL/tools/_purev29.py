#!/usr/bin/env python3
"""Emit and verify the PureV29 hand-deploy round -- `C_RepurposeBlessed` + the canon reordering.

WHAT THIS ROUND IS. V28 shipped the Blessed `B|` variant without the one thing every other
special variant has: a REPURPOSE. That is not a convenience, it is the only account-recovery
mechanism a special token has -- an ordinary DPTF can be frozen, wiped and re-minted by its
owner, a special one cannot, because wiping it would destroy supply its native parent still
backs. Owner, 2026-11-18: *"if you lose an account, there is no way to recuperate ... Special
tokens need repurpose."* This round adds `C_RepurposeBlessed` at all four layers (defcap, core
entrypoint, Talos wrapper, INFO_ preview) and widens the one guard that refused tag 3.

AND THE REORDERING, same instruction: Blessed's members now sit where Blessed belongs -- the
LAST true-fungible special, after Reserved and immediately before `C_Vest` -- and three
PRE-EXISTING canon violations in `11_VST.pact` are corrected, one of which a tool introduced
(`_ifacebump.py` appends stubs at the END of an interface, so `XE_Unsleep` was declared after
the whole `[C]` block: class 6 after class 7). See the round's `why` in `_deploybundle.py`.

WHY IT IS SMALL -- 11 modules, 3 interfaces -- where V28 was 60 and 39. V28 changed a SCHEMA
FIELD on `DPTF|PropertiesSchema`, which seeded `DemiourgosPactTrueFungibleV3 -> V4` and dragged
the tree. This changes three interfaces whose consumers are few, and the transitive walk reaches
a fixpoint immediately -- confirmed twice, by `_ifacecascade.py --list` and by an independent
grep, because V28's lesson is that one tool's word is not enough on a cascade.

NO REPAIR TRANSACTION, and that is a statement about the code rather than an omission. No schema
changed. `C_RepurposeBlessed` writes nothing new -- it composes `XI_RepurposeTrueFungible`,
which already existed and already ships -- so there is no field to backfill and no row to touch.

THE DANCE, AND WHY IT IS AUTOMATED. `_deploybundle.py --write` ALWAYS writes to `Deploy/1_Pure/`
+ `MANIFEST.md` regardless of `--round`, so a scoped write OVERWRITES the full chain's generated
artefacts that `_gate.py`'s fatal `_deploybundle.py --check` expects. So: back up `Deploy/`,
clear the slate, run scoped, copy the output out, restore the backup, and VERIFY `--check` is
clean again. Skipping the restore leaves the gate permanently red. The dance is imported from
`_purev10.py` rather than re-implemented, because a second copy of it is a second thing that can
forget to restore.

    python3 REPL/tools/_purev29.py --plan    # what the scoped planner bins, no writes
    python3 REPL/tools/_purev29.py --write   # emit Deploy/PureV29/
    python3 REPL/tools/_purev29.py --check   # does Deploy/PureV29/ match the sources?
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV29")
ROUND_NAME = "2026-11-v29-repurpose-blessed"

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
            print("PureV29 round is STALE against the sources:")
            for x in bad:
                print("   " + x)
            print("\nRegenerate with:  python3 REPL/tools/_purev29.py --write")
            return 1
        print(f"PureV29: clean -- {len(files)} transaction(s), {total:,} bytes, "
              f"matches the sources")
        return 0

    sys.exit(__doc__)


if __name__ == "__main__":
    sys.exit(main())
