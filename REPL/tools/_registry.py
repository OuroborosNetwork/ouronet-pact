#!/usr/bin/env python3
"""Build the Ouronet consumer registry: every callable function, its shape, and how to call it.

WHAT THIS IS.  A machine-readable description of the protocol's callable surface, so that a
consumer supplies VALUES and never types a function name.  Three consumers -- OuronetUI, the
Codex package, Pythia -- each hardcoded names and argument orders as strings, each drifted
independently, and every drift was found by a user rather than a test: 30 cost previews left on
the wrong side of an `INFO_` rename, five builders one argument short after the patron/executor
sweep, a nonce reader that made Awake and Slumber report "no nonces" against three live ones.
A missing member is a RESOLUTION error, so `try` cannot catch it and consumers render it as a
default -- which is exactly why these read as missing DATA rather than as broken calls.

It is not an ABI in the Ethereum sense.  There is no binary: Pact returns its own source, so the
deployed code IS the interface and can be read directly.

DEPLOYED CODE WINS.  `describe-module` returns the live source; the repo is consulted only for
modules not yet on chain, and those entries are marked `repo-only` and flagged NOT CALLABLE.
Generating from the repo alone would advertise functions that exist in files nobody has deployed
-- the same `no such member` failure, arriving from the other direction.

THE AUTHORED LAYER IS NEVER OVERWRITTEN.  Ghost values are example data; they cannot be derived
from a contract and must be written by a human.  They live in a separate file that is merged in,
so regenerating can never destroy them.

HOW A CALL EXECUTES is the fourth axis, alongside shape, ownership and price.  Knowing the
argument list is not enough to make a call, because some arguments cannot be typed by a user --
they are the output of a scan the client must run first.  Four modes:

  direct               the provided inputs suffice.  406 of 423.
  indirect-single      ONE transaction, but a preflight read supplies some argument.  The two
                       SmartSwap entrypoints (the route bundle is assembled client-side) and the
                       three `C_WipePure`s (the object comes from `URHC_WipePure`).
  indirect-parallel    a preflight is cut into slices, one per transaction, ORDER-INDEPENDENT --
                       so the slices may be submitted at once.
  indirect-sequential  a preflight reports progress; each call takes a SIZE and advances a stored
                       cursor, so the calls are STRICTLY ORDERED.

The last two both wear the `p` suffix and the distinction is NOT cosmetic: firing a cursor
pager's pages in parallel races its own progress counter.  CLAUDE.md states the rule (fed slice
vs cursor pager); this encodes it per entrypoint so a consumer does not have to know it.

The fed set is DERIVED, not listed -- a parameter is preflight-fed when its type is the return
type of a heavy read (`URH_`/`URHC_`/`URD_`), which by definition no caller can construct.  The
first cut used a hand-picked tuple and missed all three `C_WipePure`s; that error is invisible,
because the arity and the type are both right and the call merely wipes the wrong nonces.  Types
are matched WITH their interface qualifier: `DpofUdcV2.RemovableNonces` and
`DpdcManagementV2.RemovableNonces` are different schemas returned by two different readers that
share the name `URHC_WipePure`, and the unqualified match cited both for every wipe entrypoint.

  python3 REPL/tools/_registry.py --probe   read the chain, rebuild (slow, needs network)
  python3 REPL/tools/_registry.py --check   offline; fatal inside _gate.py
"""
import base64
import hashlib
import io
import json
import os
import re
import sys
import time
import http.client
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _authsurface import strip_code  # noqa: E402  (shared parser, never re-implemented)
from _authsurface import (collect as auth_collect, surface_structured,  # noqa: E402
                          ENTRY as AUTH_ENTRY)

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.json")
AUTHORED = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.authored.json")
GHOSTS   = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.ghosts.json")
AUTH_SURFACE = os.path.join(ROOT, "OuronetInformational", "ARCHITECTURE", "AUTH-SURFACE.md")
NODE = ("https://node2.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local"
        "?signatureVerification=false&preflight=false")

ENTRYPOINT = re.compile(r'^[A-Za-z0-9|_-]*\|C{1,2}p?_[A-Za-z0-9]+$')
PREVIEW = re.compile(r'^INFO_[A-Za-z0-9|_-]+$')
# A read that RETURNS the external capabilities a call needs, rather than a value. All five
# launchpads share the shape: `:[string]` of `(coin.TRANSFER from to amount)` forms, padded by
# slippage. The contract owns the formula; the registry only has to point at it, which is why
# no formula is encoded here.
CAPS_READ = re.compile(r'\(defun\s+(URC[a-z]?_[A-Za-z]+):\[string\]')

# HOW A CALL IS EXECUTED -- direct, or fed by an off-chain read first.
#
# A parameter is NOT user input when its type is the RETURN TYPE OF A HEAVY READ. That set is
# DERIVED from the tree (scan_heavy_returns below), not hand-listed -- the first cut of this was a
# hand-picked tuple and it missed the three `C_WipePure` entrypoints, which take the object
# `URHC_WipePure` returns. A consumer told "direct" there would try to build a heavy scan's output
# out of user input, which cannot be done. The signature of the mistake is that it is INVISIBLE:
# the arity is right, the type is right, and the call simply wipes the wrong set of nonces.
HEAVY_RETURN = re.compile(
    r'\(defun\s+(URH[C]?_|URD_)([A-Za-z0-9|_-]+):\[?object\{([A-Za-z0-9._|-]+)\}')

# The one set that CANNOT be derived that way, because no on-chain read returns it: the SmartSwap
# bundle is assembled client-side from several cached-path reads. The evidence is the schema's own
# @doc -- "Assembled entirely client-side per P3.7's orchestration sequence" (19_SWPU.pact:96) --
# so the list is checked against that doc rather than trusted; see check_client_assembled().
CLIENT_ASSEMBLED = {
    "SmartSwapPathBundle": "HANDOFFS/HANDOFF-swp-smartswap-bundle-architecture.md",
    "SwapRoute":           "HANDOFFS/HANDOFF-swp-smartswap-bundle-architecture.md",
    "CachedPathOrMiss":    "HANDOFFS/HANDOFF-swp-smartswap-bundle-architecture.md",
}

# The `p` suffix marks a multi-transaction recipe (StoicSyntax-Prefixes.md, "Recipe axes"), and
# TWO shapes wear it -- only one is parallel. A FED-SLICE takes an explicit slice and is
# order-independent, so its legs can be fired at once. A CURSOR PAGER takes a size, computes its
# own window from stored progress, and is strictly SEQUENTIAL. Getting this backwards would have
# a consumer fire a pager's pages in parallel, which races its own progress counter.
# A `defpact` is the FOURTH shape, and the one a taxonomy about dirty reads does not naturally
# reach -- it is orthogonal. Its inputs are ordinary literals, so on the input axis it looks
# `direct`; but the owner's definition of direct is "nothing else is needed", and a defpact needs
# a CONTINUATION. Step 0 runs on submit and the rest advance with `continue-pact`, which is a
# `cont` payload, not a new `exec`. A consumer told "direct" submits once, sees success, and
# leaves the operation half-finished -- liquidity committed with no LP minted, for instance.
# Found by restoring docs/CHAPTER-INTEGRATION/01-client-orchestration.md, which names this as
# shape IV; all 14 starters were classified `direct` until then.
DEFPACT_DECL = re.compile(r'\(defpact\s+([A-Za-z0-9|_-]+)')

# Every defpact has a SINGLE-TRANSACTION twin with a byte-identical parameter list (verified, all
# ten). Owner ruling 2026-09-15 (memories/2026-09-15-gas-station-cannot-whitelist-continuations):
# multi-step only ever existed because the block gas limit was 150k; at 2,000,000 the whole worst
# case fits in one transaction (measured 415,419 gas, 21% of budget), and the defpact paths are
# kept for historical/learning purposes only. So the registry names the twin rather than leaving a
# consumer to discover the continuation machinery it does not need.
# PREVIEW PAIRING EXCEPTIONS. The automatic rule matches CATEGORY + ACTION out of
# `CATEGORY|C_Action` against `INFO_CATEGORY|Action`. Ten user-facing entrypoints have a preview
# that EXISTS but does not fit that shape, so they silently shipped with no cost preview at all --
# every launchpad purchase and both wrap/unwrap pairs. A UI cannot show a price before signing for
# any of them, which is precisely the drift this registry was built to surface.
#
# These are listed rather than matched by a looser rule ON PURPOSE. Loosening the matcher to catch
# them would risk pairing an entrypoint with the WRONG preview, and a wrong price shown to a user
# before they sign is worse than no price. Every pairing below was checked parameter by parameter.
#
# Three distinct causes, all real:
#   1. CITIZEN SALES put the preview on the sale module and drop the `CATEGORY|` segment --
#      `DEMIPAD-SPARK.INFO_BuySparks`, not `INFO_SPARK|BuySparks`. The module name IS the category.
#   2. CATEGORY ALIAS -- Talos says `LQD|`, the preview says `LIQUID|`.
#   3. SPELLING -- `C_Redem…` against `INFO_Redeem…`, and All/Few share one preview.
# A PRICED client entrypoint with no cost preview is a defect, and one that nothing caught until
# 2026-09-26. `DPTF|C_ClearDispoForeign` was created on 2026-09-21 by the patron/executor sweep
# SPLITTING `DPTF|C_ClearDispo (patron account)` into a self variant and a foreign one. The sweep
# added the new entrypoint AND its 51.0 price in the same commit -- but the `INFO_` readers live
# in a different file (`Z_Reads/02_INFO-ONE+.pact`) which that commit never touched, and nothing
# compared the two. It shipped to mainnet priced and unpreviewable.
#
# Everything about that is repeatable: splitting an entrypoint is routine, the price table and the
# INFO readers are always in different files, and the symptom (a UI that cannot quote a price) only
# appears when someone finally wires the new variant. So the check is mechanical from here.
#
# An entry below is a KNOWN, REASONED exemption. EMPTY IS THE GOAL, and it is currently empty:
# the one entry this table ever held (`DPTF|C_ClearDispoForeign`, awaiting PureV2/20) was removed
# on 2026-09-26 when the deploy landed and the check itself reported the exemption stale. That is
# the design -- an exemption that outlives its cause fails the gate rather than lingering.
# TWO ENTRIES, AND THEY STAY UNTIL V32 IS SENT -- not until V32 is WRITTEN.
#
# `LQD|C_WrapUnity` / `LQD|C_UnwrapUnity` shipped priced-but-unquotable in PureV31. V32 now
# carries the fix in the REPO: `LIQUID::URCi_WrapUnity` / `URCi_UnwrapUnity`, the interface bump
# that declares them, and `INFO-ONE::INFO_LIQUID|WrapUnity` / `INFO_LIQUID|UnwrapUnity`, with
# `modules/UNITY-WRAP.repl` <<UW-4b/4c/14b/14c>> asserting each preview quotes exactly what its
# op charges.
#
# REMOVING THE ENTRIES NOW WAS TRIED AND IS WRONG. This registry is generated from the CHAIN --
# `generatedFrom: "chain+repo"`, deployed code wins -- so until V32 is deployed the chain still
# has no `INFO_LIQUID|WrapUnity` to pair with, and the check correctly reports both entrypoints
# as unpreviewable. An exemption here tracks WHAT IS LIVE, never what is merged. Delete them in
# the post-V32 sweep, alongside emptying `NEW_MODULES` and sealing the interfaces; `stale_ex`
# fails the gate the moment they pair, so the deletion cannot be forgotten.
PREVIEW_EXEMPT = {
    # ─── TS02-C4, THE ELITE-AURYN ORCHESTRATOR (PureV80) ──────────────────────────────────
    # PREVIEWED BY TWIN, NOT UNPRICED -- and that is a DECISION, unlike the debt recorded
    # below it. Each door here is the exact counterpart of a generic op that already exists
    # and is already previewed. The two are partitioned by an id guard (the generic refuses an
    # Elite-Auryn id; the orchestrated one requires at least one) and they call the SAME
    # unmodified core function, so there is one money path with two doors onto it.
    #
    # THE PRICE IS IDENTICAL, MEASURED RATHER THAN ASSUMED. The resettle leg TS02-C4 adds
    # collects NO IGNIS, and on the common path it does no work either: the stored Elite-DEB
    # is read before the move and compared after, and a movement that does not cross a tier
    # writes nothing. Driven both ways by `<<SCR-19b>>`.
    #
    # OWNER RULING 2026-12-24: *"The info previews are the same for the elite-auryn functions,
    # so they dont need to be built."* Writing sixteen `INFO_` readers that each duplicate an
    # existing one would be sixteen more things to keep in agreement with a figure that is the
    # same by construction -- and each would be a place for the two to drift apart.
    #
    # A CONSUMER MUST READ THE TWIN'S PREVIEW. `.preview` is absent on these, so a client that
    # does not check first gets nothing rather than a wrong number.
    "TS02-C4.ELITE|C_BulkTransfer":
        "Previewed by its generic twin `DPTF|C_BulkTransfer` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Burn":
        "Previewed by its generic twin `DPTF|C_Burn` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_ClearDispo":
        "Previewed by its generic twin `DPTF|C_ClearDispo` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Coil":
        "Previewed by its generic twin `ATS|C_Coil` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_ColdRecovery":
        "Previewed by its generic twin `ATS|C_ColdRecovery` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Curl":
        "Previewed by its generic twin `ATS|C_Curl` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_DirectRecovery":
        "Previewed by its generic twin `ATS|C_DirectRecovery` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_HotRecovery":
        "Previewed by its generic twin `ATS|C_HotRecovery` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Mint":
        "Previewed by its generic twin `DPTF|C_Mint` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_MultiBulkTransfer":
        "Previewed by its generic twin `DPTF|C_MultiBulkTransfer` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_MultiTransfer":
        "Previewed by its generic twin `DPTF|C_MultiTransfer` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Transfer":
        "Previewed by its generic twin `DPTF|C_Transfer` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Transmute":
        "Previewed by its generic twin `DPTF|C_Transmute` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_UpdateEliteAccount":
        "Previewed by its generic twin `DALOS|C_UpdateEliteAccount` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_Wipe":
        "Previewed by its generic twin `DPTF|C_Wipe` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_WipeSlim":
        "Previewed by its generic twin `DPTF|C_WipeSlim` -- same core call, same price; "
        "the resettle leg TS02-C4 adds collects no IGNIS. Owner ruling 2026-12-24.",
    "TS02-C4.ELITE|C_ResettleScores":
        "NO TWIN, AND NOTHING TO QUOTE. This is the bare resettle -- the leg every other door "
        "above performs as part of its own operation, exposed on its own so a holder can "
        "re-settle their allocated scores without moving anything. It collects no IGNIS at "
        "all, so a preview would read 0 for every caller, which a UI can state without a "
        "chain round trip.",
    "TS02-C3.AQP-FVT|C_IssueScoreFromLatchedTemplate":
        "PREVIEW OWED, NOT WAIVED -- and this entry is a debt with the work written down, not a "
        "decision that the op does not need a figure. It DOES: the UI's `Register LP to the "
        "Farm` button is step 1 of a four-transaction chain, and a user who cannot see the price "
        "before signing hits exactly the symptom CHAPTER-INTEGRATION/03-cost-preview.md "
        "describes -- a button that will not engage because the client cannot quote a cost "
        "against the IGNIS they hold. That chapter's `NONE ARE UNPAIRED` claim went stale on "
        "this very entrypoint; it now reads as a measurement rather than a property. "
        "\n"
        "IT IS PRICED. The op collects ONCE over the concatenated cumulators of legs that each "
        "already carry an op-key (`AQP-SCR|C_IssueLiquidityScore`, "
        "`AQP-SCR|C_CreateScoreBoostClassLink`, the boost-link, the deb-boost enable, "
        "`AQP-SCR|C_IssueTriplet`). Nothing is unbilled; what is missing is the FIGURE. "
        "\n"
        "WHY IT COULD NOT BE WRITTEN IN THE SAME BREATH, which is the part worth knowing. The "
        "obvious implementation -- concatenate the five `URCi_` readers the execution path uses "
        "-- DOES NOT WORK at preview time. Each of them ends on "
        "`(UR_SCR|ScoreOwnerKonto score-id)` to set the billed konto, and at preview the scores "
        "DO NOT EXIST YET: the whole point of the op is that it creates them. So the reader has "
        "to rebuild the cumulator with `UDC_ConstructOutputCumulator` against the EXECUTOR's "
        "konto and re-state each op-key by hand, with the leg COUNTS derived from "
        "`AQP-FVT.URC_FarmTemplateBoostShape` (slots, how many rungs carry a boost class, how "
        "many carry deb-boost, whether a triplet bundle is charged). "
        "\n"
        "Re-stating five op-keys by hand is precisely how a price goes wrong, and a WRONG figure "
        "shown before signing is worse than no figure -- it is the one failure a user cannot "
        "detect. Written carefully, with a `[6.5.1]_AQP-INFO-GROUNDTRUTH` assertion pinning the "
        "preview against what execution actually charges, it is a small job. Written in a hurry "
        "beside a solvency fix, it is a liability. "
        "\n"
        "THE FOLLOW-UP: `INFO_AQP-FVT|IssueScoreFromLatchedTemplate` in `09_AQP-INFO.pact` -- a "
        "leaf module in no deploy chain, so a one-transaction round. Drop this entry when it "
        "lands.",
    # THE UNITY PAIR IS GONE FROM HERE, 2026-11-24, and it did NOT leave by itself. Both entries
    # read "remove this entry once V32 is SENT"; V32 is sent, their `INFO_` readers are live on
    # chain, and they still were not pairing — because the LQD -> LIQUID rename needs a
    # PREVIEW_ALIAS and theirs was never written. See the two new entries at the end of
    # PREVIEW_ALIAS above.
    #
    # WORTH KEEPING AS A RECORD, because this is the failure mode an exemption table is most
    # prone to: the waiver and the real gap covered for each other. The tool reported both
    # entrypoints as unpreviewable FOR A STATED REASON, so nobody looked again after the round
    # that was supposed to end it — and `stale_ex` could not fire, because they genuinely still
    # had no preview. Only comparing the previews the CHAIN now carries against the ones the
    # entrypoints resolve surfaced it.
    # ─── CLOSED 2026-12-01 by PureV52, and it took the OWNER noticing rather than the tool.
    # The three PureV38 entries that lived here -- CC_IssueAgency, C_CloseAgency,
    # CC_ReopenAgency -- are gone because their previews now exist:
    # AQP-DSA::URCi_IssueAgency (module-only; a CONCATENATION of all five billed legs, not a
    # re-derived total) plus INFO_AQP-DSA|IssueAgency / |CloseAgency / |ReopenAgency.
    #
    # WHAT THE OLD ENTRY GOT RIGHT, AND WHAT IT GOT WRONG. It said the fix "has to be written
    # in AQP-DSA and that is an interface bump and a cascade, i.e. its own round." The bump was
    # never needed: AQP-INFO reaches AQP-DSA by DOT call, already registered in _dotpin.py, so
    # the new URCi_ is MODULE-ONLY and DsaV8 is untouched. An exemption that overstates its own
    # cost is an exemption nobody reaches for, and this one sat for four rounds.
    #
    # AND THE REAL-WORLD SYMPTOM IS WORTH KEEPING. A client with 200 IGNIS tried to open an
    # agency; the UI showed no cost and would not engage. Measured: the flow costs ~3,240 IGNIS
    # (500 + 3x243 + 2,011). So the entry's own claim -- "all three are BILLED normally, what a
    # client cannot do is show the figure BEFORE the user signs" -- was exactly right, and the
    # consequence was worse than it reads: the user was ~3,040 short AND had nothing on screen
    # to say so. The preview makes the refusal legible; it never made it passable.
}

