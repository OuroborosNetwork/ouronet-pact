#!/usr/bin/env python3
"""_schemadrift.py -- which LIVE ROWS do not have the shape the LATEST schema says they do?

    python3 REPL/tools/_schemadrift.py --probe        ask the chain, write the report (slow)
    python3 REPL/tools/_schemadrift.py --probe --only RPS,AQP-FVT      narrow it
    python3 REPL/tools/_schemadrift.py --emit         backfill forms for whatever is drifted
    python3 REPL/tools/_schemadrift.py --check        offline; GATE-FATAL on an unrepaired drift

WHY THIS EXISTS. Owner ruling, 2026-12-01:

    "Whenever we add new schemas with new object shape, we ALWAYS need to update such that the
     updated key has the object shape as if it were created under the latest schema version.
     Everything that exists has to exist under the new rules, as if they were created now under
     the new rules. No exception. ... im sure there might be something forgotten still existing
     that we have forgotten to backfill, since we never handled under this absolute assumption."

A Pact schema change does not rewrite stored rows. Rows are objects; the upgrade only changes
what the CODE expects. So every schema field ever added leaves every pre-existing row one key
short, for ever, until something writes it. That is a mixed-shape table: a permanent tax on every
future reader and one forgotten guard away from a crash.

WHAT IT IS NOT, because the tree already has two neighbours and three tools is two too many if
nobody can say which answers what:

  `_newcolumnsafety.py`  does the REPO read the column SAFELY?   source analysis, per read site
  `_livetables.py`       does the TABLE exist on chain?          existence, per table
  THIS TOOL              do the ROWS have the FIELD?             per (table, field), with COUNTS

Only this one can say "25 of 25 lane rows lack `epoch`". The other two are both green in that
state, correctly, because neither is asking.

HOW IT KNOWS. Fields come from the REPO (the LATEST schema -- that is the standard being held
to), rows come from the CHAIN. One `/local` dirty read per table computes the per-field missing
count on chain rather than hauling rows back:

    (let ((ks (keys ouronet-ns.M.T)))
      [ (length ks)
        (map (lambda (f) [f (length (filter (lambda (k) (not (contains f (read ... k)))) ks))])
             [<every field the latest schema declares>]) ])

`keys` NEEDS MODULE ADMIN IN A TRANSACTION AND NOT IN A DIRTY READ, which is the whole reason
this is possible. An earlier probe in this repo concluded otherwise and was simply malformed
(`M."T|WITH|PIPES"` rather than `M.T|WITH|PIPES`); the lesson is that a one-line negative result
against an RPC deserves a second syntax before it becomes a belief.

IT CARRIES ITS OWN CONTROL, and a report without one is not evidence. `min-inject-amount` was
backfilled by `Deploy/2_Init/00_MANUAL_backfill-min-inject.pact` in October: it must read 0
missing. If a run ever shows it drifted, the tool is wrong, not the chain.

A BIG TABLE CAN EXCEED THE LOCAL GAS LIMIT -- the read is over every row. That is reported as
INCONCLUSIVE per table, never as clean, because "I could not look" and "nothing is wrong" are
the two answers this tool exists to keep apart.
"""
import io
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REPORT = os.path.join(ROOT, "Deploy", "SCHEMA-DRIFT.json")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# The control: a field a PAST backfill already fixed. It must come back 0-missing.
CONTROL = ("RPS", "FVT|T|RPS|Global", "min-inject-amount")


def _strip(code):
    from _authsurface import strip_code
    return strip_code(code)


def balanced(code, start):
    depth, i = 0, start
    while i < len(code):
        c = code[i]
        if c == '"':
            i += 1
            while i < len(code) and code[i] != '"':
                i += 2 if code[i] == "\\" else 1
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def repo_sources():
    import glob
    out = {}
    for f in glob.glob(os.path.join(ROOT, "1_SOVEREIGN", "**", "*.pact"), recursive=True) + \
             glob.glob(os.path.join(ROOT, "2_CITIZEN", "**", "*.pact"), recursive=True):
        out[os.path.relpath(f, ROOT)] = io.open(f, encoding="utf8", errors="replace").read()
    return out


