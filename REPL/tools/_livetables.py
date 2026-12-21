#!/usr/bin/env python3
"""_livetables.py -- HYDRATE the virtual chain's tables with REAL LIVE ROWS.

    python3 REPL/tools/_livetables.py --probe ouronet-ns.DALOS            list its tables + row counts
    python3 REPL/tools/_livetables.py --module DALOS --out hydrate.repl   emit a seeding script
    python3 REPL/tools/_livetables.py --module DALOS --keys "Σ.W" --out h.repl   only those rows

WHY THIS EXISTS -- IT REMOVES THE ONE LIMIT `SPEC-round-simulator.md` RECORDED AS PERMANENT.

`_livesandbox.py` builds a virtual chain from live SOURCE (`list-modules` + `describe-module`)
and replays a round on it. S5.3 of that spec then states the limit, and `_livesandbox.py` prints
it to the operator verbatim:

    "It cannot judge a function call: the sandbox's tables come up EMPTY, so such a transaction
     either aborts on its own guard or silently no-ops, and neither outcome tells you anything
     about the real chain."

The REASON the spec gives for that is correct and is about table CREATION: `describe-module`
returns the source AS DEPLOYED, an upgrade whose `create-table` forms were stripped, so the
sandbox recreates the declarations and gets no rows. What the spec never asked is whether the
ROWS THEMSELVES are readable. They are.

MEASURED 2026-12-17 against node1.stoachain.com, and this is the whole basis of this tool --
a cross-module `keys` and a cross-module `read` both SUCCEED from an unsigned `/local`:

    (keys   ouronet-ns.DALOS.DALOS|PropertiesTable)   -> ["DalosInformation"]        40,001 gas
    (read   ouronet-ns.DALOS.DALOS|PropertiesTable "DalosInformation")
            -> {"treasury-static-tds":250,"golden-stoa-id":"GSTOA-8Nh-JO8JO4F5",...}    159 gas
    (length (keys ouronet-ns.DALOS.DALOS|AccountTable))  -> 232

Pact scopes a `deftable` to its module for WRITES; a top-level READ of a fully-qualified table is
permitted, and the chain answers. So "the tables come up empty" was never a chain limit -- it was
a limit of what the bootstrap asked for. The access was there the whole time.

WHAT THAT UNLOCKS, AND WHY IT IS THE POINT. With real rows under it, the virtual chain can replay
a CHAIN OF REAL USER TRANSACTIONS -- not just deploys -- as separate transactions, in order, each
seeing the previous one's writes, with real guards to satisfy and real IGNIS to collect. That is
a strictly stronger instrument than composing the same calls into one `/local` payload with a
`let*` (what `src/lib/swp/simulateFullChainQueue.ts` does in OuronetUI), because a `let*` is ONE
transaction: it cannot show a per-step gas figure, cannot show a per-step IGNIS charge, and
cannot exercise a guard that only holds between transactions.

── TYPE FIDELITY IS THE REAL WORK, AND IT IS WHY THIS EMITS PACT RATHER THAN JSON ───────────────
A row read back over `/local` is JSON, and JSON cannot tell an `integer` from a `decimal` -- but
Pact's own encoding CAN, and does: it tags them (`{"int":5}`, `{"decimal":"0.9"}`,
`{"time":"..."}`). So the round-trip is exact rather than inferred, and `pact_lit()` below is a
total function over those tags with one deliberate property: AN UNRECOGNISED SHAPE RAISES. It does
not fall back to a plausible literal. A silently wrong decimal in a seeded balance would make the
simulator confidently wrong about money, which is worse than a simulator that refuses to start.

── WHAT IS DELIBERATELY NOT DECIDED HERE ────────────────────────────────────────────────────────
WHICH rows to pull. That is the caller's problem and it has to be, because the answer differs by
two orders of magnitude: `DALOS|PropertiesTable` has 1 row and `DALOS|AccountTable` has 232, while
an AQP score table can hold tens of thousands. This tool pulls what it is ASKED for -- a module, a
table, or an explicit key list -- and reports the count so the caller can decide. A tool that
guessed "all of it" would be unusable on the tables that matter most.
"""
import base64, decimal, hashlib, io, json, os, re, sys, time, urllib.error, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOLS = os.path.join(ROOT, "REPL", "tools")


def _imp(name, path):
    import importlib.util
    sp = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(sp)
    sys.modules[name] = m
    sp.loader.exec_module(m)
    return m


NODE = ("https://node1.stoachain.com/chainweb/0.0/stoa/chain/0/pact/api/v1/local")


def _rpc():
    """Borrow the probe that already exists -- the same one `_livesandbox.py` borrows.

    Used for `describe-module` only. Row reads go through `rpc_exact` below, for the reason
    stated there."""
    return _imp("registry_livetables", os.path.join(TOOLS, "_registry.py")).rpc


