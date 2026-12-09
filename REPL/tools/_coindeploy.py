#!/usr/bin/env python3
"""_coindeploy.py -- emit the `coin` upgrade transaction, and keep it honest.

    python3 REPL/tools/_coindeploy.py --write    regenerate the artefact
    python3 REPL/tools/_coindeploy.py --check    offline; fatal inside _gate.py

WHAT IT EMITS. `Deploy/PureV69/02_ALLCHAINS_coin.pact` = header + `00_StoaSandbox/coin.pact` VERBATIM +
the vault counter repair as a TOP-LEVEL expression. One transaction, sent to all ten chains.

WHY THE ARTEFACT IS GENERATED RATHER THAN HAND-WRITTEN. It was hand-assembled until 2026-11-09,
which made it the only file in `Deploy/` that nothing diffed against its source -- exactly the gap
`_deploybundle.py --check` was added to close for every other deploy file. A hand-copied module
body drifts the first time someone edits `coin.pact` and forgets, and the symptom is not an error:
it is shipping a module that is not the one the 32,000 gate assertions ran against.

WHY THE REPAIR IS NOT A FUNCTION ON THE MODULE (owner ruling, 2026-11-09). It runs ONCE. A
deployed Pact module can never have a definition removed, so a one-shot migration kept inside
`coin` would be permanent dead surface on all ten chains, forever. It therefore ships as a
top-level `let` in this transaction instead.

THAT IS ONLY SAFE BECAUSE OF THREE MEASURED FACTS, each of which was checked rather than assumed:

  1] A TOP-LEVEL EXPRESSION IN THE UPGRADE TRANSACTION HOLDS MODULE ADMIN. Defining the module
     evaluates its governance, which grants admin for the rest of the transaction -- so `keys` and
     `update` on the module's own tables succeed from outside it. Without that this design is
     impossible, not merely inelegant.

  2] EVERY VAULT READER ENFORCES `UEV_ChainZero`, so the chain-id test must come FIRST and the
     readers must sit inside the else branch. The UrStoa vault is chain-0 only (`USV` is written
     by `XM_InitialiseUrStoaVault`, reachable only from `A_InitialiseStoaChain`, which opens with
     `(UEV_ChainZero)`), so chains 1-9 have the TABLE and NO ROW. An `update ... USV` there fails
     with "row not found", and because the repair rides INSIDE the upgrade transaction that
     failure would take the MODULE UPGRADE DOWN WITH IT on nine chains -- leaving the network
     split across two coin versions with cross-chain broken. A worse outage than the one this
     file exists to prevent.

  3] THE MODULE HASH IS COMPUTED OVER THE `(module ...)` FORM, NOT THE TRANSACTION. Appending
     this block changes no hash, so an identical file yields an identical `describe-module` hash
     on all ten chains, which is what cross-chain transfers require.

AND IT IS GATE-TESTED, which a deploy file normally is not. `REPL/CANARY-coin-upgrade.repl` loads
THIS ARTEFACT as the upgrade -- not `coin.pact` -- so the shipped repair block executes inside the
gate, against a vault row written by the PRE-UPGRADE module. That is the one state no ordinary
fixture can build (every other suite loads the current module first, and `insert` always supplies
every field, so a fresh row can never be missing one). Moving the repair out of the module without
moving the tests onto the artefact would have turned 9 assertions into untested code that runs
once, with admin rights, on ten chains.
"""
import io, os, re, sys, textwrap

ROOT     = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
COIN     = os.path.join(ROOT, "00_StoaSandbox", "coin.pact")
ROUND    = os.path.join(ROOT, "Deploy", "PureV69")
#
# ── ONE ROUND, NUMBERED FROM 01, WITH THE CHAIN SCOPE IN THE FILENAME ───────────────────────
#
# Owner, 2026-12-09: "we make everything in v69 pipeline with consecutive pact files, numbered
# from 01 consecutively, and they should have in their name all chain or only chain 0 or
# something. then we'd know."
#
#   01_ALLCHAINS_interfaces.pact            StoaChainIdsV1 + UnityMakerV2
#   02_ALLCHAINS_coin.pact                  coin: vault repair + the mint authority
#   03_ALLCHAINS_unity.pact                 UNITY: XE_MintBlock, the live chain-set read
#   04_ALLCHAINS_MANUAL_register-unity-mint.pact
#   05_ALLCHAINS_coin-coinbase-mint.pact    THE IRREVERSIBLE ONE
#   06_CHAIN0_o-ui-two.pact                 the dot-pin closure
#
# THE SCOPE IS IN THE NAME BECAUSE GETTING IT WRONG IS SILENT. `coin` and UNITY are on all ten
# chains; `O-UI-TWO` is `ouronet-ns` and chain 0 only. Sending a chain-0 file to chain 7 fails
# loudly, but MISSING a chain is the dangerous direction -- that chain keeps running the old
# module and nothing reports it. A filename that states the scope is read every time the file is
# sent; a line in a card is read once.
#
# THERE WAS A PureV70 AND IT IS FOLDED IN HERE. Splitting the coinbase mint into its own round
# did not make it safer -- the safety comes from the ORDER and from 04 being confirmed on all ten
# chains first, both of which are properties of this list rather than of how many folders it
# spans. One pipeline, one card, one numbering.
#
# AND FOLDING IT IN FOUND A REAL BUG. `coin` is now deployed TWICE in one round -- 02 and 05 --
# and `O-UI-TWO` DOT-CALLS coin, so its dependency closure carries coin's HASH. Reshipped after
# 02 it would be re-pinned to the INTERMEDIATE coin, and then 05 would supersede that hash and
# leave it aborting with `hash not blessed` again. A dot-pinned caller must be reshipped after
# the LAST deploy of what it pins, so the closure moved from the middle of the round to the end.
# As two separate rounds that ordering was invisible; the renumbering is what exposed it.
IFACE_OUT      = os.path.join(ROUND, "01_ALLCHAINS_interfaces.pact")
ARTEFACT       = os.path.join(ROUND, "02_ALLCHAINS_coin.pact")
UNITY_OUT      = os.path.join(ROUND, "03_ALLCHAINS_unity.pact")
COIN_UNITY_OUT = os.path.join(ROUND, "05_ALLCHAINS_coin-coinbase-mint.pact")
UNITY_SRC   = os.path.join(ROOT, "0_Stoa", "unity", "01_UNITY.pact")
UNITY_IFACE = os.path.join(ROOT, "0_Stoa", "unity", "0_Interfaces", "01_UnityMakerV2.pact")
CHAINIDS_IFACE = os.path.join(ROOT, "0_Stoa", "unity", "0_Interfaces",
                              "06_StoaChainIdsV1.pact")
CLOSURE_FIRST_INDEX = 6

