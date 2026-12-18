#!/usr/bin/env python3
"""_vttround.py -- emit the PureV69 FOLLOW-UP transactions, and keep them honest.

    python3 REPL/tools/_vttround.py --write    regenerate the artefacts
    python3 REPL/tools/_vttround.py --check    offline; diffs on-disk against a fresh build

Two changes ship as follow-ups to PureV69, each emitted for BOTH the Homunculus mocknet and
mainnet from one source so the two cannot drift: the volumetric tax charging from 1.0 (below),
and the gas-station ceiling rotation (`stoic-xchain` V4 -- see its own file header for why
raising 850 to 2,000,000 does not change the worst-case drain rate).

WHAT THIS ROUND IS. The Volumetric Transaction Tax weights each digit of an amount's integer
part by its position, and position 0 weighs EXACTLY ZERO -- its weight is `log_7(1)`, and the
log of 1 is zero in every base. So the tax was blind below 10 units, and any sum could be
decomposed into sub-10 pieces to pay nothing at all. Owner ruling, 2026-12-10: close it, by
rescaling the [1, 10) band -- multiply by ten, tax, divide back -- in BOTH implementations.

TWO MODULES, BECAUSE THE MATH LIVES TWICE AND MUST NOT DIVERGE.
  `ouronet-ns.U|DPTF.UC_VolumetricTax`   the original, chain 0 only
  `stoa-ns.UNITY.UC_UnityVolumetricTax`  a PORT, all ten chains

UNITY CANNOT CALL THE ORIGINAL, and that is not a style choice. Pact resolves module names at
COMPILE time, so naming an `ouronet-ns` module inside UNITY makes UNITY undeployable on the nine
chains where Ouronet does not exist -- it would load on chain 0 and the rest would be stuck
(owner, 2026-12-10, from memory of the attempt). The port therefore stays a port, and PARITY IS
HELD BY AN ORACLE rather than by shared code: `<<U-VTT>>` in `REPL/unity-harness.repl` asks BOTH
implementations at 25 points and compares them to each other, never to a hand-copied constant.

WHY `U|DPTF` CAN SHIP ALONE. Its interface `UtilityDptfV2` is UNCHANGED -- only a function body
and two new `defconst`s -- and every caller reaches it through a `module{UtilityDptfV2}` modref
resolved at runtime, so nothing is pinned to its hash. `_dotpin.py --check` reports ZERO dot
callers. A deployed interface cannot be upgraded, so the emitted transaction carries the MODULE
ONLY and deliberately omits the `(interface ...)` form that sits above it in the source file.
"""
import glob, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

DPTF_SRC  = os.path.join(ROOT, "1_SOVEREIGN/STAGE_01/1_Utilities/10_U_DPTF.pact")
MOCK_03   = os.path.join(ROOT, "Deploy/PureV69/homunculus/03_ALLCHAINS_unity.pact")
XCHAIN_SRC = os.path.join(ROOT, "00_StoaSandbox/stoa-ns/modules/stoic-xchainV4.pact")

OUT_MAIN_DPTF = os.path.join(ROOT, "Deploy/PureV69/mainnet/07_CHAIN0_u-dptf-volumetric-from-1.pact")
# THE HOMUNCULUS UNITY RE-DEPLOY, AND ITS NUMBER MOVES WHEN THE PREVIOUS ONE HAS BEEN SENT.
# A generated artefact tracks SOURCE; a sent transaction is a fact about the CHAIN. While 21 was
# unsent the two could be the same file and re-cutting it was right -- that is what its banner
# says. It was sent to all ten chains on 2026-12-11, so re-cutting it now would silently rewrite
# the record of what landed, and the operator would have no signal that anything needs sending.
# The live output therefore moves to a new number and 21 joins the frozen list below.
OUT_MOCK_UNTY = os.path.join(ROOT, "Deploy/PureV69/homunculus/28_ALLCHAINS_unity-REDEPLOY-escrow-swept.pact")

# SENT TO HOMUNCULUS ALREADY. Not regenerated, and REQUIRED TO EXIST -- deleting one loses the
# only record of what that chain actually ran, which is the thing the mocknet exists to produce.
MOCK_SENT = [
    "Deploy/PureV69/homunculus/14_ALLCHAINS_unity-REDEPLOY-result-strings.pact",
    "Deploy/PureV69/homunculus/16_ALLCHAINS_unity-REDEPLOY-grammar-canon.pact",
    "Deploy/PureV69/homunculus/21_ALLCHAINS_unity-REDEPLOY-subsidy+volumetric.pact",
    "Deploy/PureV69/homunculus/25_ALLCHAINS_unity-REDEPLOY-departure-note.pact",
    "Deploy/PureV69/homunculus/26_ALLCHAINS_unity-REDEPLOY-fee-line-tells-the-truth.pact",
    "Deploy/PureV69/homunculus/27_ALLCHAINS_unity-REDEPLOY-fee-event.pact",
    "Deploy/PureV69/homunculus/28_ALLCHAINS_unity-REDEPLOY-escrow-swept.pact",
]

# 28 WENT OUT 2026-12-12 AND IS THE HEAD, so `OUT_MOCK_UNTY` below still names it and the
# overlap guard now REFUSES TO RUN THIS TOOL. That is the intended resting state, not a
# breakage: there is no pending Unity change to cut, and a tool that is runnable while its
# output path points at deployed bytes is one keystroke from overwriting the record of what
# landed -- which is exactly how file 25 was lost. The next Unity change repoints
# `OUT_MOCK_UNTY` at file 29 as a deliberate act, and the refusal is what forces it to be one.

