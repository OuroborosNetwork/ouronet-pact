#!/usr/bin/env python3
"""_replnatives.py -- no REPL-ONLY native may appear in a Deploy/ transaction.

    python3 REPL/tools/_replnatives.py --check      # fatal in the gate

WHY THIS EXISTS, and it cost a failed mainnet transaction on 2026-12-24.

PureV80 step 11 was sent and died with:

    Cannot find module: ouronet-ns.begin-tx

`begin-tx` is a REPL native. It has no on-chain equivalent, and the failure is not a
helpful "unknown function" -- with a namespace in scope the evaluator reads a bare symbol
in call position as a MODULE REFERENCE, so the message names a module nobody wrote. Step
13 carried the same defect twice over: `begin-tx`/`commit-tx` plus `(expect ...)`, which
is the REPL's assertion where the chain wants `enforce`.

NOTHING IN THE REPO COULD SEE IT, AND THE REASON GENERALISES:

  * `_gate.py` runs `.repl` files, where these natives are LEGAL BY DEFINITION.
  * `_deploybundle.py --check` diffs GENERATED files against sovereign sources. The
    manual steps are written by hand and are not generated, so they are not diffed.
  * `_livesandbox.py --round` replays the round -- but it judges only files for which
    `declares_a_deploy` is true (a column-0 `(module`/`(interface`), so all four manual
    steps were SKIPPED. And had they not been, it replays INSIDE A REPL, where
    `begin-tx` evaluates perfectly. A REPL-based simulator is STRUCTURALLY INCAPABLE of
    catching a REPL-only native; being more thorough would not have helped.

So the check has to be static and has to live outside the REPL. That is this file.

SCOPE. Every `.pact` under `Deploy/`, which is the only tree whose files are destined to
be sent as transactions. `.repl` files are untouched -- the natives are correct there.

Comments and string literals are stripped before matching, so a native NAMED in a `@doc`
or in one of the explanatory headers these files carry is not a hit. That matters here
more than usual: the fix for V80 left a comment block in both files that spells
`begin-tx` four times, explaining why it must not appear.
"""
import io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(os.path.dirname(__file__))))
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
DEPLOY = os.path.join(ROOT, "Deploy")

# REPL-only natives. Deliberately NOT a guess: each is either a transaction-control form
# (no transactions inside a transaction), a test assertion, an environment mutator, or a
# loader -- four categories that only make sense in a harness.
REPL_ONLY = [
    # transaction control
    "begin-tx", "commit-tx", "rollback-tx",
    # assertions
    "expect", "expect-failure", "expect-that",
    # environment
    "env-data", "env-sigs", "env-keys", "env-chain-data", "env-gas", "env-gaslimit",
    "env-gasmodel", "env-gaslog", "env-gasrate", "env-exec-config", "env-events",
    "env-enable-repl-natives", "env-namespace-policy", "env-module-admin", "env-hash",
    "env-simulate-onchain", "env-verifiers", "env-ascii", "env-set-debug-flag",
    # harness
    "load", "print", "typecheck", "verify", "pact-state", "continue-pact",
    "test-capability", "mock-spv", "sig-keyset", "pact-version", "enforce-pact-version",
]
PAT = re.compile(r"\((" + "|".join(re.escape(n) for n in REPL_ONLY) + r")[\s)]")


def strip(src):
    """Blank out string literals and `;` comments, preserving line structure.

    Character by character rather than by regex: a `;` inside a string is not a comment
    and a `"` inside a comment does not open a string, and no single regex gets both
    right. Replaced with spaces rather than deleted so reported line numbers stay true.
    """
    out, i, n = [], 0, len(src)
    in_str = in_com = False
    while i < n:
        c = src[i]
        if in_com:
            out.append("\n" if c == "\n" else " ")
            if c == "\n":
                in_com = False
        elif in_str:
            if c == "\\" and i + 1 < n:
                out.append("  "); i += 2; continue
            out.append("\n" if c == "\n" else " ")
            if c == '"':
                in_str = False
        else:
            if c == ";":
                in_com = True; out.append(" ")
            elif c == '"':
                in_str = True; out.append(" ")
            else:
                out.append(c)
        i += 1
    return "".join(out)


def scan():
    hits = []
    for base, _, files in os.walk(DEPLOY):
        for f in sorted(files):
            if not f.endswith(".pact"):
                continue
            p = os.path.join(base, f)
            src = io.open(p, encoding="utf8", errors="replace").read()
            for m in PAT.finditer(strip(src)):
                line = src[:m.start()].count("\n") + 1
                hits.append((os.path.relpath(p, ROOT), line, m.group(1)))
    return hits


def main():
    hits = scan()
    nfiles = sum(1 for b, _, fs in os.walk(DEPLOY) for _ in [0]) and len(
        [1 for b, _, fs in os.walk(DEPLOY) for f in fs if f.endswith(".pact")])
    if not hits:
        print(f"repl natives: clean -- {nfiles} Deploy transaction(s), no REPL-only native")
        return 0
    print(f"REPL-ONLY NATIVES IN DEPLOY TRANSACTIONS ({len(hits)}):")
    for path, line, name in hits:
        print(f"   {path}:{line}  ({name} ...)")
    print("\nThese are harness forms with no on-chain equivalent. A bare symbol in call")
    print("position resolves as a MODULE REFERENCE when a namespace is in scope, so the")
    print("transaction dies naming a module nobody wrote. Replace `expect` with `enforce`;")
    print("delete `begin-tx`/`commit-tx` -- a deploy file IS one transaction.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