# ---------------------------------------------------------------------------
# THE DOT-PIN CLOSURE OF A COIN UPGRADE -- the second half of the round.
#
# A cross-module call written `(coin.fn ...)` inside a module body resolves at the CALLER's
# deploy time: Pact records coin's dependency closure, CARRYING COIN'S HASH, inside the caller's
# own module data. Redeploy `coin` and the caller goes on executing its pinned copy. The moment
# that copy touches coin's OWN TABLES, Pact requires the superseded hash to be `bless`ed --
# `coin.pact` contains ZERO `bless` forms (checked, not assumed) -- and the transaction aborts:
#
#     Execution aborted, hash not blessed for module: coin
#
# This is the failure that took `AQP-FVT|CC_Collect` down on mainnet with PureV42, applied to
# `coin` instead of `RPS`. See `OuronetInformational/HOW-DEPLOY-ROUNDS-WORK.md` 2b.
#
# TWO SEVERITIES, AND ONLY ONE SHIPS. The abort needs a DB touch:
#   `aborts` -- the pinned copy reads or writes a coin table. MUST redeploy in THIS round.
#   `pure`   -- the pinned function touches no table, so nothing aborts and the caller keeps
#               running the OLD code silently. Harmless only while that code is unchanged, so
#               each entry records what it depends on.
#
# DERIVED, NOT REMEMBERED: `--closure` re-scans every `.pact` under the trees below for an
# in-module `(coin.fn` call, with comments and strings stripped by the shared `_authsurface`
# parser. An UNREGISTERED caller is fatal; a registered caller whose call site has disappeared is
# an ORPHAN and also fatal -- `_patronslots.py` carried five entries that had outlived their
# sites, and a written excuse bound to a path is inherited by whatever reuses it.
COIN_DOT_CALLERS = {
    # path -> (module, severity, why)
    "2_CITIZEN/Stage_Z/AppReads/OuronetUI/02_O-UI-TWO.pact": (
        "O-UI-TWO", "aborts",
        "URC_UrStoa dot-calls `coin.URC_URV|ClaimableRewards` and `coin.UR_URV|UserSupply`, both "
        "of which READ `URV|UrStoaVault*`. VERIFIED LIVE 2026-12-09: the reader answers today "
        "with vault-stoa-supply 116910.44, so its pin is the CURRENT coin hash and this upgrade "
        "breaks it. It is also semantically stale -- `URC_URV|ClaimableRewards` loses the "
        "last-claimant branch in this round, so a pinned copy would quote the whole vault."),
    "1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact": (
        "DALOS", "pure",
        "one call, `coin.UC_MinimumGasPriceANU`: `chain-data` plus four defconsts, NO table "
        "read, so the pin cannot abort. This round does not touch that function or its "
        "constants, so the inlined copy is byte-identical in behaviour. It WOULD go stale if "
        "GENESIS-TIME / GAS-PRICE-INTERVAL / GENESIS-MIN-GAS-PRICE / MAX-GAS-PRICE ever moved."),
    # ---- stoa-ns.stoic-xchain: THREE SOURCE FILES, ONE MODULE, AND NOTHING IS BROKEN ----
    #
    # CORRECTED 2026-12-09 after the owner said plainly that this module "exists from the Genesis
    # and is working fine." He is right, and the first version of these entries was wrong twice.
    #
    # WRONG #1 -- "V2/V3 are NOT LIVE, so they cannot hold a pin." `describe-module
    # stoa-ns.stoic-xchainV2` does say `Cannot find module`, and that is the wrong question:
    # V1/V2/V3 are not three modules, they are three SOURCE VERSIONS of the single module
    # `stoa-ns.stoic-xchain`. Reading a filename as a module name is how a check ends up
    # confidently examining a file nobody deployed.
    #
    # WHICH ONE IS LIVE, MEASURED NOT GUESSED: `stoa-ns.stoic-xchain.GAS-PRICE-BUFFER-ANU` reads
    # `10` on chain, and that defconst is declared ONLY in V3 (V2: 0 occurrences). The base file
    # is 62 lines with ONE function; the live body has six. So V3 is live and the other two are
    # superseded history.
    #
    # WRONG #2 -- "already broken." Nothing is. The function that runs on EVERY cross-chain gas
    # payment is `enforce-at-or-below-current-min-gas-price`, reached through the user guard
    # PERSISTED on both gas accounts, and its only coin call is `coin.UC_MinimumGasPriceANU` --
    # `chain-data` plus four defconsts, NO table read, so there is nothing to abort. Both
    # accounts are live and have been spending: `kadena-xchain-gas` 9.99679491,
    # `stoa-xchain-gas` 999.99635240269.
    #
    # AND THE DEEPER REASON, which is the part worth keeping: a `create-user-guard` serialises as
    # a FUNCTION NAME, not a hash. Read off chain, the stored guard is literally
    #     {"args": [], "fun": "coin.gas-only"}
    # so Pact resolves `coin.gas-only` at ENFORCEMENT time, against whatever coin is current.
    # Persisted user guards are therefore immune to a coin upgrade BY CONSTRUCTION -- which is
    # the owner's "we always run the latest variant of the deployed module" holding at the guard
    # level, not an accident. A pin is a property of compiled MODULE code; it does not reach into
    # a guard that stores a name.
    "00_StoaSandbox/stoa-ns/modules/stoic-xchainV3.pact": (
        "stoa-ns.stoic-xchain", "pure",
        "THE LIVE BODY (proven: GAS-PRICE-BUFFER-ANU=10 on chain, declared only here). Hot path "
        "`enforce-at-or-below-current-min-gas-price` dot-calls only `coin.UC_MinimumGasPriceANU` "
        "-- pure, no table read -- so no abort, and this round changes neither that function nor "
        "its constants. `UDC_XChainGasGuard`'s `coin.gas-only` runs only at guard CREATION; the "
        "persisted guard stores the NAME and resolves live. The two ADMIN functions "
        "(`create-xchain-gas-account`, `update-xchain-gas-account`) dot-call `C_CreateAccount` / "
        "`C_RotateAccount`, which DO write coin's tables and so would abort under a stale pin -- "
        "but both accounts already exist and nothing is pending. If one is ever needed, redeploy "
        "`stoic-xchain` first; it is a 206-line module and the redeploy is cheap."),
    "00_StoaSandbox/stoa-ns/modules/stoic-xchainV2.pact": (
        "stoa-ns.stoic-xchain", "pure",
        "SUPERSEDED SOURCE of the live module, not a module of its own. Kept for history; "
        "nothing on chain was compiled from it, so it holds no pin."),
    # `0_Stoa/unity/01_UNITY.pact` WAS REGISTERED HERE and the entry is GONE, dropped by this
    # tool's own orphan check on 2026-12-09. UNITY referenced `coin.VALID_CHAIN_IDS` -- a
    # cross-module CONSTANT, inlined at UNITY's deploy, so it carried a frozen copy of the chain
    # count. `stoa-ns.StoaChainIdsV1` replaced it with a MODREF read that dispatches at call
    # time, and UNITY now contains ZERO references to `coin`. Nothing to register.
    #
    # THIS IS WHAT THE ORPHAN CHECK IS FOR. The entry became a written excuse for a site that no
    # longer existed, and the next thing to reuse that path would have inherited it -- the
    # `_patronslots.py` failure, where five entries outlived their sites and the tool went on
    # reporting that every slot was accounted for.
    "0_Stoa/genesis/stoa-genesis-5.pact": (
        "(genesis transaction)", "const",
        "NOT A DEPLOYABLE MODULE -- a historical genesis transaction payload kept as an ordering "
        "reference (CLAUDE.md: `0_Stoa/genesis/`). It was executed once at genesis and is never "
        "sent again, so nothing in it can hold a pin against a future coin."),
    "00_StoaSandbox/stoa-ns/modules/stoic-xchain.pact": (
        "stoa-ns.stoic-xchain", "pure",
        "SUPERSEDED SOURCE -- the original genesis body, 62 lines and one function. Its "
        "`enforce-below-or-at-gas-price` froze the ceiling at guard-creation time, which is the "
        "defect V3's argument-free reader exists to fix. Holds no pin."),
}
#
# TWO GAPS IN THIS SCAN, BOTH FOUND BY IT MISSING SOMETHING -- 2026-12-09.
#
# THE TREE. The first version listed `1_SOVEREIGN, 2_CITIZEN, 00_StoaSandbox, 0_Sample` and so
# could not see `0_Stoa/`, which is where `UNITY` lives -- the module `coin`'s coinbase is about
# to call every block. A hardcoded directory list cannot report its own incompleteness; this one
# is now the full set of trees holding deployable `.pact` sources.
#
# THE SHAPE. It matched only `(coin.fn` -- a CALL. `UNITY` does not call `coin`; it references
# `coin.VALID_CHAIN_IDS`, a CONSTANT, with no opening paren in front of it. MEASURED with a
# two-module experiment: a callee's `defconst` grown from 2 entries to 4 left the untouched
# caller still returning 2. A cross-module constant is resolved at the CALLER's deploy and the
# VALUE IS INLINED, exactly like a dot call -- minus the abort, because reading a constant
# touches no table.
#
# So there are now THREE severities, not two:
#   `aborts` -- a dot CALL whose callee reads or writes a coin table. Redeploy in THIS round.
#   `pure`   -- a dot CALL touching no table. Stale logic, never an abort.
#   `const`  -- a constant REFERENCE. Never aborts; holds a frozen COPY of the value, so the
#               caller must be redeployed whenever that constant's value changes -- not on every
#               coin upgrade.
SCAN_TREES = ("1_SOVEREIGN", "2_CITIZEN", "00_StoaSandbox", "0_Sample", "0_Stoa")