def rpc_exact(code, gas=100_000_000):
    """A `/local` read that does NOT lose a decimal digit.

    MEASURED 2026-12-17, and it is why this cannot reuse `_registry.rpc`: Pact does not tag every
    decimal. `DALOS|PricesTable[blue].price` comes back as the bare JSON number `2.5`, and
    `DALOS|GasManagementTable[VirtualGasData].virtual-gas-spent` as `691226.71498` -- no
    `{"decimal": ...}` wrapper anywhere. Any JSON parser that turns those into a float has already
    lost the chain's exact digits by the time this tool sees them, and a seeded balance that is
    wrong in the last place is a simulator that is confidently wrong about money.

    `parse_float=decimal.Decimal` keeps the LITERAL TEXT the node sent. Nothing downstream ever
    converts it; `pact_lit` emits the same digits straight back out."""
    cmd = json.dumps({
        "networkId": "stoa", "payload": {"exec": {"data": {}, "code": code}}, "signers": [],
        "meta": {"gasLimit": gas, "chainId": "0", "gasPrice": 1e-8, "sender": "",
                 "ttl": 600, "creationTime": int(time.time()) - 60},
        "nonce": str(time.time())}, separators=(",", ":"))
    digest = hashlib.blake2b(cmd.encode(), digest_size=32).digest()
    body = json.dumps({"cmd": cmd,
                       "hash": base64.urlsafe_b64encode(digest).decode().rstrip("="),
                       "sigs": []}).encode()
    req = urllib.request.Request(NODE, data=body, headers={"Content-Type": "application/json"})
    for attempt in range(4):
        try:
            raw = urllib.request.urlopen(req, timeout=90).read().decode()
            break
        except (urllib.error.URLError, TimeoutError, ConnectionError) as exc:
            if attempt == 3:
                raise SystemExit(f"_livetables: node unreachable -- {str(exc)[:120]}")
            time.sleep(2 * (attempt + 1))
    result = json.loads(raw, parse_float=decimal.Decimal).get("result", {})
    if result.get("status") == "success":
        return result.get("data")
    return ("ERR", str((result.get("error") or {}).get("message", "?"))[:200])


# ── Pact literal encoding ────────────────────────────────────────────────────────────────────

# ── Capability-guard substitution ────────────────────────────────────────────────────────────
#
# A capability guard (`{"cgName": "ouronet-ns.OUROBOROS.ORBR|GOV", "cgArgs": [...]}`) can only be
# rebuilt by `create-capability-guard` INSIDE the owning module, so no seeding script can emit
# one. That is not a corner case: `DALOS|AccountTable.governor` is a capability guard, and the
# account table is the single most important table there is for simulating a user transaction.
#
# So there are two honest options and no third. Either the account table stays empty -- in which
# case nothing user-facing can be simulated at all, which is the limit this tool exists to remove
# -- or a PLACEHOLDER guard stands in, and the substitution is declared.
#
# `--substitute-guards` takes the second, on exactly the reasoning SPEC S5.2 already applies to
# placeholder keysets: *"The question this tool answers is 'does this round compose against live
# code', not 'is the operator authorised'. Authority is proven by the real signature on the real
# send."* The same holds one layer down. What must never happen is the substitution being
# SILENT, because a guard that always passes turns an authorisation test into a formality -- the
# exact shape of the shadowed-gate defect this repo already documents for defcap ordering.
#
# It is therefore OFF by default, every substituted column is listed in the emitted script and in
# the run's own report, and a caller that wants to prove authorisation must not use it.
# Settable by an importing tool (`_livesandbox.py` reads it from the chain spec) as well as by
# the flag, because a chained simulation declares its own needs in its spec rather than on a
# command line the UI never writes. `set_substitute()` exists so the override is a named act and
# not a reach into another module's globals.
SUBSTITUTE = "--substitute-guards" in sys.argv
# The sandbox's own namespace key -- already defined as a placeholder keyset there, so a
# substituted guard resolves rather than dangling. Read from the tree by `_livesandbox.py`;
# repeated as a literal here would be a third copy of a value that already exists in two places.
SUB_KEY = "SANDBOX-SUBSTITUTED-GUARD"
LAST_SUBS = []


def set_substitute(on):
    """Turn capability-guard substitution on or off from an importing tool."""
    global SUBSTITUTE
    SUBSTITUTE = bool(on)


class Unencodable(Exception):
    """A value whose Pact type cannot be recovered from its JSON. Raised, never guessed."""


def dec_lit(v):
    """A Pact DECIMAL literal -- plain notation, always, and never scientific.

    CAUGHT BY THE PARSE TEST, 2026-12-17, not by review. `str(Decimal)` switches to exponential
    form below ~1e-6, and the live chain really holds such values:
    `DALOS|AccountTable[...].ouroboros.balance` is `1.6E-17`. Pact has NO scientific-notation
    decimal literal, so the emitted row failed to parse with `Expected: ['}']` -- a syntax error,
    which is the good case. The bad case is the one this function also prevents: `format(.., 'f')`
    on an integral value yields no point at all, and a point-less literal parses as an INTEGER and
    is rejected by the column's own type check.

    Decimal arithmetic is never performed here. The digits are the node's own (see `rpc_exact`);
    this only chooses how to spell them."""
    t = format(decimal.Decimal(v), "f")
    return t if "." in t else t + ".0"


