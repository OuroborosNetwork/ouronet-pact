#!/usr/bin/env python3
"""_elitebackfill.py -- emit PureV81's `elite-total` backfill FROM THE CHAIN.

WHY A BACKFILL IS OWED AT ALL. V81 adds `elite-total` to `DALOS|AccountSchemaV2` -- the
per-account Elite-Auryn running total that `DPTF::XI_UpdateBalance` and
`DPOF::XI_UpdateAccountSupply` maintain from then on. `UR_EliteTotal` answers 0.0 for a row that
predates the column, which is RIGHT for an account that has never held Elite-Auryn and WRONG for
one that does -- and the first movement on a wrong row computes `0 + delta` and stores it as the
whole truth.

WHY IT IS A TOP-LEVEL BLOCK AND NOT A MODULE FUNCTION. StoicSyntax 7.24, owner ruling:
*"We never use modules for fixup transactions, we use `if` or `let` blocks or separate similar
non-module constructions."* Pact can never remove a definition from a deployed module, so a
one-time repair added to one is permanent dead surface on every chain it lives on -- and DALOS is
the worst place in the system to spend headroom. An `A_BackfillEliteTotal` WAS written on DALOS
and TS01-A on 2026-12-25; `_fixupcanon.py` refused it the same day.

WHY THE TOTALS ARE COMPUTED HERE AND PASSED IN AS LITERALS. DALOS deploys at 01; the seven buckets
live in DPTF at 05 and DPOF at 06. No module below them can sum what it is storing, so the sum
cannot happen on chain at all. It happens as a `/local` dirty read instead and the result is
emitted as explicit writes -- the AUXILIARY-SHORT execution shape from
`OuronetInformational/pact5/STORAGE-PATTERNS.md` (owner ruling 2026-12-21:
*"`select` and `keys` were never meant to be used transactionally."*).

WHAT IT WRITES, AND WHY `update` RATHER THAN `write`. One `update` per account that holds a
non-zero total, plus `XE_UpdateElite` so the tier is derived from the value written rather than
left behind it. `update` because every one of these rows already exists -- a `write` would
silently create a bare row for a misspelled account instead of failing, and a row is not
something this step has any business creating.

AN ACCOUNT ABSENT FROM THE OUTPUT HOLDS ZERO, which the column's default already says. Emitting
`0.0` for 200-odd accounts would be 200 writes that change nothing and 200 chances to be wrong.

THE SWEEP AND THE SEND MUST NOT BE SEPARATED BY A MOVEMENT, and this is not theoretical. Two
measurements of the native supply a few hours apart on 2026-12-26 read
`474464.82` and `474543.030070345605544020503451` -- 78.21 Elite-Auryn moved while this tool was
being written. Generate under administrative pause, or generate immediately before sending, and
re-run `_elitedrift.py` afterwards -- which is the check that would notice.

CONSERVATION IS CHECKED BEFORE ANYTHING IS EMITTED, and the tool REFUSES on a mismatch. The sum of
the per-account totals must equal the sum of the three live supplies, exactly. If it does not,
either the sweep missed an account or a batch failed silently -- and a backfill built on a partial
sweep writes a confidently wrong number to the rows it did see while leaving the rest at 0.0,
which is worse than not running it. Measured when the check was added: 223 of 239 accounts,
`475143.030070345605544020503451`, against supplies summing to the same figure to the last
decimal place. Equality at 24 places is not a coincidence; it is the evidence.

    python3 REPL/tools/_elitebackfill.py            # print the transaction to stdout
    python3 REPL/tools/_elitebackfill.py --write     # write it into the round folder
"""
import io
import json
import os
import sys
import time
from decimal import Decimal as D

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import _elitedrift as ed                                      # noqa: E402  -- q/ok/dec/pact_list

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "Deploy", "PureV81", "17_MANUAL_backfill-elite-totals.pact")
BATCH = 40


