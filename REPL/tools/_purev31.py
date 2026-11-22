#!/usr/bin/env python3
"""Emit and verify the PureV31 hand-deploy round -- UNITY reaches chain.

WHAT MAKES THIS ROUND DIFFERENT FROM EVERY ROUND BEFORE IT: it deploys into TWO NAMESPACES
with TWO DIFFERENT CHAIN TARGETS.

    00_deploy.pact      stoa-ns      UNITY + its three interfaces + its ten tables
    01..NN_deploy.pact  ouronet-ns   the 22-module interface cascade + the AppRead

Native Unity is a COIN: balances, escrow and the volumetric fee exist on every chain, so
`UNITY` belongs on every chain. The Ouronet cake is chain 0. A transaction that mixes them is
not untidy, it is UNEXECUTABLE -- sent everywhere it deploys Ouronet 10 times, sent to chain 0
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
     On chains 1-9 that line is at best pointless and at worst the first thing that fails,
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
    # THE STEP COUNTER COMES FROM THE FULL-CHAIN PLAN, NOT THIS ROUND, so it named a total that
    # does not match the folder anyone is reading. The round is 16 transactions: 00 + 01..14 +
    # 15_setup. Stated here because the first file is the one an operator reads before sending
    # anything, and a wrong total there is a wrong plan.
    body = re.sub(r"^;; This is STEP \d+ of \d+ in the full sequence \(see Deploy/MANIFEST\.md\)\.$",
                  ";; ROUND PureV31: 16 transactions -- 00 (all chains), 01-14 (chain 0),"
                  " 15_setup (chain 0).\n;; Order and per-file contents: Deploy/PureV31/README.md.",
                  body, count=1, flags=re.M)
    if target != "all":
        return body
    # (1) the leading ouronet-ns namespace line -- see the module docstring
    body = body.replace(
        '\n(namespace "ouronet-ns")\n',
        '\n;;NO `(namespace "ouronet-ns")` LINE HERE, and that is deliberate. The planner emits\n'
        ';;one on every file; this transaction deploys to ALL TEN CHAINS -- StoaChain is 0-9,\n'
        ';;per `coin.VALID_CHAIN_IDS` -- where Ouronet may not exist. It does not need one:\n'
        ';;each of the six sources below opens with its own\n'
        ';;`(namespace "stoa-ns")`.\n', 1)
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
    # THE SETUP TRANSACTION, LAST AND NUMBERED IN THE SAME SEQUENCE. It is not a deploy, but it
    # is a STEP, and a separate numbering would be a second thing to remember at the moment
    # people are least inclined to read a README. Named `_setup` rather than `_deploy` so the
    # `--check` orphan scan -- which matches `\d+_deploy\.pact` -- cannot mistake the two.
    out[f"{n + 1:02d}_setup.pact"] = setup_tx()
    return out, manifest


# ---------------------------------------------------------------------------------------------
# THE SETUP TRANSACTION -- generated, because it is the part of the round most able to be
# forgotten and least able to announce it.
#
# Everything in `00..NN` is a module deploy. Nothing in it writes STATE, and the six calls below
# are all state: a stored modref, four inter-module policy rows, and a token definition. A round
# that lands without them deploys clean and does not work -- `XB_UVV|Sync` and `C_UVV|Collect`
# abort on `row not found`, every wrapped-Unity transfer aborts for want of TFT's IMP row, and
# there is no Unity DPTF at all.
#
# ONE TRANSACTION, NOT SIX, and the measurement is why: the whole thing is 51,563 gas of
# 2,000,000 (REPL table model, measured 2026-11-22 -- step 1 at 619, steps 2-5 at 6,498, step 6
# at 44,446). At 2.6% of a block there is no reason to split it, and three reasons not to:
# it is ATOMIC, so there is no half-configured state to diagnose; the ORDER cannot be got wrong
# by a human sending things out of sequence; and it is ONE signing ceremony rather than six.
#
# WHAT MUST SIGN IT -- three distinct signers, which is the only real cost of combining:
#   a STOA MASTER            `UNITY` gates `P|A_AddIMP` and `A_UVV|RegisterDalos` on
#                            `GOV|STOA_MASTERS`. Steps 1-5 need nothing else: none of the four
#                            `P|A_DefineUnity` functions holds a capability of its own.
#   the OURONET PATRON       owns the Unity DPTF (step 6).
#   the KDA PAYER            the usage-price split, four `coin.TRANSFER` capabilities.
#   + DALOS module admin     for `acquire-module-admin`, because `unity-id` has no setter.
#
# THE PATRON IS READ FROM TRANSACTION DATA, not baked in. The REPL runbook writes `KST.ANHD`,
# and `KST` is a FIXTURE MODULE defined inside `Stage_01/[0.0]_Starter.repl` -- it does not
# exist on chain, and its `ANHD` constant is a sandbox address. Baking that literal into a
# mainnet transaction would issue the token to an account nobody controls.
SETUP_DATA_KEYS = ["patron"]

SETUP_CALLS = [
    # (source file, the definition the call depends on) -- checked to still exist.
    ("0_Stoa/unity/01_UNITY.pact",                        "A_UVV|RegisterDalos"),
    ("1_SOVEREIGN/STAGE_01/2_Core/09_TFT.pact",           "P|A_DefineUnity"),
    ("1_SOVEREIGN/STAGE_01/2_Core/12_LIQUID.pact",        "P|A_DefineUnity"),
    ("1_SOVEREIGN/STAGE_02/3_Talos/04_TS02-C3.pact",      "P|A_DefineUnity"),
    ("1_SOVEREIGN/STAGE_02/2_Core/03_AQP/02_SCORE.pact",  "P|A_DefineUnity"),
    ("1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact",      "DPTF|C_Issue"),
    ("1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact",      "DPTF|C_SetFee"),
    ("1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact",      "DPTF|C_ToggleFee"),
    ("1_SOVEREIGN/STAGE_01/3_Talos/02_TS01-C1.pact",      "DPTF|C_ToggleFeeLock"),
]


def _check_setup_calls():
    """Every function the setup transaction calls must still be DEFINED in its source.

    This is the check the round could not otherwise have. A deploy file is diffed against the
    module it carries, so a renamed function shows up as a stale artefact. The setup
    transaction calls ACROSS modules by name, and a rename on the other side leaves a file
    that regenerates identically, passes every diff, and aborts when sent.
    """
    missing = []
    for rel, fn in SETUP_CALLS:
        path = os.path.join(ROOT, rel)
        if not os.path.isfile(path):
            missing.append(f"{rel} -- FILE GONE (needed for `{fn}`)")
            continue
        src = io.open(path, encoding="utf8").read()
        if f"(defun {fn}" not in src:
            missing.append(f"{rel} -- no `(defun {fn}`")
    if missing:
        print("  the setup transaction calls something that no longer exists:")
        for m in missing:
            print("     " + m)
        sys.exit("PureV31: 15_setup.pact would abort on chain. Fix the call or the source.")


def setup_tx():
    """`15_setup.pact` -- the six state-writing steps, in order, as ONE transaction."""
    _check_setup_calls()
    return '''\
;; ---------------------------------------------------------------------------
;; OURONET DEPLOY -- file 15   ·   SETUP   ·   CHAIN 0 ONLY
;; This is the LAST step of the round, and the only one that writes STATE.
;;
;; GENERATED by `python3 REPL/tools/_purev31.py --write`. Do not hand-edit.
;;
;; WHY IT EXISTS. Files 00-14 deploy modules. None of them writes a row, and the
;; six calls below are all rows: a stored modref, four inter-module policy
;; entries, and a token definition. A round that lands without this file deploys
;; clean and DOES NOT WORK -- and nothing reports that, because every module is
;; present and every signature checks out.
;;
;; ONE TRANSACTION, MEASURED: 51,563 gas of 2,000,000 (REPL table model,
;; 2026-11-22). Step 1 = 619, steps 2-5 = 6,498, step 6 = 44,446. At 2.6% of a
;; block there is no reason to split it, and good reasons not to: it is ATOMIC,
;; so there is no half-configured state to diagnose; and the ORDER cannot be got
;; wrong by sending things out of sequence.
;;
;; WHAT MUST SIGN IT
;;   STOA MASTER         steps 1-5. `UNITY` gates `A_UVV|RegisterDalos` and
;;                       `P|A_AddIMP` on `GOV|STOA_MASTERS`, which Ouronet does
;;                       not hold. None of the four `P|A_DefineUnity` functions
;;                       holds a capability of its own, so this is all they need.
;;   OURONET PATRON      step 6 -- owns the Unity DPTF.
;;   KDA PAYER           step 6 -- the usage-price split, FOUR `coin.TRANSFER`
;;                       capabilities (the four legs of `URC_SplitKDAPrices`).
;;   DALOS module admin  step 6 -- `acquire-module-admin`. `unity-id` has no
;;                       setter; adding one would bump `OuronetDalosV3` and
;;                       cascade through essentially every module to write one
;;                       field once.
;;
;; TRANSACTION DATA
;;   "patron"   the Ouronet account that will OWN the Unity DPTF.
;;              Supplied as data, never baked in: the REPL runbook writes
;;              `KST.ANHD`, and `KST` is a FIXTURE module defined inside
;;              `REPL/Stage_01/[0.0]_Starter.repl`. It does not exist on chain
;;              and its address is a sandbox value. Baking it in would issue the
;;              token to an account nobody controls.
;; ---------------------------------------------------------------------------

(namespace "ouronet-ns")

;; --- 1] THE DALOS HANDLE ------------------------------------------------------
;; UNITY is byte-identical on all ten chains, and Pact resolves a module NAME when
;; it COMPILES -- so `ouronet-ns.DALOS` cannot appear in UNITY's body, and gating
;; the call does not help (a reference inside `(if (= chain-id "0") ...)` still
;; aborts the deploy). UNITY holds the TYPE; this supplies the VALUE. It resolves
;; here because transaction code is compiled on the chain it runs on.
;;
;; TWO PATHS DEPEND ON IT: `XB_UVV|Sync` and `C_UVV|Collect`. `XE_UVV|LinkScore`
;; does not -- it names a Score id and touches no account.
;;
;; DO THIS BEFORE MAKING ANY SCORE CRITICAL. After a Score is critical, every
;; stake and unstake on it calls `XB_UVV|Sync`; without this row each one aborts
;; and takes the user's transaction with it.
(stoa-ns.UNITY.A_UVV|RegisterDalos ouronet-ns.DALOS)

;; --- 2-5] THE FOUR INTER-MODULE POLICY ROWS -----------------------------------
;; Each gives one module a guard on UNITY's ORDINARY IMC chain (not the one-way
;; sealed critical chain, which is the mint's). Four and not three: AQP-SCORE
;; needs its own, because `P|UEV_IMC` is depth-invariant -- so the Talos guard
;; WOULD cover an ordinary stake -- but a `defpact` step arrives in its own
;; transaction with an EMPTY capability scope and inherits nothing, and MTX-AQP's
;; inject defpact reaches the same choke point.
(ouronet-ns.TFT.P|A_DefineUnity)        ;; XE_SettleWrappedFee -- the burned fee's backing
(ouronet-ns.LIQUID.P|A_DefineUnity)     ;; XE_WrapDeposit / XE_UnwrapWithdraw -- the peg
(ouronet-ns.TS02-C3.P|A_DefineUnity)    ;; XE_UVV|LinkScore -- the link orchestrator
(ouronet-ns.AQP-SCORE.P|A_DefineUnity)  ;; XB_UVV|Sync -- the score pusher

;; --- 6] THE UNITY DPTF --------------------------------------------------------
;; LAST, AND THE ORDER IS NOT COSMETIC. Once `unity-id` is set, every transfer of
;; that token routes through TFT's Unity branch, which burns the fee and calls
;; `UNITY::XE_SettleWrappedFee` -- so TFT's row (step 2) must already exist.
;; Inside one transaction nothing transfers, so this is belt and braces; across
;; six transactions it would be the difference between a working token and one
;; whose every transfer aborts.
(let
    (
        (patron:string (read-string "patron"))
        (ref-TS01-C1:module{ouronet-ns.TalosStageOne_ClientOneV4} ouronet-ns.TS01-C1)
    )
    ;;PRECISION 12 -- THE SAME AS NATIVE UNITY, and that is the peg's precondition
    ;;rather than a preference. A wrapper with MORE decimals than its backing can
    ;;hold a balance that cannot be redeemed; one with fewer loses value on every
    ;;wrap.
    (ref-TS01-C1::DPTF|C_Issue patron patron
        ["Unity"] ["UNITY"] [12] [true] [true] [true] [false] [false] [true])
    (let
        (
            (unity-dptf:string (ouronet-ns.U|DALOS.UDC_Makeid "UNITY"))
        )
        ;;-1.0 IS THE VOLUMETRIC SENTINEL in `URC_Fee`, not a rate: any other value
        ;;is read as per-mille. Then ON, then LOCKED -- locking last, because a
        ;;locked fee cannot be set.
        (ref-TS01-C1::DPTF|C_SetFee        patron (ouronet-ns.DPTF.UR_Konto unity-dptf)
                                           unity-dptf -1.0)
        (ref-TS01-C1::DPTF|C_ToggleFee     patron (ouronet-ns.DPTF.UR_Konto unity-dptf)
                                           unity-dptf true)
        (ref-TS01-C1::DPTF|C_ToggleFeeLock patron (ouronet-ns.DPTF.UR_Konto unity-dptf)
                                           unity-dptf true)
        ;;REGISTERED IN DALOS, by module admin rather than through a setter, because
        ;;no setter exists -- see the header.
        (acquire-module-admin ouronet-ns.DALOS)
        (update ouronet-ns.DALOS.DALOS|PropertiesTable (ouronet-ns.DALOS.CT_Info)
            { "unity-id" : unity-dptf })
        (format "Unity DPTF {} issued, volumetric, locked, registered" [unity-dptf])
    )
)

;; --- AFTERWARDS, AND NOT IN THIS TRANSACTION ----------------------------------
;; THE DPTF'S SUPPLY COMES ONLY FROM `C_WrapUnity`. NEVER MINT IT. A Unity DPTF
;; whose supply was minted has no native backing, so `XE_SettleWrappedFee` debits
;; a konto that was never funded and EVERY TRANSFER OF THE TOKEN ABORTS. That is
;; measured, not theorised: when the fee branch was first added, a fixture that
;; minted its UNITY turned thirteen suites red and the code was right.
'''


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
            if n.endswith("_setup.pact"):
                print(f"  {n}   chain 0      {len(b.encode('utf8')):>8,} B   "
                      f"SETUP -- 6 state-writing calls, ~51,563 gas, 3 signers")
                continue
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
                 if re.match(r"^\d+_(deploy|setup)\.pact$", f) and f not in files]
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
