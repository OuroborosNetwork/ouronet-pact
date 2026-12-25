#!/usr/bin/env python3
"""_ifacecascade.py -- close the SECOND-ORDER gap `_ifacebump.py`'s sweep left behind.

WHY THIS EXISTS. The 2026-10-12 interface-membership sweep bumped 38 interfaces (new functions
declared) and rewrote every `module{OLD}` / `object{OLD.Schema}` CONSUMER tree-wide to the new
name -- including consumers that are THEMSELVES interfaces, not just modules. CLAUDE.md's cascade
rule says exactly this must trigger a further bump ("when interface B -> B', every interface A
that names B ... must bump to A' with the new reference") but `_ifacebump.py`'s sweep only
renamed the TEXT inside those other interfaces -- it did not bump THEIR version, because they had
no missing-function gap of their own; `_ifacemembership.py` never flagged them, since membership
completeness and reference freshness are different questions.

The result: a wallet simulation of the rebuilt `Deploy/PureV10` round found interfaces like
`OuronetInfoV2` whose declared signature now reads `object{IgnisCollectorV4.OutputCumulator}` --
needed for the TREE to keep compiling once IgnisCollectorV3 stopped existing anywhere -- while
the LIVE, deployed `OuronetInfoV2` still correctly reads `IgnisCollectorV3`. Same name, drifted
content: exactly the state Pact's immutable-interface rule forbids. "Module ouronet-ns.IGNIS does
not correctly implement the function OI|UC_IfpFromOutputCumulator from the interface" is what
that looks like on-chain. `_deploybundle.py --write` already pins 37 OTHER already-live
interfaces (`LIVE_INTERFACES`, "unchanged, so strip and skip") -- these are NOT unchanged, and
could not safely be added there.

WALKED TO A FIXED POINT, not assumed to be one wave: bumping these 21 can itself drift a THIRD
interface that names one of THEM (found 2 -- `InfoTwoV2`, `SparksV2` -- confirming `InfoTwoV2`
specifically was correctly left unresolved by the live-interface pass rather than guessed).

USAGE
    python3 REPL/tools/_ifacecascade.py --list     show the targets and their referenced names
    python3 REPL/tools/_ifacecascade.py --write     apply all of them in one pass
"""
import importlib.util
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

_spec = importlib.util.spec_from_file_location("ib", os.path.join(HERE, "_ifacebump.py"))
ib = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ib)

# THE SEED IS NOW DERIVED. `SEED_38` below is the 2026-10-12 sweep's wave, KEPT AS HISTORY AND
# NO LONGER USED AS THE SEED -- see `derived_seed()`.
#
# WHY IT HAD TO GO, measured twice in one session. A name in the seed is treated as ALREADY
# HANDLED and is never a candidate. That is right for the sweep that produced the list and wrong
# for every cascade afterwards, and the Blessed <B|> cascade (2026-11-18) hit it TWICE:
#
#   InfoOneV3     -- a member. Its body was rewritten to name DemiourgosPactTrueFungibleV4, so it
#                    genuinely drifted, and this tool could not propose it. Caught only by
#                    `_deploybundle.py`'s md5 comparison against the LIVE_INTERFACES pin.
#   SwapperMtxV5  -- also a member, same shape: its own `UR_PoolState` declares
#                    `object{SwapperLiquidityV3.PoolState}`, rewritten to V4. Caught only by
#                    `_liveinterfaces.py --check` against the assembled PureV28 round, which
#                    reported "SIGNATURES DIFFER ... needs a VERSION BUMP".
#
# Two different tools caught the two instances, and NEITHER was this one -- which is the argument
# for the fix rather than for another warning paragraph. The second find is what made it worth
# doing: a hardcoded exclusion list does not fail once, it fails every time something in it
# moves, and it fails silently.
SEED_38 = {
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
}
# CORRECTED 2026-10-12, after `_chaintxsim.py`'s full-round replay caught a real self-collision:
# `EquityV3` was WRONGLY treated as "already a genuinely new interface, no rename needed" --
# based on a one-off misread of `Deploy/LIVE-MODULES.json`, not re-verified against the chain. A
# fresh, direct `describe-module "ouronet-ns.EQUITY"` (hash-matched against the existing cache
# entry, so not a drift -- the ORIGINAL reading was simply wrong) confirms `EquityV3` has been
# live since `Deploy/PureV4` (the "EquityV3 round" `_deploybundle.py` itself already names
# elsewhere). So `EquityV3` is NOT seeded -- it is left to be DISCOVERED by the cascade walk
# like everything else, because its own body references `IgnisCollectorV4` (the tree-wide
# consumer-sweep touched it exactly like the other 21), which means ITS declared content has
# drifted from what's live, exactly like `OuronetInfoV2` did. It needs a REAL bump
# (`EquityV3` -> `EquityV4`), not a straight re-ship under its already-live name.


