#!/usr/bin/env python3
"""Which declared tables actually EXIST on chain -- and refuse to suppress a create-table
without evidence for it.

WHY THIS EXISTS.  `_deploybundle.py` emits a module's `(create-table ...)` calls COMMENTED OUT
when it believes the module is already live, because re-creating an existing table aborts the
whole transaction.  That belief came from `NEW_KEYS`, a hand-maintained list of "modules new
this round", which for round V1 held two entries.  Everything else was assumed live, 161
create-table calls shipped commented, and EIGHT of them were for tables that did not exist:

    DALOS      DALOS|StoaLedger
    SWPT       SWPT|Graph, SWPT|PathCache, SWPT|TopologyVersion
    TS02-C3    P|T, P|MT
    TS02-CPAD  P|T, P|MT

The SWPT three took every token price down with them -- `SWPI::URC_TokenDollarPrice` reads the
path cache, so the True Fungibles and Orto Fungibles pages showed no amounts at all.  A
missing-table error is not catchable, so the read failed outright rather than degrading.

THE GATE COULD NOT HAVE CAUGHT IT, AND THAT IS THE REAL DEFECT.  Every REPL fixture loads
modules in GENESIS mode, where every create-table runs; the deploy round runs in UPGRADE mode,
where none of them does.  The tables therefore always exist in test and the pricing path is
always healthy there.  Nothing compared the two worlds, so an assumption about the chain was
never once checked against the chain.

HOW THIS CLOSES IT.  `--probe` asks mainnet, per table, whether it exists, and writes the answer
to a checked-in registry.  `--check` -- fatal inside `_gate.py`, and offline -- requires every
table whose create-table the round SUPPRESSES to be recorded in that registry as EXISTING.
Suppressing one that is not recorded is now a gate failure rather than a silent omission.

The registry is EVIDENCE, not a wish: it is only ever written by `--probe`, which talks to the
chain.  Editing it by hand to make the gate pass reintroduces exactly the assumption that
caused this.

  python3 REPL/tools/_tableevidence.py --probe  ask mainnet, rewrite the registry (slow, ~2 min)
  python3 REPL/tools/_tableevidence.py --check  offline; fatal inside _gate.py

────────────────────────────────────────────────────────────────────────────────────────────────
RENAMED FROM `_livetables.py` ON 2026-12-19, AFTER IT WAS SILENTLY DELETED AND NOBODY COULD SEE IT
────────────────────────────────────────────────────────────────────────────────────────────────
On 2026-12-18 a session wrote a DIFFERENT tool -- live ROW hydration for the virtual-chain
sandbox -- and gave it this file's name. 560 insertions, 334 deletions, one filename: `--probe`
and `--check` went with it, `SHIPPING` went with it, and `_gate.py` kept calling
`_livetables.py --check` against a tool that no longer had the mode. The new tool exits 2 on an
unrecognised invocation, so the gate step did not degrade -- it became PERMANENTLY FATAL.

NOBODY SAW IT FOR A DAY, and the reason is the thing worth recording. `_docsfigures.py` runs
EARLIER in the gate and had been red since the dot-pin sweep moved two prose figures
(149,206 -> 146,634 lines, 10,238 -> 10,242 `defun`). The gate exits at the first failure, so it
never reached this step. The moment those two figures were corrected -- 2026-12-19, and for no
other reason -- this surfaced as the next failure. **A routine red light hid a real one**, which
is the exact failure mode `_mocknet.py`'s own header warns about: a failure that is routine stops
being read.

THE HALF THAT WAS WORSE THAN THE GATE STEP. `Deploy/LIVE-TABLES.json` is read by
`_deploybundle.py` and `_newcolumnsafety.py`, and `--probe` was its ONLY writer. So for a day the
evidence two tools make decisions from had no way to be refreshed, and the one check that
required a suppressed `create-table` to HAVE evidence was gone -- the precise protection written
after eight tables shipped uncreated and took every token price on two pages down with them.

RENAMED RATHER THAN RESTORED IN PLACE, on purpose. The new `_livetables.py` has real consumers
(`_livesandbox.py` invokes it, `SPEC-round-simulator.md` documents it), so taking the name back
would break them and re-run the collision from the other side. Two tools, two names, and this
one is named for what it proves rather than what it reads.
"""
import base64
import glob
import hashlib
import io
import json
import os
import re
import sys
import time
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PURE = os.path.join(ROOT, "Deploy", "1_Pure")
REGISTRY = os.path.join(ROOT, "Deploy", "LIVE-TABLES.json")
NODE = ("https://node2.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local"
        "?signatureVerification=false&preflight=false")

