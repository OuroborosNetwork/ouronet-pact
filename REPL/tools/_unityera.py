#!/usr/bin/env python3
"""_unityera.py -- sum EVERY block of a full Unity Era, exactly, and check the totals close.

    python3 REPL/tools/_unityera.py --verify     the exhaustive sum (~6 min, single core)
    python3 REPL/tools/_unityera.py --record     --verify, then write Audit/UNITY-ERA-SUM.md

NOT IN THE GATE, deliberately: six minutes is too slow for a run that happens on every change,
and the thing it checks cannot drift on its own -- the curve is constants and a closed form, and
`_unityemission.py --check` already proves the Pact matches the reference. This is the deeper,
rarer check: that the curve's FLOORED output sums to the number the tokenomics promises.

WHY IT IS AFFORDABLE AT ALL, which is the point worth keeping.

The original construction materialises an 823,543-element sequence and walks it; summing a full
Era that way is the 16 GB text file this project already has. The closed form does not: `locate`
runs ONCE PER SEGMENT (823,543 descents), and the 637 blocks inside a segment are then plain
arithmetic on values the descent already produced. So an exhaustive Era sum is 5.6 minutes and no
disk at all. An exhaustive check that is cheap gets run; one that needs 16 GB gets skipped.

WHAT IT MEASURES, and why the answer is not zero.

Every block floors to 12 decimals (owner: STOA is scarcer and carries 12; 24 for Unity would be
absurd). A sum of floors is not the floor of a sum, so 524,596,891 blocks each shedding up to
1e-12 land the Era SHORT. Measured exhaustively:

    ERA_EMISSION target   99999500000000
    exact (untruncated)   99999499999999.9999999999999999999999991283391217173581310687
    floored to 12dp       99999499999999.999737702212
    target - floored      0.000262297788          <- UNITY|ERA-DUST

Two things make that figure usable rather than merely interesting. It is **exactly representable
at 12 decimals**, so paying it adds no new rounding; and the curve **repeats identically every
Era**, so one constant closes every Era for ever. `UC_UnityEraDust` pays it on the Era's last
block, which makes each Era exactly 99,999,500,000,000 and -- with the 500,000,000 seed --
exactly 10^14.

The untruncated sum is itself 8.7e-25 under target. That is the REFERENCE's own residue, not
ours, and it is far below 12 decimals, so flooring absorbs it entirely.
"""
import importlib.util
import io
import os
import sys
import time
from decimal import Decimal as D, Context, setcontext, ROUND_DOWN

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
_WS = os.path.dirname(os.path.dirname(os.path.dirname(ROOT)))
REF = os.path.join(_WS, "AncientClients", "StoicEngine", "tools", "unity_emission.py")
MODULE = os.path.join(ROOT, "0_Stoa", "unity", "01_UNITY.pact")
RECORD = os.path.join(ROOT, "Audit", "records", "UNITY-ERA-SUM.md")
PLACES = 12


def load_reference():
    if not os.path.exists(REF):
        sys.exit(f"_unityera: the oracle is not on this machine\n  expected: {REF}")
    spec = importlib.util.spec_from_file_location("unity_emission", REF)
    mod = importlib.util.module_from_spec(spec)
    sys.argv = [sys.argv[0]]
    spec.loader.exec_module(mod)
    return mod


