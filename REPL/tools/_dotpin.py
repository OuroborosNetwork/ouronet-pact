#!/usr/bin/env python3
"""_dotpin.py -- which modules must be REDEPLOYED when another module is upgraded.

WHY THIS EXISTS, and it cost a live transaction to learn.

A cross-module call written with a DOT -- `(KBN.A_BunnyRGBSet ...)` -- resolves at the CALLER's
deploy time and the callee's code is pinned into the caller. A call written with a MODREF --
`(ref-KBN::A_BunnyRGBSet ...)` -- resolves at RUNTIME. Measured, not assumed:

    module A calls B.f  (dot)         module A calls ref-B::f  (modref)
    upgrade B                          upgrade B
    B.f  -> "NEW"                      B.f  -> "NEW"
    A.g  -> "OLD"   <-- pinned         A.g  -> "NEW"

MAINNET, 2026-10-02. KBN was upgraded at block 621,458 to write Arweave artwork into the Bunny
RGB Set. AQP-BOOT's Step 1 ran at block 621,472 -- fourteen blocks LATER -- and wrote the OLD
placeholder strings, because AQP-BOOT had not been redeployed and was still carrying the KBN it
was compiled against. The owner then had to repair the set by hand with C_UpdateSetNonceURI.

Nothing reported it. The deploy planner orders a round by DEPENDENCY, which is the right order
for a first deploy and says nothing about who must be REFRESHED after a single-module upgrade.
`CLAUDE.md` has a cascade rule, but it is about INTERFACES -- bump B's interface and every module
naming it must bump too. This is a DIFFERENT cascade with no rule attached: upgrade B's BODY and
every module that dot-calls B keeps the old body, silently, with no version to disagree about.

TWO SEVERITIES, AND THE SECOND IS WORSE THAN STALENESS. Measured 2026-10-03, both directions:

    callee fn is PURE COMPUTE      upgrade B -> A.g returns the OLD value. Silent. Stale.
    callee fn READS B'S TABLES     upgrade B -> A.g ABORTS:
                                     "Execution aborted, hash not blessed for module B: <hash>"

The second is not a stale answer, it is a DEAD CALLER. Pact rejects table access from code
carrying a superseded module hash unless that hash is explicitly `bless`ed. THE TREE CONTAINS
ZERO `bless` CALLS -- grepped -- so every dot edge whose callee touches its own tables is a latent
hard break on that callee's next upgrade, and the planner's dependency order says nothing about it
because a first deploy has no superseded hash to reject.

KBN survived only because it owns NO TABLES: `A_BunnyRGBSet` computes and calls outward, so the
pinned copy ran happily and wrote the previous artwork. Had KBN owned a table, Step 1 would have
aborted instead -- louder, and far easier to diagnose.

Only CODE is pinned; TABLE CONTENTS are not. A pinned reader that still resolves returns CURRENT
data -- verified: a row written after the pin reads back through it correctly. The exposure is the
callee's own logic, and its own table ACCESS RIGHTS.

USAGE
  python3 REPL/tools/_dotpin.py                   every dot edge, grouped by callee
  python3 REPL/tools/_dotpin.py --upgrade KBN     who must be redeployed if KBN ships
  python3 REPL/tools/_dotpin.py --check           fail if a dot edge is not registered below
"""
import argparse
import sys, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOPS = ("1_SOVEREIGN", "2_CITIZEN")

