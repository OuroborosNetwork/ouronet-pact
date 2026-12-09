#!/usr/bin/env python3
"""LIVE COUNTER WATCHDOG -- ask the chain whether the leg classifier is holding.

WHY THIS EXISTS. PureV68 proved in REPL that the three per-leg counters are maintained
exactly through inject, stake, unstake, collect and evict. The backfill then proved they are
exact on mainnet AT ONE INSTANT. What neither proves is that they STAY exact as real traffic
moves them -- which is the only claim that matters, because the defect it replaced also
looked fine at the instant it was last repaired and re-broke at the next inject.

So: run this, let the chain do its normal work (a daily minter inject, a user collect, a
stake, the evictor), run it again. Three columns must never change:

    coherent      TRUE on every lane, always
    unmirrored    0 -- every leg carries a stored weight
    mirror-drift  0 -- no weight moved without passing WU_RpsUser|Weight

A `coherent FALSE` means a transition was not booked. A non-zero `mirror-drift` means a write
path reached a leg without going through the choke point, and the figure is how many legs it
touched. Either is a defect, not drift to be repaired by hand -- that distinction is the whole
point of the round.

IT IS READ-ONLY and costs nothing: /local, unsigned, one call per FVT.

NOT IN THE GATE, deliberately -- the gate must run offline (CLAUDE.md), and this asks mainnet.
It is the live sibling of `[6.2.18] <<CTR-01..07>>` and `[6.2.4] <<CTRW-01..04>>`, which assert
the identical invariant against the REPL fixture after every mutating operation.
"""
import base64, hashlib, json, sys, time, urllib.request

# ── THE NODE, AND WHY IT IS OVERRIDABLE ─────────────────────────────────────────────────────
#
# Added 2026-12-09. The mock-chain boundary test (`Deploy/PureV69/DEPLOY.md` Sec6) runs an
# isolated node restored from a live-database backup and given A DIFFERENT NETWORK NAME -- that
# rename IS the isolation, which is stronger than a firewall rule because the node cannot peer
# with mainnet even by accident. It mines on CPU to produce its own blocks.
#
# THE NETWORK NAME APPEARS TWICE AND BOTH MUST MOVE TOGETHER. It is a path segment --
# `/chainweb/0.0/<network>/chain/<c>/pact/api/v1/local` -- AND the `networkId` field inside the
# signed command. Change one and the node answers 404; change the other and it rejects the
# payload. A tool that parameterised only the host would fail against a renamed network in a way
# that looks like the contract is broken.
#
# DEFAULTS TO MAINNET, so every existing caller is unchanged. Override with `--node` / `--network`
# on the command line (argv is read here, matching the house style `DETAIL = "--detail" in
# sys.argv`) or with OURONET_NODE / OURONET_NETWORK in the environment.
#
# CHECKED: the CONTRACTS carry no network dependence at all -- the only occurrence of the string
# in `coin.pact` or `01_UNITY.pact` is a format message about allocations. So a rename cannot
# change what the code does, which is what makes it a safe isolation mechanism rather than a
# different test.
def _opt(flag, env, default):
    if flag in sys.argv and sys.argv.index(flag) + 1 < len(sys.argv):
        return sys.argv[sys.argv.index(flag) + 1]
    import os
    return os.environ.get(env, default)

NODE_BASE = _opt("--node",    "OURONET_NODE",    "https://node2.stoachain.com").rstrip("/")
NETWORK   = _opt("--network", "OURONET_NETWORK", "stoa")


def node_url(chain="0"):
    return (f"{NODE_BASE}/chainweb/0.0/{NETWORK}/chain/{chain}/pact/api/v1/local"
            "?signatureVerification=false&preflight=false")


NODE = node_url("0")       # kept: several tools import this name directly

def q(code, gas=150_000_000):
    cmd = json.dumps({"networkId": NETWORK, "payload": {"exec": {"data": {}, "code": code}},
                      "signers": [], "meta": {"gasLimit": gas, "chainId": "0", "gasPrice": 1e-8,
                      "sender": "", "ttl": 600, "creationTime": int(time.time()) - 60},
                      "nonce": str(time.time())}, separators=(",", ":"))
    dg = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    pl = json.dumps({"cmd": cmd, "hash": base64.urlsafe_b64encode(dg).decode().rstrip("="),
                     "sigs": []}).encode()
    r = urllib.request.Request(NODE, data=pl, headers={"Content-Type": "application/json"})
    res = json.load(urllib.request.urlopen(r, timeout=300)).get("result", {})
    return {"__ERR__": res.get("error", {}).get("message", "?")} if res.get("status") != "success" \
           else res["data"]

def val(x):
    if isinstance(x, dict):
        return x.get("decimal", x.get("int", x))
    return x


# ── POTS ARE READ AS EXACT DECIMALS, NEVER AS FLOATS ────────────────────────────────────────
#
# THE DEFECT, 2026-12-07, in this tool, found by the owner reading its own output against a
# token supply figure. Pots were `float(val(...))` printed as `{:>28.12f}`, so ANY residue below
# 1e-12 printed as `0.000000000000`. DPTF tokens carry up to 24 decimals.
#
# After a full eviction this tool reported "every lane 0.000000000000" on all 30 lanes and was
# used to claim the eviction closed every pot exactly. Read as exact decimals, 28 lanes were
# exactly zero and TWO carried `4.3e-23` and `4e-24` -- which together are the entire remaining
# supply of PVESTA. The claim was a formatting artefact, not a measurement.
#
# This is the same failure the whole V68 round was about, committed by the instrument built to
# watch for it: a check whose precision is coarser than the thing it checks cannot fail, and a
# check that cannot fail is not a check. `float` is also wrong for the SUM -- adding 24-decimal
# values in binary floating point loses digits regardless of how they are printed.
#
# So: Decimal throughout, and a pot is zero only if it is EXACTLY zero.
from decimal import Decimal