# AND THE LIST IS NOT SELF-ENFORCING, which is the lesson 25 cost. The guard below refuses to
# re-cut a file that is ON this list; it cannot know that a file SHOULD be on it. On 2026-12-11
# file 25 was sent to all ten Homunculus chains and then re-cut here within the hour, because
# the question "has this been sent?" was answered from memory instead of from the chain. The
# bytes on disk are therefore the SECOND cut and are not the record of what landed.
#
# ONLY THE CHAIN KNOWS. Before moving this tool's output to a new number, probe for a function
# the new cut introduces and the old one lacks -- absent on all ten means unsent:
#     python3 REPL/tools/_homunculusround.py
# and for a one-off, `(stoa-ns.UNITY.<new-fn> ...)` through `_unitylive.q` per chain. A module
# that answers is a module that landed; nothing in this repo can tell you that.
OUT_MAIN_XCH  = os.path.join(ROOT, "Deploy/PureV69/mainnet/08_ALLCHAINS_stoic-xchain-V4.pact")
OUT_MAIN_ROT  = os.path.join(ROOT, "Deploy/PureV69/mainnet/09_ALLCHAINS_rotate-gas-stations.pact")

RULE = ";; ==========================================================================="

WHAT_IT_CHANGES = """;;  WHAT IT CHANGES -- ONE FUNCTION BODY, ONE BRANCH
;;    The tax reads the amount's integer part digit by digit and weights each
;;    digit by its position. Position 0 weighs EXACTLY ZERO, because its weight
;;    is `log_7(1)` and the log of 1 is zero in every base. So the tax was blind
;;    below 10 units, and ANY sum could be split into sub-10 pieces to pay
;;    nothing at all. That is the hole this closes.
;;
;;    Inside [1, 10) -- and NOWHERE ELSE -- the amount is multiplied by ten,
;;    taxed, and the result divided by ten, borrowing the tens digit the band
;;    does not have. At and above 10 the scale factor is 1.0 and the computation
;;    is the original one, digit for digit.
;;
;;  SO NOBODY WHO ALREADY PAID PAYS DIFFERENTLY. An earlier draft of this rescale
;;  applied it UNCONDITIONALLY and undercharged everything from 10 up, because
;;  the curve is slowly REGRESSIVE: taxing at ten times the amount always borrows
;;  a lower rate. Measured, not reasoned -- 1,000 units paid 1.028063010566
;;  instead of 1.037911079557, and the 10-50 band was discounted 10.4%. The
;;  branch is what makes this change safe; it is not a tidiness.
;;
;;  BELOW 1.0 IT IS STILL ZERO, DELIBERATELY. That is a dust floor, not a blind
;;  spot: rescaling further would tax amounts smaller than the fee itself.
;;
;;  PARITY IS HELD BY AN ORACLE, NOT BY SHARED CODE. UNITY carries a PORT of this
;;  function rather than calling it, because Pact resolves module names at COMPILE
;;  time -- naming an `ouronet-ns` module inside UNITY would load on chain 0 and
;;  leave the other nine stuck. `<<U-VTT>>` in `REPL/unity-harness.repl` asks BOTH
;;  implementations at 25 points and compares them to EACH OTHER, so a divergence
;;  is a red test rather than a silent difference in revenue.
"""

DPTF_BANNER_MAIN = f"""{RULE}
;;  *** MAINNET TRANSACTION -- StoaChain, networkId `stoa` ***
;;
;;  This is the REAL round. Target: StoaChain, networkId `stoa`.
;;  The mocknet counterpart is mirrored into `../homunculus/` by
;;  `_coindeploy.py --mock` and is NOT this file.
;;
;;  OURONET DEPLOY -- PureV69, file 07 of 09  ·  CHAIN 0 ONLY
;;  ouronet-ns.U|DPTF RE-DEPLOY -- THE VOLUMETRIC TAX CHARGES FROM 1.0
{RULE}
;;
;;  CHAIN 0 ONLY. `U|DPTF` is deployed on chain 0 and nowhere else.
;;
;;  MODULE ONLY -- THE INTERFACE IS DELIBERATELY OMITTED. `UtilityDptfV2` is
;;  unchanged by this round (a function body and two new `defconst`s; no
;;  signature moved), and a deployed interface CANNOT be upgraded in Pact.
;;  Shipping it would abort the transaction and take the module upgrade with it.
;;
;;  NO TABLES. `U|DPTF` is a pure utility library and declares none, so there is
;;  no upgrade-mode `create-table` question to get wrong here.
;;
;;  NOTHING ELSE HAS TO SHIP WITH IT. Every caller reaches `U|DPTF` through a
;;  `module{{UtilityDptfV2}}` modref resolved at RUNTIME, so no caller pins its
;;  hash and none needs redeploying. `_dotpin.py --check` reports ZERO dot calls
;;  in module source -- which is the check that was never run before PureV64 took
;;  staking down on 2026-12-05 by shipping `04_RPS.pact` alone while seven
;;  modules held an inlined, hash-pinned copy of it.
;;
;;  LIVE BLAST RADIUS, MEASURED ON MAINNET 2026-12-10. Of 25 true fungibles, 6
;;  charge a fee and exactly 3 are in VOLUMETRIC mode (`fee-promile = -1.0`):
;;  GAS-8Nh-JO8JO4F5, SSTOA-8Nh-JO8JO4F5 and UNITY-d5CWPVr4dRk0. Zero tokens have
;;  `fee-unlocks > 0`. All three are Ouronet's own, and the third is WRAPPED UNITY
;;  -- the one that must agree with native Unity digit for digit, which is the
;;  reason both formulas move together or neither does.
;;
{WHAT_IT_CHANGES};;
;;  ORDER: independent of files 02-06. Send it whenever chain 0 is convenient.
{RULE}
"""

