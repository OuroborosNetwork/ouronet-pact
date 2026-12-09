#!/usr/bin/env python3
"""LIVE VAULT WATCHDOG -- ask the chain whether the two SIMPLE vaults' counters are exact.

WHY THIS EXISTS, AND WHY IT IS SEPARATE FROM `_countersweep.py`. That tool watches the AQP/RPS
PER-LEG counters -- many lanes, one invariant per lane. These are two SINGLE-ROW vaults with a
different shape and, crucially, two different CONSEQUENCES for the same kind of error:

    UVV  stoa-ns.UNITY   Unity Vesta Vault   a desync is a WRONG NUMBER ON A SCREEN
    URV  coin            UrStoa Vault        a desync MIS-PAYS, and the figure is the whole pot

That asymmetry is the whole point of the report, so it is printed next to every verdict rather
than left in a comment here. It comes from the dust design, not from the counters:

  * The UVV has NO dust. The undistributable remainder is computed where it arises and parked in
    `zombie-rewards` -- at injection (`effective - gained*score`) and again at payout (`exact -
    floor(exact)`) -- so `unity-supply` stays EXACTLY the sum of outstanding claims and the vault
    empties to zero. There is no sweep, so no payout reads a counter. `nzs-count` is
    observability only; UNITY's own source says so ("Nothing prices off it").

  * The URV LETS dust collect and sweeps it at the end. `URC_URV|ClaimableRewards` is:

        (if (and (= (UR_URV|VaultUnclaimedCount) 1) (> available 0.0))
            (UR_URV|VaultSupply)      ;; <-- the ENTIRE pot
            available)

    So `unclaimed-count` is not a statistic, it is a PRICE INPUT. It is maintained as a delta
    (`XI_URV|UpdateUnclaimedCount direction:bool`) across inject / stake / unstake / collect. If
    it ever reads 1 while two or more accounts are genuinely owed, the first of them to collect
    takes the whole vault supply. The tool therefore prints that supply as EXPOSURE -- the amount
    of real STOA standing behind the assumption that a delta counter is exact.

    (The `(> available 0.0)` conjunct is a real guard and worth knowing: it stops an account with
    no claim from triggering the branch. It does not bound the loss when the count is wrong about
    accounts that DO have one.)

WHAT MUST HOLD. Run it, let the chain do its normal work -- a coinbase inject, a stake, an
unstake, a collect, a Score sync -- and run it again. Nothing in these columns may move:

    UVV   drift 0          `vault-score` equals the summed LIVE weight of its own rows
          books-drift 0    `unity-supply` equals the summed EXACT claim of its own rows
          nzs 0            `nzs-count` equals the number of rows with live weight > 0
    URV   healthy TRUE     all three stored counters equal their recomputed values

`stale-rows` on the UVV is NOT a fault and is reported for information: a re-link retires rows
lazily, so a row holding a dead weight and a frozen claim is the design working. `UR_UVV|UserScore`
returning 0 for a behind-epoch row is what makes the single-write eject sound.

THE nzs CHECK IS THIS TOOL'S OWN, AND IT IS NOT REDUNDANT. `URH_UVV|ScoreAudit` compares
`vault-score` against live weight and `unity-supply` against claims -- it never looks at
`nzs-count`. So the one UVV counter a reader is most likely to WORRY about had no check on either
side of the chain boundary. It is derived here from `UVV|VaultUser` directly.

IT IS READ-ONLY and costs nothing: /local, unsigned, chain 0 (both vaults enforce chain zero).

NOT IN THE GATE, deliberately -- the gate must run offline (CLAUDE.md). It is the live sibling of
`unity-harness.repl`'s UVV assertions, which pin the identical invariants against the fixture.

NOT THE SAME CHECK AS `_uvvcheck.py`, and both are needed. That one is CROSS-MODULE -- does
UNITY's `vault-score` agree with AQP-SCORE's `total-deb-score`. This one is INTERNAL -- does each
vault agree with its OWN rows. A vault can satisfy either while failing the other: an absolute
sync keeps the two modules equal even if UNITY's own aggregate has drifted from the rows it
claims to summarise, and the URV is not in `_uvvcheck.py`'s scope at all.

    python3 REPL/tools/_vaultsweep.py            summary + verdict
    python3 REPL/tools/_vaultsweep.py --detail    per-account rows for whichever vault is red
"""
import sys