def era_end_to_end(ue, dust, seed, chains, dust_block, seed_at_start):
    """THE WHOLE CONTRACT, over every block of an Era: emission + residue + seed, then the split.

    This is the check the owner asked for -- not "does the curve sum" but "does what the module
    ACTUALLY PAYS sum", through the differenced split, across all 524,596,891 blocks. It mirrors
    `UC_UnityBlockTotal` and `URC_Emissions` line for line rather than re-deriving them, so a
    divergence between this and the Pact is a real divergence and not two different ideas of the
    same arithmetic."""
    setcontext(Context(prec=60))
    Q = D(10) ** -PLACES
    BA, BH, AR = ue.BASE_AREA, ue.BASE_HEIGHT, ue.AREA_RATIO
    tot = chain_tot = stake_tot = D(0)
    failures = 0
    for s in range(ue.SEGMENTS):
        letter, h = ue.locate(s)
        c, d, _ = ue.WEDGE[letter]
        peak = ue.PEAK[letter]
        for p in range(637):
            b = s * 637 + p + 1
            if p < c - 1:
                wv = BA + p * BH
            elif p == c - 1:
                wv = peak
            else:
                wv = BA + d + (636 - p) * BH
            em = (D(100) + AR * (h + wv)).quantize(Q, rounding=ROUND_DOWN)
            # The Era seed is paid at an Era's FIRST block, except Era 1 whose seed is the
            # genesis mint at block 0 (owner, 2026-11-19). Within one Era this loop covers
            # blocks 1..ERA, so for Era 1 the seed never fires -- which is correct, and is why
            # the total below is the CURVE alone plus the residue.
            blk = em + (dust if b == dust_block else D(0)) \
                      + (seed if (seed_at_start and b == 1) else D(0))
            per = (blk * D("0.10") / chains).quantize(Q, rounding=ROUND_DOWN)
            stake = blk - per * chains
            if per * chains + stake != blk:
                failures += 1
            tot += blk
            chain_tot += per * chains
            stake_tot += stake
    return tot, chain_tot, stake_tot, failures


def era_sums(ue):
    """(untruncated, floored) totals over every block of one Era.

    prec=60 rather than the reference's 120: the largest intermediate is ~1e5 and we need 12
    decimals out, so 60 significant digits is ~40 more than required and twice the speed. The
    untruncated total is cross-checked against `segment_total`, which is an INDEPENDENT closed
    form (it integrates a wedge's area rather than summing its 637 values) -- so the two agreeing
    is evidence, not a tautology."""
    setcontext(Context(prec=60))
    Q = D(10) ** -PLACES
    BA, BH, AR = ue.BASE_AREA, ue.BASE_HEIGHT, ue.AREA_RATIO
    exact = D(0)
    floored = D(0)
    for s in range(ue.SEGMENTS):
        letter, h = ue.locate(s)
        c, d, _ = ue.WEDGE[letter]
        peak = ue.PEAK[letter]
        exact += ue.segment_total(s)
        for p in range(637):
            if p < c - 1:
                wv = BA + p * BH
            elif p == c - 1:
                wv = peak
            else:
                wv = BA + d + (636 - p) * BH
            floored += (D(100) + AR * (h + wv)).quantize(Q, rounding=ROUND_DOWN)
    return exact, floored


def pact_int(name):
    """An integer constant as the module declares it."""
    import re
    txt = io.open(MODULE, encoding="utf8").read()
    m = re.search(r'\(defconst\s+' + re.escape(name) + r':integer\s+(\d+)\)', txt)
    return D(m.group(1)) if m else None


def pact_constant(name):
    """What the module actually declares, so the check compares code to measurement."""
    import re
    txt = io.open(MODULE, encoding="utf8").read()
    m = re.search(r'\(defconst\s+' + re.escape(name) + r':decimal\s+([0-9.]+)\)', txt)
    return D(m.group(1)) if m else None


