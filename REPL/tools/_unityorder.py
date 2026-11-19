#!/usr/bin/env python3
"""_unityorder.py -- put UNITY's definitions in StoicSyntax order, CARRYING THEIR COMMENTS.

    python3 REPL/tools/_unityorder.py --check    report what is out of order
    python3 REPL/tools/_unityorder.py --apply    rewrite the module

WHY NOT `tools/stoic_reorder.py`. That tool moves forms correctly and DROPS the comment lines
sitting above them -- `tools/canon_check.py` says so in its own output, and in this module almost
every definition carries an explanation that is the only record of why it is shaped as it is.
Losing those to a formatting pass would be a bad trade. So this one treats a definition as
"its leading comment block PLUS its body" and moves the pair.

WHAT IT ENFORCES (StoicSyntax-Prefixes.md Sec5.1.1). Five regions, and within the FUNCTIONS
region the seven classes in order:

    {1} GOVERNANCE   {2} POLICY   {3} CST   {4} CAPABILITIES   {5} FUNCTIONS
    5.1 Construct [UDC]   5.2 Compute [UC]   5.3 Read [UR/URC/URCi]   5.4 Validate [UEV/CAP]
    5.5 Write [W]         5.6 Aux/X [XI/XE/XB]                        5.7 User [A/C]

STABLE WITHIN A CLASS. Related functions written next to each other stay next to each other;
only their class position moves. A sort that also reshuffled within a class would churn the diff
and lose the author's grouping for no gain.

THE GENERATED EMISSION REGION MOVES AS ONE BLOCK. Its markers travel with it, so
`_unityemission.py --write` still finds them afterwards.
"""
import io
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODULE = os.path.join(ROOT, "0_Stoa", "unity", "01_UNITY.pact")

# prefix -> (region, class-within-functions). Longest prefix wins, so UCv_ beats UC_.
CLASSES = [
    ("UDCx_", 5, 1), ("UDC_", 5, 1),
    ("UCkx_", 5, 2), ("UCk_", 5, 2), ("UCv_", 5, 2), ("UCx_", 5, 2), ("UC_", 5, 2),
    ("URHCx_", 5, 3), ("URHC_", 5, 3), ("URHx_", 5, 3), ("URH_", 5, 3),
    ("URCix_", 5, 3), ("URCi_", 5, 3), ("URCv_", 5, 3), ("URCx_", 5, 3), ("URC_", 5, 3),
    ("URU_", 5, 3), ("URv_", 5, 3), ("UR_", 5, 3),
    ("UEV_", 5, 4), ("CAP_", 5, 4),
    ("WW_", 5, 5), ("WU_", 5, 5), ("WI_", 5, 5),
    ("XI_", 5, 6), ("XE_", 5, 6), ("XB_", 5, 6),
    ("AUx_", 5, 7), ("AU_", 5, 7), ("AAp_", 5, 7), ("AA_", 5, 7), ("Ap_", 5, 7), ("A_", 5, 7),
    ("CCp_", 5, 7), ("CC_", 5, 7), ("Cp_", 5, 7), ("C_", 5, 7),
]
REGION_TITLE = {1: "GOVERNANCE", 2: "POLICY", 3: "CST", 4: "CAPABILITIES", 5: "FUNCTIONS",
                6: "[UNITY-VESTA-VAULT Submodule]"}

# A SUBMODULE IS WRITTEN AS THOUGH IT WERE ITS OWN MODULE -- one contiguous block carrying its
# own complete region structure, exactly as `coin` writes `[UR-STOA-VAULT Submodule]`. Spreading
# its definitions through the parent's regions puts the vault's schema next to the coin's, its
# readers among the coin's readers, and leaves no place a reader can see the vault whole.
UVV = "UVV"
# (region, class) -> sub-banner. Region 1 uses the G-series of 02_IGNIS.pact; region 5 the
# seven function classes. Regions 2/3/4 carry no sub-banner from this tool: region 2 is already
# in canonical P1..P5 order as written, and region 4's C1..C4 BAND markers are authored comments
# that travel with the capability beneath them (the sort is stable, so the bands stay intact).
# C4 IS DECLARED, NOT INFERRED, and the canon is explicit about why (StoicSyntax-Prefixes Sec5.2):
# "you can't tell an ownership cap from a plain custom cap by its body, so GOLD is the one band
# that must be declared." UNITY's ownership gate is DEBIT -- `(enforce-guard (UR_Guard sender))`
# is the account-ownership proof for every spend in the module. Nothing else in region 4 proves
# ownership or governance; the governance pair lives in region 1.
C4_OWNERSHIP = {"DEBIT"}

