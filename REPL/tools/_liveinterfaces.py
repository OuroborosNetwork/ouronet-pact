#!/usr/bin/env python3
"""_liveinterfaces.py -- is every interface in the tree in the right state to SHIP?

    python3 REPL/tools/_liveinterfaces.py --probe   ask the chain, rewrite the registry (slow)
    python3 REPL/tools/_liveinterfaces.py --check   offline; fatal inside _gate.py

WHY THIS EXISTS, and it is the third time the same lesson has been paid for.

Pact CANNOT UPGRADE AN INTERFACE. Not to a changed body, not even to a byte-identical one. So a
round that emits an interface already on chain does not degrade -- the whole transaction aborts
before anything in it runs. On 2026-11-10 the V26 round died at transaction 01 with
"Interface cannot be upgraded: ouronet-ns.AcquisitionAnchorsV3", having deployed nothing.

THE EMISSION IS NOT A MISTAKE ANYONE MAKES ON PURPOSE. `_deploybundle.py` ships whole FILES, and
an interface bump drags its file into the round along with every interface CO-HOSTED in it.
`01_ANK.pact` holds AcquisitionAnchorsV3 beside the AQP-ANK module; `04b_RPSC.pact` holds
AcquisitionRewardCostsV1 beside AQP-RPSC. Neither interface changed; both shipped because their
neighbours had to. `LIVE_INTERFACES` in `_deploybundle.py` exists to strip exactly these -- and it
is HAND-MAINTAINED, so it is complete only until the next file enters a round for the first time.
Six of the eight co-hosted interfaces in V26 were pinned. Two were not. That was the outage.

AND NO GATE COULD SEE IT, which is why this is a separate tool rather than another assertion. The
gate builds a chain FROM SCRATCH, where declaring any interface for the first time is CORRECT.
Only a comparison against LIVE state can answer "that one is already there". The registry's own
comments record the same discovery being made in PureV10 and again in PureV20, both times by a
round dying live rather than by anything in this repo.

THREE FAILURE MODES, and the tool checks all three because only the first one is obvious:

  1] LIVE BUT NOT PINNED  -> the round emits it and the transaction ABORTS. The V26 outage.
  2] LIVE AND SIGNATURES DIFFER -> it needs a VERSION BUMP and a consumer cascade. Pinning it
     instead would strip it from the round, and every module in that round would then deploy
     against a contract the chain does not have -- which fails later, at call time, in
     production, rather than at deploy time.
  3] PINNED BUT NOT LIVE  -> the mirror hazard, and the quiet one. A stale pin makes the bundler
     comment the interface out as "already deployed", so it is NEVER SENT; the modules that
     implement it then fail with "Cannot find module". A pin is a claim about the chain, and an
     unverified claim about the chain is how all three of these start.

TEXT DIFFERENCE IS NOT CONTRACT DIFFERENCE, and conflating them would make this tool cry wolf.
Three live interfaces differ from the tree in comments or a description string while every member
signature matches (AgeOfZalmoxis, Bloodshed, OUiThirteenV1, measured 2026-11-10). Those need no
bump. `--check` therefore fails on SIGNATURE drift and merely reports text drift.

The registry is EVIDENCE: written only by `--probe`, which talks to the chain. Editing it by hand
to make the gate pass reintroduces precisely the assumption that caused the outage.

NOT TO BE CONFUSED WITH `OuronetInformational/.../LIVE-INTERFACE-VERSIONS.md`, a cached prose
snapshot whose own header records that a wrong bump map was once built from it. This is generated,
dated, and compared against the chain.
"""
import base64, glob, hashlib, io, json, os, re, sys, time, urllib.request

ROOT     = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REGISTRY = os.path.join(ROOT, "Deploy", "LIVE-INTERFACES.json")
BUNDLER  = os.path.join(ROOT, "REPL", "tools", "_deploybundle.py")
LIVEMODS = os.path.join(ROOT, "Deploy", "LIVE-MODULES.json")
SEAL     = "SHIPPED.json"
NODE     = ("https://node2.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local"
            "?signatureVerification=false&preflight=false")
# `0_Stoa/**` IS NOT OPTIONAL AND ITS ABSENCE COST A MAINNET MIS-DEPLOY (2026-12-09).
# `namespace_of()` below already walks `("0_Stoa", "1_SOVEREIGN", "2_CITIZEN")` -- somebody knew
# the `stoa-ns` interfaces live there -- but THIS tuple, which is what `tree_interfaces()` scans,
# listed only two of the three. So `--probe` never asked the chain about a single `stoa-ns`
# interface, the registry held none of them, and `--check` could not possibly report one as
# already live. PureV69 emits exactly two, both `stoa-ns`, and both were on mainnet while
# `--check` said "none already on chain". The namespace dispatch was built and then fed nothing
# to dispatch on.
SRC_GLOBS = ("0_Stoa/**/*.pact", "1_SOVEREIGN/**/*.pact", "2_CITIZEN/**/*.pact")


