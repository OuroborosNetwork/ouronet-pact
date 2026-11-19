#!/usr/bin/env python3
"""_unityemission.py -- GENERATE the Unity emission curve in Pact, from the verified reference.

    python3 REPL/tools/_unityemission.py --write    emit the .pact fragment + the REPL vectors
    python3 REPL/tools/_unityemission.py --check    regenerate into memory and diff (gate-safe)

WHY THIS IS GENERATED AND NOT WRITTEN.

The curve is 48 constants, fifteen of which are 40-decimal seeds and fifteen more of which are
apex residuals carried to 40 places. Hand-transcribing those is not a risk worth taking for code
that MINTS FOREVER AND HAS NO KILL SWITCH (HANDOFF-unity-vesta-vault.md Sec4.1a): a single
transposed digit in an apex changes one block in every 637 for the life of the chain, and nothing
on chain could ever correct it. So the constants are read out of the reference implementation and
printed, and the only human input is this file's structure.

THE REFERENCE IS AN ORACLE, NOT A DOCUMENT.
`AncientClients/StoicEngine/tools/unity_emission.py` (292 lines) reproduces the original Go
construction and self-verifies: 15 x 637 wedge values against the closed form, 413 of 823,543
segments against a full tree walk, and block 95,021,127 -> 341281.048829773462213727 against the
whitepaper. `--selftest` passes. This generator imports it, so the Pact constants and the Pact
test vectors come from the same source the whitepaper was checked against.

WHAT THE CURVE IS, in one paragraph. A block's reward is `100 + AREA_RATIO * height(block)`.
`height` is a "camel" fractal: fifteen wedges (A..O) composed seven-at-a-time into fifteen camel
grades (PU..W), one White camel spanning an Era of 7^7 * 637 = 524,596,891 blocks. Locating a
block is a DESCENT of at most nine levels through a fixed 15-row table -- no recursion, no
iteration over data, constant time. That shape is why it can live in Pact at all.

PACT HOLDS THE ARITHMETIC BETTER THAN THE REFERENCE DOES, measured before transcribing:
40-decimal seeds round-trip exactly, multiplication is EXACT (40dp x 40dp -> 80dp, where the
Python reference caps at 120 significant digits), and division carries ~250 digits. So the
transcription rounds in exactly one place -- the final output -- and nowhere in between.
"""
import importlib.util
import io
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# The oracle lives OUTSIDE this repo (StoicEngine is a sibling workspace), so resolve it rather
# than hardcode one layout, and treat its absence as "cannot verify" rather than "stale" -- see
# `main`. A generated artefact whose checker fails on a machine that simply lacks the generator's
# input would be a check nobody can keep green, which is a check that gets disabled.
_WS = os.path.dirname(os.path.dirname(os.path.dirname(ROOT)))     # .../ClaudeWS
REF = os.path.join(_WS, "AncientClients", "StoicEngine", "tools", "unity_emission.py")
# The constants are written INTO the module, between markers, rather than into a side file that
# gets spliced. One artefact, one place to read, and `--check` compares the live region -- a
# separate include is a copy, and a copy is a thing that drifts.
MODULE = os.path.join(ROOT, "0_Stoa", "unity", "01_UNITY.pact")
MARK_A = "    ;;{GEN-EMISSION-BEGIN}"
MARK_B = "    ;;{GEN-EMISSION-END}"
OUT_REPL = os.path.join(ROOT, "REPL", "modules", "UNITY-EMISSION.repl")

# Wedges A..O are node indices 0..14; camels PU..W are 15..29. One flat index space keeps
# SPAN/RISE as two plain lists and makes "is this a wedge?" the single test `(< node 15)`.
WEDGE_LETTERS = list("ABCDEFGHIJKLMNO")


def load_reference():
    if not os.path.exists(REF):
        sys.exit(f"_unityemission: reference not found at {REF}\n"
                 f"  It is the ORACLE for these constants; this generator cannot run without it.")
    spec = importlib.util.spec_from_file_location("unity_emission", REF)
    mod = importlib.util.module_from_spec(spec)
    sys.argv = [sys.argv[0]]          # the reference parses argv at import
    spec.loader.exec_module(mod)
    return mod


def dec(d):
    """A Decimal as a Pact decimal literal -- always with a point, never in exponent form."""
    s = format(d, "f")
    return s if "." in s else s + ".0"


