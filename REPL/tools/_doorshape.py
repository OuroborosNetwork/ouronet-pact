#!/usr/bin/env python3
"""_doorshape.py -- does a client entrypoint validate in its BODY instead of its capability?

    python3 REPL/tools/_doorshape.py            # report
    python3 REPL/tools/_doorshape.py --check    # same, non-zero on a violation (gate-fatal)

OWNER RULING, 2026-12-02, on the four VESTA forge doors:

    "all validation functions must sit in the capability. it is not stoic syntax to run UEV
     functions in the C_ functions ... We do all computations in the C_ function, then we pass
     them to the capability to expose them, we run in the capability all the validation and
     composing of other capabilities needed."

CLAUDE.md already states the shape -- *"Client `defcap`: ALL authorization and validation"*, and
the `C_` is *"wiring + billing"*. What did not exist is anything that checks it. The forge shipped
with `(UEV_VestaForgeConfigured)` as the first line of all four bodies and `UEV_VestaSleepYears`
as the second line of one, and every review passed it.

WHAT IT FLAGS: a `UEV_*` or `CAP_*` call that appears in a `C_`/`CC_` body OUTSIDE any
`with-capability` form. Inside one is fine -- that is a nested capability doing its own job.

WHAT IT DOES NOT FLAG, deliberately:
  * `P|UEV_IMC`, which is the inter-module gate and is REQUIRED to be the first form of the
    body, before any capability is acquired. It is an authorisation check on the CALLER, not a
    validation of arguments, and the convention puts it exactly there.
  * `A_`/`AA_` admin functions. The ruling is about the client band; an admin one-shot composing
    its own gate inline is a different shape with a different reader.

THE DERIVATION PROBLEM THIS CREATES, and how the forge answers it -- worth stating because the
next author will hit it. A capability that ANNOUNCES an output amount needs that amount as an
argument, so the derivation runs before the capability is acquired. If the derivation can throw,
it is a validation in the body by another name. The forge's answer is total readers:
`URC_VestaForgeIds`, `URC_VestaNativePrecision`, `URC_VestaSleepingOutputSafe` and
`URC_VestaFrozenOutputSafe` return empty ids or 0.0 instead of refusing, so the capability owns
every refusal and gets to phrase it.
"""
import io
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TREES = ("1_SOVEREIGN", "2_CITIZEN")
CLIENT = re.compile(r"^\s*\(defun\s+((?:[A-Za-z0-9|_-]*\|)?CC?_[A-Za-z0-9|_-]+)", re.M)
VALIDATOR = re.compile(r"\((UEV_[A-Za-z0-9|_-]+|CAP_[A-Za-z0-9|_-]+)")
EXEMPT = ("P|UEV_IMC",)

# (file, function) -> why this body may validate. Same discipline as every other registry here:
# a reason, and rot detection, so an entry cannot outlive its site.
EXCEPTIONS: dict = {}

# ---------------------------------------------------------------------------------------------
# A RATCHET, NOT A CLIFF.
#
# Measured the day this tool was written: 818 client entrypoints, 180 of them validating in the
# body. Every one PREDATES the 2026-12-02 ruling. Making the whole tree fatal would leave two
# choices, and both are bad: block all work until 180 sites are rewritten, or register 180
# waivers -- which is how a repair list becomes a suppression list, the lesson this repo has
# already learned twice (`_patronslots.py`, `_schemadrift.py`'s REPAIRS).
#
# So `--check` is FATAL only for files that have been brought into line, and reports the rest as
# a BACKLOG with its count. A module joins this set the day it is swept; it can never leave,
# because the check would then fail. That makes the compliant surface monotonic without pretending
# the rest is finished.
# ---------------------------------------------------------------------------------------------
COMPLIANT = (
    "2_CITIZEN/Stage_Z/03_DSP+.pact",   # the four VESTA forge doors -- the ruling's own subject
)


def balanced(src, i):
    d = 0
    while i < len(src):
        if src[i] == "(":
            d += 1
        elif src[i] == ")":
            d -= 1
            if d == 0:
                return i
        i += 1
    return -1


