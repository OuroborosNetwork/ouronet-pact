#!/usr/bin/env python3
"""WHERE IS THE HOMUNCULUS ROUND -- one read per fact, per chain, no judgement.

WHY A SEPARATE TOOL FROM `_unitylive.py`. That one answers "is the chain alive and is Unity being
generated correctly", which is observation 2 of the owner's acceptance criterion and is about the
BOUNDARY. This answers the question that comes first and has no overlap with it: *which
transactions of the round have actually landed, on which chains.* On 2026-12-09 that question had
no tool, and the answer the operator assumed -- "file 01 is on Homunculus" -- was wrong in the one
direction that matters: it was on mainnet. Six probes and sixty reads would have said so in under
a minute.

IT PRINTS STATE AND NOTHING ELSE -- no GREEN, no verdict, no pass. `_unitylive.py` had to have a
GREEN banner walked back twice for overstating what it had measured, and a progress reader is
exactly the kind of tool that grows one. A `Y` here means `describe-module` or the call returned;
it does NOT mean the transaction was correct, and the operator must still read the round's own
DEPLOY.md to know what correct looks like.

THE GENESIS HEIGHT IS THE ONE PROBE THAT CANNOT LIE ABOUT WHICH ARTEFACT LANDED. Every other row
answers "did file N land"; `UNITY|GENESIS-STOA-HEIGHT` answers "did the MOCK file land" -- it reads
1,000,000 before the round and must read the mock height after, so sending the mainnet copy of
file 03 to Homunculus by mistake shows up here as a value rather than as silence. That is the
mistake this whole folder exists to make visible.

Usage:
    python3 REPL/tools/_homunculusround.py                     # defaults below
    python3 REPL/tools/_homunculusround.py --expect-genesis 816950
    python3 REPL/tools/_homunculusround.py --node http://localhost:19848 --network homunculus
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _unitylive import q as Q  # noqa: E402

DEFAULT_NODE = "http://localhost:19848"
DEFAULT_NETWORK = "homunculus"
CHAINS = [str(i) for i in range(10)]

# (label, pact expression, required-value-or-None).
#
# THE THIRD FIELD EXISTS BECAUSE "THE NODE ANSWERED" AND "THE ANSWER IS YES" ARE DIFFERENT
# QUESTIONS, AND CONFLATING THEM WOULD HAVE KILLED A CHAIN.
#
# File 04 registers `coin`'s guard on UNITY's CRITICAL IMP chain. The honest probe for it is
# `(contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))`, and that expression has
# THREE outcomes, not two:
#
#     before file 02  -> aborts: `coin` has no such member
#     after 02, before 04 -> returns FALSE
#     after 04        -> returns TRUE
#
# The first draft of this tool marked any non-aborting answer as present. Under that rule the row
# would flip to `Y` the moment file 02 landed -- while the guard was still unregistered -- and the
# operator's stated gate for sending file 05 is exactly this row. File 04's own header: *"A
# coinbase calling it with `coin`'s guard unregistered would ABORT -- every block, on every chain.
# Block production stops, and because a transaction needs a block, THIS FILE COULD NO LONGER BE
# SENT. One chain missed is one chain dead."*
#
# So a probe may demand a VALUE. `.` still means absent-or-aborted; `n` means the node answered
# and the answer was NO, which is a different and much more dangerous state to misread.
PROBES = [
    ("01 StoaChainIdsV1", '(at "hash" (describe-module "stoa-ns.StoaChainIdsV1"))', None),
    ("01 UnityMakerV2", '(at "hash" (describe-module "stoa-ns.UnityMakerV2"))', None),
    ("02 coin.UR_ValidChainIds", "(coin.UR_ValidChainIds)", None),
    ("02 coin.GOV|UNITY|GUARD", "(coin.GOV|UNITY|GUARD)", None),
    ("03 UNITY.UR_ChainIds", "(stoa-ns.UNITY.UR_ChainIds)", None),
    ("03 genesis height", "stoa-ns.UNITY.UNITY|GENESIS-STOA-HEIGHT", None),
    ("04 coin guard IS CRITICAL-IMP",
     "(contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))", True),
    # -- the 2026-12-10 follow-ups. Each demands a VALUE, because every one of them has a
    # -- failure mode that LOOKS like success: the table read answers for a module that
    # -- predates the subsidy, the tax answers 0.0 for a module that predates the rescale,
    # -- and the ceiling answers 850 for a station whose rotation silently did not take.
    # a never-used account is always "ready", so this is TRUE iff the table READ succeeds --
    # and it aborts with `Table UNITY|FreeMove not found` on a module that predates file 21.
    ("21 UNITY|FreeMove exists",
     '(stoa-ns.UNITY.URC_UnityFreeMoveReady "stoa-foundation")', True),
    ("21 UNITY tax charges at 1.0",
     "(> (stoa-ns.UNITY.UC_UnityVolumetricTax 1.0) 0.0)", True),
    ("21 ...and 1000.0 is UNCHANGED",
     "(= (stoa-ns.UNITY.UC_UnityVolumetricTax 1000.0) 1.037911079557)", True),
    ("07 U|DPTF tax charges at 1.0  [chain 0 only]",
     "(> (ouronet-ns.U|DPTF.UC_VolumetricTax 12 1.0) 0.0)", True),
    ("07 ...and it AGREES with UNITY's port",
     "(= (ouronet-ns.U|DPTF.UC_VolumetricTax 12 1.0) (stoa-ns.UNITY.UC_UnityVolumetricTax 1.0))",
     True),
]

# THE GAS-STATION CEILING IS NOT A PACT PROBE, and it cannot be one. A guard is an opaque
# value inside Pact -- `(at "args" <guard>)` is a TYPE ERROR ("failed to call native function at,
# with argument(s) of type(s): string, guard"), tried and rejected. The nested structure exists
# only in the /local RESPONSE, so the ceiling is read out of the returned JSON here instead.
# Worth stating because the obvious probe looks like it should work and fails in a way that reads
# as "the station is missing" rather than "your probe is wrong".
def station_ceiling(guard):
    """Dig `enforce-below-or-at-gas-limit`'s frozen argument out of a returned guard object."""
    if not isinstance(guard, dict):
        return None
    if "gas-limit" in str(guard.get("fun", "")):
        try:
            return guard["args"][0]["int"]
        except Exception:
            return None
    for a in guard.get("args", []):
        for item in (a if isinstance(a, list) else [a]):
            got = station_ceiling(item)
            if got is not None:
                return got
    return None