# A table the probe found ABSENT is a real defect, so `--check` fails on one -- unless the fix
# is already written and waiting to be sent, which is recorded here with the file that sends it.
# This is a QUEUE, not an excuse list: once the table is created and re-probed, the entry must
# be deleted, and the tool reports a stale entry rather than letting it rot into a permanent
# waiver.
# EMPTIED 2026-10-24, by the tool's own stale-entry report. All seven entries
# (SWPT|Graph, SWPT|PathCache, SWPT|TopologyVersion, TS02-C3.P|T, TS02-C3.P|MT,
# TS02-CPAD.P|T, TS02-CPAD.P|MT -- all queued behind Deploy/PureV2/15_deploy.pact) came back
# EXISTS on a fresh `--probe`, so the deploy that was pending when they were written has since
# been sent. The self-check worked as specified: the queue did not rot into a permanent waiver,
# it reported itself stale the first time anyone re-probed.
SHIPPING = {
    # EMPTIED AGAIN 2026-11-24, by the tool's own stale-entry report, hours after it was filled.
    # `AQP-DSA.DSA|T|OperatorAgency` was queued behind `Deploy/PureV38/12_create-table.pact`
    # while the round was in flight; `--probe` now finds it on chain, so the deploy that was
    # pending when the entry was written has been sent and the entry is a waiver with nothing
    # left to waive.
    #
    # WORTH KEEPING AS A RECORD because this is the second time the mechanism has worked rather
    # than rotted -- the comment above describes the first, in October. The queue is a claim with
    # an expiry date built in: it does not become a permanent exemption, it reports itself stale
    # the first time anyone re-probes.
    #
    # EMPTIED A THIRD TIME 2026-11-28, same day it was filled, and again by the tool rather
    # than by anyone remembering. `DSP.OuroEmission` and `DSP.OuroEmission|Cursor` were queued
    # behind `Deploy/PureV48/02_MANUAL_create-ouro-emission-tables.pact` while V48 was in
    # flight; the round was sent that evening and `--probe` now finds both on chain, so the
    # entries report themselves STALE and are deleted.
    #
    # THE PATTERN IS NOW THREE FOR THREE, which is the argument for the queue being a claim
    # with an expiry rather than a waiver list: every entry ever written here has been removed
    # by its own staleness check, none by anybody noticing. PureV49 adds no table -- the leg
    # renumbering changes the ORDER of a list inside an existing row, not the schema -- so
    # this stays empty for it.
    #
    # FILLED A FOURTH TIME 2026-12-01, for the VESTA forge. `DispenserV8` adds exactly one
    # table to a module whose other seven are all on chain, so it takes the same separate-file
    # repair the three IgnisDistribution tables took one round earlier -- and for the same
    # reason: `NEW_MODULES` is per-MODULE, so using it here would un-suppress all eight
    # create-tables and abort the transaction on the first that already exists.
    #
    # Its sibling in this round took the OPPOSITE repair and the contrast is the useful part.
    # `AQP-DOM` is a module that has never been deployed, so all three of its tables are new,
    # the probe returns INCONCLUSIVE on all three (it cannot ask about a table whose module is
    # absent), and it belongs in the bundler's `NEW_MODULES` -- which is where it now is.
    # `Deploy/1_Pure/16_deploy.pact` was shipping `DOM|T|Epoch` COMMENTED OUT: the module would
    # have loaded, passed every signature check, and died on the first read of the epoch
    # history it exists to own. The V1 outage shape, caught by this tool.
    # FILLED 2026-12-02 FOR PureV55, the elite-capacity round, and it is the SIXTH time this
    # queue has been used -- every previous entry was removed by this tool's own staleness
    # report rather than by anyone remembering, which is the argument for the queue being a
    # claim with an expiry rather than a waiver list.
    #
    # BOTH ARE NEW TABLES ON MODULES THAT ARE ALREADY LIVE, which is precisely the case
    # `NEW_MODULES` cannot serve: it is per-MODULE, so using it for AQP-DOM or DSP would
    # un-suppress their other tables (P|T, P|MT, DOM|T|Epoch; DSP's nine) and abort the
    # transaction on the first that already exists. `AQP-DOM` was in `NEW_MODULES` for V52 --
    # correctly, the whole module was new then -- and was removed when V52 shipped. The same
    # module now takes the opposite repair, and the contrast is the useful part.
    #
    # The evidence that these will exist is the deploy file named below, not a probe: a table
    # whose DEPLOYED module does not declare it at all makes the chain answer "has no such
    # member", which is neither "absent" nor "exists", so the probe correctly reports
    # INCONCLUSIVE and records nothing.
    # EMPTIED 2026-12-03, BY THIS TOOL'S OWN STALENESS REPORT -- the seventh time, and not once
    # by anyone remembering. `AQP-DOM.DOM|T|Mint` and `DSP.VestaForge|Ledger` were queued for
    # PureV55 and both now EXIST on chain (`Deploy/LIVE-TABLES.json`, probed 2026-12-03), so
    # `--check` reported `STALE QUEUE ... now EXISTS on chain; remove it from SHIPPING` and went
    # red. That is the queue working as designed: a claim with an expiry, not a waiver list.
    #
    # PureV56 ADDS NO TABLE AND NEEDS NO ENTRY. It adds a COLUMN -- `DOM|Epoch.cap` -- to a
    # table that has been live since PureV52, which is a different hazard with a different
    # guard: `_newcolumnsafety.py`, and `03b_DOM.pact` was added to its watch list in the same
    # round. A column needs no `create-table` and would be invisible here.
    #
    # FILLED AN EIGHTH TIME 2026-12-04, FOR PureV60 -- the delegated-agency round. One table,
    # the same shape as every previous entry: NEW on a module that is ALREADY LIVE, so
    # `NEW_MODULES` cannot serve it (it is per-MODULE, and using it would un-suppress AQP-DSA's
    # seven existing create-tables and abort transaction 01 on the first one).
    #
    # WHAT IT IS FOR, because the table exists to avoid a cascade. `DSA|AgencyAdmin` is the
    # administrative overlay on an agency -- admin-name, slot-limit, topup-pct. A TABLE and not
    # three more columns on `DSA|Agency`, deliberately: a new field on a live table leaves every
    # existing row without it and `with-default-read` defaults an absent ROW, not an absent
    # FIELD, so a column would have needed a backfill over every agency that already exists. A
    # new table needs none, because every read of a missing row legitimately falls through.
    #
    # AND THE SCHEMA LIVES IN THE MODULE, NOT IN `AcquisitionSchemasV10`, which is the other
    # cascade this round declined -- see `08_DSA.pact` {3.2}. That has no bearing on this entry:
    # where a schema is declared does not change whether its table exists.
    # EMPTIED AN EIGHTH TIME 2026-12-04, HOURS AFTER IT WAS FILLED, and again by the tool
    # rather than by anyone remembering. `AQP-DSA.DSA|T|AgencyAdmin` was queued behind
    # `Deploy/PureV60/06_create-table_dsa_agency_admin.pact`; V60 was sent the same evening and
    # `--probe` now finds the table on chain (243 exist, 0 missing), so `--check` reported
    # `STALE QUEUE ... now EXISTS on chain; remove it from SHIPPING` and went red.
    #
    # EIGHT FOR EIGHT. Every entry ever written here has been removed by its own staleness
    # check, none by anybody noticing -- which remains the argument for the queue being a claim
    # with an expiry rather than a waiver list.
    #
    # THE NINTH ENTRY WAS WRITTEN AND THEN DELETED THE SAME DAY, 2026-12-05, WITHOUT EVER
    # BEING SENT -- and the reason belongs here because it is the only way this queue stays
    # short. `AQP-FVT.FVT|T|FarmTemplateBoost` was to hold the boost wiring of a farm's
    # latched exemplar, so a new member could be BUILT to match rather than merely compared.
    # Owner, on reading the round: *"we dont need a new table for this ... only a single new
    # field in the fvt properties"* -- and `FVT|FarmTemplate.exemplar-id` already WAS that
    # field, recording the member the template was taken from. The wiring is now derived live
    # off the exemplar by `URC_FarmTemplateBoostShape`.
    #
    # WHAT THE TABLE WOULD HAVE COST, beyond itself: every farm latched before it existed
    # would have read as NOT BUILDABLE and had to be RE-LATCHED by its owner before anyone
    # could build a member for it. Both live farms were in that state. Deriving instead of
    # snapshotting made them buildable with no migration and no owner action.
    #
    # THE LESSON IS NOT "PREFER DERIVED". The template's own doc says the ADMISSION snapshot
    # must stay a snapshot -- an exemplar owner must not be able to move what the farm admits
    # by editing their own score. Construction is the opposite case: what it builds is checked
    # against that snapshot anyway, so reading live is self-correcting. The question to ask is
    # which of the two a given reader is, and the first cut never asked it.
    #
    # FILLED AGAIN 2026-12-21 FOR PureV76, the AQP LONG/SHORT lane split, and it is the SAME
    # SHAPE as every entry above: a NEW TABLE ON A MODULE THAT IS ALREADY LIVE. `RPS` carries
    # twenty tables that exist and one that does not, and `NEW_MODULES` cannot serve it because
    # it is per-MODULE -- using it here would un-suppress all twenty-one and abort the
    # transaction on the first that already exists.
    #
    # Verified against mainnet rather than assumed, 2026-12-21:
    #     (describe-table ouronet-ns.RPS.FVT|T|RPS|Global) -> "EXISTS"            102 gas
    #     (describe-table ouronet-ns.RPS.FVT|T|RPS|Lanes)  -> "has no such member"
    # and the emitted round shows the suppression directly:
    #     Deploy/1_Pure/11_deploy.pact:5620   ;; (create-table FVT|T|RPS|Lanes)
    #
    # THIS TOOL FOUND IT, which is worth recording because the author of the change had already
    # written in the handoff that "nothing in the repo can enforce that ordering". That was
    # false. The gate reported `UNVERIFIED RPS.FVT|T|RPS|Lanes -- its create-table is suppressed
    # and no probe covers it` on the first run after the table was declared.
    #
    # TWO TABLES, NOT ONE, AND THE SECOND IS THE DANGEROUS ONE. `FVT|T|RPS|Lanes` backs an
    # OPT-IN twin -- nothing reads it unless a caller picks the SHORT variant. `FVT|T|ScoreEntities`
    # backs a reader this round switches the module's INTERNAL consumers onto
    # (`URC_InjectDenominatorFresh`, `URC_FarmInjectDenominatorFresh`, the presence recompute and
    # six more), because that scan was the only real one left on the stake path and it has no
    # crossover. So an empty `FVT|T|ScoreEntities` does not degrade, it LIES: every reader is
    # `with-default-read`, `[]` is indistinguishable from "this farm employs nobody", and an
    # inject over that denominator folds to 0.0 -- the 2026-11-25 `dsa-capture-units` shape,
    # where the money went silently to escrow and nobody earned.
    #
    # WHICH IS WHY THE CREATE AND THE BACKFILL ARE ONE TRANSACTION. Demonstrated in the REPL
    # before it was written that way: a module upgrade, a `create-table` and a direct admin
    # `write` all succeed in a single transaction, so there is never a block in which the table
    # exists and is empty. A second transaction would have left exactly that window.
    # EMPTIED 2026-12-22 BY THIS TOOL'S OWN STALENESS REPORT, the ninth time and not once by
    # anyone remembering. Both entries queued `RPS.FVT|T|RPS|Lanes` and `RPS.FVT|T|ScoreEntities`
    # behind PureV76's create-and-backfill transaction; the round shipped 2026-12-21 and `--probe`
    # now finds 246 of 246 suppressed tables on chain, so `--check` reported
    # `STALE QUEUE ... now EXISTS on chain` and went red. That is the queue working as designed:
    # a claim with an expiry, not a waiver list.
    #
    # ONE DETAIL WORTH KEEPING. Both entries named `Deploy/PureV76/04_MANUAL_create-and-backfill-
    # short-indexes.pact`, and by the time the round was cut that file had been RENAMED to
    # `03b_MANUAL_...` so it would sort between transactions 03 and 04. The registry was never
    # updated. Nothing caught it, because this tool only ever checks whether the TABLE exists --
    # the deploy-file path is prose to it. A registry keyed on a filename rots exactly like one
    # keyed on a function name; see `_ignis_deter_worksheet.py`, where the same shape silently
    # un-priced an operation in this same round.
    #
    # FILLED 2026-12-23 FOR PureV80, the allocation round. Two new AQP-SCORE tables carry the
    # DEB and booster-class allocations that make a score INCAPABLE of going stale -- the design
    # that deletes the whole detect-and-repair subsystem. AQP-SCORE is an EXISTING module, so
    # its create-tables are suppressed in upgrade mode and these two must ship in a manual
    # transaction, exactly like `FVT|T|RPS|Lanes` above.
    # ELITE|T|Orchestration -- one row, one boolean: whether TS01-C1's generic true-fungible
    # client ops refuse an Elite-Auryn id and redirect to TS02-C4. ELITE is live, so the
    # create-table is suppressed; `NEW_MODULES` cannot serve because it is per-MODULE and would
    # un-suppress ELITE's two policy tables, which DO exist -- and `create-table` fails when the
    # table already exists, so that would abort the first transaction carrying one.
    #
    # EMPTIED 2026-12-24 -- THE TENTH TIME, AND AGAIN BY THIS TOOL'S OWN STALENESS REPORT.
    # All three entries were queued behind `11_MANUAL_create-allocation-tables.pact`; that
    # transaction has been sent and `--probe` now finds 251 of 251 suppressed tables on chain
    # with 0 missing, so `--check` reported each of them as
    # `STALE QUEUE ... now EXISTS on chain; remove it from SHIPPING` and went red.
    #
    # TEN FOR TEN. Every entry ever written here has been removed by its own staleness check,
    # none by anybody remembering -- which remains the whole argument for the queue being a
    # CLAIM WITH AN EXPIRY rather than a waiver list. Note the contrast with `NEW_MODULES` in
    # `_deploybundle.py`, which has NO self-check: two of its entries outlived their rounds and
    # were found by the round that TRIPPED OVER THEM, the second one having predicted its own
    # failure in a comment nobody re-read. Same job, two mechanisms, and only one of them has
    # never needed a human to notice.
    #
    # WRITTEN AND THEN DELETED ON 2026-12-26, WITHOUT EVER BEING SENT -- PureV81, the
    # Elite-total choke point. Kept because the reason the entry disappeared IS the design, and
    # this queue is where the next person will look for it.
    #
    # Three tables were queued here: `DALOS|EliteIdSetTable` (the Elite-Auryn-class id cache),
    # `DALOS|EliteTotalTable` (the per-account running total that makes a single choke point
    # possible) and `DALOS|EliteSwitchTable` (its kill switch). All three are now FIELDS on tables
    # that already exist -- `elite-id-set` and `elite-choke-point` on `DALOS|PropertiesSchema`,
    # `elite-total` on `DALOS|AccountSchemaV2`, beside `ouroboros` and `ignis`.
    #
    # WHY, AND IT IS A DEPLOY WINDOW RATHER THAN TIDINESS. `with-default-read` defaults an absent
    # ROW; on an absent TABLE it ABORTS. The choke point reads the id cache on EVERY per-account
    # balance write of EVERY token in the system, so a new table would mean that between DALOS's
    # upgrade and this transaction every such write fails -- a chain-wide outage lasting however
    # long the gap is. Every previous entry in this queue was for a table read only by new code
    # paths; this one would have been read by the hottest path on chain, immediately.
    #
    # A FIELD ON A LIVE TABLE HAS NO SUCH WINDOW. An absent column answers `{}` and the reader
    # defaults it. Verified in a REPL before the change rather than assumed: `(read T k ["f"])` on
    # a row written before the column existed returns `{}`, an `update` creates the column, and
    # the read-back is correct. `DPTF::UR_Blessing` and `UR_Hibernation` are the same pattern in
    # this tree, added for the same reason.
    #
    # WHAT IT COSTS INSTEAD, because a field is not free: `elite-total` still needs a BACKFILL --
    # 0.0 is right for an account that never held Elite-Auryn and wrong for one that does -- and
    # the two `insert DALOS|AccountTable` sites had to carry the new column. A backfill is a
    # top-level fixup block (StoicSyntax 7.24), not a module function, so it leaves no permanent
    # dead surface. The hazard traded away was an abort; the hazard kept is a stale number that
    # `_elitedrift.py` reports.
}
# A MISSING TABLE HAS TWO CAUSES AND ONLY ONE SAFE REPAIR EACH.  Either it was never created --
# create it -- or the SOURCE RENAMED IT and the data sits under the old name, in which case
# creating the new name makes an empty table beside a populated orphan and the page looks fixed
# while the history is gone.
#
# Pact cannot tell them apart for you: a renamed table reports exactly what an uncreated one
# reports, "Table access failed because table ... was not found".  DALOS|StoaLedger reached a
# create-table list on that ambiguity; it is DALOS|KadenaLedger, renamed by commit 0b0ad318 --
# the same sweep that renamed the `kadena-konto` column and blanked the dashboard.  The column
# was reverted that day and the table was missed, because a renamed column throws on read while
# a renamed table merely looks absent.
#
# Keyed by the name the SOURCE must use; the value is what the name was changed FROM and why.
# `--check` fails if the source ever declares the abandoned name again.
RENAMED = {
    "DALOS.DALOS|KadenaLedger":
        ("DALOS|StoaLedger", "renamed by 0b0ad318 and reverted 2026-09-25. The chain holds "
                             "DALOS|KadenaLedger with every account's Stoa-key ledger. Never "
                             "create DALOS|StoaLedger -- revert the source and upgrade the "
                             "module instead (PureV2/16)."),
}


