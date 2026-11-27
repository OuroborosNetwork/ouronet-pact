#!/usr/bin/env python3
"""Emit and verify the PureV43 hand-deploy round -- THE SECOND CASCADE.

NO SOURCE CHANGED. This round redeploys eight modules at their CURRENT sources, for no reason
other than to re-resolve their DOT-CALL PINS.

`HOW-DEPLOY-ROUNDS-WORK.md` records the INTERFACE cascade: bump B, and every module naming B
must redeploy. There is a SECOND, INDEPENDENT cascade, and PureV42 was the first round narrow
enough to trip it -- it took the collect down on mainnet.

A cross-module call written in dot notation -- `(RPS.UR_FVT|OwnerKonto fvt-id)` rather than the
`(ref-RPS::UR_FVT|OwnerKonto fvt-id)` modref `CLAUDE.md` mandates -- resolves to the callee AT
THE CALLER'S DEPLOY TIME. Redeploy the callee and the caller goes on executing the OLD copy;
that copy touches its own module's tables, Pact demands its hash be blessed, the tree contains
ZERO `bless` forms, and the transaction aborts:

    Execution aborted, hash not blessed for module: ouronet-ns.RPS
      with hash N6hmCaeLxJbZfdbpwUayKJ30rCXo8XHkRXjamN7Pdjo

V42 shipped five modules and left behind every module that dot-calls them -- AQP-RPSC (91 sites
into RPS), AQP-VCT (72), AQP-DSA (31), MTX-AQP (13), AQP-INFO, AQP-BOOT. `AQP-FVT|CC_Collect`
reaches `AQP-RPSC::URCi_*` to build its IGNIS cumulator, so the collect could not mine at all.
V39 and V41 redeployed the whole AQP cluster, 17 and 16 modules, and so refreshed every pin as a
side effect of being broad. V42 was the first round narrow enough to expose the rule, and the
narrowness was mine.

THE REPO ALREADY KNEW, WHICH IS THE PART WORTH KEEPING. `REPL/tools/_dotpin.py` has carried
this failure since 2026-10-02 -- the mechanism, BOTH severities, the exact message, the fact that
the tree blesses nothing -- after a pinned AQP-BOOT -> KBN edge wrote the wrong Arweave artwork
on mainnet. It is in the gate. `--upgrade RPS` prints the seven affected modules in those words:
"These must be redeployed IN THE SAME ROUND, not eventually." IT WAS NOT RUN.

And the gate said `dot-pin: clean` on the commit that shipped V42, truthfully: `--check` asks
whether every dot EDGE is REGISTERED, which it was. It never asked whether the ROUND covered the
closure, because nothing connected the registry to round planning. `--cover <round>` is that
missing connection, added with this round; on V42 it reports "ships 5 module(s); dot-pin closure
needs 11" and names all six left behind. A tool wired to one question is silent when the other
one matters.

THE SET IS A FIXPOINT, NOT A LIST, and two of the eight are second order. Shipping AQP-RPSC to
fix its RPS pin makes AQP-FVT's pin to AQP-RPSC stale; shipping AQP-FVT then makes AQP-EVCT's and
AQP-BOOT's pins to AQP-FVT stale -- so `--upgrade`, which answers ONE hop, gives six where the
answer is eight. `_dotpin.py --closure RPS,AQP-FVT` iterates to the fixpoint.

ORDER IS LOAD-BEARING IN A WAY NO OTHER ROUND'S IS. A module that ships BEFORE a round module
it dot-calls pins the pre-round hash and is stale the moment the round finishes -- and the round
still reports success. Deploy-chain order happens to satisfy every edge here, because the deploy
chain is itself dependency-ordered, but that is a fact to be CHECKED rather than relied on, so
`_dotpin.py --cover` asserts it and this tool pins the emitted sequence below.

WHY NOTHING CAUGHT IT, AND WHAT ACTIVELY CONCEALED IT. `/local` with `preflight=false` -- a
dirtyRead, which is what every simulate button and every gas estimator in OuronetUI uses -- DOES
NOT RUN THE BLESSING CHECK. Measured, same chain state, same minute:

    (ouronet-ns.AQP-RPSC.URCi_Control "CustodiansVault-ps_bB-76OYCJ")
        preflight=false  ->  SUCCESS
        preflight=true   ->  hash not blessed for module: ouronet-ns.RPS

So the ZBOM preview was green on a transaction that could never mine. And a failed Pact
transaction is charged its FULL declared limit, so the explorer read `214,317 / 214,317` --
which looks like gas exhaustion and is simply what every failure looks like. The gas model was
in fact exact to the gas: `declaredGasFor(213,043)` = 213,043 + 150 + 1,066 = 214,259, plus a
58-gas size charge = 214,317. Two days went into the gas algorithm before anyone ran a preflight.

    python3 REPL/tools/_purev43.py --plan | --write | --check
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV43")
ROUND_NAME = "2026-11-v43-dotcall-cascade"

# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived, so a planner change that
# silently widens or narrows the round is caught here rather than on chain. Both are selected by
# the DsaV5 interface scoping; stating them is the cross-check, not the mechanism.
# EVERY MODULE THIS ROUND MUST SHIP, declared rather than derived -- and here that is not a
# cross-check, it is the only statement of the round. There is no interface bump to cascade from
# and no source diff to find: `_livemodules.py --diff` reads all eight as IDENTICAL to the chain,
# because they are. They are also wired to modules that no longer exist at those hashes.
#
# Generated by `python3 REPL/tools/_dotpin.py --closure RPS,AQP-FVT` -- the FIXPOINT of PureV42's
# module set under the dot-call relation -- pinned here so a hand-edit to the round entry fails
# rather than ships, and verified end to end by `_dotpin.py --cover 2026-11-v43-dotcall-cascade`,
# which reads the round back out of ROUNDS and checks membership AND order.
EXPECTED = {
    # FIRST ORDER: these dot-call RPS, which V42 redeployed.
    "04b_RPSC.pact",            # AQP-RPSC  -- 91 sites; the collect's IGNIS cumulator
    "06_VCT.pact",              # AQP-VCT   -- 72 sites
    "08_DSA.pact",              # AQP-DSA   -- 31 sites
    "07_MTX-AQP.pact",          # MTX-AQP   -- 13 sites
    "09_AQP-INFO.pact",         # AQP-INFO  -- RPS and AQP-FVT both
    "04_AQP-BOOT.pact",         # AQP-BOOT  -- AQP-FVT
    # SECOND ORDER: invalidated by what this round itself ships. Dropping either leaves the
    # round one hop from correct, which is indistinguishable from correct until a call aborts.
    "05_FVT.pact",              # AQP-FVT   -- dot-calls AQP-RPSC, shipped above
    "08b_EVCT.pact",            # AQP-EVCT  -- dot-calls AQP-FVT, shipped above
}

# THE EMITTED SEQUENCE, pinned. Order is load-bearing this round in a way it is not in any other:
# a module placed before a round module it dot-calls pins the PRE-round hash and is stale on
# arrival, and the round still reports success. `_dotpin.py --cover` proves the order legal
# against the dot graph; this asserts the planner actually emitted that order.
EXPECTED_ORDER = [
    "04b_RPSC.pact", "05_FVT.pact", "06_VCT.pact", "07_MTX-AQP.pact",
    "08_DSA.pact", "08b_EVCT.pact", "04_AQP-BOOT.pact", "09_AQP-INFO.pact",
]


def _load(name):
    spec = importlib.util.spec_from_file_location(
        name, os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


# THE SHARED ROUND MACHINERY LIVES IN `_purev10`, not in `_deploybundle` -- the bundler plans,
# `_purev10` runs the scoped emit. Retargeted at THIS round rather than copied, which is also
# how `_purev31.py` does it.
_v10 = _load("_purev10")
_v10.ROUND_NAME = ROUND_NAME
_v10.ROUND_FOLDER = DEST


def _sources(body):
    return re.findall(r"^;; ===== (\S+\.pact) =+$", body, re.M)


def _check_expected(files):
    """Every module in EXPECTED must appear in exactly one emitted transaction, and nothing else.

    The round's composition is the thing most able to be wrong without anything saying so --
    see the docstring on `08_DSA.pact`. Both directions are checked: a MISSING module is the
    failure that shipped a wrong constant, and an UNEXPECTED one means the cascade grew and
    nobody re-read it."""
    got = set()
    for body in files.values():
        got |= {os.path.basename(s) for s in _sources(body)}
    seq = [os.path.basename(s) for n in sorted(files) for s in _sources(files[n])]
    seq = [x for x in seq if x in EXPECTED]
    if seq != EXPECTED_ORDER:
        print("  EMITTED ORDER:  " + " -> ".join(seq))
        print("  EXPECTED ORDER: " + " -> ".join(EXPECTED_ORDER))
        sys.exit("PureV43: the emitted order does not match EXPECTED_ORDER. A module that lands "
                 "before a round module it dot-calls is stale on arrival -- and the deploy still "
                 "succeeds, so nothing downstream will tell you.")
    missing, extra = EXPECTED - got, got - EXPECTED
    if missing or extra:
        for m in sorted(missing):
            print(f"  MISSING from the round: {m}")
        for e in sorted(extra):
            print(f"  UNEXPECTED in the round: {e}")
        sys.exit("PureV43: the emitted module set does not match EXPECTED. "
                 "Fix the round entry, or update EXPECTED and say why.")


def scoped():
    files, manifest = _v10._run_scoped_round()
    out, n = {}, 0
    for _, body in files.items():
        n += 1
        body = re.sub(r"^;; OURONET DEPLOY -- file \d+ of \d+$",
                      f";; OURONET DEPLOY -- file {n} of {len(files)}"
                      f"   ·   ouronet-ns   ·   CHAIN 0 ONLY",
                      body, count=1, flags=re.M)
        out[f"{n:02d}_deploy.pact"] = body
    _check_expected(out)
    return out, manifest


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "--plan"
    files, manifest = scoped()
    total = sum(len(b.encode("utf8")) for b in files.values())

    if mode == "--plan":
        for n in sorted(files):
            b = files[n]
            mods = re.findall(r'^\(module\s+(\S+)', b, re.M)
            ifaces = re.findall(r'^\(interface\s+(\S+)', b, re.M)
            print(f"  {n}  chain 0  {len(b.encode('utf8')):>8,} B   "
                  f"interfaces={ifaces or '-'}  modules={mods}")
        print(f"  TOTAL {total:,} B across {len(files)} transaction(s)")
        return 0

    if mode == "--write":
        os.makedirs(DEST, exist_ok=True)
        for n, b in files.items():
            io.open(os.path.join(DEST, n), "w", encoding="utf8").write(b)
        io.open(os.path.join(DEST, "MANIFEST-round.md"), "w", encoding="utf8").write(manifest)
        print(f"wrote {DEST} -- {len(files)} transaction(s), {total:,} bytes, + MANIFEST-round.md")
        return 0

    if mode == "--check":
        bad = []
        for n, b in files.items():
            p = os.path.join(DEST, n)
            if not os.path.isfile(p):
                bad.append(f"MISSING  {n}")
            elif io.open(p, encoding="utf8").read() != b:
                bad.append(f"STALE    {n}")
        bad += [f"ORPHAN   {f}" for f in os.listdir(DEST)
                if re.match(r"^\d+_deploy\.pact$", f) and f not in files]
        mp = os.path.join(DEST, "MANIFEST-round.md")
        if not os.path.isfile(mp):
            bad.append("MISSING  MANIFEST-round.md")
        elif io.open(mp, encoding="utf8").read() != manifest:
            bad.append("STALE    MANIFEST-round.md")
        if bad:
            for x in bad:
                print("  " + x)
            print("\nPureV43 is STALE. Regenerate: python3 REPL/tools/_purev43.py --write")
            return 1
        print(f"PureV43: clean -- {len(files)} transaction(s) match the sources, "
              f"module set matches EXPECTED")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
