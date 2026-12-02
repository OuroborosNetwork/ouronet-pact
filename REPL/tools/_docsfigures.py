#!/usr/bin/env python3
"""_docsfigures.py -- the PROSE figures in OuronetDocumentation/ must still be true.

    python3 REPL/tools/_docsfigures.py [--check] [--selftest]

The generated regions of the documentation are already diffed (`_docspages`,
`_docsmodules`). Nothing checked the figures quoted in PROSE -- and those are the ones
a reader actually carries away, because they appear in sentences rather than tables.

They are also the ones that spread. "423 entrypoints" appears in twelve sections;
"122,969 lines" in eight. A figure quoted in one place and wrong is an error. A figure
quoted in twelve places and wrong is a documentation set that agrees with itself about
something false -- which is exactly the failure `_figuresync` was built for one folder
over, and its own lesson:

    A consistency check between N documents and one source proves the N documents
    consistent. It says nothing whatever about the source.

So this tool does NOT compare documents to each other. Each figure is RE-DERIVED from
the tree or the registry, then searched for in the prose. A figure that no longer
matches is fatal; a figure that has stopped appearing anywhere is reported too, because
a claim silently dropped is not the same as a claim corrected.

Deliberately small. Only cross-cutting figures belong here -- ones repeated across
sections, where a stale copy survives in a chapter nobody re-read. A per-chapter number
lives next to its own evidence and does not need this.
"""
import glob, json, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOCS = os.path.join(ROOT, "OuronetDocumentation")
REG = os.path.join(ROOT, "Deploy", "OURONET-REGISTRY.json")


def _reg():
    return json.load(open(REG, encoding="utf-8"))


def _tree_lines():
    """NEWLINE count -- `cat **/*.pact | wc -l`, which is the rule the published figure
    used. Counting lines per file instead gives 137,152, because 73 files in this tree
    do not end with a newline and a per-file count charges each of them one extra.

    Both rules are defensible. Only one matches the number in print, and the first
    version of this tool used the other one and reported `ok` anyway -- see the header
    of run() for why that was possible."""
    n = 0
    for p in glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True) + \
             glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True):
        with open(p, "rb") as fh:
            n += fh.read().count(b"\n")
    return n


def _tree_files():
    return len(glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True) +
               glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True))


def _tree_forms(kind):
    """Count top-of-line `(kind ` forms over the same two trees. ONE implementation for
    every definition kind on purpose: `defun` and `defcap` are quoted side by side in the
    prose, so counting them two different ways is how "the same tree" quietly comes to
    mean two different things in two figures that look comparable."""
    n = 0
    pat = re.compile(r"^\s*\(" + kind + " ")
    for p in glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True) + \
             glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True):
        with open(p, encoding="utf-8", errors="replace") as fh:
            n += sum(1 for l in fh if pat.match(l))
    return n


def _tree_defuns():
    return _tree_forms("defun")


def _tree_defcaps():
    return _tree_forms("defcap")


def figures():
    """label -> (value, how it was derived). Every one RE-DERIVED, never read back
    from the documentation it is about to check."""
    r = _reg()
    eps, pv = r["entrypoints"], r["previews"]
    # COUNTED OVER ENTRYPOINTS THAT HAVE A PREVIEW, not over all of them. This used to be
    # `len(eps) - same`, which quietly classed an entrypoint with NO PREVIEW AT ALL as one whose
    # preview "differs" -- a different defect wearing this figure's name, and one the reader of
    # "bind by NAME, not position" cannot act on.
    #
    # IT AGREED WITH `_docsref.py` FOR AS LONG AS EVERY ENTRYPOINT HAD A PREVIEW, which was true
    # until the V31 deploy put `LQD|C_WrapUnity` and `LQD|C_UnwrapUnity` on chain without one.
    # Then the generator wrote 435 and the checker demanded 437, and the gate could not go green
    # on any value, because the two tools publish and verify THE SAME SENTENCE. Measured
    # 2026-11-22; the gap was exactly those two.
    #
    # The predicate below is now character-for-character `_docsref.py`'s. If one is edited the
    # other must be -- the real fix is one source, and that is a larger change than this.
    divergent = sum(1 for v in eps.values()
                    if v.get("preview") in pv
                    and [(x["name"], x["type"]) for x in v["params"]]
                        != [(x["name"], x["type"]) for x in pv[v["preview"]]["params"]])
    return {
        "client entrypoints": (len(eps), "registry entrypoints"),
        "fully sponsored": (sum(1 for v in eps.values()
                                if v.get("sponsorship", {}).get("sponsored") is True),
                            "registry sponsorship.sponsored is true"),
        "previews with a DIFFERENT param list": (divergent,
                                                 "registry, compared by (name,type); "
                                                 "entrypoints with NO preview are excluded"),
        "contract lines": (_tree_lines(), "wc -l over 1_SOVEREIGN + 2_CITIZEN"),
        "source files": (_tree_files(), "*.pact under 1_SOVEREIGN + 2_CITIZEN"),
        "defun count": (_tree_defuns(), "^\\s*\\(defun over the same tree"),
        "defcap count": (_tree_defcaps(), "^\\s*\\(defcap over the same tree"),
    }