_UNUSED_DPTF_BANNER_MOCK = f"""{RULE}
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  V70 FOLLOW-UP -- file 22  ·  CHAIN 0 ONLY
;;  ouronet-ns.U|DPTF RE-DEPLOY -- THE VOLUMETRIC TAX CHARGES FROM 1.0
{RULE}
;;
;;  THE TWIN OF HOMUNCULUS FILE 21. 21 carries UNITY's port; this carries the
;;  original. Send BOTH, or the oracle that holds them equal is meaningless --
;;  native Unity and wrapped Unity would charge different fees on 1-10 units.
;;
;;  VERBATIM identical to `Deploy/PureV69/mainnet/07_CHAIN0_u-dptf-volumetric-\\
;;  from-1.pact` apart from this banner: `U|DPTF` carries no genesis height and
;;  nothing in it is network-dependent, so there is no mock variant of the body.
;;
;;  CHAIN 0 ONLY. MODULE ONLY -- the interface is unchanged and cannot be
;;  re-deployed. No tables.
;;
{WHAT_IT_CHANGES};;
;;  ON MAINNET this is file 07 of PureV69.
{RULE}
"""

UNITY_BANNER_MOCK = f"""{RULE}
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  V70 FOLLOW-UP -- file 28  ·  ALL TEN CHAINS
;;  stoa-ns.UNITY RE-DEPLOY -- THE ESCROW DRAIN ANNOUNCES ITSELF
;;    (carries everything in 14, 16, 21, 25, 26 and 27 -- it is the whole module)
;;
;;  WHAT IT ADDS -- `UNITY|ESCROW_SWEPT (amount)`, THE OTHER HALF OF `UNITY|FEE`.
;;
;;    File 27 made every fee ASSESSMENT visible. The escrow's other side stayed dark: a
;;    chain's escrow is emptied by `XI_UnityEscrowDrain` on every outbound cross-chain
;;    transfer, and that drain announced nothing. So an indexer could see money entering an
;;    escrow and never see it leave, which makes the balance readable only at the HEAD --
;;    `UR_UnityEscrowBalance` answers for NOW and cannot answer for a past block.
;;
;;    The alternatives were worse. Sampling that read every block on every chain is 28,800
;;    reads a day to observe something that changes rarely. Parsing the departure's result
;;    sentence for the words "Carried N" recovers a number from PROSE -- and that sentence
;;    was reworded twice on 2026-12-11 alone.
;;
;;    With both events the series is exact and derivable:
;;        escrow(chain, block) = SUM(UNITY|FEE where injected = false)
;;                             - SUM(UNITY|ESCROW_SWEPT)
;;
;;    EMITTED ONLY WHEN SOMETHING MOVED. Draining an empty escrow is a no-op returning 0.0;
;;    announcing it would put a row in every indexer for every cross-chain departure from a
;;    chain that owed nothing -- which is most of them.
;;
;;  *** 21, 25, 26 AND 27 ARE ALREADY ON HOMUNCULUS. *** Confirm which module is live by
;;  asking the chain, never the folder:
;;      (stoa-ns.UNITY.UNITY|ESCROW_SWEPT 1.0)   -- present only from THIS file
{RULE}
;;
;;  *** 21, 25 AND 26 ARE ALREADY ON HOMUNCULUS. *** All sent 2026-12-11 and all kept on
;;  disk; this is a NEW file rather than a re-cut of any of them, because re-cutting a
;;  sent transaction rewrites the record of what landed. Confirm which module is live by
;;  asking the chain, never the folder:
;;      (stoa-ns.UNITY.UDC_UnitySubsidy 0.0 "n")   -- present from 26
;;  and for THIS file, emit a fee and look for a `stoa-ns.UNITY.UNITY|FEE` event.
;;
;;  PART 1 -- A DEFECT: THE FEE ROUTING EXISTED TWICE.
;;    `XI_UnityDepart` open-coded the same home-or-escrow branch `XI_UnitySettleFee`
;;    already performs, including its own `(> fee 0.0)` guard where that function already
;;    returns early on zero. Two copies of "where does a fee go" is a change that must be
;;    made twice, and the second is the one that gets forgotten. The departure now calls
;;    the funnel; only the escrow DRAIN stays inline, because draining is not fee routing
;;    -- a chain may be carrying earlier fees home when this transfer contributed none.
;;
;;    IT WAS NOT A COSMETIC DUPLICATION. With two funnels, an event in one of them misses
;;    every cross-chain departure's fee; an event in the two LEAVES instead counts a
;;    carried escrow a SECOND time when it reaches the vault -- the same money moving, not
;;    new activity. One funnel is what makes one emit both complete and non-duplicating.
;;
;;  PART 2 -- `UNITY|FEE (amount, injected)`, A NEW EVENT.
;;    Emitted once per volumetric fee, on the chain and at the block where it was CHARGED.
;;    `injected` is true when it went straight to the vault (home chain), false when it was
;;    parked in this chain's escrow.
;;
;;    NEITHER EXISTING SIGNAL COULD ANSWER THE QUESTION, which is why this is additive
;;    rather than a read:
;;      `UNITY|FeeTally.fee-injected` is CUMULATIVE and chain-0 only. A total read at the
;;        head says nothing about WHEN.
;;      `UVV|INJECT` fires on ARRIVAL and conflates three sources -- fees, voluntary
;;        `C_UVV|Inject` donations, and the coinbase emission share -- carrying only
;;        `amount`, never `XI_UVV|Receive`'s `fee` flag. An indexer cannot separate activity
;;        from the emission SCHEDULE, which is not activity at all.
;;      And both are late and misattributed off chain 0: a fee charged on chain 5 reaches
;;        the vault only when a later departure drains that escrow, recorded under CHAIN 0
;;        at the block of the drain.
;;
;;    NO TABLE, AND DELIBERATELY NOT THE COINBASE. A row per block is 28,800 a day across
;;    ten chains, 10.5 million a year, most of them recording that nothing happened -- and
;;    written on the one path where an abort halts the chain rather than failing a
;;    transaction. An event costs no storage, is paid by the transaction that generated the
;;    fee, and Chainweb indexes it per block per chain for ever.
;;
;;    Pinned by `<<U-FEV1>>`..`<<U-FEV5>>` in `REPL/unity-harness.repl`, including the
;;    regression test that a cross-chain departure emits at most ONE event.
;;
;;  ON MAINNET this folds into file 03, still unsent.
;;
;;  IT ALSO CARRIES, from the superseded files:
;;
;;  IT ALSO CARRIES 25's CHANGE -- A RESULT THAT COULD NOT DISTINGUISH TWO
;;  OUTCOMES AT ALL.
;;  A subsidised cross-chain SELF-move has two possible endings: the daily free
;;  allowance pays for it, or the allowance is gone and the fee is LEVIED. Until
;;  this file both printed the IDENTICAL sentence --
;;      "50.0 Unity departed chain 0 for chain 1. No volumetric fee. Nothing carried."
;;  -- because the published fee is built from `UC_UnityTransferFee`, which
;;  exempts a self-move BY DESIGN, while the levy falls PAST that number inside
;;  `XI_UnitySubsidy`. The note was computed one frame below the caller's
;;  `format` and DROPPED ON THE FLOOR.
;;
;;  FOUND BY AN OPERATOR, NOT BY A TEST, on 2026-12-11 running V71 files 03 and
;;  04 against this mocknet: *"im at tx 4, what is this testing, seems similar to
;;  tx 3 !? it outputed same simulation result"*. The only way to tell them apart
;;  was a balance delta, and the advice given at the time was to read one. That
;;  is a reporting defect, not an operator error -- every other route in the
;;  module names what it did.
;;
;;  WHAT CHANGED. `XI_UnityDepart` now returns `object{{UnityDepartureSchema}}` --
;;  the carried sum AND the subsidy note -- so a caller cannot report one without
;;  the other, and `UC_UnityDepartureSays` joins them the same way on both routes.
;;  The note is APPENDED, not substituted: a levied self-move still departed with
;;  no PUBLISHED fee, and collapsing the two would make the fee line lie the other
;;  way. Self-funded moves get an empty note and read exactly as before.
;;
;;      allowance  "... Gas subsidised by the station; your daily free self-move was used."
;;      levy       "... Gas subsidised by the station; the daily free self-move was
;;                  already used today, so 0.059164733120 was LEVIED on top."
;;
;;  Pinned by `<<SUB-9>>` and the new `<<SUB-14>>` in `REPL/unity-harness.repl`,
;;  which assert the two strings DIFFER -- the assertion the old wording could
;;  not make.
;;
;;  ON MAINNET this folds into file 03, still unsent.
;;
;;  IT ALSO CARRIES, from the superseded files:
;;
;;  IT WAS RE-CUT 2026-12-10 rather than followed by a second full-module file.
;;  The old 21 (gas subsidy) had not been sent yet, and a UNITY transaction is
;;  ~235 KB: shipping 21 then 22 would be twenty 235 KB transactions across ten
;;  chains instead of ten, for no behaviour that one file cannot carry. The size
;;  charge is SEVENTH-POWER in transaction size, so two files of the same size
;;  cost twice one -- there is no packing gain to offset the duplication.
;;
;;  *** THIS ONE CREATES A TABLE. *** `UNITY|FreeMove` does not exist on chain, so
;;  its `create-table` is emitted LIVE while the other eleven stay commented for
;;  upgrade mode. The generated header names it explicitly under "TABLES CREATED
;;  LIVE BY THIS ROUND" -- read that, not the commented list.
;;
;;  WHY THAT GUARD HAD TO BE ADDED FIRST. The generator used to comment out EVERY
;;  `create-table` unconditionally -- correct for a module whose tables all exist,
;;  and catastrophic the first time one gains a new one: silently omitted, deploy
;;  SUCCEEDS, and every read against it aborts later on a path nobody is watching.
;;  Found before it shipped, by the harness: "Table UNITY|FreeMove not found".
;;  And the HEADER still contradicted the body until 2026-12-10, announcing the
;;  new table as commented while the transaction created it.
;;
;;  PART 1 -- THE GAS SUBSIDY.  spec: OuronetInformational/SPEC-unity-gas-subsidy.md
;;    A Unity holder never needs STOA to move Unity. The policy runs ONLY when the
;;    gas station is paying, which the module reads from `chain-data`'s `sender`;
;;    a caller spending their own STOA is untouched, fee and exemption intact.
;;      fee > 0           -> ride free, the move is already paying
;;      fee = 0, ready    -> burn the account's free allowance on THIS chain
;;      fee = 0, spent    -> levy the fee the self-exemption would have waived
;;    Bulk: subsidised iff total fee >= recipients x fee(1.0), so one large leg may
;;    carry dust legs -- owner's rule, stated as FEE because an AMOUNT test is
;;    gameable. Account creation: 100 Unity floor, because the floor is CAPITAL --
;;    the amount is not spent, it lands in the account created.
;;
;;  PART 2 -- THE TAX CHARGES FROM 1.0, which CHANGES WHAT PART 1 MEANS.
;;    With the tax blind below 10, a 5.0 move generated no fee and took the
;;    free-allowance branch. It generates one now, so it takes the FEE branch and
;;    the allowance is never touched. The allowance therefore serves exactly the
;;    case it was specified for -- the CROSS-CHAIN SELF-MOVE, which is exempt by
;;    design and is now the only way a subsidised move can owe nothing. The
;;    branch did not break; it stopped being reachable the other way, which is
;;    the point of closing the hole.
;;
;;    `UC_UnitySubsidyFee` and `UC_UnityBulkSubsidyFees` are DELETED by this file.
;;    They existed only to rescale the 1-10 band for the subsidised path; the base
;;    tax does it for everyone now, so they became pass-throughs -- a second name
;;    for one formula, which is the thing that drifts.
;;
{WHAT_IT_CHANGES};;
;;  SEND TO ALL TEN CHAINS, AND SEND FILE 22 TO CHAIN 0 -- 22 carries the same
;;  rescale in `ouronet-ns.U|DPTF`. One without the other makes native Unity and
;;  wrapped Unity charge different fees on 1-10 units.
;;
;;  Then run the V71 test round against it.
{RULE}
"""