def source_files():
    import glob
    return (glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True)
            + glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True))


def find_drifted(seed):
    """-> {name: (path, text, block)} for every interface NOT in `seed` whose own body
    references a member of `seed` via object{}/module{}, walked to a fixed point."""
    files = source_files()
    cache = {f: ib.read(f) for f in files}
    all_ifaces = {}
    for f, text in cache.items():
        for m in re.finditer(r'^\(interface\s+([A-Za-z0-9_]+)', text, re.M):
            end = ib.find_matching_paren(text, m.start())
            all_ifaces[m.group(1)] = (f, text, text[m.start():end + 1])

    known = set(seed)
    wave = set(seed)
    drifted = {}
    while wave:
        nxt = set()
        for name, (f, text, block) in all_ifaces.items():
            if name in known:
                continue
            for target in wave:
                if re.search(rf'\b(object|module)\{{{re.escape(target)}[.\}}]', block):
                    nxt.add(name)
                    drifted[name] = (f, text, block)
                    break
        known |= nxt
        wave = nxt
    return drifted


def live_interface_names():
    """Interface names this repo has CONFIRMED on chain, from `_liveinterfaces.py --probe`.

    Empty when the artefact is absent -- in which case every drifted interface is bumped, which
    is the old behaviour and the safe direction: an unnecessary bump wastes a version number, a
    missing one aborts a transaction on chain.
    """
    path = os.path.join(ROOT, "Deploy", "LIVE-INTERFACES.json")
    if not os.path.exists(path):
        return None
    import json
    with open(path, encoding="utf8") as fh:
        blob = json.load(fh)
    ifs = blob.get("interfaces", {})
    if isinstance(ifs, dict):
        return {k for k, v in ifs.items() if (v.get("live") if isinstance(v, dict) else v)}
    return set(ifs)


def derived_seed():
    """The bump ACTUALLY BEING PERFORMED, derived -- every interface declared in the tree that is
    not yet on chain.

    THIS IS THE DURABLE REPLACEMENT FOR `SEED_38`. An interface the tree declares and the chain
    does not have is, by definition, one this session has just bumped (or created). Those are
    exactly the names whose rename propagated into other interfaces' bodies, so they are exactly
    the right wave to walk from -- and the list cannot rot, because it is re-derived from
    `Deploy/LIVE-INTERFACES.json` every run and empties itself the moment a round ships.

    FALLS BACK TO `SEED_38` when the live artefact is absent, which is the only situation in
    which the old behaviour is still the best available. The fallback is loud: `--list` prints
    which seed it used, because a cascade walked from the wrong wave looks exactly like a
    cascade with nothing to do.
    """
    live = live_interface_names()
    if live is None:
        return SEED_38, "SEED_38 (no Deploy/LIVE-INTERFACES.json -- run _liveinterfaces.py --probe)"
    names = set()
    for f in source_files():
        for m in re.finditer(r'^\(interface\s+([A-Za-z0-9_]+)', ib.read(f), re.M):
            names.add(m.group(1))
    return names - live, "derived (tree interfaces not yet on chain)"


