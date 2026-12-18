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
SCRATCH_SRC = """
(module {name} GOV
  @doc "THROWAWAY. Carries a chained simulation's captured return values across transaction \\
  \\boundaries -- see REPL/tools/_txchain.py. Never deployed to a real chain."
  (defcap GOV () true)
  (defschema slot v:string)
  (deftable pad:{{slot}})
  (defun put (k:string v:string) (write pad k {{"v": v}}) v)
  (defun get:string (k:string) (at "v" (read pad k)))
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


def build_chain_replay(spec, chain_load_lines, hydrate_files=(), gas_limit=2_000_000):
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

    sig = sigs_form(spec.signers)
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
            # The step's own return value, bound so the capture expression can reduce it, then
            # written to the scratchpad. `put` returns the value, so the step still PRINTS its
            # real result rather than a confirmation of the write.
            expr = cap["expr"].replace("RESULT", "__r")
            out.append(
                f'(print (format "@@STEP {n} {{}}" [(let ((__r {code})) '
                f'({SCRATCH}.put "{cap["name"]}" {expr}) __r)]))')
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


def parse_run(stdout, spec):
    """-> [{n, label, ok, result, gas}] -- what each step returned and what it cost.

    A step with no `@@STEP` line DID NOT RUN, which is different from running and failing: the
    chain stops at the first abort, so everything after it is `ok: None` (unknown) rather than
    `False` (refused). Reporting those as failures would blame nine innocent steps for one."""
    results = {int(m.group(1)): m.group(2) for m in STEP_RE.finditer(stdout)}
    gas = {int(m.group(1)): int(m.group(2)) for m in GAS_RE.finditer(stdout)}
    rows = []
    for n, step in enumerate(spec.steps, 1):
        ran = n in results
        rows.append({
            "n": n,
            "label": step.get("label") or f"step {n}",
            "ok": True if ran else None,
            "result": results.get(n),
            "gas": gas.get(n),
        })
    return rows