# KNOWN DOT EDGES, as (caller-file-basename, callee). Registered rather than merely counted,
# for the reason the IMP registry gives: a number nobody can attribute is a number nobody
# re-derives. A NEW edge is fatal in --check, so adding one is a decision with a reason
# attached, not a default.
#
# Most of these are READS whose logic is stable, and they are listed to be seen, not to be
# fixed. The one that caused harm is marked.
KNOWN = {
    ("04_AQP-BOOT.pact", "KBN"),        # <-- THE 2026-10-02 INCIDENT. Hardcoded URLs in the
                                        # callee body; AQP-BOOT must be redeployed after any
                                        # KBN change or Step 1 writes the previous artwork.
    ("04_AQP-BOOT.pact", "AQP-ANK"), ("04_AQP-BOOT.pact", "AQP-FVT"),
    ("04_AQP-BOOT.pact", "AQP-POOL"), ("04_AQP-BOOT.pact", "DPDC"),
    ("04_AQP-BOOT.pact", "TS02-C3"),
    ("01_DALOS.pact", "TS01-C1"),
    # RPS KEEPS ONLY TWO. Its other four edges (AQP-ANK, DPDC-T, DPOF, TFT) were made solely by
    # bodies that moved to AQP-RPSC on 2026-10-29, so they became orphans the moment the split
    # landed -- and this tool said so, which is the whole reason it detects orphans. My first
    # version of the note below claimed RPS "still makes them". It does not.
    ("04_RPS.pact", "AQP-POOL"), ("04_RPS.pact", "AQP-SCORE"),
    ("05_FVT.pact", "RPS"),
    # AQP-FVT's one-line FACADES dot-call, and this one joins them: the block around
    # URCi_CollectFull is a run of `(RPS.URC_X ...)` delegations with no `let` to hang a modref
    # binding on. Its SEVENTEEN other AQP-RPSC call sites DO use modrefs -- see the note below for
    # why that distinction is load-bearing rather than cosmetic.
    ("05_FVT.pact", "AQP-RPSC"),
    # AQP-RPSC is the cost/client surface split out of RPS on 2026-10-29. Its 25 members were RPS's
    # own bodies, so they reach RPS's readers the same way 09_AQP-INFO does -- by dot call --
    # rather than threading a modref through 91 inherited call sites.
    #
    # ITS CALLERS USE MODREFS, NOT DOT CALLS, and that is not a style preference. The first cut
    # had AQP-FVT/AQP-DSA/AQP-INFO dot-calling AQP-RPSC, and `_ignis_price_sheet.py` then published
    # ELEVEN AQP-FVT entrypoints as "? -- cumulator not resolvable statically (reader lives in
    # another module)". The walker follows `ref-MOD::`; it is blind to a dot call. CLAUDE.md says
    # the same thing from the other direction: cross-module calls use `::`, and this registry is
    # the ledger of exceptions. So the exception stops at AQP-RPSC's own inherited reads.
    ("04b_RPSC.pact", "RPS"),
    # ADDED 2026-12-01 with the Dominance Point work's cut-D split (HANDOFF-vesta-dominance-lane
    # §22). `URC_StakeScoreDeltaSumForClasses` and the `URC_Tier*` trio moved RPS -> AQP-RPSC
    # because `04_RPS.pact` had 46 bytes of deploy headroom left and could not take the
    # collect-side correctness fix. They brought their callees with them: the delta-sum reader
    # dot-calls AQP-SCORE (URC_StakeScoreDeltaIgnisUnit, UR_SCR|ScoreClass) and AQP-POOL
    # (URC_PoolActiveScoreIds). Both were already dot-called FROM RPS for the same reason this
    # registry exists -- the callees are module-only on their owners -- so the exception moved
    # with the code rather than being created by it.
    # DEPLOY ORDER IS SATISFIED: AQP-SCORE (02) and AQP-POOL (03) both deploy before AQP-RPSC.
    ("04b_RPSC.pact", "AQP-SCORE"),
    ("04b_RPSC.pact", "AQP-POOL"),
    # AQP-VCT reaches the moved `URC_Tier*` price readers and `URC_StakeScoreDeltaSumForClasses`
    # at their new home -- 36 sites, all previously `RPS.` dot calls carried over unchanged in
    # form. AQP-RPSC deploys before AQP-VCT, so the pin is sound.
    ("06_VCT.pact", "AQP-RPSC"),
    # AQP-EVCT composes the eviction leg list out of readers that are MODULE-ONLY on their owners:
    # RPS::URHC_BuildInjectScorePlans and RPS::URC_LiveClaimable are not on
    # AcquisitionRewardPerShareV5, and AQP-FVT::URC_CollectPoolId is not on its interface either.
    # URC_LiveClaimable in particular CANNOT be declared -- it is the projection reader the plan
    # filter needs, and the collect path reaches its siblings the same way. Everything EVCT WRITES
    # goes through declared XE_ entrypoints on a modref; only these reads are dot calls.
    ("08b_EVCT.pact", "RPS"), ("08b_EVCT.pact", "AQP-FVT"),
    # INHERITED, not new. These four were 04_RPS.pact's, and the 25 bodies that moved brought
    # their dot calls with them -- so the edges changed OWNER rather than appearing. RPS's copies
    # are deleted above, because after the split it makes none of them.
    ("04b_RPSC.pact", "AQP-ANK"), ("04b_RPSC.pact", "DPDC-T"),
    ("04b_RPSC.pact", "DPOF"),    ("04b_RPSC.pact", "TFT"),
    ("06_VCT.pact", "AQP-ANK"), ("06_VCT.pact", "AQP-POOL"), ("06_VCT.pact", "DPDC-T"),
    ("06_VCT.pact", "DPOF"), ("06_VCT.pact", "RPS"), ("06_VCT.pact", "TFT"),
    ("07_MTX-AQP.pact", "RPS"), ("08_DSA.pact", "RPS"),
    ("09_AQP-INFO.pact", "AQP-DSA"), ("09_AQP-INFO.pact", "AQP-FVT"),
    ("09_AQP-INFO.pact", "AQP-POOL"), ("09_AQP-INFO.pact", "AQP-SCORE"),
    ("09_AQP-INFO.pact", "AQP-VCT"), ("09_AQP-INFO.pact", "DPDC"),
    ("09_AQP-INFO.pact", "RPS"), ("09_AQP-INFO.pact", "TS02-C3"),
    ("01_AOZ+.pact", "ATS"),
    ("01_BSD-L.pact", "DPDC"), ("02_BSD-E.pact", "DPDC"), ("03_BSD-R.pact", "DPDC"),
    ("04_BSD-C.pact", "DPDC"), ("01_NOSFERATU.pact", "DPDC"), ("02_KBunnies.pact", "DPDC"),
    ("03_CADUCEUS.pact", "DPTF"), ("01_Spark.pact", "DPTF"), ("05_STOAICO.pact", "DPTF"),
    ("99_TS02-CPAD.pact", "STOAICO"), ("04_O-UI-FOUR.pact", "STOAICO"),
}