XCH_NOTE = """;;  WHAT IT DOES. Upgrades `stoa-ns.stoic-xchain` in place (same module name,
;;  governed by ns-admin-keyset) so that `UDC_XChainGasGuard` builds the station
;;  guard with a 2,000,000 gas-limit ceiling instead of 850.
;;
;;  *** DEPLOYING THIS CHANGES NOTHING ON ITS OWN. *** `create-user-guard` FREEZES
;;  its arguments: the ceiling is baked into each station's STORED guard closure,
;;  which reads verbatim
;;      {"fun": "util.gas-guards.enforce-below-or-at-gas-limit", "args": [{"int": 850}]}
;;  No module upgrade can reach that number. The ROTATION in the next file is what
;;  applies it -- and that is the same lesson this module already learned once, as
;;  V1, in the other direction.
;;
;;  WHY 2,000,000, AND WHY IT IS NOT A 2,350x BIGGER HOLE. The station pays
;;  `gas-only` at the price floor, so the most it can be made to spend per block
;;  per chain is (block gas limit x floor price) -- and StoaChain's BLOCK gas limit
;;  is also 2,000,000. Filling a block with 850-gas transactions fits 2,352 of
;;  them; filling it with 2,000,000-gas transactions fits one. Same gas, same cost,
;;  ~710 STOA/day under total fleet-wide saturation either way. The ceiling decides
;;  WHICH transactions are eligible, not how fast the money leaves. The full
;;  argument, and the free-riding question it leaves open, is in the module header.
;;
;;  MEASURED, which is why 850 had to move: cross-chain depart 1,244 gas, routed
;;  depart 1,159, bulk far more. At 850 the station funded a simple transfer (595)
;;  and refused every Unity movement that actually needs subsidising.
;;
;;  ALL TEN CHAINS -- a station exists on each, and all ten read 850 on 2026-12-10.
;;
;;  ---------------------------------------------------------------------------
;;  *** SEND THIS AFTER FILE 05. IT IS A DOT-PIN. ***
;;  ---------------------------------------------------------------------------
;;  `stoic-xchain` dot-calls `coin`, so its dependency closure PINS COIN'S HASH --
;;  and this round upgrades `coin` twice, in file 02 and in file 05. Deploy this
;;  before 05 and it is pinned to the INTERMEDIATE coin; 05 then supersedes that
;;  hash and the ROTATION aborts with `hash not blessed`, which reads like a
;;  permissions problem and is not one. Same rule as file 06, same reason.
;;
;;  WHAT IS SAFE THROUGHOUT, and it matters that it is: the station's HOT path --
;;  `enforce-at-or-below-current-min-gas-price`, reached through the guard
;;  PERSISTED on the account -- dot-calls only `coin.UC_MinimumGasPriceANU`, which
;;  is `chain-data` plus four defconsts with NO table read, so there is nothing to
;;  abort. And a persisted `create-user-guard` serialises as a FUNCTION NAME, not
;;  a hash, so it resolves against whatever coin is current. THE STATIONS KEEP
;;  PAYING GAS FOR THE WHOLE ROUND. Only the two ADMIN functions touch coin's
;;  tables -- `create-xchain-gas-account` and `update-xchain-gas-account` -- and
;;  the next file is one of them.
"""