PREVIEW_ALIAS = {
    # 1. citizen sales
    "TS02-CPAD.SPARK|C_BuySparks":       "DEMIPAD-SPARK.INFO_BuySparks",
    "TS02-CPAD.SNAKES|C_Acquire":        "DEMIPAD-SNAKES.INFO_Acquire",
    "TS02-CPAD.CUSTODIANS|C_Acquire":    "DEMIPAD-CUSTODIANS.INFO_Acquire",
    "TS02-CPAD.STOAICO|C_Collect":       "STOAICO.INFO_Collect",
    # 3. spelling; both share one preview, which takes the quantity explicitly -- so for the
    #    "All" variant the client must first read the holding to price it.
    "TS02-CPAD.SPARK|C_RedemAllSparks":  "DEMIPAD-SPARK.INFO_RedeemSparks",
    "TS02-CPAD.SPARK|C_RedemFewSparks":  "DEMIPAD-SPARK.INFO_RedeemSparks",
    # category alias KPAY -> STOICPAY
    "TS02-CPAD.KPAY|C_BuyStoicPay":      "DEMIPAD-STOICPAY.INFO_BuyStoicPay",
    # the MTX previews drop the pipe before the action: `INFO_AQP-MTX|2Inject`, not
    # `INFO_AQP-MTX|2|Inject`. Module segment is reversed too (MTX-AQP vs AQP-MTX).
    "TS02-C3.MTX-AQP|2|CC_Inject":            "AQP-INFO.INFO_AQP-MTX|2Inject",
    "TS02-C3.MTX-AQP|2|CC_SweepRevokeAnchor": "AQP-INFO.INFO_AQP-MTX|2SweepRevokeAnchor",
    # CORE twins. Not client-callable (behind P|UEV_IMC, and the gas station only funds
    # `ouronet-ns.TS…` code) but they share the Talos entrypoint's preview, and leaving them
    # blank with no reason is the same silent gap this table exists to close.
    "ATS.HOT-RBT|C_Repurpose":             "INFO-ONE.INFO_ATS|HOT-RBT|Repurpose",
    "ATS.HOT-RBT|C_UpdatePendingBranding": "INFO-ONE.INFO_ATS|HOT-RBT|UpdatePendingBranding",
    "ATS.HOT-RBT|C_UpgradeBranding":       "INFO-ONE.INFO_ATS|HOT-RBT|UpgradeBranding",
    "SWPLC.STOA-PID|C_AddFrozenLiquidity":   "INFO-ONE.INFO_SWP|AddFrozenLiquidity",
    "SWPLC.STOA-PID|C_AddGlacialLiquidity":  "INFO-ONE.INFO_SWP|AddGlacialLiquidity",
    "SWPLC.STOA-PID|C_AddIcedLiquidity":     "INFO-ONE.INFO_SWP|AddIcedLiquidity",
    "SWPLC.STOA-PID|C_AddSleepingLiquidity": "INFO-ONE.INFO_SWP|AddSleepingLiquidity",
    "SWPLC.STOA-PID|C_AddStandardLiquidity": "INFO-ONE.INFO_SWP|AddStandardLiquidity",
    # 2. category alias LQD -> LIQUID. `executor` is named `wrapper`/`unwrapper` in the preview:
    #    same slot, same type, positional rename only.
    "TS01-C2.LQD|C_WrapStoa":            "INFO-ONE.INFO_LIQUID|WrapStoa",
    "TS01-C2.LQD|C_WrapUrStoa":          "INFO-ONE.INFO_LIQUID|WrapUrStoa",
    "TS01-C2.LQD|C_UnwrapStoa":          "INFO-ONE.INFO_LIQUID|UnwrapStoa",
    "TS01-C2.LQD|C_UnwrapUrStoa":        "INFO-ONE.INFO_LIQUID|UnwrapUrStoa",
    # THE UNITY PAIR, ADDED 2026-11-24 — and their absence is why the 2.15.0 CHANGELOG's promise
    # did not come true on its own. It said of the V32 previews: *"When it lands, this package
    # publishes again with both previews and the entrypoints pair like the rest."* V32 landed,
    # `INFO_LIQUID|WrapUnity` / `UnwrapUnity` are ON CHAIN — and both entrypoints still read
    # `preview: null`, because the LQD -> LIQUID category rename needs an ALIAS and the four Stoa
    # wraps above have one while these two never got theirs.
    #
    # NOTHING FAILED, WHICH IS THE PROBLEM. The exemption below said "remove once V32 is SENT",
    # so the obsolete waiver and the missing alias covered for each other exactly: the entrypoints
    # were unpaired for a declared reason that had stopped being true, and OuronetUI went on
    # SKIPPING both when generating execution specs. A gap with a written excuse is harder to see
    # than one without.
    "TS01-C2.LQD|C_WrapUnity":           "INFO-ONE.INFO_LIQUID|WrapUnity",
    "TS01-C2.LQD|C_UnwrapUnity":         "INFO-ONE.INFO_LIQUID|UnwrapUnity",
}

DEFPACT_ALTERNATIVE = {
    "TS01-CP.SWP|C_AddFrozenLiquidity":        "TS01-C3.SWP|C_AddFrozenLiquidity",
    "TS01-CP.SWP|C_AddGlacialLiquidity":       "TS01-C3.SWP|C_AddGlacialLiquidity",
    "TS01-CP.SWP|C_AddIcedLiquidity":          "TS01-C3.SWP|C_AddIcedLiquidity",
    "TS01-CP.SWP|C_AddSleepingLiquidity":      "TS01-C3.SWP|C_AddSleepingLiquidity",
    "TS01-CP.SWP|C_AddStandardLiquidity":      "TS01-C3.SWP|C_AddLiquidity",
    "TS01-CP.SWP|C_IssueStablePool":           "TS01-C3.SWP|C_IssueStable",
    "TS01-CP.SWP|C_IssueStandardPool":         "TS01-C3.SWP|C_IssueStandard",
    "TS01-CP.SWP|C_IssueWeightedPool":         "TS01-C3.SWP|C_IssueWeighted",
    "TS02-C3.MTX-AQP|2|CC_Inject":             "TS02-C3.AQP-FVT|CC_Inject",
    "TS02-C3.MTX-AQP|2|CC_SweepRevokeAnchor":  "TS02-C3.AQP-FVT|CC_SweepRevokeAnchor",
}
STEP = re.compile(r'\(step(?:-with-rollback)?[\s(]')

RECIPE = re.compile(r'\|C{1,2}p_')
PAGER_PARAM = re.compile(r'^(chunk|page|size|limit|batch)(-size)?$')
HEAVY_RETURNS = {}
SCHEMAS = {}

# Named preflight per recipe. The typed ones are resolved by type (a param's type IS the read's
# return type); the pagers take a bare `chunk:integer`, which names nothing, so those three are
# listed. Anything not covered is emitted with preflightUnresolved rather than guessed.
PAGER_PREFLIGHT = {
    "AQP-FVT|CCp_SweepRecomputeChunk": ["AQP-FVT.UR_FVT|SweepProgress", "AQP-FVT.UR_FVT|SweepActive"],
    # `CCp_InjectFixChunk` and `CCp_UnstaleAll` WERE HERE AND ARE GONE, 2026-12-24 (PureV80).
    # Both paged the staleness repair and both are deleted with it -- a score cannot go stale,
    # so there is no set for a pager to traverse. Removed rather than left: this tool now
    # reports an ORPHAN row (one naming a function no entrypoint carries), which is the
    # `_patronslots.py` lesson applied here -- a registry entry that outlives its site is a
    # waiver bound to a name, and the next function to take that name inherits it.
}
SLICE_PLANNER = {
    "RemovableNonces": ["URHC_BuildWipeSlicePlan", "UCv_TakePureWipe"],
}
LEG_PREFLIGHT = {
    "AQP-POOL|Cp_BatchVacateTrueFungible":  ["AQP-VCT.URH_VacateTrueFungiblePoolLegs", "AQP-VCT.URHC_BuildVacateSlicePlan"],
    "AQP-POOL|Cp_BatchVacateOrtoFungible":  ["AQP-VCT.URH_VacateOrtoFungiblePoolLegs", "AQP-VCT.URHC_BuildVacateSlicePlan"],
    "AQP-POOL|Cp_BatchVacateCollectables":  ["AQP-VCT.URH_VacateCollectablesPoolLegs", "AQP-VCT.URHC_BuildVacateSlicePlan"],
    # THE DRAIN TRIO IS GONE FROM THIS TABLE, and the three rows that named it were ORPHANS.
    # V18 moved them from `CCp_BatchDrain*` to `AQP-POOL|AAp_BatchDrain*` -- the admin band --
    # and this registry indexes the CLIENT bands only (measured: 387 `C_`, 39 `CC_`, 11 `CCp_`,
    # 4 `Cp_`, and not one `A`). So the rows stopped describing anything the moment the rename
    # landed. The matching authored-partition blocks are now under `partitionRetired`; nothing
    # checked rows in THIS table, which `--check` now does.
    #
    # WORTH RECORDING HOW LONG IT WAS INVISIBLE, because the honest answer is ONE DAY and the
    # first draft of this comment claimed otherwise. The authored blocks were already covered
    # by the ORPHAN branch at the top of the partition loop -- they only became orphans when the
    # artefact was regenerated on 2026-10-30, and on that same run an earlier check
    # (`Cp_EvictMultiRewards` shipping an unresolved preflight) returned first and masked them.
    # The check was right; the ordering hid it. Only this table had no check at all.
    #
    # ADDED 2026-10-31 for the three V18 reward-eviction recipes. `Cp_EvictMultiRewards` was
    # shipping `preflightUnresolved`, which --check refuses by design: a parallel recipe whose
    # slices a caller cannot build is an entrypoint nobody can act on.
    "AQP-EVCT|Cp_EvictMultiRewards":        ["AQP-EVCT.URHC_BuildEvictPlans", "AQP-EVCT.URHC_BuildEvictSlicePlan"],
    # ADDED 2026-10-10 for the six recipes PureV6 shipped. Without a row here each emitted
    # `preflightUnresolved`, which the gate refuses -- correctly: a parallel recipe a caller
    # cannot slice is an entrypoint nobody can act on, and "we forgot" looks identical to
    # "this one genuinely has no preflight" once it is in the artefact.
    # `Cp_FvtFixSlice` WAS HERE AND IS GONE, 2026-12-24 (PureV80) -- same reason as the two
    # pagers above: it sliced the stale-user list, and staleness is now structurally impossible.
    "AQP-POOL|CCp_BackfillScoreSlice":       ["AQP-POOL.URHC_AQP|ScoreBackfillOutstanding"],
    "AQP-POOL|Cp_DrainScoreSlice":           ["AQP-POOL.URHC_AQP|ScoreDrainOutstanding"],
    # THE THREE CUSTODIAL RECIPES TAKE A SCALAR NONCE, not a slice list, so their preflight is
    # the NONCE ENUMERATION rather than a slice planner -- one transaction per nonce, and the
    # nonces are order-independent, which is what makes them parallel in the same sense.
    "AQP-POOL|CCp_StakeSpecialCustodial":    ["DPOF.URH_AccountNonces"],
    "AQP-POOL|CCp_ReleaseSpecialCustodial":  ["AQP-POOL.URH_AQP|DpofStakesByBeneficiary"],
    # RENAMED/GENERALIZED 2026-10-11 (PureV8, custody retired for a maturity lock). Both take
    # a scalar nonce and migrate a position's earnings in place, so the preflight is the same
    # shape as the custodial trio above -- enumerate this owner's positions, one tx per nonce.
    "AQP-POOL|CC_ReassignOrtoStakeBeneficiary": ["AQP-POOL.URH_AQP|DpofStakesByOwner"],
    "AQP-POOL|CC_ReassignCollectableStakeBeneficiary":
        ["AQP-POOL.URH_AQP|DpsfStakesByOwner", "AQP-POOL.URH_AQP|DpnfStakesByOwner"],
}


