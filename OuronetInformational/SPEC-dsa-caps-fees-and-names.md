<!-- purpose: SPEC for PureV60 — the DSA agency fee floor, the admission caps, the admin-name
table, and the dilution metric. Written BEFORE implementation; every numbered assertion is a
REPL test that must exist. -->
# SPEC — DSA agency caps, fee floor, and administrative names (PureV60)

> **STATUS: DESIGN SETTLED, NOT IMPLEMENTED.** Owner decisions of 2026-12-03. Everything below
> is to be built and REPL-tested in ONE round. The numbered `A-*` lines are assertions: each is a
> test that must exist and pass, and together they are the definition of "done".
>
> **SCOPE NOTE, recorded once and not argued again.** This is three mechanics in one round, one
> of which (admission caps) changes live economics. I proposed splitting it; the owner chose one
> round. The mitigation is that §7's assertion list is exhaustive and the post-deploy chain probe
> in §8 is mandatory — PureV58 shipped a round that was internally consistent and did nothing.

---

## 0. What is ALREADY TRUE and needs no code

Verified on chain and in source before writing a line. Both halves of the boost rule already
behave as the owner specified:

| | reader | boost included? |
|---|---|---|
| capture units / caps | `DSA::URC_AgencyQuintessence` → `SCR::UR_SCR|ScoreTotalBaseScore` | **NO** |
| reward split | `RPS::URC_ScoreEntityUserWeight` → *"Σ user **deb** over the 3 bundled legs"* | **YES** |

So the owner's example — 7 golden fragments + 1 OG-minter = `(700+1000) × 1.05 = 1785` score —
already counts **1700** toward units and **1785** toward the split. **No change required.**

**ONE NUANCE WORTH KNOWING:** the split weight is `deb`, which is `(base + boost) × Elite-DEB`.
So a delegator's own Elite standing moves their share too, not only the nonce boost. On
CustodiansVault DEB is off, so today this is inert — but it is not inert by design.

---

## 1. Fee floor by operator Elite tier

