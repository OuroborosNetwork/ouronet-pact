#!/usr/bin/env python3
"""_cutround.py -- cut a round folder from the generator, without leaving Deploy/1_Pure clobbered.

    python3 REPL/tools/_cutround.py 2026-12-v52-vesta-forge Deploy/PureV52
    python3 REPL/tools/_cutround.py <round-name> <round-folder> --check    # verify, write nothing

WHY THIS EXISTS, and it is a footgun rather than a convenience. `_deploybundle.py` has ONE output
directory, `Deploy/1_Pure`, and no `--out`. So cutting a round is three steps that have to happen
in order, and the middle one is the only one anybody remembers:

    1. `_deploybundle.py --round NAME --round-folder DIR --write`
          -> writes the ROUND's N files into Deploy/1_Pure/01..NN, overwriting the
             FROM-SCRATCH chain that lives there, and writes Deploy/MANIFEST.md as the
             round plan.
    2. copy 01..NN into the round folder, and MANIFEST.md -> DIR/MANIFEST-round.md
    3. `_deploybundle.py --write`
          -> puts Deploy/1_Pure back to the 26-transaction from-scratch chain, which is
             what `--check` (and therefore the gate) compares against.

SKIP STEP 3 AND THE GATE GOES RED WITH A MISLEADING MESSAGE: "Deploy/ does not match the sovereign
sources byte for byte", listing ten STALE files that are not stale at all -- they are the round's,
sitting in the from-scratch chain's slots. Done by hand on 2026-12-01, twice.

IT ALSO VERIFIES THE PROPERTY `--check` CANNOT. `_deploybundle.py --check` does not look inside
`Deploy/PureVn/`, so a regenerated `1_Pure` silently leaves hand-copied round files stale --
exactly the drift `HOW-DEPLOY-ROUNDS-WORK.md` item 10 warns about. `--check` here regenerates the
round into a temporary directory and diffs the round folder against it, byte for byte.
"""
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile

# ---------------------------------------------------------------------------------------------
# PENDING ROUNDS -- (round name, folder). `--check-pending` verifies each; fatal in `_gate.py`.
#
# DROP AN ENTRY WHEN THE ROUND SHIPS. A sealed round's folder is a historical artefact and must
# NOT be re-cut: its sources have moved on, so regeneration would rewrite what was actually sent.
# That is the one direction of error this tool can cause, which is why the list is short and
# explicitly about what is PENDING rather than about what exists on disk.
# ---------------------------------------------------------------------------------------------
PENDING = [
    # 2026-12-v80-inject-goes-short / Deploy/PureV80 -- CUT 2026-12-24, NOT SENT.
    # Ten generated transactions, 30 modules, 3,808,600 gas, plus three hand-written steps at
    # 11/12/13. The round deletes the deb-staleness subsystem and adds TS02-C4.
    #
    # WHY IT EXISTS AS AN ENTRY AT ALL, and it is the fault this check was written for: for the
    # length of its build the folder held ONLY the manual steps 02/03/04, against a step 01 that
    # was never cut, because no `ROUNDS` entry existed for it in `_deploybundle.py`. Nothing went
    # red. `_liveinterfaces.py --check` even reported it in the affirmative -- "PureV80 emits 0
    # interface(s), none already on chain" -- which is the tool stating the round ships no modules
    # in the grammar of success. A round that ships no modules cannot be sent, and the three steps
    # that WERE present are the TAIL: run against the chain as it stands they would create two
    # tables and arm a redirect pointing at a module that is not there.
    #
    # The manual steps were renumbered 02/03/04 -> 11/12/13 when 01..10 were cut, because the old
    # numbers collided with `02_deploy.pact` and `03_deploy.pact`. A round folder whose filenames
    # imply the wrong order is worse than one with no order at all; the first reads as documented.
    #
    # DROPPED 2026-12-24, SENT AND SEALED THE SAME DAY. `Deploy/PureV80/SHIPPED.json` records
    # 14 interfaces confirmed live and 31 modules on chain carrying every name the round's own
    # files declare; `_tableevidence.py --probe` finds 251 of 251 suppressed tables present,
    # which includes the three this round created.
    #
    # THE ENTRY HAD TO GO THE MOMENT IT SEALED, and this tool is what said so: a sealed folder
    # is the RECORD OF THE BYTES THAT REACHED MAINNET, and `--check-pending` re-cuts a pending
    # folder from the CURRENT tree to compare. Leaving the entry would have made the next
    # freshness check rewrite the record of what was actually sent -- a round folder that no
    # longer matches the chain it was built for, reported as fresh.
    # 2026-12-v72-inject-preview-name / Deploy/PureV72 DROPPED 2026-12-19: SENT, and the
    # evidence is the registry itself. `_registry.py --probe` on 2026-12-19 (run as part of
    # PureV74's post-deploy sequence) read `AQP-INFO.INFO_AQP-FVT|InjectCurrent` OFF THE CHAIN
    # and paired it: unpaired 2 -> 1, paired 465 -> 466. The rename this round exists for is
    # live, so the round shipped.
    #
    # WORTH RECORDING HOW LONG THAT WENT UNSEEN, because it is this repo's own documented trap:
    # `Deploy/OURONET-REGISTRY.json` is generated from the CHAIN, but both guards on it compare
    # it to a COPY OF ITSELF. So after V72 landed, the artefact stayed as generated, every guard
    # reported "in sync", and everything derived from it agreed with itself about the OLD
    # surface -- including the Integration chapter's own figures, which only went red once the
    # probe was finally run. The drift was not caused by re-probing; it was REVEALED by it.
    # `--check-pending` also reported the folder STALE at an identical byte count, which is what
    # a shipped round looks like once the tree moves on, and is why a sealed round must never be
    # re-cut.
    #
    # ORIGINAL ENTRY:
    # CUT 2026-12-14, SENT. One module, no interface: renames the cost reader
    # `INFO_AQP-FVT|LightInject` -> `INFO_AQP-FVT|InjectCurrent` so the registry can PAIR it
    # with the entrypoint PureV71 shipped. The reader is live and correct; only the name is
    # wrong, and the registry pairs by name. Keep it here until it lands -- while it is pending,
    # `_registry.py` reads the round's own emitted files and treats the preview as a DEPLOY
    # OWED rather than a gap, a tolerance that evaporates the moment the round is sealed.
    # (tuple removed on shipping -- see the note above)
    # 2026-12-v74-custody-guard-admission / Deploy/PureV74 DROPPED 2026-12-19: SENT and SEALED
    # the same day it was cut. `_liveinterfaces.py --seal PureV74` confirmed 1 module on chain
    # carrying every declared name -- `Deploy/PureV74/SHIPPED.json`. Verified independently by
    # reading the DEPLOYED source back out of `_livemodules.py --probe`: the live
    # `UEV_EnforceGuardProtocol` now reads `contains proto ["k:" "w:" "r:" "u:"]`, so Master
    # Admin custody composites are installable on mainnet. The entry has to go for the reason
    # every sibling below records: re-cutting a shipped round from the current tree would
    # rewrite what was actually sent.
    #
    # ORIGINAL ENTRY, kept as the record of what the round was for:
    # CUT 2026-12-19, SENT SAME DAY. ONE MODULE, ONE TRANSACTION, NO INTERFACE: admits the `u:`
    # principal prefix in `UEV_EnforceGuardProtocol`'s key-based branch, so an account guard may
    # be a composite user-guard -- `(U|G::UEV_GuardOfAny [master-admin, owner])` -- which is what
    # Ouronet Master Admin CUSTODY is. Owner ruling 2026-12-18. `c:`/`m:`/`p:` stay refused; that
    # half is the anti-footgun and `[2.1]_Dalos.repl` <<TX-04>> still pins it by MESSAGE.
    #
    # The signature does not change, so OuronetDalosV4 is neither re-sent nor superseded, and
    # `_dotpin.py --upgrade DALOS` reports nothing dot-calls DALOS -- the closure is this one
    # file. No table, no schema, no init, nothing to backfill.
    # (tuple removed on sealing -- see the note above)
    # 2026-12-v71-light-inject / Deploy/PureV71 DROPPED 2026-12-14: SENT and SEALED.
    # The CustodiansVault gas-ceiling fix -- `AQP-FVT|CC_InjectCurrent` on Talos routing to the
    # already-live `XB_FvtInject`, plus `fresh:bool` on DSP's four settle entrypoints. Two
    # transactions, four modules, 424,361 gas. Seal confirmed 2 interfaces live and all 4
    # modules carrying every declared name.
    #
    # THE SEAL REFUSED ONCE FIRST, as V67's and V68's did, for the same reason: the cached
    # module probe predated the deploy, so it reported `AQP-FVT|CC_InjectCurrent` and
    # `INFO_AQP-FVT|InjectCurrent` missing for names that were live -- the INFO_ one was
    # answering a cost preview on chain at the time. `_livemodules.py --probe` then let it
    # through. Recorded because the message reads like a failed deploy and is not one.
    # 2026-12-v68-leg-classifier / Deploy/PureV68 DROPPED 2026-12-07: SENT and SEALED.
    # One module (04_RPS, no interface bump), one new table, and FOURTEEN per-FVT backfill
    # sends plus two repair steps -- none of which `--check-pending` can diff. Verified on
    # chain after landing: all 14 FVTs `coherent TRUE / unmirrored 0 / mirror-drift 0`,
    # 454 mirror rows, and `unclaimed-count == evictable legs` on the lane the round was
    # diagnosed from (10 == 10, against 28 before).
    #
    # THE SEAL REFUSED ONCE FIRST, exactly as V67's did, and for the same reason: the cached
    # module probe predated the deploy, so it reported `module RPS: missing 13 declared
    # name(s)` for names that were demonstrably live. `_livemodules.py --probe` then let it
    # through. Recorded here because the message reads like a failed deploy and is not one.
    # 2026-12-v67-fee-and-strays / Deploy/PureV67 DROPPED 2026-12-07: SENT and SEALED.
    # `_liveinterfaces.py --seal PureV67` confirmed 1 interface live and 5 modules on chain
    # with every declared name, and wrote SHIPPED.json.
    #
    # THE SEAL REFUSED ONCE FIRST, and the refusal was right to be loud even though it was
    # wrong: it reported `DispenserV12 NOT live`, because the cached probe predated the round.
    # Asked directly, the chain answered that DispenserV12 IS live and DSP implements it.
    # `--probe` then refreshed the cache (106 interfaces, 105 live) and the seal went through.
    # Worth recording because the failure mode reads exactly like "the deploy did not land",
    # and the owner HAD deployed only the DSP module that round -- so the stale cache and a
    # real partial deploy are indistinguishable from the message alone. Re-probe before
    # believing it.
    # 2026-12-v66-agency-name-stem / Deploy/PureV66 DROPPED 2026-12-05: SEALED the same day it
    # was cut. One module, one transaction, no interface -- `AQP-DSA.URC_AgencyDisplayName`
    # derives the triplet's rung stem on chain instead of answering BAR. Confirmed by reading
    # the five live CustodiansVault agencies back: "MythicUnicorn" (the vault owner's
    # admin-name, invisible until this round) plus four derived stems, where every one had
    # read "|" before. `Deploy/PureV66/SHIPPED.json`.
    # IN FLIGHT 2026-12-02 -- the elite-capacity round. Eleven modules, two interface bumps
    # (AcquisitionDominanceV1 -> V2, DispenserV10 -> V11) and one hand-authored create-table
    # step, which `--check-pending` does not and cannot diff. Drop this the moment the owner
    # reports it sent and `_liveinterfaces.py --seal` has written SHIPPED.json.
    # 2026-12-v56-dominance-ceiling / Deploy/PureV56 DROPPED 2026-12-03: SEALED, hours after it
    # was cut. `_liveinterfaces.py --seal PureV56` confirmed AcquisitionDominanceV3 live and
    # byte-identical AND all ELEVEN modules on chain carrying every name the round's files
    # declare -- `Deploy/PureV56/SHIPPED.json`.
    #
    # THE SEAL REFUSED ON THE FIRST ATTEMPT and that is the tool working: the INTERFACE probe
    # was fresh and the MODULE probe was not, so it reported AQP-DOM missing CT_DOM_MAX_SHARE /
    # UC_DominanceCap / UC_EpochRowCap / URC_ScoreBoostedTotal and RPS missing
    # CT_DOM_NO_POINT / URC_MemberFarmWeight / URC_UserDominanceFigure. A seal that trusted the
    # interface alone would have recorded a shipped round against eleven stale modules.
    # `_livemodules.py --probe` (11 fetched) settled it.
    # 2026-12-v55-elite-capacity / Deploy/PureV55 DROPPED 2026-12-03: SEALED. The owner deployed
    # it and `_liveinterfaces.py --seal` confirmed AcquisitionDominanceV2 and DispenserV11 live
    # against the chain -- `Deploy/PureV55/SHIPPED.json`. The entry has to go for the reason the
    # two below record: V56 changes `03b_DOM.pact` and `04_RPS.pact`, so re-cutting PureV55 from
    # the current tree would fold the dominance ceiling into what was already sent as V55.
    # 2026-12-v54-forge-doors / Deploy/PureV54 DROPPED 2026-12-02: SEALED. The owner deployed it
    # and `_liveinterfaces.py --seal` confirmed against the chain that DispenserV10 is live and
    # byte-identical and that DSP carries every name the round's file declares. Unlike V52 below,
    # this round has the evidence on disk -- `Deploy/PureV54/SHIPPED.json`. The entry still has to
    # go, for V52's reason: `03_DSP+.pact` is co-hosted by VestaForge and VestaMinter, so re-cutting
    # PureV54 from the current tree would fold later work into what was already sent.
    #
    # AND A SEALED ENTRY LEFT HERE IS NOW AN ERROR RATHER THAN A SLOW DECAY -- see `sealed()`.
    # 2026-12-v52-vesta-forge / Deploy/PureV52 DROPPED 2026-12-02: the owner reported it
    # deployed ("i have just deployed v52 deploy pipeline which added vesta tokens and
    # dominance point support"), and PureV52/README.md's own facts are already being treated
    # as live (DSP1's Primal mint role from transaction 13, the five real vault ids from its
    # own confirmed-live table) by the VestaMinter work this round (PureV53) builds on. No
    # SHIPPED.json seal exists -- sealing needs a real-chain probe this environment cannot
    # make -- but leaving the entry here would make `--check-pending` demand a RE-CUT, and
    # 03_DSP+.pact is co-hosted by VestaForge (PureV52) and VestaMinter (PureV53): regenerating
    # Deploy/PureV52 from the CURRENT tree would silently fold VestaMinter's code into what was
    # already sent as V52, rewriting a shipped round's history. That is the one direction of
    # error this tool can cause, which this entry existed to prevent.
    #
    # IN FLIGHT 2026-12-03 -- the delegation guard. Ten modules, NO interface bump, no table and
    # no backfill: one function body, two @docs, and eight modules present only because of the
    # dot-pin closure. Drop this entry the moment the owner reports it sent and
    # `_liveinterfaces.py --seal PureV58` has written SHIPPED.json -- and note the seal will
    # confirm ZERO interfaces, which is correct here and not a failed probe.
    # 2026-12-v58-delegation-guard / Deploy/PureV58 DROPPED 2026-12-03: SENT and SEALED -- and it
    # SHIPPED NOTHING. The round carried the dot-pin closure (8 callers) and NEITHER SEED, so RPS
    # and AQP-DOM -- the two modules the round existed to change -- were never in it. Confirmed by
    # re-running the failing read against mainnet after the deploy: the abort was unchanged.
    # The entry still goes, because the bytes in that folder ARE what reached the chain and
    # re-cutting them from the current tree would rewrite that record. PureV59 is the real fix.
    # 2026-12-v59-delegation-guard-seeds / Deploy/PureV59 DROPPED 2026-12-03: SENT, VERIFIED ON
    # CHAIN, then sealed -- in that order, which is the order V58 proved is not optional.
    # `(length (AQP-EVCT.URHC_BuildEvictPlans "CustodiansVault-ps_bB-76OYCJ"))` returned {"int":3}
    # at block 798933, where before the round it aborted on `SWP|Pairs for key: |`. The seal
    # followed the evidence rather than standing in for it: 10 modules confirmed, RPS and AQP-DOM
    # among them -- which is exactly the line V58's seal could not have printed.
    #
    # IN FLIGHT 2026-12-03 -- the AddRewardLink preview. ONE module, no interface, no table,
    # no backfill: `09_AQP-INFO.pact` is a leaf that implements nothing and that nothing
    # dot-calls, so the round is the single transaction it looks like. Drop this entry the
    # moment the owner reports it sent and `_liveinterfaces.py --seal PureV57` has written
    # SHIPPED.json. Re-cutting it after that would be harmless TODAY -- no other work is
    # queued against AQP-INFO -- but the rule is not conditional on that staying true, and
    # the three entries above are each a case where it stopped being true.
    # 2026-12-v57-addrewardlink-preview / Deploy/PureV57 DROPPED 2026-12-03: SEALED, the same
    # day it was cut. `_liveinterfaces.py --seal PureV57` confirmed AQP-INFO on chain carrying
    # every name the round's one file declares, and `_registry.py --probe` rebuilt from the
    # chain with 0 deployed/repo divergences -- the preview now reads
    # `reward-dptf-ids:[string] ... dominance-split:bool`, which is what the round existed to
    # put there. Surface moved f87e2e2cf0cace09 -> 82e32361b330202c.
    #
    # Re-cutting it would be harmless TODAY -- no other work is queued against AQP-INFO -- and
    # the entry goes anyway, because that is the rule rather than a judgement about this round.
    # The three entries above are each a case where "harmless today" stopped being true while
    # nobody was looking at it.
    #
    # IN FLIGHT 2026-12-04 -- the LP-to-farm join. SIXTEEN modules, FOUR interface bumps
    # (AcquisitionScores V14->V15, AcquisitionFarmsVaultsTreasuries V11->V12,
    # TalosStageTwo_ClientThree V17->V18, OUiFourteen V2->V3) and ONE hand-authored
    # create-table step (12) that `--check-pending` does not and cannot diff -- the generator
    # emits that table SUPPRESSED, which is the whole reason the file exists. Drop this entry
    # the moment the owner reports it sent and `_liveinterfaces.py --seal PureV63` has written
    # SHIPPED.json.
    #
    # THE FOURTH BUMP IS THE ONE THAT WOULD HAVE BEEN MISSED. `OUiFourteenV2` is LIVE and the
    # tree added one member to it, but `14_O-UI-FOURTEEN.pact` is in NO deploy chain, so
    # `_liveinterfaces.py` filed it as "backlog, not blocking this round" -- correct right up
    # to the moment this round added the file as `extra`. The file's own comment still read
    # "`OUiFourteenV2` has NOT been deployed", written when that was true and never revisited.
    # 2026-12-v63-lp-farm-join / Deploy/PureV63 DROPPED 2026-12-05: SEALED. `--seal PureV63`
    # confirmed 5 interfaces live and all 16 modules on chain carrying every name the round's
    # files declare, and the repair in transaction 10 landed -- `OuroLpFarm|OURO` read
    # +35.187742843094325223904884 afterwards, with Sum(books) == custody to 24 decimals.
    #
    # THE ENTRY HAS TO GO IMMEDIATELY, and this round is the sharpest case yet for the rule.
    # V64 edits `04_RPS.pact`, which V63 shipped. Re-cutting PureV63 from the current tree would
    # fold the inject-denominator fix into the bytes that were already sent as V63 -- rewriting
    # the record of what reached mainnet, which is the one direction of error this tool exists
    # to prevent. `--check-pending` would have demanded exactly that re-cut the moment RPS was
    # touched.
    #
    # IN FLIGHT 2026-12-05 -- the inject denominator. ONE module, one transaction, NO interface
    # bump: `URC_InjectDenominator` now reads fresh for both classes instead of trusting a
    # delta-maintained mirror that had drifted on 4 of 7 live vault/treasuries (83% of every
    # injection into BloodshedTreasury was stranded on arrival). Drop this entry the moment the
    # owner reports it sent and `_liveinterfaces.py --seal PureV64` has written SHIPPED.json --
    # and note the seal will confirm ZERO interfaces, which is correct here, not a failed probe.
    # 2026-12-v64-inject-denominator / Deploy/PureV64 DROPPED 2026-12-05: SENT, and it BROKE
    # MAINNET. It shipped 04_RPS.pact ALONE and left the eight modules that dot-call RPS running
    # a pinned copy; staking and every step of the evictor aborted on `hash not blessed`. The
    # bytes in that folder ARE what reached the chain and must not be re-cut. PureV65 is the
    # repair -- the same nine files `_dotpin.py --cover` names.
    #
    # 2026-12-v65-dotpin-repair / Deploy/PureV65 DROPPED 2026-12-05: SENT and SEALED.
    # `_liveinterfaces.py --seal` confirmed 19 interfaces live and 67 modules on chain carrying
    # every name the round's files declare -- `Deploy/PureV65/SHIPPED.json`, fingerprint
    # c8c83ac0a284964f50e224e1600e975a -- and `_registry.py --probe` reports 0 deployed/repo
    # divergences across the tree.
    #
    # THE ENTRY GOES, AND HERE RE-CUTTING WOULD DO REAL DAMAGE RATHER THAN MERELY FOLD IN LATER
    # WORK. The round's own 19 interfaces were pinned into `_deploybundle.py`'s LIVE_INTERFACES
    # immediately after the seal, which is correct -- they are live, and the next round that
    # ships a file co-hosting one must NOT re-emit it. But that pin makes the generator STRIP
    # those interfaces from emitted output, so a re-cut of PureV65 would produce files with the
    # interfaces MISSING: the record would claim the round shipped modules against contracts it
    # never carried, and it was the round that INTRODUCED them.
    #
    # The note it replaces said "NINE modules, NO source change", which was true of the repair
    # as first cut and false of what shipped. The owner redefined the round
    # ("v65 is a multideploy stage that 1) deploys ALL existing ouronet-ns modules anew with
    # zero comments 2) fixes all the fucking dot calls") and it went out as 15 transactions /
    # 67 modules / 19 interfaces, with 534 dot calls converted to modrefs, 47 dead facades
    # deleted and `@doc` stripped at emit.
    #
    # 2026-12-v70-latched-score-names / Deploy/PureV70 DROPPED 2026-12-14: SENT and SEALED, the
    # same day it was cut. `_liveinterfaces.py --seal PureV70` confirmed 2 interfaces live and 11
    # modules on chain with every declared name; `_registrylive.py --record` reports 12 current,
    # 0 drifted. The registry now carries `(patron, executor, fvt-id) -> [string]`.
    #
    # THE SEAL REFUSED ONCE FIRST, for the third round running and for the same reason every
    # time: the INTERFACE probe is a separate cache from the module probe, and it predated the
    # deploy, so it reported `AcquisitionFarmsVaultsTreasuriesV14 NOT live` for an interface
    # `describe-module` answers for directly. `_livemodules.py --probe` does NOT refresh it --
    # `_liveinterfaces.py --probe` does. Recorded again because the message reads exactly like a
    # round that did not land.
    #
    # ---------------------------------------------------------------------------------------
    # 2026-12-v75-issuance-stoa-value / Deploy/PureV75 DROPPED 2026-12-20: SENT and SEALED the
    # same day it was cut, to mainnet AND to homunculus. `_liveinterfaces.py --seal PureV75`
    # confirmed 1 module on chain carrying every declared name. Verified independently by asking
    # BOTH chains for TS01-C3's module hash: `9dGNWSvoCIR5qdC4LYChUKaTAqV2QlxbP1d3FJ9MSqc` on
    # each, which is what "deployed to both" looks like when it is measured rather than assumed.
    #
    # SEALING IT EXPOSED A TOOL DEFECT WORTH REMEMBERING. `--seal PureV73` sealed **PureV75** and
    # said so in PureV75's name: `seal()` took no argument and used `active_round()`, the
    # HIGHEST-NUMBERED round. Every prior note in this file writes the name as though it mattered
    # (`--seal PureV74`, `--seal PureV67`, `--seal PureV56`) and none of them was ever read --
    # invisible because rounds normally ship in cut order, so the named round WAS the highest.
    # PureV73 broke that by being cut 2026-12-15, left unsent, and shipped AFTER V75 was cut.
    # Fixed: the argument is honoured and a nonexistent round is refused by name.
    #
    # ORIGINAL ENTRY, kept as the record of what the round was for:
    # CUT 2026-12-20, SENT SAME DAY. ONE MODULE, ONE TRANSACTION, NO INTERFACE: writes
    # `stoa-value` at pool ISSUANCE, which was the one pool-creating path of ten that never
    # wrote it. `SWP|C_IssueStable` and `SWP|C_IssueWeighted` each gain the same one-liner the
    # other nine sites already carry (`C_IssueStandard` is a thin alias onto the former), placed
    # LAST so `XB_DynamicFuelSTOA` cannot invalidate the figure.
    #
    # WHY IT MATTERS: the field is an LP farm member's GHOST WEIGHT, and the sum of those
    # weights is the DENOMINATOR of the farm's reward split -- so enrolment enforces
    # `(> ghost-weight 0.0)` and a freshly issued pool could NEVER be offered to a farm. Not
    # intermittently: deterministically, with a message naming neither the field nor the
    # prerequisite. Found by the live-chain simulator at transaction 14 of a 14-step chain in
    # which every individual transaction is valid and only the SEQUENCE is not.
    #
    # NO BACKFILL IS OWED, measured rather than assumed, because the fix values only pools
    # issued hereafter and a pool already at 0.0 would be stranded for ever: the chain holds
    # exactly ONE pool (`P3`, the primordial `W|SSTOA|OURO|WSTOA`) and its `stoa-value` is
    # 2,688,538.74 because swaps have maintained it. The other eleven category rows are the
    # `BAR` sentinel. Nothing is stranded.
    #
    # KEEP THIS ENTRY UNTIL IT LANDS, then seal and drop it.
    #
    # CUT 2026-12-21, NOT YET SENT. The AQP LONG/SHORT split -- two denormalised indexes replace
    # two `select` scans on the stake path, `AQP-STAKE` carries the cheap client twins, and NINE
    # interfaces bump. Six generated transactions (01..06) plus THREE hand-written ones the
    # generator cannot emit, and the interleaving is the part that matters:
    #
    #     03b  create BOTH tables AND backfill them, in ONE transaction, between 03 and 04
    #     05b  the two IMP seats AQP-STAKE needs, after 05
    #     06b  the two OuronetUI AppReads modules, which are in NO deploy chain, last
    #
    # `--check-pending` diffs only `NN_deploy.pact` and `MANIFEST-round.md`, so the three
    # hand-written files are invisible to it -- exactly as V68's create-table and fourteen
    # backfill sends were. That is why the ordering lives in `README.md` as well as in each
    # file's own header, and why `00_VERIFY_short-indexes.pact` exists: it is the only thing
    # that can tell you afterwards whether `03b` actually ran, and the failure it guards is
    # SILENT (`with-default-read` returns `[]`, which reads as "this farm employs nobody").
    #
    # 2026-12-v76-aqp-short-long / Deploy/PureV76 DROPPED 2026-12-22: SENT and SEALED.
    # `_liveinterfaces.py --seal PureV76` confirmed 10 interfaces live and 18 modules on chain
    # carrying every declared name, first attempt -- unusual for this round shape; V67, V68 and
    # V71 all had to be re-probed first because the cached module probe predated the deploy.
    #
    # VERIFIED BEYOND THE SEAL, because the seal only proves the NAMES landed. The round's own
    # `00_VERIFY_short-indexes.pact` compares both new indexes to the tables they mirror, and on
    # mainnet it returns 14 fvts-with-lanes / 30 lanes-enabled / 14 fvts-with-members /
    # 27 members-enabled and ZERO disagreements on both halves. That is the evidence the
    # create-and-backfill transaction ran AND wrote the right rows -- a table that exists but is
    # empty reads as "this farm employs nobody" and would have been invisible to the seal.
    #
    # ONE DEFECT IN THE VERIFY FILE, found by running it: it opens with
    # `(acquire-module-admin ouronet-ns.RPS)`, which an UNSIGNED /local cannot do -- it returns
    # `Keyset failure (keys-any)`. The acquisition is unnecessary: a cross-module `keys` and
    # `read` both succeed unsigned (that is `_livetables.py`'s whole basis). Fixed in place, since
    # the file is a read and was never part of what was sent.
    #
    # Re-cutting a sealed round would rewrite what was actually sent, so the entry goes.
    #
    # PureV77 IS HAND-ASSEMBLED AND DELIBERATELY NOT LISTED HERE, 2026-12-22. It ships ONE module,
    # `09_AQP-INFO.pact`, and that module is in NO DEPLOY CHAIN -- the planner never globs it, so
    # `also` produces an empty plan and `extra` needs an anchor module that is in the same round,
    # of which there is none. Both were tried; the second fails with
    # `cannot place 09_AQP-INFO.pact -- anchor 04_TS02-C3.pact is not in this round`.
    #
    # Listing it anyway would make `--check-pending` red forever against a plan the generator
    # cannot produce, which is the shape of a routine failure that stops being read. V76's
    # `06b_APPREADS_OuronetUI.pact` is the precedent: a module in no deploy chain is carried by a
    # hand-written transaction, and the round folder is assembled rather than cut.
    #
    # `_liveinterfaces.active_round()` is the highest-numbered `Deploy/PureV<n>/` regardless of
    # how it got there, so PureV77 is still the ACTIVE round and `_registry.py` still grants it
    # the pending-round tolerance for the eleven previews it owes.
    # 2026-12-v81-elite-choke-point / Deploy/PureV81 -- CUT 2026-12-26, NOT SENT.
    # Sixteen generated transactions, 70 modules, 7,077,574 gas, plus one hand-written backfill at
    # step 17. The round replaces an ENUMERATION with a CHOKE POINT: the two per-account balance
    # writers in the system now adjust a stored Elite-Auryn total and recompute the tier from it,
    # so a movement that skips the update would have to skip the balance write.
    #
    # STEP 17 NEEDS NO REGENERATION. It was first cut as 223 hard-coded totals plus the
    # instruction "regenerate immediately before sending" -- and 78.21 Elite-Auryn moved on chain
    # during the hours that generator was being written, which is what an instruction is worth.
    # It is now SELF-COMPUTING: a top-level block is a transaction rather than module code, so it
    # has no deploy-order constraint and reads DPTF's registry and DALOS's account table directly.
    # Gated by `REPL/CANARY-v81-backfill.repl`, which loads the shipped file byte for byte.
    ("2026-12-v81-elite-choke-point", "Deploy/PureV81"),
]