def dec(x):
    """A chain numeric as an exact `Decimal`. Pact sends decimals as strings for this reason."""
    v = val(x)
    return Decimal(str(v))


def fmt(d):
    """Full precision, and never scientific notation -- `4.3E-23` in a column of zeroes is
    exactly the thing a reader's eye skips over. `0` prints as a bare `0` so that genuinely
    empty lanes stay scannable."""
    if d == 0:
        return "0"
    return format(d, "f")

# PER-LANE DETAIL, `--detail`. The summary is the right default -- one line per FVT answers "is
# the invariant holding", which is the question this tool exists for. But the comparison that
# matters around an EVICTION is per LANE: a pot must reach exactly 0 and its `unclaimed-count`
# must reach 0 with it, and after the eviction the pot is gone, so there is nothing left to
# compare against unless it was captured first.
#
# The numbers were already being read -- `stored-unclaimed` / `derived-unclaimed` were fetched
# per lane and then summed away. Printing what is already on the wire costs nothing.
DETAIL = "--detail" in sys.argv


def main():
    # DERIVED FROM THE CHAIN, never a written-down list: a vault added after this was written
    # must still be watched, and a list in a tool is a list that goes stale.
    lanes = q('(let ((ks (keys ouronet-ns.RPS.FVT|T|RPS|Global))) '
              '(map (lambda (k:string) (at "fvt-id" (read ouronet-ns.RPS.FVT|T|RPS|Global k))) ks))')
    if isinstance(lanes, dict):
        print("FAILED to read lanes:", lanes["__ERR__"][:120]); return 2
    fvts = sorted(set(lanes))

    print(f"{'FVT':36s} {'lanes':>5s} {'coherent':>9s} {'unmirr':>7s} {'drift':>6s}  {'pot(sum)':>28s}")
    bad = []
    for f in fvts:
        code = f'''(let* ((f "{f}")(ps (ouronet-ns.RPS.URHC_BuildInjectScorePlans f))
   (ls (if (= 0 (length ps)) [] (at "reward-dptf-ids" (at 0 ps)))))
 (map (lambda (t:string) (let ((c (ouronet-ns.RPS.URHC_LaneCountersCoherent f t)))
   {{"t": t, "ok": (at "coherent" c), "un": (at "unmirrored" c), "dr": (at "mirror-drift" c)
    ,"pot": (ouronet-ns.RPS.UR_FVT-RG|AvailableRewards f t)
    ,"su": (at "stored-unclaimed" c), "du": (at "derived-unclaimed" c)}})) ls))'''
        r = q(code)
        if isinstance(r, dict):
            print(f"{f[:36]:36s}   ERR {r['__ERR__'][:50]}"); bad.append((f, "read failed")); continue
        if not r:
            print(f"{f[:36]:36s} {0:>5d}      (no lanes)"); continue
        ok = all(x["ok"] for x in r)
        un = sum(int(val(x["un"])) for x in r)
        dr = sum(int(val(x["dr"])) for x in r)
        pot = sum((dec(x["pot"]) for x in r), Decimal(0))
        # A lane whose pot is non-zero but too small to print at 12 places is the ONE case this
        # column used to lie about. Named, with its exact value, rather than rounded to zero.
        residue = [(x["t"], dec(x["pot"])) for x in r
                   if dec(x["pot"]) != 0 and abs(dec(x["pot"])) < Decimal("1e-12")]
        flag = "" if (ok and un == 0 and dr == 0) else "  <<< BROKEN"
        if flag:
            bad.append((f, f"coherent={ok} unmirrored={un} drift={dr}"))
        print(f"{f[:36]:36s} {len(r):>5d} {str(ok):>9s} {un:>7d} {dr:>6d}  "
              f"{fmt(pot):>28s}{flag}")
        for t, d in residue:
            print(f"{'':38s} RESIDUE {t[:28]:28s} {fmt(d)}  (non-zero, below 1e-12 -- it is in "
                  f"the live pot and the next inject's sweep takes it)")
        if DETAIL:
            for x in r:
                print(f"{'':38s} lane stored-uncl {int(val(x['su'])):>4d}  derived {int(val(x['du'])):>4d}"
                      f"  pot {fmt(dec(x['pot'])):>28s}  {x['t'][:24]}")

    print()
    if bad:
        print(f"WATCHDOG RED -- {len(bad)} FVT(s) no longer hold the invariant:")
        for f, why in bad:
            print(f"   {f}  --  {why}")
        print("\nThis is a DEFECT, not drift. Do not hand-repair the counter: find the write path")
        print("that bypassed XI_2|ReclassifyLeg, because a hand repair survives until the next inject.")
        return 1
    print(f"WATCHDOG GREEN -- {len(fvts)} FVT(s), every lane coherent, every leg mirrored, zero drift.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
