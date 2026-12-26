#!/usr/bin/env python3
"""THE GATE — the one runner that decides whether the REPL suite is green.

    cd REPL && python3 _gate.py [-j N]

Two jobs, and the second is the one that matters:

  1. RUN every gate entrypoint in parallel and report assertions executed / failures.
     Wall time is the slowest single entrypoint, not the sum: a `pact` run opens no
     file for writing, so runs are independent OS processes with their own in-memory
     DB (verified with strace). See REPL_TEST_ARCHITECTURE.md Rule 1.

  2. PROVE no asserting file is orphaned. An assertion that nothing executes is not
     coverage -- it is decoration that reads as coverage to a ledger and to a human.
     Every .repl carrying assertions must be reachable from a gate entrypoint or be
     explicitly, justifiably excluded below. Anything else fails the gate.

Job 2 exists because job 2 was missing. In P1 the four deb-staleness-* drivers were
archived on an "assertion-free" heuristic -- true of the drivers themselves, false of
what they LOAD. They were the only path to [6.2.7]_AQP-DEB-MTX and the [6.2.8*]
family, and moving them also broke their relative (load "Stage00_Sanboxes.repl")
paths, so they could not have run even in place. ~125 assertions silently left the
suite and the ledger never noticed, because the ledger counts files, not execution.
"""
import argparse, collections, glob, os, re, shutil, subprocess, sys, tempfile, time

# The pact binary. Resolved once, with an env override, because a PATH that lacks ~/.local/bin
# is a common way for the gate to "fail" for a reason that has nothing to do with the suite.
PACT = (os.environ.get("PACT")
        or shutil.which("pact")
        or os.path.expanduser("~/.local/bin/pact"))
if not os.path.exists(PACT) and not shutil.which(PACT):
    sys.exit("gate: cannot find the `pact` binary. Set PACT=/path/to/pact.")

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# --- the gate ------------------------------------------------------------------------------
# The Kursan/ suites and the _scratch_ audit proofs are HERE, not in EXCLUDED. They used to be
# excluded wholesale ("one-off finding-verification harnesses") which hid 343 assertions --
# including dsa-capture-tests (68) and aqp-info-tests (69) -- while regressions/MANIFEST.md
# listed many of the SAME files as runnable and regressions/run.sh ran them. A second runner the
# first one excludes is exactly what RULE 4 forbids: regressions/run.sh is deleted and these are
# gate entrypoints now.
KURSAN = [
    # The seven verify-finding harnesses, re-included 2026-09-11 after the two G3 causes were fixed
    # (see the note in EXCLUDED below). Each verified to load standalone before being added here.
    # RE-ADDED 2026-11-26 -- lost to a blanket `git checkout -- REPL/` while reverting
    # fixture work; `REPL/tools/` is inside `REPL/`, so the checkout took the gate with it.
    # The orphan check is what caught it: the suite was "written, passing, executed by
    # NOTHING", which is the exact state that check exists to refuse.
    "Kursan/farm-mixed-scores.repl",
    "Kursan/_verify_finding_DPDC-F-S_47L-51L_empty_definition_guards.repl",
    "Kursan/_verify_finding_DPDC-I_33M_makeid_same_block_collision.repl",
    "Kursan/_verify_finding_DPDC-S_30M_enable-frag-active-gate.repl",
    "Kursan/_verify_finding_DPDC-S_31M_primordial_element_bounds.repl",
    "Kursan/_verify_finding_DPDC-S_32M_hybrid_constituent_order.repl",
    "Kursan/_verify_finding_DPDC-UDC-S_38M_sentinel_unreachable.repl",
    "Kursan/_verify_finding_DPDC_34M_empty_nonces_with_supplies.repl",
    # Open finding (2026-09-11): TFT multi-transfer dies on an EMPTY leg list, reachable via
    # ATSU royalty withdrawal on a pool with nothing accrued. Loads Stage-1 deploys only.
    "Kursan/_verify_finding_EMPTY-LIST_01_index_iterating_cumulators.repl",
    # Security claim (2026-09-11): TS01-C2 ORBR|C_WithdrawFees' @doc says "Only the Token Owner
    # can withdraw these fees" -- true, and previously untested. Needs the [6.2]_DPTF chain,
    # the only one that produces a token with ACCRUED fees. Found by _docclaims.py.
    "Kursan/_verify_finding_ORBR-FEE_01_withdraw_ownership.repl",
    "Kursan/AQP-scale-inject.repl",
    "Kursan/AQP-scale-sweep.repl",
    "Kursan/AQP-scale-vacate.repl",
    "Kursan/AQP-stream-tests.repl",
    "Kursan/AQP-sweep-single-tx.repl",
    "Kursan/aqp-info-tests.repl",
    "Kursan/dsa-agency-tests.repl",
    "Kursan/dsa-capture-tests.repl",
    "Kursan/dsa-fee-tests.repl",
    "Kursan/dsa-grand-tour.repl",
    "Kursan/dsa-hetero-split-tests.repl",
    "Kursan/dsa-model-tests.repl",
    "Kursan/dsa-two-agencies.repl",
    "Kursan/dsa-v60-tests.repl",
    "Kursan/_verify_finding_DPDC-C_24M_fragment_credit_amount.repl",
    "Kursan/_verify_finding_DPDC-N_12Hc_set_instance_lock.repl",
    "Kursan/_verify_finding_DPDC-R_13H_unfreeze_release_valve.repl",
    "Kursan/_verify_finding_DPDC-S_15H_multiplier_bound.repl",
    "Kursan/_verify_finding_DPDC-S_C1_update_multiplier.repl",
    "Kursan/_verify_finding_DPDC_12Hb_metadata_caps.repl",
]
# Audit proofs that live in REPL/ root under the _scratch_ prefix. The prefix is excluded as a
# class (most _scratch_ files really are one-question probes with no assertions); these six are
# named individually because regressions/MANIFEST.md calls them runnable audit proofs, and a
# finding's regression test that nothing runs is not a regression test (RULE 7).
SCRATCH_PROOFS = [
    "_scratch_dptf_m6_urhibernation_purefetch.repl",
    "_scratch_ts01a_n3_treasury_gate_check.repl",
    "_scratch_udalos_h1_msdc.repl",
    "_scratch_ulst_75l_stringpresence_empty.repl",
    "_scratch_ulst_m20_uev_izunique.repl",
    "_scratch_urs_m18_overblock.repl",
]
GATE = (["ZALL.repl", "AQP-FULL.repl", "AQP-core-vct.repl", "triplet-collect-golden.repl",
         # ADDED 2026-10-26 with the Coil/Coil collect ladder. It is the ONLY thing in the tree
         # that executes XI_1|HeterogeneousLaneRoute at all, and the only thing that compares
         # RPS.URC_CollectLadderPreview against the balance deltas a collect actually produces --
         # a client amount preview nothing diffs against execution is a fourth copy of the ladder
         # waiting to drift (Audit/module-audits/AQP/MULTIPLET-COLLECT-OPTIMISATION.md §3).
         "ladder-preview-groundtruth.repl",
         "launchpad-groundtruth.repl", "Stage00b_Run.repl", "Stage00b_RunGas.repl",
         # THE COIN UPGRADE CANARY. It loads the PRE-UPGRADE coin, seeds a vault row in the old
         # schema, applies the current coin as an upgrade, and runs the COINBASE against that row.
         # No other suite can reach that state: every ordinary fixture builds its rows with the
         # new module already loaded, and `insert` always supplies every field, so a fresh row can
         # never be missing one. On 2026-11-09 that blind spot let a new-field read reach the
         # coinbase, which aborts on every block -- chain 0 stopped producing, and because a
         # transaction needs a block the repair could not be sent at all. ~16h halt, fleet-wide
         # rollback. This file is the one place that failure is reproducible offline.
         "CANARY-coin-upgrade.repl",
         # THE V81 BACKFILL CANARY, and it is here for the reason StoicSyntax 7.24 states as the
         # COST of its own rule: a one-shot repair must live as a top-level block rather than a
         # module function, and "moving the logic out of the module moves it out of every suite
         # that loads the module." So this loads `Deploy/PureV81/17_MANUAL_backfill-elite-totals.pact`
         # ITSELF -- what the gate runs is byte-for-byte what gets sent.
         #
         # IT CORRUPTS THREE ROWS FIRST, which is the half that makes it mean anything: a backfill
         # run against already-correct state passes while doing nothing, and that is
         # indistinguishable from one that does nothing at all. That design caught a real defect
         # the hour it was written -- the block repaired only NON-ZERO holders, so a row wrongly
         # set to a non-zero value while the truth was zero stayed wrong forever. Correct for a
         # seed, broken for a repair, and the file advertises itself as both.
         "CANARY-v81-backfill.repl"]
        + sorted(glob.glob("deb-staleness-*.repl"))
        # modules/UNITY-EMISSION.repl is DROPPED here: it is an INCLUDE, loaded by
        # unity-harness.repl after the Stoa sandbox and UNITY are staged. Run standalone by this
        # glob it dies on line 27, `Namespace not found: stoa-ns`, and reports BROKEN with 0
        # assertions -- which is how it sat from the day it was generated, because the gate had
        # not been run since. Its 214 oracle vectors ARE coverage; they reach the gate through
        # the harness entrypoint added below, not through this glob.
        + sorted(f for f in glob.glob("modules/*.repl")
                 if os.path.basename(f) != "UNITY-EMISSION.repl")
        # UNITY. Added 2026-11-19, and it closes the orphan this gate had been reporting: the
        # harness was "written, passing, executed by NOTHING", so a green gate said nothing
        # whatever about the module. It stages its own sandboxes (Stage 00 -> Stage 01 -> UNITY)
        # and runs standalone in ~3s, so there is no reason for it to sit outside.
        + ["unity-harness.repl"]
        # RED TEAM. Globbed like modules/, so a new attack file is gated the moment it exists and
        # cannot sit outside the suite unnoticed -- which for adversarial work matters more than
        # for constructive work: an attack nobody runs is indistinguishable from an attack that
        # was refused. Underscore-prefixed files here are scratch and are rejected by the same
        # guard that policies modules/ (see the scratch check in main()).
        + sorted(f for f in glob.glob("RedTeam/*.repl")
                 if not os.path.basename(f).startswith("_"))
        + KURSAN + SCRATCH_PROOFS)