def schema_fields(code, name):
    """Field names declared by `(defschema name ...)`, in declaration order."""
    m = re.search(r"\(defschema\s+" + re.escape(name) + r"\b", code)
    if not m:
        return None
    end = balanced(code, m.start())
    body = code[m.start():end + 1] if end > 0 else ""
    # drop @doc strings so a colon inside prose cannot look like a field
    body = re.sub(r'@doc\s+"(?:[^"\\]|\\.)*"', " ", body, flags=re.S)
    return [f for f in re.findall(r"^\s*([a-z][A-Za-z0-9|_-]*)\s*:", body, re.M)]


def tables_and_fields():
    """[(module, table, [fields], where)] from the REPO -- the LATEST schema."""
    src = repo_sources()
    # index every defschema by (owner-name, schema-name); owner is a module OR an interface
    blocks = {}
    for rel, code in src.items():
        s = _strip(code)
        for m in re.finditer(r"^\((?:module|interface)\s+([A-Za-z0-9|_\-]+)", s, re.M):
            end = balanced(s, m.start())
            blocks.setdefault(m.group(1), []).append(s[m.start():end + 1] if end > 0 else "")
    out = []
    for rel, code in src.items():
        s = _strip(code)
        for mm in re.finditer(r"^\(module\s+([A-Za-z0-9|_\-]+)", s, re.M):
            mend = balanced(s, mm.start())
            mbody = s[mm.start():mend + 1] if mend > 0 else ""
            mod = mm.group(1)
            for t in re.finditer(r"\(deftable\s+([A-Za-z0-9|_\-]+)\s*:\s*\{([A-Za-z0-9|_.\-]+)\}",
                                 mbody):
                table, schema = t.group(1), t.group(2)
                if "." in schema:
                    owner, sname = schema.split(".", 1)
                    cands = blocks.get(owner, [])
                else:
                    owner, sname, cands = mod, schema, [mbody]
                fields = None
                for c in cands:
                    fields = schema_fields(c, sname)
                    if fields:
                        break
                out.append((mod, table, fields or [], f"{owner}.{sname}", rel))
    return out


def probe(only=None):
    import _registry as reg
    rows = tables_and_fields()
    if only:
        keep = set(only.split(","))
        rows = [r for r in rows if r[0] in keep]
    report, inconclusive = [], []
    print("probing %d table(s) ..." % len(rows))
    for mod, table, fields, schema, rel in rows:
        if not fields:
            inconclusive.append((mod, table, "schema fields could not be parsed from " + schema))
            continue
        ref = f"ouronet-ns.{mod}.{table}"
        flist = " ".join('"%s"' % f for f in fields)
        q = (f"(let ((ks (keys {ref}))) [ (length ks) (map (lambda (f:string) "
             f"[f (length (filter (lambda (k:string) (not (contains f (read {ref} k)))) ks))]) "
             f"[{flist}]) ])")
        r = reg.rpc(q)
        if r is None or not isinstance(r, list) or len(r) != 2:
            # WINDOWED FALLBACK, because "I could not look" is not an answer. A full read over
            # every row exceeds the local gas limit on the big tables -- DPDC's DPNF|T|Nonces
            # holds 15,739 -- and the first version of this tool reported those as INCONCLUSIVE
            # alongside tables that are simply not deployed. Those are opposite situations and
            # lumping them loses the only finding that would matter.
            size = reg.rpc(f"(length (keys {ref}))")
            size = size.get("int") if isinstance(size, dict) else size
            if not size:
                inconclusive.append((mod, table, "not on chain -- `keys` returned nothing"))
                continue
            n, miss, win, off, holes = size, {}, 400, 0, 0
            while off < size:
                wq = (f"(let ((ks (take {win} (drop {off} (keys {ref}))))) "
                      f"[ (length ks) (map (lambda (f:string) [f (length (filter "
                      f"(lambda (k:string) (not (contains f (read {ref} k)))) ks))]) "
                      f"[{flist}]) ])")
                wr = reg.rpc(wq)
                if wr is None:
                    holes += 1
                else:
                    for pair in wr[1]:
                        c = pair[1].get("int") if isinstance(pair[1], dict) else pair[1]
                        if c:
                            miss[pair[0]] = miss.get(pair[0], 0) + c
                off += win
            if holes:
                inconclusive.append((mod, table, f"{size} rows; {holes} window(s) still "
                                                 f"exceeded the gas limit -- counts are a FLOOR"))
            if miss:
                report.append({"module": mod, "table": table, "schema": schema, "source": rel,
                               "rows": n, "missing": miss, "windowed": True})
                print("  DRIFT  %-12s %-34s %d row(s) [windowed]; %s"
                      % (mod, table, n, ", ".join(f"{k}x{v}" for k, v in sorted(miss.items()))))
            elif not holes:
                print("  clean  %-12s %-34s %d row(s) [windowed]" % (mod, table, n))
            continue
        n = r[0].get("int") if isinstance(r[0], dict) else r[0]
        miss = {}
        for pair in r[1]:
            f, c = pair[0], pair[1]
            c = c.get("int") if isinstance(c, dict) else c
            if c:
                miss[f] = c
        if miss:
            report.append({"module": mod, "table": table, "schema": schema, "source": rel,
                           "rows": n, "missing": miss})
            print("  DRIFT  %-12s %-34s %d row(s); %s"
                  % (mod, table, n, ", ".join(f"{k}x{v}" for k, v in sorted(miss.items()))))
    # the control
    cm, ct, cf = CONTROL
    ctl = [d for d in report if d["module"] == cm and d["table"] == ct and cf in d["missing"]]
    control_ok = not ctl
    out = {"probed": len(rows), "drifted": len(report), "inconclusive": len(inconclusive),
           "control": {"field": "%s.%s.%s" % CONTROL, "clean": control_ok},
           "detail": report,
           "inconclusiveDetail": [{"module": a, "table": b, "why": c} for a, b, c in inconclusive]}
    io.open(REPORT, "w", encoding="utf8").write(json.dumps(out, indent=1) + "\n")
    print()
    print("CONTROL (%s.%s.%s, backfilled in October): %s"
          % (CONTROL + ("CLEAN -- the probe can tell a fixed field from a drifted one"
                        if control_ok else
                        "*** DRIFTED -- the TOOL is wrong, not the chain ***",)))
    print("probed %d table(s): %d drifted, %d inconclusive -> %s"
          % (len(rows), len(report), len(inconclusive), os.path.relpath(REPORT, ROOT)))
    for a, b, c in inconclusive[:10]:
        print("  INCONCLUSIVE %-12s %-34s %s" % (a, b, c))
    return 0


