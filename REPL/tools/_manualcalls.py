#!/usr/bin/env python3
"""_manualcalls.py -- does every symbol a HAND-AUTHORED deploy step names actually resolve?

    python3 REPL/tools/_manualcalls.py           # report
    python3 REPL/tools/_manualcalls.py --check   # same, non-zero on a fault (gate-fatal)

WHY THIS EXISTS. `Deploy/**/*_MANUAL_*.pact` are the only files in `Deploy/` that are NOT
generated. `_deploybundle.py --check` diffs the generated batches against their sources byte for
byte and cannot say anything about these -- they are hand-written exec code, which is the whole
reason they exist. So a typo in one is caught by exactly nothing until the node answers.

AND IT HAPPENED TWICE IN ONE ROUND. `Deploy/PureV52/13` bound

    (conduit:string (ouronet-ns.DSP.VESTA-FORGE|CONDUIT))

`VESTA-FORGE|CONDUIT` is a `defconst`. Parenthesised, it applies a string as a function, and the
node answers:

    Cannot apply value to a non-closure.

Reproduced against mainnet both ways before this tool was written: parenthesised fails with that
message, bare returns DSP2's account string. The same class had already been caught once in
`Deploy/2_Init/00_MANUAL_backfill-min-inject.pact` (`RPS.CT_DEFAULT_MIN_INJECT`), which is the
evidence that spotting it by reading does not scale.

WHAT MAKES IT HARD TO SEE BY EYE is that the neighbours are the opposite. In the same `let*`:

    (dispenser:string (ouronet-ns.DSP.GOV|DSP1|SC_NAME))     defun   -- parens REQUIRED
    (conduit:string    ouronet-ns.DSP.VESTA-FORGE|CONDUIT)   defconst-- parens FATAL

Two adjacent lines, same module, same shape, opposite rule. Nothing about the NAME says which.

AND THE REHEARSAL DID NOT CATCH IT. `REPL/modules/VESTA-FORGE-ARMING.repl` rehearses file 13 and
had the constant written correctly -- bare -- because it was typed independently. A fixture that
reconstructs a deploy step tests the reconstruction; see StoicSyntax-Prefixes.md 7.24 on pointing
tests at the artefact.

THE RULE, which is Pact's and not this tool's:

  (ouronet-ns.M.NAME ...)   must be a `defun`
                            ... UNLESS it is the argument of a capability form
                            (create-capability-guard / with-capability / require-capability /
                             compose-capability / install-capability / emit-event), where it
                            must be a `defcap`
  ouronet-ns.M.NAME         bare -- must be a `defconst` or a `deftable` (a VALUE). A bare
                            `defun` is a partial application: legal Pact, never what a deploy
                            step means.

A name that is neither, or that the module does not declare at all, is a fault.

WHAT IT DOES NOT CHECK, said so nobody reads more into a green line than is there: ARGUMENT
COUNTS and TYPES. `_callarity.py` does that for the tree and does not reach these files. A
manual step can still pass this tool and pass the wrong number of arguments.
"""
import io
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TREES = ("1_SOVEREIGN", "2_CITIZEN")
CAP_FORMS = ("create-capability-guard", "with-capability", "require-capability",
             "compose-capability", "install-capability", "emit-event")


def tree_modules_and_symbols():
    """({module names}, {(module, name) -> kinds}) across every .pact in the tree."""
    mods, syms = set(), tree_symbols()
    for (m, _n) in syms:
        mods.add(m)
    return mods, syms


def tree_symbols():
    """{(module, name) -> {'defun'|'defconst'|'defcap', ...}} across every .pact in the tree."""
    out = {}
    for top in TREES:
        for d, _, fs in os.walk(os.path.join(ROOT, top)):
            for f in sorted(fs):
                if not f.endswith(".pact"):
                    continue
                src = io.open(os.path.join(d, f), encoding="utf-8", errors="ignore").read()
                mods = re.findall(r"^\(module\s+([A-Za-z0-9|_\-]+)", src, re.M)
                if not mods:
                    continue
                for kind in ("defun", "defconst", "defcap", "deftable"):
                    for m in re.finditer(r"^\s*\(" + kind + r"\s+([A-Za-z0-9|_>\-]+)", src, re.M):
                        name = m.group(1).split(":")[0]
                        for mod in mods:
                            out.setdefault((mod, name), set()).add(kind)
    return out


def manual_files():
    out = []
    dep = os.path.join(ROOT, "Deploy")
    for d, _, fs in os.walk(dep):
        for f in sorted(fs):
            if "_MANUAL_" in f and f.endswith(".pact"):
                out.append(os.path.join(d, f))
    return sorted(out)


