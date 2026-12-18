#!/usr/bin/env python3
"""_fixupcanon.py -- is a ONE-SHOT MIGRATION living on a module, where it can never be removed?

    python3 REPL/tools/_fixupcanon.py            # report
    python3 REPL/tools/_fixupcanon.py --check    # same, non-zero on a violation (gate-fatal)

WHY THIS EXISTS. StoicSyntax-Prefixes.md Sec 7.24 -- owner ruling 2026-11-10, RE-RULED
2026-12-01 -- says a one-shot migration or repair is a TOP-LEVEL BLOCK in the fixup transaction
and never a function on a module:

    "migrating/backfilling must not be done by writing functions. because these function remain
     there forever filling the module space up, being useless afterwards. Instead migration always
     is done by aquiring module admin, and writing directly at the table level whatever there is
     that needs writing. this is cannon."

THE REASON IS MECHANICAL. Pact cannot remove a definition from a deployed module; only a redeploy
WITHOUT it can. So a one-shot added to a module is permanent dead surface on every chain that
module lives on, and the only way to retire it is to pay for a whole module deploy.

AND THE RULE FAILED, WHICH IS WHY THERE IS NOW A TOOL. Sec 7.24 shipped with
"ENFORCED: by review". Twenty-one days later this repository added two more of exactly what it
forbids -- RPS.AA_MigrateDominanceLane and AA_MigrateDominanceUser, in the module whose size table
the ruling itself quotes. A census then found five, four of them predating the ruling and
therefore never reviewed against it, totalling 14,811 bytes:

    RPS        AA_MigrateMinInject, AA_MigrateDominanceLane, AA_MigrateDominanceUser   7,292 B
    AQP-FVT    AA_MigrateStreamEligible                                                1,176 B
    AQP-SCORE  AA_MigrateDriftLocked                                                   2,317 B
    STOAICO    A_MigrateGeneralFields + GOV|MIGRATE-GENERAL-FIELDS                     4,026 B

A rule whose enforcement line reads "by review" is a rule with no enforcement.

HOW IT DECIDES. A definition is a CANDIDATE when its NAME carries a migration word, or its @doc
says ONE-TIME/ONE-SHOT *and* mentions migrating, backfilling or repairing. A candidate is a
VIOLATION when it sits in the ADMIN band -- A_ / AA_ / Ap_ / AAp_ / UM_ -- or is a defcap whose
name carries MIGRATE.

The two halves of that are both load-bearing, and the band is what makes it precise rather than
noisy:

  * `UC_AQP|BackfillRowsForBeneficiary`, `URHC_AQP|ScoreBackfillNeeded` and eleven siblings carry
    the word and are pure reads or compute. They write nothing and retire nothing. Not flagged.
  * `CCp_BackfillScoreSlice` is a CLIENT recipe -- a paginated, permanent, user-callable operation
    that happens to be named after what it does. Not flagged.
  * `AA_MigrateDriftLocked` was an admin whole-table pass with no caller but a deploy step.
    Flagged, correctly, and now deleted.

Scanning for a WRITE FORM instead of the band was tried and is worse: `SWPI.A_RebuildGraph`
contains no `update`/`write`/`insert` at all -- it maps `SWPT::XE_UpdateGraph` over every swpair --
and is nonetheless a one-shot migration. The band catches it; a write scan does not.

EXCEPTIONS ARE REGISTERED WITH A REASON, AND THE REGISTRY IS CHECKED FOR ROT. An entry naming a
definition that no longer exists is reported as STALE and fails the check. That is the
`_patronslots.py` lesson, where five written excuses outlived their sites and the tool went on
consulting them: a stale exemption is a hole bound to a (file, name) pair, and the next definition
to reuse that pair inherits it.
"""
import io
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TREES = ("1_SOVEREIGN", "2_CITIZEN")

NAME_SIGNAL = re.compile(r"migrat|backfill|repair|fixup", re.I)
DOC_ONESHOT = re.compile(r"one[-\s]?time|one[-\s]?shot", re.I)
DOC_SUBJECT = re.compile(r"migrat|backfill|repair", re.I)
ADMIN_BAND = re.compile(r"^(?:[A-Za-z0-9|_-]*\|)?(?:AA|A|AAp|Ap|UM)_")