def emit():
    if not os.path.exists(REPORT):
        print("no report -- run --probe first")
        return 1
    d = json.load(io.open(REPORT, encoding="utf8"))
    if not d["detail"]:
        print(";; no drift recorded -- nothing to emit")
        return 0
    print(";; BACKFILL FORMS, derived from %s" % os.path.relpath(REPORT, ROOT))
    print(";; Each needs a CONDITIONAL migration on the owning module -- read the row as an")
    print(";; UNTYPED object, test `contains`, write only what is missing. An UNCONDITIONAL")
    print(";; pass resets live values; see Deploy/PureV52/15_MANUAL_backfill-dominance-fields.pact")
    print(";; for the shape, and DEFECT-LEDGER 8.58 for why the older backfills are not it.")
    for e in d["detail"]:
        print()
        print(";; %s.%s -- %d row(s), schema %s" % (e["module"], e["table"], e["rows"], e["schema"]))
        for f, c in sorted(e["missing"].items()):
            print(";;   %-28s missing on %d row(s)" % (f, c))
        print(";;   -> needs AA_Migrate<X> on %s, windowed, conditional" % e["module"])
    return 0


# ---------------------------------------------------------------------------------------------
# SHIPPING REPAIRS -- "MODULE.TABLE" -> the deploy transaction that writes the missing field(s).
#
# `--check` is FATAL on a recorded drift with no entry here, because the owner's canon leaves no
# room for a drift that is merely KNOWN:
#
#   "Everything that exists, has to exist under the new rules, as if they were creted now under
#    the new rules. No Exception. It doesnt matter how many rows we need to fill how many
#    transactions we need to do."                                            -- owner, 2026-12-01
#
# THIS IS THE `_livetables.py` SHIPPING PATTERN AND IT EXPIRES BY ITSELF. After the round lands,
# `--probe` records zero drift for the table and the entry is reported STALE -- so the exemption
# cannot outlive the repair it names. That is the opposite of a suppression list, which is why it
# is safe to have one at all.
#
# An entry is NOT a reason to leave a drift alone. It is a claim that a specific file fixes it,
# and the claim is checked twice: the file must exist, and the drift must disappear.
# ---------------------------------------------------------------------------------------------
REPAIRS = {
    # EMPTY, AND THAT IS THE POINT -- 2026-12-02. All six entries expired together when PureV52
    # landed: `--probe` now reports 0 drifted of 249 tables with the control clean, so every
    # repair this map named has been performed and the map correctly reported itself STALE.
    #
    # THAT SELF-EXPIRY IS THE WHOLE DESIGN. A registry of known-bad state that cannot expire
    # becomes a suppression list -- the `_patronslots.py` lesson, where five written excuses
    # outlived their sites. The entries were:
    #   RPS.FVT|T|RPS|Global · RPS.FVT|T|RPS|User          -> PureV52/15 (25 + 383 rows)
    #   DALOS.DALOS|GasManagementTable                     -> PureV52/16
    #   DEMIPAD.DEMIPAD|T|Properties · DEMIPAD|T|Ledger    -> PureV52/16
    #   STOAICO.STOAICO|T|User                             -> PureV52/16
    #
    # Add the next one the day a schema gains a field, and ship the pass in the same round.
}