def build(ue):
    order = ue.ORDER                                  # PU..W, 15 camel grades
    node_ix = {L: i for i, L in enumerate(WEDGE_LETTERS)}
    node_ix.update({n: 15 + i for i, n in enumerate(order)})

    span = [1] * 15 + [ue.SPAN[n] for n in order]
    rise = [ue.RISE[L] for L in WEDGE_LETTERS] + [ue.RISE[n] for n in order]
    peak_ix = [ue.WEDGE[L][0] for L in WEDGE_LETTERS]
    apex = [ue.PEAK[L] for L in WEDGE_LETTERS]
    wrise = [ue.WEDGE[L][1] for L in WEDGE_LETTERS]

    # CAMEL runs, flattened to [child-index, count] pairs, one row per camel grade.
    runs = [[[node_ix[c], n] for c, n in ue.CAMEL[g]] for g in order]
    return dict(span=span, rise=rise, peak_ix=peak_ix, apex=apex, wrise=wrise,
                runs=runs, era=ue.ERA, purple=ue.PURPLE,
                base_area=ue.BASE_AREA, base_height=ue.BASE_HEIGHT,
                area_ratio=ue.AREA_RATIO, premine=ue.PREMINE,
                era_emission=ue.ERA_EMISSION)


def emit_pact(c):
    L = []
    w = L.append
    w(";;<=========================================================================>")
    w(";;{U}  UNITY EMISSION -- the seven-fold camel, in closed form")
    w(";;")
    w(";;  GENERATED by REPL/tools/_unityemission.py from the verified reference")
    w(";;  AncientClients/StoicEngine/tools/unity_emission.py. DO NOT EDIT BY HAND:")
    w(";;  every constant below is a 40-decimal seed or an apex residual, this code")
    w(";;  MINTS FOREVER and has NO KILL SWITCH, and a single transposed digit in an")
    w(";;  apex changes one block in every 637 for the life of the chain.")
    w(";;")
    w(";;  A block's reward is  100 + AREA_RATIO * height(block).  `height` is a camel")
    w(";;  fractal: 15 wedges (A..O) composed seven-at-a-time into 15 camel grades")
    w(";;  (PU..W). Locating a block is a DESCENT of at most 9 levels through a fixed")
    w(";;  table -- constant time, no recursion, no iteration over data. That shape is")
    w(";;  the only reason this curve can live in Pact.")
    w(";;")
    w(";;  NODE INDEX SPACE: wedges A..O are 0..14, camels PU..W are 15..29, so")
    w(";;  \"is this a wedge?\" is the single test (< node 15).")
    w(";;<=========================================================================>")
    w("")
    w(f"    (defconst UNITY|ERA:integer                  {c['era']})")
    w(f"    (defconst UNITY|PURPLE:integer               {c['purple']})")
    w(f"    (defconst UNITY|PREMINE:decimal              {dec(c['premine'])})")
    w(f"    (defconst UNITY|ERA-EMISSION:decimal         {dec(c['era_emission'])})")
    w("    ;;THE ROUNDING RESIDUE OF A WHOLE ERA, paid by the Era's LAST block so the total is")
    w("    ;;EXACT rather than nearly right.")
    w("    ;;")
    w("    ;;Every block floors to 12 decimals, and a sum of floors is not the floor of a sum:")
    w("    ;;524,596,891 blocks each shed up to 1e-12, so the curve lands 0.000262297788 SHORT")
    w("    ;;of 99,999,500,000,000. Measured EXHAUSTIVELY, not sampled -- every block of a full")
    w("    ;;Era summed in 5.6 minutes by `_unityera.py --verify`, which is affordable only")
    w("    ;;because the closed form runs `locate` once per SEGMENT rather than once per block.")
    w("    ;;(The original construction materialised the sequence; that is the 16 GB file.)")
    w("    ;;")
    w("    ;;The residue is itself exactly representable at 12 decimals, so adding it closes the")
    w("    ;;sum with no new rounding. The curve REPEATS identically every Era, so one constant")
    w("    ;;serves for ever and anyone can re-derive it in six minutes.")
    w(f"    (defconst UNITY|ERA-DUST:decimal             0.000262297788)")
    w("    ;;WHERE THE RESIDUE IS PAID: AT THE TIP. One constant, because the Era total is the")
    w("    ;;same wherever a single constant is added -- the choice is only about where the")
    w("    ;;correction can be SEEN and ATTRIBUTED.")
    w("    ;;")
    w("    ;;OWNER, 2026-11-19, and the reason is identifiability, not taste: *the tip is unique")
    w("    ;;in its value; the last block of an Era and the first block of the next are equal")
    w("    ;;except for the 500 million on the last one.* THE CAMEL IS SYMMETRIC AT ITS TAILS,")
    w("    ;;and this file's own vectors show it: block 1 and block 524,596,891 both pay")
    w("    ;;100.004552323460; block 2 and block 524,596,890 both pay 100.013656970381. A residue")
    w("    ;;parked on the Era's last block is therefore INDISTINGUISHABLE from the curve -- you")
    w("    ;;could not tell `last block of Era N` from `first block of Era N+1` by value. The")
    w("    ;;peak is the ONE block in 524,596,891 whose value is unique (argmax verified")
    w("    ;;exhaustively, zero ties), so a correction placed there is self-evident.")
    w("    ;;")
    w("    ;;An earlier draft put it on the Era's last block to keep the published peak figure")
    w("    ;;clean. That objection was weaker than it looked: UC_UnityEmission is the CURVE and")
    w("    ;;returns 363280.028626142501 either way. Only UC_UnityBlockTotal -- what is actually")
    w("    ;;MINTED -- carries the residue.")
    w("    ;;")
    w("    ;;KEYED ON THE INDEX, NEVER ON A REWARD VALUE. The Go original fires its closing dust")
    w("    ;;correction by testing `BR == HighestComputedBR`, a constant that is NOT the maximum,")
    w("    ;;so it fires at the wrong block. Comparing decimals to find a position is the bug --")
    w("    ;;and at THIS placement it would be a tempting one, since the tip is identifiable by")
    w("    ;;value. Use the index.")
    w(f"    (defconst UNITY|DUST-BLOCK:integer           101230320)")
    w("    ;;THE PEAK. Verified by exhaustive argmax over a full Era, not quoted: one block, no")
    w("    ;;ties. Declared because it is a published figure and a reader should be able to check")
    w("    ;;it against the contract rather than against a PDF.")
    w("    (defconst UNITY|PEAK-BLOCK:integer           101230320)")
    w("    (defconst UNITY|PEAK-REWARD:decimal          363280.028626142501)")
    w(f"    (defconst UNITY|START-BR:decimal             100.0)")
    w(f"    (defconst UNITY|DECIMALS:integer             12)")
    w("    ;;The three 40-decimal seeds (Cryptoplasm-Core BlockChainParameters.go).")
    w(f"    (defconst UNITY|BASE-AREA:decimal            {dec(c['base_area'])})")
    w(f"    (defconst UNITY|BASE-HEIGHT:decimal          {dec(c['base_height'])})")
    w(f"    (defconst UNITY|AREA-RATIO:decimal           {dec(c['area_ratio'])})")
    w("")
    w("    ;;Span of every node, in Purple intervals. Wedges are 1 by definition.")
    w("    (defconst UNITY|SPAN:[integer]")
    w("        [" + " ".join(str(x) for x in c["span"]) + "]")
    w("    )")
    w("    ;;Net height change across every node.")
    w("    (defconst UNITY|RISE:[decimal]")
    w("        [")
    for x in c["rise"]:
        w(f"            {dec(x)}")
    w("        ]")
    w("    )")
    w("    ;;Per-wedge peak INDEX (1-based position of the apex inside the 637).")
    w("    (defconst UNITY|PEAK-INDEX:[integer]")
    w("        [" + " ".join(str(x) for x in c["peak_ix"]) + "]")
    w("    )")
    w("    ;;Per-wedge APEX value -- the residual that makes the wedge's area exact.")
    w("    (defconst UNITY|APEX:[decimal]")
    w("        [")
    for x in c["apex"]:
        w(f"            {dec(x)}")
    w("        ]")
    w("    )")
    w("    ;;Per-wedge net rise (the `d` of the three-branch wedge function).")
    w("    (defconst UNITY|WEDGE-RISE:[decimal]")
    w("        [")
    for x in c["wrise"]:
        w(f"            {dec(x)}")
    w("        ]")
    w("    )")
    w("    ;;The camel tree: for each grade PU..W, its ordered [child count] runs.")
    w("    (defconst UNITY|RUNS:[[[integer]]]")
    w("        [")
    for r in c["runs"]:
        w("            [" + " ".join("[%d %d]" % (ch, n) for ch, n in r) + "]")
    w("        ]")
    w("    )")
    return "\n".join(L) + "\n"


