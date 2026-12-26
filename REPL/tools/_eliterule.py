#!/usr/bin/env python3
"""THE ELITE-TOTAL RULE, enforced statically. Offline, gate-fatal.

THE RULE (owner, 2026-12-25), and it is the whole specification:

    "The functions that end up modifying total elite auryn amount of an ouronet account it
     operated on or with, must trigger the Deb update, and therefore the score update. ...
     So for example freezing elite auryn on the spot doesn't modify the amount of total elite
     auryn. But freezing with a destination does."

WHY A TOOL AND NOT A CONVENTION. Eleven violations of this rule were in the tree on 2026-12-25,
and every one of them had been written by someone who knew the rule. They were not missed
because the rule is subtle; they were missed because NOTHING COULD SEE THEM. Measured that day:

    956 functions can change a per-account supply      (max depth 10)
    431 can reach the tier writer DALOS::XE_UpdateElite (max depth 11)
     17 can reach the resettle                         (max depth  1 -- TS02-C4's own doors)

That asymmetry is the defect class. A new door three calls deep from a supply write looks like
every other door; only a graph can tell you it is one.

WHAT IS CHECKED, in order of how much each has already cost:

  1] THE COUNTERPART LISTS MUST AGREE WITH DPTF'S DECLARED SET. `ELITE::URC_IzIdEA` decides
     whether a guard fires and `ELITE::URC_EliteAurynzSupply` decides what the tier is computed
     FROM, and both enumerate the counterparts by hand. On 2026-12-25 both listed six of DPTF's
     SEVEN -- blessing was absent -- so blessing 100 of 1000 read as a total of 900 and the deb
     FELL WITH IT, on a permissionless op, with nothing having left the account. It looked clean
     only because the blessed Elite counterpart had never been created. THREE COPIES OF ONE LIST
     IS THE DEFECT; a guard is only the symptom. (`TFT::URC_AreTrueFungiblesEliteAurynz` is the
     third, and it is deliberately DPTF-only -- see its own doc.)

  2] EVERY TALOS ENTRYPOINT THAT CAN REACH A PER-ACCOUNT SUPPLY WRITE must either REFUSE
     Elite-Auryn, or be an orchestrated `ELITE|` door that reaches BOTH the tier update and the
     resettle -- or be a registered exemption with a stated reason.

  3] NO `ELITE|` TWIN MAY CARRY A TIER LEG, except the two REPAIR doors. Until V81 the rule here
     was the opposite -- TIER BEFORE RESETTLE, because `XI_ResettleIfDebMoved` compares the STORED
     deb row before and after, so a resettle placed first compares the row against itself and CAN
     NEVER FIRE. That shipped twice in V80 and was invisible to every test: the leg is present,
     the call succeeds, and nothing happens.
     V81's choke point moved the tier update into the core call, so the ordering defect became
     UNEXPRESSIBLE and this check went vacuous -- which is worse than absent, because it reads as
     protection. It now asserts that a balance-moving twin carries NO tier leg (66 were removed,
     and the suite produced byte-identical figures before and after) while the two repair doors,
     which move no balance, MUST carry one and must still order it first.

  4] THE EXEMPTION REGISTRY MUST NOT ROT. Each entry names a (file, function) pair, and an entry
     whose function no longer exists is reported as an ORPHAN. This is `_patronslots.py`'s
     lesson, paid for in full: five of its entries had OUTLIVED THEIR SITES, and because a site
     that gains a real value is skipped by the scan, those five were never consulted again while
     the tool reported everything registered. An excuse bound to a dead name is inherited by the
     next function to reuse it.

WHAT IT CANNOT CHECK, stated so nobody reads more into a green run than is there: whether a
guard's PREDICATE is right (that is `_shortaccount.py`-style textual work), whether an exemption's
REASON is true (a human wrote it; a human must re-read it), and whether the chain's stored debs
actually agree with their holdings (that is `_elitedrift.py`, which needs the network).
"""
import os, re, sys, glob
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TREES = [os.path.join(ROOT, "1_SOVEREIGN"), os.path.join(ROOT, "2_CITIZEN")]

