#!/usr/bin/env python3
"""_livesandbox.py -- build a VIRTUAL CHAIN from live state, then replay a round on top of it.

    python3 REPL/tools/_livesandbox.py --round Deploy/PureV13
    python3 REPL/tools/_livesandbox.py --round Deploy/PureV13 --progress   (emit @@PROGRESS lines)
    python3 REPL/tools/_livesandbox.py --chain spec.json --maxrows 0        (capture EVERY row)

`--maxrows N` caps the per-table row capture (default 2,000; `0` = no cap). The virtual chain is
seeded with the WHOLE live database by default -- every table of every module, in every namespace
-- because the caller cannot enumerate the rows its own entrypoints will touch. See S7.

Implements OuronetInformational/SPEC-round-simulator.md S1+S2. Replaces `_chaintxsim.py`'s
git-worktree bootstrap, which is the architectural defect that cost 2026-10-24:

    owner: "The practice copy has to be built from live chain data, not from my git commit ...
            what's live is what matters for the simulation, not what my git head has or hasn't,
            which might not be actual."

WHY THE OLD ONE WAS WRONG. It created a `git worktree` at HEAD and patched live content into only
the files a round "touched". That assumes HEAD is what is deployed. In this repo commits LAG
deploys -- HEAD still declared `IgnisCollectorV3` while the chain ran V4 -- so the sandbox was a
hybrid of two eras and failed on its own seams. Those failures looked exactly like defects in the
round being tested, and were diagnosed as such three separate times before anyone checked the
bootstrap. Nothing here reads git.

HOW ORDER IS RECOVERED, since the chain does not hand it back. `list-modules` returns names, not
a load order, and a Pact source cannot load before the modules it references. So the order is
DERIVED: each fetched source is scanned for the INTERFACES it depends on (`implements X`,
`module{X}`, `object{X.Schema}`) and the set is topologically sorted. Qualified `Other.fn` calls
are deliberately NOT edges -- see deps_of(); counting them produced a 370-way false cycle on the
first attempt, because every module dot-mentions its neighbours somewhere.
A cycle is reported rather than guessed at -- this graph cannot have one, so a cycle means the
scan is wrong and silently picking an order would hide that.

WHAT IS DELIBERATELY NOT HERE. No `NEW_TO_OLD` map, no `--base-commit`, no hardcoded namespace.
Every one of those is a cached belief about chain state, and each had already gone stale by the
time it mattered. The chain is asked instead.
"""
import io, os, re, sys, glob, json, time, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
if not os.path.isdir(os.path.join(ROOT, "REPL")):
    ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOLS = os.path.join(ROOT, "REPL", "tools")
SRC_CACHE = os.path.join(ROOT, "Deploy", ".live-source-cache.json")

PROGRESS = "--progress" in sys.argv


def node_arg():
    """`--node URL` -- the Pact `/local` endpoint every chain READ goes to.

    ──────────────────────────────────────────────────────────────────────────────────────────
    WHY THIS EXISTS, AND WHY IT IS AN ARGUMENT RATHER THAN AN ENVIRONMENT VARIABLE
    ──────────────────────────────────────────────────────────────────────────────────────────
    Owner, 2026-12-19: *"any simulator for that matter, must follow the exact node the UI is set
    up to use. through that toggle. if the toggle is over homunculus, everything has to be over
    homunculus, logic."* Correct, and it was not true of this tool: OuronetUI routes every read
    and every send through one resolver (`src/lib/homunculus.ts`, enforced by a test), but this
    simulator is not a browser fetch -- the app POSTs to its own backend, which SPAWNS this
    script. A separate process never sees the browser's network selector, so it silently built
    its virtual chain from mainnet while the user was pointed at homunculus. A simulator reading
    a different chain than the one it is about to advise on is the "two instruments disagreeing"
    defect this whole feature exists to remove.

    AN ARGUMENT, NOT AN ENV VAR, DELIBERATELY. `_registry.py`'s `NODE` is imported by every
    live-probe tool in the repo -- `_registrylive.py --record`, `_liveinterfaces.py --probe`,
    `_livemodules.py --diff`, `_tableevidence.py --probe` -- and those write EVIDENCE the gate
    trusts. If the default became ambient, one stray variable could record homunculus state into
    an artefact labelled mainnet, and nothing downstream could tell. So: explicit, per
    invocation, mainnet default untouched, and the override is applied to this process only.

    Returns None when absent, so every existing caller is unchanged."""
    if "--node" in sys.argv:
        i = sys.argv.index("--node") + 1
        if i < len(sys.argv) and sys.argv[i].startswith("http"):
            return normalise_node(sys.argv[i])
        sys.exit("--node needs an http(s) Pact URL")
    return None


def normalise_node(url):
    """Accept a Pact BASE url or a full `/local` endpoint, and return the endpoint.

    THIS IS A FIX FOR A REGRESSION I SHIPPED, 2026-12-19, and the shape of it is worth keeping.
    OuronetUI's resolver returns a BASE — `…/chain/0/pact` — because every call site in the app
    appends its own verb (`/api/v1/local`, `/api/v1/send`). These tools' own `NODE` constants
    are the FULL endpoint. Wiring the two together without reconciling that produced a POST to
    the base url and the only symptom the operator saw was

        urllib.error.HTTPError: HTTP Error 404: Not Found

    — a Python traceback in a pool wizard, naming nothing about nodes or URLs.

    NORMALISED HERE RATHER THAN IN THE CLIENT, so both shapes keep working: an operator running
    this by hand pastes the full endpoint they already have, and the app sends the base its own
    resolver produces. One of them being reshaped to suit the other would break the other.

    THE QUERY PARAMETERS ARE PART OF THE CONTRACT. `_registry.NODE` carries
    `signatureVerification=false&preflight=false` because every read here is UNSIGNED; without
    them a node may refuse. They are added only when the caller supplied none, so an explicit
    choice is never overridden."""
    u = url.rstrip("/")
    if "/api/v1/" not in u:
        u += "/api/v1/local"
    if "?" not in u:
        u += "?signatureVerification=false&preflight=false"
    return u


def workdir_arg():
    """`--workdir DIR` -- where the virtual chain and the replay script are written.

    Exists for the multi-tenant case: see the note at its use site. Returns None when absent so
    the single-operator default is unchanged."""
    if "--workdir" in sys.argv:
        i = sys.argv.index("--workdir") + 1
        if i < len(sys.argv):
            return os.path.abspath(sys.argv[i])
        sys.exit("_livesandbox: --workdir needs a directory")
    return None


def _imp(name, path):
    sp = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(sp)
    sys.modules[name] = m
    sp.loader.exec_module(m)
    return m


def progress(phase, done, total, label=""):
    """SPEC S2 -- one JSON object per line, flushed, so a UI can render a real bar.

    Additive: the human-readable prints stay exactly as they were, because the terminal output is
    still what a person reads. A run that takes minutes and says nothing is indistinguishable
    from a hang, and the operator cannot tell whether to wait or kill it."""
    if PROGRESS:
        sys.stdout.write("@@PROGRESS " + json.dumps(
            {"phase": phase, "done": done, "total": total, "label": label}) + "\n")
        sys.stdout.flush()


STOA_NS_INIT = os.path.join(ROOT, "00_StoaSandbox", "stoa-env", "init-phase-01-ns.repl")


def sandbox_signer():
    """The pubkey the Stoa sandbox signs namespace operations with.

    READ FROM THE TREE, NOT HARDCODED, and not from the chain either -- this is the sandbox
    ENVIRONMENT's key, the same split as loading Stage00 rather than reimplementing it. Copying
    the literal here would be a third copy of a value that already exists in two places.

    WHY IT MATTERS THAT THIS IS THE *SAME* KEY THE PLACEHOLDER KEYSETS USE. The first attempt
    invented a separate `"sandbox"` key and signed with that, which REPLACED the environment's
    signature set -- `env-sigs` overwrites, it does not append. Every interface in the chain then
    failed its namespace guard ("Keyset failure (keys-any): [10b99804..., 1a4e15d3...]") and the
    heal loop dutifully excluded 28 interfaces as "broken on chain". They were not broken; they
    were unsigned. Using one key for both the namespace guard and the placeholder admin keysets
    removes the possibility of that conflict instead of balancing two signature sets."""
    try:
        txt = open(STOA_NS_INIT, encoding="utf-8").read()
        m = re.search(r'\(env-sigs\s*\[\s*\{\s*"key"\s*:\s*"([0-9a-f]{64})"', txt)
        if m:
            return m.group(1)
    except OSError:
        pass
    sys.exit(f"cannot read the sandbox signer key from {STOA_NS_INIT}")


def round_namespace(round_dir):
    """SPEC S1.1 -- the namespace comes FROM THE ROUND, never from a constant.

    A deploy file opens with `(namespace "x")`; that is the namespace the round targets, so it is
    the one whose live surface the sandbox must be built from. Hardcoding it makes this tool
    silently wrong for any round aimed elsewhere."""
    for p in sorted(glob.glob(os.path.join(round_dir, "*.pact"))):
        m = re.search(r'^\(namespace\s+"([^"]+)"\)', open(p, encoding="utf-8", errors="ignore").read(), re.M)
        if m:
            return m.group(1)
    sys.exit(f"no (namespace \"...\") found in any file under {round_dir} -- cannot target a chain")


def enumerate_live(ns, rpc):
    r = rpc("(list-modules)")
    if not isinstance(r, list):
        sys.exit(f"list-modules did not return a list: {str(r)[:200]}")
    pre = ns + "."
    return sorted({n[len(pre):] for n in map(str, r) if str(n).startswith(pre)})


def fetch_sources(ns, names, rpc):
    """-> {name: source}. Hash-keyed cache: a Pact module hash changes on ANY redeploy, so an
    unchanged hash means byte-identical source and a cache hit is exact, not a guess."""
    cache = {}
    if os.path.exists(SRC_CACHE):
        try:
            cache = json.load(open(SRC_CACHE, encoding="utf-8"))
        except (OSError, ValueError):
            cache = {}
    out, fetched, hits = {}, 0, 0
    total = len(names)
    for i, n in enumerate(names, 1):
        r = rpc(f'(describe-module "{ns}.{n}")')
        if not (r and r.get("code")):
            progress("fetch", i, total, f"{n} (absent)")
            continue
        h = r.get("hash")
        key = f"{n}@{h}" if h else None
        if key and key in cache:
            out[n] = cache[key]; hits += 1
        else:
            out[n] = r["code"]; fetched += 1
            if key:
                cache[key] = r["code"]
        progress("fetch", i, total, f"{n} ({hits} cached)")
    # ATOMIC, because this file is shared by every run on the box while `out_dir` is not. A
    # plain `open(...,"w")` truncates first, so a concurrent reader can observe an empty or
    # half-written file and a crash mid-dump leaves one permanently. The cache is keyed by module
    # HASH, so entries never conflict in meaning -- last-writer-wins costs at most a re-fetch,
    # whereas a truncated file costs every future run its cache.
    try:
        tmp = f"{SRC_CACHE}.{os.getpid()}.tmp"
        with open(tmp, "w", encoding="utf-8") as fh:
            json.dump(cache, fh)
        os.replace(tmp, SRC_CACHE)
    except OSError:
        pass
    return out, fetched, hits


DECL_RE = re.compile(r'^\((?:module|interface)\s+([\w|-]+)', re.M)
DEP_PATTERNS = (
    re.compile(r'\(implements\s+([\w|-]+)\)'),
    re.compile(r'module\{([\w|-]+)\}'),
    re.compile(r'object\{([\w|-]+)\.'),
)


QUALIFIED_RE = re.compile(r'(?<![\w|.\-])([A-Za-z][\w|-]*)\.[A-Za-z]')


# A NAME IN ANOTHER NAMESPACE -- `(implements stoa-ns.StoaAccountReaderV1)`,
# `module{stoa-ns.fungible-v1}`. DEP_PATTERNS cannot see these: their character class is
# `[\w|-]`, which does not include the dot, so a cross-namespace dependency matched NOTHING and
# was silently absent from the closure.
FOREIGN_RE = re.compile(r'(?:\(implements\s+|module\{|object\{)([a-z][\w-]*)\.([\w|-]+)')

# AND A QUALIFIED CROSS-NAMESPACE CALL -- `(stoa-ns.UNITY.UR_Something ...)`. THREE dotted
# segments, which is what distinguishes it from the in-namespace `AQP-SCORE.URCi_...` form that
# QUALIFIED_RE already handles. Found 2026-11-24 after FOREIGN_RE alone got DALOS loading and the
# replay moved on to `Module stoa-ns has no such member: UNITY` -- live TFT calls stoa-ns.UNITY
# directly, and a direct call is a load-order edge exactly as it is within a namespace. Run over
# strip_noise()d source, so prose that dot-mentions a neighbour is not an edge.
FOREIGN_CALL_RE = re.compile(r'(?<![\w|.\-])([a-z][\w-]*)\.([A-Za-z][\w|-]*)\.[A-Za-z]')