# ---------------------------------------------------------------------------------------------
# REGISTERED EXCEPTIONS -- (relative path, definition name) -> why it is NOT a one-shot migration.
#
# Only two kinds of reason are acceptable here, and they are different in kind:
#   1. "it is not a one-shot"  -- a permanent operation that happens to carry the word.
#   2. "it cannot be moved"    -- the write is only reachable from INSIDE the module, so a
#                                 top-level block physically cannot perform it.
# "we'll do it next round" is not a reason; put it in the round instead.
# ---------------------------------------------------------------------------------------------
EXCEPTIONS = {
    ("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/04_RPS.pact", "A_RepairLanePot"):
        "ITS ORIGINAL REASON WAS FALSE, CORRECTED 2026-12-06, AND THE ENTRY STANDS ON A "
        "DIFFERENT ONE. It used to read: the write it performs, WU_RpsGlobal|AvailableRewards, "
        "is behind `require-capability (SECURE)`, which a top-level block cannot acquire, so it "
        "PHYSICALLY CANNOT set the field. That is wrong. A top-level block does not need the "
        "`WU_` writer at all -- under `acquire-module-admin` it can `update` the table DIRECTLY, "
        "and SECURE never enters the picture because the capability lives inside the writer, not "
        "on the table. DEMONSTRATED, not reasoned: V67 repairs `unclaimed-count` on the SAME "
        "row of the SAME table that way, and `unclaimed-count` is guarded by `WU_RpsGlobal|UnclaimedCount` behind the same SECURE. Loaded under chain-id 0 in a fixture, the write "
        "reaches the DATABASE and fails on `No row found during update` -- an error AFTER "
        "authorisation, which is the proof authorisation was granted. Pinned by "
        "`Kursan/dsa-v60-tests.repl` <<V67-FIXUP>> and `dsa-grand-tour.repl` <<GT-STRAY>>. "
        "SO WHY IS IT STILL HERE: because it is NOT A ONE-SHOT, which is a reason 7.24 accepts "
        "and the false one obscured. See the paragraph below -- the condition it repairs is one "
        "the contract can still ENTER, so the door must remain reachable. A one-shot is retired "
        "by being sent once; this is not. THE ENTRY IS KEPT RATHER THAN REWRITTEN CLEAN so the "
        "next reader can see that a registered reason outlived its truth -- the same rot the "
        "patron-slot registry suffered when five entries outlived their sites. "
        "WHAT IT REPAIRS: a lane whose `available-rewards` has diverged from the tokens the "
        "shared AQP|SC_NAME custody account actually holds. Written 2026-12-05 for "
        "`OuroLpFarm|OURO`, which stood at -156.499164994671775788496640 after overpaying "
        "191.686907837766101012401524 out of sibling lanes. It MOVES NO TOKENS -- the transfer "
        "is a plain DPTF op the owner makes unaided -- and exists because an inject cannot "
        "repair a book (it raises the pot AND the claims by the same amount, leaving the gap "
        "exactly where it was). "
        "IT IS NOT A DEAD-SURFACE EXEMPTION. `UC_CapToPot` now refuses to fund anything from a "
        "negative pot, so any future divergence STOPS at the lane instead of draining siblings "
        "-- and the only way back from that state is this door. Retiring it would mean a lane "
        "could enter a condition the contract can detect and cannot leave.",
    ("1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact", "A_MigrateLiquidFunds"):
        "NOT A ONE-SHOT. A permanent operational entrypoint that moves the LiquidStaking float to "
        "a new STOA account -- an op the operator may need again at any time, gated on GAP being "
        "ON. It migrates FUNDS, not a row shape, and no schema field is involved.",
    ("1_SOVEREIGN/STAGE_01/2_Core/01_DALOS.pact", "GOV|MIGRATE"):
        "The capability for A_MigrateLiquidFunds above. Same reason.",
    ("1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact", "A_MigrateLiquidFunds"):
        "NOT A ONE-SHOT. LIQUID's half of the float migration above.",
    ("1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact", "GOV|MIGRATE"):
        "The capability for A_MigrateLiquidFunds above. Same reason.",
    ("1_SOVEREIGN/STAGE_01/3_Talos/01_TS01-A.pact", "DALOS|A_MigrateLiquidFunds"):
        "NOT A ONE-SHOT. The Talos wrapper for the float migration -- and a Talos wrapper is where "
        "a permanent op belongs, which is itself evidence this is not a fixup.",
    ("1_SOVEREIGN/STAGE_01/3_Talos/01_TS01-A.pact", "LIQUID|A_MigrateLiquidFunds"):
        "NOT A ONE-SHOT. The other Talos wrapper for the same op.",
    ("1_SOVEREIGN/STAGE_01/2_Core/16_SWPI.pact", "A_RebuildGraph"):
        "CANNOT BE MOVED, and this is the one genuine instance of that reason in the tree. It is "
        "a one-shot (#21H, rebuilds SWPT's adjacency graph from every existing swpair) and it "
        "writes NOTHING directly -- every write goes through `SWPT::XE_UpdateGraph`, which sits "
        "behind SWPT's `P|UEV_IMC` and is reachable only while `P|SWPI|CALLER` is actively "
        "composed. A top-level block cannot compose another module's capability, so the pass is "
        "not expressible outside SWPI. Its @doc already records why it lives in SWPI rather than "
        "SWPT (deploy order). Idempotent, so re-running is harmless.",
}


