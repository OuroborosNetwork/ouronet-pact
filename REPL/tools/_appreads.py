#!/usr/bin/env python3
"""_appreads.py -- the AppReads deploy transaction, GENERATED, plus a live modref probe.

    python3 REPL/tools/_appreads.py --check                       # offline; fatal in the gate
    python3 REPL/tools/_appreads.py --emit 13,14,15 --out FILE    # write a deploy transaction
    python3 REPL/tools/_appreads.py --probe                       # ask the chain (not in the gate)

WHY THIS EXISTS, and it took a mainnet outage on 2026-12-22 to write it.

`_deploybundle.py` builds its batches from the from-scratch deploy chain, and the AppReads
modules are NOT in it -- they load from `REPL/modules/APPREADS-OuronetUI.repl`, a test harness.
So no generated batch carries them, and `--check` does not look at them. The convention was to
HAND-COPY the module bodies into a round file, and PureV76's `06b_APPREADS_OuronetUI.pact` says
so in its own header.

A hand copy is a copy, and a copy drifts. That one was taken after `AcquisitionScoresV16 -> V17`
and `AcquisitionRewardPerShareV17 -> V18` had landed but BEFORE `AcquisitionPoolsV6 -> V7` and
`AcquisitionFarmsVaultsTreasuriesV15 -> V16`, and was never re-taken. The round shipped two
modules whose bodies were otherwise byte-identical to the sources and whose MODREF ANNOTATIONS
were two interface versions behind.

WHAT THAT LOOKS LIKE WHEN IT LANDS. A modref naming `AcquisitionPoolsV6` cannot bind to a module
that now implements V7, so every reader in those modules that threads `AQP-POOL` died the
instant transaction 01 landed -- with

    Type check failed. The argument is modref but the expected type is modref

which names neither version and reads like a tautology. Four client surfaces went dark at once
(Boosters, Scores, Acquisition Pools, Delegated Score Aggregators) and one of them, `My stakes`,
rendered the failure as the EMPTY STATE: "You have no stake in any pool." A read that cannot run
is not a read that returned nothing, and the two must never look the same.

NOTHING IN THE REPO COULD SEE IT. The gate proves the SOURCES -- `APPREADS-OuronetUI.repl` loads
the `.pact` files themselves, so V7/V16 were correct and tested all along. `_deploybundle.py
--check` does not cover these files. `_liveinterfaces.py` checks that an interface is live, not
that a consumer still names the live one. So: green gate, green seal, dark dashboard.

TWO CHECKS, AND THEY ANSWER DIFFERENT QUESTIONS.

  --check   does every AppReads transaction in every round folder match its SOURCES, byte for
            byte, module body for module body? Offline, deterministic, gate-fatal. This is the
            one that would have caught PureV76 before it was sent.

  --probe   does every module ON CHAIN name the interface version that is CURRENTLY live? This
            catches the other half -- a module nobody edited and nobody redeployed, left behind
            by a cascade. Measured the day this was written: `O-UI-THIRTEEN` was live binding
            `AcquisitionPoolsV5`, TWO versions behind, broken by a round older than V76 and
            noticed by nothing. It needs the network, so it cannot join the gate; run it after
            any round that bumps an interface an AppReads module names.
"""
import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
SRC_DIR = os.path.join(ROOT, "2_CITIZEN", "Stage_Z", "AppReads", "OuronetUI")
DEPLOY = os.path.join(ROOT, "Deploy")

NAMESPACE_LINE = '(namespace "ouronet-ns")'

# The note the hand-written rounds carried, reproduced verbatim so a regenerated file is
# byte-identical to a correctly-made hand one. It is not decoration: it is the record of WHY
# the interface is absent, and absent-because-stripped must not read as absent-because-dropped.
STRIP_NOTE = (
    ';;(namespace "ouronet-ns") -- declared once at the top of this file.\n'
    ";;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.\n"
)


def sources():
    """slot number -> (module name, path), for every AppReads module in the tree."""
    out = {}
    for fn in sorted(os.listdir(SRC_DIR)):
        m = re.match(r"^(\d+)_([A-Za-z0-9\-]+)\.pact$", fn)
        if m:
            out[int(m.group(1))] = (m.group(2), os.path.join(SRC_DIR, fn))
    return out


def split_source(path):
    """-> (head-comments, module-body). Raises if the file is not the expected shape."""
    text = open(path, encoding="utf-8").read()
    ns = text.find(NAMESPACE_LINE)
    mod = text.find("\n(module ")
    if ns == -1 or mod == -1 or mod < ns:
        raise SystemExit(f"_appreads: {os.path.basename(path)} is not "
                         f"[comments][namespace][interface][module]")
    return text[:ns], text[mod + 1:]


def emit(slots):
    """The deploy transaction text for the given slots, in the order given."""
    srcs = sources()
    parts = [NAMESPACE_LINE + "\n"]
    for s in slots:
        if s not in srcs:
            raise SystemExit(f"_appreads: no AppReads source in slot {s}")
        head, body = split_source(srcs[s][1])
        parts.append("\n\n" + head + "\n" + STRIP_NOTE + "\n\n" + body.rstrip("\n") + "\n")
    return "".join(parts)


# ── the offline check ────────────────────────────────────────────────────────────────────────

def round_files():
    """Every AppReads deploy transaction in every round folder."""
    hits = []
    if not os.path.isdir(DEPLOY):
        return hits
    for d in sorted(os.listdir(DEPLOY)):
        p = os.path.join(DEPLOY, d)
        if not os.path.isdir(p) or not d.startswith("Pure"):
            continue
        for fn in sorted(os.listdir(p)):
            if "APPREADS" in fn.upper() and fn.endswith(".pact"):
                hits.append((d, os.path.join(p, fn)))
    return hits