**Rule.** The lowest fee an agency may set is decided by the **OPERATOR's** Ouronet account
(owner, verbatim: *"the agency owner aka the agency operator ouronet account is what gates the
fee. so if bob opens agency and has no elite tier, as low as he can set is 5%"*).

```
ET_index   = 0 when major = 0, else (major − 1) × 7 + minor        range 0..49
floor_pm   = 50 − ET_index                                          range 50..1  (5.0% .. 0.1%)
```

Integer arithmetic, no table, and it lands exactly on the existing `DSA_FEE_MIN = 1`.
`DSA_FEE_MAX = 500` is unchanged.

**Three write paths, all gated on the OPERATOR's tier** — including the one the VAULT OWNER
calls, because it is still the operator's agency:

| entrypoint | caller | tier read from |
|---|---|---|
| `DSA|C>OPEN-AGENCY` | operator | `executor` (is the operator) |
| `DSA|C>REOPEN-AGENCY` | operator | `executor` (is the operator) |
| `DSA|C>SET-AGENCY-FEE` | **vault owner** | `UR_DSA-AGN|Operator` — **not** `executor` |

**ASSERTIONS**
- `A-FEE-1` tier 0 (major 0) → floor 50pm; setting 49pm is REFUSED, 50pm accepted.
- `A-FEE-2` tier 7.7 (index 49) → floor 1pm; 1pm accepted.
- `A-FEE-3` tier 1.1 (index 1) → floor 49pm; 48pm REFUSED.
- `A-FEE-4` tier 4.6 (index 27) → floor 23pm.
- `A-FEE-5` `SET-AGENCY-FEE` by the vault owner reads the **operator's** tier, not the owner's:
  a high-tier vault owner CANNOT set a low fee on a low-tier operator's agency.
- `A-FEE-6` `DSA_FEE_MAX` still refuses 501pm at every tier.
- `A-FEE-7` the floor is checked on WRITE ONLY. An operator who sets 1pm at tier 7.7 and then
  loses tier keeps 1pm until the next write. **Deliberate** — continuous enforcement needs a
  cron. The UI surfaces the violation.

### 1.1 Backfill
A **separate signed transaction**, not part of the module deploy, so that code landing and other
people's fees changing are not one irreversible act. Raises any agency whose fee is below its
operator's floor, to exactly that floor.

Measured against CustodiansVault, 2026-12-03 — **2 of 5 repriced**:

| agency | tier | idx | floor | fee now | after |
|---|---|---|---|---|---|
| AProfitableStakeTheLowestFeeEver | 1.1 | 1 | 49pm | 1pm | **49pm** |
| MultiMarketTranzactions | 6.4 | 39 | 11pm | 1pm | **11pm** |
| AncientHoldings | 7.6 | 48 | 2pm | 70pm | unchanged |
| DhVision | 4.6 | 27 | 23pm | 50pm | unchanged |
| MikkiMouse | 7.3 | 45 | 5pm | 25pm | unchanged |

- `A-BF-1` the backfill is idempotent — a second run changes nothing.
- `A-BF-2` it never LOWERS a fee.
- `A-BF-3` it skips closed agencies.

---

## 2. Admission caps — the slot economy

**Everything is measured in BARE (base) score.** Owner: *"it should be measured in bare score,
and bare score is what should fill towards the unit limit."* Boosts do not consume slots and do
not create them.

```
unit_score = DSA-TMP|UnitScore(fvt)        e.g. 20,000
```

### 2.1 Oracle reporting ON

The operator declares a slot limit and an optional topup:

```
cap_base = slot_limit × unit_score  +  topup_pct × unit_score / 100
```

- `slot_limit` — whole units, operator-set. **Unset ⇒ NO admission cap** (owner: *"If he doesnt
  set it, there is no upper limit"*), and capture remains `min(raw, nodes)`.
- `topup_pct` — integer **1..99**, a percentage of ONE unit, not of the total. Default 0.
  Max 99% = just under one unit, so a topup can never manufacture a whole slot.

Worked (owner's): slot 15, topup 15% → `300,000 + 3,000 = 303,000` bare score admissible.
Whatever that becomes after boosts (say 315,000) is split across **15 units** of reward.

**CAPTURE IS UNCHANGED IN THIS MODE**: `min(floor(Q_base / unit_score), nodes)`. The slot limit
governs ADMISSION, the oracle's `nodes` governs CAPTURE. They are different questions.

### 2.2 Oracle reporting OFF

```
cap_base = (1 + ET_index) × unit_score          ← STRANGERS ONLY
```

**The operator's own stake is NOT counted against this cap, and does not raise it.** Owner:
*"the cap is only that which is decided by his elite tier. What he stakes isnt really included in
the cap we verify towards… it just adds as many new units as his base score computes to."*

Worked (owner's): tier 7.6 → `ET_index = (7−1)×7 + 6 = 48` → `1 + 48 = 49` stranger units.
Strangers may stake up to `49 × 20,000 = 980,000` bare. The operator separately stakes 157,000
bare = 7 more units. **Total capture units = 49 + 7 = 56** — *not* 58, because the boosts that
take the score to 1,166,700 buy no units.

`topup_pct` is **ignored** when the oracle is off.

### 2.3 Shared rules
- Lowering `slot_limit`/`topup_pct`, or losing tier, **blocks new stake but evicts nobody**.
- Admission is checked against the **post-stake** total: `new_total_base ≤ cap_base`.

**ASSERTIONS**
- `A-CAP-1` ON, slot 15 topup 0: staking to exactly 300,000 base succeeds; 300,001 REFUSED.
- `A-CAP-2` ON, slot 15 topup 15: 303,000 succeeds; 303,001 REFUSED.
- `A-CAP-3` ON, topup 100 and topup 0 are both REFUSED as invalid (valid range 1..99, plus unset).
- `A-CAP-4` ON, `slot_limit` unset ⇒ any stake admitted; capture still `min(raw, nodes)`.
- `A-CAP-5` ON, capture is unaffected by `slot_limit` — set slot 50 with nodes 3 ⇒ capture 3.
- `A-CAP-6` OFF, tier 0 ⇒ strangers capped at `1 × unit_score`; the operator may exceed it freely.
- `A-CAP-7` OFF, tier 7.7 (index 49) ⇒ strangers capped at `50 × unit_score`.
- `A-CAP-8` OFF, operator's own stake does NOT consume stranger capacity (stake own 10 units,
  strangers still admitted to their full `1 + ET_index`).
- `A-CAP-9` OFF, units = stranger units + operator units, computed on BASE: the owner's
  157,000-base / 164,850-score operator contributes **7**, never 8.
- `A-CAP-10` OFF, `topup_pct` is ignored even when set.
- `A-CAP-11` lowering the cap below the current total blocks new stake and unstakes NOBODY.
- `A-CAP-12` a boost-only increase in score never changes admitted-base or unit count.
- `A-CAP-13` admission uses post-stake totals — a stake that would cross the cap is refused
  whole, not partially admitted.

---

## 3. The admin-name table

A NEW table, not a field on `DSA|Agency`. **The reason is mechanical, not stylistic:** a new field
on a live table leaves every existing row without it, and `with-default-read` defaults an absent
ROW rather than an absent FIELD — so a field needs a backfill and a table does not.

**THREE NAME LAYERS, resolved outermost-first:**

| layer | set by | fallback when BAR/absent |
|---|---|---|
| administrative name | **vault owner** | ↓ |
| `DSA|Agency.display-name` | **operator** (already exists) | ↓ |
| the triplet's score-id stem | derived | — |

The table also carries the operator-set admission fields, because they key identically — **but
the write permissions differ and that is the whole point:**

| field | writer |
|---|---|
| `admin-name` | **vault owner only** |
| `slot-limit` | **agency operator only** |
| `topup-pct` | **agency operator only** |

**ASSERTIONS**
- `A-NAME-1` unset admin-name ⇒ reader returns the operator's `display-name`.
- `A-NAME-2` `display-name` also BAR ⇒ reader returns **BAR**, and the CALLER derives the stem.
  Layer 3 is deliberately not on chain: the stem is already parsed from the score-entity-id by
  the client, and `UR_DSA-AGN|DisplayName` has answered BAR for exactly that since the field
  existed. Deriving it in Pact would charge gas per read and create a second definition of the
  stem that could disagree with the one already rendering.
- `A-NAME-3` the vault owner CAN set `admin-name`; the operator CANNOT.
- `A-NAME-4` the operator CAN set `slot-limit`/`topup-pct`; the vault owner CANNOT.
- `A-NAME-5` a stranger can set none of the three.
- `A-NAME-6` setting an admin-name never alters `display-name` — the true name stays readable
  (the UI shows it on hover).
- `A-NAME-7` the table survives agency close/reopen: a reopened agency keeps its admin name.

---

## 4. The dilution metric — and why it beats a reward-per-score figure

Normalised against a reference agency of exactly one unit, no boost, no delegators, so
**1.0000 = "as good as staking a bare unit solo"**.

```
U  = capture units (after caps)      S = total score of the agency (deb — the split basis)
S_op, S_del = operator's / delegators' share of S          f = fee fraction

DILUTION DEGREE      D      = U × unit_score / S
NEGATIVE DILUTION    D_del  = D × (1 − f)                   ← what a delegator earns per score
POSITIVE DILUTION    D_op   = D × (1 + f × S_del / S_op)     ← what the operator earns per own score
NEUTRAL                     = 1.0000
```

Owner's example (56 units, S = 1,166,700, D = 0.9600):

| fee | negative | neutral | positive |
|---|---|---|---|
| 7.0% | 0.8928 | 1.0000 | 1.3684 |
| 2.5% | 0.9360 | 1.0000 | 1.1058 |
| 0.1% | 0.9590 | 1.0000 | 0.9658 |

**WHY THIS IS BETTER THAN `RPSU = 1,000,000 × (W_i/ΣW) × (1−f_i) / S_i`**, which I proposed first:
RPSU is denominated in injected-tokens-per-score and so depends on the vault's total capture
weight and on an arbitrary 1,000,000 constant. Its `W_i/ΣW` term **cancels** when comparing
agencies in one vault — every unit pays the same — so it carries no information the dilution ratio
does not, while being incomparable across vaults and injection sizes. The three-point line also
makes the fee visible as a **spread** rather than folded invisibly into one number, which is
exactly what a delegator choosing an agency needs to see.

### 4.1 Uptime — RULED 2026-12-03: two numbers, not one

Owner: *"the dilution metric should include the uptime when oracle is on, and should show the
values computed with the last presented value… again a 100% uptime for comparison purposes."*

So D is reported **twice**, and the pair is the point:

```
ORACLE ON    D_live      = capture_weight × unit_score / S      where capture_weight = U × uptime/1000
             D_potential = U × unit_score / S                   (uptime forced to 1000)
ORACLE OFF   D_live  ==  D_potential                            (uptime is 1000 by definition)
```

`D_live` is what the agency pays **today**, on the oracle's last reported uptime. `D_potential`
is what it would pay at full attendance — the like-for-like figure that makes two agencies
comparable when one has a bad reporting window.

**WHY BOTH AND NOT EITHER.** `D_live` alone punishes an agency for a transient outage and reads
as a worse deal than it is. `D_potential` alone hides a chronically absent operator behind a
flattering ratio. Shown together, the GAP between them is the operator's attendance record, which
is a number a delegator should see rather than infer.

`D_del` and `D_op` are derived from **`D_live`** — a delegator earns on what is actually paid,
not on what would be paid at full uptime.

- `A-DIL-1` solo operator, 1 unit, no boost, no delegators, fee 0 ⇒ D = 1.0000 exactly.
- `A-DIL-2` boosts lower D and never raise it (score rises, units do not).
- `A-DIL-3` `D_del < D < D_op` whenever `f > 0` and `S_del > 0`.
- `A-DIL-4` `f = 0` ⇒ `D_del = D_op = D`.
- `A-DIL-5` `S_del = 0` (no delegators) ⇒ `D_op = D` regardless of fee.
- `A-DIL-6` oracle OFF ⇒ `D_live == D_potential` exactly.
- `A-DIL-7` oracle ON, uptime 1000 ⇒ `D_live == D_potential`.
- `A-DIL-8` oracle ON, uptime 500 ⇒ `D_live == D_potential / 2`.
- `A-DIL-9` `D_del`/`D_op` derive from `D_live`, not `D_potential` — a delegator earns on what
  is actually paid.

---

## 4b. The unstamped agency pool — a LIVE defect found while migrating the suites, and its repair

Found 2026-12-03, not designed: migrating the REPL suites off `CC_OpenAgency` made the AQP-BOOT
fixture fail, and the chain probe that followed found the same shape live.

**Measured on chain 0.** `CustodiansVault` has five agencies. The four opened through
`CC_IssueAgency` are correct — pool stamped `delegation-fvt=CustodiansVault`, `floor=10000`. The
fifth, `AncientHoldings`, was opened by AQP-BOOT **Step 14**, which hand-rolled the flow and
handed `CC_OpenAgency` the pre-existing *ordinary* `CustodiansPool` that Step 13 created with
`AQP-POOL|C_Issue`:

| | live value | should be |
|---|---|---|
| `delegation-fvt` | `BAR` | `CustodiansVault-ps_bB-76OYCJ` |
| `delegation-operator` | `BAR` | the operator konto |
| `delegation-floor` | `0.0` | `10000.0` (= `URC_DsaOpenGate`) |
| `DSA|T|OperatorAgency` row | **absent** (4 keys, not 5) | present |

**Why it is called `CustodiansPool` and not `AncientHoldingsPool`.** Under the old signature the
pool was *passed in*, and Step 13 had named it after the VAULT (`BOOT|POOL_CUSTODIANS`) — one
shared pool for every agency the vault would ever have. `CC_IssueAgency` derives the name from the
AGENCY (`<agency-name>Pool`), which is why the four self-service pools are named after themselves.
The odd name was the visible symptom of the shared-pool model.

### 4b.1 Assertions

| # | assertion |
|---|---|
| A-POOL-1 | `delegation-floor = 0.0` short-circuits `UEV_DelegationFloorOk` to `true`, so the operator's collateral is **not locked at all** — not merely under-locked. |
| A-POOL-2 | A blanked `DSA|T|OperatorAgency` row is indistinguishable from an absent one, because `URC_DsaOperatorHasAgency` is a `with-default-read` on `score-entity-id != BAR`. |
| A-POOL-3 | With that row absent, `URC_DsaOperatorHasAgency` is `false`, so **"one agency per operator per vault, EVER" does not hold** for that operator. |
| A-POOL-4 | `UR_DSA-OPA|PoolId` returns `BAR`, so the agency's pool is discoverable only via the anchor rung's `ScoreAqpoolLink`. |
| A-POOL-5 | `UEV_DelegationPoolStamped` refuses an unstamped pool on every FUTURE open, and runs **after** the admit so it shadows no older guard. |
| A-POOL-6 | AQP-BOOT Step 14 composes `CC_IssueAgency`; Step 13 no longer creates a shared pool. `AcquisitionPoolBootV3 → V4` (8 params → 5). |
| A-POOL-7 | The repair derives every value from the chain — no vault id, pool id, konto or floor is hardcoded — and takes the floor from `URC_DsaOpenGate`, the same function `CC_IssueAgency` passes to `XE_IssueDelegationPool`. |
| A-POOL-8 | The repair is idempotent: step 1 writes only when `delegation-fvt` is `BAR`, step 2 only when `URC_DsaOperatorHasAgency` is false. Proven by loading the shipped file **twice**. |
| A-POOL-9 | A pool stamped for a DIFFERENT vault **aborts** rather than being overwritten; an agency whose anchor carries no pool link **aborts** rather than being skipped. |
| A-POOL-10 | A CLOSED agency is stamped but left at floor `0.0`, because the floor IS the open/closed mark (`UEV_DelegationFloorOk`'s own convention). All five live agencies read `closed = false`. |

Covered by `REPL/Kursan/dsa-two-agencies.repl` `<<2A-53>>..<<2A-56>>`, which reproduces the live
state field-for-field, loads `Deploy/PureV60/07_backfill_dsa_agency_pool.pact` twice, and asserts
the *consequence* in both directions with identical arguments — a withdrawal that breaches the
restored floor is permitted while the floor reads `0.0` and refused once it does not.

---

## 5. What is NOT in this round
- Continuous re-enforcement of the fee floor or caps on tier drift (needs a cron).
- Eviction of over-cap stake. Caps block admission only, forever.
- Any UI. Discussed after deploy, per owner.

---

## 6. Open
Nothing. The uptime question was ruled in §4.1 on 2026-12-03.

---

## 7. Post-deploy verification — MANDATORY, and not optional for the reason V58 proved
A round can be internally consistent, gate-green, cut cleanly, seal, and **ship nothing**. After
sending, probe the chain before sealing:

```bash
# the fee floor exists
(ouronet-ns.AQP-DSA.UC_AgencyFeeFloor 0)    → 50
(ouronet-ns.AQP-DSA.UC_AgencyFeeFloor 49)   → 1
# the name resolver falls back
(ouronet-ns.AQP-DSA.URC_AgencyAdminName "CustodiansVault-ps_bB-76OYCJ" "<sid>")
# the cap reader answers for a live agency
(ouronet-ns.AQP-DSA.URC_AgencyAdmissionCap "CustodiansVault-ps_bB-76OYCJ" "<sid>")
```
An abort or a `no such member` means the round did not land. **Do not seal.**

**And the repair must be probed separately**, because transaction 08 is hand-written and sent
after the module deploys — a green deploy says nothing about whether it ran:

```
(ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFvt   "CustodiansPool-ps_bB-76OYCJ")  → CustodiansVault-ps_bB-76OYCJ
(ouronet-ns.AQP-POOL.UR_AQP|PoolDelegationFloor "CustodiansPool-ps_bB-76OYCJ")  → 10000.0
(length (keys ouronet-ns.AQP-DSA.DSA|T|OperatorAgency))                          → 5   (was 4)
```

All three still reading `BAR` / `0.0` / `4` means transaction 08 was not sent.
