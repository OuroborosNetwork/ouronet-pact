# SPEC — the DSA management UI contract

What the chain can answer about a delegation vault and its agencies, what each number MEANS, and
the distinctions the UI must not collapse. Written 2026-12-04 alongside PureV60.

Companion to [`SPEC-dsa-caps-fees-and-names.md`](SPEC-dsa-caps-fees-and-names.md), which is the
design record. This one is the **read contract** — it exists because three of these quantities
look interchangeable and are not.

---

## 1. THREE OBJECTS, TWO OWNERS — and one account is usually both

Owner, 2026-12-04: *"me, im the vault owner, and should be managing the vault, but also my own
agency."* The Manager surface therefore splits by **who is asking**, not by object. The same
account routinely holds both roles on the same vault.

| object | key | managed by | what can change after creation |
|---|---|---|---|
| **The vault (FVT)** | `fvt-id` | **FVT owner** (`RPS::UR_FVT|OwnerKonto`) | oracle authority, royalty disposal, reward links, **every agency's `admin-name`** |
| **The agency (pool)** | `fvt-id\|score-entity-id` | **agency operator** (`UR_DSA-AGN|Operator`) | `fee-per-mille`, `slot-limit`, `topup-pct`, `display-name`, close/reopen |
| **The score template** | `fvt-id` → `model-id` | — | **NOTHING. It is immutable.** |

**The template is not manageable and that is deliberate.** `C_DefineDelegationVault` refuses a
second define (`"This FVT is already a DSA vault"`) and there is no setter for `model-id`,
`unit-score` or the multiplet family. Agencies have already minted scores from that model, and the
model decides how those scores behave. Changing it would retune every existing agency's economics
under them. **If it ever needs to change, that is new Pact work — do not design a UI for it.**

The one cross-role surface: **`admin-name` is written by the VAULT OWNER onto an agency row.** It
is the vault's display override for an operator-chosen name it would rather not show. It does NOT
replace the operator's own `display-name`, which stays readable so a UI can show the true name on
hover.

---

## 2. THE TWO SCORES — the distinction the UI exists to make

Owner, 2026-12-04: *"there is the base score, and the final score, and the base score is what
defines the capture number ... they are two separate things."*

| | reader | what it is | what it DRIVES |
|---|---|---|---|
| **BASE** | `URC_AgencyQuintessence` = Σ `UR_SCR|ScoreTotalBaseScore` | raw staked score, before boosts | **how many capture UNITS the agency commands** |
| **DEB (final)** | `URC_ScoreEntityDebTotal` = Σ `UR_SCR|ScoreTotalDebScore` | after boost classes | **how the agency's reward is SPLIT between its members** |

**Boosts raise DEB only. They buy you a bigger slice, never a bigger pie.**

Measured on chain 2026-12-04, every live Custodians agency carries the +5% OG anchor, so DEB sits
5% above BASE throughout. Concretely, for `AncientHoldings`:

```
base 422,139  /  unit-score 20,000  =  21.1   ->  21 units      <- the real answer
deb  443,246  /  unit-score 20,000  =  22.16  ->  22 units      <- what a reader who
                                                                   conflated them expects
```

**A UI that shows one number called "score" is wrong by a whole unit here.** Show both, label which
drives what, and show the uplift as a percentage.

Per-operator twins, for the operator's own slice: `URC_OperatorBaseScore` / `URC_OperatorDebScore`.

---

## 3. HOW MAX UNITS ARE COMPUTED — show the arithmetic, not the result

```
raw_units      = floor( URC_AgencyQuintessence / UR_DSA-TMP|UnitScore )      ; BASE, not deb
capture_units  = oracle ON  ?  min( raw_units, UR_DSA-AGN|Nodes )            ; URC_CaptureUnits
                 oracle OFF ?  raw_units
capture_weight = UC_CaptureWeight( capture_units, UR_DSA-AGN|Uptime )
```

The oracle switch is **protocol-wide**, not per vault: `RPS::UR_ExternalOracle`.

**Live state 2026-12-04: the oracle is OFF, and every agency reports `nodes = 0`.** That is a trap
the UI must state out loud rather than bury:

> **If the oracle is switched ON while `nodes = 0`, every agency's capture drops to ZERO** —
> `min(raw, 0) = 0`. All five live agencies are in that position today.

