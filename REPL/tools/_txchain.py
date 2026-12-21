#!/usr/bin/env python3
"""_txchain.py -- replay a CHAIN OF REAL USER TRANSACTIONS on the virtual chain.

Companion to `_livesandbox.py`, which builds a virtual chain from live SOURCE, and to
`_livetables.py`, which fills that chain's tables with live ROWS. This module is the third
piece: it turns an ordered list of Pact calls into a `.repl` that runs them AS SEPARATE
TRANSACTIONS, threads each one's return value into the next, and reports per-step gas.

    from _txchain import build_chain_replay, ChainSpec

── WHY SEPARATE TRANSACTIONS, AND NOT ONE COMPOSED PAYLOAD ──────────────────────────────────────
OuronetUI already composes a dependent chain into ONE `/local` payload and threads the ids through
a Pact `let*` (`src/lib/swp/simulateFullChainQueue.ts`). That is a real check and it proved its
worth. But a `let*` is ONE transaction, and three things a chained simulator exists to answer
cannot be answered inside one:

  PER-STEP GAS -- one transaction meters one number. "The whole chain costs X" does not tell you
    which step is the expensive one, nor whether any single step exceeds a block.
  PER-STEP IGNIS -- each `C_` builds its own OutputCumulator and Talos collects per transaction.
    Fused into one payload the collections merge, and a per-step price cannot be recovered.
  INTER-TRANSACTION STATE -- a guard that holds only because an EARLIER transaction committed is
    satisfied trivially inside a single one. A latch, a nonce, a one-shot flag: fused, they never
    get tested.

A `begin-tx`/`commit-tx` per step reproduces what the real send does. That is the point.

── HOW A VALUE CROSSES A TRANSACTION BOUNDARY ───────────────────────────────────────────────────
It cannot cross in a `let` -- the binding dies with the transaction, which is exactly why the
single-payload approach had to fuse them in the first place. And the generated script cannot be
re-written mid-run, because the whole chain is handed to `pact` as one file.

So the chain carries its own SCRATCHPAD: a tiny throwaway module, deployed into the sandbox ahead
of the run, with one table of `key -> string`. Step 1 writes the id it minted; step 2 READS it
back. The substitution in step 2's source is `(sim-scratch.get "swpair")` -- a call, not a baked
literal -- so nothing is ever guessed and the value is the chain's own real return.

This mirrors `simulateFullChainQueue.ts`'s `threadOne` idiom deliberately, including its loudness:
a placeholder that appears zero times is left alone, and one that appears MORE than once raises
rather than being substituted twice. A silently mis-threaded id would produce a confident green
result for a transaction nobody is going to send.

── WHAT THE SIGNERS PROVE, AND WHAT THEY DO NOT ─────────────────────────────────────────────────
`env-sigs` takes the real public keys and the real capability list, so the sandbox enforces
keysets and CAPABILITY SCOPING exactly as the chain does -- including the one thing that has
actually broken live flows: a key scoped to a capability cannot also satisfy a bare
`enforce-guard`, so a short codex has nowhere to put the second signature. That IS reproduced
here, because it is a property of the scoping and not of the cryptography.

What is NOT proven is cryptographic validity -- `env-sigs` names keys, it does not verify
signatures. That half is already covered, separately and for real, by OuronetUI's
`preflightSigned` (`/local?preflight=true&signatureVerification=true`). The two instruments are
complementary and neither replaces the other: this one proves the chain COMPOSES and what it
COSTS; preflight proves the command is VALID. Claiming either does both is the failure mode.
"""
import json, os, re

SCRATCH = "sim-scratch"

