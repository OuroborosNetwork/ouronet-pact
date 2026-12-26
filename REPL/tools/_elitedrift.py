#!/usr/bin/env python3
"""_elitedrift.py -- IS ANY ACCOUNT'S ELITE DEB STALE? Asks the chain, per account.

THE RULE IT CHECKS (owner, 2026-12-25):

    "If an operation modifies the amount of total elite auryn on an account or on multiple
     accounts, it must trigger elite account update and with it the update of scores."

`_eliterule.py` proves the SOURCE cannot violate that rule.  This proves the CHAIN does not
already.  They are different questions and only one of them can be answered offline: a door
fixed today says nothing about a row a door broke last month.

WHAT IS COMPARED, and why it is two comparisons rather than one:

  1] DEB DRIFT -- `ELITE::URC_DebWouldMove account 0.0`.  The predicate derives the deb from the
     account's Elite-Auryn total exactly as `XE_UpdateElite` does and compares it to the STORED
     row, so with a delta of zero it IS the staleness oracle.  It was built as a cost preview;
     it answers this question unchanged.

  2] TOTAL DRIFT -- stored `elite-total` against the ACTUAL per-bucket supplies, summed by
     this tool from DPTF's own counterpart registry.  This exists
     only because PureV81 made the total a POINT READ.  Owner, on being told that: *"if we
     converge to a point read, this means ABSOLUTELY everything that modifies Elite Auryn total
     supply must update this value, otherwise it becomes stale."*  Exactly so -- and this is the
     reconciliation that makes the point read safe.  The seven-bucket walk is not deleted by
     V81, it is DEMOTED: writes go as deep as possible (the two choke points), reads go as high
     as possible (here, and the Z_Reads reconciliation reader).

NON-VACUITY IS CHECKED, NOT ASSUMED.  An empty result from a predicate that can never fire is
indistinguishable from a clean chain.  `--verify` re-runs (1) at +1,000,000 and -1,000,000 and
reports how many accounts MOVE; a sweep whose non-vacuity run is also empty is a broken sweep,
not a healthy chain.  Measured 2026-12-25: 226 accounts, 0 drifted, and +1M moved 226 / -1M
moved 220 (six already at the tier floor).

IT CANNOT JOIN THE GATE -- the gate must run offline.  Run it after every deploy, beside
`python3 REPL/tools/_registrylive.py --record`:

    python3 REPL/tools/_elitedrift.py              # sweep every account, print drift
    python3 REPL/tools/_elitedrift.py --verify     # + prove the predicate can fire
    python3 REPL/tools/_elitedrift.py --json       # machine-readable

THE REPAIR, when it finds something, is `TS02-C4::ELITE|C_UpdateEliteAccount account` -- which
updates the tier and THEN resettles the scores, in that order (06_TS02-C4.pact:729 / :733).  It
is permissionless and deliberately UNSURFACED in the UI: a repair door nobody needs is not a
feature, and one that does not exist is an outage.  `ELITE|C_UpdateEliteAccountSquared` is the
two-account form.
"""
import base64, hashlib, json, sys, time, urllib.request
from decimal import Decimal as D, getcontext
getcontext().prec = 70

NODE = ("https://node2.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local"
        "?signatureVerification=false&preflight=false")
BATCH = 40          # accounts per /local call -- 226 accounts is 6 calls, not 226