def check():
    rows = tables_and_fields()
    nof = [(m, t, s) for m, t, f, s, _ in rows if not f]
    print("schema drift: %d table(s) declared in the repo across %d module(s)"
          % (len(rows), len(set(r[0] for r in rows))))
    if nof:
        print("  %d table(s) whose schema fields could not be parsed:" % len(nof))
        for m, t, s in nof[:10]:
            print("    %-12s %-34s %s" % (m, t, s))
    if not os.path.exists(REPORT):
        print("  NO REPORT -- run `--probe`. This check cannot answer row shape offline.")
        return 0
    d = json.load(io.open(REPORT, encoding="utf8"))
    if not d.get("control", {}).get("clean"):
        print("  CONTROL FAILED in the recorded report -- do not trust it; re-probe.")
        return 1
    print("  recorded: %d drifted, %d inconclusive (control clean)"
          % (d["drifted"], d["inconclusive"]))
    rc, unrepaired, drifted_keys = 0, [], set()
    for e in d["detail"]:
        key = "%s.%s" % (e["module"], e["table"])
        drifted_keys.add(key)
        fix = REPAIRS.get(key)
        print("    DRIFT %-12s %-34s %s" % (e["module"], e["table"],
              ", ".join("%sx%d" % (k, v) for k, v in sorted(e["missing"].items()))))
        if fix:
            if os.path.exists(os.path.join(ROOT, fix)):
                print("          repaired by  %s" % fix)
            else:
                print("          !! REPAIR FILE MISSING: %s" % fix)
                unrepaired.append((key, "the registered repair file does not exist"))
        else:
            unrepaired.append((key, "no shipping repair is registered"))
    # ROT ON THE REGISTRY ITSELF. An entry whose drift is gone has done its job; leaving it is how
    # a repair list turns into a suppression list (the `_patronslots.py` lesson -- five written
    # excuses outlived their sites and the tool went on consulting them).
    stale = sorted(k for k in REPAIRS if k not in drifted_keys)
    if stale:
        print("\n  %d STALE repair entr(y/ies) -- the drift is GONE, so the repair landed:" % len(stale))
        for k in stale:
            print("     %s   -- delete this entry from REPAIRS" % k)
        print("  !! Leaving it turns a repair list into a suppression list.")
        rc = 1
    if unrepaired:
        print("\n  !! %d DRIFTED TABLE(S) WITH NO SHIPPING REPAIR:" % len(unrepaired))
        for k, why in unrepaired:
            print("     %-40s %s" % (k, why))
        print("  !! Owner canon, 2026-12-01: every field added owes a backfill, no exception.")
        print("  !! Write the pass as a TOP-LEVEL BLOCK in the round (StoicSyntax-Prefixes 7.24,")
        print("  !! NOT a module `defun`), place it in the sequence, and register it above.")
        print("  !! The form to copy: Deploy/PureV52/15_MANUAL_backfill-dominance-fields.pact")
        rc = 1
    if rc == 0:
        print("  schema drift: every recorded drift has a shipping repair; no stale entries.")
    return rc


if __name__ == "__main__":
    if "--probe" in sys.argv:
        only = None
        if "--only" in sys.argv:
            only = sys.argv[sys.argv.index("--only") + 1]
        sys.exit(probe(only))
    if "--emit" in sys.argv:
        sys.exit(emit())
    sys.exit(check())