# The scratchpad module. `GOV` is a bare `true` on purpose: it exists for the length of one
# simulation, owns no value, and a governance gate on it would only ever be something to satisfy.
#
# THE SLOT IS UNTYPED, AND THAT IS LOAD-BEARING. It was `v:string`, with `put (k:string v:string)`
# -- which silently assumed every captured value is a string. It is not: a Talos issuance returns
# a LIST. `TS01-C3.SWP|C_IssueStandard:list` hands back `[swpair token-lp ...]`, and the pool
# wizard captures the WHOLE list on purpose, because the pool queue needs `(at 0 ...)` while the
# farm tail needs `(at 1 ...)` and a step may carry only ONE `capture`. Against a string slot that
# is an immediate
#
#     Runtime typecheck failure, argument is list, but expected type string
#
# at step 1 of 14, reported against `_replay.repl` -- correctly, since the fault really was in the
# generated step rather than in any live module, but naming the SCRATCHPAD'S type rather than the
# capture that overflowed it. The two halves of this feature were written against different
# assumptions about what a capture may hold, and nothing checked that they agreed.
#
# Measured: an untyped field round-trips a list intact -- `(at 1 (get "k"))` returns `y` for
# `["x" "y" "z"]` -- and leaves a plain string exactly as it was, so widening costs nothing.
SCRATCH_SRC = """
(module {name} GOV
  @doc "THROWAWAY. Carries a chained simulation's captured return values across transaction \\
  \\boundaries -- see REPL/tools/_txchain.py. Never deployed to a real chain."
  (defcap GOV () true)
  (defschema slot v)
  (deftable pad:{{slot}})
  (defun put (k:string v) (write pad k {{"v": v}}) v)
  (defun get (k:string) (at "v" (read pad k)))
)
(create-table {name}.pad)
""".strip()


class ChainSpec:
    """One chained simulation.

    steps      [{label, code, capture?}]  -- `capture` is {name, expr}, where `expr` is Pact that
                                            reduces the step's own result (bound as `RESULT`) to
                                            the string to remember, e.g. `(at 0 RESULT)`.
    signers    [{key, caps?}]             -- `caps` entries are raw Pact cap forms as strings.
    """

    def __init__(self, ns, steps, signers=None, hydrate=None, substitute_guards=False):
        self.ns = ns
        # DECLARED BY THE CHAIN, not by a command line. A chain that needs account rows needs the
        # substitution; one that is testing authorisation must NOT have it. Only the spec's author
        # knows which, so it travels with the spec. See `_livetables.SUBSTITUTE`.
        self.substitute_guards = bool(substitute_guards)
        self.steps = list(steps)
        self.signers = list(signers or [])
        # ACCEPTED, AND DELIBERATELY IGNORED SINCE 2026-12-19. `_livesandbox.py` now captures the
        # WHOLE live database -- every table of every module, in every namespace -- so there is
        # no list to get wrong. It is kept on the spec only so older specs and clients still
        # parse; nothing reads it. Do not reintroduce a reader: the reason it went is that a
        # caller cannot enumerate the rows its own entrypoints will touch, and a miss did not
        # degrade a run, it destroyed it. See `_livesandbox.py` S7 for the measurement.
        self.hydrate = list(hydrate or [])
        for i, s in enumerate(self.steps):
            if not s.get("code"):
                raise ValueError(f"step {i} has no `code`")

    @staticmethod
    def from_json(path_or_obj):
        obj = (json.load(open(path_or_obj, encoding="utf-8"))
               if isinstance(path_or_obj, str) else path_or_obj)
        return ChainSpec(obj.get("namespace", "ouronet-ns"), obj["steps"],
                         obj.get("signers"), obj.get("hydrate"),
                         obj.get("substituteGuards", False))


PLACEHOLDER = re.compile(r"\{\{([A-Za-z0-9_\-]+)\}\}")

#;;Must match `_livetables.SUB_KEY` exactly -- it is the only key in every placeholder
#;;keyset that file writes. Duplicated rather than imported because `_livetables` is
#;;loaded dynamically by `_livesandbox` and importing it here would invert that.
SUBSTITUTED_GUARD_KEY = "SANDBOX-SUBSTITUTED-GUARD"