def balanced(code, start):
    """End index of the form opening at `start`, ignoring strings and `;;` comments."""
    depth, i = 0, start
    while i < len(code):
        c = code[i]
        if c == '"':
            i += 1
            while i < len(code) and code[i] != '"':
                i += 2 if code[i] == "\\" else 1
        elif c == ";" and code[i + 1:i + 2] == ";":
            while i < len(code) and code[i] != "\n":
                i += 1
            continue
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def tree_interfaces():
    """name -> (source text of the interface block, repo-relative file)."""
    out = {}
    for pat in SRC_GLOBS:
        for path in sorted(glob.glob(os.path.join(ROOT, pat), recursive=True)):
            text = io.open(path, encoding="utf8").read()
            for m in re.finditer(r'^\(interface\s+([A-Za-z0-9_]+)', text, re.M):
                end = balanced(text, m.start())
                if end < 0:
                    sys.exit(f"live interfaces: unbalanced interface {m.group(1)} in {path}")
                out[m.group(1)] = (text[m.start():end + 1], os.path.relpath(path, ROOT))
    return out


def pinned():
    """The LIVE_INTERFACES dict, parsed TEXTUALLY rather than imported.

    `_deploybundle.py` rewrites files at module level under some flags, and CLAUDE.md's standing
    rule is to never run a tool to find out what it does. Reading the literal is enough here.
    """
    s = io.open(BUNDLER, encoding="utf8").read()
    i = s.index("LIVE_INTERFACES = {")
    depth = 0
    for j in range(i, len(s)):
        if s[j] == "{":
            depth += 1
        elif s[j] == "}":
            depth -= 1
            if depth == 0:
                break
    block = s[i:j + 1]
    return dict(re.findall(r'^\s*"([A-Za-z0-9_]+)"\s*:\s*(?:"([0-9a-f]{32})"|None)',
                           block, re.M))


# WHAT A "SIGNATURE" IS, and why the obvious spelling of this was wrong for two years.
#
# It used to be one regex: r'\(def(?:un|cap|pact|schema|const)\s+[^\n]*' -- every member
# declaration, FIRST LINE ONLY. Ouronet writes interface members across lines:
#
#     (defun AQP-DSA|C_DefineDelegationVault:string
#         (patron:string executor:string fvt-id:string model-id:string unit-score:integer)
#     )
#     (defschema FVT|RewardAggregate
#         owner-konto:string
#         ...)
#
# so the captured text was `(defun AQP-DSA|C_DefineDelegationVault:string` and
# `(defschema FVT|RewardAggregate` -- the NAME, and nothing the name is about. MEASURED, both
# directions, on the PureV39 round that found this:
#
#     schema field added        -> signatures match: True   (reported "comment-only drift")
#     arity change, multi-line  -> signatures match: True   (reported as NOTHING AT ALL)
#     arity change, single-line -> signatures match: False  (caught)
#
# Those are not corner cases, they are the two change classes this repo makes. Every schema
# edit lands in the first; every parameter added to an interface member lands in the second,
# because the single-line style is used only for short readers. `AcquisitionSchemasV6` is a
# SCHEMA-ONLY interface, so before this fix NO change to it was visible at all.
#
# WHY IT MATTERS MORE THAN A MISSED WARNING. "signatures match" is not advisory -- it is read
# as *comment-only drift: pin it and strip it from the round*, and the "WILL NEED A BUMP when
# shipped" list is what a round gets built FROM. An omission there is not a smaller list, it
# is a round that omits an interface its modules no longer implement, discovered by paying for
# a deploy transaction that aborts on `does not correctly implement`.
#
# THE FIX IS TO READ THE WHOLE FORM, which needs a scanner rather than a regex: a balanced
# paren walk that knows about string literals and `;;` comments. Then @doc and comments are
# stripped back out, because the thing that makes this artefact useful is precisely its
# ability to say "the bytes moved but the SURFACE did not" -- and interface schemas here carry
# 59 @doc blocks and a trailing `;;` note on nearly every field.
#
# Parameter NAMES are kept. Pact's `implements` check cares about arity and types, not names,
# so a rename is flagged when it need not be. That is the conservative direction: an extra
# bump costs one transaction, a missed one costs a failed round.
_DEF_START = re.compile(r'\(def(?:un|cap|pact|schema|const)\s')


def _denoise(form):
    """Drop `;;` comments and `@doc "..."` -- the parts an implements check cannot see."""
    out, i, n = [], 0, len(form)
    while i < n:
        if form.startswith('@doc', i):
            i += 4
            while i < n and form[i] in ' \t\r\n\\':
                i += 1
            if i < n and form[i] == '"':
                i += 1
                while i < n and form[i] != '"':
                    i += 2 if form[i] == '\\' else 1
                i += 1
            continue
        if form[i] == '"':
            out.append(form[i])
            i += 1
            while i < n and form[i] != '"':
                out.append(form[i])
                i += 2 if form[i] == '\\' else 1
            if i < n:
                out.append('"')
            i += 1
            continue
        if form.startswith(';;', i):
            while i < n and form[i] != '\n':
                i += 1
            continue
        out.append(form[i])
        i += 1
    return "".join(out)


def signatures(code):
    """Member signatures -- what `implements` compatibility actually depends on."""
    # `balanced()` is the scanner this file already had for interface blocks -- reused rather
    # than reimplemented. It returns an END INDEX, or -1 on an unbalanced form; an unbalanced
    # member is kept as-is rather than dropped, because dropping it would make a malformed
    # interface read as having one FEWER member and the delta would be reported backwards.
    out = []
    for m in _DEF_START.finditer(code):
        end = balanced(code, m.start())
        form = code[m.start():end + 1] if end >= 0 else code[m.start():]
        out.append(" ".join(_denoise(form).split()))
    return sorted(out)


