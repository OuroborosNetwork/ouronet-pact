#!/usr/bin/env python3
"""_allocbackfill.py -- generate PureV80's allocation backfill FROM THE CHAIN.

    python3 REPL/tools/_allocbackfill.py --scan            # read-only; report what exists
    python3 REPL/tools/_allocbackfill.py --emit <file>     # write the backfill transaction

RUN THIS UNDER ADMINISTRATIVE PAUSE, IMMEDIATELY BEFORE SENDING. It reads the chain and emits
explicit writes; anything staked between the read and the send is a row the backfill does not
know about. Under pause that window is empty, which is the only reason a generated backfill is
safe at all.

WHY THE BACKFILL IS GENERATED AND NOT DERIVED ON CHAIN
------------------------------------------------------
`SCR|T|UserScore` is keyed `<account> | <pool-id> | <score-id>` -- a TRIPLE with no enumerator,
and there cannot be a cheap one. That is the same fact the whole V80 design rests on: it is why
"which rows does this user have" could never be answered inside a transaction, and why staleness
had to be made impossible rather than detected. So the sweep happens off chain, as a `/local`
dirty read, and its result is emitted as literal writes.

The account's rows are reconstructed FROM THE OTHER SIDE, exactly as `O-UI-FOURTEEN` documents:

    every pool  ->  URC_PoolActiveScoreIds(pool)  ->  URH_SCR|ScoreHolderAccounts(pool, score)

which yields (account, pool, score) for every score row that exists.

WHAT IT ALLOCATES, AND WHAT IT DELIBERATELY DOES NOT
-----------------------------------------------------
For each account it allocates the ENTITIES it holds -- a triplet counted ONCE, by its triplet-id
(`UR_SCR|ScoreTripletId`), because the cap is on entities and a triplet is one.

* DEB slots, in first-free order, up to `1 + small Elite tier`.
* BOOST slots, per boost class, up to 7.

It does NOT invent an order. Slots are filled in the order the sweep encounters them, which is
pool order then score order -- deterministic, re-runnable, and identical between the `--scan` that
reports and the `--emit` that writes. A holder who wants a different arrangement changes it with
`AQP-SCR|C_SetDebSlot` afterwards; that entrypoint exists for exactly this.

MEASURED BEFORE THE DESIGN WAS ACCEPTED (2026-12-23, mainnet): nobody is over either cap.

    DEB      220 accounts, max 8 positions held, allowances 5..48   ->  0 over
    BOOSTER  354 (account,class) pairs, max 4 entities              ->  0 over

So this is a pure backfill: it takes nothing away from anyone. `--scan` re-asserts that before
emitting, and REFUSES if it has stopped being true -- because a backfill that silently drops a
holder's boost is the one outcome worse than not running it.
"""
import argparse
import base64
import collections
import hashlib
import json
import os
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
NODE = ("https://node2.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local"
        "?preflight=false&signatureVerification=false")


def call(code, gas=150_000_000):
    cmd = json.dumps({"networkId": "stoa",
                      "payload": {"exec": {"data": {}, "code": code}}, "signers": [],
                      "meta": {"gasLimit": gas, "chainId": "0", "gasPrice": 1e-8, "sender": "",
                               "ttl": 600, "creationTime": int(time.time()) - 60},
                      "nonce": str(time.time())}, separators=(",", ":"))
    digest = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    payload = json.dumps({"cmd": cmd,
                          "hash": base64.urlsafe_b64encode(digest).decode().rstrip("="),
                          "sigs": []}).encode()
    req = urllib.request.Request(NODE, data=payload,
                                 headers={"Content-Type": "application/json"})
    res = json.load(urllib.request.urlopen(req, timeout=180)).get("result", {})
    if res.get("status") != "success":
        raise SystemExit(f"chain read failed: {str(res.get('error', {}).get('message',''))[:200]}"
                         f"\n  code: {code[:120]}")
    return res["data"]


def q(s):
    return json.dumps(s, ensure_ascii=False)


def sweep():
    """-> (per-account entity lists, per-(account,class) entity lists, tier capacities)."""
    pools = call('(ouronet-ns.AQP-POOL.URH_AQP|AllPoolIds)')
    # `BAR` IS A defconst, NOT A FUNCTION. Written as a call this aborts with
    # `Cannot apply value to a non-closure`, which is how it failed the first time it was run
    # against the chain -- the tool had never been exercised past its own argument parsing.
    # Reference it bare; `UtilityCoreV2::CT_Bar` is the function form if one is ever needed.
    bar = call('ouronet-ns.AQP-SCORE.BAR')
    pairs = []
    for p in pools:
        for s in call(f'(ouronet-ns.AQP-POOL.URC_PoolActiveScoreIds {q(p)})'):
            pairs.append((p, s))

    deb, boost = collections.defaultdict(list), collections.defaultdict(list)
    for p, s in pairs:
        deb_on = call(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreDebBoost {q(s)})') is True
        bcl = call(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreBoostClassLink {q(s)})')
        bcl = None if (not bcl or bcl in (bar, "|")) else bcl
        if not deb_on and not bcl:
            continue
        trip = call(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreTripletId {q(s)})')
        entity = s if (not trip or trip in (bar, "|")) else trip
        for h in call(f'(ouronet-ns.AQP-SCORE.URH_SCR|ScoreHolderAccounts {q(p)} {q(s)})'):
            if deb_on and entity not in deb[h]:
                deb[h].append(entity)
            if bcl and entity not in boost[(h, bcl)]:
                boost[(h, bcl)].append(entity)

    caps = {}
    for a in deb:
        e = call(f'(ouronet-ns.DALOS.UR_Elite {q(a)})')
        major, _, minor = str(e.get("tier", "0.1")).partition(".")
        major, minor = int(major or 0), int(minor or 0)
        caps[a] = 1 if major < 1 else 1 + (major - 1) * 7 + minor
    return deb, boost, caps, bar