def _esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def pact_lit(v, path="row", declared=None, sink=None):
    """(see below) -- `sink`, when given, is `(env_data_dict, substitution_log)`. A keyset or a
    substituted capability guard appends itself there and returns its `read-keyset` literal in
    place, so a guard NESTED inside a list or an object resolves at its own depth. The first
    design returned a tuple sentinel for the caller to unwrap, which worked only at the top level
    of a row and raised on `m-policies:[guard]` -- a list of them."""
    # JSON from `/local` -> the Pact source literal that reconstructs the SAME typed value.
    """JSON from `/local` -> the Pact source literal that reconstructs the SAME typed value.

    `declared` is the field's type AS THE SCHEMA DECLARES IT, and where it is known it OUTRANKS
    anything inferable from the wire. That inversion is the whole correctness argument of this
    module: Pact tags a decimal SOMETIMES (`{"decimal":"0.9"}`) and sometimes sends a bare number
    (`2.5`), so the wire cannot distinguish `integer` from `decimal` and the schema always can.
    Sniffing was the first design and it mis-typed two of DALOS's seven tables on the first run.

    The `raise` at the bottom is load-bearing: see this module's header on why a fallback would be
    worse than a refusal."""
    # DECIMAL BY DECLARATION. `decimal.Decimal` carries the node's literal digits (see
    # `rpc_exact`); `int` reaches here for a decimal column whose value happens to be integral,
    # and a Pact decimal literal must carry a point or it parses as an integer.
    if declared == "decimal" and isinstance(v, (decimal.Decimal, int)) and not isinstance(v, bool):
        return dec_lit(v)
    if declared == "integer" and isinstance(v, int) and not isinstance(v, bool):
        return str(v)
    if isinstance(v, decimal.Decimal):
        # UNDECLARED AND UNTAGGED. Known to be fractional (the parser only produces a Decimal for
        # a JSON float), so `decimal` is not a guess -- but an integral decimal in the same column
        # would arrive as `int` and be indistinguishable, so this is reported, not relied on.
        return dec_lit(v)
    if v is True:
        return "true"
    if v is False:
        return "false"
    if isinstance(v, str):
        return f'"{_esc(v)}"'
    if isinstance(v, list):
        # STRIP BOTH BRACKETS. `[integer]` -> `integer`; `[[integer]]` -> `[integer]`, so a
        # nested list keeps its declaration one level down. This used to strip only the LEADING
        # bracket, yielding `integer]`, which matches no leaf case in this function -- so EVERY
        # typed list column fell through to the untyped path and an integral value in a
        # `[decimal]` (or any integer in a `[integer]`) was refused as "untyped integer ...
        # schema not resolved". The symptom looked like a missing schema, which is why it was
        # read as a hydration-scope problem rather than a parser bug.
        # A STRUCTURAL list type is a ONE-ELEMENT LIST whose member is the element's own type
        # (see `_resolve_type`) -- that is the form `schema_types` now returns, and it is what
        # lets a list of objects, or a list of lists, keep typing its contents.
        inner = None
        if isinstance(declared, list) and declared:
            inner = declared[0]
        elif isinstance(declared, str) and declared.startswith("[") and declared.endswith("]"):
            # LEGACY STRING FORM, still accepted so a caller passing `"[integer]"` by hand is not
            # silently untyped. This used to strip only the LEADING bracket, yielding `integer]`,
            # which matches no leaf case in this function -- so EVERY typed list column fell
            # through to the untyped path and an integral value in one was refused as "untyped
            # integer ... schema not resolved". The symptom named the schema, which is why it was
            # read as a hydration-scope problem rather than a parser bug.
            inner = declared[1:-1]
        return "[" + " ".join(pact_lit(x, f"{path}[]", inner, sink) for x in v) + "]"
    if isinstance(v, dict):
        # SINGLE-TAG SCALARS. Checked before the generic object branch, because `{"int":5}` is a
        # tagged integer and NOT an object with one field called "int".
        if set(v) == {"int"}:
            return str(int(v["int"]))
        if set(v) == {"decimal"}:
            return dec_lit(v["decimal"])
        if False:
            d = str(v["decimal"])
            # A Pact decimal literal MUST carry a point, or it parses as an integer and the
            # field's own type check rejects the row -- loudly, which is the good case, but it
            # would reject every integral balance in the chain.
            return d if "." in d else d + ".0"
        if set(v) == {"time"} or set(v) == {"timep"}:
            # SUB-SECOND TIMES CANNOT BE WRITTEN AS `(time "...")`, AND THE WIRE ALREADY SAYS SO.
            # Pact tags a whole-second timestamp `{"time": ...}` and a fractional one
            # `{"timep": ...}` -- precisely this distinction -- and this branch collapsed them,
            # emitting `(time "2026-02-24T23:48:31.676206Z")` for both. The `time` native parses
            # ONLY its default format `%Y-%m-%dT%H:%M:%SZ`, so every fractional timestamp on the
            # chain aborted the whole replay with
            #
            #     native execution failure, time failed with message:
            #     time default format parse failure
            #
            # which names no table, no column and no row. Invisible while hydration was opt-in
            # (nobody had asked for a table with a fractional time); fatal the moment the whole
            # database is captured -- `BRD|BrandingTable`'s `genesis` is microsecond-precise.
            #
            # `parse-time` IS NOT THE ANSWER: measured against Pact 5, `%.6N`, `%N` and `%v` all
            # fail to parse `.676206`. `add-time` is, and it is EXACT -- `diff-time` on the
            # result returns `0.676206`, so the microseconds survive the round-trip. It is also
            # only two natives, both long-standing.
            _ts = str(next(iter(v.values())))
            _m = re.match(r"^(.*T\d\d:\d\d:\d\d)\.(\d+)(Z?)$", _ts)
            if _m:
                _frac = ("0." + _m.group(2)).rstrip("0")
                if _frac != "0.":
                    return f'(add-time (time "{_esc(_m.group(1))}Z") {_frac})'
                _ts = _m.group(1) + "Z"
            return f'(time "{_esc(_ts)}")'
        # A MODULE REFERENCE. A `module{SomeIface}` column round-trips as
        # `{"refName": {"name": .., "namespace": ..}, "refSpec": [{iface}, ...]}`, which is a
        # perfectly well-formed OBJECT -- so it never reached the "unrecognised shape" refusal
        # below, it fell into the generic object branch and was written out as a nested object.
        # Pact then rejected the row, correctly and legibly:
        #
        #     Attempted insert failed due to schema mismatch.
        #     Expected: {"dalos": module{stoa-ns.StoaAccountReaderV1}}
        #     received: {"dalos": {"refName": ..., "refSpec": [...]}}
        #
        # The literal form of a modref is simply the QUALIFIED MODULE NAME, unquoted -- the same
        # thing a caller writes to pass one. `refSpec` carries the interfaces the module
        # implements and is NOT part of the value: it is derivable from the module itself, and
        # the module named here is already in the virtual chain, so emitting the name is exact
        # rather than lossy. Found by `stoa-ns.UNITY.UVV|Dalos`, whose single row holds a modref
        # to `ouronet-ns.DALOS` -- a cross-namespace one, which is why it only appeared once
        # hydration started covering namespaces other than its own.
        if "refName" in v and isinstance(v.get("refName"), dict):
            _rn = v["refName"]
            _nm, _rns = _rn.get("name"), _rn.get("namespace")
            if not _nm:
                raise Unencodable(f"{path}: module reference with no name: {str(v)[:80]}")
            return f"{_rns}.{_nm}" if _rns else str(_nm)
        # A KEYSET is an object on the wire and a GUARD in the schema, so it cannot be emitted as
        # an object literal -- the field would not typecheck. It is emitted as a `read-keyset`
        # against seeded `env-data`; `emit_repl` below assigns the name and seeds the data.
        if set(v) == {"keys", "pred"}:
            if sink is None:
                return "@@NEEDS-SINK@@"
            data, _log = sink
            nm = f"ks{len(data) + 1}"
            data[nm] = {"keys": list(v["keys"]), "pred": str(v["pred"])}
            return f'(read-keyset "{nm}")'
        # A KEYSET-REFERENCE GUARD -- `{"keysetref": {"ns": ..., "ksn": ...}}`. This is NOT an
        # object and must not be emitted as one: the column is typed `guard`, and an object
        # literal fails the write with a schema mismatch naming every field in the row, which is
        # how this was found. `keyset-ref-guard` is the form that reconstructs it, verified
        # against a `guard`-typed column directly.
        #
        # THE REFERENCED KEYSET MUST EXIST IN THE SANDBOX. `_livesandbox`'s heal loop already
        # defines any keyset the live modules ask for, discovered from the chain's own
        # "Cannot find keyset in database" refusal -- so a reference emitted here is resolved by
        # the machinery that is already there rather than by anything new.
        if set(v) == {"keysetref"}:
            kr = v["keysetref"] or {}
            ksn, kns = str(kr.get("ksn") or ""), kr.get("ns")
            full = f"{kns}.{ksn}" if kns else ksn
            if not ksn:
                raise Unencodable(f"{path}: keysetref with no `ksn`: {str(kr)[:80]}")
            return f'(keyset-ref-guard "{_esc(full)}")'
        # A USER GUARD -- `{"fun": "<qualified fn>", "args": [...]}`, from `create-user-guard`.
        # Handled HERE, at its own level, and deliberately NOT recursed into: Ouronet's
        # `DALOS|AccountTable.governor` is either a capability guard or a user guard whose `args`
        # hold a LIST of capability guards (the "any of these governors" pattern), so recursing
        # would substitute the inner guards and still emit the OUTER value as a plain object --
        # which is exactly the schema mismatch that found this, naming all thirteen columns.
        #
        # It is no more reconstructable than a capability guard: `create-user-guard` needs the
        # function in scope AND every argument rebuilt, and those arguments are themselves
        # capability guards. Same treatment, distinct reason, so the report says which it was.
        if set(v) == {"fun", "args"} or ("fun" in v and "args" in v and len(v) == 2):
            if SUBSTITUTE and sink is not None:
                data, log = sink
                log.append(f"{path}  (user guard, was {str(v.get('fun'))[:60]})")
                nm = f"ks{len(data) + 1}"
                data[nm] = {"keys": [SUB_KEY], "pred": "keys-all"}
                return f'(read-keyset "{nm}")'
            raise Unencodable(
                f"{path}: user guard -- `create-user-guard` needs {str(v.get('fun'))[:50]} in "
                f"scope and every argument rebuilt; its args are themselves capability guards")
        # A CAPABILITY GUARD. Pact emits `cgName`/`cgArgs`/`cgPactId`; reconstructing one needs
        # `create-capability-guard` called from INSIDE the owning module, which no seeding script
        # can do. Named here rather than falling into the generic "unrecognised shape", because
        # the distinction decides what the caller should do: this is not a gap in the encoder, it
        # is a column that must be built by the sandbox's own init instead (see `GUARD_BEARING`).
        if "cgName" in v or "cgPactId" in v:
            # SUBSTITUTION IS OPT-IN AND LOUD -- see `SUBSTITUTE` below.
            if SUBSTITUTE and sink is not None:
                data, log = sink
                log.append(f"{path}  (was {str(v.get('cgName') or '?')})")
                nm = f"ks{len(data) + 1}"
                data[nm] = {"keys": [SUB_KEY], "pred": "keys-all"}
                return f'(read-keyset "{nm}")'
            raise Unencodable(
                f"{path}: capability guard -- only `create-capability-guard` inside "
                f"{str(v.get('cgName'))[:60]}'s own module can rebuild this")
        if "refName" in v and set(v) <= {"refName"}:
            rn = v["refName"]
            ns, nm = rn.get("namespace"), rn.get("name")
            return (ns + "." + nm) if ns else str(nm)
        # A FIELD THE SCHEMA DOES NOT DECLARE IS A LEGACY COLUMN, AND MUST BE DROPPED.
        #
        # Pact never removes a column from a stored row: rename a field in a schema, redeploy, and
        # every pre-existing row keeps the OLD field alongside the new one forever. Measured
        # 2026-12-19 -- `DEMIPAD|T|Properties["Launchpad-Properties"]` carries SIX fields where
        # live `DemiourgosLaunchpadV3.DEMIPAD|Properties` declares FOUR; `resident-lkda` and
        # `resident-wkda` are survivors of a superseded shape. Writing them back is not faithful,
        # it is impossible: `write` type-checks against the CURRENT schema and rejects the row.
        #
        # Dropping is also what the module itself would do -- its next write emits the declared
        # shape and nothing else -- so the seeded row is what the live code can actually see.
        #
        # ONLY WHEN THE SCHEMA IS KNOWN. An empty `declared` means resolution failed, and then
        # every field is "undeclared"; dropping on that would silently empty the row. The filter
        # therefore requires a NON-EMPTY field map, and every drop is logged, because the one way
        # this can be wrong is a gap in the resolver -- which is precisely how the four bugs
        # above presented, each looking like a schema that could not be resolved.
        _fields = declared if isinstance(declared, dict) and declared else None
        _items = list(v.items())
        if _fields is not None:
            _extra = [k for k, _ in _items if k not in _fields]
            if _extra and sink is not None:
                sink[1].append(f"{path}  (DROPPED undeclared column(s): {', '.join(_extra)} -- "
                               f"not in the live schema; a renamed field leaves the old one in "
                               f"every pre-existing row)")
            _items = [(k, val) for k, val in _items if k in _fields]
        return "{" + ", ".join(
            f'"{_esc(str(k))}": {pact_lit(val, f"{path}.{k}", _fields.get(k) if _fields else None, sink)}'
            for k, val in _items) + "}"
    if isinstance(v, int):
        # NO DECLARED TYPE AND AN UNTAGGED NUMBER. This used to REFUSE, on the ground that `5` is
        # "a valid wire form for both `5` and `5.0`". It is not -- MEASURED 2026-12-19 across
        # EVERY table on the live chain with a resolvable schema and at least one row:
        #
        #     165 tables, 12,641 typed numeric observations, ZERO counterexamples
        #       declared `integer` -> wire-tagged {"int": n}      9,862 / 9,862
        #       declared `decimal` -> NEVER int-tagged                0 / 2,779
        #                             (2,155 bare JSON number + 624 {"decimal": ...})
        #
        # So Pact tags every integer and never tags a decimal as one: an UNTAGGED number is a
        # DECIMAL, and the ambiguity the refusal guarded does not exist in this encoding. That
        # matters because the refusal was not free -- it excluded whole tables whose only fault
        # was a column declared as a bare, untyped `object` (`DEMIPAD|T|Ledger.price.boost`),
        # which Pact itself does not type, so no amount of schema resolution could have saved it.
        #
        # WHY THIS IS SAFE WHERE IT IS APPLIED. A column with a DECLARED type never reaches here
        # -- the declared branches above outrank the wire, and if the chain ever stopped tagging
        # integers, a declared `integer` column would be written as a decimal and Pact's own type
        # check would REJECT the row. Loudly. The only values that reach this line sit inside an
        # untyped `object`, where Pact performs no check and a wrong guess would therefore be
        # silent -- which is exactly why the inference is LOGGED rather than taken quietly, by
        # the same mechanism that declares a substituted guard. Facts are measured; the judgement
        # is written into the artefact.
        if sink is not None:
            sink[1].append(f"{path}  (INFERRED decimal from the wire: {v} arrived untagged, and "
                           f"Pact tags every integer -- the column itself is an untyped `object`)")
        return dec_lit(v)
    if isinstance(v, float):
        # UNTAGGED NUMBER. Pact tags both of its numeric types, so an untagged one means the node
        # answered in a shape this encoder has not seen -- exactly the case that must not be
        # guessed, because int-vs-decimal is the guess that silently corrupts a balance.
        raise Unencodable(f"{path}: untagged number {v!r} -- cannot tell integer from decimal")
    if v is None:
        raise Unencodable(f"{path}: null has no Pact representation")
    raise Unencodable(f"{path}: unrecognised shape {type(v).__name__} {str(v)[:80]!r}")