# WHICH NAMESPACE AN INTERFACE LIVES IN, resolved from the TREE rather than assumed.
#
# This was `ouronet-ns.` hardcoded, and it was right for every round up to V31 -- which is the
# first to ship into TWO namespaces. The symptom was not a crash: `describe-module` on
# `ouronet-ns.UnityWrapV1` simply fails, so `live_code` returned None and every `stoa-ns`
# interface read as NOT ON CHAIN. `--seal` then refused the round with "module UNITY: NOT
# DEPLOYED at all" while UNITY was live on all ten chains -- a tool reporting a successful
# deploy as a failed one, which is the direction that gets a real failure ignored later.
#
# Derived by grepping the tree for the declaration, because the alternative -- a hand-kept list
# of which interfaces are `stoa-ns` -- is the thing this file exists to stop being necessary.
_NS_CACHE = {}


def namespace_of(name):
    """`stoa-ns` or `ouronet-ns`, from where the interface is DECLARED in the tree."""
    if name in _NS_CACHE:
        return _NS_CACHE[name]
    ns = "ouronet-ns"
    for base in ("0_Stoa", "1_SOVEREIGN", "2_CITIZEN"):
        root = os.path.join(ROOT, base)
        if not os.path.isdir(root):
            continue
        for dirpath, _, fnames in os.walk(root):
            for fn in fnames:
                if not fn.endswith(".pact"):
                    continue
                src = io.open(os.path.join(dirpath, fn), encoding="utf8").read()
                if re.search(r'^\(interface %s\b' % re.escape(name), src, re.M):
                    m = re.search(r'^\(namespace "([^"]+)"\)', src, re.M)
                    ns = m.group(1) if m else "ouronet-ns"
                    _NS_CACHE[name] = ns
                    return ns
    _NS_CACHE[name] = ns
    return ns


def live_code(name):
    code = f'(at "code" (describe-module "{namespace_of(name)}.{name}"))'
    cmd = json.dumps({
        "networkId": "stoa", "payload": {"exec": {"data": {}, "code": code}}, "signers": [],
        "meta": {"gasLimit": 1000000, "chainId": "0", "gasPrice": 1e-8, "sender": "",
                 "ttl": 600, "creationTime": int(time.time()) - 60},
        "nonce": str(time.time())}, separators=(",", ":"))
    digest = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    payload = json.dumps({"cmd": cmd,
                          "hash": base64.urlsafe_b64encode(digest).decode().rstrip("="),
                          "sigs": []}).encode()
    req = urllib.request.Request(NODE, data=payload,
                                 headers={"Content-Type": "application/json"})
    try:
        res = json.load(urllib.request.urlopen(req, timeout=45)).get("result", {})
    except Exception:
        return "ERROR"
    if res.get("status") == "success":
        return res["data"]
    msg = str(res.get("error", {}).get("message", ""))
    if "Cannot find module" in msg or "No such module" in msg:
        return None
    return "ERROR"


def probe():
    tree, rows, unknown = tree_interfaces(), {}, []
    # THE TREE IS NOT THE ONLY PLACE A NAME CAN COME FROM, and assuming it was made a shipped
    # round UNSEALABLE. Measured 2026-11-24: PureV39 deployed `TalosStageTwo_ClientThreeV12`; the
    # next round's work bumped the tree to V13 the same evening; `--seal` then refused with
    # "interface NOT live: TalosStageTwo_ClientThreeV12 ... this round did not land". V12 WAS
    # live -- `describe-module` confirms it -- but the tree no longer DECLARED it, so the probe
    # never asked the chain and the seal had no row to read.
    #
    # THE ORDERING THAT BREAKS IT IS THE NATURAL ONE: deploy, start the next round, seal later.
    # By "later" the evidence is gone. And an unsealable round is not a cosmetic problem -- the
    # seal is what stops `--check` reporting a shipped round's interfaces as EMITTED BUT LIVE
    # forever, which is the noise this tool's own docstring says gets a gate check disabled.
    #
    # THE ROUND'S EMITTED FILES ARE FROZEN EVIDENCE of what it shipped and this module already
    # reads them for the seal itself (`round_contents`). Feeding those names to the probe as well
    # costs one `describe-module` each and makes the seal independent of where the tree has moved
    # on to. They carry no tree block, so they are probed for LIVENESS only -- there is nothing to
    # compare a signature against, and claiming otherwise would be worse than saying nothing.
    extra = {}
    rnd = active_round()
    if rnd:
        for name in round_contents(rnd)[0]:
            if name not in tree:
                extra[name] = os.path.relpath(rnd, ROOT)
    for name, src in sorted(extra.items()):
        got = live_code(name)
        if got == "ERROR":
            unknown.append(name)
        else:
            rows[name] = {"live": got is not None, "source": src, "round_only": True}
    for name, (block, src) in sorted(tree.items()):
        got = live_code(name)
        if got == "ERROR":
            unknown.append(name)
            continue
        if got is None:
            rows[name] = {"live": False, "source": src}
            continue
        rows[name] = {
            "live": True, "source": src,
            "identical": got == block,
            "signatures_match": signatures(got) == signatures(block),
            # THE VERDICT ABOVE IS COMPUTED HERE, AT PROBE TIME, AND THAT IS NOT ENOUGH.
            # `--check` is offline, so until 2026-11-18 it could only re-read that stored
            # boolean -- which describes the tree AS IT WAS WHEN PROBED. Edit an interface
            # afterwards and the check keeps reporting the old answer: measured, VestingV4,
            # TalosStageOne_ClientTwoV4 and InfoOneV4 were all edited and all still read
            # "signatures_match": true. That is the gap where failure mode 2 lives, and it is
            # widest exactly when interfaces are being edited for the next round.
            #
            # A DIGEST OF THE LIVE SIGNATURES closes it: `--check` re-derives the TREE's
            # signatures itself and compares. The full signature list would be 312 KB across
            # 102 interfaces, a 16x growth of this artefact for a question whose answer is one
            # bit, so the digest is stored and the COUNT alongside it -- enough for the check to
            # say which direction a drift went without carrying every parameter list.
            "live_sig_hash": hashlib.sha256(
                json.dumps(signatures(got)).encode()).hexdigest()[:16],
            "live_sig_count": len(signatures(got)),
            "live_bytes": len(got), "repo_bytes": len(block),
        }
    io.open(REGISTRY, "w", encoding="utf8").write(json.dumps({
        "probed": time.strftime("%Y-%m-%d"),
        "node": NODE.split("/chainweb")[0],
        "note": "Written ONLY by _liveinterfaces.py --probe. Hand-editing reintroduces the "
                "assumption that aborted the V26 round at transaction 01.",
        "interfaces": dict(sorted(rows.items())),
    }, indent=1) + "\n")
    n_live = sum(1 for v in rows.values() if v["live"])
    print(f"probed {len(tree)} interface(s): {n_live} live, {len(tree) - n_live} not on chain")
    for u in unknown:
        print(f"  inconclusive  {u}")
    print(f"wrote {os.path.relpath(REGISTRY, ROOT)}")
    return 0