def thread(code, known):
    """Replace every `{{name}}` with a read from the scratchpad.

    THE QUOTES ARE PART OF THE PLACEHOLDER, and getting that wrong was the first bug this
    generator produced. A chained step names an id where a STRING is expected, so the template is
    written `"{{swpair}}"` -- quoted. Substituting only the braces leaves

        (SWP|C_SetFee "(sim-scratch.get "swpair")" 0.3)

    which is not a call at all: it is the literal string `(sim-scratch.get ` followed by a syntax
    error. The replacement therefore consumes the surrounding quotes, exactly as
    `simulateFullChainQueue.ts`'s own `threadOne` does -- the same fix, arrived at the same way.

    A BARE `{{name}}` (no quotes) is also accepted, for a non-string argument position, but is
    checked separately so the two cannot be confused.

    RAISES on an unknown name rather than leaving the placeholder in place. A `{{swpair}}` that
    survives into the emitted Pact becomes a plain string literal that happens to look like a
    template -- the call would run, against an id that does not exist, and the failure would name
    a missing pool rather than a missing capture."""
    used = []
    for m in PLACEHOLDER.finditer(code):
        name = m.group(1)
        if name not in known:
            raise ValueError(
                f"step references {{{{{name}}}}} but no earlier step captures it "
                f"(captured so far: {sorted(known) or 'nothing'})")
        used.append(name)
    out = code
    for name in sorted(set(used)):
        read = f'({SCRATCH}.get "{name}")'
        quoted = '"{{' + name + '}}"'
        bare = "{{" + name + "}}"
        # QUOTED FIRST, then whatever bare occurrences remain -- the reverse order would strip
        # the braces and leave an orphan pair of quotes around a call.
        out = out.replace(quoted, read)
        out = out.replace(bare, read)
    return out, used


def sigs_form(signers):
    """`(env-sigs [...])` carrying the real keys and their real capability scoping.

    A signer with NO `caps` key signs UNSCOPED (Pact's `[]` means "no capabilities", which is the
    bare signature a plain `enforce-guard` requires). A signer WITH caps is scoped to exactly
    those. The distinction is the whole reason this is emitted rather than blanket-signed: a
    sandbox that signs everything unscoped cannot reproduce the failure that a scoped key is not
    a bare one."""
    if not signers:
        return None
    rows = []
    for s in signers:
        caps = s.get("caps") or []
        rows.append('{"key": "%s", "caps": [%s]}' % (s["key"], " ".join(caps)))
    return "(env-sigs [" + " ".join(rows) + "])"


