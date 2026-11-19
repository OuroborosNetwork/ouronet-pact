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
    print(f"unity accounts: {uvv} UVV definition(s) checked")
    if bad:
        print("ACCOUNT-SYSTEM CONFUSION:")
        for b in bad:
            print("   " + b)
        return 1
    print("  clean -- no Ouronet-keyed path applies a chainweb account validator")
    return 0


if __name__ == "__main__":
    sys.exit(main())