def defs_in(path):
    """[(name, kind, doc)] for every defun/defcap in a .pact file."""
    src = io.open(path, encoding="utf-8", errors="ignore").read()
    out = []
    for m in re.finditer(r"\(def(un|cap)\s+([A-Za-z0-9|_>\-]+)", src):
        kind, name = m.group(1), m.group(2)
        # the @doc, if the next non-space thing after the parameter list is one
        tail = src[m.end():m.end() + 4000]
        dm = re.search(r'@doc\s+"((?:[^"\\]|\\.)*)"', tail, re.S)
        doc = dm.group(1) if dm and dm.start() < 900 else ""
        out.append((name.split(":")[0], kind, doc))
    return out


def scan():
    bad, hits = [], []
    for tree in TREES:
        for d, _, fs in os.walk(os.path.join(ROOT, tree)):
            if os.sep + "Audit" in d + os.sep:
                continue
            for f in sorted(fs):
                if not f.endswith(".pact"):
                    continue
                p = os.path.join(d, f)
                rel = os.path.relpath(p, ROOT)
                for name, kind, doc in defs_in(p):
                    candidate = bool(NAME_SIGNAL.search(name)) or bool(
                        DOC_ONESHOT.search(doc) and DOC_SUBJECT.search(doc))
                    if not candidate:
                        continue
                    flagged = (kind == "cap" and "MIGRATE" in name.upper()) or \
                              (kind == "un" and ADMIN_BAND.match(name))
                    if not flagged:
                        continue
                    hits.append((rel, name))
                    if (rel, name) in EXCEPTIONS:
                        continue
                    bad.append((rel, name, kind))
    return bad, hits


def main():
    bad, hits = scan()
    seen = set(hits)
    stale = [k for k in EXCEPTIONS if k not in seen]
    check = "--check" in sys.argv

    print(f"fixup canon: {len(hits)} migration-shaped admin definition(s) in the tree, "
          f"{len(EXCEPTIONS)} registered, {len(bad)} unregistered")
    if not check:
        for rel, name in sorted(hits):
            tag = "  ok  " if (rel, name) in EXCEPTIONS else " !!!! "
            print(f"  {tag} {name:34s} {rel}")

    rc = 0
    if stale:
        print(f"\n  !! {len(stale)} STALE exception(s) -- the definition no longer exists:")
        for rel, name in sorted(stale):
            print(f"     {name}  in  {rel}")
        print("  !! Delete the entry. An exemption bound to a (file, name) pair that no longer")
        print("  !! exists is inherited by the next definition to reuse it.")
        rc = 1
    if bad:
        print(f"\n  !! {len(bad)} ONE-SHOT MIGRATION(S) ON A MODULE -- StoicSyntax-Prefixes.md 7.24:")
        for rel, name, kind in sorted(bad):
            print(f"     def{'cap' if kind == 'cap' else 'un'} {name}   {rel}")
        print("  !! Pact cannot remove a definition from a deployed module, so this is permanent")
        print("  !! dead surface. Move it to a top-level block in the round's own transaction:")
        print("  !!     (acquire-module-admin ouronet-ns.M)")
        print("  !!     (let* ((all (keys ouronet-ns.M.T)) ...) ...)")
        print("  !! The form, and the four properties it must have, are in 7.24; the assertions")
        print("  !! are REPL/modules/MIGRATION-CANON.repl. If it genuinely cannot be moved, add")
        print("  !! it to EXCEPTIONS in this file WITH THE REASON.")
        rc = 1
    if rc == 0:
        print("fixup canon: clean -- no one-shot migration is squatting on a module.")
    return rc


if __name__ == "__main__":
    sys.exit(main())