def build_chain_replay(spec, chain_load_lines, hydrate_files=(), gas_limit=2_000_000,
                       sandbox_key=None):
    """-> the `.repl` text for the whole chained simulation.

    `chain_load_lines` is whatever `_livesandbox` already emits to stand the virtual chain up
    (sandbox bootstrap, keysets, the concatenated live sources). This appends the scratchpad, the
    hydration, and one transaction per step -- it does not re-derive any of that."""
    out = list(chain_load_lines)

    # GAS METERING MUST BE TURNED ON, and that it is off by default is why the first run of this
    # generator reported `@@GAS 1 0` for every step. `env-gas` exists without a gas MODEL, and
    # with no model installed it counts nothing and still answers -- a zero that looks like a
    # measurement. Measured directly: `(env-gasmodel "table")` + `(env-gaslimit ...)` turns
    # `(+ 1 2)` from 0 into 2.
    #
    # `table` is the real Pact gas table, not an estimate, so a step's figure here is comparable
    # to what the chain charges for EXECUTION. It is NOT the whole transaction cost: the size
    # charge (seventh-power in bytes, see CLAUDE.md) is a property of the signed envelope and
    # belongs to the preflight, not to a REPL. Stated rather than silently conflated.
    # THE GAS MODEL IS GLOBAL; THE LIMIT IS NOT SET HERE. Setting both at this point was the
    # first version and it broke the run outright: `_livesandbox`'s own preamble declares
    # `(env-gaslimit 900000000)` because loading 550 live sources genuinely costs ~10.3M gas, and
    # lowering the ceiling afterwards does NOT reset the counter -- the chain load's 10.3M is
    # still on it, so the very next form died with
    #     Gas limit "2000000" exceeded: 10330748
    # naming the four-line scratchpad module as the culprit. A limit is only meaningful after the
    # counter is zeroed, so both live per step, in that order, below.
    out += ["", ";; ===== gas metering =====", '(env-gasmodel "table")']

    out += ["", ';; ===== scratchpad (carries captured ids across transactions) =====',
            '(begin-tx "sim scratchpad")', f'(namespace "{spec.ns}")',
            SCRATCH_SRC.format(name=SCRATCH), "(commit-tx)"]

    for hf in hydrate_files:
        out += ["", f';; ===== live rows: {os.path.basename(hf)} =====',
                '(begin-tx "hydrate from live")', f'(load "{os.path.abspath(hf)}")', "(commit-tx)"]

    # ── THE SUBSTITUTED-GUARD KEY MUST BE ABLE TO SIGN, OR SUBSTITUTION IS A GUARANTEED REFUSAL
    #
    # Found 2026-12-19 while diagnosing a chain that failed at step 1 with no reason given.
    # `_livetables.py` replaces every CAPABILITY and USER guard it hydrates with a placeholder
    # keyset whose only key is `SANDBOX-SUBSTITUTED-GUARD` -- they cannot be reconstructed
    # outside their owning module, and without substitution the account table is excluded and
    # nothing user-facing can be simulated at all. Measured on one probe: 18 such columns in
    # `DALOS` alone.
    #
    # THAT KEY WAS IN NO `env-sigs`. So every `enforce-guard` against a substituted column did
    # not degrade to a formality -- it degraded to a CERTAIN FAILURE, and silently, because the
    # column still looks like a guard. The practical effect is that no flow whose executor is a
    # SMART account (capability-guarded) and no account carrying a composite custody guard (a
    # `u:` user guard -- the very thing PureV74 just enabled) could be simulated at all. They
    # would fail at the first ownership check with an error nobody could attribute.
    #
    # Adding it UNSCOPED makes those checks pass, which is the honest behaviour: the tool
    # already states, in `_livetables.emit_repl`'s own banner, that any check against a
    # substituted column is a formality. A formality that always fails is not a formality, it is
    # a false negative -- and a false negative in a simulator is the expensive direction, since
    # it tells you a sound transaction will be refused.
    #
    # ONLY WHEN SUBSTITUTION IS ON. A spec that opted out is testing real authorisation, and
    # handing it a skeleton key would silently void exactly what it asked for.
    signers = list(spec.signers)
    if spec.substitute_guards:
        signers.append({"key": SUBSTITUTED_GUARD_KEY})
    # THE SANDBOX'S OWN KEY MUST STAY SIGNED, AND ADDING THE SUBSTITUTED ONE IS WHAT DROPPED IT.
    #
    # Regression introduced 2026-12-19 by the block directly above. `sigs_form` returns None for
    # an EMPTY signer list, and that emptiness was load-bearing: with no `(env-sigs ...)` per
    # step, every transaction inherited the preamble's
    #
    #     (env-sigs [{"key": "<sandbox key>", "caps": []}])
    #
    # Appending the substituted key made the list non-empty, so a per-step `env-sigs` was emitted
    # for the first time -- and `env-sigs` REPLACES, it does not extend. The sandbox key vanished
    # from every step.
    #
    # That breaks everything keyset-guarded, which in this sandbox is EVERYTHING: Stage00 defines
    # all 19 namespace keysets as `sandbox-any`, a keys-all over that one key. So a perfectly
    # ordinary ownership check -- `dh_ah-keyset` guarding the account that owns a farm --
    # failed as `Keyset failure (keys-all): [1a4e15d3...]`, naming the key the sandbox had just
    # stopped signing with. Same shape as the substituted-guard bug it was introduced by: a gate
    # that can NEVER pass is a false negative, not a safety margin.
    #
    # Gated on substitution for the same reason as above: a spec testing real authorisation
    # asked not to be handed a skeleton key.
    if spec.substitute_guards and sandbox_key:
        signers.append({"key": sandbox_key})
    sig = sigs_form(signers)
    known = set()
    out += ["", ";; ===== the chain =====" ]
    for n, step in enumerate(spec.steps, 1):
        label = step.get("label") or f"step {n}"
        code, _ = thread(step["code"], known)
        cap = step.get("capture")
        out.append("")
        out.append(f'(print "--- [{n}/{len(spec.steps)} · {label}] ---")')
        out.append(f'(begin-tx "{label}")')
        out.append(f'(namespace "{spec.ns}")')
        if sig:
            out.append(sig)
        # GAS IS ZEROED PER TRANSACTION, which is what makes the figure a PER-STEP one. `env-gas`
        # accumulates across a REPL run otherwise, so without this every step would report the
        # running total and the last one would look like the only expensive one.
        # ZERO, THEN CAP -- in that order, and both per step. Zeroing makes the figure this
        # step's own; capping afterwards makes the run answer a second question for free: does
        # this transaction fit in a block? A step that exceeds `gas_limit` fails HERE, which is
        # exactly what it would do on chain, rather than passing in a sandbox with no ceiling.
        out.append("(env-gas 0)")
        out.append(f"(env-gaslimit {gas_limit})")
        if cap:
            # PRINT THE RESULT BEFORE STORING IT, and that ordering is the whole point.
            #
            # This used to be one nested expression -- `(print (format ... [(let ((__r CODE))
            # (put ...) __r)]))` -- so the `put` ran BEFORE the `print`. If the write failed, no
            # `@@STEP` line was ever emitted and the step read as "the call failed", with the
            # error pointing at this generated line and the VALUE -- the only thing that explains
            # a write failure -- never shown at all. Met on 2026-12-19 as
            #
            #     Expected Pact Value, got closure or table reference  [_replay.repl:342]
            #
            # at step 10 of 14, which says a value was unstorable without saying which value.
            # Printing first means the result is on the transcript even when the capture is what
            # blows up, so the next failure of this kind is diagnosed from the run that produced
            # it rather than from a reproduction.
            #
            # The ordering is safe: both forms are inside ONE `let` in ONE transaction, so a
            # failed `put` still aborts the step exactly as before. Only the evidence changes.
            expr = cap["expr"].replace("RESULT", "__r")
            out.append(
                f'(let ((__r {code})) '
                f'(print (format "@@STEP {n} {{}}" [__r])) '
                f'({SCRATCH}.put "{cap["name"]}" {expr}))')
            known.add(cap["name"])
        else:
            out.append(f'(print (format "@@STEP {n} {{}}" [{code}]))')
        out.append(f'(print (format "@@GAS {n} {{}}" [(env-gas)]))')
        out.append("(commit-tx)")
    out.append("")
    return "\n".join(out) + "\n"