ROT_BODY = """(stoa-ns.stoic-xchain.update-xchain-gas-account true)
(stoa-ns.stoic-xchain.update-xchain-gas-account false)
"""

ROT_NOTE = """;;  THIS IS THE TRANSACTION THAT ACTUALLY CHANGES THE CEILING. The module upgrade
;;  in the previous file only changes what `UDC_XChainGasGuard` BUILDS; the live
;;  stations keep their frozen 850 closure until they are rotated onto a new one.
;;
;;  SIGN WITH ns-admin-keyset. It satisfies BOTH gates: `GOVERNANCE` inside
;;  stoic-xchain, and the admin branch of each account's existing
;;  enforce-or(ns-admin-keyset, ..) guard -- which is what
;;  coin.rotate -> ROTATE -> UEV_Rotate -> CAP_Account enforces.
;;
;;  TWO CALLS, TWO ACCOUNTS: `true` rotates the legacy `kadena-xchain-gas`,
;;  `false` rotates `stoa-xchain-gas`. Both are rotated because both are live and
;;  a half-rotated pair is the state nobody will remember to finish.
;;
;;  *** THEN READ THE GUARD BACK. A SILENT NO-OP LOOKS EXACTLY LIKE SUCCESS. ***
;;      (at "guard" (coin.details "stoa-xchain-gas"))
;;  The nested `enforce-below-or-at-gas-limit` argument must read 2000000. If it
;;  still reads 850, the rotation did not take and every Unity cross-chain move
;;  will go on failing in the gas payer, before UNITY is entered -- which looks
;;  like a contract bug and is not one.
;;
;;  AND THE ACCOUNTS KEEP THEIR BALANCES. A rotation changes the guard in place;
;;  it is not a re-creation. Confirm with (coin.get-balance "stoa-xchain-gas").
;;
;;  NOTE: the stations held ~1,000 STOA each on 2026-12-10, i.e. ~10,000 across the
;;  fleet, not the intended 100,000 per chain. Raising the ceiling does not fund
;;  them; that is a separate transfer.
"""