# ONE DEFINITION OF THE NODE AND OF THE NUMERIC DISCIPLINE, imported rather than copied.
# `_countersweep` guards its own `main()` behind `__name__`, so importing it runs nothing --
# and its `dec`/`fmt` carry the 2026-12-07 lesson that a float-formatted residue prints as
# zero, which is exactly how a vault with dust in it reports as empty.
sys.path.insert(0, __file__.rsplit("/", 1)[0])
from _countersweep import q, val, dec, fmt            # noqa: E402
from decimal import Decimal                            # noqa: E402

DETAIL = "--detail" in sys.argv


def i(x):
    """A chain integer. Pact sends these as `{"int": n}`."""
    return int(val(x))


def check_uvv():
    """UVV -- three invariants, and the nzs one is derived here because nothing else checks it."""
    audit = q('(stoa-ns.UNITY.URH_UVV|ScoreAudit)')
    if isinstance(audit, dict) and "__ERR__" in audit:
        return None, [f"UVV audit read failed: {audit['__ERR__'][:90]}"]
    nzs = q('(let ((ks (keys stoa-ns.UNITY.UVV|VaultUser)))'
            ' {"derived": (length (filter (lambda (k:string)'
            '   (> (stoa-ns.UNITY.UR_UVV|UserScore k) 0.0)) ks))'
            ' ,"stored": (at "nzs-count" (stoa-ns.UNITY.UR_UVV|Vault))})')
    if isinstance(nzs, dict) and "__ERR__" in nzs:
        return None, [f"UVV nzs read failed: {nzs['__ERR__'][:90]}"]

    drift, books = dec(audit["drift"]), dec(audit["books-drift"])
    stored, derived = i(nzs["stored"]), i(nzs["derived"])
    row = {
        "participants": i(audit["participants"]),
        "vault_score": dec(audit["vault-score"]),
        "live_weight": dec(audit["live-weight"]),
        "drift": drift,
        "claimable": dec(audit["claimable"]),
        "claims_exact": dec(audit["claims-exact"]),
        "books_drift": books,
        "stale_rows": i(audit["stale-rows"]),
        "nzs_stored": stored,
        "nzs_derived": derived,
        "nzs_drift": stored - derived,
    }
    faults = []
    if drift != 0:
        faults.append(f"vault-score drift {fmt(drift)} -- the denominator every payout "
                      f"divides by disagrees with the weights it represents")
    if books != 0:
        faults.append(f"books-drift {fmt(books)} -- unity-supply is not the sum of claims, "
                      f"so Unity is booked as owed that nobody can claim")
    if stored != derived:
        faults.append(f"nzs-count stored {stored} != derived {derived}")
    return row, faults


def check_urv():
    """URV -- the module recomputes all three counters itself; we also price the exposure."""
    audit = q('(coin.URC_URV|VaultCounterAudit)')
    if isinstance(audit, dict) and "__ERR__" in audit:
        return None, [f"URV audit read failed: {audit['__ERR__'][:90]}"]
    pot = q('(coin.UR_URV|VaultSupply)')
    if isinstance(pot, dict) and "__ERR__" in pot:
        return None, [f"URV supply read failed: {pot['__ERR__'][:90]}"]

    # `books-drift` arrived with the 2026-12-09 dust retirement. Read defensively: this tool is
    # also pointed at chains//nodes that may still be serving the previous module, and an audit
    # without the key is a stale deploy, not a crash.
    has_books = isinstance(audit, dict) and "books-drift" in audit
    row = {
        "rows": i(audit["rows"]),
        "nzs": (i(audit["stored-nzs"]), i(audit["true-nzs"])),
        "unclaimed": (i(audit["stored-unclaimed"]), i(audit["true-unclaimed"])),
        "dormant": (i(audit["stored-dormant"]), i(audit["true-dormant"])),
        "healthy": bool(val(audit["healthy"])),
        "exposure": dec(pot),
        "books_drift": dec(audit["books-drift"]) if has_books else None,
        "zombie": dec(audit["zombie-rewards"]) if has_books else None,
        "claims_exact": dec(audit["claims-exact"]) if has_books else None,
        "swept": has_books,
    }
    faults = []
    if has_books and row["books_drift"] != 0:
        faults.append(f"books-drift {fmt(row['books_drift'])} -- stoa-supply is not the sum of "
                      f"claims, so STOA is booked as owed that nobody can collect")
    for name in ("nzs", "unclaimed", "dormant"):
        s, t = row[name]
        if s != t:
            faults.append(f"{name}: stored {s} != true {t}")
    # The module's own verdict is the authority; disagreeing with it means this tool is wrong
    # about the vault's shape, which is worth saying out loud rather than silently trusting.
    if row["healthy"] != (not faults):
        faults.append(f"healthy={row['healthy']} contradicts the per-counter comparison "
                      f"-- the audit's shape changed and this tool needs updating")
    return row, faults