def _files():
    for top in TOPS:
        for d, _, fs in os.walk(os.path.join(ROOT, top)):
            if os.sep + "Audit" in d + os.sep:
                continue
            for f in sorted(fs):
                if f.endswith(".pact"):
                    yield os.path.join(d, f)


def scan():
    """Every (caller-file, callee, line, fn) where a DOT reaches another module."""
    mods = set()
    for p in _files():
        mods |= set(re.findall(r'^\(module\s+([^\s()]+)', open(p, encoding="utf8",
                                                               errors="ignore").read(), re.M))
    alt = "|".join(re.escape(m) for m in sorted(mods, key=len, reverse=True))
    pat = re.compile(r'\((' + alt + r')\.([A-Za-z][\w|>-]*)')
    out = []
    for p in _files():
        raw = open(p, encoding="utf8", errors="ignore").read()
        own = set(re.findall(r'^\(module\s+([^\s()]+)', raw, re.M))
        for i, ln in enumerate(raw.split("\n"), 1):
            # `;;` comments only -- a dot inside a string literal is rare enough here that
            # stripping them too would cost more precision than it buys.
            for callee, fn in pat.findall(ln.split(";;")[0]):
                if callee not in own:
                    out.append((os.path.relpath(p, ROOT), callee, i, fn))
    return out