SEAL = "SHIPPED.json"
TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(TOOLS))
PURE = os.path.join(ROOT, "Deploy", "1_Pure")
# Everything a round-mode `--write` touches besides 1_Pure. Each is restored by the final
# default-round `--write`, but they are saved too so a crash between the two leaves no damage.
SIDECARS = ("Deploy/MANIFEST.md", "Deploy/TABLES.md", "Deploy/2_Init/README.md")


def bundle(*args):
    r = subprocess.run([sys.executable, os.path.join(TOOLS, "_deploybundle.py")] + list(args),
                       cwd=ROOT, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def sealed(rel):
    """Fingerprint of the seal in `rel`, or None -- the round has not been recorded as shipped.

    WHY `--check-pending` HAS TO ASK THIS. It re-cuts every PENDING round and diffs it against the
    generator, which is right for a round still being built and WRONG for one that has shipped: a
    shipped round's folder is the historical record of the bytes that reached mainnet, and the tree
    has moved on since. So the moment a round is sealed, this tool's own check becomes a demand to
    rewrite history -- which is the single direction of error the module docstring says it exists
    to prevent.

    The fix is not "remember to drop the entry". That is what the entry for PureV52 above is: a
    paragraph of prose explaining that a drop was remembered once. `_patronslots.py` learned the
    same lesson the expensive way -- five of its registered waivers had OUTLIVED THEIR SITES,
    because it verified that each registered expression still matched the source and never asked
    whether the site still existed. A registry that cannot report its own staleness reports clean
    forever. A seal on disk is evidence the chain produced; if it is there, the entry is wrong, and
    saying so is one `os.path.exists` away."""
    p = os.path.join(ROOT, rel, SEAL)
    if not os.path.exists(p):
        return None
    try:
        return json.load(io.open(p, encoding="utf8")).get("fingerprint")
    except (ValueError, OSError):
        # A CORRUPT SEAL IS NOT A MISSING ONE. Returning None here would silently re-cut a shipped
        # round, so it is surfaced as a sentinel the caller reports rather than swallowed.
        return "<unreadable>"


def main():
    if "--check-pending" in sys.argv:
        rc = 0
        for rnd, rel in PENDING:
            if not os.path.isdir(os.path.join(ROOT, rel)):
                print(f"round folder {rel}: MISSING -- it is registered as PENDING in "
                      f"_cutround.py. Cut it, or drop the entry.")
                rc = 1
                continue
            fp = sealed(rel)
            if fp is not None:
                print(f"round folder {rel}: registered PENDING but SEALED as shipped "
                      f"(fingerprint {fp}).")
                print(f"      A sealed round's folder is the record of the bytes that reached "
                      f"mainnet; re-cutting it from the current tree would REWRITE that record.")
                print(f"      Drop its entry from PENDING in REPL/tools/_cutround.py.")
                rc = 1
                continue
            rc |= cut(rnd, rel, True)
        if rc == 0:
            print("cut round: clean -- "
                  + (f"every pending round folder ({len(PENDING)}) matches the generator."
                     if PENDING else "no round is pending; every cut round is sealed."))
        return rc
    av = [a for a in sys.argv[1:] if not a.startswith("--")]
    if len(av) != 2:
        sys.exit(__doc__)
    return cut(av[0], av[1], "--check" in sys.argv)


def cut(rnd, rel, check):
    av = [rnd, rel]
    folder = os.path.join(ROOT, rel)
    if not os.path.isdir(folder):
        sys.exit(f"_cutround: no such round folder: {av[1]}")

    stash = tempfile.mkdtemp(prefix="cutround-")
    shutil.copytree(PURE, os.path.join(stash, "1_Pure"))
    for rel in SIDECARS:
        p = os.path.join(ROOT, rel)
        if os.path.exists(p):
            shutil.copy2(p, os.path.join(stash, os.path.basename(rel) + ".sidecar"))
    try:
        rc, out = bundle("--round", rnd, "--round-folder", av[1], "--write")
        if rc != 0:
            print(out)
            sys.exit(f"_cutround: round generation FAILED for {rnd}")
        emitted = sorted(f for f in os.listdir(PURE) if f.endswith("_deploy.pact"))
        # The round emits 01..NN CONTIGUOUSLY; anything past NN is a leftover from the
        # from-scratch chain and must not be copied into the round folder.
        n = len([l for l in out.splitlines() if "DEPLOY" in l and "module(s)" in l])
        if not n:
            sys.exit("_cutround: could not read the transaction count out of the plan")
        want = [f"{i:02d}_deploy.pact" for i in range(1, n + 1)]
        missing = [w for w in want if w not in emitted]
        if missing:
            sys.exit(f"_cutround: plan says {n} transaction(s) but {missing} were not emitted")

        bad = []
        for w in want:
            src, dst = os.path.join(PURE, w), os.path.join(folder, w)
            if check:
                a = open(src, "rb").read()
                b = open(dst, "rb").read() if os.path.exists(dst) else b""
                if a != b:
                    bad.append(f"STALE   {av[1]}/{w}  "
                               f"({len(b):,} bytes on disk, {len(a):,} regenerated)")
            else:
                shutil.copy2(src, dst)
        # a round file the plan no longer produces is as wrong as a stale one
        for f in sorted(os.listdir(folder)):
            if f.endswith("_deploy.pact") and f not in want:
                bad.append(f"ORPHAN  {av[1]}/{f}  (the plan emits {n} transaction(s))")
        man = os.path.join(ROOT, "Deploy", "MANIFEST.md")
        mdst = os.path.join(folder, "MANIFEST-round.md")
        if check:
            a = open(man, "rb").read()
            b = open(mdst, "rb").read() if os.path.exists(mdst) else b""
            if a != b:
                bad.append(f"STALE   {av[1]}/MANIFEST-round.md")
        else:
            shutil.copy2(man, mdst)
    finally:
        # ALWAYS, and this is the whole point of the file.
        shutil.rmtree(PURE)
        shutil.copytree(os.path.join(stash, "1_Pure"), PURE)
        for rel in SIDECARS:
            s = os.path.join(stash, os.path.basename(rel) + ".sidecar")
            if os.path.exists(s):
                shutil.copy2(s, os.path.join(ROOT, rel))
        rc2, out2 = bundle("--write")
        if rc2 != 0:
            print(out2)
            print("_cutround: !! the restoring `--write` FAILED -- Deploy/1_Pure may be the "
                  "ROUND's files rather than the from-scratch chain. Re-run "
                  "`python3 REPL/tools/_deploybundle.py --write`.")
        shutil.rmtree(stash, ignore_errors=True)

    if bad:
        print(f"round folder {av[1]} is NOT fresh ({len(bad)}):")
        for b in bad:
            print("   " + b)
        print("Re-cut it:  python3 REPL/tools/_cutround.py %s %s" % (rnd, av[1]))
        return 1
    print(f"round folder {av[1]}: {'fresh' if check else 'written'} -- "
          f"{n} transaction(s) + MANIFEST-round.md, Deploy/1_Pure restored")
    return 0


if __name__ == "__main__":
    sys.exit(main())