HEADER = r''';; ═══════════════════════════════════════════════════════════════════════════
;;  StoaChain — coin contract upgrade  ·  ONE ATOMIC TRANSACTION
;;  Send this SAME FILE to ALL TEN CHAINS (0-9), as a single transaction each.
;;
;;  GENERATED by `python3 REPL/tools/_coindeploy.py --write`. Do not hand-edit:
;;  the module body below is `00_StoaSandbox/coin.pact` verbatim, and `--check`
;;  is fatal in the gate, so an edit here is reverted rather than shipped.
;;
;;  *** THE MODULE UPGRADE AND THE VAULT REPAIR ARE ONE TRANSACTION. ***
;;  *** SPLITTING THEM HALTED STOACHAIN ON 2026-11-09 AND COST A ROLLBACK. ***
;;
;;  WHY. The upgrade adds `dormant-claim-count` to UrStoaVaultSchema, and chain
;;  0's `coinbase` injects the UrStoa emission through `XI_URV|Inject`, which
;;  restores the claimant count and therefore READS that field. The USV row
;;  predates it, and NOTHING defaults an absent COLUMN: `with-default-read`
;;  defaults an absent ROW, and `try` does not catch the failure either — both
;;  measured, `REPL/modules/S1-UNCLAIMED.repl` <<TX-S1-COL>>. Sent as two
;;  transactions, the upgrade lands, every subsequent coinbase aborts, chain 0
;;  stops producing blocks, and the braid freezes behind it — at which point the
;;  repair can no longer be submitted AT ALL, because a transaction needs a
;;  block and a block needs the coinbase.
;;
;;  TWO INDEPENDENT DEFENCES, because one was not enough:
;;    1] `UR_URV|VaultDormantCount` reads the row as an OBJECT and tests
;;       `contains` before `at`, so a missing column reads 0 instead of
;;       aborting. A read on the COINBASE PATH has no error tolerance
;;       whatsoever and must be the most defensive read in the contract.
;;    2] the repair runs in THIS transaction, so the column exists from the
;;       first block the new module is live.
;;
;;  THE REPAIR IS A TOP-LEVEL BLOCK, NOT A MODULE FUNCTION (owner ruling,
;;  2026-11-09). It runs once, and a deployed Pact module can never have a
;;  definition removed — a one-shot migration kept inside `coin` would be
;;  permanent dead surface on all ten chains, forever. It works because
;;  defining the module evaluates its governance, which grants MODULE ADMIN for
;;  the rest of the transaction, so `keys` and `update` on the vault tables
;;  succeed from outside the module.
;;
;;  ALL TEN CHAINS, SIMULTANEOUSLY. The module hash is computed over the MODULE,
;;  not the enclosing transaction, so appending the repair does NOT change it —
;;  an identical file gives an identical hash on every chain, which is what
;;  cross-chain transfers require. The repair is a NO-OP off chain 0 (the vault
;;  exists only there; every vault reader enforces `UEV_ChainZero`). It must
;;  no-op rather than abort, or it would take the module upgrade down with it on
;;  nine chains.
;;
;;  WHAT THE REPAIR FIXES — more than the missing column, because more than the
;;  column is wrong. Measured on chain 0: six user rows, five holding stake,
;;  five owed something, and a STORED `unclaimed-count` of SIX. The sixth row
;;  holds neither stake nor pending — a decrement that should have fired never
;;  did. All three counters are RECOMPUTED from the user table:
;;      nzs-count           5   (unchanged, recomputed for safety)
;;      unclaimed-count     6 -> 5   (drops the stale orphan)
;;      dormant-claim-count     -> 0   (column created)
;;
;;  BASED ON THE LIVE CHAIN, NOT THE REPO COPY. `(at "code" (describe-module
;;  "coin"))` was fetched and diffed: the live module carried an `@event` on
;;  `BULK_TRANSFER_DETAIL_ANEW` that the repo copy had lost. Shipping the repo
;;  version would have silently removed it.
;;
;;  UPGRADE — `coin` is already deployed everywhere, so NO table is created.
;;  ROOT namespace: deliberately no `(namespace ...)` line.
;;  SIGNING: a STOA master keyset (`stoa_master_one` .. `five`, keys-any).
;; ═══════════════════════════════════════════════════════════════════════════

'''

REPAIR = r''';; ═══════════════════════════════════════════════════════════════════════════
;;  THE REPAIR — part of THIS transaction, and deliberately NOT a module
;;  function: it runs once, and Pact cannot remove a definition from a deployed
;;  module. Idempotent, so a re-sent transaction is harmless -- the counters are
;;  RECOUNTED rather than incremented, and the books/zombie split is RE-DERIVED
;;  from the vault's total holdings rather than from one side of it. That second
;;  half was wrong until 2026-12-09 and is now pinned by a test; see the note on
;;  the `zombie-rewards` line below for what it cost.
;;
;;  THE CHAIN-ID TEST MUST COME FIRST. Every vault reader below enforces
;;  `UEV_ChainZero`, and chains 1-9 have the vault TABLE with NO row — so on
;;  those chains this must return without touching anything. An abort here
;;  would take the module upgrade down with it on nine chains.
;;
;;  `keys` and `update` on `coin`'s own tables work from out here because
;;  defining the module above evaluated its governance, which grants MODULE
;;  ADMIN for the remainder of this transaction.
;;
;;  Verify afterwards with a /local read:  (coin.URC_URV|VaultCounterAudit)
;;  -> "healthy": true, stored-* equal to true-* for all three counters, AND
;;     "books-drift": 0.0 -- the figure the 2026-12-09 dust retirement is about.
;;  Or run:  python3 REPL/tools/_vaultsweep.py
;; ═══════════════════════════════════════════════════════════════════════════
(if (!= (at "chain-id" (chain-data)) "0")
    "No UrStoa vault on this chain -- counter repair not applicable"
    (let*
        (
            (accts:[string] (keys coin.URV|UrStoaVaultUser))
            (rps:decimal (coin.UR_URV|VaultRPS))
            ;;NZS: rows holding stake.
            (staked:[string]
                (filter (lambda (a:string) (> (coin.UR_URV|UserSupply a) 0.0)) accts))
            ;;OWED: rows with a positive claimable -- stored pending PLUS what the
            ;;current index owes them. Computed, not read: `pending-rewards` is only
            ;;materialised at a checkpoint, so it reads 0 for an ordinary staker.
            (owed:[string]
                (filter
                    (lambda (a:string)
                        (> (+ (coin.UR_URV|UserPendingRewards a)
                              (* (- rps (coin.UR_URV|UserLastRps a))
                                 (coin.UR_URV|UserSupply a)))
                           0.0))
                    accts))
            ;;DORMANT: owed but no longer accruing -- the accounts `nzs-count` cannot
            ;;see, which is why resetting the claimant count to `nzs` alone is unsafe.
            (dormant:[string]
                (filter (lambda (a:string) (= (coin.UR_URV|UserSupply a) 0.0)) owed))
            ;;THE EXACT TOTAL OF EVERY CLAIM -- added 2026-12-09 with the dust retirement.
            ;;`URC_AvailableRewards` is UNROUNDED as of this upgrade, so this is what the books
            ;;are supposed to equal from here on.
            (exact:decimal
                (fold (+) 0.0 (map (lambda (a:string) (coin.URC_AvailableRewards a)) accts)))
            ;;WHAT THE BOOKS CURRENTLY CLAIM, read BEFORE the update below replaces it.
            (booked:decimal (coin.UR_URV|VaultSupply))
            ;;AND WHAT IS ALREADY PARKED -- 0.0 on the first send, via `UR_URV|VaultZombie`'s
            ;;`contains` fallback, because the column does not yet exist on the stored row. On any
            ;;LATER send it is the accumulated remainder, and it is read here so the update below
            ;;can RE-DERIVE the split instead of recomputing one side of it. See the note on the
            ;;`zombie-rewards` line.
            (parked:decimal (coin.UR_URV|VaultZombie))
        )
        ;;  ── THE DUST RETIREMENT ────────────────────────────────────────────────
        ;;  `stoa-supply` is meant to be EXACTLY the sum of outstanding claims. It is not,
        ;;  and cannot be, under the design this upgrade replaces: injections booked the whole
        ;;  arrival while distributing a floored share of it, and collects decremented by the
        ;;  PAID figure while the claim was extinguished in full. The difference was promised
        ;;  by the books and reachable only by the last-claimant sweep this upgrade removes.
        ;;
        ;;  MEASURED on mainnet chain 0, 2026-12-09, hours before this was written:
        ;;      STOA balance  116818.652844718452
        ;;      stoa-supply   116818.652844718452
        ;;      sum of claims 116818.552974961352   -> 0.099869757100 unreachable
        ;;
        ;;  REMOVING THE SWEEP WITHOUT THIS WOULD STRAND THAT STOA FOREVER. Nothing else can
        ;;  reach it once the branch is gone, so the repair and the code change are one act.
        ;;
        ;;  NO STOA MOVES. The vault's balance is untouched; this only re-labels what the vault
        ;;  already holds, splitting it into "owed to claimants" and "not yet distributable".
        ;;  `booked - exact` is non-negative by construction on a healthy vault; if a future
        ;;  state made it negative the vault would be overdrawn, which `books-drift` in
        ;;  `URC_URV|VaultCounterAudit` is there to surface.
        (update coin.URV|UrStoaVault coin.USV
            {"nzs-count"           : (length staked)
            ,"unclaimed-count"     : (length owed)
            ,"dormant-claim-count" : (length dormant)
            ,"stoa-supply"         : exact
            ;;  `(booked + parked) - exact`, AND IT IS A CONSERVATION LAW RATHER THAN A SUM.
            ;;
            ;;  This read `(- booked exact)` until 2026-12-09, which is correct EXACTLY ONCE.
            ;;  After the first run `stoa-supply` IS `exact`, so a second run computes 0.0 and
            ;;  WIPES every parked remainder -- and the STOA never leaves the vault account, so
            ;;  nothing looks stolen and `books-drift` still reads zero. It simply stops being
            ;;  tracked as distributable, which is the precise condition this upgrade exists to
            ;;  end. The two cases the repair is idempotent FOR -- a retry after a timeout, an
            ;;  operator unsure whether the first send landed -- are exactly the ones that would
            ;;  have triggered it.
            ;;
            ;;  The vault's holdings are `stoa-supply + zombie-rewards` and this block only ever
            ;;  RE-LABELS that total, so the honest move is to re-derive the split from the total:
            ;;  right on the first run (`parked` is 0.0) and on every run after it.
            ;;  Pinned by `Stage00a_StoaTests.repl` <<TX-F5>> "a re-send PRESERVES parked dust",
            ;;  which fails on the old form -- measured, 0.000000000038 -> 0.0.
            ,"zombie-rewards"      : (- (+ booked parked) exact)}
        )
        (format "UrStoaVault repaired from {} user row(s): nzs-count={}, unclaimed-count={}, dormant-claim-count={}; books {} -> {}, zombie-rewards {} -> {} (vault holdings {} unchanged)"
            [(length accts) (length staked) (length owed) (length dormant)
             booked exact parked (- (+ booked parked) exact) (+ booked parked)])
    )
)
'''