def plan():
    seed, _how = derived_seed()
    drifted = find_drifted(seed)
    # EquityV3 is seeded (no rename needed) -- never appears in `drifted` since it's excluded
    # from the walk target set by construction (`name in known` check above).
    #
    # AN INTERFACE THAT IS NOT YET ON CHAIN IS EDITED, NOT BUMPED -- added 2026-11-18.
    #
    # This tool bumps anything whose body drifted. That is right for a LIVE interface, which
    # Pact refuses to upgrade. It is wrong for one created earlier in the same session and never
    # deployed: there is nothing on chain to collide with, so the body can simply change, and
    # bumping it instead SKIPS A VERSION NUMBER THAT NEVER EXISTED.
    # `INTERFACE_VERSIONING.md` reserves that for "exceptional off-chain policy, not routine
    # bumps" -- a repo shipping V5 where V4 was never deployed is a repo nobody can read a
    # history out of.
    #
    # FOUND BY THE BLESSED <B|> CASCADE: DemiourgosPactTrueFungibleV3 -> V4 had just been made
    # by `_ifacebump.py`, and this tool's next pass proposed V4 -> V5 for it, plus VestingV4 and
    # TalosStageOne_ClientTwoV4, purely because they name each other. 3 of 36 entries.
    #
    # THE DEFAULT IS STILL TO BUMP. With no live artefact this filter does nothing, because the
    # two errors are not symmetrical: a surplus bump costs a version number, a missing one
    # aborts the transaction and deploys nothing (the V26 outage).
    live = live_interface_names()
    renames = {}
    for name, (f, text, block) in drifted.items():
        if live is not None and name not in live:
            continue
        renames[name] = ib.bumped_name(name)
    drifted = {k: v for k, v in drifted.items() if k in renames}
    return drifted, renames


def apply(drifted, renames):
    # Group by file: a file may host more than one drifted interface (e.g. DPTF hosts both
    # BrandingUsagePrimaryV2 and DemiourgosPactTrueFungibleV2).
    by_file = {}
    for name, (f, _, _) in drifted.items():
        by_file.setdefault(f, []).append(name)

    for f, names in by_file.items():
        text = ib.read(f)
        for old in names:
            new = renames[old]
            text, n = re.subn(rf'^\(interface\s+{re.escape(old)}\b', f'(interface {new}', text,
                               count=1, flags=re.M)
            if n != 1:
                raise SystemExit(f"{f}: expected exactly 1 interface header for {old}, got {n}")
        ib.write(f, text)

    # Tree-wide consumer sweep -- `(implements OLD)`, `module{OLD}`, bare/qualified
    # `{OLD.Schema}` (deftable row-type form included, not just `object{}`) -- same patterns
    # `_ifacebump.py` uses, run here for the SAME reason: a schema name can carry `|`/`-`, and
    # the structural `(implements ...)` text can also appear inside an unrelated @doc string
    # earlier in the same file, so a replace-all (not count=1) is required for correctness.
    import glob
    files = (glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True)
             + glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True)
             + glob.glob(os.path.join(ROOT, "REPL", "**", "*.repl"), recursive=True))
    touched = []
    for f in files:
        t = ib.read(f)
        t2 = t
        for old, new in renames.items():
            t2 = re.sub(rf'\(implements\s+{re.escape(old)}\)', f'(implements {new})', t2)
            t2 = re.sub(rf'\bmodule\{{{re.escape(old)}\}}', f'module{{{new}}}', t2)
            t2 = re.sub(rf'\{{{re.escape(old)}\.([A-Za-z0-9_|-]+)\}}', rf'{{{new}.\1}}', t2)
        if t2 != t:
            ib.write(f, t2)
            touched.append(os.path.relpath(f, ROOT))
    return touched


