# PureV60 — delegated agencies: fee floor, admission caps, admin names, and a live repair

**7 transactions: 5 module deploys, 1 `create-table`, 1 backfill. 3 new interfaces, 1 new table,
7 modules.** Replayed against live chain content by `_livesandbox.py` — **`ROUND OK`**.

| # | file | what it does |
|---|---|---|
| 01 | `01_deploy.pact` | **`02_IGNIS.pact` FIRST**, then `08_DSA.pact` — **interface `DsaV9`** + `AQP-DSA` |
| 02 | `02_deploy.pact` | `04_TS02-C3.pact` — **interface `TalosStageTwo_ClientThreeV17`** + module `TS02-C3` |
| 03 | `03_deploy.pact` | `04_AQP-BOOT.pact` — **interface `AcquisitionPoolBootV4`** + module `AQP-BOOT` |
| 04 | `04_deploy.pact` | `03_DSP+.pact` (cascade: names the Talos interface) |
| 05 | `05_deploy.pact` | `09_AQP-INFO.pact` (two new `INFO_` previews) + `15_O-UI-FIFTEEN.pact` (live consumer — see below) |
| 06 | `06_create-table_dsa_agency_admin.pact` | **`AQP-DSA.DSA|T|AgencyAdmin`** — hand-written |
| 07 | `07_backfill_dsa_agency_pool.pact` | **the live-defect repair** — hand-written |

**Send them in order.** 06 needs 01 to have landed (the module must declare the table). 07 needs
01 too, and is independent of 06.

**IGNIS SHIPS FIRST, IN THE SAME TRANSACTION AS AQP-DSA, AND THAT ORDER IS LOAD-BEARING.**
`GAS|SET-AGENCY-ADMIN` is a `defconst`, so it evaluates **at module load** and reaches into
IGNIS's `IG|DETER` for the `set-agency-admin` key only the new IGNIS carries. With IGNIS later in
the round, transaction 01 died outright:

```
Key "set-agency-admin" not found in object: {...}   at UC_IgnisDeter
```

This is **not** a "don't call the setter too early" window, which is how it was first written up
here — **the whole transaction aborts and 02-05 never run.** Caught by `_livesandbox.py`, which
replays the round on a virtual chain built from LIVE source. No offline check could have: the gate
loads the tree in genesis order, where IGNIS is always already present, so every suite passes.

**Re-run the simulator after any change to the round's module list or order:**
```bash
python3 REPL/tools/_livesandbox.py --round Deploy/PureV60     # expect: ROUND OK
```

---

## A live consumer that was very nearly missed

`O-UI-FIFTEEN` is an **AppRead**, so it sits in **no deploy chain** — the bundler's own coverage
report called it *"NEITHER PLANNED NOR EXCLUDED"*, and an interface cascade computed from the
deploy chain cannot see it. But it **is deployed**, and its live source holds a `DsaV8`-typed
modref to `AQP-DSA`. This round makes `AQP-DSA` implement `DsaV9` and **drop** `DsaV8`, so that
modref would stop binding and every DSA read behind the agency panel would abort.

It is in transaction 05, **after** `AQP-DSA` in 01, because a modref binds at the *caller's*
deploy time.

**It was found by probing the chain, not by reading the tree.** All 103 live modules were asked
whether their deployed source names `DsaV8`, `TalosStageTwo_ClientThreeV16` or
`AcquisitionPoolBootV3`. Five do — `AQP-DSA`, `TS02-C3`, `AQP-BOOT`, `DSP` and this one — and the
first four were already in the round.

`_livemodules.py --diff` could not have caught it: an AppRead that only renames a modref changes
no function shape. **And `_roundseeds.py` does not exist** — it was written to answer exactly this
question and withdrawn for false positives. Until something replaces it, *probing live modules for
retired interface names is a manual step for any round that retires an interface.*

---

## What the round adds

- **A fee floor set by the operator's Elite tier.** `UC_AgencyFeeFloor` = `50 − elite_index`
  per-mille, so tier 0.0 floors at 5% and tier 7.7 (index 49) at `DSA_FEE_MIN` = 0.1%. Wired into
  all three fee defcaps via `UEV_AgencyFeeAllowed`. A low fee is now something you earn.
- **Admission caps.** Oracle ON: `slot-limit × unit + topup-pct × unit/100`, unset ⇒ uncapped.
  Oracle OFF: floats with the operator's own stake, `own-base + (1+index) × unit`. Checked AFTER
  the stake (`UEV_PoolAdmission`) because a pre-check would have to reimplement the scoring it is
  about to perform.
- **An administrative name table.** `DSA|T|AgencyAdmin` — `admin-name` (vault owner only),
  `slot-limit` / `topup-pct` (operator only). Three name layers resolve outermost-first:
  admin-name → display-name → score-id stem.
- **A dilution metric.** `URC_AgencyDilution` returns live *and* potential (uptime 1000) figures,
  plus the delegator and operator views, per the 2026-12-03 ruling.
- **`UEV_DelegationPoolStamped`** — retires the unstamped open path by refusal.