# ── Chain reads ──────────────────────────────────────────────────────────────────────────────

def tables_of(ns, module, rpc):
    """Every `deftable` the LIVE source of `module` declares -- read from the chain, not the repo.

    The repo is not the authority here for the same reason `_livesandbox.py` stopped reading git:
    commits lag deploys, and a table the live module does not have cannot be hydrated."""
    src = rpc(f'(describe-module "{ns}.{module}")')
    text = src.get("code") if isinstance(src, dict) else src
    if not isinstance(text, str):
        raise SystemExit(f"describe-module {ns}.{module} returned no source: {str(src)[:160]}")
    # Comments stripped first: a `deftable` named inside a block comment is not a table.
    bare = re.sub(r";;.*", "", text)
    return [t for t in re.findall(r"\(deftable\s+([\w|.\-]+)", bare)]


# ── Schema resolution: the declared type of every column ─────────────────────────────────────
#
# WHY THIS IS READ FROM THE CHAIN AND NOT THE REPO. Same rule `_livesandbox.py` adopted when it
# stopped reading git: commits lag deploys, so the repo's schema can describe a column shape the
# live table does not have. The authority for "what type is this column" is the source that is
# RUNNING, and `describe-module` returns exactly that -- for interfaces as well as modules.

_SRC = {}