def rpc(code, gas=10_000_000):
    cmd = json.dumps({
        "networkId": "stoa", "payload": {"exec": {"data": {}, "code": code}}, "signers": [],
        "meta": {"gasLimit": gas, "chainId": "0", "gasPrice": 1e-8, "sender": "",
                 "ttl": 600, "creationTime": int(time.time()) - 60},
        "nonce": str(time.time())}, separators=(",", ":"))
    digest = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    body = json.dumps({"cmd": cmd,
                       "hash": base64.urlsafe_b64encode(digest).decode().rstrip("="),
                       "sigs": []}).encode()
    req = urllib.request.Request(NODE, data=body, headers={"Content-Type": "application/json"})
    # RETRY transient transport failures. A probe walks every module over several minutes, and a
    # single DNS blip used to abort the whole run and leave the previous artefact in place -- the
    # worst outcome, because the run LOOKS like it failed loudly while the stale file stays
    # committed. Only transport errors are retried; a node that answers with a Pact failure is a
    # real answer and is returned as such.
    for attempt in range(4):
        try:
            # READ THE BODY WHOLE, THEN PARSE. `json.load(fileobj)` parses INCREMENTALLY off the
            # socket, and on a chunked response large enough to matter that reliably died with
            # `IncompleteRead` -- measured against `describe-module "ouronet-ns.TS02-C3"`, a
            # 119,034-byte answer, which failed every time through `json.load` and succeeded
            # every time through `.read()` in the same minute, across three header variants.
            # One `.read()` is also what the retry above can actually retry: a half-consumed
            # stream cannot be re-parsed, a failed read can simply be redone.
            raw = urllib.request.urlopen(req, timeout=120).read()
            result = json.loads(raw).get("result", {})
            break
        # `http.client.IncompleteRead` BELONGS HERE AND WAS MISSING (added 2026-10-04). It is an
        # `HTTPException`, not a `URLError`, so it escaped this handler entirely and aborted the
        # whole probe -- which is the exact outcome the comment above says this loop exists to
        # prevent. It surfaced the first time a module got big enough to be chunked: TS02-C3
        # after the V2 interface landed, truncating at 110,592 bytes on two consecutive runs.
        # A half-read body is a transport failure by any reading, and a deterministic-looking
        # one can still be the node, not the payload -- which is why it is retried rather than
        # special-cased.
        except (urllib.error.URLError, TimeoutError, ConnectionError,
                http.client.IncompleteRead, http.client.HTTPException) as e:
            if attempt == 3:
                raise
            print(f"    transport retry {attempt + 1}/3 ({e})")
            time.sleep(3 * (attempt + 1))
    return result.get("data") if result.get("status") == "success" else None


def describe_sliced(module):
    """`describe-module` for a module too big for the node to return in one response.

    THE NODE TRUNCATES. `describe-module "ouronet-ns.AQP-FVT"` returns a ~190,000-character
    `code` field and `node2.stoachain.com` consistently cuts the body at 106,000-110,600 bytes --
    measured six times across three gas limits and three header variants, always a half-read
    chunked body, never a Pact error. TS02-C3 at 119,034 bytes comes back whole every time, so
    the ceiling sits between them and it is the NODE's, not Pact's and not this tool's.

    It used to fit: every one of the 423 entrypoints in the committed artefact is
    `source: "deployed"`, AQP-FVT's 23 included. The module outgrew the ceiling, and because
    `IncompleteRead` is an `HTTPException` rather than a `URLError` it was not even caught by
    the retry above -- the whole probe aborted on it.

    SO FETCH THE CODE IN SLICES. `(take N (drop M (at "code" (describe-module ...))))` is
    evaluated on the node and returns only the window, so each response is small. The pieces are
    reassembled here and the LENGTH IS ASSERTED against the `length` the chain reported, because
    a silently short reassembly would produce a module source that parses into a smaller API --
    entrypoints would simply go missing from the registry, which is the failure this tool exists
    to prevent.
    """
    n = rpc(f'(length (at "code" (describe-module "ouronet-ns.{module}")))')
    # Pact integers come back as {"int": N} through /local.
    if isinstance(n, dict) and "int" in n:
        n = n["int"]
    if not isinstance(n, int):
        return None
    h = rpc(f'(at "hash" (describe-module "ouronet-ns.{module}"))')
    chunk, parts = 40_000, []
    for off in range(0, n, chunk):
        piece = rpc(f'(take {chunk} (drop {off} '
                    f'(at "code" (describe-module "ouronet-ns.{module}"))))')
        if not isinstance(piece, str):
            return None
        parts.append(piece)
    code = "".join(parts)
    if len(code) != n:
        raise RuntimeError(f"{module}: reassembled {len(code)} chars, chain says {n} -- "
                           f"a short read here would silently shrink the module's API")
    return {"code": code, "hash": h}


def params_at(text, idx):
    i = text.index("(", idx)
    depth, j = 0, i
    while j < len(text):
        if text[j] == "(":
            depth += 1
        elif text[j] == ")":
            depth -= 1
            if depth == 0:
                break
        j += 1
    return [{"name": m.group(1), "type": m.group(2)}
            for m in re.finditer(r'([a-z][A-Za-z0-9-]*)\s*:\s*([A-Za-z0-9\[\]{}.|_-]+)',
                                 text[i:j + 1])]


def functions_in(code):
    """{name: params} for every entrypoint and preview in one module's source."""
    out = {}
    for d in re.finditer(r'\n\s{1,8}\(defun\s+([^\s:(]+)', code):
        name = d.group(1)
        if ENTRYPOINT.match(name) or PREVIEW.match(name):
            out.setdefault(name, params_at(code, d.end()))
    return out


def returns_in(code):
    """{name: declared return type} -- absent when the defun declares none.

    Params alone do not tell a consumer what comes BACK. Talos clients mostly return a formatted
    `string` describing the branch taken (CLAUDE.md, "Talos client output"), some return an
    `OutputCumulator`, and a large number declare nothing at all -- which is itself the answer a
    consumer needs, since it means the shape is not pinned by the signature.
    """
    out = {}
    for d in re.finditer(r'\n\s{1,8}\(defun\s+([^\s:(]+):([A-Za-z0-9\[\]{}.|_-]+)', code):
        if ENTRYPOINT.match(d.group(1)) or PREVIEW.match(d.group(1)):
            out.setdefault(d.group(1), d.group(2))
    return out


def repo_modules():
    """{module: (source, relpath)} for every module in the tree."""
    out = {}
    for base, _d, files in os.walk(ROOT):
        if os.sep + "Deploy" in base or os.sep + "REPL" in base:
            continue
        for fn in files:
            if not fn.endswith(".pact"):
                continue
            path = os.path.join(base, fn)
            text = io.open(path, encoding="utf8", errors="replace").read()
            for m in re.finditer(r'^\(module\s+([A-Za-z0-9|_-]+)\s', text, re.M):
                out.setdefault(m.group(1), (text[m.start():], os.path.relpath(path, ROOT)))
    return out


def scan_schemas(repo):
    """{schema-name: [(field, type), ...]} for every defschema in the tree.

    Object parameters are 83 of the 2,182 slots and no name/type dictionary can cover them --
    an `object{DPDC|NonceData}` ghost has to have the right FIELDS or it teaches the wrong
    shape. The fields are already written down in the contract, so they are read rather than
    authored.
    """
    # WHOLE FILES, not repo_modules(). That helper slices from `(module `, and most schemas a
    # client actually passes are declared in the INTERFACE above it -- `SwapperV4.PoolTokens`,
    # `SwapperUsageV3.Slippage`, the whole `DpdcUdcV2` family. Scanning module-onward found 72
    # of 201 and silently produced no ghost for exactly the object parameters this exists for.
    out = {}
    for base, _d, files in os.walk(ROOT):
        if os.sep + "Deploy" in base or os.sep + "REPL" in base:
            continue
        for fn in files:
            if not fn.endswith(".pact"):
                continue
            src = strip_code(io.open(os.path.join(base, fn), encoding="utf8",
                                     errors="replace").read())
            for m in re.finditer(r'\(defschema\s+([A-Za-z0-9|_-]+)', src):
                body = src[m.start():balanced_at(src, m.start())]
                fields = re.findall(r'^\s+([a-z][A-Za-z0-9|_-]*):(\[?[A-Za-z0-9{}.|_-]+\]?)',
                                    body, re.M)
                if fields:
                    out.setdefault(m.group(1), fields)
    return out


def ghost_fits(v, t):
    """Does this ghost value match the DECLARED type?

    The dictionary is keyed by parameter NAME, which is what makes it authorable -- but a name
    does not pin a type. `ats` is a bare id on most entrypoints and `[string]` on ATS|C_Issue;
    `method` is a string in one place and a bool in another. Applying the name entry blindly
    produced values the Pact formatter then refused, which the package's build-every-ghost test
    caught 23 times. So a name hit that does not fit falls through to the type layer.
    """
    t = t.strip()
    if t.startswith("[") and t.endswith("]"):
        return isinstance(v, list) and all(ghost_fits(x, t[1:-1]) for x in v)
    if t == "string":
        return isinstance(v, str)
    if t == "integer":
        return isinstance(v, int) and not isinstance(v, bool)
    if t == "decimal":
        return isinstance(v, (int, float)) and not isinstance(v, bool)
    if t == "bool":
        return isinstance(v, bool)
    if t == "object" or t.startswith("object{") or t == "guard":
        return isinstance(v, dict)
    return True


def ghost_for_type(t, by_type, schemas, depth=0):
    """A ghost value for a declared type, recursing into object schemas. None if unknown."""
    if t in by_type:
        return by_type[t]["v"]
    listed = t.startswith("[") and t.endswith("]")
    inner = t[1:-1] if listed else t
    if listed and inner.startswith("["):
        v = ghost_for_type(inner, by_type, schemas, depth + 1)
        return None if v is None else [v]
    m = re.match(r'object\{([A-Za-z0-9._|-]+)\}', inner)
    if not m or depth > 4:
        return None
    fields = schemas.get(m.group(1).split(".")[-1])
    if fields is None:
        return None
    obj = {}
    for fname, ftype in fields:
        v = ghost_for_type(ftype, by_type, schemas, depth + 1)
        obj[fname] = v if v is not None else None
    return [obj] if listed else obj


def scan_defpacts(repo):
    """{module.defun: {"pact":name,"steps":n,"rollback":n}} for every defun that STARTS a defpact.

    Two hops, because the Talos entrypoint does not call the defpact directly: the core module
    wraps each `defpact MTX|C_Issue` in a plain `defun C_IssueStablePool`, and Talos calls the
    wrapper. Matching defpact NAMES against Talos bodies therefore finds nothing -- the first
    attempt at this returned 0 of 14.
    """
    starters = {}
    for mod, (raw, _rel) in repo.items():
        src = strip_code(raw)
        names = set(DEFPACT_DECL.findall(src))
        if not names:
            continue
        info = {}
        for m in DEFPACT_DECL.finditer(src):
            body = src[m.start():balanced_at(src, m.start())]
            info[m.group(1)] = {"steps": len(STEP.findall(body)),
                                "rollback": len(re.findall(r'\(step-with-rollback[\s(]', body))}
        for m in re.finditer(r'^\s{4}\(defun\s+([A-Za-z0-9|_-]+)[\s:(]', src, re.M):
            body = src[m.start():balanced_at(src, m.start())]
            for n in names:
                if re.search(r'\(' + re.escape(n) + r'[\s)]', body):
                    starters["%s.%s" % (mod, m.group(1))] = dict(info[n], pact=n)
                    break
    return starters


def balanced_at(s, i):
    """End index (exclusive) of the balanced form whose `(` is at or after i."""
    j = s.index("(", i)
    d = 0
    while j < len(s):
        if s[j] == "(":
            d += 1
        elif s[j] == ")":
            d -= 1
            if d == 0:
                return j + 1
        j += 1
    return len(s)


def scan_heavy_returns(repo):
    """{schema-name: {reader, ...}} for every type a HEAVY read returns.

    Derived, never listed. A heavy read (`URH_`/`URHC_`/`URD_`) is by definition a scan, so its
    return value is something no caller can construct -- which makes it the exact marker for
    "this parameter came from a preflight read, not from the user".
    """
    out = {}
    for mod, (src, _rel) in repo.items():
        for m in HEAVY_RETURN.finditer(src):
            # Indexed by the FULL type, interface qualifier included, and by the short name
            # only as a fallback. `RemovableNonces` is TWO different schemas --
            # `DpofUdcV2.RemovableNonces` and `DpdcManagementV2.RemovableNonces` -- and both are
            # returned by a reader called `URHC_WipePure`. Keying on the short name alone made
            # every wipe entrypoint cite both readers, which is worse than citing none: a
            # consumer that picks the wrong one calls a reader with the wrong arity (the DPDC
            # one takes `son`) against the wrong module's tables.
            reader = "%s.%s%s" % (mod, m.group(1), m.group(2))
            out.setdefault(m.group(3), set()).add(reader)
            out.setdefault(m.group(3).split(".")[-1], set()).add(reader)
    return out


def check_client_assembled(repo):
    """CLIENT_ASSEMBLED is the one non-derived list here, so verify each entry still earns it.

    An entry is legitimate only while NO on-chain read returns the type -- the moment one does,
    scan_heavy_returns covers it and the manual entry is stale duplication. Returns complaints.
    """
    bad = []
    for t in CLIENT_ASSEMBLED:
        for src, rel in repo.values():
            # `UR` family ONLY. A `UC_` is pure compute on arguments (prefix table: "no table
            # reads"), so `UC_FindStoaPath` reshapes paths the client already holds -- it is not
            # a source of chain data, and counting it flagged CachedPathOrMiss as a false stale.
            if re.search(r'\(defun\s+UR[A-Za-z]*_[A-Za-z0-9|_-]+:\[?object\{[A-Za-z0-9._|-]*'
                         + re.escape(t) + r'\}', src):
                bad.append("%s: now returned by a read in %s -- drop the manual entry" % (t, rel))
                break
        else:
            if not any(t in src for src, _ in repo.values()):
                bad.append("%s: no longer present in the tree" % t)
    return bad


