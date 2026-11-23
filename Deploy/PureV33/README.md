# PureV33 — an agency earns from its stake when the oracle is off

**Generated** by `python3 REPL/tools/_purev33.py --write`. `--check` diffs it against the sources.

**One transaction, one module, `ouronet-ns`, chain 0.**

| file | bytes | contents |
|---|---|---|
| `01` | 59,711 | `AQP-DSA` |

Signed by the Ouronet admin. No interface change, no cascade.

---

## What it fixes

`URC_CaptureUnits` capped capture by `nodes` **unconditionally**:

```pact
(dec (if (< raw nodes) raw nodes))
```

A fresh agency has `nodes: 0`, so a vault running with oracling deliberately **off** — no
reporter, which is the whole point of the switch — gave every agency `min(anything, 0) = 0`.
The agencies staked correctly, reported correct quintessence, and **earned nothing**.

After:

```pact
(if (RPS.UR_ExternalOracle)
    (dec (if (< raw nodes) raw nodes))   ;; ON  — min(stake capacity, oracle-reported nodes)
    (dec raw))                           ;; OFF — the stake alone decides
```

Plus `uptime ≡ 1000` when off, per the same spec clause — otherwise an uptime written while
the oracle was on would keep derating an agency that no reporter can refresh.

**An agency declares nothing, in either mode** (owner ruling, 2026-11-22). Off, the stake
decides. On, the oracle reports and the lower of the two binds. There is no operator-facing
node declaration and none was added.

## It was specified, then lost in a refactor

`Audit/module-audits/AQP/DSA-DELEGATED-STAKING-DESIGN.md` §3:

> **New per-FVT flag:** `oracle-on:bool` — if **off**, the node/uptime check is disabled:
> `capture-units = ⌊Q/unit-score⌋`, `uptime ≡ 1000`, no expiry.

When that per-FVT flag was globalised into `FVT|DsaOracleConfig.external-oracle`, the move
carried the **expiry** half into `URC_MemberEffectiveCapture` and left the **node-cap** half
behind. The switch turned off freshness, not oracling. The flag the spec names is still
written by `XE_SetFvtOracleOn` and **never read**.

## Why no test caught it

Every DSA fixture opens an agency and then **writes an oracle**, so `nodes` was never 0 at the
moment capture was read. `<<TX-P3-03>>` even asserts *"capture-units 0 before oracle"* —
correct while the switch is ON, and the only case exercised. The defect lives exactly where no
fixture went.

**It took mainnet.** `AncientHoldings` opened with Q = 369,920 — 18 units of capacity — and
captured 0.

New coverage, built so it cannot pass vacuously: `<<TX-P3-NO1>>` reports **one** node so the
cap actually bites (capture 1 while the stake supports 3), then `<<TX-P3-NO2>>` flips the
switch and asserts capture becomes **3**, and `<<TX-P3-NO3>>` that it is strictly greater than
the capped 1. A reader that ignored the switch returns 1 in both blocks and fails.

## `--diff` does not list AQP-DSA — the third distinct reason in three rounds

| round | why the module was invisible to selection |
|---|---|
| V31 | — (shape changes were visible) |
| V32 | a **`defconst`** — `DSA_FEE_MIN` 10 → 1 changes no signature |
| **V33** | a **function body** — names and signatures both unmoved |

Shape comparison answers "does this module expose the same things?", never "does it compute
the same answer?". The round is therefore **stated** rather than derived: `_purev33.py`
declares `EXPECTED` and fails the build in **both** directions if the emitted set drifts.

## After the send — one call per agency

`capture-units` is **stored**, refreshed on a stake, an unstake or an oracle write. Every
agency opened before this keeps its stale value until one of those happens, or until anyone
calls the permissionless:

```pact
(ouronet-ns.TS02-C3.AQP-DSA|C_RecomputeCapture
    (read-string "patron")
    "CustodiansVault-ps_bB-76OYCJ"
    "T|AncientHoldingsBronze-zYrSXr1F0TUa|AncientHoldingsSilver-zYrSXr1F0TUa|AncientHoldingsGolden-zYrSXr1F0TUa")
```

That turns `AncientHoldings`' stored 0 into **18**. Any account may call it — it takes no
privileged capability, which is why it exists.

Then run the post-deploy scripts; the surface does not move, so the npm package needs no
republish this time.