def main():
    want_record = "--record" in sys.argv
    if not (want_record or "--verify" in sys.argv):
        print(__doc__)
        return 0
    ue = load_reference()
    t0 = time.time()
    exact, floored = era_sums(ue)
    mins = (time.time() - t0) / 60
    target = ue.ERA_EMISSION
    dust = target - floored
    declared = pact_constant("UNITY|ERA-DUST")

    lines = [
        f"blocks summed          : {ue.SEGMENTS * 637:,}",
        f"wall                   : {mins:.1f} min",
        f"ERA_EMISSION target    : {target}",
        f"exact (untruncated)    : {exact}",
        f"floored to {PLACES}dp        : {floored}",
        f"target - exact         : {target - exact}   (the REFERENCE's own residue)",
        f"target - floored       : {dust}   <- UNITY|ERA-DUST",
        f"UNITY|ERA-DUST in Pact : {declared}",
        f"floored + dust == target : {floored + dust == target}",
        f"premine + era == 1e14    : {ue.PREMINE + target == D(10) ** 14}",
    ]
    print("\n".join(lines))
    # THE END-TO-END PASS. The sums above prove the CURVE closes; this proves what the module
    # PAYS closes -- residue, seed and the differenced split included, every block.
    print("\nend-to-end (emission + residue + seed, through the split)...")
    T = D(10) ** 14
    # THE DUST BLOCK IS READ FROM THE MODULE, not assumed. It moved from the Era's last block
    # to the TIP on 2026-11-19 (the camel is symmetric at its tails, so a residue parked on the
    # last block is indistinguishable from the curve; the peak is the one block whose value is
    # unique). A verifier that hardcoded the old position would have gone on reporting PASS
    # against a module that no longer does that.
    dust_block = int(pact_int("UNITY|DUST-BLOCK"))
    print(f"\n(dust block {dust_block:,}, read from the module)")
    print("ERA 1 -- curve + residue; its 500,000,000 seed is the GENESIS mint at block 0,")
    print("        which is routed whole to the foundation and never enters the split.")
    tot1, chain1, stake1, fail1 = era_end_to_end(
        ue, dust, ue.PREMINE, 10, dust_block, False)
    print("ERA 2+ -- curve + residue + the seed, paid at the Era's FIRST block and split.")
    tot2, chain2, stake2, fail2 = era_end_to_end(
        ue, dust, ue.PREMINE, 10, dust_block, True)
    tot, chain_tot, stake_tot, failures = tot2, chain2, stake2, fail1 + fail2
    e2e = [
        f"ERA 1  curve + residue   : {tot1}",
        f"  + genesis (block 0)    : {tot1 + ue.PREMINE}",
        f"  == 10^14?              : {tot1 + ue.PREMINE == T}",
        f"ERA 2+ curve + residue + seed : {tot2}",
        f"  == 10^14?              : {tot2 == T}",
        f"",
        f"SUM of block-emission    : {tot}",
        f"  target (era + seed)    : {T}",
        f"  EXACT?                 : {tot == T}",
        f"  difference             : {T - tot}",
        f"SUM chain x chains       : {chain_tot}",
        f"SUM stake-emission       : {stake_tot}",
        f"  chain + stake == total : {chain_tot + stake_tot == tot}",
        f"  per-block split failures : {failures}",
        f"miner share of all Unity : {chain_tot / tot * 100} %",
        f"stake share of all Unity : {stake_tot / tot * 100} %",
    ]
    print("\n".join(e2e))
    lines += [""] + e2e
    ok = (declared == dust) and (floored + dust == target) \
         and (ue.PREMINE + target == D(10) ** 14) \
         and tot == T and chain_tot + stake_tot == tot and failures == 0
    if declared != dust:
        print(f"\nMISMATCH: the module declares {declared}, the Era measures {dust}.")
        print("Update UNITY|ERA-DUST in _unityemission.py and regenerate.")
    if want_record and ok:
        os.makedirs(os.path.dirname(RECORD), exist_ok=True)
        io.open(RECORD, "w", encoding="utf8").write(
            "# Unity — the exhaustive Era sum\n\n"
            "GENERATED by `REPL/tools/_unityera.py --record`. Every block of a full Era summed, "
            "not sampled.\n\n"
            "```\n" + "\n".join(lines) + "\n```\n\n"
            "**Why this is cheap.** The closed form runs `locate` once per SEGMENT, so an Era is "
            "823,543 descents plus arithmetic rather than a materialised 823,543-element "
            "sequence walked block by block. That is the difference between six minutes and a "
            "16 GB file.\n\n"
            "**The end-to-end pass is the one that matters.** The first block of figures proves "
            "the CURVE closes. The second proves what the module actually PAYS closes -- residue, "
            "seed and the differenced split included, on every one of the 524,596,891 blocks. "
            "Every residue falls on the STAKE side by construction, which is why miners land a "
            "hair under 10% and the vault a hair over 90%.\n\n"
            "**Why the dust exists.** Each block floors to 12 decimals, and a sum of floors is "
            "not the floor of a sum. The residue is exactly representable at 12 decimals, and "
            "the curve repeats identically every Era, so `UC_UnityEraDust` pays it on the Era's "
            "last block and every Era closes at exactly 99,999,500,000,000 — with the seed, "
            "exactly 10^14.\n")
        print(f"\nwrote {os.path.relpath(RECORD, ROOT)}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