def ownership_map():
    """entrypoint -> the PARAMETERS whose ownership is enforced in its call tree.

    `_authsurface.py` already computes this. Its cell mixes parameter names with the readers
    used to derive them (`UR_OwnerKonto`, `DALOS|SC_NAME`) and with `name:type` forms, so it is
    filtered against the real parameter list by the caller -- an unfiltered list would tell a
    consumer to prove ownership of a function name.
    """
    out = {}
    if not os.path.exists(AUTH_SURFACE):
        return out
    for line in io.open(AUTH_SURFACE, encoding="utf8"):
        m = re.match(r'\|\s*`[^`]+`\s*\|\s*`([^`]+)`\s*\|\s*(.+?)\s*\|\s*$', line)
        if m:
            out[m.group(1)] = {t.strip(" `") for t in m.group(2).split(",")}
    return out


MODREF_BIND = re.compile(r'\(ref-([A-Za-z0-9|_-]+):module\{[^}]*\}\s+([A-Za-z0-9|_-]+)\)')


def delegates_of(entry_src, fn):
    """Modules this entrypoint calls into, with modref ALIASES resolved.

    Talos binds a modref under a LOCAL name -- `(ref-SPARK:module{...} DEMIPAD-SPARK)` and then
    calls `ref-SPARK::C_BuySparks`. Matching `ref-DEMIPAD-SPARK::` finds nothing, which is how a
    first pass at this reported every module as calling nobody.
    """
    m = re.search(r'^\s*\(defun\s+' + re.escape(fn) + r'[\s:(]', entry_src, re.M)
    if not m:
        return []
    body = entry_src[m.start():balanced_at(entry_src, m.start())]
    alias = {a.group(1): a.group(2) for a in MODREF_BIND.finditer(body)}
    out = []
    for c in re.finditer(r'\(ref-([A-Za-z0-9|_-]+)::', body):
        if c.group(1) in alias and alias[c.group(1)] not in out:
            out.append(alias[c.group(1)])
    return out


def caps_reads(source):
    """Reads in this module that return external capability descriptions.

    REWRITTEN 2026-12-05, because the old test read DOCUMENTATION and this runs against the
    DEPLOYED source, which PureV65 began shipping with every comment stripped.

    It was: `coin.TRANSFER` OR /cap(abilit(y|ies))?/ within 700 characters of the match. Both
    halves were unsound on deployed code:

      * `coin.TRANSFER` occurs ZERO times in any live source -- the strings are composed, not
        written -- so that branch never fired on a probe. It only ever matched repo `@doc`.
      * the regex's group is OPTIONAL, so it matched the bare substring `cap`. `DEMIPAD-SPARK`
        passed because the NEXT FUNCTION is called `CAP_Acquire`; `DEMIPAD-SNAKES` has
        `UEV_AcquisitionNonce` in between, which pushes `CAP_Acquire` past 700 and failed.

    So with the comments gone, two of the four launchpad buys silently lost `externalCaps`:
    `SNAKES|C_Acquire` and `KPAY|C_BuyStoicPay`. A consumer reading that registry would not
    fetch the `coin.TRANSFER` legs and the purchase would be unfundable -- the exact failure the
    Integration chapter warns about, reintroduced by the generator rather than the contract.

    The test is now STRUCTURAL. A capability formula is a `URC_`/`URCi_` returning `[string]`
    (CAPS_READ) whose own BALANCED BODY either names `coin.TRANSFER` outright, or DELEGATES by
    modref to a function of the SAME NAME on another module -- which is exactly the shape of the
    four citizen wrappers onto the sovereign launchpad's formula. A byte window is replaced by
    the form's real extent, so an unrelated neighbour cannot vote.

    This stays a PRE-FILTER. The expensive guard is downstream: an entrypoint must be able to
    SUPPLY the reader's arguments, which is what keeps the field off the twelve DEMIPAD
    delegations that take no payment.
    """
    found = []
    for m in CAPS_READ.finditer(source):
        end = balanced_at(source, source.rfind("(", 0, m.start() + 1))
        body = source[m.start():end if end > m.start() else m.end() + 700]
        name = m.group(1)
        if "coin.TRANSFER" in body:
            found.append(name); continue
        if re.search(r'\(ref-[A-Za-z0-9|_-]+::' + re.escape(name) + r'(?![A-Za-z0-9|_-])', body):
            found.append(name)
    return found