def scan():
    bad, seen, checked = [], set(), 0
    for tree in TREES:
        for d, _, fs in os.walk(os.path.join(ROOT, tree)):
            for f in sorted(fs):
                if not f.endswith(".pact"):
                    continue
                path = os.path.join(d, f)
                rel = os.path.relpath(path, ROOT)
                src = io.open(path, encoding="utf-8", errors="ignore").read()
                # strip `;;` comments -- a doc quoting a UEV name is not a call
                src = re.sub(r";;[^\n]*", "", src)
                for m in CLIENT.finditer(src):
                    end = balanced(src, m.start())
                    if end < 0:
                        continue
                    body = src[m.start():end + 1]
                    if "@doc" not in body and "with-capability" not in body:
                        continue   # an interface declaration, not a definition
                    checked += 1
                    # blank out every `with-capability (...)` FORM, so only the
                    # outside-any-capability calls remain visible
                    out, i = [], 0
                    while True:
                        k = body.find("(with-capability", i)
                        if k < 0:
                            out.append(body[i:])
                            break
                        out.append(body[i:k])
                        j = balanced(body, k)
                        if j < 0:
                            out.append(body[k:])
                            break
                        i = j + 1
                    naked = "".join(out)
                    for v in VALIDATOR.finditer(naked):
                        name = v.group(1)
                        if name in EXEMPT:
                            continue
                        key = (rel, m.group(1))
                        seen.add(key)
                        if key in EXCEPTIONS:
                            continue
                        bad.append((rel, m.group(1), name))
    return bad, seen, checked


def main():
    bad, seen, checked = scan()
    # A TOOL THAT SCANS NOTHING REPORTS CLEAN, which is the failure this repo punishes hardest.
    # The first version of this file forgot `re.M` and printed "0 scanned ... clean" over a tree
    # with hundreds of client entrypoints. The floor is deliberately far below the real count
    # (260 at the time of writing) -- it is a liveness check, not a census.
    if checked < 100:
        print(f"door shape: REFUSING -- only {checked} client entrypoint(s) matched. "
              f"The scan is broken, not the tree.")
        return 2
    stale = [k for k in EXCEPTIONS if k not in seen]
    print(f"door shape: {checked} client entrypoint definition(s) scanned, "
          f"{len(EXCEPTIONS)} registered, {len(bad)} validating in the body")
    rc = 0
    if stale:
        print(f"\n  !! {len(stale)} STALE exception(s) -- the site no longer validates:")
        for rel, fn in sorted(stale):
            print(f"     {fn}  in  {rel}")
        rc = 1
    fatal = [b for b in sorted(set(bad)) if b[0] in COMPLIANT]
    backlog = [b for b in sorted(set(bad)) if b[0] not in COMPLIANT]
    if backlog:
        print(f"\n  backlog, NOT blocking: {len(backlog)} validation(s) in a client body across "
              f"{len(set(b[0] for b in backlog))} file(s) that predate the ruling.")
        if "--all" in sys.argv:
            for rel, fn, v in backlog:
                print(f"     {fn}  calls  {v}   {rel}")
        else:
            print("     (run with --all to list them)")
    if fatal:
        print(f"\n  !! {len(fatal)} VALIDATION(S) IN A SWEPT FILE'S CLIENT BODY:")
        for rel, fn, v in fatal:
            print(f"     {fn}  calls  {v}   {rel}")
        print("  !! Owner ruling 2026-12-02: validation lives in the capability, which is also")
        print("  !! where the event is. Move it; if the value it guards is an ARGUMENT to that")
        print("  !! capability, make the derivation TOTAL (see the forge's URC_*Safe readers)")
        print("  !! rather than leaving the refusal in the body.")
        rc = 1
    if rc == 0:
        print(f"door shape: clean -- every client entrypoint in {len(COMPLIANT)} swept file(s) "
              f"validates inside its capability.")
    return rc


if __name__ == "__main__":
    sys.exit(main())