def arg(flag, default):
    return sys.argv[sys.argv.index(flag) + 1] if flag in sys.argv else default


def answered(r):
    """Did the node RETURN something, as opposed to aborting?

    An `{'__ERR__': ...}` dict is this probe's "not there yet". A `{'int': n}` or
    `{'decimal': d}` is a returned VALUE that happens to be a dict, which is why the membership
    test is on the keys and not on the type -- an earlier draft read every integer as an error."""
    return not (isinstance(r, dict) and "__ERR__" in r)


def main():
    base = arg("--node", DEFAULT_NODE)
    net = arg("--network", DEFAULT_NETWORK)
    expect = arg("--expect-genesis", None)

    print("HOMUNCULUS ROUND PROGRESS   node=%s  network=%s" % (base, net))
    print("=" * 78)

    h = {c: Q(base, c, '(at "block-height" (chain-data))', network=net) for c in CHAINS}
    def hv(x):
        return x.get("int") if isinstance(x, dict) and "int" in x else x
    print("heights: " + "  ".join("%s:%s" % (c, hv(h[c])) for c in CHAINS))
    if all(isinstance(hv(h[c]), int) is False for c in CHAINS):
        print("  *** no chain answered. Wrong node, wrong network name, or the tunnel is down.")
        return 1
    print()

    for label, code, want in PROBES:
        marks = ""
        for c in CHAINS:
            r = Q(base, c, code, network=net)
            if not answered(r):
                marks += "."
            elif want is None:
                marks += "Y"
            else:
                marks += "Y" if r is want or r == want else "n"
        v = Q(base, "0", code, network=net)
        shown = str(v.get("__ERR__"))[:52] if (isinstance(v, dict) and "__ERR__" in v) else str(v)[:52]
        print("  %-44s %s   chain0 -> %s" % (label, marks, shown))

    # the ceiling, read per chain out of the returned guard rather than from Pact
    marks, seen = "", {}
    for c in CHAINS:
        got = station_ceiling(Q(base, c, '(at "guard" (coin.details "stoa-xchain-gas"))',
                                network=net))
        seen[c] = got
        marks += "." if got is None else ("Y" if got == 2_000_000 else "n")
    vals = sorted({v for v in seen.values() if v is not None})
    print("  %-44s %s   chain0 -> %s"
          % ("09 station ceiling 2,000,000", marks,
             ("ceilings seen: " + ", ".join(format(v, ",") for v in vals)) if vals
             else "station unreadable on every chain"))

    print()
    print("  Y = present / answered YES    n = answered NO    . = absent or aborted")
    print()
    print("  `04 coin guard IS CRITICAL-IMP` must read YYYYYYYYYY before file 05 goes ANYWHERE.")
    print("  An `n` there means file 02 landed and file 04 did not. Sending 05 in that state")
    print("  aborts the coinbase on every block of that chain, and a halted chain cannot accept")
    print("  the repair, because a transaction needs a block.")
    print("  A `Y` is NOT a verdict that the transaction was correct -- read the round's DEPLOY.md.")
    print()
    print("  `09 station ceiling` reading 850 means file 08 landed and file 09 did NOT. The")
    print("  ceiling lives in a FROZEN guard argument, so the module upgrade alone cannot move")
    print("  it -- only the rotation can. Every Unity cross-chain move will keep failing in the")
    print("  GAS PAYER, before UNITY is entered, which reads like a contract bug and is not one.")
    if expect:
        g = Q(base, "0", "stoa-ns.UNITY.UNITY|GENESIS-STOA-HEIGHT", network=net)
        got = g.get("int") if isinstance(g, dict) and "int" in g else None
        if got is None:
            print("  genesis height: UNREADABLE -- %s" % str(g)[:70])
            return 1
        if str(got) != str(expect):
            print("  *** genesis height is %s, expected %s." % (format(got, ","), expect))
            print("      1,000,000 means file 03 has not landed, OR the MAINNET copy of file 03")
            print("      was sent here instead of the mock. Those are different problems.")
            return 1
        print("  genesis height: %s as expected -- the MOCK artefact is what landed." % format(got, ","))
    return 0


if __name__ == "__main__":
    sys.exit(main())
