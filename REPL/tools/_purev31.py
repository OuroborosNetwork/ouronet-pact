#!/usr/bin/env python3
"""Emit and verify the PureV31 hand-deploy round -- UNITY reaches chain.

WHAT MAKES THIS ROUND DIFFERENT FROM EVERY ROUND BEFORE IT: it deploys into TWO NAMESPACES
with TWO DIFFERENT CHAIN TARGETS.

    00_deploy.pact      stoa-ns      UNITY + its three interfaces + its ten tables
    01..NN_deploy.pact  ouronet-ns   the 22-module interface cascade + the AppRead

Native Unity is a COIN: balances, escrow and the volumetric fee exist on every chain, so
`UNITY` belongs on every chain. The Ouronet cake is chain 0. A transaction that mixes them is
not untidy, it is UNEXECUTABLE -- sent everywhere it deploys Ouronet 20 times, sent to chain 0
it leaves Unity absent on 19 chains while `coin` there is expected to mint it.

THE GENERATED FULL CHAIN DID MIX THEM, which is how this was noticed:
`Deploy/1_Pure/02_deploy.pact` carries UNITY's three interfaces, the UNITY module AND
`02_IGNIS.pact` in one transaction. The planner bins by gas and bytes; it has no concept of a
deploy target, so nothing was going to tell us.

So the seam is ASSERTED here rather than hoped for. `_check_seam` fails the build if any
transaction contains both a `0_Stoa` source and an Ouronet one, if the stoa-ns transaction is
not exactly one, or if it is not first. The `chain_all` key in the round's `_deploybundle.py`
entry is the single declaration of where the seam is: the planner reads it as a batch boundary
(`break_before`) and this tool reads it for the numbering, so the two cannot disagree.

TWO EDITS ARE MADE TO FILE 00's GENERATED TEXT, and both are corrections rather than polish:

  1. THE LEADING `(namespace "ouronet-ns")` IS REMOVED. The planner emits it on every file.
     On chains 1-19 that line is at best pointless and at worst the first thing that fails,
     and it is not needed at all: all four `0_Stoa` sources open with their own
     `(namespace "stoa-ns")`.
  2. THE SIGNATURE NOTE IS REWRITTEN. The generated footer says a file needs "the Ouronet admin
     signature and the `ouronet-ns` namespace". UNITY needs neither: it needs the `stoa-ns`
     namespace-operate key and a STOA MASTER, because `UNITY`'s GOVERNANCE composes
     `GOV|STOA_MASTERS` -- the same seven keysets as `coin`. See `REPL/deploy-unity.repl`.

    python3 REPL/tools/_purev31.py --plan    # what the scoped planner bins, no writes
    python3 REPL/tools/_purev31.py --write   # emit Deploy/PureV31/
    python3 REPL/tools/_purev31.py --check   # does Deploy/PureV31/ match the sources?
"""
import importlib.util, io, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEST = os.path.join(ROOT, "Deploy", "PureV31")
ROUND_NAME = "2026-11-v31-unity"
HERE = os.path.dirname(os.path.abspath(__file__))


def _load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


_v10 = _load("_purev10")
_v10.ROUND_NAME = ROUND_NAME            # retarget the shared dance at THIS round
_v10.ROUND_FOLDER = DEST                # and scope the manifest's manual section to this folder

# The round's own declaration of the namespace seam. Read, never duplicated: a second copy of
# "which files are the stoa-ns ones" is a second thing to forget to update.
_db = _load("_deploybundle")
CHAIN_ALL = set(_db.ROUNDS[ROUND_NAME]["chain_all"])


def _sources(body):
    """The `.pact` paths a generated transaction lists in its own header."""
    return re.findall(r'^;;   (\S+\.pact)\s*$', body, re.M)


def _check_seam(cls):
    """A transaction may be stoa-ns or ouronet-ns, never both. Fatal, by design."""
    mixed = [(n, sorted(a), sorted(b)) for n, _, a, b in cls if a and b]
    if mixed:
        for n, a, b in mixed:
            print(f"  MIXED NAMESPACES in {n}:\n      stoa-ns : {', '.join(a)}"
                  f"\n      ouronet : {', '.join(b)}")
        raise SystemExit("PureV31: a transaction mixes deploy targets -- unexecutable. "
                         "Widen `break_before` in the round entry so the seam falls between them.")
    allch = [n for n, _, a, b in cls if a and not b]
    if len(allch) != 1:
        raise SystemExit(f"PureV31: expected exactly ONE stoa-ns transaction, got {len(allch)}: "
                         f"{allch}. File 00 must be a single pasteable transaction.")
    if allch[0] != cls[0][0]:
        raise SystemExit(f"PureV31: the stoa-ns transaction is {allch[0]}, not the first "
                         f"({cls[0][0]}). UNITY must deploy before anything that names it.")
    missing = CHAIN_ALL - set().union(*[a for _, _, a, _ in cls])
    if missing:
        raise SystemExit(f"PureV31: `chain_all` names files no transaction carries: "
                         f"{sorted(missing)}")