So the agency panel shows, always: `raw_units`, `nodes`, `capture_units`, and — when the oracle is
OFF — what `capture_units` **would become** if it were switched on. That second figure is the whole
value of the panel.

---

## 4. ADMISSION CAP — a different number in each oracle mode

`URC_AgencyAdmissionCap` returns **the most BARE (base) score this agency will admit**.
`CT_DSA_NO_CAP = -1.0` means **uncapped**, which is not a cap of zero.

| oracle | formula | set by |
|---|---|---|
| **ON** | `slot-limit × unit + topup-pct × unit / 100`, or **uncapped** when `slot-limit = 0` | the OPERATOR |
| **OFF** | `URC_OperatorBaseScore + (1 + elite_index) × unit` — floats with the operator's own stake | nobody; derived |

**With the oracle OFF, `slot-limit` and `topup-pct` are inert.** Setting them is allowed and simply
has no effect — the UI must say so rather than imply the control is live. Lowering a cap **blocks
the next stake; it never evicts** anyone already in.

---

## 5. FEE — floored per operator, and some live fees are below their floor

```
elite_index = major == 0 ? 0 : (major - 1) * 7 + minor      ; UC_EliteIndex
floor_pm    = max( DSA_FEE_MIN, 50 - elite_index )          ; UC_AgencyFeeFloor
```

`UEV_AgencyFeeAllowed` gates **the setter and the open — not existing rows.** So a fee already
below the floor is **grandfathered** and survives until its operator next edits it, at which point
they are forced up.

Measured 2026-12-04, two of five live agencies are below the floor V60 introduces
(`AProfitableStakeTheLowestFeeEver` at 1pm against a floor of 49; `MultiMarketTranzactions` at 1pm
against 11). **The UI must render that as a distinct state — "below your tier floor, grandfathered"
— not as an ordinary editable number**, because the edit that looks harmless raises their fee by
48 per-mille.

---

## 6. NAME RESOLUTION — three layers, outermost first

```
URC_AgencyDisplayName  ->  admin-name          (vault owner's override; BAR = unset)
                       ->  display-name        (operator's own;        BAR = unset)
                       ->  BAR                 (caller derives the stem from the score id)
```

The stem is parsed **client-side** from the score-entity id — there is no `UC_AgencyStemFromEntity`
on chain. Show the resolved name, and the true operator name on hover whenever `admin-name`
overrides it, so an override is visibly an override rather than a rewrite.

---

## 7. DILUTION — `URC_AgencyDilution` returns one object, ten fields

`dilution-live`, `dilution-potential`, `dilution-delegator`, `dilution-operator`, `capture-units`,
`capture-weight`, `uptime`, `deb-score`, `operator-deb-score`, `fee-per-mille`.

Neutral is **1.0**. `dilution-live` uses the last reported uptime; `dilution-potential` recomputes
at uptime 1000 so two agencies can be compared without uptime noise (owner ruling, 2026-12-03).
Ordering to expect: `dilution-delegator < dilution-live < dilution-operator`.

---

## 8. Reader inventory, by panel

**Vault panel** (FVT owner): `UR_DSA-TMP|Active` · `UR_DSA-TMP|UnitScore` · `UR_DSA-TMP|ModelId` ·
`URC_DsaOpenGate` · `UR_DSA-ORA|Guard` · `RPS::UR_ExternalOracle` · `RPS::UR_OracleValidity` ·
`URH_DSA|AgenciesOfVault`

**Agency panel** (operator, and read-only for everyone else): `URC_AgencyQuintessence` ·
`URC_ScoreEntityDebTotal` · `URC_OperatorBaseScore` · `URC_OperatorDebScore` · `URC_CaptureUnits` ·
`UR_DSA-AGN|Nodes` · `UR_DSA-AGN|Uptime` · `UR_DSA-AGN|FeePerMille` · `UR_DSA-AGN|Closed` ·
`URC_AgencyAdmissionCap` · `UR_DSA-ADM|Row` · `URC_AgencyDilution` · `URC_AgencyDisplayName`

**Role tests**: `RPS::UR_FVT|OwnerKonto fvt == me` (vault owner) ·
`URC_DsaOperatorHasAgency fvt me` + `UR_DSA-OPA|ScoreEntityId fvt me` (operator).