def build():
    coin = io.open(COIN, encoding="utf8").read()
    if "defun UM_URV|RepairVaultCounters" in coin:
        sys.exit("coin deploy: coin.pact still defines UM_URV|RepairVaultCounters. The repair "
                 "moved OUT of the module (owner ruling 2026-11-09); remove it or this artefact "
                 "would ship the migration twice.")
    if re.search(r'^\(namespace', coin, re.M):
        sys.exit("coin deploy: coin.pact carries a `(namespace ...)` line. `coin` is a ROOT "
                 "namespace module; shipping one would deploy it somewhere else entirely.")
    return HEADER + coin.rstrip("\n") + "\n" + REPAIR


CLOSURE_HEADER = """;; ---------------------------------------------------------------------------
;;  OURONET DEPLOY -- PureV69, file {idx} of 06  ·  CHAIN 0 ONLY
;;  {mod} -- MODULE-ONLY
;;
;;  GENERATED by `python3 REPL/tools/_coindeploy.py --write`. Do not hand-edit:
;;  the module body below is the source verbatim and `--check` is fatal in the gate.
;;
;;  MODULE-ONLY: {strip}.
;;
;;  *** THIS IS THE DOT-PIN CLOSURE OF THE COIN UPGRADES IN 02 AND 05. ***
;;  *** IT IS NOT OPTIONAL AND IT CANNOT BE DEFERRED TO A LATER ROUND. ***
;;
;;  WHY. {why}
;;
;;  A dot call records coin's dependency closure -- carrying COIN'S HASH -- inside
;;  this module at ITS deploy time. After file 00 lands, that pinned copy touches a
;;  coin table, Pact demands the superseded hash be blessed, `coin.pact` blesses
;;  nothing, and the call aborts with:
;;      Execution aborted, hash not blessed for module: coin
;;  Redeploying re-pins it to the new hash. Nothing else does.
;;
;;  MODULE-ONLY, and that is forced rather than chosen: `{iface}` is LIVE and
;;  unchanged by this round, a deployed interface can never be re-sent, and a module
;;  may expose MORE than its interface declares. Same rule as PureV2/26_deploy.pact.
;;  NO `create-table`: this module declares none.
;;
;;  ORDER: send LAST, AFTER FILE 05 -- not after 02. `coin` is deployed TWICE in
;;  this round, and a dot call pins the callee's HASH. Reshipped after 02 this
;;  would be re-pinned to the INTERMEDIATE coin, and 05 would then supersede
;;  that hash and leave it aborting with `hash not blessed` all over again. A
;;  dot-pinned caller must be reshipped after the LAST deploy of what it pins.
;;  Source: {src}
;; ---------------------------------------------------------------------------

"""


UNITY_HEADER = r""";; ---------------------------------------------------------------------------
;;  OURONET DEPLOY -- PureV69, file 03 of 06  ·  ALL TEN CHAINS
;;  stoa-ns.UNITY -- MODULE UPGRADE (its interfaces ship in file 01)
;;  SEND TO ALL TEN CHAINS (0-9), one transaction each.
;;
;;  GENERATED by `python3 REPL/tools/_coindeploy.py --write`. Do not hand-edit;
;;  `--check` is fatal in the gate.
;;
;;  *** AFTER FILES 01 AND 02, AND BEFORE FILE 05. ***
;;  After 01 because UNITY implements `UnityMakerV2`, which ships there.
;;  After 02 because UNITY binds `coin` in a modref typed `StoaChainIdsV1`,
;;  and a modref needs its MODULE present at LOAD -- measured, not assumed:
;;  binding an undeployed module gives `Cannot find module`.
;;
;;  WHAT IS IN IT
;;    UNITY          UPGRADE. Adds `XE_MintBlock` (the one call the coinbase
;;                   will make), `XI_MintTo` and `UR_GuardOrSupplied`; and
;;                   replaces `(length coin.VALID_CHAIN_IDS)` -- an INLINED
;;                   COPY of the chain count, measured -- with a live modref
;;                   read through `StoaChainIdsV1`.
;;
;;  NOTHING CALLS `XE_MintBlock` YET. That is the point of sending it now: the
;;  mint exists, is reachable, and can be exercised by hand on chain, weeks
;;  before `coin.coinbase` is changed to call it. This transaction cannot halt a
;;  chain -- no live path reaches any of it.
;;
;;  EVERY `create-table` IS COMMENTED OUT. UNITY's eleven tables already exist
;;  on all ten chains, and `create-table` ABORTS when the table is there:
;;    "Creation of user table ... failed because the table already exists."
;;  They are left visible rather than deleted so an operator can see what the
;;  module owns. If you are deploying UNITY to a NEW chain, uncomment them.
;;
;;  WHY UNITY IS IN A COIN ROUND AT ALL, beyond `XE_MintBlock`: it used to hold
;;  an INLINED copy of `coin.VALID_CHAIN_IDS` -- a frozen chain count that
;;  nothing would have reported stale. This upgrade is what ends that: from here
;;  the count is a modref call, resolved against whatever `coin` is current, so
;;  a future chain-count change needs no UNITY redeploy at all. Which is what
;;  the old comment claimed and the old code did not do.
;; ---------------------------------------------------------------------------

"""


def build_unity():
    """Interface V2 + the UNITY module, create-table commented. Raises rather than guessing."""
    mod = io.open(UNITY_SRC, encoding="utf8").read()
    m = re.search(r'^\(module\s+UNITY\s', mod, re.M)
    if not m:
        sys.exit("coin deploy: 01_UNITY.pact has no top-level `(module UNITY`.")

    tables = re.findall(r'^\(create-table\s+([\w|\-]+)\)', mod, re.M)
    if not tables:
        sys.exit("coin deploy: 01_UNITY.pact declares no top-level `(create-table ...)`. The "
                 "upgrade-mode comment-out has nothing to act on, which means the file's shape "
                 "changed -- refusing to guess.")
    body = mod[m.start():]
    body = re.sub(r'^\(create-table\s+([\w|\-]+)\)',
                  r';;UPGRADE MODE -- the table already exists on chain:  (create-table \1)',
                  body, flags=re.M)

    note = (f";;  TABLES COMMENTED FOR UPGRADE ({len(tables)}): "
            + ", ".join(tables) + "\n;; ---------------------------------------------------------------------------\n\n")
    return (UNITY_HEADER.rstrip("\n") + "\n" + note
            + '(namespace "stoa-ns")\n\n'
            + body.rstrip("\n") + "\n")