# AND A FOREIGN MODULE IN MODREF *BINDING* POSITION:
#
#     (ref-P|UNITY:module{stoa-ns.StoaPolicyV1} stoa-ns.UNITY)
#
# TWO segments and no trailing member, so neither of the patterns above sees it -- the interface
# is caught by FOREIGN_RE and the module it binds is not. deps_of() records the same lesson for
# the in-namespace case ("a modref decouples the SHAPE, not the binding"); this is that lesson
# one namespace over, and it is what live TFT and LIQUID do.
FOREIGN_BIND_RE = re.compile(r'module\{[\w|.\-]+\}\s+([a-z][\w-]*)\.([\w|-]+)\)')


def strip_noise(src):
    """Source with `;` comments and double-quoted strings removed. A SCANNER, NOT A REGEX.

    THIS IS WHAT MAKES QUALIFIED-CALL EDGES SAFE. The first version of deps_of() counted every
    `Other.fn` mention and produced a 370-way false cycle -- because modules dot-mention their
    neighbours constantly in @doc strings and section comments ("Executes via
    TS02-C3.AQP-SCR|C_RotateScoreOwnership." is PROSE, not a dependency).

    A regex was tried first and WAS NOT GOOD ENOUGH, in a way worth recording: this repo's
    @doc convention uses Pact string continuation --

        @doc "first clause \\
             \\ second clause mentioning AQP-POOL.something"

    -- and `"(?:[^"\\\\]|\\\\.)*"` mis-paired the quotes across those continuations, leaving
    prose behind as if it were code. That manufactured a single false `AQP-ANK -> AQP-POOL`
    edge, which was enough to turn the graph cyclic and send the whole design toward
    "cycles are inherent in live state". They are not; the scan was wrong. Character-level
    scanning has no pairing to get wrong."""
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c == ';':                                   # comment -> end of line
            j = src.find('\n', i)
            i = n if j < 0 else j
        elif c == '"':                                 # string -> collapse to ""
            out.append('""')
            i += 1
            while i < n:
                if src[i] == '\\':
                    i += 2                             # escape: skip the escaped char
                elif src[i] == '"':
                    i += 1
                    break
                else:
                    i += 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def modref_bindings(src):
    """-> {local-ref-name: ACTUAL module name} for every modref bound in this source.

    THE LOCAL NAME IS NOT THE MODULE NAME, and assuming it is was the first version's bug:

        (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesVn} AQP-FVT)
        (ref-DSA:module{DsaVn}                              AQP-DSA)

    `ref-FVT::XYZ` is a call into `AQP-FVT`, not into a module called `FVT` -- and there is no
    module called `FVT`, so an unresolved edge looks exactly like a module missing from the
    chain. Resolved from the binding, never guessed from the name.

    THE `Vn` IS DELIBERATE AND MUST STAY. These were written with the real live versions (V14
    and V10) and `_ifacecascade.py --generators` flagged the first one the day the tree reached
    V15, correctly: it cannot tell prose from an EMIT, and a generator that emits a superseded
    modref regenerates its artefact back to the old name. The interface VERSION is incidental to
    the point being made here -- the local ref name differs from the bound module name -- so the
    honest fix is to stop quoting a version at all rather than to register an exemption. That
    registry exists and already carries eleven docstring entries; its own header says it is
    'supposed to be short enough to read', and an entry that has to be re-reasoned at every
    interface bump is the kind that stops being read."""
    return {m.group(1): m.group(3) for m in re.finditer(
        r"\(ref-([\w|.\-]+)\s*:\s*module\{([\w|.\-]+)\}\s+([\w|.\-]+)\)", src)}


def defs_of(src):
    """-> {name: body} for every `defun` / `defcap` / `defpact` in this source.

    Bodies are taken by walking to the matching close paren, not by regex: a body contains
    `object{X.Y}` and `[integer]`, both of which carry brackets a lazy match mangles."""
    out = {}
    for m in re.finditer(r"\((?:defun|defcap|defpact)\s+([\w|.\-]+)", src):
        i, depth, j = m.start(), 0, m.start()
        while j < len(src):
            if src[j] == "(":
                depth += 1
            elif src[j] == ")":
                depth -= 1
                if depth == 0:
                    break
            j += 1
        out[m.group(1)] = src[i:j + 1]
    return out


def callgraph_modules(seeds, sources, budget=20_000):
    """-> (modules touched, functions traced, unresolved refs) from (module, function) seeds.

    WHAT A SIMULATED FUNCTION ACTUALLY TOUCHES, which is a DIFFERENT QUESTION from what must be
    loaded first, and the tool only ever answered the second one. Owner, 2026-12-19:

        "for each function ... see what `::` calls it has, trace the `::` calls to each module,
         and for each function dig deeper until every `::` is resolved. that gives you the list
         of modules that are needed for each function."

    Two edge kinds, and MISSING THE SECOND MAKES THE FIRST USELESS:

      (a) `ref-X::fn`  -- a cross-module dispatch, resolved through `modref_bindings`.
      (b) a call to a function IN THE SAME MODULE. `TS01-C3.SWP|C_IssueStandard` contains NO `::`
          at all -- its whole body is `(SWP|C_IssueStable patron executor ... -1.0 p)`. Following
          only `::` reported that the chain's main entrypoint touches ONE module, which is how
          the first version of this measured 1 module where the answer is 16.

    WHY IT IS WORTH HAVING ON TOP OF `deps_of`. The load-order closure follows interfaces, so it
    finds what must COMPILE; it does not find what a `C_` DISPATCHES INTO at runtime. Measured on
    `SWP|C_IssueStandard`: the call graph reaches `coin`, `stoa-ns.UNITY`, `OUROBOROS`, `ELITE`
    and `LIQUID`, none of which the load closure needs. Those used to be discovered the expensive
    way -- by the replay failing with `Cannot find module` and the heal loop adding them one
    round-trip at a time. Resolving them up front turns N extra replays into none.

    IT IS AN OVER-APPROXIMATION, DELIBERATELY. Edge (b) matches any token that names a function
    in the same module, so a name appearing in a `let` binding counts as a call. Measured, it
    visits 26% and 17% of the functions in the modules it reaches -- selective, but a SUPERSET of
    the true call set. For deciding what to load that is the safe direction: an extra module costs
    a fetch, a missing one costs a failed run.

    `budget` bounds the walk. A cycle cannot occur (`seen` is checked), but a pathological source
    should degrade to "load more" rather than hang."""
    seen, mods, unresolved = set(), set(), set()
    cache = {}
    frontier = list(seeds)
    while frontier and len(seen) < budget:
        mod, fn = frontier.pop()
        if (mod, fn) in seen:
            continue
        seen.add((mod, fn))
        mods.add(mod)
        if mod not in cache:
            bare = strip_noise(sources.get(mod, ""))
            cache[mod] = (defs_of(bare), modref_bindings(bare))
        defs, binds = cache[mod]
        body = defs.get(fn)
        if body is None:
            # Not a function of this module: an interface-only name, or a module not fetched.
            # Reported through `mods` anyway -- the MODULE is still touched.
            continue
        for m in re.finditer(r"ref-([\w|.\-]+)::([\w|.\-]+)", body):
            tgt = binds.get(m.group(1))
            if tgt is None:
                unresolved.add(m.group(1))
                continue
            if (tgt, m.group(2)) not in seen:
                frontier.append((tgt, m.group(2)))
        for m in re.finditer(r"[(\s]([\w|.\-]+)", body):
            nm = m.group(1)
            if nm in defs and (mod, nm) not in seen:
                frontier.append((mod, nm))
    return mods, seen, unresolved


def deps_of(src, universe, interfaces):
    """Names that must be loaded BEFORE this source.

    ONLY INTERFACE DEPENDENCIES, and that is the whole trick. Ouronet reaches across modules
    through MODREFS -- `(ref-X:module{SomeIfaceV3} X)` -- precisely so a module depends on the
    INTERFACE's shape, not on the other module being loaded first. So `implements`, `module{I}`
    and `object{I.Schema}` are real load-order edges; a qualified `Other.fn` call is not, and
    treating it as one is what produced a 370-way "cycle" on the first attempt: every module
    dot-mentions its neighbours somewhere, so everything depended on everything.

    Interfaces cannot reference modules, so this graph is acyclic by construction."""
    found = set()
    for pat in DEP_PATTERNS:
        found |= set(pat.findall(src))
    ifaces_needed = {d for d in found if d in universe and d in interfaces}

    # AND THE MODULE EACH MODREF BINDS. Corrected 2026-10-24 by the replay itself:
    # `BRD.pact:364: Cannot find module: ouronet-ns.DALOS` on the line
    #     (ref-DALOS:module{OuronetDalosV3} DALOS)   <- V3, and it must stay V3: this is a
    #                                                      VERBATIM quote of a 2026-10-24 source
    #                                                      line, not a live reference. A blanket
    #                                                      V3->V4 rename falsified it (and broke
    #                                                      `_livesandbox_test.py`'s fixture).
    # A modref names an interface as the TYPE and a concrete module as the VALUE, and Pact needs
    # BOTH loaded -- the interface for the shape, the module because it is being bound. The first
    # version here took only the interface, on the theory that modrefs decouple load order. They
    # decouple the SHAPE, not the binding.
    #
    # Narrow on purpose: only the name in binding position, never every `Other.fn` mention. That
    # wider scan is what produced a 370-way false cycle, because modules dot-mention each other
    # inside doc strings and comments.
    bound = set(re.findall(r'module\{[\w|-]+\}\s+([\w|-]+)\)', src))
    mods_needed = {d for d in bound if d in universe and d not in interfaces}

    # AND DIRECT QUALIFIED CALLS -- `(AQP-SCORE.URCi_RotateOwnership score-id)`.
    #
    # Corrected 2026-10-24 by the replay, again, and this one was diagnosed WRONG first. Live
    # AQP-INFO makes that call and the sort placed it at index 104 with AQP-SCORE at 107, so the
    # load failed with "Module AQP-SCORE has no such member: URCi_RotateOwnership" -- which reads
    # exactly like a module missing a function. It is not: live AQP-SCORE defines it. The member
    # was absent only because the module had not been loaded YET.
    #
    # The first fix attempt accepted that message at face value and excluded 14 "modules broken
    # on chain", every one of which was fine. CHECK THE CLAIM BEFORE REPORTING IT: grepping the
    # fetched source for the supposedly-missing member took one command and refuted the whole
    # diagnosis.
    #
    # The docstring's reason for excluding these edges was sound but the remedy was too broad.
    # Modrefs decouple the SHAPE; a qualified call needs the module itself, so it IS an edge.
    # strip_noise() is what makes it usable -- the false cycle came from prose, not from code.
    qualified = {d for d in QUALIFIED_RE.findall(strip_noise(src))
                 if d in universe and d not in interfaces}
    return ifaces_needed | mods_needed | qualified


def foreign_refs(src):
    """Every (namespace, name) this source reaches for outside its own namespace."""
    clean = strip_noise(src)
    return (set(FOREIGN_RE.findall(clean)) | set(FOREIGN_CALL_RE.findall(clean))
            | set(FOREIGN_BIND_RE.findall(clean)))


def sandbox_declares():
    """Every interface and module the Stage00 sandbox ALREADY deploys -> set of bare names.

    READ FROM THE TREE, like sandbox_signer(), and for the same reason: this is the sandbox
    ENVIRONMENT, and the environment is the tree's while every deployed module is the chain's.

    IT IS NEEDED BECAUSE INTERFACES CANNOT BE REDEPLOYED. `stoa-ns.fungible-v1` is live on chain
    AND loaded by `00_StoaSandbox`, so fetching it from the chain and loading it again aborts the
    whole sandbox on interface immutability -- the opposite of the gap this is here to close."""
    # ── FOLLOW WHAT STAGE00 LOADS, DO NOT GLOB WHERE IT LIVES ────────────────────────────────
    #
    # CORRECTED 2026-12-18. This globbed `00_StoaSandbox/**/*.pact` and asked which modules those
    # files declare. That answers "what .pact sits in this directory", which is NOT the question:
    # Stage00's own `init-phase-02-stoa-ns.repl` loads
    #
    #     (load "../../0_Stoa/unity/0_Interfaces/06_StoaChainIdsV1.pact")
    #
    # -- a file OUTSIDE the globbed tree. So `StoaChainIdsV1` was reported as not provided by the
    # sandbox, fetched from the chain, and loaded a second time, which aborts the entire run on
    # `Interface cannot be upgraded: stoa-ns.StoaChainIdsV1` before a single transaction replays.
    # The tool's own foreign-namespace line said "13 already provided by Stage00" while being
    # wrong about the fourteenth, so the failure read as chain breakage.
    #
    # This is the hardcoded-root-list failure CLAUDE.md already records twice (`_bandplan`'s Talos
    # blindness, `_executorplan`'s citizen directory), one directory over: a list of WHERE cannot
    # report its own incompleteness. The fix is to read WHAT IS LOADED -- walk the Stage00 `.repl`
    # files' own `(load ...)` directives, resolve them relative to the loading file, and scan
    # those. A source Stage00 loads from anywhere in the tree is then found by construction.
    out, seen = set(), set()

    def scan(path):
        path = os.path.normpath(path)
        if path in seen:
            return
        seen.add(path)
        try:
            txt = open(path, encoding="utf-8", errors="ignore").read()
        except OSError:
            return
        if path.endswith(".pact"):
            out.update(re.findall(r'^\((?:module|interface)\s+([\w|-]+)', txt, re.M))
            return
        # A `.repl` may load further `.repl`s as well as `.pact`s -- phased genesis does exactly
        # that -- so this recurses rather than reading one level.
        here = os.path.dirname(path)
        for rel in re.findall(r'\(load\s+"([^"]+)"', txt):
            scan(os.path.join(here, rel))

    for q in glob.glob(os.path.join(ROOT, "00_StoaSandbox", "**", "*.repl"), recursive=True):
        scan(q)
    # The directory's own `.pact` files too -- a source present but not loaded by any phase is
    # still not something to fetch from the chain and stack a second copy of.
    for q in glob.glob(os.path.join(ROOT, "00_StoaSandbox", "**", "*.pact"), recursive=True):
        scan(q)
    return out