# --- what is deliberately NOT gated, and why ------------------------------------------------
# Each entry must carry a reason. "It is slow" is not a reason; "it is an alternative path to
# something already gated" is. Reviewing this list IS reviewing the suite's honesty.
EXCLUDED = [
    ("archive/",       "retired probes; kept for provenance, not run"),
    # G3 order-dependence — RESOLVED 2026-09-11, all seven harnesses re-included.
    #
    # They failed standalone for TWO independent reasons, not the one this note used to name:
    #
    #   1  BRANDING TIME. BRD allows an upgrade only under 15 days of remaining premium
    #      (04_BRD.pact:258). THREE suites called it unconditionally -- [6.1.4]_DPDC-NF:333,
    #      [6.1.6]_DPOF:73, [6.1.7]_DPSF-UPDATES:97 -- and each aborted its whole file wherever the
    #      flag was still fresh. All three now ask BRD's own question and skip when the upgrade is
    #      not yet permitted. Each is a print-only smoke step; verified no-ops in the gated chains.
    #
    #   2  CREATE-ROLE OWNERSHIP. DPSF set definitions reach DPDC-C|C>REGISTER-NONCES, which enforces
    #      ownership of the collection's NFT CREATE-ROLE account (DPDC-C.pact:288, UR_Verum5) -- not
    #      the collection owner. DHCD is owned by ANHD but its create role sits with EMMA, so two
    #      harnesses signing only as the patron failed a gate unrelated to the patron. Both now sign
    #      as both.
    #
    # A third harness (_DPDC-I_33M) also asserted an outcome the code does not produce: it expected a
    # same-ticker NFT issuance to SUCCEED because DPNF and DPSF have separate properties tables. It
    # aborts instead, in BRD|BrandingTable -- which is keyed on the bare id and SHARED across every
    # collection type, so per-type separation does not give cross-type id independence. Now pinned as
    # the behaviour it actually has.
    # REASON CORRECTED 2026-09-14. It previously read "fails inside its own VCTGAS probe module --
    # same known breakage as VCT-gas-sweep.repl", which is not what happens and was never checked.
    # The file dies at its FIRST load, before any Ouronet code runs:
    #     pact: Kursan/Stage00_Sanboxes.repl: openFile: does not exist
    # Its loads are written relative to the REPL root (`(load "Stage00_Sanboxes.repl")`) while it
    # lives in Kursan/, where every working sibling uses `../`. It was moved into Kursan/ and its
    # paths were never fixed, so it has never run from here at all. A wrong exclusion reason is
    # worse than no reason: it sends the next person to debug a probe module that is never reached.
    # NOT repaired, because nothing is lost by leaving it: [6.2.6]_AQP-VCT-GAS.repl is loaded by
    # three LIVE gate entrypoints (Kursan/AQP-scale-{inject,vacate,sweep}.repl), so its coverage is
    # in the gate regardless. Repair it only if the comprehensive driver is wanted for its own sake.
    ("Kursan/VCT-comprehensive.repl",
                       "load paths are relative to the REPL root but the file lives in Kursan/, so "
                       "it aborts on its first (load) -- verified 2026-09-14; its [6.2.6] coverage "
                       "is already in the gate via the three Kursan/AQP-scale-*.repl entrypoints"),
    ("Kursan/table-write-partial-test",
                       "Pact-semantics scratch probes about partial table writes; their expects "
                       "are deliberately unsatisfied experiments, not suite assertions"),
    ("fixtures/",      "loaded BY testers, never standalone"),
    ("regressions/",   "MANIFEST.md only -- documentation; the proofs it lists are gate entrypoints"),
    ("_scratch_",      "single-question scratch probes"),
    ("_probe",         "single-question scratch probes"),
    # 2026-09-14: the 18 UNGATED probes that used to sit at the REPL root were moved into
    # archive/, which is excluded for the same reason ("retired probes, kept for provenance").
    # The SIX gated ones in SCRATCH_PROOFS above stay at the root, because they ARE coverage and
    # a reader should not have to know that one archive/ file is live and seventeen are not.
    ("_audit_",        "one-off audit baselines; archive/_audit_ats_baseline.repl does not run "
                       "to completion, so its 32 assertions are NOT coverage"),
    # STALE AND NON-LOADING, confirmed 2026-11-22 -- not merely "a draft". It hand-rolls the
    # Stage 1 load order (so it never gained UNITY, which LIQUID binds) AND names interface
    # versions that no longer exist: `OuronetDalosV1`, `TalosStageOne_ClientOneV1`. It has been
    # dead for long enough that nobody noticed, which is the cost of an exclusion: an excluded
    # file that breaks is indistinguishable from an excluded file that works. Kept excluded
    # rather than deleted because it is somebody's draft; repair or delete is an owner call.
    ("_cov_draft",     "coverage tooling draft -- STALE, does not load (see note above)"),
    ("Stage_01/[6.2+3]_DPTF-SWP_Issuance-Only.repl",
                       "ALTERNATIVE to [6.2]+[6.3], both of which ZALL runs"),
    # NOT ("Stage00b_") as a class: that fragment also caught Stage00b_Run.repl and
    # Stage00b_RunGas.repl, the DRIVERS, so 51 working assertions sat outside the gate because
    # the exclusion was written against a filename prefix instead of a role. The two suites
    # below are loadable-only (their headers say "after Stage00_Sanboxes.repl"); the drivers
    # that load them are gate entrypoints.
    ("Stage00b_StoaBulkTests.repl",    "loaded BY Stage00b_Run.repl, which IS gated"),
    ("Stage00b_StoaBulkGasTests.repl", "loaded BY Stage00b_RunGas.repl, which IS gated"),
    ("Stage_02/[6.2.6]_AQP-VCT-GAS.repl",
                       "gas-ladder BENCHMARK (3 fits-in-2M assertions, not correctness). Its only "
                       "loader VCT-gas-sweep.repl was archived on the assertion-free heuristic; "
                       "restored 2026-09-09 with paths repaired, but it still fails INSIDE its own "
                       "VCTGAS probe module (XI_ProbeDpsf -> XI_MeasureVacateChunk). Excluded with "
                       "that breakage NAMED rather than hidden -- see VCT-gas-sweep.repl"),
    ("VCT-gas-sweep.repl",
                       "driver for the above; same known breakage"),
    ("AQP-comprehensive.repl",
                       "byte-identical LOAD SET to AQP-FULL.repl, which IS gated -- one of the "
                       "two is redundant and should be deleted"),
    ("vst-harness.repl", "exploratory VST harness superseded by modules/VST.repl"),
    ("Stage_01/[6.10]_PYTHIA-flush-gas-probe.repl", "gas probe, not a correctness suite"),
    ("Stage_02/OF-stake-smoke.repl", "smoke driver over gated suites"),
]

LOAD = re.compile(r'^\s*\(load\s+"([^"]+)"', re.M)
ASSERT = re.compile(r'\(expect\s|\(expect-failure')

def strip_comments(src):
    out, in_str, esc, i, n = [], False, False, 0, len(src)
    while i < n:
        c = src[i]
        if in_str:
            out.append(c)
            if esc: esc = False
            elif c == '\\': esc = True
            elif c == '"': in_str = False
            i += 1
        elif c == '"': in_str = True; out.append(c); i += 1
        elif c == ';':
            while i < n and src[i] != '\n': out.append(' '); i += 1
        else: out.append(c); i += 1
    return ''.join(out)

def read(p):
    try: return strip_comments(open(p, errors='ignore').read())
    except OSError: return ""

def closure(root):
    seen, stack = set(), [os.path.normpath(root)]
    while stack:
        p = stack.pop()
        if p in seen or not os.path.exists(p): continue
        seen.add(p)
        for m in LOAD.finditer(read(p)):
            stack.append(os.path.normpath(os.path.join(os.path.dirname(p), m.group(1))))
    return seen

def excluded(p):
    return next((why for frag, why in EXCLUDED if frag in p), None)

def run_one(path):
    t0 = time.time()
    r = subprocess.run([PACT, path], capture_output=True, text=True)
    out = r.stdout + r.stderr
    res = {"path": path, "secs": time.time() - t0,
           "pos": out.count("Expect: success"),
           "neg": out.count("Expect failure: Success"),
           "fail": out.count("FAILURE:"),
           "ok": "Load successful" in out and "Load failed" not in out,
           "tail": "\n".join(l for l in out.splitlines() if "FAILURE:" in l)[:2000]}
    # RECORDED HERE AND NOT AT THE CALL SITES, because there are two of them -- the --live
    # as_completed loop and the batch ex.map -- and a recorder wired to one of them would be
    # silent under the other flag. One emit, both paths.
    try:
        import _gatevents as EV
        if EV.active():
            EV.suite(res)
    except Exception:
        pass
    return res

GATE_RECEIPT = "/tmp/.ouronet-gate-receipt.log"