# ---------------------------------------------------------------------------------------
# The write primitives. VERIFIED 2026-12-25 to be the ONLY ones: `XI_UpdateBalance` has
# exactly two callers in the tree (XB_DebitTrueFungible / XB_CreditTrueFungible) and
# `XI_UpdateAccountSupply` exactly four. If either gains a third writer this list is wrong,
# which is why the count is asserted rather than assumed.
# ---------------------------------------------------------------------------------------
WRITE_PRIMS = {"XI_UpdateBalance", "XI_UpdateAccountSupply"}
TIER_FNS    = {"XE_UpdateElite", "XE_UpdateEliteSingle"}
RESETTLE    = "XI_ResettleIfDebMoved"
# THE ONLY TWO `ELITE|` DOORS THAT MOVE NO BALANCE, and therefore the only two the choke point
# cannot serve. Their `XE_UpdateElite*` call is the operation, not a duplicate of it.
REPAIR_DOORS = {"ELITE|C_UpdateEliteAccount", "ELITE|C_UpdateEliteAccountSquared"}
GUARDS      = {"UEV_IzNotEliteAuryn", "UEV_NoEliteAuryn", "UEV_NoEliteRbt"}
ENTRY_RE    = re.compile(r"^\s*\(defun ([A-Za-z0-9|_-]*?(?:C_|CC_|Cp_|CCp_|A_|AA_|Ap_|AAp_)[A-Za-z0-9_]+)")