def _iface_schemas(name):
    """The `defschema` names an interface declares, read from the tree.

    Cheap and uncached on purpose: it runs once per stripped interface per round (25 of them in
    PureV28), and a cache here is one more thing that can disagree with the tree."""
    from _pactlex import balanced
    for f in sum((glob.glob(os.path.join(ROOT, p), recursive=True) for p in SRC_GLOBS), []):
        txt = io.open(f, encoding="utf8", errors="replace").read()
        m = re.search(r'^\(interface\s+' + re.escape(name) + r'\b', txt, re.M)
        if m:
            end = balanced(txt, m.start())
            return set(re.findall(r'\(defschema\s+([A-Za-z0-9|_\-]+)', txt[m.start():end + 1]))
    return set()


def active_round():
    """The highest-numbered Deploy/PureV<n>/ -- the round about to reach mainnet.

    SCOPE IS THE WHOLE POINT OF THIS FUNCTION. 56 interfaces in the tree are already on chain and
    unpinned, and that is NOT 56 defects: an unpinned live interface is harmless until a round
    ships the FILE that declares it. `Deploy/1_Pure/` is the FROM-SCRATCH round, which emits them
    all correctly, because on a virgin chain declaring each one for the first time is right.
    Failing on those would make this tool noise, and a noisy gate check gets disabled.

    What actually reaches mainnet is the upgrade round, so that is what is fatal here. The rest
    is reported as a BACKLOG -- each entry becomes fatal the moment its file enters a round, which
    is exactly how AcquisitionAnchorsV3 went from dormant to an aborted transaction.

    ONLY THE HIGHEST-NUMBERED ROUND IS EVER PENDING. Rounds below it are history: you deploy the
    newest one. So when the newest carries a `SHIPPED.json` seal, there is no pending round at all
    and this tool has nothing to say -- it does NOT fall back to the one below, which is live by
    construction and would make the check red forever.

    WHY A SEAL AND NOT AN INFERENCE, which is the whole design decision here. After a round ships,
    every interface it emitted is on chain, so `--check` reports all of them as EMITTED BUT LIVE
    and stays red until the next round is cut. That red is noise, and noise gets a gate check
    disabled. But the state is INDISTINGUISHABLE from the defect this tool exists to catch -- a
    freshly cut round in which somebody forgot to bump, where every emitted interface is also
    already live, and which also aborts at transaction 01. Reclassifying "all emitted are live"
    as "shipped" would therefore HIDE the V26 outage behind the fix for its own after-image.

    So the tool refuses to guess. It stays red, prints both readings with the evidence that
    separates them, and requires a deliberate `--seal` -- which is itself chain-verified, so the
    seal is a record rather than a claim.
    """
    dirs = sorted(glob.glob(os.path.join(ROOT, "Deploy", "PureV*")),
                  key=lambda d: int(re.search(r'PureV(\d+)', d).group(1)))
    return dirs[-1] if dirs else None


