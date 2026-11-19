#!/usr/bin/env python3
r"""_unityderive.py -- WHICH of `coin`'s definitions UNITY carries, and which it must not.

    python3 REPL/tools/_unityderive.py        print the classification

UNITY is `coin` minus UrStoa minus the gas station minus the chain-level privileges, plus its own
block-indexed emission and the Vesta Vault. This file IS that subtraction, written down, so the
derivation can be re-read and argued with instead of being a thing that happened once.

THE CLASSIFICATION IS NOT BY REGEX ALONE, and that is the lesson here. A first pass keyed on
`URV|` carried 145 definitions across and the module would not load: the UrStoa TOKEN surface is
spelled `UR|` / `UR_UR|` / `C_UR|`, which that pattern never matched, and two vault readers named
`URC_URV|...` escaped a `\bURV\|` word boundary because the preceding `_` is itself a word
character. Names lie; references do not. So after classifying by name this CLOSES over
references, iterating to a fixpoint -- any kept definition that calls a dropped one is itself
dropped. That took 145 down to 90 and turned a failing load into a clean one.
"""
import io,os,re
# RESOLVE OWN PATH. This read `"00_StoaSandbox/coin.pact"` relative to the CWD, so it worked from
# the repo root and nowhere else -- the failure `_toolpaths.py` exists to catch.
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = io.open(os.path.join(ROOT, "00_StoaSandbox", "coin.pact"),
              encoding="utf8").read().split("\n")
defs=[]
for i,l in enumerate(src):
    m=re.match(r'^    \((def\w+)\s+([^\s():]+)', l)
    if m: defs.append((i,m.group(1),m.group(2)))
defs.append((len(src),None,None))

ALREADY = {"STOA|MasterOne","STOA|MasterTwo","STOA|MasterThree","STOA|MasterFour",
           "STOA|MasterFive","STOA|MasterSix","STOA|MasterSeven","GOVERNANCE","GOV|STOA_MASTERS",
           "SECURE"}
# Unity is NOT the gas token: STOA is. No fund-tx, no buy-gas, no gas price machinery.
GAS = {"GAS","gas-only","gas-guard","fund-tx","buy-gas","redeem-gas","GENESIS-MIN-GAS-PRICE",
       "MAX-GAS-PRICE","GAS-PRICE-INTERVAL","UC_MinimumGasPriceANU","UC_MinimumGasPriceSTOA"}
# Chain-level privileges that belong to `coin` alone. UNITY has no coinbase -- `coin` calls INTO
# it, gated by IMC -- and no allocations/remediation.
CHAIN = {"COINBASE","GENESIS","REMEDIATE","RELEASE_ALLOCATION","remediate",
         "create-allocation-account","release-allocation","XM_InitialMint",
         "GENESIS-SUPPLY","GENESIS-TIME","BPD"}
# STOA's emission is wall-clock and chain-count immune; Unity's is BLOCK-INDEXED and already
# written (HANDOFF Sec1.2, "do not fix it back"). URC_Emissions is ADAPTED, not inherited.
STOAEMIT = {"UC_YearZeroBlocks","UC_YearDays","UC_YearEmission","UC_GetYear",
            "URC_YearEmission","URC_GetStoaYear","URC_Emissions"}

kept=[]; dropped={}
for k in range(len(defs)-1):
    i,kind,name = defs[k]; j=defs[k+1][0]
    body="\n".join(src[i:j])
    why=None
    if re.search(r'\bURV\|', name+body) or re.search(r'UrStoa|ur-stoic|UrStoic', name+body):
        why="urstoa-vault"
    elif re.match(r'^(UR\||UR_UR\||C_UR\||X_UR\||CAP_UR\||URSTOA_|URGENESIS-|USV$)', name):
        why="urstoa-token"
    elif name in GAS:      why="gas (STOA only)"
    elif name in CHAIN:    why="chain-level (coin only)"
    elif name in STOAEMIT: why="stoa emission (Unity is block-indexed)"
    elif name in ALREADY:  why="already in UNITY"
    if why: dropped.setdefault(why,[]).append(name)
    else:   kept.append((kind,name,body))
# CLOSURE. Classifying by name alone is not enough: a KEPT definition that calls a DROPPED one
# does not fail the classifier, it fails the LOAD -- which is how `URC_URV|ClaimableRewards` and
# `URC_AvailableRewards` got through (their `URC_URV|` prefix defeats a `\bURV\|` word boundary,
# because the preceding `_` is itself a word character). Iterate to a fixpoint instead.
dropped_names = {n for v in dropped.values() for n in v}
_kept = {n:(k,b) for k,n,b in kept}
while True:
    out=[]
    for n,(k,b) in _kept.items():
        for d in dropped_names:
            if d in ("SECURE","GOVERNANCE"): continue
            if re.search(r'(?<![A-Za-z0-9|_>\-])'+re.escape(d)+r'(?![A-Za-z0-9|_>\-])', b):
                out.append(n); break
    if not out: break
    for n in out: dropped_names.add(n); del _kept[n]
    dropped.setdefault("closure (calls dropped code)",[]).extend(out)
kept = [(k,n,b) for n,(k,b) in _kept.items()]

if __name__=="__main__":
    print(f"KEEP {len(kept)}   DROP {sum(len(v) for v in dropped.values())}")
    for why,names in sorted(dropped.items()):
        print(f"\n  {why}  ({len(names)})")
        print("    " + " ".join(names))