# ---------------------------------------------------------------------------------------
# ACCEPTED EXEMPTIONS. Each is (file-basename, function, reason). A reason is prose a human
# must be able to CHECK, not a label -- "net-zero" alone would be an assertion; "takes no
# destination parameter, so always the executor" is checkable by reading the signature.
# ---------------------------------------------------------------------------------------
EXEMPT = [
 ("03_TS01-C2.pact", "VST|C_Reserve",
  "no destination parameter exists -- always the executor, so ea->rea nets to zero in the sum"),
 ("03_TS01-C2.pact", "VST|C_Unreserve",
  "no destination parameter exists -- always the executor, so rea->ea nets to zero in the sum"),
 ("03_TS01-C2.pact", "VST|C_Unsleep",
  "self-only, and its DPOF debit precedes its TFT credit, so the single tier recompute inside "
  "the core already sees the final state"),
 ("03_TS01-C2.pact", "ATS|C_Cull",
  "moves the pair's REWARD token; ATS|C>ADD-REWARD-TOKEN now refuses an Elite-class RT, so this "
  "is an enforced invariant rather than a measurement of today's chain"),
 ("03_TS01-C2.pact", "ATS|C_Syphon",            "RT-role only -- see ATS|C_Cull"),
 ("03_TS01-C2.pact", "ATS|C_Fuel",              "RT-role only -- see ATS|C_Cull"),
 ("03_TS01-C2.pact", "ATS|C_WithdrawRoyalties", "RT-role only -- see ATS|C_Cull"),
 ("03_TS01-C2.pact", "ATS|CC_RemoveSecondary",  "RT-role only -- see ATS|C_Cull"),
 ("03_TS01-C2.pact", "ATS|C_Redeem",
  "hot DPOF out, RTs in; the hot rbt is prefix-barred from V|/Z|/H| by ATS|C>ADD-HOT-RBT, which "
  "is exactly the Elite ortofungible set, and the Elite amount already left at C_HotRecovery "
  "time, which IS guarded"),
 ("03_TS01-C2.pact", "ATS|C_KickStart",
  "GUARDED and twinned 2026-12-25 -- listed so the pair stays visible beside C_Reverse"),

 # ----------------------------------------------------------------------------------
 # WHAT THESE EXEMPTIONS ARE EXEMPT FROM, after PureV81 -- and it is NOT the rule.
 #
 # PureV81 puts the tier update at the two per-account supply CHOKE POINTS
 # (`DPTF::XI_UpdateBalance`, `DPOF::XI_UpdateAccountSupply`), which are provably the only
 # balance writers in the system.  So every entry below gets a CORRECT TIER by construction,
 # on every path, with no guard and no twin -- the hook encloses where a guard enumerates.
 #
 # What an exemption still concedes is the SCORE RESETTLE, and that concession is structural
 # rather than chosen: the resettle lives on TS02-C4 in Stage 2, and a Stage-1 module calling
 # Stage 2 is the forbidden direction.  A twin on TS02-C4 is the only shape that can carry it.
 #
 # So each reason below must answer ONE question: why can this door not leave a score stale?
 # Either no Elite-denominated score can exist on the path, or the operation will not be run
 # on Elite-Auryn by owner ruling.  "The tier is fine" is NOT an answer -- the tier is fine
 # everywhere now, which is exactly what makes this list about scores alone.
 # ----------------------------------------------------------------------------------

 # -- OWNER RULING 2026-12-25, verbatim: "the add liquidity entries, we shouldnt modify them,
 #    as there will be no liquidity pool with elite-auryn. so its an enforcement by discipline."
 #    CHECKABLE TODAY: 2 swpairs on chain, neither names ELITEAURYN; `SWPI|C>ISSUE` requires the
 #    admin key, so a third cannot appear without Ouronet creating it.
 ("04_TS01-C3.pact", "SWP|C_IssueStable",      "owner ruling: no liquidity pool with Elite-Auryn"),
 ("04_TS01-C3.pact", "SWP|C_IssueWeighted",    "owner ruling: no liquidity pool with Elite-Auryn"),
 ("04_TS01-C3.pact", "SWP|C_AddLiquidity",     "owner ruling: no liquidity pool with Elite-Auryn"),
 ("04_TS01-C3.pact", "SWP|C_AddIcedLiquidity", "owner ruling: no liquidity pool with Elite-Auryn"),
 ("04_TS01-C3.pact", "SWP|C_AddGlacialLiquidity", "owner ruling: no liquidity pool with Elite-Auryn"),
 ("04_TS01-C3.pact", "SWP|C_AddFrozenLiquidity",
  "owner ruling: no liquidity pool with Elite-Auryn. NOTE this is the one with FUNDED input -- "
  "F|ELITEAURYN has 600 supply -- so the discipline is load-bearing, not decorative"),
 ("04_TS01-C3.pact", "SWP|C_AddSleepingLiquidity", "owner ruling: no liquidity pool with Elite-Auryn"),
 ("05_TS01-P.pact",  "SWP|C_AddFrozenLiquidity",   "owner ruling -- see 04_TS01-C3 twin of this door"),
 ("05_TS01-P.pact",  "SWP|C_AddSleepingLiquidity", "owner ruling -- see 04_TS01-C3 twin of this door"),
 ("04_TS01-C3.pact", "SWP|CC_SmartSwapWithSlippage",
  "a swap moves the PAIR's tokens; with no Elite swpair there is no route that can carry one"),
 ("04_TS01-C3.pact", "SWP|CC_SmartSwapNoSlippage",  "see CC_SmartSwapWithSlippage"),
 ("04_TS01-C3.pact", "SWP|C_SmartSwapWithSlippage", "see CC_SmartSwapWithSlippage"),
 ("04_TS01-C3.pact", "SWP|C_SmartSwapNoSlippage",   "see CC_SmartSwapWithSlippage"),

 # -- OWNER RULING 2026-12-25, verbatim: "Kickstart is exempt, and because the pool of
 #    elite-auryn is already created, there wont be any use for kickstart involving
 #    Elite-Auryn, so we can leave it as is."
 #    CHECKABLE: `ATSU|C>X_KICKSTART` enforces `(= index -1.0)`, and `URC_Index` returns -1.0
 #    only when the pair's RBT supply is 0 -- EliteAuryndex has a live index of 1.3587, so the
 #    door is closed on the one Elite pair unless it is fully unwound first.
 ("01_TS01-A.pact", "ATS|A_KickStart",
  "owner ruling: the Elite-Auryn pool is already created, so kickstart has no Elite use"),
 ("01_TS01-A.pact", "ATS|AA_RemoveSecondary",
  "RT-role only -- and ATS|C>ADD-REWARD-TOKEN now REFUSES an Elite-class reward token, so this "
  "is an enforced invariant rather than a measurement (see the admin twin's C_ sibling)"),
 ("03_TS01-C2.pact", "ATS|HOT-RBT|C_Repurpose",
  "moves a HOT rbt, and ATS|C>ADD-HOT-RBT prefix-bars V|/Z|/H| -- exactly the Elite ortofungible "
  "counterpart set -- so no Elite-class id can ever be a hot rbt"),
 ("03_TS01-C2.pact", "ORBR|C_WithdrawFees",
  "moves OUROBOROS fee tokens, a fixed id set that cannot include an Elite counterpart"),

 # -- AQP: no Elite-denominated SCORE can exist on chain today, which is the only thing these
 #    doors could make stale. CHECKABLE: `(filter ... SCR|T|Score)` over the live table returns
 #    [] for every ELITEAURYN id, and issuing one needs `AQP-SCR|C_IssueTrueFungibleScore` /
 #    `C_IssueOrtoFungibleScore`, both admin-gated. If an Elite score is ever issued these stop
 #    being exemptions the same day, which is why the reason names the table rather than a date.
 ("04_TS02-C3.pact", "AQP-POOL|CC_StakeTrueFungible",   "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_UnstakeTrueFungible", "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_StakeOrtoFungible",   "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_UnstakeOrtoFungible", "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_VacateTrueFungible",  "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_VacateOrtoFungible",  "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_FullVacate",          "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|Cp_BatchVacateTrueFungible",  "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|Cp_BatchVacateOrtoFungible",  "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|AAp_BatchDrainTrueFungible",  "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|Ap_BatchDrainOrtoFungible",   "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_ReassignTrueFungibleStakeBeneficiary", "no Elite-denominated score exists"),
 ("04_TS02-C3.pact", "AQP-POOL|CC_ReassignOrtoStakeBeneficiary",         "no Elite-denominated score exists"),
 ("04_TS02-C3.pact", "AQP-POOL|CCp_StakeSpecialCustodial",   "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-POOL|CCp_ReleaseSpecialCustodial", "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-STAKE|C_StakeTrueFungible",   "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-STAKE|C_UnstakeTrueFungible", "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-STAKE|C_StakeOrtoFungible",   "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-STAKE|C_UnstakeOrtoFungible", "no Elite-denominated score exists (SCR|T|Score)"),
 ("04_TS02-C3.pact", "AQP-STAKE|C_ReassignTrueFungibleStakeBeneficiary", "no Elite-denominated score exists"),
 ("04_TS02-C3.pact", "AQP-STAKE|C_ReassignOrtoStakeBeneficiary",         "no Elite-denominated score exists"),

 # -- AQP reward/royalty paths: these move a FARM's or an AGENCY's reward token out of
 #    `AQP|SC_NAME`, a SMART account. A smart account carries no deb and no scores, and the
 #    counterparty leg is the reward id -- which is an Elite id on no farm, for the same
 #    `SCR|T|Score` reason above.
 ("04_TS02-C3.pact", "AQP-FVT|C_Inject",        "farm reward ids, from a smart account; no Elite reward id"),
 ("04_TS02-C3.pact", "AQP-FVT|C_InjectStream",  "farm reward ids, from a smart account; no Elite reward id"),
 ("04_TS02-C3.pact", "AQP-FVT|C_Collect",       "farm reward ids, from a smart account; no Elite reward id"),
 ("04_TS02-C3.pact", "AQP-EVCT|C_EvictSingleReward",  "farm reward ids -- see AQP-FVT|C_Collect"),
 ("04_TS02-C3.pact", "AQP-EVCT|A_EvictSingleReward",  "farm reward ids -- see AQP-FVT|C_Collect"),
 ("04_TS02-C3.pact", "AQP-EVCT|Cp_EvictMultiRewards", "farm reward ids -- see AQP-FVT|C_Collect"),
 ("04_TS02-C3.pact", "AQP-EVCT|Ap_EvictMultiRewards", "farm reward ids -- see AQP-FVT|C_Collect"),
 ("04_TS02-C3.pact", "AQP-EVCT|CC_FullEvictRewards",  "farm reward ids -- see AQP-FVT|C_Collect"),
 ("04_TS02-C3.pact", "AQP-EVCT|AA_FullEvictRewards",  "farm reward ids -- see AQP-FVT|C_Collect"),
 ("04_TS02-C3.pact", "AQP-DSA|C_WithdrawRoyalty", "agency royalty ids; ELITEAURYN is the royalty token of no agency"),
 ("04_TS02-C3.pact", "AQP-DSA|C_BurnRoyalty",     "agency royalty ids -- see C_WithdrawRoyalty"),
 ("04_TS02-C3.pact", "AQP-DSA|C_FuelRoyalty",     "agency royalty ids -- see C_WithdrawRoyalty"),

 # -- DEMIPAD: a sale is denominated in the tokens its owner configured, and no sale on chain
 #    is Elite-denominated. Worth one note the others do not need: `C_Deposit` reaches
 #    `ref-TFT::C_Transfer` DIRECTLY (00_Demipad.pact:1594) rather than through the guarded
 #    TS01-C1 door, so the partition would not catch it even if it were added -- the choke point
 #    is the only mechanism that covers this one.
 ("05_TS02-DPAD.pact", "DEMIPAD|C_Deposit",
  "sale-denominated ids, none Elite; and it bypasses the guarded TS01-C1 door, so only the "
  "choke point reaches it at all"),
]