SUB_TITLE = {(1, 1): "{G1}  constants", (1, 4): "{G4}  capabilities",
             (1, 5): "{G5}  functions",
             (5, 1): "{5.1}  Construct [UDC]", (5, 2): "{5.2}  Compute [UC]",
             (5, 3): "{5.3}  Read [UR/URC/URCi]", (5, 4): "{5.4}  Validate [UEV/CAP]",
             (5, 5): "{5.5}  Write [W]", (5, 6): "{5.6}  Aux/X [XI/XE/XB]",
             (5, 7): "{5.7}  User [A/C]",
             (5, 0): "{5.0}  non-canon names [interface-mandated]",
             (4, 1): "{C1}  true / composes only true", (4, 2): "{C2}  custom, non-composing",
             (4, 3): "{C3}  custom, composing", (4, 4): "{C4}  ownership / governance",
             (6, 1): "{UVV.3}  CST", (6, 2): "{UVV.4}  CAPABILITIES",
             (6, 10): "{UVV.5.0}  non-canon names", (6, 11): "{UVV.5.1}  Construct [UDC]",
             (6, 12): "{UVV.5.2}  Compute [UC]", (6, 13): "{UVV.5.3}  Read [UR/URC]",
             (6, 14): "{UVV.5.4}  Validate [UEV/CAP]", (6, 15): "{UVV.5.5}  Write [W]",
             (6, 16): "{UVV.5.6}  Aux/X [XI/XE/XB]", (6, 17): "{UVV.5.7}  User [A/C]"}
BAR = ";;<=========================================================================>"


def _collapse_bars(block):
    """Collapse a run of blank/`;;<====>` lines down to a single bar.

    THIS TOOL IS NOT IDEMPOTENT WITHOUT IT, and the loss guard cannot see the problem. Region
    bars are RE-EMITTED on every run, but the previous run's bars sit above a definition and are
    carried into its comment block like any other line -- so each `--apply` added one more bar
    per region, and the census deliberately excludes `;;<====` lines ("re-emitted, not lost"),
    which makes the accretion invisible to the very check meant to catch it. Measured: two empty
    banners after one run, five after two.
    """
    lines, out, run = block.split("\n"), [], []
    def flush():
        if not run:
            return
        if any(l.strip().startswith(";;<====") for l in run):
            out.append("    " + BAR)          # one bar stands for the whole run
        elif out:
            out.append("")                    # a pure blank run collapses to one blank
    for l in lines:
        if not l.strip() or l.strip().startswith(";;<===="):
            run.append(l)
            continue
        flush()
        run.clear()
        out.append(l)
    flush()
    return "\n".join(out)


def cap_band(name, body, bronze):
    """C1..C4 for a defcap (StoicSyntax-Prefixes Sec5.2), bands written C1 -> C4.

    C1 true-only, or composing only C1 (resolved to a FIXPOINT by the caller) -- bronze, and
       strictly highest priority: metadata (@doc/@event/@managed) does not hide a `true` body.
    C2 custom body, composes NOTHING.          C3 custom body AND composes.
    C4 proves ownership or governance -- declared above, because a body cannot reveal it.
    """
    if name in C4_OWNERSHIP:
        return 4
    if name in bronze:
        return 1
    return 3 if "(compose-capability" in body else 2