def module_end(text, start):
    """Index just past the `(module …)` form beginning at `start`.

    BALANCED PARENS, not "up to the next `(module`". The naive form attributes everything
    between one module's close and the next module's OPEN -- which is the next module's entire
    comment header -- to the previous module, so every module but the last compares unequal by
    exactly the following module's preamble. Strings and `;;` comments are discounted because
    both routinely carry unbalanced parens in this tree (`"(no slippage protection)"`).
    """
    depth, i, n = 0, start, len(text)
    in_str = False
    while i < n:
        c = text[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                in_str = False
        elif c == '"':
            in_str = True
        elif c == ";":
            j = text.find("\n", i)
            i = n if j == -1 else j
            continue
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise SystemExit("_appreads: unbalanced parens -- a module form never closes")


def bodies_in(text):
    """module name -> its body text, as it appears in a deploy transaction."""
    out = {}
    for m in re.finditer(r"^\(module ", text, re.M):
        start = m.start()
        name = re.match(r"\(module\s+(\S+)", text[start:]).group(1)
        out[name] = text[start:module_end(text, start)].rstrip("\n")
    return out


def check():
    """A round's copy of a module must equal its source's, body for body."""
    srcs = {name: path for _, (name, path) in sorted(sources().items())}
    bad, seen = [], 0
    for rnd, path in round_files():
        # A SHIPPED round is history and must not be rewritten -- but it is still reported,
        # because that is exactly how this defect is discovered after the fact rather than
        # never. The verdict below is fatal only for rounds not yet sent.
        shipped = os.path.exists(os.path.join(os.path.dirname(path), "SHIPPED.json"))
        for name, body in bodies_in(open(path, encoding="utf-8").read()).items():
            seen += 1
            if name not in srcs:
                bad.append((rnd, name, shipped, "no source in the tree"))
                continue
            # Cut the SOURCE the same way, so a trailing comment after the module's close
            # paren cannot register as a difference in the round.
            stail = split_source(srcs[name])[1]
            want = stail[:module_end(stail, 0)].rstrip("\n")
            if body != want:
                diff = first_difference(want, body)
                bad.append((rnd, name, shipped, diff))
    pending = [b for b in bad if not b[2]]
    for rnd, name, shipped, why in bad:
        tag = "SHIPPED" if shipped else "PENDING"
        print(f"  [{tag}] {rnd}/{name}: {why}")
    if not bad:
        print(f"appreads: clean -- {seen} module copies across "
              f"{len(round_files())} round file(s) match their sources")
        return 0
    print(f"appreads: {len(bad)} drifted copy/copies ({len(pending)} in an unsent round)")
    print("  regenerate with:  python3 REPL/tools/_appreads.py --emit <slots> --out <file>")
    return 1 if pending else 0


def first_difference(want, got):
    """The first differing line, named -- a byte count is not actionable."""
    wl, gl = want.splitlines(), got.splitlines()
    for i in range(max(len(wl), len(gl))):
        w = wl[i] if i < len(wl) else "<end of source>"
        g = gl[i] if i < len(gl) else "<end of deploy file>"
        if w != g:
            return f"line {i + 1}: source has {w.strip()!r}, the round has {g.strip()!r}"
    return "lengths differ with no differing line"


# ── the live probe ───────────────────────────────────────────────────────────────────────────

def probe():
    """Every deployed AppReads module must name the interface versions that are live."""
    sys.path.insert(0, HERE)
    import json
    import importlib
    li = importlib.import_module("_liveinterfaces")
    live_path = os.path.join(DEPLOY, "LIVE-INTERFACES.json")
    live = json.load(open(live_path, encoding="utf-8"))["interfaces"]
    # name without the version suffix -> the live suffixed name
    family = {}
    for n in (live.keys() if isinstance(live, dict) else live):
        m = re.match(r"^(.*?)(V\d+)$", n)
        if m:
            family[m.group(1)] = n

    bad = 0
    for slot, (name, _path) in sorted(sources().items()):
        code = li.live_code(name)
        if code in (None, "ERROR"):
            print(f"  {name:16s}  NOT ON CHAIN" if code is None else f"  {name:16s}  READ FAILED")
            continue
        refs = sorted(set(re.findall(r"module\{([A-Za-z_]+V\d+)\}", code)))
        stale = []
        for r in refs:
            m = re.match(r"^(.*?)(V\d+)$", r)
            want = family.get(m.group(1))
            if want and want != r:
                stale.append(f"{r} -> {want}")
        if stale:
            bad += 1
            print(f"  {name:16s}  STALE: {', '.join(stale)}")
        else:
            print(f"  {name:16s}  ok ({len(refs)} modref(s))")
    if bad:
        print(f"appreads --probe: {bad} module(s) on chain name a superseded interface.")
        print("  Every reader in them that threads that modref aborts with "
              "'The argument is modref but the expected type is modref'.")
        return 1
    print("appreads --probe: every deployed AppReads module names a live interface")
    return 0


def main():
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--probe", action="store_true")
    ap.add_argument("--emit", help="comma-separated slot numbers, e.g. 13,14,15")
    ap.add_argument("--out", help="write the emitted transaction here")
    a = ap.parse_args()
    if a.emit:
        text = emit([int(x) for x in a.emit.split(",")])
        if a.out:
            open(a.out, "w", encoding="utf-8").write(text)
            print(f"appreads: wrote {a.out} ({len(text)} bytes)")
        else:
            sys.stdout.write(text)
        return 0
    if a.probe:
        return probe()
    if a.check:
        return check()
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main())
