#!/usr/bin/env python3
"""UVV <-> UnifiedMiningIndex capture check: run BEFORE the link, and after every stake.

THE INVARIANT, stated by `02_SCORE.pact` itself at the sync site:

    UNITY.UR_UVV|VaultScore  ==  AQP-SCORE.total-deb-score(linked score)

"always -- and it starts equal, because a Score cannot be made critical unless its nzs-count
and deb total are both zero."

WHY IT HOLDS, and why that is worth checking rather than trusting: the sync is ABSOLUTE, not a
delta (`new-user-deb-score` is the post-write total), so a missed call is self-correcting on the
next one. A delta would be wrong for ever. And it cannot be bypassed -- `SCR|T|UserScore` has
exactly ONE writer (`WW_UserScore`), which has exactly ONE caller
(`XI_2|ApplySingularUserScoreDelta`), which is the function that fires `XB_UVV|Sync`.

So the two numbers can only diverge if something outside that chain writes, or if UNITY's own
arithmetic drifts. This script is what would notice.

Reads only -- Pythia dirty reads, no key, no cost. Chain 0, because `UEV_UVV|ChainZero` means
the vault exists nowhere else.
"""
import json, subprocess, sys

SCORE = "UnifiedMiningIndex-yyjX6W3vjtLJ"
URL = "https://pythia.ancientholdings.eu/stoachain/read"


def read(code):
    r = subprocess.run(
        ["curl", "-s", "-X", "POST", URL, "-H", "Sec-Fetch-Site: same-origin",
         "-d", json.dumps({"chainId": 0, "code": code})],
        capture_output=True, text=True)
    try:
        res = json.loads(r.stdout)["result"]
    except Exception:
        return None, "unreadable response"
    if res["status"] != "success":
        return None, str(res.get("error", {}).get("message", ""))[:160]
    return res["data"], None


def num(v):
    if isinstance(v, dict):
        return float(v.get("decimal", v.get("int", 0)))
    return float(v)


def main():
    print(f"UVV CAPTURE CHECK -- score {SCORE}\n")

    linked, err = read("(stoa-ns.UNITY.UR_UVV|ScoreId)")
    critical, _ = read(f'(stoa-ns.UNITY.UR_UVV|IzScoreCritical "{SCORE}")')
    if err:
        sys.exit(f"could not read UNITY: {err}")

    print(f"  UVV linked score   : {linked!r}")
    print(f"  score is critical  : {critical}")

    if not linked:
        # PRE-LINK. Report the four gates `AQP|A>MAKE-SCORE-CRITICAL` enforces, because the
        # useful answer before the link is "would it be accepted", not "is it consistent".
        cls, _ = read(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreClass "{SCORE}")')
        pool, _ = read(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreAqpoolLink "{SCORE}")')
        nzs, _ = read(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreNzsCount "{SCORE}")')
        deb, _ = read(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreTotalDebScore "{SCORE}")')
        gates = [("score-class == 1 (TRUE FUNGIBLE)", num(cls) == 1, cls),
                 ("employed by a pool (!= BAR)", pool != "|", pool),
                 ("nzs-count == 0 (no stakers)", num(nzs) == 0, nzs),
                 ("total-deb-score == 0.0", num(deb) == 0, deb)]
        print("\n  NOT LINKED YET. Gates on TS02-C3 AQP|A>MAKE-SCORE-CRITICAL:")
        for label, ok, raw in gates:
            print(f"    [{'PASS' if ok else 'FAIL'}] {label:<34} {json.dumps(raw)}")
        print("\n  " + ("ALL GATES PASS -- the link would be accepted"
                        if all(g[1] for g in gates) else "BLOCKED -- see FAIL above"))
        return

    # LINKED. The invariant is now the whole question.
    vault, _ = read("(stoa-ns.UNITY.UR_UVV|VaultScore)")
    total, _ = read(f'(ouronet-ns.AQP-SCORE.UR_SCR|ScoreTotalDebScore "{linked}")')
    audit, _ = read("(stoa-ns.UNITY.URH_UVV|ScoreAudit)")
    v, t = num(vault), num(total)
    print(f"\n  UNITY  vault-score       : {v}")
    print(f"  AQP    total-deb-score   : {t}")
    print(f"  drift                    : {v - t}")
    if audit:
        print(f"  UVV audit                : participants={audit.get('participants')} "
              f"drift={audit.get('drift')} stale-rows={audit.get('stale-rows')}")
    if v != t:
        sys.exit("\n  MISMATCH -- the vault and the score disagree. The sync is absolute, so a "
                 "single missed call self-corrects on the next stake; a PERSISTENT gap means "
                 "something wrote outside XI_2|ApplySingularUserScoreDelta.")
    print("\n  INVARIANT HOLDS -- vault-score == total-deb-score")


if __name__ == "__main__":
    main()