def totals():
    """-> [(account, total)] for every account holding a non-zero Elite-Auryn total.

    SMART ACCOUNTS ARE INCLUDED. They carry no deb -- `XE_UpdateElite` skips them -- but they DO
    carry Elite-Auryn: 1,125.22 of the live supply sits on them. Leaving their totals at 0.0 would
    make `_elitedrift.py` report drift the backfill had itself caused, on every sweep, forever."""
    dptf_ids, dpof_ids = ed.counterparts()
    keys = ed.accounts()
    out = []
    for i in range(0, len(keys), BATCH):
        chunk = keys[i:i + BATCH]
        code = ("(map (lambda (a:string) {\"a\": a"
                " ,\"t\": (+ (fold (+) 0.0 (map (lambda (i:string)"
                " (ouronet-ns.DPTF.UR_AccountSupply i a)) " + ed.pact_list(dptf_ids) + "))"
                "            (fold (+) 0.0 (map (lambda (i:string)"
                " (ouronet-ns.DPOF.UR_AccountSupply i a)) " + ed.pact_list(dpof_ids) + ")))})"
                + ed.pact_list(chunk) + ")")
        r = ed.q(code)
        if not ed.ok(r):
            sys.exit(f"backfill sweep FAILED at batch {i}: {json.dumps(r)[:300]}\n"
                     f"A PARTIAL SWEEP MUST NOT BE EMITTED -- a missing account is a row left at "
                     f"0.0 that holds something, which is the exact defect this step repairs.")
        for row in r["data"]:
            t = ed.dec(row["t"])
            if t != 0:
                out.append((row["a"], t))
    return sorted(out, key=lambda x: -x[1]), len(keys), dptf_ids, dpof_ids


def supplies(dptf_ids, dpof_ids):
    """-> (total, [(id, supply)]) read straight from the token modules."""
    parts = []
    for i in dptf_ids:
        r = ed.q(f'(ouronet-ns.DPTF.UR_Supply "{i}")')
        if not ed.ok(r):
            sys.exit(f"could not read DPTF supply for {i}: {json.dumps(r)[:200]}")
        parts.append((i, ed.dec(r["data"])))
    for i in dpof_ids:
        r = ed.q(f'(ouronet-ns.DPOF.UR_Supply "{i}")')
        if not ed.ok(r):
            sys.exit(f"could not read DPOF supply for {i}: {json.dumps(r)[:200]}")
        parts.append((i, ed.dec(r["data"])))
    return sum(p for _i, p in parts), parts