IFACE_HEADER = """;; ---------------------------------------------------------------------------
;;  OURONET DEPLOY -- coin upgrade round, file 00
;;  stoa-ns.StoaChainIdsV1 + stoa-ns.UnityMakerV2   -- TWO NEW INTERFACES
;;  SEND TO ALL TEN CHAINS (0-9), one transaction each.  SEND THIS FIRST.
;;
;;  GENERATED by `python3 REPL/tools/_coindeploy.py --write`. Do not hand-edit;
;;  `--check` is fatal in the gate.
;;
;;  *** THIS MUST LAND BEFORE FILE 02. ***
;;  `coin` now carries `(implements stoa-ns.StoaChainIdsV1)`, and an
;;  `implements` of a missing interface is FATAL AT LOAD -- file 02 simply will
;;  not deploy without this one.
;;
;;  WHY THE INTERFACES ARE THEIR OWN TRANSACTION. A deployed interface can
;;  NEVER be re-sent -- Pact refuses even a byte-identical body. Bundling them
;;  into a module's transaction would make that transaction un-re-sendable, and
;;  file 01 carries a repair block written to be idempotent precisely so it CAN
;;  be re-sent after a timeout. Isolating the interfaces keeps that property.
;;
;;  StoaChainIdsV1   one function, `UR_ValidChainIds`, so UNITY can read the
;;                   chain set through a MODREF at call time. It used to write
;;                   `(length coin.VALID_CHAIN_IDS)` -- a cross-module CONSTANT,
;;                   which Pact resolves at the CALLER's deploy and INLINES. So
;;                   UNITY held a FROZEN copy of the chain count. Stale, the
;;                   braid mints MORE than the block emission: miners overpaid,
;;                   the Vesta Vault underpaid, every block, no kill switch.
;;
;;  UnityMakerV2     V1 + `XE_MintBlock`. V1 is live and cannot be changed, so
;;                   this is a new interface beside it; UNITY implements V2 only.
;;
;;  NEITHER IS IMPLEMENTED BY ANYTHING YET at the moment this lands, so this
;;  transaction cannot break a single live path.
;; ---------------------------------------------------------------------------

"""


def build_interfaces():
    """The two NEW interfaces, in one transaction, ahead of every module."""
    out = [IFACE_HEADER.rstrip("\n"), "", '(namespace "stoa-ns")', ""]
    for path, name in ((CHAINIDS_IFACE, "StoaChainIdsV1"), (UNITY_IFACE, "UnityMakerV2")):
        src = io.open(path, encoding="utf8").read()
        m = re.search(r'^\(interface\s+' + name + r'\b', src, re.M)
        if not m:
            sys.exit(f"coin deploy: {os.path.basename(path)} has no top-level "
                     f"`(interface {name}`. Refusing to guess.")
        out += [src[m.start():].rstrip("\n"), ""]
    return "\n".join(out)


def closure_files():
    """-> [(abs path, index, module, iface, why, source rel)] for every caller that MUST reship."""
    out, idx = [], CLOSURE_FIRST_INDEX
    for rel in sorted(COIN_DOT_CALLERS):
        mod, sev, why = COIN_DOT_CALLERS[rel]
        if sev != "aborts":
            continue
        src = io.open(os.path.join(ROOT, rel), encoding="utf8").read()
        m = re.search(r'^\s*\(implements\s+([\w.]+)', src, re.M)
        slug = mod.split(".")[-1].lower()
        out.append((os.path.join(ROUND, f"{idx:02d}_CHAIN0_{slug}.pact"), idx, mod,
                    m.group(1) if m else "(none)", why, rel))
        idx += 1
    return out


def build_closure(idx, mod, iface, why, rel):
    """Header + `(namespace ...)` + the MODULE form onward. THE INTERFACE IS STRIPPED.

    AND THAT IS FORCED, NOT TIDINESS -- caught by `_liveinterfaces.py` on 2026-12-09, which
    refused the round rather than let it ship. Ouronet embeds an interface in the same file as
    the module implementing it, so a verbatim copy carries `(interface OUiTwoV1 ...)` along with
    the module. Pact CANNOT upgrade an interface, even to a byte-identical body:

        EMITTED BUT LIVE  OUiTwoV1 -- THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING.

    The whole transaction aborts, so the closure would not be re-pinned and the round would
    silently fail its second half. Same rule as `Deploy/PureV2/26_deploy.pact`: either strip the
    interface or bump it, never re-send it. Here there is nothing to bump -- this module's source
    is UNCHANGED by the round; it ships only to re-pin its dot call.

    IT RAISES RATHER THAN GUESSES. If the anchors are not found exactly once, the file's shape
    has changed and the safe outcome is a failed build, not a best-effort slice that might ship
    an interface or drop half a module.
    """
    src = io.open(os.path.join(ROOT, rel), encoding="utf8").read()
    ns = re.findall(r'^\(namespace\s+"[^"]+"\)$', src, re.M)
    if len(ns) != 1:
        sys.exit(f"coin deploy: {rel} has {len(ns)} top-level `(namespace ...)` line(s); "
                 f"expected exactly 1. Cannot build a module-only transaction from it.")
    mstarts = [m.start() for m in re.finditer(r'^\(module\s', src, re.M)]
    if len(mstarts) != 1:
        sys.exit(f"coin deploy: {rel} has {len(mstarts)} top-level `(module ...)` form(s); "
                 f"expected exactly 1.")
    ifaces = re.findall(r'^\(interface\s+([\w.]+)', src, re.M)
    body = src[mstarts[0]:].rstrip("\n") + "\n"
    wrapped = "\n;;  ".join(textwrap.wrap(why, 72))
    strip_note = (f"stripped {len(ifaces)} embedded interface declaration(s): "
                  f"{', '.join(ifaces)} -- LIVE, and Pact cannot re-send one"
                  if ifaces else "the source embeds no interface")
    return (CLOSURE_HEADER.format(idx=f"{idx:02d}", mod=mod, iface=iface, why=wrapped,
                                  src=rel, strip=strip_note)
            + ns[0] + "\n\n" + body)


def scan_dot_callers():
    """Every `.pact` with an in-module `(coin.fn` call -> set of relative paths."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _authsurface import strip_code      # shared parser -- never re-implement stripping
    # A CALL `(coin.fn` or a bare qualified REFERENCE `coin.NAME`. The negative lookbehind stops
    # `stoa-ns.coin.x` and `mycoin.x` matching; both shapes pin, so both are scanned.
    pat, found = re.compile(r'(?<![\w.|-])coin\.[A-Za-z][\w|\-]*'), set()
    for tree in SCAN_TREES:
        for dp, _, fns in os.walk(os.path.join(ROOT, tree)):
            for fn in fns:
                if not fn.endswith(".pact"):
                    continue
                ap = os.path.join(dp, fn)
                body = strip_code(io.open(ap, encoding="utf8", errors="replace").read())
                if "(module " in body and pat.search(body):
                    found.add(os.path.relpath(ap, ROOT))
    return found


def check_closure():
    """-> (rc, lines). Unregistered caller fatal; registered-but-gone fatal."""
    found = scan_dot_callers()
    reg   = set(COIN_DOT_CALLERS)
    lines, rc = [], 0
    lines.append(f"coin closure: {len(found)} in-module `coin.` dot-caller(s), "
                 f"{len(reg)} registered")
    for rel in sorted(found - reg):
        rc = 1
        lines.append(f"   *** UNREGISTERED *** {rel} dot-calls `coin` and is in no closure entry.")
        lines.append("       A coin upgrade pins it. Decide `aborts` (reship in the round) or")
        lines.append("       `pure` (no table touch) and add it to COIN_DOT_CALLERS.")
    for rel in sorted(reg - found):
        rc = 1
        lines.append(f"   *** ORPHAN *** {rel} is registered but no longer dot-calls `coin`.")
        lines.append("       Drop the entry: a written excuse bound to a path outlives its site")
        lines.append("       and is inherited by whatever reuses it (`_patronslots.py`, 5 entries).")
    if rc == 0:
        by = {}
        for r in sorted(reg):
            by.setdefault(COIN_DOT_CALLERS[r][1], []).append(r)
        lines.append("coin closure: clean -- "
                     + ", ".join(f"{len(v)} {k}" for k, v in sorted(by.items()))
                     + f"; {len(by.get('aborts', []))} reship in this round.")
    return rc, lines


# ---------------------------------------------------------------------------
# THE MOCK ROUND -- the only test that can earn the green light.
#
# OWNER RULING, 2026-12-09, and it is the acceptance criterion for this round:
#
#   "the final green light is earned once we deploy it on a mockup chain running locally on the
#    server from an extracted backup with an artificially lower unity start blockheight. For
#    example we deploy the contracts at a given block then wait 10 15 minutes for that
#    blockheight to pass, and observe two things: 1) the deployment don't break and stalled the
#    chain  2) once the blockheight passed unity is generated correctly. Then and only then we
#    have had passed all the tests."
#
# WHY THE REPL CANNOT SUBSTITUTE. A REPL cannot STALL, and stalling is the failure mode that
# matters: `coinbase` runs unattended on every block, an abort there stops production, and
# because a transaction needs a block the fix can then never be submitted. Every assertion in
# `unity-harness.repl` runs inside one process with no block production at all. They prove the
# arithmetic; they cannot prove liveness.
#
# WHY THE HEIGHT HAS TO BE LOWERED, AND WHY THAT IS NOT CHEATING. Unity genesis is Stoa block
# 1,000,001 and the chain is ~815,000. Waiting for the real boundary is not a test. Lowering it
# on the mock lets the SAME code cross the SAME boundary within minutes, so the transition --
# the one event nobody can retry -- is observed before it happens for real.
#
# THE RISK THAT BUYS, AND HOW IT IS CLOSED. A mock artefact is NOT the artefact that ships, so
# every difference is an untested difference. `--mock` therefore DIFFS its own output against the
# real one and REFUSES unless the only change is that single `defconst` literal. The proof is
# printed and written into the round folder, so an operator can see what was altered rather than
# trust that nothing else was.
#
# THE HEIGHT CANNOT BE MADE CONFIGURABLE INSTEAD, and it is worth saying why the easy answer is
# wrong. `UC_UnityIndex`'s own docstring: the identity `unity_height = stoa_height - 1,000,000`
# "must be DERIVABLE, never recorded, so a Unity-mode explorer can compute it rather than trust a
# ledger". A stored height is a ledger. `read-msg` is separately forbidden in deploy pipelines
# (owner, 2026-12-01). So it stays a `defconst`, and the mock edits the literal.
MOCK_NOTE = """;; ===========================================================================
;;  *** MOCK ROUND -- DO NOT SEND TO MAINNET ***
;;
;;  Identical to `Deploy/PureV69/` except for ONE literal: UNITY's
;;      (defconst UNITY|GENESIS-STOA-HEIGHT:integer {real})
;;  is {mock} here, so Unity genesis falls at Stoa block {mock} instead of
;;  {real}. Nothing else differs -- `_coindeploy.py --mock` diffs its own
;;  output against the real round and refuses to write unless that is the only
;;  change. The proof is in MOCK.md beside this file.
;; ===========================================================================