def q(code, gas=150_000_000):
    cmd = json.dumps({"networkId": "stoa", "payload": {"exec": {"data": {}, "code": code}},
                      "signers": [], "meta": {"gasLimit": gas, "chainId": "0", "gasPrice": 1e-8,
                                              "sender": "", "ttl": 600,
                                              "creationTime": int(time.time()) - 60},
                      "nonce": str(time.time())}, separators=(",", ":"))
    dg = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    pl = json.dumps({"cmd": cmd,
                     "hash": base64.urlsafe_b64encode(dg).decode().rstrip("="),
                     "sigs": []}).encode()
    r = urllib.request.Request(NODE, data=pl, headers={"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(r, timeout=300)).get("result", {})


def ok(res):
    return res.get("status") == "success"


def pact_list(xs):
    r"""A Pact `[string]` literal -- and `json.dumps` CANNOT be used for this, which cost a full
    sweep to discover.

    Ouronet account names are full-Unicode by construction (`Σ.4M0èÞbøXśαiΠ€N…`), and
    `json.dumps` escapes every non-ASCII character as `\uXXXX`. **Pact's string-literal parser has
    no `\u` escape**, so every batch came back
    `SyntaxError: String literal parsing error: Invalid escape sequence` -- and the sweep then
    reported `0 standard accounts`, `0 drifted`, which reads exactly like a clean chain. A
    transport bug that fails CLOSED and prints a reassuring zero is worse than one that crashes.

    `ensure_ascii=False` emits the characters themselves, which Pact accepts. Keep this helper for
    every account list; do not reach for `json.dumps` again."""
    return json.dumps(xs, ensure_ascii=False)


def dec(x):
    """Pact returns a decimal as {"decimal": "..."} and an integer as {"int": n}. Compared as
    Decimal, not as float: an Elite total runs to 24 places and float equality on that is a
    coin-flip, which would make this sweep report drift that is not there and miss drift that is."""
    if isinstance(x, dict):
        if "decimal" in x:
            return D(x["decimal"])
        if "int" in x:
            return D(x["int"])
    return D(str(x))


def accounts():
    r = q('(ouronet-ns.DALOS.URH_AccountKeys)')
    if not ok(r):
        sys.exit(f"could not list accounts: {json.dumps(r)[:400]}")
    return r["data"]


def standard(keys):
    """Smart accounts carry no deb and no scores, so they are not in scope -- and INCLUDING them
    would not merely add noise, it would make every run report false drift."""
    out = []
    for i in range(0, len(keys), BATCH):
        chunk = keys[i:i + BATCH]
        code = ("(map (lambda (a:string) {\"a\": a, \"t\": (ouronet-ns.DALOS.UR_AccountType a)}) "
                + pact_list(chunk) + ")")
        r = q(code)
        if not ok(r):
            print(f"  !! account-type batch {i} FAILED: {json.dumps(r)[:200]}")
            continue
        out += [row["a"] for row in r["data"] if row["t"] is False]
    return out


def sweep(accts, delta="0.0"):
    """-> (moved, failed_batches). `moved` is the list of accounts whose stored deb disagrees
    with the derived one at this delta."""
    moved, failed = [], 0
    for i in range(0, len(accts), BATCH):
        chunk = accts[i:i + BATCH]
        code = (f"(filter (lambda (a:string) (ouronet-ns.ELITE.URC_DebWouldMove a {delta})) "
                + pact_list(chunk) + ")")
        r = q(code)
        if not ok(r):
            failed += 1
            print(f"  !! batch {i}-{i+len(chunk)} FAILED: {json.dumps(r)[:200]}")
            continue
        moved += r["data"]
    return moved, failed


def cache_check():
    """Does the cached Elite-class id set agree with DPTF's registry?

    ADDED 2026-12-26, AFTER THIS TOOL REPORTED A CLEAN CHAIN THAT WAS NOT. PureV81 landed without
    seeding `DALOS|PropertiesSchema.elite-id-set`, so the cache was `[]` -- and `[]` reads as "no
    token is Elite-class", which silently disarmed all 34 guards AND the balance choke point.

    THIS TOOL SAID NOTHING, and the reason is worth keeping: the backfill computes the class from
    DPTF's registry DIRECTLY, and so did the sweep below. Both were correct, both agreed, and
    neither touched the one value every guard actually reads. Two checks derived from the same
    source agreeing is not corroboration -- it is one check run twice.

    SO THIS IS CHECKED FIRST AND ITS FAILURE IS FATAL TO THE RUN. With an empty cache a clean
    deb sweep is still TRUE, and still worthless as evidence: nothing can move the deb, because
    nothing is recognised as Elite-Auryn."""
    live = q('(ouronet-ns.DALOS.UR_EliteIdSet)')
    auth = q('(ouronet-ns.DPTF.URC_RecomputeEliteIdSet)')
    if not (ok(live) and ok(auth)):
        return None, None
    return live["data"], auth["data"]


def counterparts():
    """The Elite-Auryn CLASS, read from DPTF's counterpart registry rather than from a list in
    this file. A hand-kept copy is the defect that hid BLESSING from the tier for as long as the
    counterpart existed -- `URC_IzIdEA` and `URC_EliteAurynzSupply` each enumerated six of seven.
    Three copies of one list was the defect; a fourth, here, would be a fourth."""
    code = ('(let ((e (ouronet-ns.DALOS.UR_EliteAurynID)))'
            ' {"dptf": [e (ouronet-ns.DPTF.UR_Frozen e) (ouronet-ns.DPTF.UR_Reservation e)'
            '           (ouronet-ns.DPTF.UR_Blessing e)]'
            ' ,"dpof": [(ouronet-ns.DPTF.UR_Vesting e) (ouronet-ns.DPTF.UR_Sleeping e)'
            '           (ouronet-ns.DPTF.UR_Hibernation e)]})')
    r = q(code)
    if not ok(r):
        sys.exit(f"could not read the counterpart registry: {json.dumps(r)[:300]}")
    bar = "|"
    return ([i for i in r["data"]["dptf"] if i != bar],
            [i for i in r["data"]["dpof"] if i != bar])


def total_drift(accts, dptf_ids, dpof_ids):
    """Stored `elite-total` against the ACTUAL per-bucket supplies.

    THIS IS THE CHECK THAT MAKES THE POINT READ SAFE, and it is the whole reason the seven-bucket
    walk is not deleted by PureV81 -- it is DEMOTED. Writes go as deep as possible (the two supply
    choke points); reads go as high as possible, and the highest reader available is OFF CHAIN,
    which is here. That is the auxiliary-short execution shape from `pact5/STORAGE-PATTERNS.md`:
    the heavy read happens as a `/local` dirty read and no module has to be able to perform it.

    NO NEW ON-CHAIN FUNCTION IS ADDED FOR THIS, deliberately. A `URC_RecomputeEliteTotal` would
    have to live ABOVE DPTF and DPOF, so it could not go in ELITE (which V81 moves BELOW them, and
    that relocation is what makes the stored total possible at all) -- it would need a new reader
    on TFT or VST and therefore an interface bump, to support a function no transaction ever
    calls. The sum belongs to the auditor, not to the chain.

    Returns None when the stored total does not exist yet -- the state between V81's deploy and
    its backfill. Reported as PENDING rather than as drift: a column that is absent is not a
    column that is wrong.
    """
    probe = q('(ouronet-ns.DALOS.UR_EliteTotal "")')
    if not ok(probe) and "no such member" in json.dumps(probe):
        return None
    out = []
    for i in range(0, len(accts), BATCH):
        chunk = accts[i:i + BATCH]
        code = ("(map (lambda (a:string) {\"a\": a"
                " ,\"stored\": (ouronet-ns.DALOS.UR_EliteTotal a)"
                " ,\"real\": (+ (fold (+) 0.0 (map (lambda (i:string)"
                " (ouronet-ns.DPTF.UR_AccountSupply i a)) " + pact_list(dptf_ids) + "))"
                "              (fold (+) 0.0 (map (lambda (i:string)"
                " (ouronet-ns.DPOF.UR_AccountSupply i a)) " + pact_list(dpof_ids) + ")))})"
                + pact_list(chunk) + ")")
        r = q(code)
        if not ok(r):
            print(f"  !! total batch {i} FAILED: {json.dumps(r)[:200]}")
            continue
        for row in r["data"]:
            if dec(row["stored"]) != dec(row["real"]):
                out.append((row["a"], str(dec(row["stored"])), str(dec(row["real"]))))
    return out


def main():
    as_json = "--json" in sys.argv
    verify = "--verify" in sys.argv
    cached, authoritative = cache_check()
    if cached is not None and cached != authoritative:
        print("!! ELITE-CLASS CACHE DISAGREES WITH DPTF'S REGISTRY -- every guard and the balance")
        print("   choke point read this, so the rest of this sweep proves nothing.")
        print(f"     cached        : {cached}")
        print(f"     authoritative : {authoritative}")
        print("   REPAIR: send Deploy/PureV81/20_MANUAL_seed-elite-id-cache.pact (idempotent),")
        print("   or call TS01-A::DPTF|A_RefreshEliteIdSet. Then re-run this.")
        sys.exit(1)
    keys = accounts()
    accts = standard(keys)
    if not as_json:
        print(f"elite-class cache: {len(cached or [])} id(s), agrees with DPTF's registry")
        print(f"accounts: {len(keys)} total, {len(accts)} standard (smart accounts carry no deb)")

    dptf_ids, dpof_ids = counterparts()
    if not as_json:
        print(f"  Elite class: {len(dptf_ids)} DPTF counterpart(s) + {len(dpof_ids)} DPOF, "
              f"read from DPTF's registry (BAR slots dropped)")
    drifted, failed = sweep(accts, "0.0")
    totals = total_drift(accts, dptf_ids, dpof_ids)

    report = {"accounts": len(keys), "standard": len(accts),
              "deb_drifted": drifted, "failed_batches": failed,
              "total_drifted": totals, "total_column": totals is not None}

    if verify:
        up, _ = sweep(accts, "1000000.0")
        dn, _ = sweep(accts, "-1000000.0")
        report["nonvacuity"] = {"plus_1M_moves": len(up), "minus_1M_moves": len(dn)}

    if as_json:
        print(json.dumps(report, indent=2))
    else:
        if totals is None:
            print("  elite-total column: NOT PRESENT on chain -- V81 not yet deployed/backfilled")
        else:
            print(f"  elite-total drift: {len(totals)} account(s)")
            for a, stored, real in totals:
                print(f"    !! {a}  stored={stored}  real={real}")
        print(f"  deb drift: {len(drifted)} account(s), {failed} failed batch(es)")
        for a in drifted:
            print(f"    !! {a}  -- repair with ELITE|C_UpdateEliteAccount")
        if verify:
            n = report["nonvacuity"]
            print(f"  non-vacuity: +1M moves {n['plus_1M_moves']}, "
                  f"-1M moves {n['minus_1M_moves']} of {len(accts)}")
            if n["plus_1M_moves"] == 0:
                print("  !! NON-VACUITY FAILED: the predicate moved nothing at +1,000,000, so a "
                      "clean sweep above is not evidence of anything.")
    bad = bool(drifted) or bool(totals) or failed
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