def round_files(rnd):
    """Every .pact TRANSACTION in a round, whatever it is called.

    THIS USED TO BE `glob("*_deploy.pact")` AT THE ROUND ROOT, AND THAT PATTERN WENT BLIND ON
    PureV69 -- the round that mis-landed two interfaces on mainnet on 2026-12-09. V69 numbers its
    transactions `01_ALLCHAINS_interfaces.pact` .. `06_CHAIN0_o-ui-two.pact` and splits them into
    `mainnet/` and `homunculus/` subfolders, so NOTHING matched. `--check` printed

        live interfaces: clean -- PureV69 emits 0 interface(s), none already on chain

    and that was not a verdict, it was an empty scan wearing a verdict's clothes. The two
    interfaces the round does emit were invisible to the one tool in the repo whose entire purpose
    is to say "that one is already there".

    The pattern was ALREADY lossy before V69 and nobody noticed, because the files it dropped did
    not happen to declare interfaces: across the rounds on disk it misses 23 transactions named
    `*_repair.pact`, `*_backfill.pact`, `*_init.pact`, `*_create-table.pact`, `*_setup.pact` and
    `*_MANUAL_*.pact`. A naming convention is not a contract, and this tool's correctness must not
    rest on one -- so it now takes every `.pact` under the round.

    `homunculus/` IS EXCLUDED BY NAME. Those are mocknet artefacts aimed at a throwaway clone;
    they are byte-identical in their interfaces and including them would double every emitted-name
    report while telling us nothing about mainnet. Scope is "what reaches the real chain"."""
    out = []
    for f in glob.glob(os.path.join(rnd, "**", "*.pact"), recursive=True):
        if "homunculus" in os.path.relpath(f, rnd).split(os.sep)[:-1]:
            continue
        out.append(f)
    return sorted(out)


def round_contents(rnd):
    """(emitted interfaces -> file, carried .pact sources, module -> names it declares).

    The names come from the ROUND'S OWN EMITTED FILES, not from the repo. Those files are frozen
    the moment the round is cut, so the evidence they support stays true after the tree moves on
    to the next round's work -- which it does within hours."""
    emitted, carried, declares = {}, set(), {}
    for f in round_files(rnd):
        text = io.open(f, encoding="utf8").read()
        for n in re.findall(r'^\(interface\s+([A-Za-z0-9_]+)', text, re.M):
            emitted[n] = os.path.basename(f)
        carried |= set(re.findall(r'^;;   (\S+\.pact)', text, re.M))
        for m in re.finditer(r'^\(module\s+([A-Za-z0-9|_\-]+)', text, re.M):
            end = balanced(text, m.start())
            body = text[m.start():end + 1] if end > 0 else text[m.start():]
            declares.setdefault(m.group(1), set()).update(
                re.findall(r'\((?:defun|defcap|defpact|defschema|defconst)\s+'
                           r'([A-Za-z0-9|_>\-]+)', body))
    return emitted, carried, declares


def round_fingerprint(rnd):
    """SHA-256 over every emitted transaction in the round, name and content.

    A SEAL IS A STATEMENT ABOUT A SPECIFIC SET OF BYTES. Without this, a round regenerated after
    being sealed keeps its seal, and `--check` goes on skipping it -- so the one thing that could
    say "these transactions have never been near the chain" stays silent about the new ones. That
    is the `_patronslots.py` failure exactly: a registered excuse that outlives what it described.
    """
    h = hashlib.sha256()
    for f in round_files(rnd):
        h.update(os.path.basename(f).encode())
        h.update(hashlib.sha256(io.open(f, "rb").read()).digest())
    return h.hexdigest()[:32]


def chain_has_round(declares):
    """Does the chain carry what the round's modules DECLARE?  (deployed-or-not, per module)

    This is the evidence that separates "this round shipped" from "somebody forgot to bump".
    Both states have every emitted interface live; only one has the round's FUNCTION BODIES on
    chain. `LIVE-MODULES.json` records the deployed shapes per module and is committed, so the
    question is answerable offline -- but only as freshly as the last `_livemodules.py --probe`,
    which is why `--seal` reports that date rather than hiding it."""
    if not os.path.exists(LIVEMODS):
        return None, "Deploy/LIVE-MODULES.json is absent -- run _livemodules.py --probe"
    mods = json.load(io.open(LIVEMODS, encoding="utf8")).get("modules", {})
    out = {}
    for mod, names in sorted(declares.items()):
        info = mods.get(mod)
        if not info or not info.get("deployed"):
            out[mod] = (False, sorted(names))
            continue
        sh = info.get("shapes", {})
        have = set()
        for k in ("functions", "capabilities", "pacts", "schemas", "constants"):
            have |= set(sh.get(k, []))
        out[mod] = (True, sorted(n for n in names if n not in have))
    return out, None