def live_source(ns, name, rpc):
    if (ns, name) not in _SRC:
        r = rpc(f'(describe-module "{ns}.{name}")')
        txt = r.get("code") if isinstance(r, dict) else r
        _SRC[(ns, name)] = txt if isinstance(txt, str) else ""
    return _SRC[(ns, name)]


def _schema_fields(src, schema):
    """-> {field: type} for `(defschema <schema> ...)` in `src`, or None when absent."""
    m = re.search(r"\(defschema\s+" + re.escape(schema) + r"\b", src)
    if not m:
        return None
    # Walk to the matching close paren rather than regexing the body: a schema may contain
    # `object{X.Y}` and `[integer]`, both of which carry braces/brackets a lazy match mangles.
    i, depth = m.start(), 0
    while i < len(src):
        if src[i] == "(":
            depth += 1
        elif src[i] == ")":
            depth -= 1
            if depth == 0:
                break
        i += 1
    body = re.sub(r";;.*", "", src[m.end():i])
    body = re.sub(r"@doc\s+\"(?:[^\"\\]|\\.)*\"", "", body, flags=re.S)
    out = {}
    # THE TYPE PATTERN MUST ADMIT `[object{X}]`, AND IT DID NOT -- it offered `[scalar]` OR
    # `object{X}` OR `scalar`, never a LIST OF OBJECTS. So a column declared
    # `legs:[object{VestaEmissionLeg|Schema}]` matched nothing and was DROPPED FROM THE MAP
    # ENTIRELY, which reads downstream as "this column has no declared type" -- indistinguishable
    # from a schema that could not be resolved at all. `pact_lit` then refused the row:
    #
    #     DSP.VestaEmission[1].legs[].amount: untyped integer 13 -- schema not resolved
    #
    # A MISSING KEY AND AN UNTYPED KEY LOOKED THE SAME, which is why the message blamed schema
    # resolution: resolution had in fact succeeded and silently lost one field. That one gap
    # accounted for ELEVEN of the excluded tables in the first full-database capture
    # (`legs[].amount`, `meta-data-chain[].release-amount`, `c-array[][]`, ...).
    #
    # Leading `[`s are counted rather than enumerated, so `[[integer]]` is covered too.
    for fm in re.finditer(r"([\w|\-]+)\s*:\s*(\[*(?:object\{[\w|.\-]+\}|[\w|.\-]+)\]*)",
                          body):
        out[fm.group(1)] = fm.group(2)
    return out