"""


def _genesis_literal(src):
    m = re.search(r'^(\s*\(defconst\s+UNITY\|GENESIS-STOA-HEIGHT:integer\s+)(\d+)(\))\s*$',
                  src, re.M)
    if not m:
        sys.exit("coin deploy --mock: cannot find `(defconst UNITY|GENESIS-STOA-HEIGHT:integer "
                 "<n>)` as a single top-level line in 01_UNITY.pact. Refusing to guess which "
                 "literal to change.")
    return m


def build_mock_unity(height):
    """The UNITY transaction with the genesis height lowered -- and ONLY that.

    THE PROOF COMPARES AGAINST THE ARTEFACT ON DISK, NOT AGAINST A FRESH BUILD, and the first
    version of this function got that wrong in a way worth recording. It called `build_unity()`
    and then derived the mock from that same string by surgery -- so the two sides of the diff
    came from one call, any drift in the builder moved BOTH identically, and the "exactly one
    line differs" check was true BY CONSTRUCTION. Negative-tested and it let a second, unrelated
    change straight through.

    That is the same defect the repo has recorded twice before: `_pkgsync.py` diffing the
    registry against the package's own bundled COPY of it, and `_uvvcheck.py` deciding a decimal
    invariant in `float`. A check whose two sides share an origin cannot fail.

    The question that matters is "does the mock differ from WHAT WILL BE SENT by exactly that one
    literal", and the only thing that will be sent is the file in the round folder. So that file
    is the reference, and if it is absent or stale this refuses rather than inventing one."""
    if not os.path.exists(UNITY_OUT):
        sys.exit("coin deploy --mock: " + os.path.relpath(UNITY_OUT, ROOT) + " does not exist, "
                 "so there is nothing to prove the mock equal to. Run --write first.")
    real = io.open(UNITY_OUT, encoding="utf8").read()
    fresh = build_unity()
    if real != fresh:
        sys.exit("coin deploy --mock: " + os.path.relpath(UNITY_OUT, ROOT) + " is STALE against "
                 "its sources. A mock proved against a stale artefact proves nothing about what "
                 "would be sent. Run --write first.")
    m = _genesis_literal(real)
    if int(m.group(2)) == height:
        sys.exit(f"coin deploy --mock: the real genesis height is already {height}; a mock that "
                 f"changes nothing proves nothing.")
    mock = real[:m.start()] + m.group(1) + str(height) + m.group(3) + real[m.end():]

    # THE PROOF, against the ON-DISK artefact read above: a line-by-line diff that must contain
    # exactly one change, and that change must be the defconst.
    rl, ml = real.split("\n"), mock.split("\n")
    if len(rl) != len(ml):
        sys.exit("coin deploy --mock: the mock has a different LINE COUNT from the real round. "
                 "Only one literal may change; refusing to write.")
    diffs = [(i + 1, a, b) for i, (a, b) in enumerate(zip(rl, ml)) if a != b]
    if len(diffs) != 1:
        sys.exit(f"coin deploy --mock: {len(diffs)} line(s) differ from the real round; exactly "
                 f"1 is allowed. Refusing to write.\n" +
                 "\n".join(f"   line {n}:\n     real {a.strip()}\n     mock {b.strip()}"
                           for n, a, b in diffs[:6]))
    n, a, b = diffs[0]
    if "UNITY|GENESIS-STOA-HEIGHT" not in a:
        sys.exit(f"coin deploy --mock: the single differing line is NOT the genesis height:\n"
                 f"   line {n}: {a.strip()}")
    note = MOCK_NOTE.format(real=m.group(2), mock=height)
    return note + mock, (n, a.strip(), b.strip(), m.group(2))


def write_mock(height):
    """The round, verbatim, with ONE file replaced by its lowered-height variant.

    IT MIRRORS THE ROUND RATHER THAN RE-DERIVING IT. Every file is COPIED from the round folder
    byte for byte, keeping its name -- including the chain scope, which is the thing an operator
    reads when deciding where to send it -- and only the UNITY transaction is substituted. The
    first version listed the files it knew about and emitted three of six under the old numbering,
    which is exactly how a mock stops being the thing under test.
    """
    out = os.path.join(ROUND, "MOCK-%d" % height)
    os.makedirs(out, exist_ok=True)
    mock_unity, (n, real_line, mock_line, real_h) = build_mock_unity(height)

    written, copied = [], []
    for name in sorted(os.listdir(ROUND)):
        src = os.path.join(ROUND, name)
        if not (name.endswith(".pact") and os.path.isfile(src)):
            continue
        if os.path.abspath(src) == os.path.abspath(UNITY_OUT):
            io.open(os.path.join(out, name), "w", encoding="utf8").write(mock_unity)
            written.append((name, len(mock_unity), "MOCK -- genesis height lowered"))
        else:
            t = io.open(src, encoding="utf8").read()
            io.open(os.path.join(out, name), "w", encoding="utf8").write(t)
            written.append((name, len(t), "verbatim"))
            copied.append(name)

    if not any(w[2].startswith("MOCK") for w in written):
        sys.exit("coin deploy --mock: the UNITY transaction (%s) is not in the round folder, so "
                 "nothing was lowered. Run --write first."
                 % os.path.relpath(UNITY_OUT, ROOT))

    doc = """# MOCK ROUND -- genesis height %s -> %d

**DO NOT SEND ANY OF THIS TO MAINNET.** Generated by
`python3 REPL/tools/_coindeploy.py --mock %d`.

## What it is for

The owner's acceptance criterion for a `coin` upgrade:

> *"the final green light is earned once we deploy it on a mockup chain running locally on the
> server from an extracted backup with an artificially lower unity start blockheight. For example
> we deploy the contracts at a given block then wait 10 15 minutes for that blockheight to pass,
> and observe two things: 1) the deployment don't break and stalled the chain 2) once the
> blockheight passed unity is generated correctly. Then and only then we have had passed all the
> tests."*

A REPL cannot stall a chain. `coinbase` runs unattended on every block; an abort there stops
production, and because a transaction needs a block the repair can then never be sent. The REPL
proves the arithmetic. Only a node crossing the boundary proves the liveness.

Procedure, including the node side: `OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md` and
`OuronetInformational/HANDOFFS/HANDOFF-mocknet-node.md`.

## THE ONLY DIFFERENCE, PROVEN