# PACT'S `print` WRAPS ITS OUTPUT IN QUOTES, so the marker is not at line start. The first
# version of these anchored with `^` and matched NOTHING while the markers were plainly visible
# in the output -- a parser that silently finds zero rows reports a chain that "did not run"
# instead of one that ran fine, which is the worst possible direction for this to fail in.
# ONLY A `print` LINE COUNTS, and that is why both patterns require the opening quote.
#
# When a step aborts, Pact ECHOES THE SOURCE of the failing form -- which contains the marker,
# because the marker is in the `format` template. A pattern that matched the marker anywhere
# therefore read `@@STEP 3 {}" [(length (keys ...))]))` out of an error echo and reported it as
# step 3's RESULT. The step had failed. Requiring the leading `"` distinguishes output from
# echoed source, since `print` emits a quoted string and the echo does not.
STEP_RE = re.compile(r'^"@@STEP (\d+) (.*?)"$', re.M)
GAS_RE = re.compile(r'^"@@GAS (\d+) (\d+)"$', re.M)


#;;A Pact load error, as the REPL prints it:
#;;    _replay.repl:71:31: Module ouronet-ns.DALOS has no such member: UR_AccountExist
#;;     71 | (print (format "@@STEP 1 {}" [...]))
#;;        |                                ^^^^
#;;The FIRST line is the whole diagnosis; the carets are decoration. Anchored on `.repl:` so it
#;;cannot match a line of ordinary output that happens to contain a colon.
#;;MATCHES A `.pact` ORIGIN AS WELL AS A `.repl` ONE, and that correction is the point.
#;;The first version anchored on `.repl:` alone, reasoning that the chain's steps live in
#;;`_replay.repl`. They do -- but the FAILURE does not: a step calling into the virtual chain
#;;reports its origin against `_chain.pact`, which is where the module code actually is. So a
#;;real, located, perfectly readable error was skipped and the operator got the fallback
#;;"the replay aborted (no located Pact error)" -- a sentence that says the tool found nothing
#;;while the thing it was looking for sat in the buffer. `_livesandbox.ORIGIN_RE` has matched
#;;`.pact` origins since it was written; this one simply did not look.
REPL_ERROR_RE = re.compile(r"^(\S+\.(?:repl|pact)):(\d+):(\d+):\s*(.+)$", re.M)


