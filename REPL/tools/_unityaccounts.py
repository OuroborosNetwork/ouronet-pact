#!/usr/bin/env python3
"""_unityaccounts.py -- UNITY handles TWO account systems; prove no path confuses them.

    python3 REPL/tools/_unityaccounts.py [--check]

WHY THIS EXISTS. UNITY is a Stoa fungible whose accounts are CHAINWEB names -- `k:`/`c:`
principals and plain strings, validated by `UEV_Account` against the coin contract's ASCII
charset. The Vesta Vault inside it is keyed by OURONET accounts: 162-character Unicode glyph
addresses issued and validated by DALOS. The two look alike in a signature and are not
interchangeable in any way.

THE BUG THIS WOULD HAVE CAUGHT. `UVV|SYNC` took `account:string` and validated it with
`UEV_Account`. Every genuine participant is an Ouronet glyph address, so every one of them was
rejected with "Account does not conform to the coin contract charset" -- the vault was unusable
by exactly the accounts it exists for, and nothing failed until a test tried a REAL claimant.
A name that does not say which system it belongs to is how the wrong validator gets attached.

WHAT IT ENFORCES, narrowly:

  1. Every parameter on a UVV function that names an account is `ouronet-account`, except the
     ONE that is genuinely a Unity account (`C_UVV|Inject`'s donor, which is debited).
  2. No function or capability taking an `ouronet-account` calls a CHAINWEB-account validator.

It does not try to typecheck Pact. It reads signatures and bodies, which is enough: the mistake
is always visible as a chainweb validator sitting in a function whose argument is Ouronet.
"""
import io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODULE = os.path.join(ROOT, "0_Stoa", "unity", "01_UNITY.pact")

# validators that enforce the CHAINWEB/coin account shape. Applying any of these to an Ouronet
# glyph address rejects it unconditionally.
CHAINWEB_VALIDATORS = ("UEV_Account", "UEV_Reserved", "UC_CheckReserved", "UEV_IzAccount")

# the single UVV entrypoint whose account argument really is a Unity account
UNITY_ACCOUNT_OK = {"C_UVV|Inject": "unity-account"}


def definitions(src):
    lines = src.split("\n")
    starts = [i for i, l in enumerate(lines)
              if re.match(r'^    \((?:defun|defcap|defpact)\s', l)]
    for n, i in enumerate(starts):
        end = starts[n + 1] if n + 1 < len(starts) else len(lines)
        m = re.match(r'^    \((?:defun|defcap|defpact)\s+([^\s():]+)', lines[i])
        yield m.group(1), i + 1, "\n".join(lines[i:end])


# ---------------------------------------------------------------------------------------------
# THE SECOND RULE: only ONE module may call `XE_UVV|LinkScore`.
#
# WHY IT NEEDS A CHECK AT ALL. UNITY's inter-module gate is PER MODULE, not per entrypoint:
# `P|UEV_IMC` asks `U|G::UEV_Any` whether ANY registered guard is satisfied, so one registration
# admits a module to EVERY IMC-gated function on that chain. Two modules are registered on the
# ordinary chain -- TS02-C3 (for the link) and AQP-SCORE (for `XB_UVV|Sync`, which it needs on
# every weight change). AQP-SCORE is therefore ADMITTED to `XE_UVV|LinkScore` even though it has
# no business there.
#
# WHAT THAT PUTS AT RISK. `XE_UVV|LinkScore` validates NOTHING about the Score -- UNITY cannot see
# AQP's tables. Every condition that makes a link safe, including "class 1 only, because that is
# what the Unified Mining Index is", lives in ONE place: `TS02-C3::AQP-SCR|A_MakeScoreCritical`.
# A second caller would bypass all of them and nothing would complain.
#
# So the rule "only the orchestrator links" was true by code review and nothing else. This makes
# it mechanical. Narrowing the IMC chain itself would mean a THIRD chain for one function, which
# costs more than it buys; a check costs nothing and fails loudly.
LINKSCORE = "XE_UVV|LinkScore"
LINKSCORE_CALLER = "1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact"