def build(probe):
    repo = repo_modules()
    owners = ownership_map()
    deployed_src = {}
    global HEAVY_RETURNS, SCHEMAS
    HEAVY_RETURNS = scan_heavy_returns(repo)
    SCHEMAS = scan_schemas(repo)
    for complaint in check_client_assembled(repo):
        print("  CLIENT_ASSEMBLED stale -- " + complaint)
    entries, previews, divergences, unreachable = {}, {}, [], []
    chosen_src = {}

    # structured authorisation surface, computed ONCE and IMPORTED rather than read from a
    # sidecar artefact -- a second generated file is a second thing that can go stale silently.
    _adefs, _amod = auth_collect()
    AUTH_STRUCT = {k[1]: surface_structured(k, _adefs, _amod, set(), 0)
                   for k in sorted(_adefs) if AUTH_ENTRY.match(k[1])}

    for module, (repo_src, relpath) in sorted(repo.items()):
        live_src, module_hash, source = None, None, "repo-only"
        if probe:
            try:
                described = rpc(f'(describe-module "ouronet-ns.{module}")')
            except http.client.IncompleteRead:
                # Too big for one response -- fetch it in windows. See describe_sliced.
                print(f"    {module}: oversized, fetching in slices", flush=True)
                described = describe_sliced(module)
            if isinstance(described, dict) and described.get("code"):
                live_src, module_hash, source = described["code"], described.get("hash"), "deployed"
                deployed_src[module] = live_src

        chosen = live_src or repo_src
        chosen_src[module] = chosen
        fns = functions_in(chosen)
        if not fns:
            continue
        if source == "repo-only" and probe:
            unreachable.append(module)

        # DIVERGENCE is recorded, never silently resolved. A deployed module whose source has
        # moved on is exactly the state that produced `kadena-konto` and the missing tables.
        if live_src:
            a, b = functions_in(live_src), functions_in(repo_src)
            for name in sorted(set(a) | set(b)):
                if a.get(name) != b.get(name):
                    divergences.append({
                        "module": module, "function": name,
                        "deployed": a.get(name), "repo": b.get(name),
                    })

        rets = returns_in(chosen)
        for name, params in sorted(fns.items()):
            key = f"{module}.{name}"
            record = {"params": params, "returns": rets.get(name), "source": source,
                      "modulePath": relpath}
            if record["returns"] is None:
                record["returnsNote"] = ("the defun declares no return type; the shape is not "
                                         "pinned by the signature")
            if module_hash:
                record["moduleHash"] = module_hash
            if source == "repo-only":
                record["callable"] = False
                record["note"] = ("not callable -- no live code deployed yet; the shape of a "
                                  "work-in-progress function")
            if PREVIEW.match(name):
                previews[key] = record
                continue
            # OWNERSHIP -- whose key the caller must be able to sign for.
            #
            # From `_authsurface.surface_structured`, which walks the whole call tree and reads
            # the FULL argument every `CAP_EnforceAccountOwnership` was given. Two shapes, and a
            # consumer must tell them apart:
            #     a bare name          -> that parameter IS the account
            #     `(UR_OwnerKonto x)`  -> the account is what the READER returns for entity `x`
            # The previous version captured only the first identifier after the cap, so
            # `(UR_OwnerKonto swpair)` yielded `UR_OwnerKonto`; intersecting that with the
            # parameter list produced `["patron", "swpair"]`, naming a POOL ID as an account --
            # and nobody holds the key to a pool.
            #
            # ONLY `CAP_EnforceAccountOwnership` counts. The seven sibling `CAP_*Owner` wrappers
            # take an ENTITY and resolve the owner themselves (`CAP_Owner swpair` ->
            # `CAP_EnforceAccountOwnership (UR_OwnerKonto swpair)`), and the walk reaches through
            # them, so counting the wrappers too would re-report the entity as an account. Every
            # wrapper was checked to bottom out here.
            own_rows = AUTH_STRUCT.get(name, [])
            pnames = {pp["name"] for pp in params}
            requires, unmapped = [], []
            for row in own_rows:
                subj = row.get("subject")
                if subj and subj in pnames:
                    if row["kind"] == "parameter":
                        item = {"account": subj, "via": "parameter",
                                "meaning": "the caller must hold the key for the account passed "
                                           "as `%s`" % subj}
                    else:
                        item = {"account": "owner of `%s`" % subj, "via": "reader",
                                "reader": row["reader"], "subject": subj,
                                "meaning": "`%s` is an ENTITY id, NOT an account. Read `%s` with "
                                           "it to get the account whose key is required"
                                           % (subj, row["reader"])}
                    # ALWAYS vs SOMETIMES. An enforce inside an `if`/`cond`/`enforce-one` binds
                    # on one path only, and flattening that away is actively misleading: on
                    # `UEV_Patron`'s sponsored branch the GAS STATION signs and the caller needs
                    # no patron key at all, while the self-pay branch needs exactly that.
                    if row.get("conditional"):
                        item["when"] = "CONDITIONAL"
                        item["conditionalOn"] = ("reached inside an `%s`, so it binds on one "
                                                 "path and not the other -- do not read it as "
                                                 "an unconditional requirement"
                                                 % row["conditional"])
                    else:
                        item["when"] = "ALWAYS"
                    if item not in requires:
                        requires.append(item)
                elif subj and subj not in unmapped:
                    unmapped.append(subj)
            if requires:
                # SORTED, because the artefact must not churn on a regeneration that found
                # nothing new. `requires` is appended in the order `AUTH_STRUCT` yields its
                # rows, and that order is not stable across runs -- measured 2026-11-06, a
                # regeneration moved 110 of these lists with ZERO content difference, which
                # changed `surfaceHash` (f82f7b8e -> 58492186) and therefore
                # `executionSpecs.generated.ts` in OuronetUI and `registry.json` in
                # @ouronet/talos-registry. A package publish would have shipped a reordering.
                #
                # THE ORDER CANNOT BE LOAD-BEARING, which is what makes this safe: it already
                # varies run to run, so anything depending on it is already broken. Sorted on
                # the canonical JSON text rather than on a chosen field, so the key needs no
                # judgement about which part matters and cannot drift from the shape.
                #
                # `unmapped` one line below has been `sorted()` since it was written. Same
                # artefact, same requirement, and this list was simply missed.
                requires.sort(key=lambda it: json.dumps(it, sort_keys=True, ensure_ascii=False))
                record["ownership"] = {"resolved": True, "requires": requires}
                if unmapped:
                    record["ownership"]["unmapped"] = sorted(unmapped)
                    record["ownership"]["unmappedNote"] = (
                        "enforces reached DEEPER in the tree whose subject is named for that "
                        "callee's parameter rather than this entrypoint's. Mapping them back "
                        "needs argument threading, which is not done -- so they are listed, not "
                        "guessed.")
            else:
                record["ownership"] = {
                    "resolved": False,
                    "reason": ("no ownership enforce in the call tree resolves to one of this "
                               "entrypoint's own parameters" if own_rows else
                               "the call tree reaches no ownership enforce at all"),
                    "unmapped": sorted(unmapped) or None,
                }
            # sponsorship: a Talos client entrypoint is the gas-funded path, by definition
            record["sponsorship"] = {
                "sponsored": module.startswith("TS0"),
                "sponsor": "Ouronet gas station" if module.startswith("TS0") else None,
                "cap": "ouronet-ns.DALOS.GAS_PAYER" if module.startswith("TS0") else None,
                "capArgs": [{"name": "user", "type": "string"},
                            {"name": "limit", "type": "integer"},
                            {"name": "price", "type": "decimal"}] if module.startswith("TS0") else [],
                "suppliedBy": ("a signer on the caps key, alongside the guard public keys"
                               if module.startswith("TS0") else None),
                "conditional": ("GAS_PAYER inspects `exec-code` from the message, so sponsorship "
                                "depends on what the transaction actually contains"
                                if module.startswith("TS0") else None),
            }
            # execution mode -- see HEAVY_RETURN / RECIPE above
            fed = []
            for prm in params:
                full = prm["type"].rstrip("}").lstrip("[").replace("object{", "")
                t = full.split(".")[-1]
                src = None
                # exact type first -- the qualifier is what tells the two RemovableNonces apart
                if full in HEAVY_RETURNS:
                    src = sorted(HEAVY_RETURNS[full])
                elif t in HEAVY_RETURNS:
                    src = sorted(HEAVY_RETURNS[t])
                elif t in CLIENT_ASSEMBLED:
                    src = ["<assembled client-side: %s>" % CLIENT_ASSEMBLED[t]]
                if src:
                    # the slicer lives in the SAME module as the producer, so qualify it from
                    # there rather than repeating the module in the table
                    mods = {q.split(".")[0] for q in src if "." in q and not q.startswith("<")}
                    sl = SLICE_PLANNER.get(t)
                    fed.append({"param": prm["name"], "type": t, "producedBy": src,
                                "slicedBy": sorted("%s.%s" % (mm, f) for mm in mods
                                                   for f in sl) if sl and mods else sl})
            short = name.split(".", 1)[-1]
            pager = RECIPE.search(name) and any(
                PAGER_PARAM.match(prm["name"]) and prm["type"] == "integer" for prm in params)

            if pager:
                pre = PAGER_PREFLIGHT.get(short)
                record["execution"] = {
                    "mode": "indirect-sequential", "shape": "cursor pager",
                    "preflight": pre,
                    "note": "a preflight read reports progress; each call takes a SIZE and "
                            "advances a stored cursor, so the calls are STRICTLY ORDERED. Firing "
                            "them concurrently races the cursor -- repeat until the report says "
                            "done",
                }
                if pre is None:
                    record["execution"]["preflightUnresolved"] = True
            elif RECIPE.search(name):
                pre = LEG_PREFLIGHT.get(short) or sorted(
                    {q for f in fed for q in f["producedBy"]}) or None
                record["execution"] = {
                    "mode": "indirect-parallel", "shape": "fed slice",
                    "preflight": pre, "fedParams": fed or None,
                    "note": "a preflight read is cut into slices, each fed to its own "
                            "transaction. Order-independent, so the slices MAY be submitted in "
                            "parallel",
                }
                if pre is None:
                    record["execution"]["preflightUnresolved"] = True
            elif fed:
                record["execution"] = {
                    "mode": "indirect-single", "shape": "dirty-read injection",
                    "preflight": sorted({q for f in fed for q in f["producedBy"]}),
                    "fedParams": fed,
                    "note": "ONE transaction, but the client must run the read first and inject "
                            "its result -- these params cannot be built from user input. Where "
                            "the injected value is a swap route it carries TOPOLOGY ONLY, never "
                            "amounts: the contract recomputes every figure from live reserves "
                            "and validates the route structurally before using it",
                }
            else:
                record["execution"] = {
                    "mode": "direct",
                    "note": "the provided inputs suffice; nothing is read off-chain first",
                }
            entries[key] = record

    # pair each entrypoint with its preview, by CATEGORY and ACTION. They live in different
    # modules by design, and assuming they share one is how codex ended up calling INFO-ZERO
    # for previews that live on INFO-ONE.
    by_action = {}
    for key in previews:
        mod, fn = key.split(".", 1)
        m = re.match(r'^INFO_([A-Za-z0-9|_-]+)\|(.+)$', fn)
        if m:
            by_action[(m.group(1), m.group(2))] = key
    for key, record in entries.items():
        mod, fn = key.split(".", 1)
        m = re.match(r'^([A-Za-z0-9|_-]+)\|C{1,2}p?_(.+)$', fn)
        if m:
            hit = by_action.get((m.group(1), m.group(2)))
            if hit:
                record["preview"] = hit

    # DEFPACT STARTERS -- a post-pass, so it reads the same authoritative source everything else
    # does (deployed where deployed, repo otherwise) rather than the repo copy alone.
    starters = scan_defpacts({m: (src, "") for m, src in chosen_src.items()})
    stripped = {m: strip_code(src) for m, src in chosen_src.items()}
    for key, rec in entries.items():
        mod, fn = key.split(".", 1)
        src = stripped.get(mod, "")
        m = re.search(r'^\s*\(defun\s+' + re.escape(fn) + r'[\s:(]', src, re.M)
        if not m:
            continue
        body = src[m.start():balanced_at(src, m.start())]
        for sk, info in starters.items():
            smod, sfn = sk.split(".", 1)
            if re.search(r'ref-' + re.escape(smod) + r'::' + re.escape(sfn) + r'[\s)]', body):
                prior = rec["execution"]["mode"]
                rec["execution"] = {
                    "mode": "defpact",
                    "shape": "continuation",
                    "inputs": prior,
                    "pact": "%s.%s" % (smod, info["pact"]),
                    "steps": info["steps"],
                    "rollbackSteps": info["rollback"],
                    "note": ("MULTI-TRANSACTION by continuation. Step 0 runs on submit; the "
                             "remaining %d advance with `continue-pact`, which is a `cont` "
                             "payload against the same pact id -- NOT a fresh `exec`. Submitting "
                             "once and reporting success leaves the operation half-finished. "
                             "Chain-ordered, so never parallel. `inputs` says whether the step-0 "
                             "arguments themselves need a preflight."
                             % (info["steps"] - 1)),
                    "continuation": {
                        "payload": "cont",
                        "pactId": "returned by the step-0 transaction result "
                                  "(`continuation.pactId`); it is NOT derivable in advance",
                        "step": "0-based index of the step to RUN next -- after step 0 succeeds, "
                                "send step 1",
                        "rollback": "false to advance. Send true ONLY to unwind a "
                                    "step-with-rollback; this entry has %d of them"
                                    % info["rollback"],
                        "data": {},
                        "dataNote": "EMPTY. Neither MTX module calls `read-msg` anywhere, so no "
                                    "step takes client input -- state moves between steps by "
                                    "`yield`/`resume` inside the contract. Verified by scanning "
                                    "both modules for every read-msg/read-integer/read-decimal/"
                                    "read-string form: zero hits.",
                        "gas": "PAID BY THE CUSTOMER ACCOUNT, NOT THE GAS STATION. This is the "
                               "one thing that surprises people. Chainweb injects `exec-code` "
                               "only for `exec` payloads; a `cont` payload is "
                               "{pactId, step, rollback, data, proof} and carries none. "
                               "DALOS.GAS_PAYER binds `(at \"exec-code\" (read-msg))` EAGERLY in "
                               "its opening `let`, so on a continuation it raises "
                               "`Key \"exec-code\" not found` before any of its checks run. "
                               "Step 0 is sponsored; every later step is not.",
                    },
                }
                alt = DEFPACT_ALTERNATIVE.get(key)
                if alt:
                    rec["execution"]["supported"] = False
                    rec["execution"]["preferInstead"] = alt
                    rec["execution"]["supportedNote"] = (
                        "NOT the supported route (owner ruling 2026-09-15). `%s` performs the "
                        "same operation in ONE transaction with a BYTE-IDENTICAL parameter list. "
                        "Multi-step existed only for the old 150k block gas limit; at 2,000,000 "
                        "the worst case measures 415,419 gas (21%%). Use the twin unless you are "
                        "deliberately exercising the defpact." % alt)
                # sponsorship is step-scoped here, and the generic field above is WRONG for it
                if rec.get("sponsorship", {}).get("sponsored"):
                    rec["sponsorship"]["sponsored"] = "step-0-only"
                    rec["sponsorship"]["stepsNote"] = (
                        "Step 0 is an `exec` and is sponsored normally. Continuations are `cont` "
                        "payloads with no `exec-code`, which DALOS.GAS_PAYER cannot evaluate -- "
                        "the CUSTOMER ACCOUNT pays for them. See execution.continuation.gas.")
                break

    # EXTERNAL CAPABILITIES, and the FORMULA that computes their arguments.
    #
    # Some operations need the caller to sign capabilities beyond the gas-station's GAS_PAYER --
    # the launchpad buys need `coin.TRANSFER` legs paying the sale contract. The amounts are NOT
    # something a client may compute: they depend on live price, the native-vs-wrapped split and
    # a slippage pad. So the contract ships a READER that returns the capability strings ready to
    # parse, and that reader IS the formula.
    #
    # It lives in the module the entrypoint DELEGATES to, never in the entrypoint's own module --
    # `TS02-CPAD.SPARK|C_BuySparks` against `DEMIPAD-SPARK.URC_Acquire`. The first version of this
    # looked in the entrypoint's module and therefore emitted the field ZERO times out of 423,
    # which read as "no operation needs extra capabilities" rather than as a failed lookup.
    for key, rec in entries.items():
        mod, fn = key.split(".", 1)
        src = stripped.get(mod, "")
        for target in delegates_of(src, fn):
            tsrc = chosen_src.get(target, "")
            readers = caps_reads(tsrc)
            if not readers:
                continue
            reader = readers[0]
            m = re.search(r'^\s*\(defun\s+' + re.escape(reader) + r'[\s:(]', tsrc, re.M)
            rparams = params_at(tsrc, m.end()) if m else []

            # CAN THIS ENTRYPOINT EVEN CALL THE READER? Finding a capability reader in the module
            # an entrypoint delegates to is NOT evidence that the reader is FOR that entrypoint.
            # DEMIPAD holds one and sixteen entrypoints delegate there, but twelve of them --
            # every Retrieve/Fuel/Withdraw -- cannot supply its arguments at all: they have no
            # `buyer`, no `buy-amount-in-dollarz`, no `type`. Emitting the field for them would
            # tell a consumer to sign transfer capabilities for an operation that takes no
            # payment, which is worse than saying nothing.
            #
            # The test is therefore whether the entrypoint can SUPPLY the reader's arguments.
            # `slippage` is exempt: it is the client's pad, deliberately not an entrypoint
            # argument. Names are matched loosely in one direction only (`sparks-amount` against
            # `amount`) because the citizen readers were written to mirror their entrypoint.
            def norm(n):
                return re.sub(r'[^a-z]', '', n.lower())
            own = {norm(pp["name"]): pp["name"] for pp in rec["params"]}
            argsFrom, missing = {}, []
            for rp in rparams:
                if rp["name"] == "slippage":
                    argsFrom[rp["name"]] = ("CLIENT-SUPPLIED -- the pad, not an entrypoint "
                                            "argument. 0.0 for exact caps; UI policy caps it at "
                                            "50. Keep it consistent with the entrypoint's own "
                                            "ceiling argument (max-cost), or the capability the "
                                            "user signs and the ceiling the contract enforces "
                                            "describe different amounts")
                    continue
                n = norm(rp["name"])
                hit = own.get(n) or next((v for kk, v in own.items() if n in kk or kk in n), None)
                if hit:
                    argsFrom[rp["name"]] = hit
                else:
                    missing.append(rp["name"])
            if missing:
                continue          # this reader is not this entrypoint's formula

            rec["externalCaps"] = {
                "required": True,
                "computedBy": f"{target}.{reader}",
                "readerParams": rparams,
                "argsFrom": argsFrom,
                "returns": "[string]",
                "format": '<(coin.TRANSFER "from" "to" <decimal>)>',
                "parse": "strip the surrounding < >, then read (NAME \"from\" \"to\" amount); "
                         "attach each as a capability with args [from, to, {decimal: amount}]",
                "attachTo": "the PAYER signer, alongside ouronet-ns.DALOS.GAS_PAYER",
                "note": "CALL THE READER -- do not recompute the amounts. They depend on live "
                        "price, the native/wrapped split and the slippage pad, so a client that "
                        "derives them itself signs a capability the contract will not match. "
                        "Prefer THIS reader over the sovereign DEMIPAD.URC_Acquire: it takes the "
                        "entrypoint's own arguments, where the sovereign one additionally needs "
                        "the asset id and the amount converted to dollars.",
            }
            rec["execution"]["capabilityPreflight"] = f"{target}.{reader}"
            break

    # Every preflight this registry CITES must exist in DEPLOYED code, not merely in the repo.
    # A cited reader that is repo-only is the worst possible entry: it reads as an instruction,
    # a consumer calls it, and the call fails as a RESOLUTION error -- which surfaces as a
    # default value rather than an error, so the recipe silently operates on an empty slice.
    if probe:
        missing = []
        for key, rec in entries.items():
            ex = rec.get("execution", {})
            cites = [q for q in (ex.get("preflight") or []) if not q.startswith("<")]
            cites += [q for f in (ex.get("fedParams") or []) for q in (f.get("slicedBy") or [])]
            # the capability formula is cited the same way and carries the same risk: a consumer
            # follows it, the call fails as a RESOLUTION error, and the caps come back empty --
            # so the transaction is submitted unfunded rather than refused
            if ex.get("capabilityPreflight"):
                cites.append(ex["capabilityPreflight"])
            for c in cites:
                mod, fn = c.split(".", 1)
                src = deployed_src.get(mod)
                if not src or not re.search(r'\(defun\s+' + re.escape(fn) + r'[:\s(]', src):
                    missing.append((key, c, "module not deployed" if not src else "no such defun"))
        if missing:
            print(f"  PREFLIGHT NOT ON CHAIN -- {len(missing)} citation(s):")
            for key, c, why in missing[:10]:
                print(f"      {key} -> {c} ({why})")
        else:
            n = sum(1 for r in entries.values()
                    if r.get("execution", {}).get("mode", "direct") != "direct")
            c = sum(1 for r in entries.values() if r.get("externalCaps"))
            print(f"  preflight: clean -- every reader cited by {n} indirect and {c} "
                  f"capability-bearing entrypoint(s) is present in deployed code")

    # apply the pairing exceptions, and FAIL LOUDLY on a stale one. A silently-dropped alias
    # would put the entrypoint straight back to having no preview, which is the bug being fixed.
    for ep, pv in PREVIEW_ALIAS.items():
        if ep not in entries:
            print(f"  PREVIEW_ALIAS stale -- no entrypoint {ep}")
        elif pv not in previews:
            print(f"  PREVIEW_ALIAS stale -- no preview {pv} (for {ep})")
        elif entries[ep].get("preview"):
            print(f"  PREVIEW_ALIAS redundant -- {ep} now pairs automatically; drop the entry")
        else:
            entries[ep]["preview"] = pv
            entries[ep]["previewVia"] = "alias (name does not fit CATEGORY|Action)"

    # An entrypoint with NO preview is either free or an oversight, and silence cannot tell the
    # two apart. `DPTF|C_ClearDispoForeign` is priced at 51.0 IGNIS in `02_IGNIS.pact:887` and
    # has no `INFO_` reader anywhere -- a gap in the CONTRACT, not in this pairing, and one a UI
    # hits as "cannot show the user what this costs before they sign".
    for key, rec in entries.items():
        if not rec.get("preview"):
            rec["previewMissing"] = ("no INFO_ reader exists for this operation. It IS priced "
                                     "(see IGNIS price table) -- a consumer cannot show its cost "
                                     "before signing. Contract-side gap, not a pairing failure.")

    # GHOST VALUES -- composed per entrypoint from a per-PARAMETER dictionary.
    #
    # Authoring one object per entrypoint would mean 423 of them, and writing the same account
    # into 416 `patron` slots by hand is how a fixture ends up wrong in one place and right
    # everywhere else. The 423 entrypoints have 2,182 parameter slots but only 276 distinct
    # NAMES, and four of those cover half -- so the dictionary is keyed by name, with a type
    # fallback, and each entrypoint's ghost is assembled from it.
    #
    # Resolution order, most specific first:
    #   1. OURONET-REGISTRY.authored.json  -- a hand-written whole-object override for ONE
    #      entrypoint. Always wins; that is the escape hatch for anything the dictionary cannot
    #      express.
    #   2. ghosts.byParam[<name>]          -- by parameter name
    #   3. ghosts.byType[<type>]           -- by declared type
    # Anything unresolved is NAMED, not filled with a plausible-looking blank.
    ghosts = {}
    if os.path.exists(GHOSTS):
        ghosts = json.load(io.open(GHOSTS, encoding="utf8"))
    by_param, by_type = ghosts.get("byParam", {}), ghosts.get("byType", {})
    for key, rec in entries.items():
        args, why, unresolved, uses = {}, {}, [], {}
        fed_names = {f["param"] for f in (rec["execution"].get("fedParams") or [])}
        for prm in rec["params"]:
            # A PREFLIGHT-FED PARAMETER GETS NO FAKE VALUE. Its whole point is that the client
            # cannot construct it -- inventing a plausible object here would contradict the
            # execution block two keys away and invite someone to submit it.
            if prm["name"] in fed_names:
                args[prm["name"]] = None
                why[prm["name"]] = ("DO NOT SYNTHESISE. Obtain it from the preflight named in "
                                    "`execution.preflight`; this parameter is the output of a "
                                    "read, not user input")
                continue
            hit = by_param.get(prm["name"])
            if hit is not None and not ghost_fits(hit["v"], prm["type"]):
                hit = None                      # right name, wrong type -- fall through
            if hit is None:
                hit = by_type.get(prm["type"])
            if hit is not None:
                args[prm["name"]] = hit["v"]
                if hit.get("why"):
                    why[prm["name"]] = hit["why"]
                # TWO USE TAGS (owner ruling, 2026-09-27). A ghost is not equally safe on every
                # surface. `zbom` = may be prefilled into an input that can reach a signed
                # transaction; `tooltip` = may be rendered where nothing is submitted. Both
                # default TRUE, so entries without tags are unchanged.
                #
                # EMITTED ONLY WHEN NOT THE DEFAULT. A `use` block on all 4,074 slots would be
                # noise that consumers learn to skip, and the one entry that matters -- `guard`,
                # which must never be prefilled -- would be invisible inside it.
                use = {k: hit[k] for k in ("zbom", "tooltip") if k in hit and hit[k] is not True}
                if hit.get("display") is not None:
                    use["display"] = hit["display"]
                if use:
                    uses[prm["name"]] = use
                continue
            derived = ghost_for_type(prm["type"], by_type, SCHEMAS)
            if derived is not None:
                args[prm["name"]] = derived
                why[prm["name"]] = ("shape DERIVED from the contract's own defschema, so the "
                                    "fields are right even though the values are placeholders")
                continue
            unresolved.append("%s:%s" % (prm["name"], prm["type"]))
        rec["ghost"] = {"args": args, "source": "composed from OURONET-REGISTRY.ghosts.json"}
        if why:
            rec["ghost"]["notes"] = why
        if uses:
            # Only the slots whose usage is RESTRICTED appear here. Absent = usable on both
            # surfaces. A consumer reads it as: `zbom:false` -> never prefill this into an input;
            # `display` -> render this string instead of the value.
            rec["ghost"]["use"] = uses
            rec["ghost"]["useNote"] = (
                "per-parameter surface restrictions. Absent parameter = usable everywhere. "
                "zbom:false = MUST NOT be prefilled into a ZBOM input (it can reach a signed "
                "transaction); tooltip:false = must not be rendered; display = render this "
                "instead of the value.")
        if unresolved:
            rec["ghost"]["unresolved"] = unresolved
            rec["ghost"]["unresolvedNote"] = (
                "no ghost for these -- add them to ghosts.json byParam. They are LISTED rather "
                "than filled, because a plausible-looking wrong example is worse than a gap: it "
                "gets copied.")
        rec["ghost"]["warning"] = (
            "ILLUSTRATIVE, NOT SUBMITTABLE. Every id was read from mainnet so the SHAPE is real, "
            "but the accounts are not yours to sign for and the amounts are placeholders.")

    # the hand-authored per-entrypoint layer WINS. Merged last, never generated, never lost.
    if os.path.exists(AUTHORED):
        for key, extra in json.load(io.open(AUTHORED, encoding="utf8")).get("ghost", {}).items():
            if key not in entries:
                continue
            # MERGE, never replace. An override that drops `args` leaves consumers with a ghost
            # that has no example call in it at all -- and the composed args are still the best
            # starting point for every parameter the override does not mention.
            g = entries[key]["ghost"]
            g["args"] = dict(g.get("args", {}), **(extra.get("args") or {}))
            for k2, v2 in extra.items():
                if k2 != "args":
                    g[k2] = v2
            g["source"] = ("composed, then overridden per-parameter by "
                           "OURONET-REGISTRY.authored.json")

    # HOW A CALL MAY BE SPLIT ACROSS TRANSACTIONS -- hand-authored, for the same reason ghost
    # values are: it cannot be derived from a contract. The source says a parameter is
    # `[integer]`; it does not say that cutting that list in half yields the same outcome as one
    # call. 105 of the entrypoints here take a list, and only a reading of the operation can say
    # which of those may be partitioned.
    #
    # ABSENCE MEANS "DO NOT SPLIT". A consumer that finds no `partition` block must send one
    # transaction or refuse -- never guess. That default is the whole safety property: a wrong
    # `true` silently converts an ATOMIC operation into a partially-applied one, and no assertion
    # downstream can see it. An op with no entry here is unclassified, not unsplittable; the
    # difference is recorded by saying nothing rather than by claiming either.
    #
    # TWO SHAPES, because one flag cannot carry both (and this repo has already paid for that
    # conflation -- StoicSyntax-Prefixes.md's CORRECTION 2026-09-14, where the `p` suffix was
    # overloaded to mean "multi-transaction" rather than "parallel" and a strictly sequential
    # cursor pager ended up wearing a prefix promising parallel safety):
    #
    #   partition  cutting the axis yields pieces whose combined effect equals the single call.
    #              One round, order-independent, fire them all at once.
    #   reduction  each piece produces a NEW intermediate that must be fed back in -- merging 860
    #              nonces 123 at a time leaves 7 nonces, which are then merged again. Parallel
    #              WITHIN a round, strictly sequential BETWEEN rounds, and the next round's
    #              arguments do not exist until the current one lands on chain.
    #
    # `lockstep` is orthogonal to both: the parameters that are POSITIONAL against the axis and
    # must be cut with it. Getting this wrong is the quiet failure -- two arrays that line up by
    # length and are misaligned withdraw the wrong quantity from the wrong nonce, with no error.
    if os.path.exists(AUTHORED):
        _auth = json.load(io.open(AUTHORED, encoding="utf8"))
        for key, blk in _auth.get("partition", {}).items():
            if key in entries:
                entries[key]["execution"]["partition"] = blk

        # THE ARCHITECTURAL ROUTE IS DERIVED, NOT AUTHORED. Every defpact already names its
        # single-transaction twin in `preferInstead`; inverting that pointer is the whole job, so
        # the ten architectural routes cannot drift from the ten pairs the check above already
        # validates in the other direction. Hand-authoring them would be ten more things to
        # forget, and this repo's own rule is to never hand-maintain a list that can be generated.
        #
        # WHY A DEFPACT CAN ONLY EXPRESS AN ARCHITECTURAL SPLIT (owner ruling 2026-10-27, and the
        # distinction the taxonomy was missing): a defpact's step count is FIXED by its
        # definition, while a list has no fixed length. So a defpact can express a decomposition
        # whose piece-count is INTRINSIC to the operation -- ordered phases, each depending on
        # what the last one left behind, which is what continuation state is for -- and it cannot
        # express a split whose piece-count comes from measuring a list. A 2-step defpact caps
        # the work at two steps forever.
        #
        # SUPERSEDED PAIRS ARE EXCLUDED, with their reason recorded: a defpact written for what
        # is really a list-shaped workload is the wrong tool, and the two AQP ones are exactly
        # that -- see `architecturalSuperseded` in the authored file.
        _superseded = _auth.get("architecturalSuperseded", {})
        for dp_key, dp in sorted(entries.items()):
            ex = dp["execution"]
            if ex.get("mode") != "defpact":
                continue
            twin = ex.get("preferInstead")
            if not twin or twin not in entries:
                continue
            if dp_key in _superseded:
                continue
            tex = entries[twin]["execution"]
            if tex.get("partition"):          # an authored block wins; never overwritten
                continue
            tex["partition"] = {
                "kind": "architectural",
                "via": dp_key,
                "steps": ex.get("steps"),
                "reason": (
                    f"The decomposition is ARCHITECTURAL, not list-based: this operation has no "
                    f"list argument whose length decides the piece count -- it has "
                    f"{ex.get('steps')} ORDERED PHASES intrinsic to itself, each depending on "
                    f"what the previous one left behind. That is continuation state, so a "
                    f"defpact is the only expression of it, and `{dp_key}` is where it lives. "
                    f"DERIVED by inverting that twin's own `preferInstead` pointer, so the two "
                    f"directions cannot disagree. TRIGGERED BY MEASUREMENT ONLY: the single "
                    f"transaction is the route whenever it fits, which is why these stayed "
                    f"`supported: false` -- at a 2,000,000 gas limit the SWP family measures 21% "
                    f"of budget and this route never fires. It would fire at the old 150,000."
                ),
            }


    # NAME COLLISIONS. Entries are keyed MODULE.function, so the registry itself is unambiguous.
    # A consumer resolving by the BARE name is not, and that is the exact habit this registry
    # exists to break -- OuronetUI and the Codex package both hardcoded bare names. Four SWP
    # liquidity names resolve to two modules with IDENTICAL signatures and DIFFERENT execution
    # modes (TS01-C3 single-transaction, TS01-CP defpact). Picking wrong is silent both ways:
    # address the defpact believing it direct and the operation sits half-finished; address the
    # direct one believing it a defpact and the continuation has no pact to continue.
    collisions = {}
    for key, rec in entries.items():
        collisions.setdefault(key.split(".", 1)[1], []).append(
            {"module": key.split(".", 1)[0], "mode": rec["execution"]["mode"]})
    collisions = {f: v for f, v in sorted(collisions.items()) if len(v) > 1}
    for f, v in collisions.items():
        if len({x["mode"] for x in v}) > 1:
            print("  name collision -- %s resolves to %s" % (
                f, ", ".join("%s (%s)" % (x["module"], x["mode"]) for x in v)))

    doc = {
        "note": "GENERATED by REPL/tools/_registry.py. Deployed code wins; the repo is the "
                "fallback and those entries are marked not callable. Ghost values come from "
                "OURONET-REGISTRY.authored.json and are never overwritten.",
        "namespace": "ouronet-ns",
        "generatedFrom": "chain+repo" if probe else "repo-only",
        "entrypoints": dict(sorted(entries.items())),
        "previews": dict(sorted(previews.items())),
        "nameCollisions": collisions,
        "divergences": divergences,
        "notDeployed": sorted(unreachable),
    }
    body = json.dumps({"entrypoints": doc["entrypoints"], "previews": doc["previews"]},
                      sort_keys=True)
    doc["surfaceHash"] = hashlib.sha256(body.encode()).hexdigest()[:16]
    return doc