def main():
    reds = []

    print("=" * 94)
    print("UVV -- Unity Vesta Vault  (stoa-ns.UNITY)")
    print("=" * 94)
    uvv, uf = check_uvv()
    if uvv is None:
        for f in uf:
            print(f"  ERR {f}")
        reds.append(("UVV", "; ".join(uf)))
    else:
        print(f"  participants      {uvv['participants']:>6d}        stale-rows {uvv['stale_rows']:>6d}"
              f"   (stale is NOT a fault -- lazy retirement)")
        print(f"  vault-score       {fmt(uvv['vault_score']):>28s}")
        print(f"  live-weight       {fmt(uvv['live_weight']):>28s}")
        print(f"  drift             {fmt(uvv['drift']):>28s}   must be 0")
        print(f"  unity-supply      {fmt(uvv['claimable']):>28s}")
        print(f"  claims-exact      {fmt(uvv['claims_exact']):>28s}")
        print(f"  books-drift       {fmt(uvv['books_drift']):>28s}   must be 0")
        print(f"  nzs-count stored  {uvv['nzs_stored']:>6d}  derived {uvv['nzs_derived']:>6d}"
              f"   must agree  (checked ONLY here)")
        if uf:
            print("  <<< BROKEN")
            reds.append(("UVV", "; ".join(uf)))
        print("  consequence of a desync here: OBSERVABILITY ONLY -- the UVV has no dust sweep,")
        print("  so no payout reads a counter. Wrong number, not wrong money.")

    print()
    print("=" * 94)
    print("URV -- UrStoa Vault  (coin)")
    print("=" * 94)
    urv, rf = check_urv()
    if urv is None:
        for f in rf:
            print(f"  ERR {f}")
        reds.append(("URV", "; ".join(rf)))
    else:
        print(f"  rows              {urv['rows']:>6d}")
        for name in ("nzs", "unclaimed", "dormant"):
            s, t = urv[name]
            mark = "" if s == t else "   <<< BROKEN"
            print(f"  {name+'-count':17s} stored {s:>6d}  true {t:>6d}{mark}")
        print(f"  module verdict    healthy = {urv['healthy']}")
        if urv["swept"]:
            print(f"  claims-exact      {fmt(urv['claims_exact']):>28s}")
            print(f"  zombie-rewards    {fmt(urv['zombie']):>28s}   (held, not owed)")
            print(f"  books-drift       {fmt(urv['books_drift']):>28s}   must be 0")
            print(f"  vault holds       {fmt(urv['exposure']):>28s} STOA")
            print("  consequence of a counter desync here: OBSERVABILITY ONLY, as of the")
            print("  2026-12-09 dust retirement. The last-claimant sweep is gone, so no payout")
            print("  reads a counter -- `books-drift` is the figure that matters now.")
        else:
            print(f"  EXPOSURE          {fmt(urv['exposure']):>28s} STOA")
            print("  PRE-RETIREMENT MODULE -- the audit carries no `books-drift`, so this chain is")
            print("  still running the last-claimant sweep. A desync here MIS-PAYS:")
            print("  `URC_URV|ClaimableRewards` pays the WHOLE vault supply when unclaimed-count")
            print("  reads 1, so the figure above is what stands behind a delta counter.")
        if rf:
            reds.append(("URV", "; ".join(rf)))

    print()
    if reds:
        print(f"VAULT WATCHDOG RED -- {len(reds)} vault(s) no longer hold the invariant:")
        for v, why in reds:
            print(f"   {v}  --  {why}")
        print()
        print("This is a DEFECT, not drift. Do NOT hand-repair the counter: find the write path")
        print("that changed a weight or a claim without passing the choke point, because a hand")
        print("repair survives exactly until the next inject. For the URV, treat a non-zero")
        print("unclaimed-count drift as URGENT -- the exposure figure above is the loss bound.")
        return 1
    print("VAULT WATCHDOG GREEN -- UVV drift/books-drift/nzs all zero; URV all three counters exact.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