def linkscore_callers():
    """Every .pact that CALLS XE_UVV|LinkScore -- doc prose and the declaration do not count."""
    hits = []
    for base in ("1_SOVEREIGN", "2_CITIZEN", "0_Stoa"):
        for dirpath, _, names in os.walk(os.path.join(ROOT, base)):
            for n in names:
                if not n.endswith(".pact"):
                    continue
                p = os.path.join(dirpath, n)
                rel = os.path.relpath(p, ROOT)
                if rel.endswith("01_UNITY.pact"):
                    continue                      # the definition itself
                src = io.open(p, encoding="utf8", errors="replace").read()
                # strings hold @doc prose that legitimately names it; blank them first
                # A CALL, not a mention. Only a modref invocation counts -- `ref-X::NAME`.
                # Matching the bare name instead found four "callers", every one of them @doc
                # prose or the interface declaration, because `@doc` strings in this tree
                # routinely name the function they are describing. Blanking string literals
                # first was not enough: the continuation syntax (`\` ending a line, `\`
                # beginning the next) means one @doc is one string spanning fifty lines, and a
                # regex that blanks it correctly still leaves the surrounding prose in files
                # that mention the name OUTSIDE a string.
                for i, line in enumerate(src.split("\n"), 1):
                    s = line.strip()
                    if s.startswith(";;") or "::" + LINKSCORE not in s:
                        continue
                    hits.append((rel, i))
    return hits


def main():
    src = io.open(MODULE, encoding="utf8").read()
    bad = []
    uvv = 0
    for name, line, body in definitions(src):
        if "UVV" not in name:
            continue
        uvv += 1
        sig = body[:body.index(")") + 1] if ")" in body else body
        # strip @doc text: prose legitimately mentions both systems
        code = re.sub(r'"(?:[^"\\]|\\.)*"', '""', body)

        if re.search(r'\baccount:string', sig) and "ouronet-account:string" not in sig:
            want = UNITY_ACCOUNT_OK.get(name)
            if not want or f"{want}:string" not in sig:
                bad.append(f"{name} (line {line}): takes a bare `account:string`. Say which "
                           f"system it belongs to -- `ouronet-account` or `unity-account`.")

        if "ouronet-account" in sig:
            for v in CHAINWEB_VALIDATORS:
                if re.search(r'\(' + re.escape(v) + r'\s+ouronet-account\b', code):
                    bad.append(f"{name} (line {line}): applies the CHAINWEB validator `{v}` to "
                               f"an OURONET account. Ouronet names are 162-char glyph "
                               f"addresses and will always be rejected.")
    callers = linkscore_callers()
    stray = sorted({rel for rel, _ in callers if rel != LINKSCORE_CALLER})
    for rel in stray:
        bad.append(f"{rel}: calls `{LINKSCORE}`. Only {LINKSCORE_CALLER} may -- it is the single "
                   f"place the class-1/employed/empty conditions are enforced, and UNITY itself "
                   f"validates none of them.")
    if not any(rel == LINKSCORE_CALLER for rel, _ in callers):
        bad.append(f"{LINKSCORE_CALLER}: no longer calls `{LINKSCORE}`. Either the orchestrator "
                   f"was removed or it was renamed -- if the latter, update LINKSCORE_CALLER "
                   f"here, because a registry entry with no site protects nothing.")
    print(f"unity accounts: {uvv} UVV definition(s) checked; "
          f"{len(callers)} call site(s) of {LINKSCORE}")
    if bad:
        print("ACCOUNT-SYSTEM CONFUSION:")
        for b in bad:
            print("   " + b)
        return 1
    print("  clean -- no Ouronet-keyed path applies a chainweb account validator")
    return 0


if __name__ == "__main__":
    sys.exit(main())