def emit():
    rows, n_acct, dptf_ids, dpof_ids = totals()
    total = sum(t for _a, t in rows)
    sup_total, sup_parts = supplies(dptf_ids, dpof_ids)
    if total != sup_total:
        sys.exit(
            "CONSERVATION FAILED -- refusing to emit.\n"
            f"  per-account sum : {total}\n"
            f"  supply sum      : {sup_total}\n"
            f"  difference      : {total - sup_total}\n"
            "  parts: " + ", ".join(f"{i}={p}" for i, p in sup_parts) + "\n"
            "A backfill built on a partial sweep writes a confidently wrong number to the rows it\n"
            "did see and leaves the rest at 0.0, which is worse than not running it. Either an\n"
            "account was missed, a batch failed, or the chain moved mid-sweep -- re-run.")
    body = io.StringIO()
    w = body.write
    w(";; ---------------------------------------------------------------------------\n")
    w(";; PureV81 · STEP 17 · BACKFILL `elite-total`\n")
    w(";;\n")
    w(f";; GENERATED by REPL/tools/_elitebackfill.py FROM THE CHAIN, swept "
      f"{time.strftime('%Y-%m-%d %H:%M')} UTC.\n")
    w(";; Do not hand-edit: the only thing that makes these literals correct is that nothing\n")
    w(";; wrote an Elite-Auryn balance between the sweep and the send.\n")
    w(";;\n")
    w(";; WHAT IS OWED AND WHY. V81 adds `elite-total` to `DALOS|AccountSchemaV2`. The column is\n")
    w(";; maintained from then on by the two per-account balance choke points, but a row that\n")
    w(";; predates it reads 0.0 -- correct for an account that never held Elite-Auryn, WRONG for\n")
    w(";; one that does, and the first movement on a wrong row stores `0 + delta` as the truth.\n")
    w(";;\n")
    w(";; A TOP-LEVEL BLOCK, NOT A MODULE FUNCTION -- StoicSyntax 7.24. Pact cannot remove a\n")
    w(";; definition from a deployed module, so a one-time repair placed on one is permanent dead\n")
    w(";; surface, and DALOS is the worst place in the system to spend headroom.\n")
    w(";;\n")
    w(";; THE SUM CANNOT HAPPEN ON CHAIN. DALOS deploys at 01; the seven buckets live in DPTF at\n")
    w(";; 05 and DPOF at 06, so no module below them can sum what it stores. It is a `/local`\n")
    w(";; dirty read instead -- the auxiliary-short shape from `pact5/STORAGE-PATTERNS.md`.\n")
    w(";;\n")
    w(f";; SCAN: {n_acct} account(s) examined, {len(rows)} hold a non-zero total, "
      f"{total} Elite-Auryn in all.\n")
    w(";; CONSERVATION: that figure equals the sum of the live supplies EXACTLY --\n")
    for i, p in sup_parts:
        w(f";;     {i} = {p}\n")
    w(";; The generator refuses to emit on any mismatch: a partial sweep would write a\n")
    w(";; confidently wrong number to the rows it saw and leave the rest at 0.0.\n")
    w(f";; Counterparts summed: {len(dptf_ids)} DPTF {dptf_ids} + {len(dpof_ids)} DPOF {dpof_ids}\n")
    w(";; (read from DPTF's own registry, BAR slots dropped -- never from a list in the tool).\n")
    w(";;\n")
    w(";; AN ACCOUNT ABSENT FROM THIS FILE HOLDS ZERO, which the column's default already says.\n")
    w(";; SMART ACCOUNTS ARE PRESENT: they carry no deb but they do carry Elite-Auryn, and leaving\n")
    w(";; them at 0.0 would make `_elitedrift.py` report drift this step had itself caused.\n")
    w(";;\n")
    w(";; `update`, NOT `write`: every row below already exists. A `write` would silently create a\n")
    w(";; bare row for a misspelled account instead of failing.\n")
    w(";;\n")
    w(";; ORDER: AFTER the transaction that deploys DALOS, and BEFORE anything that moves\n")
    w(";; Elite-Auryn. `XE_UpdateElite` is called per account so the tier is derived from the\n")
    w(";; value written rather than left behind it.\n")
    w(";;\n")
    w(";; VERIFY AFTERWARDS with `python3 REPL/tools/_elitedrift.py --verify`. It recomputes the\n")
    w(";; same seven-bucket sum and compares; a clean sweep there is the evidence this worked, and\n")
    w(";; its non-vacuity run is the evidence the sweep itself can still fail.\n")
    w(";; ---------------------------------------------------------------------------\n\n")
    w('(namespace "ouronet-ns")\n\n')
    w("(acquire-module-admin ouronet-ns.DALOS)\n\n")
    for a, t in rows:
        w(f'(update ouronet-ns.DALOS.DALOS|AccountTable "{a}"\n')
        w(f'    {{"elite-total" : {t}}})\n')
    w("\n;; THE TIER, DERIVED FROM WHAT WAS JUST WRITTEN. `XE_UpdateElite` skips smart accounts\n")
    w(";; itself, so the list does not have to.\n")
    for a, _t in rows:
        w(f'(ouronet-ns.DALOS.XE_UpdateElite "{a}" (ouronet-ns.DALOS.UR_EliteTotal "{a}"))\n')
    return body.getvalue(), rows, total


def main():
    text, rows, total = emit()
    if "--write" in sys.argv:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        io.open(OUT, "w", encoding="utf8").write(text)
        print(f"elite backfill: wrote {os.path.relpath(OUT, ROOT)} -- "
              f"{len(rows)} account(s), {total} Elite-Auryn, {len(text):,} bytes")
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