def _body_forms(body):
    """The defcap's top-level body forms, as head symbols: the arg list and the `@doc`/`@event`/
    `@managed` metadata removed, everything else kept.

    Written as a walker rather than a regex because the previous version asked only "is there
    more than one nested form?", which cannot tell `(compose-capability X)` from six `UEV_`
    validations -- and that is exactly the distinction the bands turn on."""
    s = re.sub(r'"(?:[^"\\]|\\.)*"', '""', body)        # strings out, so @doc cannot hide code
    s = s[s.index("(") + 1:]                              # step past `(defcap`
    forms, depth, head, first = [], 1, None, True
    i = 0
    while i < len(s):
        c = s[i]
        if c == "(":
            depth += 1
            if depth == 2:
                m = re.match(r'\s*([^\s()]*)', s[i + 1:])
                head = m.group(1) if m else ""
        elif c == ")":
            depth -= 1
            if depth == 1:
                if first:
                    first = False                          # the argument list
                elif head:
                    forms.append(head)
                head = None
            elif depth == 0:
                break
        elif depth == 1 and c == "@":
            j = s.index("\n", i) if "\n" in s[i:] else len(s)
            i = j
            continue
        i += 1
    return forms, re.sub(r'@[^\n]*', '', s)


def _is_trivial(body):
    """Body is the literal `true` once signature and metadata are stripped."""
    forms, stripped = _body_forms(body)
    return not forms and "true" in stripped.split()


def _nothing_but_composes(body):
    """Body does NOTHING BUT `compose-capability` -- the canon's wording, and the clause the
    first fixpoint dropped. `BULK_TRANSFER_DETAIL` composes a bronze cap AND runs six `UEV_`
    validations; calling it bronze put three validating gates in the trivial band."""
    forms, _ = _body_forms(body)
    return bool(forms) and all(f == "compose-capability" for f in forms)


def _composes_only(body):
    """The set of capabilities this one composes, by name."""
    return set(re.findall(r'\(compose-capability\s+\(([^\s)]+)', body))


def classify(kind, name):
    reg, cls = _classify_core(kind, name)
    if UVV not in name:
        return (reg, cls)
    # REMAP INTO THE SUBMODULE BLOCK, keeping the same internal ordering the parent uses -- the
    # submodule is a module, so it gets CST, then capabilities, then the function classes.
    if reg in (3, 4):
        return (6, 1 if reg == 3 else 2)
    return (6, 10 + cls)


def _classify_core(kind, name):
    """(region, class). Interface-mandated lower-case members are FUNCTIONS too -- they are the
    public fungible surface and have no StoicSyntax prefix by contract, so they sort last inside
    the User class rather than being left where they fell."""
    # REGION 1 IS THE GOVERNANCE REGION, and it is not inferable from the `def` kind: the
    # governance capability is a defcap like any other and the seven master keyset refs are
    # defconsts like any other, so without this they sort into {4} and {3} and the module has
    # no {1} at all. Matches 02_IGNIS.pact, which keeps GOV|MD_IGNIS, GOV, GOV|IGNIS_ADMIN and
    # GOV|Demiurgoi together above POLICY.
    if name == "GOVERNANCE" or name.startswith("GOV|"):
        return (1, 4 if kind == "defcap" else (1 if kind == "defconst" else 5))
    if name.startswith("STOA|Master"):
        return (1, 1)
    if name.startswith("P|"):
        return (2, 0)
    if kind in ("defschema", "deftable", "defconst"):
        return (3, 0)
    if kind == "defcap":
        return (4, 0)
    for pfx, region, cls in CLASSES:
        if name.startswith(pfx):
            return (region, cls)
    # POSITION 0 -- BEFORE the seven canonical classes, not after. A name with no StoicSyntax
    # prefix cannot be placed by the prefix order, so it is not given a spurious rank at the end;
    # it sits in its own slot ahead of the canon. That is the mandated fungible surface
    # (`transfer`, `create-account`, the `-mgr` managers) plus `X_UpdateLocalSupply`, whose bare
    # `X_` is fixed by the deployed `stoic-fungible-v1` and is therefore not a lapse to correct.
    return (5, 0)


def balanced_end(src, start):
    d, j, instr = 0, start, False
    while j < len(src):
        c = src[j]
        if instr:
            if c == "\\":
                j += 2
                continue
            if c == '"':
                instr = False
            j += 1
            continue
        if c == '"':
            instr = True
        elif c == ";" and src[j + 1:j + 2] == ";":
            while j < len(src) and src[j] != "\n":
                j += 1
            continue
        elif c == "(":
            d += 1
        elif c == ")":
            d -= 1
            if d == 0:
                j += 1
                break
        j += 1
    while j < len(src) and src[j] != "\n":
        j += 1
    return j + 1