def schema_types(ns, module, table, rpc):
    """-> {field: declared-type} for `table`, following a QUALIFIED schema into its interface.

    Returns `{}` when the schema cannot be resolved, which `pact_lit` then treats as "no declared
    type" and refuses to guess for -- the refusal is the point, so an unresolved schema surfaces
    as an excluded table rather than as a silently mis-typed one."""
    src = live_source(ns, module, rpc)
    m = re.search(r"\(deftable\s+" + re.escape(table) + r"\s*:\s*\{([\w|.\-]+)\}", src)
    if not m:
        return {}
    ref = m.group(1)
    if "." in ref:
        iface, name = ref.rsplit(".", 1)
        defsrc = live_source(ns, iface, rpc)
        fields = _schema_fields(defsrc, name)
    else:
        defsrc = src
        fields = _schema_fields(src, ref)
    if not fields:
        return {}
    # THE SOURCE A NESTED SCHEMA IS LOOKED UP IN IS THE ONE ITS PARENT WAS DECLARED IN, not the
    # module. `DPDC.DPSF|T|Nonces` is `{DpdcUdcV2.DPDC|NonceElement}`, whose `nonce-data` field is
    # `object{DPDC|NonceData}` -- UNQUALIFIED, and declared in the INTERFACE, because that is
    # where its parent lives. Resolving it against the module source found nothing, yielded `{}`,
    # and the row was refused as `nonce-data.ignis: untyped integer 50`. Three tables died on
    # exactly this (`DPSF|T|Nonces`, `DPNF|SetsTable`, `DPSF|SetsTable`). The module source is
    # kept as a FALLBACK, since a module may nest a schema of its own inside an interface shape.
    return {f: _resolve_type(t, ns, defsrc, rpc, (), src) for f, t in fields.items()}


