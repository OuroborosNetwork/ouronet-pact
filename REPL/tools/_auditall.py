#!/usr/bin/env python3
"""_auditall.py -- ONE command to rebuild the whole Audit Book after a code change.

    python3 REPL/tools/_auditall.py --check     # is anything stale?  (offline, gate-safe)
    python3 REPL/tools/_auditall.py --write     # rebuild every artefact, in order
    python3 REPL/tools/_auditall.py --write --docx   # ...and convert the book to .docx

WHY THIS EXISTS, and it is the same reason `_docsall.py` does.

Four generators feed `Audit/`, and before this you had to remember all four, in the right
order, and know which of them only validates. `_gate.py` already runs every one of them with
`--check` and is fatal on a stale artefact -- so the repository could always TELL you the book
was out of date, and could not rebuild it for you. "Remember four commands in order" is not a
maintenance story; it is the shape of the failure the Audit Book exists to document.

THE ORDER IS LOAD-BEARING:

  1. _booktables.py       the headline tables add up, and agree with the tools beneath them
  2. _chapterfigures.py   the Integration chapter's 15 registry-derived figures
  3. _auditbook.py        assembles the 28 chapters into the versioned .md (and .docx)
  4. _auditdelta.py       the signature delta a re-audit must re-verify
  5. _figuresync.py       the narrative documents quote the GENERATED suite figures

5 IS ORDER-INDEPENDENT, and this line exists because the first draft of it claimed otherwise.
It read "5 must follow 3, for the same reason 3 follows 1 and 2: it rewrites figure rows in the
documents the book is assembled FROM" -- which sounds right and is false. MEASURED: `_auditbook`
assembles from `Audit/src/` and `Audit/PART-*/`; `_figuresync` writes `Audit/records/` and
`OuronetInformational/ARCHITECTURE/`. The two sets do not intersect at all. It is placed last
because it is the newest step, not because anything depends on it.

In a header titled THE ORDER IS LOAD-BEARING, an invented dependency is worse than none: the real
constraints below are checkable and this one would have taught a reader that the section is
decorative.

3 must follow 1 and 2: it assembles the chapters those two have just corrected, so running it
first publishes the previous state and then reports clean about work that has not happened.
4 is last because it is about the book that now exists.

WHAT IT DELIBERATELY DOES NOT DO. It never touches the network. The audit artefacts are built
from the tree and from `Deploy/OURONET-REGISTRY.json`, and that snapshot's freshness is a
separate question with a separate tool (`_registrylive.py --record`). A build step that
silently reached the chain would turn a failed rebuild into a network diagnosis -- and would
make the gate, which must run offline, unable to call this.

NOTE ON `_auditbook.py`: it writes on a BARE invocation, including `--help`. That is the trap
`CLAUDE.md` warns about under "never run a tool to find out what it does", and it was fallen
into on 2026-11-01 while surveying these generators -- harmlessly, because the only change was
the build-commit stamp, but harmless by luck rather than by design. It is called here only
under `--write`.
"""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOLS = ROOT / "REPL" / "tools"

#: (script, args-for-check, args-for-write, what it is)
#:
#: `args-for-write` is a LIST OF INVOCATIONS, not one, because for `_auditdelta` writing and
#: enforcing are different runs — see the note on STEP 4 below.
STEPS = [
    ("_booktables.py",     [["--check"]], [["--check"]],
     "the book's headline tables add up"),
    ("_chapterfigures.py", [["--check"]], [["--check"]],
     "the Integration chapter's registry figures"),
    ("_auditbook.py",      [["--check"]], [[]],
     "assemble the 28 chapters into the versioned book"),
    # ─────────────────────────────────────────────────────────────────────────────────────
    # STEP 4 RUNS TWICE UNDER --write, AND THE SECOND RUN IS THE POINT.
    #
    # `_auditdelta --write` regenerates the FACTS (every entrypoint whose signature differs
    # from the pre-sweep baseline) and exits 0 whether or not the judgement blocks exist.
    # Only `--check` enforces them. The first version of this file ran `--write` alone and
    # its own docstring claimed "a missing block fails the build on purpose" — which was
    # true of `--check`, the mode nobody presses, and false of `--write`, the mode the admin
    # button runs. Measured 2026-11-01: `--write` exit 0, `--check` exit 1, same tree.
    #
    # A GUARD THAT ONLY RUNS IN THE MODE NOBODY USES IS NOT A GUARD. Write, then check.
    # ─────────────────────────────────────────────────────────────────────────────────────
    ("_auditdelta.py",     [["--check"]], [["--write"], ["--check"]],
     "the signature delta a re-audit must re-verify"),
    # ─────────────────────────────────────────────────────────────────────────────────────
    # STEP 5, ADDED 2026-11-18, AND IT HAD BEEN MISSING SINCE THIS FILE EXISTED.
    #
    # `_figuresync.py` is FATAL in `_gate.py` and has a `--write` that fixes the drift
    # mechanically -- and it was in neither this chain nor `_docsall.py`. So the exact
    # failure `_publishprep.py` was built to prevent happened anyway, measured on the V29
    # round: add two assertions, `REPL_SUITE_STATS.md` moves 6,883 -> 6,891,
    # `_publishprep.py --write` prints "PUBLISH PREP COMPLETE -- audit and documentation
    # both rebuilt from the tree", and the next gate run is RED on
    # `REPL-ROUND-REPORT.md` still saying 6,883. Two full gate runs were spent on it.
    #
    # `_publishprep.py`'s own premise is that a remembered sequence is got wrong exactly
    # when you most want it right. A tenth script outside the nine is that premise failing
    # on itself.
    #
    # WRITE THEN CHECK, for the `_auditdelta` reason above: `--write` reports what it
    # rewrote and exits 0 regardless, so only the second run is the guard.
    # ─────────────────────────────────────────────────────────────────────────────────────
    ("_figuresync.py",     [["--check"]], [["--write"], ["--check"]],
     "narrative audit documents quote the GENERATED suite figures"),
]