def local_refs(src, universe):
    """Names IN THE SAME NAMESPACE this source needs loaded first, restricted to `universe`.

    Separate from deps_of() because that one is written for the round's namespace and takes the
    interface set as an argument; here the universe is a foreign namespace's live surface and the
    distinction between its interfaces and its modules does not change the answer -- everything
    named has to be loaded before the namer either way."""
    clean = strip_noise(src)
    found = set()
    for pat in DEP_PATTERNS:
        found |= set(pat.findall(src))
    found |= set(re.findall(r'module\{[\w|-]+\}\s+([\w|-]+)\)', src))
    found |= set(QUALIFIED_RE.findall(clean))
    return {d for d in found if d in universe}


def foreign_closure(sources, ns, have, rpc):
    """-> {foreign-ns: {name: source}} for every OTHER namespace this chain reaches into.

    WHY THIS EXISTS, measured 2026-11-24 on PureV38. Live `DALOS` says
    `(implements stoa-ns.StoaAccountReaderV1)` -- an interface the UNITY round deployed into
    `stoa-ns` two days earlier and which `00_StoaSandbox`'s phased genesis therefore does not
    carry. The sandbox enumerated ONE namespace, so that interface was simply not there, DALOS
    would not load, and the heal loop did what it is built to do: dropped it as "broken on chain",
    then dropped BRD, IGNIS, DPTF, DPDC and twenty more as its dependents fell over in turn --
    and reported all of them as PRE-EXISTING CHAIN BREAKAGE. Every one was fine. The round then
    failed at `01_deploy.pact` on `Cannot find module: ouronet-ns.DPTF`, which is three removes
    from the cause.

    That is the precise failure this file was written to end, reappearing one namespace over: a
    gap in the SANDBOX reported as a defect in the chain. The remedy is the same as everywhere
    else here -- ASK THE CHAIN -- so the foreign namespace is enumerated and fetched exactly like
    the round's own, transitively, minus whatever Stage00 already deploys.

    THE TRANSITIVE WALK MUST FOLLOW *UNQUALIFIED* NAMES TOO, and that took three passes to get
    right. A stoa-ns module names its own namespace's interfaces bare -- live `UNITY` says
    `(implements UnityMakerV1)`, not `stoa-ns.UnityMakerV1` -- so following only the CROSS-
    namespace spellings fetched UNITY and stopped, and the chain failed on
    `Cannot find module: stoa-ns.UnityMakerV1`. Inside a foreign namespace the references look
    exactly like local ones, because they ARE local ones; it is only the way in that is qualified.

    The foreign surface is enumerated ONCE (`list-modules`) and every candidate is filtered
    against it, so a prefix that merely looked like a namespace costs nothing and a prose
    mention that survived strip_noise() cannot invent a fetch.

    `have` is the set of names the sandbox already provides; see sandbox_declares() for why
    loading one of those again is worse than not loading it at all."""
    wanted = {}
    for src in sources.values():
        for fns, nm in foreign_refs(src):
            if fns != ns:
                wanted.setdefault(fns, set()).add(nm)
    out = {}
    for fns, names in sorted(wanted.items()):
        try:
            surface = set(enumerate_live(fns, rpc))
        except SystemExit:
            continue
        if not surface:
            continue
        got, frontier, seen = {}, sorted(names & surface), set(names & surface)
        while frontier:
            nm = frontier.pop()
            if nm in have or nm in got:
                continue
            r = rpc(f'(describe-module "{fns}.{nm}")')
            if not (r and r.get("code")):
                continue
            got[nm] = r["code"]
            nxt = {n2 for f2, n2 in foreign_refs(r["code"]) if f2 == fns}
            nxt |= local_refs(r["code"], surface)
            for nm2 in nxt - seen:
                seen.add(nm2); frontier.append(nm2)
        if got:
            out[fns] = got
    return out


def foreign_toposort(got, fns):
    """Load order WITHIN a foreign namespace.

    toposort() cannot do this job: its dep scan reads `(implements Foo)` and live stoa-ns sources
    write `(implements stoa-ns.UnityMakerV1)` -- FULLY QUALIFIED, even for an interface in their
    own namespace. The dot is outside DEP_PATTERNS' character class, so EVERY edge inside the
    foreign namespace was invisible and the order fell back to alphabetical: UNITY first,
    `UnityMakerV1` 3,500 lines later, and `Cannot find module:  stoa-ns.UnityMakerV1` on a module
    that had been fetched correctly and merely placed wrong.

    Both spellings are followed here, which is the only reason this is a separate function rather
    than an argument to the existing one."""
    deps = {}
    for n, src in got.items():
        d = local_refs(src, set(got))
        d |= {n2 for f2, n2 in foreign_refs(src) if f2 == fns and n2 in got}
        deps[n] = d - {n}
    out, done = [], set()
    while len(out) < len(got):
        ready = sorted(n for n in got if n not in done and deps[n] <= done)
        if not ready:
            stuck = sorted(n for n in got if n not in done)
            sys.exit(f"dependency cycle in namespace {fns} among: " + ", ".join(stuck[:12]))
        for n in ready:
            out.append(n); done.add(n)
    return out


def write_chain(cat_path, order, sources):
    """Concatenate every live source in dependency order into ONE file, and return the line spans.

    ONE CONCATENATED FILE, NOT N SEPARATE LOADS. These modules were DEPLOYED with their interface
    and module in the same transaction, and live sources rely on that: `SWPT` says
    `object{RawGraphNode}` unqualified for a schema that lives in `SwapTracerV4`. Loading the two
    as separate files -- even in the correct order -- leaves the module unable to resolve it
    ("Cannot find module: ouronet-ns.RawGraphNode"), because the unqualified form resolves only
    within the declaring scope. So the sandbox reproduces the deploy SHAPE, which is also closer
    to what actually happened on chain.

    THE SPANS ARE THE POINT. Pact reports a load failure as `_chain.pact:54235:109`, and a line
    number in a 60,000-line concatenation names no module to a human. Recording which range of
    lines each source occupies turns that back into "live module AQP-SCORE is broken", which is
    the difference between a diagnosis and a dead end."""
    spans, parts, line = [], [], 1
    for n in order:
        chunk = f"\n;; ===== {n} =====\n{sources[n]}\n"
        nl = chunk.count("\n")
        spans.append((line, line + nl, n))
        line += nl
        parts.append(chunk)

    # AND THEN CREATE THE TABLES, because code is not all the chain has.
    #
    # `describe-module` returns the source AS DEPLOYED, and what was deployed was an UPGRADE --
    # whose `create-table` forms were stripped, since `create-table` aborts when the table
    # already exists. So every live source here declares its `deftable`s and creates none of
    # them. On chain that is right: the tables were created by a genesis deploy months ago and
    # have held rows ever since. In a blank sandbox it means the tables simply do not exist, and
    # the first function that touches storage dies with
    #
    #     Error during database operation: Table ouronet-ns.RPS_FVT|T|RPS|Global not found
    #
    # which is the sandbox being incomplete, not the round being wrong. The round's own MANUAL
    # backfill step is exactly the kind of thing that hits this, because a backfill's whole job
    # is to walk existing rows.
    #
    # So the declarations are read back out of the live sources and created explicitly. The
    # tables come up EMPTY, and that is the honest limit of this tool: it proves the round loads
    # and its migrations execute, not that they transform real rows correctly. Row-level
    # behaviour is what the REPL suites are for, and they have fixtures.
    tables = []
    for n in order:
        if re.search(r'^\(interface\s', sources[n], re.M):
            continue
        for t in re.findall(r'^\s*\(deftable\s+([\w|.\-]+)', strip_noise(sources[n]), re.M):
            tables.append((n, t.split(":")[0]))
    if tables:
        parts.append("\n;; ===== tables (declared by the live sources, created here) =====\n")
        for mod, tbl in tables:
            parts.append(f"(create-table {mod}.{tbl})\n")

    with open(cat_path, "w", encoding="utf-8") as fh:
        fh.write("".join(parts))
    return spans


ORIGIN_RE = re.compile(r'^(\S+\.pact):(\d+):(\d+): (.+)$', re.M)


def error_origin(combined):
    """-> (path, lineno, message) of where the failure ACTUALLY happened, or None.

    THE DISTINCTION THIS DRAWS IS THE WHOLE REASON IT EXISTS. A Pact failure prints the origin
    first and then a stack of `at(...)` frames, and those frames name the files of every function
    on the way in:

        .../PureV13/04_deploy.pact:325:16: Error during database operation: Table ... not found
          at(ouronet-ns.RPS.AA_MigrateMinInject...):.../PureV13/05_backfill.pact:71:0-71:36

    A plain search for `_chain.pact:\\d+` anywhere in that output matches the FRAMES as readily as
    the origin -- so a failure in the round's own file, passing through a live module, looked like
    a broken live module. The heal loop then excluded it, which moved the failure one frame along,
    and excluded that one too: twenty-odd modules "broken on chain" from a single round-level
    error, DALOS first. Matching only the origin line makes that impossible."""
    hits = ORIGIN_RE.findall(combined)
    if not hits:
        return None
    p, ln, _col, msg = hits[-1]
    return p, int(ln), msg


def module_at_line(spans, lineno):
    for a, b, n in spans:
        if a <= lineno <= b:
            return n
    return None


def toposort(sources):
    """Dependency order. A CYCLE IS REPORTED, NOT BROKEN: Pact cannot have one, so a cycle means
    the dependency scan is wrong, and quietly picking an order would hide that defect."""
    uni = set(sources)
    # WHICH NAMES ARE INTERFACES -- determined from the fetched source itself, not from a naming
    # convention. `describe-module` returns interfaces too, and only an interface can be a
    # load-order dependency here (see deps_of).
    interfaces = {n for n, src in sources.items()
                  if re.search(r'^\(interface\s', src, re.M)}
    deps = {n: deps_of(s, uni, interfaces) - {n} for n, s in sources.items()}
    out, done = [], set()
    while len(out) < len(sources):
        ready = sorted(n for n in sources if n not in done and deps[n] <= done)
        if not ready:
            stuck = sorted(n for n in sources if n not in done)
            sys.exit("dependency cycle or unresolved reference among: "
                     + ", ".join(stuck[:12]) + (" ..." if len(stuck) > 12 else "")
                     + "\n(a cycle is impossible in Pact -- the scan in deps_of() is wrong)")
        for n in ready:
            out.append(n); done.add(n)
    return out


def declares_a_deploy(src):
    """Does this transaction source DEPLOY a module or an interface?

    THE ONE QUESTION THIS TOOL CAN ANSWER IS ABOUT DEPLOYS, so this predicate decides what is
    judgeable and what is merely skipped. Structural rather than by filename: `*_MANUAL_*` and
    `*_THEN_fixup_*` are conventions, and a convention is a thing someone forgets.

    Column 0 only. An indented `(module` inside a string or a `@doc` is not a deploy, and a
    deploy is never indented -- `write_chain` relies on the same anchoring to map a line back to
    its owning module.

    MODULE-LEVEL, AND THAT IS DELIBERATE. It was two nested copies of one regex in `main`, which
    is how the top-of-run skip and the bottom-of-run data-file filter could have drifted apart
    and disagreed about the same file. It is also the only way a unit test can reach it.
    """
    return bool(re.search(r'^\((module|interface)\s', src, re.M))


def declares_a_deploy_file(path):
    """`declares_a_deploy` for a path, with the tool's usual tolerant decoding."""
    return declares_a_deploy(io.open(path, encoding="utf8", errors="replace").read())