#;;A figure of three digits is not distinctive. "109" occurs in six of these documents as
#;;a line number, a function count and a count of other things, so a bare presence search
#;;on it would report `ok` forever -- the same false pass the header of run() describes,
#;;arrived at from the other direction: there, the comparison could not fail; here, the
#;;search could not miss. For such a figure the match must also SAY WHAT IS COUNTED. The
#;;line-count figure needs no such help: six digits with separators is distinctive.
#;;
#;;The templates are ANCHORED ON THE NUMBER rather than being a keyword anywhere on the
#;;line, and that distinction was not academic. The first version asked only for /file/i
#;;somewhere on a matching line, and a negative test at 110 passed on
#;;
#;;    "28 = 110 functions across 8 files (the AQP family plus DPTF and PYTHIA)"
#;;
#;;-- a sentence counting functions, satisfying a check about files, 20 characters away.
#;;Hence `[^.|\d]{0,20}?`: no intervening DIGIT, so a second count in the same clause
#;;cannot lend its noun to the first.
#;;
#;;This is why `source files` was not a checked figure until 2026-11-22, and the cost of
#;;that was measured when it was added -- the prose had said 107 since the tree held 107,
#;;through two files being added, in five sections, under a tool reporting all figures ok.
NEEDS_LABEL = {"defcap count": [r"(?<![\d,]){v}\b[^.|\d]{0,20}?\bdefcaps?\b",
                                r"\bdefcaps?\b[^\d]{0,12}?{v}\b"],
               "source files": [r"(?<![\d,]){v}\b[^.|\d]{0,20}?\bfiles?\b",
                                r"\bfiles?\b[^|\d]{0,10}\|\s*{v}\s*\|"]}

# NEAR-MISS KEYWORDS, keyed the same as NEEDS_LABEL but consulted by the STALE scan below,
# not the ABSENT one -- a separate dict because the two checks have different false-positive
# shapes. ABSENT needs a template anchored on the exact value (so "110 functions" cannot
# satisfy a check about files 20 characters away); STALE only needs to know whether a
# coincidental same-magnitude number is talking about THIS figure at all. Added 2026-11-29,
# the day a real but unrelated "10,000" (a share-tier cap) and "9,999" (a forged-percentage
# example) both drifted into `defun count`'s 1% window by sharing no more than four digits
# with it -- the run() docstring already claims a near-miss "carries the same label nearby";
# this is what makes that true for the two labels with no inherent distinctiveness of their
# own (a bare four-digit number is not evidence of anything, the OPPOSITE of the six-digit
# line count the module docstring calls out as needing no such help).
NEAR_KEYWORDS = {"defun count": r"defuns?|functions?",
                 "contract lines": r"\blines?\b"}


def prose():
    out = {}
    for p in glob.glob(os.path.join(DOCS, "**", "*.md"), recursive=True):
        t = open(p, encoding="utf-8").read()
        # strip generated regions: those are already diffed elsewhere, and a figure
        # that appears ONLY inside one is not a prose claim.
        t = re.sub(r"<!-- @generated:.*?-->.*?<!-- @end:.*?-->", "", t, flags=re.S)
        out[os.path.relpath(p, ROOT)] = t
    return out