def run(script: str, args: list[str]) -> int:
    """Run one generator from the REPL directory, streaming its output."""
    proc = subprocess.run([sys.executable, str(TOOLS / script), *args],
                          cwd=ROOT / "REPL")
    return proc.returncode


def main() -> int:
    write = "--write" in sys.argv
    docx = "--docx" in sys.argv
    if not write and "--check" not in sys.argv:
        print(__doc__)
        return 0

    # TWO OF THE FOUR ONLY VALIDATE, and that is not an oversight to fix here.
    # `_booktables` and `_chapterfigures` compare prose against recomputed figures; the prose
    # is written by a person and the tool's job is to say when it has gone stale. Giving them
    # a `--write` would mean a script editing an auditor's sentences, which is the one thing
    # an audit artefact must not have happen to it. Under `--write` they still run, still as
    # checks, so the rebuild stops rather than assembling a book around a figure known wrong.
    # EXIT 2 MEANS "BUILT, AWAITING A HUMAN", AND IT IS NOT A FAILURE.
    #
    # Owner, 2026-11-01: *"is it okay that step 8 failed? isnt this a bug? it should
    # complete correctly with green or at least orange, with a proper response, not fail
    # outright."* Right. Everything this orchestrator builds DID build: the book assembles,
    # the tables sum, the chapter figures check out. The one outstanding item is prose a
    # person has to write.
    #
    # Reporting that as exit 1 says "the build broke", which is false and teaches whoever
    # sees it to distrust the red. Exit 1 stays for a generator that actually failed; this
    # state gets its own code, and the admin pane renders it amber rather than red.
    awaiting = False
    failed: list[str] = []
    for script, check_runs, write_runs, what in STEPS:
        stop = False
        for args in (write_runs if write else check_runs):
            if write and docx and script == "_auditbook.py":
                args = [*args, "--docx"]
            # FLUSHED. Python buffers its own stdout while a subprocess writes straight to
            # the terminal, so without this every header appeared AFTER the output it
            # introduces — which makes a four-step build unreadable at the moment one fails.
            print(f"\n=== {script} {' '.join(args) or '(build)'} -- {what}", flush=True)
            rc = run(script, args)
            if rc != 0:
                # TWO KINDS OF NON-ZERO, AND THE CODE SAYS WHICH.
                #
                # EXIT 2 = everything built and a HUMAN INPUT is outstanding. A tool reports it
                # for itself now, rather than this orchestrator inferring it from the script's
                # name: `_auditdelta --check` (a changed module with no judgement block) and
                # `_chapterfigures --check` (the surface moved, the prose must be re-read).
                #
                # The name-matching this replaces was wrong the moment a SECOND tool joined the
                # category -- which is what happened on 2026-11-08, when a clean deploy painted
                # step 8 red because `_chapterfigures` had no way to say "this is not a break".
                # A classifier that must be edited for every new member is one that will be out
                # of date the first time someone forgets.
                #
                # Anything else is a generator that genuinely failed.
                if rc == 2:
                    awaiting = True
                else:
                    failed.append(f"{script} {' '.join(args)}".strip())
                stop = True
                break
        # STOP AT THE FIRST FAILURE under --write. Step 3 assembles what steps 1 and 2 have
        # just validated; assembling around a known-stale figure publishes it.
        if stop and write:
            break

    if failed:
        print(f"\nFAILED: {', '.join(failed)}")
        if not write:
            print("run: python3 REPL/tools/_auditall.py --write")
        return 1
    if awaiting:
        print("\nAUDIT BUILT -- AWAITING JUDGEMENT.")
        print("Every generator succeeded: the book assembles, its tables sum, its chapter")
        print("figures check out. What is missing is prose, not an artefact.")
        print("")
        print("Each module listed above changed SIGNATURE. The delta tool derives WHAT")
        print("changed from git; it cannot derive what a re-audit must RE-VERIFY. Write a")
        print("block for each under its heading in Audit/AUDIT-V2-DELTA.md:")
        print("  - which existing assertions must be re-run")
        print("  - which prior findings are invalidated, narrowed, or unaffected")
        print("  - which new gates need an adversarial test")
        print("Then run this again. Exit 2 = your turn, not a broken build.")
        return 2
    print("\nAudit artefacts " + ("rebuilt" if write else "in sync") + ".")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