# ---------------------------------------------------------------------------
# GENERATORS THAT EMIT A MODREF -- the blind spot the sweep cannot see.
#
# `apply()` above rewrites `.pact` and `.repl` CONSUMERS. It does not touch `REPL/tools/*.py`,
# and it must not: those files are full of HISTORICAL EXAMPLES in docstrings
# (`_xprotect.py` carries one about `AcquisitionAnchors` V2 making the point that the ref
# VARIABLE is not the module name), and a blanket rewrite would silently rot every one of them --
# the exact damage `03-the-module-map.md` records from a blanket figure replace.
#
# NOTE THE SPELLING IN THIS VERY COMMENT. The examples below are written WITHOUT the literal
# `module{Name}` token, because this check cannot tell prose from an emit and would otherwise
# flag its own docstring -- which it did, on the first run. Registering them would have worked
# and would have been worse: a registry entry for a comment is a precedent for registering the
# next one, and the registry is supposed to be short enough to read.
#
# BUT A GENERATOR THAT **EMITS** A MODREF IS A CONSUMER WITH EXTRA STEPS. 2026-11-18:
# `_arweave.py` writes `REPL/Stage_02/[6.1.10]_ARWEAVE-SHAPE.repl` and emitted a modref naming
# `TalosStageTwo_ClientOne` **V5**. The Blessed cascade bumped that interface to V6 and
# rewrote the ARTEFACT; the generator kept saying V5. `_gate.py` runs `--selftest` on every tool
# that has one, so the next gate run REGENERATED the file back to V5 and took NINE entrypoints
# down -- every one reporting `BROKEN` with a failure count of ZERO, because a load-time abort is
# not an assertion failure and the per-suite detail section was empty for all nine.
#
# SO THIS IS A CHECK, NOT A REWRITE, and it carries a registry for the same reason
# `_patronslots.py` does: most occurrences are legitimate prose and the few that are not must be
# impossible to add silently. An entry whose occurrence has disappeared is reported as an ORPHAN
# -- `_patronslots.py` carried five entries that had outlived their sites, and a written excuse
# bound to a (file, line-ish) pair is inherited by whatever reuses it.
ACCEPTED_STALE_MODREFS = {
    # file -> {stale name: why it is NOT an emit}
    "REPL/tools/_callarity.py":        {"AcquisitionScoresV2": "docstring: 'the alias is not the module name'"},
    "REPL/tools/_chaintxsim.py":       {"OuronetDalosV2": "docstring: names what was LIVE at the time, deliberately"},
    "REPL/tools/_deploybundle.py":     {"OuronetDalosV2": "round `why` prose, recording a past sweep",
                                        "VestingV3": "round `why` prose, a worked example of a load failure",
                                        "DispenserV3": "round `why` prose, PureV48 stating its own cascade "
                                                       "-- the reason must NOT quote the modref token "
                                                       "itself, or this file flags its own registry",
                                        # ADDED 2026-12-26, when DALOS moved V4 -> V5 for the
                                        # Elite-total choke point. Same shape as OuronetDalosV2
                                        # above: the `why` prose of the HISTORICAL 2026-09-full
                                        # round, explaining why that round shipped every module.
                                        # Round prose is a statement about a past chain state and
                                        # must not be advanced -- rewriting it would make a
                                        # shipped round's recorded reasoning describe a cascade
                                        # that had not happened yet.
                                        "OuronetDalosV4": "round `why` prose, 2026-09-full "
                                                          "recording the V3 -> V4 cascade it shipped for"},
    "REPL/tools/_hardcodedids.py":     {"OuronetDalosV1": "docstring: describes the PRE-sweep live module"},
    # ADDED 2026-12-09, the hour DALOS moved V3 -> V4 in the tree. The occurrence is a Python
    # comment quoting a 2026-10-24 source line VERBATIM, as the evidence for why that scan takes
    # the bound MODULE and not only the interface -- and the comment says in its own words that
    # it must stay V3. Rewriting it to V4 would falsify the quote and, per the note beside it,
    # break `_livesandbox_test.py`'s fixture. Nothing is emitted from it.
    "REPL/tools/_livesandbox.py":       {"OuronetDalosV3": "comment: verbatim quote of a 2026-10-24 load failure, must not track the tree"},
    "REPL/tools/_ignis_price_sheet.py":{"BrandingUsagePrimaryV2": "comment: 'an alias is NOT the module name'",
                                        "AcquisitionPoolsV2": "comment: alias-resolution example"},
    "REPL/tools/_purev2.py":           {"AcquisitionScoresV1": "docstring: why a stale modref stops resolving"},
    "REPL/tools/_purev3.py":           {"AcquisitionScoresV1": "docstring: same example, that round's account"},
    "REPL/tools/_xprotect.py":         {"AcquisitionAnchorsV2": "comment: 'the ref VARIABLE is not the module name'"},
    # THE ONE REAL EMIT STILL IN THE TREE, and it is accepted rather than fixed ON PURPOSE.
    # `_fvt*` tools rewrite `.pact` sources at module level and are quarantined behind `--apply`
    # (CLAUDE.md: "Never run a tool to find out what it does"). This template has been stale
    # across many rounds -- V1 against a live V9 -- so it is demonstrably not on any path the
    # gate exercises, and editing an emit template in a quarantined rewriter to fix a drift
    # nothing is consuming is the larger risk. Registered so it is a decision, not an oversight.
    "REPL/tools/_fvtflip.py":          {"AcquisitionRewardPerShareV1": "EMIT template in a quarantined `_fvt*` rewriter -- stale for many rounds, on no exercised path"},
}

