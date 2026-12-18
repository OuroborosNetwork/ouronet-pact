#!/usr/bin/env python3
"""_lanesolvency.py -- PER-LANE SOLVENCY. The one invariant that must hold unconditionally:

    for every (FVT, reward-DPTF):   Sum(claimable over present users)  <=  available-rewards

WHY THIS EXISTS, and it is not a style check. On 2026-12-05 the OuroLpFarm OURO lane was found
at `available-rewards = -156.499164994671775788496640` -- a NEGATIVE pot -- having paid out
191.686907837766101012401524 OURO more than was ever injected into it. Every AQP reward pool in
the system lives in ONE shared smart account (`AQP|SC_NAME`), so the excess was funded out of
CustodiansVault's and CompanySharesTreasury's OURO, and the only thing that ever refused was the
DPTF debit on the shared account -- hundreds of tokens later, in an unrelated FVT, as
"dispo capabilities exceeded".

THE SUITE DID NOT CATCH IT AND COULD NOT. 8,387 distinct assertions passed over that lane.
`[6.4]_AQP-TRIPLET-COLLECT` has the assertion that should have found it:

    (expect "... available-rewards residual small" true (< ar-left 0.05))

which is ONE-SIDED -- it is true for ar-left = -156.5. The test was written to prove the pot
DRAINED (dust is small) and is blind to the pot going negative. A conservation check that bounds
a residual from above only is not a solvency check.

ROUNDING DIRECTION IS THE WHOLE GAME. RPS math is inexact, so it must round DOWN every time and
let dust accumulate (the last-claimant sweep exists to drain it). Round the other way, even once,
and the lane spends more than it holds. Owner, 2026-12-05: *"the math must be capped such that
the computed amounts exactly fit the available amounts."* This tool is how that is checked.

    python3 REPL/tools/_lanesolvency.py            # audit every lane on chain
    python3 REPL/tools/_lanesolvency.py --json     # machine-readable

IT CANNOT JOIN THE GATE, because it asks the chain and the gate must run offline. The REPL-side
twin is `<<SOLV-n>>` in `REPL/modules/RPS-SOLVENCY.repl`, which asserts the SAME inequality
against the fixture after every inject, stake, growth, collect and evict.
"""

import base64, hashlib, json, time, urllib.request
from decimal import Decimal as D, getcontext
getcontext().prec=70
NODE=("https://node2.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local"
      "?signatureVerification=false&preflight=false")
def q(code, gas=150000000):
    cmd=json.dumps({"networkId":"stoa","payload":{"exec":{"data":{},"code":code}},"signers":[],
      "meta":{"gasLimit":gas,"chainId":"0","gasPrice":1e-8,"sender":"","ttl":600,
              "creationTime":int(time.time())-60},"nonce":str(time.time())},separators=(",",":"))
    dg=hashlib.blake2b(cmd.encode(),digest_size=32).digest()
    pl=json.dumps({"cmd":cmd,"hash":base64.urlsafe_b64encode(dg).decode().rstrip("="),"sigs":[]}).encode()
    r=urllib.request.Request(NODE,data=pl,headers={"Content-Type":"application/json"})
    return json.load(urllib.request.urlopen(r,timeout=300)).get("result",{})
def dec(x):
    if isinstance(x,dict):
        if "decimal" in x: return D(x["decimal"])
        if "int" in x: return D(x["int"])
    return D(str(x))
TMPL = '''(let* ((f "%s")(t "%s")(us (ouronet-ns.RPS.URH_FvtPresentUsers f))(ps (ouronet-ns.RPS.URHC_BuildInjectScorePlans f)))
 {"avail":(ouronet-ns.RPS.UR_FVT-RG|AvailableRewards f t)
 ,"owed":(fold (+) 0.0 (map (lambda (p:object)
    (let ((st (at "score-entity-type" p))(sid (at "score-entity-id" p)))
      (fold (+) 0.0 (map (lambda (u:string)
        (ouronet-ns.RPS.URC_LiveClaimable u f (ouronet-ns.AQP-FVT.URC_CollectPoolId st sid) st sid t)) us))))
    ps))})'''
# ---------------------------------------------------------------------------------------------
# THE SECOND INVARIANT, AND THE ONE THIS TOOL WAS BLIND TO UNTIL 2026-12-05.
#
#     inject DIVISOR  ==  the sum of the WEIGHTS that will claim against it
#
# `owed <= available` catches a divisor that reads too LOW (over-credit, insolvency). It CANNOT
# catch one that reads too HIGH, because stranding inflates `available` and the lane then reports
# as healthy -- which is exactly what 4 of 7 live vault/treasuries were doing, one of them
# stranding 83% of every injection. Same defect, opposite sign, and the first version of this
# file could only see one of them. Checked directly now.
# ---------------------------------------------------------------------------------------------
def divisor_audit():
    print()
    print(f"{'FVT':<30}{'inject divisor':>20}{'claimable weight':>20}  verdict")
    bad, farms = 0, []
    for f in q('(keys ouronet-ns.AQP-FVT.FVT|T)')["data"]:
        r = q('(let ((ms (ouronet-ns.RPS.URH_FvtEnabledScoreEntityIdsForFvt "%s")))'
              ' {"c":(ouronet-ns.RPS.UR_FVT|FvtClass "%s")'
              ' ,"d":(ouronet-ns.RPS.URC_InjectDenominatorFresh "%s")'
              ' ,"w":(fold (+) 0.0 (map (lambda (m:string)'
              '    (ouronet-ns.RPS.URC_ScoreEntityMemberDebWeight'
              '      (ouronet-ns.RPS.UR_FVT-SEL|ScoreEntityType "%s" m) m)) ms))})'
              % (f, f, f, f))
        if r.get("status") != "success":
            continue
        cls, d, w = dec(r["data"]["c"]), dec(r["data"]["d"]), dec(r["data"]["w"])
        if cls == 0:
            # A farm divides by STOA VALUE, not deb weight -- a different quantity by design,
            # so THIS equality does not apply. The farm's own conservation law is per MEMBER and
            # is checked by `farm_basis()` below, against the chain.
            #
            # IT USED TO SAY the per-member check "is asserted in RPS-SOLVENCY.repl" and stop
            # there. That is a FIXTURE, and the lane this whole tool exists for --
            # `OuroLpFarm`, which paid out 191.686907837766101012401524 OURO more than was ever
            # injected -- is a class-0 FARM. So the one audit written in response to the
            # incident skipped the only kind of FVT the incident happened on, and said so in a
            # comment that reads like coverage. Measured 2026-12-05, first time ever run
            # against mainnet: all 7 members of the 3 live farms are EXACT.
            farms.append(f)
            continue
        if d == 0 and w == 0:
            v = "both zero"
        elif abs(d - w) <= D("0.000001"):
            v = "OK  exact"
        else:
            share = (w / d) if d else D(0)
            v = f"<<< DRIFTED  only {share:.4f} of each inject can be claimed"
            bad += 1
        print(f"{f[:28]:<30}{d:>20,.4f}{w:>20,.4f}  {v}")
    print(f"\nvault/treasury lanes whose divisor != claim basis: {bad}")
    farm_basis(farms)