def _resolve_type(t, ns, src, rpc, seen, fallback_src=None):
    """-> a STRUCTURAL declared type: a str for a scalar, a dict for an object, a one-element
    list for a list (whose single member is the element's own structural type).

    WHY STRUCTURAL AND RECURSIVE. The previous version resolved exactly ONE level and only for a
    bare `object{X}` or a bare `[object{X}]`, returning the inner field map for BOTH -- so a list
    of objects was typed as though it were an object, and anything two levels down
    (`nonce-data.ignis`, `legs[].amount`, `c-array[][]`) had no declared type at all. Since
    `pact_lit` REFUSES rather than guesses when a type is missing, every such table was excluded
    from the capture with a message about schema resolution.

    The one-element list is what lets `pact_lit`'s list branch keep typing its elements: the
    marker says "a list of THIS", and every element is checked against the same member type,
    which is exactly Pact's own rule for a homogeneous list.

    `seen` is a cycle guard. A schema that reaches itself (directly or through a chain) would
    otherwise recurse forever, and schemas CAN be mutually referential in a module that models a
    tree. Hitting one yields `{}` -- the honest "cannot type this", which excludes the table
    rather than mistyping it."""
    depth = len(t) - len(t.lstrip("["))
    core = t.strip("[]")
    om = re.match(r"^object\{([\w|.\-]+)\}$", core)
    if om:
        tgt = om.group(1)
        if tgt in seen:
            inner = {}
        else:
            if "." in tgt:
                i2, n2 = tgt.rsplit(".", 1)
                sub = _schema_fields(live_source(ns, i2, rpc), n2)
            else:
                sub = _schema_fields(src, tgt)
                if not sub and fallback_src is not None:
                    sub = _schema_fields(fallback_src, tgt)
            inner = ({f2: _resolve_type(t2, ns, src, rpc, seen + (tgt,), fallback_src)
                      for f2, t2 in sub.items()} if sub else {})
    else:
        inner = core
    for _ in range(depth):
        inner = [inner]
    return inner


def row_keys(ns, module, table, rpc):
    r = rpc(f"(keys {ns}.{module}.{table})")
    if not isinstance(r, list):
        return None, str(r)[:160]
    return [str(k) for k in r], None


def read_rows(ns, module, table, keys, rpc, chunk=40):
    """-> {key: row}. CHUNKED, because one `/local` answer carrying every row of a large table
    exceeds the node's response path long before it exceeds its gas -- the same size ceiling
    `chain-batch.ts` and `_chainsim.py` both measured from the other direction."""
    out = {}
    for i in range(0, len(keys), chunk):
        part = keys[i:i + chunk]
        lst = " ".join(f'"{_esc(k)}"' for k in part)
        r = rpc_exact(f"(map (lambda (k:string) (read {ns}.{module}.{table} k)) [{lst}])")
        if not isinstance(r, list) or len(r) != len(part):
            raise SystemExit(f"{table}: chunk read failed at {i}: {str(r)[:200]}")
        out.update(dict(zip(part, r)))
    return out


# ── Emission ─────────────────────────────────────────────────────────────────────────────────

GUARD_BEARING_NOTE = (
    "holds a guard-typed column. Ouronet's POLICY tables (`P|T`, `P|MT`) are the known case: "
    "`m-policies:[guard]` is the inter-module policy chain, and every entry is a CAPABILITY "
    "guard. Those tables are not user state -- they are registered by the deploy pipeline, so "
    "the sandbox's own `deploy-stage01.repl` already builds them correctly. Hydrating them from "
    "live is neither possible nor wanted.")


def encodable(module, table, rows, types=None):
    """-> (ok, reason). Try the whole table before emitting any of it.

    ALL OR NOTHING PER TABLE, deliberately. A half-seeded table is the worst outcome available:
    reads succeed, return real-looking values, and are wrong about which rows exist -- which is
    exactly the kind of result that gets believed."""
    for key, row in rows.items():
        try:
            # THE SAME CALL THE EMITTER MAKES. Checking with different rules than the writer uses
            # is how `resident-lkda` passed validation and then failed at emit.
            encode_row(module, table, key, row, types, ({}, []))
        except Unencodable as exc:
            return False, str(exc)
    return True, None


def encode_row(module, table, key, row, tbl_types, sink):
    """-> {field: pact-literal} for one row, applying the SCHEMA FILTER.

    ONE IMPLEMENTATION, USED BY BOTH `encodable()` AND `emit_repl()`. They each used to walk the
    row themselves and call `pact_lit` per field, which is how the two came to disagree: the
    undeclared-column filter was added to `pact_lit`'s object branch and therefore applied to
    NESTED objects but never to a row, because no caller passed a row AS an object. A validator
    and an emitter that decide differently is the defect, not the symptom -- so there is now one
    place that decides.

    A FIELD THE LIVE SCHEMA DOES NOT DECLARE IS DROPPED. Pact never removes a column from a
    stored row: rename a field, redeploy, and every pre-existing row keeps the old one forever.
    Measured 2026-12-19 -- `DEMIPAD|T|Properties["Launchpad-Properties"]` holds six fields where
    live `DemiourgosLaunchpadV3.DEMIPAD|Properties` declares four, `resident-lkda` and
    `resident-wkda` being survivors of a superseded shape. Writing one back is not faithful, it
    is impossible: `write` type-checks against the CURRENT schema. Dropping is also what the
    module itself would do on its next write, so the seeded row is what live code can see.

    ONLY WHEN THE SCHEMA IS KNOWN, and always logged. An empty field map means resolution FAILED,
    and then every field looks undeclared -- filtering on that would silently empty the row. So
    the filter requires a non-empty map, and each drop is recorded, because the one way it can be
    wrong is a gap in the resolver, which is exactly how the preceding four bugs presented."""
    fields = tbl_types if isinstance(tbl_types, dict) and tbl_types else None
    items = list(row.items())
    if fields is not None:
        extra = [f for f, _ in items if f not in fields]
        if extra and sink is not None:
            sink[1].append(f"{module}.{table}[{key}]  (DROPPED undeclared column(s): "
                           f"{', '.join(extra)} -- not in the live schema; a renamed field "
                           f"leaves the old one in every pre-existing row)")
        items = [(f, v) for f, v in items if f in fields]
    return {f: pact_lit(v, f"{module}.{table}[{key}].{f}",
                        (fields or {}).get(f), sink) for f, v in items}