def replay_error(stdout):
    """The REPL's own error text, or None.

    EXISTS BECAUSE THE ERROR WAS BEING THROWN AWAY. `_livesandbox.py` captures the replay's
    output and prints only the parsed step table, so a chain that failed reported
    *"NOT REACHED"* against every step and no reason anywhere -- in the tool, in the API, and on
    the screen. The cause was sitting in the captured buffer the whole time. Found 2026-12-19
    when a failing run had to be reproduced by hand and the generated script re-run outside the
    tool to read one line of stderr.

    Returns the FIRST error, because the REPL stops at it and anything after is consequence."""
    out = stdout or ""
    hits = REPL_ERROR_RE.findall(out)
    if hits:
        # THE **LAST** ORIGIN, not the first -- same choice `_livesandbox.error_origin` makes and
        # for the same reason: the heal loop retries, so earlier passes leave their own errors in
        # the buffer. The final pass's error is the one that actually stopped the run.
        path, line, _col, msg = hits[-1]
        base = os.path.basename(path)
        # The FILE is part of the diagnosis: `_chain.pact` means the failure is inside a live
        # module, `_replay.repl` means it is in the step's own call. Cheap to say, and it is the
        # first thing anyone asks next.
        return f"{msg.strip()}  [{base}:{line}]"
    if "Load failed" in out:
        # NO LOCATED ERROR. Rather than a bare apology, hand back the last few non-empty lines
        # before the abort -- Pact does not always locate a failure, and raw tail beats silence.
        tail = [l.strip() for l in out.splitlines() if l.strip()][-4:]
        joined = " / ".join(x for x in tail if x != "Load failed")
        return (f"the replay aborted: {joined}"[:400] if joined
                else "the replay aborted (no located Pact error)")
    return None


def parse_run(stdout, spec):
    """-> [{n, label, ok, result, gas}] -- what each step returned and what it cost.

    THE TRI-STATE, AND THE CORRECTION THAT MADE IT MEAN ANYTHING (2026-12-19).

    A step with no `@@STEP` line did not COMPLETE. The original reading of that was "did not
    run", so every such step became `ok: None` -- and that collapsed the one distinction this
    tri-state exists for. A chain stops at its first abort, so the first step that failed to
    report is not unknown at all: **it is the one that failed**, and the REPL has just printed
    why. Only the steps AFTER it are genuinely unreached.

    Reported as `ok: None` across the board, a failing step 1 rendered as
    *"0 passed, 14 never reached"* -- which says the chain never started when in fact it started
    and was refused, and hides the only fact the operator needed.

    So: `True` up to the break, `False` ON the break (carrying the REPL's own error as
    `result`), `None` after it. Blaming the later steps is still the mistake it always was; the
    fix is to stop exonerating the first one."""
    results = {int(m.group(1)): m.group(2) for m in STEP_RE.finditer(stdout)}
    gas = {int(m.group(1)): int(m.group(2)) for m in GAS_RE.finditer(stdout)}
    err = replay_error(stdout)
    # THE BREAK IS THE FIRST NON-REPORTING STEP, and only when something actually went wrong.
    # A clean run has no break; a run where every step reported but the process still failed
    # has no step to blame either, and inventing one would be worse than the silence it replaces.
    missing = [n for n in range(1, len(spec.steps) + 1) if n not in results]
    broke_at = missing[0] if (missing and err) else None
    rows = []
    for n, step in enumerate(spec.steps, 1):
        ran = n in results
        rows.append({
            "n": n,
            "label": step.get("label") or f"step {n}",
            "ok": True if ran else (False if n == broke_at else None),
            "result": results.get(n) if ran else (err if n == broke_at else None),
            "gas": gas.get(n),
        })
    return rows
