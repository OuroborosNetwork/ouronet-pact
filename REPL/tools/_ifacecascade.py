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

# The 38 originally-bumped names -- the seed wave. Any OTHER interface whose own body names one
# of these (or a later wave) via `object{}`/`module{}` has drifted and needs its own bump.
#
# THIS SEED IS THE 2026-10-12 SWEEP'S, HARDCODED, AND IT DOES NOT TRANSFER TO A LATER CASCADE.
# A name in here is treated as ALREADY HANDLED -- never a candidate -- which is right for the
# sweep that produced it and wrong afterwards. The Blessed <B|> cascade (2026-11-18) hit this:
# `InfoOneV3` is a member, its body was rewritten to name DemiourgosPactTrueFungibleV4, and this
# tool could not propose it because membership excludes it. It shipped as a changed-but-pinned
# interface and was caught only by `_deploybundle.py`'s md5 comparison against LIVE_INTERFACES.
#
# The durable fix is to DERIVE the seed from the bump actually being performed rather than carry
# one sweep's list forever. Not done here, because changing the seed mid-cascade would re-walk a
# tree already half-rewritten; recorded so the next cascade does not rediscover it the same way.
# Until then: after running this tool, ALWAYS run `_deploybundle.py --check` and treat any
# "interface X has CHANGED" as a target this tool was structurally unable to see.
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


def plan():
    drifted = find_drifted(SEED_38)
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


def main():
    drifted, renames = plan()
    print(f"{len(renames)} interface(s) drifted by the original sweep's consumer rewrite, "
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