def emit_repl(ns, hydration, out_path, types=None):
    """Write a `.repl` that seeds every fetched row into the virtual chain.

    GRANTED MODULE ADMIN, not a forged guard. A `write` to another module's table is the one
    direction Pact does NOT allow from top level, so seeding needs `env-module-admin` -- which
    the sandbox already grants per SPEC S5.2, and which that section already argues is the honest
    form of this bypass: declared, not faked."""
    ks_n, lines, subs = 0, [], []
    lines.append(";; GENERATED by REPL/tools/_livetables.py -- do not edit.\n")
    lines.append(";; Real rows, read from the live chain. See that tool's header for why this is\n")
    lines.append(";; possible at all (a cross-module `read` from /local succeeds).\n\n")
    for module, tabs in hydration.items():
        mods = f"{ns}.{module}"
        lines.append(f";; ──── {module} ────\n(env-module-admin {mods})\n")
        for table, rows in tabs.items():
            lines.append(f";; {table}: {len(rows)} row(s)\n")
            for key, row in rows.items():
                data, log = {}, []
                enc = encode_row(module, table, key, row,
                                 (types or {}).get(table), (data, log))
                subs.extend(log)
                if data:
                    lines.append(f"(env-data {json.dumps(data)})\n")
                body = ", ".join(f'"{_esc(f)}": {l}' for f, l in enc.items())
                lines.append(f'(write {mods}.{table} "{_esc(key)}" {{{body}}})\n')
        lines.append("\n")
    if subs:
        lines.insert(3, ";; SUBSTITUTED CAPABILITY GUARDS -- these columns do NOT carry their\n"
                        ";; live value. Any check against them is a formality in this sandbox:\n"
                        + "".join(f";;   {x}\n" for x in sorted(set(subs))) + "\n")
    io.open(out_path, "w", encoding="utf-8").write("".join(lines))
    globals()["LAST_SUBS"] = sorted(set(subs))
    return sum(len(r) for t in hydration.values() for r in t.values())


def arg(flag, default=None):
    return sys.argv[sys.argv.index(flag) + 1] if flag in sys.argv else default


def main():
    ns = arg("--ns", "ouronet-ns")
    rpc = _rpc()

    if "--probe" in sys.argv:
        target = arg("--probe")
        mod = target.split(".", 1)[1] if target.startswith(ns + ".") else target
        tabs = tables_of(ns, mod, rpc)
        print(f"{ns}.{mod}: {len(tabs)} table(s)")
        total = 0
        for t in tabs:
            ks, err = row_keys(ns, mod, t, rpc)
            if err:
                print(f"  {t:<44} UNREADABLE  {err}")
            else:
                total += len(ks)
                print(f"  {t:<44} {len(ks):>7} row(s)")
        print(f"  {'TOTAL':<44} {total:>7} row(s)")
        return 0

    mod = arg("--module")
    if not mod:
        print(__doc__)
        return 2
    only = arg("--tables")
    wanted_keys = arg("--keys")
    tabs = [t for t in tables_of(ns, mod, rpc)
            if not only or t in {s.strip() for s in only.split(",")}]
    hydration, skipped, types = {mod: {}}, [], {}
    for t in tabs:
        ks, err = row_keys(ns, mod, t, rpc)
        if err:
            print(f"  {t}: UNREADABLE -- {err}")
            continue
        if wanted_keys:
            want = {s.strip() for s in wanted_keys.split(",")}
            ks = [k for k in ks if k in want]
        if not ks:
            continue
        rows = read_rows(ns, mod, t, ks, rpc)
        types[t] = schema_types(ns, mod, t, rpc)
        ok, why = encodable(mod, t, rows, types[t])
        if not ok:
            # REPORTED, NEVER SILENT -- the same rule SPEC S5.4 already imposes on `_livesandbox`'s
            # module exclusions: a sandbox built from less than live state must say so, because a
            # silent omission is a weaker result wearing a green badge.
            skipped.append((t, why))
            print(f"  {t}: EXCLUDED -- {why}")
            continue
        hydration[mod][t] = rows
        print(f"  {t}: {len(ks)} row(s) fetched")
    out = arg("--out")
    if out:
        n = emit_repl(ns, hydration, out, types)
        print(f"wrote {out} -- {n} row(s)")
        if LAST_SUBS:
            print(f"\nSUBSTITUTED {len(LAST_SUBS)} capability-guard column(s) -- any check "
                  f"against these is a FORMALITY in the sandbox:")
            for x in LAST_SUBS:
                print(f"  {x}")
        if skipped:
            print(f"\nEXCLUDED {len(skipped)} table(s) -- the sandbox will have these EMPTY:")
            for t, why in skipped:
                print(f"  {t}\n    {why}")
            if any(t.startswith("P|") for t, _ in skipped):
                print(f"\n  NOTE: a policy table {GUARD_BEARING_NOTE}")
    else:
        print(json.dumps(hydration, indent=1)[:4000])
    return 0


if __name__ == "__main__":
    sys.exit(main())
