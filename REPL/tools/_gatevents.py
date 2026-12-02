#!/usr/bin/env python3
"""NDJSON event recorder for `_gate.py` -- the machine-readable half of a gate run.

    python3 REPL/tools/_gate.py --events                 # writes Audit/gate-runs/<stamp>.ndjson
    python3 REPL/tools/_gate.py --events /tmp/run.ndjson # or an explicit path

WHY THIS EXISTS, AND WHY IT IS NOT A LOG PARSER. `_gate.py` emits human prose and nothing else:
no `--json`, no structured output, 1,319 lines of carefully-worded sentences. The obvious way to
visualise a run is to regex that prose, and it is the wrong way -- the wording changes constantly
(several of its messages were edited the same day this file was written), and `_suite_stats.py`
has ALREADY been wrong twice for exactly this reason: once it located the gate's output by FILE
EXTENSION, once by FILENAME GLOB, and both times a correct run was invisible to it. A renderer
built on prose becomes a second thing to maintain every time someone improves a message.

So the gate EMITS and the renderer only draws.

THE DESIGN PROPERTY THAT MATTERS: A NEW CHECKER APPEARS FOR FREE. This module does not carry a
list of the gate's 53 tools, and must never grow one. It wraps `subprocess.run` instead, so every
`[sys.executable, "tools/_x.py", "--check"]` the gate runs is recorded wherever it sits in those
1,319 lines -- including one added tomorrow by someone who has never read this file. A registry
here would be a second copy of the gate's structure, and a second copy is a thing that drifts
(see `_patronslots.py`'s five waivers that outlived their sites).

STRICTLY ADDITIVE, AND THAT IS TESTABLE. Without `--events` every function here returns
immediately and `subprocess.run` is untouched. With it, the wrapper returns the SAME
CompletedProcess the gate would have got. The claim is checked rather than asserted:
`--events-selftest` runs the gate twice and compares exit code and assertion count.
"""
import io
import json
import os
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RUNDIR = os.path.join(ROOT, "Audit", "gate-runs")

_fh = None
_t0 = None
_seq = 0
_nstatic = 0
_nfail = 0
_path = None


def active():
    return _fh is not None


def _emit(**kw):
    """One NDJSON line. Never raises -- a recorder that can break the gate is not additive."""
    global _seq
    if _fh is None:
        return
    _seq += 1
    kw["seq"] = _seq
    kw["t"] = round(time.time() - _t0, 3)
    try:
        _fh.write(json.dumps(kw, ensure_ascii=False) + "\n")
        _fh.flush()          # FLUSHED PER LINE: the whole point is watching a run in progress,
                             # and a buffered stream is indistinguishable from a hung gate.
    except Exception:
        pass


def start(dest, argv, workers):
    """Open the stream. `dest` may be a path, or "" for the default run directory."""
    global _fh, _t0, _path
    _t0 = time.time()
    if dest:
        _path = dest if os.path.isabs(dest) else os.path.join(ROOT, dest)
    else:
        os.makedirs(RUNDIR, exist_ok=True)
        _path = os.path.join(RUNDIR, time.strftime("%Y-%m-%dT%H-%M-%S") + ".ndjson")
    os.makedirs(os.path.dirname(_path), exist_ok=True)
    _fh = io.open(_path, "w", encoding="utf8")
    _emit(ev="run", started=time.strftime("%Y-%m-%d %H:%M:%S"), pid=os.getpid(),
          argv=list(argv), workers=workers, root=ROOT)
    return _path


def path():
    return _path


def wrap_subprocess():
    """Record every tool the gate shells out to, by wrapping subprocess.run.

    IT RECORDS ONLY THE GATE'S OWN TOOL CALLS, not `pact` and not arbitrary commands: the filter
    is `[sys.executable, "tools/_x.py", ...]`, which is the one shape the 61 static-check sites
    all share. `pact` invocations are recorded separately by `suite()`, which already has the
    parsed assertion counts and would be wasted here.
    """
    if _fh is None:
        return
    real = subprocess.run

    def shim(cmd, *args, **kw):
        tool = None
        if isinstance(cmd, (list, tuple)) and len(cmd) >= 2 and str(cmd[0]) == sys.executable:
            second = str(cmd[1])
            if second.startswith("tools/") and second.endswith(".py"):
                tool = os.path.basename(second)[:-3]
        if tool is None:
            return real(cmd, *args, **kw)
        global _nstatic
        _nstatic += 1
        t = time.time()
        r = real(cmd, *args, **kw)
        secs = time.time() - t
        out = ((r.stdout or "") + (r.stderr or "")) if hasattr(r, "stdout") else ""
        _emit(ev="check", phase="static", name=tool,
              flags=[str(c) for c in cmd[2:]],
              rc=r.returncode, secs=round(secs, 3),
              status="ok" if r.returncode == 0 else "nonzero",
              detail=_summarise(out))
        return r

    subprocess.run = shim


def _summarise(out, limit=400):
    """The LAST meaningful line, which is where this family of tools puts its verdict.

    Not the first and not everything: every `_x.py --check` in this tree ends on a one-line
    summary ("dot-pin: clean -- 494 dot call site(s) ...") and prints its evidence above it. The
    renderer wants the verdict; the full output is still on the gate's own stdout for anyone who
    needs it.
    """
    lines = [l.rstrip() for l in (out or "").splitlines() if l.strip()]
    return lines[-1][:limit] if lines else ""


def manifest(n_suites, n_reachable):
    _emit(ev="manifest", static_so_far=_nstatic, suites=n_suites, reachable=n_reachable)


def suite(r):
    """One REPL entrypoint finished. `r` is run_one's own dict -- no second parse."""
    global _nfail
    broke = (not r.get("ok")) or r.get("fail")
    if broke:
        _nfail += 1
    _emit(ev="suite", phase="repl", name=os.path.basename(r["path"]), path=r["path"],
          secs=round(r["secs"], 3), pos=r["pos"], neg=r["neg"], fail=r["fail"],
          status="BROKEN" if broke else "ok",
          detail=(r.get("tail") or "")[:1200])


def verdict(status, pos=0, neg=0, wall=0.0, detail=""):
    _emit(ev="verdict", status=status, positive=pos, negative=neg,
          assertions=pos + neg, wall=round(wall, 3), static=_nstatic,
          broken=_nfail, detail=detail[:600])


def close():
    global _fh
    if _fh is not None:
        try:
            _fh.close()
        except Exception:
            pass
        _fh = None


def abort(msg):
    """The gate died on a static check. Called from the exit hook, so a FAIL is never missing.

    WITHOUT THIS A RED RUN HAS NO VERDICT LINE. Phase 1 is fail-fast -- 61 checks, each ending in
    `sys.exit("GATE FAILED: ...")` -- so the common red path never reaches the bottom of main()
    where the green verdict is written. A renderer would then show a run that simply stopped,
    which is exactly how a crash looks.
    """
    if _fh is None:
        return
    _emit(ev="verdict", status="FAILED", static=_nstatic, broken=_nfail,
          assertions=0, detail=str(msg)[:600], phase="static")
    close()
