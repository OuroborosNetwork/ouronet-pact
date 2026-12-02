#!/usr/bin/env python3
"""The gate-run archive: list, measure, prune.

    python3 REPL/tools/_gateruns.py                 # table of runs + total on disk
    python3 REPL/tools/_gateruns.py --json          # the same, for the UI
    python3 REPL/tools/_gateruns.py --keep 20       # DRY RUN: what pruning to 20 would delete
    python3 REPL/tools/_gateruns.py --keep 20 --apply
    python3 REPL/tools/_gateruns.py --keep 20 --apply --keep-green   # never prune the last GREEN

ONE RUN IS ONE FILE and the archive is append-only, so "how big is this getting" is answerable by
`du` and pruning is `rm`. That is the whole storage design, and it is deliberate: a database for
an append-only log of timestamped files would be a second thing to migrate.

`--apply` IS REQUIRED TO DELETE, per CLAUDE.md's rule for tools that mutate -- and here the rule
has teeth beyond habit. The dry run prints every file it would remove with its date and verdict,
because the one irreversible mistake available is pruning the run that recorded a failure nobody
has read yet.

AND THE LAST GREEN RUN IS WORTH KEEPING ON PURPOSE. `_suite_stats.py` sources the canonical
"assertions executed per full gate run" from the most recent GREEN gate output; prune every green
run and that figure loses its source. `--keep-green` retains the newest GREEN whatever the count
says, which is the one exemption this tool offers and the only one it should.
"""
import io
import json
import os
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RUNDIR = os.path.join(ROOT, "Audit", "gate-runs")


def _human(n):
    for u in ("B", "KB", "MB", "GB"):
        if n < 1024 or u == "GB":
            return f"{n:,.0f} {u}" if u == "B" else f"{n/1.0:,.1f} {u}"
        n /= 1024.0


def summarise(path):
    """Read one run file into a header dict. Tolerates a TRUNCATED file, which is the normal
    state of a run still in progress -- the UI polls this while the gate is working."""
    out = {"file": os.path.basename(path), "bytes": os.path.getsize(path),
           "mtime": os.path.getmtime(path), "status": "RUNNING", "assertions": 0,
           "static": 0, "suites": 0, "broken": 0, "wall": None, "started": None,
           "checks_done": 0, "suites_done": 0, "first_fail": None}
    try:
        with io.open(path, encoding="utf8") as fh:
            for line in fh:
                line = line.strip()
                if not line:
                    continue
                try:
                    d = json.loads(line)
                except ValueError:
                    continue            # a half-written last line while the gate is mid-flush
                ev = d.get("ev")
                if ev == "run":
                    out["started"] = d.get("started")
                    out["pid"] = d.get("pid")
                    out["workers"] = d.get("workers")
                elif ev == "check":
                    out["checks_done"] += 1
                    if d.get("status") != "ok" and out["first_fail"] is None:
                        out["first_fail"] = d.get("name")
                elif ev == "manifest":
                    out["suites"] = d.get("suites", 0)
                elif ev == "suite":
                    out["suites_done"] += 1
                    if d.get("status") != "ok":
                        out["broken"] += 1
                elif ev == "verdict":
                    out["status"] = d.get("status", "?")
                    out["assertions"] = d.get("assertions", 0)
                    out["static"] = d.get("static", 0)
                    out["wall"] = d.get("wall")
                    out["broken"] = d.get("broken", out["broken"])
                    out["detail"] = d.get("detail", "")
    except OSError as e:
        out["status"] = "UNREADABLE"
        out["detail"] = str(e)
    return out


def runs():
    if not os.path.isdir(RUNDIR):
        return []
    fs = [os.path.join(RUNDIR, f) for f in os.listdir(RUNDIR) if f.endswith(".ndjson")]
    return sorted((summarise(f) for f in fs), key=lambda r: -r["mtime"])


def main():
    rs = runs()
    total = sum(r["bytes"] for r in rs)
    if "--json" in sys.argv:
        print(json.dumps({"dir": RUNDIR, "count": len(rs), "bytes": total, "runs": rs},
                         ensure_ascii=False))
        return 0

    keep = None
    if "--keep" in sys.argv:
        keep = int(sys.argv[sys.argv.index("--keep") + 1])

    print(f"gate runs: {len(rs)} in {os.path.relpath(RUNDIR, ROOT)}  --  {_human(total)} on disk")
    if rs:
        avg = total / len(rs)
        print(f"  mean {_human(avg)} per run; 100 runs would be about {_human(avg*100)}\n")
        print(f"  {'when':<20} {'verdict':<9} {'asserts':>8} {'wall':>7} {'static':>6} "
              f"{'suites':>7} {'size':>10}  note")
        for r in rs[: (keep if keep else 25)]:
            note = r.get("first_fail") or r.get("detail", "") or ""
            prog = (f"{r['suites_done']}/{r['suites']}" if r["suites"] else
                    f"{r['checks_done']} chk")
            print(f"  {time.strftime('%Y-%m-%d %H:%M', time.localtime(r['mtime'])):<20} "
                  f"{r['status']:<9} {r['assertions']:>8,} "
                  f"{(f'{r['wall']:.0f}s' if r['wall'] else '-'):>7} "
                  f"{r['checks_done']:>6} {prog:>7} {_human(r['bytes']):>10}  {note[:48]}")
    if keep is None:
        print("\n  --keep N to prune; nothing is deleted without --apply.")
        return 0

    doomed = rs[keep:]
    if "--keep-green" in sys.argv:
        newest_green = next((r for r in rs if r["status"] == "GREEN"), None)
        if newest_green and newest_green in doomed:
            doomed = [d for d in doomed if d is not newest_green]
            print(f"\n  RETAINED (--keep-green): {newest_green['file']} -- "
                  f"_suite_stats.py sources its canonical figures from the newest GREEN run.")
    if not doomed:
        print(f"\n  nothing to prune: {len(rs)} run(s) <= keep {keep}.")
        return 0
    freed = sum(d["bytes"] for d in doomed)
    print(f"\n  {'PRUNING' if '--apply' in sys.argv else 'WOULD PRUNE'} "
          f"{len(doomed)} run(s), freeing {_human(freed)}:")
    for d in doomed:
        print(f"     {d['file']}   {d['status']:<9} {_human(d['bytes']):>10}")
    if "--apply" not in sys.argv:
        print("\n  DRY RUN. Re-run with --apply to delete. Read the verdict column first: the one\n"
              "  irreversible mistake here is pruning a FAILED run nobody has read yet.")
        return 0
    for d in doomed:
        try:
            os.unlink(os.path.join(RUNDIR, d["file"]))
        except OSError as e:
            print(f"     !! {d['file']}: {e}")
    print(f"\n  pruned {len(doomed)} run(s); {_human(freed)} freed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
