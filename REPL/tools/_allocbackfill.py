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
import glob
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


# THE SIZE CHARGE IS SEVENTH-POWER, AND THIS FILE IS WHY THAT MATTERS HERE.
# StoaChain charges  gas_size(S) ~= 95_225 * (S_KB / 256) ** 7  for transaction bytes. Emitted as
# ONE transaction the backfill measured 367,227 B, which is
#
#     SIZE CHARGE ALONE: 1,008,124 gas  --  half the 2,000,000 block limit, before a single
#                                           one of the 576 writes has executed.
#
# Split four ways it is 62 gas EACH. That is not a tuning difference, it is 16,000x, and it is
# the consequence CLAUDE.md already records: "small transactions are nearly free and merging them
# is expensive ... minimise sigma size^7, not file count". This tool was written without applying
# it, and the payload is irreducible -- 17% of those bytes are the row KEYS (Ouronet smart-account
# addresses, multi-byte UTF-8, ~290 B each) and the 50-slot padding is required by
# `UC_ListToDebAllocation`, which indexes to element 49.
#
# SPLITTING IS SAFE HERE FOR A REASON THE HEADER ALREADY STATES. Every write is independent and
# keyed by account, order does not matter, and a partially-applied backfill leaves some accounts
# allocated and others not -- which is exactly the condition the file is written to tolerate: "an
# account absent from this file simply has no allocation ... the failure mode of a missed row is a
# visibly smaller score, not a wrong divisor." A backfill that cannot be sent at all is strictly
# worse than one applied over four transactions.
CHUNK_BYTES = 96_000


def _head(n, total, swept, ndeb, nboost):
    return [
        ";; ---------------------------------------------------------------------------",
        f";; PureV80 · STEP 12b · BACKFILL THE ALLOCATION TABLES · PART {n} OF {total}",
        ";;",
        ";; GENERATED by REPL/tools/_allocbackfill.py FROM THE CHAIN. Do not hand-edit: the",
        ";; only thing that makes these literals correct is that nothing was written between",
        ";; the sweep that produced them and the send.",
        f";; Swept {swept}.",
        ";;",
        f";; SENT AS {total} TRANSACTIONS, IN ANY ORDER, because the size charge is seventh-power:",
        ";; the whole backfill as one transaction costs ~1,008,124 gas in size charges alone --",
        ";; half a block, before any write executes -- and split it is ~62 gas each. Every write",
        ";; below is independent and keyed by account, so order does not matter and a part that",
        ";; lands without its siblings is not a broken state.",
        ";;",
        ";; A PURE BACKFILL -- it takes nothing from anyone. The generator refuses to emit if any",
        f";; holder is over either cap, so reaching these files at all is the evidence that every",
        ";; allocation fits inside what that account already had. Scan totals:",
        f";;   {ndeb} DEB account(s), {nboost} (account, class) boost pair(s), 0 over either cap.",
        ";;",
        ";; An account absent from these files simply has no allocation, which reads as",
        ";; `DEB applies to nothing` -- unboosted, never mis-boosted. The failure mode of a",
        ";; missed row is a visibly smaller score, not a wrong divisor.",
        ";; ---------------------------------------------------------------------------",
        "",
        '(namespace "ouronet-ns")',
        "",
        "(acquire-module-admin ouronet-ns.AQP-SCORE)",
        "",
    ]


def emit(path, deb, boost, caps, bar):
    swept = time.strftime("%Y-%m-%d %H:%M UTC", time.gmtime())

    # one (comment, form) pair per row, so a chunk boundary can never fall inside a form
    rows = []
    for a in sorted(deb):
        slots = (deb[a] + [bar] * 50)[:50]
        rows.append("(write ouronet-ns.AQP-SCORE.SCR|T|DebAllocation " + q(a) + "\n"
                    "    (ouronet-ns.AQP-SCORE.UC_ListToDebAllocation ["
                    + " ".join(q(s) for s in slots) + "]))")
    ndeb_forms = len(rows)
    for (a, c) in sorted(boost):
        slots = (boost[(a, c)] + [bar] * 7)[:7]
        rows.append("(write ouronet-ns.AQP-SCORE.SCR|T|BoostAllocation "
                    "(ouronet-ns.AQP-SCORE.UCk_BoostAllocation " + q(a) + " " + q(c) + ")\n"
                    "    (ouronet-ns.AQP-SCORE.UC_ListToBoostAllocation ["
                    + " ".join(q(s) for s in slots) + "]))")

    # pack greedily to CHUNK_BYTES, measured in BYTES not characters -- the keys are multi-byte
    chunks, cur, cur_b = [], [], 0
    for r in rows:
        rb = len(r.encode("utf-8")) + 1
        if cur and cur_b + rb > CHUNK_BYTES:
            chunks.append(cur); cur, cur_b = [], 0
        cur.append(r); cur_b += rb
    if cur:
        chunks.append(cur)

    base, ext = os.path.splitext(path)
    total = len(chunks)
    written = []
    for n, body in enumerate(chunks, 1):
        L = _head(n, total, swept, len(deb), len(boost))
        L += body
        L.append("")
        out = f"{base}_{n:02d}of{total:02d}{ext}" if total > 1 else path
        open(out, "w", encoding="utf-8").write("\n".join(L) + "\n")
        written.append((out, len(body), len("\n".join(L).encode("utf-8"))))

    print(f"\nwrote {total} transaction(s)  ({len(deb)} DEB rows, {len(boost)} boost rows)")
    worst = 0
    for out, nrows, nbytes in written:
        g = 95_225 * (nbytes / 1024 / 256) ** 7
        worst = max(worst, g)
        print(f"   {os.path.relpath(out, ROOT):<62} {nrows:>4} row(s)  "
              f"{nbytes:>7,} B  size-charge ~{g:>9,.0f} gas")
    print(f"   worst size charge ~{worst:,.0f} gas of the 2,000,000 block limit "
          f"({worst/2_000_000:.2%})")


