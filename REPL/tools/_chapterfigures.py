#!/usr/bin/env python3
"""_chapterfigures.py -- the Integration chapter quotes the registry; check it still says that.

    python3 REPL/tools/_chapterfigures.py [--check]

WHY. `docs/CHAPTER-INTEGRATION/` is written to a rule it states in its own front matter: "where a
figure appears, it was read from the source or a REPL run, not remembered". Fifteen of those
figures are derived from `Deploy/OURONET-REGISTRY.json`, which is REGENERATED from the chain. So
every one of them is a claim with an expiry date nobody can see.

That is the same shape as the price sheet and the ARCHITECTURE figures, and it gets the same
treatment: the number is recomputed here and compared to the prose. A stale figure reads exactly
as authoritative as a fresh one -- and this chapter is written to be published, where a wrong
number outlives anyone's memory of how it was obtained.

WHAT THIS DOES NOT DO. It does not check prose, only the figures it is told about. A claim added
to the chapter without a row here is unguarded, and that is a real gap rather than a silent one:
the tool reports how many rows it checked, so a chapter that grows while this does not is
visible in the diff.
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REG = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.json")
CH = os.path.join(ROOT, "docs", "CHAPTER-INTEGRATION")


def figures():
    """Everything the chapter claims, recomputed from the registry."""
    d = json.load(open(REG, encoding="utf8"))
    eps, prev = d["entrypoints"], d["previews"]

    paired = same = diff = 0
    for v in eps.values():
        pv = prev.get(v.get("preview") or "")
        if not pv:
            continue
        paired += 1
        if [p["name"] for p in v["params"]] == [p["name"] for p in pv["params"]]:
            same += 1
        else:
            diff += 1

    sponsored = sum(1 for v in eps.values()
                    if (v.get("sponsorship") or {}).get("sponsored"))
    resolved = sum(1 for v in eps.values()
                   if (v.get("ownership") or {}).get("resolved"))
    always = cond = via_param = via_reader = 0
    for v in eps.values():
        for r in ((v.get("ownership") or {}).get("requires") or []):
            if r.get("when") == "ALWAYS": always += 1
            elif r.get("when") == "CONDITIONAL": cond += 1
            if r.get("via") == "parameter": via_param += 1
            elif r.get("via") == "reader": via_reader += 1

    fam = {}
    for k in eps:
        f = k.split(".", 1)[1].split("|")[0]
        fam[f] = fam.get(f, 0) + 1

    return {
        "entrypoints":        len(eps),
        "previews":           len(prev),
        "paired":             paired,
        # TOTAL MINUS PAIRED, as a figure in its own right. The chapter used to say "all 451
        # client entrypoints are paired" and the claim below was pinned to `paired` -- so when
        # UNITY and PureV38 shipped five entrypoints ahead of their previews, 451 stayed TRUE
        # and the word "all" silently stopped being. A claim on a count cannot catch a change
        # in the RELATIONSHIP between two counts; this is that relationship, named.
        "unpaired":           len(eps) - paired,
        "preview_params_same": same,
        "preview_params_diff": diff,
        "sponsored":          sponsored,
        "unsponsored":        len(eps) - sponsored,
        "ownership_resolved": resolved,
        # DERIVED, AND GUARDED BECAUSE THE PROSE STATES IT. `entrypoints` and
        # `ownership_resolved` were both checked while their DIFFERENCE -- which the chapter
        # quotes as "the remaining N" -- was not. It read 39 against an actual 40, and did so
        # before the registry moved as well: a figure nobody computed, in a chapter whose rule is
        # that figures are read rather than remembered.
        "ownership_unresolved": len(eps) - resolved,
        "ownership_always":   always,
        "ownership_cond":     cond,
        "own_via_parameter":  via_param,
        "own_via_reader":     via_reader,
        "alias_paired":       sum(1 for v in eps.values() if v.get("previewVia")),
        "external_caps":      sum(1 for v in eps.values() if v.get("externalCaps")),
        "dpsf_dpnf":          fam.get("DPSF", 0) + fam.get("DPNF", 0),
        # The chapter tells a client the registry holds NO readers, which is why reader names
        # need their own existence check. If that ever stops being true the advice changes.
        "readers_indexed":    sum(1 for k in eps if any(t in k for t in
                                  ("|UR_", "|URC_", "|URH_", "|URD_", ".UR_", ".URC_"))),
    }


# (file, the exact substring the prose must contain, key into figures(), how it is written)
CLAIMS = [
    # 445/465 -> 446/466 on 2026-12-19: PureV72's rename made `INFO_AQP-FVT|InjectCurrent`
    # pair, so one more entrypoint has a preview and its param list differs like almost every
    # other. `preview_params_same` is UNCHANGED at 20 -- the new pair joined the diff side.
# 457 -> 453 and same 20 -> 17 on 2026-12-24 (PureV80). `same` moved for the FIRST time
    # since this row was written, and it moved by DELETION rather than by any pair starting to
    # agree: ClearDispoForeign, CCp_InjectFixChunk and CCp_UnstaleAll were all matching pairs
    # and all three are gone. Nothing crossed from diff to same.
    ("03-cost-preview.md", "**453 of the 470 entrypoints have a preview", "preview_params_diff", 453),
    ("03-cost-preview.md", "Only 17 match",                          "preview_params_same", 17),
    # 490 -> 483 on 2026-12-24 (PureV80). NINE previewed entrypoints were DELETED with the
    # staleness subsystem; nothing was added on this side, because TS02-C4's seventeen doors
    # are previewed by their generic twins rather than by readers of their own.
    ("03-cost-preview.md", "carries **483** of them",                "previews",            483),
    # PAIRED IS NOT THE ENTRYPOINT COUNT, and conflating them is how this line went stale once
    # already. CORRECTED 2026-10-10: the gap it described is CLOSED -- all 437 entrypoints now
    # have an `INFO_` preview, because PureV6 gave the four `CC_Vacate*` the previews they had
    # been missing. So paired == entrypoints TODAY, which is exactly the coincidence that made
    # the two look interchangeable the first time. They are still different questions; this row
    # checks `paired`, and it will diverge again the next time an entrypoint ships ahead of its
    # preview.
    ("03-cost-preview.md", "**470 of the 488** client",            "paired",              470),
    # 2 -> 1 on 2026-12-19. The one that went away was never a missing reader: it was the
    # `LightInject`/`InjectCurrent` NAME mismatch, fixed by PureV72. The remaining one is
    # `AQP-FVT|C_IssueScoreFromLatchedTemplate`, genuinely without an `INFO_`.
        # 1 -> 12 on 2026-12-22, and this is the break the prose beside it PREDICTED. PureV76 shipped
    # AQP-STAKE's eleven SHORT client twins ahead of their `INFO_` readers, so eleven entrypoints
    # are live and unpriceable by a client; the twelfth is `AQP-FVT|C_IssueScoreFromLatchedTemplate`,
    # unpaired since PureV63. "Handle `preview: null`" stopped being advice and became the only
    # way to render the stake surface.
        # 12 -> 1 on 2026-12-22. PureV77 shipped the eleven `INFO_AQP-STAKE|*` readers V76 had left
    # behind, so `previews` went 479 -> 490 and `paired` 466 -> 477. The remaining one is
    # `AQP-FVT|C_IssueScoreFromLatchedTemplate`, unpaired since PureV63 and unrelated.
# 1 -> 18 on 2026-12-24 (PureV80), and SEVENTEEN of those are a DECISION rather than a gap.
    # `TS02-C4`'s doors are exact twins of already-previewed ops -- same core call, same price,
    # and the resettle leg they add collects no IGNIS -- so the twin's quote IS the quote.
    # Owner ruling: no new readers are to be written for them. The eighteenth is the real gap,
    # `AQP-FVT|C_IssueScoreFromLatchedTemplate`, unpaired since PureV63.
    #
    # THE TWO KINDS MUST NOT BE SUMMED WITHOUT SAYING SO, which is why the prose names both.
    # A reader comparing only the headline would conclude the surface got worse at pricing
    # itself; it did not -- the unpriceable set grew by a category priced somewhere else on
    # purpose, and shrank by nine operations that no longer exist.
    ("03-cost-preview.md", "**EIGHTEEN ARE UNPAIRED",                "unpaired",            18),
# 23 -> 22: PureV80 deleted `DPTF|C_ClearDispoForeign`, whose `INFO_DPTF|ClearDispoForeign`
    # was one of the alias-paired readers.
    ("03-cost-preview.md", "**Twenty-two** entrypoints have a reader", "alias_paired",     22),
    ("02-signing-and-caps.md", "480 of the 488 client entrypoints",  "sponsored",           480),
    ("02-signing-and-caps.md", "Every one of those 480",             "sponsored",           480),
    ("02-signing-and-caps.md", "### The eight that are NOT sponsored", "unsponsored",        8),
    ("02-signing-and-caps.md", "**451 of 488** entrypoints",         "ownership_resolved",  451),
    ("02-signing-and-caps.md", "The remaining 37 reach an ownership", "ownership_unresolved", 37),
    # 206 -> 207 on 2026-12-14, same cause as own_via_parameter below: PureV70 brought eleven
    # modules' DEPLOYED ownership surface to parity with the repo. Measured against the
    # committed registry: always 205->207, cond 421->423, parameter 455->459, reader 171->171.
    ("02-signing-and-caps.md", "215 requirements always bind",       "ownership_always",    215),
    ("02-signing-and-caps.md", "447 are reached inside an `if`",    "ownership_cond",      447),
    # 458 -> 459 on 2026-12-14, by PureV70. NOT the round's own entrypoint: `AQP-DSA` shipped
    # in transaction 02, and its DEPLOYED copy had only `executor | parameter | ALWAYS` where
    # the repo also carries `patron | parameter | CONDITIONAL`. The round brought the live
    # ownership surface to parity, so the figure moved by one. Checked before blessing, by
    # diffing per-entrypoint counts against the committed registry rather than accepting the
    # delta -- which is the whole point of pinning it here.
    ("02-signing-and-caps.md", "485 requirements name an account",  "own_via_parameter",   485),
    ("02-signing-and-caps.md", "177 name one the contract",          "own_via_reader",      177),
    ("02-signing-and-caps.md", "Four launchpad purchases require",   "external_caps",       4),
    ("05-reading-data.md", "It contains\n**zero reader functions**",     "readers_indexed",     0),
]


def main():
    if not os.path.isfile(REG):
        sys.exit("chapter figures: registry not found -- refusing to report on nothing.")
    fig = figures()
    bad = []
    for fname, phrase, key, claimed in CLAIMS:
        path = os.path.join(CH, fname)
        if not os.path.isfile(path):
            bad.append(f"{fname}: file missing")
            continue
        text = open(path, encoding="utf8").read()
        actual = fig[key]
        if actual != claimed:
            bad.append(f"{fname}: {key} is now {actual}, the table here still says {claimed} "
                       f"(prose: \"{phrase}\")")
        elif phrase not in text:
            bad.append(f"{fname}: the prose no longer contains \"{phrase}\" -- it was reworded "
                       f"or removed, so this row guards nothing")
    if bad:
        print("CHAPTER FIGURE DRIFT:")
        for b in bad:
            print("   " + b)
        print("\nThe chapter's own rule is that a figure is read, not remembered. Re-read it.")
        # EXIT 2, NOT 1 -- "BUILT, AWAITING A HUMAN".
        #
        # Nothing here failed. The registry regenerated correctly, the claims were checked
        # correctly, and the answer is that the surface MOVED and someone has to re-read the
        # prose. Reporting that as exit 1 says the build broke, which is false.
        #
        # Owner, 2026-11-08, on seeing a red step 8 after a successful deploy: *"we wouldn't
        # show failed on a step, because it would mean it failed, when it actually had a
        # succeeding answer."* Exactly -- and a red that is routinely wrong teaches people to
        # ignore the red that matters.
        #
        # The convention already existed for `_auditdelta`'s missing judgement block; this is
        # the same category and had simply never been classified. The GATE is unaffected: it
        # tests for non-zero, so drift is still fatal there.
        return 2
    print(f"chapter figures: clean -- {len(CLAIMS)} claims checked against the registry "
          f"({fig['entrypoints']} entrypoints, {fig['previews']} previews)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