def parse(text):
    """(header, items, footer). An item carries EVERYTHING between the previous definition and
    itself -- comments, blank lines, banners -- so nothing can be dropped.

    THE FIRST VERSION KEPT ONLY THE CONTIGUOUS `;;` LINES DIRECTLY ABOVE A DEFINITION, and lost
    33 comment lines including `;;{GEN-EMISSION-BEGIN}` / `;;{GEN-EMISSION-END}` -- the markers
    `_unityemission.py` splices between. Losing those would have broken the generator silently
    and permanently. Anything not attached to a definition is attached to the one that follows
    it; only the old region banners are dropped, because this tool re-emits them."""
    lines = text.split("\n")
    starts = [i for i, l in enumerate(lines)
              if re.match(r'^    \((?:defun|defpact|defcap|defschema|deftable|defconst)\s', l)]
    if not starts:
        sys.exit("_unityorder: no definitions found")
    src = text
    # char offset of each line
    off, acc = [], 0
    for l in lines:
        off.append(acc)
        acc += len(l) + 1

    # THE GENERATED EMISSION REGION IS ONE ATOMIC ITEM. Its contents are all defconsts and would
    # otherwise scatter into region 3 individually, leaving the markers wrapping nothing.
    gen_a = next((i for i, l in enumerate(lines) if "{GEN-EMISSION-BEGIN}" in l), None)
    gen_b = next((i for i, l in enumerate(lines) if "{GEN-EMISSION-END}" in l), None)
    if (gen_a is None) != (gen_b is None):
        sys.exit("_unityorder: the generated-region markers are not paired")
    gen_span = range(gen_a, gen_b + 1) if gen_a is not None else range(0, 0)
    starts = [i for i in starts if i not in gen_span]

    # THE MODULE PREAMBLE IS A FLOOR, NOT CONTENT. Without it the walk-up for the FIRST
    # definition runs to line 0 and swallows `(namespace ...)`, `(module ...)`, the @doc and the
    # `implements` clauses into that definition's comment block -- which then travels wherever
    # that definition sorts, leaving the file starting with a region banner and no module.
    floor = 0
    for i, l in enumerate(lines):
        if re.match(r'^\s*\(implements\s', l) or re.match(r'^\(module\s', l):
            floor = i + 1
    if gen_a is not None and gen_a < floor:
        sys.exit("_unityorder: the generated region sits inside the module preamble")

    def walk_up(i):
        """Everything between the previous definition and line `i`, bounded by the module
        preamble BELOW and by the generated region, which is atomic and must not be re-emitted
        piecemeal. Without the gen bound the first definition after the block carried a COPY of
        `;;{GEN-EMISSION-END}` in its comment, and the file ended up with three markers where
        the generator expects exactly two."""
        top = i
        while top - 1 >= floor and (top - 1) not in gen_span:
            s = lines[top - 1].strip()
            if s.startswith("(def") or s == ")":
                break
            top -= 1
        return top

    items = []
    if gen_a is not None:
        gtop = walk_up(gen_a)
        items.append({"kind": "defconst", "name": "{GEN-EMISSION}", "top": gtop,
                      "start": off[gen_a], "end": off[gen_b] + len(lines[gen_b]) + 1,
                      "comment": _collapse_bars("\n".join(
                          l for l in lines[gtop:gen_a]
                          if not re.match(r'^\s*;;\{(?:[F0-9]|[GPC]\d|UVV)', l))),
                      "body": "\n".join(lines[gen_a:gen_b + 1])})
    for i in starts:
        m = re.match(r'^    \((def\w+)\s+([^\s():]+)', lines[i])
        kind, name = m.group(1), m.group(2)
        # leading comments: contiguous ;; lines, and the generated-region markers if present
        # WALK UP TO THE PREVIOUS DEFINITION AND CARRY EVERYTHING. Breaking early on a banner
        # orphaned whatever sat above it -- which is how the `;;{U} UNITY EMISSION` block was
        # lost on the previous attempt. The only lines dropped are the old REGION MARKERS, and
        # only because this tool re-emits them; that filtering happens below, not here.
        top = walk_up(i)
        end = balanced_end(src, off[i])
        items.append({"kind": kind, "name": name, "top": top,
                      "start": off[i], "end": end,
                      "comment": _collapse_bars("\n".join(
                          l for l in lines[top:i]
                          if not re.match(r'^\s*;;\{(?:[F0-9]|[GPC]\d|UVV)', l))),
                      "body": src[off[i]:end]})
    items.sort(key=lambda it: it["top"])
    header = src[:off[floor]]
    footer = src[items[-1]["end"]:]
    return header, items, footer