def banner(kind, title, number, reach, note, mock):
    """One banner shape for both networks, so the two cannot describe themselves differently."""
    head = ([f"{RULE}",
             ";;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***",
             ";;",
             f";;  V70 FOLLOW-UP -- file {number}  ·  {reach}"]
            if mock else
            # THE MAINNET STAMP IS LOAD-BEARING, NOT DECORATION. OuronetUI's
            # `assertRoundTargetMatches` refuses to send a file to the wrong network, and it
            # recognises a mainnet transaction by THIS EXACT STRING. Files 07/08/09 shipped
            # without it on 2026-12-11, so for a day the UI could not tell they were mainnet
            # -- it would have sent them to Homunculus, or a mocknet file to StoaChain,
            # without complaint. Caught by `round-stamp-guard.test.ts`, which walks the round
            # folder rather than trusting a list, which is the only reason it was caught at all.
            [f"{RULE}",
             ";;  *** MAINNET TRANSACTION -- StoaChain, networkId `stoa` ***",
             ";;",
             ";;  This is the REAL round. Target: StoaChain, networkId `stoa`.",
             ";;  The mocknet counterpart is mirrored into `../homunculus/` by",
             ";;  `_coindeploy.py --mock` and is NOT this file.",
             ";;",
             f";;  OURONET DEPLOY -- PureV69, file {number}  ·  {reach}"])
    tail = ([";;",
             ";;  ON MAINNET this is the matching file in PureV69; the body is identical,",
             ";;  because nothing in it is network-dependent."]
            if mock else [])
    return "\n".join(head + [f";;  {title}", RULE, ";;"]) + "\n" + note            + "\n".join(tail) + ("\n" if tail else "") + RULE + "\n"

def dptf_module_only():
    """The `(module U|DPTF ...)` form and nothing above it -- see the header on why."""
    src = open(DPTF_SRC).read()
    i = src.index("\n(module U|DPTF ")
    body = src[i:].strip("\n")
    if "(interface " in body:
        sys.exit("_vttround: the module slice still contains an `(interface ...)` form. "
                 "A deployed interface cannot be upgraded; refusing to emit it.")
    if "deftable" in body or "create-table" in body:
        sys.exit("_vttround: `U|DPTF` has gained a table. Upgrade mode must be decided "
                 "deliberately -- refusing to guess whether to emit `create-table`.")
    # the rescale MUST be present, or this round is a no-op that reads as done
    for needed in ("VTT|RESCALE-FLOOR", "VTT|RESCALE-SCALE", "(* amount scale)"):
        if needed not in body:
            sys.exit(f"_vttround: `{needed}` is missing from U|DPTF -- the source does not "
                     "carry the rescale this round exists to ship.")
    return body



def xchain_module_only():
    """The `(module stoic-xchain ...)` form, with the namespace line. No interface, no tables."""
    src = open(XCHAIN_SRC).read()
    body = src[src.index("(module stoic-xchain GOVERNANCE"):].strip("\n")
    if "(interface " in body:
        sys.exit("_vttround: the stoic-xchain slice contains an `(interface ...)` form.")
    if "deftable" in body or "create-table" in body:
        sys.exit("_vttround: `stoic-xchain` has gained a table -- refusing to guess upgrade mode.")
    if "GAS-LIMIT-CEILING" not in body:
        sys.exit("_vttround: `GAS-LIMIT-CEILING` is missing from stoic-xchain V4 -- the source "
                 "does not carry the ceiling change this round exists to ship.")
    for line in body.split("\n"):
        if "850" in line and not line.lstrip().startswith(";"):
            sys.exit("_vttround: stoic-xchain V4 still passes 850 in CODE:\n  " + line.strip())
    # the predicate name is load-bearing: the live guards reference it by name
    if "defun enforce-at-or-below-current-min-gas-price:bool ()" not in body:
        sys.exit("_vttround: `enforce-at-or-below-current-min-gas-price` was renamed or its "
                 "arity changed. The LIVE account guards reference it BY NAME -- renaming it "
                 "leaves every station unable to pay. See the module header.")
    return '(namespace "stoa-ns")\n\n' + body + "\n"