def _reads_own_tables(mod):
    """Does `mod` touch its own tables anywhere? That is the severity switch: a pinned caller of
    a table-touching module ABORTS on upgrade, where a pinned caller of a pure one merely goes
    stale. Deliberately coarse -- module-level, not per-function -- because a caller pins the
    whole module, and because under-reporting here produces a silent hard break."""
    for p in _files():
        raw = open(p, encoding="utf8", errors="ignore").read()
        if re.search(r'^\(module\s+' + re.escape(mod) + r'\b', raw, re.M):
            body = re.sub(r';;[^\n]*', '', raw)
            if re.search(r'\((?:read|with-read|with-default-read|select|keys|insert|update|write|'
                         r'fold-db|txids|txlog)\s', body):
                return True
    return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--upgrade", metavar="MODULE",
                    help="who must be redeployed if MODULE ships")
    ap.add_argument("--check", action="store_true",
                    help="gate mode: fail on a dot edge not in KNOWN")
    ap.add_argument("--closure", metavar="MODULES",
                    help="FIXPOINT: who must redeploy if this comma-separated set ships")
    ap.add_argument("--cover", metavar="ROUND",
                    help="does a _deploybundle.py round contain its own dot-pin closure?")
    a = ap.parse_args()
    edges = scan()

    def _modof(relpath):
        """The module name a file declares, or None. A file may host an interface only."""
        try:
            raw = open(os.path.join(ROOT, relpath), encoding="utf8", errors="ignore").read()
        except OSError:
            return None
        m = re.search(r'^\(module\s+([^\s()]+)', raw, re.M)
        return m.group(1) if m else None

    def _closure(seed_mods):
        """Fixpoint of 'ships M -> must also ship every file that dot-calls M'.

        ONE PASS IS NOT ENOUGH, and PureV43 is the proof: shipping AQP-RPSC to refresh its RPS
        pin makes AQP-FVT's pin to AQP-RPSC stale, and shipping AQP-FVT makes AQP-EVCT's pin to
        AQP-FVT stale. A one-pass answer was 6 modules where the answer was 8, and a round one
        hop from correct is indistinguishable from correct until a call aborts weeks later.
        """
        mods, files, why = set(seed_mods), set(), {}
        frontier = list(mods)
        while frontier:
            nxt = []
            for m in frontier:
                for f, c, _, _ in edges:
                    if c != m:
                        continue
                    why.setdefault(f, set()).add(m)
                    if f not in files:
                        files.add(f)
                        fm = _modof(f)
                        if fm and fm not in mods:
                            mods.add(fm)
                            nxt.append(fm)
            frontier = nxt
        return mods, files, why

    if a.closure:
        seed = [x.strip() for x in a.closure.split(",") if x.strip()]
        mods, files, why = _closure(seed)
        extra = sorted(f for f in files if _modof(f) not in set(seed))
        print(f"DOT-PIN CLOSURE of {len(seed)} seed module(s): {len(mods)} module(s) total.")
        print("   Deploy-chain order satisfies every edge because the chain is itself")
        print("   dependency-ordered -- but a caller that lands BEFORE a module it dot-calls")
        print("   pins the PRE-ROUND hash and is stale on arrival, reporting success.\n")
        for f in sorted(files):
            n = sum(1 for g, c, _, _ in edges if g == f and c in mods)   # mods IS the closure
            print(f"   {f}   ({n} site(s) -> {', '.join(sorted(why[f]))})")
        if extra:
            print(f"\n   {len(extra)} file(s) are NOT in the seed and must be added.")
        else:
            print("\n   The seed already contains its own closure.")
        return 0

    if a.cover:
        # THE ROUND IS READ OUT OF `_deploybundle.py`, not re-derived here. A second notion of
        # "what this round ships" is a second thing to drift, which is the mistake this whole
        # file exists to document.
        #
        # ONLY MEANINGFUL FOR THE PENDING ROUND, and this is a real limit rather than a caveat.
        # `round_modules` selects by GREPPING THE TREE for the round's bumped interface names, so
        # a round whose interfaces have since been superseded selects almost nothing: asked about
        # PureV42 -- the round this check exists because of -- it reports "ships 2 file(s)" and
        # clean, because the tree moved to AcquisitionRewardPerShareV15 and nothing names V13 any
        # more. HOW-DEPLOY-ROUNDS-WORK.md quotes "ships 5 module(s); dot-pin closure needs 11" as
        # this tool's output on V42; that figure is NOT reproducible after the fact and should not
        # be read as a regression test. Validate instead with a synthetic round over the CURRENT
        # tree -- a round shipping RPS alone must report 8 files left behind, two of them second
        # order (AQP-EVCT and AQP-BOOT, reached through AQP-FVT), which is the PureV43 fixpoint
        # case and the thing a one-pass implementation gets wrong.
        sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
        import _deploybundle as db
        if a.cover not in db.ROUNDS:
            print(f"!! no such round: {a.cover}")
            print("   known: " + ", ".join(sorted(db.ROUNDS)))
            return 1
        rnd = db.ROUNDS[a.cover]
        db.RND = rnd
        ships = (db.chain_pacts() if rnd.get("all_modules") else db.round_modules(rnd))
        for rel in rnd.get("also", []):
            ships.add(os.path.normpath(os.path.join(ROOT, rel)))
        for rel, _anchor in rnd.get("extra", []):
            ships.add(os.path.normpath(os.path.join(ROOT, rel)))
        ships -= {os.path.normpath(os.path.join(ROOT, k)) for k in (rnd.get("excluded") or {})}
        ship_rel = {os.path.relpath(x, ROOT) for x in ships}
        ship_mods = {m for m in (_modof(r) for r in ship_rel) if m}
        closure_mods, files, why = _closure(ship_mods)
        missing = sorted(f for f in files if f not in ship_rel)
        print(f"ROUND {a.cover} ships {len(ship_rel)} file(s) / {len(ship_mods)} module(s).")
        if missing:
            print(f"\n!! DOT-PIN CLOSURE NEEDS {len(ship_rel) + len(missing)} -- "
                  f"{len(missing)} file(s) LEFT BEHIND:\n")
            for f in missing:
                n = sum(1 for g, c, _, _ in edges if g == f and c in closure_mods)
                print(f"   {f}   ({n} site(s) -> {', '.join(sorted(why[f]))})")
            print("\n   Each dot-calls a module this round redeploys, so each keeps executing the\n"
                  "   OLD copy -- and ABORTS with 'hash not blessed' wherever that copy touches\n"
                  "   its own module's tables. Add them to the round.")
            return 1
        print("dot-pin cover: clean -- the round contains its own closure; no module outside it\n"
              "dot-calls any module it ships.")
        return 0

    if a.upgrade:
        hit = sorted({f for f, c, _, _ in edges if c == a.upgrade})
        if not hit:
            print(f"{a.upgrade}: no module dot-calls it -- upgrading it refreshes every caller.")
            return 0
        tabled = _reads_own_tables(a.upgrade)
        verb = ("HARD-BREAKS" if tabled else "PINS STALE CODE INTO")
        print(f"UPGRADING {a.upgrade} {verb} {len(hit)} MODULE(S).")
        if tabled:
            print(f"   {a.upgrade} reads its OWN tables, so a pinned caller does not go stale -- it")
            print(f"   ABORTS with 'hash not blessed'. The tree blesses nothing. These must be")
            print(f"   redeployed IN THE SAME ROUND, not eventually:\n")
        else:
            print(f"   {a.upgrade} touches no table of its own, so pinned callers keep WORKING with")
            print(f"   the OLD logic -- silently. Redeploy these or they answer from the old body:\n")
        for f in hit:
            n = sum(1 for g, c, _, _ in edges if g == f and c == a.upgrade)
            print(f"   {f}   ({n} call site(s))")
        return 0

    pairs = {(os.path.basename(f), c) for f, c, _, _ in edges}
    if a.check:
        new = sorted(pairs - KNOWN)
        if new:
            print(f"!! {len(new)} UNREGISTERED cross-module DOT call(s):")
            for f, c in new:
                print(f"   {f} -> {c}")
            print("\nA dot call PINS the callee's code at this module's deploy time. Either use a\n"
                  "modref (`ref-X::fn`), or add the pair to KNOWN in _dotpin.py with a reason and\n"
                  "make sure the deploy order redeploys this module after that one.")
            return 1
        gone = sorted(KNOWN - pairs)
        if gone:
            print(f"!! {len(gone)} registered dot edge(s) NO LONGER EXIST -- delete them:")
            for f, c in gone:
                print(f"   {f} -> {c}")
            return 1
        print(f"dot-pin: clean -- {len(edges)} dot call site(s) across {len(pairs)} "
              f"registered (caller, callee) pair(s)")
        return 0

    by = {}
    for f, c, ln, fn in edges:
        by.setdefault(c, []).append((f, ln, fn))
    print(f"{len(edges)} cross-module DOT call site(s); {len(by)} callee(s).")
    print("Upgrading a callee leaves every caller below on the OLD code until redeployed.\n")
    for c in sorted(by, key=lambda k: -len(by[k])):
        fs = sorted({f for f, _, _ in by[c]})
        print(f"  {c:<12} {len(by[c]):>3} site(s) in {len(fs)} file(s): {', '.join(os.path.basename(x) for x in fs)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