Design record and all 49 assertions: `OuronetInformational/SPEC-dsa-caps-fees-and-names.md`.

---

## The live defect this round repairs

**Found by migration, not by design.** Moving the REPL suites off `CC_OpenAgency` made the
AQP-BOOT fixture fail; probing chain 0 found the same shape live.

`CustodiansVault` has five agencies. The four opened through `CC_IssueAgency` are correct. The
**first** one — `AncientHoldings`, opened by AQP-BOOT Step 14, which hand-rolled the flow and
passed the ordinary shared `CustodiansPool` that Step 13 created with `AQP-POOL|C_Issue`:

| | live | should be |
|---|---|---|
| `delegation-fvt` | `BAR` | `CustodiansVault-ps_bB-76OYCJ` |
| `delegation-operator` | `BAR` | the operator konto |
| `delegation-floor` | `0.0` | `10000.0` (= `URC_DsaOpenGate`) |
| `DSA|T|OperatorAgency` row | **absent** (4 keys, not 5) | present |

1. **The operator's collateral was never locked.** `UEV_DelegationFloorOk` guards the unstake path
   and opens `(if (or (= lock 0.0) ...) true ...)` — with `lock` 0.0 it returns true
   unconditionally. The 10,000 quintessence the open gate required was pinned by nothing.
2. **The anti-respawn gate did not hold for that operator** — `URC_DsaOperatorHasAgency` answers
   from the missing row, so it read `false`.
3. **The agency's pool was not discoverable through the index** — `UR_DSA-OPA|PoolId` read `BAR`.

**Why the pool is called `CustodiansPool` and not `AncientHoldingsPool`:** under the old signature
the pool was *passed in*, and Step 13 named it after the VAULT — one shared pool for every agency
the vault would ever have. `CC_IssueAgency` names it after the AGENCY. The odd name was the
visible symptom of the shared-pool model.

**Code half (stops the next one):** Step 14 now composes `CC_IssueAgency`; Step 13 no longer
creates a shared pool; `UEV_DelegationPoolStamped` refuses an unstamped pool.
**Data half (fixes the existing one):** transaction 07. Code cannot reach backwards.

---

## The cascade that was NOT taken

The first draft put `DSA|AgencyAdmin` into `AcquisitionSchemasV10` beside its four siblings. That
interface is **live**, so it would have bumped to V11 — and with it the three live interfaces whose
bodies name it (`AcquisitionScoresV14`, `AcquisitionRewardPerShareV15`, `AcquisitionVacateV12`),
taking **all 16 modules of the AQP family**.

**And it would not have deployed.** `04_RPS.pact` is 376,551 bytes of source against a
376,000-byte cap, and it only fits because `AcquisitionRewardPerShareV15` is live and therefore
**stripped** from the emitted transaction. Un-stripping it emitted 378,633 bytes — over the cap —
and `_deploybundle.py` carries a standing instruction that its cap must not be raised again,
because RPS is within ~16,000 bytes of the point where no cap helps and the module itself must be
split.

The schema belongs in the DSA module: **no interface names it**, `UR_DSA-ADM|Row` is module-only,
and StoicSyntax's interface object-return rule already said so. Four interface bumps and twelve
module redeploys existed solely because of where one schema was written. See `08_DSA.pact` `{3.2}`.

---

## MANDATORY post-deploy probe — do NOT seal before it passes

A round can be internally consistent, gate-green, cut cleanly, seal, and **ship nothing** — PureV58
did exactly that. Probe the chain after sending, before sealing.

**The modules:**
```
(ouronet-ns.AQP-DSA.UC_AgencyFeeFloor 0)                                      → 50
(ouronet-ns.AQP-DSA.UC_AgencyFeeFloor 49)                                     → 1
(ouronet-ns.AQP-DSA.URC_AgencyAdmissionCap "<fvt>" "<sid>")                   → answers
(ouronet-ns.AQP-DSA.URC_AgencyDilution "<fvt>" "<sid>")                       → answers
```

**Transaction 06 — the table.** It is hand-written and sent separately; a green module deploy says
nothing about whether it ran:
```
(ouronet-ns.AQP-DSA.UR_DSA-ADM|Row "<fvt>" "<sid>")                           → a row, not an abort
```
An abort naming `DSA|T|AgencyAdmin` means 06 was not sent. **A missing-table error is not
catchable**, so this would blank every delegated screen rather than empty one field.

**Transaction 07 — the repair.** Same reasoning:
```
(ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFvt   "CustodiansPool-ps_bB-76OYCJ") → CustodiansVault-ps_bB-76OYCJ
(ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFloor "CustodiansPool-ps_bB-76OYCJ") → 10000.0
(length (keys ouronet-ns.AQP-DSA.DSA|T|OperatorAgency))                        → 5   (was 4)
```
Still `BAR` / `0.0` / `4` means 07 was not sent.

Then: `python3 REPL/tools/_registrylive.py --record` and
`python3 REPL/tools/_liveinterfaces.py --probe` (which also clears the
`AQP-DSA.DSA|T|AgencyAdmin` entry from `_livetables.py`'s SHIPPING queue — it reports itself stale
once the table exists).