def suppressed():
    """Every (module, table) whose create-table the emitted round ships commented out."""
    out = []
    for deploy in sorted(glob.glob(os.path.join(PURE, "*.pact"))):
        text = io.open(deploy, encoding="utf8").read()
        for block in re.finditer(
                r';; --- tables for (\S+) \(\d+ defined\) ---(.*?)(?=\n;; ---|\n;; =====|\Z)',
                text, re.S):
            path, body = block.group(1), block.group(2)
            tables = re.findall(r';; \(create-table ([^)]+)\)', body)
            if not tables:
                continue
            src = glob.glob(os.path.join(ROOT, "**", path), recursive=True)
            if not src:
                continue
            module = re.search(r'^\(module\s+([A-Za-z0-9|_-]+)\s',
                               io.open(src[0], encoding="utf8").read(), re.M)
            if module:
                out += [(module.group(1), t) for t in tables]
    return sorted(set(out))


def exists_on_chain(module, table):
    code = f"(length (keys ouronet-ns.{module}.{table}))"
    cmd = json.dumps({
        "networkId": "stoa", "payload": {"exec": {"data": {}, "code": code}}, "signers": [],
        "meta": {"gasLimit": 1000000, "chainId": "0", "gasPrice": 1e-8, "sender": "",
                 "ttl": 600, "creationTime": int(time.time()) - 60},
        "nonce": str(time.time())}, separators=(",", ":"))
    digest = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    payload = json.dumps({"cmd": cmd,
                          "hash": base64.urlsafe_b64encode(digest).decode().rstrip("="),
                          "sigs": []}).encode()
    request = urllib.request.Request(NODE, data=payload,
                                     headers={"Content-Type": "application/json"})
    result = json.load(urllib.request.urlopen(request, timeout=45)).get("result", {})
    if result.get("status") == "success":
        return True
    message = str(result.get("error", {}).get("message", ""))
    if "Table access failed" in message and "was not found" in message:
        return False
    return None   # inconclusive -- do not record either way