def strip_comments_and_strings(src):
    """Drop `;;` comments and string literals; keep offsets by blanking rather than deleting, so
    a reported position still points at the real line."""
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c == ";":
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
        elif c == '"':
            j = i + 1
            while j < n:
                if src[j] == "\\":
                    j += 2
                    continue
                if src[j] == '"':
                    j += 1
                    break
                j += 1
            out.append(" " * (j - i))
            i = j
        else:
            out.append(c)
            i += 1
    return "".join(out)


def scan():
    mods, syms = tree_modules_and_symbols()
    # BOTH SPELLINGS, and the second is the one that would have made this tool useless.
    # `(namespace "ouronet-ns")` opens every manual step, so the prefix is redundant after it and
    # the round was swept to the bare form on 2026-12-01 (owner: "if we already declare
    # ouronet-ns at the top of transaction we dont need to use it every time later on"). A tool
    # that only matched the qualified spelling would have gone from 118 references to ZERO and
    # reported `clean` -- checking nothing, loudly.
    alt = "|".join(re.escape(m) for m in sorted(mods, key=len, reverse=True))
    REF = re.compile(r"(?:ouronet-ns\.)?\b(" + alt + r")\.([A-Za-z0-9|_>\-]+)")
    faults = []
    checked = 0
    for p in manual_files():
        raw = io.open(p, encoding="utf-8").read()
        src = strip_comments_and_strings(raw)
        rel = os.path.relpath(p, ROOT)
        bare = False
        for m in REF.finditer(src):
            # APPLIED means the `(` sits immediately before `ouronet-ns`, i.e. the reference is
            # in head position. Anything else -- an argument, a let binding, a list element --
            # is a bare VALUE reference.
            applied = m.start() > 0 and src[m.start() - 1] == "("
            mod, name = m.group(1), m.group(2)
            if not src[m.start():].startswith("ouronet-ns."):
                bare = True
            line = raw.count("\n", 0, m.start()) + 1
            checked += 1
            kinds = syms.get((mod, name))
            if kinds is None:
                faults.append((rel, line, f"{mod}.{name}", "NOT DECLARED by that module"))
                continue
            # is it the argument of a capability form?
            before = src[max(0, m.start() - 60):m.start()]
            in_cap = any(before.rstrip().endswith(f + " (") or before.rstrip().endswith(f + "(")
                         for f in CAP_FORMS)
            if in_cap:
                if "defcap" not in kinds:
                    faults.append((rel, line, f"{mod}.{name}",
                                   "used as a capability but is " + "/".join(sorted(kinds))))
            elif applied:
                if "defun" not in kinds:
                    faults.append((rel, line, f"{mod}.{name}",
                                   "CALLED WITH PARENS but is a " + "/".join(sorted(kinds))
                                   + " -- Pact answers `Cannot apply value to a non-closure`"))
            else:
                # A bare reference is a VALUE: a `defconst` or a `deftable`. A bare `defun` is a
                # partial application, which is legal Pact but never what a deploy step means.
                if not ({"defconst", "deftable"} & kinds):
                    faults.append((rel, line, f"{mod}.{name}",
                                   "referenced BARE but is a " + "/".join(sorted(kinds))
                                   + " -- a defun needs parentheses"))
        # A BARE `M.f` RESOLVES ONLY INSIDE THE NAMESPACE. Without the declaration the node
        # answers `Cannot resolve M.f`, which is a deploy-time failure in a file nothing else
        # reads.
        if bare and '(namespace "ouronet-ns")' not in raw:
            faults.append((rel, 1, "(namespace \"ouronet-ns\")",
                           "MISSING, but this file uses bare module references that only "
                           "resolve inside the namespace"))
    return faults, checked, len(manual_files())


def main():
    faults, checked, nfiles = scan()
    print(f"manual calls: {checked} ouronet-ns reference(s) across {nfiles} hand-authored "
          f"deploy step(s)")
    if faults:
        print(f"\n  !! {len(faults)} UNRESOLVABLE REFERENCE(S) IN A DEPLOY STEP:")
        for rel, line, sym, why in faults:
            print(f"     {rel}:{line}\n        {sym}  --  {why}")
        print("  !! These files are HAND-AUTHORED, so nothing else checks them: "
              "`_deploybundle.py --check`")
        print("  !! diffs GENERATED batches and cannot see a manual step at all. The node is the "
              "only")
        print("  !! other thing that would have told you, and it tells you during the deploy.")
        return 1
    print("manual calls: clean -- every symbol a hand-authored deploy step names resolves, "
          "with the right call shape.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
