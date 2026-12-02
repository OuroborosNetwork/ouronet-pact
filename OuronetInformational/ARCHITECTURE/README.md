# Moved

<!-- purpose: Pointer only — the architecture inventories moved to ouronet/architecture/; this dir now holds generated artefacts and the test standard. -->

Architecture inventories and REPL specs are now at:

**[`../ouronet/architecture/README.md`](../ouronet/architecture/README.md)**

See **`../INDEX.md`** for the full layout.

- [`RPS-RATIONALE.md`](RPS-RATIONALE.md) — the fourteen largest `;;` rationale blocks moved verbatim out of `04_RPS.pact`, which sits against the per-transaction byte cap. Moved, not dropped; every site in the module points back here.

---

## The gate observatory — THE HARUSPEX (added 2026-12-03)

**`_gate.py` emits a machine-readable run record, and OuronetUI's admin lane renders it.**

```bash
python3 REPL/tools/_gate.py --events        # -> Audit/gate-runs/<stamp>.ndjson
python3 REPL/tools/_gateruns.py             # list runs + total on disk
python3 REPL/tools/_gateruns.py --keep 20 --apply --keep-green
python3 REPL/tools/_toolfamilies.py         # all 176 tools, classified
```

### Why an event stream and not a log parser

The gate emits prose and nothing else — 1,364 lines of carefully-worded sentences, no `--json`.
Regexing that is the obvious approach and the wrong one: the wording changes constantly, and
**`_suite_stats.py` has already been wrong twice for exactly this reason** (it located the gate's
output first by file EXTENSION, then by filename GLOB; both times a correct run was invisible).

So the gate **emits** and the renderer only **draws**.

### The property that matters: a new checker appears for free

`_gatevents.py` carries **no list** of the gate's tools and must never grow one. It wraps
`subprocess.run`, so every `[sys.executable, "tools/_x.py", ...]` invocation is recorded wherever
it sits in those 1,364 lines — including one added tomorrow by someone who has never read it. A
registry there would be a second copy of the gate's structure, and a second copy drifts
(`_patronslots.py`'s five waivers that outlived their sites).

### Strictly additive, and measured rather than asserted

Without `--events`, every recorder function returns immediately and `subprocess.run` is
untouched. **Verified by running the gate both ways: `42,064 assertions / GATE GREEN`,
identical.**

### What the shape of a run actually is

| phase | tools | how | why the UI draws it that way |
|---|---|---|---|
| 1 — static | **86 invocations** across **58 tools** | **sequential, fail-fast** | a chain that visibly STOPS. A red gate names ONE check and hides the other 85 — four separate 8-minute round trips were spent on that on 2026-12-02 |
| 2 — suites | **115 entrypoints** | **parallel**, `os.cpu_count()` workers | a grid sorted by duration: the wall-clock floor is the single longest entrypoint, not the total work |

### Storage

One run is one file; the archive is append-only. **~17 KB per run, so 100 runs ≈ 1.6 MB.**
`_gateruns.py --keep N` prunes, `--apply` required to delete, and `--keep-green` retains the
newest GREEN run because `_suite_stats.py` sources the canonical assertion count from it.

### And the question this answers: are the post-deploy scripts part of the gate?

**No, and the reason is structural rather than historical.** `CLAUDE.md` states it about
`_registrylive.py`: it *"cannot join the gate because the gate must run offline"*. A check that
asks the chain cannot be deterministic and would make a green gate depend on a node being up.

`_toolfamilies.py` derives the split by reading the code — never from a list:

| family | n | what it is |
|---|---|---|
| **gate** | 58 | run by `_gate.py` — offline, deterministic, fatal on every commit |
| **chain** | 7 | asks the CHAIN — cannot join the gate |
| **generator** | 35 | writes a tracked artefact (`--write`); the gate diffs what they produce |
| **analyser** | 76 | read-only measurement, run by hand |

**176 tools, 52,324 lines of auxiliary Python.** The Scripts pane runs the *chain* family; the
Haruspex watches the *gate* family. Two panes, two families, and the division is visible rather
than folklore.