def _retitle(body, target, dep=None, ndep=None):
    """Rewrite the generated header's identity line to state the DEPLOY TARGET.

    The planner numbers by its own batch index and says nothing about where a file goes, which
    is the single most important fact about this round."""
    if target == "all":
        head = ";; OURONET DEPLOY -- file 00   ·   stoa-ns   ·   DEPLOY ON EVERY CHAIN"
    else:
        head = (f";; OURONET DEPLOY -- file {dep} of {ndep}   ·   ouronet-ns   ·   CHAIN 0 ONLY")
    body = re.sub(r"^;; OURONET DEPLOY -- file \d+ of \d+$", head, body, count=1, flags=re.M)
    if target != "all":
        return body
    # (1) the leading ouronet-ns namespace line -- see the module docstring
    body = body.replace(
        '\n(namespace "ouronet-ns")\n',
        '\n;;NO `(namespace "ouronet-ns")` LINE HERE, and that is deliberate. The planner emits\n'
        ';;one on every file; this transaction deploys to ALL TWENTY CHAINS, where Ouronet may\n'
        ';;not exist, and it does not need one -- each of the four sources below opens with its\n'
        ';;own `(namespace "stoa-ns")`.\n', 1)
    # (2) the signature footer
    body = body.replace(
        ";; Paste this whole file as ONE transaction. It needs the Ouronet admin signature\n"
        ";; and the `ouronet-ns` namespace, which the first line sets.",
        ";; Paste this whole file as ONE transaction, ON EVERY CHAIN. It needs TWO signatures,\n"
        ";; and they guard different things -- the first attempt at this in the REPL supplied\n"
        ";; only one and the error named a keyset that looked like neither:\n"
        ";;\n"
        ";;   ns-operate-keyset   guards the `stoa-ns` NAMESPACE\n"
        ";;   a STOA MASTER       satisfies UNITY's own GOVERNANCE, which composes\n"
        ";;                       GOV|STOA_MASTERS -- the same seven keysets as `coin`,\n"
        ";;                       because both sit on the coinbase path (owner, 2026-11-19).\n"
        ";;\n"
        ";; NOT the Ouronet admin key. UNITY is a stoa-ns module and Ouronet does not govern it.", 1)
    return body


def scoped():
    """The scoped round's transactions: `00` for stoa-ns, `01..NN` for chain 0."""
    files, manifest = _v10._run_scoped_round()
    cls = []
    for name, body in files.items():
        bases = {os.path.basename(s) for s in _sources(body)}
        cls.append((name, body, bases & CHAIN_ALL, bases - CHAIN_ALL))
    _check_seam(cls)
    nchain0 = sum(1 for _, _, a, b in cls if b)
    out, n = {}, 0
    for name, body, a, b in cls:
        if a:
            out["00_deploy.pact"] = _retitle(body, "all")
        else:
            n += 1
            out[f"{n:02d}_deploy.pact"] = _retitle(body, "chain0", n, nchain0)
    return out, manifest


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "--plan"
    files, manifest = scoped()
    total = sum(len(b.encode("utf8")) for b in files.values())

    if mode == "--plan":
        for n in sorted(files, key=lambda f: int(f.split("_")[0])):
            b = files[n]
            mods = re.findall(r'^\(module\s+(\S+)', b, re.M)
            ifaces = re.findall(r'^\(interface\s+(\S+)', b, re.M)
            tgt = "ALL CHAINS" if n.startswith("00") else "chain 0   "
            print(f"  {n}  {tgt}  {len(b.encode('utf8')):>8,} B   "
                  f"interfaces={ifaces or '-'}  modules={mods}")
        print(f"  TOTAL {total:,} B across {len(files)} transaction(s)")
        return 0

    if mode == "--write":
        os.makedirs(DEST, exist_ok=True)
        for n, b in files.items():
            io.open(os.path.join(DEST, n), "w", encoding="utf8").write(b)
        io.open(os.path.join(DEST, "MANIFEST-round.md"), "w", encoding="utf8").write(manifest)
        print(f"wrote {DEST} -- {len(files)} transaction(s), {total:,} bytes, "
              f"+ MANIFEST-round.md")
        return 0

    if mode == "--check":
        bad = []
        for n, b in files.items():
            p = os.path.join(DEST, n)
            if not os.path.isfile(p):
                bad.append(f"MISSING  {n}")
            elif io.open(p, encoding="utf8").read() != b:
                bad.append(f"STALE    {n}")
        extra = [f for f in os.listdir(DEST)
                 if re.match(r"^\d+_deploy\.pact$", f) and f not in files]
        bad += [f"ORPHAN   {f}" for f in extra]
        mp = os.path.join(DEST, "MANIFEST-round.md")
        if not os.path.isfile(mp):
            bad.append("MISSING  MANIFEST-round.md")
        elif io.open(mp, encoding="utf8").read() != manifest:
            bad.append("STALE    MANIFEST-round.md")
        if bad:
            for x in bad:
                print("  " + x)
            print(f"\nPureV31 is STALE. Regenerate: python3 REPL/tools/_purev31.py --write")
            return 1
        print(f"PureV31: clean -- {len(files)} transaction(s) match the sources, "
              f"namespace seam asserted")
        return 0

    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