def main():
    text = io.open(MODULE, encoding="utf8").read()
    header, items, footer = parse(text)
    # BRONZE TO A FIXPOINT. A cap composing only bronze caps is itself bronze, so one pass is
    # not enough -- SECURE is bronze, a cap composing only SECURE is bronze, and so on.
    caps = {it["name"]: it["body"] for it in items if it["kind"] == "defcap"}
    bronze = {n for n, b in caps.items() if _is_trivial(b)}
    while True:
        more = {n for n, b in caps.items()
                if n not in bronze and _nothing_but_composes(b)
                and _composes_only(b) <= bronze}
        more = {n for n in more if n not in C4_OWNERSHIP}
        if not more:
            break
        bronze |= more

    for it in items:
        it["sort"] = classify(it["kind"], it["name"])
        if it["kind"] == "defcap" and it["sort"][0] == 4:
            it["sort"] = (4, cap_band(it["name"], it["body"], bronze))

    order = sorted(range(len(items)), key=lambda k: (items[k]["sort"], k))
    moved = sum(1 for a, b in enumerate(order) if a != b)
    if "--check" in sys.argv:
        print(f"{len(items)} definitions, {moved} not in canonical position")
        return 1 if moved else 0
    if "--apply" not in sys.argv:
        print(__doc__)
        return 0

    out = [header.rstrip("\n"), ""]
    last = None
    for k in order:
        it = items[k]
        reg, cls = it["sort"]
        if (reg, cls) != last:
            out.append("")
            if last is None or reg != last[0]:
                out.append(f"    {BAR}")
                out.append(f"    ;;{{{reg}}}  {REGION_TITLE[reg]}")
            sub = SUB_TITLE.get((reg, cls))
            if sub:
                out.append(f"    ;;{sub}")
            last = (reg, cls)
        if it["comment"].strip():
            out.append(it["comment"].rstrip("\n"))
        out.append(it["body"].rstrip("\n"))
    out.append("")
    out.append(footer.lstrip("\n").rstrip() or ")")
    new = "\n".join(out) + "\n"
    # NOTHING MAY BE LOST. Region banners are re-emitted, so they are excluded from the count;
    # every other comment line must survive, and so must every definition.
    def census(s):
        cs = [l.strip() for l in s.split("\n") if l.strip().startswith(";;")
              and not re.match(r'^;;\{(?:[F0-9]|[GPC]\d|UVV)', l.strip()) and not l.strip().startswith(";;<=====")]
        ds = len(re.findall(r'^    \(def\w+ ', s, re.M))
        return cs, ds
    c0, d0 = census(text)
    c1, d1 = census(new)
    import collections
    lost = list((collections.Counter(c0) - collections.Counter(c1)).elements())
    gained = list((collections.Counter(c1) - collections.Counter(c0)).elements())
    if lost or gained or d0 != d1:
        print(f"REFUSING to write: {len(lost)} comment line(s) lost, {len(gained)} duplicated, "
              f"{d0 - d1} definition(s) lost.")
        for l in lost[:10]:
            print("   LOST: " + l[:96])
        for l in gained[:10]:
            print("   DUPLICATED: " + l[:96])
        return 1
    if "{GEN-EMISSION-BEGIN}" in text and "{GEN-EMISSION-BEGIN}" not in new:
        print("REFUSING to write: the generated-region markers did not survive.")
        return 1
    io.open(MODULE, "w", encoding="utf8").write(new)
    print(f"reordered: {len(items)} definitions, {moved} moved, 0 comment lines lost")
    return 0


if __name__ == "__main__":
    sys.exit(main())