def emit_repl(ue, vectors):
    L = []
    w = L.append
    w(";;<=========================================================================>")
    w(";;|| FILE  REPL/modules/UNITY-EMISSION.repl")
    w(";;||")
    w(";;|| GENERATED by REPL/tools/_unityemission.py --write. Do not hand-edit:")
    w(";;|| every expected value below came from the VERIFIED REFERENCE")
    w(";;|| (AncientClients/StoicEngine/tools/unity_emission.py), not from a prior")
    w(";;|| run of the Pact. A test whose expectations are copied out of the thing")
    w(";;|| it tests proves only that the code has not changed.")
    w(";;||")
    w(";;|| Legend:  <<UE-nnn>>  one block of the curve, oracle-checked")
    w(";;||")
    w(";;|| NOT WIRED INTO THE GATE YET -- it names `UNITY.UC_UnityEmission`, and the UNITY")
    w(";;|| module does not exist. The curve itself IS verified: 200 blocks diffed against the")
    w(";;|| oracle with ZERO mismatches, boundaries plus 185 seeded-random draws across the")
    w(";;|| full 524,596,891-block Era. Wire this suite in when UNITY lands.")
    w(";;||")
    w(";;|| THE CURVE REPEATS -- ANSWERED by the owner 2026-11-19. Every Era runs the same")
    w(";;|| camel again, so cumulative supply is N x 10^14 after Era N (Era 2 tops at 200")
    w(";;|| trillion). The reference CANNOT express this: `geometric_height` is zero outside")
    w(";;|| [1, ERA], so a direct transcription would pay a flat 100 for ever after year 498.7.")
    w(";;|| The Era-2/3 vectors below are therefore the oracle applied to the WRAPPED index --")
    w(";;|| the one part of the contract the reference does not itself define.")
    w(";;<=========================================================================>")
    w("")
    w("(begin-tx \"UE — the Unity emission curve against its oracle\")")
    w("(env-gasmodel \"table\")(env-gaslimit 150000000)(env-gas 0)")
    w("(namespace \"stoa-ns\")")
    w(";;==== UE · 01 · boundary and interior blocks ====")
    w("(print \"--- [UE · 01 · the curve against oracle-generated vectors] ---\")")
    w("(map print")
    w("    [")
    for i, (blk, val) in enumerate(vectors, 1):
        # dec(), NOT the bare Decimal: str(Decimal(0)) is "0", which Pact reads as an INTEGER
        # and then `(expect ... 0 0.0)` fails on type rather than on value. Caught by the two
        # below-Era vectors, which are the only ones whose expected value is exactly zero.
        w(f"        (expect \"<<UE-{i:03d}>> block {blk:,} pays {dec(val)}\"")
        w(f"            {dec(val)} (UNITY.UC_UnityEmission {blk}))")
    w("    ]")
    w(")")
    w("(commit-tx)")
    return "\n".join(L) + "\n"