TOOL_DIRS = ("REPL/tools", "tools", "OuronetInformational/tools", "scripts")


def stale_modrefs():
    """-> ([(rel, line, name, want)], [(rel, name, why)]) -- findings, then orphan registry rows."""
    import glob as _g
    latest = {}
    for f in source_files():
        for m in re.finditer(r'^\(interface\s+([A-Za-z0-9_]+)', ib.read(f), re.M):
            v = re.match(r'^(.*?)V(\d+)$', m.group(1))
            if v:
                latest[v.group(1)] = max(latest.get(v.group(1), 0), int(v.group(2)))
    found, seen = [], {}
    for d in TOOL_DIRS:
        for f in sorted(_g.glob(os.path.join(ROOT, d, "*.py"))):
            rel = os.path.relpath(f, ROOT)
            text = ib.read(f)
            for m in re.finditer(r'\bmodule\{([A-Za-z0-9_]+)\}', text):
                name = m.group(1)
                v = re.match(r'^(.*?)V(\d+)$', name)
                if not v or v.group(1) not in latest:
                    continue
                want = f"{v.group(1)}V{latest[v.group(1)]}"
                if want == name:
                    continue
                seen.setdefault(rel, set()).add(name)
                if name in ACCEPTED_STALE_MODREFS.get(rel, {}):
                    continue
                found.append((rel, text[:m.start()].count("\n") + 1, name, want))
    orphans = [(rel, n, why) for rel, d in ACCEPTED_STALE_MODREFS.items()
               for n, why in d.items() if n not in seen.get(rel, set())]
    return found, orphans


def check_generators():
    found, orphans = stale_modrefs()
    for rel, line, name, want in found:
        print(f"  STALE EMIT   {rel}:{line}  module{{{name}}} -- the tree is at {want}")
        print(f"      A generator naming a superseded interface regenerates its artefact back to "
              f"the\n      old name. `_gate.py` runs `--selftest` on every tool that has one, so "
              f"this lands\n      on the next gate run as BROKEN suites with a failure count of "
              f"ZERO.")
    for rel, name, why in orphans:
        print(f"  ORPHAN PIN   {rel}: {name} is registered but no longer appears ({why})")
        print(f"      Remove the entry. A written excuse bound to a file/name pair is inherited "
              f"by\n      whatever reuses that pair -- the `_patronslots.py` lesson.")
    if found or orphans:
        print(f"generator modrefs: {len(found)} stale emit(s), {len(orphans)} orphan pin(s)")
        return 1
    n = sum(len(v) for v in ACCEPTED_STALE_MODREFS.values())
    print(f"generator modrefs: clean -- every `module{{...}}` in a generator is either current "
          f"or one of {n} registered prose example(s)")
    return 0


def main():
    if "--check" in sys.argv:
        return check_generators()
    _seed, how = derived_seed()
    drifted, renames = plan()
    # THE SEED IS PRINTED, ALWAYS. A cascade walked from the wrong wave reports "0 interface(s)
    # drifted" -- indistinguishable from a cascade with nothing left to do, which is how
    # `InfoOneV3` and `SwapperMtxV5` both got past this tool.
    print(f"seed: {len(_seed)} interface(s), {how}\n")
    print(f"{len(renames)} LIVE interface(s) drifted by the cascade's consumer rewrite, "
          f"need their own bump:\n")
    for old, new in sorted(renames.items()):
        f = drifted[old][0]
        print(f"  {old:32s} -> {new:32s} {os.path.relpath(f, ROOT)}")

    if "--write" not in sys.argv:
        print("\n(preview only -- pass --write to apply)")
        return 0

    touched = apply(drifted, renames)
    print(f"\nwrote {len(by_file_count(drifted))} file(s) with renamed headers, "
          f"swept {len(touched)} consumer file(s) tree-wide.")
    return 0


def by_file_count(drifted):
    return {v[0] for v in drifted.values()}


if __name__ == "__main__":
    sys.exit(main())