# ──────────────────────────────────────────────────────────────────────────────────────────────
# SINGLE-RUN LOCK -- because the gate MUTATES THE TREE and two runs corrupt each other
# ──────────────────────────────────────────────────────────────────────────────────────────────
#
# Added 2026-10-10 after a FALSE RED cost an investigation. Two gates were running at once; one
# reported:
#
#     DRIFT: IGNIS-PRICE-SHEET.md -- 2 line(s)
#     -| `C_Issue` | ... | **>= 1001** | ...        (committed)
#     +| `C_Issue` | ... | **>= 1000** | ...        (regenerated)
#
# There was no drift. `1001` is the string `_pricesync.py --selftest` DELIBERATELY writes over
# `1000` to prove its own checker catches a perturbed figure; it restores the file in a `finally`.
# The other gate's `--check` simply read the artefact inside that window. The gate runs
# `--selftest` on every tool that has one, and several of those selftests write tracked files, so
# a concurrent run observes another run's deliberate corruption and reports it as real.
#
# WHY THIS IS WORSE THAN LOST TIME. The diff names a published PRICE and reads as authoritative.
# Resolving it the obvious way -- make the artefact say what the "committed" side said -- commits
# `>= 1001`, a wrong price in the published sheet, with a green gate afterwards. A false RED that
# tells you exactly which wrong edit to make is more dangerous than a false GREEN.
#
# A STALE LOCK IS NOT TREATED AS A LOCK. `atexit` releases on every normal and `sys.exit` path
# but not on SIGKILL -- and this session has killed its own shells with `pkill -f` twice. So a
# dead owner is taken over rather than obeyed, because a lockfile nobody owns must not wedge the
# gate forever. It warns when it does, since a gate killed mid-selftest may have left a
# perturbed artefact behind, and `git diff` on the generated files is how you find out.
def _acquire_gate_lock():
    import atexit, hashlib
    tag = hashlib.sha256(os.getcwd().encode()).hexdigest()[:12]   # per-checkout, not per-machine
    lock = os.path.join(tempfile.gettempdir(), f"ouronet-gate-{tag}.lock")
    while True:
        try:
            fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o644)
            os.write(fd, f"{os.getpid()}\n".encode())
            os.close(fd)
            break
        except FileExistsError:
            try:
                owner = int(open(lock).read().split()[0])
            except (ValueError, IndexError, OSError):
                owner = -1                                        # unreadable == not an owner
            alive = owner > 0
            if alive:
                try:
                    os.kill(owner, 0)
                except OSError:
                    alive = False
            if alive:
                sys.exit(
                    f"GATE REFUSED: another gate is already running in this checkout "
                    f"(pid {owner}, lock {lock}).\n"
                    f"   The gate's tool selftests WRITE tracked files, so a second run reads "
                    f"another run's\n   deliberate perturbations and reports them as drift. "
                    f"Wait for pid {owner} to finish.\n"
                    f"   If it is gone, delete {lock}.")
            print(f"   note: took over a stale gate lock from dead pid {owner}. A gate killed "
                  f"mid-selftest\n         can leave a generated artefact perturbed -- check "
                  f"`git diff` on the generated files.", flush=True)
            try:
                os.unlink(lock)
            except OSError:
                pass
    atexit.register(lambda: (os.path.exists(lock) and os.unlink(lock)) or None)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("-j", type=int, default=os.cpu_count())
    ap.add_argument("--audit-only", action="store_true", help="orphan check only, run nothing")
    ap.add_argument("--live", action="store_true",
                    help="stream each entrypoint as it finishes, instead of one table at the end")
    # MACHINE-READABLE RUN RECORD, additive. Everything the gate prints stays exactly as it was;
    # this writes a parallel NDJSON stream for a renderer. See tools/_gatevents.py for why the
    # alternative -- regexing this file's prose -- is the wrong shape.
    ap.add_argument("--events", nargs="?", const="", default=None, metavar="PATH",
                    help="also write an NDJSON event stream (default: Audit/gate-runs/<stamp>.ndjson)")
    a = ap.parse_args()

    if a.events is not None:
        import _gatevents as EV
        print(f"events: {EV.start(a.events, sys.argv[1:], a.j)}", flush=True)
        EV.wrap_subprocess()
        # A FAILED RUN MUST STILL CARRY A VERDICT. Phase 1 is fail-fast: 61 checks, each ending
        # on sys.exit("GATE FAILED: ..."), so the red path never reaches the bottom of main().
        # Without this hook a renderer sees a run that simply stopped, which is how a crash
        # looks -- and the one state the operator most needs named is the one that would be
        # missing. SystemExit carries the message the gate chose; it is the verdict.
        import atexit
        def _hook(exc_type=None, exc=None, tb=None):
            if EV.active():
                EV.abort("terminated before a verdict was written")
        atexit.register(_hook)
        _real_exit = sys.exit
        def _exit(code=0):
            if EV.active() and isinstance(code, str):
                EV.abort(code)
            _real_exit(code)
        sys.exit = _exit

    # FRESHNESS HEADER, flushed before any work. This exists because of a real incident on
    # 2026-09-14: the gate was launched as `cd REPL && ... python3 _gate.py > /tmp/gateN.log`
    # from a shell ALREADY inside REPL/. The `cd` failed, `&&` short-circuited, _gate.py never
    # ran -- and a log from a PREVIOUS session was still sitting at that path, ending in
    # "GATE GREEN". The trailing `; echo rc=$?` reported success for the echo. A stale green was
    # read as a fresh green and a genuine failure ([6.1] TX-IGC-008) stayed hidden for hours.
    #
    # Two properties fix that, and both are needed. This line is written FIRST and flushed, so a
    # log that lacks it never started; and it carries a wall-clock stamp, so a log that is merely
    # OLD is visible as old without having to stat the file. Anything reading a gate log -- human
    # or otherwise -- should check this line before believing the verdict at the bottom.
    # (No cwd guard here: line 35 already chdirs to this file's own directory, so the gate is
    # cwd-INDEPENDENT -- `python3 REPL/_gate.py` works from anywhere and the `cd REPL &&` that
    # caused the incident was never needed in the first place. A guard on cwd would be unreachable
    # code dressed as protection, which is the same shadowed-guard pattern _shadowed.py exists to
    # find. The header below is the whole defence, and it is sufficient: no header, no run.)
    print(f"GATE RUN STARTED {time.strftime('%Y-%m-%d %H:%M:%S')} "
          f"(pid {os.getpid()})", flush=True)

    _acquire_gate_lock()

    # Scratch probes. Iterating on this suite means dropping a throwaway loader in modules/ to see
    # what a function does; modules/*.repl is GLOBBED into the gate, so a forgotten one runs as a
    # real entrypoint. That happened -- a probe full of deliberately-wrong expected messages failed
    # the gate 200 seconds in. Failing here instead costs nothing and names the file. Convention:
    # anything in modules/ starting with `_` is scratch and must be deleted before a gate run.
    # `Kursan/` is globbed too, and on 2026-09-12 a probe landed there instead of in modules/ --
    # outside this guard's reach. Kursan's own underscore files follow one convention,
    # `_verify_finding_*`, so anything else starting with `_` there is scratch by the same rule.
    # (The orphan check later would also catch an asserting leftover, but only AFTER the orphan scan
    # and with a message about reachability rather than "you forgot to delete this".)
    _scratch = (sorted(glob.glob("modules/_*.repl"))
                + sorted(glob.glob("RedTeam/_*.repl"))
                + sorted(f for f in glob.glob("Kursan/_*.repl")
                         if not os.path.basename(f).startswith("_verify_finding_")))
    if _scratch:
        sys.exit("GATE FAILED: leftover scratch loader(s) -- delete before running:\n"
                 + "\n".join(f"   {x}" for x in _scratch))

    # The Stage-Z testing variant is GENERATED from canonical (see _stagez_variant.py). If canonical
    # moved and the variant was not regenerated, the STAGE-Z assertions are testing a stale copy and
    # would still go green -- so this must fail the gate, not warn.
    _sv = subprocess.run([sys.executable, "tools/_stagez_variant.py", "--check"],
                         capture_output=True, text=True)
    if _sv.returncode != 0:
        print(_sv.stdout + _sv.stderr)
        sys.exit("GATE FAILED: Stage-Z testing variant is stale vs canonical.")

    # BATCH LADDER TILING. The citizen minters encode their mint plan as literals inside one-line
    # A_StepNN / A_FixNN wrappers, and no .repl can read a literal -- it can only execute a rung.
    # So a mis-tiled ladder (gap, overlap, or an over-budget rung that cannot fit in a transaction)
    # is invisible to the suite no matter how green it is. Found exactly that on 2026-09-14:
    # NOSFERATU A_Fix01 read `Legendary 1 100` against its twin A_Step01's `1 70`, double-covering
    # thirty positions. Static property, static check, and it fails the gate rather than warning.
    _ld = subprocess.run([sys.executable, "tools/_ladder.py", "--check"], capture_output=True, text=True)
    if _ld.returncode != 0:
        print(_ld.stdout + _ld.stderr)
        sys.exit("GATE FAILED: a citizen minter batch ladder does not tile its collection.")

    # WRONG-COLUMN PROJECTIONS. A projecting `read` naming a column its table's schema lacks is
    # not an error in Pact -- it returns {} and fails one call later as `Key "x" not found in
    # object: {}`, which reads like a missing ROW. Found exactly that in AOZ (UR_NonFungible
    # projected the SemiFungible column), where it made a registry write-only through the public
    # interface. Total failures delete their own evidence: a function that never works is never
    # called, so no test is left to notice. Static shape, static check.
    _cp = subprocess.run([sys.executable, "tools/_colproj.py", "--check"], capture_output=True, text=True)
    if _cp.returncode != 0:
        print(_cp.stdout + _cp.stderr)
        sys.exit("GATE FAILED: a projecting read names a column its table does not have.")

    # RED-TEAM HEADER INTEGRITY. Every block in RedTeam/ must carry a parsable FAMILY/STATUS
    # header, because the attack register is built from those and an attack that is not counted
    # may as well not have been run. This fails the gate rather than warning: a malformed header
    # silently shrinks the register, and a shrinking register looks exactly like a clean one.
    _rt = subprocess.run([sys.executable, "tools/_redteam.py", "--check"], capture_output=True, text=True)
    if _rt.returncode != 0:
        print(_rt.stdout + _rt.stderr)
        sys.exit("GATE FAILED: a RedTeam/ block has a malformed or duplicate attack header.")

    # FIGURE SYNC. The narrative audit documents restate REPL_SUITE_STATS.md's headline numbers
    # inline, because a published paper wants the figure on the page rather than a cross-reference.
    # Those two copies drifted apart FOUR TIMES during 2026-09-14/15, and on the fourth the stale
    # copy was `gate entrypoints | 77` sitting in the round report's HEADLINE TABLE -- a number from
    # before the RedTeam suites existed, in a document that said 86 three other times. Each earlier
    # reconciliation had grepped for the specific stale values already known about, which finds the
    # drift you suspect and not the drift you do not. Fatal, because a stale figure reads exactly as
    # authoritative as a fresh one, and this is the project's own rule about quoted numbers.
    _fs = subprocess.run([sys.executable, "tools/_figuresync.py", "--check"], capture_output=True, text=True)
    if _fs.returncode != 0:
        print(_fs.stdout + _fs.stderr)
        sys.exit("GATE FAILED: an audit document quotes a figure the generated stats do not support.")

    # CHAPTER FIGURES -- the published Integration chapter quotes the REGISTRY, which is
    # regenerated from the chain. Fifteen of its numbers therefore have an expiry date nobody can
    # see. Same treatment as the price sheet and the ARCHITECTURE figures: recompute and compare.
    # It is written to be PUBLISHED, where a wrong number outlives anyone's memory of how it was
    # obtained -- and the chapter's own front matter promises every figure was read, not
    # remembered, which is a promise only a check can keep.
    _cf = subprocess.run([sys.executable, "tools/_chapterfigures.py"],
                         capture_output=True, text=True)
    if _cf.returncode != 0:
        print(_cf.stdout + _cf.stderr)
        sys.exit("GATE FAILED: the Integration chapter quotes a figure the registry does not support.")

    # PRICE SYNC -- the GENERATED pricing artefacts must equal what their generators emit.
    # _figuresync guards ARCHITECTURE/*.md against the suite stats; it does not look at
    # IGNIS-PRICING/, and that is exactly where the worst rot was found on 2026-09-15: both
    # generators had been DEAD since the tools move, the artefacts were stale by the X-04 rename,
    # and their `Regenerate:` lines had been hand-corrected to name a command that crashed.
    # UNITY'S TWO ACCOUNT SYSTEMS. The module is a Stoa fungible keyed by CHAINWEB accounts
    # that contains a vault keyed by OURONET accounts, and the two are indistinguishable in a
    # signature. On 2026-11-19 `UVV|SYNC` validated an Ouronet glyph address with the coin
    # contract's ASCII charset check, so no genuine participant could ever be given a score --
    # and nothing failed until a test used a REAL claimant instead of a made-up name.
    _ua = subprocess.run([sys.executable, "tools/_unityaccounts.py", "--check"],
                         capture_output=True, text=True)
    if _ua.returncode != 0:
        print(_ua.stdout + _ua.stderr)
        sys.exit("GATE FAILED: a UNITY path confuses chainweb and Ouronet accounts.")

    _ps = subprocess.run([sys.executable, "tools/_pricesync.py", "--check"],
                         capture_output=True, text=True)
    if _ps.returncode != 0:
        print(_ps.stdout + _ps.stderr)
        sys.exit("GATE FAILED: a generated pricing artefact does not match its generator.")

    # TOOL PATH INTEGRITY -- static, executes nothing (several tools rewrite source at import).
    # The 2026-09-14 tools move killed ELEVEN tools by leaving hard-coded sibling paths behind;
    # they died at module level, so "verified by output diffing" could not see them -- a dead tool
    # produces no output to diff. Two generated audit artefacts drifted underneath for a full day.
    # Validated by running it against a worktree of the pre-repair commit: 11 of 11 caught.
    _tp = subprocess.run([sys.executable, "tools/_toolpaths.py", "--check"],
                         capture_output=True, text=True)
    if _tp.returncode != 0:
        print(_tp.stdout + _tp.stderr)
        sys.exit("GATE FAILED: a tool references a path that does not exist.")

    # PREFIX SYNC -- every function prefix live in the tree must be classifiable by the tool that
    # reasons about prefixes. The vocabulary is hand-maintained in each tool and nothing re-derived
    # it from the source, so on 2026-09-15 the SAME three prefixes (URv_/XIv_/XBv_) were missing
    # from two independent tools: the price-sheet walker dropped five ops, and canon_check reported
    # six files as drift that were not drift.
    _px = subprocess.run([sys.executable, "tools/_prefixsync.py", "--check"],
                         capture_output=True, text=True)
    if _px.returncode != 0:
        print(_px.stdout + _px.stderr)
        sys.exit("GATE FAILED: a live function prefix is unknown to tools/skeleton.py.")

    # EAGER-LET SHADOWS -- an `enforce` that cannot fire because a hard read in the same binding
    # group consumes its subject first. This is the dominant failure mode of the 2026-09 audit:
    # locating the real first raiser by READING rather than executing reached a wrong conclusion in
    # four separate investigations, two of which were repairs to guards that could never speak.
    # Gated on the NOT-YET-ANNOTATED count, not on existence: a shadow is sometimes deliberate, so
    # the requirement is that every instance has been LOOKED AT. See the limitation note in the tool
    # -- its alarm path is not self-demonstrated, and that is stated there rather than assumed away.
    _el = subprocess.run([sys.executable, "tools/_eagerlet.py", "--check"],
                         capture_output=True, text=True)
    if _el.returncode != 0:
        print(_el.stdout + _el.stderr)
        sys.exit("GATE FAILED: an enforce is shadowed by an eager hard read, unannotated.")

    # DEAD BINDING BESIDE AN OVER-READ NEAR-TWIN -- fatal, and it should be, because it is a
    # ZERO-NOISE check: the whole tree has none. It is NOT the plain dead-binding listing, which
    # stands at 155 and is advisory waste. This is the narrow shape where one guard was
    # duplicated and not re-pointed, so the dead name's twin is read once too often.
    #
    # ADDED 2026-09-21 after it found two, both real, neither previously known:
    #   * 15_SWP::A_ToggleAsymetricLiquidityAddition -- the VST fee-exemption guard tested SWP's
    #     flag, which would have bricked the entrypoint the moment the two diverged;
    #   * 2_CITIZEN/Stage_Z/03_DSP+::A_KosonMinterStageOne -- 70% of the daily Primordial Koson
    #     emission never left the dispenser. MEASURED at 0.0 against an expected
    #     46.09 / 92.17 / 184.35 before the fix.
    # _deadbind.py itself has existed for weeks and reported the first of those every single day,
    # as one line inside a list of 150. A finding nobody can see is not a finding; the check that
    # matters is the one with a threshold of zero.
    _r = subprocess.run([sys.executable, "tools/_deadbind.py", "--twins"],
                        capture_output=True, text=True)
    print(_r.stdout.rstrip() or _r.stderr.rstrip())
    if _r.returncode != 0:
        sys.exit("GATE FAILED: a dead let-binding shadows an over-read near-twin "
                 "-- see _deadbind.py --twins.")

    # RETIRED TABLE KEYS, added 2026-10-02 with the first one.
    #
    # `stoa|price` was a row in the USAGE-PRICES table that IGNIS::UC_StoaPrice divided by, while
    # the canonical STOA/USD reader -- U|CT::UR_STOA-PID|Price -- is read in ~40 places including
    # OI|UDC_FullStoaCosts a hundred lines above it in the SAME module. One reader against forty.
    # Moving the peg moved the CHARGE and not the PREVIEW, and the key was never written on
    # mainnet, so every STOA-charging op died on an uncatchable read while the REPL -- which
    # seeded the row at boot -- stayed green.
    #
    # The obvious regression test writes the key and asserts nothing changes, which proves the
    # right property by the wrong means: it keeps the retired key alive in the suite, and that is
    # a standing reason for it to come back. A source-level ban needs no fixture, covers paths no
    # test reaches, and fails before any suite runs.
    _r = subprocess.run([sys.executable, "tools/_nokey.py"], capture_output=True, text=True)
    print(_r.stdout.rstrip() or _r.stderr.rstrip())
    if _r.returncode != 0:
        sys.exit("GATE FAILED: a retired table key is back in deployable source "
                 "-- see _nokey.py.")

    # CROSS-MODULE DOT CALLS, added 2026-10-02 after one cost a live transaction.
    #
    # A dot call -- `(KBN.A_BunnyRGBSet ...)` -- resolves at the CALLER's deploy time and PINS the
    # callee's code into the caller. A modref -- `(ref-KBN::...)` -- resolves at runtime. Measured
    # side by side in a scratch REPL: upgrade B, and `B.f` returns the new body while `A.g` (which
    # dot-calls it) returns the old one.
    #
    # Mainnet: KBN was upgraded at block 621,458 to write Arweave artwork into the Bunny RGB Set;
    # AQP-BOOT's Step 1 ran at 621,472 -- FOURTEEN BLOCKS LATER -- and wrote the old placeholder
    # strings, because AQP-BOOT still carried the KBN it was compiled against. Repaired by hand.
    #
    # The planner orders a round by DEPENDENCY, which is right for a first deploy and silent about
    # who must be REFRESHED after a single-module upgrade. CLAUDE.md's cascade rule covers
    # INTERFACES; this is a different cascade with no version to disagree about -- the caller and
    # callee agree on every signature and differ only in which BODY runs.
    #
    # The threshold is zero NEW edges, not zero edges: 344 sites exist and most are stable reads
    # where only code, never tables, is pinned. Registering them makes each one a decision with a
    # reason rather than a default, and makes a new one visible on the day it is written.
    _r = subprocess.run([sys.executable, "tools/_dotpin.py", "--check"],
                        capture_output=True, text=True)
    print(_r.stdout.rstrip() or _r.stderr.rstrip())
    if _r.returncode != 0:
        sys.exit("GATE FAILED: an unregistered cross-module DOT call pins the callee's code "
                 "-- see _dotpin.py --check.")

    # THE ELITE-TOTAL RULE. Added 2026-12-25, on an owner ruling that reads as one sentence:
    # "If an operation modifies the amount of total elite auryn on an account or on multiple
    #  accounts, it must trigger elite account update and with it the update of scores."
    #
    # ELEVEN VIOLATIONS OF IT WERE IN THE TREE THAT DAY, every one written by somebody who knew
    # the rule. They were not missed because the rule is subtle; they were missed because NOTHING
    # COULD SEE THEM. Measured: 956 functions can change a per-account supply, 431 reach the tier
    # writer, and 17 reach the score resettle. A new door three calls deep from a balance write
    # looks exactly like every other door, and only a call graph can say it is one.
    #
    # It also checks the two defects that are INVISIBLE to every test: a resettle placed before
    # the tier rewrite (it compares the stored row against itself and can never fire -- shipped
    # twice in V80), and a second hand-written copy of the counterpart list (two of four copies
    # omitted BLESSING, which made a permissionless op LOWER an account's deb with nothing having
    # left the account).
    _r = subprocess.run([sys.executable, "tools/_eliterule.py", "--check"],
                        capture_output=True, text=True)
    print(_r.stdout.rstrip() or _r.stderr.rstrip())
    if _r.returncode != 0:
        sys.exit("GATE FAILED: an entrypoint can change an account's Elite-Auryn total without "
                 "updating the tier and the scores -- see _eliterule.py --check.")

    # REPL-ONLY NATIVES IN DEPLOY TRANSACTIONS. Added 2026-12-24, after PureV80 step 11 was
    # SENT and died on chain with `Cannot find module: ouronet-ns.begin-tx`.
    #
    # NO EXISTING CHECK COULD SEE IT, and the reason is worth keeping. This gate runs `.repl`
    # files, where `begin-tx` and `expect` are legal by definition. `_deploybundle.py --check`
    # diffs GENERATED files, and the manual steps are hand-written. `_livesandbox.py --round`
    # judges only files declaring a column-0 `(module`/`(interface`, so it SKIPPED all four
    # manual steps -- and had it replayed them it would still have passed, because it replays
    # inside a REPL. A REPL-based simulator is STRUCTURALLY INCAPABLE of catching a REPL-only
    # native; more thoroughness there would not have helped. The check has to be static.
    _r = subprocess.run([sys.executable, "tools/_replnatives.py", "--check"],
                        capture_output=True, text=True)
    print(_r.stdout.rstrip() or _r.stderr.rstrip())
    if _r.returncode != 0:
        sys.exit("GATE FAILED: a Deploy transaction uses a REPL-only native "
                 "-- see _replnatives.py --check.")

    # APPREADS -- the one deploy artefact that is HAND-COPIED rather than generated, because
    # `_deploybundle.py` builds from the from-scratch deploy chain and the AppReads modules are
    # not in it. A hand copy is a copy, and on 2026-12-22 PureV76's was found to have been taken
    # between two interface bumps: the modules shipped naming `AcquisitionPoolsV6` and
    # `...TreasuriesV15` while the live interfaces were V7 and V16.
    #
    # NOTHING IN THIS GATE COULD SEE IT. The suite loads the SOURCES, so V7/V16 were correct and
    # proven all along; `_deploybundle.py --check` does not look at these files. Green gate, green
    # seal, and four client surfaces dark -- a modref naming a superseded interface aborts with
    # "The argument is modref but the expected type is modref", and `My stakes` rendered that as
    # its empty state, "You have no stake in any pool."
    _ar = subprocess.run([sys.executable, "tools/_appreads.py", "--check"],
                         capture_output=True, text=True)
    print(_ar.stdout.rstrip() or _ar.stderr.rstrip())
    if _ar.returncode != 0:
        sys.exit("GATE FAILED: an UNSENT round's AppReads copy has drifted from its source "
                 "-- regenerate with _appreads.py --emit.")

    # AUDIT BOOK TABLES -- the book's headline tables must sum to their own totals, and Part III's
    # must match the attack register in the tree. Added 2026-09-17 after Part I's verification pass
    # found an audit tracker that said "FIXED: 19" while enumerating 18, with a compensating
    # off-by-one elsewhere so the TOTAL RECONCILED -- which is exactly why nobody re-counted the
    # parts. A book whose third stated rule is about counts should not contain a table that does not
    # add up, and it is the sort of thing no reviewer checks because it looks like it must be right.
    _bt = subprocess.run([sys.executable, "tools/_booktables.py", "--check"],
                         capture_output=True, text=True)
    if _bt.returncode != 0:
        print(_bt.stdout + _bt.stderr)
        sys.exit("GATE FAILED: an Audit Book table does not add up.")

    # AUDIT BOOK ASSEMBLY -- the single-file book is a GENERATED artefact, and this is the same
    # closed loop `_pricesync` enforces for the price sheet. Without it, the published .md silently
    # becomes a snapshot of chapter sources that have since moved -- and since it is the artefact a
    # reader actually receives, that drift is invisible to everyone except the person who rebuilds.
    # It also fails on a stale CROSS-REFERENCE: chapter sources may not write "Chapter 17" literally,
    # because consolidating per-part numbering into one volume already invalidated 45 of them once.
    _ab = subprocess.run([sys.executable, "tools/_auditbook.py", "--check"],
                         capture_output=True, text=True)
    if _ab.returncode != 0:
        print(_ab.stdout + _ab.stderr)
        sys.exit("GATE FAILED: the assembled Audit Book is stale against its chapter sources.")

    # DOCX REFERENCE -- the Audit Book's .docx page geometry, running header and page-number
    # footer live in Audit/book/reference.docx, because pandoc has no flags for any of them. It is
    # a 10 KB zip of XML: invisible to review, and `git diff` says only "Binary files differ". If
    # it goes missing or is hand-edited, the next --docx build silently produces a document with
    # pandoc's default geometry and NO page numbers, and nothing else would notice.
    _dx = subprocess.run([sys.executable, "tools/_docxref.py", "--check"],
                         capture_output=True, text=True)
    if _dx.returncode != 0:
        print(_dx.stdout + _dx.stderr)
        sys.exit("GATE FAILED: the Audit Book's docx reference is missing or has drifted.")

    # TOOL INDEX -- TOOLS.md must list every tool on disk. It had drifted to 50 rows against 53
    # tools, and the three missing were _auditbook, _booktables and _modref: all GATE-FATAL. The
    # working agreement says to read TOOLS.md rather than run a tool to find out what it does, so a
    # missing row does not merely omit information -- it routes the reader into the hazard the rule
    # exists to prevent.
    _ti = subprocess.run([sys.executable, "tools/_toolindex.py", "--check"],
                         capture_output=True, text=True)
    if _ti.returncode != 0:
        print(_ti.stdout + _ti.stderr)
        sys.exit("GATE FAILED: TOOLS.md does not index every tool on disk.")

    # THE DOCUMENTATION'S GENERATED HALF. OuronetDocumentation/ is 148 files, and the part that
    # ROTS is the part a generator produces -- every signature, count and table. That is not a
    # guess: the predecessor whitepaper was code-accurate when written and had 55 of its 58
    # signatures wrong after ONE refactor, because nothing regenerated it and nothing checked.
    #
    # `_docspages.py --check` diffs every module page's generated region against the committed
    # chain snapshot; `_docslinks.py --check` catches a chapter citing a file that is neither
    # written nor planned, and a planned section directory that does not exist.
    #
    # Both are fatal. A documentation set that silently describes the previous surface is worse
    # than none, because it is quoted onward -- which is exactly how the stale figures in this
    # repository's own instruction file reached a documentation draft.
    _dp = subprocess.run([sys.executable, "tools/_docspages.py", "--check"],
                         capture_output=True, text=True)
    if _dp.returncode != 0:
        print(_dp.stdout + _dp.stderr)
        sys.exit("GATE FAILED: a module page's generated region is stale -- "
                 "run REPL/tools/_docspages.py --write.")

    _dr = subprocess.run([sys.executable, "tools/_docsref.py", "--check"],
                         capture_output=True, text=True)
    if _dr.returncode != 0:
        print(_dr.stdout + _dr.stderr)
        sys.exit("GATE FAILED: a generated reference page is stale -- "
                 "run REPL/tools/_docsall.py --write.")

    _df = subprocess.run([sys.executable, "tools/_docsfigures.py", "--check"],
                         capture_output=True, text=True)
    if _df.returncode != 0:
        print(_df.stdout + _df.stderr)
        sys.exit("GATE FAILED: a cross-cutting figure quoted in the documentation's PROSE "
                 "no longer matches the tree.")

    _dm = subprocess.run([sys.executable, "tools/_docsmodules.py", "--check"],
                         capture_output=True, text=True)
    if _dm.returncode != 0:
        print(_dm.stdout + _dm.stderr)
        sys.exit("GATE FAILED: the documentation's module map is stale -- "
                 "run REPL/tools/_docsmodules.py --write.")

    _dl = subprocess.run([sys.executable, "tools/_docslinks.py", "--check"],
                         capture_output=True, text=True)
    if _dl.returncode != 0:
        print(_dl.stdout + _dl.stderr)
        sys.exit("GATE FAILED: the documentation has a dangling reference or a missing section.")

    # CAN AN AGENT REACH THE GUIDANCE? `_docslinks.py` above validates references ORIGINATING in
    # OuronetDocumentation/ and resolves them BY BASENAME across trees -- correct for prose, and
    # blind to the one file that is not prose. CLAUDE.md is INSTRUCTIONS: exactly one file loads
    # automatically here, so a path it names that does not resolve AS WRITTEN does not degrade the
    # guidance, it deletes it, silently. Measured 2026-10-25: three of CLAUDE.md's explicit paths
    # were dead after a reorganisation it was never updated for -- including the one in the
    # sentence that states the interface CASCADE RULE, the single thing the V13 round got wrong
    # five times running. Basename resolution would have called that link fine.
    _sr = subprocess.run([sys.executable, "tools/_skillreach.py", "--check"],
                         capture_output=True, text=True)
    if _sr.returncode != 0:
        print(_sr.stdout + _sr.stderr)
        sys.exit("GATE FAILED: CLAUDE.md names guidance an agent cannot reach.")

    # IS THE GUIDANCE CATALOGUE COMPLETE? `_skillreach.py` above reports a document nothing points
    # at; this one makes pointing at it AUTOMATIC. SKILL-INDEX.md is GENERATED from the tree for the
    # same reason TOOLS.md is: a hand-maintained list of what to read stops being complete the first
    # time someone writes a doc and forgets a line, and the symptom is not an error -- it is an agent
    # that never learns the rule. Measured 2026-10-25, before the index existed: a 1,318-line file
    # calling itself "the standard for how Ouronet is tested" and a 366-line INFO_ procedure were
    # both unreachable, and both were skipped in real work that week.
    _si = subprocess.run([sys.executable, "tools/_skillindex.py", "--check"],
                         capture_output=True, text=True)
    if _si.returncode != 0:
        print(_si.stdout + _si.stderr)
        sys.exit("GATE FAILED: SKILL-INDEX.md does not catalogue every guidance document.")

    # PACT SOURCE INDEX -- ADVISORY, never fatal. The Pact 5 clone is a SIBLING checkout that may
    # legitimately be absent (fresh clone, CI, another machine), and the gate must not depend on
    # one. Same rule _pkgsync.py follows for the npm package. Reported either way: a missing clone
    # means the committed BUILTINS.md stands; a PRESENT clone that disagrees means Pact moved.
    _ps = subprocess.run([sys.executable, "tools/_pactsource.py", "--check"],
                         capture_output=True, text=True)
    print((_ps.stdout + _ps.stderr).rstrip())

    # SCHEMA DRIFT -- do the LIVE ROWS have the shape the code now expects? Owner canon
    # 2026-12-01: "Everything that exists, has to exist under the new rules ... No Exception."
    # This is the only check in the gate that looks at ROWS; `_newcolumnsafety` asks whether the
    # REPO reads a column safely and `_livetables` whether the TABLE exists, and both are green
    # while 383 rows are short a field. Offline: it reads the recorded probe, and is fatal on a
    # recorded drift with no registered shipping repair -- plus on a repair entry whose drift is
    # gone, so the registry cannot decay into a suppression list.
    _sd = subprocess.run([sys.executable, "tools/_schemadrift.py", "--check"],
                         capture_output=True, text=True)
    print((_sd.stdout + _sd.stderr).rstrip())
    if _sd.returncode != 0:
        sys.exit("GATE FAILED: a live schema drift has no shipping repair (or a repair entry is "
                 "stale) -- REPL/tools/_schemadrift.py --check.")

    # DOOR SHAPE -- does a client entrypoint validate in its BODY instead of its capability?
    # Owner ruling 2026-12-02, on the four VESTA forge doors: "all validation functions must sit
    # in the capability. it is not stoic syntax to run UEV functions in the C_ functions."
    # CLAUDE.md already said so; nothing checked it, and the forge shipped with four bodies
    # opening on `(UEV_VestaForgeConfigured)`. A RATCHET, not a cliff: 180 pre-existing sites
    # across 19 files are reported as a backlog, and only files already swept are fatal.
    _ds = subprocess.run([sys.executable, "tools/_doorshape.py", "--check"],
                         capture_output=True, text=True)
    print((_ds.stdout + _ds.stderr).rstrip())
    if _ds.returncode != 0:
        sys.exit("GATE FAILED: a swept client entrypoint validates outside its capability -- "
                 "REPL/tools/_doorshape.py.")

    # FIXUP CANON -- is a ONE-SHOT MIGRATION living on a module? StoicSyntax-Prefixes.md 7.24
    # (owner ruling 2026-11-10, re-ruled 2026-12-01) says a one-shot is a top-level block in the
    # fixup transaction, never a `defun`, because Pact cannot remove a definition from a deployed
    # module -- so one costs a whole module redeploy to retire. That ruling shipped with
    # "ENFORCED: by review", and twenty-one days later this repo added two more of exactly what it
    # forbids, in RPS, the module with the least headroom in the tree. A census found five,
    # 14,811 bytes. "By review" is not enforcement.
    _fc = subprocess.run([sys.executable, "tools/_fixupcanon.py", "--check"],
                         capture_output=True, text=True)
    print((_fc.stdout + _fc.stderr).rstrip())
    if _fc.returncode != 0:
        sys.exit("GATE FAILED: a one-shot migration is squatting on a module -- "
                 "StoicSyntax-Prefixes.md 7.24.")

    # THE HAND-AUTHORED DEPLOY STEPS. `Deploy/**/*_MANUAL_*.pact` are the only files in Deploy/
    # that are NOT generated, so `_deploybundle.py --check` -- which diffs generated batches
    # against their sources -- cannot say anything about them at all. The node is the only other
    # thing that would notice a typo, and it notices during the deploy.
    # It caught two in one round: `(ouronet-ns.DSP.VESTA-FORGE|CONDUIT)` -- a defconst applied as
    # a function, which mainnet answers with `Cannot apply value to a non-closure` -- and four
    # DPL-UR readers that archive mode deleted in September.
    _mc = subprocess.run([sys.executable, "tools/_manualcalls.py", "--check"],
                         capture_output=True, text=True)
    print((_mc.stdout + _mc.stderr).rstrip())
    if _mc.returncode != 0:
        sys.exit("GATE FAILED: a hand-authored deploy step names a symbol that does not resolve "
                 "-- REPL/tools/_manualcalls.py.")

    # THE PENDING ROUND FOLDER. `_deploybundle.py --check` below diffs Deploy/1_Pure and
    # Deploy/2_Init and does NOT look inside Deploy/PureVn/ -- so an in-flight round folder,
    # which is hand-copied out of a round-mode generation, goes stale the moment a source moves
    # and nothing says so. HOW-DEPLOY-ROUNDS-WORK.md item 10 asks for this to be proven by hand
    # ("prove the copies are FRESH"); this is that, mechanised. 7 seconds.
    # It regenerates into Deploy/1_Pure and restores it, so it must run BEFORE the pipeline check
    # below -- which is then the net that catches a failed restore.
    _cr = subprocess.run([sys.executable, "tools/_cutround.py", "--check-pending"],
                         capture_output=True, text=True)
    print((_cr.stdout + _cr.stderr).rstrip())
    if _cr.returncode != 0:
        sys.exit("GATE FAILED: a pending round folder no longer matches the generator -- "
                 "REPL/tools/_cutround.py --check-pending.")

    # DEPLOY PIPELINE -- Deploy/ is GENERATED from the sovereign sources, and until 2026-09-19
    # nothing checked that it had been regenerated after a source change. Every other generated
    # artefact here is diffed by this gate (price sheet, suite stats, audit book, TOOLS.md); this
    # one was not, purely because it arrived later. The failure mode is specific and bad: edit a
    # module, gate green, and ship a Deploy/ file that no longer matches the module it claims to
    # deploy. Caught real drift the hour it was added -- two batches stale from a function reorder.
    _db = subprocess.run([sys.executable, "tools/_deploybundle.py", "--check"],
                         capture_output=True, text=True)
    if _db.returncode != 0:
        print(_db.stdout + _db.stderr)
        sys.exit("GATE FAILED: Deploy/ does not match the sovereign sources byte for byte.")

    # THE HAND-DEPLOY ROUND. `Deploy/PureV2/` is the AppReads migration, which the owner deploys
    # one file at a time, so it is EXCLUDED from the generated round above -- and excluded meant
    # unchecked. A deploy file assembled by hand is a COPY of a module, and copies drift. On
    # 2026-09-24 a price formatter was transcribed with an ASCII `c` where the original had `¢`,
    # and the wrong glyph reached mainnet in two modules before anything compared a deploy file
    # to the module it claims to deploy. Now the body of every live PureV2 file is generated from
    # its sources and diffed here; the prose header above the marker stays hand-written.
    _p2 = subprocess.run([sys.executable, "tools/_purev2.py", "--check"],
                         capture_output=True, text=True)
    if _p2.returncode != 0:
        print(_p2.stdout + _p2.stderr)
        sys.exit("GATE FAILED: a Deploy/PureV2 file does not match the module it deploys.")

    # THE V3 HAND-DEPLOY ROUND -- the StoicSyntax 2.16 canon sweep. Same contract as V2 above:
    # the body of every file is generated from its module sources and diffed here. It adds two
    # checks V2 has no need for, because V3 is the first round where order is load-bearing:
    #
    #   ORDER   every dot-callee must ship in a STRICTLY EARLIER transaction than its callers,
    #           and AcquisitionScoresV2 before every module naming it. A dot caller left behind
    #           an upgraded, table-owning callee does not go stale -- it ABORTS.
    #   SHAPE   zero surviving `create-table` in an upgrade, and exactly one interface form per
    #           `iface+upgrade` source. The shape check caught three create-tables in
    #           06_deploy on the round's first emission; they would have aborted that
    #           transaction on the owner's gas with nothing before it to object.
    _p3 = subprocess.run([sys.executable, "tools/_purev3.py", "--check"],
                         capture_output=True, text=True)
    if _p3.returncode != 0:
        print(_p3.stdout + _p3.stderr)
        sys.exit("GATE FAILED: a Deploy/PureV3 file is stale, mis-ordered, or carries a create-table.")

    # Deploy/PureV4 -- share-based (equity) scoring. Same two checks, one addition: V3 hard-coded
    # "AcquisitionScoresV2 must precede its namers", which is a fact about one round. V4 declares
    # `NEW_IFACES` and derives the constraint, because the next round will ship a different
    # interface and a hard-coded name cannot report that it is checking the wrong one.
    #
    # V3's MANIFEST is now EMPTY and its eight files are FROZEN: they were executed on mainnet, so
    # they are records, not sources, and regenerating one when a module later moves would rewrite
    # what was actually sent. PureV2's notes record that round being bitten by exactly this four
    # separate times. Confirmed deployed by the chain itself -- `URH_AQP|AllPoolIds` returns 7, and
    # those pools exist only if Step 7 ran, which requires the AQP-BOOT shipped in V3/08.
    _p4 = subprocess.run([sys.executable, "tools/_purev4.py", "--check"],
                         capture_output=True, text=True)
    if _p4.returncode != 0:
        print(_p4.stdout + _p4.stderr)
        sys.exit("GATE FAILED: a Deploy/PureV4 file is stale, mis-ordered, or carries a create-table.")

    # Deploy/PureV5 -- open and empty until the next contract change. Checked from the day it is
    # created rather than the day it is filled: V3 and V4 both began as an edit made first and a
    # pipeline assembled afterwards, which is how `Deploy/` drifted from its sources twice. An
    # empty round passes trivially, so this costs nothing until it matters.
    #
    # V4 is now FROZEN alongside V3 -- deployed 2026-10-07, confirmed by the chain rather than by
    # the receipts (`URC_IzEquitySemiFungible` resolves, and the stake dispatch answers 500 where
    # it answered 1 and 0 before).
    #
    # V5 IS NOW FROZEN TOO -- deployed 2026-10-09, confirmed by the chain rather than by the
    # receipts: the three Snake-triplet holders read 2.5 / 56.25 / 298 where every one of them
    # had read 0. V6 is the open round. BOTH are checked, because a frozen round's check is what
    # catches the folder being edited after the fact, and an empty open round costs nothing.
    for _round, _tool in (("PureV5", "tools/_purev5.py"), ("PureV6", "tools/_purev6.py")):
        _p = subprocess.run([sys.executable, _tool, "--check"], capture_output=True, text=True)
        if _p.returncode != 0:
            print(_p.stdout + _p.stderr)
            sys.exit(f"GATE FAILED: a Deploy/{_round} file is stale, mis-ordered, "
                     f"or carries a create-table.")

    # THE ARWEAVE URI MIGRATION (Deploy/4_Arweave) is a DATA round, so none of the checks
    # above reach it: there is no module to diff, no interface to order and no create-table to
    # strip. What can go wrong instead is coverage -- a nonce rewritten twice, a nonce missed, a
    # link map that names something out of scope, or a batch planned over the gas budget -- and
    # `_arweave.py --check` is what asks. It also diffs the 20 emitted transactions byte for
    # byte against the generator, so a change to a `UC_*Link` grammar or to links/LINKS.json
    # cannot land without the transactions following it.
    #
    # It reads the IPFS gateway OUT OF the three minter sources rather than carrying a copy, and
    # treats disagreement between them as fatal: if the minters stop agreeing about the gateway,
    # no single migration can be correct, and silently preferring one would plan the round
    # against a tree that half the collections never used.
    _aw = subprocess.run([sys.executable, "tools/_arweave.py", "--check"],
                         capture_output=True, text=True)
    if _aw.returncode != 0:
        print(_aw.stdout + _aw.stderr)
        sys.exit("GATE FAILED: the Deploy/4_Arweave plan is stale, miscovered, or over budget.")

    # GLYPH PARITY. The character IS the wire format. Porting DPL-UR's reads flattened Unicode to
    # ASCII four separate times -- ¢->c, ×->x, ≥->>=, and Ξ₳->Xi-A, the Elite-Auryn symbol itself.
    # Every one of them renders, none looks wrong in isolation, and two reached mainnet. No test
    # could catch them, because a test written from the port agrees with the port. So DPL-UR is
    # the reference and this asserts its emitted non-ASCII literals survive the move.
    _gp = subprocess.run([sys.executable, "tools/_glyphparity.py"],
                         capture_output=True, text=True)
    if _gp.returncode != 0:
        print(_gp.stdout + _gp.stderr)
        sys.exit("GATE FAILED: an AppReads module flattened a glyph DPL-UR emits.")

    # SUPPRESSED create-table CALLS NEED EVIDENCE. `_deploybundle.py` ships a module's
    # create-table forms COMMENTED OUT when it believes the module is already live, from a
    # hand-maintained "new this round" list. Round V1's list had two entries, so 161 calls
    # shipped commented and EIGHT were for tables that did not exist -- including
    # SWPT|PathCache, which every token price reads, so the True Fungibles and Orto Fungibles
    # pages showed no amounts at all. The gate could not have caught it: every REPL fixture
    # loads in GENESIS mode where all tables are created, so the pricing path is always healthy
    # in test and nothing compared that world to the chain. This check is offline and reads a
    # registry that only `--probe` may write.
    # COINBASE SAFETY. Static companion to CANARY-coin-upgrade.repl: does this upgrade add a
    # schema field that is READ on the coinbase path? There the cost of an abort is not a failed
    # transaction, it is a halted chain that can no longer accept the fix. Cheap, offline, and it
    # runs on every gate rather than only when someone remembers to deploy carefully.
    _cs = subprocess.run([sys.executable, "tools/_coinbasesafety.py", "--check"],
                         capture_output=True, text=True)
    print(_cs.stdout, end="")
    if _cs.returncode != 0:
        print(_cs.stderr, end="")
        sys.exit("GATE FAILED: a newly-added schema field is read on the COINBASE path.")

    # THE COIN DEPLOY ARTEFACT. `Deploy/PureV69/mainnet/02_ALLCHAINS_coin.pact` was hand-assembled until
    # 2026-11-09 -- the one file in Deploy/ that nothing diffed against its source, which is
    # exactly the gap `_deploybundle.py --check` closes for every other deploy file. It now
    # carries the vault repair as a TOP-LEVEL BLOCK rather than a module function (owner ruling:
    # a one-shot migration inside `coin` is permanent dead surface on all ten chains), so the
    # artefact holds shipped LOGIC and not just a shipped module -- and a hand-copied module body
    # drifts silently the first time someone edits coin.pact and forgets.
    _cd = subprocess.run([sys.executable, "tools/_coindeploy.py", "--check"],
                         capture_output=True, text=True)
    print(_cd.stdout, end="")
    if _cd.returncode != 0:
        print(_cd.stderr, end="")
        sys.exit("GATE FAILED: the coin deploy artefact is stale against 00_StoaSandbox/coin.pact.")

    # THE SAME ARGUMENT, FOR THE ROUND'S FOLLOW-UP TRANSACTIONS. `_vttround.py` owns four files
    # that `_coindeploy.py` does not: the `U|DPTF` volumetric redeploy (mainnet 07 / mock 22) and
    # `stoic-xchain` V4 plus its guard rotation (mainnet 08+09 / mock 23+24). Each is a module
    # body copied out of a source file with a banner on top -- exactly the shape that drifts the
    # first time somebody edits the source and forgets, which is the gap `_coindeploy.py --check`
    # was added to close for `coin`.
    #
    # ADDED 2026-12-10, AFTER IT COST SOMETHING. These artefacts were generated and then left
    # unchecked, and the omission hid a real hazard for most of an evening: `stoic-xchainV4.pact`
    # dot-calls `coin`, so a coin upgrade pins it -- and the module ships WITH the rotation that
    # calls `coin.C_RotateAccount`, which writes coin's tables and would have aborted with
    # `hash not blessed`. `_coindeploy.py`'s closure scan is what eventually caught it, by
    # noticing an UNREGISTERED dot-caller. The generator's own check would have caught the
    # drift; nothing was running it.
    _vt = subprocess.run([sys.executable, "tools/_vttround.py", "--check"],
                         capture_output=True, text=True)
    print(_vt.stdout, end="")
    if _vt.returncode != 0:
        print(_vt.stderr, end="")
        sys.exit("GATE FAILED: a PureV69 follow-up transaction is stale against its source "
                 "-- see _vttround.py --check.")

    # THE UNITY MINT WIRING. Five definitions across three files whose removal or RENAME stops
    # block production permanently -- and Unity has NO KILL SWITCH by owner ruling, so the only
    # remedy for a bad emission is to upgrade UNITY, which requires the chain to still be
    # producing blocks. Nothing else in the repo would notice any of them disappearing: they are
    # dead code until the coinbase calls them, and a capability guard is identified by the
    # capability it NAMES, so a rename is as fatal as a delete and silent either way.
    _um = subprocess.run([sys.executable, "tools/_unitymintauthority.py", "--check"],
                         capture_output=True, text=True)
    print(_um.stdout, end="")
    if _um.returncode != 0:
        print(_um.stderr, end="")
        sys.exit("GATE FAILED: the UNITY mint wiring is broken -- see above.")

    # MOCKNET SIGN-OFF. A round that ships `coin` is verified on a CLONE OF THE LIVE CHAIN or it
    # is not verified: `coin.coinbase` runs unattended on every block, so it is the one module
    # that can stop block production -- and a halted chain cannot accept its own repair, because
    # a transaction needs a block. Canon: OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md.
    #
    # A FAILURE HERE IS A PENDING OBLIGATION ON AN UNSENT ROUND, not a defect in the code. It is
    # fatal anyway, for the same reason `_auditdelta.py`'s missing JUDGEMENT block is: the whole
    # value of the rule is that it cannot be skipped by forgetting. Clear it by running the
    # mocknet test and recording it, never by filling the template in.
    _mn = subprocess.run([sys.executable, "tools/_mocknet.py", "--check"],
                         capture_output=True, text=True)
    print(_mn.stdout, end="")
    if _mn.returncode != 0:
        print(_mn.stderr, end="")
        sys.exit("GATE FAILED: a deploy round ships `coin` without a mocknet sign-off.")

    # NEW-COLUMN SAFETY, added 2026-11-09, hours after `_coinbasesafety.py` and for the reason
    # that tool could not cover: it checks reachability from ONE entry (`coinbase`), and the same
    # round repeated the same mistake in AQP, which has no coinbase. Four columns were added to
    # four schemas holding 52 live rows, and two of them were BOUND inside the full-row readers
    # every other `UR_FVT-SEL|*` / `UR_FVT-RG|*` reader fans out of -- so the whole reward surface,
    # and the migration meant to repair it, would have aborted on landing. The property here is
    # not "is it on a critical path" but "is a column newer than its rows ever read unguarded",
    # anywhere, which is the rule the halt actually taught.
    _nc = subprocess.run([sys.executable, "tools/_newcolumnsafety.py", "--check"],
                         capture_output=True, text=True)
    print(_nc.stdout, end="")
    if _nc.returncode != 0:
        print(_nc.stderr, end="")
        sys.exit("GATE FAILED: a column newer than its rows is read without a `contains` test.")

    # LIVE INTERFACES, added 2026-11-10 after the V26 round died at transaction 01 with
    # "Interface cannot be upgraded: ouronet-ns.AcquisitionAnchorsV3", having deployed nothing.
    # Pact cannot upgrade an interface -- not to a changed body, not even to a byte-identical
    # one -- and a bump drags its whole FILE into a round including every interface co-hosted
    # there. `LIVE_INTERFACES` strips those, and it is hand-maintained, so it is complete only
    # until the next file enters a round for the first time. Six of the eight co-hosted
    # interfaces in V26 were pinned; two were not.
    #
    # THE GATE CANNOT SEE THIS BY ITSELF and that is why the check reads a probed registry: the
    # gate builds a chain FROM SCRATCH, where declaring any interface for the first time is
    # CORRECT. Only a comparison against live state can answer "that one is already there".
    # Same shape as `_livetables.py` below, same reason, one construct over.
    _li = subprocess.run([sys.executable, "tools/_liveinterfaces.py", "--check"],
                         capture_output=True, text=True)
    print(_li.stdout, end="")
    if _li.returncode != 0:
        print(_li.stderr, end="")
        # THE VERDICT QUOTES THE TOOL INSTEAD OF GUESSING. This line used to read "the active
        # deploy round emits an interface that is already live" unconditionally, and
        # `_liveinterfaces.py` has FOUR fatal findings -- emitted-but-live, needs-a-bump,
        # pinned-but-not-live, and unprobed. On 2026-11-18 it refused PureV28 with
        # "0 emitted-but-already-live ... 1 unprobed" and the gate announced the one cause that
        # was not present, sending a reader to pin an interface that needed probing. A fixed
        # verdict under a variable check is a wrong answer printed with authority.
        _why = next((l for l in reversed(_li.stdout.splitlines())
                     if l.startswith("live interfaces:")), "see the output above")
        sys.exit(f"GATE FAILED: _liveinterfaces.py refused the active deploy round -- {_why}")

    # A GENERATOR THAT EMITS A SUPERSEDED MODREF, which no sweep reaches and no other check
    # asks about. `_ifacecascade.py` rewrites `.pact` and `.repl` consumers; it deliberately does
    # not touch `REPL/tools/*.py`, because those are full of historical examples in docstrings and
    # a blanket rewrite would rot all of them. But a tool that WRITES a `.repl` file is a consumer
    # with extra steps, and on 2026-11-18 `_arweave.py` was one: it emitted
    # `TalosStageTwo_ClientOne` V5 after the Blessed cascade moved the tree to V6, so the very
    # next gate run -- which executes `--selftest` on every tool that has one, overwriting the
    # artefact -- regenerated the stale name and took NINE entrypoints down.
    #
    # IT IS CHECKED HERE, BEFORE THE SUITES RUN, because of how it fails afterwards: all nine
    # reported `BROKEN` with a failure count of ZERO. A load-time abort is not an assertion
    # failure, so the per-suite detail section was EMPTY for every one of them, and the summary
    # table's `fail` column -- the one a reader scans -- said 0 across the board.
    _gm = subprocess.run([sys.executable, "tools/_ifacecascade.py", "--check"],
                         capture_output=True, text=True)
    print(_gm.stdout, end="")
    if _gm.returncode != 0:
        print(_gm.stderr, end="")
        sys.exit("GATE FAILED: a generator emits a modref naming a superseded interface.")

    # RENAMED 2026-12-19, and the rename is the fix. This called `_livetables.py --check` for
    # three months; on 2026-12-18 a different tool took that filename (live ROW hydration for the
    # sandbox) and the `--check` mode went with the old contents. The new tool exits 2 on an
    # unrecognised invocation, so this step did not quietly pass -- it became permanently fatal,
    # and nothing noticed for a day because `_docsfigures.py` fails EARLIER and the gate exits at
    # the first failure. See `_tableevidence.py`'s own header for the full account.
    _lt = subprocess.run([sys.executable, "tools/_tableevidence.py", "--check"],
                         capture_output=True, text=True)
    if _lt.returncode != 0:
        print(_lt.stdout + _lt.stderr)
        sys.exit("GATE FAILED: a suppressed create-table has no evidence the table exists.")

    # THE TALOS ABI. Three consumers -- OuronetUI, the Codex package, Pythia -- each hardcoded
    # Pact names and argument orders as strings, and each drifted independently. Every drift was
    # found by a user: 30 cost previews on the wrong side of an `INFO_` rename, five builders one
    # argument short after the patron/executor sweep, a nonce reader that reported "no nonces"
    # against three live ones. A missing member is a RESOLUTION error, so consumers render it as
    # missing data rather than as a broken call, which is why it survived.
    #
    # Deploy/TALOS-ABI.json is the callable surface, generated from these sources. Diffing it
    # here means a rename that is not carried into the ABI fails in THIS repo, before it can
    # reach a consumer -- which is the only place the failure is cheap.
    _abi = subprocess.run([sys.executable, "tools/_talosabi.py", "--check"],
                          capture_output=True, text=True)
    if _abi.returncode != 0:
        print(_abi.stdout + _abi.stderr)
        sys.exit("GATE FAILED: Deploy/TALOS-ABI.json is stale against the Pact sources.")

    # THE CONSUMER REGISTRY. Offline half only: the committed file must be internally consistent
    # and non-empty. Whether it matches the CHAIN needs `--probe`, and deployed code is the
    # authority there -- the same split `_livetables.py` already uses, for the same reason: a
    # gate that needs the network is a gate that fails for reasons unrelated to the code.
    _reg = subprocess.run([sys.executable, "tools/_registry.py", "--check"],
                          capture_output=True, text=True)
    if _reg.returncode != 0:
        print(_reg.stdout + _reg.stderr)
        sys.exit("GATE FAILED: Deploy/OURONET-REGISTRY.json is absent or inconsistent.")
    # SURFACE THE ONE LINE THE OFFLINE CHECK CANNOT PROVE. Everything else this step reports is
    # internal consistency, and the gate swallows a clean run's output by design. But "when was
    # this snapshot last confirmed against mainnet" is the only fact here the gate cannot verify,
    # and it is most relevant exactly when everything else passes -- a stale snapshot satisfies
    # every offline check. Printed on SUCCESS, or it would never be read.
    for _l in _reg.stdout.splitlines():
        if "confirmed against mainnet" in _l:
            print(f"  {_l.strip()}")

    # AND THE ONE LAYER THE REGISTRY'S OWN CHECK DOES NOT VALIDATE. `ghost_fits` ends at
    # `isinstance(v, dict)` for an `object{...}` type, so a hand-authored object ghost may carry
    # any keys at all -- including the keys a schema had before a field was renamed. That ghost
    # still RENDERS, so the preview looks healthy and the call fails on chain. For a mechanism
    # whose whole claim is "a correct render proves correct wiring", a layer that can render
    # incorrect wiring is the one thing it must not have.
    _gs = subprocess.run([sys.executable, "tools/_ghostshape.py", "--check"],
                         capture_output=True, text=True)
    print((_gs.stdout + _gs.stderr).strip())
    if _gs.returncode != 0:
        sys.exit("GATE FAILED: an object-typed ghost value disagrees with its defschema.")

    # IS THE CONSUMER PACKAGE STILL CARRYING THIS REGISTRY? The @ouronet/talos-registry
    # package bundles a snapshot, so a regeneration here silently leaves consumers validating
    # against a surface that no longer exists. Non-fatal by design: the package lives in a
    # separate repo that may not be checked out, and this gate must not depend on that.
    _ps = subprocess.run([sys.executable, "tools/_pkgsync.py", "--check"],
                         capture_output=True, text=True)
    print((_ps.stdout + _ps.stderr).strip())

    # AND CAN THE CONSUMER SEE EVERY JUDGEMENT THIS REPO AUTHORS? The authored partition layer is
    # written here; consumers read it through `PartitionMeta` in @ouronet/papyrus. A key authored
    # here and undeclared there is PUBLISHED AND INVISIBLE -- present at runtime, dropped by every
    # destructure. `groupBy` was in that state for three entrypoints, and a client splitter
    # written from that interface would have cut exactly where the vacate is unsound.
    #
    # NON-FATAL, deliberately, and for a sharper reason than _pkgsync's: resolving a mismatch
    # needs a RELEASE of another repo's package. A gate that cannot go green without someone
    # else's release cycle is a gate people learn to ignore. `_registry.py` already fails on an
    # unknown authored key, which is the half this repo can fix on its own.
    _pt = subprocess.run([sys.executable, "tools/_partitiontype.py", "--check"],
                         capture_output=True, text=True)
    print((_pt.stdout + _pt.stderr).strip())

    # AUTHORISATION SURFACE -- the only check here that speaks to authorisation directly. For every
    # C_/A_ entrypoint it records which accounts' ownership is enforced ANYWHERE in its call tree,
    # and requires that set to only ever GROW. Built 2026-09-20 ahead of the patron/executor
    # refactor, whose failure mode is a diff that reads as an improvement: add an `executor`
    # parameter, enforce it, drop the derived check it replaced. Tests stay green, because a caller
    # passing the right account is the normal case; the hole opens only for the caller who does not.
    # Validated by removing one enforce from TFT and confirming four dependent entrypoints were
    # reported WEAKENED -- a baseline tool that cannot fail is decoration.
    _as = subprocess.run([sys.executable, "tools/_authsurface.py", "--check"],
                         capture_output=True, text=True)
    if _as.returncode != 0:
        print(_as.stdout + _as.stderr)
        sys.exit("GATE FAILED: an entrypoint lost an ownership enforce -- see _authsurface.py.")

    # CALL-SITE ARITY -- the twin of the modref-member check below, on the other axis. That one
    # asks "does the member EXIST"; this asks "is it called with the right NUMBER of arguments".
    # Both exist because **Pact checks modref calls at RUNTIME, not at module load**, so a wrong
    # call compiles, deploys, and only raises if a test happens to execute it. Measured 2026-09-21:
    # 05_DPTF re-signed, every sovereign module compiled clean, 69 nested call sites passing the
    # old count.
    #
    # Worse, an `expect-failure` ABSORBS the error. A short call partially applies and yields a
    # CLOSURE, so the test fails-as-expected and the wrongness is invisible --
    # `Kursan/dsa-grand-tour.repl` carried one for weeks, documented as a "native error, cause not
    # yet isolated". The cause was the arity. That is why this is gate-fatal rather than a report:
    # the sweep changes signatures module by module, and a caller no test exercises is exactly the
    # one that will not be found by running anything.
    # STRING CONTINUATIONS FIRST -- it is the cheapest check in the gate and it guards against
    # the only failure that makes every OTHER check meaningless: a module that does not load.
    # A malformed `\` inside a string is a LOAD error, so 86 suites report BROKEN with zero
    # assertions; _modulecomplete cheerfully reported 7/7 on such a file on 2026-09-21. Run it
    # before anything expensive.
    _ds = subprocess.run([sys.executable, "tools/_docstrings.py"],
                         capture_output=True, text=True)
    if _ds.returncode != 0:
        print(_ds.stdout + _ds.stderr)
        sys.exit("GATE FAILED: a malformed string continuation -- the module will not load.")

    _ca = subprocess.run([sys.executable, "tools/_callarity.py"],
                         capture_output=True, text=True)
    if _ca.returncode != 0:
        print(_ca.stdout + _ca.stderr)
        sys.exit("GATE FAILED: a call site passes the wrong number of arguments -- see _callarity.py.")

    # PATRON SLOTS -- fatal only on UNREGISTERED. `_callarity.py` above proves a call passes the
    # right NUMBER of arguments; this proves the FIRST one is the right KIND. During the sweep a
    # caller in a not-yet-swept module has no `patron` to thread, so the slot carries the
    # initiating account instead -- correct for now, wrong after that module's turn, and
    # completely invisible: arity is right, the value is unused by every swept callee, and no
    # assertion can reach it. The registry in _patronslots.py names every one; the gate's job is
    # to refuse a NEW one nobody wrote down -- and, since 2026-09-26, an ORPHANED entry whose site
    # no longer exists. Five had accumulated: each gained a real `patron` at its module's turn, and
    # a site with a real patron is skipped by the scan, so the entries were never consulted again
    # while the tool reported every slot registered. The count is deliberately NOT written here any
    # more; the previous comment said "all 25" against an actual 24, then 19.
    _ps = subprocess.run([sys.executable, "tools/_patronslots.py"],
                         capture_output=True, text=True)
    if _ps.returncode != 0:
        print(_ps.stdout + _ps.stderr)
        sys.exit("GATE FAILED: an unexplained patron slot -- see _patronslots.py.")

    # A DELEGATION MEMBER HAS NO SWPAIR, so handing `UR_FVT-SEL|Swpair` straight to
    # `URC_MemberLevel2Weight` aborts the whole call on `No value found in table
    # ouronet-ns.SWP_SWP|Pairs for key: |`. `URC_MemberFarmWeight` was factored out on 2026-12-03
    # so every caller would branch identically; two were moved to it and `URC_ProjectedIndexAdvance`
    # was missed, which took out URC_LiveClaimable -- and with it every claimable read and
    # AQP-EVCT::URHC_BuildEvictPlans -- for CustodiansVault, a farm whose five members are all
    # delegations. It survived because a farm WITHOUT one takes the same branch either way, so the
    # two forms agree until the moment they do not. Found by a cronoton, not by a test.
    _dg = subprocess.run([sys.executable, "tools/_delegationguard.py"],
                         capture_output=True, text=True)
    if _dg.returncode != 0:
        print(_dg.stdout + _dg.stderr)
        sys.exit("GATE FAILED: an inline swpair reaches URC_MemberLevel2Weight -- "
                 "see _delegationguard.py.")

    # NO CLIENT-FACING STRING CARRIES A FULL OURONET ACCOUNT -- StoicSyntax-Prefixes.md §7.22,
    # owner ruling 2026-11-04. An account is ~60 characters and runs off the edge of every panel
    # that renders it, and the failure mode is not an error: the string is simply unreadable, so
    # it is only ever caught by a human squinting at a modal. `OI|UC_ShortAccount` has existed
    # for as long as the trees have, and nothing checked that anyone used it.
    #
    # The vocabulary is DERIVED from the sources rather than listed -- any identifier the tree
    # itself passes to the shortener is an account by that code's own testimony -- so the check
    # extends itself as new account parameters appear. `enforce` messages are exempt (there the
    # full account is the point) and so are `format`s with no letter in them, which are
    # `UC_IdAccount`-style composite KEY builders where shortening would corrupt the key.
    _sa = subprocess.run([sys.executable, "tools/_shortaccount.py"],
                         capture_output=True, text=True)
    if _sa.returncode != 0:
        print(_sa.stdout + _sa.stderr)
        sys.exit("GATE FAILED: a client-facing string carries a full Ouronet account "
                 "-- see StoicSyntax-Prefixes.md §7.22.")

    # HARDCODED ENTITY IDS -- fatal only on UNREGISTERED. An id's suffix is the block hash of
    # the transaction that minted it, so a literal is correct for exactly one issuance. Worse,
    # it makes its own function UNTESTABLE: a mainnet id does not exist in the fixture, so the
    # function aborts on its first read and no assertion can ever reach it. On 2026-09-24
    # fourteen such literals across DPL-UR and EXPLORER took the UI dashboard and the Explorer
    # landing page down, and neither function had ever run in a test. Registry in
    # _hardcodedids.py; the gate's job is only to refuse one nobody wrote down.
    _hi = subprocess.run([sys.executable, "tools/_hardcodedids.py"],
                         capture_output=True, text=True)
    if _hi.returncode != 0:
        print(_hi.stdout + _hi.stderr)
        sys.exit("GATE FAILED: an unregistered hardcoded entity id -- see _hardcodedids.py.")

    # EXECUTOR PROOF -- whole tree, fatal. Added 2026-09-22, the day the canon sweep finished,
    # because the claim it protects is the whole point of the sweep: an `A_`/`C_` that takes an
    # `executor` and never proves it does not record who acted, it records whoever the caller
    # felt like naming -- and the event it emits can implicate an account that was nowhere near
    # the transaction. That is WORSE than having no executor, because a missing one is visibly
    # missing and a decorative one looks like attribution.
    #
    # WHOLE TREE, not `--swept`. `--swept` reads the worklist's ticks, and on the day this was
    # added the tick parser required the index column to be a NUMBER -- one module (20_MTX-SWP)
    # carries an em-dash there, so `--swept` judged 45 modules, reported a confident `0 UNPROVEN`,
    # and hid eight unproven executors for two days. The sweep is COMPLETE and the whole tree is
    # clean (766 proven, 0 UNPROVEN), so there is no longer any reason to gate on a subset --
    # and a gate over everything cannot be narrowed by a list going stale.
    _ee = subprocess.run([sys.executable, "tools/_executorenforced.py"],
                         capture_output=True, text=True)
    if _ee.returncode != 0:
        print(_ee.stdout + _ee.stderr)
        sys.exit("GATE FAILED: an entrypoint takes an `executor` that nothing proves.")

    # MODREF MEMBERS -- fatal only on LIVE class-B: a `(ref-X::member ...)` call where `member` is
    # defined NOWHERE in the module implementing X. Pact 5 resolves modref members DYNAMICALLY, so
    # such a call loads and runs, and only raises if that branch is ever taken -- invisible to every
    # other check here. Measured at introduction (2026-09-17): 13, ALL inside the legacy 00_DPMF,
    # which CLAUDE.md marks KEEP AS IS. Live code: ZERO. That zero is what this gates.
    # Deliberately NOT gated: the 165 live calls to members that exist but are not DECLARED on the
    # interface. A reviewer filed one of those as a coupling defect; measuring the population showed
    # it is the convention CLAUDE.md describes ("interfaces carry nearly the full public API"), and
    # fixing the single instance would have made the tree less consistent, not more.
    _mr = subprocess.run([sys.executable, "tools/_modref.py", "--check"],
                         capture_output=True, text=True)
    if _mr.returncode != 0:
        print(_mr.stdout + _mr.stderr)
        sys.exit("GATE FAILED: a modref calls a member that does not exist in the implementer.")

    # SUBMODULE CONTIGUITY -- a RATCHET, pinned at 193 breaks of 591 scope-blocks (2026-12-05).
    # The owner's submodule convention ("we group stuff within a module as if it were its own
    # module ... it's an arrangement syntax") is a SECOND arrangement axis, and `canon_check.py`
    # knows only the first: it orders by CLASS band and is blind to the scope segment, so this
    # drift was invisible for as long as it existed. Ratcheted rather than pass/fail so it can
    # enter the gate GREEN and block a regression now -- `canon_check.py` is the counter-example,
    # never wired in and quietly carrying 64 non-canonical files.
    _sm = subprocess.run([sys.executable, "tools/_submodules.py", "--check"],
                         capture_output=True, text=True)
    if _sm.returncode != 0:
        print(_sm.stdout + _sm.stderr)
        sys.exit("GATE FAILED: submodule contiguity regressed -- see _submodules.py.")

    # VACUOUS ASSERTIONS -- fatal on VACUOUS only; WEAK stays advisory.
    # An assertion that cannot fail is a green light wired to nothing, and it is indistinguishable
    # from a real one in every summary the gate prints: it counts toward the 21,519, it shows in the
    # `+` column, and it never goes red. Measured 2026-09-15 across 4,219 positive `expect` sites:
    # 0 vacuous, 12 weak. Gating it keeps that 0 a fact rather than a memory.
    _vc = subprocess.run([sys.executable, "tools/_vacuous.py", "--check"],
                         capture_output=True, text=True)
    if _vc.returncode != 0:
        print(_vc.stdout + _vc.stderr)
        sys.exit("GATE FAILED: a positive assertion cannot fail (vacuous).")

    # CONFORMANCE and HEAVY-PREFIX, both fatal on VIOLATIONS only.
    # ADDED 2026-09-14, after a fix-verification pass found that both tools' "0" was a
    # HAND-MEASURED figure. The gate byte-compiled them and ran conformance's selftest, but never
    # ran either tool -- so re-introducing X-02 (`ORBR|A_Fuel` gated only by a self-granting
    # `SECURE`, VERIFIED EXPLOITABLE before it was fixed) or X-04 (a single-prefixed `C_`/`A_`
    # whose tree reaches a heavy `URH_` scan) would have left the gate GREEN.
    #
    # The principle, and it generalises past these two: a number quoted in an audit document as
    # evidence of a repair must be one the gate RE-DERIVES on every run. Otherwise it is a claim
    # about the past, and the repair it certifies can be undone without anything going red.
    #
    # Both are deliberately fatal on VIOLATIONS ONLY. Conformance carries 114 OBSERVATIONS (where
    # the documentation is narrower than correct practice) and _heavy also reports an over-budget
    # inventory; failing on those would make the check unusable and therefore ignored.
    for _tool, _why in (("_conformance.py", "conformance violation(s)"),
                        ("_heavy.py", "a single-prefixed C_/A_ reaching a heavy read")):
        _r = subprocess.run([sys.executable, "tools/" + _tool, "--check"],
                            capture_output=True, text=True)
        if _r.returncode != 0:
            print(_r.stdout + _r.stderr)
            sys.exit(f"GATE FAILED: {_why} -- see {_tool}.")

    # TOOL INTEGRITY. Every analysis tool lives in `tools/` as a `_*.py`; none of them is imported
    # by the gate, so a syntax error in one is INVISIBLE here. That is not hypothetical -- on
    # 2026-09-12 an edit to `_conformance.py`'s rule text left an unescaped quote inside a string,
    # and the gate went GREEN TWICE before anyone ran the tool. A green gate was reporting on a
    # suite whose conformance checker could not start.
    #
    # So: byte-compile every tool, and run `--selftest` on the ones that have it. Compiling is the
    # part that catches the failure above; the selftests are the part that catches a rule quietly
    # matching nothing. Both are seconds. A tool that cannot run is worse than a missing tool,
    # because its silence reads as "clean".
    _tools = sorted(t for t in glob.glob("tools/_*.py")
               if os.path.basename(t) != os.path.basename(__file__))
    _broken = []
    for t in _tools:
        r = subprocess.run([sys.executable, "-m", "py_compile", t], capture_output=True, text=True)
        if r.returncode != 0:
            _broken.append(f"   {t}: will not compile\n{r.stderr.strip()}")
    if _broken:
        sys.exit("GATE FAILED: analysis tool(s) are broken -- their silence would read as clean:\n"
                 + "\n".join(_broken))
    _st_failed = []
    for t in _tools:
        if "--selftest" not in read(t):
            continue
        r = subprocess.run([sys.executable, t, "--selftest"], capture_output=True, text=True)
        if r.returncode != 0:
            _st_failed.append(f"   {t} --selftest exited {r.returncode}\n{(r.stdout + r.stderr).strip()}")
    if _st_failed:
        sys.exit("GATE FAILED: analysis tool selftest(s) failed:\n" + "\n".join(_st_failed))

    reachable = set()
    for g in GATE: reachable |= closure(g)

    orphans = []
    for p in sorted(glob.glob("**/*.repl", recursive=True)):
        p = os.path.normpath(p)
        if not ASSERT.search(read(p)): continue
        if p in reachable or excluded(p): continue
        n = len(ASSERT.findall(read(p)))
        orphans.append((n, p))

    print(f"GATE: {len(GATE)} entrypoints, {len(reachable)} files reachable")
    if orphans:
        print(f"\n!! {len(orphans)} ORPHANED asserting file(s) -- written, passing, executed by NOTHING:")
        for n, p in sorted(orphans, reverse=True): print(f"   {n:5d} assertions   {p}")
    else:
        print("orphan check: clean -- every asserting file is reachable from the gate")

    if a.audit_only: return 1 if orphans else 0

    from concurrent.futures import ThreadPoolExecutor
    if a.events is not None:
        import _gatevents as EV
        EV.manifest(len(GATE), len(reachable))
    print(f"\nrunning {len(GATE)} entrypoints on {a.j} workers ...\n")
    t0 = time.time()
    # --live streams completions instead of blocking on ex.map. Worth having for one reason: a
    # green gate is 6 minutes of silence, and silence is indistinguishable from a hang. The
    # ordering it prints is COMPLETION order, not the sorted table below, so the long tail of
    # heavy entrypoints is visible as it happens -- which is also the clearest way to see WHY the
    # wall time is what it is (see the Audit Book's plant chapter: the floor is the longest single
    # entrypoint, not the total work).
    if a.live:
        from concurrent.futures import as_completed
        results, nfail = [], 0
        with ThreadPoolExecutor(max_workers=a.j) as ex:
            futs = [ex.submit(run_one, g) for g in GATE]
            for i, f in enumerate(as_completed(futs), 1):
                r = f.result(); results.append(r)
                broke = (not r["ok"]) or r["fail"]
                nfail += 1 if broke else 0
                print(f"  [{i:3d}/{len(GATE)}] {'FAIL' if broke else '  ok'} "
                      f"{r['secs']:6.1f}s {r['pos']+r['neg']:6d} asserts  "
                      f"{os.path.basename(r['path'])}"
                      + (f"   <-- {nfail} failing so far" if broke else ""), flush=True)
    else:
        with ThreadPoolExecutor(max_workers=a.j) as ex:
            results = list(ex.map(run_one, GATE))
    results.sort(key=lambda r: -r["secs"])

    pos = sum(r["pos"] for r in results); neg = sum(r["neg"] for r in results)
    bad = [r for r in results if not r["ok"] or r["fail"]]
    print(f"{'secs':>7} {'+':>6} {'-':>5} {'fail':>5}  entrypoint")
    for r in results:
        print(f"{r['secs']:7.1f} {r['pos']:6d} {r['neg']:5d} {r['fail']:5d}  "
              f"{'' if r['ok'] and not r['fail'] else 'BROKEN '}{r['path']}")
    print(f"\nwall {time.time()-t0:.1f}s   executed {pos+neg} assertions ({pos} positive, {neg} negative)")
    for r in bad:
        print(f"\n--- {r['path']} ---\n{r['tail']}")
    verdict = "\nGATE FAILED" if bad or orphans else "\nGATE GREEN"
    print(verdict)
    if a.events is not None:
        import _gatevents as EV
        EV.verdict("FAILED" if (bad or orphans) else "GREEN", pos, neg, time.time() - t0,
                   detail=("; ".join(os.path.basename(r["path"]) for r in bad[:8])
                           + (f"; +{len(orphans)} orphan(s)" if orphans else "")))
        EV.close()
    # CANONICAL RECEIPT. _suite_stats.py sources "assertions executed per full gate run" from the
    # most recent GREEN gate output, and used to FIND that output by globbing /tmp. That glob has
    # now been wrong twice for the same reason. 2026-09-15: it matched on EXTENSION (.log/.out), so
    # a run redirected to .txt was invisible. 2026-09-17: fixed to scan CONTENT -- but only of
    # files matching `/tmp/gate*`, i.e. it still depended on the operator's FILENAME. On
    # 2026-09-20 three green runs were written to /tmp/g9.log, /tmp/gb2.log and /tmp/gmtx2.log;
    # none matched, so REPL_SUITE_STATS.md quoted 25,196 from the PREVIOUS DAY while claiming to
    # quote "the most recent green gate output" -- self-consistent, gate-green, and a day wrong.
    #
    # The lesson both fixes missed: you cannot infer an artefact from a name the operator chose.
    # The gate now writes its OWN receipt to a fixed path, so the figure's provenance no longer
    # depends on how stdout happened to be redirected.
    try:
        with open(GATE_RECEIPT, "w") as _fh:
            _fh.write(f"GATE RECEIPT {time.strftime('%Y-%m-%d %H:%M:%S')}\n"
                      f"GATE: {len(GATE)} entrypoints, {len(reachable)} files reachable\n"
                      f"wall {time.time()-t0:.1f}s   executed {pos+neg} assertions "
                      f"({pos} positive, {neg} negative)\n{verdict.strip()}\n")
    except OSError:
        pass
    return 1 if (bad or orphans) else 0

if __name__ == "__main__":
    sys.exit(main())