def check():
    if not os.path.exists(REGISTRY):
        print(f"live interfaces: {os.path.relpath(REGISTRY, ROOT)} is absent. Nothing has "
              f"verified which interfaces are already on chain. Run --probe.")
        return 1
    reg = json.load(io.open(REGISTRY, encoding="utf8"))
    rows, pins, tree = reg["interfaces"], pinned(), tree_interfaces()
    rnd = active_round()
    if rnd is None:
        print("live interfaces: no Deploy/PureV*/ round found; nothing to check.")
        return 0
    sealpath, sealed = os.path.join(rnd, SEAL), False
    if os.path.exists(sealpath):
        s = json.load(io.open(sealpath, encoding="utf8"))
        now = round_fingerprint(rnd)
        if s.get("fingerprint") == now:
            # SEALED, SO NOTHING IS FATAL -- BUT THE ANALYSIS STILL RUNS.
            #
            # An early `return 0` here was the first version of this, and it was wrong in the
            # way that matters: it also silenced failure mode 2, "LIVE AND SIGNATURES DIFFER ->
            # needs a VERSION BUMP". That is the signal you get the moment you start editing for
            # the NEXT round -- a live interface whose tree body has changed -- and it is the
            # single most expensive thing to discover late (V13 got it wrong five times running).
            # Suppressing it between rounds would mean the check is blind exactly during the
            # window when interfaces are being edited. So: seal the ROUND, not the TREE. Nothing
            # the round emits is fatal any more; everything the TREE has drifted still reports,
            # as backlog.
            print(f"live interfaces: {os.path.basename(rnd)} was SEALED as shipped on "
                  f"{s.get('sealed')} ({s.get('interfaces', 0)} interface(s) confirmed live, "
                  f"{s.get('modules', 0)} module(s) confirmed on chain). No pending round -- "
                  f"reporting tree drift as backlog only.")
            sealed = True
        else:
            print(f"  SEAL IS VOID      {os.path.basename(rnd)} was sealed on "
                  f"{s.get('sealed')}, and its transactions have CHANGED since.")
            print(f"      The seal describes the bytes that reached mainnet "
                  f"({s.get('fingerprint', '?')}); the folder now holds {now}. Whatever")
            print(f"      was regenerated here has never been near the chain, so the round is")
            print(f"      pending again and is checked below. Re-seal only after it ships.")

    # what the ACTIVE round emits, which sources it carries, and what its modules DECLARE.
    # A SEALED round emits nothing as far as this check is concerned -- it already shipped --
    # so every finding below falls through to the backlog rather than the fatal lists.
    emitted, carried, declares = ({}, set(), {}) if sealed else round_contents(rnd)

    # A STRIPPED INTERFACE WHOSE SCHEMAS ARE USED UNQUALIFIED BESIDE IT.
    #
    # THE HOLE THIS CLOSES, found 2026-11-18 by `_livesandbox.py` and not by anything here.
    # Everything above asks "is this interface live, and is it identical" -- and for
    # `SwapperUsageV4` the answer to both was YES, which is exactly why it was pinned. What
    # nothing asked is whether STRIPPING it breaks the module shipping in the same transaction.
    #
    # It does, and the rule is narrow. MEASURED, in fourteen lines of REPL:
    #
    #   interface + module in the SAME transaction, `object{PairX}` unqualified  -> resolves
    #   module redeployed ALONE, interface already deployed, unqualified         -> "Cannot
    #                                                                              find module"
    #   module redeployed ALONE, reference qualified `object{IfaceA.PairX}`      -> resolves
    #
    # Every Ouronet file ships `interface + module together`, so the unqualified form has always
    # worked and nothing in the tree had reason to be qualified. A PIN is the first thing that
    # ever separates them -- and the separation is invisible in the source, because the source
    # still has both.
    #
    # WHY THE OBVIOUS PROBE DOES NOT CATCH IT, which is worth more than the check. Sending the
    # emitted file to `/local` returns "Keyset failure" at the FIRST interface declaration: the
    # namespace guard refuses an unsigned caller long before any module body is compiled. That
    # reads like "it got all the way to authorisation", and it was read that way here. A probe
    # that stops early is not a probe that passed.
    stripped_unqualified = []
    for f in round_files(rnd):
        body = io.open(f, encoding="utf8").read()
        for name in re.findall(r'^;; ([A-Za-z0-9_]+): already deployed and unchanged', body, re.M):
            for s in _iface_schemas(name):
                # COMMENTS ARE NOT USES, and in this tree they are where the schema name is most
                # likely to appear: a `;;` block explaining why a binding is deliberately a BARE
                # `object` says `NOT object{DOM|Epoch}` in so many words. Counting that as an
                # unqualified reference failed PureV59 on the one line that exists to document
                # the opposite -- and the fix a reader would reach for, qualifying it, changes a
                # comment and leaves the (non-existent) defect in place. A check whose remedy is
                # a no-op teaches people to route around the check.
                hits = [body[:m.start()].count("\n") + 1
                        for m in re.finditer(r'\{' + re.escape(s) + r'\}', body)
                        if not body[body.rfind("\n", 0, m.start()) + 1:m.start()]
                               .lstrip().startswith((";;", "\\"))]
                if hits:
                    stripped_unqualified.append(
                        (name, s, os.path.basename(f), hits[0], len(hits)))

    fatal_emit, fatal_bump, fatal_stale = [], [], []
    backlog_unpinned, backlog_bump, textdrift, missing = [], [], [], []
    for name, info in sorted(rows.items()):
        if name not in tree:
            continue
        src = info["source"]
        if info["live"]:
            if name in emitted:
                fatal_emit.append((name, emitted[name]))
            elif name not in pins:
                backlog_unpinned.append((name, src))
            # RE-DERIVED FROM THE TREE, not read back from the probe. See the probe comment:
            # the stored verdict describes the tree at probe time and goes stale the moment an
            # interface is edited, which is the only time it matters.
            lh, blk = info.get("live_sig_hash"), tree.get(name, ("",))[0]
            if lh:
                sigs = signatures(blk)
                drift = (hashlib.sha256(json.dumps(sigs).encode()).hexdigest()[:16] != lh)
                delta = len(sigs) - info.get("live_sig_count", len(sigs))
            else:
                drift, delta = (not info.get("signatures_match", True)), None
            if drift:
                (fatal_bump if src in carried else backlog_bump).append((name, src, delta))
            elif not info.get("identical", True):
                textdrift.append((name, info.get("live_bytes"), info.get("repo_bytes")))
        elif name in pins and src in carried:
            fatal_stale.append((name, src))
    missing = sorted(set(tree) - set(rows))

    for n, s, f, line, cnt in stripped_unqualified:
        print(f"  STRIPPED, SCHEMA USED  {n}.{s}  ({os.path.basename(rnd)}/{f}:{line}, "
              f"{cnt} ref(s))")
        print(f"      The pin strips {n} from this transaction, and the module beside it names")
        print(f"      `object{{{s}}}` UNQUALIFIED. That resolves only while the interface is in")
        print(f"      the SAME transaction -- deployed separately it is 'Cannot find module:")
        print(f"      {s}' and the transaction ABORTS. Qualify it in the MODULE body")
        print(f"      (`object{{{n}.{s}}}`); leave the interface's own body unqualified.")
    for n, f in fatal_emit:
        print(f"  EMITTED BUT LIVE  {n}  ({os.path.basename(rnd)}/{f})")
        print(f"      It is ALREADY on chain, and Pact cannot upgrade an interface even to an")
        print(f"      identical body. THIS TRANSACTION WILL ABORT AND DEPLOY NOTHING. Pin it in")
        print(f"      LIVE_INTERFACES in _deploybundle.py and regenerate the round.")
    for n, s, d in fatal_bump:
        print(f"  SIGNATURES DIFFER {n}  ({s}) -- carried by this round"
              + ("" if d is None else f"  [tree {d:+d} member(s) vs live]"))
        print(f"      Live and tree disagree on member signatures: this needs a VERSION BUMP and")
        print(f"      a consumer cascade. Do NOT pin it -- that ships modules against a contract")
        print(f"      the chain does not have.")
    for n, s in fatal_stale:
        print(f"  PINNED, NOT LIVE  {n}  ({s}) -- carried by this round")
        print(f"      The pin strips it as 'already deployed', so it is NEVER SENT, and its")
        print(f"      implementors then fail with 'Cannot find module'.")
    for n in missing:
        print(f"  NOT PROBED        {n} -- declared in the tree, absent from the registry; "
              f"re-run --probe")

    bad = (len(fatal_emit) + len(fatal_bump) + len(fatal_stale) + len(missing)
           + len(stripped_unqualified))

    # TWO READINGS OF THE SAME RED, and the tool will not choose between them for you.
    #
    # When EVERY interface the round emits is already live and nothing else is wrong, there are
    # exactly two explanations and they are opposites:
    #
    #   a] the round SHIPPED, and this is its after-image     -> `--seal` it, and move on
    #   b] the round was cut with the bumps FORGOTTEN         -> it aborts at transaction 01
    #
    # What separates them is not the interfaces -- those look identical in both -- but whether the
    # round's own FUNCTION BODIES are on chain. So print that, per module, and let the reader
    # decide. Guessing here would hide the V26 outage inside the fix for its own after-image.
    if bad and len(fatal_emit) == len(emitted) and bad == len(fatal_emit):
        cov, err = chain_has_round(declares)
        print()
        print("  ALL of this round's interfaces are live, and nothing else is wrong. That has")
        print("  TWO opposite readings, and the interfaces cannot tell them apart:")
        print("     a] the round SHIPPED and this is its after-image")
        print("     b] the round was cut with its version bumps FORGOTTEN, and will abort")
        if err:
            print(f"  No evidence available: {err}")
        else:
            absent = {m: (dep, miss) for m, (dep, miss) in cov.items()
                      if not dep or miss}
            if not absent:
                print(f"  EVIDENCE FOR (a): all {len(cov)} module(s) this round carries are on")
                print( "  chain WITH every name the round's own files declare. Consistent with a")
                print(f"  round that landed. If that is right: python3 REPL/tools/"
                      f"_liveinterfaces.py --seal")
            else:
                print(f"  EVIDENCE FOR (b): {len(absent)} of {len(cov)} module(s) this round")
                print( "  carries are NOT on chain with what the round declares --")
                for m, (dep, miss) in sorted(absent.items())[:6]:
                    what = ("NOT DEPLOYED at all" if not dep else
                            f"missing {len(miss)}: {', '.join(miss[:4])}")
                    print(f"      {m}: {what}")
                print( "  This round has not shipped. Bump the interfaces; do NOT seal it.")

    if bad:
        print(f"live interfaces: {len(fatal_emit)} emitted-but-already-live, {len(fatal_bump)} "
              f"needing a bump, {len(fatal_stale)} stale pin(s), "
              f"{len(stripped_unqualified)} stripped-schema-used-unqualified, "
              f"{len(missing)} unprobed -- in {os.path.basename(rnd)}.")
        return 1
    n_live = sum(1 for v in rows.values() if v["live"])
    if not sealed:
        print(f"live interfaces: clean -- {os.path.basename(rnd)} emits {len(emitted)} "
              f"interface(s), none already on chain ({len(tree)} in tree, {n_live} live, probe "
              f"dated {reg['probed']})")
    if backlog_unpinned or backlog_bump or textdrift:
        print(f"   backlog, not blocking this round: {len(backlog_unpinned)} live interface(s) "
              f"are unpinned in files no round currently ships")
        for n, s, d in backlog_bump:
            print(f"      WILL NEED A BUMP when shipped: {n}  ({s})"
                  + ("" if d is None else f"  [tree {d:+d} member(s) vs live]"))
        for n, lb, rb in textdrift:
            print(f"      comment-only drift: {n} live {lb}B vs tree {rb}B, signatures match")
    return 0