def _norm_type(t):
    """Collapse the shapes the registry and the sources spell differently."""
    t = t.strip()
    if t.startswith("object"):
        return "object"
    if t.startswith("[object"):
        return "[object]"
    if t.startswith("module"):
        return "module"
    return t


def _balanced_end(s, i):
    """End of the form at `i`, skipping strings and `;` comments -- an `@doc` routinely
    carries unbalanced parens and a naive counter closes the module on the first one."""
    depth, j, n = 0, i, len(s)
    while j < n:
        c = s[j]
        if c == '"':
            j += 1
            while j < n and s[j] != '"':
                j += 2 if s[j] == "\\" else 1
        elif c == ";":
            while j < n and s[j] != "\n":
                j += 1
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return j + 1
        j += 1
    return n


def _source_signatures():
    """(module, function) -> ([(param, type)], return-type), from the module BODIES here.

    The BODY and not the interface declarations: those sit OUTSIDE the module form and may be
    a version behind, which would make a stale interface look like a correct signature.

    THE RETURN TYPE IS CARRIED TOO, SINCE 2026-12-14, and it was not before. `returns` has been
    WRITTEN into the registry since the artefact existed -- derived from the DEPLOYED code, like
    everything else here -- and never COMPARED against the sources. So a round that changed only
    a return type produced zero drift: the gate stayed green, nothing demanded a re-probe, and
    every consumer went on reading the old shape. `Deploy/TALOS-ABI.json` cannot cover this
    either; it records parameters only.

    Found while shipping PureV70, which moves
    `AQP-FVT|C_IssueScoreFromLatchedTemplate` from `:string` to `:[string]` so the score ids it
    creates reach the caller. That round also changes the PARAMETERS, so its drift was caught
    anyway -- which is exactly why the gap was invisible: the check that fires is the one next to
    the one that does not. Measured before widening it: **one** mismatch across all 466
    entrypoints and 478 previews, the one above. No backlog, so this is a guard and not a
    migration."""
    import re as _re
    out = {}
    import pathlib as _pl
    _root = _pl.Path(ROOT)
    for root in (_root / "1_SOVEREIGN", _root / "2_CITIZEN"):
        if not root.exists():
            continue
        for f in root.rglob("*.pact"):
            s = f.read_text(errors="replace")
            for m in _re.finditer(r"^[ \t]*\(module ([A-Za-z0-9_|\-\+]+) ", s, _re.M):
                mod = m.group(1)
                body = s[m.start():_balanced_end(s, m.start())]
                for d in _re.finditer(
                        r"\(defun ([A-Za-z0-9_|\-\+>]+)(?::([A-Za-z0-9_\{\}\.\[\]]+))?"
                        r"\s*\n?\s*\(([^)]*)\)", body):
                    params = [(pm.group(1), _norm_type(pm.group(2))) for pm in _re.finditer(
                        r"([A-Za-z0-9_\-|]+):([A-Za-z0-9_\[\]\{\}\.]+)", d.group(3))]
                    out.setdefault((mod, d.group(1)), (params, d.group(2)))
    return out