`%s` differs from the real round on **exactly one line**, and the generator refuses to write if
that is not true -- a different line count, more than one differing line, or a differing line that
is not the `defconst` are all hard failures, and the comparison is against the artefact ON DISK
rather than a fresh build, because two sides sharing an origin cannot disagree:

```
line %d
  real   %s
  mock   %s
```

Every other file is **byte-identical** to the real round and keeps its name, chain scope and all:
%s

## Send order is the real round's

Unchanged -- `01` through `06`, and `04` must be confirmed on **all ten chains** before `05` goes
anywhere. See the round's `DEPLOY.md`.

## Files

| file | bytes | |
|---|---:|---|
%s

## Choosing `%d`

It must be **ahead of the mock node's current height** -- far enough to land all six transactions
first, close enough to cross within the 10-15 minutes the ruling allows. Read the node's own rate:

```bash
python3 REPL/tools/_unitylive.py --node <n> --network <net> --genesis 1000000 --watch 180 --advise 12
```

A height already passed makes the mint fire during the deploy and tests the wrong thing; a height
too far away is a wait, not a test. Do not pick it by analogy with mainnet -- CPU mining will not
match that rate.

## What to watch

`python3 REPL/tools/_unitylive.py --node <n> --network <net> --genesis %d` reports the ruling's
two observations separately and refuses to let a half-pass read as a pass.
""" % (real_h, height, height, os.path.basename(UNITY_OUT), n, real_line, mock_line,
       ", ".join("`%s`" % c for c in copied),
       "\n".join("| `%s` | %s | %s |" % (nm, format(ln, ","), note)
                  for nm, ln, note in sorted(written)),
       height, height)
    io.open(os.path.join(out, "MOCK.md"), "w", encoding="utf8").write(doc)

    print("coin deploy --mock: wrote %s/ (%d transaction(s))"
          % (os.path.relpath(out, ROOT), len(written)))
    for nm, ln, note in sorted(written):
        print("   %-44s %9s bytes  %s" % (nm, format(ln, ","), note))
    print("   PROOF: exactly ONE line differs from the real round -- line %d, the genesis height "
          "%s -> %d" % (n, real_h, height))
    print("   *** MOCK ONLY. DO NOT SEND TO MAINNET. ***")
    return 0


# ---------------------------------------------------------------------------
# FILE 05 -- THE COINBASE MINT, the one irreversible transaction of the round.
#
# TWO COIN DEPLOYS ARE UNAVOIDABLE, and that is a property of the GATE rather than of how the
# call is written. Any registration involving `coin` needs `coin` to already exist -- the
# critical-IMP guard is `(create-capability-guard (coin.UNITY|MINT))`, so it cannot be built
# before that capability does. And the coinbase must not call the mint until the guard is
# registered, or `P|UEV_IMC-Critical` refuses on EVERY block, block production stops, and the
# registration can then never be sent because a transaction needs a block. Hence 02 without the
# call, 04 to register, 05 with the call.
#
# WHICH MEANS TWO RENDERINGS OF `coin`, AND ONLY ONE MAY BE HAND-MAINTAINED. Two hand-kept coin
# sources drift, and the symptom is shipping a module that is not the one the gate ran against.
# So `00_StoaSandbox/coin.pact` stays the single maintained source and the LIVE mirror -- the
# sandbox loads it at phase 04 unchanged and file 02 ships it verbatim -- and file 05 is COMPOSED
# here from that file plus the one block below.
#
# WHY IT IS NOT SIMPLY ADDED TO `coin.pact`. A modref VALUE binding needs its module present at
# LOAD -- measured, `Cannot find module` -- and the sandbox deploys `coin` at phase 04 while UNITY
# arrives at the end of Stage 1. Putting the call in `coin.pact` makes EVERY REPL suite fail to
# load. The sandbox cannot be reordered either: UNITY binds `coin` for the chain set.
#
# THE INSERTION IS ANCHORED AND VERIFIED, not spliced hopefully: the anchor must appear exactly
# once, the result must contain the call exactly once, coin.pact must not already name UNITY in
# CODE, and `--check` diffs the artefact against a fresh composition. The composed coin is also
# LOADED AND RUN in the REPL (`unity-harness.repl` <<U-CB1-7>>), so this is not code that exists
# only inside a generator.
COINBASE_ANCHOR = """            (if (= chain-id "0")
                ;;Chain 0, mint <block-emission> (90% of emission) and <urv-emission> to miner <account>"""

COINBASE_MINT = """            ;;== NATIVE UNITY -- ADDED BY PureV69 FILE 05 ==============================
            ;;
            ;;THE ONE CALL, AND IT RUNS ON EVERY BLOCK FROM THE MOMENT THIS LANDS. That is
            ;;deliberate. `XE_MintBlock` RETURNS a sentence before Unity genesis instead of
            ;;enforcing, so for roughly 185,000 blocks it mints nothing -- and the cross-module
            ;;path, the IMC guard and the modref binding are all exercised from a moment somebody
            ;;CHOSE, under observation, long before a single Unity exists. Gate it here instead
            ;;and the path is first tried at block 1,000,000, unattended.
            ;;
            ;;`with-capability` IS THE WHOLE AUTHORISATION. UNITY's mint is gated on
            ;;`P|UEV_IMC-Critical`, satisfied by holding a REGISTERED CAPABILITY GUARD in scope --
            ;;not by a signature, because a coinbase has no signer to offer. The guard is
            ;;`(create-capability-guard (UNITY|MINT))`, registered on UNITY's critical chain by
            ;;`04_ALLCHAINS_MANUAL_register-unity-mint.pact`. THAT STEP MUST ALREADY HAVE RUN ON
            ;;THIS CHAIN; if it has not, this aborts every block and the chain stops with no way
            ;;to send the fix.
            ;;
            ;;A MODREF, NEVER A DOT CALL. A dot call would inline UNITY's dependency closure and
            ;;pin its hash into `coin`, destroying the only remedy this design has: a bad emission
            ;;is fixed by upgrading UNITY alone -- one module, one namespace, atomic, no block
            ;;missed, `coin` untouched. Unity has no kill switch, so that remedy is the whole
            ;;safety story.
            ;;
            ;;THE HEIGHT IS READ HERE AND PASSED IN. `block-height` is in `chain-data` on this
            ;;path -- confirmed live, and three deployed modules already read it. UNITY converts it
            ;;to a Unity height itself, so `coin` carries no second copy of the genesis offset.
            (with-capability (UNITY|MINT)
                (let
                    (
                        (ref-UNITY:module{stoa-ns.UnityMakerV2} stoa-ns.UNITY)
                    )
                    (ref-UNITY::XE_MintBlock account account-guard
                                             (at "block-height" (chain-data)))
                )
            )
"""

COIN_UNITY_HEADER = """;; ===========================================================================
;;  OURONET DEPLOY -- PureV69, file 05 of 06  .  ALL TEN CHAINS
;;  coin  .  THE COINBASE STARTS MINTING UNITY
;;  Send this SAME FILE to ALL TEN CHAINS (0-9), as a single transaction each.
;;
;;  GENERATED by `python3 REPL/tools/_coindeploy.py --write`. Do not hand-edit:
;;  the body is `00_StoaSandbox/coin.pact` plus ONE anchored block, and
;;  `--check` is fatal in the gate.
;;
;;  *** THIS IS THE ONLY IRREVERSIBLE TRANSACTION IN THE ROUND. ***
;;
;;  FILES 01-04 MUST ALREADY BE ON THIS CHAIN, and 04 above all -- the one
;;  registering `coin`'s guard on UNITY's critical IMP chain. `XE_MintBlock`
;;  opens with `(P|UEV_IMC-Critical)`, an `enforce`. Send this with the guard
;;  unregistered and the coinbase aborts on every block, block production stops,
;;  and 04 can then NEVER be sent -- a transaction needs a block. That is the
;;  2026-11-09 outage, deliberately. ONE CHAIN MISSED IS ONE CHAIN DEAD.
;;
;;  VERIFY FIRST, on every chain, /local and free:
;;      (contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))
;;        -> must be TRUE on ALL TEN before this is sent anywhere
;;  or run: python3 REPL/tools/_unitylive.py --node <n> --network <net>
;;
;;  WHAT IT DOES NOT DO: mint anything, for about 185,000 blocks. Unity genesis
;;  is Stoa block 1,000,001 and the chain is near 815,000. `XE_MintBlock`
;;  RETURNS before then rather than enforcing -- which is why it is safe, and
;;  why it is worth sending early, so the risky path runs under observation
;;  rather than being first touched at the boundary, unattended.
;;
;;  NO VAULT REPAIR IN THIS FILE. That rode inside file 02 and has already run;
;;  repeating it would be a second, unnecessary write.
;;
;;  FILE 06 GOES AFTER THIS ONE. `O-UI-TWO` dot-calls `coin`, so its closure
;;  pins coin's HASH -- reshipped before this file it would be pinned to the
;;  coin from 02 and this upgrade would strand it again.
;; ===========================================================================