def sources():
    out = {}
    for t in TREES:
        for p in glob.glob(os.path.join(t, "**", "*.pact"), recursive=True):
            out[p] = open(p, encoding="utf-8").read()
    return out

def strip_noise(txt):
    """Comments and string literals cannot contain a call. Counting them is how an earlier
    census reported 689 dot-call sites where there were 534."""
    txt = re.sub(r'"(?:[^"\\]|\\.)*"', '""', txt, flags=re.S)
    return re.sub(r";;[^\n]*", "", txt)

def defuns(txt):
    """(name, body) for every def in a file, body running to the next top-level def."""
    parts = re.split(r"\n(?=    \((?:defun|defcap|defpact) )", txt)
    out = []
    for p in parts:
        m = re.match(r"    \((?:defun|defcap|defpact) ([A-Za-z0-9|>_.-]+)", p)
        if m: out.append((m.group(1), p))
    return out

def run():
    src = sources()
    problems, notes = [], []

    # -- 1] ONE counterpart list, and it is complete ------------------------------------
    # REWRITTEN FOR V81, AND THE CHECK GOT STRICTER RATHER THAN WEAKER. It used to verify that
    # `ELITE::URC_IzIdEA` and `ELITE::URC_EliteAurynzSupply` each enumerated all six DPTF
    # counterparts -- i.e. it checked that two copies of a list were complete. The real defect was
    # that there WERE copies: on 2026-12-25 four existed (those two, `TFT::URC_Are...`, and a
    # five-of-seven version in archived DPMF) and two of them omitted BLESSING.
    #
    # So it now asserts two things instead of one:
    #   a] the single derivation, `DPTF::URC_RecomputeEliteIdSet`, names every counterpart DPTF
    #      declares -- the thing the old check did, at the one place it now matters; and
    #   b] no OTHER module enumerates counterparts at all. `ELITE::URC_IzIdEA` and
    #      `TFT::URC_AreTrueFungiblesEliteAurynz` survive as thin delegates over
    #      `DALOS::URC_IzEliteAurynClass`, and a hand-written list reappearing in either is the
    #      regression this exists to catch. Checking completeness of a copy accepts the copy.
    dptf = next((v for k, v in src.items() if k.endswith("05_DPTF.pact")), "")
    CP = r"UR_(?:Frozen|Reservation|Vesting|Sleeping|Hibernation|Blessing)"
    declared = set(re.findall(r"\(defun (" + CP + r"):string \(id", dptf))
    # `max(..., key=len)` and not `next(...)`: a module file holds BOTH the interface declaration
    # and the implementation under the same name, the declaration comes FIRST, and its body is
    # empty -- so `next` picks the one that cannot contain anything and the check reports every
    # counterpart missing. The same two-definitions-one-name trap broke an insertion anchor
    # earlier in this round.
    body = max((b for n, b in defuns(dptf) if n == "URC_RecomputeEliteIdSet"), key=len, default="")
    missing = declared - set(re.findall(r"\b(" + CP + r")\b", body))
    if missing:
        problems.append(
            f"DPTF::URC_RecomputeEliteIdSet omits DPTF counterpart(s) {sorted(missing)} -- "
            f"a counterpart absent from the ONE derivation is one the tier is computed WITHOUT "
            f"(blessing, 2026-12-25)")
    # DPMF IS THE FOURTH COPY AND IS DELIBERATELY NOT CHECKED. `00_DPMF.pact` carries its own
    # `URC_IzIdEA` and `URC_EliteAurynzSupply` enumerating FIVE of seven counterparts -- no
    # hibernation, no blessing -- and no BAR guard, so it answers TRUE for the unset sentinel.
    # Measured 2026-12-25. It is excluded for a reason that is a DECISION, not an oversight:
    #
    #   * DPMF has been in ARCHIVE MODE since 2026-09-21 (StoicSyntax 7.21) with every write
    #     removed and all three `implements` clauses dropped, so nothing can reach those readers
    #     from a transaction;
    #   * CLAUDE.md records that it is NOT REDEPLOYED -- the live copy stays as it is -- so
    #     correcting the source would put `1_SOVEREIGN/` permanently out of parity with the chain
    #     and make `_livemodules.py --diff` report a divergence that must never be closed. The
    #     repo's own rule is that `1_SOVEREIGN/` IS the live code.
    #
    # So the honest state is: a wrong predicate exists, on a module nobody calls, and fixing it
    # would cost more than it buys. Written down here rather than left for the next person to
    # rediscover -- and note the shape, because it is the argument for the single copy: a list
    # that stops being maintained does not announce itself, it just keeps answering.
    for path_end, fn in (("07_ELITE.pact", "URC_IzIdEA"),
                         ("09_TFT.pact",   "URC_AreTrueFungiblesEliteAurynz")):
        mod = next((v for k, v in src.items() if k.endswith(path_end)), "")
        b = max((bb for n, bb in defuns(mod) if n == fn), key=len, default="")
        own = set(re.findall(r"ref-DPTF::(" + CP + r")", b))
        if own:
            problems.append(
                f"{path_end}::{fn} enumerates counterparts {sorted(own)} ITSELF -- it must delegate "
                f"to DALOS::URC_IzEliteAurynClass. A second copy of this list is the defect that "
                f"hid BLESSING from the tier; checking a copy for completeness accepts the copy.")
    notes.append(f"counterpart lists: {len(declared)} declared by DPTF, ONE derivation "
                 f"(DPTF::URC_RecomputeEliteIdSet), 2 delegating wrappers verified not to enumerate")

    # -- the write primitives really are the only ones ----------------------------------
    all_txt = "\n".join(strip_noise(v) for v in src.values())
    for prim, expect in (("XI_UpdateBalance", 2), ("XI_UpdateAccountSupply", 4)):
        # The lookbehind ALREADY excludes the `(defun <prim>` declaration, so subtracting one
        # more for it -- as this line did until 2026-12-25 -- under-counts by exactly one and
        # reports a NOTE on a tree that is correct. Caught by the NOTE firing on both prims at
        # once, which is the shape of a counting bug rather than of two new writers.
        n = len(re.findall(rf"(?<!defun )\b{prim}\b", all_txt))
        if n != expect:
            notes.append(f"NOTE: {prim} now has {n} call sites, not the {expect} measured "
                         f"2026-12-25 -- re-verify that WRITE_PRIMS is still complete")

    # -- 2/3] reachability, over a MODREF-RESOLVED graph ---------------------------------
    # THE FIRST VERSION OF THIS MATCHED CALLEES BY SIMPLE NAME and reported 486 violations
    # including `ATS|C_Coil`, which has been guarded since V80. Two defects, both worth naming
    # because each is a general trap:
    #   - a bare name is not a node. `(ref-X::C_Coil)` is an edge to whatever module `ref-X`
    #     BINDS, and two modules may each define `C_Coil`. Collapsing them fused the graph and
    #     made almost everything reach almost everything.
    #   - A GUARD IS NOT ALWAYS IN THE DEFUN. V80 put the five ATS guards inside the
    #     `defcap ATS|C>COIL` family, which is the documented client-flow shape -- all
    #     authorisation and validation in the defcap. Reading only defun bodies declared every
    #     one of them unguarded.
    # A checker that cries wolf is worse than no checker: this repo has already recorded that a
    # failure which is routine stops being read.
    modrefs = {}                       # path -> {ref-name: MODULE}
    bodies  = {}                       # (module, fn) -> body
    caps_of = defaultdict(set)         # (module, fn) -> capability names it opens
    edges   = defaultdict(set)         # (module, fn) -> {(module, fn)}
    modof   = {}                       # path -> module name
    for path, txt in src.items():
        clean = strip_noise(txt)
        m = re.search(r"^\(module ([A-Za-z0-9|_-]+)", clean, re.M)
        if not m: continue
        modof[path] = m.group(1)
        modrefs[path] = {r: mod for r, mod in
                         re.findall(r"\((ref-[A-Za-z0-9|_-]+):module\{[A-Za-z0-9.]+\} ([A-Za-z0-9|_-]+)\)", clean)}
        for name, body in defuns(clean):
            bodies[(m.group(1), name)] = body
            for c in re.findall(r"\((?:with-capability|compose-capability|require-capability) \(([A-Za-z0-9|>_-]+)", body):
                caps_of[(m.group(1), name)].add(c)

    for path, txt in src.items():
        if path not in modof: continue
        me, refs = modof[path], modrefs[path]
        for name, body in defuns(strip_noise(txt)):
            key = (me, name)
            for ref, callee in re.findall(r"\((ref-[A-Za-z0-9|_-]+)::([A-Za-z0-9|_-]+)", body):
                tgt = refs.get(ref)
                if tgt: edges[key].add((tgt, callee))
            for callee in re.findall(r"\(([A-Z][A-Za-z0-9|_]*_[A-Za-z0-9|_]+)", body):
                if (me, callee) in bodies: edges[key].add((me, callee))

    memo = {}
    def reaches(key, targets, depth=0):
        """Targets are bare function names -- the write primitives and tier writers are unique
        by name across the tree, which is asserted above rather than assumed."""
        if depth > 12: return False
        k = (key, tuple(sorted(targets)))
        if k in memo: return memo[k]
        memo[k] = False
        hit = False
        for tgt in edges.get(key, ()):
            if tgt[1] in targets or (tgt in bodies and reaches(tgt, targets, depth+1)):
                hit = True; break
        memo[k] = hit
        return hit

    def guarded(mod, name):
        """A guard in the defun OR in any capability the defun opens, transitively -- the
        client-flow shape puts validation in the defcap."""
        seen, stack = set(), [(mod, name)]
        while stack:
            cur = stack.pop()
            if cur in seen: continue
            seen.add(cur)
            b = bodies.get(cur, "")
            if any(g in b for g in GUARDS): return True
            for cap in caps_of.get(cur, ()):
                if (mod, cap) not in seen: stack.append((mod, cap))
        return False

    # A DOOR THAT CANNOT NAME A TOKEN CANNOT NAME AN ELITE ONE, and that is the discriminator
    # the first two versions of this check lacked. `LQD|C_WrapStoa (patron executor amount)`
    # reaches a supply write and has no token parameter whatsoever -- it wraps native STOA, the
    # id is a constant inside the module, and no caller can steer it. Reporting it demanded a
    # written exemption for something that is impossible by SIGNATURE, which is noise, and noise
    # is how a checker gets switched off.
    #
    # The test is deliberately BROAD on the token side: anything that looks like a token id or a
    # pair. A door whose id provably can never be Elite still gets reported and needs a
    # registered exemption -- that is a human decision and belongs in EXEMPT, not in a regex.
    IDPARAM = re.compile(r"\b(id|ids|id-lst|token|dptf|dpof|ats|ats1|ats2|rt|rbt|entity-id|"
                         r"[a-z0-9-]*-id|[a-z0-9-]*-token|[a-z0-9-]*-to-repurpose)\s*:", re.I)

    def can_name_a_token(body):
        sig = body.split(")", 1)[0] if ")" in body else body
        m = re.match(r"\s*\(defun [A-Za-z0-9|_-]+\s*\(([^)]*)\)", body, re.S)
        return bool(IDPARAM.search(m.group(1))) if m else True

    exempt_keys = {(f, n) for f, n, _ in EXEMPT}
    seen_exempt = set()
    checked = 0
    for path in [p for p in src if "3_Talos" in p or "99_TS02-CPAD" in p]:
        if path not in modof: continue
        base, me = os.path.basename(path), modof[path]
        for name, body in defuns(strip_noise(src[path])):
            if not ENTRY_RE.match(f"    (defun {name}"): continue
            # The interface declaration and the module body are BOTH `(defun ...)` in these
            # files, so every entrypoint appears twice. The declaration has no body.
            if "with-capability" not in body and "let" not in body: continue
            if not reaches((me, name), WRITE_PRIMS): continue
            if not can_name_a_token(body): continue
            checked += 1
            if guarded(me, name): continue
            if name.startswith("ELITE|"):
                # REWRITTEN 2026-12-26, WHEN THE CHECK BELOW IT WENT VACUOUS. It used to verify
                # TIER-BEFORE-RESETTLE inside each `ELITE|` body -- the V80 defect where a resettle
                # placed before the tier rewrite compares the stored row against itself and can
                # never fire. V81's choke point moved the tier update INTO the core call, so no
                # twin carries a tier leg any more and there is nothing left to order. A check that
                # can no longer fail is worse than no check: it reads as protection.
                #
                # SO IT NOW ASSERTS THE OPPOSITE, AND THAT IS STRICTLY STRONGER. A balance-moving
                # twin must carry NO tier leg -- `DPTF::XI_UpdateBalance` /
                # `DPOF::XI_UpdateAccountSupply` already did it, so a leg here recomputes the same
                # tier from the same stored total: one read and one write to arrive where it
                # already was. 66 such legs were removed on 2026-12-26 and the choke-point suite
                # produced byte-identical figures before and after, which is what proves they were
                # redundant rather than merely unused.
                #
                # AND THE ORDERING DEFECT IS NOW UNEXPRESSIBLE, not merely unchecked: the hook runs
                # inside the core call, which is always before the resettle.
                res = RESETTLE in body
                tier_in_body = any(t in body for t in TIER_FNS)
                if name in REPAIR_DOORS:
                    # NO BALANCE WRITE, SO THE CHOKE POINT NEVER FIRES FOR THESE. Their tier call
                    # IS the operation rather than a duplicate of it, and it must still precede the
                    # resettle -- this pair is the only place the V80 ordering rule still applies.
                    if not tier_in_body:
                        problems.append(f"{base}::{name} is a REPAIR door and carries no tier "
                                        f"update -- it moves no balance, so nothing else will do "
                                        f"it, and the door becomes a no-op")
                    elif res and body.index(RESETTLE) < min(body.index(t) for t in TIER_FNS if t in body):
                        problems.append(f"{base}::{name} RESETTLES BEFORE THE TIER UPDATE -- the "
                                        f"comparison is a tautology and can never fire")
                elif tier_in_body:
                    problems.append(f"{base}::{name} carries a tier leg that the balance choke "
                                    f"point already performs. Remove it: it recomputes the same "
                                    f"tier from the same stored total. Only the REPAIR doors "
                                    f"({', '.join(sorted(REPAIR_DOORS))}) may carry one, because "
                                    f"they move no balance.")
                if not res:
                    problems.append(f"{base}::{name} is an ELITE| door and reaches no resettle -- "
                                    f"the tier is handled by the choke point, but the SCORES are "
                                    f"this module's entire reason to exist")
                continue
            if (base, name) in exempt_keys: seen_exempt.add((base, name)); continue
            problems.append(f"{base}::{name} can reach a per-account supply write, carries no "
                            f"Elite guard, is not an ELITE| door, and is not a registered exemption")

    # -- 4] registry rot ----------------------------------------------------------------
    known = {(os.path.basename(path), nm)
             for path in src if path in modof
             for nm, _ in defuns(strip_noise(src[path]))}
    for f, n, reason in EXEMPT:
        if (f, n) not in known:
            problems.append(f"EXEMPTION ORPHAN: {f}::{n} no longer exists -- an excuse bound to a "
                            f"dead name is inherited by the next function to reuse it")
    notes.append(f"entrypoints reaching a supply write: {checked}; "
                 f"registered exemptions: {len(EXEMPT)} ({len(seen_exempt)} consulted)")
    # AN UNCONSULTED ENTRY IS NOT AN ORPHAN, BUT IT IS THE SAME SHAPE OF RISK. The function
    # still exists, so the orphan check above stays silent -- it is simply no longer REACHED by
    # the scan, because the door it names has since been guarded or twinned. Harmless today and
    # exactly how `_patronslots.py` accumulated five excuses nobody consulted again. NAMED, not
    # merely counted: a bare "(60 consulted)" tells a reader that one entry is inert without
    # telling them which, and an unnamed discrepancy is one nobody acts on.
    for f, n, _ in EXEMPT:
        if (f, n) not in seen_exempt and (f, n) in known:
            notes.append(f"NOTE: exemption {f}::{n} was NOT consulted -- the door is now guarded "
                         f"or orchestrated, so the entry is inert. Keep it only if its reason "
                         f"says why it is kept; otherwise delete it.")
    return problems, notes

if __name__ == "__main__":
    probs, notes = run()
    for n in notes: print(f"  {n}")
    if probs:
        print(f"\n!! elite-rule: {len(probs)} violation(s) of the Elite-total rule:\n")
        for p in probs: print(f"  - {p}")
        print("\n  The rule: a function that leaves an account holding a DIFFERENT TOTAL of")
        print("  Elite-Auryn must update the tier AND recompute the scores it multiplies.")
        print("  Fix by guarding the generic door and adding an ELITE| twin on TS02-C4, or by")
        print("  registering an exemption in EXEMPT with a reason a reader can CHECK.")
        sys.exit(1)
    print("elite-rule: clean -- every supply-moving Talos entrypoint refuses Elite-Auryn, "
          "orchestrates it, or is a registered exemption")