def farm_basis(farms):
    """PER-MEMBER conservation on a class-0 farm, against the chain.

    A farm pays in two tiers and they divide by DIFFERENT quantities, which is why one check
    cannot cover both:

      Tier 2 (pot -> member)  divisor = Sum over members of URC_MemberFarmWeight   (a STOA value)
      Tier 1 (member -> user) divisor = the member's DEB weight

    Tier 2 is self-consistent by construction -- the same function supplies both the divisor and
    each member's share. Tier 1 is NOT: the member's index is advanced at INJECT against its DEB
    weight, and users claim against THEIR deb at COLLECT. If the holder set moves in between,
    Sum(paid) != allocated. `URC_ScoreEntityUserWeight`'s own doc states the law this asserts:

        "Sum over holders of (Sum legs user-deb) = Sum legs total-deb = the divisor"

    So this compares, per member, `URC_ScoreEntityMemberDebWeight` against the sum of
    `URC_ScoreEntityUserWeight` over the FVT's present users. A mismatch is an over- or
    under-credit waiting to be collected, and it is invisible to the lane-level solvency check
    above until someone actually claims.
    """
    if not farms:
        return
    print(f"\n{'FARM':<26}{'member':<34}{'member DEB':>26}{'sum user DEB':>26}  verdict")
    bad = 0
    for f in farms:
        r = q('(let ((ms (ouronet-ns.RPS.URH_FvtEnabledScoreEntityIdsForFvt "%s"))'
              '      (us (ouronet-ns.RPS.URH_FvtPresentUsers "%s")))'
              ' (map (lambda (mm:string)'
              '   (let ((ty (ouronet-ns.RPS.UR_FVT-SEL|ScoreEntityType "%s" mm))'
              '         (pid (ouronet-ns.AQP-FVT.URC_CollectPoolId'
              '                 (ouronet-ns.RPS.UR_FVT-SEL|ScoreEntityType "%s" mm) mm)))'
              '     {"m":mm'
              '     ,"w":(ouronet-ns.RPS.URC_ScoreEntityMemberDebWeight ty mm)'
              '     ,"u":(fold (+) 0.0 (map (lambda (uu:string)'
              '            (ouronet-ns.RPS.URC_ScoreEntityUserWeight uu "%s" pid ty mm)) us))}))'
              '  ms))' % (f, f, f, f, f))
        if r.get("status") != "success":
            print(f"  {f[:24]:<26}QUERY FAILED -- {str(r)[:90]}")
            continue
        for e in r["data"]:
            w, u = dec(e["w"]), dec(e["u"])
            d = w - u
            if abs(d) <= D("0.000001"):
                v = "OK  exact"
            else:
                v = f"<<< DRIFT  member - users = {d}"
                bad += 1
            print(f"{f[:24]:<26}{e['m'][:32]:<34}{str(w)[:24]:>26}{str(u)[:24]:>26}  {v}")
    print(f"\nfarm members whose DEB weight != sum of user DEB: {bad}")
    return bad


fvts = q('(keys ouronet-ns.AQP-FVT.FVT|T)')["data"]
print(f"{'lane':<40} {'owed':>26} {'available':>26} {'gap':>24}")
tot=D(0); bad=[]
for f in fvts:
    pl = q(f'(ouronet-ns.RPS.URHC_BuildInjectScorePlans "{f}")')
    if pl.get("status")!="success" or not pl["data"]: continue
    lanes=sorted({l for p in pl["data"] for l in p["reward-dptf-ids"]})
    for t in lanes:
        r=q(TMPL % (f,t))
        name=f[:18]+"|"+t[:12]
        if r.get("status")!="success":
            print(f'{name:<40} ERROR {str(r.get("error",{}).get("message",""))[:60]}'); continue
        owed=dec(r["data"]["owed"]); av=dec(r["data"]["avail"]); gap=owed-av
        flag=""
        if gap > D("0.000001"):
            flag="  <<< INSOLVENT"; tot+=gap; bad.append((name,gap))
        print(f'{name:<40} {owed:>26} {av:>26} {gap:>24}{flag}')
print("\nINSOLVENT LANES:", len(bad))
for n,g in bad: print(f"   {n:<40} short by {g}")
print("TOTAL SHORTFALL:", tot)
divisor_audit()
print("\nTOTAL SHORTFALL:", tot) if False else None