"""


def build_coin_unity():
    """`coin.pact` + the coinbase mint block, inserted at one verified anchor."""
    coin = io.open(COIN, encoding="utf8").read()
    n = coin.count(COINBASE_ANCHOR)
    if n != 1:
        sys.exit("coin deploy: the coinbase anchor appears %d time(s) in coin.pact; expected "
                 "exactly 1. `coinbase` has been reshaped -- re-read it and move the anchor "
                 "rather than letting this guess." % n)
    # THE SEMANTIC CHECKS READ CODE, THE ANCHOR READS TEXT, and the difference is not pedantry --
    # the first version got it wrong and refused to emit. `coin.pact` MENTIONS `stoa-ns.UNITY`
    # three times in comments, so a raw `in` saw a reference that does not exist in code. Fourth
    # time that trap bit in one day (`_xprotect.py` read a docstring as a gate; a REPL `contains`
    # over `describe-module`'s `code` read a comment as the line it described). The rule: ANY
    # question about what the code DOES goes through `strip_code`; only a question about where
    # text SITS may read the raw file.
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _authsurface import strip_code
    code = strip_code(coin)
    if "UNITY|MINT" not in code:
        sys.exit("coin deploy: coin.pact no longer defines `UNITY|MINT` in CODE, so the composed "
                 "coinbase could not acquire it. File 02 is what adds it.")
    if "stoa-ns.UNITY" in code:
        sys.exit("coin deploy: coin.pact already references `stoa-ns.UNITY` in CODE. The mint "
                 "block must live ONLY in this generator -- in coin.pact it would break every "
                 "REPL suite, because a modref needs its module at LOAD and the sandbox deploys "
                 "coin before UNITY.")
    out = coin.replace(COINBASE_ANCHOR, COINBASE_MINT + COINBASE_ANCHOR, 1)
    if strip_code(out).count("ref-UNITY::XE_MintBlock") != 1:
        sys.exit("coin deploy: the composed coin does not contain exactly one "
                 "`ref-UNITY::XE_MintBlock` in code. Refusing to emit.")
    return COIN_UNITY_HEADER + out.rstrip("\n") + "\n"


def main():
    text = build()
    if "--mock" in sys.argv:
        i = sys.argv.index("--mock")
        if i + 1 >= len(sys.argv) or not sys.argv[i + 1].isdigit():
            sys.exit("usage: _coindeploy.py --mock <genesis-stoa-height>\n"
                     "       e.g. --mock 820000 for a mock node sitting near 819,500")
        return write_mock(int(sys.argv[i + 1]))
    if "--closure" in sys.argv:
        rc, lines = check_closure()
        print("\n".join(lines))
        return rc
    if "--write" in sys.argv:
        os.makedirs(ROUND, exist_ok=True)
        it = build_interfaces()
        io.open(IFACE_OUT, "w", encoding="utf8").write(it)
        print(f"coin deploy: wrote {os.path.relpath(IFACE_OUT, ROOT)} ({len(it):,} bytes) "
              f"-- StoaChainIdsV1 + UnityMakerV2")
        io.open(ARTEFACT, "w", encoding="utf8").write(text)
        print(f"coin deploy: wrote {os.path.relpath(ARTEFACT, ROOT)} ({len(text):,} bytes)")
        ut = build_unity()
        io.open(UNITY_OUT, "w", encoding="utf8").write(ut)
        print(f"coin deploy: wrote {os.path.relpath(UNITY_OUT, ROOT)} ({len(ut):,} bytes) "
              f"-- file 03, UNITY module-only")
        os.makedirs(os.path.dirname(COIN_UNITY_OUT), exist_ok=True)
        cu = build_coin_unity()
        io.open(COIN_UNITY_OUT, "w", encoding="utf8").write(cu)
        print("coin deploy: wrote %s (%s bytes) -- file 05, the coinbase mint"
              % (os.path.relpath(COIN_UNITY_OUT, ROOT), format(len(cu), ",")))
        for path, idx, mod, iface, why, rel in closure_files():
            t = build_closure(idx, mod, iface, why, rel)
            io.open(path, "w", encoding="utf8").write(t)
            print(f"coin deploy: wrote {os.path.relpath(path, ROOT)} ({len(t):,} bytes) "
                  f"-- dot-pin closure, {mod}")
        rc, lines = check_closure()
        print("\n".join(lines))
        return rc
    if "--check" in sys.argv:
        rc = 0
        if not os.path.exists(ARTEFACT):
            print(f"coin deploy: {os.path.relpath(ARTEFACT, ROOT)} is MISSING. Run --write.")
            return 1
        have = io.open(ARTEFACT, encoding="utf8").read()
        if have != text:
            print(f"coin deploy: {os.path.relpath(ARTEFACT, ROOT)} is STALE against "
                  f"00_StoaSandbox/coin.pact ({len(have):,} bytes on disk, {len(text):,} "
                  f"regenerated).")
            print("  The shipped module body is no longer the one the gate tested.")
            print("  Regenerate with:  python3 REPL/tools/_coindeploy.py --write")
            return 1
        print(f"coin deploy: clean -- 02_ALLCHAINS_coin.pact is coin.pact verbatim plus the repair "
              f"({len(text):,} bytes)")
        want_i = build_interfaces()
        if not os.path.exists(IFACE_OUT):
            print(f"coin deploy: {os.path.relpath(IFACE_OUT, ROOT)} is MISSING (interfaces). "
                  f"Run --write.")
            rc = 1
        elif io.open(IFACE_OUT, encoding="utf8").read() != want_i:
            print(f"coin deploy: {os.path.relpath(IFACE_OUT, ROOT)} is STALE against its "
                  f"interface sources.")
            rc = 1
        else:
            print(f"coin deploy: clean -- {os.path.relpath(IFACE_OUT, ROOT)} is StoaChainIdsV1 + "
                  f"UnityMakerV2 ({len(want_i):,} bytes)")

        want_u = build_unity()
        if not os.path.exists(UNITY_OUT):
            print(f"coin deploy: {os.path.relpath(UNITY_OUT, ROOT)} is MISSING (UNITY upgrade). "
                  f"Run --write.")
            rc = 1
        elif io.open(UNITY_OUT, encoding="utf8").read() != want_u:
            print(f"coin deploy: {os.path.relpath(UNITY_OUT, ROOT)} is STALE against "
                  f"0_Stoa/unity/01_UNITY.pact or its V2 interface.")
            rc = 1
        else:
            print(f"coin deploy: clean -- {os.path.relpath(UNITY_OUT, ROOT)} is UNITY "
                  f"module-only, create-table commented ({len(want_u):,} bytes)")

        # THE CLOSURE FILES ARE DIFFED TOO. A round that ships a stale copy of a dot-pin
        # closure module re-pins it to a source nobody tested, which is the same class of
        # failure as shipping a stale coin.
        for path, idx, mod, iface, why, rel in closure_files():
            want = build_closure(idx, mod, iface, why, rel)
            if not os.path.exists(path):
                print(f"coin deploy: {os.path.relpath(path, ROOT)} is MISSING ({mod} closure). "
                      f"Run --write.")
                rc = 1
                continue
            if io.open(path, encoding="utf8").read() != want:
                print(f"coin deploy: {os.path.relpath(path, ROOT)} is STALE against {rel}.")
                rc = 1
                continue
            print(f"coin deploy: clean -- {os.path.relpath(path, ROOT)} is {rel} module-only "
                  f"({len(want):,} bytes)")
        want_cu = build_coin_unity()
        if not os.path.exists(COIN_UNITY_OUT):
            print("coin deploy: %s is MISSING (file 05, the coinbase mint). Run --write."
                  % os.path.relpath(COIN_UNITY_OUT, ROOT))
            rc = 1
        elif io.open(COIN_UNITY_OUT, encoding="utf8").read() != want_cu:
            print("coin deploy: %s is STALE against 00_StoaSandbox/coin.pact."
                  % os.path.relpath(COIN_UNITY_OUT, ROOT))
            rc = 1
        else:
            print("coin deploy: clean -- %s is coin.pact plus the anchored coinbase mint "
                  "(%s bytes)" % (os.path.relpath(COIN_UNITY_OUT, ROOT), format(len(want_cu), ",")))

        crc, lines = check_closure()
        print("\n".join(lines))
        return rc or crc
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main())
