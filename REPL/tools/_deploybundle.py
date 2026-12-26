#!/usr/bin/env python3
"""_deploybundle.py -- batch the deploy chain into the fewest transactions under the gas cap.

WHAT THIS IS FOR. Deploying Ouronet means sending 78 module definitions plus a set of
initialisation calls, in an order where every module may only reference modules already on chain.
Sent one per transaction that is 78 signatures. StoaChain's block gas limit is 2,000,000 and the
whole deploy measures about 9.6M, so the same work fits in a handful of transactions if the modules
are batched in order and under the cap.

WHY BATCHING MODULES IS SAFE, and it is worth stating because it is the load-bearing assumption:
every `.pact` file in this tree is SELF-CONTAINED. All 228 `create-table` calls live inside the
module files (verified: zero in the deploy REPLs), and no `.pact` carries its own `(namespace ...)`
line -- the transaction supplies it. So a batch is literally one namespace line followed by N module
files concatenated in deploy order. Nothing is rewritten.

WHAT IS *NOT* BATCHED, and must not be. Between runs of module deploys the chain performs
initialisation -- registering inter-module policies, seeding constants, minting genesis supply.
Those are barriers: a module deployed after an init may depend on it having run. This tool never
merges across one, and it never reorders anything.

THE GAS FIGURES ARE REPL FIGURES. They come from `env-gasmodel "table"` measured by running the
deploy chain, which is the same model the chain uses but not the same thing as a real transaction:
there is per-transaction overhead this does not include, and signature verification is not in it.
That is why the default budget is well under 2,000,000. TREAT THE BATCHES AS A PROPOSAL TO VALIDATE
ON TESTNET, not as a guarantee.

usage:
  python3 REPL/tools/_deploybundle.py            report the plan, write nothing
  python3 REPL/tools/_deploybundle.py --write    emit Deploy/
  python3 REPL/tools/_deploybundle.py --budget N override the per-transaction gas budget
"""
import datetime
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REPL = os.path.join(ROOT, "REPL")
OUT = os.path.join(ROOT, "Deploy")
PURE = os.path.join(OUT, "1_Pure")
INIT = os.path.join(OUT, "2_Init")
ASSETS = os.path.join(OUT, "3_Assets")

# Forms that exist only inside the REPL and have no meaning in a real transaction. `env-sigs`
# becomes the transaction's signer list, `env-chain-data` becomes its metadata, `print`/`expect`
# are test scaffolding. They are reported, not emitted as code.
# `namespace` is skipped because each emitted file writes its own as the first line; keeping the
# block's copy too produced a duplicate and counted it as a deployable form, which inflated every
# "N form(s)" header and hid the blocks that are pure scaffolding.
REPL_ONLY = ("namespace", "print", "expect", "expect-failure", "expect-that", "env-sigs", "env-data",
             "env-gas", "env-gasmodel", "env-gaslimit", "env-chain-data", "env-hash",
             "env-keys", "env-enable-repl-natives", "begin-tx", "commit-tx", "rollback-tx",
             "typecheck", "load", "verify")

# Heuristics for "this block is a SANDBOX FIXTURE, not a deployment step". Not a decision -- a
# flag. Getting this wrong in either direction is costly: a missed init breaks the deploy, and a
# fixture shipped to mainnet creates test accounts on a live chain.
FIXTURE_HINTS = ("alice", "bob", "Testing", "Fuel", "test account", "sandbox",
                 "PopulateB", "PopulateN", "Stoa root coin")

# ---------------------------------------------------------------------------------------------
# THIS FOLDER IS A PER-ROUND SCRATCHPAD, NOT A GENESIS SCRIPT.
#
# Ouronet is already live. A deployment round redeploys the modules whose code changed and runs
# only the init that round needs -- not the 92-step chain that would build the chain from nothing.
# The first version of this tool emitted all 78 modules and all 68 init steps, which is the right
# answer to a question nobody asked.
#
# A ROUND is defined by which interfaces bumped. Pact's cascade rule does the rest: bump interface
# B and every module naming B must redeploy, and so must every module naming an interface that
# names B. Measured for the 2026-09-18 bump: 53 modules, driven almost entirely by IgnisCollector,
# which 51 files reference because it owns OutputCumulator.
# The two NFT minters, and why they are kept rather than deleted (owner, 2026-09-21).
#
# BLOODSHED and NOSFERATU were deployed for ONE job: minting their NFT collections in bulk,
# because doing it one at a time was impractical. That job is DONE, so they are not needed for
# normal operation -- but they are the only bulk-edit path those collections have, so if the
# collections ever need a mass modification, these are what does it.
#
# Therefore: NOT deleted, NOT redeployed now. What they need is a REFACTOR -- they call into
# dependencies and interfaces that have moved a long way since they were written, so the local
# source is very likely stale against both the tree AND the chain. BLOCKED ON A LIVE READ before
# anything ships: the live module must be compared with the local one first.
BLOODSHED = (
    "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection; "
    "the mint has happened, so it is not needed in normal operation. KEPT because it is the only "
    "bulk-modification path for that collection if one is ever needed. Needs a REFACTOR to the "
    "current interfaces before any redeploy, and a LIVE COMPARISON first -- the live module may "
    "differ from this source. Excluded until both are done."
)

ROUNDS = {
    "2026-11-v47-latch-scope-and-stale-reads": {
        "why": "THREE CORRECTIONS THE V46 ROUND LEFT BEHIND, none of which changes a signature. "
               "\n\n"
               "ONE -- A DELEGATION VAULT COULD BUY AN INERT LATCH. "
               "`FVT|C>LATCH-FARM-TEMPLATE` admitted on `fvt-class = 0` alone, while "
               "`UEV_FarmMembershipOk` -- the only reader of a farm template -- returns EARLY on "
               "`dsa-family-id != BAR`, because a delegation vault has its own template "
               "(`DSA|Template`). A delegation vault IS class 0. So the latch succeeded, charged, "
               "wrote a template, and nothing ever read it. An inert latch is worse than a refused "
               "one: it reports protection that is not there. Both the latch and the clear now "
               "carry the SAME PAIR of conditions the membership gate carries. "
               "\n\n"
               "MEASURED ON MAINNET, 2026-11-27, before the fix: of 14 live aggregators exactly "
               "three are class 0 -- `OuroLpFarm` and `SilverStoaLpFarm` (both BAR, both already "
               "latched) and `CustodiansVault` (family "
               "`F|OURO-...|AURYN-...|ELITEAURYN-...`, UNLATCHED). So the one aggregator the old "
               "gate would have let through was the delegation vault, and it was the only "
               "class-0 row still latchable. Nothing was lost; the next latch would have been "
               "the wrong one. "
               "\n\n"
               "THE TEST IS ATTRIBUTABLE BY MESSAGE, and it had to be. The grand-tour vault has "
               "ZERO members, so the OLD code refused it anyway -- four checks later, at the "
               "enabled-member count. A test asserting only that the latch fails would have "
               "passed against the unfixed module and proved nothing. `Kursan/dsa-grand-tour.repl` "
               "<<GT-12b>> asserts the FAMILY message; with the guard deleted it fails with "
               "\"...ONE enabled member...\" instead. "
               "\n\n"
               "REACH, STATED HONESTLY: OuronetUI never offered this. `VaultsMgmt` derives "
               "`isFarm` from `aggregatorKind(fvtClass, dsaFamilyId)`, so a delegated vault "
               "renders no Latch button at all and `latchBlockedReason` refuses it anyway. The "
               "gap was reachable only by calling the Talos entrypoint DIRECTLY, and the cost "
               "fell on the caller (their own gas and IGNIS, for a write nothing reads). So this "
               "is defence in depth on a public entrypoint, not a live exposure -- it rides a "
               "round carrying two real fixes rather than justifying one of its own. "
               "\n\n"
               "TWO -- `DEMIPAD.URC_Acquire` WAS LYING, AND SOMETHING BELIEVED IT. It returned "
               "`coin.TRANSFER` cap descriptions for the four donation legs, which V46 moved to "
               "coin's UNMANAGED `C_Transmit`, and its @doc called them \"the cap descriptions "
               "the UI must SIGN\". `OuronetUI/src/kadena/sparkBuy.ts` read it, parsed them and "
               "attached them SCOPED -- and a scoped signature cannot satisfy the bare "
               "`enforce-guard` that `C_Transmit -> X_TRANSFER -> DEBIT` reaches. "
               "\n\n"
               "IT BIT ONLY SEPARATED KEYS, and that is worse than biting everyone. `sparkBuy` "
               "also passes an UNSCOPED `guardAccount`, and `SparkSale.tsx` sets "
               "`guardKeyPairs = payerKeyPairs` when the payer key and the DALOS guard key "
               "coincide -- the ordinary self-custody setup. There the unscoped signer carried "
               "the stoa account's own key and satisfied the guard INCIDENTALLY, so the buy "
               "worked. Only an account whose payer key DIFFERS from its guard key was refused: "
               "invisible to anyone testing with one key, which is how it reached mainnet. "
               "CORRECTED HERE after first being written up as \"every purchase refused\", "
               "which the caller disproves. The read now returns "
               "`[]`. Its SIGNATURE is kept (declared on `DemiourgosLaunchpadV3` and on four "
               "citizen launchpad interfaces; deleting it cascades through all five). "
               "\n\n"
               "THREE -- the last `install-capability` tombstone, in `C_UnwrapUrStoa`, and "
               "`UC_SlippageFactor`'s @doc, which still described padding caps that no longer "
               "exist. `UC_SlippageFactor` does NOT gain the non-negative guard that "
               "`[5.3]_Launchpad.repl` reports as a finding: a `UC_` takes no `enforce`, so the "
               "guard means `UCv_`, which bumps `DemiourgosLaunchpadV3` and churns five modules. "
               "With the per-leg caps gone a negative slippage shrinks `max-cost` and the buy "
               "merely FAILS rather than under-authorising, so the trap is a UX one and the UI "
               "already clamps it to [0, 50]. Recorded, not bought. "
               "\n\n"
               "NO INTERFACE BUMPS. Nothing's arity or name moved; the three modules ship as "
               "modules.",
        "interfaces": [],
        "also": [
            "1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
        ],
        "new": [],
        "extra": [],
        "init": [],
        "excluded": {
            # REGISTERED 2026-11-27, and it had been unaccounted since PureV42. The coverage
            # check reported it as NEITHER PLANNED NOR EXCLUDED on every round since, which is
            # the one state this map exists to forbid -- an absent module is indistinguishable
            # from a forgotten one. It is LIVE (`OUiFifteenV2`, signatures match, bytes
            # identical to the tree), so it was neither; nothing was pending for it.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact":
                "LIVE as OUiFifteenV2, but in NO DEPLOY CHAIN -- deployed by hand, like "
                "13_O-UI-THIRTEEN and 14_O-UI-FOURTEEN. AppReads load from "
                "REPL/modules/APPREADS-OuronetUI.repl, which the planner does not glob.",
        },
    },
    "2026-11-v46-unmanaged-native-movers": {
        "why": "OURONET STOPS MOVING NATIVE STOA WITH A MANAGED CAPABILITY. "
               "\n\n"
               "`coin.TRANSMIT` and `coin.TRANSFER` differ in exactly one word -- `@managed` -- "
               "and both compose the same `X_TRANSFER`, whose `DEBIT` enforces "
               "`(enforce-guard (UR_Guard sender))`. So the SENDER IS STILL PROVEN; what is "
               "given up is the amount BOUND. That bound is what made the old path unusable "
               "for a caller whose amount is COMPUTED: a managed capability must be installed "
               "with a number, and `(get-balance ...)` has no number at signing time. "
               "`12_LIQUID.pact` carried the scar -- a commented-out "
               "`(install-capability (ref-coin::TRANSFER lq-stoa stoa-patron amount))` above "
               "the line `;;Capability is added instead in the JavaCode`. "
               "\n\n"
               "IT IS NOT ONLY WRAP/UNWRAP. `XB_MoveDalosFuel` is the bottom of the STOA "
               "COLLECTION path -- `XB_CollectStoaFull` -> `XB_CollectDalosFuel` -> four moves "
               "fanning a patron's payment out to the demiurgoi -- so every STOA-priced "
               "operation needed FOUR signed `coin.TRANSFER` caps at exact split amounts. "
               "Changing the one mover removes all of them. "
               "\n\n"
               "ALL 17 `install-capability` FORMS ARE DELETED, AND THAT IS NOT TIDYING. "
               "Measured 2026-11-26: installing an UNSIGNED managed capability THROWS when the "
               "signer is unscoped -- which is precisely the case this change enables. Left in "
               "place they would have broken every launchpad purchase made with a dynamic "
               "amount. `DEMIPAD.CAP_Acquire` existed only to pre-install them and is now a "
               "no-op; its SIGNATURE is kept because it is declared on `DemiourgosLaunchpadV3` "
               "and called by four citizen launchpad modules, so deleting it would bump the "
               "interface and churn all four for no functional gain. "
               "\n\n"
               "NOT CHANGED: Unity wrap/unwrap, which never touches `coin` (it routes through "
               "`stoa-ns.UNITY`'s own deposit/release entrypoints, and that module's own doc "
               "says an ordinary transfer is the WRONG instrument there); and the DPTF legs, "
               "which have no managed capability and no transmit variant at all. "
               "\n\n"
               "NO INTERFACE BUMPS. No signature moved -- `XB_MoveDalosFuel` keeps its "
               "`(executor, executee, amount)` shape -- so `IgnisCollectorV4` does not bump and "
               "its 52 consumers are untouched. The five modules ship as modules. "
               "\n\n"
               "THE UI MUST FLIP AT THE SAME MOMENT. There is NO signature that works on both "
               "sides: a scoped `coin.TRANSFER` works before and fails after; an unscoped "
               "signature fails before and works after. Measured, not assumed. "
               "See `OuronetInformational/modules/stoa/native-movers.md`.",
        "interfaces": [],
        "also": [
            "1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/13_OUROBOROS.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact",
        ],
        "new": [],
        "extra": [],
        "init": [],
        "excluded": {},
    },
    "2026-11-v28-blessed": {
        "why": "THE BLESSED SPECIAL TRUE-FUNGIBLE -- `B|`. A fourth special variant beside "
               "Frozen, Reserved and Sleeping, built to the owner's spec of 2026-11-18 and "
               "built as if it had existed from the beginning, which is what makes this round "
               "the size it is. "
               "\n\n"
               "WHAT IT IS. A `B|` token is a freely transferable wrapper of an ordinary DPTF "
               "carrying a FLAT 25% transfer fee that is INNATE: `XB_IssueFree` branches on the "
               "`B|` prefix and writes `fee-toggle`/`fee-promile`/`fee-target`/`fee-lock` in the "
               "insert itself, so there is no moment at which a Blessed token exists without its "
               "fee, and `UEV_FeeIsMutable` is composed into all four fee capabilities so there "
               "is no door that changes it afterwards. `fee-lock` alone would not have been "
               "enough -- it is a PRICE, not a guarantee: `C_ToggleFeeLock false` reopens it for "
               "`UC_FeeUnlockPrice`. The fee targets `DALOS|SC_NAME`, where IGNIS gas lands. "
               "\n\n"
               "AND IT IS FREELY TRANSFERABLE, WHICH IS THE OTHER HALF OF THE SAME RULE (owner, "
               "2026-11-18: *\"blessed variant must not be transfer restricted, it\'s freely "
               "transferable, but it has this 25 percent tax\"*). A 25% tax on a token nobody may "
               "move collects from nobody. So `UEV_TransferRoleIsMutable` refuses to grant a "
               "transfer role on a `B|` token at all -- the mirror image of the fee guard, and "
               "the reason the first cut of this work was WRONG: built as Frozen\'s exact twin, "
               "a Blessed token inherited the transfer role VST grants itself at creation and no "
               "ordinary holder could move it, which made the fee decorative. `C_CreateBlessedLink` "
               "diverges from the Frozen/Reserved path at exactly one line (fr-tag 3 returns EOC "
               "instead of toggling the role). "
               "\n\n"
               "THE THREE POOL CLAUSES, two refusals and one admission. SWP refuses it at pool "
               "issuance -- GENUINELY NEW LOGIC, because a full read of the SWP family found no "
               "prefix or eligibility filtering anywhere -- and the guard MAPS OVER EVERY LEG, "
               "since a rule that inspects one member of a list is a rule the second member walks "
               "around. ATS refuses it by one more entry in an exclusion list that already "
               "existed. AQP ADMITS it, by the STORED LINK and never by prefix surgery: a `B|` "
               "token is separately minted with its own block-hash suffix, so "
               "`URC_StakeTrueFungibleDptfMatchesPool` compares against `UR_Blessing asset-id`, "
               "which is the same correction the frozen-leg defect forced on that function. "
               "Being stakeable there is the variant\'s whole purpose. "
               "\n\n"
               "THE VAULT LEGS ARE EXEMPT, AND NOTHING WAS WRITTEN TO MAKE THEM SO. "
               "`UR_AccountRoleFeeExemption` folds in `DALOS::UR_AutonomicRoles`, which lists the "
               "eight sovereign Smart Ouronet Accounts -- AQP and VST among them -- so a stake "
               "into a vault and an unstake out of one are untaxed by virtue of WHO holds "
               "custody. Pinned by `modules/VST.repl <<VST-B8>>` precisely because it is "
               "inherited: drop `GOV|AQP|SC_NAME` from that list and no Blessed assertion "
               "elsewhere changes while every vault stake silently starts paying 25%. "
               "\n\n"
               "WHY THE ROUND IS 60 MODULES IN 21 TRANSACTIONS. `blessing-link` is a new FIELD "
               "on `DPTF|PropertiesSchema`, and the owner\'s instruction was to build the variant "
               "*\"directly as if it existed from the very begining, no matter how many modules "
               "and interfaces we have to bump\"*. `DemiourgosPactTrueFungibleV3 -> V4` is the "
               "seed; closing the cascade to FIXPOINT took 39 interfaces across 217 consumer "
               "files. That is 60 of the deploy chain\'s 81 modules -- NOT all of them, and the "
               "21 left out are not a rounding error: the Stage-1 utilities bar `U|VST`, "
               "`01_DALOS`, `04_BRD`, `14_SWPT`, four DPDC sub-modules, `00_AQP-SCHEMAS` and "
               "`02_KBunnies` name no bumped interface AND are byte-identical to the last shipped "
               "checkpoint (verified both ways). Shipping `00_AQP-SCHEMAS.pact` in particular "
               "would re-send the already-live `AcquisitionSchemasV5` and ABORT its transaction. "
               "\n\n"
               "TWO OF THE 39 WERE FOUND BY TOOLS AND NOT BY THE CASCADE, and that is the finding "
               "worth carrying forward. `_ifacecascade.py` walks from a hardcoded `SEED_38` whose "
               "members it treats as already handled, and TWO of this cascade\'s targets were in "
               "it: `InfoOneV3` (caught by this file\'s md5 comparison against the "
               "`LIVE_INTERFACES` pin) and `SwapperMtxV5` (caught by `_liveinterfaces.py --check` "
               "against the assembled round, reporting SIGNATURES DIFFER -- its `UR_PoolState` "
               "declares `object{SwapperLiquidityV3.PoolState}`, rewritten to V4). Either would "
               "have shipped modules against a contract the chain does not have, SILENTLY, which "
               "is worse than the abort a pin exists to prevent. The seed is now DERIVED -- "
               "\"tree interfaces not yet on chain\" -- so it cannot rot; re-running the cascade "
               "after the fix reports a clean fixpoint. "
               "\n\n"
               "NO NEW IGNIS PRICE KEY, verified rather than assumed (checklist item 7). "
               "`URCi_Bless` and `URCi_CreateSpecialTrueFungibleLink` are AGGREGATES over legs "
               "that already have op-keys; `02_IGNIS.pact` ships only because it declares "
               "`OuronetInfoV4`. "
               "\n\n"
               "THE REPAIR IS A FIELD BACKFILL AND IT IS OPTIONAL FOR CORRECTNESS. `UR_Blessing` "
               "uses the backfill-tolerant pattern `UR_Hibernation` already uses -- a "
               "`read`-with-field-list returning `{}` on a row that predates the field, defaulted "
               "to `BAR` -- so every pre-existing DPTF reads as \"no blessing\" without any "
               "migration. The repair writes the field explicitly anyway, so the state is on the "
               "row rather than in the absence of a value. See the round folder.",
        "interfaces": [
                       "AcquisitionAnchorsV4", "AcquisitionFarmsVaultsTreasuriesV8", "AcquisitionPoolsV4",
                       "AcquisitionRewardCostsV2", "AcquisitionRewardEvictionV3", "AcquisitionRewardPerShareV9",
                       "AcquisitionScoresV8", "AcquisitionVacateV7", "AutostakeUsageV5",
                       "BrandingUsagePrimaryV4", "BrandingUsageSecondaryV4", "BrandingUsageTertiaryV4",
                       "CodexV5", "DemiourgosPactTrueFungibleV4", "DpdcFragmentsV4",
                       "DpdcIssueV4", "DsaV4", "EquityV6",
                       "InfoOneV4", "InfoTwoV4", "OuroborosV4",
                       "OuronetInfoV4", "SaleCustodiansV4", "SaleSnakesV4",
                       "SparksV4", "StoicPayV5", "SwapperLiquidityClientV4",
                       "SwapperLiquidityV4", "SwapperMtxV6", "TalosStageOne_ClientFourV10",
                       "TalosStageOne_ClientOneV4", "TalosStageOne_ClientPactsV6", "TalosStageOne_ClientThreeV6",
                       "TalosStageOne_ClientTwoV4", "TalosStageTwo_ClientOneV6", "TalosStageTwo_ClientThreeV9",
                       "TrueFungibleTransferV4", "UtilityVstV3", "VestingV4"
        ],
        "also": [
            # Every file below is ALSO caught by the interface scoping above -- each names at
            # least one bumped interface. They are listed because they are the BODY changes
            # this round exists for, and a reader of this entry should not have to re-derive
            # which of 73 modules actually changed. `_livemodules.py --diff` against the chain
            # reports exactly these five as shape changes (DPTF, INFO-ONE, TS01-C2, U|VST, VST)
            # plus three body-only changes (ATS, SWPI, AQP-POOL) it cannot see.
            "1_SOVEREIGN/STAGE_01/1_Utilities/11_U_VST.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/05_DPTF.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/08_ATS.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/16_SWPI.pact",
            "1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact",
            "1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact",
            # In no deploy chain; carries the two new INFO_ cost previews' Stage-2 siblings.
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact",
        ],
        # NOTHING IS NEW ON CHAIN THIS ROUND. No module is added, so no `create-table` must
        # survive; the default `upgrade` mode is correct and this list must stay empty. Verified
        # against `_livesurface.py` -- every module the round ships already answers
        # `describe-module`.
        "new": [],
        # ANCHORED AFTER TALOS for the reason the full round records: 09_AQP-INFO calls
        # TS02-C3.URCi_IssueGenericEarningVault as a DIRECT module reference, which resolves at
        # DEPLOY time. Anchored earlier, the round dies with "Module TS02-C3 has no such member".
        "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
        # No init step. The AQP family is live, every IMP registration this round needs is
        # already on chain, and no new module means no new policy pairing.
        "init": [],
        # THE ONLY ENTRY HERE THAT CHANGES WHAT SHIPS IS DPMF, and it is not decoration:
        # `excluded` REMOVES, and without this line the scoped planner put `00_DPMF.pact` into
        # transaction 01 alongside DPTF -- because archive-mode DPMF still NAMES bumped
        # interfaces in its surviving readers, which is all `round_modules()` looks at. It would
        # have emitted `DemiourgosPactMetaFungibleV8` too. The module is in ARCHIVE MODE and is
        # never redeployed (owner, 2026-09-21), so that transaction would have shipped a module
        # the project has retired, in the round's very first transaction.
        #
        # The rest are the permanent never-ship set, carried so the coverage census stays
        # meaningful: with these named, anything the census reports as "neither planned nor
        # excluded" is a module that is simply UNCHANGED this round (21 of them -- the Stage-1
        # utilities bar U|VST, DALOS, BRD, SWPT, four DPDC sub-modules, AQP-SCHEMAS, KBunnies),
        # not one that was forgotten. Reasons are stated in full on the `2026-09-full` entry;
        # they are not restated here, because two copies of a reason is two things to update.
        "excluded": {
            "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact":
                "ARCHIVE MODE (owner, 2026-09-21) -- never redeployed. Its surviving readers "
                "still name bumped interfaces, so the scoping selects it; this line is what "
                "keeps it out.",
            "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact":
                "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live.",
            "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": BLOODSHED,
            "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact":
                "MINT-ONLY, JOB DONE (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/01_DPL-UR.pact":
                "READS-ONLY deployer module, BLOCKED ON A LIVE READ (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/02_EXPLORER.pact":
                "WORK IN PROGRESS, read-only (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/AppReads/00_Ids.pact":
                "ENTITY-ID REGISTRY, NOT YET IN A ROUND (2026-09-24).",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact":
                "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact":
                "LIVE as OUiThirteenV1, but in NO DEPLOY CHAIN -- deployed by hand.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact":
                "LIVE as OUiFourteenV1, but in NO DEPLOY CHAIN -- deployed by hand.",
            "2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact":
                "APPREADS, Pythia entity 1 -- shipped by PureV2/19, in no deploy chain.",
        },
    },
    "2026-11-v27-single-share-weight": {
        "why": "ONE FLAG, AND THE REASON IT HAD TO EXIST. `single-share-weight` is a score-level "
               "boolean deciding whether an EQUITY collection's RAW SHARE -- nonce 1 -- carries "
               "weight. true (the default, and how every score already behaves) means a raw share "
               "counts its 1 share; false means only the package nonces 2-8 score. "
               "\n\n"
               "IT CONTRADICTS A DELIBERATE DESIGN NOTE, AND THE NOTE WAS WRONG. "
               "`URC_SignedBaseDeltaForDpsfStake` carried: 'THE EQUITY BRANCH IS NOT A SCORE "
               "SETTING, DELIBERATELY ... keying it on a score field would have made the correct "
               "behaviour something an operator must remember.' That reasoning assumed one "
               "collection means one weighting. It does not: CompanySharesTreasury counts RAW "
               "SHARES, SnakesTreasury must count only AGGREGATED PACKAGES, and both employ scores "
               "over the SAME equity collection. An asset-keyed rule cannot express that at all. "
               "The note is corrected in place rather than silently contradicted. "
               "\n\n"
               "GATED LIKE deb-boost, BUT TWO-WAY. It can be turned on and off; what it cannot do "
               "is move while anyone is staked. `SCR|C>SET-SINGLE-SHARE-WEIGHT` refuses unless "
               "`nzs-count = 0` and the score is not drift-locked -- the 2026-11-08 owner ruling on "
               "weight inputs, which `URC_SignedBaseDeltaForDpsfStake` reads LIVE on both the stake "
               "and the unstake leg, so a flag flipped between them would strand "
               "`floor(W_old x a) - floor(W_new x a)` on the row as weight for a position nobody "
               "holds. A drift-locked score refuses outright: that latch promised holders no input "
               "to their weight can move. "
               "\n\n"
               "IT IS A PARAMETER, NOT A SCORE READ, INSIDE THE FOLD. `URCx_EquityShareRawWeight` "
               "takes `single-share-unit:decimal` (1.0 or 0.0) rather than a score-id, so it stays "
               "a pure URCx_ compute over its arguments -- no table read in a per-nonce fold, no "
               "dependence on the score row existing, and both cases directly testable. The first "
               "cut passed score-id and `_callarity.py` caught it via the equity fixtures. "
               "\n\n"
               "NO BACKFILL IS REQUIRED FOR CORRECTNESS. The column is absent on all 15 live score "
               "rows and the reader is `contains`-guarded to TRUE -- which is exactly how every "
               "score already behaves (SS 7.24; nothing defaults an absent column, measured). The "
               "repair transaction writes it explicitly anyway, so every row carries the field, and "
               "sets DemiourgosSnakes to false. "
               "\n\n"
               "IGNIS SHIPS TOO, AND NOT OPTIONALLY: `UC_IgnisComponents` fails fast on an unknown "
               "op-key, so without the new `AQP-SCR|C_SetSingleShareWeight` price row the "
               "entrypoint's own cost preview aborts. Verified against the live chain -- the key "
               "currently returns 'Key ... not found in object.'",
        "interfaces": ["AcquisitionSchemasV5", "AcquisitionScoresV7", "AcquisitionRewardPerShareV8",
                       "AcquisitionVacateV6", "TalosStageTwo_ClientThreeV8"],
        "also": [
            # DIRECT EDITS
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/00_AQP-SCHEMAS.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact",
            # THE PRICE TABLE. No interface moved, so the cascade cannot see it -- and without it
            # URCi_SetSingleShareWeight aborts on an unknown op-key.
            "1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact",
            # In no deploy chain; carries the new INFO_ cost preview.
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact",
        ],
        "excluded": {
            "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact":
                "ARCHIVE MODE (owner, 2026-09-21) -- never redeployed.",
            "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact":
                "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live.",
            "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": BLOODSHED,
            "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact":
                "MINT-ONLY, JOB DONE (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/01_DPL-UR.pact":
                "READS-ONLY deployer module, BLOCKED ON A LIVE READ (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/02_EXPLORER.pact":
                "WORK IN PROGRESS, read-only (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact":
                "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact":
                "HELD BACK with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact":
                "HELD BACK with the rest of the folder.",
        },
        "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
        # THE REPAIR IS NOT HERE AND NOT A MODULE FUNCTION (SS 7.24). It ships as a top-level block
        # in the round folder -- see Deploy/PureV27/. Owner ruling 2026-11-10: everything that has
        # to be SENT lives beside the transactions it ships with.
        "init": [],
    },
    "2026-11-v26-evict-bulk-and-reissue-gates": {
        "why": "THREE FIXES THAT SHARE ONE SHAPE: a weight input that can move while a stored "
               "accumulator depends on it, and a dust remainder no transaction could reach. "
               "\n\n"
               "1] THE MULTIPLIER GATE SCANNED TWO OF THREE SPECIAL LEGS. "
               "`CC_UpdateScoreMultipliers` sets `mx-frozen`, `mx-sleeping` AND `mx-hibernated`; "
               "`URC_AQP|ScoreMxChangeSafe` read `UR_Frozen` and `UR_Sleeping` and never "
               "`UR_Hibernation` -- which occurred exactly ONCE in all of 03_AQP.pact, at the "
               "stake-admission check. An `H|` leg is admitted on aqp-class 1, selects "
               "`mx-hibernated`, and is FLAT-rated, so there is no decay to damp the delta while "
               "`UEV_Fee` admits up to 999.0. The sleep-stake ledger does NOT cover for it: "
               "`URC_SCR|SleepingLegWeight` binds `mx-ceiling` OUTSIDE its `from-ledger` branch "
               "and its own doc says that flag \"SELECTS THE CLOCK, AND ONLY THE CLOCK\" -- the "
               "stamp records the TERM, never the MULTIPLIER. "
               "MEASURED, not theorised: with the guard removed, `modules/AQP-LP.repl` "
               "<<TX-MXHIB-01>> stakes 100.0 of `H|OURO`, the owner moves `mx-hibernated` 1.0 -> "
               "2.0 WHILE THE POSITION IS OPEN, and the unstake subtracts 200.0 against the "
               "100.0 the stake added -- base 1000.0 -> 900.0, a -100.0 residue on a live score. "
               "ZERO `H|` ROWS EXIST ON CHAIN (7 `Z|`, all DHOuroLp), so this ships as a "
               "PREVENTION with no backfill. That window closes at the first hibernating stake, "
               "because the re-rate target has no hibernating leg to repair it with. "
               "\n\n"
               "2] THE SCORE-DEFINITION WRITERS WERE THE ONE RECONFIGURATION PATH WITHOUT A "
               "VACATE GATE. `SCR|C>ENABLE-DEB-BOOST-SCORE`, `...CREATE-BOOST-CLASS-LINK-SCORE` "
               "and `...CREATE-BOOST-LINK-SCORE` all refuse unless `nzs-count = 0`; the per-nonce "
               "WEIGHTS, which are the input a class-3 base is computed FROM, did not. "
               "`URC_SignedBaseDeltaForDpsfStake` is ONE function with a `direction` flag reading "
               "the definition LIVE on BOTH legs, so a re-issue between a stake and its unstake "
               "leaves `floor(W_old x a) - floor(W_new x a)` on the row forever -- unbounded in "
               "magnitude AND IN SIGN, as weight for a position nobody holds, and that row is the "
               "denominator of every reward split on the score. "
               "AND THE DRIFT LATCH WAS THE SHARPER GAP: `SCR|C>LOCK-SCORE-DRIFT` is fully built "
               "and promises holders that no input to their weight can move, and NOT ONE "
               "definition writer consulted it. "
               "OWNER RULING 2026-11-08: a weight change does not re-value positions already "
               "staked, so the score must be vacated first. Both clauses ship in ONE enforce at "
               "TWO sites -- `SCR|C>ISSUE-SF-SCORE-DEFINITION` and the SHARED "
               "`SCR|XI>X_ISSUE-NF-SCORE-DEFINITION`, which both NF entry caps compose. "
               "\n\n"
               "3] BULKED EVICTION, AND THE DUST THE SWEEP COULD NEVER REACH. A plain eviction "
               "leg ended in its own `TFT::C_Transfer`; N legs now book in order and pay in ONE "
               "`C_MultiBulkTransfer`, measured at 16,394 gas saved per collapsed call. "
               "THE ORDER IS LOAD-BEARING AND THE OBVIOUS IMPLEMENTATION IS WRONG: "
               "`URC_CollectClaimableRewards` carries a last-claimant sweep and PHASE 3 "
               "decrements the count that triggers it, so hoisting the reads shows every leg a "
               "count that never reaches 1 and strands the lane's dust FOREVER, with every "
               "number on screen still plausible. "
               "THE DUST WAS ALREADY UNREACHABLE ON MAINNET, which is why the sweep ships with "
               "it: the counter is `nzs`-style and only retires an UNSTAKED claimant, so on a "
               "live aggregator `gc == 1` never happens. Measured across all 11 live lanes, "
               "`unclaimed-count` exceeds the positive-claimable leg count on EVERY ONE "
               "(SubsidiaryTreasury/AURYN reads 69 against 27), and three lanes hold a balance "
               "with ZERO collectable legs -- BloodshedTreasury 10 and 9 sub-units, OuroLpFarm 27 "
               "-- reachable by no collect and no evict. A whole-aggregator evict now zeroes each "
               "lane exactly; a SLICE deliberately does not, because it cannot know whether a leg "
               "it did not carry is still owed. "
               "\n\n"
               "WHERE THE BULK TRANSFER LIVES IS A DEPLOYMENT FACT, NOT A PREFERENCE. It runs in "
               "AQP-FVT, which already holds the remote-governor grant. AQP-EVCT deliberately "
               "holds none -- its own note calls a governor rotation on `AQP|SC_NAME` \"the single "
               "most expensive step a new AQP module can otherwise incur\", whose botched form "
               "\"would strip collect and vacate of their vault authority too\". A gas saving is "
               "not worth buying with that. "
               "\n\n"
               "INTERFACE BUMP: `AcquisitionRewardEvictionV1 -> V2`. The bulking added five `UC_` "
               "declarations and a deployed interface cannot be upgraded in Pact, so it was "
               "bumped and UNPINNED from LIVE_INTERFACES rather than re-pinned. The cascade is "
               "FIRST-ORDER and stops at two consumers: no interface NAMES "
               "AcquisitionRewardEviction. "
               "\n\n"
               "AQP-FVT's four new members (`XE_EvictPayNoMove`, `XE_EvictBulkPay`, "
               "`XE_EvictSweepLaneDust`, `URC_EvictLegIsLadder`) are left MODULE-ONLY on PureV25's "
               "stated precedent -- declaring them would bump AcquisitionFarmsVaultsTreasuriesV6 "
               "and cascade through every FVT consumer to publish members only AQP-EVCT calls. "
               "An undeclared modref member resolves at CALL time, so AQP-FVT must land before "
               "the first bulked eviction; both ship here. "
               "\n\n"
               "ONE TOOLING DEFECT FIXED IN PASSING (FINDINGS-2026-11-08 F7). The first cut of "
               "the bulking put `ref-FVT::XE_EvictPay` behind a delegating helper, one hop past "
               "`_ignis_price_sheet.py`'s depth-3 budget. That tool escalates ONLY when depth 3 "
               "finds NOTHING, so the row still resolved -- PARTIALLY -- and the published floor "
               "for CC_EvictSingleReward and CCp_EvictMultiRewards fell from 57 to 6. The legs "
               "are now partitioned instead of dispatched, which keeps the edge in-body and "
               "expresses the shared per-leg route once. Same shape as `C_Coil` delegating to "
               "`XB_Coil`, which took the sheet from 93 exact prices to 87 and was REVERTED. "
               "\n\n"
               "4] S1 -- THE `unclaimed-count` RESTORE, AND THE FOUR COLUMNS IT ADDED. The count "
               "that arms both dust sweeps was never restored at accrual, so on every live lane it "
               "stood above the collectable legs and `= 1` was unreachable. Restoring it from a "
               "STAKE-SIDE count is the error the canonical `coin` vault removed its `nzs` reset "
               "for -- an account that unstaked while still owed is invisible to every stake-side "
               "count -- so the owed-but-not-earning legs are counted SEPARATELY and added back: "
               "`unclaimed-count := earning-leg-count + dormant-claim-count`, two point reads and "
               "a write, O(1) because inject must not scale with the number of legs (owner "
               "ruling: we may have 5 stakers now and tens of thousands later). "
               "THE FOUR NEW COLUMNS ARE THE WHOLE RISK OF THIS ROUND and they are why it carries "
               "a table repair: 52 rows predate them, nothing DEFAULTS an absent column, and the "
               "first cut guarded all four with `(try 0 ...)` -- which does not work. Two were "
               "BOUND inside `UR_FVT-SEL|ScoreEntityLink` and `UR_FVT-RG|RpsGlobal`, the full-row "
               "readers every other member/lane reader fans out of, so the reward surface AND the "
               "migration would both have aborted on landing. Fixed to `contains`-then-`at`; the "
               "restore phases additionally REFUSE to write a 0 over a positive stored count, so "
               "correctness no longer depends on how fast the repair follows the deploy.",
        "interfaces": ["AcquisitionSchemasV4", "AcquisitionScoresV6", "AcquisitionRewardPerShareV7",
                       "AcquisitionVacateV5", "AcquisitionFarmsVaultsTreasuriesV7",
                       "AcquisitionRewardEvictionV2"],
        "also": [
            # DIRECT EDITS
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
            # RENAME-ONLY -- carries references to the 33 swept X_ names and nothing else.
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact",
            # CASCADE-ONLY -- nothing changed but a modref version, which
            # `_livemodules.py --diff` CANNOT SEE because the shape is identical. Listed by hand
            # for the reason HOW-DEPLOY-ROUNDS-WORK.md gives: a modref naming V1 cannot bind to a
            # module implementing V2.
            #
            # 02_SCORE AND 09_AQP-INFO ARE BOTH IN THIS CLASS TOO and `--diff` reports neither:
            # F1 added `enforce`s INSIDE two existing defcaps, which changes no signature, and
            # 09_AQP-INFO only re-points modrefs. Shape-identical and MUST still ship.
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact",
            # S1 schema change bumps AcquisitionSchemas, and the fixed point over interface TEXT
            # (not a grep) pulls in Scores, RewardPerShare, Vacate and FarmsVaultsTreasuries with
            # it. These are the remaining consumers that name one of them.
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/01_ANK.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        ],
        "excluded": {
            # These four contain one of the 38 bumped names too (the sweep rewrote their stale
            # `object{}`/`module{}` refs for tree hygiene) but are NOT live -- the owner is
            # wiring the AppReads read-layer migration personally, page by page, and DPL-UR
            # stays authoritative until each page's reads are deployed BY THAT process, not this
            # one. See the identical reasoning already on file in `2026-09-full`'s own
            # `excluded` map for these same four paths.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact":
                "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally, "
                "page by page. Swept for tree hygiene only; not live, not in this round.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            # ADDED 2026-11-08. These two were NEITHER PLANNED NOR EXCLUDED by any round since
            # they arrived in the V11-V14 commit -- so the tree held two modules no round
            # accounted for, and `_deploybundle.py --check` says why that matters: "an absent
            # module is indistinguishable from a forgotten one." It surfaced only now because
            # the gate had been stopping at an earlier check, which is its own small lesson:
            # a guard that never runs reports nothing, exactly like a guard that passes.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry. NOTE it "
                "names AcquisitionRewardPerShare and was therefore swept to V6 for TREE HYGIENE "
                "(the gate loads it, so a stale name would break the suite) -- it is NOT live and "
                "NOT in this round. Same disposition as 00_DPMF's V2->V3 annotation sweep.",
            # Owner-ruled exclusions that predate this round and apply unchanged -- copied
            # rather than referenced because ROUNDS entries are read standalone by `--round`.
            "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact":
                "ARCHIVE MODE (owner, 2026-09-21) -- NOT REDEPLOYED, ever; a deployed module "
                "cannot be removed in Pact so the live copy stays as it is. Its `ref-DALOS:"
                "module{OuronetDalosV2}` type annotation was swept to V3 for tree hygiene, but "
                "that reference is inside a `defconst` (`GOV|MD_DPMF`) evaluated ONCE at DPMF's "
                "own original deploy time and cached forever -- it does not re-run when DALOS "
                "upgrades, so leaving DPMF unredeployed carries no runtime risk from this round.",
            "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact":
                "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live, nothing to upgrade.",
            "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": BLOODSHED,
            "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact":
                "MINT-ONLY, JOB DONE (owner, 2026-09-21) -- same disposition as BLOODSHED above.",
            "2_CITIZEN/Stage_Z/01_DPL-UR.pact":
                "READS-ONLY deployer module. BLOCKED ON A LIVE READ (owner, 2026-09-21): the "
                "owner may have deployed reads directly on chain that never made it back into "
                "this tree, so shipping the local copy could REGRESS live functionality. Also "
                "deploys from its own separate `deploy-stagezz.repl` chain, last, by design -- "
                "not this round's mechanism either way. Swept for tree hygiene only.",
            "2_CITIZEN/Stage_Z/02_EXPLORER.pact":
                "WORK IN PROGRESS, read-only (owner, 2026-09-21). BLOCKED ON A LIVE READ: "
                "unknown whether it exists on mainnet at all. Same `deploy-stagezz.repl` chain "
                "as DPL-UR above. Swept for tree hygiene only.",
        },
        # 09_AQP-INFO IS IN NO DEPLOY CHAIN AND MUST SHIP ANYWAY -- the planner says so outright
        # ("1 module(s) MUST redeploy this round but are in NO deploy chain"), because it names the
        # bumped AcquisitionRewardEviction interface in three modrefs while no generated batch
        # carries it.
        #
        # ANCHORED AFTER TALOS, AND THE ANCHOR IS THE WHOLE POINT. 09_AQP-INFO calls
        # `TS02-C3.URCi_IssueGenericEarningVault` as a DIRECT module reference, and a direct
        # reference resolves at DEPLOY time -- unlike `ref-X::`, which resolves at runtime. A
        # previous round anchored it after 08_DSA, so it deployed in transaction 20 while TS02-C3
        # landed in 21, and the round DIED LIVE with "Module TS02-C3 has no such member". The REPL
        # chain loads Talos first, so no suite in the gate could ever have seen it.
        "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
        # CORRECTED 2026-11-09: THIS ROUND DOES CARRY A TABLE REPAIR, and the sentence that used
        # to stand here -- "no schema gained a field, so no pre-existing row is left short of
        # one" -- was true when it was written and FALSE by the time the round shipped. S1 (the
        # `unclaimed-count` restore) added FOUR columns to four schemas holding 52 live rows:
        #     FVT|RewardAggregate.earning-leg-count
        #     FVT|ScoreEntityLink.earning-user-count
        #     FVT|RPS|Global.dormant-claim-count
        #     FVT|MemberVault.dormant-claim-count
        # The repair is `Deploy/PureV26/04_deploy_THEN_fixup_s1-counters.pact`, which runs IMMEDIATELY
        # AFTER the batch carrying 04_RPS.pact -- NOT at the end of the round. `UM_FVT|BackfillS1-
        # Counters` and every function it calls live in RPS, so it is runnable the moment that
        # batch lands, and every block it waits is a block in which a collect could read a
        # not-yet-repaired counter.
        #
        # AND THE REASON THE STALE COMMENT MATTERED: a round that believes it has no table repair
        # does not look for one. The four columns were added, read with `(try 0 ...)` on the
        # stated belief that `try` would default them, and `try` DOES NOT -- the same mistake,
        # in the same round, that halted chain 0 for ~16h hours earlier in `coin`. The guard that
        # now makes this mechanical rather than remembered is `REPL/tools/_newcolumnsafety.py`.
        "init": [],
    },
    "2026-11-v25-equity-share-stake-gate": {
        "why": "A SHARE ISSUANCE UNDER A LIVE STAKE DROVE A SCORE TO MINUS TEN THOUSAND. "
               "Measured on the DHCompany fixture, not theorised: stake 5 tier-6 packages of "
               "E|DH at m=1 (unit worth 2,000 shares, base 10,000), issue 1,000,000 shares, then "
               "unstake in full -- the unit is now worth 4,000, the unstake subtracts 20,000 "
               "against the 10,000 the stake added, and the row lands on -10,000 with the "
               "score's global total alongside it. "
               "\n\n"
               "THE CAUSE IS A FORMULA WITH A MOVING INPUT AND AN ACCUMULATING OUTPUT. A base is "
               "an accumulated SIGNED DELTA, while the class-3 equity leg weighs a position at "
               "the LIVE share value -- `URCx_EquityShareRawWeight` reads nonce-1 supply at call "
               "time. Nothing is recorded at stake time, so the two legs of a round trip are "
               "priced at different scales. PureV23 is what made the input movable: before "
               "`C_IssueShares` existed the share count could not change, and the weight "
               "function's own doc leaned on exactly that. "
               "\n\n"
               "THE SAME DEFECT WAS ALREADY CAUGHT ONCE, ONE INPUT OVER. "
               "`SCR|C>UPDATE-MULTIPLIERS` carries an emptiness gate whose doc states the "
               "arithmetic outright -- 'stake 100 at x2, change to x3, unstake 100: the row goes "
               "to -100 and the global total with it. Deb-staleness does not compare mx, so "
               "nothing would report it.' Share count is a SECOND input to the same formula that "
               "never got the same gate. This round gives it one. "
               "\n\n"
               "WHY THE GATE IS IN TALOS AND NOT IN EQUITY. EQUITY deploys at tx 13 and AQP at "
               "tx 16, so EQUITY can never ask AQP what is staked -- and EQUITY holds no domain "
               "tables of its own (owner ruling, 2026-11-08: it stays pure logic over DPDC "
               "state). That is the identical constraint that put the multiplier gate in "
               "AQP-POOL rather than AQP-SCORE, and that `AQP-SCR|C_IssueSemiFungibleScore"
               "Definition`'s dead-definition guard already records in its own comment. So "
               "`UEV_AQP|NoLiveStakeOfAsset` lives in AQP-POOL and the two share doors call it "
               "from TS02-C1. "
               "\n\n"
               "HEAVY, AND THE PREFIX SAYS SO. The validator scans the DPSF tracker BY ASSET "
               "(`dpsf-id` is a Select Key, so one select answers for every pool at once) and "
               "returns the blocking POOL IDS rather than a bool, because a creator told only "
               "'something is staked' cannot act on it. That makes both wrappers `CC_` under "
               "StoicSyntax 19.3 -- justified there as a rare creator-only governance act rather "
               "than a daily-hot path, which is the condition the rule attaches. A maintained "
               "per-asset aggregate would have avoided the scan and was rejected on cost: a new "
               "table, a table-creation step, a backfill of live positions, and a write on the "
               "daily-hot STAKE path to spare a cold one. "
               "\n\n"
               "THE SECOND HALF IS A REPAIR PATH, because a gate only stops NEW damage. The "
               "re-rate engine now supports class 3: `URH_AQP|ScoreTargetBaseForBeneficiary` "
               "became a dispatcher over the score class, with the class-0/1 arithmetic left "
               "BYTE-IDENTICAL and a new Sf route that CALLS "
               "`URC_SignedBaseDeltaForDpsfStake` rather than reimplementing it -- the rule "
               "`URC_U-SCR|UserScoreDebStale` states for itself ('there is deliberately no "
               "second copy of it here'), and it matters most here because three dispatches live "
               "inside that function. Class 2 and class 4 stay fenced; admitting them on the "
               "strength of this one would be the invented-delta failure the fence exists for. "
               "\n\n"
               "DEB-STALENESS CANNOT SEE ANY OF THIS, and the suite asserts that rather than "
               "assuming it. `UserScoreDebStale` recomputes the DERIVED layers from the STORED "
               "base, so a base error moves neither side of its comparison and the row reads "
               "FRESH. Boosters and DEB only ever stale the derived layers, which is why "
               "unstaling has always sufficed for them and does not here. "
               "\n\n"
               "ONE REGRESSION, CAUGHT BY THE TREE'S OWN COMMENT. Admitting class 3 to the "
               "engine flipped `C_AddScore`'s auto-freeze, which had borrowed "
               "`URC_AQP|ScoreBackfillSupported` to decide whether employing a score should "
               "stop the pool. `CC_Step14_OpenCustodiansAgency` employs a triplet in the class-3 "
               "CustodiansPool and STAKES IN THE SAME TRANSACTION, so the freeze made its own "
               "stake inadmissible -- AQP-FULL died at 311 of 982 assertions, exactly as the "
               "comment at that freeze site had predicted. Split into "
               "`URC_AQP|ScoreAutoFreezeOnAdd`, a POLICY about freezing rather than a statement "
               "about what the engine can compute. AQP-FULL back to 982. "
               "\n\n"
               "VERIFIED: gate green. `modules/EQUITY-SHARE-STALENESS.repl` is new -- 22 "
               "assertions where there were ZERO, covering the refusal BY ITS MESSAGE (a test "
               "that accepts any failure would still pass with the gate deleted), the full "
               "unstake netting to EXACTLY zero, a re-stake priced at the new value, and a stale "
               "class-3 base being seen, repaired and converged. The repair half is driven "
               "through the SF score DEFINITION, which re-values a live position the same way a "
               "share issuance used to and is STILL UNGATED -- the sibling hole this audit "
               "turned up, recorded as a test rather than a note.",
        "interfaces": ["TalosStageTwo_ClientOneV5"],
        "also": [
            # DIRECT EDITS
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/01_TS02-C1.pact",
            # CASCADE-ONLY -- nothing changed but a modref version, which
            # `_livemodules.py --diff` CANNOT SEE because the shape is identical. Listed by hand
            # for the reason HOW-DEPLOY-ROUNDS-WORK.md gives: a modref naming V4 cannot bind to a
            # module implementing V5. FIRST-ORDER only -- no interface NAMES
            # TalosStageTwo_ClientOne, so the cascade stops at these three.
            "1_SOVEREIGN/STAGE_02/3_Talos/02_TS02-C2.pact",
            "2_CITIZEN/7_Launchpad/2_Snakes/02_Snakes.pact",
            "2_CITIZEN/7_Launchpad/3_Custodians/03_Custodians.pact",
        ],
        # NO INIT. No table is created and nothing is registered. The gate is a validator on an
        # existing entrypoint and the re-rate route is a new branch in an existing engine.
        "init": [],
    },
    "2026-11-v24-equity-previews": {
        "why": "SIX ENTRYPOINTS SHIPPED WITHOUT A PRICE. PureV23 added the Equity company "
               "controls to Talos and left their `INFO_` cost previews for later -- which is "
               "the one thing a client needs before it can let anyone press the button. "
               "\n\n"
               "An entrypoint with no preview is an operation a wallet cannot quote. That is "
               "not a cosmetic gap: it is the exact shape of the dead INFO on Activate Standard "
               "Account, where the UI had nothing to show and the owner could not tell a broken "
               "op from an expensive one. BOTH the repo gate and `@ouronet/talos-registry`'s own "
               "test enforce the pairing, and both went red the moment V23's surface was "
               "recorded -- which is how this was found, AFTER the deploy rather than before. "
               "The two rounds should have travelled together. "
               "\n\n"
               "ONE MODULE, AND NO NEW READERS IN EQUITY. The cost is composed from the sub-ops "
               "these entrypoints already perform -- `DPDC-MNG::URCi_AddQuantity` / "
               "`URCi_BurnSFT` / `URCi_TogglePause`, `DPDC::URCi_UpdatePendingBranding` / "
               "`URCi_UpgradeBranding`, and `DPDC-T::URCi_MultiTransferCumulator` for the "
               "transfer leg -- every one already published in its own interface. Adding "
               "`URCi_` readers to EQUITY instead would have meant `EquityV5` -> `V6` and a "
               "SECOND cascade through five modules, to restate a sum already available here. "
               "\n\n"
               "DRIVEN, NOT ASSUMED. All six previews were called and read before shipping: "
               "9,018 IGNIS ($47.79) to issue 9 million shares, 1,020 ($5.40) to retire one "
               "million, 14 (7.42c) to halt trading, 400 ($2.12) to set branding, 750 STOA "
               "($57.37) to extend it, and free for a rotation -- which charges nothing because "
               "it calls no billing client, and says so rather than inventing a figure. "
               "\n\n"
               "The retirement preview quotes the HOLDER'S LEG, not the gross amount: at a "
               "packaged fraction K, retiring n million costs the retirer n x (1,000,000 - K) "
               "of their own shares and the escrow the rest. A client showing the gross figure "
               "would refuse operations the chain accepts. "
               "\n\n"
               "NO INTERFACE BUMP. `InfoTwoV3` declares 14 of INFO-TWO's many `INFO_` readers "
               "and these six are not among them -- module-only, like most of the file. The "
               "live `InfoTwoV3` is stripped from the emitted source as already-deployed.",
        "interfaces": [],
        "also": ["1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact"],
        # NO INIT. Six read-only functions are added. Nothing is created or registered.
        "init": [],
    },
    "2026-11-v23-equity-company-governance": {
        "why": "AN EQUITY COLLECTION IS A TOKENISED COMPANY THAT ITS FOUNDER COULD NOT RUN. "
               "Owner, 2026-11-07: 'right now it must be managed through the DPDC owner, which "
               "lifts the management for anyone making an Equity/Company Collection, which "
               "shouldn't happen.' "
               "\n\n"
               "WHY. An `E|` collection is issued with `owner-account = <dpdc>`, the DPDC smart "
               "account -- deliberately, because the collection is automanaged. But DPDC "
               "management and the AQP pool governor are both OWNER-derived, so they named a "
               "contract. Measured: 27 DPDC operations and 12 AQP operations were reachable only "
               "by the project signature. The pool could not even be made functional -- "
               "`C_AddScore` is owner-gated and `C_EnablePoolStake` needs a score. "
               "\n\n"
               "WHAT SHIPS, in three parts. "
               "\n\n"
               "1] THE NONCE SET IS SEALED. `DPSF|C_IssueCompany`'s @doc has always claimed 'Only "
               "8 Elements can exist in this Collection'. NOTHING ENFORCED IT: a probe drove the "
               "real call and nonces-used went 8 -> 9, creating a tier-less unit inside a share "
               "register, invisible to `UR_TierSupplies` and to the 50% packaging cap. "
               "`DPDC-C|C>REGISTER-NONCES` now refuses any `E|` id whose `nonces-used` is not 0 -- "
               "which admits the issuing transaction (EQUITY populates all eight in one call while "
               "the count is still zero) and refuses every later one, for EVERY caller. "
               "\n\n"
               "2] SHARES GET TWO DOORS, AND THE ESCROW SETTLES WITH THEM. Make does not burn "
               "shares -- it TRANSFERS them to <dpdc> and mints tier units against them -- so the "
               "collateral invariant is `escrow = m x K`, where m is millions of shares and K is "
               "the packaged percentage. `EQUITY::C_IssueShares` / `C_RetireShares` move whole "
               "millions and split each one pro-rata: K to or from the escrow, (1,000,000 - K) to "
               "or from the holder. Two consequences fall out: the 50% cap becomes `K <= 500,000` "
               "with no reference to m, so neither door can breach it; and every package holder's "
               "PERCENTAGE is unchanged by a share count that moves. Raw `C_AddQuantity` / "
               "`C_BurnSFT` on nonce 1 of an `E|` id are now refused. "
               "\n\n"
               "3] COMPANY GOVERNANCE REACHES THE CREATOR. `URC_AqpOwnerKontoFromClassAndAsset` "
               "returns the CREATOR for an `E|` asset, which fixes all twelve AQP operations at "
               "one line. Pause and branding are wrapped in EQUITY, which proves the creator and "
               "then acts as <dpdc> through `P|EQUITY|REMOTE-GOV` -- already registered as a DPDC "
               "governor guard and never used until now. `can-pause` flips TRUE at issuance (it "
               "was FALSE, making a trading halt impossible for everyone) and "
               "`can-transfer-nft-create-role` flips FALSE. "
               "\n\n"
               "EVERYTHING NOT WRAPPED STAYS SEALED BY CONSTRUCTION -- 21 DPDC operations "
               "including all seven wipes, both forced repurposes, the six set-definition ops and "
               "fragmentation. Confiscating or redefining shareholders' shares is not a "
               "directorial power, and the wrapper design makes that structural rather than "
               "remembered. "
               "\n\n"
               "TWO INTERFACES BUMP: `EquityV4`->`V5` (five new client entrypoints and the "
               "share-accounting surface) and `TalosStageTwo_ClientOneV3`->`V4` (their wrappers). "
               "Neither is NAMED INSIDE another interface, so both cascades are FIRST-ORDER: "
               "INFO-TWO, AQP-SCORE, AQP-POOL, SNAKES, CUSTODIANS and TS02-C2 rebind modrefs and "
               "change nothing else. `DpdcV3` is deliberately NOT bumped -- routing the company "
               "ops through EQUITY instead of re-gating six DPDC modules avoided rebinding "
               "twenty-four. "
               "\n\n"
               "VERIFIED: gate green, 96 entrypoints, 30,286 assertions. "
               "`modules/EQUITY-MANAGEMENT.repl` is new -- 29 assertions over the share "
               "arithmetic, the refusals and the governance routing, where there were ZERO before "
               "this round. It caught a real defect in this round's own first cut: a stranger "
               "issued shares successfully, because `CAP_EquityCreator` proved ownership of the "
               "DERIVED creator account and never bound the DECLARED executor to it.",
        "interfaces": ["EquityV5", "TalosStageTwo_ClientOneV4"],
        "also": [
            # DIRECT EDITS
            "1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/03_DPDC-C.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/06_DPDC-MNG.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/01_DPDC/11_EQUITY+.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03_AQP.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/01_TS02-C1.pact",
            # CASCADE-ONLY -- these changed nothing but a modref version, which
            # `_livemodules.py --diff` CANNOT SEE because the shape is identical. Listed by hand
            # for the reason HOW-DEPLOY-ROUNDS-WORK.md gives: a modref naming V4 cannot bind to a
            # module implementing V5.
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/02_TS02-C2.pact",
            "1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact",
            "2_CITIZEN/7_Launchpad/2_Snakes/02_Snakes.pact",
            "2_CITIZEN/7_Launchpad/3_Custodians/03_Custodians.pact",
        ],
        # NO INIT. No table is created and nothing is registered: the new entrypoints are
        # ordinary clients and the flag changes apply to collections issued AFTER this round.
        "init": [],
    },
    "2026-11-v22-vacate-duplicate-owner": {
        "why": "A POOL WHERE ONE OWNER STAKED TO TWO BENEFICIARIES COULD NOT BE VACATED AT ALL. "
               "Owner, 2026-11-06, from a live DHBloodshed vacate: 'Unique Items Required, "
               "duplicate list item found: <account>' -- and his own first reading was that the "
               "UI split engine had broken. It had not. `CC_FullVacate`, which takes no arrays "
               "from anywhere and scans the legs on chain, fails identically. "
               "\n\n"
               "THE SHAPE MISMATCH. A vacate leg is keyed on the PAIR (owner, beneficiary), "
               "because the unwind's score and rollup phases are per beneficiary. The bulk "
               "TRANSFER is addressed by DESTINATION ACCOUNT, because it is handing custody back. "
               "One owner with two beneficiaries is two legs and ONE destination -- so the owner "
               "column carried that account twice, and `UEV_IzUnique` correctly refused it. "
               "\n\n"
               "ALL THREE LANES, by three different routes, plus the two fast-drain mirrors: "
               "collectable `owner-ids` -> `DPDC-T|S>BULK-TRANSFER`; OF "
               "`UC_VacateOrtoDestinations` (a per-element SUBSTITUTION, not a dedupe) -> "
               "`DPOF|S>BULK-MOVE`; TF `UC_VacateTfLegsToTftBulkArrays` -> "
               "`DPTF|C>X-BULK-TRANSFER`. Each now merges by destination before the transfer and "
               "leaves the per-leg arrays untouched for the unwind. "
               "\n\n"
               "THE UNIQUENESS GATE IS NOT RELAXED, and that was a deliberate choice rather than "
               "an oversight: it guards every token surface in the system against a double "
               "credit. The duplicate was wrong at the CALL SITE. "
               "\n\n"
               "WHY 29,536 GREEN ASSERTIONS SAID NOTHING ABOUT IT. Every vacate fixture in the "
               "tree -- [6.2.5]_AQP-VCT.repl and Kursan/AQP-scale-vacate.repl's 50 legs -- stakes "
               "each owner to its OWN single beneficiary, so `owner-ids` was unique BY "
               "CONSTRUCTION and the shape was unreachable. Closed by the new gate entrypoint "
               "`modules/VCT-DUPOWNER.repl` (20 assertions, all three lanes, both the on-chain-"
               "scan and stateless-batch entry shapes). It is its own entrypoint because it must "
               "DRAIN pools to prove a vacate completes, and as a block inside [6.2.5] it broke "
               "twelve assertions in modules/AQP.repl that depend on those fixtures. "
               "\n\n"
               "ONE MODULE, NO CASCADE, CHECKED NOT ASSUMED. The three new `UC_` helpers are "
               "module-only -- nine already are in this file, including "
               "`UC_MergeVacateCollectableRowIntoLegs`, the function at the root of the defect. "
               "`AcquisitionVacateV4` occupies lines 2-117 and the earliest edit lands at 1,099, "
               "so the interface block is BYTE-IDENTICAL. `_livemodules.py --diff` reports "
               "exactly one divergent pair for this change: AQP-VCT's functions. "
               "\n\n"
               "GAS, MEASURED. Kursan/AQP-scale-vacate.repl round 2, 15 TF legs: 837,374 before, "
               "837,624 after -- +250 gas, +0.03%, on the worst case (50 distinct owners, so the "
               "dedupe does every comparison and merges nothing).",
        # NO INTERFACE BUMP. All three new helpers are module-private; the interface block did
        # not change by a single byte. `AcquisitionVacateV4` is already in LIVE_INTERFACES and is
        # stripped from the emitted source -- Pact refuses to re-deploy an interface.
        "interfaces": [],
        # AQP-VCT IS IN `also` FOR THE THIRD TIME, for the reason V18 and V19 record: its body
        # changed and its signatures did not, so an interface grep cannot see it.
        "also": ["1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact"],
        # NO INIT. Three pure helpers are added and four call sites rewired. No table, no
        # registration, nothing to call afterwards.
        "init": [],
    },
    "2026-11-v21-account-creation-stoa-read": {
        "why": "ONE READ, DEAD ON MAINNET SINCE GENESIS, and the 2026-10-15 fix guarded the "
               "wrong step. `DALOS::UR_AccountCreationStoa` binds a WHOLE-ROW read to "
               "`object{DALOS|GasManagementSchema}`. The row it reads -- DALOS|VGD -- was written "
               "at genesis, before `account-creation-stoa` existed, so it does not satisfy that "
               "schema and Pact fails the BINDING before the body runs. The `contains` guard "
               "added in October protects the `at`; it is never reached. "
               "\n\n"
               "REPRODUCED AGAINST MAINNET, then isolated by bisection: "
               "`INFO_DALOS|DeployStandardAccount` -> `IGNIS::DALOS|URCi_DeployStandardAccount` "
               "-> `DALOS::UR_AccountCreationStoa`, which fails alone. Its three siblings on the "
               "SAME row (`UR_NativeToggle`, `UR_AutoFuel`, `UR_NativeSpent`) all answer, because "
               "all three read a PROJECTION and never type-check the whole row. "
               "\n\n"
               "THE FIX IS THE ANNOTATION, AND ONLY THE ANNOTATION -- measured, not reasoned. "
               "Such a row is constructible only by upgrading a module over its own table, which "
               "a REPL can do. All four candidate forms against it: typed binding -> `Runtime "
               "typecheck failure, argument is object, but expected type object{M.S}`; projected "
               "read -> `Key not found in object: {}`; `with-default-read` -> `Key not found in "
               "object` (its default covers an absent ROW, never an absent FIELD); UNTYPED "
               "binding -> `false`. "
               "\n\n"
               "WHY A CODE FIX AND NOT A BACKFILL. The deadlock recorded in the function's own "
               "@doc was re-verified: `DALOS|C>TOGGLE-ACCOUNT-CREATION-STOA` composes "
               "GOV|DALOS_ADMIN and then enforces `(!= toggle (UR_AccountCreationStoa))`, so the "
               "only public path to the writer runs through the broken read. A migration could "
               "not have gone first. Fixing the read is what UNBLOCKS the toggle. "
               "\n\n"
               "WHAT IS AT STAKE BEYOND THE PREVIEW. Today only the INFO preview is dead, because "
               "`TS01-C1` guards the cost call behind `(not URC_IsNativeGasZero)` and native STOA "
               "collection is OFF on chain (verified: URC_IsNativeGasZero -> true). The moment it "
               "is switched ON, account activation itself begins failing -- which the October "
               "@doc predicted in writing and believed it had fixed.",
        # NO BUMP. The signature is unchanged (`UR_AccountCreationStoa:bool ()`), so
        # OuronetDalosV3 -- which is LIVE -- is neither re-sent nor superseded. A deployed
        # interface can never be re-sent; this round ships the MODULE only.
        "interfaces": [],
        # THE WHOLE ROUND. A body-only change is invisible to the interface cascade, which is
        # precisely what `also` is for -- see the V18 entry, where AQP-VCT had the same shape.
        # `_livemodules.py --diff` cannot scope this round either: it compares module SHAPES and
        # no function was added or removed.
        "also": ["1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact"],
        # NO INIT. No new module, no new table, no new IMP registration, and -- deliberately --
        # NO table repair: the fix removes the need for one. See `why`.
        "init": [],
    },
    "2026-09-aqp": {
        "why": "the 7-interface bump of 2026-09-18 (AQP family + IgnisCollector)",
        # AcquisitionSchemasV1 is NEW (2026-09-19): the 63 AQP row shapes hoisted out of the
        # seven core modules. It is listed here for two reasons -- every AQP module now names it,
        # and the file DECLARING it contains its own name, so the cascade scan picks up the
        # interface file itself and ships it ahead of 01_ANK.
        # CORRECTED 2026-09-19. Only IgnisCollector is a genuine BUMP: IGNIS is live at
        # IgnisCollectorV2, so live+1 = V3 and the 51-module cascade off OutputCumulator stands.
        # The six AQP interfaces were bumped V2->V3 by the 2026-09-18 pass as though they were
        # live too -- they never were. LIVE-INTERFACE-VERSIONS.md lists the whole AQP family under
        # "not in the on-chain snapshot ... never deployed live", and the policy for never-live
        # code is V1. Owner call 2026-09-19: they are V1. (This is the very misreading that file
        # warns about in its own header -- taking a version from the wrong section.)
        "interfaces": ["IgnisCollectorV3", "AcquisitionPoolsV1", "AcquisitionScoresV2",
                       "AcquisitionAnchorsV1", "AcquisitionVacateV1", "AqpMtxV1", "DsaV1",
                       "AcquisitionSchemasV1", "AcquisitionFarmsVaultsTreasuriesV1",
                       "AcquisitionRewardPerShareV1", "AcquisitionPoolBootV1"],
        # init this round needs -- matched against the block label, case-insensitive
        #
        # "Define IMC Policies" ADDED 2026-09-20, and it is the kind of step that is invisible
        # until the day it bites. The IGNIS restructure turned the collectors into protected
        # X_ functions behind `P|UEV_IMC`, and paid for that by adding an IGNIS entry to the
        # IMP list that 17 modules register in their own `P|A_Define`. On a FRESH chain that
        # is automatic. On an UPGRADE round it is not: `P|A_Define` is a function, upgrading
        # the module does not re-run it, and the new IMP entry simply never lands. The failure
        # is silent at deploy and loud at the first fee collection -- "None of the guards
        # passed" -- which is the worst possible place to discover it.
        #
        # Note the sibling defect this exposed: TWO blocks in [4.0] carried the label
        # "Dalos INIT [02]: Define IMC Policies", and the second one wraps STOA and issues
        # pension/ATS fixtures (its own gas echo says "Migrate DPMF [01]"). A label match
        # would have shipped a test fixture as an init step. Relabelled to [4.1.20] the same
        # day. Label matching is only as safe as the labels.
        "init": ["AQP-BOOT"],
        # IMP DELTA -- the registrations this round ADDS, and nothing else.
        #
        # 2026-09-20: this was briefly `"init": [..., "Define IMC Policies"]`, which lifted the
        # two whole-chain `P|A_Define` blocks out of the REPL into the round. That was wrong in
        # two independent ways, and the second is the dangerous one:
        #
        #   1. Those are GENESIS blocks. The Stage-2 one ends on a `DALOS|C_RotateGovernor` of the
        #      DPDC smart account, and the emitter itself flagged it "LIKELY A SANDBOX FIXTURE".
        #      An upgrade round has no business re-running either.
        #
        #   2. `P|A_AddIMP` ends in `UC_AppL` = `(+ in [item])` -- A BLIND APPEND, NO DEDUPE.
        #      MEASURED: re-running ONE module's `P|A_Define` took IGNIS' IMP from 16 to 17.
        #      `P|UEV_IMC` -> `UEV_Any` maps `UC_Try` over the WHOLE list, so every duplicate
        #      costs gas on EVERY IMC-gated call, forever. Replaying 47 `P|A_Define`s at mainnet
        #      would have been a permanent, compounding gas regression that nothing would report.
        #
        # So the round carries the DELTA instead: only the (target, registrar) pairs the source
        # now has and the live chain does not. It is computed, not written -- see
        # `REPL/tools/_impdiff.py`, which derives the intended composition from every module's
        # `P|A_Define` and subtracts a live snapshot. `create-capability-guard` on ANOTHER
        # module's capability works from a plain transaction (measured), which is what makes a
        # targeted `P|A_AddIMP` call possible without going through `P|A_Define` at all.
        # RE-MEASURED AGAINST MAINNET 2026-10-02, and it went from 4 entries to 35.
        #
        # The old four came from a snapshot predating the AQP deploy, under the note below that
        # reads "Owner confirmed 2026-09-18: none of the AQP family is live -- this round
        # deploys it for the first time". That is no longer true: the family IS live, and the
        # registrations its own deploy should have carried are not.
        #
        # Found the hard way. Every Stage-2 AQP call fails with "None of the guards passed" --
        # which is U|G::UEV_Any, i.e. P|UEV_IMC -- because (ouronet-ns.AQP-ANK.P|UR_IMP) holds
        # exactly ONE entry, its own SECURE seed. TS02-C3.P|A_Define never ran. A stale delta is
        # worse than no delta: it looks derived, so nobody re-derives it.
        #
        # HOW THIS LIST WAS PRODUCED, so it can be reproduced rather than trusted:
        #   1. probe (MODULE.P|UR_IMP) on mainnet /local for the 59 modules that expose it
        #      (58 answer; DPMF is archive-mode and its reader is gone) -> 321 registrations
        #   2. python3 REPL/tools/_impdiff.py --live SNAP  -> source expects 286, 35 MISSING
        #   3. SIMULATE EVERY EMITTED LINE against mainnet. All 35 applied cleanly -- which is
        #      the step worth doing, because the diff compares CURRENT SOURCES to a chain
        #      running OLDER module code, so a line can be right for the target state and
        #      refused today if its registrar capability is not live yet. None were.
        #
        # The tool also reports 6 EXTRA and 6 DUPLICATED entries on chain. Neither is actionable
        # from here -- P|A_AddIMP only adds -- but the duplicates are a standing cost, because
        # P|UEV_IMC maps UC_Try over the WHOLE list on every IMC-gated call.
        "imp_delta": [
            ("AQP-ANK",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-DSA",            "TS02-C3",   "P|TALOS-SUMMONER"),
            # AQP-EVCT, 2026-10-29. NEW MODULE, so BOTH halves of its pairing are missing from any
            # chain by construction -- there is nothing to re-measure. Its client entrypoints open
            # with P|UEV_IMC (so TS02-C3 must be registered on it), and it WRITES nothing itself:
            # every write is a forward call into AQP-FVT's XE_EvictDrip / XE_EvictPay, which are
            # IMC-gated too (so its own SECURE must be registered on AQP-FVT, exactly as AQP-VCT's
            # already is live). Omitting either leaves every AQP-EVCT|* wrapper dead on
            # "None of the guards passed" -- the same symptom the 2026-10-02 re-measurement chased.
            ("AQP-EVCT",           "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-FVT",            "AQP-DSA",   "P|DSA|CALLER"),
            ("AQP-FVT",            "AQP-EVCT",  "SECURE"),
            ("AQP-FVT",            "MTX-AQP",   "P|MTX-AQP|CALLER"),
            ("AQP-FVT",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-POOL",           "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-SCORE",          "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-VCT",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("ATS",                "TS01-A",    "P|TS"),
            ("ATSU",               "TS01-A",    "P|TS"),
            ("ATSU",               "TS02-C3",   "P|TALOS-SUMMONER"),
            ("DEMIPAD-CUSTODIANS", "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DEMIPAD-SNAKES",     "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DEMIPAD-SPARK",      "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DEMIPAD-STOICPAY",   "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DPDC",               "TS02-DPAD", "P|TALOS-SUMMONER"),
            ("IGNIS",              "ATS",       "P|ATS|CALLER"),
            ("IGNIS",              "DPDC",      "P|DPDC|CALLER"),
            ("IGNIS",              "DPDC-I",    "P|DPDC-I|CALLER"),
            ("IGNIS",              "DPOF",      "P|DPOF|CALLER"),
            ("IGNIS",              "DPTF",      "P|DPTF|CALLER"),
            ("IGNIS",              "LIQUID",    "P|LQD|CALLER"),
            ("IGNIS",              "MTX-SWP",   "P|MTX-SWP|CALLER"),
            ("IGNIS",              "SWP",       "P|SWP|CALLER"),
            ("IGNIS",              "SWPI",      "P|SWPI|CALLER"),
            ("IGNIS",              "SWPLC",     "P|SWPLC|CALLER"),
            ("IGNIS",              "TS02-C1",   "P|TALOS-SUMMONER"),
            ("IGNIS",              "VST",       "P|VST|CALLER"),
            ("MTX-AQP",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("RPS",                "AQP-DSA",   "P|DSA|CALLER"),
            ("RPS",                "MTX-AQP",   "P|MTX-AQP|CALLER"),
            ("STOAICO",            "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("SWPI",               "MTX-SWP",   "P|MTX-SWP|CALLER"),
            ("TS01-A",             "TS02-C3",   "P|TALOS-SUMMONER"),
            ("TS01-A",             "TS02-CPAD", "P|TALOS-SUMMONER"),
        ],
        # Modules that are NEW on chain this round. Owner confirmed 2026-09-18: none of the AQP
        # family is live -- this round deploys it for the first time. New modules get their
        # `(create-table ...)` calls ACTIVE; everything else in the round is an upgrade of a live
        # module, where create-table would abort because the table already exists.
        # EMPTIED 2026-10-24. This said ["/03_AQP/", "04_AQP-BOOT.pact"] on an owner confirmation
        # dated 2026-09-18 that none of the AQP family was live. It shipped since. The list was
        # never re-checked, so the planner kept emitting `(create-table ...)` for a family whose
        # tables now exist, and transaction 1 of the next round died with "Creation of user table
        # ouronet-ns.AQP-ANK_P|T failed because the table already exists."
        #
        # DO NOT HAND-MAINTAIN THIS AGAIN. "Is it live?" is a question with an authoritative
        # answer -- `describe-module` -- and a hardcoded belief about it is wrong from the moment
        # the round it was written for ships. Verify with:
        #     python3 REPL/tools/_livemodules.py --check        (cache coverage: deployed y/n)
        # and treat anything already deployed as an UPGRADE (create-table stripped), never as new.
        # 2026-10-29: AQP-EVCT is genuinely new -- `_livemodules.py --check` reports it NEVER
        # PROBED because the source did not exist before today, so there is no chain state to
        # upgrade and its two policy tables must be CREATED. This is the narrow case the emptying
        # note above does not cover: the 2026-10-24 incident was a hardcoded belief that an
        # ALREADY-SHIPPED family was new; this is a file added in the same commit as the entry.
        # Re-verify with `_livemodules.py --check` after the round ships and REMOVE this line --
        # leaving it in reproduces the "table already exists" failure on the round after.
        # (AQP-RPSC, the other new module this round, needs no entry: it declares 0 deftables.)
        "new": ["08b_EVCT.pact"],
        # Modules the deploy REPL chain never loads but that this round must ship anyway, and the
        # module they must follow. 09_AQP-INFO is the AQP cost-preview surface: 1,405 lines, 18
        # test files reference it, it names a bumped interface, and no chain deploys it. With AQP
        # not live, it is new like the rest of the family -- so it is injected here rather than
        # left to be noticed on the day.
        # ANCHORED AFTER TALOS, NOT AFTER THE AQP CORE. 09_AQP-INFO calls
        # TS02-C3.URCi_IssueGenericEarningVault as a DIRECT module reference, and a direct
        # reference resolves at DEPLOY time -- unlike `ref-X::`, which resolves at runtime.
        # Anchored after 08_DSA it deployed in transaction 20 while TS02-C3 lands in 21, and
        # the round died live with "Module TS02-C3 has no such member". The REPL chain loads
        # Talos first, so nothing in the suite could ever have seen this.
        "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
        # BOUNDARIES PINNED 2026-09-24, MID-DEPLOY. 19 of this round's 24 transactions had already
        # executed on chain, each announcing "file N of 24", when the AQP-INFO ordering fix above
        # re-flowed the packer down to 23. The modules in those 19 were byte-identical either way
        # -- verified before continuing -- but a pipeline that disagrees with the chain about how
        # many transactions the round has is a discrepancy an auditor finds and cannot explain.
        # These four breaks reproduce the original layout exactly, with AQP-INFO moved out of
        # transaction 20 and into 21 behind TS02-C3, which is the whole of the fix.
        "break_before": ["04_TS02-C3.pact", "01_Spark.pact", "04_AQP-BOOT.pact", "03_DSP+.pact"],
    },
    "2026-10-v15-rps": {
        "why": "ONE defect, two lines of Pact: WU_RpsUser|LastRps and WU_RpsUser|PendingRewards "
               "UPDATED FVT|T|RPS|User, while every READER of that row goes through "
               "UR_FVT-RU|RpsUser's with-default-read at last-rps 0.0. So a reward lane added "
               "AFTER a user staked priced correctly for the reader and had no row for the write "
               "side to update, and EVERY collect from that lane aborted with 'No row found "
               "during update' -- reported live 2026-10-26 on a WSTOA lane added to "
               "SubsidiaryTreasury after its holders had staked. Both writers now WRITE, "
               "carrying the sibling field over at its read-side default. That is the whole "
               "\n\n"
               "AND A SECOND DEFECT ON THE SAME ROOT CAUSE, WHICH WAS WORSE BECAUSE IT WAS "
               "SILENT. XI_1|EnsureScoreRewardRows (stake phase 2.2) inserted the absent row at "
               "last-rps = L_i -- right for a NEWCOMER, who must not be paid for the period "
               "before they arrived, and wrong for a holder new only to the LANE, who has been "
               "accruing since its index left zero. Phase 2.3 then banked deb x (L_i - L_i) = 0. "
               "Measured: reader quoted 300.0, staked, reader quoted 0.0, and the collect "
               "reported 'Successfully collected 0.0' -- no abort, no refusal, no event. Had "
               "only the writers been fixed, the first affected user to stake before collecting "
               "would have lost the whole accrual, quietly. The user-row ensure is dropped: "
               "phase 2.3 now writes the row at 0.0 and banks the full accrual as pending, and "
               "phase 2.4 (XI_CheckpointStakeRps) checkpoints last-rps to L_i afterwards -- "
               "correct for both populations, since a newcomer has deb-old 0. The MEMBER row is "
               "still ensured. Pinned by <<TX-AQP-C02S>>, negative-tested by restoring the line "
               "(fails got=0.0 expected=300.0). No repair transaction exists or is needed: "
               "CCp_FvtFixSlice was tested and DECLINES ('0 of 1 listed staker(s), 1 were "
               "already fresh') because it gates on staleness and these holders are not stale -- "
               "an absent row is not corrupt state, it READS as (0.0, 0.0), which is correct."
               "\n\n"
               "Together: no new function, no new table, no new capability, NO INTERFACE BUMP "
               "(AcquisitionRewardPerShareV4 is untouched -- the two writers' signatures and "
               "return types are identical, and only their XE_ wrappers are interface members). "
               "\n\n"
               "WHY THIS ROUND IS SIX MODULES AND NOT ONE. With no interface bump the cascade "
               "rule says nothing has to follow, and that reasoning is WRONG here: "
               "`_dotpin.py --upgrade RPS` reports 5 modules that DOT-call into RPS and so pin "
               "its hash -- AQP-FVT (65 sites), AQP-VCT (72), MTX-AQP (13), AQP-DSA (25), "
               "AQP-INFO (27). RPS reads its own tables, so a pinned caller does not go stale, "
               "it ABORTS with 'hash not blessed', and the tree blesses nothing. They ship "
               "together or the AQP family stops answering. The closure was walked to a fixed "
               "point: none of the five has a pinned caller of its own, so six is the whole "
               "round. Fix pinned by REPL/Stage_02/[6.3]_AQP-COMPREHENSIVE.repl "
               "<<TX-AQP-C02L>>, which asserts the payout EQUALS what the reader quoted while "
               "the row was still absent -- the assertion that fails if the row is materialised "
               "at the current index instead of 0.0, which pays exactly zero.",
        # Scoped by module-declaration strings, not interface names: nothing was bumped, so there
        # is no interface whose name selects this set. Each string below occurs in exactly one
        # .pact file in the tree (checked).
        "interfaces": ["(module RPS GOV", "(module AQP-FVT GOV", "(module AQP-VCT GOV",
                       "(module MTX-AQP GOV", "(module AQP-DSA GOV", "(module AQP-INFO GOV"],
        # No init step: the change is two function bodies. No table is created, no P|A_Define
        # registration is added, so there is nothing an upgrade would fail to re-run.
        "init": [],
        # AQP-INFO sits in no deploy chain, so the chain scan cannot place it. The existing
        # rounds anchor it after 04_TS02-C3.pact, which is NOT in this round -- anchor it after
        # 08_DSA.pact, the last AQP core module here and its immediate predecessor in load order.
        "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "08_DSA.pact")],
    },
    "2026-11-v20-short-accounts": {
        "why": "TWO CANONS, ONE ROUND -- StoicSyntax-Prefixes.md 7.22 and 7.23, both from owner "
               "rulings on 2026-11-04, and the second is why the first could not be finished in "
               "the core alone. "
               "\n\n"
               "7.22 -- NO CLIENT-FACING STRING CARRIES A FULL OURONET ACCOUNT. An account is ~60 "
               "characters; it runs off the edge of every panel that renders it, and the failure "
               "mode is not an error but an unreadable string. `IGNIS::OI|UC_ShortAccount` has "
               "existed as long as the trees have and eighteen files used it; 59 sites across 11 "
               "did not. "
               "\n\n"
               "7.23 -- A CORE `C_` DOES NOT COMPOSE THE RESULT STRING; TALOS DOES. Owner: 'the "
               "core functions just supply the execution. Historically the talos module supplied "
               "the end result string.' The precedent was already live in "
               "`DALOS::C_ControlSmartAccount` + `TS01-C1`, and 598 of 622 sovereign core "
               "entrypoints already followed it. Twelve did not, and the proof that this matters "
               "is 7.22 itself: the account sweep had to edit CODEX -- a CORE module -- because "
               "the sentence a user reads for a StoicTag registration was built there and the "
               "Talos passed it through verbatim. "
               "\n\n"
               "THREE INTERFACES BUMP, AND THAT IS MOST OF THIS ROUND. A return type is part of "
               "a signature, so dropping `:string` from ten core entrypoints forced "
               "CodexV3->V4, PythiaV6->V7 and AcquisitionFarmsVaultsTreasuriesV5->V6, rebound "
               "across 236 occurrences in 46 files. EIGHT of the twenty modules below contain no "
               "edit of their own -- MTX-AQP, DSA, EVCT, DSP+ and the three AppReads ride the "
               "cascade purely because a modref naming V5 cannot bind to a module implementing "
               "V6. That is the trap `HOW-DEPLOY-ROUNDS-WORK.md` names, and the reason every "
               "file is listed by hand below: `_livemodules.py --diff` compares SHAPES and most "
               "of these changed only a version string. "
               "\n\n"
               "IT ALSO CARRIES V19, WHICH NEVER SHIPPED. `--diff` on 2026-11-04 still reported "
               "AQP-VCT's `VACATE-MAX-NONCES` as DEPLOYED-only, so the vacate nonce-cap removal "
               "was still on the repo side; sending this round without 06_VCT.pact would strand "
               "it behind a newer one. `Deploy/PureV19/` stays as the record of a round prepared "
               "and superseded before it went out. "
               "\n\n"
               "VERIFIED: gate green at 29,536 assertions (23,917 positive, 5,619 negative), "
               "identical to the pre-change baseline, zero failures and zero broken suites.",
        # NO INTERFACE PATTERN. The bumps are already applied in the sources, so an interface
        # grep would match the NEW names everywhere and scope nothing. The list is explicit.
        "interfaces": [],
        "also": [
            # -- 7.22, the account-shortening sweep ------------------------------------------
            "1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact",
            "1_SOVEREIGN/STAGE_02/Z_Reads/01_INFO-TWO.pact",
            "2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact",
            # -- 7.23, the core/Talos split (cores) ------------------------------------------
            "1_SOVEREIGN/STAGE_01/2_Core/21_CODEX.pact",
            "1_SOVEREIGN/STAGE_01/2_Core/22_PYTHIA.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/02_DEMIPAD/00_Demipad.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
            # -- 7.23, the Talos wrappers that now narrate -----------------------------------
            "1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact",
            "1_SOVEREIGN/STAGE_01/3_Talos/06_TS01-C4.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact",
            "1_SOVEREIGN/STAGE_02/3_Talos/05_TS02-DPAD.pact",
            # -- the interface cascade: no edit of their own, rebound modrefs only -----------
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
            "2_CITIZEN/Stage_Z/03_DSP+.pact",
            # -- V19's undeployed vacate nonce-cap removal, plus its own cascade -------------
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact",
            # -- in NO deploy chain; placed by `extra` below ---------------------------------
            "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact",
            "2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact",
        ],
        # FOUR MODULES ARE IN NO DEPLOY CHAIN, so `also` marks them as needing redeploy and then
        # nothing emits them. The generator refuses to drop them silently -- "N module(s) MUST
        # redeploy this round but are in NO deploy chain" -- which is the only reason the
        # previous cut of this round was not shipped without `09_AQP-INFO.pact`, the file
        # carrying 16 of the 59 account sites.
        #
        # AppReads load from `modules/APPREADS-OuronetUI.repl`, so no generated batch carries
        # them; each is anchored after the module whose bumped interface it binds.
        "extra": [
            ("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact", "06_TS01-C4.pact"),
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact", "06_TS01-C4.pact"),
            ("2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact", "06_TS01-C4.pact"),
        ],
        # NO INIT. Nothing is created: no table, no registration, no function to call after.
        "init": [],
    },
    "2026-11-v19-vacate-nonce-cap": {
        "why": "THE FLAT NONCE CEILING COMES OFF THE VACATE BATCH. Owner, 2026-11-02: 'there "
               "should be no limit on nonce cap, we use whatever fits. This is decided by the UI "
               "constructor when it creates the transaction that fits, and mustn't be hindered by "
               "the pact code.' "
               "\n\n"
               "WHAT WAS WRONG. `VACATE-MAX-NONCES` capped a batch at 64 total nonces, and sat "
               "beside a beneficiary-aware gas model -- `bens * VACATE-GAS-PER-BEN + nonces * "
               "VACATE-GAS-PER-POS <= VACATE-GAS-BUDGET` -- that admits 481 nonces for a single "
               "beneficiary. The flat 64 therefore bound FIRST, every time, and made the gas model "
               "it was paired with unreachable: `URC_BatchOwnerArraysGasOk`'s own @doc already "
               "said 'concentrated batches fit ~159 nonces vs the old flat ~30', a capacity no "
               "caller could ever use. A pool of ~1,138 staked nonces needed 18 transactions where "
               "gas alone allows ~5. "
               "\n\n"
               "ONE MODULE, NO CASCADE, AND THAT IS CHECKED RATHER THAN ASSUMED. "
               "`URC_VacateBatchNonceTotalOk` was never declared in `AcquisitionVacateV4` -- the "
               "interface occupies lines 2-157 of the file and every edit in this round lands at "
               "line 358 or later, inside the module. So no interface bumps, no consumer rebinds, "
               "and `_livemodules.py --diff` reports exactly one divergent pair: AQP-VCT's "
               "functions and constants. "
               "\n\n"
               "AQP-VCT IS IN `also` FOR THE SAME REASON IT WAS IN V18 -- its body changed and its "
               "signatures did not, so an interface grep cannot see it. The key exists because "
               "this is the second round to need it.",
        # NO INTERFACE BUMP. The removed reader and constant were module-private.
        "interfaces": [],
        "also": ["1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact"],
        # NO INIT. Nothing is created: a defconst and a reader are DELETED and two capability
        # `let` bindings drop a conjunct. There is no table, no registration, and no function to
        # call afterwards -- an init step here would have nothing to do.
        "init": [],
    },
    "2026-10-v18-vacate-lock": {
        "why": "A VACATED POOL STAYS SHUT, and the deferred-score drain moves to the admin band. "
               "Owner ruling 2026-10-30: 'The pool owner has to manually re allow stacking after a "
               "vacate event', and the v2 variant -- which moves assets while DEFERRING the score "
               "-- is kept for observational comparison but gated so clients can only reach the "
               "atomically correct v1. "
               "\n\n"
               "THE MODULE WAS DISAGREEING WITH ITSELF, which is why this is a correction and not "
               "a new rule. XI_ClearVacateInProgress -- the ABORT exit -- has always ended 'Stake "
               "stays disabled (ops re-enable via C_EnablePoolStake)'. The SUCCESS exits "
               "re-enabled it automatically, so a vacate that FAILED stayed locked while one that "
               "SUCCEEDED sprang open: the opposite ordering of caution. "
               "\n\n"
               "FOUR MODULES, ONE BUMP. TalosStageTwo_ClientThree V6 -> V7 renames the three drain "
               "wrappers to AAp_ and C_FinalizeVacate to A_FinalizeVacate, all on "
               "P|ADMINISTRATIVE-SUMMONER with the gasless patron -- the EVCT pattern, so the "
               "CORES keep their names and AcquisitionVacateV4 does NOT bump. The two citizens "
               "ride the cascade for their modrefs only; neither calls a renamed member. "
               "\n\n"
               "AQP-VCT IS IN `also`, NOT IN THE CASCADE. Its body changed and its signatures did "
               "not, so nothing an interface grep can see would have carried it -- and a round "
               "that shipped the new Talos against the old VCT would have deployed wrappers whose "
               "pool still re-opens itself.",
        "interfaces": ["TalosStageTwo_ClientThreeV7"],
        # The behaviour change itself: internal to AQP-VCT, invisible to the cascade. See `also`.
        "also": ["1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact"],
        # NO INIT. No new module, no new table, no new IMP registration -- the round rewrites three
        # function bodies and renames four Talos wrappers. An init transaction here would have
        # nothing to do, and a step that does nothing is a step someone later trusts.
        "init": [],
    },
    "2026-10-v16-unstale-events": {
        "why": "OBSERVABILITY, ONE MODULE. Every un-staling path already fired an @event; each one "
               "announced the REQUEST and not the RESULT. FVT|C>INJECT-FIX, FVT|C>UNSTALE-ALL and "
               "FVT|C>SWEEP-DRAIN carry `chunk` -- the page size ASKED FOR -- while "
               "FVT|C>UNSTALE-MY-SCORES carries only the caller. Nothing said how many stakers were "
               "actually refreshed, and the writes themselves go through RPS|XE>WRITE, which "
               "composes SECURE and carries no @event at all. "
               "\n\n"
               "REPORTED FROM PRODUCTION. An owner injected 100 OURO into OuroLpFarm (486,732 gas) "
               "and then 50 OURO into the same lane (388,534 gas), saw the IDENTICAL five events on "
               "both transactions, and reasonably concluded the inject engine had regressed. It had "
               "not: CC_Inject PHASE 0 fixes the whole stale set it scans -- 'fixing the whole "
               "scanned set implies ZERO stale afterward' -- so the first inject paid down the debt "
               "and the second had nothing left to fix. The ~98k delta was real work, correctly "
               "done, and completely invisible. The forced-fix counts were persisted and readable "
               "via UR_FVT-FFC|Count the whole time: the DATA existed and the SIGNAL did not. "
               "\n\n"
               "ONE new event-only capability, FVT|C>UNSTALED (op, subject, lane, fixed-count, "
               "penalized), emitted ONCE PER TRANSACTION from all seven paths that un-stale: "
               "CC_Inject, CCp_InjectFixChunk, CCp_FvtFixSlice, CCp_UnstaleAll, CC_UnstaleMyScores "
               "(deb half) and CCp_SweepRecomputeChunk, CC_SweepRevokeAnchor (booster half). It "
               "fires even when the count is 0, because 'this ran and found nothing to do' is the "
               "answer that settles the question an operator is asking. "
               "\n\n"
               "NO INTERFACE BUMP AND NO CASCADE: the AQP-FVT interface declares zero defcaps, so a "
               "new capability obliges nothing of any consumer. Verified against the DEPLOYED "
               "artefact rather than against git -- re-emitting the V15 round and diffing it "
               "transaction by transaction against Deploy/PureV15 shows 01 (RPS), 03 (VCT/MTX/DSA) "
               "and 04 (AQP-INFO) byte-identical to what is live, and only 02 (AQP-FVT) changed. "
               "Hence one transaction. Also collapsed a duplicate heavy read in CC_Inject, which "
               "called URH_FvtStalePresentUsers inside BOTH arms of its owner/non-owner branch; it "
               "is now bound once, which is also what makes the count available to the event "
               "(_pricesync records the per-function component count moving 12 -> 11).",
        "interfaces": ["(module AQP-FVT GOV"],
        # No init step: one new defcap and seven emit-event calls. No table is created, no schema
        # gains a field, no P|A_Define registration is added -- nothing an upgrade would fail to
        # re-run, and nothing a pre-existing row could be missing.
        "init": [],
    },
    "2026-10-interfaces": {
        "why": "the 2026-10-12 interface-membership sweep (StoicSyntax-Prefixes.md Sec5, owner "
               "ruling: every user/client function and every UR_/URC_/URH_/UEV_/CAP_/UDC_/UC_ "
               "reader must sit in its module's own interface, not just the ones convenient to "
               "add). 36 sovereign modules gained 307 defun STUBS across 38 bumped interfaces, "
               "closing a gap that had been growing since the house stopped treating a new "
               "function as a reason to touch the interface. No new tables, no new capabilities, "
               "no new IMP registrations -- every stub declares a function the module body "
               "already had. See REPL/tools/_ifacebump.py (the tool that did the mechanical "
               "part) and REPL/tools/_ifacemembership.py (the scanner that is ground truth for "
               "the gap). _dotpin.py --upgrade walked from every one of the 36 content changes "
               "and the cascade is DEEP: DPOF/ATS/DPDC/DPDC-T/AQP-ANK/AQP-SCORE/AQP-POOL/RPS/"
               "AQP-FVT/AQP-VCT/AQP-DSA/TS02-C3 each force a further redeploy (own tables, "
               "pinned-hash abort, not staleness) reaching AQP-INFO, AQP-BOOT, MTX-AQP and AOZ "
               "-- all already swept in by `interfaces` below since each one also NAMES a bumped "
               "interface directly.",
        # Scoped by the 38 bumped interface names, not `all_modules` -- round_modules() matches
        # any .pact file containing one of these strings, which is EXACTLY the set the sweep
        # touched (every `(implements OLD)` -> `(implements NEW)` and every consumer's
        # `object{OLD.Schema}` / `module{OLD}` got rewritten to the new name, nothing else did).
        # Cross-checked against an independent `git status` diff of 1_SOVEREIGN + 2_CITIZEN: same
        # 88 files, modulo the four `excluded` below (which DO contain a new name -- they were
        # swept too -- but are not live, so nothing on chain needs them this round).
        "interfaces": [
            "UtilitySwpV3", "OuronetDalosV3", "IgnisCollectorV4", "BrandingV3",
            "DemiourgosPactOrtoFungibleV3", "AutostakeComputerV3", "AutostakeV4",
            "AutostakeUsageV3", "VestingV3", "StoaLiquidStakingV3", "SwapTracerV4",
            "SwapperV5", "SwapperIssueV5", "SwapperUsageV4", "SwapperMtxV5", "CodexV3",
            "PythiaLedgerV4", "PythiaV6", "InfoOneV3", "DpdcV3", "DpdcCreateV3",
            "DpdcRolesV3", "DpdcManagementV3", "DpdcTransferV3", "DpdcSetsV3", "DpdcNonceV3",
            "DemiourgosLaunchpadV3", "AcquisitionAnchorsV2", "AcquisitionScoresV3",
            "AcquisitionPoolsV2", "AcquisitionRewardPerShareV2",
            "AcquisitionFarmsVaultsTreasuriesV2", "AcquisitionVacateV2", "DsaV2",
            "TalosStageTwo_ClientOneV3", "TalosStageTwo_ClientTwoV3",
            "TalosStageTwo_ClientThreeV3", "TalosStageTwo_DemiPadV3",
            # SECOND-ORDER CASCADE, added after the first wallet simulation. These 21 are not
            # user/client-function gaps -- `_ifacemembership.py` never flagged them -- they are
            # interfaces whose OWN declared signatures type-reference one of the 38 above, so
            # the original sweep's tree-wide consumer rewrite changed THEIR content too without
            # bumping THEM. `_ifacecascade.py` found and bumped all 21 (walked to a fixed point,
            # 3 waves). Listed here so `round_modules()` also catches every file that references
            # ONE OF THESE but none of the 38 directly.
            "BrandingUsagePrimaryV3", "BrandingUsageSecondaryV3", "BrandingUsageTertiaryV3",
            "DemiourgosPactTrueFungibleV3", "DpdcFragmentsV3", "DpdcIssueV3", "InfoTwoV3",
            "OuroborosV3", "OuronetInfoV3", "SaleCustodiansV3", "SaleSnakesV3", "SparksV3",
            "StoicPayV4", "SwapperLiquidityClientV3", "SwapperLiquidityV3",
            "TalosStageOne_ClientFourV9", "TalosStageOne_ClientOneV3",
            "TalosStageOne_ClientPactsV5", "TalosStageOne_ClientThreeV5",
            "TalosStageOne_ClientTwoV3", "TrueFungibleTransferV3",
            # CORRECTED 2026-10-12: this slot used to read "EquityV3", on the belief that it was
            # a pre-existing, never-shipped bump -- a one-off misread of `Deploy/LIVE-MODULES.
            # json`, not re-verified against the chain. A direct `describe-module
            # "ouronet-ns.EQUITY"` (hash-matched, so not drift -- the earlier reading was simply
            # wrong) confirms `EquityV3` has been live since `Deploy/PureV4`. Its body references
            # `IgnisCollectorV4` exactly like the 21 above (the tree-wide consumer-sweep touched
            # it the same way), so it needed the SAME real cascade bump, not a straight re-ship
            # under its already-live name: `EquityV4`.
            "EquityV4",
        ],
        "init": [],
        # Live AppReads modules that dot/modref into something this round touches, confirmed
        # shipped (per the EXCLUDED dict's own "Shipped by PureVn" / "Gate-covered by RDUI-nn"
        # notes below) and therefore due a byte-for-byte refresh even though no deploy chain
        # loads them. O-UI-FOUR is the only one with a REAL dot-call (`STOAICO.`), so it is the
        # only one anchored for correctness rather than convenience; the rest have none (checked:
        # `grep -oE '\([A-Z][A-Za-z0-9|_-]*\.[A-Za-z]'` on each, modref-only or doc-only hits),
        # so each is anchored after the sovereign module it reads, which is a courtesy to a
        # reader of the plan, not a load-order requirement.
        "extra": [
            # Same ordering hazard the 2026-09-aqp round hit and documented above: AQP-INFO
            # calls TS02-C3.URCi_IssueGenericEarningVault as a DIRECT module reference, which
            # resolves at DEPLOY time, so it must be anchored AFTER TS02-C3 lands, not merely
            # after the AQP core. 09_AQP-INFO names AcquisitionScoresV3/AcquisitionPoolsV2/
            # AcquisitionRewardPerShareV2/AcquisitionFarmsVaultsTreasuriesV2/AcquisitionVacateV2/
            # DsaV2/DpdcV3/TalosStageTwo_ClientThreeV3 -- eight of the 38, so it is caught by
            # `round_modules()` but (like 2026-09-aqp) is in no deploy chain.
            ("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
            # AppReads anchors -- CORRECTED after a real sequential replay caught 5 of these 8
            # anchored on only ONE of the page's several `module{...}` type dependencies (the
            # one found first), not the LATEST. A page that type-references an interface not
            # yet deployed fails to LOAD, not merely to run -- `(ref-VST:module{VestingV3} VST)`
            # inside a `let` aborted the whole transaction with "Cannot find module:
            # ouronet-ns.VestingV3" the first time this was tried. Every one of the 8 below is
            # now anchored on whichever of its `module{}` references resolves to the LATEST
            # transaction in this round (checked exhaustively: `grep -oE 'module\{[A-Za-z0-9_]+\}'`
            # per page, each name mapped to its owning file, the latest one wins).
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact", "05_STOAICO.pact"),
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact", "21_CODEX.pact"),
            # O-UI-EIGHT also needs SwapperIssueV5 (SWPI) -- later than its own ATS dependency.
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact", "16_SWPI.pact"),
            # O-UI-NINE also needs SwapperIssueV5 (SWPI) -- later than DPOF or VestingV3.
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact", "16_SWPI.pact"),
            # O-UI-TEN also needs DpdcFragmentsV3/DpdcSetsV3 (DPDC-F/DPDC-S) -- later than
            # DPDC-UDC or DpdcV3.
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact", "09_DPDC-F.pact"),
            # O-UI-THIRTEEN also needs AcquisitionPoolsV2 (AQP-POOL) -- later than AQP-ANK.
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact", "03_AQP.pact"),
            # O-UI-FOURTEEN also needs AcquisitionRewardPerShareV2 (RPS) -- later than AQP-POOL.
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", "04_RPS.pact"),
            ("2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact", "22_PYTHIA.pact"),
        ],
        # NOTE this round's `extra` tuples read (file-to-inject, anchor-already-in-round) -- the
        # OPPOSITE argument order from 2026-09-aqp's `extra` above ("AQP-INFO after TS02-C3").
        # Both the injected file and the anchor must already resolve inside THIS round's `keep`
        # set; every anchor named above is one of the 38-interface matches, confirmed by the
        # `round_modules()` scan this round runs.
        "excluded": {
            # These four contain one of the 38 bumped names too (the sweep rewrote their stale
            # `object{}`/`module{}` refs for tree hygiene) but are NOT live -- the owner is
            # wiring the AppReads read-layer migration personally, page by page, and DPL-UR
            # stays authoritative until each page's reads are deployed BY THAT process, not this
            # one. See the identical reasoning already on file in `2026-09-full`'s own
            # `excluded` map for these same four paths.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact":
                "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally, "
                "page by page. Swept for tree hygiene only; not live, not in this round.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact":
                "HELD BACK with the rest of the folder -- see 01_O-UI-ONE.pact's entry.",
            # Owner-ruled exclusions that predate this round and apply unchanged -- copied
            # rather than referenced because ROUNDS entries are read standalone by `--round`.
            "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact":
                "ARCHIVE MODE (owner, 2026-09-21) -- NOT REDEPLOYED, ever; a deployed module "
                "cannot be removed in Pact so the live copy stays as it is. Its `ref-DALOS:"
                "module{OuronetDalosV2}` type annotation was swept to V3 for tree hygiene, but "
                "that reference is inside a `defconst` (`GOV|MD_DPMF`) evaluated ONCE at DPMF's "
                "own original deploy time and cached forever -- it does not re-run when DALOS "
                "upgrades, so leaving DPMF unredeployed carries no runtime risk from this round.",
            "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact":
                "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live, nothing to upgrade.",
            "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": BLOODSHED,
            "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact":
                "MINT-ONLY, JOB DONE (owner, 2026-09-21) -- same disposition as BLOODSHED above.",
            "2_CITIZEN/Stage_Z/01_DPL-UR.pact":
                "READS-ONLY deployer module. BLOCKED ON A LIVE READ (owner, 2026-09-21): the "
                "owner may have deployed reads directly on chain that never made it back into "
                "this tree, so shipping the local copy could REGRESS live functionality. Also "
                "deploys from its own separate `deploy-stagezz.repl` chain, last, by design -- "
                "not this round's mechanism either way. Swept for tree hygiene only.",
            "2_CITIZEN/Stage_Z/02_EXPLORER.pact":
                "WORK IN PROGRESS, read-only (owner, 2026-09-21). BLOCKED ON A LIVE READ: "
                "unknown whether it exists on mainnet at all. Same `deploy-stagezz.repl` chain "
                "as DPL-UR above. Swept for tree hygiene only.",
        },
    },
    "2026-10-v17-eviction": {
        "why": "REWARD EVICTION + THE RPS SPLIT. Two new modules and a four-interface cascade. "
               "AQP-EVCT lets an FVT owner collect on behalf of every staker with a positive "
               "claimable (owner ask, 2026-10-29: 'Evicts the Rewards to their beneficiaries, "
               "effectively stripping all the reward tokens in the score aggregator'), and "
               "AQP-RPSC carries the cost-preview surface that had to leave RPS to make room. "
               "\n\n"
               "WHY RPS HAD TO BE SPLIT, since the reason is a hard limit and not taste. "
               "04_RPS.pact was 336,132 source bytes emitting 318,758 -- inside the planner's "
               "320,000 cap by 1,242 bytes, with the eviction work still to add. The size charge "
               "grows as the SEVENTH power, so there is no version of this round where RPS also "
               "absorbs the eviction readers. Six cost readers moved to AQP-RPSC "
               "(UDC_LadderPreview, URC_CollectForcedFixIgnis, URC_CollectLadderPreview, "
               "URC_CollectTransferLegIgnis, URC_CollectXferIgnis, "
               "URC_HeterogeneousLaneRouteIgnis) -- `_livemodules.py --diff` lists exactly those "
               "six as DEPLOYED-only, which is the evidence the move is what changed and not "
               "something else. "
               "\n\n"
               "AND THE COLLECT LADDER CHANGED, on an explicit owner directive given before any "
               "code was written: 'Instead of coiling from the beneficiary, it should coil from "
               "the AQP|SC_NAME. This way we would have a common core we could use.' That is "
               "ATSU::XB_Coil (a C_Coil with separate funder and recipient) plus its cost mirror "
               "URCi_CoilTo, which is why AutostakeUsageV3 -> V4 drags TS01-A, TS01-C2, "
               "INFO-ONE+ and OUROBOROS into a round that otherwise has nothing to do with "
               "autostaking. Measured: the ladder went 190,641 -> 208,674 gas (+9.5%) with the "
               "payout amounts identical to 24 decimal places, then 208,611 after the collect "
               "core was extracted. "
               "\n\n"
               "VERIFIED BY DIFFERENTIAL, not by inspection. REPL/Stage_02/[6.2.18]_AQP-EVICT.repl "
               "runs three rounds in ONE transaction on one account -- prime, inject+collect, "
               "inject+evict -- and asserts EXACT equality of the payout, the last-rps "
               "checkpoint, the pending drain and both available-reward aggregates. One "
               "transaction is load-bearing: block time does not advance, so a live stream drips "
               "identically between the rounds. The owner's requirement was 'byte for byte "
               "identical to what would happen when the user makes the reward claim himself'.",
        # SCOPED BY INTERFACE NAME, not `all_modules`. Four bumps and two brand-new interfaces.
        # The two new ones are listed for the same reason 00_AQP-SCHEMAS had to be in the
        # 2026-09-aqp round: a NEW interface is referenced by its consumers and matches no OLD
        # name, so without it here `round_modules()` drops the file that DECLARES it and the
        # round ships modules referencing a type that was never deployed.
        "interfaces": [
            # ATSU gained XB_Coil + URCi_CoilTo for the ladder restructure.
            "AutostakeUsageV4",
            # RPS lost six cost readers to AQP-RPSC and both ladder branches now coil from
            # AQP|SC_NAME.
            "AcquisitionRewardPerShareV5",
            # AQP-FVT gained the collect core (URC_CollectPoolId, XI_CollectDrip, XI_CollectPay,
            # XI_CollectForcedFixPenalty) and the eviction surface (FVT|XE>EVICT-REWARD,
            # XE_EvictDrip, XE_EvictPay).
            "AcquisitionFarmsVaultsTreasuriesV5",
            # TS02-C3 gained the four AQP-EVCT wrappers and P|ADMINISTRATIVE-SUMMONER.
            "TalosStageTwo_ClientThreeV7",
            # NEW: the module that now owns the cost previews RPS used to carry.
            "AcquisitionRewardCostsV1",
            # NEW: reward eviction itself.
            "AcquisitionRewardEvictionV1",
        ],
        "init": [],
        # AQP-EVCT is the ONLY new module with tables (two policy tables); AQP-RPSC declares
        # zero deftables, which is why it needs no entry here. `_livemodules.py --check` reports
        # both as NEVER PROBED -- correct, the sources did not exist before 2026-10-29 -- so
        # there is no chain state to upgrade and `create-table` must stay ACTIVE for EVCT.
        # REMOVE THIS LINE ONCE THE ROUND HAS SHIPPED: re-running it aborts transaction 1 with
        # "Creation of user table ouronet-ns.AQP-EVCT_P|T failed because the table already
        # exists", which is exactly how the 2026-10-24 incident went.
        "new": ["08b_EVCT.pact"],
        # Both halves are missing from the chain by construction -- AQP-EVCT has never been
        # deployed. Without them every AQP-EVCT|* wrapper dies on "None of the guards passed".
        "imp_delta": [
            ("AQP-EVCT",           "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-FVT",            "AQP-EVCT",  "SECURE"),
        ],
        "extra": [
            # SAME ORDERING HAZARD AS EVERY PRIOR AQP ROUND, and it has bitten twice: AQP-INFO
            # calls TS02-C3.URCi_IssueGenericEarningVault as a DIRECT module reference, which
            # resolves at DEPLOY time (unlike `ref-X::`, which resolves at runtime). Anchored
            # after the AQP core it lands before TS02-C3 and the round dies with "Module TS02-C3
            # has no such member". It is in no deploy chain either way.
            ("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
            # O-UI-FOURTEEN type-references AcquisitionRewardPerShareV5, so it must land after
            # RPS. Live (shipped by PureV2/19) and in no deploy chain, same as AQP-INFO.
            ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", "04_RPS.pact"),
        ],
        "excluded": {
            # O-UI-THREE names AutostakeUsageV4 (it reads ATSU) and is HELD BACK with the rest
            # of the AppReads folder -- owner, 2026-09-24, read-layer migration in progress
            # page by page. Note the asymmetry with O-UI-FOURTEEN in `extra` above: FOURTEEN is
            # live and shipped, THREE is not.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact":
                "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally, "
                "page by page. Not live, not in this round.",
            # Owner-ruled exclusions that predate this round and apply unchanged -- copied
            # rather than referenced because ROUNDS entries are read standalone by `--round`.
            "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact":
                "ARCHIVE MODE (owner, 2026-09-21) -- NOT REDEPLOYED, ever; a deployed module "
                "cannot be removed in Pact so the live copy stays as it is.",
            "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact":
                "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live, nothing to upgrade.",
            "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": BLOODSHED,
            "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact":
                "MINT-ONLY, JOB DONE (owner, 2026-09-21) -- same disposition as BLOODSHED above.",
            "2_CITIZEN/Stage_Z/01_DPL-UR.pact":
                "READS-ONLY deployer module. BLOCKED ON A LIVE READ (owner, 2026-09-21).",
            "2_CITIZEN/Stage_Z/02_EXPLORER.pact":
                "WORK IN PROGRESS, read-only (owner, 2026-09-21). BLOCKED ON A LIVE READ.",
        },
    },
    "2026-09-full": {
        "why": "FULL REDEPLOY. The tree has diverged from the 2026-08-30 live snapshot in 127 "
               ".pact files, and two of those changes are breaking across the whole cake: 17 "
               "`UC_` functions renamed to `UCv_` in the Stage-1 utilities (every module calls "
               "them), and `OuronetPolicyV2` gaining `P|A_RemoveIMP`/`P|A_SetIMP` (59 modules "
               "implement it). Interface-name scoping cannot express that -- see `all_modules`.",
        # NO interface filter. `round_modules()` keeps modules that NAME a bumped interface, which
        # is a proxy for "differs from live" and a bad one: it cannot see a changed BODY, and it
        # cannot see a utility whose FUNCTION NAMES changed. Scoping the 2026-09-aqp round that
        # way left 27 in-chain modules unplanned -- among them 01_DALOS.pact (which declares
        # OuronetPolicyV2 itself) and all 13 utilities. Owner caught it by reading the bundle.
        "all_modules": True,
        "interfaces": [],
        # AQP-BOOT Step 0 still belongs here: the AQP family is NEW on chain, so its four
        # P|A_Define calls and the AQP smart-account governor rotate have never run. Do NOT add
        # the whole-chain "Define IMC Policies" blocks -- those are genesis, and replaying them
        # duplicates guards. The upgrade-side registrations go in `imp_delta` below.
        "init": ["AQP-BOOT"],
        # EMPTIED 2026-10-24 -- the AQP family and AQP-BOOT are LIVE. This entry dated from a
        # 2026-09-18 confirmation that they were not, was never re-checked after they shipped, and
        # kept `(create-table ...)` ACTIVE for a family whose tables now exist. Transaction 1 of
        # the next round died on "Creation of user table ouronet-ns.AQP-ANK_P|T failed because the
        # table already exists."  Verify with `_livesurface.py` (one `(list-modules)` call) before
        # ever putting a name back here.
        # 2026-10-29: AQP-EVCT is genuinely new -- `_livemodules.py --check` reports it NEVER
        # PROBED because the source did not exist before today, so there is no chain state to
        # upgrade and its two policy tables must be CREATED. This is the narrow case the emptying
        # note above does not cover: the 2026-10-24 incident was a hardcoded belief that an
        # ALREADY-SHIPPED family was new; this is a file added in the same commit as the entry.
        # Re-verify with `_livemodules.py --check` after the round ships and REMOVE this line --
        # leaving it in reproduces the "table already exists" failure on the round after.
        # (AQP-RPSC, the other new module this round, needs no entry: it declares 0 deftables.)
        "new": ["08b_EVCT.pact"],
        # ANCHORED AFTER TALOS, NOT AFTER THE AQP CORE. 09_AQP-INFO calls
        # TS02-C3.URCi_IssueGenericEarningVault as a DIRECT module reference, and a direct
        # reference resolves at DEPLOY time -- unlike `ref-X::`, which resolves at runtime.
        # Anchored after 08_DSA it deployed in transaction 20 while TS02-C3 lands in 21, and
        # the round died live with "Module TS02-C3 has no such member". The REPL chain loads
        # Talos first, so nothing in the suite could ever have seen this.
        "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
        # BOUNDARIES PINNED 2026-09-24, MID-DEPLOY. 19 of this round's 24 transactions had already
        # executed on chain, each announcing "file N of 24", when the AQP-INFO ordering fix above
        # re-flowed the packer down to 23. The modules in those 19 were byte-identical either way
        # -- verified before continuing -- but a pipeline that disagrees with the chain about how
        # many transactions the round has is a discrepancy an auditor finds and cannot explain.
        # These four breaks reproduce the original layout exactly, with AQP-INFO moved out of
        # transaction 20 and into 21 behind TS02-C3, which is the whole of the fix.
        "break_before": ["04_TS02-C3.pact", "01_Spark.pact", "04_AQP-BOOT.pact", "03_DSP+.pact"],
        # RE-MEASURED AGAINST MAINNET 2026-10-02, and it went from 4 entries to 35.
        #
        # The old four came from a snapshot predating the AQP deploy, under the note below that
        # reads "Owner confirmed 2026-09-18: none of the AQP family is live -- this round
        # deploys it for the first time". That is no longer true: the family IS live, and the
        # registrations its own deploy should have carried are not.
        #
        # Found the hard way. Every Stage-2 AQP call fails with "None of the guards passed" --
        # which is U|G::UEV_Any, i.e. P|UEV_IMC -- because (ouronet-ns.AQP-ANK.P|UR_IMP) holds
        # exactly ONE entry, its own SECURE seed. TS02-C3.P|A_Define never ran. A stale delta is
        # worse than no delta: it looks derived, so nobody re-derives it.
        #
        # HOW THIS LIST WAS PRODUCED, so it can be reproduced rather than trusted:
        #   1. probe (MODULE.P|UR_IMP) on mainnet /local for the 59 modules that expose it
        #      (58 answer; DPMF is archive-mode and its reader is gone) -> 321 registrations
        #   2. python3 REPL/tools/_impdiff.py --live SNAP  -> source expects 286, 35 MISSING
        #   3. SIMULATE EVERY EMITTED LINE against mainnet. All 35 applied cleanly -- which is
        #      the step worth doing, because the diff compares CURRENT SOURCES to a chain
        #      running OLDER module code, so a line can be right for the target state and
        #      refused today if its registrar capability is not live yet. None were.
        #
        # The tool also reports 6 EXTRA and 6 DUPLICATED entries on chain. Neither is actionable
        # from here -- P|A_AddIMP only adds -- but the duplicates are a standing cost, because
        # P|UEV_IMC maps UC_Try over the WHOLE list on every IMC-gated call.
        "imp_delta": [
            ("AQP-ANK",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-DSA",            "TS02-C3",   "P|TALOS-SUMMONER"),
            # AQP-EVCT, 2026-10-29. NEW MODULE, so BOTH halves of its pairing are missing from any
            # chain by construction -- there is nothing to re-measure. Its client entrypoints open
            # with P|UEV_IMC (so TS02-C3 must be registered on it), and it WRITES nothing itself:
            # every write is a forward call into AQP-FVT's XE_EvictDrip / XE_EvictPay, which are
            # IMC-gated too (so its own SECURE must be registered on AQP-FVT, exactly as AQP-VCT's
            # already is live). Omitting either leaves every AQP-EVCT|* wrapper dead on
            # "None of the guards passed" -- the same symptom the 2026-10-02 re-measurement chased.
            ("AQP-EVCT",           "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-FVT",            "AQP-DSA",   "P|DSA|CALLER"),
            ("AQP-FVT",            "AQP-EVCT",  "SECURE"),
            ("AQP-FVT",            "MTX-AQP",   "P|MTX-AQP|CALLER"),
            ("AQP-FVT",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-POOL",           "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-SCORE",          "TS02-C3",   "P|TALOS-SUMMONER"),
            ("AQP-VCT",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("ATS",                "TS01-A",    "P|TS"),
            ("ATSU",               "TS01-A",    "P|TS"),
            ("ATSU",               "TS02-C3",   "P|TALOS-SUMMONER"),
            ("DEMIPAD-CUSTODIANS", "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DEMIPAD-SNAKES",     "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DEMIPAD-SPARK",      "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DEMIPAD-STOICPAY",   "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("DPDC",               "TS02-DPAD", "P|TALOS-SUMMONER"),
            ("IGNIS",              "ATS",       "P|ATS|CALLER"),
            ("IGNIS",              "DPDC",      "P|DPDC|CALLER"),
            ("IGNIS",              "DPDC-I",    "P|DPDC-I|CALLER"),
            ("IGNIS",              "DPOF",      "P|DPOF|CALLER"),
            ("IGNIS",              "DPTF",      "P|DPTF|CALLER"),
            ("IGNIS",              "LIQUID",    "P|LQD|CALLER"),
            ("IGNIS",              "MTX-SWP",   "P|MTX-SWP|CALLER"),
            ("IGNIS",              "SWP",       "P|SWP|CALLER"),
            ("IGNIS",              "SWPI",      "P|SWPI|CALLER"),
            ("IGNIS",              "SWPLC",     "P|SWPLC|CALLER"),
            ("IGNIS",              "TS02-C1",   "P|TALOS-SUMMONER"),
            ("IGNIS",              "VST",       "P|VST|CALLER"),
            ("MTX-AQP",            "TS02-C3",   "P|TALOS-SUMMONER"),
            ("RPS",                "AQP-DSA",   "P|DSA|CALLER"),
            ("RPS",                "MTX-AQP",   "P|MTX-AQP|CALLER"),
            ("STOAICO",            "TS02-CPAD", "P|TALOS-SUMMONER"),
            ("SWPI",               "MTX-SWP",   "P|MTX-SWP|CALLER"),
            ("TS01-A",             "TS02-C3",   "P|TALOS-SUMMONER"),
            ("TS01-A",             "TS02-CPAD", "P|TALOS-SUMMONER"),
        ],
        # EVERY .pact in the tree must be planned or excluded HERE WITH A REASON. A module that is
        # merely absent is indistinguishable from one that was forgotten -- which is exactly how
        # 01_DALOS.pact went missing. `--write` reports anything unaccounted for.
        "excluded": {
            "1_SOVEREIGN/STAGE_01/0_Interfaces/01_Utilities.pact":
                "vestigial registry: declares 0 interfaces, 0 modules (interfaces are co-located "
                "with their modules per StoicSyntax 7.10)",
            "1_SOVEREIGN/STAGE_01/0_Interfaces/02_Core.pact": "vestigial registry, declares nothing",
            "2_CITIZEN/Stage_Z/AppReads/00_Ids.pact":
                "ENTITY-ID REGISTRY, NOT YET IN A ROUND (2026-09-24). OuronetIdsV1 -- the one "
                "authoritative home for the mainnet ids that cannot be computed, replacing "
                "forty-plus scattered copies across the Pact tree and the UI repo. Held back "
                "for one reason: every literal in it was copied from source that PREDATES the "
                "Stage-1/2 redeploy and none has been confirmed against chain. Believed correct "
                "-- the round ran in upgrade mode, so no table was recreated and no id should "
                "have moved -- but a registry exists so nobody has to re-check it, and it earns "
                "that only by being right the first time. Confirm by dirty read, then add to a "
                "round.",
            # AppReads/ IS A STAGED MIGRATION. The owner is rewiring the UI page by page, so
            # modules land here one at a time over weeks and each is excluded until its wiring
            # exists. Nothing in this folder ships until the owner deploys it, by design --
            # DPL-UR stays authoritative until the UI has moved off it, and having both live
            # and answering the same question is the one state worse than either.
            "2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact":
                "APPREADS, Pythia entity 1. Restores DPL-UR::URC_0031 / _0033 / _0034, which "
                "PureV2/14 deleted on the stated grounds that nothing called them. "
                "`@ancientpantheon/codex` calls all three -- the census swept source trees and "
                "never entered node_modules, so a COMPILED DEPENDENCY was invisible to it, and "
                "'no callers found' was read as 'no callers exist'. Shipped by PureV2/19; "
                "gate-covered by RDUI-17.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact":
                "APPREADS, OuronetUI entity 4 (STOAICO). Replaces DPL-UR::URC_0013_StoaICO. "
                "FIXES A LIVE DIVISION BY ZERO: stoa-for-redemption divides by the ICO's "
                "running dollar total, which is 0.0 before the first contribution -- and "
                "`try` does NOT catch an arithmetic exception, so no caller could defend "
                "against it and the page was un-renderable from deploy until the first dollar "
                "arrived. CARRIES FORWARD, deliberately, a second defect: the end date reads "
                "(time \"2026-15-05T20:00:00Z\"), and Pact CLAMPS month 15 to 12 rather than "
                "rejecting it, so the advertised deadline is 5 Dec 2026 where the digits say "
                "15 May. A public deadline is not a porting decision; CT_IcoEnd states the "
                "instant actually produced and awaits an owner ruling. Gate-covered by "
                "RDUI-14.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact":
                "APPREADS, OuronetUI entity 7 (CODEX). Replaces "
                "DPL-UR::URC_0027/0027a/0027b/0027c/0028/0028a/0029 -- the account, Stoa "
                "account and StoicTag selectors plus the pre-transaction overview. No page "
                "composer on purpose: three of the seven are already list-taking mappers. "
                "Every read must ANSWER for a subject that does not exist rather than throw, "
                "which is what its sentinels encode (iz-smart -1, balances -1.0, strings BAR) "
                "-- do not tidy them into false/0.0. Collapses three coin reads into one "
                "`details` sample. Gate-covered by RDUI-13, which asserts object-for-object "
                "parity with DPL-UR on both a live and a non-existent account.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact":
                "APPREADS, OuronetUI entity 8 (TRUEFUNGIBLE). Replaces DPL-UR::URC_0016, "
                "URC_0008a_TrueFungibleEntry + mapper, URCv_0008b_TrueFungibleLPEntry + its "
                "two mappers, and URC_0017_TruefungibleButton. FIXES a mapper with no guard, "
                "where ONE unreadable token emptied the whole list; each member is now `try`-"
                "wrapped and degrades to UDC_ZeroEntry with an ADDITIVE `entry-ok` flag. The "
                "header holds a cross-module `keys` scan so it is URH_ and has zero Pact "
                "callers -- a scan cannot sit inside `try` and _conformance tolerates one only "
                "in an uncalled function. Gate-covered by RDUI-11.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact":
                "APPREADS, OuronetUI entity 9 (ORTOFUNGIBLES). Replaces DPL-UR::URC_0018, "
                "URC_0009a_OrtoFungibleEntry + mapper, URCv_0009b_OrtoFungibleLPEntry + "
                "mapper, URC_0019_OrtofungibleButton, URC_0020_HibernatingNonceData. SHAPED "
                "UNLIKE O-UI-EIGHT because its entry reads DPOF::URH_AccountNonces, a "
                "`select`, which `try` forbids: the VALUATION is split out and wrapped "
                "instead, so the guard sits where the failure is. The sleeping-LP list needs "
                "no try at all -- it checks for the counterpart first, where DPL-UR called a "
                "function it knew would refuse and lost the whole list. Gate-covered by "
                "RDUI-12.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact":
                "APPREADS, OuronetUI entity 10 (COLLECTABLES). Replaces DPL-UR::URC_0021/0022/"
                "0022a x2/0023/0024/0025/0025a/0026 plus UCx_NonFungibleNonceExistance, "
                "renamed URC_IzNonceTaken because `UCx_` claims pure compute over two table "
                "reads. FIXES A LIVE DEFECT: URC_0026 binds (at 0 selected-nonces) eagerly, so "
                "an EMPTY selection throws -- and `wipe` is the one flag that requires an "
                "empty selection, making the Wipe button unreachable and blanking the whole "
                "action bar in the page's initial state. Verified against the live source: "
                "DPL-UR raises where this answers, and the two are identical on any non-empty "
                "selection. Gate-covered by RDUI-15.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact":
                "APPREADS, OuronetUI entity 12 (SWPPAIRS). Replaces "
                "DPL-UR::URC_0003/0004/0005/0010/0011/0014/0015 plus the shared "
                "URC_SWPairCoreRead. FIXES A LIVE DEFECT while porting: DPL-UR carries the "
                "Elite-tier -> max-special-fee-targets rule twice and the copies disagree -- "
                "URC_0015 seeds its or-fold with `true`, whose identity is FALSE, so the tier-5 "
                "branch always fires and every owner below tier 2 is told 7 targets instead of "
                "1. Now a single UC_MaxSpecialFeeTargets, pinned by RDUI-06. Gate-covered by "
                "REPL/modules/APPREADS-OuronetUI.repl; held back with the rest of the folder.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact":
                "APPREADS, OuronetUI entity 3 (ELITE ACCOUNT). Replaces "
                "DPL-UR::URC_0032_EliteAccount and URC_0035_EliteAccountRichList -- the only two "
                "reads the page makes. TWO client reads rather than one, forced: the rich list "
                "runs a cross-module `keys` scan, which cannot live inside a `try`, so folding "
                "it into the panel's composer would make the panel abort wholesale instead of "
                "degrade. Also the heaviest read in the app -- walks every Standard account then "
                "insertion-sorts, O(n^2) under the /local ceiling. Gate-covered by RDUI-09/10, "
                "including an assertion that its duplicated UC_MaxSpecialFeeTargets agrees with "
                "O-UI-TWELVE's on every tier.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact":
                "APPREADS, OuronetUI entity 2 (DASHBOARD). Replaces "
                "DPL-UR::URC_0002_Primordials* -- ten per-asset cards plus a try-composer, in "
                "place of one eager `let` of ~60 bindings returning ~70 flat keys. Gate-covered "
                "by REPL/modules/APPREADS-OuronetUI.repl. Held back with the rest of the folder: the owner "
                "is wiring the read layer page by page, and DPL-UR must stay authoritative until "
                "the UI has moved off it.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact":
                "APPREADS, OuronetUI entity 1 (HEADER). REFERENCE READ MODULE for the split described in "
                "OuronetInformational/HANDOFFS/HANDOFF-read-layer-split.md (owner directive, "
                "2026-09-24). Five per-zone reads plus a try-wrapped composer, replacing "
                "DPL-UR::URC_0001_HeaderV3's single eager `let` in which any one failing "
                "dependency blanked the whole dashboard. Gate-covered by "
                "REPL/modules/APPREADS-OuronetUI.repl. NOT in a round because the owner is wiring the "
                "read layer personally and the other eight modules do not exist yet -- "
                "deploying one page's reads alone would leave DPL-UR and RD-HEADER both live "
                "and answering the same question, which is the one state worse than either.",
            # ADDED 2026-11-18, AND THE GATE IS WHAT NOTICED -- "2 tree module(s) NEITHER
            # PLANNED NOR EXCLUDED". Both files were written after this map was, and the
            # omission is exactly the case the note at the top of `excluded` warns about: an
            # absent module is indistinguishable from a forgotten one. They were excluded in
            # PureV27's own round map and never carried back into the full round, which is the
            # map the DEFAULT_ROUND generates `Deploy/1_Pure/` from.
            #
            # THE REASON IS NOT "HELD BACK" -- that is what PureV27's one-liner said and it is
            # wrong. `_livesurface.py` reports OUiThirteenV1 and OUiFourteenV1 BOTH LIVE, and
            # 13's own header records being "redeployed three times while its anchors surface
            # settled". They are excluded because they are in NO DEPLOY CHAIN: AppReads modules
            # load from `REPL/modules/APPREADS-OuronetUI.repl`, which `_deploybundle.py` does
            # not glob, so no generated batch can carry them and an `all_modules` round cannot
            # plan them even in principle. They are deployed by hand, one page at a time.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact":
                "APPREADS, OuronetUI entity 13 (EARNINGPOOLS, anchors slice). LIVE on chain as "
                "OUiThirteenV1 -- redeployed three times by hand while the anchors surface "
                "settled. In NO DEPLOY CHAIN: AppReads load from "
                "REPL/modules/APPREADS-OuronetUI.repl, which the planner does not glob, so no "
                "generated batch carries it. Gate-covered by that same suite. The first read "
                "module for the acquisition system; it replaces no DPL-UR read.",
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact":
                "APPREADS, OuronetUI entity 14 (EARNINGPOOLS, score-entities slice). LIVE on "
                "chain as OUiFourteenV1. A SEPARATE module from 13 deliberately -- a read module "
                "owns no tables, so the two share no state and either may be redeployed without "
                "re-sending the other. In NO DEPLOY CHAIN, for the same reason as 13.",
            # 15 JOINS THEM, 2026-12-06. It is the delegated-view read module, LIVE as
            # OUiFifteenV2 and byte-identical to the tree -- `_livemodules.py --diff` reports no
            # shape delta for it. It was registered on the V42-era rounds but never on this one,
            # so an `all_modules` round reported it NEITHER PLANNED NOR EXCLUDED on every run
            # since, which is the single state this map exists to forbid.
            "2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact":
                "APPREADS, OuronetUI entity 15 (the DELEGATED view -- agencies, operator "
                "panel, capture). LIVE on chain as OUiFifteenV2. In NO DEPLOY CHAIN, for the "
                "same reason as 13 and 14. Gate-covered by REPL/modules/APPREADS-OuronetUI.repl "
                "and exercised live by dsa-grand-tour.repl GT-RD.",
            "1_SOVEREIGN/STAGE_01/0_Interfaces/03_Talos.pact": "vestigial registry, declares nothing",
            "1_SOVEREIGN/STAGE_02/0_Interfaces/02_Core.pact": "vestigial registry, declares nothing",
            "1_SOVEREIGN/STAGE_02/0_Interfaces/03_Talos.pact": "vestigial registry, declares nothing",
            "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact":
                "ARCHIVE MODE since 2026-09-21 (owner ruling) -- the canonical retirement for an "
                "obsolete module, specified in StoicSyntax-Prefixes.md 7.21 and applied by "
                "REPL/tools/_archivemode.py. Schemas, deftables and every READ function kept; "
                "105 definitions and all three `implements` clauses removed. 2,416 lines -> 848. "
                "DPOF is the live OrtoFungible path.\n"
                "NOT REDEPLOYED, and that is the point: a deployed module cannot be removed in "
                "Pact, so the live copy stays exactly as it is until someone decides otherwise. "
                "Archiving here changes what this REPO carries, not what the chain runs.\n"
                "WHETHER MAINNET DPMF HOLDS ROWS IS UNKNOWN. Its source calls `create-table` "
                "zero times, which proves only that a FRESH boot has no storage -- `create-table` "
                "FAILS when the table already exists, which is exactly why an UPGRADE source "
                "omits it, as this very tool's UPGRADE-vs-GENESIS note explains. An earlier DPMF "
                "may well have created these tables on chain and filled them. Archive mode is "
                "correct either way: rows stay readable if they exist, nothing is lost if they "
                "do not. Settle it with REPL/tools/_liveinventory.py --probe.",
            # ---- 2_CITIZEN: owner dispositions, 2026-09-21 ------------------------------------
            # These are in NO deploy chain, so an `all_modules` round cannot plan them even in
            # principle. Each is excluded for a DIFFERENT reason, and three of the five are
            # BLOCKED ON A LIVE READ this repo cannot perform -- see REPL/tools/_liveinventory.py.
            "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": BLOODSHED,
            "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": BLOODSHED,
            "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact": BLOODSHED,
            "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact":
                "STAGE 3, NOT STARTED (owner, 2026-09-21). CADUCEUS is the bridge module and is "
                "the first thing in Stage 3; ALETHEIA, the oracle, is the other and does not "
                "exist yet. Keep the source as it is and ship nothing: a half-written bridge is "
                "the one module where a premature deploy is worse than none.",
            "2_CITIZEN/Stage_Z/01_DPL-UR.pact":
                "READS-ONLY deployer module. BLOCKED ON A LIVE READ (owner, 2026-09-21): the "
                "owner may have deployed reads directly on chain that never made it back into "
                "this tree, so shipping the local copy could REGRESS live functionality. Check "
                "live first; if live is merely older, refactor it to the current Stage-1/2 "
                "surface and ship. No new code is expected here either way.",
            "2_CITIZEN/Stage_Z/02_EXPLORER.pact":
                "WORK IN PROGRESS, read-only module for the Ouronet Explorer (owner, "
                "2026-09-21). BLOCKED ON A LIVE READ: unknown whether it exists on mainnet at "
                "all. If it does it holds very few functions, which then need refactoring to the "
                "current Stage-1/2 surface.",
        },
    },
    "2026-11-v29-repurpose-blessed": {
        "why": "C_RepurposeBlessed -- THE RECOVERY PATH V28 SHIPPED WITHOUT, plus the canon "
               "reordering that round introduced. Found by the owner reading the module, not by "
               "any check in this repo, which is the first thing worth recording about it. "
               "\n\n"
               "WHAT WAS MISSING, AND WHY IT MATTERS MORE THAN IT LOOKS. Every other special "
               "variant has a repurpose: Frozen, Reserved, Vested, Sleeping, Merged, Slumbered, "
               "Hibernating. Blessed had none. Repurpose is not a convenience -- it is the ONLY "
               "account-recovery mechanism a special token has. For an ordinary DPTF a lost "
               "account is already recoverable (the owner freezes it, wipes it, re-mints); a "
               "special token cannot be recovered that way, because wiping it would destroy "
               "supply its native parent still backs and re-minting would break the 1:1 the link "
               "depends on. Owner, 2026-11-18: *\"if you lose an account, there is no way to "
               "recuperate ... Special tokens need repurpose.\"* Blessed being freely "
               "transferable changes who CAN move it; it gives the holder of a LOST account no "
               "way to. "
               "\n\n"
               "IT WAS HALF-BUILT, AND THE HALF THAT EXISTED WAS INVISIBLE. "
               "`VST|C>REPURPOSE-TRUE-FUNGIBLE` enforced `(contains fr-tag [1 2])` while DPTF's "
               "twin of the same guard had already been widened to `[1 2 3]` for the Blessed "
               "link. BOTH carry a comment calling themselves UNREACHABLE BY CONSTRUCTION -- "
               "which is exactly why one was updated and the other was not, and why nothing "
               "noticed for a whole deploy round. An unreachable backstop is not free: it is a "
               "second copy of a rule that drifts silently, and it becomes reachable the moment "
               "somebody adds the entrypoint it guards. "
               "\n\n"
               "WHICH ID GOES IN, because it is not the obvious one. `<dptf-to-repurpose>` is the "
               "`B|` id, NOT the native: the capability resolves authority through the link "
               "(`UR_Blessing b` -> the native) so the SIGNER is the native token's owner while "
               "the thing wiped and re-minted is the Blessed one. Pass the native id instead and "
               "authority resolves to `UR_Konto(B|)` = `VST|SC_NAME`, which no human holds. "
               "Pinned both ways by `modules/VST.repl` `<<VST-B10>>` / `<<VST-B11>>`, the second "
               "asserting the refusal MESSAGE (`Executor is not the Token Owner`) so it cannot "
               "pass on an empty balance. "
               "\n\n"
               "RECOVERY IS NOT TAXED, AND NOBODY WROTE THAT EITHER. The final leg is "
               "`TFT::C_Transfer` out of `VST|SC_NAME`, which `UR_AutonomicRoles` makes "
               "fee-exempt -- so recovering a Blessed balance does not burn a quarter of what it "
               "recovers. Inherited, not written, therefore pinned (`<<VST-B10>>`), alongside "
               "supply-neutrality: wipe + re-mint must not drift the 1:1 against the parent. "
               "\n\n"
               "THE REORDERING, which is the other half of the owner's instruction (*\"rearange "
               "the functions in the module, following the stoic syntax, i saw XE function "
               "between C_ functions\"*). Three canon violations in `11_VST.pact`, ALL "
               "PRE-EXISTING AND ALL ALREADY SHIPPED: `URC_SpecialLegIssuerRestricted` and "
               "`URC_SpecialTransferRoleKonto` sat in region {5.7} User, two classes out of "
               "place, and `XE_Unsleep` sat between `C_Sleep` and `C_Unsleep` in the body AND "
               "after the whole `[C]` block in the interface -- class 6 after class 7. The "
               "interface one was INTRODUCED BY A TOOL: `_ifacebump.py` appends its stubs under "
               "a banner at the END of the interface, which is correct about membership and "
               "wrong about order. Moved BY HAND, carrying their commentary, because "
               "`tools/canon_check.py` says in its own output that the emitter drops adjacent "
               "comments and 11 would have been lost here. Blessed's own members are now where "
               "Blessed belongs: the LAST true-fungible special, after Reserved and immediately "
               "before `C_Vest`, in the module, the interface, Talos and INFO-ONE alike. "
               "\n\n"
               "ONE INTERFACE GAP CLOSED ON THE WAY. `URC_SpecialLegIssuerRestricted` carried "
               "*\"MODULE-ONLY, NOT DECLARED IN VestingV2 -- that interface is deployed and "
               "cannot change\"*. That note was stale in both directions: the version it names "
               "is three behind, and its neighbour `URC_SpecialTransferRoleKonto`, which the "
               "same comment sat above, had been declared at some point without anyone deleting "
               "the claim that it was not. The 2026-10-12 owner ruling puts every unprotected "
               "reader in its interface by default; the only thing that ever blocked this one "
               "was a version that could not change, and this round changes it. "
               "\n\n"
               "THE ROUND IS SMALL -- 11 modules, 3 interfaces -- because the cascade is. "
               "`VestingV4 -> V5`, `TalosStageOne_ClientTwoV4 -> V5`, `InfoOneV4 -> V5`, and the "
               "transitive walk reaches a fixpoint immediately: confirmed twice, by "
               "`_ifacecascade.py --list` (0 drifted) and by an independent grep for interfaces "
               "whose BODY names one of the three, which found only self-references. The V28 "
               "lesson is that one tool's word is not enough here. "
               "\n\n"
               "NO REPAIR TRANSACTION. No schema changed -- `C_RepurposeBlessed` writes nothing "
               "new, it composes `XI_RepurposeTrueFungible`, which already existed and already "
               "ships. There is no field to backfill and no row to touch.",
        "interfaces": ["InfoOneV5", "TalosStageOne_ClientTwoV5", "VestingV5"],
        "also": [
            # Each is ALSO selected by the interface scoping above -- every one names a bumped
            # interface. Listed so a reader need not re-derive which 11 of 81 modules move.
            # The first three are the BODY changes this round exists for; the remaining eight
            # redeploy only because a modref they bind was renamed, which is a hard break rather
            # than a stale read: a consumer still typed to the PREVIOUS Vesting interface fails
            # to type-check the instant VST stops implementing it.
            #
            # (The old version is named here in words rather than as a modref literal on
            # purpose. `_ifacecascade.py --check` scans tools for emitted interface names and
            # cannot distinguish an explanatory mention from a live emit template -- it carries
            # a registry of accepted prose examples, and a registry only works while it is short
            # enough to read. Rewording costs nothing; an entry is a precedent.)
            "1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact",
            "1_SOVEREIGN/STAGE_01/3_Talos/03_TS01-C2.pact",
            "1_SOVEREIGN/STAGE_01/Z_Reads/02_INFO-ONE+.pact",
        ],
        # Nothing is new on chain. No module is added, so no `create-table` must survive and the
        # default `upgrade` mode is correct.
        "new": [],
        "extra": [],
        # No init step: no new module, so no new policy pairing and no IMP registration.
        "init": [],
        # SHARED WITH V28 BY REFERENCE, NOT COPIED. The exclusion set is the project's standing
        # never-ship list (archive-mode DPMF, the held-back AppReads folder, the Bloodshed
        # minters, ...) and it is identical for this round. This file already states the reason
        # a reason is not restated: "two copies of a reason is two things to update". Assigned
        # immediately below, where the dict literal can refer to its own sibling.
        "excluded": None,
    },
}
# See the `excluded: None` note on the V29 entry -- the standing never-ship set is ONE object,
# shared, so a module retired tomorrow is retired for every round that references it.
ROUNDS["2026-11-v29-repurpose-blessed"]["excluded"] = \
    ROUNDS["2026-11-v28-blessed"]["excluded"]

ROUNDS["2026-11-v30-evented-x-band"] = {
    "why": "DE-EVENT THE FIVE X-BAND CAPABILITIES. A pure metadata round: five `@event` lines "
           "removed, three module bodies changed, NO interface touched and no schema touched. "
           "\n\n"
           "WHAT WAS WRONG. Owner ruling 2026-10-06: *\"Only the main capability of a given User "
           "function (either `C_` or `A_`) must be evented, not its internal capability. If more "
           "evented capabilities appear on explorer, it poisons the well.\"* An `XI_`/`XE_`/`XB_` "
           "capability is acquired only THROUGH its outer capability, so its event carries no "
           "information the outer event does not already carry -- while making one operation "
           "indistinguishable, to anything reading the chain, from two. "
           "\n\n"
           "FOUND BY THE OWNER READING AN EXPLORER, not by any check here. A single eviction on "
           "`StoicismVault` emitted EIGHT identical `FVT|XE>EVICT-REWARD` events plus one "
           "`FVT|XE>EVICT-BULK-PAY`, beside the one legitimate `EVCT|C>FULL-EVICT`. Identical "
           "params on all eight -- same beneficiary, vault, nonce, score entity and lane -- so "
           "they could not even be told apart by a consumer that wanted them. "
           "\n\n"
           "FIVE, NOT TWO. A scan of all 1,043 defcaps found `VST|XE>UNSLEEP`, "
           "`SCR|XE>DRAIN-BASE`, `SCR|XE>APPLY-RAW-BASE-DELTA`, `FVT|XE>EVICT-REWARD` and "
           "`FVT|XE>EVICT-BULK-PAY`. "
           "\n\n"
           "AND NOT ONE OF THE FIVE WAS AMONG THE EIGHT THE RULING'S OWN SWEEP FIXED, which is "
           "the finding that matters more than the fix. That sweep (2026-10-06, 8 violations "
           "across 4 modules) was done BY HAND and never mechanised, so for six weeks the ruling "
           "was unenforced and five new violations accumulated silently -- the symptom of a "
           "missing check is not an error, it is drift that surfaces on an explorer. "
           "`_conformance.py` now carries `evented-x-band`, negative-tested both ways, and it "
           "matches a STANDALONE `@event` line rather than the bare token: the ruling's own first "
           "scan reported two false positives from `@doc` prose ending *\"Not @event -- P|UEV_IMC "
           "on XE entry\"*, i.e. it flagged the sentence documenting compliance. "
           "\n\n"
           "NOTHING CONSUMES THEM, verified: zero hits for these capability names across "
           "OuronetUI and `_libs`. No REPL assertion reads them either -- the only occurrences in "
           "`REPL/` are two prose comments. An EXTERNAL indexer cannot be ruled out from here, "
           "but by the ruling's own argument such a consumer is already double-counting.",
    "interfaces": [],
    "also": [
        # The three module bodies that changed. NO interface moves this round, so the usual
        # interface-driven scoping selects nothing and this list IS the round.
        "1_SOVEREIGN/STAGE_01/2_Core/11_VST.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
    ],
    # Nothing new on chain; no schema changed, so no repair transaction and no create-table.
    "new": [],
    "extra": [],
    "init": [],
    "excluded": ROUNDS["2026-11-v28-blessed"]["excluded"],
}

ROUNDS["2026-11-v31-unity"] = {
    "why": "UNITY REACHES CHAIN -- the stoa-ns coin, its Vesta Vault, and the wrapped-Unity peg. "
           "The round has a shape no previous one has had: it deploys into TWO NAMESPACES with "
           "TWO DIFFERENT CHAIN TARGETS, and that is why file `00` exists. "
           "\n\n"
           "FILE 00 IS `stoa-ns` AND GOES TO EVERY CHAIN. Native Unity is a coin: balances, "
           "escrow and the volumetric fee exist on all 20 chains, so `UNITY` and its three "
           "interfaces must be present on all 20. Files 01..NN are `ouronet-ns` and go to "
           "CHAIN 0 ONLY, like every Ouronet round before them. Mixing the two in one "
           "transaction is not a tidiness question -- it is unexecutable: sent to every chain "
           "it would deploy the Ouronet cake 20 times, and sent to chain 0 it would leave Unity "
           "absent on 19 chains while `coin` on those chains is expected to mint it. The "
           "generated full chain DID mix them (`Deploy/1_Pure/02_deploy.pact` carried UNITY and "
           "IGNIS together), which is how the requirement was noticed. "
           "\n\n"
           "WHAT IS NEW, never on chain: `UNITY` plus `UnityMakerV2` (the `coin` -> mint "
           "contract), `UnityVestaVaultV1` (the UVV payout surface) and `UnityWrapV1` (the peg: "
           "`XE_WrapDeposit`, `XE_UnwrapWithdraw`, `XE_SettleWrappedFee`). TEN TABLES ship with "
           "the module, and until 2026-11-22 they did not: all ten `create-table` calls lived in "
           "`REPL/deploy-unity.repl` and nowhere else, which made UNITY the one module in the "
           "tree with `deftable` forms and no `create-table` beside them. `_deploybundle.py` "
           "concatenates `.pact` SOURCES, so the emitted file declared ten tables and created "
           "NONE -- a module that loads, passes every signature check, and fails on the first "
           "read of any table it owns. They are in `01_UNITY.pact` now, where the other 61 "
           "modules keep theirs. "
           "\n\n"
           "FIVE INTERFACES BUMP, MEASURED AGAINST THE CHAIN rather than taken from the handoff: "
           "`AcquisitionScoresV8->V9`, `TalosStageTwo_ClientThreeV9->V10`, "
           "`AcquisitionPoolBootV2->V3`, `StoaLiquidStakingV3->V4`, "
           "`TalosStageOne_ClientTwoV5->V6`. The handoff checkpoint recorded the cascade at "
           "TWELVE modules when three of those five had bumped; re-derived at five it is "
           "TWENTY-TWO ouronet modules. The two extra bumps are what did it: `StoaLiquidStakingV4` "
           "pulls in OUROBOROS, TS01-A, TS01-C3, INFO-ONE+ and Demipad, and "
           "`TalosStageOne_ClientTwoV6` pulls in AOZ and Spark -- none of which this work touched "
           "and all of which must ship, because a modref naming V5 cannot bind to a module that "
           "now implements V6. THIS IS STEP 2 OF THE PROCEDURE EARNING ITS PLACE for the second "
           "time in two rounds. "
           "\n\n"
           "STEP 2a RE-RUN AND CLEAN. The handoff's own instruction was to re-run the transitive "
           "fixpoint if any further interface bumped, and two had. Checked mechanically over all "
           "104 interface families: no CURRENT interface names a superseded version of any other, "
           "so the cascade stops at first order. That is a property of these five, not of the "
           "tree -- re-run it again on the next bump. "
           "\n\n"
           "SHAPE CHANGES, from `_livemodules.py --diff`: AQP-SCORE (`UEV_ScoreNotCritical`, the "
           "management lock, plus `P|A_DefineUnity` and the UVV push), TS02-C3 "
           "(`AQP|A>MAKE-SCORE-CRITICAL` and `AQP-SCR|A_MakeScoreCritical`, now executor-canon), "
           "TFT and LIQUID (`P|A_DefineUnity`; LIQUID also `C_WrapUnity`/`C_UnwrapUnity`), "
           "TS01-C2 (`LQD|C_WrapUnity`/`LQD|C_UnwrapUnity`) and AQP-BOOT (Steps 13a/13b/14b/15-20). "
           "\n\n"
           "NOT IN THIS ROUND, deliberately. `coin` is unchanged -- owner deferred, 2026-11-21 -- "
           "so `coin.coinbase` still does not call `XE_Mint` and NO UNITY IS EMITTED by this "
           "round. It stands the machinery up; it does not start the emission. The pre-existing "
           "`BLOODSHED-*` / `NOSFERATU` / `AQP-FVT` shape drift that `--diff` also reports is "
           "older than this work and is not swept in.",
    "interfaces": [
        # The five bumps. Named at their NEW versions, which is what consumers now carry.
        "AcquisitionPoolBootV3", "AcquisitionScoresV9", "StoaLiquidStakingV4",
        "TalosStageOne_ClientTwoV6", "TalosStageTwo_ClientThreeV10",
        # UNITY's three. Listed so the round METADATA records them as shipping, but they select
        # nothing on their own: `round_modules()` walks 1_SOVEREIGN and 2_CITIZEN only, so the
        # `0_Stoa` files come in through `also` below. Both are needed and they are not redundant
        # -- this key is what `_liveinterfaces.py` reads to know an interface is new on chain.
        "UnityMakerV2", "UnityVestaVaultV1", "UnityWrapV1",
        # THE TWO SHARED `stoa-ns` INTERFACES, and they are the reason UNITY can be deployed off
        # chain 0 at all. `StoaPolicyV1` mirrors `ouronet-ns.OuronetPolicyV2`, which lives inside
        # `01_DALOS.pact` and so exists on chain 0 alone -- an `implements` of a missing interface
        # is fatal at LOAD. `StoaAccountReaderV1` gives the three DALOS account readers a TYPE
        # that resolves everywhere, so UNITY can hold a stored modref instead of naming
        # `ouronet-ns.DALOS`, which was the other load-time blocker.
        "StoaPolicyV1", "StoaAccountReaderV1",
    ],
    "also": [
        # `0_Stoa` IS OUTSIDE THE CASCADE SCAN. round_modules() os.walks 1_SOVEREIGN and
        # 2_CITIZEN; UNITY lives in neither, so without these four lines the round would ship 22
        # ouronet modules that name interfaces the chain does not have. The interfaces come
        # first because UNITY `implements` all three.
        # THESE TWO COME BEFORE EVERYTHING, including UNITY's own three, because `01_DALOS.pact`
        # now carries `(implements stoa-ns.StoaAccountReaderV1)`. They are in file `00`, which is
        # the first transaction of the round, so DALOS in a later file finds them.
        "0_Stoa/unity/0_Interfaces/04_StoaPolicyV1.pact",
        "0_Stoa/unity/0_Interfaces/05_StoaAccountReaderV1.pact",
        "0_Stoa/unity/0_Interfaces/01_UnityMakerV2.pact",
        "0_Stoa/unity/0_Interfaces/02_UnityVestaVaultV1.pact",
        "0_Stoa/unity/0_Interfaces/03_UnityWrapV1.pact",
        "0_Stoa/unity/01_UNITY.pact",
    ],
    # EMPTY ON PURPOSE. UNITY is new on chain and its ten `create-table` calls must be ACTIVE,
    # but that is declared ONCE, in the module-level `NEW_MODULES` list, because it is equally
    # true of `Deploy/1_Pure/` -- `_livetables.py` was reporting all ten as UNVERIFIED there.
    # Repeating the path here would be a second place for the same fact to go stale when the
    # round lands and the entry has to come out.
    "new": [],
    # INJECTED, because it is in no deploy chain and still must ship. `extra` is the mechanism
    # PureV10 and PureV13 used for exactly this -- it places a file into the plan after a named
    # one, so the AppRead becomes a GENERATED, diffable transaction instead of a paste nobody
    # checks. Positioned last: it only READS, so nothing waits on it, and it must come after
    # AQP-SCORE, which it binds to.
    "extra": [("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", "03_DSP+.pact")],
    "init": [],
    # THE NAMESPACE SPLIT. These basenames form file `00`, which is deployed to EVERY CHAIN; the
    # rest of the round is chain 0. `_purev31.py` reads this key to do the numbering, and the
    # planner reads it as a batch boundary, so one declaration drives both and they cannot
    # disagree about where the seam is.
    "chain_all": ["04_StoaPolicyV1.pact", "05_StoaAccountReaderV1.pact",
                  "01_UnityMakerV2.pact", "02_UnityVestaVaultV1.pact",
                  "03_UnityWrapV1.pact", "01_UNITY.pact"],
    # Boundaries pinned, not left to the packer. `09_TFT.pact` is the first ouronet module after
    # UNITY in chain order, so breaking before it is what keeps file 00 pure `stoa-ns`.
    "break_before": ["04_StoaPolicyV1.pact", "01_DALOS.pact", "09_TFT.pact",
                     "04_TS02-C3.pact", "01_Spark.pact", "04_AQP-BOOT.pact", "03_DSP+.pact"],
    # INHERITED MINUS ONE, and the one matters. V28's dict excludes all eleven OuronetUI
    # AppReads on the true grounds that they are in no deploy chain -- but `excluded` REMOVES
    # from the keep-set, so an excluded module cannot be reported as an orphan either. This
    # round bumps `AcquisitionScoresV8->V9` and `14_O-UI-FOURTEEN.pact` names it: inheriting
    # the exclusion would drop, SILENTLY, a live module that must redeploy or stay bound to V8
    # and stop answering. Dropping the entry instead routes it to the planner's
    # "MUST redeploy but is in NO deploy chain" warning, which is the loud path that exists for
    # exactly this case. It is carried into the round folder by hand; see the round README.
    "excluded": {k: v for k, v in ROUNDS["2026-11-v28-blessed"]["excluded"].items()
                 if "14_O-UI-FOURTEEN" not in k},
}

ROUNDS["2026-11-v32-previews-and-fee"] = {
    "why": "THE TWO THINGS V31 LEFT UNDONE, and one of them is the only priced-but-unquotable "
           "surface the registry has ever carried. "
           "\n\n"
           "1] THE UNITY WRAP PREVIEWS. PureV31 put `LQD|C_WrapUnity` / `LQD|C_UnwrapUnity` on "
           "chain with NO `INFO_` reader, so OuronetUI skipped both and no cost could be shown "
           "before signing. The fix is two steps deep and that is why it did not ride V31: an "
           "`INFO_` for a wrap is `OI|UDC_DynamicIgnisCost` over `LIQUID::URCi_<op>`, and the "
           "`URCi_` did not exist either. So LIQUID gains `URCi_WrapUnity` / `URCi_UnwrapUnity` "
           "(StoaLiquidStakingV4 -> V5, SEVEN consumers) and INFO-ONE gains the two readers "
           "(InfoOneV5 -> V6, which NOTHING else names, so it cascades no further). "
           "`modules/UNITY-WRAP.repl` <<UW-4b/4c/14b/14c>> assert each quote equals what the op "
           "actually charged, and that it is non-zero -- a quote of 0 matches a charge of 0 and "
           "is exactly how an unwired preview passes a cost test. "
           "\n\n"
           "2] THE DSA OPERATOR FEE FLOOR, 10 per-mille (1%) -> 1 (0.1%), owner ruling "
           "2026-11-22. The CEILING protects a delegator -- nobody may be charged more than "
           "half. The floor protected nobody: an operator willing to run nodes for a tenth of a "
           "percent is competing on price, which is the behaviour a delegated-staking market "
           "wants, and 10 simply forbade the most competitive offers. ZERO stays refused "
           "because the agency row's own default IS `DSA_FEE_MIN`, so a floor of 0 would make "
           "'never configured' and 'deliberately free' the same value. "
           "\n\n"
           "`--diff` LISTS NEITHER AQP-DSA NOR THE CASCADE, and both omissions are the "
           "documented trap. A `defconst` is not interface surface, so lowering the fee floor "
           "changes no function and AQP-DSA reads as identical -- while a module whose constant "
           "is wrong enforces the wrong rule. And the five cascade-only modules re-point their "
           "StoaLiquidStaking modref from V4 to V5 without gaining or losing a function. Eight "
           "modules ship; `--diff` sees two. "
           "\n\n"
           "THE SENTENCE ABOVE AVOIDS THE LITERAL `module{...}` FORM ON PURPOSE. "
           "`_ifacecascade.py` scans generator SOURCE for a modref naming a superseded interface, "
           "because a generator that emits one regenerates its artefact back to the old name -- "
           "and the symptom is BROKEN suites with a failure count of zero. It cannot tell a "
           "string that is EMITTED from a string that merely DESCRIBES, since both are Python "
           "strings, and it is right not to guess: the cost of its conservatism is a reworded "
           "comment, the cost of a false negative is a silently reverted interface bump. "
           "\n\n"
           "ONE ORDERING CONSTRAINT THAT IS NOT INTERNAL TO THE ROUND: AQP-BOOT Step 14 must be "
           "sent AFTER this, or an agency opened at the intended 5 per-mille (0.5%) is refused "
           "by the live floor of 10 -- in the capability, before the body.",
    "interfaces": ["StoaLiquidStakingV5", "InfoOneV6"],
    "also": [],
    # EMPTY. Every module here is already on chain, so upgrade mode is correct and the
    # `create-table` forms must stay suppressed. V31's entry listed UNITY because UNITY was new.
    "new": [],
    # INJECTED, AND THE TOOL PROVED WHY IT HAD TO BE. `round_modules()` selects by interface
    # cascade and by shape diff; `08_DSA.pact` changes NEITHER -- `DSA_FEE_MIN` is a `defconst`,
    # so no signature moves and no interface is named. Planned without this line the round
    # reported "modules needing redeploy: 7" and silently omitted the module the round's SECOND
    # HALF is about. The fee floor would still have been 10 on chain, Step 14 at 5 per-mille
    # would still have aborted, and every check in the repo would have been green.
    #
    # `extra` is the same mechanism PureV10/V13/V31 used for a module in no deploy chain. Here
    # it is a module in the chain whose change is invisible to selection, which is a different
    # cause and the same remedy: name it, so it ships.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact", "02_INFO-ONE+.pact")],
    "init": [],
    # NO `chain_all` KEY. Unlike V31 this round is entirely `ouronet-ns`, so there is no
    # namespace seam to assert and no all-chain file: every module here lives on chain 0.
    "break_before": ["12_LIQUID.pact", "02_INFO-ONE+.pact", "08_DSA.pact"],
    "excluded": dict(ROUNDS["2026-11-v31-unity"]["excluded"]),
}

ROUNDS["2026-11-v33-dsa-capture"] = {
    "why": "ONE FUNCTION BODY, AND IT IS THE DIFFERENCE BETWEEN A DELEGATION VAULT THAT WORKS "
           "AND ONE THAT SILENTLY PAYS NOTHING. "
           "\n\n"
           "`URC_CaptureUnits` capped an agency's capture by `nodes` UNCONDITIONALLY. "
           "`DSA-DELEGATED-STAKING-DESIGN.md` Sec3 had specified the other branch from the "
           "start -- `if OFF, the node/uptime check is disabled: capture-units = "
           "floor(Q/unit-score)` -- and when the per-FVT `oracle-on` flag was globalised into "
           "`FVT|DsaOracleConfig.external-oracle`, that move carried the EXPIRY half into "
           "`URC_MemberEffectiveCapture` and left the NODE-CAP half behind. The switch "
           "therefore turned off freshness, not oracling. The per-FVT flag the spec names is "
           "still WRITTEN by `XE_SetFvtOracleOn` and never READ. "
           "\n\n"
           "WHY NO TEST SAW IT. Every DSA fixture opens an agency and then WRITES AN ORACLE, so "
           "`nodes` was never 0 at the moment capture was read -- and `<<TX-P3-03>>` asserts "
           "`capture-units 0 before oracle`, which is CORRECT while the switch is ON and was "
           "the only case exercised. The defect appears only in the configuration the switch "
           "exists to serve: a vault running with no reporter. It took MAINNET to surface it. "
           "`AncientHoldings` opened with Q=369,920 -- 18 units of capacity -- and captured 0. "
           "\n\n"
           "AFTER THIS: oracle OFF => capture is what the stake supports, nodes ignored, no "
           "reporter and no attestation step of any kind. Oracle ON is unchanged: "
           "min(floor(Q/unit-score), nodes). Owner ruling 2026-11-22: an agency DECLARES "
           "nothing in either mode -- off, the stake decides; on, the oracle reports and the "
           "lower of the two binds. "
           "\n\n"
           "`--diff` DOES NOT LIST AQP-DSA, for the THIRD distinct reason in three rounds. V32 "
           "was a `defconst`; this is a FUNCTION BODY. Shape comparison sees names and "
           "signatures, and neither moved -- so the module reads as identical to the chain "
           "while computing a different answer. Injected through `extra` and pinned in the "
           "round tool's EXPECTED set. "
           "\n\n"
           "AFTER THE SEND: `capture-units` is STORED, refreshed on a stake, an unstake or an "
           "oracle write. Every agency opened before this keeps its stale value until one of "
           "those happens -- or until anyone calls the permissionless "
           "`AQP-DSA|C_RecomputeCapture`, which exists for exactly this. One call per agency.",
    "interfaces": [],
    # THE WHOLE ROUND, and it has to come in through `also` rather than `extra`.
    # `round_modules()` finds NOTHING here: no interface changed and no signature moved, so the
    # cascade scan and the shape diff both return empty. `extra` places a file AFTER a named
    # one and therefore needs an anchor already in the round -- there is none, and the planner
    # says so: "cannot place 08_DSA.pact -- anchor None is not in this round". `also` is the
    # mechanism for a file the scan cannot reach at all, which is exactly this case.
    "also": ["1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact"],
    "new": [],
    "extra": [],
    "init": [],
    "break_before": ["08_DSA.pact"],
    "excluded": dict(ROUNDS["2026-11-v32-previews-and-fee"]["excluded"]),
}

ROUNDS["2026-11-v34-poolsforasset"] = {
    "why": "ONE NEW READER, BECAUSE THE OLD ONE SENT A REAL STAKE TO THE WRONG FARM. "
           "\n\n"
           "`URH_14|PoolForAsset` filters every pool by asset and ends on `(at 0 hit)` -- the "
           "FIRST match, the rest discarded, nothing said. Correct while one asset meant one "
           "pool; wrong from the day `SStoaLpPool` was issued over the LP `DHOuroLp` already "
           "took. `AQP-POOL` has NO uniqueness check on the asset, deliberately: two pools over "
           "one token is how a holder CHOOSES which farm to stake into. "
           "\n\n"
           "WHAT IT COST, 2026-11-22. OuronetUI filled its stake form's `pool-id` from that "
           "reader, so a staker standing on the SStoaLpPool page staked 1,000,000 frozen LP "
           "into `DHOuroLp`. NOTHING FAILED -- the transaction succeeded, the wrong id showed "
           "as a pre-filled SYSTEM value, and the pool's own positions tab correctly reported "
           "nothing, because there genuinely was nothing in THAT pool. Every surface told the "
           "truth about the wrong pool. "
           "\n\n"
           "`URH_14|PoolsForAsset:[string]` returns them all. The singular STAYS, for callers "
           "that already know which pool they mean, and now carries a `!!` pointing at the "
           "plural. Note the two answer differently on 'none': BAR from the singular, an EMPTY "
           "LIST from the plural. "
           "\n\n"
           "ADDITIVE, SO `OUiFourteenV1 -> V2` AND NOTHING CASCADES: no other module names that "
           "interface -- O-UI-FOURTEEN is an AppRead and its only consumer is the UI, over "
           "/local. "
           "\n\n"
           "O-UI-FOURTEEN IS IN NO DEPLOY CHAIN. AppReads load from `modules/APPREADS-OuronetUI "
           ".repl`, which the planner never globs, so this comes in through `also` -- the same "
           "mechanism PureV31 used to carry it.",
    "interfaces": ["OUiFourteenV2"],
    "also": [],
    "new": [],
    # `after = None` -- APPEND. There is no anchor: this round has exactly one module and it is
    # in no deploy chain. `also` was tried first and does not work here: it widens the keep-set,
    # but a file still has to appear in SOME loader block to be placed, and AppReads appear in
    # none. See the `after is None` branch in `_run_scoped_round`.
    "extra": [("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None)],
    "init": [],
    "break_before": [],
    "excluded": dict(ROUNDS["2026-11-v33-dsa-capture"]["excluded"]),
}

ROUNDS["2026-11-v35-dsa-enumerators"] = {
    "why": "THREE ENUMERATORS, BECAUSE THE DELEGATED SCREENS HAVE NOTHING TO ASK. "
           "\n\n"
           "OuronetUI's `Delegated Score Aggregators` area is built -- four levels of "
           "navigation, the components, and `AgencyRow`/`DelegationView` written to BE a "
           "reader's return contract -- and it renders *\"No reader answers this yet\"*. That "
           "string is `NOT_YET_READABLE` in `src/lib/aqp/source.ts`, and it is honest: there is "
           "no reader to call. "
           "\n\n"
           "THE GAP IS NARROWER THAN IT LOOKS, and measuring it is what kept this round to one "
           "module. Every FIELD the screens need is already readable: `UR_DSA-TMP|UnitScore` / "
           "`Active` / `ModelId`, `UR_DSA-AGN|Operator` / `FeePerMille` / `Nodes` / `Uptime`, "
           "`URC_CaptureUnits`, `URC_MemberEffectiveCapture`, and on the oracle side "
           "`UR_FVT-SEL|OracleTs`, `UR_OracleValidity`, `UR_ExternalOracle`, `UR_FVT|OracleOn` "
           "-- all live. `openGate` is not stored at all; it is `unit-score / 2` and the UI "
           "computes it. (`types.ts` carries a stale comment claiming there is no oracle-age "
           "reader. There is: `UR_FVT-SEL|OracleTs`, plus block-time.) "
           "\n\n"
           "WHAT IS MISSING IS ENUMERATION, AND ONLY THAT. All three DSA tables are KEYED -- "
           "Template and OracleAuth by <FVT-ID>, Agency by <FVT-ID>|<Score-Entity-ID> -- and "
           "`AQP-DSA` declares ZERO `URH_`. Nothing outside the module can discover a vault or "
           "an agency, so every working per-field reader is unreachable for want of an id. "
           "\n\n"
           "THEY BELONG IN THE MODULE, NOT IN THE READ MODULE. `O-UI-THIRTEEN` states the rule: "
           "a CROSS-MODULE `keys` must be quarantined in a `URH_` nothing calls -- it needs "
           "`--allowReadsInLocal`, it cannot sit inside a `try` (read-only mode forbids `keys`), "
           "and `_conformance.py` tolerates one only while it has zero Pact callers. A module's "
           "own scan has none of those costs and is freely composable by modref, exactly as "
           "`URH_ANK|AllAnchorIds` and `URH_SCR|AllScoreIds` already are. Both house shapes are "
           "reused rather than invented: bare `(keys …)` for the flat table, "
           "`(select T [cols] (where …))` over the duplicated Select Keys for the composite one "
           "-- `URH_AQP|DptfStakesByBeneficiary` is the same problem solved the same way. "
           "\n\n"
           "THE OPERATOR CUT IS A THIRD READER AND NOT A FILTER OF THE SECOND. `Mine to run` is "
           "cross-vault, so deriving it would mean enumerating every vault and every agency to "
           "keep the few that match. `operator-konto` is a stored column; one `where` answers "
           "it. Adding it now costs nothing extra -- the interface has to bump either way. "
           "\n\n"
           "CASCADE: `DsaV4 -> DsaV5`, FIRST-ORDER ONLY. Two files name it, `08_DSA.pact` and "
           "`04_TS02-C3.pact`, and all eleven references in TS02-C3 sit INSIDE the module (it "
           "opens at line 497) -- `TalosStageTwo_ClientThreeV10`'s own body never names DsaV4, "
           "so no interface drifted and nothing bumps transitively. Verified by "
           "`_ifacecascade.py`, whose seed is derived rather than hardcoded: 0 live interfaces "
           "drifted. "
           "\n\n"
           "PINNED BY `Kursan/dsa-grand-tour.repl` <<GT-03b>>, 9 assertions against the agency "
           "GT-03 really admits -- and two of them are the ones that matter. A `select` whose "
           "`where` is wrong returns EVERY row and every positive assertion still passes, so "
           "the block also drives a vault that was never defined and EMMA, who is a delegator "
           "and never an operator. Negative-tested: replacing one `where` with "
           "`(constantly true)` fails 6 assertions, including `received: 2` on a table that "
           "holds a second vault's agency.",
    "interfaces": ["DsaV5"],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "break_before": [],
    "excluded": dict(ROUNDS["2026-11-v34-poolsforasset"]["excluded"]),
}

ROUNDS["2026-11-v36-delegation-reads"] = {
    "why": "THE READ MODULE THAT MAKES THE DELEGATED SCREENS ANSWER. "
           "\n\n"
           "PureV35 gave `AQP-DSA` the three enumerators its keyed tables never had. This is "
           "the consumer: `O-UI-FIFTEEN`, the AppReads slice behind OuronetUI's "
           "`Delegated Score Aggregators` area, which until now rendered "
           "*\"No reader answers this yet\"* -- `NOT_YET_READABLE` in `src/lib/aqp/source.ts`. "
           "\n\n"
           "NO SOVEREIGN CHANGE, AND THAT WAS A DECISION WITH A PRICE TAG. `AgencyRow` wants a "
           "delegator's stake per agency, and `DSA|Agency` stores no pool-id while a triplet has "
           "no `ScoreAqpoolLink` -- the link is per RUNG. Storing one was costed first: "
           "`DSA|Agency`'s schema lives in `AcquisitionSchemasV5`, which "
           "`AcquisitionVacateV7`, `AcquisitionRewardPerShareV9` and `AcquisitionScoresV9` all "
           "name AT INTERFACE LEVEL, so adding one field is 4 interface bumps over 2 waves and "
           "14 modules redeploying. Measured, not estimated. "
           "\n\n"
           "O-UI-FOURTEEN already answers the same shape of question for 'my scores' and "
           "documents the method in its own header: `SCR|T|UserScore` is keyed by a TRIPLE with "
           "no enumerator, so it walks account -> stakes-by-beneficiary -> distinct pools -> "
           "that pool's score slots. A delegation IS a stake into the pool whose score entity is "
           "the agency triplet, so the same walk answers it with no contract change at all. "
           "\n\n"
           "ONE MIRROR, PINNED EQUAL TO ITS ORIGINAL. `RPS::URC_MemberEffectiveCapture` is "
           "MODULE-ONLY -- not on `AcquisitionRewardPerShareV9` -- so no modref reaches it, and "
           "bumping that interface for one reader is the 14-module cascade again. "
           "`URC_15|EffectiveCapture` recomputes it from four DECLARED readers "
           "(`UR_FVT-SEL|CaptureWeight` / `OracleTs`, `UR_ExternalOracle`, `UR_OracleValidity`). "
           "RULES rule 10 says what a hand-copied rule owes, so `<<GT-RD>>` asserts the mirror "
           "EQUALS the authority on BOTH branches -- global oracle ON and OFF -- rather than "
           "asserting it returns something plausible. "
           "\n\n"
           "THE OFF BRANCH IS THE LIVE ONE. Mainnet reads `UR_ExternalOracle -> false` while the "
           "Custodians vault has `oracle-on` TRUE: the V33 path, where an agency earns from its "
           "stake. The UI fixture only ever showed the ON branch (`devDelegation` sets "
           "`oracleEnabledGlobally: true`), so the live screen exercises the one the mockup "
           "never did -- which is why the mirror is driven through both. "
           "\n\n"
           "NO TABLES (RULES rule 1), so nothing to create and nothing to migrate; the module is "
           "freely redeployable. NO CROSS-MODULE `keys` (rule 3) -- every scan is somebody "
           "else's, reached by `::`, which is exactly what PureV35 bought. The composer is NOT "
           "`try`-wrapped (rule 5): it reaches three scans, and a `try` body runs in read-only "
           "mode where `keys` and `select` are disallowed. "
           "\n\n"
           "IN NO DEPLOY CHAIN. AppReads load from `modules/APPREADS-OuronetUI.repl`, which the "
           "planner never globs, so it arrives through `extra` with `after = None` -- the same "
           "mechanism PureV34 used for O-UI-FOURTEEN.",
    "interfaces": ["OUiFifteenV1"],
    "also": [],
    "new": [],
    "extra": [("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "break_before": [],
    "excluded": dict(ROUNDS["2026-11-v35-dsa-enumerators"]["excluded"]),
}

ROUNDS["2026-11-v37-live-capture"] = {
    "why": "THE SCREEN SAID 0 UNITS FOR AN AGENCY WITH 18, AND THE READ MODULE WAS ASKING THE "
           "WRONG FUNCTION. "
           "\n\n"
           "`O-UI-FIFTEEN` took capacity from `RPS::UR_FVT-SEL|CaptureUnits` -- the column the "
           "ORACLE writes -- because the live derivation `AQP-DSA::URC_CaptureUnits` is "
           "module-only and no modref reaches it. On mainnet no oracle has ever run against the "
           "Custodians agency, so that column reads 0 while the agency holds 369,920 "
           "quintessence against a 20,000 unit score: `URC_CaptureUnits` answers 18. The stored "
           "field was not wrong, it was the wrong field. "
           "\n\n"
           "AND NO COLUMN CAN STAND IN FOR IT, which is the part worth keeping. "
           "`URC_CaptureUnits` is ORACLE-AWARE: capped at the oracle's node count while external "
           "checking is ON, and floor(Q / unit-score) while it is OFF. That fallback is how an "
           "agency earns from its stake when no oracle runs -- PureV33's rule -- and it is "
           "mainnet's current state (`UR_ExternalOracle -> false`). Reading a column can never "
           "reproduce a branch. "
           "\n\n"
           "SO TWO EXISTING FUNCTIONS ARE DECLARED, not written: `URC_CaptureUnits` and "
           "`URC_AgencyQuintessence` join `DsaV5 -> V6`. The second is what lets a delegator's "
           "SHARE of an agency be computed at all; the UI currently suppresses that figure "
           "rather than render a blank percentage. "
           "\n\n"
           "`O-UI-FIFTEEN` ALSO GAINS `URC_15|AgencyPool`, and this one is a correctness fix "
           "rather than a new feature. The pool behind an agency was being inferred from the "
           "CALLER'S OWN STAKES, so it appeared only for someone already delegated -- exactly "
           "the user who does not need it. A triplet has no `ScoreAqpoolLink` (it is keyed by "
           "SCORE id and a triplet groups three), but its RUNGS do and share one pool, so the "
           "bronze rung answers for the agency. Verified against chain: "
           "`AncientHoldingsBronze-zYrSXr1F0TUa -> CustodiansPool-ps_bB-76OYCJ`. "
           "\n\n"
           "CASCADE: first-order, as V35's was. Only `08_DSA.pact`, `04_TS02-C3.pact` and "
           "`15_O-UI-FIFTEEN.pact` name DsaV5, and TS02-C3's references all sit inside the "
           "module -- `TalosStageTwo_ClientThreeV10` never names it, so nothing bumps "
           "transitively. `OUiFifteenV1` does NOT bump: `URC_15|AgencyPool` is added to the "
           "interface it shipped with ... which it cannot be. See `extra` -- the module is "
           "redeployed and the helper is declared on OUiFifteenV2. "
           "\n\n"
           "PINNED BY `<<GT-RD>>`, now 21 assertions. The capture one previously compared the "
           "read module against the STORED column and passed while the screen showed zero -- "
           "both sides were 0 because no oracle had written. It now compares against "
           "`URC_CaptureUnits`, and a second assertion drives the ORACLE-OFF branch explicitly, "
           "because in this fixture the oracle HAS run and the two agree. A first draft asserted "
           "the two must differ and failed honestly: true of mainnet, false of the fixture -- a "
           "fixture-specific fact dressed as an invariant.",
    "interfaces": ["DsaV6", "OUiFifteenV2"],
    "also": [],
    "new": [],
    "extra": [("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "break_before": [],
    "excluded": dict(ROUNDS["2026-11-v36-delegation-reads"]["excluded"]),
}

ROUNDS["2026-11-v38-self-service-agencies"] = {
    "why": "AN OPERATOR COULD NOT OPEN AN AGENCY BY THEMSELVES, AND THE BLOCKER WAS AUTHORITY "
           "RATHER THAN PLUMBING. "
           "\n\n"
           "An agency needs its OWN acquisition pool -- a shared one deadlocks, because each "
           "agency's open requires the other's scores already linked while admission requires "
           "them BAR (`dsa-two-agencies.repl` <<2A-3>>). But `AQP|C>ISSUE-POOL` is gated on "
           "CAP_AqpAssetOwner and `AQP|C>ADD-SCORE` on CAP_PoolOwner, which resolves FROM THE "
           "ASSET. Measured against mainnet: the governor of every class-3 DHOC pool IS the "
           "DHOC owner. So two of the four steps of opening an agency could only ever be "
           "performed by the vault owner, and 'self-service agency' was not a thing the chain "
           "could express. "
           "\n\n"
           "THE OPERATOR NOW PAYS WITH A LOCK INSTEAD OF OWNERSHIP. `XE_IssueDelegationPool` is "
           "the single exception to asset ownership. It is `XE_` behind P|UEV_IMC, so no client "
           "reaches it, and its only caller is the Talos open flow -- which ENDS on the terminal "
           "`UEV_OpenGate`. A short stake therefore reverts the pool along with everything else, "
           "and an agency pool cannot exist without an agency that paid for it. That is "
           "structural, not a check someone must remember. "
           "\n\n"
           "ONE BRANCH IN `URC_AqpOwnerKonto` CARRIES THE WHOLE AUTHORITY CHANGE: an agency "
           "pool's governor is the stored operator, an ordinary pool's is still derived from the "
           "asset. Every pool-owner gate in the family already reads that one function, so the "
           "operator can employ scores in their own pool without a single capability being "
           "rewritten -- the question those capabilities ask is unchanged, only the answer moved. "
           "\n\n"
           "CLOSE AND REOPEN EXIST BECAUSE AN FVT LINK IS FOREVER. `fvt-link` is written once "
           "and never re-pointed, so a closed agency's scores can NEVER be re-admitted. Closing "
           "disables the member and zeroes the floor; reopening re-enables and re-stamps it, "
           "REUSING the pool and the triplet. That is not an economy. A cycling attacker would "
           "otherwise add three permanent fvt-links per cycle to a vault whose score-entity "
           "count is exactly what the open flow's stake leg scans -- making every future open "
           "dearer for everybody, forever. `DSA|T|OperatorAgency` caps it at one agency per "
           "(vault, operator), ever. It does not make spam impossible -- N accounts buy N "
           "agencies -- it removes the zero-cost path. "
           "\n\n"
           "VACATE STAYS LEGAL AND SKIPS THE OPERATOR'S OWN LEGS. Vacate drives "
           "`XE_ApplyCollectableStakeDelta` directly and so never meets the unstake path's floor "
           "check; filtering at the leg source (`URHC_VacateNonceOwnerRowsRaw`) is what stops "
           "the lock being bypassable in one call by the very person it binds. Delegators are "
           "still fully vacated -- the agency simply survives with none. "
           "\n\n"
           "TABLE REPAIRS REQUIRED. `AQP|T|Pool` gains delegation-fvt / delegation-operator / "
           "delegation-floor and `DSA|T|Agency` gains closed / display-name. Existing rows have "
           "no such field, and `with-default-read` defaults an absent ROW rather than an absent "
           "FIELD -- so every reader added this round uses `with-default-read` and is correct "
           "BEFORE the backfill runs. The backfill still wants doing. "
           "\n\n"
           "Proven end to end by `dsa-two-agencies.repl` <<2A-10>>..<<2A-27>>: one call creates "
           "the pool, mints the triplet, employs all three rungs, admits and stakes; the pool is "
           "owned by the OPERATOR while the asset owner is someone else; the floor refuses a "
           "withdrawal below it and allows one down to exactly it; a second open by the same "
           "operator is refused; close releases the collateral; and reopen mints NOTHING.",
    "interfaces": ["AcquisitionSchemasV6", "AcquisitionScoresV10", "AcquisitionPoolsV5",
                   "AcquisitionRewardPerShareV10", "AcquisitionVacateV8", "DsaV7",
                   "TalosStageTwo_ClientThreeV11"],
    "also": [],
    "new": [],
    # The three AppReads are in NO deploy chain (a read module owns no tables), so the planner
    # cannot reach them -- they ride as explicit extras. All three are modref renames only.
    # ANCHORED AFTER TALOS, for the reason the full round records: 09_AQP-INFO calls into
    # TS02-C3 and must load behind it. It is otherwise unreachable by the planner.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v37-live-capture"]["excluded"]),
}

ROUNDS["2026-11-v39-single-score-and-flat-lanes"] = {
    "why": "TWO RULES THE DSA DESIGN ALWAYS HAD AND THE CONTRACT NEVER ENFORCED, plus the one "
           "shape it refused to admit. "
           "\n\n"
           "1] EVERY AGENCY ON A VAULT IS AN INSTANCE OF THE SAME TEMPLATE. Owner ruling "
           "2026-11-24: *\"all agencies must have the same asset same template employed\"*, and "
           "the reason, in his words: *\"If we mix different scores, then the DSA logic and "
           "vision is busted.\"* A delegation vault's agencies are competing offers of ONE thing, "
           "which is what makes a delegator's choice between operators a choice about the "
           "OPERATOR. `FVT|XE>ADMIT-DELEGATION` enforced only that the anchor rung carried SOME "
           "aqpool link -- any pool, any asset, any model; its own comment says *\"All class/LP "
           "rules are bypassed here.\"* `CC_IssueAgency` was nevertheless consistent because it "
           "DERIVES everything from the template, so nothing is passed in and nothing can "
           "mismatch -- but that is one entrypoint's arithmetic, not the vault's rule, and "
           "`CC_OpenAgency` takes the pool, the entity and the collectable as ARGUMENTS and "
           "cross-checked none of them. `UEV_AgencyMatchesTemplate` (DSA) now gates BOTH doors "
           "from `DSA|C>OPEN-AGENCY`. It matches on DERIVED properties rather than identity, "
           "because identity is not recorded: neither SCR|Triplet nor SCR|Score carries a "
           "back-pointer to the model it came from. "
           "\n\n"
           "   IT HAD TO LIVE IN DSA, NOT RPS. `FVT|XE>ADMIT-DELEGATION` is in 04_RPS, four "
           "modules ahead of `DSA|T|Template`, so the check cannot read the template where the "
           "admission happens -- the same deploy-order wall `UEV_IssueMultipletFamilyContext` "
           "already records for its own unclosable guard. "
           "\n\n"
           "2] ONE LADDER PER VAULT, PINNED BY THE MANAGER. Owner ruling, same day: *\"not "
           "derived from the first opened agency, but rather it is something the vault manager "
           "defines.\"* `FVT|RewardAggregate` gains `dsa-family-id` and the lane admission "
           "refuses a MULTIPLET_BASE lane on any other family. The pin lives on RPS's own row "
           "rather than beside the template for the same layering reason as above. "
           "\n\n"
           "   IT HAS THREE STATES, AND THE MIDDLE ONE IS WHY A SENTINEL EXISTS. BAR means NOT A "
           "DELEGATION VAULT -- every ordinary aggregator and every FVT row written before this "
           "round -- so a vault its manager declared LADDERLESS cannot be BAR too: it would be "
           "unpinned, free to take a ladder lane on any family and then a SECOND on a different "
           "one, which is exactly the mixing the pin exists to stop, reachable only through the "
           "vaults that opted out. `CT_DSA_FLAT` is that third state. "
           "\n\n"
           "   AND THE PIN BINDS LADDER LANES ONLY. Owner requirement: *\"we need to make sure a "
           "single reward lane can also be added, for example i want to inject vesta to the "
           "custodians, it would be split across the whole total of the score, regardless of its "
           "quality.\"* The first spelling of the guard refused precisely that and would have "
           "shipped -- a PLAIN lane carries `multiplet-family-id` BAR BY ENFORCEMENT, so on a "
           "pinned vault both disjuncts were false and a VESTA lane aborted with a message about "
           "families, on an operation that names none. A lane with no ladder cannot disagree with "
           "the pinned one. The payout side already did the right thing and needed no change: the "
           "ladder route is ONE condition (`URC_IzLadderLeg`, MULTIPLET_BASE *and* TRIPLET), so a "
           "PLAIN lane pays one token, whole amount, weighted by the Σ of all rungs' deb. "
           "\n\n"
           "3] SINGLE-SCORE AGENCIES. Owner ruling: *\"triplet was a case of our current vault "
           "design ... But triplet is not the only allowed\"* and *\"single score should be "
           "allowed now\"*. FIVE sites hardcoded triplet, and the fifth is why the end-to-end test "
           "exists rather than a grep: `URC_AgencyQuintessence` is read by the TERMINAL OPEN "
           "GATE, so a single-score agency got all the way through -- pool issued, score minted, "
           "member admitted, delegation on, collateral STAKED -- and then died on a bare read of "
           "SCR|T|Triplet for a row never written. The shape now lives in AQP-SCORE, which owns "
           "both tables: five `URC_ScoreEntity*` readers plus `XE_CreateFvtLinksForEntity`, and "
           "the four consumers ASK instead of assuming. The worst of the five was "
           "`XI_AddScoreEntity fvt-id CT_SCORE_ENTITY_TRIPLET` -- a single score INSERTED AS A "
           "TRIPLET, after which every collect dispatching on entity type would read three rungs "
           "that do not exist. "
           "\n\n"
           "   DOUBLETS AND QUADRUPLETS ARE NOT IN THIS ROUND AND ARE NOT AN OMISSION HERE: "
           "`CT_SCORE_MODEL_SINGLE` (1) and `CT_SCORE_MODEL_TRIPLET` (3) are the only entity "
           "types that exist, `SCR|Triplet` has exactly three NAMED slots and "
           "`SCR|ScoreEntityModel` three sub-model fields. Arbitrary N is a schema and table "
           "redesign across SCORE, RPS and FVT. The new readers return LISTS so the consumers do "
           "not change again if that day comes. "
           "\n\n"
           "4] BORN, NOT CONVERTED. `C_DefineDelegationVault` is refused on a vault that already "
           "has members (`member-link-count > 0`, a counter that already existed for "
           "`C_SetMosaic`, so no heavy read), and now validates the model and the family AT "
           "DEFINE rather than at the first operator's open -- which was far too late: the vault "
           "looked defined, listed as delegated, and failed for someone who did nothing wrong. "
           "The family is OPTIONAL, decided by MEASUREMENT: demanding one refused a shape THREE "
           "OF THE FIVE DSA HARNESSES ALREADY USE. "
           "\n\n"
           "PROVEN BY: `dsa-two-agencies.repl` <<2A-32>>..<<2A-37>> opens a SINGLE-score, FLAT "
           "delegation vault end to end with an operator who owns neither the vault nor the "
           "asset, and asserts the FVT member carries score-entity-type 1 (the assertion the old "
           "code could not have passed), one score employed not three, its fvt-link written, and "
           "the predicted member id equal to what the factory actually minted. "
           "`dsa-grand-tour.repl` <<GT-12>> admits a PLAIN lane on a LADDER-PINNED vault while "
           "the SAME TOKEN as MULTIPLET_BASE is refused two assertions above -- only the kind "
           "changed. <<GT-12b>> builds a ladderless vault with no lanes and no members, so "
           "neither the row-exists check nor the member count can answer before the pin does, and "
           "pins all three states. "
           "\n\n"
           "ONE TOOL FIX RODE WITH IT, and without it this round would have been built wrong. "
           "`_liveinterfaces.py`'s signature matcher captured only the FIRST LINE of a member "
           "declaration, so a schema field added/removed/retyped and a parameter added to any "
           "multi-line declaration were both INVISIBLE -- and `AcquisitionSchemasV6` is a "
           "schema-only interface, so no change to it was visible at all. It reported this "
           "round's schema change as *comment-only drift* (read as: pin it, strip it from the "
           "round) and did not mention TalosStageTwo_ClientThreeV11's arity change at all. "
           "Replaced with a paren-balanced scanner that strips @doc and comments, so the "
           "comment-only classification survives; re-probed against the chain, since the stored "
           "digests were computed under the old definition.",
    "interfaces": ["AcquisitionSchemasV7", "AcquisitionScoresV11",
                   "AcquisitionRewardPerShareV11", "AcquisitionVacateV9", "DsaV8",
                   "TalosStageTwo_ClientThreeV12"],
    "also": [],
    "new": [],
    # Same three AppReads and the same AQP-INFO anchoring as V38: a read module owns no tables, so
    # the planner cannot reach it from any deploy chain, and 09_AQP-INFO calls into TS02-C3 and
    # must load behind it. All four are modref renames only.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v38-self-service-agencies"]["excluded"]),
}

ROUNDS["2026-11-v40-choose-your-stake"] = {
    "why": "YOU CHOOSE HOW MUCH OF AN SFT NONCE TO STAKE, instead of staking all of it. "
           "\n\n"
           "OWNER RULING, 2026-11-24: *\"its high time for the update to the pact code, that "
           "alows staking a specific amount of your existing SFTs (of a given nonce), just like "
           "the unstake, instead of staking them all.\"* "
           "\n\n"
           "THE ASYMMETRY WAS ONE LINE IN ONE WRAPPER, which is the whole reason this round is "
           "three modules rather than ten. `CC_CollectableStakeFlow` has taken `nonce-amounts` in "
           "BOTH directions since it was written; `FVT|C>COLLECTABLE-STAKE-FLOW` makes no "
           "whole-balance assumption; `AQP|C>STAKE-SEMI-FUNGIBLE-COLLECTABLE` is an @event that "
           "already carried the amounts; unstake has always been caller-supplied. The entire rule "
           "was `(nonce-amounts (UR_AccountNoncesSupplies executor collectable-id true nonces))`, "
           "run in the Talos wrapper on the caller's behalf. "
           "\n\n"
           "THREE SITES RAN IT, AND THE TWO NOBODY ASKED ABOUT MATTER MORE. Besides "
           "`AQP-POOL|CC_StakeSemiFungibleCollectable`, both agency-open legs derived it too -- "
           "`CC_OpenAgency` and `CC_ReopenAgency`, and therefore `CC_IssueAgency`, which calls the "
           "first. So an operator clearing a 10,000-quintessence gate staked EVERY fragment of "
           "whichever nonces reached it. The delegation floor is the GATE rather than the stake, "
           "so the excess was always withdrawable -- but only in a second transaction, after the "
           "whole holding had already moved. "
           "\n\n"
           "NOTHING NEW GUARDS THE AMOUNT, deliberately. The debit runs through "
           "`DPDC-T::C_Transfer` -> `XI_DebitSFT`, which refuses an amount the holder does not "
           "have, naming the account and the nonce. A balance check in the Talos wrapper would be "
           "a reader that can disagree with the ledger it is checking. Pinned by "
           "`dsa-two-agencies` <<2A-44>>, which asserts the LEDGER's exact sentence -- a refusal "
           "that started coming from somewhere else would still abort and would still pass a "
           "looser assertion. "
           "\n\n"
           "WHAT IS DELIBERATELY NOT IN THIS ROUND, both checked rather than assumed: "
           "\n"
           "  DPNF has no such choice to make. `03_DPDC-C.pact` records `son=FALSE with amount "
           "!= 1` as UNREACHABLE, so 1 is the only amount a non-fungible nonce can carry. "
           "\n"
           "  DPOF is not the same defect, and 'fixing' it would have broken an asset model. Its "
           "stake AND its unstake both poll `UR_NoncesSupplies` -- a reader that takes no account "
           "at all -- because `XI_TransferWholeNonces` is how DPOF moves: *\"Move whole <nonces> "
           "from <sender> to <receiver>\"*. A DPOF nonce is the indivisible unit of ownership, so "
           "there is no partial amount to name. DPSF's own transfer takes amounts, which is what "
           "makes it divisible and makes this round possible at all. "
           "\n\n"
           "PROVEN BY `dsa-two-agencies` <<2A-41>>..<<2A-44>>: a partial stake moves exactly what "
           "was asked for and the holder keeps the rest; a SECOND partial stake of the same nonce "
           "accumulates by the same amount again; over-balance is refused by the ledger. The "
           "second of those could not be written before this round -- staking the whole balance "
           "leaves nothing to stake twice, so the accumulate path had never been executed by "
           "anything, and 'it accumulates' was an assumption about code no test had ever run. "
           "\n\n"
           "EVERY EXISTING CALLER NOW SAYS `UR_AccountNoncesSupplies` OUT LOUD -- 67 sites across "
           "22 files, swept mechanically and verified by `_callarity.py`. The round changes WHO "
           "DECIDES the amount, not what any existing test does.",
    "interfaces": ["TalosStageTwo_ClientThreeV13"],
    "also": [],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v39-single-score-and-flat-lanes"]["excluded"]),
}

ROUNDS["2026-11-v41-capture-is-derived"] = {
    "why": "AN AGENCY WITH 19 UNITS' WORTH OF STAKE EARNED NOTHING, and the injection went "
           "silently to escrow. "
           "\n\n"
           "OWNER, 2026-11-25: *\"How the hell is Ancients Weight 0, when i have 19 nodes worth "
           "of quintesence?\"* The answer is that it was a bug, not a chore. "
           "\n\n"
           "WHAT WAS WRONG. Inject divides by a delegation member's capture WEIGHT, which was "
           "STORED on `FVT|ScoreEntityLink`. `XE_SetMemberCapture` has exactly ONE caller "
           "(`XI_ApplyCapture`), which has exactly TWO (`C_OracleWrite`, `C_RecomputeCapture`). "
           "Neither is a stake -- while `URC_CaptureUnits`'s own @doc claimed capture was "
           "*\"refreshed on a stake, an unstake or an oracle write\"*. A documented behaviour "
           "with no implementation. "
           "\n\n"
           "MEASURED ON MAINNET: `AncientHoldings` held 384,562 quintessence = 19 LIVE units, "
           "stored capture-weight 0, and a 10 OURO injection divided by zero weight and landed "
           "ENTIRELY in the lane's escrow. available 0, current-rps 0, zombie 10, claimable 0. "
           "Nothing failed and nobody earned -- the worst shape a failure can take. "
           "\n\n"
           "WHY IT HID FOR SO LONG. Only one configuration exposes it: a vault with the oracle "
           "OFF and no reporter at all. Every DSA test opens an agency and then WRITES AN ORACLE, "
           "so the stored column was never 0 at the moment capture was read. PureV37 fixed the "
           "OFF branch of `URC_CaptureUnits` -- the reader DSA exposes for clients -- and left "
           "`URC_MemberEffectiveCapture`, the numerator inject actually divides by, reading the "
           "mirror. Two readers of one quantity, and the round fixed the one that is displayed "
           "rather than the one that pays. "
           "\n\n"
           "THE FIX IS NOT MORE WRITERS. Wiring the stake path would make the @doc true and "
           "leave the SHAPE intact: a mirror of a MOVING quantity, correct until the next path "
           "nobody wires. With the oracle OFF the numerator is now DERIVED on every read -- "
           "`floor(Q / unit-score)` -- so a stake earns from the moment it lands and there is "
           "nothing to refresh, forget or repair. Owner ruling: *\"if the oracle is off the "
           "number of units is given by the score\"* and *\"everything should work without\"* "
           "a recompute. "
           "\n\n"
           "MIRROR THE CONSTANT, DERIVE THE VARIABLE. RPS already reads AQP-SCORE in 68 places, "
           "so it can sum Q itself; the one thing it could not reach is `unit-score`, four "
           "modules forward in `DSA|Template`. That is mirrored into `FVT|RewardAggregate` as "
           "`dsa-unit-score` -- and it is safe to mirror for the exact reason the old one was "
           "not: it is `[.]` FIXED AT DEFINE and cannot drift. One schema field, written once, "
           "by the same `XE_` that already writes the lane pin. "
           "\n\n"
           "THE ORACLE PATH IS UNTOUCHED, and deliberately so: with the oracle ON the numerator "
           "is capped by the attested `nodes` and scaled by the attested `uptime`, both of which "
           "live in `DSA|Agency` and reach RPS only through an oracle write. That path refreshes "
           "itself by definition, and the existing expiry already zeroes a member whose reporter "
           "has gone quiet. `C_RecomputeCapture` survives as a repair for that path and stops "
           "being load-bearing for the ordinary one. "
           "\n\n"
           "PROVEN BY `dsa-two-agencies` <<2A-45>>..<<2A-49>>, and the decisive one is <<2A-47>>: "
           "with the oracle off and NO recompute anywhere in the transaction, a stake takes the "
           "inject numerator from 0.0 to 2.0. Before this round it stayed 0 and the next "
           "injection escrowed. <<2A-46>> pins the one case where a live zero is CORRECT -- an "
           "agency below one whole unit -- so the two zeroes can be told apart. <<2A-48>> and "
           "<<2A-49>> toggle the oracle both ways and show the stored-and-expiring behaviour "
           "returning unchanged.",
    "interfaces": ["AcquisitionSchemasV8", "AcquisitionRewardPerShareV12",
                   "AcquisitionScoresV12", "AcquisitionVacateV10"],
    "also": [],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v40-choose-your-stake"]["excluded"]),
}

ROUNDS["2026-11-v42-the-other-three-readers"] = {
    "why": "PureV41 FIXED ONE OF FOUR READERS, and the injection went on escrowing. "
           "\n\n"
           "V41 made the inject NUMERATOR (`URC_MemberEffectiveCapture`) derive capture from the "
           "score when the oracle is off, and shipped. Measured on mainnet the next day: "
           "numerator 19, DENOMINATOR 0, 22 OURO in escrow. `XI_DistributeInjectAmount` branches "
           "on `denominator > 0`, and `URC_FarmInjectDenominatorFresh` -- which has FRESH in its "
           "name -- was still reading the stored mirror for a delegation member. "
           "\n\n"
           "THE DIAGNOSIS V41 WROTE DOWN WAS *\"two readers of one quantity; V37 fixed the one "
           "that is DISPLAYED, not the one that PAYS.\"* It then fixed one of the remaining "
           "three. There were FOUR: "
           "\n"
           "  `URC_MemberEffectiveCapture`      the numerator        -- fixed by V41 "
           "\n"
           "  `URC_FarmInjectDenominatorFresh`  flush or escrow      -- stale, silent, fatal "
           "\n"
           "  `ideal-i` in the split            the royalty shortfall-- stale, and WORSE "
           "\n"
           "  `URC_15|EffectiveCapture`         what the screen says -- a HAND COPY of the rule "
           "\n\n"
           "THE IDEAL IS THE DANGEROUS ONE. `royalty-i = amount * (ideal-i - w-i) / S`. A stale "
           "ideal of 0 against a live weight of 19 makes that NEGATIVE -- no abort, no escrow, "
           "just a wrong number in the royalty pot. The escrow bug at least stopped the money. "
           "\n\n"
           "ONE FUNCTION PER QUESTION. `URC_MemberEffectiveCaptureUnits` answers \"ideal\" the "
           "way `URC_MemberEffectiveCapture` answers \"weight\": derived with the oracle off, "
           "the stored attestation with it on. The denominator and the split both ask it. "
           "`O-UI-FIFTEEN` stops re-implementing and asks too -- a read module that reimplements "
           "a rule is a claim that can go quietly wrong about the module it describes, and it "
           "did: the agency row read `capture 0.0 / 19 units` while the chain already agreed the "
           "member was worth 19. "
           "\n\n"
           "PROVEN BY `dsa-two-agencies` <<2A-47b>>, AND IT TOOK THREE ATTEMPTS TO MAKE IT MEAN "
           "ANYTHING -- which is the real lesson of this round. The first version asserted the "
           "denominator was non-zero and stayed GREEN under the V41 mutation, because an earlier "
           "block in the same file runs the permissionless recompute, so the mirror was never 0 "
           "there. That is the ORIGINAL blind spot -- *\"every test opens an agency and then "
           "writes an oracle\"* -- reappearing one level over. The second version zeroed the "
           "mirror for ONE member and stayed green too, because the denominator SUMS members and "
           "this vault has two; mainnet has one, so there the single stale mirror WAS the whole "
           "denominator. The third zeroes every member and asserts the denominator EQUALS the "
           "derived sum rather than merely being positive. Mutation-tested: reverting to the V41 "
           "state now fails with denominator 0.0 against an expected 4.0. "
           "\n\n"
           "NO SCHEMA CHANGE, NO TABLE REPAIR, NO BACKFILL -- V41's mirror is already in place "
           "and correct. This round only stops three readers consulting the wrong column.",
    "interfaces": ["AcquisitionRewardPerShareV13"],
    "also": [],
    "new": [],
    # ONLY THE TWO APPREADS THAT NAME THE BUMPED INTERFACE. V41's extras list carried AQP-INFO
    # anchored behind TS02-C3, and neither is in this round -- the planner refused outright
    # ("anchor 04_TS02-C3.pact is not in this round"), which is the check doing its job on a
    # list copied from the round before.
    "extra": [("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v41-capture-is-derived"]["excluded"]),
}

ROUNDS["2026-11-v48-dsp-mint-only-stage-two"] = {
    "why": "THE OURO STAGE TWO EMISSION IS MOVING ONTO A CHAINED CRONOTON "
           "(`OuroMinterStageTwo`, built the same shape as the hub's `StoicismRewardFlow`), and "
           "the one-shot / inject-wrapper orchestration DSP carried for it predates that engine "
           "and is now dead weight sitting in front of it. "
           "\n\n"
           "RETIRED: `AA_OuroMinterStageTwo` (the admin-gated one-shot that minted AND "
           "distributed all six buckets itself) and its two inject-leg wrappers "
           "(`AA_OuroMinterStageTwo_InjectLeg` / `_InjectLegFinalize`), plus the three "
           "capabilities behind them (`DSP|STAGE-TWO-MINTER`, `DSP|STAGE-TWO-INJECT`, "
           "`DSP|STAGE-TWO-INJECT-FINALIZE`). Confirmed nothing else calls them -- only "
           "`Deploy/` history and REPL tests did. "
           "\n\n"
           "OWNER RULING, same session: the DSP side must do ONLY the mint and the split math; "
           "EVERY distribution leg (the treasury transfer, the Auryndex fuel, the subsidiary "
           "coil, and all five FVT injects) is the cronoton's job, called directly against "
           "TS01-C1.DPTF / TS01-C2.ATS / TS02-C3.AQP-FVT under the gas station's "
           "gasless-ownership header -- not wrapped by DSP, which would otherwise force the "
           "cronoton to carry `GOV|DSP_ADMIN` as a signer on every leg instead of only the mint. "
           "So `A_OuroMinterStageTwo_Flat` (the surviving half of the old split design, which "
           "still settled B/E/F internally) is RENAMED to `A_OuroMinterStageTwo_Mint` and cut "
           "down to: read Max/Current OURO supply, compute the daily amount, mint it onto the "
           "dedicated Stage Two bucket, compute the soft split, and RETURN all seven shares. "
           "Nothing else moves. The whole daily emission sits on the dispenser, undistributed, "
           "the instant it returns. "
           "\n\n"
           "THE SPLIT ITSELF GAINED A BUCKET. The old 10% \"shareholders\" share (paid wholly to "
           "CompanySharesTreasury) is now two 5% shares (Snakes + CompanySharesTreasury) -- "
           "`UC_StageTwoEmissionSplit` (`08_U_DALOS.pact`) returns SEVEN shares for six buckets "
           "now, snakes = floor(half the 10% unit) and companyshares = the unit minus snakes, so "
           "the pair sums to EXACTLY one 10% unit regardless of how the half-unit floors -- the "
           "overall zero-dust invariant (A..F sums to the minted amount exactly) is untouched. "
           "`U|DALOS`'s OWN interface (`UtilityDalosV2`) is unchanged -- same `[decimal]` return "
           "type either way -- so this is a body-only logic change `_livemodules.py --diff` "
           "cannot see by shape; it ships here because the function BEHAVES differently, not "
           "because its signature does. "
           "\n\n"
           "CASCADE: `DispenserV3 -> V4` (DSP is the sole implementer; nothing else in the live "
           "tree names `module{DispenserV3}` or `object{DispenserV3...}`, so there is no further "
           "interface cascade). `_dotpin.py --upgrade DSP` and `--upgrade \"U|DALOS\"` both "
           "report no dot-caller, so no second-order dot-pin redeploy is forced either. "
           "\n\n"
           "THE ROUND GREW AFTER THAT WAS WRITTEN, and everything above still holds -- what "
           "follows was added on 2026-11-28, before the round was ever sent. "
           "\n\n"
           "1] THE EMISSION CURVE BECOMES BLOCK-DRIVEN. The ceiling was a fixed 10,000,000, so "
           "emission decayed toward nothing. From block 800,000 it RISES by 0.1 OURO per block "
           "-- continuous at the boundary, since the rising branch adds zero on the genesis "
           "block itself. That does not hold emission flat; it sets an asymptote, and a distant "
           "one: ceiling growth is 288/day, emission settles where the daily mint equals it "
           "(a 2,880,000 gap, 288/day) and reaches it with a NINETEEN-YEAR half-life -- 743.8 "
           "today, ~727 at one year, ~604 at ten, ~300 at a hundred. Anyone reading \"floor of "
           "288\" should read \"asymptote approached over a century\". It matters because OURO "
           "supply also moves via IGNIS burns and mints; the rising ceiling is what stops those "
           "dragging emission down with them. "
           "\n\n"
           "2] THE MINT BECOMES IDEMPOTENT AND BLOCK-SCHEDULED. Days are 2,880-block brackets "
           "from 800,000. A day already recorded is a SILENT no-op (not a refusal -- a refusal "
           "would paint the cronoton red three times in four for working correctly); a missed "
           "day is caught up at the current block and flagged `on-time: false`; and catch-up "
           "stops dead at the current day, so a stalled cronoton can be recovered but never run "
           "ahead. Drift between wall-clock firing and block brackets is therefore TOLERATED "
           "rather than corrected: it can only ever delay a day, never lose one. The schedule "
           "lives on chain; the cronoton fires every 6 hours and is deliberately dumb. "
           "\n\n"
           "3] A NEW LEDGER, AND IT NEARLY SHIPPED UNCREATED. `OuroEmission` (one append-only "
           "row per day) plus `OuroEmission|Cursor` (one row, the highest day minted -- a point "
           "read, so the no-op path cannot become a table scan that grows forever). Upgrade "
           "mode commented out ALL FOUR of DSP's create-tables, which is correct for P|T/P|MT "
           "and fatal for the two new ones; `_livetables.py --check` caught it. The planner has "
           "no per-TABLE lever, only a per-FILE one that would re-emit all four and abort, so "
           "the two ship as `Deploy/2_Init/02_MANUAL_create-ouro-emission-tables.pact` and are "
           "queued in that tool's SHIPPING registry. ORDER IS LOAD-BEARING: module, then that "
           "file, then the first mint. "
           "\n\n"
           "4] `DSP|OURO-EMISSION`, an evented capability carrying day / block / ceiling / "
           "supply-before / amount / on-time. StoaExplorer already ingests transaction events, "
           "so this needs no polling and no extra reads, and because `supply-before` and the "
           "ceiling travel WITH the amount, every row can be re-derived by the indexer rather "
           "than trusted. The table stays authoritative; the event is the read path. "
           "\n\n"
           "5] THE DISTRIBUTION ENGINE. The mint mints, COILS the two AURYN-destined shares "
           "(Snakes 5%, Subsidiary 20%) so their amounts are fixed at one defined moment, and "
           "writes the day's SEVEN legs as a list of `EmissionLeg|Schema` -- kind, token, "
           "final amount, target, executed. `AA_OuroMinterStageTwoLeg (day, leg)` then settles "
           "ONE leg and ticks it IN THE SAME TRANSACTION, dispatching on the leg's own kind "
           "(inject / transfer / fuel). The cronoton names only a POSITION, so no amount, "
           "token or vault id lives in the JSON. The FUEL IS THE LAST LEG, deliberately: the "
           "coils run at the pre-fuel index and the two AURYN vaults ride the fuel like any "
           "other holder. `AA_OuroMinterStageTwoFullFlow` is the same legs in one transaction, "
           "expected to be refused for gas on a mint day and to fit on a no-op day. Orchestrators "
           "are named so the explorer shows them instead of an anonymous sponsored `let`: "
           "`A_StoicismRewardFlowStepOne` / `AA_StoicismFullRewardFlow` for the other cronoton. "
           "\n\n"
           "6] `URHC_StageTwoPlan` REMOVED. Measured first: nothing called it -- not a REPL, "
           "not the UI, not either cronoton. It was the pre-chained-cronoton sizing preflight, "
           "and an uncalled five-scan heavy reader is an invitation rather than an asset. "
           "\n\n"
           "VERIFIED: `REPL/Stage_02/[6.2.9]_AQP-BOOT-FULL.repl` rewritten for the new shape "
           "(mint-only + direct distribution, the 7-way split, the new SnakesTreasury OURO "
           "reward lane) and green under `AQP-comprehensive.repl`; `Z.repl` green. The cronoton "
           "JSON itself lives in the hub, not this repo: `OuronetInformational/memories/"
           "2026-11-27-ouro-minter-stage-two-cronoton.md`. "
           "\n\n"
           "NOT VERIFIED FROM THIS CHECKOUT, AND SAY SO BEFORE SENDING: this sandbox has no "
           "network path to StoaChain (`_liveinventory.py`'s own docstring: \"there is no "
           "network from the build environment\"), so the mandatory live-chain steps in "
           "`HOW-DEPLOY-ROUNDS-WORK.md`'s checklist -- polling EVERY declared interface "
           "(`DispenserV3`/`V4`) against `describe-module` rather than trusting the cached "
           "`Deploy/LIVE-MODULES.json` snapshot, and the whole-round replay "
           "(`_livesandbox.py --round`) against LIVE source -- were not run here. The cache says "
           "`DispenserV3` is live (confirmed 2026-11-27, the day PureV47 sealed), which is "
           "consistent with this round targeting V4, but that is a cached read, not a poll.",
    "interfaces": ["DispenserV4"],
    "also": [],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_01/1_Utilities/08_U_DALOS.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v42-the-other-three-readers"]["excluded"]),
}

ROUNDS["2026-11-v49-leg-numbering-and-noop-sentences"] = {
    "why": "THREE CORRECTIONS TO WHAT V48 SHIPPED, all of them about a cronoton being "
           "READABLE or SURVIVABLE rather than about what it moves. No economics change: the "
           "split, the ceiling, the coil-at-mint and fuel-last rulings are all untouched, and "
           "the money a leg delivers is byte-for-byte what V48 computes. "
           "\n\n"
           "1] THE LEGS ARE RENUMBERED 1..7 IN SETTLEMENT ORDER. They were 0..6 in ROW order, "
           "with the treasury transfer sitting at position 1 while being settled sixth -- so a "
           "perfectly healthy run printed `leg 0, 2, 3, 4, 5, 1, 6` on the explorer and the "
           "sequence could not be read. Row order IS settlement order now: five injects, the "
           "transfer, then the FUEL LAST. `UCv_EmissionLegIndex` is the one place a leg NUMBER "
           "becomes a list INDEX, and it bounds-checks, which `(at leg ...)` never did -- an "
           "out-of-range leg used to die on Pact's raw index error naming neither the leg nor "
           "the day. OWNER RULING 2026-11-28. "
           "\n\n"
           "2] THE NO-OP SAYS WHICH NO-OP IT IS. Three firings in four mint nothing and all "
           "three returned `[]`, which on an explorer is indistinguishable from a broken step "
           "-- and it hid the one distinction that matters when something IS wrong: a no-op "
           "because the scheme has not started (block < 800,000) is a different fact from a "
           "no-op because today is already minted. The first says WAIT, the second says "
           "WORKING. `A_OuroMinterStageTwoStepZero` is a thin REPORTER over the unchanged "
           "`A_OuroMinterStageTwo_Mint` -- the math core keeps its machine return because that "
           "list IS the transparent arithmetic and the REPL asserts on it. It also prints what "
           "is still OWED, so a day that minted but failed to distribute surfaces at the next "
           "firing instead of only in a reader nobody runs. The single-tx full flow was given "
           "the IDENTICAL two sentences, pinned by assertion, because two variants describing "
           "one state differently is how an operator learns to distrust both. "
           "\n\n"
           "3] AN EMPTY STOICISM DRAIN SOURCE IS A NO-OP, NOT A DEAD RUN. The source is filled "
           "once a day and the flow can run more often, so a zero balance is a NORMAL state; "
           "`coin.C_Transmit` refuses a zero amount outright, so every firing between fills "
           "aborted the run and paid nobody. `A_StoicismRewardFlowStepOne` now returns 0.0 and "
           "moves nothing, and `AA_StoicismFullRewardFlow` skips the inject -- but STILL "
           "EVICTS, because eviction pays out rewards already accrued and does not depend on "
           "this run having drained anything. The guard is on the BALANCE, not on the account: "
           "a MISSING source still fails loudly, since that is a misconfiguration and must not "
           "be swallowed by the same branch. "
           "\n\n"
           "COVERAGE: the Stoicism flow had NO REPL ASSERTIONS AT ALL before this round -- not "
           "one, anywhere in the tree -- which is why the first thing to go wrong with it in "
           "production was the case nobody had run. `TX-BOOT-STOICZERO` is new; `TX-BOOT-S2NOOP` "
           "gained the two sentences and the single-tx/chained equivalence; `TX-BOOT-S2EMIT`'s "
           "kind-order assertion now pins settlement order, and `TX-BOOT-S2LEDGER`'s bounds "
           "case moved to COUNT+1 and gained leg 0 -- the old form tested `COUNT`, which became "
           "a VALID leg the moment the numbering changed and would have passed for the wrong "
           "reason. "
           "\n\n"
           "CASCADE: `DispenserV4 -> V5` (DSP is the sole implementer; a grep for modrefs "
           "naming the superseded version finds nothing in the tree outside `Deploy/` history "
           "and two REPL modrefs, both bumped -- and the literal is deliberately NOT written "
           "out here, because `_genmodrefs.py` scans generator SOURCE for it and a superseded "
           "name quoted in prose is indistinguishable from one a generator would emit). `08_U_DALOS.pact` is NOT in this round -- V48 deployed it and nothing "
           "here touches `UC_StageTwoEmissionSplit`; the leg list was reordered in DSP's own "
           "`UDC_EmissionLegs`, not in the split.",
    "interfaces": ["DispenserV5"],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v42-the-other-three-readers"]["excluded"]),
}

ROUNDS["2026-11-v50-custodians-drain"] = {
    "why": "CustodiansDrain cronoton. The Stage-One CUSTODIANS stockpile (GOV|CST1|SC_NAME -- "
           "confirmed byte-for-byte against the owner's account, and distinct from the "
           "Stage-Two AQP-FVT delegation vault of a similar name) sits at ~130k OURO with "
           "almost no agencies staked against it. Rather than move it in one shot, or reach "
           "for khronoton's built-in inject planner, the owner asked for a NAMED DSP function "
           "so the drain is visible on explorer -- `AA_CustodiansDrainStep` moves up to 1000 "
           "OURO/day from CST1 into a cronoton-named FVT vault, same two-step shape as "
           "OuroMinterStageTwo's injects (cronoton unstalls first, this settles with "
           "CC_Inject, never CC_InjectFinalize, for the same self-healing reason). "
           "\n\n"
           "NO NEW TABLE. CST1's own OURO balance IS the remaining state -- read fresh every "
           "firing, so nothing can drift from it the way a separate ledger could. A short "
           "balance injects whatever remains and returns; the NEXT firing is the one that "
           "finds 0 and no-ops. Before genesis (CUSTODIANS-DRAIN|GENESIS-BLOCK, its own "
           "constant -- shares a start block with the OURO emission's genesis today by owner "
           "choice, not by dependency) it no-ops touching no table, same shape as the "
           "emission's own pre-genesis branch. "
           "\n\n"
           "CASCADE: `DispenserV5 -> V6` (DSP is the sole implementer; a grep for modrefs "
           "naming the superseded version finds nothing in the tree outside `Deploy/` history "
           "-- two REPL modrefs are bumped in the same commit as this round). "
           "`08_U_DALOS.pact` is NOT in this round -- nothing here touches "
           "`UC_StageTwoEmissionSplit` or any other U|DALOS helper; CST1's balance is read "
           "directly off DPTF.",
    "interfaces": ["DispenserV6"],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v42-the-other-three-readers"]["excluded"]),
}

ROUNDS["2026-11-v51-ignis-distributor"] = {
    "why": "IgnisDistributor cronoton. All IGNIS protocol fees pile up, uncollected, on "
           "GOV|DALOS|SC_NAME (the SMART Ouronet account that doubles as the gasless patron). "
           "`A_IgnisDistributorStepZero`/`AA_IgnisDistributorLeg` daily-distribute it: 70% "
           "flat to the CustodiansVault FVT, 30% split six ways following "
           "UC_StageTwoEmissionSplit's OWN relative weights (minus custodians and the "
           "Demiourgos Treasury transfer, Treasury's 10 folded evenly into the other five) -- "
           "ledgered exactly like OuroMinterStageTwo, because the DALOS pile keeps growing "
           "from ongoing fee collection while legs settle, so each leg's amount must be FIXED "
           "at step zero rather than re-derived from a moving balance. "
           "\n\n"
           "THE FLOOR (seeded 10,000) AND CEILING (seeded 100,000) LIVE IN A TABLE, NOT "
           "CONSTANTS, by owner ruling -- either DALOS module admin or DSP admin may nudge "
           "them later without a redeploy. The Autostake leg compresses its IGNIS share to "
           "OURO first (TS01-C2.ORBR|C_Compress, NOT C_Sublimate -- Sublimate runs OURO to "
           "IGNIS, the opposite direction) and fuels Auryndex directly with the OURO output, "
           "the same call shape A_OuroMinterStageOne already uses for its own OURO-denominated "
           "Auryndex leg. "
           "\n\n"
           "TARGET FVT IDS ARE HARDCODED LITERALS (the five already-live vaults), "
           "deliberately NOT re-derived via U|DALOS::UDC_Makeid the way UDC_EmissionLegs "
           "derives the OURO emission's own targets -- UDC_Makeid keys off the current "
           "prev-block-hash, which cannot reproduce an id a vault was created under days or "
           "months earlier. "
           "\n\n"
           "CASCADE: `DispenserV6 -> V7` (DSP is the sole implementer; a grep for modrefs "
           "naming the superseded version finds nothing in the tree outside `Deploy/` history "
           "-- two REPL modrefs are bumped in the same commit as this round). "
           "`1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact` is NOT in this round -- it only "
           "gained a documentation COMMENT (where the split lands, for a reader already in "
           "that module), no behavioural change and no shape change.",
    "interfaces": ["DispenserV7"],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v42-the-other-three-readers"]["excluded"]),
}

ROUNDS["2026-12-v52-vesta-forge"] = {
    "why": "THE PRIMAL VESTA DOMINANCE LANE AND THE FORGE. A reward lane whose payout is split "
           "in two by a per-user DOMINANCE POINT: the portion of a staker's base score BELOW "
           "their threshold collects as RAW VESTA, the portion above as CONDENSED. Neither is an "
           "end state -- both are forge inputs, burned by four new DSP doors into native, "
           "Sleeping, Frozen or Blessed VESTA. "
           "\n\n"
           "THE ENABLING INSIGHT, because the mechanic looked unimplementable on chain for most "
           "of its design: the Dominance Point depends only on (w_u, W, tier_u) and needs NO "
           "ranking of users, so it is O(1) per user; and an EPOCH LOG keyed by lane-and-member "
           "but NEVER by user -- {drps, rps-after, g} per inject -- makes the replay exact with "
           "no fan-out at inject time. Inject stays O(1) in stakers. "
           "\n\n"
           "NEW MODULE: `AQP-DOM` (`03b_DOM.pact`, AcquisitionDominanceV1), deployed BEFORE RPS "
           "because a backward call is unbuildable. It owns the epoch history, the dominance "
           "arithmetic and the three owner ladders (sleeping multiplier by year, max sleep years "
           "by Elite tier, frozen multiplier by Elite tier). It is in `NEW_MODULES`, so its three "
           "create-tables emit ACTIVE -- `Deploy/1_Pure/16_deploy.pact` was shipping them "
           "COMMENTED OUT, which would have loaded the module, passed every signature check and "
           "died on the first read of the history it exists to own. Caught by "
           "`_livetables.py --check`, not by reading the emitted file. "
           "\n\n"
           "THE OTHER NEW TABLE IS THE OPPOSITE CASE AND TAKES THE OPPOSITE REPAIR. "
           "`DSP.VestaForge|Config` is ONE new table on a module whose other seven are live, so "
           "`NEW_MODULES` is the wrong tool -- it is per-MODULE and would un-suppress all eight, "
           "aborting on the first that already exists. It ships as "
           "`Deploy/PureV52/02_MANUAL_create-vesta-forge-table.pact` (the PureV51/PureV48 "
           "pattern) and is queued in `_livetables.py`'s SHIPPING map so the exemption expires by "
           "itself. Neither fix substitutes for the other. "
           "\n\n"
           "FIVE NEW COLUMNS ON TWO LIVE SCHEMAS, AND THIS IS THE ROUND'S REAL HAZARD. "
           "`FVT|RPS|Global` gains epoch / below-dptf-id / above-dptf-id; `FVT|RPS|User` gains "
           "last-epoch / below-share. Pre-existing rows carry none of them, and a bound or "
           "`at`-ed absent COLUMN aborts -- neither `with-default-read` nor `try` covers it "
           "(all three idioms measured). Five per-field readers were NOT guarded when this "
           "round was first assembled: they `at`-ed the field off the full-row reader, which "
           "happens to rebuild the row defensively -- safety borrowed from another function's "
           "implementation, one obvious optimisation away from halting the whole reward "
           "surface. `_newcolumnsafety.py --probe` + `--check` found all five. Fixed in place. "
           "\n\n"
           "THE GUARDS ARE NOT THE ANSWER, THOUGH -- THE BACKFILL IS. This round's plan said "
           "\"NO BACKFILL IS NEEDED because every read is `contains`-guarded\", and the owner "
           "overruled it: \"Everything that exists, has to exist under the new rules, as if "
           "they were creted now under the new rules. No Exception. It doesnt matter how many "
           "rows we need to fill how many transactions we need to do.\" The guards make the "
           "deploy WINDOW safe; the backfill ends the mixed state, and a mixed-shape table is "
           "a permanent tax on every future reader plus one forgotten guard away from a "
           "crash. `Deploy/PureV52/15_MANUAL_backfill-dominance-fields.pact` writes the 25 "
           "lane rows and 383 user rows that `_schemadrift.py --probe` measured as short. "
           "\n\n"
           "AND THE SAME PROBE FOUND FOUR DRIFTS THAT HAD NOTHING TO DO WITH THIS ROUND, "
           "three of them LIVE BREAKAGE rather than latent risk: DALOS|GasManagementTable "
           "(1 row, account-creation-stoa), DEMIPAD|T|Properties (1, resident-wstoa/sstoa -- "
           "`UR_LaunchpadState` is a TYPED full-row read and aborts), DEMIPAD|T|Ledger (2 "
           "live sales, five money fields) and STOAICO|T|User (33 of 34, "
           "last-collected-round). Repaired by "
           "`16_MANUAL_backfill-preexisting-drift.pact`, which needs NO module redeploy -- "
           "the point of Sec 7.24 below. "
           "\n\n"
           "FIVE SPENT BACKFILL FUNCTIONS DELETED, per StoicSyntax-Prefixes.md Sec 7.24 "
           "(owner ruling 2026-11-10, RE-RULED 2026-12-01: \"migrating/backfilling must not "
           "be done by writing functions ... migration always is done by aquiring module "
           "admin, and writing directly at the table level\"). RPS loses "
           "AA_MigrateMinInject + the two AA_MigrateDominance* this round itself added in "
           "violation of the ruling (-7,292 B, in the round's LARGEST transaction), AQP-FVT "
           "loses AA_MigrateStreamEligible (-1,176 B), AQP-SCORE loses AA_MigrateDriftLocked "
           "(-2,317 B) and STOAICO loses A_MigrateGeneralFields + GOV|MIGRATE-GENERAL-FIELDS "
           "(-4,026 B). All four were confirmed SPENT against the live chain first. STOAICO "
           "is in the round FOR THAT DELETION ALONE and for no other reason. "
           "\n\n"
           "CASCADE, computed as a TRANSITIVE CLOSURE and verified mechanically rather than by "
           "grep. Seven interface bumps, each confirmed against the chain as `highest live + 1` "
           "via `_livesurface.py`: AcquisitionSchemas V9->V10, AcquisitionScores V13->V14, "
           "AcquisitionRewardPerShare V14->V15, AcquisitionVacate V11->V12, "
           "AcquisitionFarmsVaultsTreasuries V10->V11, Dispenser V7->V8, "
           "TalosStageTwo_ClientThree V15->V16, plus NEW AcquisitionDominanceV1. The interface "
           "fixpoint is closed (no current interface names a superseded version, 108 families "
           "checked). The DOT-PIN closure adds NOTHING -- verified against `_dotpin.py`'s edge "
           "registry: no file outside this round dot-calls any module it ships. That is the "
           "V39/V41 situation, where a broad round refreshes every pin as a side effect; it was "
           "CHECKED rather than assumed, because PureV42 is what happens when a correctly-narrow "
           "round is not. "
           "\n\n"
           "NO IGNIS DEPLOY. The four forge doors are CITIZEN `C_` functions that build no "
           "OutputCumulator -- each bills inside the existing Talos legs it calls (DPTF "
           "transfer/burn/mint, VST sleep/freeze/bless), all existing price keys. Measured: the "
           "plain door costs 85.33 IGNIS. `_pricesync.py` moved `C_AddRewardLink`'s determinant "
           "count 6->8 and the PRICE SHEET came out byte-identical, so no user-facing price "
           "moved. `02_IGNIS.pact` is byte-identical to chain and is NOT in this round. "
           "\n\n"
           "THE FORGE NEEDS A GOVERNOR ROTATION, and it is a post-deploy transaction with no "
           "in-code trace. Every door passes value through `VESTA-FORGE|CONDUIT` = DSP2, the "
           "SMART dispenser twin, whose governor must be rotated to "
           "`(create-capability-guard (DSP.DSP|VESTA-FORGE-GOV))`. DSP1 is a STANDARD account "
           "guarded by the dispenser KEYSET -- correct for the cronoton-driven minter, fatal for "
           "a user-driven door, because every forge would need the operator's co-signature. "
           "See `Deploy/PureV52/README.md` for the full post-deploy sequence.",
    "interfaces": ["AcquisitionSchemasV10", "AcquisitionScoresV14",
                   "AcquisitionRewardPerShareV15", "AcquisitionVacateV12",
                   "AcquisitionFarmsVaultsTreasuriesV11", "DispenserV8",
                   "TalosStageTwo_ClientThreeV16", "AcquisitionDominanceV1"],
    "also": [],
    # AQP-DOM is handled by the GLOBAL `NEW_MODULES` list rather than here, deliberately: it is
    # new in the from-scratch planner AND in this upgrade round, and `NEW_MODULES` is the one
    # place that is true under both readings. Duplicating it here would be a second thing to
    # forget to empty when the round seals.
    "new": [],
    # THREE MODULES IN NO DEPLOY CHAIN, each of which MUST ship because it names a bumped
    # interface. The planner found all three by refusing the round: "1 module(s) MUST redeploy
    # this round but are in NO deploy chain", naming AQP-INFO, after the two AppReads were
    # already listed. That orphan check is the only thing standing between this round and
    # shipping a 1,400-line INFO_ surface bound to AcquisitionSchemasV9.
    #
    # AQP-INFO IS ANCHORED, THE APPREADS ARE NOT, and the difference is real. AQP-INFO reads
    # across AQP-SCHEMAS, RPS, AQP-FVT, AQP-VCT, AQP-DSA, AQP-POOL and TS02-C3, so it has to
    # land after the last of them; `04_TS02-C3.pact` is that anchor and the planner refuses if
    # it is not in the round. The AppReads reference only already-placed modules, so `None`
    # (append) is correct for them.
    #
    # STOAICO IS HERE FOR A DELETION, NOT A FEATURE, and that is worth saying because it is
    # the only module in this round that names no bumped interface and changes no behaviour.
    # `A_MigrateGeneralFields` + `GOV|MIGRATE-GENERAL-FIELDS` are a SPENT one-shot schema
    # repair (ran 2026-10-12; `distribution-round` confirmed present on the live General
    # row), and Sec 7.24 says a one-shot never lives on a module. Pact cannot remove a
    # definition, so a redeploy without it is the ONLY way to retire 4,026 bytes of dead
    # surface. It anchors `None` because it depends on nothing this round ships.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/7_Launchpad/5_StoicIco/05_STOAICO.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v53-vesta-minter"] = {
    "why": "VestaMinter cronoton. Mints Primal VESTA onto DSP1 (the standard dispenser; "
           "PureV52/13 already granted it the Primal mint role) and injects it into five "
           "Standard Score Aggregators -- UnityVault 6%, VestaMakerVault 13%, StoicismVault "
           "20%, OuroLpFarm 27%, SilverStoaLpFarm 34% of a 100-VESTA/day total -- ledgered "
           "exactly like OuroEmission/IgnisDistribution. "
           "\n\n"
           "UNITYVAULT'S 6% RELEASES AT ITS OWN, LATER GENESIS (block 1,000,000, vs 800,000 "
           "for the rest). Before it, that leg is not merely skipped, it is NEVER WRITTEN to "
           "the day's row at all -- the daily mint is 94 VESTA until then, and the ledger "
           "row's own `legs` list is 4 long, not 5 with one forever unexecuted. Same no-op "
           "shape as AA_OuroMinterStageTwoLeg's own legs, per "
           "HANDOFF-vesta-dominance-lane.md Sec8. "
           "\n\n"
           "EVERY SHARE IS A FLAT PERCENT OF A FIXED CONCEPTUAL 100 -- not a ratio rescaled "
           "from a moving total the way IgnisDistributor's is -- so no dust-absorption leg "
           "is needed: 13+20+27+34=94 and +6=100 exactly, every one of the five already a "
           "whole PVESTA unit. "
           "\n\n"
           "TARGET FVT IDS ARE HARDCODED LITERALS, confirmed live in Deploy/PureV52/README.md "
           "(transaction 14's table) and Deploy/PureV52/18_MANUAL_add-vestamaker-primal-lane."
           "pact (VestaMakerVault's own probe) -- same reasoning as IGNIS-DIST|*: none of "
           "these five is re-derivable after the block it was created in, and all five "
           "already exist. "
           "\n\n"
           "CASCADE: `DispenserV8 -> V9` (DSP is the sole implementer; a grep for modrefs "
           "naming the superseded version finds nothing in the tree outside `Deploy/` history "
           "-- two REPL modrefs are bumped in the same commit as this round). Nothing else "
           "from the V52 round (AQP-SCHEMAS/SCORE/RPS/VCT/the forge) is touched again here; "
           "this round reads VestaForge's config and AQP-FVT's reward links, it does not "
           "change either module's shape.",
    "interfaces": ["DispenserV9"],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v54-forge-doors"] = {
    "why": "THE FOUR VESTA FORGE DOORS, REWRITTEN TO THE CLIENT SHAPE. No new mechanic, no new "
           "token, no new table, and no change to what moves between accounts -- "
           "`REPL/modules/VESTA-FORGE.repl` asserts the same 87 figures before and after. What "
           "changes is the SHAPE, and it changes because the shipped one was wrong. "
           "\n\n"
           "OWNER RULING, 2026-12-02: \"each of the 4 forge functions must have its own evented "
           "capability, it should expose how much input and how much output is coming out of "
           "this execution. all validation functions must sit in the capability. it is not "
           "stoic syntax to run UEV functions in the C_ functions ... all the Talos function "
           "transfer mint transfer must be in the C_ function ... This whole flow of talos "
           "functions must be visible in the C_ function one after another step by step.\" "
           "\n\n"
           "THREE DEFECTS, EACH THE SAME DEFECT. (1) ONE capability, `DSP|C>FORGE-VESTA`, served "
           "all four doors and told them apart with an <output-form> STRING -- so an indexer had "
           "to parse a string to tell a sleep from a freeze, and the capability could only hold "
           "the validations all four SHARED. (2) Which is why the tier floor and the year cap "
           "had drifted into the function bodies, where CLAUDE.md's own client shape says "
           "validation must not be: `(UEV_VestaForgeConfigured)` opened all four. (3) Three of "
           "the five legs hid inside `XI_VestaForgeBurnAndMint`, so a reader of "
           "`C_MintSleepingVesta` saw a helper and a sleep and had to open another function to "
           "learn a transfer, a burn and a mint happened in between. Nine saved lines, at the "
           "cost of the flow to every reader. "
           "\n\n"
           "WHAT SHIPS: four evented capabilities carrying BOTH amounts (and the term, on "
           "sleeping), every validation moved into them, the helper deleted, and each door's "
           "four Talos legs written out and numbered. "
           "\n\n"
           "THE ONE NEW IDEA IS THE TOTAL READER, and it is forced rather than chosen. A "
           "capability that ANNOUNCES an output must receive it as an argument, so the "
           "derivation runs BEFORE anything is validated. If that derivation can throw it is a "
           "validation in the body by another name -- and it throws with the wrong message, "
           "since `UCv_SleepingMultiplier`'s generic \"1..25\" would beat the tier-aware "
           "refusal. So `URC_VestaForgeIds`, `URC_VestaNativePrecision`, "
           "`URC_VestaSleepingOutputSafe` and `URC_VestaFrozenOutputSafe` return empty ids or "
           "0.0 instead of refusing, and `UEV_VestaFrozenTier` lifts the tier-3 floor out of the "
           "multiplier so the capability owns every refusal. "
           "\n\n"
           "ENFORCED FROM NOW ON by `REPL/tools/_doorshape.py --check`, fatal in the gate. It "
           "measured 180 pre-existing body-validations across 19 files, all predating the "
           "ruling, so it is a RATCHET: only files already swept are fatal, the rest is a stated "
           "backlog. `03_DSP+.pact` is the first entry. "
           "\n\n"
           "CASCADE: Dispenser V9 -> V10, which is DSP alone -- no other module names the "
           "interface. The two REPL suites that modref it are bumped in the same commit.",
    "interfaces": ["DispenserV10"],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v55-elite-capacity"] = {
    "why": "THE ELITE-AURYN MINING CAPACITY REWRITE, and it INVERTS a sign that shipped in V52. "
           "The Dominance Point's per-account factor was `m_u = (10 - EliteTierMajor)/10`, so a "
           "HIGHER Elite tier gave a LOWER threshold: an elite-AURYN holder reached dominance "
           "SOONER and could mint LESS Sleeping and Frozen VESTA than a stranger at the same "
           "stake. "
           "\n\n"
           "OWNER RULING, 2026-12-02: \"The purpose of the elite account is to increase the "
           "mining capacity with Vesta tokens. This means someone with a high elite account "
           "should be able to mint more vesta tokens than someone simply splitting.\" The old "
           "factor did the opposite, and it also PAID FOR ACCOUNT-SPLITTING TWICE OVER -- N "
           "accounts each got a smaller share AND a bigger point. Measured: 67,600 elite AURYN "
           "on one account gave 0.3 g; split 644 ways it gave 644 g, a 2,147x gain for "
           "splitting. "
           "\n\n"
           "TWO TERMS REPLACE ONE. `m_u` becomes the account's DEB, clamped to [1.0, 4.71] -- "
           "higher DEB, WIDER point, so more of a collection arrives as free Raw. And a NEW "
           "capacity multiplier scales the WHOLE collection: "
           "`M = 1 + 0.5 x log2(1 + floor(nativeEliteAuryn)/10000)`. That is the owner's own "
           "step ladder -- widths 10k, +20k, +40k, +80k ... each worth +0.5x -- in closed form, "
           "which it reproduces EXACTLY at every band edge and which needs no CT_ table, so the "
           "question `how many steps do we define` stops existing. "
           "\n\n"
           "THE TWO TERMS READ TWO DIFFERENT ELITE-AURYN FIGURES, ON PURPOSE, and this is the "
           "one defect the change was most likely to ship. DEB derives from "
           "`ELITE::URC_EliteAurynzSupply`, which sums SIX buckets (native + frozen + "
           "reservation + vesting + sleeping + hibernation). `M` reads `DPTF::UR_AccountSupply` "
           "on the elite AURYN id -- NATIVE ONLY, per the owner: \"no freezing or sleeping "
           "elite auryn counts for the elite auryn number.\" So frozen elite AURYN buys STATUS "
           "and NO CAPACITY: a TITAN whose whole holding is frozen has the same M as a NOVICE "
           "with nothing. Reading the six-bucket figure for M would not error -- it would "
           "silently count frozen elite AURYN twice. "
           "\n\n"
           "AND M IS WHAT BOUNDS VESTA EMISSION, PERMANENTLY, which is why the logarithm was "
           "chosen over the owner's original escalating ladder (measured at ~47x and climbing "
           "with elite AURYN supply). `minted = E x SUM(share_i x M_i) <= E x max(M)`, and "
           "max(M) is pinned by the most elite AURYN that can EVER exist -- OURO supply "
           "2,567,525 plus 623,959 of user negative spend, over an elite-auryndex of 3.036, is "
           "1,051,213 -- giving 4.364785x. There is no acceleration mechanism; unlike Stoicism, "
           "where new servers raise the RATE of supply growth, nothing here raises the ceiling. "
           "\n\n"
           "THE BURN AND THE MINTS NO LONGER BALANCE, AND THAT IS THE MECHANIC. "
           "`XI_1|DominanceSplitPay` burns what the lane FUNDED and mints `payout x M` as the "
           "Raw/Condensed pair. There is deliberately NO separate top-up mint: a collect "
           "converts Primal into the pair in one breath, so minting the extra Primal and "
           "immediately burning it would be two writes for the same net supply. The difference "
           "IS the top-up. At M = 1.0 the arithmetic reduces EXACTLY to V52's behaviour. "
           "\n\n"
           "SO TWO LEDGERS SHIP WITH IT, because nothing else can see the expansion. The burn "
           "and the two mints are DPTF supply movements on THREE DIFFERENT TOKENS, and no "
           "supply figure anywhere separates `minted because it was earned` from `minted "
           "because the collector holds elite AURYN`. `AQP-DOM.DOM|T|Mint` (keyed by lane "
           "token) carries base-paid / bonus-minted / below-minted / above-minted and closes on "
           "`below + above == base + bonus`; `DSP.VestaForge|Ledger` counts what each of the "
           "four forge doors consumed and minted, per end form, because each door burns ONE "
           "token and mints ANOTHER and native VESTA supply never says how much of itself "
           "exists because Raw was FROZEN at 2.25x rather than spent at 1:1. The expansion "
           "coefficient the owner asked for is the PRODUCT of the two readers. "
           "\n\n"
           "NO BACKFILL, AND THAT IS A PROPERTY OF V52'S DESIGN RATHER THAN LUCK. `DOM|Epoch` "
           "stores {drps, rps-after, g} and NO per-account term -- its own @doc said so, `the "
           "tier term having factored out` -- and `UC_BelowFromEpochs` takes the factor as a "
           "PARAMETER supplied at settle. So changing m_u changes no stored row's meaning. Both "
           "new tables are new, so there are no rows to repair, and both readers use "
           "`with-default-read` -- which is exactly what a new FIELD on an existing schema "
           "could NOT have offered, since with-default-read defaults an absent ROW and never an "
           "absent FIELD. That is why each counter is a second table rather than a column. "
           "\n\n"
           "TWO CREATE-TABLES MUST SHIP ACTIVE and they cannot ride the module batches: "
           "`NEW_MODULES` is per-MODULE, so using it for AQP-DOM or DSP would un-suppress their "
           "other tables and abort on the first that already exists. Both go in "
           "`08_MANUAL_create-capacity-ledger-tables.pact`, after both module batches, and "
           "are registered in `_livetables.py`'s SHIPPING queue -- which expires itself the "
           "first time a later probe finds them live. "
           "\n\n"
           "CASCADE: `AcquisitionDominanceV1 -> V2` and `DispenserV10 -> V11`. No INTERFACE "
           "names either, so the first-order cascade is four modules: AQP-DOM, RPS, AQP-RPSC, "
           "DSP. The DOT-PIN closure is what makes the round eleven -- `_dotpin.py --closure "
           "AQP-DOM,RPS,AQP-RPSC,DSP` reports seven more files, two of them SECOND ORDER "
           "(AQP-EVCT and AQP-BOOT, reached through AQP-FVT). Shipping only the four would "
           "leave every `URCi_` cost preview and `INFO_` reader on the AQP surface aborting on "
           "`hash not blessed`, which is exactly how PureV42 took `CC_Collect` down. "
           "\n\n"
           "FULL DERIVATION, the seven proposals that were measured and DISCARDED on the way, "
           "and the Sybil theorem that says why splitting cannot be closed inside one formula: "
           "`OuronetInformational/SPEC-vesta-elite-capacity.md`.",
    "interfaces": ["AcquisitionDominanceV2", "DispenserV11"],
    # THE DOT-PIN CLOSURE, not a convenience. None of these seven changed shape and none names a
    # bumped interface -- `_livemodules.py --diff` reports every one of them IDENTICAL to the
    # chain, which is true and is also the trap. A dot call resolves at the CALLER's deploy time,
    # the tree blesses nothing, and a caller pinned to a superseded hash aborts the moment the
    # callee touches its own tables. Derived with `--closure`, verified with `--cover`.
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
    ],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None),
              ("2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v56-dominance-ceiling"] = {
    "why": "A CEILING ON THE DOMINANCE POINT, AND THE TWO BASES IT IS MEASURED AGAINST. Three "
           "defects, all in the same join, none of them in any formula: DEFECT-LEDGER 8.63 "
           "(the point had no upper bound and read 1,134.85 permille on a LIVE vault) and 8.60 "
           "(on every farm the point and the user's figure were in DIFFERENT UNITS, ~1,250x "
           "apart), plus the owner's reversal of the vault dominance basis. "
           "\n\n"
           "NOTHING HAS EVER RUN. All five Primal lanes read epoch 0 on 2026-12-03, so no "
           "dominance point has ever been applied to a payout and no epoch row exists. That is "
           "what makes a SCHEMA CHANGE free here and it will not be true again. "
           "\n\n"
           "(1) THE CEILING. The point is g x m_u and BOTH factors grow -- g/V runs 0.88 to 845 "
           "permille across the published ladder, m_u runs 1.0 to 4.71 across CT_DEB -- and "
           "nothing bounded the product. Once point >= V every holder is `below their "
           "dominance point`, the share is 1.0 for everybody, and a DOMINANCE_SPLIT lane pays "
           "100% BELOW and 0% ABOVE: the ABOVE token (CVESTA) would have had no issuance path "
           "at all on Stoicism. OWNER RULING: \"i would go for max 800 promile dominance "
           "point.\" CT_DOM_MAX_SHARE = 0.8, stored per epoch in a new DOM|Epoch.cap column. "
           "\n\n"
           "IT IS A SHARE OF V AND NOT OF THE HOLDER'S FIGURE, which is the only version that "
           "bites: min(figure, point) already clamps at V because no figure exceeds it, so "
           "capping at V would change nothing. 0.8 x V sits below the figure of anyone holding "
           "more than 80% of the pool -- exactly the holders the split exists to push into "
           "ABOVE -- and a holder UNDER the ceiling is bit-identical with and without it. "
           "\n\n"
           "AND IT IS STORED, NOT RECOMPUTED AT COLLECT. Both g and cap are functions of V "
           "through ladders that live in code; recomputing at settle would let a ladder edit "
           "RE-PRICE epochs a staker has not yet settled. XE_WriteEpoch evaluates both once, "
           "from one V, in one call -- which is also the only arrangement in which the two "
           "columns cannot disagree about which inject they describe. "
           "\n\n"
           "(2) THE FARM UNIT MISMATCH (8.60). V on a farm is a sum of WRAPPED-STOA values "
           "(URC_FarmInjectDenominatorFresh) while the user's figure was a raw SCORE -- the LP "
           "amount, unpriced. OWNER RULING: \"for farms we leave as is, and for vaults we apply "
           "it to pre Deb boosted scores.\" So V stays WSTOA and the USER's figure was "
           "converted to meet it, keeping the common denominator a multi-LP farm needs. "
           "\n\n"
           "UC_BelowFromEpochs COULD NOT EXPRESS THAT AND WAS REWRITTEN. Its old body was "
           "`(deb/base) x min(base, point)`, in which `base` did TWO unrelated jobs: the "
           "dominance figure inside the min AND the denominator of the boost carrier k. That "
           "equals `deb x min(1, point/figure)` only while the dominance figure IS the payment "
           "basis, which is the whole defect. In the SHARE form the units cancel INSIDE the "
           "min, so the function's only requirement is that figure, g and cap agree with each "
           "OTHER -- and deb-score, denominated in reward tokens, is no longer entangled with "
           "them. Feeding the old form a converted figure would have multiplied every farm "
           "payout by the conversion factor. "
           "\n\n"
           "(3) THE VAULT BASIS, REVERSED. 2026-11-30 ruled dominance on RAW BASE (`boosts buy "
           "yield, not dominance`); 2026-12-03 reverses it to PRE-DEB BOOSTED for vaults, "
           "because the sleeping and frozen weights the mx- multipliers apply ALREADY sit in "
           "base -- so base-vs-boosted was never the line between stake and reward, it was a "
           "line between two kinds of reward. "
           "\n\n"
           "PRE-DEB AND NOT THE DEB COLUMN, AND THE REASON IS ARITHMETIC. total-deb-score is "
           "(base + boost) x Elite-DEB and the user's own figure carries the SAME DEB factor, "
           "so a ratio built from the deb columns cancels it EXACTLY: point/figure = "
           "(g x DEB)/(figure x DEB). Applying dominance to the final score would have "
           "annihilated V55's entire mechanic while every assertion stayed green. "
           "\n\n"
           "PRE-DEB BOOSTED IS THE SUM OF TWO COLUMNS, not the one called `boosted`. "
           "SCR|T|Score.total-boosted-score holds the BOOST PART ALONE (02_SCORE.pact's own "
           "comment: `the boost PART`), so reading it by itself values a member at its boost "
           "and reads 0.0 for every member with no boost link -- which is most of them. The "
           "name of that column is the trap. URC_ScoreBoostedTotal and "
           "URC_UserScoreBoostedTotal exist so the two-column reading is written ONCE. "
           "\n\n"
           "ONE FUNCTION CHOOSES THE BASIS -- RPS::URC_UserDominanceFigure -- reached by BOTH "
           "the collect (URHC_BelowShareOfPayout) and the preview "
           "(AQP-RPSC::URC_LiveClaimableSplit), because a preview that picks its own basis "
           "shows a split the collect will not honour. URC_PerLpStoaValue was factored OUT of "
           "URC_MemberStakedStoaValue, which carried the division inline: two copies of a "
           "valuation whose entire purpose is to be compared against itself is how a "
           "divergence stays invisible in both halves and wrong in the ratio. "
           "\n\n"
           "NO INTERFACE BUMP FOR RPS, AND THE SAVING IS SEVEN MODULES. V is what crosses the "
           "module boundary, not g -- RPS::XI_DomRecord is declared on "
           "AcquisitionRewardPerShareV15, which is LIVE, so its parameter list is frozen at "
           "seven and could not carry a second derivative. Sending the primitive and deriving "
           "both in AQP-DOM shipped the ceiling without bumping V15 and cascading through "
           "AQP-FVT (86 references), AQP-EVCT, TS02-C3 and two AppReads. "
           "\n\n"
           "AND PACT CHECKS PARAMETER NAMES ON `implements`: renaming that slot to `fvt-value` "
           "was tried and the module stopped loading (`does not correctly implement the "
           "function XI_DomRecord`). So the name outlives its meaning for as long as V15 does, "
           "and says so in its own @doc. XI_DomScalar is the same case -- it now returns V. "
           "\n\n"
           "THE NEW COLUMN IS GUARDED, and that is NOT belt-and-braces. DOM|T|Epoch has been "
           "LIVE since PureV52 (Deploy/LIVE-TABLES.json, probed 2026-12-03), so `cap` is a "
           "column NEWER THAN THE TABLE -- the shape that froze chain 0 for ~16h on 2026-11-09. "
           "Every lane reads epoch 0 today, but the window between that probe and this deploy "
           "is open and ONE inject by the emission cronoton closes it, and an unguarded binding "
           "aborts EVERY collect on EVERY dominance lane permanently. UR_Epoch therefore reads "
           "the row as a BARE object through `try {}` and tests `contains`; a pre-V56 row reads "
           "as UNCAPPED. The sentinel is overloaded on purpose and stated at both ends: a "
           "negative <g> means `no point existed`, a negative <cap> means `no ceiling was "
           "recorded`. "
           "\n\n"
           "_newcolumnsafety.py WAS NOT WATCHING THIS SCHEMA -- the third time that registry has "
           "been found blind to the schema about to change. 03b_DOM.pact added, pinned to the "
           "pre-column interface (V2) rather than to whatever is latest, because an older "
           "baseline over-reports and never under-reports while a hand-advanced one silently "
           "stops watching. "
           "\n\n"
           "CASCADE: `AcquisitionDominanceV2 -> V3`. No INTERFACE names it, so the first-order "
           "cascade is four modules: AQP-DOM, RPS, AQP-RPSC, DSP (modref only). The DOT-PIN "
           "closure makes the round eleven -- identical to V55's, and for V55's reason: a dot "
           "call resolves at the CALLER's deploy time and a caller pinned to a superseded hash "
           "aborts the moment the callee touches its own tables. "
           "\n\n"
           "FULL SPEC: `OuronetInformational/SPEC-vesta-elite-capacity.md`.",
    "interfaces": ["AcquisitionDominanceV3"],
    # THE DOT-PIN CLOSURE, verbatim from `--closure AQP-DOM,RPS,AQP-RPSC,DSP` -- the same seven
    # files V55 needed, because the seed set is the same four modules.
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
    ],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None),
              ("2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v57-addrewardlink-preview"] = {
    "why": "ONE COST PREVIEW CATCHES UP WITH THE ENTRYPOINT IT PRICES. "
           "`INFO_AQP-FVT|AddRewardLink` still took the pre-V52 shape -- "
           "`(patron fvt-id reward-dptf-id:string segmentation multiplet-family-id)`, five "
           "parameters -- while `AQP-FVT|C_AddRewardLink` has taken seven since V52, with "
           "`reward-dptf-ids:[string]` and a required `dominance-split:bool`. "
           "\n\n"
           "NOTHING IN THE PACT TREE COMPARES AN `INFO_` READER TO THE `C_` IT PRICES, which is "
           "why the tree compiled, the gate passed and V52 through V56 all deployed over the "
           "top of it. The preview is not called from anywhere in the tree -- clients call it "
           "over the API -- so no Pact caller could disagree with it either. It was found from "
           "the UI side, where `preview-resolves.test.ts` asks whether every execution spec can "
           "price itself and got `Preview AQP-INFO.INFO_AQP-FVT|AddRewardLink is missing: "
           "reward-dptf-id` -- a parameter the entrypoint no longer has to map onto. "
           "\n\n"
           "WHAT WAS ACTUALLY BROKEN. A DOMINANCE-SPLIT LANE COULD NOT BE PRICED AT ALL -- the "
           "one shape the V52 round existed to add. The preview had no `dominance-split` to "
           "pass and no way to carry three tokens, so the only lane it could describe was the "
           "single-token one, and it described that by a parameter name that had been gone for "
           "five rounds. "
           "\n\n"
           "NO PRICE MOVES. The cost is flat -- `UC_IgnisPrice \"AQP-FVT|C_AddRewardLink\" "
           "\"add-reward-link\"` through `URCi_AddRewardLink fvt-id []`, which never read the "
           "token at all and never scaled with how many there were. The signature and the "
           "summary line are the whole change; `_pricesync.py` is unmoved. "
           "\n\n"
           "THE SUMMARY LINE NAMES THE SPLIT, mirroring the Talos receipt in `04_TS02-C3.pact` "
           "word for word. The two shapes are not interchangeable, and a client that priced one "
           "believing it had priced the other has no way to see the difference in a receipt "
           "that does not say which it was. "
           "\n\n"
           "THE ROUND IS ONE MODULE, and that is measured rather than hoped. "
           "`INFO_AQP-FVT|AddRewardLink` is declared in NO interface -- `09_AQP-INFO.pact` is a "
           "leaf that implements nothing (`04b_RPSC.pact` cites it as the precedent for exactly "
           "that) -- so there is no cascade. And nothing dot-calls AQP-INFO: every `AQP-INFO.` "
           "match in the tree is a comment naming `[6.5]_AQP-INFO.repl`. The dot-pin direction "
           "that matters here is the other one -- AQP-INFO dot-calls AQP-DSA, AQP-FVT, "
           "AQP-POOL, AQP-VCT, DPDC and RPS -- and a redeploy RE-PINS those to their current "
           "post-V56 hashes, which is the state this round wants rather than one it must "
           "repair. "
           "\n\n"
           "NO TABLE, NO SCHEMA, NO BACKFILL. The function reads nothing and writes nothing.",
    "interfaces": [],
    "also": [],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v58-delegation-guard"] = {
    "why": "ONE UNGUARDED CALL TOOK OUT EVERY CLAIMABLE READ ON A FULLY-DELEGATED FARM. "
           "`URC_ProjectedIndexAdvance` handed `UR_FVT-SEL|Swpair` straight to "
           "`URC_MemberLevel2Weight`. A delegation member has NO swpair -- the reader answers the "
           "`|` sentinel -- so the call read `SWP|Pairs` under key `|`, which does not exist, and "
           "ABORTED THE WHOLE READ rather than skipping a row. "
           "\n\n"
           "WHAT IT REACHED. `URC_LiveClaimable` calls it on every farm leg, so the failure is not "
           "confined to one display: `AQP-EVCT::URHC_BuildEvictPlans` is built on "
           "`URC_LiveClaimable`, and so is every claimable figure the UI reads. "
           "`CustodiansVault-ps_bB-76OYCJ` is a class-0 farm whose FIVE members are ALL "
           "delegations, so for that vault nothing worked at all -- confirmed against mainnet, "
           "`(AQP-EVCT.URHC_BuildEvictPlans \"CustodiansVault-ps_bB-76OYCJ\")` returns the "
           "abort verbatim. "
           "\n\n"
           "THE FIX IS A SUBSTITUTION, NOT A NEW BRANCH. `URC_MemberFarmWeight` ALREADY IS that "
           "branch; it was factored out on 2026-12-03 so every caller would decide identically, "
           "and its own @doc predicts this exact abort. Two callers were moved to it and this "
           "third was missed, keeping an inline copy. One line. "
           "\n\n"
           "AND IT WAS A PARTITION BUG BEFORE IT WAS A CRASH, which is the half that would have "
           "outlived the fix. The S it divides by is `URC_FarmInjectDenominatorFresh`, a FOLD OVER "
           "`URC_MemberFarmWeight` -- so a numerator built from a different expression than the "
           "denominator's own terms stops the member slices summing to the injected amount. On a "
           "farm with no delegation member the two forms agree and nothing shows; mix one in, or "
           "change either branch, and they diverge silently in the ratio while both halves look "
           "right. That is the shape of DEFECT-LEDGER 8.60, and the same remedy: ONE expression, "
           "reached by every caller. "
           "\n\n"
           "HOW IT WAS FOUND, which is the part worth keeping: the `VaultRewardsEvictor` cronoton, "
           "whose 13th step is that vault. Not a test -- no REPL suite builds a delegation farm "
           "member, because doing so needs a full DSA agency (issue, admit, link, stake). "
           "`_delegationguard.py` is the answer to that and is now gate-fatal: it refuses any "
           "`URC_MemberLevel2Weight` call taking `UR_FVT-SEL|Swpair` inline, anywhere in RPS, so "
           "the NEXT such site fails the gate instead of a vault. Mutation-checked by restoring "
           "the shipped expression -- it names the line and the function. "
           "\n\n"
           "NO INTERFACE, NO TABLE, NO BACKFILL. A function body and two @docs. The round is ten "
           "modules only because of the DOT-PIN CLOSURE -- a dot call resolves at the CALLER's "
           "deploy time, so a caller pinned to RPS's superseded hash aborts the moment the callee "
           "touches its own tables. Verbatim from `_dotpin.py --closure RPS,AQP-DOM`. "
           "\n\n"
           "ALSO CARRIED, a comment this round has a reason to redeploy for anyway: "
           "`AQP-DOM::URC_ScoreEntityUserBaseWeight`'s @doc still called itself `the dominance "
           "numerator` and stated the 2026-11-30 `boosts buy yield, not dominance` ruling as "
           "general. PureV56 reversed it for VAULTS (pre-DEB boosted, base + boost); it is the "
           "FARM half only. Queued in SPEC-vesta-elite-capacity.md Sec9 rather than shipped alone, "
           "because a comment is not worth a round's churn on its own.",
    "interfaces": [],
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
    ],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None),
              ("2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v59-delegation-guard-seeds"] = {
    "why": "PUREV58 SHIPPED THE CLOSURE AND LEFT THE FIX BEHIND. This round is the two modules "
           "that actually carry it, plus the closure again. "
           "\n\n"
           "WHAT HAPPENED, because the shape is worth more than the fix. `_dotpin.py --closure "
           "RPS,AQP-DOM` ends with `8 file(s) are NOT in the seed and must be added` -- a list of "
           "the CALLERS. Those eight went into V58's `also`/`extra` and THE TWO SEEDS NEVER DID, "
           "so the round deployed eight modules that dot-call RPS and not RPS itself. It cut "
           "clean, the gate was green, and `--seal` confirmed it, because every one of those "
           "eight genuinely reached the chain. The round was internally consistent and did "
           "nothing. "
           "\n\n"
           "THE SEAL COULD NOT HAVE CAUGHT IT. V58 bumps no interface, so `_liveinterfaces.py "
           "--seal` had zero interfaces to probe and fell back to the round's OWN module list -- "
           "which is the list that was wrong. A seal derived from the round can only ever confirm "
           "the round agrees with itself. Caught instead by re-running the failing read against "
           "mainnet after the deploy, which is the only check that was ever independent. "
           "\n\n"
           "AND THE EIGHT MUST GO AGAIN, which is the cost rather than an oversight. They were "
           "redeployed by V58 pinning the PRE-FIX RPS hash; redeploying RPS now makes every one "
           "of them stale a second time. A dot call resolves at the CALLER's deploy time, so the "
           "order within this round is load order -- RPS and AQP-DOM first, their callers after -- "
           "and the deploy chain already is that order. "
           "\n\n"
           "THE FIX ITSELF IS UNCHANGED from V58's README: `URC_ProjectedIndexAdvance` routes "
           "through `URC_MemberFarmWeight` instead of handing `UR_FVT-SEL|Swpair` to "
           "`URC_MemberLevel2Weight` inline, so a delegation member stops aborting the read with "
           "`No value found in table ouronet-ns.SWP_SWP|Pairs for key: |`. It is a crash on "
           "CustodiansVault and a silent partition error anywhere a farm mixes member kinds. "
           "`_delegationguard.py` is gate-fatal and was already green -- against the SOURCE, which "
           "is exactly why it said nothing about the round. "
           "\n\n"
           "`_roundseeds.py` is the answer to the real defect and is now gate-fatal: a round whose "
           "modules differ from the chain must CONTAIN those modules. It would have refused V58.",
    "interfaces": [],
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04b_RPSC.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/06_VCT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/07_MTX-AQP.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
    ],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None),
              ("2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v60-dsa-caps-fees-names"] = {
    "why": "THE DELEGATED-AGENCY ROUND: an Elite-tier fee floor, admission caps, an administrative "
           "name table, a dilution metric -- AND the repair of a LIVE defect the migration work "
           "uncovered. "
           "\n\n"
           "THREE INTERFACES ARE NEW. `DsaV9` (fee floor, caps, the admin setters, "
           "`UEV_DelegationPoolStamped`), `TalosStageTwo_ClientThreeV17` (two new agency-admin "
           "wrappers), `AcquisitionPoolBootV4` (Step 14's signature drops from 8 parameters to 5). "
           "The cascade is the four modules that name them plus DSP+, which names the Talos "
           "interface and changes in no other way. "
           "\n\n"
           "THE CASCADE THAT WAS NOT TAKEN, recorded because the near-miss is the lesson. The first "
           "draft put the new `DSA|AgencyAdmin` schema into `AcquisitionSchemasV10` beside its four "
           "siblings. That interface is LIVE, so it would have had to bump to V11 -- and the three "
           "live interfaces whose bodies name it (`AcquisitionScoresV14`, "
           "`AcquisitionRewardPerShareV15`, `AcquisitionVacateV12`) with it, taking all 16 modules "
           "of the AQP family. Worse, it would not have DEPLOYED: `04_RPS.pact` is 376,551 bytes of "
           "source against a 376,000-byte cap and only fits today because its interface is live and "
           "therefore stripped from the emitted transaction; un-stripping it emitted 378,633 bytes. "
           "The schema belongs in the DSA module instead -- NO interface names it, `UR_DSA-ADM|Row` "
           "is module-only, and StoicSyntax's interface object-return rule already said so. Four "
           "interface bumps and twelve module redeploys existed solely because of where one schema "
           "was written. See `08_DSA.pact` {3.2}. "
           "\n\n"
           "AND THE ROUND CARRIES A DATA REPAIR, which no generator can emit. Probed on chain 0 on "
           "2026-12-03: `CustodiansVault` has five agencies, and the FIRST one -- opened by AQP-BOOT "
           "Step 14, which hand-rolled the flow and passed the ordinary shared `CustodiansPool` -- "
           "has `delegation-fvt` BAR, `delegation-operator` BAR, `delegation-floor` 0.0 and NO "
           "`DSA|T|OperatorAgency` row. A 0.0 floor short-circuits `UEV_DelegationFloorOk` to true, "
           "so that operator's collateral was never locked; the absent row left "
           "`URC_DsaOperatorHasAgency` false, so the one-agency-per-operator gate did not hold for "
           "them. The four agencies opened through `CC_IssueAgency` are all correct. Step 14 now "
           "composes `CC_IssueAgency` and Step 13 no longer makes a shared pool, which stops the "
           "next one; the backfill transaction fixes the existing one, because code cannot reach "
           "backwards.",
    "interfaces": ["DsaV9", "TalosStageTwo_ClientThreeV17", "AcquisitionPoolBootV4"],
    # `also` AND NOT `extra` FOR IGNIS, AND THE SIMULATOR IS WHY. `extra` entries are APPENDED;
    # `also` entries widen the keep-set and are then placed in CANONICAL DEPLOY-CHAIN ORDER.
    # IGNIS was in `extra`, so it landed in transaction 04 -- AFTER AQP-DSA in 01 -- and
    # AQP-DSA FAILED TO LOAD:
    #
    #     Key "set-agency-admin" not found in object: {...}   at UC_IgnisDeter
    #
    # `GAS|SET-AGENCY-ADMIN` is a `defconst`, so it evaluates AT MODULE LOAD and reaches into
    # IGNIS's `IG|DETER` for a key only the NEW IGNIS carries. This was NOT the harmless
    # "call the setter too early" window it was first written up as -- the whole transaction
    # aborts, and transactions 02-05 never run. `_livesandbox.py` caught it by replaying the
    # round on a virtual chain built from LIVE source; nothing offline could have, because the
    # gate loads the tree in genesis order where IGNIS is always already there.
    #
    # The rule this encodes: a module in a deploy chain belongs in `also`, and `extra` is only
    # for modules in NO chain (here, the AppRead). A deploy-ORDER dependency is invisible to
    # the interface cascade, which is why it has to come from the chain's own ordering.
    "also": [
        "1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        "1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact",
    ],
    "new": [],
    # ONLY the two modules the interface cascade does NOT already pull in. `04_AQP-BOOT.pact`
    # and `03_DSP+.pact` were listed here too in the first cut and were planned TWICE -- they
    # name the bumped interfaces, so the cascade already carries them, and `extra` is not
    # deduplicated against it. The emitted round had AQP-BOOT in transactions 03 AND 05 and
    # DSP+ in 04 AND 06. Harmless on chain (the second deploy is a no-op upgrade) but it cost
    # two transactions and a seventh-power size charge for nothing.
    # AQP-INFO IS BACK IN `extra` AND HAS TO BE. Moving it to `also` alongside IGNIS dropped it
    # from the round ENTIRELY -- `also` widens the keep-set, but a file still has to appear in
    # some loader block to be PLACED, and like the AppReads this one appears in none. Appending
    # is correct for it anyway: it is a reader that depends on AQP-DSA, which is now first.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None),
              # O-UI-FIFTEEN IS HERE BECAUSE IT IS A LIVE CONSUMER, and it was very nearly
              # missed. It is an AppRead, so it sits in NO deploy chain -- the bundler's own
              # coverage report called it "NEITHER PLANNED NOR EXCLUDED" -- and an interface
              # cascade computed from the deploy chain therefore cannot see it. But it IS
              # deployed (hash sASn3E0j..., interface OUiFifteenV2) and its live code holds
              # a DsaV8-typed modref bound to AQP-DSA. V60 makes AQP-DSA implement DsaV9 and
              # DROP DsaV8, so that modref stops binding and every DSA read in the agency
              # panel aborts. (Spelled without the brace syntax on purpose: `_generatormodrefs.py`
              # scans generators for superseded `module{...}` literals, because a generator that
              # names an old interface regenerates its artefact back to it -- and it cannot tell
              # a literal in prose from one in a template. Rewording is cheaper than an
              # exemption entry, and leaves the check with nothing to waive.)
              #
              # FOUND BY PROBING THE CHAIN, not by reading the tree: all 103 live modules were
              # asked whether their deployed source names DsaV8, TalosStageTwo_ClientThreeV16 or
              # AcquisitionPoolBootV3. Five do -- AQP-DSA, TS02-C3, AQP-BOOT, DSP and this one --
              # and the first four were already in the round. That probe is the check
              # `_roundseeds.py` was meant to be and is not (it was withdrawn for false
              # positives), so until something replaces it this is a MANUAL step for any round
              # that retires an interface. `--diff` could not have found it either: an AppRead
              # that only renames a modref changes no function shape.
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v62-evict-paging"] = {
    "why": "TWO UNRELATED THINGS, FOLDED DELIBERATELY: the windowed eviction reader, and the "
           "OURO emission fix that unblocks a STUCK mainnet cronoton. The emission half is the "
           "urgent one -- `AA_OuroMinterStageTwoFullFlow` has been failing since day 1 genesis "
           "and no OURO has been distributed. "
           "\n\n"
           "THE EMISSION BUG: `UDC_EmissionLegs` built its five inject targets by calling "
           "`U|DALOS::UDC_Makeid` on the vault NAMES -- an id GENERATOR used as a RESOLVER. "
           "makeid mints an id from the CURRENT block's prev-hash, so the legs pointed at vaults "
           "that do not exist and every fire died on `\"Reward link row must exist\"` "
           "(AQP-FVT::UEV_InjectContext), rolling the atomic flow back. Proven on chain 0: all "
           "five REAL (id, token) pairs return TRUE from `RPS::URC_FvtRpsGlobalRowExists`, and "
           "the makeid id of that block -- `CustodiansVault-Sye0BqEX5n_N` -- returns FALSE. "
           "Nothing is corrupted and no backfill is needed: last-minted is 0, so the first good "
           "fire mints day 1 cleanly. The five ids now come from ONE `DH|FVT-*` block that also "
           "replaced the duplicate `IGNIS-DIST|*` and `VESTA-MINT|*` copies of the same strings. "
           "\n\n"
           "THE EVICTION READ STOPS BEING ONE WHOLE-SURFACE SCAN. `URHC_BuildEvictPlans` returns "
           "every leg an FVT owes in ONE gas-metered read, and at enough stakers no single call "
           "completes. This adds a bounded, resumable window beside it. ADDITIVE -- nothing is "
           "deleted until the khronoton planner and OuronetUI are cut over. "
           "\n\n"
           "THE DATA SHAPE WAS MEASURED, NOT ASSUMED, and it is not what the brief guessed. "
           "`URHC_BuildEvictPlans` is a CARTESIAN PRODUCT -- present-users x score-entity-plans x "
           "lanes -- every pair pushed through `URC_LiveClaimable` and only THEN filtered to "
           "claimable > 0. Measured on chain 2026-12-04: "
           "\n\n"
           "    OuroLpFarm       27 users x  4 slots = 108 candidates -> 22 legs  5,016,497 gas \n"
           "    CustodiansVault  16 users x 10 slots = 160 candidates ->  3 legs  7,685,424 gas \n"
           "    URH_FvtPresentUsers 40,098 + URHC_BuildInjectScorePlans 80,102 = the 'scans', 2% \n"
           "\n"
           "Subtract the ~120,000 of fixed selects and both divide out at ~46,000 gas PER "
           "CANDIDATE. So the enumerable unit is the CANDIDATE TRIPLE, not the staker and not the "
           "leg -- and CustodiansVault returns THREE legs while costing MORE than OuroLpFarm's "
           "twenty-two, because its candidate product is larger. A scheme that windows over LEGS "
           "windows over the output of the very thing it is trying to bound. "
           "\n\n"
           "WHAT SHIPS: `UC_EvictSlots` (pure, the slot axis), `URHC_EvictCandidateCount` "
           "(|users| x |slots|, ~120,000 gas on any size FVT) and `URHC_EvictPage(fvt-id, slot, "
           "after-user, limit)` -> {legs, next-slot, next-after-user, done, scanned}. A page "
           "costs 120,000 + min(limit, users-left-in-slot) x ~46,000; limit 25 is ~1.3M. "
           "\n\n"
           "KEYSET, NOT OFFSET: `after-user` resumes BY VALUE over sorted users, so a staker "
           "entering or leaving between pages cannot shift a window into skipping or repeating "
           "anybody. ONE SLOT PER PAGE, because a slot boundary is where pool-id changes and "
           "stopping there keeps the cursor two plain values rather than a nested position. "
           "\n\n"
           "`AcquisitionRewardEvictionV3 -> V4` because the interface is LIVE and gained three "
           "members. NO interface names it, so the cascade is exactly the three modules that do.",
    "interfaces": ["AcquisitionRewardEvictionV4"],
    # DSP RIDES ALONG, and it is an unrelated fix folded in rather than a cascade. It names
    # `TalosStageTwo_ClientThreeV17`, which is LIVE and now pinned, so the interface is stripped
    # and only the module ships.
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
        "1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact",
        "2_CITIZEN/Stage_Z/03_DSP+.pact",
        # AQP-FVT IS DELIBERATELY *NOT* HERE, and it was for one cut. The emission fixture
        # needed a new bootstrap door (`REPL_BootstrapLane` in 05_FVT.pact) to stand the five
        # LIVE vault ids up in a sandbox, so the module was added -- and the emitted file then
        # contained no trace of it. `strip_repl()` removes every `REPL_*` defun, interface
        # declaration and module body alike, so a REPL-only helper NEVER reaches mainnet and
        # the module's deployed bytes do not change by adding one. Shipping AQP-FVT would have
        # been a 330 KB transaction that deploys the module it already has.
    ],
    "new": [],
    # AQP-INFO is in NO deploy chain, so `also` cannot place it -- the lesson V60 learned the
    # hard way when moving it to `also` dropped it from the round entirely.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v63-lp-farm-join"] = {
    "why": "REGISTER AN LP TO A FARM, AS FOUR CHAINED TRANSACTIONS SENT FROM THE UI. Every "
           "liquidity pool holding OURO is eligible to generate a Score addable to OuroLpFarm; "
           "every pool holding SSTOA, to SilverStoaLpFarm. The pool manager presses one button "
           "and the UI sends: 1] issue the Score/triplet that matches the farm's latched "
           "template, 2] create the AQP pool the LP stakes into, 3] add the Score to that Pool, "
           "4] submit the Score to the FVT, which creates `pending` for the farm owner to "
           "accept. "
           "\n\n"
           "NOT ONE FUSED FUNCTION, deliberately and on the owner's ruling: the size charge is "
           "seventh-power and the gas is better split across four small transactions than "
           "merged into one. What IS fused is step 1 -- `AQP-FVT::C_IssueScoreFromLatchedTemplate` "
           "-- because a Score that matches a latched template is not one write. It is up to "
           "three issuances, up to three boost-class links, two boost links, up to three "
           "deb-boost enables and a triplet bundle, and making the UI chain THOSE is exactly "
           "the knowledge barrier this feature exists to remove: the pool owner should not have "
           "to know what kind of score the farm will accept. "
           "\n\n"
           "ONE IGNIS COLLECT, SUMMED, NOT A TALOS AGGREGATOR. The function returns a single "
           "`OutputCumulator` that is the concatenation of every leg it performs, so the Talos "
           "wrapper collects once. That is why it lives in `05_FVT.pact` and not in "
           "`02_SCORE.pact`: it must READ the farm template, and SCORE deploys BEFORE FVT, so "
           "SCORE cannot see a farm. AQP-SCORE therefore gained five FORWARD primitives for FVT "
           "to drive -- `XE_IssueLiquidityScore`, `XE_CreateBoostClassLink`, `XE_CreateBoostLink`, "
           "`XE_EnableDebBoost`, `XE_IssueTriplet` -- each acquiring the same capability as its "
           "`C_` sibling and returning its cumulator WITHOUT collecting. 24 `XE_` members "
           "becomes 34; `AcquisitionScoresV14 -> V15`. "
           "\n\n"
           "TWO BODIES OF WORK, AND THE SECOND ONE IS A LIVE MONEY BUG. "
           "\n\n"
           "1] PER-LANE SOLVENCY. On 2026-12-05 `OuroLpFarm|OURO` was found at "
           "`available-rewards = -156.499164994671775788496640` -- a NEGATIVE pot -- having paid "
           "out 191.686907837766101012401524 OURO more than was ever injected into it. Every AQP "
           "reward pool lives in ONE shared smart account (`AQP|SC_NAME`), so the excess came out "
           "of CustodiansVault's and CompanySharesTreasury's OURO, and the only thing that ever "
           "refused was the DPTF debit on that shared account -- four days later, in an unrelated "
           "FVT, as `dispo capabilities exceeded`. 23 of 25 legs had already been overpaid. A "
           "full audit of all 14 FVTs x 30 lanes found exactly ONE insolvent lane and the global "
           "books balancing to the last of 24 decimals: nothing leaked, one lane ate its "
           "siblings. "
           "\n\n"
           "`UC_CapToPot` makes `available-rewards` a HARD CAP, applied inside "
           "`URC_CollectClaimableRewards` -- the one function both the token move (PHASE 1) and "
           "the book move (PHASE 5) call, so they cannot disagree. It UNDER-PAYS rather than "
           "aborting, and `URC_CollectShortfall` writes the unpaid remainder back to `pending` "
           "instead of 0, so a short lane DEFERS a claim rather than cancelling it -- a cap that "
           "protected the pot by robbing the holder would be a worse bug than the one it fixes. "
           "The shortfall is BOUND BEFORE ANY WRITE AND THREADED, because PHASE 5 runs first and "
           "decrements the pot: re-derived afterwards it reads own 100 - pot 0 = 100 and credits "
           "pending 100 on top of the 60 just paid, inventing 60. "
           "\n\n"
           "THE ORIGINATING LINE WAS NEVER FOUND, and the fix is defence in depth rather than a "
           "patch, deliberately. Every scenario reproducible against current code conserves "
           "exactly -- `REPL/modules/RPS-SOLVENCY.repl` <<SOLV-1>>..<<SOLV-19>>: a staker "
           "arriving after a lane has accrued, a weight growing mid-accrual, drain by collect, "
           "drain by evict, the MULTIPLET_BASE coil ladder, and the cap's own boundaries. That "
           "lane's history spans seven RPS/FVT rounds in two weeks, one of which (V58) shipped "
           "NEITHER of the two modules it existed to change. "
           "\n\n"
           "THE SUITE HAD THE ASSERTION AND IT WAS ONE-SIDED. "
           "`[6.4]_AQP-TRIPLET-COLLECT` read `(< ar-left 0.05)` -- TRUE for -156.5. Written to "
           "prove the pot DRAINED, blind to it going negative. 8,387 assertions passed over that "
           "lane. It is two-sided now, and `REPL/tools/_lanesolvency.py` audits the live chain. "
           "\n\n"
           "`A_RepairLanePot` IS THE REPAIR, and the primitive the system lacked: there was NO "
           "way to credit a lane's book without also advancing the index (an inject raises pot "
           "AND claims by the same amount, so it funds a lane and cannot repair one). The owner "
           "has already sent 191.686907837766101012401524 OURO into `AQP|SC_NAME`; after this "
           "round, set `OuroLpFarm|OURO` to +35.187742843094325223904884 -- the outstanding "
           "claims -- at which point Sum(books) == custody exactly and the two stuck legs pay. "
           "RUN THE REPAIR BEFORE ANYTHING ELSE TOUCHES THAT LANE: `UC_CapToPot` funds nothing "
           "from a negative pot, so the cap would otherwise strand it. "
           "\n\n"
           "2] WE SHIP PACT CODE, NOT COMMENTS (owner ruling, 2026-12-05). `_deploybundle` now "
           "strips `;;` comments at EMIT time; the repo keeps every one of them. 7,583,419 source "
           "bytes -> 6,237,329 emitted, 17.8% gone, and the from-scratch chain falls from 28 "
           "transactions to 23. `@doc` strings are untouched -- they are code, they reach "
           "`describe-module`, and they are the on-chain documentation surface. "
           "\n\n"
           "IT WAS FORCED BY A CEILING, NOT CHOSEN FOR TIDINESS. Bumping "
           "AcquisitionRewardPerShare V15 -> V16 UN-STRIPS the interface body from RPS's "
           "transaction -- 19,619 bytes that had been free -- taking it to 384 KB and "
           "2,004,509 gas against a 2,000,000 limit. REJECTED. Stripping takes the same "
           "transaction to 328,962 B and 844,151 gas. The alternative was splitting interface and "
           "module across two transactions, which buys headroom for one file once; this buys it "
           "for every transaction forever. "
           "\n\n"
           "THE STRIPPER IS STRING-AWARE AND THAT IS THE WHOLE RISK. A `;` inside a Pact string "
           "is DATA -- 1,178 string literals in the tree contain one, overwhelmingly inside "
           "multi-line `@doc`s. A line-oriented stripper truncates every one. Verified across all "
           "111 `.pact` files by comparing paren-depth-at-EOF and top-level form count before and "
           "after: 0 differ. The 57 live-interface pins were re-based onto the STRIPPED block, "
           "which is what `strip_live_interfaces` always claimed to hash (`the block AS EMITTED`) "
           "and makes the pin comment-insensitive -- a comment edit should never read as an "
           "interface change. Re-pinning was gated on the chain probe reporting signatures "
           "unchanged for all 57. "
           "\n\n"
           "3] THE LP-TO-FARM JOIN, and the table it no longer needs. "
           "\n\n"
           "LATCHING NOW LATCHES THE WHOLE SCORE. `FVT|FarmTemplate` snapshots seven fields and "
           "NOT ONE names a boost class, so a score built to match a farm's template matched on "
           "admission while carrying no boost at all. Measured: `OuroLpFarm` is the TRIPLET farm "
           "(Bronze/Silver/GoldenSnakePower, three DISTINCT anchor classes over the Snake Bunnies "
           "NFT, silver the hub) and `SilverStoaLpFarm` is the single-score one -- the opposite "
           "of what an earlier draft of this entry said. "
           "\n\n"
           "THE FIRST CUT SNAPSHOTTED THAT WIRING INTO A NEW TABLE. Owner, on reading the round: "
           "*\"we dont need a new table for this ... only a single new field in the fvt "
           "properties\"* -- and `FVT|FarmTemplate.exemplar-id` ALREADY WAS that field. "
           "`URC_FarmTemplateBoostShape` now derives the rung wiring live off the exemplar. The "
           "table, its create-table transaction and its `_livetables` queue entry are all gone, "
           "AND both live farms became buildable with no re-latch -- under the table design they "
           "read as NOT BUILDABLE until their owners re-latched. The ADMISSION snapshot stays a "
           "snapshot, deliberately: an exemplar owner must not be able to move what the farm "
           "admits by editing their own score. Construction is the opposite case -- what it "
           "builds is checked against that snapshot anyway, so reading live is self-correcting. "
           "\n\n"
                      "RESUME IS DERIVED FROM CHAIN STATE, NEVER TRACKED, which is what makes the chain "
           "interruptible. `O-UI-FOURTEEN::URC_14|LpFarmJoinProgress(account, fvt-id, lp-id)` "
           "answers step 0..4 by asking: does this account OWN a score fitting the farm's "
           "latched template; does it own a pool over THIS LP; is that score linked to that "
           "pool; is the pair registered to the FVT. `OUiFourteenV2 -> V3` for that one member; "
           "the module is in no deploy chain and ships as `extra`. "
           "\n\n"
           "THE PROBE WAS WRONG THREE TIMES AND EACH WAS CAUGHT BY A MEASUREMENT, not by review. "
           "Step 1 first used `URH_14|MyScoreEntities` -- which is every score an account holds a "
           "POSITION in, and a freshly issued score has no position, so step 1 could never be "
           "detected (measured: Emma OWNED a built score and the reader returned 0 rows); now "
           "`URH_14|AllScoreEntities` filtered by `owner`. Step 4 was computed from the unscoped "
           "winner, so a brand-new LP reported DONE because ANHD happened to be admitted to the "
           "same farm through a different pool (`LFJ-3`); now gated on the (score, pool) pair "
           "being LP-scoped. Step 2 tested `a pool exists over this LP` rather than `this "
           "account has one`, so a stranger's pool counted (`2P-R1c`); now resolved through the "
           "LP's swap-pair owner, because class-0 pool ownership is never stored on the pool row. "
           "\n\n"
           "A FIFTH ADMISSION PRECONDITION WAS DISCOVERED AND IS NOT FIXED HERE, because it is "
           "not a defect. `URC_ResolveScoreEntityGhostWeight` reads `SWP::UR_StoaValue`, so a "
           "farm will not admit an LP score whose pair is unprovisioned -- of every pair ANHD "
           "owns, only `W|DLK-OURO-DWK` is valued. The UI must say so before it offers the "
           "button; the contract is right to refuse. "
           "\n\n"
           "ONE NEW TALOS ENTRYPOINT, and its price is the SUM of its parts rather than a new "
           "key: `AQP-FVT|C_IssueScoreFromLatchedTemplate` collects once over the concatenated "
           "cumulators of the legs it drives, every one of which already has an op-key. 480 "
           "Talos client functions becomes 481.",
    "interfaces": ["AcquisitionScoresV15", "AcquisitionFarmsVaultsTreasuriesV12",
                   "TalosStageTwo_ClientThreeV18", "OUiFourteenV3"],
    "also": [],
    # `new` IS FOR NEW MODULES, and there is none -- every module here is live. The ONE new
    # TABLE (`AQP-FVT.FVT|T|FarmTemplateBoost`) takes the separate-file repair instead, for the
    # reason `_livetables.py`'s SHIPPING queue states in full: `NEW_MODULES` is per-MODULE, so
    # using it would un-suppress AQP-FVT's other create-tables and abort the transaction on the
    # first one that already exists.
    "new": [],
    # THREE MODULES IN NO DEPLOY CHAIN, each of which MUST ship because it names a bumped
    # interface. AQP-INFO reads across the whole AQP family and is anchored after Talos (it
    # calls TS02-C3 by DIRECT module reference, which resolves at DEPLOY time); the two
    # AppReads reference only already-placed modules, so `None` is correct for them.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v64-inject-denominator"] = {
    "why": "THE INJECT DIVISOR AND THE CLAIM BASIS CAME FROM DIFFERENT SETS. An injection is "
           "split `index advance = amount / DENOMINATOR` and each holder is paid "
           "`weight x index advance`, so DENOMINATOR must be the SUM OF THE WEIGHTS THAT WILL "
           "CLAIM. Nothing enforced it, and on 2026-12-05 it was measured false on 4 of 7 live "
           "vault/treasuries: "
           "\n\n"
           "    BloodshedTreasury      divisor 92,764,411  claimable 15,702,764  -> 0.1693 \n"
           "    CompanySharesTreasury  divisor    356,000  claimable    127,500  -> 0.3581 \n"
           "    SnakesTreasury         divisor  1,014,105  claimable    470,920  -> 0.4644 \n"
           "    SubsidiaryTreasury     divisor    142,633  claimable     77,792  -> 0.5454 \n"
           "\n"
           "83% OF EVERY INJECTION INTO BLOODSHEDTREASURY WAS STRANDED ON ARRIVAL -- physically "
           "in the pot, on the books, unreachable by any claim formula. Predicted from those "
           "ratios and then confirmed against a live 10 OURO inject into each lane: "
           "10 x 0.3581 = 3.581 against a measured 3.581461, and 10 x 0.4644 = 4.644 against "
           "4.643701. Six decimals, derived before the measurement was taken. "
           "\n\n"
           "THE CAUSE IS A DELTA-MAINTAINED MIRROR. `UR_FVT|TotalDebScore` is a running total "
           "updated +x/-x as weight moves and never recomputed, so any path that changes weight "
           "without applying its delta leaves it permanently wrong. "
           "\n\n"
           "THE FARM BRANCH HAD THE SAME DISEASE AND WAS ALREADY HALF-CURED, which is the part "
           "worth knowing. `UR_FVT|TotalGhostTvlWeight` is equally drifted -- OuroLpFarm reads "
           "2,356,872 against a fresh 5,104,688 -- but inject already bypassed it via "
           "`URC_FarmInjectDenominatorFresh` (*\"No cache, no sync -- the value is "
           "base-dependent so it must be read at inject\"*). The lesson had been learned on one "
           "branch and never carried to the other, and this function still handed the stale "
           "cache to anyone who called it on a farm. BOTH branches read fresh now. "
           "\n\n"
           "NO INTERFACE CHANGE AND NO NEW FUNCTION, because the justification for the "
           "point-read was STALE. The @doc said the mirror was required since the function is "
           "`defcap-safe (UEV_InjectContext)`. It has exactly THREE callers -- "
           "`URC_ProjectedIndexAdvance`, `XI_DistributeInjectAmount` and AQP-FVT's facade -- and "
           "NONE is a defcap. `UEV_InjectContext` does not call it at all. A scan is therefore "
           "permitted, on the same argument `URC_FarmInjectDenominatorFresh` already makes for "
           "itself: inject is an infrequent, bounded operator path. "
           "\n\n"
           "DIRECTION IS WHY V63's CAP DID NOT CATCH THIS, and the pairing is the lesson. A "
           "divisor reading too LOW over-credits -- insolvency, which is what cost 191 OURO on "
           "OuroLpFarm and what `UC_CapToPot` now refuses. A divisor reading too HIGH "
           "under-credits -- rewards strand, nothing ever bounces, and `_lanesolvency.py` "
           "reported those four lanes as HEALTHY because stranding inflates `available`. The "
           "audit asked `owed <= available` and could only ever see one of the two signs. It now "
           "checks the divisor against the claim basis directly, and <<SOLV-20>> asserts the "
           "same equality across every FVT in the fixture. "
           "\n\n"
           "THIS IS NOT THE OURO-LP-FARM CULPRIT. That lane is class 0, uses the fresh farm "
           "denominator, and never touched this mirror. Same defect FAMILY -- divisor and claim "
           "basis derived from different sets -- different instance. The farm-side cause remains "
           "unidentified; its damage is bounded by V63's cap.",
    "interfaces": [],
    "also": ["1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact"],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-11-v51-ignis-distributor"]["excluded"]),
}

ROUNDS["2026-12-v65-dotpin-repair"] = {
    "why": "ZERO COMMENTS AND ZERO DOT CALLS. Owner ruling 2026-12-05: \"v65 is a multideploy stage that 1) deploys ALL existing ouronet-ns modules anew with zero comments 2) fixes all the fucking dot calls.\" Both are done and both are measured. "
           "\n\n"
           "DOT CALLS: 534 -> 0. A dot call is a QUALIFIED NAME REFERENCE -- Pact resolves it at the CALLER's deploy time and copies the callee's dependency closure, hash included, into the caller. Measured cost, identical one-line caller against a callee grown 5 -> 120 functions: 677 -> 11,147 gas with a dot, flat 294 -> 296 with a modref. That is the 38x the owner hit when Pact 5 launched and deploys went to 300k against Kadena's 150k. The hash half took mainnet down on this same day: PureV64 shipped 04_RPS.pact alone and the seven modules that dot-called it kept running pinned copies, aborting with hash not blessed -- staking and all thirteen evictor steps. "
           "\n\n"
           "47 DEAD FACADES DELETED rather than converted. 05_FVT.pact carried 63 one-line wrappers whose whole body was (RPS.SameName args); 47 had no caller anywhere in the tree. They existed so an outside reader could spell it AQP-FVT.Fn instead of RPS.Fn, which it never needed. Converting them would have meant adding ~47 interface declarations TO KEEP DEAD CODE CALLABLE. "
           "\n\n"
           "COMMENTS: @doc is now stripped at emit alongside ;;. @doc was 24.4% of the sovereign MODULE bytes reaching the chain -- 1,181 KB of 4,843 KB -- and the size charge is SEVENTH POWER, so removing a quarter of the bytes removes ~86% of it. Tree payload 6,085 KB -> 4,388 KB; the from-scratch chain 24 transactions -> 17. Interfaces are deliberately NOT stripped: a deployed interface can never be upgraded, so its bytes are frozen and stripping one would fire a false has CHANGED that no re-pin could honestly fix. "
           "\n\n"
           "WHY EVERY MODULE SHIPS: 19 interfaces bump, OuronetDalosV3 -> V4 alone is named by 216 files. A modref typed module{OuronetDalosV4} cannot bind to a module that now implements V4, so the cascade is not optional. Scoping is BY the bumped interfaces below, which is what selects the tree rather than a hand-kept list that could omit one. "
           "\n\n"
           "_dotpin.py IS NOW ZERO-TOLERANCE. It used to carry a registry of dot edges annotated \"listed to be seen, not to be fixed\", with --check failing only on an UNREGISTERED edge -- an allow-list that excused all 534 by writing them down. The registry is empty and --check fails on any dot edge in module source.",
    "interfaces": [
        "AcquisitionRewardPerShareV17",
        "AcquisitionFarmsVaultsTreasuriesV13",
        "AcquisitionVacateV13",
        "AcquisitionRewardCostsV5",
        "DsaV10",
        "AcquisitionScoresV16",
        "AcquisitionRewardEvictionV5",
        "AcquisitionPoolsV6",
        "OuronetDalosV4",
        "DpdcCreateV4",
        "DpdcManagementV4",
        "EquityV7",
        "DemiourgosPactOrtoFungibleV4",
        "DpdcV4",
        "TalosStageTwo_ClientOneV7",
        "TalosStageTwo_ClientTwoV4",
        "DemiourgosPactTrueFungibleV5",
        "KBunniesV1",
        "StoicIcoV1",
    ],
    "also": [],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": {
        # CARRIED FORWARD VERBATIM from PureV64. Owner decisions about what is not live,
        # mint-only, archived or held back -- not scoping accidents. This round selects BY
        # bumped interface, which reaches EVERYTHING, so without this map it would ship an
        # archived module and five finished minters.
        '1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact':
            'ARCHIVE MODE (owner, 2026-09-21) -- never redeployed. Its surviving readers still name'
            'bumped interfaces, so the scoping selects it; this line is what keeps it out.',
        '2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact':
            'STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live.',
        '2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact':
            'MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;'
            'the mint has happened, so it is not needed in normal operation. KEPT because it is the only'
            'bulk-modification path for that collection if one is ever needed. Needs a REFACTOR to the'
            'current interfaces before any redeploy, and a LIVE COMPARISON first -- the live module may'
            'differ from this source. Excluded until both are done.',
        '2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact':
            'MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;'
            'the mint has happened, so it is not needed in normal operation. KEPT because it is the only'
            'bulk-modification path for that collection if one is ever needed. Needs a REFACTOR to the'
            'current interfaces before any redeploy, and a LIVE COMPARISON first -- the live module may'
            'differ from this source. Excluded until both are done.',
        '2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact':
            'MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;'
            'the mint has happened, so it is not needed in normal operation. KEPT because it is the only'
            'bulk-modification path for that collection if one is ever needed. Needs a REFACTOR to the'
            'current interfaces before any redeploy, and a LIVE COMPARISON first -- the live module may'
            'differ from this source. Excluded until both are done.',
        '2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact':
            'MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;'
            'the mint has happened, so it is not needed in normal operation. KEPT because it is the only'
            'bulk-modification path for that collection if one is ever needed. Needs a REFACTOR to the'
            'current interfaces before any redeploy, and a LIVE COMPARISON first -- the live module may'
            'differ from this source. Excluded until both are done.',
        '2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact':
            'MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;'
            'the mint has happened, so it is not needed in normal operation. KEPT because it is the only'
            'bulk-modification path for that collection if one is ever needed. Needs a REFACTOR to the'
            'current interfaces before any redeploy, and a LIVE COMPARISON first -- the live module may'
            'differ from this source. Excluded until both are done.',
        '2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact':
            'MINT-ONLY, JOB DONE (owner, 2026-09-21).',
        '2_CITIZEN/Stage_Z/01_DPL-UR.pact':
            'READS-ONLY deployer module, BLOCKED ON A LIVE READ (owner, 2026-09-21).',
        '2_CITIZEN/Stage_Z/02_EXPLORER.pact':
            'WORK IN PROGRESS, read-only (owner, 2026-09-21).',
        '2_CITIZEN/Stage_Z/AppReads/00_Ids.pact':
            'ENTITY-ID REGISTRY, NOT YET IN A ROUND (2026-09-24).',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact':
            'HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact':
            'HELD BACK with the rest of the folder.',
        '2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact':
            'LIVE as OUiThirteenV1, but in NO DEPLOY CHAIN -- deployed by hand.',
        '2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact':
            'APPREADS, Pythia entity 1 -- shipped by PureV2/19, in no deploy chain.',
    },
}

DEFAULT_ROUND = "2026-09-full"


def chain_pacts():
    """Every module the deploy chain loads -- the `all_modules` round's keep-set."""
    return {x for b in parse_chain() for x in b["pacts"]}


def tree_pacts():
    """Every .pact in the tree, so the round can be checked for COVERAGE and not just order."""
    out = set()
    for top in ("1_SOVEREIGN", "2_CITIZEN"):
        for d, _, fs in os.walk(os.path.join(ROOT, top)):
            if os.sep + "Audit" in d + os.sep:
                continue
            for f in fs:
                if f.endswith(".pact"):
                    out.add(os.path.normpath(os.path.join(d, f)))
    return out


def report_coverage(rnd, planned):
    """Anything in the tree this round neither ships nor explains. Loud, by design.

    The 2026-09-aqp round shipped 53 of 94 tree modules and said nothing about the other 41,
    because its only question was "does this module NAME a bumped interface?". Absence was
    indistinguishable from omission, and 01_DALOS.pact -- which declares OuronetPolicyV2 -- sat in
    the gap. This asks the other question: is every module in the tree accounted for?
    """
    excluded = {os.path.normpath(os.path.join(ROOT, k)): v
                for k, v in (rnd.get("excluded") or {}).items()}
    chain = chain_pacts()
    unaccounted = sorted(tree_pacts() - planned - set(excluded))
    if excluded:
        print(f"\n  excluded by the round, with reasons ({len(excluded)}):")
        for p in sorted(excluded):
            print(f"     {os.path.relpath(p, ROOT)}\n         -- {excluded[p]}")
    if unaccounted:
        print(f"\n  !! {len(unaccounted)} tree module(s) NEITHER PLANNED NOR EXCLUDED:")
        for p in unaccounted:
            why = "in no deploy chain" if p not in chain else "in the chain but not planned"
            print(f"     {os.path.relpath(p, ROOT)}   ({why})")
        print("  !! Add each to the round, or to its `excluded` map with a reason. An absent")
        print("  !! module is indistinguishable from a forgotten one.\n")
        # CENSUS, NOT A DEPLOY LIST -- and merging the two put a FALSE INSTRUCTION in every
        # round manifest. These are tree files neither planned nor excluded; for a SCOPED round
        # that is the normal case (PureV28 leaves out 21 modules that name no bumped interface
        # and are byte-identical to the last checkpoint). They were being appended to `ORPHANS`,
        # which the manifest prints under "Modules that MUST redeploy but are in no deploy
        # chain" -- so V28's manifest told the operator that 26 files, including every Stage-1
        # utility and `01_DALOS.pact`, had to be hunted down and deployed by hand. None of them
        # do. The genuine must-redeploy set is `orphan` below (`keep - planned`), and for V28 it
        # is EMPTY.
        CENSUS.extend(unaccounted)
    else:
        print("\n  tree coverage: every .pact is planned or explicitly excluded.")



ROUNDS["2026-12-v66-agency-name-stem"] = {
    "why": "ONE FUNCTION, ONE MODULE, AND IT MAKES A SETTING THAT ALREADY WORKED VISIBLE. `AQP-DSA.URC_AgencyDisplayName` resolves an agency's name through three layers -- the VAULT OWNER's `admin-name`, then the OPERATOR's `display-name`, then the triplet's rung stem -- and it answered BAR for the third, leaving the stem to the caller. \\n\\nTHAT MADE THE FIRST TWO LAYERS UNREACHABLE IN PRACTICE. BAR is the answer for nearly every agency, so no client could tell \"no name is set\" from \"this reader does not answer that\", and every one derived the stem unconditionally without ever calling it. A vault owner's rename was therefore stored correctly and displayed NOWHERE. Measured on mainnet 2026-12-05: CustodiansVault's `AProfitableStakeTheLowestFeeEver` carries `admin-name: \"MythicUnicorn\"`, set by its owner, and every surface showed the stem. \\n\\nOWNER RULING, 2026-12-05: \"the pact code had to be made to return the original name if no admin name is set.\" It now derives the stem itself and ALWAYS answers a name, so a client needs no fallback and cannot have one that diverges. The docstring's old argument -- that deriving on chain would create a SECOND definition of the stem -- was backwards: leaving it to the caller is what guaranteed one definition PER CLIENT. \\n\\nTHE DERIVATION: split the entity id on `|`, drop the `T` marker, take each rung's segment before its FIRST `-` (so a suffix containing dashes, `..-PV-YYaQGt-UF`, is harmless), and return the LONGEST COMMON PREFIX. A single score needs no branch -- the one-element fold is the identity. Three unrelated rungs have no stem, and the ENTITY ID is returned rather than a guess, because a label matching nothing a user can search for is worse than an ugly one. \\n\\nINLINE, WITH NO NEW `defun`, AND THAT IS WHY THIS ROUND IS ONE TRANSACTION. A named `UC_` would belong on the interface by the repo's default rule; `DsaV10` is LIVE, so declaring it means `DsaV11` and redeploying its four consumers (`09_AQP-INFO`, `04_TS02-C3`, `04_AQP-BOOT`, `15_O-UI-FIFTEEN`) to publish a helper with exactly one caller, forever. The signature is unchanged, so nothing else moves. CONFIRMED by diffing the DEPLOYED module against the repo: identical `defun`/`defcap` name sets, only the body differs -- `_livemodules.py --diff` shows nothing here because it compares SHAPES. \\n\\nVERIFIED BEFORE IT WAS WRITTEN, against mainnet, all five shapes: triplet -> stem, single score -> stem, dashed suffix -> stem, three unrelated rungs -> the id, empty -> empty. Pinned in `Kursan/dsa-v60-tests.repl` as `<<V60-03>>` A-NAME-2/2a/2b/2c. The assertion that had to CHANGE is the evidence for the whole round: it read `expect \"nothing set -> BAR, the caller derives the stem\"` -- it pinned the broken contract and described the breakage as the design, which is why no test ever caught this.",
    "interfaces": [],
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact"
    ],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": {
        "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact": "ARCHIVE MODE (owner, 2026-09-21) -- never redeployed. Its surviving readers still namebumped interfaces, so the scoping selects it; this line is what keeps it out.",
        "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact": "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live.",
        "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/01_DPL-UR.pact": "READS-ONLY deployer module, BLOCKED ON A LIVE READ (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/02_EXPLORER.pact": "WORK IN PROGRESS, read-only (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/AppReads/00_Ids.pact": "ENTITY-ID REGISTRY, NOT YET IN A ROUND (2026-09-24).",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact": "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact": "LIVE as OUiThirteenV1, but in NO DEPLOY CHAIN -- deployed by hand.",
        "2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact": "APPREADS, Pythia entity 1 -- shipped by PureV2/19, in no deploy chain."
    }
}



ROUNDS["2026-12-v67-fee-and-strays"] = {
    "why": "THREE REPAIRS TO THE REWARD BOOK, AND ONE OF THEM IS MISPAYING OPERATORS TODAY.\n\nONE -- THE AGENCY FEE BELONGS TO THE OPERATOR. DSA|C>SET-AGENCY-FEE enforced (= executor fvt-owner); it now enforces (= executor operator). Owner, 2026-12-06: \"i assumed the operator is able to change his own fee, that was the design intent.\" The Elite floor is untouched and still read from the OPERATOR's tier -- a distinction that had become moot and is load-bearing again on the repair path below.\n\nTWO -- A FEE CAN GO STALE, AND TWO OF FIVE LIVE AGENCIES ARE STALE RIGHT NOW. The fee is stored twice: DSA|Agency.fee-per-mille is what every screen shows, FVT|AgencyFee is what the PAYOUT reads (04_RPS.pact, the member-slice split). The mirror exists because RPS deploys at 04 and DSA at 08 -- RPS cannot reference forward. Measured on mainnet 2026-12-06, and ONE delegation vault exists so this is the whole population: MythicUnicorn advertises 4.9% and is PAID 0.1%; MultiMarketTranzactions advertises 1.1% and is paid 0.1%. It has run in the operators' disfavour, which is why nobody complained.\n\nA FALSE LEAD, RECORDED SO IT IS NOT RE-RUN: the obvious cause is that the self-service open skips the mirror write. IT DOES NOT -- all three writers (C_SetAgencyFee, C_ReopenAgency, C_AdmitAgency) write both stores unconditionally and CC_OpenAgency reaches the third. The divergence is HISTORICAL; current code cannot produce it.\n\nThe gate now detects BOTH failure modes -- row below the operator's floor (a tier can FALL, so a fee legal when set becomes illegal with nobody acting) and mirror != row -- and the VAULT OWNER may REPAIR one, to a value computed in the defcap rather than supplied. TWO ACTIONS, TWO PARTIES, exactly as ruled: *\"i as FVT admin, would only be allowed to repair. he is allowed to set it within its allowed boundries.\"* The owner cannot choose a number; the operator cannot leave an illegal one standing. A PERMISSIONLESS VERSION WAS BUILT AND WITHDRAWN -- it reasoned from the owner's other remark the same day (\"i might forget or never realise there is a fee that is stale\") that handing the repair to one party only relocates the missing incentive, and that one legal outcome means no discretion and therefore needs no permission. That argument was NEVER RULED ON and still looks sound; it was withdrawn on ASYMMETRY, not merit. An over-tight gate is loosened by a later round at the cost of one conjunct; a permissionless door, once live, has ALREADY let anyone write, and Pact cannot un-grant it. To adopt it, delete the `(= executor fvt-owner)` conjunct -- `dsa-v60-tests` <<V60-04>> pins which variant is live, asserting that a STRANGER is refused even with the mirror desynced and that the OWNER succeeds. THE FLOOR IS A MINIMUM, NOT A TARGET -- 49 against a floor of 46 stays 49.\n\nTHREE -- STRAY REWARDS NOW REJOIN THE DISTRIBUTION AT INJECT. 6,960.448354 tokens sit across SEVEN lanes -- 3,752.37 GAS on SubsidiaryTreasury, 1,684.87 on CompanyShares, 1,406.03 on Snakes, and four smaller -- every one attributed to a lane and none claimable by anyone. (An earlier cut of this note said \"across 14 lanes\"; the full sweep of all 30 live lanes found 18 with a drifted counter, of which SEVEN hold a substantial pot and the rest hold floor dust.) The cause: per-leg payouts floor at 24dp and the last-claimant sweep has been unreachable, so the remainder accrued. An inject now folds the stray in when unclaimed-count == 0 -- nobody owed, therefore the whole pot is stray -- clamped to the physical balance exactly as ruled: \"if we have stray 10 tokens, but the wallet only holds 4 tokens, 4 are folded in.\" Routed THROUGH the existing distributor so every escrow and farm-split branch is untouched, and read BEFORE the restore re-arms the count.\n\nFOUR -- THE LANE-COUNTER FIXUP, ONE-SHOT, AS A TOP-LEVEL BLOCK. `Deploy/PureV67/02_MANUAL_fixup-lane-counters.pact` zeroes `unclaimed-count` on the lanes owed nothing, which is the precondition PHASE 2a's fold reads. The sweep fires at unclaimed-count == 1, rebuilt at each accrual from two MAINTAINED counters and decremented per collect. Three paths change weight without reaching that bookkeeping and CANNOT reach it -- AQP-POOL deploys at 03, RPS at 04, so that module holds zero references to this one.\n\nMEASURED ON MAINNET 2026-12-06, all 30 live lanes, which is the whole population: 18 store a positive count against ZERO legs with a positive claimable. OuroLpFarm|OURO 1 against 0; SubsidiaryTreasury|AURYN 33 against 0; BloodshedTreasury|AURYN 17 against 0. Seven of the eighteen hold REAL balances summing to 6,960.448354 tokens -- 3,752.37 GAS on SubsidiaryTreasury alone -- stranded behind a count that can never reach the trigger. The other 12 lanes read 0 and are left alone. Every repaired lane writes the same value, 0, because that IS the measurement: there is no per-lane figure to get wrong.\n\nIT WAS A FUNCTION IN THE FIRST CUT AND THE GATE REFUSED IT, CORRECTLY AND TWICE OVER. `A_RepairLaneCounters` + `GOV|REPAIR-LANE-COUNTERS` were 94 lines of permanent dead surface on a module already past Kadena's load-gas limit -- StoicSyntax 7.24, owner re-ruled 2026-12-01: \"migrating/backfilling must not be done by writing functions ... migration always is done by aquiring module admin, and writing directly at the table level.\" The SECOND reason is not in 7.24 and is worse: THE RECOMPUTE DOES NOT FIT IN A BLOCK. The function derived its own figure by walking every leg through URC_LiveClaimable -- measured per lane against mainnet, SubsidiaryTreasury|AURYN 145 legs 265,609 gas, OuroLpFarm|OURO 27 legs 1,317,533, CustodiansVault|OURO 85 legs 4,124,489 against a 2,000,000 limit. The admin door would have been UNCALLABLE on the lane with the most legs, and the cost is not ordered by leg count so no operator could have predicted which lanes worked. A repair that cannot be called is worse than none, because it looks like one. Both definitions are deleted; the figure is derived off chain, written down with its derivation, and the file carries a /local preflight that must return 0 on all eighteen before it is sent.\n\nFIVE -- A BULKED EVICTION OF A DOMINANCE_SPLIT LANE PAID THE RAW LANE TOKEN, AND HAS BEEN DOING SO ON MAINNET. XI_1|CollectPayCore takes a `move` flag that gates ONLY phase 1; with move = false -- the bulked path -- XE_TransferRewardDptfFromVault never runs, and that is the function holding the branch that calls XI_1|DominanceSplitPay. Every other phase still runs, so the lane's books close to zero as if payment happened, and XE_EvictBulkPay then hands every beneficiary the RAW LANE TOKEN in one multi-bulk transfer.\n\nTHE PARTITION THAT ALLOWED IT was URC_EvictLegIsLadder, which excluded only MULTIPLET_BASE+TRIPLET from bulking and never mentioned DOMINANCE_SPLIT. THE NAME IS THE DEFECT: it asked 'is this a ladder leg' and was USED as 'may this be bulked' -- two questions that agreed only while MULTIPLET_BASE was the sole non-transfer payout. Renamed to URC_EvictLegMustNotBulk and broadened; 08b_EVCT.pact's two call sites follow. NO INTERFACE CHANGE: Pact 5 modref dispatch resolves against the concrete module, verified against the live chain (a genuinely absent name errors, this one answered).\n\nMEASURED ON MAINNET 2026-12-06 by enumerating DPTF|BalanceTable for the token: 74.495309220488 PVESTA sits in FIVE ordinary non-smart user wallets -- a state no correct path can produce, since every one of them BURNS the lane token and mints the two splitees. Those holders were ALSO under-credited, because the elite multiplier M is applied only inside XI_1|DominanceSplitPay: they hold payout x 1 where they were owed payout x M, i.e. 177.604331 of R/CVESTA at their measured multipliers, one holder being at M = 2.8316. And DOM|T|Mint.base-paid recorded none of it, which is why Primal Vesta supply stopped reconciling: 188 minted = 100.495309 circulating + 87.504691 burned, the 74.495309 gap being real circulating supply that skipped the split.\n\nWHY IT SURVIVED: seven REPL suites exercise dominance and NONE reached EvictMulti / FullEvict / EvictPlainLegsBulked / EvictBulkPay, so 08b_EVCT.pact's own claim -- that the bulked total is IDENTICAL to the per-leg path -- was never tested against the one reward kind for which it is false. modules/AQP-DOMINANCE-E2E.repl DE2E-BULK now covers it and was written to FAIL first: against the old predicate both stakers' lane-token balances rose by exactly the injected 10.0 between them, with no splitees minted. It also pins the invariant POSITIVELY -- the splitees DID increase and UR_MintBasePaid DID rise -- because asserting only the absence would pass if the eviction paid nobody.\n\nSIX -- A FEE NOW UNSTALES ITSELF, THE WAY A SCORE DOES. Owner ruling, 2026-12-06: 'The fee can go stale, and has to be unstaled the same way a score goes stale, becuase the operator has no incentive to fix it, and i might forget or never realise there a fee that is stale.' A stale SCORE is force-fixed by PHASE 0 of the inject -- CC_Inject scans URH_FvtStalePresentUsers and maps XE_FixUserFvtDeb* over it before injecting, nobody asked and nothing signed. PHASE 0b of XI_FvtInjectCore now does the same for the fee: scan the vault's enabled members, clamp any mirror outside its legal range, emit RPS|FEE>UNSTALED with the count.\n\nIT RUNS ON MORE PATHS THAN THE SCORE FIX. PHASE 0 sits in FVT's CC_Inject; this sits in the shared core, so the stream drip, the finalize and the MTX defpact all get it. It is O(AGENCIES, not users) -- it walks the vault's enabled members (5 on the live vault), which is strictly less than the O(users) phase it mirrors, so the owner's constraint that an inject must not scale with stakers is kept.\n\nIT NEEDED THE LEGALITY RULE MIRRORED INTO RPS, because UC_AgencyFeeFloor and UC_EliteIndex live in DSA at 08 and RPS is at 04 -- the same layering that forces the fee ROW to be mirrored. A duplicated rule nobody diffs is a silent repricing bug, so <<V60-02>> asserts the two implementations agree on ALL 56 tiers, index and floor, plus eight flat clamp checks. It CANNOT mend mirror-disagrees-with-row (the row is forward of RPS) and does not need to: current code cannot produce that divergence, so it is historical and repaired once by this round's own fee writes. Proven by <<GT-FEEAUTO>>: a mirror written below its floor is healed by an ORDINARY INJECT with no repair transaction, a fee above its floor is untouched, and 900 is clamped to 500.\n\nSEVEN -- THE DSP SETTLE CURSOR COULD NOT SURVIVE A SKIPPED DAY, AND HAD WEDGED THE IGNIS DISTRIBUTOR. URC_IgnisDistributionFirstUnsettled returned last-settled + 1 -- positional arithmetic over a day sequence ASSUMED gapless -- and UR_IgnisDistributionDay is a STRICT read, so a day that was never recorded aborts every settle leg. Measured on mainnet 2026-12-06: day 1 settled, day 2 MISSING (no fire on Dec 5, the schedule having moved 18:00 -> 14:00 so a calendar day passed with no fire), day 3 recorded with 100,000 IGNIS across 6 legs owed. The cursor returned 2 and every fire failed with 'No value found in table ouronet-ns.DSP_IgnisDistribution for key: 2'. It could never self-recover, because nothing can settle a day that does not exist.\n\nBOTH HALVES WERE BROKEN AND FIXING EITHER ALONE WOULD HAVE LEFT IT WEDGED. The second is not visible from the chain and was found only by reading the source: XI_MarkIgnisDistributionLeg advanced the settled mark only when day == last-settled + 1, strict CONTIGUITY, so a fully settled day 3 could never move the mark past the hole and the cursor would hand out day 3 forever.\n\nALL THREE DSP FAMILIES HAD IT, NOT JUST THE ONE THAT BROKE. Ouro and Vesta compute identically off the same cursor shape, so all three are fixed. That mattered immediately: the owner is PAUSING the Vesta minter to fire it manually after this round, which is precisely a skipped calendar day -- it would have wedged exactly like Ignis on its next fire.\n\nNO DATA FIXUP IS NEEDED FOR DAY 2. Once live, the cursor returns 3, the legs settle, and the mark advances 1 -> 3 across the hole; day 3's 100,000 IGNIS pays out on a normal fire. A hole is a day on which nothing was distributed, so there is nothing to settle. DispenserV11 -> V12 because the gap predicates join the interface and a deployed interface cannot be edited; DSP is its only consumer, so the cascade is one module. Pinned by <<TX-BOOT-IGNIS-GAP>>, which rebuilds the mainnet shape and also asserts the two properties a careless fix would lose: a recorded-but-owed day STILL blocks, and the strict read still refuses a missing day.\n\nWHAT IS DELIBERATELY NOT IN THIS ROUND: the Talos wrappers that would stop the counter drifting again. Until they ship, `04_MANUAL_fixup-lane-counters.pact` must be RE-RUN after a drain, backfill or vacate -- a documented procedure rather than automatic. Those are rare admin ops.\n\nAND THE REASON IS NOT WHAT AN EARLIER CUT OF THIS NOTE SAID, which is worth correcting here rather than leaving for the next person to re-derive. It claimed the wrappers \"need FVT|StakeSettleBundle hand-assembled, whose canonical builder excludes this case by construction\". Both halves are false. `URHC_BuildStakeSettleBundle` IS declared on AcquisitionRewardPerShareV17 and is already called through `::` from 06_VCT at ten sites, so Talos can reach it today. It is scoped to the pool's ACTIVE scores, which a drain removes -- but the stake flows solve that by ORDERING, snapshotting the bundle BEFORE the mutation and applying the transitions after, and a wrapper can do the same thing because at build time the score is still active.\n\nTHE REAL BLOCKER, MEASURED 2026-12-06: THERE IS NO DOOR FOR THE USER-LEVEL TRANSITION. The MEMBER-level one has one -- `XE_ToggleScoreEntityLink` moves earning-leg-count, dormant-claim-count and the deb mirror together. The USER-level counters are moved only by `XI_2|BumpSelEarningUsers` / `XI_2|BumpFvtEarningLegs`, reached from `XI_1|BookUnclaimedForFvtRewardLine` via `XI_BookStakeUnclaimedCounts` -- all three `XI_`, internal to RPS, and named in other modules only inside COMMENTS. Nothing on the interface applies them. So the wrappers require a NEW `XE_` on RPS, hence AcquisitionRewardPerShareV17 -> V18 and the 11 modules that name it: RPS, RPSC, FVT, VCT, MTX-AQP, EVCT, DSA, AQP-INFO, TS02-C3, O-UI-FOURTEEN, O-UI-FIFTEEN.\n\nDEPLOY SIZE WAS NEVER THE OBSTACLE, and should not be offered as one. Those 11 are 1,791,293 source bytes, but comments are stripped at emit -- this round measures the ratio at 0.4906 (565,585 source -> 277,456 emitted), putting the cascade near 880 KB, i.e. 4 transactions of ~215 KB for about 110,000 gas in size charges. Cheap, and comparable to rounds already sent. WHAT IS ACTUALLY HARD IS THE SETTLE LOGIC BEING RIGHT: a wrapper that mis-snapshots the pre-state forfeits rewards SILENTLY -- no abort, no event, just a holder paid less than they earned. That is a correctness problem bought with an interface bump, and it wants its own round with its own tests, not a corner of this one.\n\nAFTER DEPLOY, IN THIS ORDER. (1) Repair the two mispaid agencies, SIGNING AS THE VAULT OWNER -- the repair is the owner's alone, and CHECKED because the narrower rule could have made this step impossible: neither stale agency's operator IS the vault owner, so neither could be healed by its own operator and the owner branch is the only route. It is reachable. Writing MythicUnicorn 49 (row 49, mirror 1, floor 46) and MultiMarketTranzactions 11 (row 11, mirror 1, floor 11); the other three of the five read row == mirror >= floor and must not be touched. (2) Run the PREFLIGHT in `04_MANUAL_fixup-lane-counters.pact` -- one /local read per lane, all 18 must return 0 owed -- and send nothing if any does not. (3) Send `04_MANUAL_fixup-lane-counters.pact`, which zeroes unclaimed-count on those 18 of 30 lanes. NO INJECT MAY LAND BETWEEN (2) AND (3): an inject makes every enrolled leg claimable again, so a zero written after one would overwrite a live claim. (4) Inject on the seven lanes holding a substantial pot, which is what fires the PHASE 2a fold. (5) Evict. Then `_liveinterfaces.py --seal PureV67` and `_registrylive.py --record`.",
    "interfaces": ["DispenserV12"],
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05_FVT.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08_DSA.pact",
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/08b_EVCT.pact",
        "2_CITIZEN/Stage_Z/03_DSP+.pact"
    ],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": {
        "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact": "ARCHIVE MODE (owner, 2026-09-21) -- never redeployed. Its surviving readers still namebumped interfaces, so the scoping selects it; this line is what keeps it out.",
        "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact": "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live.",
        "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/01_DPL-UR.pact": "READS-ONLY deployer module, BLOCKED ON A LIVE READ (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/02_EXPLORER.pact": "WORK IN PROGRESS, read-only (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/AppReads/00_Ids.pact": "ENTITY-ID REGISTRY, NOT YET IN A ROUND (2026-09-24).",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact": "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact": "LIVE as OUiThirteenV1, but in NO DEPLOY CHAIN -- deployed by hand.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact": "LIVE as OUiFifteenV2, in NO DEPLOY CHAIN -- deployed by hand like 13 and 14. CONFIRMED UNCHANGED for this round: `_livemodules.py --diff` reports no shape delta for it, and V67 touches 04_RPS and 08_DSA only. The new UI calls it serves (agency overlay, operator panel) are READS over functions it already carries.",
        "2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact": "APPREADS, Pythia entity 1 -- shipped by PureV2/19, in no deploy chain."
    }
}

ROUNDS["2026-12-v68-leg-classifier"] = {
    "why": "THE COUNTERS NOW MAINTAIN THEMSELVES. One module, one new table, and the end of a class of defect that has produced three hand-written repair files.\n\nWHAT WAS WRONG. `unclaimed-count` gates the last-claimant dust sweep (`== 1`), and on mainnet it could not be reached: StoicismVault-VbI5pmK2CWEf|PVESTA stored unclaimed 28 and earning-leg-count 28 against 23 legs with a live weight and TEN with a positive claimable. Eleven lanes sat above their real claimant count. The cause was structural, not arithmetic: the three per-leg counters were maintained by scattered +/-1 calls at nine mutation sites, several of which never fired, AND `unclaimed-count` was re-derived from `earning-leg-count` at every inject -- so an error in the latter was not merely persistent, it was RE-INJECTED on every accrual. That is why PureV67's `04_MANUAL` repair survived exactly until the next inject. The module already admitted it in prose: *\"the sweep stalls, dust is RETAINED, and the figure corrects itself at the next stake.\"*\n\nTHE FIX IS ONE OWNER. `XI_2|ReclassifyLeg` books the difference between a leg's class BEFORE a mutation and AFTER it, and lives INSIDE the only three writes that exist (`WU_RpsUser|LastRps`, `WU_RpsUser|PendingRewards`, `WU_RpsUser|Weight`), so a caller cannot write a leg without booking it. O(1): a leg's class is a pure function of four scalars on its own row plus its lane row, and nothing about it consults any other user. The inject keeps its closed form -- it is the one event that legitimately flips N legs at once -- and is now correct because its input is.\n\nTHE SIDE-CAR TABLE IS WHY IT WORKS. A delta needs the state as it was BOOKED, and three of the four inputs are stored while the fourth, the DEB weight, lived only in AQP-SCORE and was read LIVE. The one unrecoverable fact was the one that mattered: the weight CROSSING ZERO is the transition the counters exist to record. `FVT|T|RPS|LegWeight` mirrors it, keyed (user, fvt, member) -- THREE parts, not four, because a weight cannot vary by reward lane and `earning-leg-count` has one entry per pair. Keying it per token booked one transition once per lane; measured as stored-earning 3 against 2 real legs. Its own table rather than a field on FVT|RPS|User for three reasons in order: that schema is in the SHARED interface and touching it bumps five interfaces and the whole AQP cluster; a new FIELD on 729 live rows is the migration Pact handles worst (`with-default-read` defaults an absent ROW, never an absent FIELD); and a `read` deserialises the whole row, so a wider FVT|RPS|User would tax every claimable computation for a value wanted once, at write time.\n\nTHE CLAMPS ARE GONE. Every bumper floored its decrement at zero, so a counter could absorb a wrong booking and could never report that it had. They are `enforce` now -- `XIv_2|` with a `;;Enforce:` line each. This is not extra strictness: the tripwire FIRED during development and caught a real missing increment (banking a positive pending makes a leg claimable, and nothing booked it), which a clamp would have hidden exactly as it hid the original.\n\nBLAST RADIUS IS ONE MODULE, measured rather than assumed. `XE_RefreshUserScoreDeb` is the only door to a stored DEB weight and all four of its call sites are inside 04_RPS; the ordinary stake mutates the score in the flow's PHASE 4 and returns to RPS at PHASE 5.1, which already receives `pool-id` and the settle plans. So the booking is internal, NO interface changes, no cascade. None of the signatures that changed is declared on AcquisitionRewardPerShareV17.\n\nPROVEN, NOT ASSERTED. `URHC_LaneCountersCoherent` derives all three counters from the legs and is asserted against the stored triple after every inject, stake, collect and evict -- [6.2.18] <<CTR-01..07>> and [6.2.4] <<CTRW-01..04>>. It also reports `mirror-drift`, the bypass detector: a stored weight disagreeing with the live one is a weight that moved outside the choke point, and it is asserted at 0. That assertion is the thing a caller-passed weight could never have supported, and it is the argument for the side-car. Verification is O(N) and lives ONLY in the REPL and the verifier -- maintenance is O(1) and must stay that way.\n\nAFTER DEPLOY, IN THIS ORDER. (1) `02_MANUAL_create-legweight-table.pact` -- its create-table is suppressed in 01 because the bundler suppresses per MODULE and RPS has seventeen tables that already exist (precedent: AQP-FVT.FVT|T|FarmTemplateBoost, V51). (2) `03_MANUAL_backfill-and-true-up.pact`, which DERIVES every figure ON CHAIN at execution time -- no precomputed constants, so nothing can go stale between reading and sending. It mirrors every pair's live weight and sets all three counters from the legs. Until it runs, an unmirrored pair simply books nothing; the system does not break, it stops healing. (3) `04_MANUAL_fix-below-share.pact`, unrelated to the counters: PureV67's PVESTA restitution wrote `pending-rewards` and left `below-share` at 0, so four StoicismVault claims would pay 100% Condensed to holders who are partly or wholly below their Dominance Point. Additive and clamped, because the live state moved during diagnosis. (4) Re-run 00_VERIFY and diff.",
    "interfaces": [],
    "also": [
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact"
    ],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": {
        "1_SOVEREIGN/STAGE_01/2_Core/00_DPMF.pact": "ARCHIVE MODE (owner, 2026-09-21) -- never redeployed. Its surviving readers still namebumped interfaces, so the scoping selects it; this line is what keeps it out.",
        "2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact": "STAGE 3, NOT STARTED (owner, 2026-09-21) -- not live.",
        "2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/02_BSD-E.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/03_BSD-R.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/04_BSD-C.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/2_BloodshedMinter/05_BSD-SETS.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21). Deployed solely to bulk-mint its NFT collection;the mint has happened, so it is not needed in normal operation. KEPT because it is the onlybulk-modification path for that collection if one is ever needed. Needs a REFACTOR to thecurrent interfaces before any redeploy, and a LIVE COMPARISON first -- the live module maydiffer from this source. Excluded until both are done.",
        "2_CITIZEN/3_NosferatuMinter/01_NOSFERATU.pact": "MINT-ONLY, JOB DONE (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/01_DPL-UR.pact": "READS-ONLY deployer module, BLOCKED ON A LIVE READ (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/02_EXPLORER.pact": "WORK IN PROGRESS, read-only (owner, 2026-09-21).",
        "2_CITIZEN/Stage_Z/AppReads/00_Ids.pact": "ENTITY-ID REGISTRY, NOT YET IN A ROUND (2026-09-24).",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/01_O-UI-ONE.pact": "HELD BACK (owner, 2026-09-24) -- read-layer migration in progress personally.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/03_O-UI-THREE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/04_O-UI-FOUR.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/07_O-UI-SEVEN.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/08_O-UI-EIGHT.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/09_O-UI-NINE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/10_O-UI-TEN.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/12_O-UI-TWELVE.pact": "HELD BACK with the rest of the folder.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/13_O-UI-THIRTEEN.pact": "LIVE as OUiThirteenV1, but in NO DEPLOY CHAIN -- deployed by hand.",
        "2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact": "LIVE as OUiFifteenV2, in NO DEPLOY CHAIN -- deployed by hand like 13 and 14. CONFIRMED UNCHANGED for this round: `_livemodules.py --diff` reports no shape delta for it, and V67 touches 04_RPS and 08_DSA only. The new UI calls it serves (agency overlay, operator panel) are READS over functions it already carries.",
        "2_CITIZEN/Stage_Z/AppReads/Pythia/01_P-UI-ONE.pact": "APPREADS, Pythia entity 1 -- shipped by PureV2/19, in no deploy chain."
    }
}

ROUNDS["2026-12-v70-latched-score-names"] = {
    "why": "THE FUNCTION THAT WAS SUPPOSED TO REMOVE A GUESS WAS MAKING ONE. "
           "`AQP-FVT::C_IssueScoreFromLatchedTemplate` exists so a pool owner does not have to "
           "work out what kind of score a farm will admit -- it reads the farm's latched "
           "template and builds the score. Everything about the result came from the latch "
           "EXCEPT the names, which were built by CONCATENATION from a caller-supplied "
           "`base-name`: `base + \"Bronze\"`, `base + \"Silver\"`, `base + \"Golden\"`. Owner, "
           "2026-12-14: *\"thats the idea behind the function, not a fucking string "
           "concatenator.\"* "
           "\n\n"
           "AND IT WAS ORIENTED THE WRONG WAY FOR THE ONLY TRIPLET FARM IN PRODUCTION. The old "
           "@doc justified the suffix convention by citing a measured exemplar, "
           "`T|AncientHoldingsBronze-zYrSXr1F0TUa|...`, and generalised from that ONE sample. "
           "Mainnet's `OuroLpFarm-x_P-KU2bWWt9` latches "
           "`T|BronzeSnakePower--Q8MUmoWxOGW|SilverSnakePower-...|GoldenSnakePower-...` -- a "
           "PREFIX. No `base-name` could ever have produced it, so the farm the function was "
           "written to serve was the one farm it could never build an admissible score for. "
           "A naming convention inferred from a single example, carried in a docstring that "
           "made it look measured. "
           "\n\n"
           "THE NAMES ARE NOW READ OFF THE EXEMPLAR. `UR_FVT-TPL|ExemplarId` gives the member "
           "the template was taken from; for a triplet that id IS the triplet id, so the three "
           "rung ids come from `UR_SCR|TripletBronze/Silver/GoldenScoreId` rather than from "
           "splitting the composite string -- AQP-SCORE owns that format and a split here would "
           "be a second opinion about it. `UC_NameFromScoreId` strips the `-` plus 12-character "
           "block hash `UDC_Makeid` appends; the idiom already existed at `09_U_ATS.pact:594` "
           "and was copied rather than reinvented. Splitting on `-` would mangle both live "
           "shapes: `BronzeSnakePower--Q8MUmoWxOGW` has a hash that STARTS with a dash, and "
           "`OURO-8Nh-JO8JO4F5` one that CONTAINS one. "
           "\n\n"
           "`base-name` IS GONE -- from the signature, the capability, the Talos wrapper and the "
           "`(enforce (!= base-name \"\"))` that validated it. That is what costs the two bumps: "
           "`AcquisitionFarmsVaultsTreasuriesV13 -> V14` and `TalosStageTwo_ClientThreeV18 -> "
           "V19`, both confirmed as `highest live + 1` by polling EVERY version on chain (V1..V13 "
           "and V1..V18 all answer). Keeping the parameter and ignoring it would have cost "
           "nothing to ship and left a lie in the signature, which is the worse of the two. "
           "\n\n"
           "THE IDS NOW COME BACK, AND UNTIL THIS ROUND THEY DID NOT. The core built them, wrote "
           "them, put the entity id in the cumulator's `output` -- and the Talos wrapper returned "
           "the sentence \"Built a score entity for farm {} from its latched template.\", "
           "discarding it. A caller then had to go and FIND what it had just created. Owner: the "
           "ids *\"must be outputed, such that they can then be added to a pool and to a fvt\"*. "
           "`output` now carries, ENTITY FIRST: triplet -> [triplet-id, bronze, silver, golden]; "
           "single -> [score-id]. Position 0 is always what `C_RegisterScoreEntity` takes, for "
           "either shape; the rungs follow because `AQP-POOL|C_AddScore` takes ONE score, so a "
           "triplet is added to a pool rung by rung. The wrapper returns `[string]`, which is "
           "the `TS02-C1` precedent (`(at 0 (at \"output\" ico))`) rather than the `AQP-ANK` one "
           "(ids formatted into prose) -- a programmatic caller should not have to parse a "
           "sentence. PRICE-NEUTRAL: `XE_CollectIgnis` bills off `cumulator-chain` and never "
           "reads `output`. "
           "\n\n"
           "THE TRIPLET PATH HAD NO TEST AT ALL, AND IT IS THE ONLY ONE IN PRODUCTION. Every "
           "existing assertion builds from a SINGLE-score farm, whose `output` is one id before "
           "and after this change -- so none of them could see the triplet branch. "
           "`farm-mixed-scores.repl` gains `TX-FT-TRIPLET`: three prefixed rungs, satellite "
           "boost links so SILVER is the hub as on mainnet, admitted, latched, then built by a "
           "STRANGER. <<FT-34>>..<<FT-40>>. "
           "\n\n"
           "THE FIXTURE'S FIRST CUT LATCHED A SHAPE PRODUCTION DOES NOT HAVE, and that is worth "
           "recording because the contract permits it. `hub-slot` is DERIVED as \"the first slot "
           "whose boost-link is BAR\", so a triplet with NO links answers 0 and names bronze the "
           "hub of nothing. The builder then points slots 1 and 2 at slot 0, MANUFACTURING a hub "
           "relationship the exemplar lacks -- and <<FT-39>>, the farm's own template "
           "comparison, PASSES anyway, because `URC_ScoreEntityTemplateFields` does not compare "
           "the link shape. Linking bronze and golden at silver leaves exactly one BAR and makes "
           "the derivation unambiguous. Not fixed in this round; the ambiguity is latent, needs "
           "an owner ruling on whether an unlinked triplet is a legal exemplar at all, and the "
           "two live farms are both unambiguous. "
           "\n\n"
           "NO DOT-PIN CASCADE, for the first time in this series of rounds: `_dotpin.py "
           "--check` reports ZERO cross-module dot calls in module source, so the `::` sweep is "
           "complete and the interface cascade is the whole round. Closed to FIXPOINT "
           "mechanically -- 104 interface families, no current interface naming a superseded "
           "version -- and the only interface-level references to the two bumped names are their "
           "own self-declarations, so there is no second-order bump. ELEVEN modules: eight in "
           "the deploy chain, plus AQP-INFO and the two AppReads as `extra`. "
           "\n\n"
           "THE ROUND NUMBER 70 HAS BEEN USED ONCE BEFORE AND NEVER SHIPPED. `Deploy/PureV70/` "
           "briefly held the coinbase round (commit 26ecde87) and was FOLDED INTO PureV69 by "
           "a7601899, so `git log -- Deploy/PureV70` shows two unrelated bodies of work. Nothing "
           "was ever sent as V70. "
           "\n\n"
           "NO SCHEMA OR TABLE WORK. No new table, no new field, no backfill -- the names are "
           "read from rows that already exist, so the two live farms are buildable with NO "
           "RE-LATCH.",
    "interfaces": ["AcquisitionFarmsVaultsTreasuriesV14", "TalosStageTwo_ClientThreeV19"],
    "also": [],
    "new": [],
    # THREE MODULES IN NO DEPLOY CHAIN, each of which MUST ship because it names a bumped
    # interface -- the same three as V63, for the same reasons. AQP-INFO is anchored AFTER Talos
    # because it references TS02-C3 directly; the two AppReads reference only already-placed
    # modules, so `None` is right for them.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    # INHERITED FROM V63, NOT FROM V68, AND THE DIFFERENCE IS LOAD-BEARING. V68's `excluded`
    # carries `15_O-UI-FIFTEEN.pact` with the note "CONFIRMED UNCHANGED for this round" -- true
    # of V68 and FALSE here, where it names `AcquisitionFarmsVaultsTreasuriesV14` and must ship.
    # Inheriting the most RECENT dict would have silently dropped a cascade module from the
    # round, which is the one error class this whole file exists to prevent.
    "excluded": dict(ROUNDS["2026-12-v63-lp-farm-join"]["excluded"]),
}


ROUNDS["2026-12-v71-light-inject"] = {
    "why": "A VAULT BROKE BY GAINING USERS, AND NOTHING IN IT WAS WRONG. "
           "Every transaction touching `CustodiansVault-ps_bB-76OYCJ` was rejected at "
           "simulation from 2026-12-07, needing 2,027,604 gas against a 2,000,000 block-gas "
           "ceiling, and the figure climbed ~27,000 a week. Two cronotons died on it -- "
           "`CustodiansDrain` and `OuroMinterStageTwo`'s CUSTODIANS leg -- and the hub paused "
           "both. The other six emission legs settled normally in the same run. "
           "\n\n"
           "THE COST IS A FRESHNESS PROOF, NOT THE WORK. `CC_Inject` opens on "
           "`RPS.URH_FvtStalePresentUsers`, which filters EVERY present user against EVERY "
           "enabled member -- `fold (or) false (map ...)`, so no short-circuit -- and pays that "
           "whether or not anything is stale. MEASURED LIVE 2026-12-14: 69 users x 8 members = "
           "552 probes = 1,838,819 gas to establish that ZERO users were stale. One more staker "
           "is 8 more probes = ~26,648 gas, against an observed weekly climb of 27,535. That is "
           "the whole mechanism: the vault was killed by ~45 new users, and `aqp-unstall` could "
           "never help because it clears the FIX, not the SCAN. "
           "\n\n"
           "AND EVERY REACHABLE INJECT PAID IT. `CC_InjectFinalize` re-proves with the same "
           "scan; `MTX|2|C_Inject`'s step 0 scans before deciding how to page. So the design's "
           "own prescribed sequence -- read the stale set, fan `CCp_FvtFixSlice`, then finalize "
           "-- threw away the off-chain read it had just done. "
           "\n\n"
           "WHAT SHIPS: ONE TALOS WRAPPER. `AQP-FVT|CC_InjectCurrent` routes to `XB_FvtInject`, which "
           "was ALREADY LIVE on `AcquisitionFarmsVaultsTreasuriesV14` and already the defpact's "
           "terminal step -- so no AQP core module changes, and `04_RPS.pact` and `05_FVT.pact` "
           "are untouched. IT IS STILL `CC_`: the first cut named it `C_` and `_heavy.py` refused "
           "that -- the core still reaches `URHC_SumMemberBoostedScores`. What goes away is "
           "the O(users x members) FRESHNESS PROOF, not every heavy read; what remains is "
           "bounded by MEMBER count (8 here), which was never the problem. The scan moves to the "
           "caller, which runs it at /local where the ceiling is 100,000,000 rather than "
           "2,000,000 -- free today and still free at ten times the users. "
           "\n\n"
           "DSP's FOUR SETTLE ENTRYPOINTS GAIN `fresh:bool`. One body each rather than twins, "
           "because a twin is a thing that drifts: `AA_OuroMinterStageTwoLeg`, "
           "`AA_CustodiansDrainStep`, `AA_IgnisDistributorLeg`, `AA_VestaMinterLeg`. They stay "
           "`AA_` -- the prefix states the WORST case, and `false` still reaches a heavy scan. "
           "`AA_IgnisDistributorLeg` is included because its 70% share lands in the SAME vault: "
           "it has not failed yet and is on the identical path. "
           "\n\n"
           "TWO INTERFACES BUMP, both self-declared and neither named by any other interface, "
           "so the cascade stops at first order: `TalosStageTwo_ClientThreeV19->V20` (four "
           "modules) and `DispenserV12->V13` (DSP alone). "
           "\n\n"
           "NO SCHEMA OR TABLE WORK -- no new table, no new field, no backfill. "
           "\n\n"
           "INDEPENDENT OF THE IN-FLIGHT PureV69: that round is `coin`/UNITY/homunculus and "
           "carries none of these four modules, so the two do not interact.",
    "interfaces": ["TalosStageTwo_ClientThreeV20", "DispenserV13"],
    "also": [],
    "new": [],
    # AQP-INFO IS IN NO LOADER BLOCK, so `round_modules` finds it but cannot PLACE it.
    # Anchored after Talos because it references TS02-C3 directly. The two AppReads that V70
    # carried are NOT here: they name `AcquisitionFarmsVaultsTreasuriesV14`, which this round
    # does not bump -- checked rather than inherited.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v70-latched-score-names"]["excluded"]),
}


ROUNDS["2026-12-v72-inject-preview-name"] = {
    "why": "A PREVIEW THAT EXISTS, IS CORRECT, AND READS AS ABSENT. PureV71 shipped "
           "`AQP-FVT|CC_InjectCurrent` together with its cost reader -- but the reader was named "
           "`INFO_AQP-FVT|LightInject`, and the registry pairs an entrypoint to its preview BY "
           "NAME. `LightInject` is not `InjectCurrent`, so the pair never formed and the round "
           "landed with an entrypoint the registry reports as unpaired. "
           "\n\n"
           "THE CAUSE IS A LATE RENAME. The Talos entrypoint was `C_Inject` when the reader was "
           "written; `_heavy.py` refused the single prefix (the core still reaches "
           "`URHC_SumMemberBoostedScores`), the entrypoint became `CC_InjectCurrent`, and the "
           "`INFO_` did not move with it. Nothing in the round could catch that -- the figure "
           "that did is `_chapterfigures.py`, after the deploy. "
           "\n\n"
           "ONE MODULE, NO CASCADE. `09_AQP-INFO.pact` implements no interface at all (checked: "
           "`describe-module` reports `[]`), so renaming a reader inside it bumps nothing and "
           "drags nobody. It is in no deploy chain either, which is why it rides as `extra`. "
           "\n\n"
           "NOTHING IS MISPRICED IN THE MEANTIME. `INFO_AQP-FVT|LightInject` answers correctly "
           "on chain today -- 12.0 IGNIS, measured -- and the entrypoint's only callers are the "
           "DSP cronotons, which do not read previews. This round makes the registry able to "
           "FIND the figure, it does not create one. "
           "\n\n"
           "NO INTERFACE, NO SCHEMA, NO TABLE WORK.",
    "interfaces": [],
    "also": [],
    "new": [],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v71-light-inject"]["excluded"]),
}

ROUNDS["2026-12-v73-triplet-rung-admission"] = {
    "why": "THE FARM ADMISSION GATE CHECKED ONE RUNG OF THREE, FOR EVERY FARM, BY EVERY PATH. "
           "`UEV_FarmMembershipOk` compared `RPS::URC_ScoreEntityTemplateFields`, which resolves "
           "a triplet through `URC_ScoreEntityAnchorId` to SILVER ALONE -- so a candidate whose "
           "BRONZE or GOLDEN diverged arbitrarily from the farm's exemplar was admitted exactly "
           "as readily as one that matched. Owner ruling, 2026-12-15: *\"bro of course the "
           "admission must check all the score within a triplet that they are correct.\" "
           "\n\n"
           "NOTHING ELSE COVERED IT, which is why the gap survived review. "
           "`UEV_AddScoreEntityTripletContextFor` checks the WIRING shape (true-triplet vs "
           "standard) and not one field. `SCR|C>ISSUE-TRIPLET` checks owner, class, "
           "distinctness, category and (class 0) lp-denominator -- and its own docstring says "
           "the quiet part: *any three distinct scores of the same score-class and owner may "
           "bundle*. So a divergent triplet is ISSUABLE by design, and was ADMISSIBLE by "
           "accident. The source named the omission as deliberate v1 scope (*rung-level "
           "comparison is a v1 omission with a reason*); deliberate-and-incomplete is still the "
           "hole the owner asked to close. "
           "\n\n"
           "MEASURED, NOT ARGUED. `Kursan/farm-mixed-scores.repl` <<FT-44>>/<<FT-45>> issue two "
           "triplets that diverge in two DIFFERENT fields and two DIFFERENT slots -- bronze by "
           "precision, golden by mx-frozen -- and both are now refused. Run against the "
           "anchor-only comparison the same two assertions report `expected failure, got "
           "result: true`: the old gate ADMITTED both. <<FT-41>> takes the measurement that "
           "names the gap, in the same run and with the UNTOUCHED anchor reader -- silver "
           "matches the latch for BOTH candidates, which is exactly why the old comparison saw "
           "nothing wrong. Without that clause the refusals would prove only that something "
           "refuses them. "
           "\n\n"
           "NO SCHEMA CHANGE, AND THAT IS THE DESIGN DECISION, NOT AN OMISSION. The obvious fix "
           "is to widen `FVT|FarmTemplate` to hold three rungs' fields. The owner has already "
           "ruled against exactly that shape, on PureV63's first cut of the boost half: *\"we "
           "dont need a new table for this ... only a single new field in the fvt properties\"*, "
           "and recorded there is the consequence that decided it -- under the table design "
           "*both live farms read as NOT BUILDABLE until their owners re-latched*. A new COLUMN "
           "is worse again: `_newcolumnsafety.py` exists because a column newer than its rows "
           "took chain 0 down for ~16h on 2026-11-09, and its guard is permanent by doctrine "
           "(*the rows without it stay forever*). "
           "\n\n"
           "SO THE SNAPSHOT STAYS ONE SHAPE AND EVERY RUNG IS HELD TO IT. That is only coherent "
           "if the exemplar itself is uniform, so `UEV_FarmTemplateExemplarUniform` refuses a "
           "divergent exemplar AT THE LATCH -- the one moment the condition is both knowable "
           "and fixable. Without it such a farm would brick: its OWN exemplar would fail its "
           "own template, and it could admit nothing and re-enable nothing. The shape is "
           "`UEV_DriftLockedScoreEntity`'s, two functions above it in the same file, for the "
           "same stated reason: *for a TRIPLET it is all THREE legs, because a triplet member's "
           "weight is the sum of its legs and one drifting leg moves the whole member*. "
           "\n\n"
           "NEITHER LIVE FARM NEEDS RE-LATCHING, MEASURED AGAINST MAINNET 2026-12-15 rather than "
           "assumed from the handoff. Enumerating every FVT that carries a score-entity gives "
           "THREE of class 0: `CustodiansVault-ps_bB-76OYCJ` is a DELEGATION vault "
           "(`dsa-family-id != BAR`, and unlatched) which this gate returns early on and never "
           "consults a farm template for; `SilverStoaLpFarm-TauC554dYjI9` is a SINGLE score, one "
           "rung, compared once; and `OuroLpFarm-x_P-KU2bWWt9`'s three rungs are IDENTICAL on "
           "all six compared fields -- precision 6, mx 2.998 / 1.999 / 1.0, boosted, deb-boost. "
           "Tiering on that farm is expressed through three DISTINCT boost CLASSES "
           "(Bronze/Silver/GoldenSnakePower), which the template reads as PRESENCE and not "
           "identity. So the widened rule admits exactly what the old one did on both farms, and "
           "refuses what it should always have refused. "
           "\n\n"
           "RPS IS DELIBERATELY NOT IN THIS ROUND, for two independent reasons. The per-rung "
           "reader sits in AQP-FVT rather than beside its stored counterpart in RPS because a "
           "modref call resolves THROUGH the interface -- putting it in RPS means declaring it "
           "on `AcquisitionRewardPerShareV17` and bumping it, which drags the tree's largest "
           "module (304 KB, 377K load gas) and the ten-module V18 cascade into a change that "
           "needs neither. It reads only AQP-SCORE, which AQP-FVT already binds. And RPS has its "
           "own in-flight divergence from chain right now (six functions, a schema, a table and "
           "a capability), so shipping it would carry somebody else's unfinished work. "
           "\n\n"
           "`AcquisitionFarmsVaultsTreasuriesV14 -> V15` for the two new declarations, and the "
           "cascade is the eleven modules that name it. `_ifacecascade.py` reports NO "
           "second-order bump: no interface declares a member typed on this one. "
           "\n\n"
           "IT SUBSUMES PureV72, WHICH MUST NOT NOW BE SENT AFTER IT. That round renames "
           "`INFO_AQP-FVT|LightInject` -> `INFO_AQP-FVT|InjectCurrent` in `09_AQP-INFO.pact`, "
           "which this round re-emits from the same source and therefore carries. Sent "
           "AFTERWARDS it would re-deploy an AQP-INFO that names "
           "`AcquisitionFarmsVaultsTreasuriesV14`, an interface its modref can no longer bind "
           "-- so the folder is dropped rather than left as an ordering trap.",
    "interfaces": ["AcquisitionFarmsVaultsTreasuriesV15"],
    "also": [],
    "new": [],
    # THREE MODULES IN NO DEPLOY CHAIN, each of which MUST ship because it names the bumped
    # interface. AQP-INFO reads across the whole AQP family and is anchored after Talos (it
    # calls TS02-C3 by DIRECT module reference, which resolves at DEPLOY time); the two
    # AppReads reference only already-placed modules, so `None` is correct for them.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact"),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact", None),
              ("2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact", None)],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v72-inject-preview-name"]["excluded"]),
}

ROUNDS["2026-12-v74-custody-guard-admission"] = {
    "why": "THE ACCOUNT GUARD SLOT REFUSED THE ONE GUARD SHAPE CUSTODY NEEDS. "
           "`UEV_EnforceGuardProtocol` derives a principal from the incoming guard purely to "
           "read its two-character prefix -- `(typeof-principal (create-principal g))`, nothing "
           "is stored -- and admitted only `k:`/`w:`/`r:` in the guard slot. An Ouronet Master "
           "Admin CUSTODY guard is `(U|G::UEV_GuardOfAny [master-keyset-ref, owner-guard])`, "
           "which `UEV_GuardOfAny` wraps in `create-user-guard`, so it derives `u:` and was "
           "turned away at BOTH account creation and guard rotation. Owner ruling, 2026-12-18: "
           "admit `u:`. This round is that one list literal and its message. "
           "\n\n"
           "WHY THIS IS ADDITIVE AND NOT A WEAKENING, measured rather than argued. "
           "`UEV_GuardOfAny` is an either/or over guards that can actually be HELD: with a "
           "composite of [admin, owner] installed, the ADMIN ALONE satisfies it, the OWNER ALONE "
           "still satisfies it, and a signer in neither leg is still refused. Installing one "
           "ADDS the admin's door without closing the owner's -- which is three separate facts, "
           "and `[6.12]_DALOS-ADMIN.repl` <<TX-DA-004>> asserts each one separately, because any "
           "two of them hold for a guard that has silently lost the third. "
           "\n\n"
           "`c:`/`m:`/`p:` STAY REFUSED, and that is the whole anti-footgun the original rule was "
           "actually protecting. A capability guard in the guard slot is satisfied by whoever can "
           "ACQUIRE a capability, which no key holder can be shown to be -- so an account rotated "
           "into one could never be recovered by its sovereign. A user-guard differs in KIND, not "
           "in degree: it closes over guards that are held by keys. `u:` was collateral damage of "
           "a rule aimed at `c:`. "
           "\n\n"
           "WHY THE `governor` SLOT IS NOT THE ANSWER, since it is the obvious objection and it "
           "is half right. The same function already REQUIRES a non-key guard for `governor` "
           "(`is-keyset-based false` -> `u:/c:/m:/p:`), and on a SMART account the governor is a "
           "full ownership path -- `UEV_SmartAccOwn` runs `enforce-one` over [guard, "
           "sovereign-guard, governor] -- so Σ accounts could already take custody with no change "
           "at all, and `2_CITIZEN/5_VaultsMinter/04_AQP-BOOT.pact` does exactly that. It does "
           "NOT generalise: `UEV_StandardAccOwn` enforces `(= account-guard governor)`, and "
           "`XI_RotateGuard` rewrites the governor to match on every standard rotation, so on a Ѻ "
           "account the governor cannot hold anything the guard does not. `DALOS|F>GOV` carries "
           "`UEV_EnforceAccountType account true`, so `C_RotateGovernor` cannot even be aimed at "
           "one. Custody for STANDARD accounts needs the guard slot or nothing. "
           "\n\n"
           "NO BRICK PATH WAS OPENED, checked rather than assumed. On a standard account "
           "`XI_RotateGuard` writes guard AND governor together, so the "
           "`(= account-guard governor)` invariant still holds after a composite is installed "
           "(asserted). `DALOS|C>ROTATE-OA-GUARD`'s `safe` flag still `enforce-guard`s the "
           "incoming guard, and a composite satisfies it through whichever leg the caller holds, "
           "so the 'rotated into a guard nobody holds' protection is intact and now covers "
           "composites too. The ONE remaining sharp edge is nesting a composite inside a "
           "composite on repeated grants; that is a client concern and belongs to the Codex "
           "custody package, not to this gate. "
           "\n\n"
           "NO BUMP, NO CASCADE, NO CLOSURE. The signature is unchanged -- "
           "`UEV_EnforceGuardProtocol (g:guard is-keyset-based:bool)` -- so `OuronetDalosV4` is "
           "neither re-sent nor superseded, and a deployed interface can never be re-sent "
           "anyway. A body-only change is invisible to the interface cascade, which is what "
           "`also` is for (same shape as the V19 and V18 entries). `_dotpin.py --upgrade DALOS` "
           "reports NO module dot-calls DALOS, so the dot-pin closure is this one file. "
           "\n\n"
           "NO INIT, NO SCHEMA, NO TABLE WORK. No function added or removed, no new table, no "
           "column added to an existing one, no IMP registration. Nothing to backfill.",
    # NO BUMP -- body-only. See `why`.
    "interfaces": [],
    # THE WHOLE ROUND. One module, one transaction.
    "also": ["1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact"],
    "new": [],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v73-triplet-rung-admission"]["excluded"]),
}


ROUNDS["2026-12-v75-issuance-stoa-value"] = {
    "why": "ISSUANCE WAS THE ONE POOL-CREATING PATH THAT NEVER WROTE `stoa-value`. Nine sites "
           "maintain that field -- `SWP|C_Fuel`, all five `Add*Liquidity`, `RemoveLiquidity`, "
           "`Firestarter` and the swaps -- each the same one-liner "
           "`(ref-SWP::XE_UpdateStoaValue swpair (at 0 (ref-SWPI::URC_PoolValue swpair)))`. Every "
           "one of them was written for a pool that ALREADY EXISTED, because WSTOA worth arrived "
           "later than issuance did, so the create path was never given the line. The schema says "
           "it outright: `stoa-value:decimal ;;[M] STOA amount attributed to this pool; 0.0 at "
           "issue`. "
           "\n\n"
           "THE POOL IS NOT WORTHLESS, THE FIELD WAS JUST NEVER WRITTEN -- measured on a freshly "
           "issued OURO/WSTOA pair on mainnet: reserves `[100.0 100.0]`, `URC_PoolValue` -> "
           "`1819.217382956400000000000000`, stored `stoa-value` -> `0.0`. "
           "\n\n"
           "WHAT IT BROKE, AND IT BROKE DETERMINISTICALLY. "
           "`RPS::URC_ResolveScoreEntityGhostWeight` reads this field for an LP farm and "
           "`URC_InjectDenominator` makes the sum of those weights the DENOMINATOR of the farm|s "
           "reward split, so registration enforces "
           "`(fold (and) true [(= silver-lp-denom common-denom) (> ghost-weight 0.0)])`. A "
           "zero-weight member would earn nothing and, as the only member, divide by zero -- so "
           "the enforce is right and the data was wrong. Consequence: a brand-new pool could "
           "NEVER be offered to a farm, not sometimes, with the message `Farm triplet: "
           "lp-denominator and ghost weight required` -- which names neither the field nor the "
           "fact that something else had to happen to the pool first. Found by the live-chain "
           "simulator at transaction 14 of a 14-step pool-issuance chain, where every individual "
           "transaction is valid and only the SEQUENCE is not; no REPL fixture and no single "
           "`/local` reaches it. "
           "\n\n"
           "TWO SITES COVER ALL THREE ISSUANCE PATHS. `SWP|C_IssueStable` and "
           "`SWP|C_IssueWeighted` each get the line; `SWP|C_IssueStandard` is a thin alias whose "
           "whole body is `(SWP|C_IssueStable patron executor pool-tokens fee-lp -1.0 p)`. "
           "\n\n"
           "PLACED LAST, AFTER `XB_DynamicFuelSTOA`, DELIBERATELY. That call can move STOA "
           "through pools, so a value written before it would be a figure the same transaction "
           "then invalidated. The other nine sites have no such neighbour and read as "
           "collect-then-update; here the rule that matters is that the stored value is the one "
           "true at the END of the transaction. "
           "\n\n"
           "SAFE BEFORE ANYTHING HAS TRADED, which is why it can go on the create path at all: "
           "`URC_PoolValue` branches on `URC_LpCapacity = 0.0` and values the pool from "
           "`UR_PoolGenesisSupplies`/`UR_GenesisWeigths` instead. It was written to value a pool "
           "that has never traded. "
           "\n\n"
           "AND SAFE AT GENESIS, WHICH IS THE OWNER|S OWN OBJECTION AND THE REASON IT IS WRITTEN "
           "DOWN. Writing value at issuance implies an ordering: the first pool must contain "
           "WSTOA for anything to be valued against. `URC_WorthWSTOA` already encodes exactly "
           "that -- WSTOA returns `amount` directly (the anchor, needing nothing to exist), SSTOA "
           "resolves via the index, the OURO branch is GUARDED on "
           "`(!= (UR_PrimordialPool) BAR)`, and anything else is a graph search to WSTOA whose "
           "empty result is `0.0`, not an abort: `(if (= (length ovs) 0) 0.0 ...)`. So a pool "
           "with no route writes 0.0 and behaves exactly as it does today -- NO POOL BECOMES "
           "UN-ISSUABLE, and the deploy order is unchanged. Verified by running the whole REPL "
           "pipeline FROM GENESIS (`Z.repl`, which issues ~15 pools across all three paths): "
           "EXIT=0, 0 failures, 1,246 assertions. "
           "\n\n"
           "NO BACKFILL, AND THAT IS MEASURED, NOT ASSUMED. Per the 2026-12-01 ruling every "
           "schema change owes a repair, and this fix only values pools issued FROM NOW ON -- so "
           "a pool already live at 0.0 would be stranded for ever. Asked the chain: "
           "`SWP|Pools` holds twelve category rows and ELEVEN are the `BAR` sentinel `[|]`. The "
           "live chain holds exactly ONE pool, `P3` -> "
           "`W|SSTOA-8Nh-JO8JO4F5|OURO-8Nh-JO8JO4F5|WSTOA-8Nh-JO8JO4F5`, whose `stoa-value` is "
           "`2688538.743757184645368452660143` because liquidity and swaps have maintained it "
           "since. Nothing is stranded, so there is no repair transaction. Note also that this "
           "leaves the chain sitting at precisely the bootstrap condition above: the anchor pool "
           "exists and contains WSTOA, so every pool issued hereafter values through the graph it "
           "anchors. "
           "\n\n"
           "NO BUMP, NO CASCADE, NO CLOSURE. Both callees are ALREADY on their interfaces -- "
           "`XE_UpdateStoaValue` at `SwapperV5` and `URC_PoolValue` at `SwapperIssueV5` -- and no "
           "signature changed, so `TalosStageOne_ClientThreeV6` is neither re-sent nor "
           "superseded (a deployed interface can never be re-sent anyway). A body-only change is "
           "invisible to the interface cascade, which is what `also` is for -- same shape as the "
           "V74, V19 and V18 entries. `_dotpin.py --upgrade TS01-C3` reports NO module dot-calls "
           "it, so the dot-pin closure is this one file, and the change itself adds only "
           "`ref-SWP::`/`ref-SWPI::` modref calls -- no new dot edge. "
           "\n\n"
           "NOTE FOR THE NEXT ROUND-BUILDER: `_livemodules.py --diff` DOES NOT LIST TS01-C3, and "
           "that is correct rather than reassuring. `--diff` compares SHAPES and this round adds "
           "no function, capability or constant -- it changes two bodies. The round was therefore "
           "scoped from the MODIFICATION, as the parity model requires, and not from the diff. "
           "\n\n"
           "NO INIT, NO SCHEMA, NO TABLE WORK. No function added or removed, no new table, no "
           "column added to an existing one, no IMP registration. "
           "\n\n"
           "PINNED, AND THE PIN IS NEGATIVE-TESTED. "
           "`[6.2+3]_DPTF-SWP_Issuance-Only.repl` `<<SWP-ISSUE-STOAVALUE>>` asserts TWO things on "
           "the pool issued at `SWP|TX 04`: that the stored value is non-zero, AND that it EQUALS "
           "what `URC_PoolValue` derives right now -- because `(> 0.0)` alone would pass on a "
           "stale or wrong number. Removing the fix and re-running turns both red "
           "(`expected: 10666.892608973853458290058666, received: 0.0`), which is the evidence "
           "that the assertion is load-bearing rather than decorative; the tree was restored in "
           "the same command and the site count re-counted.",
    # NO BUMP -- body-only. See `why`.
    "interfaces": [],
    # THE WHOLE ROUND. One module, one transaction.
    "also": ["1_SOVEREIGN/STAGE_01/3_Talos/04_TS01-C3.pact"],
    "extra": [],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v74-custody-guard-admission"]["excluded"]),
}

ROUNDS["2026-12-v76-aqp-short-long"] = {
    "why": "THE AQP LONG/SHORT SPLIT. Two denormalised indexes replace two `select` scans on the "
           "stake path, a new module carries the cheap client twins, and EIGHT interfaces bump. "
           "\n\n"
           "THE MEASUREMENT THAT JUSTIFIES IT, taken on mainnet 2026-12-21 and not inferred: a "
           "`select` costs ~40,000 gas FLAT -- 40,028 for an FVT that does not exist, because the "
           "charge is OPENING the table, not reading it -- while a point read of the same answer "
           "costs ~7 gas plus 0.15 per byte. A beneficiary reassign cost 296,834 gas and 80,062 "
           "of it was two such scans. Measured end to end through Talos in "
           "`[6.2.4]_AQP-FVT.repl` `<<TX-FVT-11b-GAS>>`: SHORT 53,164 against LONG 133,224, "
           "saved 80,060 -- within 26 gas of the prediction, and a 60% cut on the operation. "
           "\n\n"
           "TWO INDEXES, AND THEY ARE NOT THE SAME KIND OF THING. `FVT|T|RPS|Lanes` backs an "
           "OPT-IN twin: nothing reads it unless a caller picks the SHORT variant, and the LONG "
           "reader is kept as the oracle the REPL suite compares against. "
           "`FVT|T|ScoreEntities` is a STRAIGHT REPLACEMENT -- the module's own internal "
           "consumers (`URC_InjectDenominatorFresh`, `URC_FarmInjectDenominatorFresh`, "
           "`URC_FvtUserStillPresent`, `URHC_BuildInjectScorePlans` and five more) now read the "
           "index, because that scan has NO CROSSOVER (the index wins until ~10,000 entities on "
           "one farm) and it was the last real scan reachable from `XI_*StakePhases`. "
           "\n\n"
           "THE SECOND ONE IS WHY `04_MANUAL` CREATES AND BACKFILLS IN ONE TRANSACTION. An empty "
           "`FVT|T|ScoreEntities` does not degrade, it LIES: every reader is `with-default-read`, "
           "`[]` is indistinguishable from `this farm employs nobody`, and "
           "`URC_InjectDenominatorFresh` over `[]` folds to 0.0 -- an inject then divides by a "
           "zero denominator and the money goes silently to escrow. That is the 2026-11-25 "
           "`dsa-capture-units` shape exactly. Proven in the REPL that a module upgrade, a "
           "`create-table` and a direct admin `write` all succeed in ONE transaction, so there is "
           "never a block in which the table exists and is empty. "
           "\n\n"
           "THE 49 CEILING IS A REAL NUMBER, NOT A COMMENT. `CT_MAX_REWARD_LANES = 49` (owner, "
           "7x7), enforced in `UEV_AddRewardLinkContext` against the per-FVT counter RPS ALREADY "
           "maintains at write time. It bounds the ENABLED set, not the rows: Pact cannot delete, "
           "so a revoked lane keeps its row forever with `reward-enabled: false`, and a farm may "
           "accumulate more than 49 rows over its life and stay legal. "
           "\n\n"
           "FOUR READERS WERE CORRECTED OUT OF THE HEAVY BAND, and the evidence is a grep. "
           "`AQP-DOM`'s `URC_EpochWindow`, `URC_BelowShare`, `URC_SumMemberBaseScores` and "
           "`URC_SumMemberBoostedScores` carried `URH_`/`URHC_` -- the SCAN band -- and NONE of "
           "them contains a `select`, a `keys` or a `fold-db`. `StoicSyntax-Prefixes.md` defines "
           "`URH_` as *\"Scan read (select / keys) -- expensive/unbounded\"*, which is TWO "
           "properties joined by a slash: a `select` is bounded in count and costs 40,000 flat, "
           "while `URC_EpochWindow` is unbounded in count and costs ~7 gas per epoch. Treating "
           "them as one class inflated the declared heaviness of every entrypoint that reaches "
           "them -- the stake path read as 8 heavy readers when only ONE was a real scan. "
           "`AcquisitionDominanceV4` carries the rename; the unboundedness is REAL and is "
           "recorded in the module rather than fixed, because the prefix system has no marker "
           "for `cheap per unit, unbounded in count`. "
           "\n\n"
           "`AQP-STAKE` IS A NEW MODULE AND THAT IS ARITHMETIC, NOT PREFERENCE. `AQP-FVT` had "
           "14,443 bytes of headroom at a measured 312,597 exec gas against a ~395 KB "
           "per-transaction ceiling, and the seventh-power size charge means its next 30 KB would "
           "have cost it roughly 900,000 gas. The new module carries ONLY the three SHORT `C_` "
           "twins; the money code is NOT duplicated -- both variants converge on the same three "
           "`XE_Reassign*WithBundles` doors on AQP-FVT, which take the already-built bundles so "
           "the authorisation stays where it belongs and only the BUNDLE CHOICE moves. "
           "`_heavy.py --check` reports `single-reaches-heavy 0` for all three, so the `C_` "
           "prefix is honest rather than aspirational. "
           "\n\n"
           "IT NEEDS TWO IMP SEATS AND NOTHING ELSE. `AQP-STAKE -> AQP-FVT` (its only protected "
           "callee) and `TS02-C3 -> AQP-STAKE` (Talos is the only client surface). Derived by "
           "`_impdiff.py`, which reports exactly these two and no others; `08_INIT` carries them. "
           "A module registered further than it calls is a standing grant nobody can see the "
           "reason for. "
           "\n\n"
           "PINNED, AND EVERY PIN WAS NEGATIVE-TESTED. 22 new assertions: "
           "`<<AQP-SHORT-001..009>>` compare both halves as SETS across every fixture FVT, "
           "`<<AQP-ML-001..007>>` build a THREE-lane farm with its index written BACKWARDS (so "
           "`compare as sets` is tested rather than asserted) plus a REVOKED lane and a DISABLED "
           "member (so the `enabled` filters are exercised against a population where they can "
           "actually drop something), `<<AQP-BD-001..006>>` prove the two settle-bundle BUILDERS "
           "are interchangeable field by field, `<<AQP-BF-001..006>>` run `04_MANUAL`'s grouping "
           "expressions CHARACTER FOR CHARACTER against the same tree -- the deploy transaction "
           "is the one producer no assertion could otherwise reach -- and `<<TX-FVT-11b>>` drives "
           "the real client path and puts the slice back, asserting the tree is unchanged. "
           "\n\n"
           "THE FIRST ORACLE WAS WORTHLESS AND THAT IS WHY THE REST ARE NOT. It passed against a "
           "deliberately broken SHORT reader, because every organic fixture FVT holds exactly ONE "
           "lane and the sabotage was guarded on `length > 1`. Replaced with a count equality "
           "over the whole tree, re-sabotaged, and confirmed RED on four assertions naming all "
           "seventeen farms. "
           "\n\n"
           "AND ONE REAL DEFECT WAS FOUND BY THE SUITE RATHER THAN BY REVIEW: index maintenance "
           "in `XI_ToggleScoreEntityLink` was nested inside the `(= n 0)` counter branch, so a "
           "member toggled while carrying no earning users -- the normal case -- updated the "
           "counters and not the index. The end-of-suite oracle stayed GREEN because a later "
           "toggle repaired the row. A denormalised index must be maintained on every state "
           "change, not on every state change that also moves a counter. "
           "\n\n"
           "FOLDED IN 2026-12-21, AFTER THE ROUND WAS FIRST CUT: the EIGHT STAKE AND UNSTAKE "
           "TWINS. The first cut delivered SHORT variants for the three REASSIGNS only, which "
           "left the other half of the Elite Dispersal feature -- staking -- with no cheap path "
           "at all. Folded rather than deferred to a V77 because none of the three interfaces "
           "involved is LIVE yet (`AcquisitionStakeV1`, `AcquisitionFarmsVaultsTreasuriesV16`, "
           "`TalosStageTwo_ClientThreeV22`), so per the versioning policy they are edited in "
           "place and the cascade is paid ONCE rather than twice. "
           "\n\n"
           "ONE READER EXPLAINED ALL ELEVEN, AND THAT IS WHY THIS WAS SMALL. Measured across the "
           "whole static call graph, every stake-family entrypoint -- four stakes, four unstakes, "
           "three reassigns -- reaches EXACTLY ONE heavy reader, and it is the same one: "
           "`URHC_BuildStakeSettleBundle`. Nothing else in any of those trees scans, because "
           "`XI_*StakePhases` already reaches ZERO after the score-entity index landed. So the "
           "doubled prefix was honest, and removing it is a one-call lift rather than a rewrite. "
           "\n\n"
           "THREE DOORS, EIGHT ENTRYPOINTS. Stake and unstake are the same recipe with "
           "`direction` flipped; DPSF and DPNF the same recipe with `son` flipped. AQP-FVT gains "
           "THREE `XE_*StakeFlowWithBundle` doors, AQP-STAKE gains eight `C_` entrypoints over "
           "three shared `XI_1|` recipes, and TS02-C3 gains eight wrappers. A stake takes ONE "
           "bundle where a reassign takes two -- the only structural difference from the reassign "
           "doors. Routing eight entrypoints through three recipes is deliberate: a future edit "
           "that puts a scan back under either turns `_heavy.py --check` red on all eight at once. "
           "\n\n"
           "MEASURED, `[6.2.4]` `<<TX-FVT-11d-GAS>>`: SHORT stake 54,642 against LONG 94,598, "
           "saved 39,956 -- a 42% cut. Half the reassign's 80,060, and exactly as predicted: a "
           "stake settles ONE beneficiary and removes one scan, a reassign settles two and "
           "removes two. "
           "\n\n"
           "WHY THE PER-LEG PRICE IS THE WHOLE POINT. Elite Dispersal fans one amount across "
           "every standard account holding >= 1.0 TOTAL Elite Auryn -- measured on mainnet "
           "2026-12-21, 220 of 237 accounts -- so one dispersal is 220 transactions. StoaChain "
           "mines ~1.84M gas per 30-second block, so the leg price IS the wall clock: ~13 LONG "
           "reassigns per block against ~34 SHORT, i.e. ~8.5 minutes against ~3.5 for 220 legs. "
           "\n\n"
           "`_heavy.py --check` reports `single-reaches-heavy 0` with all 22 new entrypoints in "
           "the graph, and `<<TX-FVT-11d>>` drives the real client path in BOTH directions and "
           "asserts the fixture tree is restored to the byte -- the stake, the unstake and both "
           "gas probes net to zero by construction.",
    "interfaces": ["AcquisitionSchemasV12", "AcquisitionScoresV18",
                   "AcquisitionRewardPerShareV18", "AcquisitionVacateV14",
                   "AcquisitionRewardEvictionV6", "AcquisitionDominanceV4",
                   "AcquisitionStakeV1", "TalosStageTwo_ClientThreeV22"],
    "also": [
        # THE NEW MODULE. In no cascade -- nothing names AcquisitionStakeV1 but itself and Talos.
        "1_SOVEREIGN/STAGE_02/2_Core/03_AQP/05b_STAKE.pact",
    ],
    # 09_AQP-INFO IS IN NO DEPLOY CHAIN AND MUST SHIP ANYWAY. It names five of this round's
    # bumps and only re-points modrefs, so `--diff` reports it as shape-identical -- which is
    # exactly the understatement `HOW-DEPLOY-ROUNDS-WORK.md` warns about. It cannot go in
    # `also`, because the planner has no position for a module it never globbed: it has to be
    # ANCHORED, after Talos, because its `INFO_` previews call TS02-C3.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v75-issuance-stoa-value"]["excluded"]),
}


ROUNDS["2026-12-v80-inject-goes-short"] = {
    "why": "THE INJECT BECOMES SHORT, AND A SUBSYSTEM IS DELETED TO DO IT. The deb-staleness "
           "machinery -- latch, unstale, fix-chunk, forced-fix penalty -- is gone, replaced by "
           "eager propagation at the moment the inputs move. "
           "\n\n"
           "THE MEASUREMENT THAT FORCED IT, and it is not a slowness complaint. On OuroLpFarm the "
           "freshness GATE inside `CC_Inject` measured 2,115,859 of 2,140,625 gas -- 99% of the "
           "call -- AND RETURNED ZERO. Every door was behind that gate, including "
           "`CCp_InjectFixChunk`, the door whose entire reason to exist is paging the work the "
           "gate found. The call was IMPOSSIBLE, not expensive, and no cheaper check exists: "
           "conservation forces the inject divisor to be exact, so the RPS-style laziness that "
           "works everywhere else in AQP cannot apply here. "
           "\n\n"
           "SO THE CONDITION IS REMOVED RATHER THAN THE CHECK. Deb and boost multipliers apply "
           "only to ALLOCATED score entities, allocation capacity is read LIVE from the Elite "
           "tier instead of stored, and the two inputs that can move -- Elite-DEB and the anchor "
           "aggregate promile -- are propagated by the transaction that moves them. A score "
           "becomes INCAPABLE of going stale rather than cheap to check. Measured after: "
           "`<<SCALE-INJ-SHORT>> gas=29222 (50 stakers, 0 stale)`, O(1) in membership, against "
           "2,140,625 before. The scale fixture's PREMISE inverted -- it existed to prove the "
           "scan found staleness, and now asserts there is none to find. "
           "\n\n"
           "`TS02-C4` IS A NEW MODULE AND THE LAYER CAKE IS WHY. The Elite-DEB tier lives in "
           "Stage 1 and the scores it multiplies live in Stage 2, so \"refresh when the tier "
           "moves\" cannot be a hook inside DPTF or DALOS -- Stage 1 calling Stage 2 is the "
           "forbidden direction and deploy order makes it literally impossible. Talos sits above "
           "both, so an orchestrated leg is the ONE legal shape. Hence seventeen `ELITE|C_*` "
           "entrypoints that are the generic op PLUS a resettle leg. "
           "\n\n"
           "THE PARTITION IS TOTAL AND BOTH SIDES READ THE SAME PREDICATE. `TS01-C1`/`TS01-C2` "
           "refuse when an id (or ANY id in a list, or EITHER rbt of a pair) is an Elite variant "
           "and NAME the replacement; `TS02-C4` requires that at least one IS. Exact "
           "complements, so every input has exactly one legal door and no input has two. Owner "
           "ruling 2026-12-23 on the list form: *\"if at least one dptf id is EA, then the Elite "
           "counterparts would have to be used\"* -- ANY, not ALL, because one Elite id among "
           "nine ordinary ones moves an Elite total just as surely. "
           "\n\n"
           "ONE UNMODIFIED CORE PER OPERATION. Every orchestrated door calls the same "
           "`ref-TFT::C_*` / `ref-ATSU::C_*` the generic one does; what is duplicated is the "
           "shell. The money has ONE implementation, and the difference between the two doors is "
           "orchestration only. "
           "\n\n"
           "THE GUARD NECESSARILY LANDS BEFORE ITS REPLACEMENT EXISTS, which is what "
           "`ELITE|T|Orchestration` is for. `TS01-C1` is Stage 1 and `TS02-C4` is Stage 2, so an "
           "unconditional refusal would make every Elite-Auryn movement impossible for the "
           "length of the round -- INCLUDING THE ROUND'S OWN INIT. It broke nineteen "
           "Stage-1-only REPL suites on seeding transfers that run before any score exists to "
           "protect. `04_MANUAL` throws the switch LAST, and `A_SetOrchestrationLive false` "
           "reopens every generic door in one transaction. "
           "\n\n"
           "WHAT MAKES THE LEG AFFORDABLE: BOTH \"AT LAST INTERACTION\" VALUES WERE ALREADY "
           "STORED. The Elite-DEB sits on the DALOS Elite row and the aggregate promile on "
           "`ANK|T|UserBoost`, each rewritten by the very core the leg brackets -- so reading "
           "before and comparing after needs NO new column. On the common path each gate is one "
           "decimal comparison and no write, and the resettle collects NO IGNIS, so an Elite "
           "transfer is quoted exactly what the generic one was. "
           "\n\n"
           "THE PROMILE GATE HAD TO MOVE, and the bug is instructive. Placed inside "
           "`XI_ResettleUserBoostClass` it was DEAD: the sync core had already rewritten the "
           "aggregate, so pre == post always and the walk was always skipped. It belongs in the "
           "Talos wrapper, which BRACKETS the sync rather than living inside it. Caught by "
           "`<<RP-5>>` going red, not by review. "
           "\n\n"
           "`DPTF|C_ClearDispoForeign` IS DELETED WITH NO REPLACEMENT -- the only client-visible "
           "removal outside AQP, and it is in STAGE 1. Owner ruling 2026-12-24: *\"the executor "
           "and executee is one and the same ... No one can execute a dispo clearing on someone "
           "else.\"* `DPTF|C>CLEAR-DISPO` now enforces `executor == executee` IN THE CORE, which "
           "made the three-account door unable to do anything but abort. Its IGNIS price key "
           "(51.0) and its `INFO_` preview go with it. Naming a deleted member is a LOAD-TIME "
           "error that `try` cannot catch, so anything calling it breaks at the deploy instant. "
           "\n\n"
           "TWELVE OF SEVENTEEN NEW ENTRYPOINTS HAD NEVER BEEN EXECUTED when the partition was "
           "declared finished -- they compiled, type-checked, resolved every modref, satisfied "
           "`_callarity`/`_executorenforced`/`_conformance`/`_xprotect` and passed a GREEN GATE "
           "while never being called. That gap hid TWO REAL DEFECTS: `ELITE|C_Transmute` and "
           "`ELITE|C_ClearDispo` returned the resettle leg's string instead of the collect's "
           "result, because appending the leg made the LEG the last form. Type-correct, "
           "arity-correct, and wrong. `TX-C4-DOORS` now EXECUTES all seventeen -- eight succeed "
           "and move real Elite-Auryn under `rollback-tx`, eight are domain refusals quoted from "
           "real runs. Sabotage-checked, and the sabotage found the suite's own limit: the "
           "`ClearDispo` door stays GREEN under the identical defect, because a refusal door "
           "never returns a value to be wrong about. "
           "\n\n"
           "THE ALLOCATION TABLES MUST EXIST BEFORE ANY STAKE (`02_MANUAL`), the AppReads must be "
           "rebound before any read (`03`), and the switch must be thrown only after `01` has "
           "landed (`04`). Arming it earlier points every generic door at a module that is not "
           "on chain.",
    "interfaces": ["AcquisitionSchemasV12", "AcquisitionScoresV18",
                   "AcquisitionRewardPerShareV19", "AcquisitionRewardCostsV6",
                   "AcquisitionRewardEvictionV7", "AcquisitionFarmsVaultsTreasuriesV17",
                   "AcquisitionVacateV15", "AqpMtxV3", "DispenserV14", "EliteV3",
                   "TalosStageOne_ClientOneV5", "TalosStageOne_ClientTwoV7",
                   "TalosStageTwo_ClientThreeV22", "TalosStageTwo_ClientFourV2",
    ],
    # `02_IGNIS.pact` NAMES NO BUMPED INTERFACE and must ship anyway: the round DELETES eight of
    # its price keys (seven inject/unstale doors plus `DPTF|C_ClearDispoForeign` at 51.0), removes
    # the "unstale" deterrence category, and adds `AQP-FVT|C_Inject : 11.0`. A price key for a
    # deleted entrypoint is not merely stale -- `_pricesync.py` is gate-fatal on it, and more to
    # the point a priced-but-absent door is a quotable operation that cannot be run.
    "also": ["1_SOVEREIGN/STAGE_01/2_Core/02_IGNIS.pact"],
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v76-aqp-short-long"]["excluded"]),
}
# THE TWO APPREADS THIS ROUND BREAKS ARE SHIPPED BY HAND, AND THAT IS WHY THEY ARE EXCLUDED HERE
# RATHER THAN MISSING. `14_O-UI-FOURTEEN` binds `AcquisitionScoresV17` and `15_O-UI-FIFTEEN` binds
# `AcquisitionRewardPerShareV18`; this round bumps both, so a modref naming the superseded version
# cannot bind and aborts with `The argument is modref but the expected type is modref` -- an error
# that names NEITHER version. That single abort darkens Boosters, Scores, Acquisition Pools and
# Delegated Score Aggregators at once. It is the V78 defect, verbatim.
#
# They cannot ride a generated batch: AppReads load from `modules/APPREADS-OuronetUI.repl` and are
# in NO DEPLOY CHAIN, which is exactly what the planner reports about them. So the round carries
# `12_APPREADS_repair.pact` instead, and these lines are what keep "shipped by hand" from reading
# as "forgotten" -- the planner's own words for the alternative: *an absent module is
# indistinguishable from a forgotten one.*
ROUNDS["2026-12-v80-inject-goes-short"]["excluded"].update({
    "2_CITIZEN/Stage_Z/AppReads/OuronetUI/14_O-UI-FOURTEEN.pact":
        "SHIPPED BY HAND as Deploy/PureV80/12_APPREADS_repair.pact -- in no deploy chain, and it "
        "MUST be rebound (AcquisitionScoresV17 -> V18) or every Scores/Boosters read aborts.",
    "2_CITIZEN/Stage_Z/AppReads/OuronetUI/15_O-UI-FIFTEEN.pact":
        "SHIPPED BY HAND as Deploy/PureV80/12_APPREADS_repair.pact -- in no deploy chain, and it "
        "MUST be rebound (AcquisitionRewardPerShareV18 -> V19) for the same reason.",
})

ROUNDS["2026-12-v81-elite-choke-point"] = {
    "why": "ONE HOOK REPLACES EVERY ENUMERATION. The owner's rule is one sentence -- *\"If an "
           "operation modifies the amount of total elite auryn on an account or on multiple "
           "accounts, it must trigger elite account update and with it the update of scores\"* -- "
           "and V80 answered it with a PARTITION: guard each generic door, twin it on TS02-C4. "
           "V81 answers it with a CHOKE POINT, after the owner asked the prior question: *\"Isn't "
           "there a single choking point that could trigger this? And if there isn't, shouldn't "
           "we add one?\"* "
           "\n\n"
           "THERE IS, AND THERE ARE EXACTLY TWO. `DPTF::XI_UpdateBalance` has two callers and "
           "`DPOF::XI_UpdateAccountSupply` four, all internal to their own modules, and they are "
           "the ONLY per-account balance writers in the system. So an operation that changes an "
           "account's Elite-Auryn total without passing through one of them would have to change "
           "it without writing a balance -- which means it did not change it. The guards "
           "ENUMERATE doors; the hook ENCLOSES them. "
           "\n\n"
           "WHY A STORED TOTAL IS THE ENABLER AND NOT A CONVENIENCE. Neither choke point can "
           "COMPUTE the total: DPTF cannot read DPOF's buckets and nothing below them can read "
           "either, so a hook that must ask \"what is the total now\" is architecturally "
           "impossible. An ADJUSTING hook needs only the delta and whether the id is Elite-class. "
           "Storing the running total turns an impossible read into a possible write. "
           "\n\n"
           "WHAT BECOMES CORRECT BY CONSTRUCTION RATHER THAN BY DISCIPLINE: `DEMIPAD|C_Deposit`, "
           "which reaches `TFT::C_Transfer` directly and bypasses the guarded TS01-C1 door "
           "entirely; `ATS|A_KickStart` and the frozen/sleeping liquidity doors, exempt by owner "
           "ruling rather than by proof; and 51 registered AQP/SWP entrypoints. All of them write "
           "a balance, so all of them land in the hook. "
           "\n\n"
           "THE 34 GUARDS AND TWINS STILL SHIP AND MUST. The score RESETTLE lives on TS02-C4 in "
           "Stage 2, and a Stage-1 module calling Stage 2 is the forbidden direction -- deploy "
           "order makes it impossible. The hook owns the TIER; the twins own the SCORES. Neither "
           "replaces the other. Eleven DPOF doors had NO orchestrated twin at all before this "
           "round: the whole ortofungible half of the Elite class was unguarded, and "
           "`V|ELITEAURYN` exists on chain. "
           "\n\n"
           "THE STATE IS THREE FIELDS ON LIVE DALOS TABLES, NOT THREE NEW TABLES, AND THAT "
           "AVERTED THE ROUND'S WORST HAZARD. `with-default-read` defaults an absent ROW; on an "
           "absent TABLE it ABORTS -- and `URC_IzEliteAurynClass` is read inside every "
           "per-account balance write of every token. A new table meant that between DALOS's "
           "upgrade and its `create-table` transaction EVERY TRANSFER ON CHAIN FAILS. Every prior "
           "entry in `_tableevidence.py`'s queue was for a table read only by new code paths. So: "
           "`elite-total` on `DALOS|AccountSchemaV2` beside `ouroboros` and `ignis`, "
           "`elite-id-set` + `elite-choke-point` on `DALOS|PropertiesSchema`. An absent COLUMN "
           "reads as `{}` and the reader defaults it -- verified in a REPL first, not reasoned. "
           "\n\n"
           "THE REGISTRY STAYS WITH DPTF, THE CACHE SITS AT THE BOTTOM. DPTF owns the counterpart "
           "columns, so `URC_RecomputeEliteIdSet` derives the set there and "
           "`XI_SyncEliteIdSet` writes it from all SIX counterpart-link writers -- the complete "
           "set of paths that can change the class, since links are create-only and admin-gated. "
           "The cache lives in DALOS because DPTF, DPOF, ELITE, TFT and every Talos guard all ask "
           "it and DALOS is the only module all of them sit above. Writes as deep as the data, "
           "reads as low as the readers. "
           "\n\n"
           "FOUR COPIES OF ONE PREDICATE BECOME ONE, and that was the WRONG-deb defect rather "
           "than a tidiness complaint. `URC_IzIdEA`, `TFT::URC_AreTrueFungiblesEliteAurynz` and a "
           "five-of-seven version in archived DPMF each kept a hand-written counterpart list, and "
           "TWO OF THEM OMITTED BLESSING -- so blessing 100 of 1000 read as a total of 900 and "
           "the DEB FELL WITH IT, on a permissionless op, with nothing having left the account. "
           "It read correct only because no blessed Elite counterpart has ever been created. "
           "`_eliterule.py` now asserts the survivors do NOT enumerate: checking a copy for "
           "completeness ACCEPTS the copy. "
           "\n\n"
           "FOUR MORE LIVE DEFECTS GO WITH IT. `ELITE|C_Mint`/`C_Burn` reached NO tier update at "
           "all -- `05_DPTF.pact` contains one occurrence of the string \"Elite\", a comment -- so "
           "their resettle compared the stored row against itself and could never fire, on the "
           "live 474k mint path. `ELITE|C_Wipe`/`C_WipeSlim` had the resettle BEFORE the tier "
           "rewrite, the same tautology from the other side; mechanically verified against all 16 "
           "resettle sites as the only two inversions. `ELITE|C_UpdateEliteAccountSquared` did "
           "not exist, so the two-account REPAIR door was itself a way to leave scores stale. And "
           "`TFT::URC_AreTrueFungiblesEliteAurynz` answered TRUE for BAR -- the fix applied to "
           "`URC_IzIdEA` on 2026-12-23, never carried to the copy. "
           "\n\n"
           "`ATS|C>ADD-REWARD-TOKEN` AND `UEV_IssueData` NOW REFUSE AN ELITE-CLASS REWARD TOKEN. "
           "Six ATS doors are exempt because they move RT-role ids only, and the existing prefix "
           "ban (`F| R| B| S| W| P|`) does not cover the BARE Elite id -- so one owner-signed "
           "`ATS|C_AddSecondary` would have made all six Elite-moving at once with no guard in the "
           "family to catch it. The RBT side is deliberately NOT barred: Elite-Auryn IS the "
           "reward-bearing token of EliteAuryndex, which is the pair this orchestration exists "
           "for. "
           "\n\n"
           "STEP 02 IS A BACKFILL AND IT IS A TOP-LEVEL BLOCK, NOT A MODULE FUNCTION -- "
           "StoicSyntax 7.24. An `A_BackfillEliteTotal` was written on DALOS and TS01-A and "
           "`_fixupcanon.py` refused it the same day: Pact cannot remove a definition from a "
           "deployed module, and DALOS is the worst place in the system to spend permanent "
           "headroom. The totals are summed OFF CHAIN because no module below DPTF and DPOF can "
           "sum what it stores -- but a TOP-LEVEL BLOCK is a transaction rather than module code, so it "
           "has no deploy-order constraint and reads DPTF and DPOF by fully-qualified name. Step 17 "
           "is therefore SELF-COMPUTING and carries no literals, which is what removes the "
           "regenerate-before-sending instruction the first cut depended on. "
           "\n\n"
           "ORDER: the backfill runs AFTER every module deploy. The field design makes the window "
           "benign -- a movement before it computes `0 + delta` and the backfill overwrites with "
           "an absolute -- so placing it last also repairs anything that moved during the round. "
           "Verify with `_elitedrift.py --verify` afterwards; its non-vacuity run is what proves a "
           "clean sweep means something.",
    "interfaces": ["OuronetDalosV5", "DemiourgosPactTrueFungibleV6",
                   "TalosStageOne_AdminV3", "TalosStageTwo_ClientFourV2",
                   # ADDED AFTER THE FIRST CUT, and the tool is the only reason it is here.
                   # `UEV_IzNotEliteAuryn` -- the ID-keyed Elite guard the seventeen VST doors
                   # need, since TS01-C2 previously had only the PAIR-keyed `UEV_NoEliteRbt` --
                   # is a new INTERFACE MEMBER, so live and tree disagree on signatures and a
                   # bump is owed. `_liveinterfaces.py --check` reported it as
                   # `SIGNATURES DIFFER ... [tree +1 member(s) vs live]`, one line below eleven
                   # `EMITTED BUT LIVE` findings whose repair is the OPPOSITE -- pin them. Pinning
                   # this one would have shipped forty files against a contract the chain does not
                   # have, which is what the tool's own message says never to do.
                   "TalosStageOne_ClientTwoV8",
                   # ADDED 2026-12-26 BY THE DEAD-CODE CUT. `UC_ContainsEliteAurynz` on TFT became
                   # unreachable once the three tier-update helpers were removed -- its only two
                   # callers existed to decide whether to call them -- so it is deleted, which is a
                   # REMOVED interface member and therefore a bump.
                   "TrueFungibleTransferV5",
    ],
    # `09_AQP-INFO.pact` IS IN NO DEPLOY CHAIN AND MUST SHIP. It binds the bumped DALOS interface,
    # so a modref naming V4 cannot bind once DALOS implements V5 -- and the planner reports it as
    # `MUST redeploy this round but are in NO deploy chain`, which is a refusal, not a warning.
    # Anchored after `04_TS02-C3.pact` exactly as V80 anchored it.
    "extra": [("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact", "04_TS02-C3.pact")],
    "init": [],
    "excluded": dict(ROUNDS["2026-12-v80-inject-goes-short"]["excluded"]),
}

# THE TWELVE APPREADS SHIP BY HAND IN THIS ROUND, AND THE EXCLUSION REASON THEY CARRIED WAS FALSE.
# Inherited unchanged across every round since 2026-09-24, it read: "HELD BACK (owner) -- read-layer
# migration in progress personally, page by page. Swept for tree hygiene only; NOT LIVE, not in this
# round."
#
# MEASURED ON MAINNET 2026-12-26, and both halves of that sentence are wrong:
#   * ALL TWELVE ARE LIVE. `describe-module` answers for every one of them.
#   * THERE IS NO PENDING MIGRATION IN THEM. Live-vs-tree function sets are IDENTICAL for all
#     twelve -- 0 added, 0 removed. The only difference is modref ANNOTATIONS, which the interface
#     bumps of the intervening rounds moved. The drift is NAME-ONLY, so shipping them is mechanical.
#
# WHY THAT MATTERED. The owner asked why PureV69 needed sending when its modules were already
# deployed -- and the premise was right: V69's `coin`/UNITY transactions ARE on chain (verified:
# `coin` carries `XE_MintBlock` and `zombie-rewards`, `stoa-ns.UNITY` implements `UnityMakerV2`
# and declares `UNITY|FreeMove`). Its DEPLOY.md still said "02-06 ARE NOT SENT", from 2026-12-09.
# So the follow-on is his too: a LIVE module whose source this round changes belongs in THIS round.
# That is `HOW-DEPLOY-ROUNDS-WORK.md`'s own invariant -- the modification dictates the round.
#
# THEY CANNOT RIDE A GENERATED BATCH: AppReads load from `modules/APPREADS-OuronetUI.repl` and are
# in NO deploy chain, which is exactly what the planner reports about them. Emitted instead by
# `_appreads.py --emit`, which copies the module body from source and STRIPS the interface (live;
# Pact cannot upgrade an interface). Hand-copying is what shipped two modules two interface
# versions behind in PureV76 and took mainnet down on 2026-12-22.
#
# TWO TRANSACTIONS, NOT ONE, AND BALANCE IS WHY. 311 KB in a single transaction costs
# ~374,000 gas in size charges -- the charge grows as the SEVENTH POWER -- against ~6,000 for two
# balanced halves. Split 137 KB / 164 KB.
ROUNDS["2026-12-v81-elite-choke-point"]["excluded"].update({
    f"2_CITIZEN/Stage_Z/AppReads/OuronetUI/{n}":
        "SHIPPED BY HAND as Deploy/PureV81/18_APPREADS_rebind_1of2.pact + 19_..._2of2.pact -- in no "
        "deploy chain. LIVE on mainnet and bound to superseded interface versions; drift is "
        "NAME-ONLY (live and tree function sets identical, measured 2026-12-26)."
    for n in ("01_O-UI-ONE.pact","02_O-UI-TWO.pact","03_O-UI-THREE.pact","04_O-UI-FOUR.pact",
              "07_O-UI-SEVEN.pact","08_O-UI-EIGHT.pact","09_O-UI-NINE.pact","10_O-UI-TEN.pact",
              "12_O-UI-TWELVE.pact","13_O-UI-THIRTEEN.pact","14_O-UI-FOURTEEN.pact",
              "15_O-UI-FIFTEEN.pact")
})


def round_modules(rnd):
    """Modules that must redeploy this round: those naming any bumped interface."""
    # AN EMPTY CASCADE MEANS NOTHING, NOT EVERYTHING. `"|".join([])` is `""`, and `re.compile("")`
    # matches every file — so a round that bumps NO interface silently selected the entire tree.
    # Measured 2026-11-02 on V19, whose only change is a module body: it emitted 25 transactions,
    # the whole from-scratch pipeline, instead of the one its `also` names. The failure is quiet
    # and in the dangerous direction — a round that ships more than it meant to looks like a
    # thorough round.
    #
    # A round with no bumped interface is legitimate (V19 is one) and must lean entirely on
    # `also`, which is applied by the caller.
    if not rnd["interfaces"]:
        return set()
    pat = re.compile("|".join(re.escape(i) for i in rnd["interfaces"]))
    hit = set()
    for top in ("1_SOVEREIGN", "2_CITIZEN"):
        for d, _, fs in os.walk(os.path.join(ROOT, top)):
            if os.sep + "Audit" in d + os.sep:
                continue
            for f in fs:
                if f.endswith(".pact") and pat.search(
                        open(os.path.join(d, f), encoding="utf8", errors="replace").read()):
                    hit.add(os.path.normpath(os.path.join(d, f)))
    return hit
CHAINS = ["deploy-stage01.repl", "deploy-stage02.repl"]

# StoaChain's block gas limit is 2,000,000. The default leaves 15% for per-transaction overhead
# the REPL gas model does not account for. Raise it only after a testnet run says you can.
BLOCK_LIMIT = 2_000_000
DEFAULT_BUDGET = 1_700_000

# A SECOND CONSTRAINT, AND IT IS NOT MEASURED ANYWHERE IN THIS REPO.
#
# Gas is one limit; the transaction's BYTE SIZE is another, and nothing in the tree records what
# StoaChain's is. The docs' "~150k deploy size cap" refers to Kadena's block GAS limit, not bytes
# -- a conflation worth knowing about, because batching on gas alone produced a 1.4 MB transaction
# here before this cap existed.
#
# MEASURED 2026-09-21, owner's Pact code editor, on the emitted `01_deploy.pact`:
#
#     316.6 KB   7,222 lines
#     GAS  exec ~275.5K (est)  +  size ~411.1K  =  686.7K  of  2.00M
#     "Room for about 1,274 more lines"  (ceiling ~8,496 lines)
#
# Two things follow, and only two. **Gas is not the binding constraint at this size** -- 686.7K of
# 2.00M is a third of the budget, so the "~150k" figure in the docs is neither a byte limit nor the
# ceiling that matters here. And the editor's own ceiling, ~8,500 lines, is NOT the gas limit
# either: scaling 686.7K by 8,496/7,222 gives ~808K, nowhere near 2.00M. So something else binds
# first, and THIS REPO DOES NOT KNOW WHAT. Do not model it from these two numbers; two points fit
# any curve.
#
# Older evidence, consistent with the above: `04_RPS.pact` is 304,738 bytes and deploys.
#
# The default below sits just above that, so every emitted transaction is no larger than a payload
# already proven to deploy, and comfortably under the ~372 KB the editor's line ceiling implies.
# That is evidence, not a specification. `--maxbytes 0` disables the constraint entirely.
# RAISED 320,000 -> 345,000 on 2026-11-08, because TWO MODULES NOW EXCEED THE OLD CAP ON THEIR
# OWN and a module cannot be split -- `05_FVT.pact` at 334,831 bytes and `02_SCORE.pact` at
# 320,196. Raising HEADER_RESERVE does nothing for those: the planner reported both "OVER BUDGET
# ALONE".
#
# THE OLD CAP WAS CONSERVATIVE BY ITS OWN ADMISSION -- justified by evidence (`04_RPS.pact` is
# 300,970 bytes and deploys) rather than by a limit. The limit is computable. Fitting the wallet's
# two calibration points gives
#
#     gas_size(S) ~= 95_225 * (S_KB / 256) ** 7
#
# and this model reproduces the wallet's own stated ceiling exactly: the size charge alone reaches
# 2.00M at 404,983 bytes (395 KB). Measured against it:
#
#     05_FVT.pact     334,831 B -> size ~528,143 + exec 309,626 =   837,769  (41.9% of 2.00M)
#     02_SCORE.pact   320,196 B -> size ~386,263 + exec 269,902 =   656,165  (32.8%)
#     this cap        345,000 B -> size ~651,186 + exec 350,000 = 1,001,186  (50.1%)
#
# So the worst transaction this cap admits still leaves half the block budget unused, and the cap
# sits 15% below the hard ceiling rather than 21% as before.
#
# DO NOT RAISE THIS FURTHER TO SAVE TRANSACTIONS. The charge is SEVENTH-POWER, so the curve is
# vicious right where it matters: 345,000 costs 651K in size gas, 395,000 costs ~1.86M. Minimise
# Sum(size^7), not file count.
#
# RAISED AGAIN 345,000 -> 355,000 on 2026-11-09, and the cause is worth recording because it is
# the SECOND raise in two days and both were forced by the same mechanism. The S1 absent-column
# fix added 5,893 bytes to `04_RPS.pact` (342,959 B), which emits at 345,616 -- 616 bytes over the
# cap set the day before. A single module cannot be split across transactions, so the cap either
# admits it or the round cannot ship at all. Measured against the model:
#
#     04_RPS.pact     345,616 B -> size ~659,369 + exec 328,763 =   988,132  (49.4% of 2.00M)
#     this cap        355,000 B -> size ~794,700 + exec 350,000 = 1,144,700  (57.2%)
#
# Still under 60% of the block budget, and 12% below the 404,983-byte hard ceiling.
#
# SET TO THE MINIMUM THAT ADMITS THE MODULE, AND THAT CHOICE WAS MEASURED, NOT ASSUMED. The first
# cut of this raise used 355,000 -- a round number with room to spare -- and the extra room let
# the PACKER MERGE two transactions, which at seventh power is not free:
#
#     cap 347,000  ->  26 transactions, total size gas 4,276,730
#     cap 355,000  ->  25 transactions, total size gas 4,911,488   (+634,753 for one fewer tx)
#
# That is this file's own rule ("minimise Sum(size^7), not file count") charging 634K gas for
# 8,000 bytes of unneeded headroom. A cap is a CEILING FOR THE INDIVISIBLE MODULE, not slack for
# the planner to spend. Raise it by the smallest amount that admits the largest module and
# re-measure the total.
#
# RAISED A THIRD TIME 347,000 -> 350,000, SAME DAY, AND THE PREVIOUS NOTE PREDICTED IT. It said
# the headroom was 1,384 bytes and that "the NEXT edit of any size to that module trips this check
# again -- which is the real signal, and it is not 'raise the cap a third time'." The next edit
# was the exact-dormant fix to `UM_FVT|BackfillS1Counters`, it tripped the check, and the cap was
# raised a third time anyway. The note is kept rather than softened, because being right about
# this and doing it regardless is the fact a reader needs.
#
# WHAT IT COST, MEASURED:
#
#     cap 347,000  ->  26 transactions, total size gas 4,326,354   (fails: 04_RPS does not fit)
#     cap 350,000  ->  25 transactions, total size gas 4,716,605   (+390,251, one fewer tx)
#
# CORRECTED: the first cut of this note read "26 transactions ... 4,730,561 (+404,207)" and
# concluded "same transaction COUNT, more gas". Both numbers were wrong, and for a reason worth
# recording: the count was taken with `ls *.pact`, which included a STALE 26th file left behind by
# the previous generation at the old cap. `--check` reports exactly that as an ORPHAN and did so
# the moment it was run. So the measurement was off because it counted the directory instead of
# asking the tool -- in a comment whose whole purpose is to justify a number.
#
# The real effect is the one this file already warns about three paragraphs up: a looser cap lets
# the packer MERGE, and at seventh power one fewer transaction costs ~390K gas. That is the trap
# stated in the header -- "fewer transactions is the WRONG target" -- being paid deliberately,
# with the figure attached, rather than discovered later.
#
# IT WAS PAID ONLY AFTER TRIMMING FIRST. ~1,400 bytes of `@doc` prose came out of the backfill and
# moved to `Deploy/PureV26/04_deploy_THEN_fixup_s1-counters.pact`, which is where a deploy operator
# reads it anyway; that got the emitted file from 349,939 to 348,949, still 1,949 over. The
# remaining choice was between deleting the record of a defect that cost a 16h chain halt and
# paying 404K gas on a FROM-SCRATCH round that only a virgin devnet bring-up ever sends. The live
# upgrade round is unaffected -- `Deploy/PureV26` keeps 9 transactions and the same packing,
# because 04_RPS sits alone in its batch and 04+05 (395 KB) exceeds any cap under consideration.
#
# THE STRUCTURAL ANSWER IS STILL THE ONE BELOW, and it is now overdue rather than foreseeable.
#
# AND 04_RPS HAS NOW OVERTAKEN 05_FVT AS THE LARGEST MODULE IN THE TREE, which promotes the
# warning below from one module to two. TREAT BOTH AS STANDING WARNINGS:
#
#     04_RPS.pact   342,959 B -> 85% of the 404,983-byte hard ceiling
#     05_FVT.pact   334,831 B -> 83%
#
# Both grow every round and both will eventually need SPLITTING INTO TWO MODULES, which is an
# interface cascade and not a formatting exercise, so it is better planned than discovered. The
# useful warning sign is this comment block itself: it has now been edited twice in two days, each
# time to admit a module that outgrew the previous cap. A cap that tracks the tree is not a
# budget. There are ~59,000 bytes of headroom left on 04_RPS before the ceiling is REAL -- at
# which point no raise helps and the only option is the cascade.
# RAISED 350,000 -> 360,000 on 2026-11-24, for the ONE reason this cap has ever been raised:
# a module exceeds it ON ITS OWN, and a module cannot be split. `02_SCORE.pact` is 356,326 bytes
# after PureV39's shape readers (+12,177), and it was ALREADY within 5,851 of the old cap at HEAD
# -- so this was due regardless of which round arrived next. Raising HEADER_RESERVE does nothing
# here; the planner reported it OVER BUDGET ALONE, and the overshoot simply moved from emitted
# file 15 to 16.
#
# MEASURED AGAINST THE GAS MODEL, not assumed:
#
#     350,000 B -> size ~720,191 + exec ~350,000 = 1,070,191  (53.5% of 2.00M)   old cap
#     358,137 B -> size ~845,894 + exec ~358,137 = 1,204,031  (60.2%)            02_SCORE emitted
#     360,000 B -> size ~874,866 + exec ~360,000 = 1,234,866  (61.7%)            new cap
#
# So the worst transaction this cap admits uses under two thirds of the block. The cap is still
# BELOW the point where a transaction stops being deployable at all, which the same model puts at
# 392,538 bytes (size + exec = 2.00M) -- solved numerically, not extrapolated.
#
# AND THIS IS THE FINDING THAT MATTERS MORE THAN THE CONSTANT. `02_SCORE.pact` now has ~36,200
# bytes of headroom before it is UNDEPLOYABLE BY ANY MEANS. No cap change helps past that point
# and neither does splitting the transaction -- the only remedy is splitting the MODULE, which
# cannot be done cheaply: a Pact module's name IS its storage identity, so the 13 tables
# `02_SCORE.pact` owns cannot move to a differently-named module (see 04_RPS.pact's header on
# exactly this, for exactly this reason). A read-only sibling carrying no tables is the viable
# shape, and it is the next structural decision this family needs -- before the next round, not
# after the one that fails.
#
# DO NOT RAISE THIS TO SAVE TRANSACTIONS. The warning below still stands and is unaffected: the
# charge is seventh-power, so merging small transactions is expensive. This raise buys room for
# one indivisible module, not fewer files.
# RAISED 360,000 -> 368,000 on 2026-11-25, same reason and same method as the last two: a module
# exceeds the cap ON ITS OWN and a module cannot be split. `04_RPS.pact` is 358,441 bytes after
# PureV42's derived reader, emitting at 360,325 -- 325 over.
#
#     360,325 B -> size ~882,739   + exec ~360,325 = 1,243,064  (62.2% of 2.00M)   needed
#     368,000 B -> size ~1,028,000 + exec ~368,000 = 1,396,000  (69.8%)            new cap
#
# Still well under the point where a transaction stops being deployable at all, which the same
# model puts at 392,538 bytes (size + exec = 2.00M), solved numerically.
#
# THE HEADROOM IS NOW THE THING TO WATCH, NOT THE CAP. `04_RPS.pact` has ~34,000 bytes before it
# is undeployable BY ANY MEANS -- no cap change and no transaction split helps past that, because
# the only remedy is splitting the MODULE, and a Pact module's name is its storage identity: the
# tables `RPS` owns cannot move. Its own header already records why it cannot even be RENAMED.
# A read-only sibling carrying no tables is the viable shape. `02_SCORE.pact` is in the same
# position with ~36,000. Both are one busy round from forcing the decision.
# RAISED 368,000 -> 376,000 on 2026-11-30, same reason and same method as the last three: a
# module exceeds the cap ON ITS OWN and a module cannot be split. `04_RPS.pact` is 366,6xx bytes
# after the Dominance Point work (the DOMINANCE_SPLIT lane kind, the epoch opener/scalar/recorder
# and the settle hook), emitting past 368,000.
#
#     365,457 B -> size ~1,004,000 + exec ~365,457 = 1,369,000  (68.5% of 2.00M)   before this work
#     376,000 B -> size ~1,189,000 + exec ~376,000 = 1,565,000  (78.3%)            new cap
#
# Still below the point where a transaction stops being deployable at all, which the same model
# puts at 392,538 bytes (size + exec = 2.00M), solved numerically rather than extrapolated.
#
# AND THE HEADROOM WARNING FROM THE LAST RAISE HAS NOW COME TRUE, so it is restated as a finding
# rather than a caution. `04_RPS.pact` has ~26,000 bytes left before it is undeployable BY ANY
# MEANS. No further cap change helps past that and neither does splitting the transaction: the
# only remedy is splitting the MODULE, and a Pact module's name IS its storage identity, so the
# tables `RPS` owns cannot move to a differently-named module. A read-only sibling carrying no
# tables is the viable shape -- `04b_RPSC.pact` is precedent for exactly that, and the dominance
# readers for the UI preview path were placed there rather than in RPS for exactly this reason.
# THIS SHOULD BE THE LAST RAISE. The next round that touches RPS should split it instead.
DEFAULT_MAXBYTES = 376_000

# WHAT THE PLANNER MEASURES IS NOT WHAT SHIPS. `plan()` sums the size of the module SOURCES; the
# emitted transaction is those sources PLUS this tool's header (which lists every interface,
# module and table the transaction deploys, in load order) MINUS whatever `create-table` forms
# upgrade mode strips. Measured across the 22 emitted files on 2026-09-21 the net runs from
# -3,380 bytes (17_deploy, strip-dominated) to +4,857 (11_deploy, header-dominated).
#
# So the planner reserves this much headroom. It is a HEURISTIC and is treated as one: the
# emitted files are measured after writing and a file over `maxbytes` is now FATAL, not a
# warning. That ordering matters -- when the header grew on 2026-09-21 it pushed two
# transactions over the cap and the only thing that noticed was a printed line in a passing
# run. A budget enforced on a proxy is not enforced; a proxy that is CHECKED against the real
# thing is fine.
# RAISED 6,000 -> 18,000 on 2026-11-08, and the number is measured rather than chosen. The V26
# round's additions (~250 lines in 08b_EVCT alone, plus the F1/F6 guards and their comments) took
# the emitted `19_deploy.pact` to 331,542 bytes -- 11,542 OVER the 320,000 cap -- while the planner,
# which budgets on SOURCE bytes, still believed it fit. 6,000 + 11,542 = 17,542 is the floor; 18,000
# leaves a little room so the next few edits do not re-trip it.
#
# RAISING THIS IS CHEAP AND THE ALTERNATIVE IS NOT. A bigger reserve splits one more transaction,
# and the size charge grows as the SEVENTH POWER of transaction size -- so two smaller files cost
# dramatically LESS in size gas than one at the cap, not more. The instinct to keep file count down
# is backwards here; see CLAUDE.md on minimising Sum(size^7) rather than file count.
#
# RAISED 18,000 -> 30,000 on 2026-11-24, by the same method and for the same reason one step
# later. PureV39's additions -- the five `URC_ScoreEntity*` shape readers and the four model
# readers in `02_SCORE.pact`, with their comment blocks -- took the emitted `15_deploy.pact` to
# 358,137 bytes, 8,137 OVER the 350,000 cap, while the planner still believed it fit. So the
# floor is 18,000 + 8,137 = 26,137; 30,000 leaves room for the next few edits, exactly as 18,000
# did after V26's 17,542.
#
# THE PATTERN IS THE POINT. This is the THIRD time this constant has been raised by an overshoot
# (6,000 -> 18,000 -> 30,000), always discovered by the post-write measurement and never by the
# planner. That is the design working as intended -- the planner's source-byte sum is a proxy,
# the emitted size is the real thing, and the fatal check on the real thing is what makes the
# proxy safe to be wrong. A reserve that had to be RIGHT would be a worse design than one that
# is allowed to be low and is caught.
#
# NEARLY RAISED A FOURTH TIME ON 2026-12-03, AND THE REASON IT WAS NOT IS WORTH KEEPING. V60's
# first draft bumped `AcquisitionSchemasV10 -> V11`, which cascaded to three more live interfaces
# and put `AcquisitionRewardPerShareV16`'s body back into the emitted `04_RPS` transaction -- the
# interface had been STRIPPED as already-live, and a bump un-strips it. Emitted 378,633 bytes
# against the 376,000 cap. Raising this constant was the obvious move and would have been the
# WRONG one twice over: the planner had already reported the batch over budget ALONE (376,551 of
# source for one unsplittable module), so no reserve helps, and `DEFAULT_MAXBYTES` carries a
# standing instruction not to be raised again. The actual fix was upstream -- the new schema did
# not belong in a live interface at all, because no interface names it. See 08_DSA.pact {3.2}.
HEADER_RESERVE = 30_000

# ---------------------------------------------------------------------------------------------
# UPGRADE vs GENESIS, and why this tool refuses to guess which tables exist.
#
# THE 320,000-BYTE CAP IS NOW EXPLAINED, 2026-10-06. It was set "conservative ... justified by
# evidence rather than by a specification", with the real ceiling recorded as UNKNOWN. It is GAS,
# and the size charge grows as the SEVENTH POWER of transaction size:
#     gas_size(S) ~= 95_225 * (S_KB / 256) ** 7
# measured from the wallet deploy editor (3 x ~256 KB = ~285,675 gas; one 768 KB = ~202,525,154;
# implied exponent 6.97). Per-transaction ceiling ~395 KB at the 2.00M limit. The guess was nearly
# optimal. Two consequences for any future packer here: never raise this cap by extrapolating gas
# LINEARLY from one measurement, and prefer BALANCED bins -- one 320 KB file costs as much as four
# 230 KB ones. See REPL/tools/_purev3.py for the derivation and CLAUDE.md for the ruling.
#
# `(create-table X)` FAILS if X already exists. Most of Ouronet is already deployed, so a redeploy
# that carries every module's create-table calls -- which is what the first version of this tool
# emitted -- would abort on the first already-existing table.
#
# Which tables exist is a property OF THE CHAIN, and this repository cannot determine it:
#   - LIVE-INTERFACE-VERSIONS.md lists modules by the INTERFACE they implement, so utilities that
#     implement none are absent from it without being new. It is also a 2026-08-30 snapshot.
#   - `git log` for added `(deftable ...)` lines reports 42, but file reorganisations (the interface
#     embedding, the FVT/RPS split) show long-existing tables as additions. False positives.
#
# So the tool does not classify. It emits:
#   --upgrade   (default) modules only, create-tables stripped -- correct for a redeploy
#   --genesis   everything, for a fresh chain
#   --existing FILE   create-tables for every table EXCEPT those named in FILE
# and always writes Deploy/TABLES.md, which carries a ready-to-paste probe that asks the chain.
# ---------------------------------------------------------------------------------------------
TABLE_RE = __import__("re").compile(r'^\(create-table\s+([^\s)]+)\s*\)', __import__("re").M)
GASLOG = "/tmp/deploygas.log"
# THE MEASUREMENT HAS TO SURVIVE A CLEARED /tmp, and until 2026-10-18 it did not. `attach_gas`
# read its 123 readings from GASLOG and exited when the file was absent -- telling you to produce
# it with `pact _tmp_deploygas.repl`, A FILE THAT WAS NEVER COMMITTED AND DOES NOT EXIST. So the
# sequence was: reboot, `/tmp` wiped, `--check` exits 1, `_gate.py` calls that FATAL, and the only
# documented recovery names a missing file. The gate went red for a reason that had nothing to do
# with the tree, and could not be made green by following its own instructions.
#
# Now the readings are a COMMITTED ARTEFACT. `--write` refreshes it from a fresh log; `--check`
# falls back to it and stays offline, which is what the gate needs. The driver is committed too,
# as `REPL/_deploygas.repl`.
#
# WHY A SEPARATE FILE AND NOT MANIFEST.MD, which already prints per-step gas: MANIFEST.md is
# GENERATED BY THIS TOOL. Reading the gas back out of it would make `--check` compare the artefact
# to itself -- the exact defect CLAUDE.md records for `OURONET-REGISTRY.json`, where both guards
# "compare it to a copy of itself, not to the chain", so everything agreed with itself about a
# surface that had moved. A sidecar written from the MEASUREMENT keeps the comparison honest:
# regenerate MANIFEST.md from the sidecar and diff, and a stale sidecar is still a stale sidecar,
# but it is not a tautology.
GASCACHE = os.path.join(OUT, "DEPLOY-GAS.json")
GAS_SOURCE = [None]
GAS_READINGS = []


def _expand(path):
    ap = os.path.normpath(path)
    for i, ln in enumerate(open(ap, encoding="utf8", errors="replace"), 1):
        m = re.match(r'\s*\(load\s+"([^"]+)"', ln)
        if m:
            child = os.path.normpath(os.path.join(os.path.dirname(ap), m.group(1)))
            if child.endswith(".repl") and os.path.exists(child):
                yield from _expand(child)
                continue
        yield (ap, i, ln.rstrip("\n"))


# ---------------------------------------------------------------------------------------------
# EMIT SINK. Every file this tool produces goes through emit(), so `--check` can capture the
# bytes instead of writing them and compare against the committed tree.
#
# WHY THIS EXISTS. Deploy/ is GENERATED from the sovereign sources, but nothing enforced that it
# was regenerated after a source change -- so a module could be edited, gated green, and shipped
# from a stale Deploy/ file that no longer matches it. Every other generated artefact in this
# repo (IGNIS-PRICE-SHEET, REPL_SUITE_STATS, the audit book, TOOLS.md) is diffed by the gate;
# this one was not, purely because it came later. `--check` closes that, and _gate.py runs it.
# ---------------------------------------------------------------------------------------------
CHECK = "--check" in sys.argv
EMITTED = {}


def emit(path, text):
    if CHECK:
        EMITTED[path] = text
        return
    open(path, "w", encoding="utf8").write(text)


def check_report():
    """Compare captured output against the tree. Returns a list of human-readable drifts."""
    bad = []
    for path, want in sorted(EMITTED.items()):
        if not os.path.exists(path):
            bad.append(f"MISSING  {os.path.relpath(path, ROOT)}")
            continue
        have = open(path, encoding="utf8").read()
        if have != want:
            hl, wl = have.count("\n"), want.count("\n")
            bad.append(f"STALE    {os.path.relpath(path, ROOT)}  "
                       f"(on disk {hl} lines, regenerated {wl})")
    # HAND-AUTHORED INIT FILES. The orphan rule below is right in general -- Deploy/ is generated,
    # and a stray file there is a deploy step nobody can reproduce. But there is one class it
    # cannot cover: a step whose content only the OWNER can supply. The Stage Two dispensing
    # bucket's governor rotation has no REPL counterpart -- the account is activated by the
    # owner from the Codex, not by the deploy chain -- so no generator can emit that transaction -- and leaving it out of Deploy/ would mean the one step that must happen
    # before the emission works is the one step the pipeline does not mention.
    #
    # So it lives here, checked in, named MANUAL so it cannot be mistaken for generated output,
    # and listed by name rather than by pattern -- a pattern would silently re-open the hole this
    # rule exists to close.
    # ROUND V2 -- Deploy/PureV2/ is HAND-AUTHORED and outside the planner entirely. The planner
    # builds a ROUND: a dependency-ordered set of sovereign modules shipped together. AppReads
    # has no round -- each module lands when its UI wiring is written, one slice at a time, on
    # the owner's schedule. Planning that would mean re-emitting a batch every time one module
    # moves, which is the opposite of what a staged migration wants.
    #
    # The whole directory is skipped rather than listed file by file, because files appear in it
    # weekly and an allowlist edited weekly stops being read. What the planner still guarantees
    # is that nothing in AppReads sneaks into the SOVEREIGN round -- those exclusions are
    # per-file and carry reasons.
    KEEP = {"README.md", "00_MANUAL_rotate-s2-governor.pact",
            "00_MANUAL_probe-live-interfaces.pact",
            # SCHEMA BACKFILL, 2026-10-23. The round that added `min-inject-amount` to
            # FVT|RPS|Global left every pre-round lane row without the field, and
            # `with-default-read` does not cover that case (it defaults an absent ROW, not an
            # absent FIELD on a present row). So those lanes need a one-time pass, and this
            # planner cannot emit it: it plans MODULE deploys and has no notion of "a schema
            # gained a field". Hand-authored, named MANUAL, ordered in its own header.
            "00_MANUAL_backfill-min-inject.pact",
            # Same shape, V14 round (2026-10-25): SCR|Schema gained `drift-locked` and
            # FVT|RewardAggregate gained `stream-eligible`, so every pre-existing score and
            # FVT row needs the field written. Both are one-way latches, so BOTH passes are
            # destructive if re-run after an owner has latched -- their headers say so.
            "00_MANUAL_backfill-drift-locked.pact",
            "00_MANUAL_backfill-stream-eligible.pact",
            # S1's counter repair is NOT here. OWNER RULING, 2026-11-10: everything that has to
            # be SENT lives in the round folder with the transactions it ships beside --
            # `Deploy/PureV26/04_deploy_THEN_fixup_s1-counters.pact`. It was briefly filed here instead, on
            # the precedent of the three backfills above, and the result was exactly what the
            # ruling exists to prevent: the round was deployed from the folder, the repair was
            # not in the folder, and it did not get sent. A step filed where the operator is not
            # looking is a step that does not run.
            # STAGE-Z ROUND, 2026-09-24. DPL-UR and EXPLORER deploy via `deploy-stagezz.repl`, a chain this
            # planner deliberately does not cover, so the generator cannot emit its transaction
            # -- but URC_0001_HeaderV3 shipped with twelve hardcoded token/pool ids and took the
            # UI dashboard down (cause: the live module was pre-sweep and its modrefs no longer
            # bound -- NOT the ids, which an upgrade-mode round leaves intact). Keeping the fix
            # OUT of Deploy/ would mean the one transaction that repairs a live outage is the
            # one the pipeline does not mention. Named MANUAL so it cannot be mistaken for
            # generated output, and listed by name rather than by pattern -- a pattern would
            # silently re-open the hole this rule exists to close.
            # RETIRED 2026-11-28. The two manual steps that lived here -- the Snakes OURO
            # reward lane and the emission table creation -- MOVED INTO `Deploy/PureV48/`.
            # Everything a round needs now ships in the round's own folder, which is what the
            # manifest's own out-of-sequence section already assumed: "a manual step that is
            # not IN the round folder does not get listed, which is the same thing as saying it
            # is not part of the round." Deploy/2_Init keeps only the applied steps of earlier
            # rounds; nothing new is filed there.
            "25_deploy.pact",
            "00_MANUAL_probe-dashboard.pact"}
    # a file in Deploy/1_Pure or 2_Init that the generator no longer produces
    for d in (PURE, INIT):   # NOT PureV2 -- hand-authored, see the KEEP note above
        if not os.path.isdir(d):
            continue
        for f in sorted(os.listdir(d)):
            fp = os.path.join(d, f)
            if os.path.isfile(fp) and fp not in EMITTED and f not in KEEP:
                bad.append(f"ORPHAN   {os.path.relpath(fp, ROOT)}  "
                           f"(not produced by this round -- delete it or fix the round)")
    return bad


def parse_chain():
    """Ordered transaction blocks across the deploy chain."""
    blocks, cur = [], None
    for st in CHAINS:
        for f, i, ln in _expand(os.path.join(REPL, st)):
            m = re.match(r'\s*\(begin-tx\s+"([^"]*)"', ln)
            if m:
                cur = {"label": m.group(1), "file": os.path.relpath(f, ROOT), "line": i,
                       "pacts": [], "gas": None, "stage": st}
                continue
            if cur is None:
                continue
            if re.match(r'\s*\(commit-tx\)', ln):
                blocks.append(cur)
                cur = None
                continue
            m = re.match(r'\s*\(load\s+"([^"]+\.pact)"', ln)
            if m:
                cur["pacts"].append(
                    os.path.normpath(os.path.join(os.path.dirname(f), m.group(1))))
            if "Costs {} GAS" in ln:
                cur["gas"] = "pending"
    return blocks


def read_gas_readings():
    """The 123 measured readings, in execution order -- fresh log first, committed sidecar second.

    A fresh `/tmp/deploygas.log` always WINS, so `--write` after a re-measurement picks up the new
    numbers without being told to. The sidecar is the fallback, and it is what keeps `--check`
    (and therefore `_gate.py`) runnable offline and after a reboot.
    """
    if os.path.exists(GASLOG):
        vals = [int(m) for m in re.findall(r'Costs (\d+) GAS', open(GASLOG).read())]
        if vals:
            return vals, f"fresh log {GASLOG}"
    if os.path.exists(GASCACHE):
        d = json.load(open(GASCACHE, encoding="utf8"))
        return d["readings"], f"sidecar {os.path.relpath(GASCACHE, ROOT)} (measured {d['measured']})"
    sys.exit(f"no gas readings. Neither {GASLOG} nor {os.path.relpath(GASCACHE, ROOT)} exists.\n"
             f"Produce the log with:\n"
             f"  cd REPL && pact _deploygas.repl > {GASLOG} 2>&1\n"
             f"then `python3 REPL/tools/_deploybundle.py --write` to refresh the sidecar.")


def gascache_text(vals):
    """The sidecar's content for `vals`, PRESERVING the recorded date when the numbers are the same.

    The date says when these readings were last measured to be DIFFERENT, not when the tool last
    ran. Stamping it every run would make `--check` report drift on a day where nothing changed,
    and a check that cries wolf daily is one people start passing with `--write`.
    """
    when = datetime.date.today().isoformat()
    if os.path.exists(GASCACHE):
        try:
            prev = json.load(open(GASCACHE, encoding="utf8"))
            if prev.get("readings") == vals:
                when = prev.get("measured", when)
        except (ValueError, KeyError):
            pass
    return json.dumps({
        "note": ("MEASURED deploy gas, one reading per `Costs {} GAS` echo in the deploy chain, "
                 "in execution order. Produced by `cd REPL && pact _deploygas.repl` and recorded "
                 "by `_deploybundle.py --write`. Committed so `--check` -- which `_gate.py` treats "
                 "as fatal -- survives a cleared /tmp. See the GASCACHE comment in the tool."),
        "driver": "REPL/_deploygas.repl",
        "measured": when,
        "count": len(vals),
        "readings": vals,
    }, indent=1) + "\n"


def attach_gas(blocks):
    """Join measured gas, in execution order, onto the blocks that echo it."""
    vals, GAS_SOURCE[0] = read_gas_readings()
    want = [b for b in blocks if b["gas"] == "pending"]
    if len(vals) < len(want):
        sys.exit(f"gas log has {len(vals)} readings but the chain has {len(want)} "
                 f"gas-echoing blocks -- the log is stale. Re-run it.")
    GAS_READINGS[:] = vals[:len(want)]
    for b, v in zip(want, vals):
        b["gas"] = v
    for b in blocks:
        if b["gas"] == "pending":
            b["gas"] = 0
    return blocks


def plan(blocks, budget, maxbytes=DEFAULT_MAXBYTES, break_before=frozenset()):
    """Group consecutive MODULE-deploy blocks into batches under `budget`.

    Init blocks are barriers: they close the current batch and are emitted as their own step.
    Order is never changed.

    `break_before` forces a batch boundary before any block containing one of those basenames.

    WHY A ROUND CAN PIN ITS OWN BOUNDARIES. Bin-packing is GLOBAL: change one file's position and
    the packer re-flows everything after it, which can change the transaction COUNT. That is
    harmless before a round starts and unacceptable once one is in flight, because the emitted
    headers say "file N of M" and the executed transactions are on chain carrying that M. On
    2026-09-24 a one-line ordering fix mid-deploy silently repacked 24 transactions into 23, after
    19 of them had already executed announcing "of 24". The modules in those 19 were byte-identical
    -- verified -- but the pipeline would have disagreed with the chain about its own shape, and
    anyone auditing the deploy afterwards would have found the discrepancy and no explanation.

    So: once a round is live, its boundaries are a FACT OF RECORD, not a planner output.
    """
    steps, batch = [], None
    size_of = {}
    if maxbytes:
        maxbytes = max(1, maxbytes - HEADER_RESERVE)   # see HEADER_RESERVE

    def nbytes(paths):
        t = 0
        for p in paths:
            if p not in size_of:
                # BUDGET ON THE EMITTED BYTES, NOT THE SOURCE. `strip_comments` removes ~18% at
                # emit time; budgeting on the raw file would reserve capacity for bytes that
                # never ship and split transactions that did not need splitting. The emitted
                # size is still checked FATALLY after writing -- this stays a proxy, and a
                # proxy that is checked is allowed to be approximate.
                size_of[p] = len(strip_docs_modules_only(strip_comments(strip_repl(
                    open(p, encoding="utf8", errors="replace").read(), p)),
                    os.path.relpath(p, ROOT)).encode("utf8"))
            t += size_of[p]
        return t

    def close():
        nonlocal batch
        if batch and batch["pacts"]:
            steps.append(batch)
        batch = None

    for b in blocks:
        if not b["pacts"]:
            close()
            steps.append({"kind": "init", "label": b["label"], "file": b["file"],
                          "line": b["line"], "gas": b["gas"] or 0})
            continue
        g = b["gas"] or 0
        bsz = nbytes(b["pacts"])
        if break_before and any(os.path.basename(x) in break_before for x in b["pacts"]):
            close()
        if g > budget or (maxbytes and bsz > maxbytes):
            close()
            steps.append({"kind": "batch", "pacts": list(b["pacts"]), "gas": g,
                          "labels": [b["label"]], "oversize": True, "bytes": bsz})
            continue
        if (batch is None or batch["gas"] + g > budget
                or (maxbytes and batch["bytes"] + bsz > maxbytes)):
            close()
            batch = {"kind": "batch", "pacts": [], "gas": 0, "labels": [], "oversize": False,
                     "bytes": 0}
        batch["pacts"] += b["pacts"]
        batch["gas"] += g
        batch["bytes"] += bsz
        batch["labels"].append(b["label"])
    close()
    return steps


def main():
    budget = DEFAULT_BUDGET
    if "--budget" in sys.argv:
        budget = int(sys.argv[sys.argv.index("--budget") + 1])
    maxbytes = DEFAULT_MAXBYTES
    if "--maxbytes" in sys.argv:
        maxbytes = int(sys.argv[sys.argv.index("--maxbytes") + 1])
    rname = DEFAULT_ROUND
    if "--round" in sys.argv:
        rname = sys.argv[sys.argv.index("--round") + 1]
    if rname == "all":
        rnd, keep, initpat = None, None, None
    else:
        rnd = ROUNDS[rname]
        global RND
        RND = rnd
        NEW_KEYS.extend(rnd.get("new", []))
        keep = (chain_pacts() if rnd.get("all_modules") else round_modules(rnd))
        # `also` -- MODULES THAT CHANGED WITHOUT AN INTERFACE BUMP. Added 2026-10-30 for V18.
        #
        # `round_modules` selects by interface cascade, which is the right default and is blind to
        # a module whose BODY changed while its signature did not. AQP-VCT is exactly that this
        # round: the vacate stake-lock ruling rewrote three functions and bumped nothing, so the
        # cascade cannot see it and the round would have shipped a Talos that calls the OLD
        # behaviour.
        #
        # NOT `extra`, which exists for modules in NO deploy chain and labels them so -- AQP-VCT is
        # in one (batch 20) and would be mislabelled. NOT a fake entry in `interfaces` either: that
        # key asserts a BUMP, and listing an unbumped interface there would make the round metadata
        # state something untrue about the chain. This is a third thing and says so.
        for rel in rnd.get("also", []):
            ap = os.path.normpath(os.path.join(ROOT, rel))
            if not os.path.exists(ap):
                sys.exit(f"round {rname}: `also` module missing from the tree: {rel}")
            keep.add(ap)
        # `excluded` must REMOVE, not merely annotate. The first cut of this only fed the coverage
        # report, so DPMF was documented as excluded and shipped anyway -- a comment that
        # contradicts the artefact beside it is worse than no comment.
        keep -= {os.path.normpath(os.path.join(ROOT, k))
                 for k in (rnd.get("excluded") or {})}
        initpat = [x.lower() for x in rnd["init"]]

    blocks = attach_gas(parse_chain())
    emit(GASCACHE, gascache_text(GAS_READINGS))
    if rnd is not None:
        scoped = []
        for b in blocks:
            if b["pacts"]:
                sel = [x for x in b["pacts"] if x in keep]
                if sel:
                    scoped.append({**b, "pacts": sel})
            elif any(k in b["label"].lower() for k in initpat):
                scoped.append(b)
        for relpath, after in rnd.get("extra", []):
            ap = os.path.join(ROOT, relpath)
            if not os.path.exists(ap):
                sys.exit(f"round {rname}: extra module missing from the tree: {relpath}")
            # `after = None` MEANS APPEND, added 2026-11-22. An `extra` entry previously REQUIRED
            # an anchor already in the round, which is unsatisfiable for a round whose only
            # module is in no deploy chain -- PureV34 ships `14_O-UI-FOURTEEN.pact` alone, and
            # AppReads load from `modules/APPREADS-OuronetUI.repl`, which this tool never globs.
            # The planner reported "modules needing redeploy: 1 / modules deployed: 0" and then
            # died in `max()` on an empty batch list, which is a true statement delivered as a
            # crash.
            #
            # `also` is NOT the answer for that case even though it looks like it: `also` widens
            # the keep-SET, and a file still has to appear in some loader block to be placed.
            # AppReads appear in none.
            if after is None:
                idx = len(scoped) - 1
            else:
                idx = next((i for i, b in enumerate(scoped)
                            if any(os.path.basename(x) == after for x in b["pacts"])), None)
                if idx is None:
                    sys.exit(f"round {rname}: cannot place {os.path.basename(relpath)} -- "
                             f"anchor {after} is not in this round")
            scoped.insert(idx + 1, {"label": f"INJECTED {os.path.basename(relpath)}",
                                    "file": "(not in any deploy chain)", "line": 0,
                                    "pacts": [os.path.normpath(ap)],
                                    "gas": 0, "stage": "injected"})
            print(f"  injected {os.path.basename(relpath)} after {after} "
                  f"(in no deploy chain; gas unknown)")
        blocks = scoped
        print(f"ROUND {rname} -- {rnd['why']}")
        print(f"  modules needing redeploy   : {len(keep)}")
        # A module that must redeploy but appears in no deploy chain would be silently dropped --
        # the exact omission this tool is supposed to make impossible.
        planned = {x for b in blocks for x in b["pacts"]}
        # The mirror hazard, and the one that actually bit on 2026-09-19: a file the deploy CHAIN
        # loads but the round filter drops, because it names no bumped interface. A brand-new
        # interface is exactly that shape -- 00_AQP-SCHEMAS.pact declares AcquisitionSchemasV1 and
        # references nothing, so it was excluded and the whole AQP family would have been sent
        # referencing a type that was never deployed. The orphan check below could not see it:
        # that one asks "is everything that MUST redeploy planned?", and this file did not have to.
        chain_all = {x for b in attach_gas(parse_chain()) for x in b["pacts"]}
        dropped = sorted(chain_all - keep)
        if dropped:
            print(f"\n  note: {len(dropped)} file(s) in the deploy chain are NOT in this round")
            for d in dropped[:8]:
                print(f"     {os.path.relpath(d, ROOT)}")
            if len(dropped) > 8:
                print(f"     ... and {len(dropped) - 8} more")
            print("     (expected for modules this round does not touch -- but if one of these is"
                  " NEW, add it to the round's `interfaces` or `extra`.)")
        orphan = sorted(keep - planned)
        if orphan:
            print(f"\n  !! {len(orphan)} module(s) MUST redeploy this round but are in NO deploy "
                  f"chain:")
            for o in orphan:
                print(f"     {os.path.relpath(o, ROOT)}")
            print("  !! They will NOT be in the emitted plan. Resolve before deploying.\n")
        ORPHANS.extend(orphan)
    steps = plan(blocks, budget, maxbytes,
                 frozenset((RND or {}).get("break_before", [])))

    batches = [s for s in steps if s["kind"] == "batch"]
    inits = [s for s in steps if s["kind"] == "init"]
    total = sum(b["gas"] for b in batches)
    print(f"deploy plan -- budget {budget:,} gas per transaction "
          f"(block limit {BLOCK_LIMIT:,})\n")
    print(f"  module-deploy transactions : {len(batches)}")
    print(f"  modules deployed           : {sum(len(b['pacts']) for b in batches)}")
    print(f"  measured module gas        : {total:,}")
    print(f"  init/config steps (manual) : {len(inits)}")
    print(f"  fullest batch, by gas      : {max(b['gas'] for b in batches):,} "
          f"({100*max(b['gas'] for b in batches)/BLOCK_LIMIT:.0f}% of a block)")
    print(f"  largest batch, by bytes    : {max(b['bytes'] for b in batches):,} "
          f"(cap {maxbytes:,}{' -- DISABLED' if not maxbytes else ''})\n")
    for n, s in enumerate(steps, 1):
        if s["kind"] == "batch":
            flag = "  !! OVER BUDGET ALONE" if s["oversize"] else ""
            print(f"  {n:3d}. DEPLOY  {len(s['pacts']):2d} module(s)  {s['gas']:>9,} gas  "
                  f"{s['bytes']:>8,} B{flag}")
        else:
            print(f"  {n:3d}. init    {s['label'][:52]}")
    mode = "genesis" if "--genesis" in sys.argv else "upgrade"
    existing = frozenset()
    if "--existing" in sys.argv:
        fp = sys.argv[sys.argv.index("--existing") + 1]
        existing = frozenset(l.strip() for l in open(fp) if l.strip()
                             and not l.startswith("#"))
        mode = "existing"
    print(f"  table mode                 : {mode}"
          + (f" ({len(existing)} known-existing)" if existing else ""))
    oversize = []
    if "--write" in sys.argv or CHECK:
        oversize = write(steps, budget, maxbytes, mode, existing) or []
    if oversize:
        print("\nDEPLOY PIPELINE INVALID -- an emitted transaction exceeds the byte cap.")
        return 1
    if CHECK:
        bad = check_report()
        if bad:
            print("\nDEPLOY PIPELINE STALE -- Deploy/ does not match the sovereign sources:")
            for b in bad:
                print("   " + b)
            print("\nRegenerate with:  python3 REPL/tools/_deploybundle.py --write")
            return 1
        print("deploy pipeline: clean -- Deploy/ matches the sources byte for byte")
    return 0


def top_forms(text):
    """(line, form) for every balanced top-level form. String-aware: Pact strings span lines via
    the `\\` continuation, and a naive regex over them miscounts parens."""
    i, n, line = 0, len(text), 1
    while i < n:
        c = text[i]
        if c == "\n":
            line += 1; i += 1; continue
        if c == ";":
            j = text.find("\n", i); i = n if j < 0 else j; continue
        if c != "(":
            i += 1; continue
        start, startline, depth, instr = i, line, 0, False
        while i < n:
            c = text[i]
            if instr:
                if c == "\\": i += 2; continue
                if c == '"': instr = False
                elif c == "\n": line += 1
                i += 1; continue
            if c == '"': instr = True
            elif c == ";":
                j = text.find("\n", i); i = n if j < 0 else j; continue
            elif c == "(": depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0:
                    yield startline, text[start:i + 1]
                    i += 1; break
            elif c == "\n": line += 1
            i += 1


def head_of(form):
    m = re.match(r'\(\s*([A-Za-z0-9|_.:\-]+)', form)
    return m.group(1) if m else "?"


def extract_init(block):
    """Pull the real, deployable forms out of one REPL transaction block."""
    path = os.path.join(ROOT, block["file"])
    text = open(path, encoding="utf8", errors="replace").read()
    forms = list(top_forms(text))
    # the block runs from its begin-tx to the matching commit/rollback
    body, started = [], False
    sigs = []
    for ln, f in forms:
        h = head_of(f)
        if not started:
            if h == "begin-tx" and ln >= block["line"] - 1:
                started = True
            continue
        if h in ("commit-tx", "rollback-tx"):
            break
        if h == "env-sigs":
            sigs += re.findall(r'"key"\s*:\s*"([^"]+)"', f)
            continue
        if h in REPL_ONLY:
            continue
        body.append((ln, f))
    return body, sigs


# ---------------------------------------------------------------------------------------------
# STRIP TEST HARNESSES FROM THE DEPLOYED CODE.
#
# Some modules carry REPL-only helpers -- `REPL_BootstrapVault` and `REPL_BootstrapTreasury` on
# AQP-FVT and TS02-C3 -- that write FVT rows and reward aggregates DIRECTLY, bypassing C_Issue,
# the class checks, the pool link and the billing. They exist so fixtures can fabricate a vault in
# one write. They are admin-gated, so shipping them is not an open hole; but it would put two
# functions on mainnet that conjure entities outside the normal path, which is precisely the kind
# of unnecessary admin surface this project's own audit argues against.
#
# They stay in source -- the fixtures need them. Producing deploy code free of them is the reason
# this folder exists.
#
# BOTH HALVES MUST GO. Interfaces are embedded in the same .pact file here, and these helpers are
# DECLARED on the interface as well as defined in the module. Stripping only the body leaves a
# module that no longer implements its own interface and will not load.
# ---------------------------------------------------------------------------------------------
REPL_DEFUN = re.compile(r'^(\s*)\(defun\s+[A-Za-z0-9|_+-]*REPL_', re.M)


# ---------------------------------------------------------------------------------------------
# WE SHIP PACT CODE, NOT COMMENTS (owner, 2026-12-05).
#
# A `;;` comment is for the REPOSITORY. The chain charges for it -- and charges SEVENTH POWER of
# transaction size -- while no reader on chain can ever see it. `@doc` strings are DIFFERENT and
# are NOT touched: they are code, they survive into `describe-module`, and they are the on-chain
# documentation surface.
#
# MEASURED WHEN IT WAS ADDED: 7,583,419 source bytes -> 6,237,329 emitted, 17.8% gone. On
# `04_RPS.pact` specifically, 380,898 -> 328,574, which took that transaction from 2,004,509 gas
# (REJECTED, against a 2,000,000 limit) to 840,312. The round that needed it bumped
# AcquisitionRewardPerShare V15 -> V16, and a bump UN-STRIPS the interface body from the
# transaction -- 19,619 bytes that had been free suddenly were not. The alternative on the table
# was splitting interface and module into two transactions; this is strictly better, because it
# buys headroom for every transaction in the pipeline rather than for one file once.
#
# STRING-AWARE, AND THAT IS THE WHOLE RISK. A `;` inside a Pact string is DATA. Measured: 1,178
# string literals in the tree contain one -- overwhelmingly inside multi-line `@doc`s using the
# `\` continuation. A line-oriented stripper truncates every one of them and the module stops
# parsing, or worse, parses differently. VERIFIED across all 111 `.pact` files by comparing
# paren-depth-at-EOF and top-level form count before and after: 0 differ.
#
# THE REPO KEEPS EVERY COMMENT. This runs at EMIT time only, so nothing is lost from the sources
# and there is no second copy of anything to drift.
# ---------------------------------------------------------------------------------------------
def strip_comments(src):
    """Remove `;;` line comments. String-aware: a `;` inside a string literal is data."""
    out, i, n, instr = [], 0, len(src), False
    while i < n:
        c = src[i]
        if instr:
            out.append(c)
            if c == "\\":
                if i + 1 < n:
                    out.append(src[i + 1])
                    i += 2
                    continue
            elif c == '"':
                instr = False
            i += 1
            continue
        if c == '"':
            instr = True
            out.append(c)
            i += 1
            continue
        if c == ";":
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        out.append(c)
        i += 1
    return "\n".join(l for l in "".join(out).split("\n") if l.strip() != "") + "\n"


def strip_docs(src):
    """Remove `@doc "..."` metadata from MODULE blocks. Deploy space is for working code.

    WHY, and the figure is the argument: `@doc` is 24.4% of the sovereign MODULE bytes that
    reach the chain AFTER `;;` stripping -- 1,181 KB of 4,843 KB. Because the size charge grows
    as the SEVENTH power of transaction size, removing a quarter of the bytes removes ~86% of
    the size charge: a 320 KB transaction goes 454,068 -> 64,143 gas. The whole tree goes
    7,408 KB raw -> 6,085 KB (`;;` only) -> 4,661 KB, and the round goes 20 transactions -> 15.
    Owner ruling 2026-12-05: "they use deployment space for nothing which for what could be
    working code."

    Nothing on chain consumes it, which is what makes this safe rather than merely cheap:
    `Deploy/OURONET-REGISTRY.json` carries no doc field, and `describe-module` is called ZERO
    times across all 111 `.pact` files -- so no Pact code can observe the difference. The text
    is not lost; it stays in `1_SOVEREIGN/`, which is the only place it ever lived, and
    `Deploy/` is regenerated from there under a gate-fatal `--check`.

    INTERFACES ARE DELIBERATELY LEFT ALONE, and this is not timidity -- it would BREAK THE
    ROUND. `strip_live_interfaces()` md5s each interface block and compares it to a hash pinned
    from the CHAIN. A deployed interface cannot be upgraded, so a live interface's bytes are
    frozen forever; stripping one byte makes the pin mismatch and the tool exits with
    "interface X has CHANGED", which is a false alarm that no re-pin can honestly fix (re-pinning
    would ship modules against a contract the chain does not have -- that function says so).
    Interfaces hold only 53 KB of `@doc` (12.1%), so the cost of exempting them is small. A
    NEWLY BUMPED interface may be stripped once it is authored, since it is not yet on chain.
    """
    out, i, n, instr = [], 0, len(src), False
    while i < n:
        c = src[i]
        if instr:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(src[i + 1]); i += 2; continue
            if c == '"':
                instr = False
            i += 1
            continue
        if c == '"':
            instr = True; out.append(c); i += 1; continue
        if c == "@" and src.startswith("@doc", i) and not (
                i and (src[i - 1].isalnum() or src[i - 1] in "-|_")):
            j = i + 4
            while j < n and src[j] in " \t\r\n":
                j += 1
            if j < n and src[j] == '"':
                k = j + 1
                while k < n and src[k] != '"':
                    k += 2 if src[k] == "\\" else 1
                i = k + 1
                # swallow trailing blank space left on the line
                while i < n and src[i] in " \t":
                    i += 1
                continue
        out.append(c); i += 1
    txt = "".join(out)
    return "\n".join(l for l in txt.split("\n") if l.strip() != "") + "\n"


def strip_docs_modules_only(code, rel):
    """Apply strip_docs to each top-level `(module ...)` form, leaving interfaces verbatim."""
    from _pactlex import balanced
    out, i, n = [], 0, len(code)
    for m in re.finditer(r'^\(module\s+[A-Za-z0-9|_-]+', code, re.M):
        if m.start() < i:
            continue
        end = balanced(code, m.start())
        if end < 0:
            sys.exit(f"_deploybundle: unbalanced module in {rel}")
        out.append(code[i:m.start()])
        out.append(strip_docs(code[m.start():end + 1]))
        i = end + 1
    out.append(code[i:])
    return "".join(out)


def strip_repl(src, path):
    """Remove every `REPL_*` defun -- interface declaration and module body alike."""
    out, removed = src, []
    while True:
        m = REPL_DEFUN.search(out)
        if not m:
            break
        start = m.start()
        # consume the balanced form, string-aware
        i, depth, instr = m.start(1) + len(m.group(1)), 0, False
        while i < len(out):
            c = out[i]
            if instr:
                if c == "\\":
                    i += 2; continue
                if c == '"':
                    instr = False
            elif c == '"':
                instr = True
            elif c == ";":
                j = out.find("\n", i)
                i = len(out) if j < 0 else j
                continue
            elif c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
                if depth == 0:
                    i += 1
                    break
            i += 1
        name = re.match(r'\s*\(defun\s+(\S+)', out[start:i])
        removed.append(name.group(1) if name else "?")
        # also swallow a trailing newline so we do not leave a blank gap
        end = i + 1 if i < len(out) and out[i] == "\n" else i
        out = out[:start] + out[end:]
    if removed:
        STRIPPED.append((os.path.relpath(path, ROOT), removed))
        out = drop_empty_repl_section(out)
    return out


# A stripped module can be left with a `;;{N}  REPL` section banner and nothing under it but the
# comment that DESCRIBED the functions just removed -- which then names, in shipped mainnet code,
# a function that is not there. That is the doc-drift class this project keeps finding the hard
# way, so the banner goes when its section empties. Only when it EMPTIES: a REPL section that
# still holds code keeps its banner, because then the banner is true.
REPL_BANNER = re.compile(r'^[ \t]*;;\{\d+\}[ \t]+REPL[ \t]*$', re.M)


def drop_empty_repl_section(src):
    lines = src.split("\n")
    for i, ln in enumerate(lines):
        if not REPL_BANNER.match(ln):
            continue
        # Everything after the banner, up to the module-closing paren, must be blank or comment.
        j, close = i + 1, None
        while j < len(lines):
            t = lines[j].strip()
            if t == ")" and not lines[j].startswith(" "):
                close = j
                break
            if t and not t.startswith(";;"):
                break                      # real code still lives here -- banner stays
            j += 1
        if close is None:
            continue
        start = i
        # swallow the `;;<====>` bar above the banner, and any blank line above that
        while start > 0 and lines[start - 1].strip().startswith(";;"):
            start -= 1
        while start > 0 and not lines[start - 1].strip():
            start -= 1
        return "\n".join(lines[:start] + lines[close:])
    return src


DEPLOYABLE_RE = re.compile(r'^\((interface|module)\s+([A-Za-z0-9|_\-\.]+)', re.M)


# ---------------------------------------------------------------------------
# INTERFACES THAT ARE ALREADY ON CHAIN AND HAVE NOT CHANGED.
#
# Pact refuses to re-deploy an interface. Not "refuses to CHANGE one" -- refuses to deploy the
# same name twice at all, identical bytes included: `Interface cannot be upgraded`. That is the
# entire reason this codebase versions interface names, and it is why an upgrade round must carry
# a module's NEW interfaces and leave its existing ones alone.
#
# Two interfaces in this tree never entered the versioning scheme, so their names do not change
# between rounds and a full redeploy tries to ship them again. Found the hard way, mid-deploy, at
# transaction 11: `Interface cannot be upgraded: ouronet-ns.AgeOfZalmoxis`.
#
# THE HASH IS THE POINT. Skipping an interface is only safe while its content matches what is
# deployed; skip a CHANGED one and the round silently ships a module against a stale contract.
# So each entry pins the md5 of the interface block as emitted, and a mismatch is FATAL with the
# instruction to version-bump instead. An unversioned interface that changes has exactly one
# correct answer, and it is not "skip it".
LIVE_INTERFACES = {
    # PINNED 2026-12-24 by PureV80, and it is THE SAME MISS A FOURTH TIME -- V62 died on it, V70
    # and V73 caught it one round early, and this round reproduced it exactly. All three are
    # CO-HOSTED by modules the round ships for cascade reasons only: `03b_DOM.pact`, `03_AQP.pact`
    # and `05b_STAKE.pact` name a bumped interface, so they redeploy, and their own interfaces --
    # which this round does NOT bump -- went out with them. Unpinned, transactions 05 and 07 would
    # have ABORTED and deployed nothing.
    #
    # IT WAS CAUGHT BY THE ROUND REPLAY, NOT BY A CHECK, and that ordering is the lesson. While
    # the round folder held no generated files, `_liveinterfaces.py --check` reported
    # *"PureV80 emits 0 interface(s), none already on chain"* -- the affirmative grammar of a
    # check with nothing to inspect. The defect appeared the instant there was something to look
    # at; `_livesandbox.py --round` failed at `05_deploy.pact`, 5 of 11 reached.
    #
    # CHECKED BEFORE PINNING, because a pin is a CLAIM THAT NOTHING IN THE BLOCK CHANGED and a
    # false pin ships modules against a contract the chain does not have. Two questions, both
    # answered: (1) `--probe` dated 2026-12-24 reports all three as `signatures_match: true` with
    # comment-only size drift (8,672/18,168/3,283 B live against 9,000/20,821/3,615 in tree --
    # `@doc` is stripped at emit); (2) with strings and comments removed, NONE of the three
    # declares a member typed on ANY interface this round bumps, so no signature could have moved
    # underneath them. Had one named e.g. `AcquisitionScoresV17`, the answer would be a BUMP.
    "AcquisitionDominanceV4": "86222bb676c0086097790cad5f03b9c7",
    "AcquisitionPoolsV7": "f768fc6db6bc3827c4a724b1387d377b",
    "AcquisitionStakeV1": "7fc978056fc90b3704947b1656d87600",

    # PureV65's NINETEEN, pinned 2026-12-05 the day it shipped, straight after
    # `_liveinterfaces.py --seal` confirmed all 19 live and 67 modules on chain. THIS IS THE
    # STEP THAT IS EASY TO MISS AND FAILS ONE ROUND LATER: the next round to ship a file that
    # CO-HOSTS one of these re-emits the interface, and Pact refuses to upgrade an interface,
    # so transaction 01 aborts and the round deploys nothing. V62 died exactly that way on
    # `TalosStageTwo_ClientThreeV17`.
    #
    # `Bloodshed` is live and is deliberately NOT here. Its tree text DIFFERS from chain and
    # its files are excluded from the round (mint-only, job done), so it was not redeployed --
    # pinning the tree's hash would ship modules against a contract the chain does not have,
    # which is what `strip_live_interfaces` warns against in its own refusal message.
    # PINNED 2026-12-14 by PureV70, and it is the V62 failure caught one round earlier. DSP+ is
    # in this round because it names BOTH bumped interfaces, and it CO-HOSTS DispenserV12 -- which
    # PureV55 put on chain. Unpinned, the round emitted it again and `_liveinterfaces.py` refused
    # the round: Pact cannot upgrade an interface even to an identical body, so transaction 03
    # would have ABORTED and deployed nothing -- losing AQP-INFO, AQP-BOOT, DSP+ and both
    # AppReads with it. The hash is of the TREE block, not of chain bytes: the live copy is 4,924B
    # against the tree's 7,578B because V65 stripped `@doc` at emit, and the signatures match.
    "DispenserV12": "45aed69cf61ab69f63db151d2627d1e1",
    # PINNED 2026-12-15 by PureV73, and it is the SAME miss one round later -- V71 sealed both
    # of these and nothing pinned them, so the first round to CO-HOST them emitted them again
    # and `_liveinterfaces.py` refused it: transaction 02 and 03 would have ABORTED and deployed
    # NOTHING, losing TS02-C3, AQP-DSA, AQP-EVCT, AQP-INFO, AQP-BOOT, DSP+ and both AppReads.
    # CHECKED BEFORE PINNING, because a pin is a claim that nothing in the block CHANGED: the
    # round rewrote `AcquisitionFarmsVaultsTreasuriesV14 -> V15` tree-wide, and if either block
    # declared a member typed on it, the live copy would no longer match its implementor and a
    # bump -- not a pin -- would be the answer. Asked the chain: the live text of BOTH contains
    # ZERO references to that interface, so neither signature moved and stripping is correct.
    #
    # AND THE HASH IS OF THE *EMITTED* BLOCK, NOT THE TREE BLOCK -- the DispenserV12 note
    # above says tree and it is wrong, which cost a cut: the tree md5s are
    # b9667438../cf5cdd80.. and the tool demanded 8a5e2456../bd31dbe0.., which are the md5s
    # of the CHAIN text. Emit strips the `;;` banners and `@doc`, so tree-with-comments and
    # chain-without agree after emit. Take the value from the tool's own refusal message.
    # ZERO references to that interface, so neither signature moved and stripping is correct.
    "TalosStageTwo_ClientThreeV20": "8a5e24568074e0a6e7aa505fdf16bd1f",
    # DispenserV13 REMOVED 2026-12-23 (V80). Its `AA_*Leg` entrypoints lost the `fresh:bool`
    # argument -- there is one inject now and no freshness for a caller to assert -- so the
    # interface CHANGED and a pin would ship DSP against a contract the chain does not have.
    # Bumped to DispenserV14 instead, which is the only correct move for a live interface.
    "AcquisitionFarmsVaultsTreasuriesV13": "3d303e9fa61e9fbcb0f18b9bd04c5d9c",
    "AcquisitionPoolsV6": "65ead8eebdd7a26e2b214ca03a49b614",
    "AcquisitionRewardCostsV5": "c26dc998296cd4184700093b9aee7fb1",
    "AcquisitionRewardEvictionV5": "83a8ed116c8d1aaf315d7eb20cee5d7e",
    "AcquisitionRewardPerShareV17": "50532ab1ace9cfc8379f6caf273eafac",
    "AcquisitionScoresV16": "8741c319596da44cb005c0a7b81494fb",
    "AcquisitionVacateV13": "13fc7a9ce6cd48e0f75f3c73ae2360d9",
    "DemiourgosPactOrtoFungibleV4": "49bce44880fd29b46c492faacb829b1d",
    "DemiourgosPactTrueFungibleV5": "047115563f63f7fe74a974e642e1068c",
    "DpdcCreateV4": "415bbdf84d1c8f36127150a06c6c764b",
    "DpdcManagementV4": "a7e3933b7221b1d135138c40ca2236ea",
    "DpdcV4": "97da2440da9009dcf9ab7eed7b61cdb6",
    "DsaV10": "f7592ae37584515b8e21f1e89a239353",
    "EquityV7": "a6c7d94202ec3b4910c556a1950a1d38",
    "KBunniesV1": "8fa8d162694f8ce3a0cbc68a151802ef",
    "OuronetDalosV4": "227ebed4e3d7f93061f22679e17129f4",
    "StoicIcoV1": "fafc6a073debd8e2e6460e07598be1e9",
    "TalosStageTwo_ClientOneV7": "69280bc938ebd5134fd6ef2187a1d713",
    "TalosStageTwo_ClientTwoV4": "50586508a3fd6f3c2cc2d196de81ebed",

    # PINNED 2026-12-05 -- 38 interfaces that are LIVE ON CHAIN and were NEVER PINNED.
    # The gap was invisible until this round, because an unpinned live interface is only
    # re-emitted when some file that CO-HOSTS it ships, and every earlier round was narrow
    # enough to miss these. This one ships 70 modules, so `_livesandbox` died at
    # transaction 01 re-emitting `BrandingV3` -- Pact cannot upgrade an interface.
    # Derived by comparing each tree interface against `Deploy/.live-source-cache.json`
    # (chain `describe-module` output), NOT by trusting the tree: 424 interfaces are live,
    # 86 of those are also in the tree, and 39 of the 86 had no pin. `Bloodshed` is the
    # 39th and is deliberately NOT pinned -- its tree text DIFFERS from chain, so pinning
    # it would ship a module against a contract the chain does not have. Its files are
    # excluded from the round anyway (mint-only, job done).
    "AcquisitionSchemasV10": "fcda15f0bff30338474cd4969f859b3a",
    "AutostakeUsageV5": "a4ea16be2de079628e68b83198ab60aa",
    "BrandingUsagePrimaryV4": "3eff42d910f337426e41d9e725926331",
    "BrandingUsageTertiaryV4": "e037508a4d0b6a5d4115e9030f390625",
    "BrandingV3": "8a0c03fd14adfa73cf644bd5c3231a6f",
    "BreadthFirstSearchV2": "83bf496b981440968b8b6949e0f8622a",
    "CodexV5": "2326159a40ddb4d594df699dc11129f5",
    "DiaStoaPidV2": "5b9d9e4487f13cd5d8c65ba2309711f4",
    "DpdcFragmentsV4": "7b013168c7f8df56789d3cb3172ba42d",
    "DpdcIssueV4": "bd5a486854406f7a92a7cae5d74a4ecf",
    "DpdcRolesV3": "754b2572aff84685c6a0569bcf55dd3e",
    "DpdcSetsV3": "3b98aded34859791e751aaab335af29e",
    "DpdcTransferV3": "6262530c6b9373b41932fed6ba4f51a4",
    "InfoOneV6": "174494b9d69845143f67e32f78260be6",
    "InfoTwoV4": "f52c37cf5cd53b2a618fa0a1715b9648",
    "OUiOneV1": "bb5272742a7195dece3bab84b2c37c84",
    "OUiTwelveV1": "46813142de7c57628c61ecb5165b1c23",
    "OUiTwoV1": "440d0813fbd26c264ec503f83518f3e3",
    "OuronetConstantsV2": "edf514bce10ea522bcf46bed49e03911",
    "OuronetDecimalsV2": "8d9aa5354438b3d2127d7d6239ea9252",
    "OuronetGasStationV2": "8247e40823c44d709e91007726599dbb",
    "OuronetGuardsV2": "8b6727b6a0ce781c4e141d9eadb5ea16",
    "OuronetIdsV1": "3ebbe9559198bf0466922cc4c8a54286",
    "OuronetIntegersV2": "e84e145227de90bc1586f41ee9664243",
    "ReservedAccountsV2": "c7be24183403c3874d0d4fdffbd22474",
    "SaleCustodiansV4": "f0eafacd5f9aad5b8313c4f695d8266a",
    "SaleSnakesV4": "d52d4ab631bae29e9d491a5df3b7894d",
    "StoicPayV5": "c550ebbfcee0ef63499174119eab3502",
    "StringProcessorV2": "515a8111aaa0e5ce1bd867a206fd44c4",
    "SwapTracerV4": "0071e1e7dd04de41f7a6bd9f427df78c",
    "SwapperLiquidityV4": "00918ce0715e599faa677114e70f39d0",
    "TalosStageOne_ClientFourV10": "358b7e22e71854af195f1c32320f2fd7",
    # TalosStageOne_ClientOneV4 REMOVED 2026-12-23 (V80). Its interface gained
    # UEV_IzNotEliteAuryn -- the guard that refuses an Elite-Auryn id on the GENERIC
    # true-fungible client surface and names TS02-C4 instead. A new declaration is an
    # interface change, so a pin would ship TS01-C1 against a contract the chain does
    # not have. Bumped to V5; the cascade is 8 files.
    "TalosStageOne_ClientPactsV6": "9aad78ae245536e954996c65b539f6cf",
    "UtilityAtsV3": "49793427ac1c2f8d9ebe94d366d4fb2d",
    "UtilityDptfV2": "53bb60841b8b033aaa01ce032a2c71e3",
    "UtilitySwpV3": "48bcb1f464ef2b0f37e155a49c25695d",
    "UtilityVstV3": "c11bb7ecbc4267507cc5ae2d1b017ffa",




    "AcquisitionPoolBootV4":        "5895a056ae34fb4843d0ff2cc9f8af4b",

    # LANDED IN PureV31, 2026-11-22, and pinned here because V32 ships the FILE that hosts it.
    # `03_TS01-C2.pact` declares `TalosStageOne_ClientTwoV6` beside the TS01-C2 module; the
    # interface did not change this round and is already on chain, so emitting it again would
    # abort the transaction and deploy nothing. This is the "co-hosted interface comes along for
    # the ride" case the rest of this registry was written for, arriving for the fourth time.
    # TalosStageOne_ClientTwoV6 REMOVED 2026-12-24 (V80). Its interface gained
    # UEV_NoEliteRbt + UEV_OrchestrationLive -- the autostake half of the Elite redirect,
    # which keys on the ATS PAIR rather than on a token id. Bumped to V7.

    # PureV46, 2026-11-26. Both are CO-HOSTED in files this round ships and NEITHER changed:
    # `OuronetInfoV4` sits beside IGNIS in `02_IGNIS.pact`, `StoaLiquidStakingV5` beside LIQUID
    # in `12_LIQUID.pact`. Verified both ways before pinning, as this registry's own discipline
    # requires: `describe-module` against the chain is byte-identical to the tree block (3,223 B
    # and 4,849 B respectively). Without the pin the round re-emits them and Pact aborts the
    # whole transaction -- the trap V45 hit with `AcquisitionRewardPerShareV14`.
    "OuronetInfoV4":       "ef6c9bff45f2ca1f9fc593943af321d3",
    "StoaLiquidStakingV5": "148a80891d27a0b595a95ce16ef18ef5",





    # PureV48, 2026-11-27. BOTH are CO-HOSTED beside the U|DALOS module in `08_U_DALOS.pact`,
    # which that round ships as `extra` for a BODY-ONLY change to `UC_StageTwoEmissionSplit`.
    # Neither interface moves -- same `[decimal]` return either way.
    #
    # THESE WERE MISSING AND THE EMITTED ROUND HAD BEEN HAND-EDITED INSTEAD. `Deploy/PureV48/
    # 01_deploy.pact` had both interface blocks deleted by hand, with a comment explaining why;
    # the generator knew nothing about it, so the file's own header still listed them under
    # "What it DEPLOYS" while the body did not contain them. The next regeneration would have
    # put them back and transaction 01 would abort on `Interface cannot be upgraded` -- taking
    # DSP down with it, since both modules share the transaction. A hand-edit to a GENERATED
    # artefact is not a fix; it is a fix that survives exactly until someone runs the generator.
    #
    # Verified both ways before pinning, as this registry's discipline requires:
    # `(at "code" (describe-module ...))` is byte-identical to the tree block, 1,966 B and
    # 2,330 B respectively.
    "UtilityDalosGlyphsV3": "94d14fe65f3918c7a4c81870919e74a7",
    "UtilityDalosV2":       "f6d56b5bc7c6409a8b259711fae1b4ed",

    "AgeOfZalmoxis": "7421b0ccc1820cfd2e4c57a77f337407",   # unchanged since 21fa54f

    # ADDED 2026-11-10, after the V26 round DIED LIVE at transaction 01 with
    # "Interface cannot be upgraded: ouronet-ns.AcquisitionAnchorsV3".
    #
    # Both of these are ALREADY ON CHAIN and byte-identical to the tree -- verified by fetching
    # `(at "code" (describe-module ...))` and diffing, 8,722 B and 3,668 B respectively, not one
    # character different. They needed no bump and no cascade; they simply must not be SENT
    # again, because Pact cannot upgrade an interface even to an identical body.
    #
    # THEY WERE EMITTED FOR THE REASON THIS WHOLE REGISTRY EXISTS: a bump drags the entire FILE
    # into the round, including every unrelated interface co-hosted in it. `01_ANK.pact` hosts
    # AcquisitionAnchorsV3 beside the AQP-ANK module, and `04b_RPSC.pact` hosts
    # AcquisitionRewardCostsV1 beside AQP-RPSC. Neither interface changed this round; both came
    # along for the ride.
    #
    # AND NO GATE COULD HAVE CAUGHT IT, which is the part worth remembering. The gate builds a
    # chain FROM SCRATCH, where declaring either of these for the first time is correct. Only a
    # replay against LIVE state can see "this is already there" -- the same lesson the PureV10
    # and PureV20 bulk adds below were written for, now learned a third time.
    # ADDED 2026-11-10 (evening), after the V26 round DEPLOYED SUCCESSFULLY. These six went live
    # with it, so from now on emitting any of them aborts the transaction carrying it. Pinning
    # them is not a fix for a mistake -- it is RECORDING THAT THE ROUND LANDED. Every round ends
    # this way, and forgetting it is what leaves the next round's co-hosted interfaces unpinned.
    # `_liveinterfaces.py --probe` + `--check` now names them automatically.
    # ADDED 2026-11-11 for V27, and this is the BACKLOG BECOMING FATAL exactly as
    # `_liveinterfaces.py` says it does. Both have been live and unpinned for a long time and were
    # harmless the whole while, because no round shipped the FILES that declare them. V27 ships
    # `02_IGNIS.pact` -- for one price row -- and both came along with it. The tool reported them
    # against the generated round before anything was sent; without it this was transaction 01
    # aborting on chain for the second round running.
    "IgnisCollectorV4": "cd823a704a5f6a82cba270d8bd49fdb8",












    # BULK ADD 2026-11-04, for the 7.22 + 7.23 round (PureV20). Same shape as the PureV10 add
    # above and found the same way -- a live sequential simulation, not this repo's gate. The
    # gate builds a chain FROM SCRATCH, where declaring any of these for the first time is fine;
    # only a replay against live state can see "this is already there". The round stopped at
    # transaction 01 on `PythiaLedgerV4`.
    #
    # WHY SO MANY AT ONCE: 7.23 bumped three interfaces (CodexV3->V4, PythiaV6->V7,
    # AcquisitionFarmsVaultsTreasuriesV5->V6), and a bump drags the whole FILE into the round --
    # including every unrelated interface that happens to be co-hosted in it, plus the files of
    # eight cascade-only modules that changed nothing but a modref. Nine already-live interfaces
    # came along for the ride.
    #
    # EVERY ONE WAS CONFIRMED AGAINST THE CHAIN, not against the repo and not against git:
    # `(at "code" (describe-module "ouronet-ns.<name>"))` for each, compared whitespace-
    # normalised to the block in the tree. All nine matched exactly, which is the only thing
    # that makes a skip safe -- see the fatal path in `strip_live_interfaces`.
    "PythiaLedgerV4":              "a7a553a7e5d8c2106ed1cbe88f63cda7",


    "DemiourgosLaunchpadV3":       "564c626fbaf69a2d935f5a9971f18b1d",

    # ADDED 2026-11-08, and it would otherwise have KILLED THE V26 ROUND ON CHAIN. AQP-FVT's
    # interface was never pinned here, so the planner emitted it inside the FVT transaction --
    # but `describe-module "ouronet-ns.AcquisitionFarmsVaultsTreasuriesV6"` SUCCEEDS, so it is
    # already deployed and Pact cannot re-send an interface. Nothing in the gate could see this:
    # the REPL loads every interface fresh into an empty sandbox, where re-declaring one is
    # normal. Only the chain disagrees.
    #
    # CONFIRMED AGAINST THE CHAIN BEFORE PINNING, which is the only thing that makes a skip safe:
    # `(at "code" (describe-module ...))` fetched and compared whitespace-normalised to the block
    # in the tree -- 17,301 characters each, identical. The V26 edits to 05_FVT.pact added four
    # MODULE-ONLY members and did not touch the interface, which is what that equality proves
    # rather than assumes.
    # AcquisitionFarmsVaultsTreasuriesV6 was pinned here from 2026-11-08 until 2026-11-09, when
    # S1 added four facade reader DECLARATIONS to it (the dormant/earning counters). A deployed
    # interface cannot be upgraded, so it was bumped to V7 and UNPINNED rather than re-pinned --
    # re-pinning the new hash ships every FVT consumer against a contract the chain does not have.

    "TalosStageTwo_DemiPadV4":     "c5d626e68be654a365e4f7ace55fbc75",

    "OUiThreeV2":                  "2882950784079ea3f45600bb020f5a0d",

   # 4,651




    "AqpMtxV2": "f575e2edbb5004fe9c646fed6f20f6db",

    "OuronetPolicyV2": "a603c72b5e4bfa670ba65c200b3e5e68",
    "DpofUdcV2": "fea68286aeae9e59d58e34ffe9a5ddd1",
    "OUiNineV2": "0b71b875644e2fdbfcf8c3e292abf970",
    # EliteV2 REMOVED 2026-12-23 (V80). The interface gained UR_OrchestrationLive and
    # A_SetOrchestrationLive -- the switch that arms TS01-C1's Elite-Auryn redirect only
    # after TS02-C4 is reachable. Bumped to V3.
    "OUiEightV2": "78ae6e6ac7f8a3adfe62fc36e7875ee3",
    "OUiSevenV1": "8e315019baebeb55ffdcf9b476943d98",
    "PUiOneV1": "4f81482b2de5a3836a2a8e2ab0729054",
    "TalosStageOne_AdminV2": "3113d6a6a8430e4e58142255f0ba0ba9",
    "DpdcUdcV2": "f3974b9390c4e043c5dc6229ca7a1100",
    "OUiTenV1": "f252ddbea4c7f5fa8bb2584dcba78650",
    "OUiThirteenV1": "6f8dd96407ea0cccfdac56cf2bebcc4d",


    "OUiFourV1": "5fdeec8523caff7b266966af6ffe37c9",
    "CitizenLaunchpadTalosV1": "3a69b8ca0e4fc3c0e514c32f947d019f",





    # REMOVED 2026-10-12 (second pass): OuronetInfoV2, BrandingUsagePrimaryV2,
    # DemiourgosPactTrueFungibleV2, TrueFungibleTransferV2, OuroborosV2, SwapperLiquidityV2,
    # BrandingUsageSecondaryV2, SwapperLiquidityClientV2, TalosStageOne_ClientOneV2,
    # TalosStageOne_ClientTwoV2, TalosStageOne_ClientThreeV4, TalosStageOne_ClientFourV8,
    # TalosStageOne_ClientPactsV4, BrandingUsageTertiaryV2, DpdcIssueV2, DpdcFragmentsV2,
    # SparksV2, SaleSnakesV2, SaleCustodiansV2, StoicPayV3 -- these were WRONGLY pinned here
    # as "unchanged". A live wallet simulation found "Module ouronet-ns.IGNIS does not
    # correctly implement the function OI|UC_IfpFromOutputCumulator from the interface" --
    # OuronetInfoV2's OWN declared signature had been rewritten by the original sweep's
    # tree-wide consumer pass (it type-references `object{IgnisCollectorV4.OutputCumulator}`,
    # correctly updated so the TREE keeps compiling once IgnisCollectorV3 stops existing
    # anywhere) without OuronetInfoV2 itself being version-bumped, so its CONTENT had
    # genuinely changed relative to what's live even though nothing flagged it as
    # interface-INCOMPLETE. `REPL/tools/_ifacecascade.py` found all 21 (walked to a fixed
    # point, 3 waves) and bumped each one for real (OuronetInfoV2 -> OuronetInfoV3, etc.) --
    # they no longer belong in this dict at all, confirmed-unchanged or otherwise, because
    # they no longer exist under their old names in the tree for `strip_live_interfaces` to
    # even match. See `Deploy/PureV10/README.md` for the full account.

   # 23,772 B
    "AutostakeComputerV3":                 "40f951f8e494bee66d0317036bc46f34",   #  2,884 B
    "AutostakeV4":                         "fd424c9fb14a4c37300c39f94dfa1ecd",   # 14,725
   # 14,966
    "DpdcNonceV3":                         "04197fa93a5fca269ecb9193de653fe4",   #  4,000
   # 12,354
    "PythiaV7":                            "840c32dc143ba25c29143ceb80ee35a9",   #  6,004
   #  3,636
    "SwapperIssueV5":                      "4daccf552fdbaaa348973764e1b78d14",   # 13,302
    "SwapperUsageV4":                      "bf87e6b2dbe7401aa0235feed6806e98",   #  9,854
    "SwapperV5":                           "34784f3deae020b4b31c1d603a7ca583",   #  9,711


    "VestingV5":                            "e9b42e0bd129248ab1ded5bee4c56255",

    "BrandingUsageSecondaryV4":             "9eb782d4867620462c56d3a823c2f146",
    "SparksV4":                             "627b44180c4a1d3290b8cfcd80769886",
    "SwapperLiquidityClientV4":             "92f0ffaae45f8970f81a482371f571db",
    "SwapperMtxV6":                         "1038b770ad051cb24b466965b49afee9",







    "OuroborosV4":                          "cf98d79de2647665d8256302358abc4e",
    "TalosStageOne_ClientThreeV6":          "c250358ce660b65d3b1d9023d34154b3",
    "TrueFungibleTransferV4":               "3de68ad0b45d483cce60cdfd4e8461db",

    # ADDED 2026-11-24 for PureV38. Each is CO-HOSTED in a file the round ships for an unrelated
    # reason -- a modref rename, nothing more -- so the interface itself is byte-identical to
    # what is on chain. Pact cannot upgrade an interface even to an identical body, so emitting
    # them again would abort the transaction and deploy NOTHING. Discovered by
    # `_liveinterfaces.py`, which is the check that exists because the V26 round died live at
    # transaction 01 for exactly this.
    "AcquisitionAnchorsV4":                 "5892634dd6c16c59cb61ab9714452717",




    # Shipped by PureV37 three days ago and unchanged since; `11_deploy.pact` carries the file
    # again only for its DsaV7 modref rename. Found by the fresh `--probe`, not by reasoning --
    # the snapshot predated V37's own landing.
    "OUiFifteenV2":                         "6310daf5328eab88af53c54961b0be7c",








    # PureV56, 2026-12-03. ONE interface, and it is the one V55 BUMPED -- which is this
    # registry's pattern running one round later: an interface you were right to SEND last time
    # is an interface you must PIN this time, and the difference is invisible from the source.
    # `DispenserV11` went live with V55 (`Deploy/PureV55/SHIPPED.json`, sealed 2026-12-03) and
    # V56 ships `03_DSP+.pact` again only because DSP's modref to AcquisitionDominanceV2 has to
    # become V3. The interface itself is untouched.
    #
    # Verified before pinning, as this registry's discipline requires: `Deploy/LIVE-INTERFACES
    # .json` reports `identical: true` with `live_bytes == repo_bytes == 7404` and
    # `signatures_match: true` over 81 signatures -- a BYTE comparison against
    # `(at "code" (describe-module ...))`, not a signature match. The md5 below is of the same
    # 7,404-byte block, taken from the tree.
    #
    # Caught by `_liveinterfaces.py --check` against the assembled round, which reported it as
    # "EMITTED BUT LIVE ... THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING" -- transaction 06,
    # i.e. AQP-EVCT and DSP. Note which modules that is: AQP-EVCT would have been lost too,
    # because an aborted transaction deploys NOTHING, not "everything except the interface".
    "DispenserV11":                        "f5df52a4800baa129dd00430861f013f",
    #
    # PureV59, 2026-12-03. `AcquisitionDominanceV3` went live with V56 and V59 ships
    # `03b_DOM.pact` again for a MODULE change only -- one @doc on
    # URC_ScoreEntityUserBaseWeight. The interface did not move a byte, and Pact refuses to
    # upgrade an interface even to an identical body.
    #
    # Verified before pinning, as this registry's discipline requires:
    # `Deploy/LIVE-INTERFACES.json` reports `identical: true` with
    # `live_bytes == repo_bytes == 9003` and `signatures_match: true` over 37 signatures -- a
    # BYTE comparison against `(at "code" (describe-module ...))`, not a signature match.
    #
    # Caught by `_liveinterfaces.py --check` against the assembled round: "EMITTED BUT LIVE ...
    # THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING". That transaction is 01 -- which carries
    # RPS, the entire point of V59 -- and an aborted transaction deploys NOTHING, not
    # "everything except the interface". Unpinned, this round would have failed the same way
    # V58 did and for a different reason.
    "AcquisitionDominanceV3":              "e7b3ed6881ffd1340579ceb3bed044b6",




    "TalosStageTwo_ClientThreeV18":          "87babbab506ea650d1dc724dd05ef07d",
    "OUiFourteenV3":                         "1e110124bcff2ed803813e46e1e9c767",
    # ---------------------------------------------------------------------------------------
    # PINNED 2026-12-26, FOR PureV81 -- and all eleven are PureV80's bumps, now LIVE. This is
    # post-round bookkeeping that V80's send left undone: the moment a bumped interface lands, it
    # becomes an interface that must never be emitted again, because Pact cannot upgrade an
    # interface even to an identical body. V81 is a near-full redeploy, so it re-emits every
    # interface its modules carry -- and `_liveinterfaces.py --check` reported all eleven as
    # `EMITTED BUT LIVE ... THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING`.
    #
    # NOTE WHAT IS **NOT** HERE. `TalosStageOne_ClientTwoV7` was in the same report and is NOT
    # pinned: the tree adds `UEV_IzNotEliteAuryn` to it, so live and tree disagree on MEMBERS and
    # the tool said so separately -- `SIGNATURES DIFFER ... [tree +1 member(s) vs live]`. That
    # needs a VERSION BUMP (-> V8) and a consumer cascade, and pinning it would have shipped forty
    # files against a contract the chain does not have. The two findings look alike in the output
    # and have opposite repairs; the tool distinguishing them is the only reason this is right.
    "AcquisitionFarmsVaultsTreasuriesV17":   "3e26594b185c28f716e4612d5614c255",
    "AcquisitionRewardCostsV6":              "a547e37d644c18bd2684407c5dd8ba8c",
    "AcquisitionRewardEvictionV7":           "edcd51c8729fd00584d47ab939acb5b2",
    "AcquisitionRewardPerShareV19":          "0744759bd7077b9210fbe652811f64bd",
    "AcquisitionScoresV18":                  "5f8ad8fd2013df5ffe9f2ebb574003e1",
    "AcquisitionVacateV15":                  "6265a2e7cafe7d8c259fcc742a8e5764",
    "AqpMtxV3":                              "02f0618e775d5a26a86972d005c7fce3",
    "DispenserV14":                          "21c087b458a91cf1f8938c5bfb8b552d",
    "EliteV3":                               "80964f486f0f45204e40a856b032057b",
    "TalosStageOne_ClientOneV5":             "37fa4b1493a4587d79ea5f5099558ad5",
    "TalosStageTwo_ClientThreeV22":          "a25c05d9b40ef1ac698a3eda74bf2886",
}


def strip_live_interfaces(code, rel):
    """Remove already-deployed, unchanged interfaces. Fatal if one has drifted."""
    import hashlib
    from _pactlex import balanced
    for name, want in LIVE_INTERFACES.items():
        m = re.search(r'^\(interface\s+' + re.escape(name) + r'\b', code, re.M)
        if not m:
            continue
        end = balanced(code, m.start())
        if end < 0:
            sys.exit(f"_deploybundle: unbalanced interface {name} in {rel}")
        block = code[m.start():end + 1]
        got = hashlib.md5(block.encode("utf8")).hexdigest()
        if want is None:
            print(f"  interface {name}: md5 {got}  <-- pin this in LIVE_INTERFACES")
        elif got != want:
            sys.exit(f"_deploybundle: interface {name} has CHANGED (md5 {got}, pinned {want}).\n"
                     f"  It is already on chain and Pact cannot upgrade an interface. Version-bump\n"
                     f"  it ({name} -> {name}V2), re-point every implements/modref, and remove it\n"
                     f"  from LIVE_INTERFACES. Do NOT re-pin the hash -- that ships a module\n"
                     f"  against a contract the chain does not have.")
        code = code[:m.start()] + f";; {name}: already deployed and unchanged -- see LIVE_INTERFACES\n" + code[end + 1:]
    return code


def deployables(src):
    """Ordered [(kind, name)] of the top-level constructs a pact FILE actually deploys.

    A pact file is not a module. `05_DPTF.pact` deploys THREE interfaces and one module;
    `01_DALOS.pact` deploys five interfaces and DALOS. The deploy header used to list file
    paths under the words "Modules in this transaction", which is wrong twice over: it named
    the wrong unit, and it hid the interface ordering -- the one thing that actually cannot be
    reordered, because an interface must load before anything that `implements` it.

    Top-level only: the regex is anchored at column 0, and every interface/module in this tree
    starts there, while nested `(module ...)` text inside a REPL fixture or a doc string is
    always indented.
    """
    return [(m.group(1), m.group(2)) for m in DEPLOYABLE_RE.finditer(src)]


def split_tables(src):
    """(module-code, [table names]) -- top-level create-table calls stripped off the end."""
    tables = TABLE_RE.findall(src)
    code = TABLE_RE.sub("", src).rstrip()
    return code, tables


def write(steps, budget, maxbytes, mode="upgrade", existing=frozenset()):
    for d in (PURE, INIT, ASSETS):
        os.makedirs(d, exist_ok=True)
    inventory = []
    manifest = []
    seq = 0          # position in the FULL sequence, init steps included
    dep = 0          # position among the deploy files only -- this is the filename
    ndep = sum(1 for x in steps if x["kind"] == "batch")
    nstep = len(steps)
    for s in steps:
        seq += 1
        if s["kind"] != "batch":
            manifest.append((seq, None, "INIT", s["label"], 0, [], s["file"], s["line"]))
            emit_init(seq, s)
            continue
        dep += 1
        names = [os.path.splitext(os.path.basename(p))[0] for p in s["pacts"]]
        # Filenames are the DEPLOY index (01..N), not the sequence index. Numbering them by
        # sequence position gave 06, 09, 12, 13, 38, 56, 91 -- gaps wherever an init step sat,
        # which reads like missing files. The sequence position is in the header instead, because
        # it is what tells you which init steps must have run first.
        fn = f"{dep:02d}_deploy.pact"
        body = [
            ";; ---------------------------------------------------------------------------",
            f";; OURONET DEPLOY -- file {dep} of {ndep}",
            f";; This is STEP {seq} of {nstep} in the full sequence (see Deploy/MANIFEST.md).",
            # "Steps 1-0 must have run first" is what this said on the FIRST file, which is
            # nonsense -- and the first file is the one most likely to be read by someone who
            # has not sent anything yet. Say "nothing precedes it" instead.
            (";; NOTHING precedes it." if seq <= 1 else
             f";; Steps 1-{seq-1} must have run first, including the init steps between deploys."),
            f";; {len(s['pacts'])} source file(s), {s['gas']:,} gas measured in the REPL gas"
            f" model, {s['bytes']:,} bytes",
            ";;",
            ";; Source files in this transaction, IN ORDER (do not reorder):",
        ]
        for p in s["pacts"]:
            body.append(f";;   {os.path.relpath(p, ROOT)}")
        # What this transaction actually DEPLOYS, construct by construct. A source file is a
        # container: most hold one or more interfaces AND a module, and the interfaces must
        # load first because the module `implements` them. Listing files alone hid that order.
        body += [";;", ";; What it DEPLOYS, in load order:"]
        n_if = n_mod = n_tab = 0
        for p in s["pacts"]:
            rel = os.path.relpath(p, ROOT)
            psrc = strip_comments(strip_repl(open(p, encoding="utf8", errors="replace").read(), p))
            pcode, ptables = split_tables(psrc)
            pcode = strip_live_interfaces(pcode, rel)
            pcode = strip_docs_modules_only(pcode, rel)
            body.append(f";;   -- {rel}")
            for kind, name in deployables(pcode):
                body.append(f";;      {'interface' if kind == 'interface' else 'module   '}  {name}")
                n_if += kind == "interface"
                n_mod += kind == "module"
            for t in ptables:
                body.append(f";;      table      {t}")
                n_tab += 1
        body.insert(body.index(";; What it DEPLOYS, in load order:"),
                    f";; TOTAL: {n_if} interface(s), {n_mod} module(s), {n_tab} table(s)")
        body += [
            ";;",
            ";; Paste this whole file as ONE transaction. It needs the Ouronet admin signature",
            ";; and the `ouronet-ns` namespace, which the first line sets.",
            ";; ---------------------------------------------------------------------------",
            "",
            '(namespace "ouronet-ns")',
            "",
        ]
        for p in s["pacts"]:
            rel = os.path.relpath(p, ROOT)
            src = strip_comments(strip_repl(open(p, encoding="utf8", errors="replace").read(), p))
            code, tables = split_tables(src)
            code = strip_live_interfaces(code, rel)
            code = strip_docs_modules_only(code, rel)
            is_new = any(k in rel.replace(os.sep, "/") for k in NEW_KEYS)
            inventory.append((rel, tables))
            body.append(f";; ===== {rel} {'=' * max(0, 60 - len(rel))}")
            body.append(code)
            if tables:
                want = ([t for t in tables if t not in existing]
                        if (is_new or mode != "upgrade") else [])
                skipped = [t for t in tables if t not in want]
                body.append("")
                body.append(f";; --- tables for {os.path.basename(rel)} "
                            f"({len(tables)} defined) ---")
                if is_new:
                    body.append(";; NEW MODULE this round -- not live on chain, so its tables do")
                    body.append(";; not exist yet and these create-table calls are ACTIVE.")
                elif mode == "upgrade":
                    body.append(";; UPGRADE MODE: this module is assumed already deployed, so its")
                    body.append(";; tables already exist and (create-table) would ABORT the whole")
                    body.append(";; transaction. They are listed here, commented, for reference.")
                    body.append(";; If any of these is NEW since the last deploy, uncomment JUST it.")
                elif skipped:
                    body.append(f";; {len(skipped)} table(s) omitted as already existing.")
                for t in tables:
                    body.append((";; " if t not in want else "") + f"(create-table {t})")
            body.append("")
        emit(os.path.join(PURE, fn), "\n".join(body) + "\n")
        manifest.append((seq, dep, "DEPLOY", ", ".join(names), s["gas"], s["pacts"], fn, 0))
    if RND is not None:
        emit_imp_delta(RND)
        report_coverage(RND, {x for s2 in steps if s2["kind"] == "batch" for x in s2["pacts"]})
    write_manifest(manifest, steps, budget, maxbytes, mode)
    write_tables(inventory, mode, existing)
    write_init_readme()
    # The 3_Assets placeholder is a file on disk rather than a literal here, because it is prose
    # that will be replaced wholesale once the Bloodshed/FVT question is settled.
    tpl = os.path.join(ROOT, "REPL", "tools", "_assets_readme.md")
    if os.path.exists(tpl):
        emit(os.path.join(ASSETS, "README.md"), 
            open(tpl, encoding="utf8").read())
    # SAY WHICH MODE RAN. This line used to read "wrote Deploy/ ..." unconditionally, including
    # under `--check`, which does not write a byte (see `emit`). A tool that reports an action it
    # did not take is the same class of defect as a check that only prints: the output stops being
    # evidence of anything. Noticed 2026-09-24 while verifying the pipeline mid-deploy.
    _verb = "regenerated (in memory)" if CHECK else "wrote"
    print(f"\n{_verb} {os.path.relpath(OUT, ROOT)}/ -- "
          f"{sum(1 for m in manifest if m[2] == 'DEPLOY')} deploy files + MANIFEST.md")
    # SAY WHERE THE GAS CAME FROM. Every batch boundary in this round is a consequence of these
    # numbers, so "which measurement planned this?" is not a detail -- a plan plotted against a
    # stale sidecar looks exactly like one plotted against a fresh run.
    print(f"gas readings: {len(GAS_READINGS)} from {GAS_SOURCE[0]}")
    # SIZE-CHECK THE EMITTED FILES, not the planned module bytes. The planner budgets on the
    # size of the module SOURCES; what actually gets pasted is source + header. When the header
    # grew (2026-09-21, to list interfaces/modules/tables instead of file paths) it added ~2 KB
    # per file and pushed two transactions over `maxbytes` -- silently, because nothing measured
    # the thing that ships. A budget enforced on a proxy is not enforced.
    over = []
    for f in sorted(os.listdir(PURE)):
        if not f.endswith("_deploy.pact"):
            continue
        n = os.path.getsize(os.path.join(PURE, f))
        if maxbytes and n > maxbytes:
            over.append((f, n))
    if over:
        print(f"\n  !! {len(over)} EMITTED file(s) exceed maxbytes ({maxbytes:,}):")
        for f, n in over:
            print(f"     {f}  {n:,} bytes  (+{n - maxbytes:,})")
        print("  !! HEADER_RESERVE is too small for this tree. Raise it (the planner will split"
              " one more transaction), or raise --maxbytes if the real chain limit is known to"
              " be higher.")
    return over


INIT_SEQ = []
RND = None          # the active round, so write() can emit its IMP delta
STRIPPED = []
ORPHANS = []        # modules the round REQUIRES but no deploy chain carries -> must be hand-added
CENSUS  = []        # tree files neither planned nor excluded -> a coverage report, NOT a deploy list
# MODULES NOT YET ON CHAIN -- the counterpart of LIVE_INTERFACES, and the same discipline.
#
# `is_new` drives whether a module's `create-table` calls are emitted ACTIVE or commented out.
# Upgrade mode comments them, on the correct assumption that the module is already deployed and
# `(create-table X)` would abort the transaction. For a module that has NEVER been deployed the
# assumption is simply false, and suppressing its tables emits a module that loads, passes every
# signature check, and then fails on the first read of anything it owns.
#
# This list is global rather than per-round because `Deploy/1_Pure/` is the FROM-SCRATCH planner:
# building a virgin chain, every create-table must be active, so "active" is right there under
# both readings. `_livetables.py` probed UNITY's ten and returned INCONCLUSIVE on all ten -- it
# cannot ask about a table whose module is absent -- which is the measurement that says this
# belongs here and not in the probe registry.
#
# LIFECYCLE, and it is the same one LIVE_INTERFACES has: once the round lands, the module IS on
# chain and the entry becomes WRONG IN THE DANGEROUS DIRECTION -- active create-tables would then
# abort every transaction carrying it. Empty this when sealing the round. `Deploy/PureV31/README.md`
# names it in the post-deploy steps so it is not a thing to remember unaided.
NEW_MODULES = [
    "0_Stoa/unity/01_UNITY.pact",        # PureV31. Ten tables, none of them on chain.
    # AQP-DOM, the Dominance-Point epoch history. A module that has NEVER been deployed, so the
    # upgrade-mode assumption behind suppressing its create-tables is simply false, and
    # `Deploy/1_Pure/16_deploy.pact` was shipping all three of
    # `DOM|T|Epoch` / `P|T` / `P|MT` COMMENTED OUT -- the module would load, pass every
    # signature check, and die on the first read of the epoch history it exists to own. That is
    # the V1 outage shape, verbatim, and it was caught by `_livetables.py --check` rather than
    # by anyone reading the emitted file.
    # `--probe` returns INCONCLUSIVE on all three (it cannot ask about a table whose module is
    # absent), which is the measurement that puts this here and not in the probe registry --
    # the same reading as UNITY's ten above.
    # 03_AQP/03b_DOM.pact WAS HERE and is REMOVED, 2026-12-02, the round having landed.
    # Its three create-tables shipped ACTIVE in PureV52/03 and `DOM|T|Epoch`, `P|T` and
    # `P|MT` now exist -- `_livetables.py --probe` confirms 235 of 237 suppressed tables
    # present. Leaving it would un-suppress them on the NEXT round and abort the first
    # transaction that carried one: `create-table` fails when the table already exists.
    # The README names this because `NEW_MODULES` has no self-check, unlike SHIPPING below.
    #
    # AQP-STAKE, the SHORT (point-read) stake-beneficiary client surface. ADDED 2026-12-21 for
    # PureV76 and REMOVE IT once that round lands, for the reason the AQP-DOM note above gives:
    # leaving it un-suppresses `P|T` / `P|MT` on the NEXT round and aborts the first transaction
    # that carries one, because `create-table` fails when the table already exists.
    #
    # VERIFIED, NOT ASSUMED. `12_deploy.pact` was emitting both of its tables COMMENTED OUT --
    # the module would have loaded, implemented `OuronetPolicyV2` correctly, passed every
    # signature check, and died on its FIRST `P|A_AddIMP`, which writes `P|MT`. That call is
    # made by `P|A_Define` during init, so the failure would have landed in the init
    # transaction of the round rather than in front of a user -- but the shape is the V1
    # outage's, and nothing except this entry prevents it.
    # 03_AQP/05b_STAKE.pact WAS HERE and is REMOVED, 2026-12-24, PureV76 having SEALED on
    # 2026-12-22 (`Deploy/PureV76/SHIPPED.json`). The note above predicted this failure in its
    # own words -- *"leaving it un-suppresses `P|T` / `P|MT` on the NEXT round and aborts the
    # first transaction that carries one"* -- and PureV80 IS the next round, so it happened:
    # `07_deploy.pact` emitted `(create-table P|T)` ACTIVE, and `_livesandbox.py --round` died
    # on `Table ouronet-ns.AQP-STAKE_P|T already exists`, 7 of 11 transactions reached. On
    # mainnet that aborts transaction 07 and deploys NOTHING -- losing AQP-STAKE, AQP-VCT and
    # everything else batched with it.
    #
    # NOTE WHAT DID *NOT* CATCH IT. The gate was green, `_livetables.py --check` was satisfied,
    # `--cover` reported a clean closure and `_liveinterfaces.py --check` called the round clean.
    # A stale entry here is INVISIBLE to every static check, because un-suppressing a
    # create-table produces a file that is still well-formed Pact -- it is only wrong against a
    # chain. `NEW_MODULES` has no self-check, which the AQP-DOM note above already says, and
    # this is the second time the prediction in a comment came true rather than the comment
    # being acted on. The ROUND REPLAY is what found it, both times.
    #
    # TS02-C4, the ELITE-AURYN orchestrator. ADDED 2026-12-23 for PureV80 and REMOVE IT once that
    # round lands, for the reason the AQP-DOM note above gives.
    #
    # SAME SHAPE AS AQP-STAKE's, AND CAUGHT THE SAME WAY -- by `_livetables.py --check`, which
    # reported `TS02-C4.P|T` / `P|MT` as UNVERIFIED rather than by anyone reading the emitted
    # file. Without this entry both ship COMMENTED OUT: the module loads, implements
    # `OuronetPolicyV2` correctly, passes every signature check, and dies on its FIRST
    # `P|A_AddIMP` -- which `P|A_Define` makes during the round's own init, registering the six
    # IMP seats every `ELITE|C_*` door needs. So the failure lands inside the deploy round, which
    # is the better place for it, but the operation it breaks is the one the round exists to add.
    # 3_Talos/06_TS02-C4.pact WAS HERE and is REMOVED, 2026-12-24, PureV80 having SEALED the
    # same day (`Deploy/PureV80/SHIPPED.json`, 31 modules confirmed on chain with every declared
    # name; `_tableevidence.py --probe` reports 251 exist / 0 missing, which includes
    # `TS02-C4.P|T` and `P|MT`). Removed AT SEAL rather than at the next round's cut, because
    # BOTH previous entries were removed by the round that TRIPPED OVER THEM rather than by the
    # round that landed them -- AQP-DOM in V52, AQP-STAKE in V76 -- and in V76's case the comment
    # predicting the failure was read only afterwards, in the post-mortem. The window in which
    # this entry is wrong opens the instant the round seals, so it closes here.
]

NEW_KEYS = list(NEW_MODULES)


def emit_imp_delta(rnd):
    """The round's IMP delta as its own init file -- the registrations the source expects and a
    live chain does not have.

    This is NOT `P|A_Define`. `P|A_AddIMP` ends in `UC_AppL` = `(+ in [item])`, a blind append
    with no dedupe (measured: re-running one module's `P|A_Define` took IGNIS' IMP from 16 to 17),
    and `P|UEV_IMC` -> `UEV_Any` maps `UC_Try` over the whole list with no short-circuit. Replaying
    a define block therefore taxes every billed operation on the chain, permanently, and nothing
    reports it. So an upgrade round ships the difference and only the difference.

    `create-capability-guard` on ANOTHER module's capability works from a plain transaction
    (measured 2026-09-20), which is what makes each line below expressible without the registrar
    module's own code running.
    """
    delta = rnd.get("imp_delta") or []
    if not delta:
        return
    n = len(INIT_SEQ) + 1
    fn = f"{n:02d}_init.pact"
    L = [";; ---------------------------------------------------------------------------",
         f";; OURONET INIT -- file {n}",
         ";; IMC POLICY DELTA for this round.",
         ";;",
         ";; Each line adds ONE registration that the current sources expect and the live chain",
         ";; does not have. Derived, not written: `python3 REPL/tools/_impdiff.py --live SNAP`",
         ";; computes it from every module's `P|A_Define` minus a snapshot of what is on chain.",
         ";;",
         ";; REPLAY IS SAFE, and this header used to say the opposite. It warned that `P|A_AddIMP`",
         ";; is a blind append with no dedupe, so a replayed `P|A_Define` block was a permanent gas",
         ";; tax on every billed operation. That was TRUE until 2026-09-21, when commit b6e87ef6",
         ";; (`Close the IMC guard chain`) made the add idempotent across 59 modules. Censused",
         ";; 2026-09-24: all 58 `P|A_AddIMP` implementations in the tree now branch on",
         ";; `(contains policy-guard mp)` and leave an existing guard alone. So re-running a define",
         ";; block costs gas once and changes nothing.",
         ";;",
         ";; PREFER THE DELTA ANYWAY. It is the minimum change, it is derived rather than written,",
         ";; and it does not re-acquire admin capabilities you would otherwise not need to sign.",
         ";; But if you are unsure whether a registration landed, RE-RUN IT -- that is now the",
         ";; cheap option, and the old warning made it look like the expensive one.",
         ";;",
         ";; SIGNERS: each call needs the TARGET module's admin key --",
         ";;   `P|A_AddIMP` opens with `(with-capability (GOV|<TARGET>_ADMIN) ...)`.",
         ";;",
         f";; {len(delta)} registration(s).",
         ";; ---------------------------------------------------------------------------",
         "",
         '(namespace "ouronet-ns")',
         ""]
    for target, registrar, cap in delta:
        L.append(f";; {registrar} -> {target}")
        # FULLY QUALIFIED. These forms get pasted one at a time as often as whole-file, and a
        # bare module reference outside the namespace fails as "Module X has no such member",
        # which reads as a missing function rather than a missing namespace. Cost twenty
        # minutes live on 2026-09-24 against DSP.DSP|S2-GOV. A paste-ready form must not
        # depend on ambient state that is not visible in the lines being pasted.
        L.append(f"(ouronet-ns.{target}.P|A_AddIMP "
                 f"(create-capability-guard (ouronet-ns.{registrar}.{cap})))")
    emit(os.path.join(INIT, fn), "\n".join(L) + "\n")
    INIT_SEQ.append((n, "—", "IMC POLICY DELTA (generated by _impdiff.py)",
                     len(delta), False, "REPL/tools/_deploybundle.py", 0))
    return fn


def emit_init(seq, step):
    """One file per init step: the real forms, the signers, and an honest flag if it looks like a
    sandbox fixture rather than a deployment step."""
    body, sigs = extract_init(step)
    label = step["label"]
    fixture = [h for h in FIXTURE_HINTS
               if h.lower() in label.lower()
               or any(h.lower() in f.lower() for _, f in body)]
    n = len(INIT_SEQ) + 1
    fn = f"{n:02d}_init.pact"
    L = [";; ---------------------------------------------------------------------------",
         f";; OURONET INIT -- file {n}",
         f";; STEP {seq} of the full sequence (see Deploy/MANIFEST.md).",
         f";; Label : {label}",
         f";; Source: {step['file']}:{step['line']}",
         ";;"]
    if sigs:
        L.append(";; SIGNERS this block used in the REPL (translate to real transaction signers):")
        for k in dict.fromkeys(sigs):
            L.append(f";;   {k}")
        L.append(";;")
    if fixture:
        L += [";; !! LIKELY A SANDBOX FIXTURE, NOT A DEPLOYMENT STEP.",
              f";; !! Matched: {', '.join(sorted(set(fixture)))}",
              ";; !! These blocks create or fund test accounts so the REPL chain can run. Shipping",
              ";; !! one to mainnet would create real accounts and move real value. REVIEW BEFORE",
              ";; !! USING. This is a flag from a keyword match, not a judgement -- a block can be",
              ";; !! flagged and still be required, or unflagged and still be a fixture.",
              ";;"]
    if not body:
        L += [";; NO DEPLOYABLE FORMS. Everything in this block was REPL scaffolding (print,",
              ";; expect, env-*). Nothing to run -- kept so the numbering matches the sequence.",
              ";; ---------------------------------------------------------------------------"]
    else:
        L += [f";; {len(body)} form(s) below, lifted verbatim from the source.",
              ";; ---------------------------------------------------------------------------",
              "", '(namespace "ouronet-ns")', ""]
        for ln, f in body:
            L.append(f";; {os.path.basename(step['file'])}:{ln}")
            L.append(f)
            L.append("")
    emit(os.path.join(INIT, fn), "\n".join(L) + "\n")
    INIT_SEQ.append((n, seq, label, len(body), bool(fixture), step["file"], step["line"]))


def write_init_readme():
    L = ["# Init steps\n",
         f"{len(INIT_SEQ)} init/config steps, in sequence order. **These are extracted, not "
         "generated.**\n",
         "Each file carries the real forms from its source block with the REPL scaffolding "
         "(`print`, `expect`, `env-*`) stripped, plus the signer keys that block used. The "
         "`env-sigs` keys are REPL names -- translate them to the real signers your pipeline "
         "uses.\n",
         "**Two things this cannot do for you.** It cannot know your keysets, and it cannot "
         "decide which blocks are sandbox fixtures. Blocks matching a fixture keyword are flagged "
         "in their own header; the flag is a keyword match, so a required block can be flagged and "
         "a fixture can be missed. Read each one.\n",
         "| file | step | forms | label | flag |",
         "|---:|---:|---:|---|---|"]
    for n, seq, label, nf, fx, sf, sl in INIT_SEQ:
        L.append(f"| `{n:02d}_init.pact` | {seq} | {nf} | {label[:56]} | "
                 + ("**fixture?**" if fx else "") + " |")
    nempty = sum(1 for x in INIT_SEQ if x[3] == 0)
    nfix = sum(1 for x in INIT_SEQ if x[4])
    L.append(f"\n**{len(INIT_SEQ)} steps** · {nfix} flagged as possible fixtures · "
             f"{nempty} carry no deployable forms (pure REPL scaffolding).\n")
    emit(os.path.join(INIT, "README.md"), "\n".join(L) + "\n")


def write_tables(inventory, mode, existing):
    tot = sum(len(t) for _, t in inventory)
    L = ["# Tables, per module\n",
         f"**Mode: `{mode}`.** {tot} tables are defined across the modules in this plan.\n",
         "`(create-table X)` **fails if X already exists**, and which tables exist is a property of "
         "the chain that this repository cannot determine (see the note at the top of "
         "`REPL/tools/_deploybundle.py`). So ask the chain.\n",
         "## Probe: paste this as ONE read-only transaction\n",
         "It returns a row per table that exists and errors on the first that does not, so run it "
         "in chunks, or wrap each in `(try \"MISSING\" (describe-table ...))` if your pipeline "
         "allows.\n",
         "```pact"]
    for rel, tables in inventory:
        if not tables:
            continue
        L.append(f";; {rel}")
        for t in tables:
            L.append(f'(try "MISSING {t}" (let ((x (describe-table {t}))) "{t}"))')
    L.append("```\n")
    L.append("## Inventory\n")
    L.append("| module | tables |")
    L.append("|---|---|")
    for rel, tables in inventory:
        L.append(f"| `{os.path.basename(rel)}` | " +
                 (", ".join(f"`{t}`" for t in tables) if tables else "*none*") + " |")
    emit(os.path.join(OUT, "TABLES.md"), "\n".join(L) + "\n")


def write_manifest(manifest, steps, budget, maxbytes, mode="upgrade"):
    batches = [s for s in steps if s["kind"] == "batch"]
    ndep = len(batches)
    L = []
    L.append("# Ouronet deploy plan\n")
    L.append("**Generated** by `python3 REPL/tools/_deploybundle.py --write`. "
             "Do not hand-edit; regenerate.\n")
    L.append(f"- per-transaction gas budget: **{budget:,}** "
             f"(StoaChain block limit {BLOCK_LIMIT:,})")
    L.append(f"- module-deploy transactions: **{len(batches)}**")
    L.append(f"- modules deployed: **{sum(len(b['pacts']) for b in batches)}**")
    L.append(f"- measured module gas: **{sum(b['gas'] for b in batches):,}**\n")
    L.append("## Read this before deploying\n")
    L.append("**The gas figures are REPL figures.** They come from `env-gasmodel \"table\"`, the "
             "same model the chain uses, measured by running the deploy chain. They do **not** "
             "include per-transaction overhead or signature verification. The budget above leaves "
             "headroom for that, but the batches are a **proposal to validate on testnet**, not a "
             "guarantee.\n")
    L.append("**Order is the safety property.** A module may only reference modules already "
             "deployed. Nothing here has been reordered, and the numbered steps must be executed "
             "in the order given.\n")
    L.append("**The `INIT` steps are not generated.** Between runs of module deploys the chain "
             "performs initialisation -- registering inter-module policies, seeding constants, "
             "minting genesis supply. Those need signatures, keysets and transaction data that "
             "only you can supply, and some blocks in the REPL chain are sandbox fixtures that "
             "must **not** reach mainnet. Each is listed below with its source location so you can "
             "lift the real calls out of it. **Do not skip them:** a module deployed after an init "
             "step may depend on that step having run.\n")

    # HAND-AUTHORED MANUAL STEPS MUST APPEAR IN THE PLAN, 2026-10-23.
    #
    # They did not, and the omission was the same defect this file already names for modules:
    # "an absent module is indistinguishable from a forgotten one". A MANUAL step sat checked in
    # under Deploy/2_Init/ with its ordering written in its OWN header and nowhere else, so an
    # operator working down MANIFEST.md -- which is what this document is FOR -- never saw it.
    # `00_MANUAL_rotate-s2-governor.pact` had been in that position since it was written: its
    # header says "RUN THIS AFTER Deploy/1_Pure/24_deploy.pact" and the plan never mentioned it.
    #
    # Listing them by scanning the directory, not from a hardcoded list, so a MANUAL step added
    # later cannot repeat this by being forgotten in a second place.
    # A ROUND MANIFEST LISTS THE ROUND'S OWN STEPS, NOT THE WHOLE 2_Init DRAWER.
    #
    # OWNER RULING, 2026-11-18: *"everything that i need to deploy has to be in this folder, i
    # don't want stray pact files in other folders that i'm supposed to search and deploy.
    # that's why we have deploy pipelines, to bring everything into a single folder."*
    #
    # The scan below is right for the FULL `Deploy/MANIFEST.md` -- the from-scratch planner,
    # where every 2_Init step is genuinely in scope. It is WRONG for a per-round
    # `MANIFEST-round.md`, and dangerously so: `Deploy/2_Init/` holds steps from V13/V14-era
    # rounds that are ALREADY APPLIED (verified against mainnet 2026-11-18 -- drift-locked 15/15,
    # stream-eligible 9/9, min-inject-amount 11/11). An operator working down that list re-runs
    # them, and `backfill-stream-eligible` is a LATCH written unconditionally, so a second run
    # silently UN-latches every owner who has latched since. The round manifest would have been
    # instructing him to do it.
    #
    # So `--round-folder DIR` switches the section to DIR's OWN out-of-sequence transactions --
    # any `.pact` that is not an `NN_deploy.pact`. That is self-maintaining (a step added to the
    # folder appears here automatically) and it enforces the ruling rather than restating it: a
    # manual step that is not IN the round folder does not get listed, which is the same thing as
    # saying it is not part of the round.
    rf = None
    if "--round-folder" in sys.argv:
        rf = os.path.abspath(sys.argv[sys.argv.index("--round-folder") + 1])
    if rf is not None:
        extra = sorted(f for f in (os.listdir(rf) if os.path.isdir(rf) else [])
                       if f.endswith(".pact") and not re.match(r"^\d+_deploy\.pact$", f))
        L.append("## Out-of-sequence transactions -- IN THIS FOLDER\n")
        if extra:
            L.append("These are real transactions that no generator can emit (a schema backfill, "
                     "a config step). They ship **inside this round folder**, so everything this "
                     "round needs is in one place. Each states its own position in its header.\n")
            for f in extra:
                run = ""
                try:
                    head = open(os.path.join(rf, f), encoding="utf-8").read(4000).splitlines()
                    run = next((l.lstrip(";  ").strip() for l in head if "RUN THIS" in l), "")
                except OSError:
                    pass
                L.append(f"- `{f}`" + (f"  \n  &nbsp;&nbsp;*{run}*" if run else ""))
        else:
            L.append("**None.** Every transaction in this round is a numbered module deploy.\n")
        L.append("")
        L.append("**Nothing in `Deploy/2_Init/` belongs to this round.** That directory holds "
                 "hand-authored steps from EARLIER rounds, and they are already applied. Do not "
                 "work down it.\n")
        manual = []
    else:
        manual = sorted(f for f in os.listdir(INIT)
                        if f.startswith("00_MANUAL_") and f.endswith(".pact")) if os.path.isdir(INIT) else []
    if manual:
        L.append("## ⚠ MANUAL steps -- hand-authored, NOT in the numbered sequence below\n")
        L.append("These are real transactions that must be run, but no generator can emit them: "
                 "each needs data, signatures or an ordering only the owner can supply. **They do "
                 "not appear in the numbered steps**, so working down that list alone will skip "
                 "them. Each file states its own position in its header -- read it before "
                 "deploying, not after.\n")
        for f in manual:
            why = ""
            try:
                head = open(os.path.join(INIT, f), encoding="utf-8").read(4000).splitlines()
                lab = next((l.split("Label :", 1)[1].strip() for l in head if "Label :" in l), "")
                run = next((l.lstrip(";; ").strip() for l in head if "RUN THIS" in l), "")
                why = f" -- {lab}" + (f"  \n  &nbsp;&nbsp;*{run}*" if run else "")
            except OSError:
                pass
            L.append(f"- `Deploy/2_Init/{f}`{why}")
        L.append("")

    if rf is not None and CENSUS:
        # Deliberately NOT printed into a round manifest as a list of paths. In a scoped round
        # "not planned" means "unchanged, left out on purpose", and a round manifest is read as
        # an instruction sheet -- see the note at CENSUS.extend().
        L.append(f"*(Coverage: {len(CENSUS)} tree file(s) are not in this round. That is "
                 f"expected -- they name no bumped interface and are byte-identical to the last "
                 f"shipped checkpoint. They are NOT something to deploy; `_deploybundle.py "
                 f"--round <name> --check` lists them if you want the names.)*\n")
    if ORPHANS:
        L.append("## ⚠ Modules that must redeploy but are in no deploy chain\n")
        L.append("These name an interface that bumped this round, so Pact's cascade rule requires "
                 "them to be redeployed -- but no deploy chain loads them, so **they are not in "
                 "the files below**:\n")
        for o in ORPHANS:
            L.append(f"- `{os.path.relpath(o, ROOT)}`")
        L.append("")
        L.append("`01_DPL-UR.pact` is expected: Stage Z deploys from `deploy-stagezz.repl`, a "
                 "separate chain that runs last.\n")
        L.append("**RESOLVED 2026-10-07, and the resolution is that this list means something "
                 "narrower than it says.** It used to end: *\"`09_AQP-INFO.pact` is **not** "
                 "expected ... nothing deploys it ... if it is live on mainnet today, it is about "
                 "to be left on a stale interface.\"* All three of these are LIVE and CURRENT. "
                 "`09_AQP-INFO.pact` and `14_O-UI-FOURTEEN.pact` shipped in `Deploy/PureV3/08` "
                 "(confirmed on chain: `URH_AQP|AllPoolIds` returns 7, and those pools exist only "
                 "if Step 7 ran, which that transaction carries); `13_O-UI-THIRTEEN.pact` shipped "
                 "in `Deploy/PureV2/33`; and all three are in `Deploy/PureV4` for the EquityV3 "
                 "round. `01_DPL-UR.pact` is expected -- Stage Z deploys from "
                 "`deploy-stagezz.repl`, a separate chain that runs last.\n")
        L.append("So read this heading as **\"not in the FROM-SCRATCH chain\"**, not as \"not "
                 "deployed\". This tool globs the `deploy-stage0*.repl` loaders, which build a "
                 "virgin chain; the hand-deploy rounds (`Deploy/PureV2`, `PureV3`, `PureV4`) are a "
                 "different mechanism it cannot see, and `AppReads` modules load from "
                 "`modules/APPREADS-OuronetUI.repl` rather than any stage loader. A warning that "
                 "cannot distinguish \"absent\" from \"shipped by another route\" will cry wolf "
                 "every round, and this one did for three.\n")
    L.append("## What was verified, and what was not\n")
    L.append("- **A generated batch loads.** `Deploy/06_deploy.pact` (13 utility modules) was "
             "loaded in the REPL on top of Stage 00 and succeeded, costing **183,034 gas** against "
             "the **183,286** predicted by summing the modules individually -- 0.14% apart. The "
             "concatenation is sound and the gas model is predictive.")
    L.append("- **The init barriers are real.** Loading batch 09 (DALOS) straight after batch 06 "
             "fails with `Cannot find keyset in database: 'ouronet-ns.dh_sc_dalos-keyset'` -- "
             "because step 7 defines it. That failure is the evidence that the numbered order "
             "must be followed and that init steps cannot be skipped or deferred.")
    L.append("- **Content is verbatim.** All 78 modules appear byte-for-byte in their batches; "
             "nothing was rewritten, reflowed or glued to a neighbour.")
    L.append("- **NOT verified: the full sequence end to end on a chain.** Only a testnet run "
             "can do that, because the init steps are not generated here.\n")
    L.append("## Modules in the tree that this plan does NOT deploy\n")
    L.append("Checked deliberately, because a deploy plan that silently omits a module is the "
             "worst possible kind:\n")
    L.append("| module | why |")
    L.append("|---|---|")
    L.append("| `STAGE_01/0_Interfaces/{01_Utilities,02_Core,03_Talos}.pact`, "
             "`STAGE_02/0_Interfaces/{02_Core,03_Talos}.pact` | **empty** -- 0 code lines. "
             "Interfaces are now embedded in the module files that implement them. Nothing to "
             "deploy. |")
    L.append("| `2_CITIZEN/Stage_Z/01_DPL-UR.pact`, `02_EXPLORER.pact` | deployed by "
             "`deploy-stagezz.repl`, a separate chain, deliberately last. Not in this plan. |")
    L.append("| `2_CITIZEN/2_BloodshedMinter/*` (5), `3_NosferatuMinter/01_NOSFERATU.pact` | "
             "citizen minters, loaded only by the `[5.x]_Populate*` fixture suites. Deploy when "
             "minting, not as part of the core chain. |")
    L.append("| `2_CITIZEN/6_OuronetBridge/03_CADUCEUS.pact` | bridge scaffold; loaded only by its "
             "own module test. Not ready. |")
    L.append("| `STAGE_02/2_Core/03_AQP/09_AQP-INFO.pact` | **DECIDED 2026-10-07: live, and "
             "deployed by hand.** This row read *\"NEEDS A DECISION ... Either the deploy chain "
             "is missing it, or it is intentionally test-only\"* -- it is neither. It is 1,405 "
             "lines of `INFO_` cost-preview code, referenced by 18 `.repl` files, **on mainnet "
             "since `Deploy/PureV3/08`**, and in `Deploy/PureV4/06` for the EquityV3 round. It is "
             "absent from `deploy-stage02.repl` and that is a gap in the FROM-SCRATCH chain, which "
             "matters only for a virgin deploy (a devnet bring-up would miss it). Add it there "
             "before the next from-scratch run; nothing is pending for mainnet. |\n")
    L.append("## Tables: already in the batches\n")
    L.append("Every `.pact` file in this tree is laid out `interface(s)` -> `module` -> its own "
             "`create-table` calls, which is the same shape you would paste by hand. A batch "
             "therefore emits **A-complete, then B-complete** -- "
             "`[ifaceA][moduleA][tablesA][ifaceB][moduleB][tablesB]` -- and never "
             "\"module A, module B, then the tables of both\". Nothing needs separating out. "
             "Verified by loading `Deploy/01_deploy.pact` (13 modules, 4+ tables) in one "
             "transaction.\n")
    L.append("## The AQP asset tree is NOT in this plan\n")
    L.append("`AQP-BOOT` exists to build the acquisition-pool asset tree, and it defines "
             "**thirteen** steps, `C_Step0` through `C_Step12`. **The deploy chain runs only "
             "`Step0`** (sequence step 92, wiring IMC policies and rotating the vault governor). "
             "Steps 1-12 -- the bunny set, the anchor classes, the core and subsidiary scores, the "
             "OURO LP triplet, the pools, the FVT entities, the multiplet family, the farm triplet "
             "and the reward links -- are **not deployed by anything here**.\n")
    L.append("Two things make those twelve steps a separate piece of work rather than more "
             "batches:\n")
    L.append("1. **Their arguments are threaded from earlier results.** `Step6` takes "
             "`boost-class-ids` produced by `Step3`; `Step11` takes a `farm-id` and three score "
             "ids produced by `Step7` and `Step4`. They cannot be pasted as literals until the "
             "preceding step has run and its ids are known, so this is an interactive sequence, "
             "not a file.")
    L.append("2. **No single file runs the whole sequence.** The fullest is "
             "`Stage_02/[6.2.9]_AQP-BOOT-FULL.repl` with nine of them (1,2,3,6,8,9,10,11,12). "
             "Steps 4 and 5 run in `triplet-collect-golden.repl` and `[6.2.2]_AQP-SCORE.repl`. "
             "There is no golden end-to-end ordering to copy.\n")
    L.append("### `C_Step7_CreatePoolsAndScores` has never been run successfully\n")
    L.append("Counted across the whole suite, per step, separating calls inside an "
             "`expect-failure` from real ones:\n")
    L.append("| step | successful runs | negative-only | |")
    L.append("|---|---:|---:|---|")
    L.append("| Step0-6, 8-12 | at least 1 each | — | fine |")
    L.append("| **Step7** | **0** | **6** | **never executed on its happy path** |\n")
    L.append("All six `Step7` sites are in `modules/DPDC.repl` and all six are `expect-failure`, "
             "exercising its four list-length guards with deliberately wrong-length arguments. "
             "The step that creates the six DH pools, the nine DH scores and the three OURO "
             "triplet scores has been proven only to **reject bad input**. Its success path is "
             "unexecuted anywhere in 25,035 assertions.\n")
    L.append("### Investigated 2026-09-18: the hand-rolled test DIVERGES from Step7\n")
    L.append("`TX-BOOT-07` and `07b` in `[6.2.9]_AQP-BOOT-FULL.repl` do not call `C_Step7`. They "
             "reproduce it by calling `AQP-POOL\\|C_Issue` and `AQP-POOL\\|C_AddScore` directly. So "
             "the **operations** are covered while the **deployment function that sequences them** "
             "is not -- and comparing the two line by line found them disagreeing:\n")
    L.append("| | DHBloodshed scores attached |")
    L.append("|---|---|")
    L.append("| `C_Step7` (and its own POOL MAP doc) | `Bloodshed` **and** `SubsidiaryBloodshed` |")
    L.append("| `TX-BOOT-07b` (the fixture) | `SubsidiaryBloodshed` only |\n")
    L.append("`Bloodshed` is one of the four CORE scores `C_Step4` creates. So the fixture every "
             "downstream assertion runs against differs from what a real deployment would produce, "
             "and nothing can see it because `C_Step7` is never executed.\n")
    L.append("**But the fix is not mechanical, and this needs an owner decision.** Attaching "
             "`Bloodshed` to its pool breaks `TX-BOOT-G1`, a P3.3 guard probe that uses the "
             "`Bloodshed` score **precisely because it is pool-less** in the fixture: with the link "
             "added it stops aborting in a table read and hits a different guard. Both cannot be "
             "right:\n")
    L.append("- **If `C_Step7` is correct**, the probe must pick a genuinely pool-less score, and "
             "the fixture has been wrong.")
    L.append("- **If the probe is correct**, `C_Step7` over-attaches and would wire mainnet "
             "differently from every test.\n")
    L.append("*An attempt to add a positive `C_Step7` execution as a rolled-back block got as far "
             "as satisfying `GOV\\|AQP_BOOT_ADMIN`, then needed the `coin.TRANSFER` managed caps "
             "the pool issues charge -- which is why `TX-BOOT-07` carries that elaborate `env-sigs` "
             "block. It was reverted rather than left half-finished; the suite is green.*\n")
    L.append("**Do not deploy the asset tree until that is resolved.** The cheapest resolution is "
             "to extend `[6.2.9]_AQP-BOOT-FULL.repl` to run 4, 5 and 7 in place, which would also "
             "give the end-to-end ordering this plan cannot currently provide.\n")
    L.append("## The sequence\n")
    L.append("Read top to bottom. **`step`** is the position in the full sequence; "
             "**`file`** is the deploy file to paste, numbered `01`..`%d` in the order you use "
             "them. Init steps have no file -- their source is given instead.\n" % ndep)
    L.append("| step | file | what | gas | source |")
    L.append("|---:|:---:|---|---:|---|")
    for seq, dep, kind, what, gas, pacts, fn, line in manifest:
        if kind == "DEPLOY":
            L.append(f"| {seq} | **{dep:02d}** | DEPLOY {len(pacts)} modules: {what} | {gas:,} | "
                     f"`Deploy/1_Pure/{fn}` |")
        else:
            L.append(f"| {seq} | — | *init* — {what} | — | `Deploy/2_Init/` · `{fn}:{line}` |")
    emit(os.path.join(OUT, "MANIFEST.md"), "\n".join(L) + "\n")


if __name__ == "__main__":
    sys.exit(main())