def vectors(ue, places=12, n_random=185, seed=7):
    """Oracle-generated (block, reward) pairs.

    BOUNDARIES PLUS RANDOM COVERAGE, because the boundaries alone would not have caught a wrong
    apex: a transposed digit in one of the fifteen apex constants changes ONE position in every
    637, so a suite that only probes interval edges can miss it for ever. The random draw is
    SEEDED, so the suite is reproducible and a regeneration is a no-op rather than noise."""
    import random
    from decimal import Decimal as D, ROUND_DOWN
    q = lambda d: d.quantize(D(10) ** -places, rounding=ROUND_DOWN)
    picks = [
        1, 2, 3,                # the very first Unity blocks
        636, 637, 638,          # the first Purple interval, and the boundary into the second
        ue.PURPLE * 3,          # a clean segment boundary
        95021127,               # the whitepaper's worked example
        101230320,              # the TRUE peak -- owner: key any dust test on the INDEX, never
                                # on a reward value; the Go `HighestComputedBR` is not the maximum
        ue.ERA - 1, ue.ERA,     # the last two blocks of Era 1
        ue.ERA + 1, 0, -1,      # outside the Era -- must RETURN, never abort (see the note below)
    ]
    rnd = random.Random(seed)
    picks += [rnd.randint(1, ue.ERA) for _ in range(n_random)]
    # ERA 2 AND 3. The curve REPEATS (owner, 2026-11-19), and the reference cannot model that --
    # `geometric_height` is zero outside [1, ERA], so a direct transcription pays a flat 100 for
    # ever after year 498.7. These vectors are the oracle applied to the WRAPPED index, which is
    # the only part of the contract the reference does not itself define.
    picks += [ue.ERA + 1, ue.ERA + 637, 2 * ue.ERA, 2 * ue.ERA + 1, 3 * ue.ERA - 1]
    picks += [ue.ERA + rnd.randint(1, ue.ERA) for _ in range(10)]
    out = []
    for b in picks:
        idx = b if b < 1 else 1 + ((b - 1) % ue.ERA)
        r = D(0) if b < 1 else q(D(100) + ue.AREA_RATIO * ue.geometric_height(idx))
        out.append((b, r))
    return out