def probe():
    rows, unknown = {}, []
    targets = suppressed()
    for module, table in targets:
        state = exists_on_chain(module, table)
        if state is None:
            unknown.append(f"{module}.{table}")
        else:
            rows[f"{module}.{table}"] = state
    io.open(REGISTRY, "w", encoding="utf8").write(json.dumps({
        "probed": time.strftime("%Y-%m-%d"),
        "node": NODE.split("/chainweb")[0],
        "note": "Written ONLY by _livetables.py --probe. Editing by hand reintroduces the "
                "assumption that lost eight tables in round V1.",
        "tables": dict(sorted(rows.items())),
    }, indent=1) + "\n")
    missing = sorted(k for k, v in rows.items() if not v)
    print(f"probed {len(targets)} suppressed table(s) against mainnet")
    for m in missing:
        print(f"  MISSING ON CHAIN  {m}")
    for u in unknown:
        print(f"  inconclusive      {u}")
    print(f"wrote {os.path.relpath(REGISTRY, ROOT)} -- "
          f"{sum(rows.values())} exist, {len(missing)} missing")
    return 0


def check():
    if not os.path.exists(REGISTRY):
        print(f"live tables: {os.path.relpath(REGISTRY, ROOT)} is absent. The round suppresses "
              f"create-table calls on an unverified assumption. Run --probe.")
        return 1
    known = json.load(io.open(REGISTRY, encoding="utf8"))["tables"]
    unverified, absent, queued = [], [], []
    for module, table in suppressed():
        key = f"{module}.{table}"
        if key in RENAMED:
            # Cannot be probed yet: the DEPLOYED module still declares the abandoned name, so
            # the chain answers "no such member" rather than reporting on the table. Verification
            # waits for the module upgrade that restores the declaration.
            queued.append(key)
        elif key in SHIPPING:
            # A TABLE THAT IS NEW IN THE PENDING ROUND CANNOT BE PROBED, and that is structural
            # rather than a gap in the probe. `exists_on_chain` distinguishes "table not found"
            # (absent) from success (exists) -- but for a table whose DEPLOYED module does not
            # declare it at all, the chain answers "has no such member", which is neither. The
            # probe correctly reports `inconclusive` and records nothing, so the key never
            # reaches `known` and fell into `unverified` below.
            #
            # This is the same situation RENAMED already handles one branch up, for the same
            # reason and with the same remedy: verification waits for the module upgrade. The
            # evidence that the table will exist is the deploy file named in SHIPPING, not a
            # probe -- and the stale-entry report below still catches the entry the moment a
            # later probe finds the table live, so this cannot rot into a permanent waiver.
            queued.append(key)
        elif key not in known:
            unverified.append(key)
        elif not known[key]:
            absent.append(key)
    stale = sorted(k for k in SHIPPING if known.get(k) is True)
    # A table in RENAMED must be declared under its ON-CHAIN name. If the abandoned name is back
    # in a source file, someone has re-run the rename and the data is about to be orphaned again.
    revived = []
    for key, (abandoned, _why) in RENAMED.items():
        module = key.split(".", 1)[0]
        for src in glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True) \
                 + glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True):
            body = io.open(src, encoding="utf8").read()
            if f"(module {module} " in body and f"deftable {abandoned}" in body:
                revived.append((key, abandoned, os.path.relpath(src, ROOT)))
    for key, abandoned, where in revived:
        print(f"  RENAME REDONE  {where} declares `{abandoned}` again. The chain's data is "
              f"under {key.split('.', 1)[1]}; creating the new name orphans it.")
    if revived:
        print("live tables: a table rename that was already reverted has come back.")
        return 1
    for k in unverified:
        print(f"  UNVERIFIED  {k} -- its create-table is suppressed and no probe covers it")
    for k in absent:
        print(f"  ABSENT      {k} -- suppressed, but the last probe found NO such table on "
              f"chain. It will never be created.")
    for k in queued:
        if k in RENAMED:
            print(f"  renamed     {k} -- holds the data under this name; NOT to be created. "
                  f"Probe again once the declaration is restored on chain.")
        else:
            print(f"  queued      {k} -- absent on chain, created by {SHIPPING[k]}")
    for k in stale:
        print(f"  STALE QUEUE {k} now EXISTS on chain; remove it from SHIPPING")
    if stale:
        print("live tables: the remediation queue names tables that are already created.")
        return 1
    if unverified or absent:
        print(f"live tables: {len(unverified)} unverified, {len(absent)} known-absent. "
              f"A suppressed create-table needs evidence; run --probe, and ship the absent "
              f"ones (Deploy/PureV2/15_deploy.pact is the pattern).")
        return 1
    dated = json.load(io.open(REGISTRY, encoding="utf8"))["probed"]
    print(f"live tables: clean -- {len(suppressed())} suppressed create-table(s), "
          f"{len(suppressed()) - len(queued)} confirmed on chain, {len(queued)} queued for "
          f"repair (probe dated {dated})")
    return 0


if __name__ == "__main__":
    if "--probe" in sys.argv:
        sys.exit(probe())
    if "--check" in sys.argv:
        sys.exit(check())
    print(__doc__)