def main():
    # ── CHAIN MODE ───────────────────────────────────────────────────────────────────────────
    # `--chain spec.json` replays an ordered list of REAL USER TRANSACTIONS instead of a deploy
    # round. Everything up to the virtual chain is identical and is REUSED rather than forked --
    # the live-source fetch, the dependency sort, the foreign-namespace closure and, importantly,
    # the HEAL LOOP, which is the part no second implementation would get right. Only the tail of
    # `build_replay` differs. See `_txchain.py` for the chain spec and why a step is its own
    # transaction.
    chain_spec = None
    if "--chain" in sys.argv:
        tx = _imp("txchain", os.path.join(TOOLS, "_txchain.py"))
        chain_spec = tx.ChainSpec.from_json(sys.argv[sys.argv.index("--chain") + 1])
    if "--round" not in sys.argv and chain_spec is None:
        sys.exit(__doc__)
    # A chain spec carries its own namespace and needs no round directory. `Deploy` is passed as
    # a harmless stand-in only so the glob below finds nothing, rather than threading an
    # `Optional[str]` through forty lines that all assume a path.
    round_dir = (sys.argv[sys.argv.index("--round") + 1] if "--round" in sys.argv
                 else os.path.join(ROOT, "Deploy", "__no_round__"))
    # PER-TABLE ROW CAP for the database capture in S7. Default 2,000 is chosen from the measured
    # distribution, not picked: the live chain has nothing between 1,574 and 15,771 rows, so the
    # cap sits in an empty band and moving it a few hundred either way changes nothing. `0` means
    # no cap -- capture every row of every table. See the S7 block for the full measurement.
    maxrows = 2_000
    if "--maxrows" in sys.argv:
        _i = sys.argv.index("--maxrows") + 1
        if _i < len(sys.argv) and sys.argv[_i].lstrip("-").isdigit():
            maxrows = int(sys.argv[_i])
    t0 = time.time()
    reg = _imp("registry_livesandbox", os.path.join(TOOLS, "_registry.py"))
    # THE NODE OVERRIDE IS APPLIED AT THE ONE PLACE BOTH READERS RESOLVE IT. `_registry.py`
    # fetches module SOURCE and `_livetables.py` fetches ROWS, and they carry SEPARATE defaults
    # (node2 and node1 respectively). Setting only one would build a virtual chain whose code
    # came from one chain and whose rows came from another -- which would not error, it would
    # just be quietly wrong. `lt` is imported later, inside the hydration branch, so it is set
    # there too; this is the half that cannot wait, because the source fetch runs first.
    _node = node_arg()
    if _node:
        reg.NODE = _node

    rfiles_pre = sorted(glob.glob(os.path.join(round_dir, "*.pact")),
                        key=lambda q: int(re.match(r"(\d+)", os.path.basename(q)).group(1))
                        if re.match(r"(\d+)", os.path.basename(q)) else 0)
    # ---- "CAN THIS TOOL JUDGE THIS ROUND AT ALL?" COMES FIRST ---------------------------------
    #
    # ORDER FIX, 2026-12-08. The nothing-to-replay short-circuit below was written for exactly
    # this case and was UNREACHABLE, because `round_namespace()` ran first and `sys.exit`s when
    # no file carries `(namespace "...")`. Only a DEPLOY file opens with that line, so a round of
    # pure transactions -- the very rounds the short-circuit exists to skip -- died on the way to
    # it, reporting:
    #
    #     no (namespace "...") found in any file under /tmp/ouronet-round-XXXX
    #     -- cannot target a chain
    #
    # Which reads as a malformed round, on a round that is simply not this tool's business.
    # Reported from the UI 2026-12-08: a 28-transaction Blessed^Vesta manifest -- Talos calls,
    # no deploys -- where "Sequential Simulation" failed with that message while chain-simulate
    # composed clean. A guard placed after the thing it guards against is not a guard.
    #
    # So the question is asked in the right order: a round that deploys nothing needs no
    # namespace, because there is nothing to build a sandbox FOR.
    deploys_something = any(declares_a_deploy_file(p_) for p_ in rfiles_pre)
    ns = chain_spec.ns if chain_spec else round_namespace(round_dir) if (rfiles_pre and deploys_something) else ""
    if ns:
        progress("namespace", 1, 1, ns)
        print(f"namespace (from the round): {ns}")

    # ---- NOTHING TO REPLAY IS A SKIP, NEVER A PASS -------------------------------------------
    #
    # This tool judges ONE thing: does a round of module/interface DEPLOYS compose against live
    # code. A transaction that declares neither deploys nothing, so there is nothing here to
    # judge -- the reason is spelled out at the `_deploys` filter further down, where such files
    # are separated out and reported.
    #
    # WHAT WENT WRONG WITHOUT THIS CHECK, 2026-12-07. An operator queued 24 ordinary function
    # calls (`AQP-FVT|CC_Inject` x24) and pressed full-round simulate. Every file was a data
    # transaction, so the replay list came out EMPTY -- and the tail of this function then printed
    # `ROUND OK -- 0 transaction(s) composed clean` and returned `ok: true`. A green verdict over
    # an empty replay. That is the same defect class this repo spent V68 removing from its own
    # counters: a check that cannot fail is not a check.
    #
    # It also cost MINUTES for that non-answer. The closure below seeds from what the round
    # REFERENCES, not only from what it declares, so 24 calls into the AQP family pulled a large
    # live closure, fetched every source in it, and found 22 modules that do not load into one
    # blank database -- all reported as caveats on a round that deploys nothing and therefore
    # repairs nothing. Red lines and a green verdict, both meaningless, after a long wait.
    #
    # So: short-circuit BEFORE the fetch, and say plainly that this tool is the wrong instrument.
    # Only when EVERY file is a data transaction -- a mixed round still has deploys to judge.
    if rfiles_pre and not deploys_something:
        skipped_names = [os.path.basename(p_) for p_ in rfiles_pre]
        result = {"namespace": ns, "live": 0, "files": [],
                  "ok": True, "failed_file": None,
                  "nothing_to_replay": True,
                  "skipped_data_files": skipped_names,
                  "message": "no transaction in this round deploys a module or an interface, so "
                             "there is nothing for a deploy-round replayer to judge"}
        progress("done", 0, 0, "nothing to replay")
        print(f"\nROUND NOT SIMULATABLE -- none of the {len(skipped_names)} transaction(s) "
              f"deploys a module or an interface:")
        for n_ in skipped_names:
            print(f"   {n_}")
        print("\n  This tool builds a virtual chain from live SOURCE and replays DEPLOYS on it.\n"
              "  It cannot judge a function call: the sandbox's tables come up EMPTY, so such a\n"
              "  transaction either aborts on its own guard or silently no-ops, and neither\n"
              "  outcome tells you anything about the real chain.\n"
              "\n  NOT A VERDICT ON YOUR TRANSACTIONS -- they were not run. Use a /local\n"
              "  simulation against the real chain for those; that is what the per-transaction\n"
              "  simulate does, and unlike this tool it reads real rows.")
        if "--json" in sys.argv:
            print("@@RESULT " + json.dumps(result))
        return 0

    names = enumerate_live(ns, reg.rpc)
    progress("enumerate", len(names), len(names), f"{len(names)} names")
    print(f"live surface: {len(names)} modules + interfaces")

    sources, fetched, hits = fetch_sources(ns, names, reg.rpc)
    print(f"sources: {len(sources)} usable ({fetched} fetched, {hits} from cache)")

    # ---- CLOSURE: load only what the ROUND needs -----------------------------------------
    #
    # Loading every live name was the first design and it was wrong twice over.
    #
    # It is UNNECESSARY: a round touches a few dozen modules; the rest cannot affect whether it
    # composes. And it is ACTIVELY HARMFUL, because the live chain is HISTORICAL, not
    # simultaneously consistent -- modules deployed at different times reference interface
    # versions that later moved, so some live modules no longer bind. `DPL-UR` is one: it names
    # `OuronetDalosV2` while live DALOS implements V3, a breakage already on chain and already
    # recorded in CLAUDE.md. Replaying all 370 into one blank database hits that and dies BEFORE
    # reaching the round -- reporting a failure that has nothing to do with what is being tested.
    #
    # So the sandbox is the round's dependency closure: the modules and interfaces the round
    # declares, plus everything those transitively need. Anything outside it is irrelevant by
    # construction, and an unrelated module that is broken on chain stays out of the way.
    round_declares = set()
    for p_ in rfiles_pre:
        txt_ = open(p_, encoding="utf-8", errors="ignore").read()
        round_declares |= set(re.findall(r'^\((?:module|interface)\s+([\w|-]+)', txt_, re.M))
    uni_all = set(sources)
    ifaces_all = {n for n, src in sources.items() if re.search(r'^\(interface\s', src, re.M)}
    seed = {n for n in round_declares if n in uni_all}
    # also seed from what the round's files REFERENCE, not only what they declare
    for p_ in rfiles_pre:
        txt_ = open(p_, encoding="utf-8", errors="ignore").read()
        seed |= deps_of(txt_, uni_all, ifaces_all)

    # ── CHAIN MODE SEEDS FROM THE STEPS, BECAUSE THERE IS NO ROUND TO SEED FROM ──────────────
    #
    # THE DEFECT THIS FIXES, 2026-12-19, owner: *"the capture engine has to capture only the
    # module the simulated functions operate ON, and their interfaces ... not fetch the whole
    # fucking namespace."* Exactly right, and the narrowing this block feeds has existed since
    # the tool was written -- CHAIN MODE JUST NEVER REACHED IT. Every seed above comes from
    # `rfiles_pre`, which globs the ROUND directory; a chain spec has no round, so `rfiles_pre`
    # is empty, `seed` is empty, `closure` is empty, and the `if closure:` below is False. The
    # filter is skipped in silence and the ENTIRE live surface loads.
    #
    # MEASURED on the live chain: 550 live names = 102 modules + 448 interfaces, because every
    # historical interface version stays live for ever (a deployed interface cannot be removed).
    # The closure of a pool-issuance chain is 103 of them -- 41 modules + 62 interfaces -- so
    # 447 names were being fetched, written and parsed to no purpose.
    #
    # A STEP IS NOT MODULE SOURCE, so `deps_of` cannot read it: that function looks for
    # `implements`, `module{I}` and `object{I.Schema}`, the LOAD-ORDER edges inside a module. A
    # step is a call -- `(ouronet-ns.SWP.UR_PrimordialPool)` -- so the seed is the set of modules
    # it NAMES, and `deps_of` then expands each of those into what it needs. Capture expressions
    # are scanned too: a captured value is threaded into a later step and can name a module the
    # step bodies never mention.
    #
    # FOREIGN NAMESPACES ARE NOT SEEDED HERE. `foreign_closure()` already walks what the loaded
    # sources reach into, and it keys on the namespace prefix, so a `stoa-ns.UNITY` call in a
    # step is picked up there rather than being forced into this namespace's universe.
    if chain_spec is not None:
        # (module, function) PAIRS, because the engine traces FUNCTIONS. A step is a call --
        # `(ouronet-ns.TS01-C3.SWP|C_IssueStandard patron executor ...)` -- so the namespace, the
        # module and the entrypoint are all right there in the text; nothing has to be inferred.
        _fnseeds, _modseeds = set(), set()
        for _st in chain_spec.steps:
            _txt = str(_st.get("code") or "")
            _cap = _st.get("capture") or {}
            if isinstance(_cap, dict):
                _txt += " " + str(_cap.get("expr") or "")
            _txt = strip_noise(_txt)
            for _m in re.finditer(r'\b([a-z][\w-]*)\.([\w|-]+)\.([\w|.\-]+)', _txt):
                if _m.group(1) == ns and _m.group(2) in uni_all:
                    _modseeds.add(_m.group(2))
                    _fnseeds.add((_m.group(2), _m.group(3)))
            # A module named WITHOUT a function (a bare `ns.Module.` in a type position, say)
            # still has to be present.
            for _m in re.finditer(r'\b([a-z][\w-]*)\.([\w|-]+)\.', _txt):
                if _m.group(1) == ns and _m.group(2) in uni_all:
                    _modseeds.add(_m.group(2))
        seed |= _modseeds
        if _fnseeds:
            _touched, _traced, _unres = callgraph_modules(_fnseeds, sources)
            _hit = {m for m in _touched if m in uni_all}
            seed |= _hit
            print(f"call graph: {len(_fnseeds)} entrypoint(s) -> {len(_hit)} module(s) touched "
                  f"({len(_traced)} function(s) traced)")
            progress("callgraph", len(_hit), len(_hit),
                     f"{len(_hit)} modules from {len(_fnseeds)} entrypoint(s)")
            # A REF THAT DOES NOT RESOLVE IS REPORTED, NEVER SWALLOWED. It means a `ref-X::` whose
            # binding this scan could not find -- which would silently under-report the module set,
            # the one direction that produces a failed run rather than a slow one.
            _real = {r for r in _unres if r not in uni_all}
            if _real:
                print(f"  call graph: {len(_real)} unresolved modref name(s) -- the module set may "
                      f"be short;\n              the heal loop will add what the replay asks for: "
                      f"{', '.join(sorted(_real)[:6])}")
    closure, frontier = set(seed), list(seed)
    while frontier:
        nxt = frontier.pop()
        for d in deps_of(sources.get(nxt, ""), uni_all, ifaces_all):
            if d not in closure:
                closure.add(d); frontier.append(d)
    # KEPT WHOLE, SO THE NARROWING CAN BE UNDONE ONE MODULE AT A TIME. The closure follows
    # LOAD-ORDER edges (`implements`, `module{I}`, `object{I.Schema}` and the module each modref
    # binds). That is the right graph for "what must load first", and it is a STATIC
    # approximation of what a step actually reaches at RUNTIME -- a `C_` can dispatch into a
    # module no interface in the closure names. If that happens the replay says
    # `Cannot find module: ouronet-ns.X`, and the heal loop ADDS X from this full map and retries,
    # rather than failing. Narrow by default, grow on demand -- the same shape as the on-demand
    # row fetch, and for the same reason: the caller cannot enumerate what its own entrypoints
    # will touch, so the tool must discover it from the failure instead of guessing up front.
    all_sources = dict(sources)
    if closure:
        skipped = len(sources) - len(closure)
        sources = {n: v for n, v in sources.items() if n in closure}
        print(f"closure: {len(sources)} live name(s) this round depends on "
              f"({skipped} unrelated live name(s) not loaded)")
        progress("closure", len(sources), len(sources), f"{len(sources)} needed, {skipped} skipped")

    # ---- THE SECOND NAMESPACE ------------------------------------------------------------
    # Live Ouronet modules implement interfaces that live in `stoa-ns`, and the sandbox cannot
    # synthesise one it has never heard of. See foreign_closure() for what this cost before it
    # existed: 20+ healthy modules reported as broken on chain.
    have_sb = sandbox_declares()
    foreign = foreign_closure(sources, ns, have_sb, reg.rpc)
    for fns, got in foreign.items():
        print(f"foreign namespace {fns}: {len(got)} live name(s) fetched "
              f"({len(have_sb)} already provided by Stage00)")
        progress("foreign", len(got), len(got), f"{fns}: {len(got)} fetched")

    order = toposort(sources)
    progress("sandbox", len(order), len(order), "virtual chain assembled")
    print(f"load order derived: {len(order)} entries "
          f"(first: {', '.join(order[:3])} ... last: {', '.join(order[-3:])})")

    # ISOLATED PER RUN WHEN ASKED. The default is the historical shared path, because a human at
    # a terminal wants to inspect the sandbox afterwards and a fresh directory per invocation
    # would hide it. But `out_dir` and the `_replay.repl` inside it are the ONLY writable state a
    # run has, so two SIMULTANEOUS runs sharing them overwrite each other's replay script and
    # module files -- each would then be simulating a hybrid of two rounds and reporting the
    # result as if it were its own. That is invisible rather than loud: both runs still produce
    # a plausible verdict. A server serving more than one operator MUST pass --workdir.
    out_dir = (workdir_arg() or os.path.join(ROOT, "Deploy", ".livesandbox"))
    os.makedirs(out_dir, exist_ok=True)
    for n in order:
        with open(os.path.join(out_dir, f"{n.replace('|','_')}.pact"), "w", encoding="utf-8") as fh:
            fh.write(sources[n])
    manifest = {"namespace": ns, "order": order, "built": time.time()}
    json.dump(manifest, open(os.path.join(out_dir, "MANIFEST.json"), "w"), indent=1)

    print(f"\nvirtual chain written to {os.path.relpath(out_dir, ROOT)} "
          f"({len(order)} sources, {time.time()-t0:.0f}s)")

    # ---- SPEC S1.5 -- replay the round ON TOP of the virtual chain -------------------------
    rfiles = sorted(glob.glob(os.path.join(round_dir, "*.pact")),
                    key=lambda p: int(re.match(r"(\d+)", os.path.basename(p)).group(1))
                    if re.match(r"(\d+)", os.path.basename(p)) else 0)

    # DATA TRANSACTIONS ARE NOT SIMULATABLE HERE, AND SAYING SO IS THE POINT.
    #
    # This sandbox is built from live SOURCE -- `describe-module` returns code, never rows -- so
    # every table in it comes up EMPTY. That is already stated twenty lines down as the reason
    # module admin has to be granted rather than seeded. The same emptiness makes a SCHEMA
    # BACKFILL or a config step impossible to replay: there is nothing to migrate.
    #
    # Such a transaction has exactly two outcomes here and BOTH are worthless:
    #   - it guards (`(enforce (> (length ids) 0) ...)`) and ABORTS, stopping the round at that
    #     file and leaving every LATER transaction unvalidated -- which is the whole point of a
    #     whole-round replay;
    #   - it does not guard, and silently no-ops, "passing" while proving nothing. That is the
    #     worse one, because it looks like a result.
    #
    # MEASURED 2026-11-18 on PureV28: the round reached `01_deploy.pact`, then stopped at the
    # blessing-link repair with "No DPTF rows found" -- its own guard, firing correctly, on a
    # chain that by construction has no DPTF rows. 1 of 22 reached. The 20 module transactions
    # after it, which are exactly what this tool exists to judge, were never run. PureV27 and
    # PureV26 both carry a repair of the same shape and were never replayable past it either.
    #
    # SO THEY ARE SKIPPED AND REPORTED, never silently dropped. The test is structural rather
    # than by filename (`*_THEN_fixup_*` is a convention, and a convention is a thing someone
    # forgets): a round transaction that declares no `(module` and no `(interface` at column 0
    # deploys nothing, and deploying is the only thing this tool can judge.
    data_files = [p for p in rfiles if not declares_a_deploy_file(p)]
    rfiles = [p for p in rfiles if declares_a_deploy_file(p)]
    names = [os.path.basename(p) for p in rfiles]
    if data_files:
        print(f"\nSKIPPING {len(data_files)} data/config transaction(s) -- this sandbox is built "
              f"from live SOURCE and its tables are EMPTY, so a backfill has nothing to migrate:")
        for p_ in data_files:
            print(f"   {os.path.basename(p_)}")
        print("   They still have to be SENT. Their correctness is proven in the REPL against a "
              "populated\n   chain (PureV28's is executed by `modules/VST.repl <<VST-B9>>`), not "
              "here.")
    result = {"namespace": ns, "live": len(order), "files": names,
              "ok": False, "failed_file": None, "message": "",
              # CARRIED, NOT ONLY PRINTED. A consumer showing a green "all N replay clean" needs
              # to be able to say which transactions that N does NOT cover; printing it to stdout
              # only tells the human reading the log, not the UI drawing the badge.
              "skipped_data_files": [os.path.basename(p_) for p_ in data_files]}
    signer = sandbox_signer()

    # THE ENVIRONMENT COMES FROM THE TREE; THE MODULES COME FROM THE CHAIN.
    #
    # A bare REPL has no namespaces, no keysets and no `coin`, so loading a live module into it
    # fails with "Namespace not found" before any of this round is reached. Stage00 is the tree's
    # own proven bootstrap for exactly that environment -- it registers the namespace, the
    # keysets and the sandbox coin contracts, and deploys NO ouronet module.
    #
    # So the split is deliberate and is the whole design: the ENVIRONMENT is the tree's (it is
    # infrastructure, identical everywhere, and reproducing it here would be a second copy to
    # drift), while every MODULE AND INTERFACE is the chain's. Nothing about what is deployed
    # comes from git.
    preamble = [f'(env-gasmodel "table")(env-gaslimit 900000000)',
            # ABSOLUTE PATH: Pact resolves `load` relative to the file CONTAINING it, and this
            # replay script is written into Deploy/.livesandbox/, not REPL/.
            f'(load "{os.path.join(ROOT, "REPL", "Stage00_Sanboxes.repl")}")',
            # SIGN AS THE SANDBOX NAMESPACE KEY, for the whole replay.
            #
            # Needed because an admin-gated step in the round -- a schema backfill is ALWAYS
            # admin-gated, and since StoicSyntax-Prefixes.md 7.24 it is gated on MODULE ADMIN
            # (`acquire-module-admin ouronet-ns.M`) rather than on an admin capability, which is
            # strictly more -- otherwise fails `enforce-guard` with "Keyset failure" before the
            # composition is ever reached.
            #
            # CORRECT FOR THIS CHECK, and the distinction matters. The question a round simulator
            # answers is "does this compose against live code", not "is the operator authorised":
            # authorisation is proven by the real signature on the real send, which the owner
            # supplies through the Codex. A verify-only tool holding real signing keys would
            # itself be the security problem. So the sandbox signs with the sandbox's own key to
            # get PAST authorisation and reach the composition, which is the only thing it can
            # actually judge.
            f'(env-sigs [{{"key": "{signer}", "caps": []}}])']
    cat_path = os.path.join(out_dir, "_chain.pact")
    spans = write_chain(cat_path, order, sources)

    # LOADED BEFORE THE ROUND'S OWN NAMESPACE, each inside ITS OWN namespace and transaction.
    # Order within a foreign namespace is derived the same way, by toposort.
    foreign_chains = []
    for fns, got in foreign.items():
        fpath = os.path.join(out_dir, f"_chain_{fns}.pact")
        write_chain(fpath, foreign_toposort(got, fns), got)
        foreign_chains.append((fns, fpath))

    # GRANT MODULE ADMIN FOR EVERY MODULE THIS ROUND UPGRADES.
    #
    # Pact EVALUATES a module's governance capability when the module is redeployed, and several
    # Ouronet `GOV|*_ADMIN` caps authorise against a DALOS account guard rather than a keyset:
    #
    #     (defcap GOV|DSA_ADMIN () ... (ref-DALOS::UR_AccountGuard ...) ...)
    #
    # which bottoms out in `(read DALOS|AccountTable account ["guard"])`. On chain that row has
    # existed since genesis. In this sandbox the tables come up EMPTY, so the upgrade fails with
    # "No value found in table ouronet-ns.DALOS_DALOS|AccountTable for key: Ѻ..." -- a fact about
    # the sandbox's emptiness, not about the round.
    #
    # Seeding that account row was the alternative, and it is worse: the row's guard is the real
    # admin's, so it would have to be forged, and forging a governance guard to test governance
    # is circular. `env-module-admin` is the REPL's own sanctioned way to say "treat the upgrade
    # as authorised" -- the same bypass, declared rather than faked. Consistent with the
    # placeholder keysets: this tool judges COMPOSITION, and the real signature on the real send
    # is what judges authority.
    # `uni_all` / `ifaces_all` are the FULL live surface, captured before the closure filter --
    # a module is an upgrade (and so needs admin) only if it already exists on chain.
    # GRANTED PER TRANSACTION, not once: `env-module-admin` scopes to the current transaction,
    # which is why the repo's own uses (`[6.1.1]_EQUITY.repl`) sit immediately before the
    # operation that needs it. Granted in its own tx it silently does nothing, and the failure
    # looks identical to not having tried.
    upgrades = sorted(n for n in round_declares if n in uni_all and n not in ifaces_all)
    if upgrades:
        print(f"granting module admin for {len(upgrades)} upgraded module(s) in each tx")

    def build_replay(discovered_ks, present):
        """The whole replay script, REBUILT from current state on every pass.

        BUILT RATHER THAN PATCHED, because the heal loop changes state the replay depends on and
        a spliced string cannot track that. Concretely: `env-module-admin ouronet-ns.DPL-UR` is
        only valid while DPL-UR is in the sandbox. When the loop excluded it -- correctly, live
        DPL-UR expects `OuronetDalosV2` against a live DALOS implementing V3 -- the stale admin
        line was still emitted into EVERY transaction, so the round died at file 01 on a module
        that has nothing to do with file 01. The failure pointed at the first transaction and the
        cause was the last one.
        """
        out = list(preamble)
        if discovered_ks:
            # INSIDE THE NAMESPACE: these keyset names are namespaced (`ouronet-ns.dh_sc_...`),
            # so `define-keyset` needs the namespace entered and its guard signed -- which is why
            # this sits after the `env-sigs` line in the preamble, not before it.
            out.append('(begin-tx "sandbox keysets")')
            out.append(f'(namespace "{ns}")')
            out.append(f'(env-data {{"sandbox-any": ["{signer}"]}})')
            out += [f'(define-keyset "{k}" (read-keyset "sandbox-any"))' for k in discovered_ks]
            out.append("(commit-tx)")
        for fns_, fpath_ in foreign_chains:
            out.append(f'(begin-tx "virtual chain from live {fns_}")')
            out.append(f'(namespace "{fns_}")')
            out.append(f'(load "{fpath_}")')
            out.append("(commit-tx)")
        out.append(f'(begin-tx "virtual chain from live {ns}")')
        out.append(f'(namespace "{ns}")')
        out.append(f'(load "{cat_path}")')
        out.append("(commit-tx)")
        # CHAIN MODE: the tail is a chain of user transactions, not a set of deploy files.
        # Everything above this line is the virtual chain and is shared verbatim -- including the
        # heal loop that calls this function, which is the whole reason chain mode lives here
        # rather than in a tool of its own.
        if chain_spec is not None:
            tx_ = _imp("txchain", os.path.join(TOOLS, "_txchain.py"))
            # FILTERED BY WHAT IS STILL IN THE SANDBOX ON THIS PASS -- the same reason this whole
            # function is rebuilt rather than patched. If the heal loop drops a module, loading
            # its hydration file would `write` to a table that no longer exists and abort the
            # run, blaming the chain for the sandbox having shrunk under it.
            # THE `P:` PREFIX MARKS A POLICY-TABLE FILE, whose key is `P:<module>` rather than
            # the bare module name. Stripping it before the membership test is not cosmetic: a
            # key that fails `in present` is silently dropped, so without this every policy file
            # this run just fetched would be discarded and the IMC gate would fail exactly as it
            # did before — with the fetch cost paid and no benefit.
            # HYDRATION KEYS CARRY A KIND PREFIX: bare `<module>` for the caller's requested
            # set, `P:<module>` for a policy table, `R:<module>:<n>` for a row fetched on
            # demand. The membership test is on the MODULE, so the prefix is stripped first — a
            # key that fails `in present` is dropped SILENTLY, which would pay every fetch cost
            # and deliver none of the rows. That exact mistake was made once already with `P:`.
            def _owner(k):
                return k.split(":")[1] if k.startswith(("P:", "R:")) else k
            # `present` holds THIS namespace's surviving modules only, so a foreign file keyed
            # `F:<ns>:<module>` must never be filtered against it -- see the hydration block.
            mine = [f for m_, f in sorted(hydrate_files.items())
                    if m_.startswith("F:") or _owner(m_) in present]
            # THE SANDBOX KEY IS THREADED IN, not rediscovered: every keyset Stage00 defines is
            # a keys-all over exactly this one, so a step that does not sign with it cannot pass
            # any ownership check at all. See `build_chain_replay`'s note.
            return tx_.build_chain_replay(chain_spec, out, mine, sandbox_key=signer)

        # ONLY MODULES STILL IN THE SANDBOX. A grant for an absent module is itself an error.
        admin = [f'(env-module-admin {ns}.{u})' for u in upgrades if u in present]
        for p_, n_ in zip(rfiles, names):
            out.append(f'(print "--- [{n_}] ---")')
            out.append(f'(begin-tx "{n_}")')
            out += admin
            out.append(f'(load "{os.path.abspath(p_)}")')
            out.append("(commit-tx)")
        return "\n".join(out) + "\n"

    # ── S7: FILL THE TABLES WITH LIVE ROWS ───────────────────────────────────────────────────
    #
    # SPEC S5.3 called empty tables "the honest limit" of this tool, and `_livesandbox` printed
    # that to the operator. The reason given was about table CREATION -- a deployed upgrade has
    # its `create-table` forms stripped -- and it is correct about that. What it never asked is
    # whether the ROWS are readable, and they are: a cross-module `keys` and `read` both succeed
    # from an unsigned `/local` (measured 2026-12-17; see `_livetables.py`). So the limit was in
    # what the bootstrap asked for, not in the chain.
    #
    # CAPTURE THE DATABASE, DO NOT ASK FOR IT. This block used to be driven ENTIRELY by the chain
    # spec's own `hydrate` list, under the doctrine "asked for, never assumed" -- justified by the
    # spread between a 21-row `SWP` table and an AQP score table that "can hold tens of thousands",
    # and by the fear that pulling everything would be "unusable on exactly the chains that need it
    # most". That doctrine was wrong, and it was wrong because nobody had measured it.
    #
    # MEASURED 2026-12-19 against node1.stoachain.com, every `deftable` on the live chain:
    #
    #     246 tables ·  98,246 rows total
    #      81 tables EMPTY · 107 hold 1-10 rows · 33 hold 11-100 · 18 hold 101-1k
    #       7 tables hold more than 1,000 rows, and FOUR hold 88% of all rows on the chain:
    #         36,089  DPDC.DPNF|T|AccountSupplies      17,491  AQP-POOL.AQP|T|DPNFTracker
    #         17,491  AQP-POOL.AQP|T|BenDpnfNonceTotal 15,771  DPDC.DPNF|T|Nonces
    #
    # So "it differs by two orders of magnitude" is true and yet leads to the opposite conclusion:
    # the distribution is not spread, it is CONCENTRATED. Excluding those four leaves 11,404 rows
    # across 242 tables -- the whole rest of the database, for about a minute of fetching. The
    # REPL cost is not the problem either: an 8 MB virtual chain parses and loads in 2.0s, so the
    # four-minute run is NETWORK, and row fetching is the same network the sources already use.
    #
    # WHY THE OLD DOCTRINE COULD NOT WORK, which is the real argument. A caller cannot enumerate
    # the rows a chain will touch, because it cannot enumerate the transitive call path of its own
    # entrypoints. `SWP|C_IssueStandard` descends through a dozen modules and reads rows from
    # several more; the caller named five. Each miss cost a four-minute run to learn ONE table
    # name, and the failure it produced said nothing about hydration -- the policy-table case
    # surfaced as "None of the guards passed" and the ATS case as a bare missing key. Getting the
    # list wrong does not degrade the result, it destroys it. A sandbox is supposed to be a clone
    # of the chain's database; a clone is not something you request field by field.
    #
    # THE CAP IS MEASURED, NOT GUESSED, AND IT IS NOT A SILENT ONE. Every table is asked for its
    # key list first -- one call, and the key list IS the row count, so no separate counting pass
    # exists to drift from the fetch. A table over `--maxrows` (default 2,000, which sits in the
    # empty band between 1,574 and 15,771) is NAMED ON SCREEN with its size and left to the
    # on-demand row heal below, which fetches exactly the keys the replay turns out to touch.
    # Those four tables are per-account indexes, so a simulation only ever wants its own rows.
    # `--maxrows 0` means no cap: the true full clone, for whoever is willing to wait for it.
    #
    # ALL NAMESPACES, because the chain has more than one. UNITY -- the staking money of
    # StoaChain -- lives in `stoa-ns`, not `ouronet-ns`, and its `P|MT` holds exactly the one
    # policy row the IMC gate reads. Capture has handled foreign namespaces since
    # `foreign_closure()`; hydration did not, so a chain touching UNITY failed on that gate one
    # namespace over from the one that had just been fixed. Discovered by a sweep that assumed a
    # single namespace and got "Module ouronet-ns.UNITY has no such member" for all 12 of its
    # tables -- the tool reporting, correctly, that it was looking in the wrong place.
    hydrate_files = {}

    if chain_spec is not None:
        lt = _imp("livetables", os.path.join(TOOLS, "_livetables.py"))
        # SAME OVERRIDE, SECOND READER -- see `node_arg()`. Source and rows must come from the
        # SAME chain or the sandbox is a hybrid of two.
        if _node:
            lt.NODE = _node
        lt.set_substitute(chain_spec.substitute_guards)
        if chain_spec.substitute_guards:
            print("  hydrate: capability guards will be SUBSTITUTED -- any check against one is "
                  "a formality\n           in this run; every substituted column is listed below.")

        # PRIME THE SOURCE CACHE RATHER THAN REFETCH IT. `lt.schema_types()` resolves a column's
        # declared type out of the module source, and reaches it through `lt.live_source()` --
        # which asks the CHAIN and memoises per (ns, name). Every one of those sources is already
        # in hand here: this process fetched them to build the virtual chain, mostly from
        # `.live-source-cache.json`. Left unprimed, a full-database capture re-downloads the
        # source of every module it seeds -- and these are not small (`RPS` alone is ~300 KB),
        # so it is minutes of network for bytes already in memory. Interfaces are included
        # because a qualified schema is followed INTO its interface.
        for _pns, _pmods in [(ns, sources)] + sorted(foreign.items()):
            for _pn, _psrc in _pmods.items():
                if isinstance(_psrc, str) and _psrc:
                    lt._SRC.setdefault((_pns, _pn), _psrc)

        # (namespace, {module: source}) for every namespace in the virtual chain. The ouronet set
        # is restricted to `order`, which is what SURVIVED the heal loop -- seeding a table of a
        # module the loop dropped aborts the whole replay.
        _spaces = [(ns, {m: (sources.get(m) or "") for m in order})]
        for _fns, _got in sorted(foreign.items()):
            _spaces.append((_fns, dict(_got)))

        _cap = maxrows
        _plan = []          # (ns, module, table, keys)
        _deferred = []      # (ns, module, table, n) -- over the cap, left to the heal loop
        for _xns, _mods in _spaces:
            for _m, _src in sorted(_mods.items()):
                # DISCOVERY IS FREE: the sources are already fetched, so the `deftable` forms are
                # parsed from memory rather than asked of the chain.
                for _t in re.findall(r"\(deftable\s+([\w|.\-]+)",
                                     re.sub(r";[^\n]*", "", _src)):
                    try:
                        _ks, _e = lt.row_keys(_xns, _m, _t, reg.rpc)
                    except Exception:
                        continue
                    if _e or not _ks:
                        continue
                    if _cap and len(_ks) > _cap:
                        _deferred.append((_xns, _m, _t, len(_ks)))
                        continue
                    _plan.append((_xns, _m, _t, _ks))
        _nrows = sum(len(k) for _, _, _, k in _plan)
        print(f"  hydrate: capturing the live database -- {len(_plan)} table(s), "
              f"{_nrows} row(s), across {len(_spaces)} namespace(s)")
        for _xns, _m, _t, _n in sorted(_deferred, key=lambda x: -x[3]):
            print(f"  hydrate: DEFERRED {_xns}.{_m}.{_t} -- {_n} rows > --maxrows {_cap}; "
                  f"rows fetched on demand as the replay touches them")

        _by_mod = {}
        for _xns, _m, _t, _ks in _plan:
            _by_mod.setdefault((_xns, _m), {})[_t] = _ks
        _done = 0
        for (_xns, _m), _tbls in sorted(_by_mod.items()):
            _rows, _types = {}, {}
            for _t, _ks in sorted(_tbls.items()):
                try:
                    _d = lt.read_rows(_xns, _m, _t, _ks, reg.rpc)
                    _ty = lt.schema_types(_xns, _m, _t, reg.rpc)
                    _ok, _why = lt.encodable(_m, _t, _d, _ty)
                except Exception as _ex:
                    print(f"  hydrate: {_xns}.{_m}.{_t} FAILED -- {str(_ex)[:100]}")
                    continue
                if not _ok:
                    print(f"  hydrate: {_xns}.{_m}.{_t} EXCLUDED -- {_why[:120]}")
                    continue
                _rows[_t] = _d
                _types[_t] = _ty
            if not _rows:
                continue
            _tag = ("" if _xns == ns else _xns + "_") + _m
            _hf = os.path.join(out_dir, f"_hydrate_{_tag.replace('|', '_')}.repl")
            _n = lt.emit_repl(_xns, {_m: _rows}, _hf, _types)
            # A FOREIGN FILE IS NEVER FILTERED BY `present`, which holds only this namespace's
            # modules -- see `_owner()`. Keyed `F:` so the replay includes it unconditionally.
            hydrate_files[(f"F:{_xns}:{_m}" if _xns != ns else _m)] = _hf
            _done += 1
            progress("hydrate", _done, len(_by_mod), f"{_xns}.{_m}: {_n} row(s)")
        print(f"  hydrate: {_done} module(s) seeded with live rows")

    repl_path = os.path.join(out_dir, "_replay.repl")

    progress("replay", 0, len(names), "starting replay")
    print(f"\nreplaying {len(names)} transaction(s) on the virtual chain...")
    import shutil, subprocess
    # Resolved the same way `_gate.py` does it, and for the same reason: a PATH without
    # ~/.local/bin is a common way for this to "fail" for a reason unrelated to the round.
    pact = (os.environ.get("PACT") or shutil.which("pact")
            or os.path.expanduser("~/.local/bin/pact"))
    if not os.path.exists(pact) and not shutil.which(pact):
        sys.exit("cannot find the `pact` binary. Set PACT=/path/to/pact.")

    # SELF-HEALING KEYSET DISCOVERY.
    #
    # Live modules reference keysets by names their own CONSTS compute
    # (`(keyset-ref-guard DALOS|SC_KEY)` where the key is `(GOV|DalosKey)`), so the names cannot
    # be extracted statically -- there is no literal to grep. On the real chain those keysets
    # already exist; in a fresh sandbox they do not, and the load stops at the first one.
    #
    # So the replay ASKS THE FAILURE. Pact names the missing keyset exactly
    # ("Cannot find keyset in database: 'ouronet-ns.dh_sc_dalos-keyset"), that name is defined,
    # and the replay is retried until no keyset is missing. Converges in as many passes as there
    # are distinct keysets, and needs no list to maintain.
    #
    # THESE ARE PLACEHOLDER GUARDS, AND THAT IS CORRECT FOR THIS CHECK. The question here is
    # "does this round COMPOSE against live code", not "is the operator authorised" -- the real
    # signature proves that on the real send, and a verify-only tool holding real signing keys
    # would itself be the security problem. The owner supplies real keys through the Codex when
    # sending; the sandbox only needs the NAMES to resolve.
    #
    # AND SELF-HEALING EXCLUSION OF MODULES THAT CANNOT BE RE-LOADED FROM SOURCE.
    # (NOT the same as 'broken on chain' -- see the print at the end of the loop.)
    #
    # THE LIVE CHAIN IS HISTORICAL, NOT SIMULTANEOUSLY CONSISTENT. A module deployed months ago
    # may name a function or interface version that a later redeploy of its neighbour removed.
    # On chain that costs nothing until someone calls it -- the module sits there, loaded,
    # unusable. But replaying every such source into ONE blank database evaluates all of them at
    # once, so the first stale reference stops the whole sandbox:
    #
    #     Runtime typecheck failure, argument is modref, but expected module{...OuronetDalosV2}
    #
    # -- which is live `DPL-UR`, naming `OuronetDalosV2` while live DALOS implements V3. That is
    # real, pre-existing chain breakage and NOT a defect in the round being tested; treating it
    # as one is the exact failure mode this tool was written to end. It cannot be the only such
    # module either, and a hardcoded skip-list would be one more cached belief about chain state
    # -- the thing this file refuses to keep.
    #
    # So the broken ones are DISCOVERED the same way the keysets are: the failure names a line,
    # the line spans name the owning module, that module is dropped, and the chain is rebuilt.
    # Each pass removes one; dependents of a dropped module surface on later passes and are
    # dropped in turn. What remains is the largest subset of live state that actually loads, and
    # every exclusion is REPORTED -- a silent drop would hide real chain breakage.
    discovered, excluded, combined, r = [], [], "", None
    # Rows already fetched on demand, so a key that STILL fails after seeding does not loop.
    fetched_rows = set()
    # Hydration files dropped because they would not load -- (filename, reason). Reported after
    # the loop as well as when it happens: an unseeded table is INVISIBLE at the point a step
    # reads it, because an empty table is a legal table.
    unseeded = []
    # Modules added back after the closure missed them at runtime -- added at most once each, so
    # a name genuinely absent from the chain terminates instead of looping.
    added_back = set()
    cur_order = list(order)
    for _ in range(80):
        open(repl_path, "w", encoding="utf-8").write(build_replay(discovered, set(cur_order)))
        r = subprocess.run([pact, repl_path], capture_output=True, text=True,
                           cwd=os.path.join(ROOT, "REPL"))
        combined = r.stdout + r.stderr
        if r.returncode == 0:
            break

        # (a) a keyset the live modules expect but a fresh database has no row for
        mk = re.search(r"Cannot find keyset in database: '([\w.\-]+)", combined)
        if mk and mk.group(1) not in discovered:
            discovered.append(mk.group(1))
            progress("replay", 0, len(names), f"defining sandbox keyset {mk.group(1)}")
            continue

        # (a2) A ROW THE CHAIN READS THAT THE SANDBOX DOES NOT HAVE — fetched on demand.
        #
        # ASKS THE FAILURE, exactly like the keyset heal above, and for the same reason: the
        # alternative is a hand-maintained list of "which tables does this chain touch", which
        # nobody can write correctly. `SWP|C_IssueStandard` descends through a dozen modules and
        # reads rows from several more; the caller's `hydrate` list named five. Each miss cost a
        # full four-minute run to discover ONE table name, which is whack-a-mole paid for in
        # wall-clock.
        #
        # Pact names the table and the key exactly:
        #
        #     No value found in table ouronet-ns.ATS_ATS|Pairs for key: Auryndex-O136CBn22ncY
        #
        # so the row is fetched from the chain, appended to a per-module hydration file, and the
        # replay retried. Converges in as many passes as there are distinct missing rows.
        #
        # ONE ROW, NOT THE WHOLE TABLE -- and since S7 this is the DEFERRED-TABLE path, not the
        # general one. S7 captures every table under `--maxrows`; what reaches here is a read
        # against one of the four tables that hold 88% of the chain's rows (36,089 in
        # `DPDC.DPNF|T|AccountSupplies` alone). Those are per-account indexes, so a simulation
        # wants a handful of their rows and never the table. Fetching the named key keeps the
        # cost proportional to what the chain actually reads.
        #
        # THE MODULE IS MATCHED AGAINST THE SANDBOX'S OWN LIST, longest first, rather than split
        # on the first `_`. Both module and table names contain `|` and `-` freely (`AQP-FVT`,
        # `FVT|T|RPS|User`), so a positional split guesses; `cur_order` is the authority on what
        # a module is actually called.
        mr = re.search(r"No value found in table ([\w.\-]+)\.([^\s]+) for key: (\S+)", combined)
        if mr and chain_spec is not None and mr.group(1) == ns:
            rest, key = mr.group(2), mr.group(3).rstrip(".,'\"")
            owner_m = next((m_ for m_ in sorted(cur_order, key=len, reverse=True)
                            if rest.startswith(m_ + "_")), None)
            tbl = rest[len(owner_m) + 1:] if owner_m else None
            if owner_m and tbl and (owner_m, tbl, key) not in fetched_rows:
                fetched_rows.add((owner_m, tbl, key))
                try:
                    _lt1 = _imp("livetables", os.path.join(TOOLS, "_livetables.py"))
                    if _node:
                        _lt1.NODE = _node
                    _lt1.set_substitute(chain_spec.substitute_guards)
                    d = _lt1.read_rows(ns, owner_m, tbl, [key], reg.rpc)
                    ty = _lt1.schema_types(ns, owner_m, tbl, reg.rpc)
                    ok_, why_ = _lt1.encodable(owner_m, tbl, d, ty)
                    if ok_ and d:
                        hf = os.path.join(out_dir,
                                          f"_row_{owner_m.replace('|', '_')}_"
                                          f"{tbl.replace('|', '_')}_{len(fetched_rows)}.repl")
                        _lt1.emit_repl(ns, {owner_m: {tbl: d}}, hf, {tbl: ty})
                        hydrate_files[f"R:{owner_m}:{len(fetched_rows)}"] = hf
                        progress("hydrate", len(fetched_rows), len(fetched_rows),
                                 f"fetching {owner_m}.{tbl}[{key[:24]}]")
                        print(f"  hydrate: on demand {owner_m}.{tbl} key {key[:40]}")
                        continue
                    print(f"  hydrate: CANNOT seed {owner_m}.{tbl} key {key[:40]} -- "
                          f"{(why_ or 'no row on chain')[:90]}")
                except Exception as e:                       # noqa: BLE001 - reported, not fatal
                    print(f"  hydrate: FAILED to fetch {owner_m}.{tbl} key {key[:40]} -- "
                          f"{str(e)[:90]}")

        # (a2) A HYDRATION FILE THAT WILL NOT LOAD IS DROPPED AND NAMED, NOT FATAL.
        #
        # Added 2026-12-19, after the S7 switch to full capture. The encoder is a total function
        # over the shapes Pact tags, and an unrecognised one RAISES rather than guessing -- but
        # that refusal only fires for shapes it fails to RECOGNISE. A value it encodes into
        # well-formed-but-wrong Pact sails past `encodable()` and is caught by the REPL instead,
        # at load, where it kills the run. Three did, in a row, each costing a full 3.5-minute
        # run to learn ONE table name:
        #
        #   `[integer]`              emitted untyped      -> "untyped integer 8, schema not resolved"
        #   `{"timep": "...676206Z"}` emitted as `(time ..)` -> "time default format parse failure"
        #   `module{Iface}`           emitted as an object  -> "schema mismatch, expected module{...}"
        #
        # All three are now fixed, and each is pinned. The POINT of this branch is the shape of
        # that hunt: capture went from ~5 tables to 242, so meeting a new one is roughly fifty
        # times likelier, and a fatal turns a parallel problem into a serial one. Dropping the
        # file and retrying reports EVERY bad table in a single run.
        #
        # IT IS DELIBERATELY LOUD, AND THAT IS THE WHOLE JUSTIFICATION FOR IT BEING SURVIVABLE.
        # An unseeded table reads as EMPTY, and a step over an empty table can SUCCEED with a
        # zero -- the "confidently wrong" outcome this tool refuses everywhere else. So the
        # table is named here, and again in the summary, every run. A quiet version of this
        # branch would be worse than the fatal it replaces.
        # Resolved HERE rather than reusing the `origin` below, because this branch must run
        # BEFORE the exclusion logic -- a bad hydration file is not a broken live module.
        origin0 = error_origin(combined)
        if origin0 and os.path.basename(origin0[0]).startswith(("_hydrate_", "_policy_", "_row_")):
            _bad = os.path.abspath(origin0[0])
            _key = next((k for k, v_ in hydrate_files.items() if os.path.abspath(v_) == _bad), None)
            if _key is not None:
                hydrate_files.pop(_key)
                _w = re.sub(r"\s+", " ", origin0[2] or "")[:150].strip()
                unseeded.append((os.path.basename(_bad), _w))
                print(f"  hydrate: DROPPED {os.path.basename(_bad)} -- will not load: {_w}\n"
                      f"           its tables are EMPTY in this run; a step reading one may "
                      f"succeed with a zero")
                continue

        # (b) a failure INSIDE the virtual chain -> whichever live module owns that line is
        #     broken on chain. Drop it, rebuild, retry. Only `_chain.pact` lines qualify: a
        #     failure in one of the round's own files is the ANSWER, not something to heal.
        origin = origin0
        in_chain = bool(origin) and os.path.basename(origin[0]) == "_chain.pact"

        # ...AND ONLY FOR A GENUINE RESOLUTION FAILURE.
        #
        # Two classes of error name a live module while saying nothing about it:
        #
        #   Keyset failure      -- the SANDBOX's signing setup is wrong. On the first attempt one
        #                          overwritten `env-sigs` made every interface in the namespace
        #                          fail its namespace guard, and the loop excluded 28 of them in
        #                          alphabetical order, reporting that as a finding about the chain.
        #   database not found  -- the sandbox's tables are empty where the chain's hold rows.
        #                          That is this tool's known limit, not module breakage.
        #
        # Excluding on either produces confident nonsense, so both stop the loop instead.
        # A MISSING MODULE IN ANOTHER NAMESPACE IS A SANDBOX GAP, NEVER CHAIN BREAKAGE.
        #
        # `Cannot find module: stoa-ns.StoaAccountReaderV1` matches none of the three phrases
        # below, so before foreign_closure() existed the loop excluded the module that NAMED it
        # -- live DALOS -- and then every dependent in turn. Twenty-odd healthy modules reported
        # as broken on chain, from one absent interface. foreign_closure() is the fix; this is
        # the guard that makes the same mistake impossible to repeat quietly if it ever cannot
        # fetch what a module asks for.
        # ── GROW ON DEMAND: A MODULE THE CLOSURE MISSED IS ADDED, NOT BLAMED ────────────────
        #
        # The pair to the narrowing in S-closure. That closure follows LOAD-ORDER edges, which is
        # a static approximation of what a step reaches at RUNTIME -- a `C_` can dispatch into a
        # module no interface in the closure names. Without this branch the narrowing would turn
        # every such case into `Cannot find module: ouronet-ns.X` and the exclusion logic below
        # would then blame whichever live module NAMED it, which is how twenty healthy modules
        # once got reported as broken.
        #
        # Checked against `all_sources` -- the FULL live surface, kept precisely for this -- and
        # each name is added at most once, so a module that is genuinely absent from the chain
        # still terminates. Deliberately placed BEFORE the step-banner guard: a runtime miss
        # happens AFTER a banner has printed, so a branch sitting after that guard could never
        # fire for the case it exists to handle.
        #
        # TWO WORDINGS, ONE CAUSE -- and the second cost a whole round's simulation on 2026-12-26.
        # A name the sandbox does not hold is reported as `Cannot find module: ns.X` when it is
        # reached as a MODULE, and as `Module X has no such member: Y` when it is reached as a
        # QUALIFIED MEMBER (`OuronetIdsV1.IDX_AURYNDEX`). Only the first was matched, so an absent
        # INTERFACE-CONSTANT dependency fell straight past the grow-on-demand branch and into the
        # exclusion logic below, which blamed the modules that named it.
        #
        # OBSERVED: PureV81 ships two transactions that reship the live AppReads. `OuronetIdsV1`
        # is fetched and written to the sandbox directory but is named by no interface in the
        # closure, so it was never assembled into `_chain.pact`; `O-UI-ONE` and `O-UI-TWO` were
        # then reported as "already broken ON CHAIN today", and the round's own transaction 18
        # died on the same line. THE CHAIN SAID OTHERWISE: `O-UI-ONE.URC_IndexIds` -- the very
        # function that reads the constant -- executes on mainnet and returns the four pair ids.
        # A simulator that says a healthy live module is broken teaches the reader to discount it,
        # which is the one failure a pre-send check cannot afford.
        _mfa = re.search(r'Cannot find module: ([a-z][\w-]*)\.([\w|-]+)', origin[2] or "") if origin else None
        if not _mfa and origin:
            _mem = re.search(r'Module ([\w|-]+) has no such member', origin[2] or "")
            if _mem and _mem.group(1) in all_sources and _mem.group(1) not in cur_order:
                # synthesise the same shape the branch below consumes
                _mfa = re.match(r'(' + re.escape(ns) + r')\.(' + re.escape(_mem.group(1)) + r')',
                                f"{ns}.{_mem.group(1)}")
        if (_mfa and _mfa.group(1) == ns and _mfa.group(2) in all_sources
                and _mfa.group(2) not in cur_order and _mfa.group(2) not in excluded
                and _mfa.group(2) not in added_back):
            _add = _mfa.group(2)
            added_back.add(_add)
            # ITS OWN DEPENDENCIES COME WITH IT, or the next pass just asks for those instead.
            _need, _fr = {_add}, [_add]
            while _fr:
                _n2 = _fr.pop()
                for _d2 in deps_of(all_sources.get(_n2, ""), set(all_sources), ifaces_all):
                    if _d2 not in _need and _d2 not in cur_order:
                        _need.add(_d2); _fr.append(_d2)
            for _n2 in _need:
                sources.setdefault(_n2, all_sources.get(_n2, ""))
            cur_order = toposort(sources)
            spans = write_chain(cat_path, cur_order, sources)
            progress("closure", len(cur_order), len(cur_order), f"adding {_add}")
            print(f"  closure: ADDING {_add} (+{len(_need) - 1} dep(s)) -- reached at runtime "
                  f"but not named by\n           any interface in the closure; narrow by "
                  f"default, grow on demand")
            continue

        mfx = re.match(r'Cannot find module: ([a-z][\w-]*)\.', origin[2] or "") if in_chain else None
        if mfx and mfx.group(1) != ns:
            print(f"\n  NOT excluding anything -- the sandbox is MISSING A NAMESPACE, not the "
                  f"live module\n  that names it: {origin[2][:140]}")
            break
        if in_chain and re.search(r'Keyset failure|not found|No value found', origin[2]):
            print(f"\n  NOT excluding anything -- this failure is a gap in the SANDBOX, not in "
                  f"the live\n  module it points at: {origin[2][:140]}")
            break
        # ── CHAIN MODE: A STEP THAT FAILS IS THE ANSWER, NOT A BROKEN MODULE ────────────────
        #
        # THIS TORE THE SANDBOX APART, 2026-12-19, and the mechanism is worth stating because
        # the guard it defeats was written against exactly this family of mistake.
        #
        # In ROUND mode the round's transactions are their own `.pact` files, so "origin is in
        # `_chain.pact`" genuinely means "a LIVE module failed while loading" and excluding its
        # owner is right. CHAIN mode breaks that equivalence: a user step's code calls INTO a
        # live module, and that module's source IS `_chain.pact` — so a perfectly ordinary
        # business refusal (a failed `enforce`, a guard that says no) arrives looking exactly
        # like a module that will not load.
        #
        # Observed end to end: one step calling `UEV_Glyph` with a bad account raised
        # *"Address|Account does not conform to the DALOS Standard"*. The loop blamed `U|DALOS`,
        # removed it, and the next pass could not find it — so it removed `DALOS`, then `IGNIS`,
        # `BRD`, `INFO-ZERO` and onward. The run then reported `Cannot find module:
        # ouronet-ns.IGNIS`, which is true of the sandbox it had just dismantled and says
        # nothing whatever about the chain. Every chained simulation whose first step is refused
        # for a REAL reason would have collapsed this way and reported the collapse instead of
        # the reason.
        #
        # THE SIGNAL IS THE STEP BANNER. `build_chain_replay` prints `--- [n/N · label] ---`
        # before each step, and every one of them comes AFTER the virtual chain has loaded. So
        # if any banner appears, the chain stood up and the failure belongs to a transaction —
        # which is the thing being measured, not a fault to heal.
        if chain_spec is not None and re.search(r'--- \[\d+/\d+ · ', combined):
            break

        if in_chain:
            owner = module_at_line(spans, origin[1])
            if owner and owner not in excluded:
                excluded.append(owner)
                sources.pop(owner, None)
                cur_order = [n for n in cur_order if n != owner]
                spans = write_chain(cat_path, cur_order, sources)
                why = re.sub(r"\s+", " ", origin[2])[:120].strip()
                progress("heal", len(excluded), len(excluded), f"excluding {owner}")
                print(f"  excluding live module {owner} -- will not load: {why}")
                continue
        break
    if discovered:
        print(f"  (defined {len(discovered)} placeholder keyset(s) the live modules expect)")
    # REPEATED AFTER THE LOOP ON PURPOSE. The per-drop line above scrolls past under 500 lines of
    # capture output, and the consequence -- a table that reads EMPTY rather than erroring -- is
    # the one thing a reader of the step results cannot infer from them.
    if unseeded:
        print(f"\n  {len(unseeded)} HYDRATION FILE(S) NOT SEEDED -- their tables are EMPTY in "
              f"this run.\n  A step reading one of them may SUCCEED with a zero rather than "
              f"fail:")
        for _f, _w in unseeded:
            print(f"    {_f}  --  {_w[:120]}")
    # THE COUNT MUST REFLECT WHAT ACTUALLY LOADED. `len(order)` is what was PLANNED; after any
    # exclusion the sandbox is smaller, and reporting the planned number would overstate how much
    # live state the round was checked against -- in the one direction that matters.
    result["live"] = len(cur_order)
    if excluded:
        result["excluded_broken_on_chain"] = excluded
        # WHICH OF THEM THIS ROUND FIXES -- carried in the result, not just printed here.
        #
        # The two cases deserve opposite reactions and must not be reported as one. A module
        # excluded because it is broken on chain AND redeployed by this round is the round doing
        # its job: the exclusion is expected, and shipping is what ends it. A module excluded that
        # the round does NOT touch is a real caveat -- it means the round was verified against
        # less than live state and nothing here will fix that.
        #
        # Without this field a consumer can only show the pessimistic reading, which is how a
        # green 13/13 round came to carry a red line about the very module its last transaction
        # repairs.
        result["excluded_fixed_by_round"] = sorted(set(excluded) & round_declares)
        # "BROKEN ON CHAIN" IS THE WRONG CLAIM AND IT COST A ROUND'S CONFIDENCE, 2026-12-26.
        # These modules cannot be RE-LOADED FROM SOURCE onto a sandbox whose neighbours have moved
        # on. That is not the same as being broken, and on mainnet they are demonstrably fine: a
        # caller records its target's interface set at ITS OWN deploy, so a module deployed while
        # DALOS implemented V3 keeps dispatching after DALOS moves to V5. Proven twice -- in a
        # REPL (deployed-before-the-bump works, deployed-after fails) and against mainnet, where
        # `O-UI-ONE.URC_IndexIds` returns the four pair ids while binding `OuronetDalosV2`.
        #
        # The old wording sent a reader to investigate a live outage that did not exist. A
        # pre-send check that cries wolf is one people learn to click past, which is the only
        # failure mode it cannot survive.
        print(f"\n  {len(excluded)} live module(s) CANNOT BE RE-LOADED FROM SOURCE into the "
              f"sandbox and were excluded:\n    " + "\n    ".join(excluded)
              + "\n  (they are NOT broken on chain -- a deployed module keeps dispatching through "
                "a modref\n   typed against a superseded interface; only a RELOAD has to rebind. "
                "Pre-existing,\n   not caused by this round.)")
        if set(excluded) & round_declares:
            print("  NOTE: this round REDEPLOYS " + ", ".join(sorted(set(excluded) & round_declares))
                  + " -- the round is what fixes them.")
    seen = re.findall(r'--- \[([\w.\-]+)\] ---', combined)
    reached = len([n for n in names if n in seen])

    # ── CHAIN MODE REPORT ────────────────────────────────────────────────────────────────────
    #
    # A chain's verdict is PER STEP, not one bit for the run. The first failing step is the whole
    # answer -- it names which transaction of thirteen will refuse, and every step after it is
    # UNKNOWN rather than failed, because the chain stopped. Reporting those as failures would
    # blame twelve innocent transactions for one, which is the same attribution mistake this file
    # already documents for module exclusions.
    if chain_spec is not None:
        tx_ = _imp("txchain", os.path.join(TOOLS, "_txchain.py"))
        rows = tx_.parse_run(combined, chain_spec)
        ran = [x for x in rows if x["ok"]]
        total_gas = sum(x["gas"] or 0 for x in ran)
        print(f"\nCHAIN -- {len(ran)}/{len(rows)} step(s) executed on the virtual chain\n")
        for x in rows:
            if x["ok"]:
                # A STEP CAN PRINT ITS RESULT AND STILL HAVE NO GAS FIGURE -- the `@@GAS` marker
                # is a separate form, so a transaction that aborts between the two leaves the
                # result without a cost. Shown as `?`, never as 0: a zero would read as a free
                # transaction, which is the one thing it is not.
                g = f"{x['gas']:>9}" if x["gas"] is not None else f"{'?':>9}"
                print(f"  {x['n']:>2}. {x['label'][:44]:<44} {g} gas   "
                      f"-> {str(x['result'])[:60]}")
            elif x["ok"] is False:
                # THE STEP THAT BROKE, AND WHY -- printed here rather than left in the captured
                # buffer. Before 2026-12-19 this branch did not exist: a failed step rendered as
                # NOT REACHED and the REPL's own error was discarded, so every chain failure
                # read as "it did not run" with no cause anywhere.
                print(f"  {x['n']:>2}. {x['label'][:44]:<44} {'--':>9}       FAILED")
                print(f"      {str(x['result'])[:150]}")
            else:
                print(f"  {x['n']:>2}. {x['label'][:44]:<44} {'--':>9}       NOT REACHED")
        print(f"\n  {'EXEC GAS, whole chain':<48} {total_gas:>9}")
        # STATED, NOT IMPLIED. The size charge is seventh-power in the SIGNED envelope's bytes
        # (CLAUDE.md), which a REPL has no envelope to measure -- so this figure is execution
        # only, and a caller that presents it as "what the chain will charge" is overstating it.
        print("  (execution only -- the per-transaction SIZE charge belongs to the signed\n"
              "   envelope and is measured by a /local preflight, not by a REPL)")
        result["chain"] = rows
        result["chain_exec_gas"] = total_gas
        first_bad = next((x for x in rows if not x["ok"]), None)
        result["ok"] = first_bad is None and r.returncode == 0
        # THE REPLAY'S OWN ERROR TRAVELS WITH THE RESULT, always -- not only when it could be
        # attributed to a step. A failure during the virtual chain's own load has no step to
        # blame, and that is exactly the case where "no step reached" with no cause is least
        # useful. One field, set whenever the REPL said anything.
        _err = tx_.replay_error(combined)
        if _err:
            result["replay_error"] = _err
        if first_bad is not None:
            result["message"] = (f"chain stops at step {first_bad['n']} ({first_bad['label']})"
                                 + (f": {_err}" if _err else ""))
            print(f"\n  FIRST FAILING STEP: {first_bad['n']} -- {first_bad['label']}")
            if _err:
                print(f"  REASON: {_err}")
            # THE PACT THAT FAILED, SHOWN WITH THE REASON.
            #
            # A chain step is GENERATED -- by `chainSpecForWizard.ts`, from wizard state no reader
            # of this output has in front of them -- so "the reason" alone is only half a
            # diagnosis. Three separate step failures on 2026-12-19 each cost a full round trip to
            # the client to find out what the step actually said, and in two of the three the code
            # turned out to be fine, which the first line of this would have settled immediately.
            # Carried in the JSON result too, so the UI can render it next to the failing row.
            _bad_code = None
            if chain_spec is not None and 1 <= first_bad["n"] <= len(chain_spec.steps):
                _bad_code = str(chain_spec.steps[first_bad["n"] - 1].get("code") or "")
            if _bad_code:
                result["failing_code"] = _bad_code
                _shown = _bad_code if len(_bad_code) <= 600 else _bad_code[:600] + " ..."
                print(f"  THE STEP'S OWN PACT:\n    {_shown}")
        elif not result["ok"]:
            # EVERY STEP REPORTED AND THE RUN STILL FAILED. Rare, and it used to produce the
            # most confusing output of all: a table of green steps under a red verdict.
            result["message"] = ("the replay failed outside any step"
                                 + (f": {_err}" if _err else ""))
            print(f"\n  THE REPLAY FAILED OUTSIDE ANY STEP"
                  + (f" -- {_err}" if _err else ""))
        else:
            result["message"] = f"all {len(rows)} chained transaction(s) composed clean"
        progress("done", len(ran), len(rows), result["message"])
        if "--json" in sys.argv:
            print("@@RESULT " + json.dumps(result))
        return 0 if result["ok"] else 1

    if r.returncode == 0 and not names:
        # UNREACHABLE VIA THE NORMAL PATH -- the short-circuit near the top of `main` catches a
        # round whose every file is a data transaction. This covers the remaining way to get
        # here: a round directory with no `*.pact` at all. Kept because the thing being guarded
        # against is a GREEN VERDICT OVER AN EMPTY REPLAY, and that must not depend on one
        # earlier branch staying correct.
        result["ok"] = True
        result["nothing_to_replay"] = True
        result["message"] = "no deploy transaction was replayed, so nothing was proven"
        progress("done", 0, 0, "nothing to replay")
        print("\nROUND NOT SIMULATABLE -- 0 deploy transaction(s) were replayed. Nothing was "
              "proven; this is a SKIP, not a pass.")
    elif r.returncode == 0:
        result["ok"] = True
        result["message"] = "round composes clean on the live-built chain"
        progress("done", len(names), len(names), result["message"])
        print(f"\nROUND OK -- {len(names)} transaction(s) composed clean against live content.")
    else:
        # ATTRIBUTE THE FAILURE. Prefer the path Pact itself names; fall back to the last banner
        # that printed. A failure nobody can pin to a file sends people hunting the wrong thing --
        # that is exactly what happened on 2026-10-24.
        paths = re.findall(r'([^\s:()"]+\.pact):\d+:\d+', combined)
        failed = next((n for n in reversed(seen) if n in names), None)
        if not failed and paths:
            b = os.path.basename(paths[-1])
            failed = b if b in names else None
            if not failed:
                result["failed_in_live_source"] = paths[-1]
        result["failed_file"] = failed
        result["message"] = combined[-3000:]
        progress("done", reached, len(names), f"failed at {failed or 'an unattributed file'}")
        print(f"\nROUND FAILED at {failed or 'an unattributed file'} "
              f"({reached}/{len(names)} reached)\n")
        print(combined[-2500:])

    if "--json" in sys.argv:
        print("@@RESULT " + json.dumps(result))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())