# WHAT REPLACES THE ADMINISTRATIVE PAUSE, and it is not as good -- it is just honest about the
# gap. The pause made the window between the sweep and the send EMPTY. Without it the window is
# real, and the specific hazard is narrow and worth stating exactly:
#
#   `WW_DebAllocation` is a WHOLE-ROW `write` (upsert), while `XI_AutoAllocateDeb` is ADDITIVE and
#   never evicts. So if an account stakes between step 11 (tables created) and 12b (this backfill),
#   auto-population writes their new entity into the first free slot -- and then the backfill
#   OVERWRITES that row with the older snapshot, silently dropping the entity it just gained.
#
# The consequence is bounded and in the benign direction: that one entity is not DEB-boosted until
# the account next touches it, which is the same condition the file header already calls
# acceptable ("a visibly smaller score, not a wrong divisor"). It is NOT self-healing, because
# auto-population only fires on a stake delta -- the repair is `AQP-SCR|C_SetDebSlot`, which exists
# for exactly this.
#
# `--verify` re-sweeps and diffs against what the files actually contain, so the question "did
# anything move since I generated this" has an answer instead of an assumption. Run it immediately
# before sending. It is the same ~10-minute sweep, so it is a real cost and not a formality.
def verify(path, deb, boost, bar):
    base, ext = os.path.splitext(path)
    files = sorted(glob.glob(f"{base}_*of*{ext}")) or ([path] if os.path.exists(path) else [])
    if not files:
        print(f"\nVERIFY: no emitted backfill found at {path} (or {base}_NNofNN{ext}).")
        return 1

    import re as _re
    f_deb, f_boost = {}, {}
    for f in files:
        txt = open(f, encoding="utf-8").read()
        for m in _re.finditer(
                r'\(write ouronet-ns\.AQP-SCORE\.SCR\|T\|DebAllocation "((?:[^"\\]|\\.)*)"\s*\n'
                r'\s*\(ouronet-ns\.AQP-SCORE\.UC_ListToDebAllocation \[([^\]]*)\]\)\)', txt):
            f_deb[m.group(1)] = [x for x in _re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(2))
                                 if x != bar]
        for m in _re.finditer(
                r'\(write ouronet-ns\.AQP-SCORE\.SCR\|T\|BoostAllocation '
                r'\(ouronet-ns\.AQP-SCORE\.UCk_BoostAllocation "((?:[^"\\]|\\.)*)" '
                r'"((?:[^"\\]|\\.)*)"\)\s*\n'
                r'\s*\(ouronet-ns\.AQP-SCORE\.UC_ListToBoostAllocation \[([^\]]*)\]\)\)', txt):
            f_boost[(m.group(1), m.group(2))] = [
                x for x in _re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(3)) if x != bar]

    print(f"\nVERIFY -- {len(files)} file(s): {len(f_deb)} DEB row(s), {len(f_boost)} boost row(s)")

    live_deb = {a: [x for x in v if x != bar] for a, v in deb.items()}
    live_boost = {k: [x for x in v if x != bar] for k, v in boost.items()}

    def diff(live, filed, label):
        added = sorted(set(live) - set(filed))
        removed = sorted(set(filed) - set(live))
        changed = sorted(k for k in set(live) & set(filed) if live[k] != filed[k])
        print(f"  {label:<8} in chain not in files: {len(added):>4}   "
              f"in files not in chain: {len(removed):>4}   contents differ: {len(changed):>4}")
        for k in (added[:5] + removed[:5] + changed[:5]):
            who = k if isinstance(k, str) else " / ".join(k)
            print(f"      {who[:72]}")
        return added, removed, changed

    da, dr, dc = diff(live_deb, f_deb, "DEB")
    ba, br, bc = diff(live_boost, f_boost, "BOOST")
    drift = len(da) + len(dr) + len(dc) + len(ba) + len(br) + len(bc)
    if drift == 0:
        print("\nVERIFY: CLEAN -- the chain still matches the emitted backfill exactly.")
        print("Send now. Every minute between this check and the send is window the pause")
        print("would have closed, so do not re-plan the round in between.")
        return 0
    print(f"\nVERIFY: {drift} row(s) DRIFTED since the sweep.")
    print("The backfill is a WHOLE-ROW write, so sending it now would overwrite the drifted rows")
    print("with the older snapshot. REGENERATE with --emit before sending -- that is cheap and is")
    print("the whole reason this check exists.")
    return 1


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--scan", action="store_true")
    ap.add_argument("--emit")
    ap.add_argument("--verify")
    a = ap.parse_args()
    if not (a.scan or a.emit or a.verify):
        print(__doc__)
        return 0
    deb, boost, caps, bar = sweep()
    over_deb, over_b = report(deb, boost, caps)
    if a.verify:
        return verify(a.verify, deb, boost, bar)
    if a.emit:
        if over_deb or over_b:
            print("\nREFUSING to emit: at least one holder is over a cap, so this would be a")
            print("REDUCTION, not a backfill. Decide what those holders keep before generating.")
            return 1
        emit(a.emit, deb, boost, caps, bar)
    return 0


if __name__ == "__main__":
    sys.exit(main())