def seal(want=None):
    """Record that a round has SHIPPED -- but only if the chain agrees.

    `want` NAMES THE ROUND, AND IT USED TO BE IGNORED. This took `--seal PureV73` on
    2026-12-20 and sealed **PureV75**, reporting success in PureV75's name. The argument had
    never been read: `seal()` took none and used `active_round()`, the HIGHEST-NUMBERED round,
    on the stated assumption that "ONLY THE HIGHEST-NUMBERED ROUND IS EVER PENDING".

    That assumption held for every round until it didn't. Rounds normally ship in the order they
    are cut, so the named round WAS the highest one and the ignored argument was invisible --
    `_cutround.py`'s own history records `--seal PureV74`, `--seal PureV67` and `--seal PureV56`
    as though the name mattered. PureV73 broke it by being cut on 2026-12-15, left unsent, and
    then shipped AFTER PureV75 was cut. An out-of-order ship is legitimate and the tool could
    not express it.

    The failure is the dangerous shape: it does not error, it seals a DIFFERENT round and says
    so in wording that reads like confirmation of what you asked for. Had PureV75 not genuinely
    been deployed and verifiable, this would have written a false shipping record -- the exact
    "unverified claim about the chain" the docstring below warns caused the V26 outage.

    With no `want` the old behaviour stands, because the documented post-deploy sequence runs a
    bare `--seal` and that is right in the normal case.

    A seal is EVIDENCE, not a declaration. It is refused unless every interface the round emits is
    live in the probe registry AND every module it carries is on chain carrying every name the
    round's own emitted files declare. A round that merely looks finished cannot be sealed, and a
    seal written by hand is the same unverified claim about the chain that caused the V26 outage.

    Run it as the last step of the post-deploy sequence, after `--probe` and
    `_livemodules.py --probe`, which are what give it something to read."""
    if want:
        rnd = os.path.join(ROOT, "Deploy", os.path.basename(want))
        if not os.path.isdir(rnd):
            print(f"seal: no such round folder: Deploy/{os.path.basename(want)}")
            return 1
    else:
        rnd = active_round()
    if rnd is None:
        print("seal: no Deploy/PureV*/ round found.")
        return 1
    name = os.path.basename(rnd)
    sealpath = os.path.join(rnd, SEAL)
    if os.path.exists(sealpath):
        prev = json.load(io.open(sealpath, encoding="utf8"))
        if prev.get("fingerprint") == round_fingerprint(rnd):
            print(f"seal: {name} is already sealed; nothing to do.")
            return 0
        print(f"seal: {name} was sealed on {prev.get('sealed')} but its transactions have since "
              f"CHANGED -- re-verifying against the chain.")
    if not os.path.exists(REGISTRY):
        print("seal: no Deploy/LIVE-INTERFACES.json -- run --probe first.")
        return 1
    reg = json.load(io.open(REGISTRY, encoding="utf8"))
    rows = reg["interfaces"]
    emitted, _carried, declares = round_contents(rnd)

    notlive = sorted(n for n in emitted if not rows.get(n, {}).get("live"))
    cov, err = chain_has_round(declares)
    if err:
        print(f"seal: REFUSED -- {err}")
        return 1
    absent = {m: (dep, miss) for m, (dep, miss) in cov.items() if not dep or miss}

    if notlive or absent:
        print(f"seal: REFUSED -- the chain does not confirm {name} shipped.")
        for n in notlive[:8]:
            print(f"  interface NOT live: {n} ({emitted[n]}) -- this round did not land, or the "
                  f"probe predates it")
        for m, (dep, miss) in sorted(absent.items())[:8]:
            what = ("NOT DEPLOYED at all" if not dep else
                    f"missing {len(miss)} declared name(s): {', '.join(miss[:4])}")
            print(f"  module {m}: {what}")
        print("  Re-run --probe and _livemodules.py --probe if the deploy has only just landed.")
        return 1

    payload = {
        "note": ("This round reached mainnet. Written by REPL/tools/_liveinterfaces.py --seal "
                 "ONLY after the chain confirmed every interface below is live and every module "
                 "carries every name this round's files declare. `--check` skips a sealed round: "
                 "after a deploy its interfaces are all live, which is indistinguishable from a "
                 "round whose bumps were forgotten, so the tool requires this deliberate record "
                 "rather than inferring one."),
        "round": name,
        "sealed": time.strftime("%Y-%m-%d"),
        "interface_probe": reg.get("probed"),
        "interfaces": len(emitted),
        "modules": len(declares),
        "fingerprint": round_fingerprint(rnd),
        "emitted": sorted(emitted),
        "carried_modules": sorted(declares),
    }
    with io.open(sealpath, "w", encoding="utf8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    print(f"seal: {name} SEALED as shipped -- {len(emitted)} interface(s) confirmed live, "
          f"{len(declares)} module(s) confirmed on chain with every declared name.")
    print(f"      wrote {os.path.relpath(sealpath, ROOT)} (commit it)")
    return 0


if __name__ == "__main__":
    if "--probe" in sys.argv:
        sys.exit(probe())
    if "--check" in sys.argv:
        sys.exit(check())
    if "--seal" in sys.argv:
        # READ THE ARGUMENT. It was accepted and discarded until 2026-12-20 -- see seal().
        _i = sys.argv.index("--seal") + 1
        _w = sys.argv[_i] if _i < len(sys.argv) and not sys.argv[_i].startswith("-") else None
        sys.exit(seal(_w))
    print(__doc__)