def report(deb, boost, caps):
    over_deb = [(a, len(v), caps[a]) for a, v in deb.items() if len(v) > caps[a]]
    over_b = [(k, len(v)) for k, v in boost.items() if len(v) > 7]
    print(f"DEB      {len(deb)} account(s), max {max((len(v) for v in deb.values()), default=0)} "
          f"entit(ies) held, allowances "
          f"{min(caps.values(), default=0)}..{max(caps.values(), default=0)}")
    print(f"BOOSTER  {len(boost)} (account,class) pair(s), "
          f"max {max((len(v) for v in boost.values()), default=0)} entit(ies)")
    print(f"\nOVER THE DEB ALLOWANCE : {len(over_deb)}")
    for a, n, c in over_deb[:10]:
        print(f"    holds {n}, tier allows {c}  --  {a[:40]}")
    print(f"OVER THE BOOSTER CAP   : {len(over_b)}")
    for (a, c), n in over_b[:10]:
        print(f"    holds {n} in class {c[:34]}  --  {a[:30]}")
    return over_deb, over_b


def emit(path, deb, boost, caps, bar):
    L = []
    L.append(";; ---------------------------------------------------------------------------")
    L.append(";; PureV80 · STEP 12b · BACKFILL THE ALLOCATION TABLES")
    L.append(";;")
    L.append(";; GENERATED by REPL/tools/_allocbackfill.py FROM THE CHAIN, under administrative")
    L.append(";; pause. Do not hand-edit: the only thing that makes these literals correct is")
    L.append(";; that nothing was written between the sweep that produced them and the send.")
    L.append(f";; Swept {time.strftime('%Y-%m-%d %H:%M UTC', time.gmtime())}.")
    L.append(";;")
    L.append(";; A PURE BACKFILL -- it takes nothing from anyone. The generator refuses to emit")
    L.append(";; if any holder is over either cap, so reaching this file at all is the evidence")
    L.append(";; that every allocation below fits inside what that account already had.")
    L.append(";;")
    L.append(";; An account absent from this file simply has no allocation, which reads as")
    L.append(";; `DEB applies to nothing` -- unboosted, never mis-boosted. The failure mode of a")
    L.append(";; missed row is a visibly smaller score, not a wrong divisor.")
    L.append(";; ---------------------------------------------------------------------------")
    L.append("")
    L.append('(namespace "ouronet-ns")')
    L.append("")
    L.append("(acquire-module-admin ouronet-ns.AQP-SCORE)")
    L.append("")
    L.append(f";;1] DEB ALLOCATIONS -- {len(deb)} account(s)")
    for a in sorted(deb):
        slots = (deb[a] + [bar] * 50)[:50]
        L.append(f"(write ouronet-ns.AQP-SCORE.SCR|T|DebAllocation {q(a)}")
        L.append(f"    (ouronet-ns.AQP-SCORE.UC_ListToDebAllocation [{' '.join(q(s) for s in slots)}]))")
    L.append("")
    L.append(f";;2] BOOSTER ALLOCATIONS -- {len(boost)} (account, class) pair(s)")
    for (a, c) in sorted(boost):
        slots = (boost[(a, c)] + [bar] * 7)[:7]
        L.append(f"(write ouronet-ns.AQP-SCORE.SCR|T|BoostAllocation "
                 f"(ouronet-ns.AQP-SCORE.UCk_BoostAllocation {q(a)} {q(c)})")
        L.append(f"    (ouronet-ns.AQP-SCORE.UC_ListToBoostAllocation [{' '.join(q(s) for s in slots)}]))")
    open(path, "w", encoding="utf-8").write("\n".join(L) + "\n")
    print(f"\nwrote {path}  ({len(deb)} DEB rows, {len(boost)} boost rows)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--scan", action="store_true")
    ap.add_argument("--emit")
    a = ap.parse_args()
    if not (a.scan or a.emit):
        print(__doc__)
        return 0
    deb, boost, caps, bar = sweep()
    over_deb, over_b = report(deb, boost, caps)
    if a.emit:
        if over_deb or over_b:
            print("\nREFUSING to emit: at least one holder is over a cap, so this would be a")
            print("REDUCTION, not a backfill. Decide what those holders keep before generating.")
            return 1
        emit(a.emit, deb, boost, caps, bar)
    return 0


if __name__ == "__main__":
    sys.exit(main())