def build():
    dptf = dptf_module_only()
    dptf_tx = '(namespace "ouronet-ns")\n\n' + dptf + "\n"

    mock03 = open(MOCK_03).read().split("\n")
    # mock 03's own banner runs to the rule line that opens its MOCK-ROUND block; everything
    # from there down is the shared body, which both 03 and 21 carry byte for byte.
    k = next(i for i, l in enumerate(mock03) if "*** MOCK ROUND" in l) - 1
    shared = "\n".join(mock03[k:]).rstrip("\n") + "\n"
    for needed in ("UNITY|VTT-RESCALE-FLOOR", "(create-table UNITY|FreeMove)"):
        if needed not in shared:
            sys.exit(f"_vttround: `{needed}` is missing from the mock UNITY body. Re-run "
                     "`_coindeploy.py --mock <height>` first.")
    if "UC_UnitySubsidyFee" in shared:
        sys.exit("_vttround: the mock UNITY body still defines `UC_UnitySubsidyFee`, which this "
                 "round deletes. Re-run `_coindeploy.py --mock <height>`.")

    # ---------------------------------------------------------------------------------------
    # A TABLE CREATED BY AN EARLIER FILE OF THIS ROUND MUST NOT BE CREATED AGAIN.
    #
    # `_coindeploy.py` decides live-vs-commented from what exists on MAINNET, which is the right
    # question for the mainnet round and the WRONG one here: Homunculus has already run the
    # earlier mock artefacts, so it is ahead of mainnet by exactly those files. `UNITY|FreeMove`
    # is the first case -- file 21 created it on all ten chains on 2026-12-11, and `create-table`
    # ABORTS when the table is there. Emitted live again, file 25 would fail on every chain, and
    # the abort reads like a module or permissions problem rather than a table collision.
    #
    # DERIVED FROM THE SENT FILES, NOT LISTED. A hardcoded `{"UNITY|FreeMove"}` would be correct
    # today and silently wrong the next time a mock re-deploy adds a table -- the same shape as
    # the registry entries that outlived their sites in `_patronslots.py`. Scanning MOCK_SENT for
    # live `create-table` forms means the answer is a fact about the folder.
    already = []
    for rel in MOCK_SENT:
        for line in open(os.path.join(ROOT, rel)).read().split("\n"):
            m = re.match(r"\s*\(create-table ([^)\s]+)\)\s*$", line)
            if m:
                already.append((m.group(1), os.path.basename(rel).split("_")[0]))
    for table, sent_in in already:
        live = "(create-table %s)" % table
        if live + "\n" not in shared:
            sys.exit("_vttround: file %s created `%s` on Homunculus, but the new body no longer "
                     "emits it live -- so this guard is now a dead excuse. Check whether the "
                     "table was renamed or dropped before deleting this entry." % (sent_in, table))
        shared = shared.replace(
            live + "\n",
            ";;ALREADY CREATED ON HOMUNCULUS BY FILE %s -- `create-table` ABORTS on an existing\n"
            ";;table, so re-emitting this would fail the transaction on all ten chains:\n"
            ";;  %s\n" % (sent_in, live))

    xch_tx = xchain_module_only()

    return {
        # MAINNET ONLY, AND THE HOMUNCULUS COPIES ARE NOT THIS TOOL'S JOB. `_coindeploy.py
        # --mock` mirrors the WHOLE mainnet round into `homunculus/` and proves that exactly one
        # line differs; emitting a second, separately-banner-ed copy here put files 22/23/24
        # beside the mirrored 07/08/09 -- two files per transaction, differing only in a comment
        # block. That is the state this tool refuses for file 21, arrived at from the other
        # direction, and it is how the wrong one gets sent.
        OUT_MAIN_DPTF: DPTF_BANNER_MAIN + "\n" + dptf_tx,
        OUT_MAIN_XCH: banner("xch", "stoa-ns.stoic-xchain V4 -- THE GAS-STATION CEILING, 850 -> 2,000,000",
                             "08 of 09", "ALL TEN CHAINS", XCH_NOTE, False) + "\n" + xch_tx,
        OUT_MAIN_ROT: banner("rot", "ROTATE BOTH GAS STATIONS onto the V4 guard",
                             "09 of 09", "ALL TEN CHAINS", ROT_NOTE, False) + "\n" + ROT_BODY,

        # The ONE genuinely Homunculus-only artefact: a RE-deploy of UNITY, needed because the
        # mocknet already ran file 03 and then files 14 and 16 on top of it. A superseding banner
        # is the whole point -- there is no mainnet counterpart to mirror.
        OUT_MOCK_UNTY: UNITY_BANNER_MOCK + "\n" + shared,
    }