def main():
    if "--probe" in sys.argv:
        doc = build(probe=True)
        io.open(OUT, "w", encoding="utf8").write(json.dumps(doc, indent=1) + "\n")
        ghosts = sum(1 for e in doc["entrypoints"].values() if "ghost" in e)
        print(f"wrote Deploy/OURONET-REGISTRY.json")
        print(f"  {len(doc['entrypoints'])} entrypoints, {len(doc['previews'])} previews")
        print(f"  {sum(1 for e in doc['entrypoints'].values() if e.get('preview'))} paired, "
              f"{ghosts} with ghost values")
        print(f"  {sum(1 for e in doc['entrypoints'].values() if e['source'] == 'repo-only')} "
              f"repo-only (not callable)")
        print(f"  {len(doc['divergences'])} deployed/repo divergence(s)")
        for d in doc["divergences"][:10]:
            print(f"      {d['module']}.{d['function']}")
        print(f"  surface {doc['surfaceHash']}")
        return 0
    if "--check" in sys.argv:
        if not os.path.exists(OUT):
            print("registry: Deploy/OURONET-REGISTRY.json is absent. Run --probe.")
            return 1
        doc = json.load(io.open(OUT, encoding="utf8"))
        # Offline: the committed file must be internally consistent and non-empty. Whether it
        # matches the CHAIN needs --probe, exactly as _livetables.py splits the same way.
        bad = [k for k, v in doc["entrypoints"].items()
               if v.get("preview") and v["preview"] not in doc["previews"]]
        if not doc["entrypoints"]:
            print("registry: no entrypoints -- every check below would pass vacuously.")
            return 1
        if bad:
            print(f"registry: {len(bad)} entrypoint(s) point at a preview that is not in the file")
            for k in bad[:10]:
                print(f"    {k} -> {doc['entrypoints'][k]['preview']}")
            return 1
        # ──────────────────────────────────────────────────────────────────────────────────
        # THE SIGNATURES MUST MATCH THE SOURCES. Added 2026-10-30.
        # ──────────────────────────────────────────────────────────────────────────────────
        # Every other check in this block compares the artefact to ITSELF. CLAUDE.md says so
        # outright -- "both guards on it compare it to a COPY of itself, not to the chain" --
        # and the consequence arrived in full on 2026-10-30: the V17 round gave
        # `INFO_AQP-FVT|Collect` a `collector` parameter, the artefact was never regenerated,
        # and OuronetUI's Master Collect rendered a FIVE-argument call to a SIX-argument
        # reader. The chain answered
        #
        #     Type check failed. The argument is integer but the expected type is string
        #
        # because `score-entity-type` had slid one slot left into `fvt-id`. Nothing in either
        # repository could see it: the UI builds that call FROM the registry, so the UI and
        # the artefact agreed with each other about a surface that had moved.
        #
        # ASKING THE CHAIN NEEDS --probe AND A NETWORK. The SOURCES are the next best
        # authority and are free: `1_SOVEREIGN/` is supposed to be at parity with what is
        # running, which is this repository's founding rule. So a mismatch means either the
        # artefact is stale (regenerate) or the sources have diverged from the chain (a
        # deploy is owed) -- both are findings, and neither should be silent.
        #
        # NAMES AND TYPES, IN ORDER. A renamed parameter builds a call the chain refuses by
        # name; a reordered one builds a call it refuses by type, which is the harder failure
        # to read. Only functions the sources actually define are compared, so a `repo-only`
        # or chain-only entry is skipped rather than guessed at.
        src_sigs = _source_signatures()
        drift = []
        for bucket in ("entrypoints", "previews"):
            for key, val in doc.get(bucket, {}).items():
                if "." not in key:
                    continue
                mod, fn = key.split(".", 1)
                src = src_sigs.get((mod, fn))
                if src is None:
                    continue
                src_params, src_ret = src
                have = [(p["name"], _norm_type(p["type"])) for p in val["params"]]
                have_ret = val.get("returns")
                # THE RETURN TYPE IS PART OF THE SIGNATURE A CONSUMER BUILDS AGAINST. Compared
                # only when BOTH sides declare one: a defun with no return annotation records
                # `returns: null` plus a `returnsNote`, and treating that as a mismatch would
                # make this noisy on exactly the entries that say "shape unknown" honestly.
                ret_drift = (src_ret is not None and have_ret is not None
                             and _norm_type(src_ret) != _norm_type(have_ret))
                if src_params != have or ret_drift:
                    drift.append((bucket, key, src_params, have, src_ret, have_ret))
        # A DEPLOY THAT IS OWED AND NAMED IS NOT THE SAME FINDING AS ONE NOBODY NOTICED, and
        # until 2026-11-24 this check could not tell them apart. The comment above states the
        # two causes -- "the artefact is stale (regenerate) or the sources have diverged from
        # the chain (a deploy is owed)" -- and then treats both as fatal.
        #
        # THAT MAKES THE GATE UNGREENABLE FOR A WHOLE CLASS OF ROUND. PureV39 CHANGES the
        # signature of a live entrypoint (`AQP-DSA|C_DefineDelegationVault` gains
        # `multiplet-family-id`). The registry is built from the CHAIN and must keep saying five
        # parameters, because that is what consumers may call today; the sources say six, because
        # that is what the round will deploy. Both are correct. Regenerating would be the ONE
        # thing that is actually dangerous: OuronetUI builds its calls FROM this artefact, so a
        # six-parameter entry against a five-parameter chain is precisely the slid-slot failure
        # the comment above records ("the argument is integer but the expected type is string").
        #
        # PureV38 never hit this because it only ADDED entrypoints; a name the chain lacks is
        # skipped as repo-only. Changing an existing one is the first time the two authorities can
        # legitimately disagree.
        #
        # SO THE DRIFT IS ACCEPTED ONLY WHEN A PENDING ROUND EXPLAINS IT -- the module that owns
        # the entrypoint is emitted by the highest-numbered unsealed `Deploy/PureV<n>/`, and that
        # round declares the function. `active_round()` already encodes "pending" correctly,
        # including the seal that stops a shipped round from excusing drift forever, so it is
        # REUSED rather than re-derived; a second notion of which round is pending is a second
        # thing to drift. Anything the pending round does NOT ship stays fatal, which is the
        # original check intact for the case it was written for.
        pending, declared = None, {}
        try:
            import importlib.util as _ilu
            _sp = _ilu.spec_from_file_location(
                "_li", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                    "_liveinterfaces.py"))
            _li = _ilu.module_from_spec(_sp)
            _sp.loader.exec_module(_li)
            pending = _li.active_round()
            # AND THE SEAL MUST BE HONOURED, which the first version of this did not -- caught by
            # its own negative test: with PureV39 moved aside, `active_round()` returned the
            # SEALED PureV38 and cheerfully excused the drift. `active_round()` only picks the
            # highest-numbered folder; the seal is tested by `_liveinterfaces.check()`, not by it.
            # A sealed round has already shipped, so it cannot owe a deploy, and letting it
            # excuse drift would make this waiver permanent -- the precise failure
            # `_liveinterfaces`' own docstring warns about ("the state is INDISTINGUISHABLE from
            # the defect this tool exists to catch").
            #
            # A VOID SEAL COUNTS AS PENDING, same as there: if the folder's bytes no longer match
            # the fingerprint that reached mainnet, whatever is in it has never been near the
            # chain and is owed a deploy again.
            if pending:
                sealpath = os.path.join(pending, _li.SEAL)
                sealed = False
                if os.path.exists(sealpath):
                    _s = json.load(io.open(sealpath, encoding="utf8"))
                    sealed = _s.get("fingerprint") == _li.round_fingerprint(pending)
                if sealed:
                    pending = None
                else:
                    declared = _li.round_contents(pending)[2]
        except Exception as exc:                                    # pragma: no cover
            # LOUD, NOT SILENT. If this import ever breaks, every drift must stay fatal rather
            # than be waved through by an empty `declared` map.
            print(f"registry: could not consult the pending round ({exc}) -- "
                  f"treating every signature drift as fatal")
        def _explained(key):
            mod, fn = key.split(".", 1)
            return fn in declared.get(mod, set())
        unexplained = [d for d in drift if not _explained(d[1])]
        if drift:
            label = (f" ({os.path.basename(pending)} is pending and ships them)"
                     if pending and not unexplained else "")
            print(f"registry: {len(drift)} signature(s) differ from the Pact sources -- the "
                  f"artefact is stale (run --probe) or the sources are undeployed{label}")
            for bucket, key, src, have, src_ret, have_ret in drift[:10]:
                mark = "" if _explained(key) else "   <-- NOT shipped by any pending round"
                print(f"    [{bucket}] {key}{mark}")
                print(f"        sources : {[n for n, _ in src]}"
                      + (f"  -> {src_ret}" if src_ret else ""))
                print(f"        registry: {[n for n, _ in have]}"
                      + (f"  -> {have_ret}" if have_ret else ""))
        if unexplained:
            return 1
        if drift:
            print(f"registry: all {len(drift)} drifted signature(s) are carried by "
                  f"{os.path.basename(pending)} -- a deploy is owed, not a defect. "
                  f"Re-probe after sending it.")
        # every entry must SAY how it executes. A missing `execution` is not a neutral
        # omission: a consumer reading the registry to decide whether to run a preflight will
        # read absence as "direct" and skip a read the call cannot work without.
        noexec = [k for k, v in doc["entrypoints"].items() if "execution" not in v]
        if noexec:
            print(f"registry: {len(noexec)} entrypoint(s) carry no execution mode")
            for k in noexec[:10]:
                print(f"    {k}")
            return 1
        vague = [k for k, v in doc["entrypoints"].items()
                 if v["execution"].get("preflightUnresolved")]
        if vague:
            print(f"registry: {len(vague)} indirect entrypoint(s) ship with an UNRESOLVED "
                  f"preflight -- name the read or the entry cannot be acted on")
            for k in vague[:10]:
                print(f"    {k} ({doc['entrypoints'][k]['execution']['mode']})")
            return 1
        # A `preferInstead` pointer is an INSTRUCTION to call something else. If the twin was
        # renamed or its shape drifted, the pointer sends a consumer at a function that does not
        # exist or takes different arguments -- strictly worse than no pointer at all. So the
        # twin must exist AND still carry an identical parameter list.
        broken = []
        for k, v in doc["entrypoints"].items():
            alt = v["execution"].get("preferInstead")
            if not alt:
                continue
            if alt not in doc["entrypoints"]:
                broken.append(f"{k} -> {alt} (no such entrypoint)")
            elif doc["entrypoints"][alt]["params"] != v["params"]:
                broken.append(f"{k} -> {alt} (parameter lists have diverged)")
        if broken:
            print(f"registry: {len(broken)} preferInstead pointer(s) are broken")
            for b in broken[:10]:
                print(f"    {b}")
            return 1

        # PARTITION CLAIMS ARE CHECKED AGAINST THE SIGNATURE. The SEMANTIC half -- "cutting this
        # list really is equivalent" -- cannot be checked by a tool; it is a human reading, and
        # that is why it lives in the authored sidecar. The SHAPE half can be, and is: an axis
        # that is not a parameter, or is not a list, is a typo that would make a consumer slice
        # something that does not exist. Partial mechanical verification of a human declaration
        # is the best available, and far better than none.
        #
        # ORPHANS ARE FATAL, and that rule is borrowed rather than invented: _patronslots.py
        # carried five registry entries that had OUTLIVED THEIR SITES, and because a vanished
        # site is simply skipped by a scan, they were never consulted again while the tool went on
        # reporting success. An entry here with no entrypoint is a standing permission to split
        # bound to a name -- and the next function to take that name inherits it.
        # THE CLOSED KEY SET for an authored partition block. Mirrors `PartitionMeta` in
        # @ouronet/papyrus, which is what consumers read these through; the advisory check at the
        # end of this function reports a key present here and missing there.
        #
        # `inner` is a nested { axis, lockstep, note } for an operation with two valid axes where
        # only the outer one is declared -- see DPTF|C_MultiBulkTransfer's own reason.
        PARTITION_KEYS = {
            "kind", "shape", "axis", "lockstep", "groupBy", "inner", "rounds",
            "via", "progress", "steps", "reason",
        }
        pbad = []
        authored_part = {}
        if os.path.exists(AUTHORED):
            authored_part = json.load(io.open(AUTHORED, encoding="utf8")).get("partition", {})
        for key, blk in sorted(authored_part.items()):
            if key not in doc["entrypoints"]:
                pbad.append(f"{key}: ORPHAN -- no such entrypoint (drop the entry or fix the key)")
                continue
            types = {p["name"]: p["type"] for p in doc["entrypoints"][key]["params"]}

            # EVERY KEY MUST BE ONE THIS CHECKER KNOWS, and that is the general form of a defect
            # found on 2026-10-29 rather than a tidiness rule.
            #
            # Everything below validates the VALUE of a key it expects. Nothing rejected a key it
            # did not -- so `groupBYY: "beneficiary-ids"` would pass every assertion in this
            # function and carry no constraint at all, and a field added here would reach the
            # artefact with no consumer obliged to notice. Both happened in the weaker form:
            # `groupBy` was authored, validated, published, and ABSENT from the `PartitionMeta`
            # interface every TypeScript consumer reads it through, so a splitter written from
            # that type would have cut exactly where the vacate is unsound.
            #
            # A closed key set makes adding a field a DELIBERATE two-sided act: declare it here,
            # and the advisory cross-repo check below reports it until the consumer type declares
            # it too.
            unknown = sorted(set(blk) - PARTITION_KEYS)
            if unknown:
                pbad.append(f"{key}: unknown partition key(s) {unknown} -- a key this checker "
                            f"does not know is validated by nothing and constrains nothing. Add "
                            f"it to PARTITION_KEYS (and to `PartitionMeta` in @ouronet/papyrus) "
                            f"or fix the spelling")
                continue

            kind = blk.get("kind")
            if kind not in ("list", "cursor", "architectural"):
                pbad.append(f"{key}: kind is {kind!r}, not 'list', 'cursor' or 'architectural'")
                continue

            # A CURSOR ROUTE: the work is list-SHAPED but the list lives in chain STATE, not in
            # the signature, so a client has nothing to cut. The scalable expression is a pager
            # that advances stored progress -- unbounded in calls, and STRICTLY SEQUENTIAL,
            # because two of them race the cursor. Declaring one of these as `list` would invite
            # a client to slice an argument that does not exist; declaring it `architectural`
            # would cap an unbounded workload at a defpact's fixed step count.
            if kind == "cursor":
                via = blk.get("via")
                if via not in doc["entrypoints"]:
                    pbad.append(f"{key}: cursor via {via!r} is not an entrypoint")
                else:
                    vex = doc["entrypoints"][via]["execution"]
                    if vex.get("mode") != "indirect-sequential":
                        pbad.append(f"{key}: cursor via {via} is mode {vex.get('mode')!r}, not "
                                    f"'indirect-sequential' -- it is not a pager")
                    if vex.get("shape") != "cursor pager":
                        pbad.append(f"{key}: cursor via {via} has shape {vex.get('shape')!r}, "
                                    f"not 'cursor pager'")
                    want = list(blk.get("progress") or [])
                    have = list(vex.get("preflight") or [])
                    if want != have:
                        pbad.append(f"{key}: cursor progress {want} does not match {via}'s own "
                                    f"preflight {have} -- the completion signal must be the "
                                    f"pager's, or a client cannot know when to stop")
                for forbidden in ("axis", "lockstep", "inner", "shape", "rounds"):
                    if blk.get(forbidden) is not None:
                        pbad.append(f"{key}: cursor route must not carry {forbidden!r} -- there "
                                    f"is no list argument to describe")
                if not blk.get("reason"):
                    pbad.append(f"{key}: no 'reason'")
                continue

            # AN ARCHITECTURAL ROUTE is DERIVED by inverting a defpact's `preferInstead`, so a
            # hand-authored one is a sign the derivation was bypassed. Checked anyway, because
            # the authored layer can still write one.
            if kind == "architectural":
                via = blk.get("via")
                if via not in doc["entrypoints"]:
                    pbad.append(f"{key}: architectural via {via!r} is not an entrypoint")
                else:
                    vex = doc["entrypoints"][via]["execution"]
                    if vex.get("mode") != "defpact":
                        pbad.append(f"{key}: architectural via {via} is mode "
                                    f"{vex.get('mode')!r}, not 'defpact' -- an ordered "
                                    f"decomposition can only be a defpact")
                    if vex.get("preferInstead") != key:
                        pbad.append(f"{key}: architectural via {via} does not point BACK here "
                                    f"({vex.get('preferInstead')!r}) -- the inversion is broken")
                    if blk.get("steps") != vex.get("steps"):
                        pbad.append(f"{key}: architectural steps {blk.get('steps')!r} disagrees "
                                    f"with {via}'s {vex.get('steps')!r}")
                for forbidden in ("axis", "lockstep", "inner", "shape", "rounds"):
                    if blk.get(forbidden) is not None:
                        pbad.append(f"{key}: architectural route must not carry {forbidden!r}")
                if not blk.get("reason"):
                    pbad.append(f"{key}: no 'reason'")
                continue

            # --- kind == "list" from here: the axis rules that already existed ---------------
            shape = blk.get("shape")
            axis = blk.get("axis")
            if shape not in ("partition", "reduction"):
                pbad.append(f"{key}: shape is {shape!r}, not 'partition' or 'reduction'")
            if axis not in types:
                pbad.append(f"{key}: axis {axis!r} is not a parameter of this entrypoint")
            elif not types[axis].startswith("["):
                pbad.append(f"{key}: axis {axis!r} is {types[axis]}, not a list -- nothing to cut")
            for comp in blk.get("lockstep", []):
                if comp == axis:
                    pbad.append(f"{key}: lockstep repeats the axis {axis!r}")
                elif comp not in types:
                    pbad.append(f"{key}: lockstep {comp!r} is not a parameter of this entrypoint")
                elif not types[comp].startswith("["):
                    pbad.append(f"{key}: lockstep {comp!r} is {types[comp]}, not a list")
            # A GROUP BOUNDARY. Some list splits are safe only if a given key's legs stay
            # TOGETHER in one transaction. The AQP vacate slices are the case: their
            # per-beneficiary unwind is UNGATED and is fed that slice's partial sum, so two of
            # its six legs are delta-based and add up correctly while the other four -- bank,
            # anchor-refresh, book, checkpoint -- would run once per slice instead of once per
            # beneficiary. The sibling DRAIN path gates that same triple behind
            # `UR_AQP|UserUnn == 0` precisely so it fires once; vacate does not, which is what
            # tells you its design assumes a beneficiary never spans two slices.
            #
            # So `groupBy` names the parameter whose value must not be split across batches. It
            # must be the axis itself or one of its lockstep companions -- a key that is not
            # positional against the axis cannot define a boundary in it.
            group = blk.get("groupBy")
            if group is not None:
                if group not in types:
                    pbad.append(f"{key}: groupBy {group!r} is not a parameter of this entrypoint")
                elif not types[group].startswith("["):
                    pbad.append(f"{key}: groupBy {group!r} is {types[group]}, not a list -- it "
                                f"cannot define a boundary in the axis")
                elif group != axis and group not in (blk.get("lockstep") or []):
                    pbad.append(f"{key}: groupBy {group!r} is neither the axis nor one of its "
                                f"lockstep companions, so it is not aligned with the axis and "
                                f"cannot say where a cut is allowed")

            # THE SECOND LEVEL. Cutting the outer axis of a multi-bulk transfer yields fewer
            # TOKENS per transaction; it does nothing about one token carrying 1,000 recipients.
            # So `inner` names the outer companions whose PER-ELEMENT arrays are cut as well.
            #
            # The invariant that makes this checkable: every inner name must be a NESTED list
            # (`[[...]]`) and must already be the outer axis or one of its outer companions. That
            # forbids the two levels from describing unrelated parameters, which is the way a
            # hand-written nested declaration would otherwise go wrong -- an inner axis pointing
            # at a list that is not indexed by the outer one cuts along the WRONG DIMENSION, and
            # every resulting transaction would be internally consistent and wrong.
            inner = blk.get("inner")
            if inner is not None:
                outer_names = set([axis] + list(blk.get("lockstep", [])))
                for nm in [inner.get("axis")] + list(inner.get("lockstep", [])):
                    if nm not in types:
                        pbad.append(f"{key}: inner {nm!r} is not a parameter of this entrypoint")
                    elif not types[nm].startswith("[["):
                        pbad.append(f"{key}: inner {nm!r} is {types[nm]}, not a nested list -- "
                                    f"there is no second level to cut")
                    elif nm not in outer_names:
                        pbad.append(f"{key}: inner {nm!r} is not the outer axis nor one of its "
                                    f"lockstep companions, so it is not indexed by the outer "
                                    f"axis and cutting it would cross dimensions")
                if inner.get("axis") in (inner.get("lockstep") or []):
                    pbad.append(f"{key}: inner lockstep repeats the inner axis")
                if not inner.get("note"):
                    pbad.append(f"{key}: inner level carries no 'note'")
                if shape == "reduction":
                    pbad.append(f"{key}: a reduction must not declare an inner level -- its "
                                f"rounds are the second dimension")
            # A reduction MUST say how the next round is formed, because a consumer cannot derive
            # it: the intermediate's identity is assigned on chain. A partition must NOT, because
            # it has exactly one round by definition and a `rounds` note there reads as a promise
            # that something further is required.
            if shape == "reduction" and not blk.get("rounds"):
                pbad.append(f"{key}: reduction carries no 'rounds' note")
            if shape == "partition" and blk.get("rounds"):
                pbad.append(f"{key}: partition carries a 'rounds' note -- it has one round")
            if not blk.get("reason"):
                pbad.append(f"{key}: no 'reason' -- an unexplained split permission is not one")
        # EVERY AUTHORED BLOCK MUST HAVE MERGED, or that entrypoint reads as unclassified to every
        # consumer. Counted per-KEY rather than as a total, because architectural routes are
        # DERIVED from `preferInstead` inversion and are legitimately present without being
        # authored -- an earlier version compared the authored count to the total and reported
        # the derivation itself as drift.
        unmerged = [k for k in sorted(authored_part)
                    if k in doc["entrypoints"]
                    and not doc["entrypoints"][k]["execution"].get("partition")]
        if unmerged:
            pbad.append(f"{len(unmerged)} authored partition block(s) did not merge into the "
                        f"artefact -- regenerate with --probe: {', '.join(unmerged[:4])}")
        # THE PREFLIGHT TABLES GET THE SAME ORPHAN QUESTION, which the loop above asks of the
        # authored blocks (line ~1480) but nothing asked of these -- they live in THIS file
        # rather than in the authored JSON, so no check reached them.
        #
        # ADDED 2026-10-31, after three `LEG_PREFLIGHT` rows were found naming
        # `AQP-POOL|CCp_BatchDrain*`. V18 moved that trio to `AQP-POOL|AAp_BatchDrain*` -- the
        # admin band, which this registry does not index (measured: 387 `C_`, 39 `CC_`, 11
        # `CCp_`, 4 `Cp_`, zero `A`) -- so the rows stopped describing anything the moment the
        # rename landed and went on sitting here looking authoritative.
        #
        # WHAT THE PROBE'S OWN "preflight: clean" LINE DOES NOT COVER, and the distinction is
        # the whole point: it verifies every reader a row CITES exists in deployed code. These
        # rows cited `AQP-VCT.URH_Vacate*PoolLegs`, which all still exist -- so the probe
        # reported clean while the rows themselves pointed at nothing. Checking the value and
        # never the key is how an orphan survives a green run.
        #
        # A dead row is not merely clutter. The next function to take that name inherits a
        # preflight written for different semantics, and an entrypoint told to read the wrong
        # preflight is one a client slices wrongly -- `_patronslots.py`'s lesson, where five
        # registered excuses outlived their sites.
        ep_fns = {k.split(".", 1)[1] for k in doc["entrypoints"] if "." in k}
        t_orphans = sorted({k for t in (LEG_PREFLIGHT, PAGER_PREFLIGHT) for k in t}
                           - ep_fns)
        if t_orphans:
            pbad.append(f"{len(t_orphans)} preflight table row(s) name a function no entrypoint "
                        f"carries (ORPHAN): {', '.join(t_orphans[:4])}")

        # AND EVERY DERIVED ROUTE MUST STILL BE DERIVABLE. A defpact that loses its
        # `preferInstead`, or gains a `architecturalSuperseded` entry, must not leave a stale
        # architectural route behind on its twin -- the same orphan problem as a vanished site.
        sup = {}
        if os.path.exists(AUTHORED):
            sup = json.load(io.open(AUTHORED, encoding="utf8")).get("architecturalSuperseded", {})
        for key, v in sorted(doc["entrypoints"].items()):
            blk = v["execution"].get("partition")
            if not blk or blk.get("kind") != "architectural" or key in authored_part:
                continue
            via = blk.get("via")
            if via in sup:
                pbad.append(f"{key}: derived architectural route via {via}, which is listed as "
                            f"SUPERSEDED -- the route should not exist")
        for dp in sorted(k for k in sup if k != "note"):
            if dp not in doc["entrypoints"]:
                pbad.append(f"architecturalSuperseded: {dp} is not an entrypoint (ORPHAN)")
            elif doc["entrypoints"][dp]["execution"].get("mode") != "defpact":
                pbad.append(f"architecturalSuperseded: {dp} is not a defpact")

        # THE TWO MECHANISMS MUST BE JOINTLY EXHAUSTIVE. Every defpact that names a twin is
        # either DERIVED into an architectural route on that twin, or explicitly SUPERSEDED. A
        # defpact that is neither has been silently forgotten -- and found by negative testing,
        # that is exactly what dropping a supersession entry looked like: the twin already
        # carried an authored `cursor` block, the derivation skipped it (authored always wins),
        # and nothing objected. The record of WHY a defpact is not the route would have
        # evaporated while the behaviour stayed correct by accident, which is the state that
        # rots -- the next person removes the cursor block and the derivation silently makes an
        # unbounded workload architectural again.
        for dp_key, dv in sorted(doc["entrypoints"].items()):
            dex = dv["execution"]
            if dex.get("mode") != "defpact":
                continue
            twin = dex.get("preferInstead")
            if not twin or twin not in doc["entrypoints"]:
                continue
            if dp_key in sup:
                continue
            tblk = doc["entrypoints"][twin]["execution"].get("partition") or {}
            if tblk.get("kind") == "architectural" and tblk.get("via") == dp_key:
                continue
            pbad.append(f"{dp_key}: defpact names twin {twin} but is NEITHER derived into an "
                        f"architectural route there (twin kind is {tblk.get('kind')!r}) NOR "
                        f"listed in architecturalSuperseded -- say which it is")
        if pbad:
            print(f"registry: {len(pbad)} partition claim(s) do not hold")
            for b in pbad[:12]:
                print(f"    {b}")
            return 1

        # PRICED BUT UNPREVIEWABLE -- see PREVIEW_EXEMPT above for why this check exists.
        naked = [k for k, v in doc["entrypoints"].items()
                 if not v.get("preview") and k not in PREVIEW_EXEMPT]

        # A PREVIEW THE PENDING ROUND SHIPS IS A DEPLOY OWED, NOT A GAP -- the same reasoning
        # this file already applies to a drifted SIGNATURE twenty lines up, and for the same
        # reason: the registry is built from the CHAIN, so a reader that exists in the sources
        # and not yet on chain cannot pair here no matter how correct it is.
        #
        # WITHOUT THIS THE ONLY WAY TO SHIP A PREVIEW WAS A HAND-WRITTEN WAIVER. That is the
        # trap HOW-DEPLOY-ROUNDS-WORK.md names -- "an exemption written for a transient
        # condition outlives it and becomes a standing excuse bound to a (file, function)
        # pair" -- and PREVIEW_EXEMPT's own comments record it happening: three PureV38 entries
        # sat for four rounds, and one pair of entries covered for a REAL gap because the
        # waiver and the defect looked identical from here.
        #
        # THIS CANNOT OUTLIVE ITS CAUSE, which is the whole difference. The evidence is the
        # round's OWN EMITTED FILES, read by `_liveinterfaces.round_contents` -- frozen when
        # the round was cut. Once the round ships and is sealed, `active_round()` returns
        # nothing, the tolerance evaporates, and a preview that never actually landed is a
        # failure again on the next run.
        if naked:
            declared_names, pending_round = set(), None
            try:
                import importlib.util as _ilu2
                _sp2 = _ilu2.spec_from_file_location(
                    "_li2", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                         "_liveinterfaces.py"))
                _li2 = _ilu2.module_from_spec(_sp2)
                _sp2.loader.exec_module(_li2)
                pending_round = _li2.active_round()
                if pending_round:
                    sealpath2 = os.path.join(pending_round, _li2.SEAL)
                    sealed2 = False
                    if os.path.exists(sealpath2):
                        _s2 = json.load(io.open(sealpath2, encoding="utf8"))
                        sealed2 = _s2.get("fingerprint") == _li2.round_fingerprint(pending_round)
                    if sealed2:
                        pending_round = None
                    else:
                        for _names in _li2.round_contents(pending_round)[2].values():
                            declared_names |= _names
            except Exception as exc:                                # pragma: no cover
                # LOUD, NOT SILENT -- same discipline as the signature check: if this breaks,
                # every naked entrypoint must stay fatal rather than be quietly excused.
                print(f"registry: could not consult the pending round ({exc}) -- "
                      f"every previewless entrypoint stays fatal")
            owed = []
            for k in list(naked):
                fn = k.split(".", 1)[1]
                m2 = re.match(r'^([A-Za-z0-9|_-]+)\|C{1,2}p?_(.+)$', fn)
                if m2 and f"INFO_{m2.group(1)}|{m2.group(2)}" in declared_names:
                    naked.remove(k); owed.append(k)
            if owed:
                print(f"registry: {len(owed)} previewless entrypoint(s) GET their preview from "
                      f"{os.path.basename(pending_round)} -- a deploy is owed, not a gap")
                for k in owed:
                    fn = k.split(".", 1)[1]
                    m2 = re.match(r'^([A-Za-z0-9|_-]+)\|C{1,2}p?_(.+)$', fn)
                    print(f"    {k}  <- INFO_{m2.group(1)}|{m2.group(2)}")
        if naked:
            print(f"registry: {len(naked)} entrypoint(s) have NO cost preview and no exemption -- "
                  f"a client cannot show their price before the user signs")
            for k in naked[:10]:
                print(f"    {k}")
            print("    Write the INFO_ reader, or add a reasoned PREVIEW_EXEMPT entry.")
            return 1
        stale_ex = [k for k in PREVIEW_EXEMPT
                    if k not in doc["entrypoints"] or doc["entrypoints"][k].get("preview")]
        for k in stale_ex:
            print(f"registry: PREVIEW_EXEMPT stale -- {k} now pairs (or is gone); drop the entry")
        if stale_ex:
            return 1

        # GHOST COVERAGE. Every entrypoint carries an example call, and a parameter with no
        # ghost is listed rather than filled -- so a regression here shows up as a count, not
        # as a plausible-looking wrong example that someone copies.
        noghost = [k for k, v in doc["entrypoints"].items() if "ghost" not in v]
        gaps = sum(len(v.get("ghost", {}).get("unresolved", []))
                   for v in doc["entrypoints"].values())
        if noghost:
            print(f"registry: {len(noghost)} entrypoint(s) carry no ghost example")
            for k in noghost[:10]:
                print(f"    {k}")
            return 1
        slots = sum(len(v["params"]) for v in doc["entrypoints"].values())
        print(f"registry: ghosts -- {slots - gaps}/{slots} parameter slots have an example"
              + (f", {gaps} unresolved" if gaps else " (complete)"))

        modes = {}
        for v in doc["entrypoints"].values():
            modes[v["execution"]["mode"]] = modes.get(v["execution"]["mode"], 0) + 1
        print("registry: execution -- " + ", ".join(
            f"{n} {m}" for m, n in sorted(modes.items(), key=lambda kv: -kv[1])))
        # WHEN THE SNAPSHOT WAS LAST CONFIRMED AGAINST THE CHAIN -- a date, not a verdict.
        #
        # Everything above is INTERNAL consistency: the file agrees with itself. What it cannot
        # tell you is whether the modules it was read from have since been redeployed, and both
        # existing guards on this artefact (_pkgsync.py here, sync-registry.mjs in the package)
        # compare it to a COPY of itself rather than to the chain. So a stale snapshot passes
        # every check while OuronetUI's 409 execution specs, ouronet-core's builder-arity test
        # and every ghost value agree with each other about the wrong surface.
        #
        # `_registrylive.py` asks the chain -- one describe-module per module, and a Pact module
        # hash changes on any redeploy, so twelve calls is a complete answer. It needs the
        # network, which this check deliberately does not, so all that can be printed here is the
        # date of its last clean run. An absent sidecar is a note, not a failure: the tool is
        # newer than the artefact and a missing date is not evidence of drift.
        live = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.livecheck.json")
        if os.path.exists(live):
            rec = json.load(io.open(live, encoding="utf8"))
            same = rec.get("surfaceHash") == doc["surfaceHash"]
            print(f"registry: last confirmed against mainnet {rec.get('verifiedAt')} "
                  f"({len(rec.get('moduleHashes', {}))} module hashes"
                  + ("" if same else f", but for surface {rec.get('surfaceHash')} -- the artefact "
                                     f"has been regenerated since; rerun _registrylive.py")
                  + ")")
        else:
            print("registry: never confirmed against mainnet -- run "
                  "`python3 REPL/tools/_registrylive.py --record`")
        print(f"registry: clean -- {len(doc['entrypoints'])} entrypoints, "
              f"{len(doc['previews'])} previews, surface {doc['surfaceHash']} "
              f"({doc['generatedFrom']})")
        return 0
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main())