def run():
    """Two distinct failures, and the first version of this tool could only see one.

    It searched for the CURRENT value and reported `ok` when it appeared -- so a figure
    that had drifted showed as absent, not as wrong, and one that had drifted to a value
    ALSO present elsewhere in the prose showed as fine. The `stale` branch was literally
    `extend([])`: a comparison that could not fail, in a tool whose whole job is
    comparison. Found on its first real run, because the line count disagreed and the
    tool said `ok`.

    Now: a figure must appear, AND no NEAR-MISS of it may appear. A near-miss is a
    number within 1% carrying the same label nearby -- which is what a stale copy of a
    drifting count looks like."""
    figs, docs = figures(), prose()
    stale, absent = [], []
    for label, (val, how) in figs.items():
        pat = re.compile(r"\b" + f"{val:,}".replace(",", "[,]?") + r"\b")
        tmpl = NEEDS_LABEL.get(label)
        if tmpl is None:
            where = [f for f, t in docs.items() if pat.search(t)]
        else:
            vp = f"{val:,}".replace(",", "[,]?")
            lab = [re.compile(x.replace("{v}", vp), re.I) for x in tmpl]
            where = [f for f, t in docs.items()
                     if any(any(c.search(l) for c in lab) for l in t.splitlines())]
        if not where:
            absent.append((label, val, how))
            continue
        lo, hi = int(val * 0.99), int(val * 1.01)
        near = re.compile(r"\b(\d{1,3}(?:,\d{3})+|\d{4,})\b")
        kw = NEAR_KEYWORDS.get(label)
        for f, t in docs.items():
            for line in t.splitlines():
                # A near-miss ON THE SAME LINE as the correct value is a deliberate
                # comparison, not a stale copy. The module map carries exactly this:
                # "122,969 | 123,042 | agree, deliberately ... a logical-lines count
                # gives 123,042, because 73 files lack a trailing newline."
                # The first version of this rule flagged it, which would have trained
                # whoever ran the tool to ignore its output -- the failure mode that
                # ends with a checker switched off and protecting nothing.
                if pat.search(line):
                    continue
                for m in near.finditer(line):
                    other = int(m.group(1).replace(",", ""))
                    if other == val or not (lo <= other <= hi):
                        continue
                    # A bare four-to-six-digit number is not evidence of anything for a
                    # label with no inherent distinctiveness -- see NEAR_KEYWORDS above.
                    # ANCHORED ON THE MATCH, not "anywhere on the line": a 92-char line
                    # can carry the word "function" nowhere near this number and talking
                    # about something else entirely (measured -- "a forged 9,999% ...
                    # the function that takes its output", 70+ chars from the digits to
                    # the word). Same discipline NEEDS_LABEL already uses for ABSENT.
                    if kw:
                        window = line[max(0, m.start() - 30):m.end() + 30]
                        if not re.search(kw, window, re.I):
                            continue
                    stale.append((label, val, other, f))
    return figs, stale, absent


def selftest():
    ok = True
    figs = figures()
    if figs["client entrypoints"][0] <= 0:
        print("  selftest: registry yielded no entrypoints"); ok = False
    # The rule this tool exists to enforce: figures are derived, not read back.
    src = open(os.path.abspath(__file__), encoding="utf-8").read()
    if "OuronetDocumentation" in src.split("def figures", 1)[1].split("def prose", 1)[0]:
        print("  selftest: figures() reads the documentation -- circular"); ok = False
    # Generated regions must be stripped, or a prose check passes on generated text.
    d = prose()
    if any("@generated:module-page" in t for t in d.values()):
        print("  selftest: generated regions not stripped"); ok = False
    print("  selftest OK" if ok else "  selftest FAILED")
    return ok


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        sys.exit(0 if selftest() else 1)
    figs, stale, absent = run()
    for label, (val, how) in figs.items():
        mark = "ABSENT" if any(a[0] == label for a in absent) else "ok"
        print(f"  {mark:6s} {label:38s} {val:>10,}   ({how})")
    for label, val, other, f in stale:
        print(f"\n  NEAR-MISS  {label}: tree says {val:,}, prose carries {other:,} in {f}")
    if absent or stale:
        print(f"\ndocs figures: {len(absent)} figure(s) NO LONGER APPEAR in prose.")
        print("Either the tree moved and the documentation was not updated, or the claim")
        print("was dropped. Both need a human; a silently dropped claim is not a correction.")
        sys.exit(1 if "--check" in sys.argv else 0)
    print(f"\ndocs figures: clean -- all {len(figs)} cross-cutting figures still match the tree")