def main():
    want = "--write" in sys.argv
    if not want and "--check" not in sys.argv:
        sys.exit(__doc__)
    arts, bad = build(), []

    # ── A SENT FILE IS A RECORD, NOT AN ARTEFACT ────────────────────────────────────────
    #
    # The two modes need OPPOSITE behaviour here, and conflating them is how this check
    # would destroy the gate rather than protect the round.
    #
    # `--write` must REFUSE. The path names bytes that are live on ten chains; regenerating
    # them overwrites the only copy of what landed. That is the file-25 incident verbatim.
    #
    # `--check` must SKIP IT AND CARRY ON. A sent file is FROZEN -- its banner is stamped by
    # hand the moment it ships, recording the send date and how to confirm it from chain --
    # so a fresh build will always differ from it, permanently and correctly. Failing on
    # that would make `_gate.py` RED FOREVER on a condition nobody can clear, and this repo
    # has already written down what that does: a failure that is routine stops being read.
    #
    # Caught 2026-12-12, by running the gate's own command after adding file 28 to
    # MOCK_SENT rather than reasoning about what it would do. The first cut of this change
    # made `--check` exit 1 unconditionally -- gate red, on a tool whose whole purpose is to
    # be believed.
    #
    # NOTHING ELSE IS SKIPPED. In particular the MAINNET counterpart is still compared: it
    # is the file that must track `01_UNITY.pact`, and a Homunculus file going frozen is
    # exactly when the mainnet fold is most likely to be forgotten.
    frozen = [p for p in arts
              if any(os.path.abspath(os.path.join(ROOT, r)) == os.path.abspath(p)
                     for r in MOCK_SENT)]
    if frozen and want:
        sys.exit("vtt round: " + os.path.relpath(frozen[0], ROOT) + " is listed as ALREADY "
                 "SENT and is also this tool's live output. Re-cutting a sent transaction "
                 "rewrites the record of what landed. Give the new cut the next free number.")
    for path in frozen:
        del arts[path]
        print("vtt round: FROZEN -- " + os.path.relpath(path, ROOT) + " is ALREADY SENT; "
              "not compared. Point OUT_MOCK_UNTY at the next free number to cut a new one.")

    for path, text in sorted(arts.items()):
        rel = os.path.relpath(path, ROOT)
        have = open(path).read() if os.path.exists(path) else None
        if have == text:
            print(f"vtt round: clean -- {rel} ({len(text):,} bytes)")
            continue
        if want:
            open(path, "w").write(text)
            print(f"vtt round: wrote {rel} ({len(text):,} bytes)")
        else:
            bad.append(rel + (" MISSING" if have is None else " STALE"))
    # TWO FILES CLAIMING TO BE FILE 21 IS HOW THE WRONG ONE GETS SENT. The gas-subsidy cut of
    # 21 was folded into the file above on 2026-12-10 and deleted; this refuses rather than
    # silently leaving a second candidate in the folder if one reappears. Globbed rather than
    # held in a module constant, because a constant naming a deleted file is a dead path that
    # leaves the tool importable and failing at use -- which is what `_toolpaths.py` reports.
    mockdir = os.path.dirname(OUT_MOCK_UNTY)
    num = os.path.basename(OUT_MOCK_UNTY).split("_")[0]
    others = [p for p in glob.glob(os.path.join(mockdir, num + "_*.pact"))
              if os.path.abspath(p) != os.path.abspath(OUT_MOCK_UNTY)]
    if others:
        sys.exit("vtt round: another file in the round also claims to be file " + num + ":\n  "
                 + "\n  ".join(os.path.relpath(p, ROOT) for p in others)
                 + "\nIts content is carried by "
                 + os.path.relpath(OUT_MOCK_UNTY, ROOT) + ". Delete it.")

    # A SENT FILE THAT HAS GONE MISSING IS WORSE THAN A STALE ONE. Tidying the folder by
    # deleting superseded re-deploys destroys the record of what Homunculus actually ran, and
    # nothing else in the repo holds it -- the mock artefacts are the only copy, because
    # `_coindeploy.py --mock` regenerates from CURRENT source and so always describes now.
    gone = [r for r in MOCK_SENT if not os.path.exists(os.path.join(ROOT, r))]
    if gone:
        sys.exit("vtt round: " + str(len(gone)) + " ALREADY-SENT Homunculus artefact(s) are "
                 "missing:\n  " + "\n  ".join(gone)
                 + "\nThese are the record of what the mocknet ran. Restore them from git.")
    # (The sent-file overlap guard moved ABOVE the comparison loop, because it has to decide
    #  whether to compare at all. See the `frozen` block in `main`.)

    # AND THE SAME HAZARD FROM THE OTHER DIRECTION. This tool briefly emitted homunculus 22/23/24
    # for the U|DPTF and stoic-xchain transactions, which `_coindeploy.py --mock` ALREADY mirrors
    # as 07/08/09 -- so the folder held two files per transaction, identical but for the banner.
    # Caught by reading the directory listing, not by any check, which is why there is one now.
    dupes = sorted(p for n in ("22", "23", "24")
                   for p in glob.glob(os.path.join(mockdir, n + "_*.pact")))
    if dupes:
        sys.exit("vtt round: the Homunculus round holds follow-up file(s) that DUPLICATE the "
                 "mirrored mainnet transactions:\n  "
                 + "\n  ".join(os.path.relpath(p, ROOT) for p in dupes)
                 + "\n`_coindeploy.py --mock` already emits these as 07/08/09, verbatim and with "
                   "a proof that one line differs from the real round. Delete them.")
    if bad:
        sys.exit("vtt round: " + str(len(bad)) + " artefact(s) out of date:\n  "
                 + "\n  ".join(bad) + "\nRun: python3 REPL/tools/_vttround.py --write")
    return 0


if __name__ == "__main__":
    sys.exit(main())