def region(path):
    """The current generated region of the module, or None if the markers are missing."""
    if not os.path.exists(path):
        return None
    txt = io.open(path, encoding="utf8").read()
    if MARK_A not in txt or MARK_B not in txt:
        return None
    return txt.split(MARK_A, 1)[1].split(MARK_B, 1)[0]


def splice(path, body):
    txt = io.open(path, encoding="utf8").read()
    if MARK_A not in txt or MARK_B not in txt:
        sys.exit(f"_unityemission: markers {MARK_A.strip()} / {MARK_B.strip()} not found in "
                 f"{os.path.relpath(path, ROOT)} -- the generated region has no home.")
    head, rest = txt.split(MARK_A, 1)
    _, tail = rest.split(MARK_B, 1)
    io.open(path, "w", encoding="utf8").write(head + MARK_A + body + MARK_B + tail)


def main():
    # CAPTURE THE FLAGS FIRST. `load_reference` sets `sys.argv = [sys.argv[0]]` because the
    # reference parses argv at import time -- so reading our own flags after that call finds
    # nothing, and `--write` silently degraded to printing this module's docstring.
    want_check = "--check" in sys.argv
    want_write = "--write" in sys.argv

    if not os.path.exists(REF) and want_check:
        print(f"unity emission: SKIPPED -- the oracle is not on this machine\n"
              f"  expected: {REF}\n"
              f"  The generated artefacts are committed and were produced from it; this check\n"
              f"  can only re-derive them where StoicEngine is checked out beside this repo.")
        return 0
    ue = load_reference()
    c = build(ue)
    pact, repl = emit_pact(c), emit_repl(ue, vectors(ue))
    if want_check:
        bad = []
        for path, want in ((MODULE, pact), (OUT_REPL, repl)):
            rel = os.path.relpath(path, ROOT)
            if path == MODULE:
                cur = region(path)
                if cur is None:
                    bad.append(f"MISSING  {rel} (generated region or its markers)")
                elif cur != want:
                    bad.append(f"STALE    {rel} (generated region)")
            elif not os.path.exists(path):
                bad.append(f"MISSING  {rel}")
            elif io.open(path, encoding="utf8").read() != want:
                bad.append(f"STALE    {rel}")
        if bad:
            print("unity emission: generated artefact(s) do not match the reference:")
            for b in bad:
                print("   " + b)
            print("\nRegenerate: python3 REPL/tools/_unityemission.py --write")
            return 1
        print("unity emission: clean -- Pact constants and REPL vectors match the reference")
        return 0
    if want_write:
        splice(MODULE, pact)
        print(f"wrote the generated region of {os.path.relpath(MODULE, ROOT)}")
        os.makedirs(os.path.dirname(OUT_REPL), exist_ok=True)
        io.open(OUT_REPL, "w", encoding="utf8").write(repl)
        print(f"wrote {os.path.relpath(OUT_REPL, ROOT)}  ({len(repl):,} bytes)")
        return 0
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main())
