# HANDOFF — Primal VESTA reward lane and the Dominance Point

**Status:** the on-chain MECHANISM is built and green (§11). Four owner questions remain open
(§9), and they block the FORGE, not the lane.
**Owner rulings captured:** 2026-11-30.

---

## 1. What this is

A new reward lane distributing **Primal VESTA** to five FVTs. Unlike every existing
lane, what a user collects is split in two by a **Dominance Point** — the portion of
their stake below the DP collects as **Raw VESTA**, the portion above as **Condensed
VESTA**. Those two are forge inputs: burned to mint the four end variants.

```
DSP mints Primal ──inject──> lane ──collect──> Raw + Condensed ──forge──> Native
                                                                          Sleeping
                                                                          Frozen
                                                                          Blessed
```

## 2. The Dominance Point formula — **REWRITTEN 2026-12-02, and the SIGN INVERTED**

> **WHAT THIS SECTION USED TO SAY.** `DP% = base × (10 − EliteTierMajor)/10`, factorised as
> `m_u = (10 − major)/10`, with: *"Tier direction is as published and is deliberate (owner,
> 2026-11-30): higher Elite tier ⇒ lower DP ⇒ reach dominance sooner ⇒ less Sleeping/Frozen
> capacity."* It was implemented that way, pinned that way, and shipped.
>
> **Owner ruling, 2026-12-02, reverses it:** *"The purpose of the elite account is to increase
> the mining capacity with Vesta tokens. Someone with a high elite account should be able to mint
> more vesta tokens than someone simply splitting."* The old factor did the opposite, and it also
> **paid for account-splitting twice over** — N accounts each got a smaller share AND a bigger
> point. Measured: 67,600 elite AURYN on one account gave `0.3 g`; split 644 ways, `644 g`.
>
> The full derivation, the four proposals that were measured and discarded on the way, and the
> Sybil theorem that says why this cannot be fully closed inside one formula, are in
> **`OuronetInformational/SPEC-vesta-elite-capacity.md`**. Read that before changing any
> coefficient here.

The **base curve is untouched** and still reproduces the published 15.21% at V = 100,000:

```
SF   = 1 + (V / 1000) / 1000           ;; V in STOA (see §3)
SL   = 2 + 5 / SF
SN   = 25 + 75 / SF
base = SN / log_SL(V)                   ;; percent
```

What changed is the per-account term, and a second one was added:

```
g    = base / 100 * W                  ;; lane-level, ACCOUNT-FREE -- stored once per inject
m_u  = clamp( Elite-DEB(u), 1.0, 4.71 ) ;; user-level: DEB, NOT a tier factor
D_u  = g * m_u                          ;; the user's own threshold

M_u  = 1 + 0.5 * log2(1 + floor(nativeEliteAuryn(u)) / 10000)   ;; the CAPACITY multiplier
```

**`m_u` and `M_u` do different jobs and must not be confused.** `m_u` (DEB) decides *where the
line falls* — how much of a collection arrives as Raw rather than Condensed. `M_u` multiplies
*the whole collection*, both legs. Your stake decides how much you earn; your elite AURYN decides
how much of it comes out free, and how much there is.

**And they read two different elite-AURYN figures, on purpose.** DEB comes from
`ELITE::URC_EliteAurynzSupply`, which sums six buckets including frozen and sleeping. `M` reads
the plain `DPTF::UR_AccountSupply` — **native only** (owner: *"no freezing or sleeping elite auryn
counts for the elite auryn number"*). Frozen elite AURYN therefore buys status and no capacity.

**The published 4.56% figure is now WRONG rather than stale**: it was `15.206151 × 0.3`. A tier-7
account at the top DEB now gets `15.206151 × 4.71 = 71.62%`. The gitbook page needs correcting.

**`M` is also what bounds VESTA emission, permanently.** `minted ≤ E × max(M)`, and `max(M)` is
pinned by the most elite AURYN that can ever exist (1,051,213, from OURO supply over the
elite-auryndex) → **4.364785×, forever**. There is no acceleration mechanism.

## 3. What V and W are — NOT dollars

Owner ruling: **denominate in STOA, not USD.** Pegging VESTA/Unity production to a dollar
value ties it to the very thing Unity exists to replace.

| FVT | class | staked | V / W source |
|---|---|---|---|
| `UnityVault-g7T0BfIwYqWN` | vault | Unity | `SWPI::URC_WorthWSTOA` (Unity/SilverStoa pool) |
| `VestaMakerVault-u-w5Z6mfnao2` | vault | VESTA | `SWPI::URC_WorthWSTOA` (VESTA/OURO → primordial) |
| `StoicismVault-VbI5pmK2CWEf` | vault | Stoicism | **raw score directly** — no pool exists or ever will |
| `OuroLpFarm-x_P-KU2bWWt9` | farm | LP | `RPS::URC_MemberStakedStoaValue` summed |
| `SilverStoaLpFarm-TauC554dYjI9` | farm | LP | `RPS::URC_MemberStakedStoaValue` summed |

**Raw amounts only** — no extra weights, no DEB, no bonuses, in `V`, `W` or `w_u`. The elite
influence enters *only* through `m_u` (DEB, on the threshold) and `M_u` (native elite AURYN, on
the whole collection) — see §2.

**Verified present:** `SWPI::URC_WorthWSTOA (id, amount)` (`16_SWPI.pact:1901`),
`SWP::UR_StoaValue` / `URC_LpCapacity` (`15_SWP.pact:1079/1183`),
`RPS::URC_MemberStakedStoaValue` (`04_RPS.pact:1560`),
`DALOS::UR_Elite-Tier-Major` (`01_DALOS.pact:1332`).

### Thresholds

1. **Below 10,000 STOA total FVT value → no Dominance Point.** Everything collects Raw.
   (Supersedes the published $1,000 floor.)
2. **Stoicism is exempt from the floor.** Scarce token; DP applies always.

Scope is the **whole FVT entity** (owner ruling), not per member pool.

## 4. Why no split is needed at inject

The aggregate split would need `Σ_u min(w_u, D_u)` — a scan. It is never required,
because **the two halves come out of one amount**:

```
user u accrues:  A * w_u / W
      of which:  A * min(w_u, D_u) / W      raw
            and: A * (w_u - D_u)+ / W       condensed
Σ over users  =  A                           always, for any distribution
```

So the lane holds undifferentiated Primal, and Raw/Condensed are **minted per user at
collect**, in whatever quantities emerge. Inject stays **O(1) in users** — it writes one
row regardless of whether the FVT has 3 stakers or 1,000,000.

**AMENDED 2026-12-02 — `Σ over users = A` NO LONGER HOLDS, by design.** The elite capacity
multiplier `M_u` (§2) scales each collector's whole collection, so the collect **burns the nominal
amount and mints `payout × M_u`**. The sum over users is `A × Σ(share_u × M_u)`, which is `A` only
if nobody holds elite AURYN and is at most `A × 4.364785`. The extra Primal is never held by
anyone — a collect converts Primal into the pair in one breath — so there is no top-up mint step;
the difference between the burn and the mints *is* the top-up, and `AQP-DOM.DOM|T|Mint` records it
because no DPTF supply figure can separate it from what was earned.

**What the O(1) property survives on** is that `g` is stored per inject and `m_u`/`M_u` are
sampled per collector at settle. Nothing per-user is written at inject, and nothing per-epoch is
written per user, which is the whole reason this mechanic is affordable.

## 5. Why Primal, and why it is mintable only by DSP

Primal is a **permission boundary**, not a label. If the lane held plain VESTA, anyone
could inject market-bought VESTA and collect it back as forge input. Primal mintable only
by the Dispenser Standard Ouronet Account means nothing enters the lane that did not come
from emission.

## 6. The epoch log — exactness without a fan-out

A user's split must use the `D` in force **when each slice was emitted**, not at collect.
Collect-time `D` alone is wrong (worked example below). So the lane records its history:

```
new table:  <fvt>|<dptf>|<epoch>  ->  { drps:decimal, g:decimal }
```

Keyed by lane and epoch — **no user in the key**. One row per inject.

`drps` is stored rather than `rps-after` so the settle needs one read per epoch and no
subtraction.

### Settle

Dominance measures **base** score; payment measures **deb** score. They are different
fields, so the ratio cannot be folded into one weight:

```
k_u  = deb_u / base_u                               ;; once per settle, not per epoch
for e in last-epoch+1 .. current-epoch:
    acc += deb_u * drps_e
    raw += drps_e * k_u * min(base_u, g_e * m_u)
cond = acc - raw
```

### Worked example (owner's case)

User holds `base = 7,500`, tier 0 (`m = 1.0`), never touches between injects.

| epoch | W | A | drps | g | user's slice |
|---|---|---|---|---|---|
| 1 | 50,000 | 50,000 | 1.0 | 5,000 | `min(7500,5000)=5,000` → **5,000 raw / 2,500 cond** |
| 2 | 150,000 | 150,000 | 1.0 | 12,000 | `min(7500,12000)=7,500` → **7,500 raw / 0 cond** |

Total **15,000 accrued → 12,500 Raw + 2,500 Condensed.**

Collect-time `D` alone would read `D = 12,000`, see 7,500 under it, and pay all 15,000 as
Raw. The log is what prevents that.

## 7. State changes

| where | field | note |
|---|---|---|
| `FVT\|RPS\|Global` | `reward-kind` gains `DOMINANCE_SPLIT` | **no new field** — joins `PLAIN \| MULTIPLET_BASE` |
| `FVT\|RPS\|Global` | `epoch:integer` | lane cursor |
| **new table** | `<fvt>\|<dptf>\|<epoch> -> {drps, g}` | the history |
| `FVT\|RPS\|User` | `last-epoch:integer` | walk start |
| `FVT\|RPS\|User` | `raw-portion:decimal` | raw share of `pending-rewards` |

`pending-rewards` and `last-rps` keep their current semantics exactly — the epoch walk
computes `raw-portion` alongside, so every existing invariant on the total survives.

**Gate the epoch-row write on `reward-kind = DOMINANCE_SPLIT`.** The eleven live
OURO/AURYN lanes then pay zero extra gas and behave bit-identically to today.

**Display:** `URC_LiveClaimableSplit`, sibling of `URC_LiveClaimable` (`04_RPS.pact:2345`).
Pure dirty read, no gas, walks the epoch rows.

**AMENDED 2026-12-02 — it returns SIX fields, not three:**

```
{total, multiplier, raw-base, condensed-base, raw, condensed}
```

`total` is still the nominal accrual every other lane shows. `raw-base`/`condensed-base` are the
split of it — those two sum to `total`. `raw`/`condensed` are what the collector **actually
receives**, each base leg × `multiplier`, and those two sum to `total × multiplier`. The base pair
is carried alongside because a client showing only the scaled figures cannot tell a user which
part was earned and which part their elite holding created — and that difference is the one thing
that makes the elite AURYN legible.

## 8. Emission and distribution

Daily total **100 Primal VESTA**, split:

| FVT | share |
|---|---|
| UnityVault | 6% |
| VestaMakerVault | 13% |
| StoicismVault | 20% |
| OuroLpFarm | 27% |
| SilverStoaLpFarm | 34% |

**Unity releases at block 1,000,000.** Until then the Unity leg is a **no-op** and its 6
is **not minted and not redistributed** — emission is **94/day** before block 1,000,000,
100/day after. Same shape as the Stage Two `AA_OuroMinterStageTwoLeg` no-op legs.

## 9. OPEN — needs the owner

1. **The Sleeping/Frozen multiplier ladder.** Known endpoints only: Sleeping 1.197x (1yr)
   → 18.488x (20yr); Frozen Tier 3.1+ only, 40x–100x. The intermediate table and the
   Frozen tier→multiplier mapping are not in hand.
2. **Sleeping and Frozen are STATEFUL, so "4 functions in DSP" understates it.** Burning
   100 Raw for 119.7 Sleeping locked one year needs maturity recorded and early exit
   refused. Two candidate shapes: a DPOF nonce carrying maturity in its *immutable*
   `meta-data-chain` (good fit — each mint genuinely distinct, so proliferation is
   meaningful), or a lock table in DSP. Decision needed before sizing.
3. **Stoicism's score magnitude.** The curve is scale-sensitive: `V = 500` gives DP ≈ 31%,
   `V = 5,000,000` gives ≈ 2.5%. Need the expected staked total, or a declared scaling.
4. **Conversion matrix.** Is Raw → Blessed permitted (voluntary downgrade), or is Blessed
   reachable only from Condensed? Is Raw → Native 1:1?

## 10. Build order

1. Issue Primal / Raw / Condensed VESTA (DPTF), minter = Dispenser Standard Ouronet Account
2. `URCv_DominancePoint` + the STOA-valuation wiring per §3
3. AQP: epoch table, `reward-kind` value, two `FVT|RPS|User` fields, settle, collect mint
4. `URC_LiveClaimableSplit`
5. Backfill `FVT|RPS|User` (new fields on pre-existing rows — `with-default-read` defaults
   an absent ROW, not an absent FIELD; see CLAUDE.md)
6. Add Primal lanes to the five FVTs
7. DSP forge functions (blocked on §9.1/§9.2)
8. DSP mint + inject entrypoints for the cronoton
9. VestaMinter cronoton — **load `OuronetInformational/CronotonSkills/SKILL.md` first**

Interface cascade: new fields on `FVT|RPS|User` + a new table bumps `AcquisitionSchemas`,
cascading to every consumer. Size it with `REPL/tools/_livemodules.py --diff` plus a grep
of the bumped interface name before planning the round.

**DSP is 145,272 bytes today.** The forge plus lock state grows it; the emitted-transaction
cap is 320,000 bytes and the size charge is seventh-power. Re-measure before committing.


---

## 11. BUILD LOG — what exists, and the three findings that changed the design

### Built and verified

| | |
|---|---|
| `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact` | NEW module `AQP-DOM` + `AcquisitionDominanceV1`. Deploys at **17,212 gas**, BEFORE RPS. |
| `00_AQP-SCHEMAS.pact` | `epoch` on the lane row; `last-epoch` + `raw-portion` on the user row. |
| `04_RPS.pact` | `DOMINANCE_SPLIT` lane kind, `XI_DomOpenEpoch` / `XI_DomScalar` / `XI_DomRecord`, `WU_RpsUser|RawSettle`, `XI_DomBankRaw`, and the two hooks. |
| interface cascade | `AcquisitionSchemasV9→V10`, `ScoresV13→V14`, `RewardPerShareV14→V15`, `VacateV11→V12`. Computed as a TRANSITIVE CLOSURE, applied across 66 files / 1,110 references. |

`Z.repl`: **1,107 expectations, 0 FAILUREs.** Note that `pact` exits 0 even when expectations
FAIL — verified directly with a deliberately-wrong assertion — so the gate on this work is
`grep -c FAILURE`, never the exit code.

### Finding 1 — a farm's accrual index is PER MEMBER, so the epoch key must carry the score entity

`URC_FvtTier1IndexRps` is single-tier for a VAULT (the lane-global `current-rps`, shared by every
member) and PER MEMBER for a FARM (`member-deb-rps`, because the farm splits each inject across
members by STOA weight first). The epoch history was first keyed by lane alone; replaying a farm
user against a lane-level `drps` would have paid them **the whole farm's index**. Two of the five
VESTA FVTs are farms.

Now: a vault writes ONE row per inject under the lane sentinel and stays O(1) in members; a farm
writes one per member, inside the split loop it already runs, so inject gains no asymptotic cost
either way. **No user ever appears in the key** — that is what keeps inject O(1) in stakers.

### Finding 2 — the worked trace (moved here from `XI_DomBankRaw`'s `@doc`)

User holds `base = 7,500`, tier 0 (`m = 1.0`), never touches between two injects:

| epoch | W | A | drps | g | slice |
|---|---|---|---|---|---|
| 1 | 50,000 | 50,000 | 1.0 | 5,000 | `min(7500,5000)=5,000` → **5,000 raw / 2,500 cond** |
| 2 | 150,000 | 150,000 | 1.0 | 12,000 | `min(7500,12000)=7,500` → **7,500 raw / 0 cond** |

**15,000 accrued → 12,500 Raw + 2,500 Condensed.** Reading only today's threshold (12,000) sees
7,500 under it and pays ALL 15,000 as Raw. That is the entire reason the history table exists.

### Finding 3 — RPS is at the size wall, and this was the round that forced it

`_deploybundle.py`'s cap was raised **368,000 → 376,000** (fourth raise, same reason each time: a
module exceeds it alone and a module cannot be split). Measured, not assumed:

```
365,457 B -> size ~1,004,000 + exec ~365,457 = 1,369,000  (68.5% of 2.00M)
376,000 B -> size ~1,189,000 + exec ~376,000 = 1,565,000  (78.3%)
```

Then RPS exceeded even that, and the bundler refused — correctly. Resolved WITHOUT a fifth raise
by moving work OUT of RPS: `URC_UserTierFactor`, `URC_TripletUserBaseSum` and
`URC_ScoreEntityUserBaseWeight` live in `AQP-DOM`, because they touch only `AQP-SCORE` and DALOS,
both of which deploy earlier still. Inline `@doc` rationale was also moved into this file.

**THIS SHOULD BE THE LAST RAISE.** RPS has ~26,000 bytes before it is undeployable BY ANY MEANS —
no cap change and no transaction split helps past that, because a Pact module's name IS its
storage identity, so RPS's tables cannot move to a renamed module. The remedy is a read-only
sibling (`04b_RPSC.pact` is the precedent). **The next round that touches RPS should split it
first.**

## 12. REMAINING

1. Collect must consume `raw-portion` alongside `pending-rewards` and mint Raw + Condensed.
2. `URC_LiveClaimableSplit` in `04b_RPSC.pact` (the read-only sibling, not RPS).
3. The REPL suite `[6.2.17]_AQP-DOMINANCE.repl` — the §11 trace, a farm case, a stake-between-
   injects case, the PLAIN-lane no-op, and a pin that `CT_SCORE_ENTITY_TRIPLET` /
   `CT_DOM_LANE_SCOPE` agree across RPS, AQP-SCORE and AQP-DOM.
4. ~~Measure the replay gas.~~ **DONE — and the answer deleted the cap.** See §13.
5. The forge (blocked on §9.1/§9.2), the DSP entrypoints, the cronoton.


---

## 13. THE REPLAY CAP WAS MEASURED, AND THEN REMOVED

An earlier draft carried `CT_DOM_MAX_REPLAY = 180` and a `UC_ReplayCeiling`, against a feared
liveness problem: a staker idle across many injects whose next stake/unstake/collect could no
longer be gassed, bricking their position.

Measured rather than assumed:

```
UC_RawFromEpochs    n=1 -> 3 gas    n=180 -> 262    n=365 -> 530    n=1000 -> 1,448
```

**~1.5 gas per epoch**, plus one row read each, against an inject that already costs **428,088**.
A staker idle for a DECADE of daily injects costs a few hundred thousand gas on their next touch.
The cap protected against nothing, so it was removed rather than left in place unused — an unused
bound is a claim nobody checks, and the settle never called it anyway.

**What would bring it back is inject FREQUENCY, not idleness.** The VESTA emission is daily by
design (~365 epochs/year), but nothing stops a lane owner injecting hourly — 24x the rows for the
same wall-clock gap. `rps-after` is still stored for exactly that eventuality: a capped replay
must leave `last-rps` and `last-epoch` naming the SAME point in the lane's history, and that is
the one thing a bound cannot be retrofitted without. Storing it costs one decimal per row and
makes the history self-describing for the explorer in the meantime.

## 14. GATE STATUS

`_gate.py` was run four times across this work. Everything substantive passed from the first run —
no conformance violations, no patron-slot findings, no enforce-coverage gaps, no deploy staleness,
no interface-cascade misses. The three failures were all GENERATED-ARTEFACT staleness caused by
adding assertions, each with a documented regeneration command:

| failure | fix |
|---|---|
| `REPL_SUITE_STATS.md` stale (7,935 → 7,967 assertions) | `python3 tools/_suite_stats.py` |
| `REPL-ROUND-REPORT.md` figure drift (4 rows) | `python3 REPL/tools/_figuresync.py --write` |
| `IGNIS-DETER-WORKSHEET.md` drift (17 lines) | `python3 REPL/tools/_pricesync.py --write` |

**One circularity worth recording:** `_suite_stats.py --gate` runs the gate, and the gate fails on
stale stats — so the `--gate` form cannot break the deadlock it is meant to fix. The plain
`python3 tools/_suite_stats.py` regenerates from static parsing and is what resolves it.


---

## 15. A DEFECT THE END-TO-END SUITE CAUGHT, AND THE ARITHMETIC SUITE NEVER COULD

`[6.2.19]` tests AQP-DOM's arithmetic against the published curve and the owner's trace. It was
green throughout what follows, because the arithmetic was never wrong.

`modules/AQP-DOMINANCE-E2E.repl` drives a REAL lane: convert, inject, read the history back,
preview the split. The first time it ran to completion it printed

```
<(fixture branch)> V=0.0 g=-1.0
<(split)> => total 15.0 = raw 15.0 + condensed 0.0
```

on a vault that demonstrably had stakers. **`FVT|T|RewardAggregate.total-base-score` is not
maintained.** That table has per-field updates for `total-deb-score`, `total-ghost-tvl-weight`,
`earning-leg-count`, `member-link-count` and five more — and NONE for `total-base-score`. It is
written once at insert (`04_RPS.pact:3165`) and never again.

`XI_DomScalar`'s vault branch read it. So the scalar was `CT_DOM_NO_POINT` on **every vault, for
ever**: the Dominance Point could never engage on UnityVault, VestaMakerVault or StoicismVault —
the three FVTs the mechanic exists for — and every collect would have paid 100% Raw. Silently,
and with a green test suite.

**Fix:** `AQP-DOM.URHC_SumMemberBaseScores` sums each enabled member's own
`AQP-SCORE::UR_SCR|ScoreTotalBaseScore`, FRESH at inject, with triplet handling. Same reasoning as
`URC_FarmInjectDenominatorFresh` — the value is base-dependent, so it is read rather than cached
into a mirror that can quietly stop being written. It lives in AQP-DOM because it touches only
AQP-SCORE, and because RPS had 86 bytes left.

After the fix, the same line reads:

```
<(the defect, pinned)> unmaintained mirror=0.0 · fresh scalar g=42.250182
<(split)> => total 15.0 = raw 3.16876365 + condensed 11.83123635
```

`DE2E-15/16/17` pin all three facts: the mirror is still dead, the lane now stamps a real
dominance point, and BOTH halves of the split are non-zero — that last one specifically, because
a NO_POINT lane puts the whole total in `raw` and would pass "total == raw + condensed" and
"neither half is negative" while testing nothing.

**The general lesson is worth more than the fix.** A reward mechanic whose failure mode is
"pays everything in the generous denomination" cannot be caught by asserting conservation —
conservation holds perfectly in the broken case. It needs an assertion that the *discriminator
actually discriminated*.

## 16. WHAT §15 DOES **NOT** SAY — a correction made before it was relied on

A first draft of §15 claimed these columns were tagged `;;[M]` (maintained) and therefore lying.
**That is false, and it is corrected here rather than quietly deleted.** Checked in
`00_AQP-SCHEMAS.pact`: on `FVT|RewardAggregate`, `split-mode` and `total-ghost-tvl-weight` DO
carry `;;[M]`, and `total-base-score`, `total-boosted-score`, `total-deb-score` and
`total-nzs-count` carry **no tag at all**. (The `;;[M]`-tagged `total-base-score` I first found by
grep is on `SCR|Schema`, a different schema — the per-score row, which IS maintained.)

So the field was never advertising a guarantee it failed to keep. It is simply vestigial, and the
schema even says so about its neighbour, in a comment that predates this work:

> *(`total-nzs-count` itself has a reader, no writer and no consumer; it is left alone here and
> should be retired separately rather than pressed into this job.)*

**The defect in §15 is unaffected** — reading an unwritten column as the vault dominance basis was
wrong regardless of how it was tagged, and the end-to-end suite caught it either way. What changes
is the lesson: this was not a stale guarantee, it was *a reader assuming a column meant something
because it had a plausible name*. `total-deb-score` sitting next to it, equally untagged and
genuinely maintained (`04_RPS.pact:3197`), is exactly why the assumption looked safe.

Worth knowing, not blocking: `total-base-score` and `total-boosted-score` now join
`total-nzs-count` as reader-without-writer columns. The dominance lane no longer depends on any of
them.


---

## 17. WHAT A **PLAIN** LANE ACTUALLY PAYS, AND WHAT THE PRICING DID

An earlier draft of the `CT_REWARD_KIND_DOMINANCE_SPLIT` comment said a PLAIN lane "runs
byte-identically to before". **Not true, and corrected in the source.** Checked:

- `XI_DomScalar` IS behind a lazy `if` (Pact's `if` is a special form), so a PLAIN lane never
  computes a scalar, never writes an epoch row and never replays. That part held.
- But `XI_DomOpenEpoch` runs on EVERY inject and reads the lane kind — **one extra row read per
  inject, on all eleven live lanes.** Small, real, and it should be written down rather than
  discovered.

**No IGNIS price moved.** `_pricesync --write` added six ops, all of them IGNIS-EXEMPT (AQP-DOM's
five `P|*` policy functions plus `A_SetDominanceSplit`), and bumped RPS's `P|A_Define` from 10
external calls to 11. The deter worksheet's headline is unchanged where it counts:
`278 with deter>1` before and after; the exempt count moved 293 → 299. So the extra read is chain
gas on the injector, not a repricing of anything a user pays.

## 18. THE SIZE WALL, DEMONSTRATED

While correcting the comment in §17 — **a 273-byte COMMENT** — the deploy pipeline went:

```
DEPLOY PIPELINE INVALID -- an emitted transaction exceeds the byte cap.
```

It had to be rewritten shorter to fit. After trimming, `17_deploy.pact` emits **375,851 of
376,000 — 149 bytes of headroom.**

That is the clearest possible statement of where `04_RPS.pact` stands: it can no longer absorb a
paragraph of prose, let alone the collect path. §12's remaining item 1 (collect consuming
`raw-portion` and minting Raw/Condensed) **cannot be written until RPS is split**, and the split
options are measured in §19.

## 19. THE SPLIT, MEASURED

Fixpoint analysis over RPS's 390 functions and 19 owned tables, using the method
`04b_RPSC.pact`'s header describes (shrink the candidate set until nothing LEFT BEHIND calls
anything that moved, because a post-RPS sibling cannot be called backwards):

| option | moves | frees | cost |
|---|---|---|---|
| **A — everything movable** | 35 fn | **26,083 b** | re-point 6 files: FVT, VCT, EVCT, AQP-INFO, O-UI-FIFTEEN, RPSC |
| **B — zero-cascade subset** | 2 fn | 672 b | nothing |

There is no cheap middle: B is two functions because almost every candidate is called by one of
the six. The destination should be `04b_RPSC.pact` itself (it already deploys after RPS, owns no
tables, and is only 58 KB) rather than a third module — no new interface, no new policy, no new
deploy slot.

Only **918 bytes** of RPS is pure compute that could instead move to a module deploying BEFORE it,
so that escape is exhausted.


---

## 20. THE COLLECT PATH: ONE GAP CLOSED, ONE FOUND AND LEFT OPEN

### Closed — collect now clears the dominance pair

`raw-portion` is a share OF `pending-rewards`. The RPS field writers carry it across a pending
write ON PURPOSE (that is what lets a settle update one without destroying the other), so a
COLLECT that reset pending to 0.0 and said nothing about `raw-portion` left a Raw share
describing an accrual already paid. The next settle computes `raw = was + add` and clamps to the
new pending; with `was` stale and the new pending small, **the clamp hands the whole of it over
as Raw**.

Note what would NOT have caught this: conservation. `total == raw + condensed` stays true
throughout. Only an assertion about the *row* catches it.

Fixed: `RPS.XE_RpsUser|RawSettle`, called by `AQP-FVT` beside the pending reset. Pinned by
`DE2E-19/20/21`.

### Open — collect never BANKS a Raw share, so the split only reflects settled accrual

`XI_DomBankRaw` runs only inside `XI_2|BankUserTier1Pending`, which fires on the stake/unstake
settle path. A collect pays `pending + deb x (index - last-rps)` and **never splits the second
term**. So a user who injects, then collects without any intervening stake/unstake, has their
whole accrual-since-last-settle fall outside the Raw/Condensed division.

This was found by a PRECONDITION guard, not by a failing behaviour: `DE2E-18` asserted "the
collector HAD a banked Raw share before collecting" and read 0.0 — which also means `DE2E-20`
passes **vacuously** today. Rather than delete the guard or let the green run imply more than it
proves, `DE2E-18` now asserts the gap explicitly (`raw-before == 0.0`) **and will FAIL the moment
collect gains its banking call** — forcing whoever closes it to come back and make `DE2E-20` mean
something.

**Why it is not closed here — REVISED after cut D (§22).** It was blocked on bytes; it no longer
is (4,165 free). It is blocked on something better understood instead: **the banking call would
have no consumer.**

Collect pays ONE token, zeroes `pending-rewards`, and now zeroes `raw-portion` with it. Banking
the split immediately before that write records a number nothing reads and nothing keeps. The
split only becomes load-bearing at collect when collect MINTS Raw and Condensed — which requires
the Primal-vs-`VST` ruling (§9), because that decides what is burned and what is minted.

So the correct sequencing is: **ruling -> two-token collect -> bank the split in the same change**,
not a write now and a reader later. `DE2E-18` already fails the moment that lands, which is what
forces the two to arrive together.

Note the preview is NOT affected: `URC_LiveClaimableSplit` replays the epoch window live, so it
shows the correct division for un-settled accrual today. It is the PERSISTED split at collect
that waits.

### What the surgical move bought, and what it did not

To fit `XE_RpsUser|RawSettle` at all, `URC_FvtHasAnyMemberLink` and
`URC_FvtUserStaleMemberCount` were moved RPS -> AQP-RPSC (672 b, zero cascade; the only two of
35 candidates that no file outside RPS calls once RPSC is correctly treated as the DESTINATION
rather than an external caller — an error in the §19 first pass, corrected). Their one consumer,
`REPL/modules/AQP.repl`, was re-pointed.

That bought one fix. It does not buy the next one. **§19 option A is now the blocking item for
finishing collect**, not a tidy-up.


---

## 21. THE SPLIT, SCOPED PROPERLY — three cuts, measured

§19's two options were measured against the wrong denominator (it counted AQP-RPSC as an external
caller when RPSC is the DESTINATION). Re-run, with call-site forms counted:

| cut | moves | frees | call sites to re-point | RPS headroom after |
|---|---|---|---|---|
| **A — everything movable** | 38 fn | 34,862 b | **211** (156 dot, 55 modref) across 15 files | ~35,000 b |
| **C — module-only closure** | 15 fn | 12,308 b | 106 (74 dot, 32 modref) across 17 files | ~12,350 b |
| **D — purely mechanical** | 5 fn | 4,113 b | 41 (39 dot, 2 modref) across 4 files | ~4,160 b |

**D IS DONE — see §22.** It was the one to do first. Its members are `URC_StreamStatus` (2,461 b),
`URC_StakeScoreDeltaSumForClasses` (692 b) and the `URC_Tier{Biggest,Fixed,Medium}` trio
(960 b) — chosen so the trio is NOT split across modules. Every site is a rename; the only two
non-dot sites are `ref-RPS::URC_TierMedium` in `REPL/modules/AQP.repl`. The moved functions call
only `RPS.UC_GasPrice` and three `UR_FVT-R*` readers, all of which STAY — forward calls from a
module that deploys after RPS, which is legal.

4,113 bytes is enough for the §20 collect-banking call with room over. It is not enough for a
second feature; A is still the real answer eventually.

### A Pact fact that falsifies part of §19's reasoning

§19 implied modref sites (`ref-RPS::X`) require X to be declared in RPS's interface, making them
costlier to re-point than dot-calls. **Not so.** `AcquisitionRewardPerShareV15` declares no
`URC_Tier*` member at all, yet `REPL/modules/AQP.repl` calls `(ref-RPS::URC_TierMedium)` through
a modref typed to that interface — and the suite passes, 1,082 expectations, 0 FAILUREs. Pact's
`::` reaches the concrete module's functions, not only the interface's. (Verified at HEAD too, so
this is long-standing and not something this work introduced.)

The consequence for whoever does cut A: the 55 modref sites are closer in cost to the 156 dot
sites than §19 assumed, because none of them require interface surgery — only re-binding.


---

## 22. CUT D: DONE

Executed and verified. `04_RPS.pact` **373,872 -> 369,753 bytes**; its emitted transaction
**375,954 -> 371,835 of 376,000**, so headroom went from **46 bytes to 4,165**.

Moved into `04b_RPSC.pact`: `URC_StreamStatus`, `URC_StakeScoreDeltaSumForClasses`, and the
`URC_Tier{Biggest,Fixed,Medium}` trio — kept together on purpose; splitting a price trio across
two modules is how one of them quietly stops matching the other two.

- **26** `RPS.<moved>` calls **inside RPSC** de-qualified to local (they live there now).
- **52** external sites re-pointed to `AQP-RPSC.` — 40 in `06_VCT`, 8+2 in `modules/AQP.repl`,
  1 in `05_FVT`, 1 in `Kursan/AQP-stream-tests.repl`.
- The moved bodies call `RPS.UC_GasPrice`, three `RPS.UR_FVT-R*` readers and `RPS.STREAM_EPOCH`
  — all forward calls from a module that deploys after RPS, which is legal.

Verified: `Z.repl` 1,134/0 · `modules/AQP.repl` 1,082/0 · `Kursan/AQP-stream-tests.repl` 236/0 ·
`modules/AQP-DOMINANCE-E2E.repl` 419/0. Bundle writes clean.

### The one defect in the move, and why the first scan missed it

The first attempt failed to load: `Cannot find module: ouronet-ns.STREAM_EPOCH`. The dependency
scan that decided what to qualify required an identifier to be followed by whitespace or `)`.
`STREAM_EPOCH` appears inside an object literal as `"earliest-finish" : STREAM_EPOCH,` —
followed by a COMMA — so it was invisible to the scan and travelled to RPSC unqualified.

Re-scanned with a word-boundary pattern instead of a whitespace-delimited one, across the whole
destination file rather than just the moved spans: exactly one name was still unqualified, and
the `@doc` mention on the line above it was correctly left alone. **A dependency scan that
assumes an identifier is whitespace-delimited will miss every use inside a `{}` literal** — worth
knowing before cut A moves 38 functions by the same method.

### What this does and does not buy

4,165 bytes is enough for §20's collect-banking call with room over. It is NOT enough for a
second feature, and cut A (38 fn / 34,862 b / 211 sites) remains the real answer. But RPS is no
longer one comment away from an invalid pipeline.


---

## 23. FARM COVERAGE — what `modules/AQP-DOMINANCE-FARM-E2E.repl` adds, and what it still cannot

`modules/AQP-DOMINANCE-E2E.repl` drives a VAULT. Two of the five VESTA earners are FARMS, and the
farm path differs at every step: the dominance VALUE is `URC_FarmInjectDenominatorFresh` against a
10,000 WSTOA policy floor (a vault has no floor and sums raw base score), and the history row is
written PER MEMBER inside the split loop because a farm's accrual index is `member-deb-rps`, not
the lane-global G. Keying that wrong was the first real defect in this work (§11).

The new suite runs on the REAL vertical (`modules/AQP-BOOT-VESTA.repl` — the actual VESTA token,
the five earners, their lanes), so the ids are the ones that will exist on chain.

**Now covered, and neither was before:**

1. **The FARM branch of `XI_DomScalar` has been executed at all.** `V_farm = 0.0`, `g = -1.0`
   against `floor 10000.0` — the unstaked farm is under the policy floor, so the scalar is the
   NO-POINT sentinel. Asserted as `-1.0` and not merely "falsy", because -1.0 and 0.0 mean
   opposite things here (AQP-DOM `{3.1}`).
2. **The escrow guard.** `XI_DomOpenEpoch` is called INSIDE the FLUSH branch of
   `XI_DistributeInjectAmount`. Measured: injecting 500 VESTA into a lane with no stakers moved
   `zombie-rewards` 270,027 -> 270,527 and left `epoch` at **0 -> 0**. Had it advanced, the lane's
   counter would run ahead of its history and every later settle would replay a row that does not
   exist — which default-reads `drps 0.0 / g NO_POINT`, so the user is silently paid ALL-RAW for a
   slice that never happened. A counter that runs ahead of its log is not a loud failure.

**Still NOT covered, stated so the green is not read as more than it is:** no fixture in the tree
stakes into a farm, so the PER-MEMBER history rows cannot be observed. A farm with members and a
non-zero `member-deb-rps` remains untested end to end. Closing it needs a farm plus an LP staker
built from nothing — its own fixture, and the highest-value remaining test in this work.


---

## 24. CUT A WAS EXECUTED, MEASURED, AND REVERTED — the price model is blind to dot calls

Cut A was carried out in full: **33 functions / 30,749 bytes** moved RPS -> AQP-RPSC, **162 call
sites** re-pointed across 16 files, every RPS-owned dependency re-qualified, every suite green
(`Z.repl` 1,134/0, `modules/AQP.repl` 1,082/0, `farm-mixed-scores` 668/0, `AQP-stream-tests`
236/0, both dominance E2Es 419/0 and 643/0). `04_RPS.pact` fell to **337,847 bytes**, its emitted
transaction to **339,929** — RPS stopped being the largest transaction in the round.

**Then `_pricesync` showed it had silently repriced eleven user-facing operations.**

```
C_AddScoreEntity        56 -> 48      CC_ReassignTrueFungibleStakeBeneficiary  52 -> 46
C_ToggleScoreEntityLink 75 -> 67      CC_ReassignCollectableStakeBeneficiary   52 -> 46
C_AdmitScoreEntity      44 -> 36      CC_ReassignOrtoStakeBeneficiary          36 -> 32
C_RegisterScoreEntity   58 -> 50      CC_OrtoFungibleStakeFlow                 30 -> 28
CC_UnstaleMyScores     113 -> 111     CCp_StakeSpecialCustodial                30 -> 28
CC_SweepBegin           20 -> 18      CC_TrueFungibleStakeFlow                  6 -> 4
```

All DOWN. Users would be undercharged for work still being done.

### The cause, and it is written in `_dotpin.py` already

> *"The walker follows `ref-MOD::`; it is blind to a dot call."*

AQP-FVT reached the moved functions as `ref-RPS::<fn>` — a **modref** call, which the IGNIS
component walker counts. Re-pointing them to `AQP-RPSC.<fn>` made them **dot calls**, which it
cannot see. The work did not go away; the *measurement* of it did.

### The rule this establishes for any future split

**A function may only be moved out of RPS cheaply if every external call site reaching it is
ALREADY a dot call.** A site reaching it by modref must be converted to a modref on the NEW
module (`ref-RPSC::<fn>`, with a binding added to every enclosing `let`) — not to a dot call.
That is the expensive part of cut A, and the part that cannot be done by substitution.

Cut D was unaffected and stands: its five functions had **2** modref sites, both in a REPL file,
which does not price anything.

### Why reverted rather than fixed

The modref conversion is ~65 sites in `05_FVT`/`06_VCT`/`08b_EVCT`/`09_AQP-INFO`, each needing a
binding in its enclosing `let`. That work is justified when RPS needs the room. **It does not:**
after cut D it emits 371,835 of 376,000 — 4,165 bytes, enough for the collect-side work. Buying
32 KB we do not need, at the cost of touching the two largest AQP modules, is the wrong trade.

Reverted from backup; `_dotpin` clean at 491 sites / 49 pairs; the only surviving non-exempt
price change against HEAD is **`CC_Collect` 60 -> 64**, which is this feature's own added call at
collect — real work, correctly priced.


---

## 25. AQP|SC_NAME MINTS AND BURNS INNATELY — correcting a wrong "verified"

**The owner's instinct was right and my first answer was wrong.** I reported that AQP needs
explicit per-token mint/burn roles, having read `DPTF.UR_AccountRoleMint` only as far as its
per-token branch. The function does not end there:

```pact
(defun UR_AccountRoleMint:bool (id:string account:string)
    (or
        (if (URC_IzCoreDPTF id) (DALOS::UR_TF_AccountRoleMint account ...)
                                (with-default-read DPTF|BalanceTable ... "role-mint"))
        (ref-DALOS::UR_AutonomicRoles account)))        ;; <- the tail I stopped before
```

`UR_AccountRoleBurn` is identical, and `DALOS.UR_AutonomicRoles` lists `(GOV|AQP|SC_NAME)`.
**Autonomic accounts hold mint and burn on EVERY token, with no grant, forever.** Measured at
runtime, with controls:

```
DALOS.UR_AutonomicRoles(AQP)      = true        CONTROL normal account = false
DPTF.UR_AccountRoleMint(OURO,AQP) = true        CONTROL normal account = false
DPTF.UR_AccountRoleBurn(OURO,AQP) = true
```

Corroborated by the tree: `04_RPS.pact:6008` ALREADY burns as `AQP|SC_NAME`
(`ref-DPTF::C_Burn patron AQP|SC_NAME ...`), and `08_DSA.pact:1433` says so in prose —
*"AQP|SC_NAME holds the autonomic burn role"*. Both were visible before I answered.

### What this changes in the design

- **No role grants are needed** when a dominance lane is created. Burning the lane token and
  minting the two splitees works as-is.
- **The "enforce, don't grant" recommendation in §24's discussion is withdrawn** — there is
  nothing to enforce. A check that `AQP` holds roles would pass unconditionally and only cost gas.
- **The "origin" limit I claimed does NOT exist — wrong a second time, same mistake.** I said
  AQP could never perform a token's first mint because `DPTF|C>MINT`'s ORIGIN branch refuses
  autonomic accounts. `origin` is an OPTIONAL FLAG, not the first-mint path. Reading the whole
  body rather than the capability:

  ```pact
  (with-capability (DPTF|C>MINT id executor amount origin)
      (XB_CreditTrueFungible id executor amount)   ;; happens either way
      (XBv_UpdateSupply id amount true)            ;; happens either way
      (if origin (update ... {"origin-mint-amount": amount}) true)
      (URCi_Mint id executor origin))
  ```

  `origin` only chooses which authorisation applies and RECORDS the first-mint amount.
  `UEV_Virgin` is consulted ONLY inside that branch. A virgin token minted with `origin=false`
  is ordinary, exercised behaviour — `REPL/Stage_01/[6.7]_VST.repl:157-159` grants the mint role
  and mints 100,000,000 VST at `origin=false` with no prior mint of that token anywhere in the
  file. So **AQP can mint Raw and Condensed from zero supply with no setup at all.**

- **What DOES still hold:** a token must be ISSUED (its row created) before anything can mint it.
  Issuance is a different operation from minting. So the Dispenser still issues Primal / Raw /
  Condensed in V52 — but it does NOT need to pre-mint them, and no role grant is needed.

### Pinned

`TX-DE2E-00` in `modules/AQP-DOMINANCE-E2E.repl` (`DE2E-A..E`) asserts the three facts plus two
CONTROLS. The controls are the point: "AQP has mint" means nothing unless "a normal account does
not" also holds — if `UR_AutonomicRoles` ever returned true for everyone, the positive assertions
would still pass and prove nothing. Nothing in the forge reads this flag explicitly; it is
consulted deep inside a DPTF capability, so without this pin, dropping AQP from the DALOS list
would surface as an error about a role nobody ever set, far from the cause.

### The method lesson — the SAME error twice in one exchange

Both wrong answers came from the same move: **reading a conditional branch and inferring a
constraint from it, without checking whether the branch was mandatory.** First the per-token role
lookup (missing the `(or ... autonomic)` tail), then the ORIGIN branch (missing that `origin` is
an optional flag with an equivalent non-origin path). In both cases the disproof was already in
the tree — `04_RPS.pact:6008` burns as AQP, `[6.7]_VST.repl:159` mints a virgin token at
origin=false — and in both cases a four-minute runtime probe would have settled it.

I called it "verified FALSE" on a partial read of one function. A verification that stops at the
first plausible answer is worse than no verification, because it is quoted onward with
confidence. The runtime probe with controls took four minutes and would have been right the
first time.


---

## 26. THE LANE SURFACE AND THE THREE LADDERS

### The lane is born split, or it is not

`C_AddRewardLink` now takes `reward-dptf-ids:[string]` and `dominance-split:bool` — one token
normally, three when split (`[lane below above]`), stored on the lane row as `below-dptf-id` /
`above-dptf-id` (BAR otherwise). `A_SetDominanceSplit` was REMOVED: a lane flipped after the fact
would carry no splitees while raw-portions were already banked against it.

`UEV_RewardLinkShape` refuses four shapes, all tested: one token with the flag set; a repeated
token (a collect would burn and mint the same token); three tokens without the flag; a TREASURY.

**No role setup is needed** — AQP's autonomic mint/burn (§25) means the collect just works.

**The validator sits in `C_AddRewardLink`, NOT the defcap**, and that is the second time this
exact trap has been recorded in this family. The `let` indexes the list; Pact evaluates let
bindings before the body, so `with-capability` has not run when `(at 1 ...)` is reached. Left in
the capability, a one-element list died on `Array index out of bounds. Length (1), Index (1)`.
Same shape as the hoisted BAR check in `RPS::UEV_AddRewardLinkContext`: a guard placed after the
thing it guards is not a guard.

**Cascade:** `AcquisitionFarmsVaultsTreasuriesV10→V11` and `TalosStageTwo_ClientThreeV15→V16`
(both LIVE, so both forced), 75 files / 748 references, 35 call sites converted by s-expression
splitting plus `C_IssueGenericEarningVault`, which the splitter missed and the suite caught.

### The ladders are TABLES, and one published value is wrong

`AQP-DOM` gains `UCv_SleepingMultiplier`, `UC_MaxSleepYears`, `UCv_FrozenMultiplier`.

```
sleeping   VM(n) = 1.2^(n - n^2/100) PERCENT -> multiplier 1 + VM/100, as 25 literals
max years  min(25, max(0, 5*(major-2) + max(0, minor-3)))      0 == not permitted
frozen     1 + (40 + 2.5*(minor-1) + 17.5*(major-3))/100       tier 3+; 1.40x .. 2.25x
```

**Sleeping is a literal table and not a runtime formula.** Measured: Pact's `^` on decimals drifts
against the published figures — VM(10) is exactly `1.2^9 = 5.159780352` and evaluates to
`...351999999985`. For an economic multiplier a 12th-decimal disagreement with the publication is
a permanent support problem, and a transcendental in consensus is a determinism question better
not reopened. 25 literals settle both.

**PUBLISHED VM(6) IS A TYPO.** Recomputed at 60-digit precision, nineteen of the twenty published
values match `1.2^(n-n^2/100)` to ~1e-19. VM(6) is out by 1e-10:

```
gitbook : 2.796290116 77 6372277
the law : 2.796290116 67 6372277      transposed digit, 11th decimal
```

The law's value is encoded. **Worth correcting in the gitbook.** If the owner rules the other way,
`<<DOM-L06>>` is the single assertion to change.

### Pinned

`TX-DOM-05` — **43 assertions**: all 25 sleeping years individually (a table's risk is one
mistyped digit, which a spot-check cannot find), a strict-monotonicity check (a typo preserving
magnitude but breaking order would pass every cell and still let 12 years out-earn 13), every
corner of the max-years table including that T7/ST7 is CAPPED at 25 rather than its raw 29, every
corner of frozen including the 2.25x cap, and the refusals.

`Z.repl` 1,177/0.


---

## 27. THE TWO-TOKEN COLLECT

`XI_TransferRewardDptfFromVault` gains a third branch. A DOMINANCE_SPLIT lane does not transfer
its lane token at all:

```
XI_1|DominanceSplitPay:   burn  <payout>  of the lane token from AQP custody
                          mint  <raw>     of below-dptf-id  -> transfer to collector
                          mint  <payout-raw> of above-dptf-id -> transfer to collector
```

**Conservation is by construction** — `above = payout - raw`, so the pair sums to the burn
whatever the split. Mint credits the EXECUTOR (there is no mint-to-other in DPTF), so AQP mints
to itself and then transfers. No role grant: autonomic (§25).

### One implementation, three readers

`URHC_RawShareOfPayout` is the only place the split is computed. `XI_DomBankRaw` (settle),
`XI_1|DominanceSplitPay` (collect) and `URC_LiveClaimableSplit` (preview) all go through it.
That was not the first design -- `XI_DomBankRaw` had its own copy of the arithmetic, and
collapsing them removed **1,039 bytes** AND the possibility that settle and collect disagree
about a user's split. Both reasons were worth it; the second one more.

### A missing validation the end-to-end suite found

The first collect on a real split lane failed with `DPTF ID AU-98c486052a51 does not exist`.
**`UEV_RewardLinkShape` never checked that the two splitees EXIST** — `UEV_AddRewardLinkContext`
validates the LANE token and nothing looked at the other two. A lane naming a token that was
never issued accepts every inject happily and then fails at the FIRST USER'S COLLECT, with
rewards already accrued and no way to pay them out.

Closed: `UEV_id` on both splitees, AFTER the shape enforce (indexing 1 and 2 needs the length
checked first — the same ordering trap as §26). Pinned by `<<DE2E-9>>`.

### Proven, not asserted

`TX-DE2E-04` measures balances and supply across a real collect:

```
below  114907.2904 -> 114910.459163650    (+3.16916365  = the raw share)
above        0.0   ->     11.831236350    (the remainder)
lane   159016.8713 -> 159001.871300000    (-15.0        = exactly the payout)
```

`DE2E-22..25`: the below mint equals the raw share, the above mint the remainder, the two sum to
the payout, and the lane token's TOTAL SUPPLY falls by exactly that. The row assertions prove the
bookkeeping; these prove the tokens moved and that nothing is created or destroyed on net. A
collect that updated every row correctly and minted nothing would pass the row checks completely.

### Size

RPS emits **374,970 of 376,000**. Fitting the collect took three rounds of trimming my own prose
plus the de-duplication above; the margin is ~1,000 bytes. **The forge does not go in RPS** (it is
DSP + AQP-DOM), but anything further that does will need cut A done properly -- with modrefs, not
dot calls, per §24.

`Z.repl` 1,177/0 · vault E2E 29/0 · farm E2E 644/0 · `modules/AQP.repl` 1,125/0.


---

## 28. THE FORGE — built, and it retired a table nobody needed

Four doors on `2_CITIZEN/Stage_Z/03_DSP+.pact`, as a new `[VestaForge SubModule]` appended at the
tail (DSP is organised in submodules already — OuroMinter, StoicismMinter, KosonMinter,
CustodiansDrain, IgnisDistributor — and appending rather than interleaving also keeps this clear
of the parallel Emission/DSP work).

```
RAW        --1:1-----------------------> VESTA            C_MintVesta
RAW        --x VM(years)--> asleep ----> S|VESTA (DPOF)   C_MintSleepingVesta
RAW        --x FM(tier)---> frozen ----> F|VESTA          C_MintFrozenVesta
CONDENSED  --1:1----------> blessed ---> B|VESTA          C_MintBlessedVesta
```

`DispenserV7 -> V8`. **The cascade is zero** — nothing outside DSP itself names that interface,
measured rather than assumed. V7 is live (PureV51), so editing it was not an option.

### §9.2 was wrong, and VST is why

§9.2 said *"four functions in DSP understates it"* and costed a DSP-side lock table with
maturities and an early-exit refusal. **It needed neither.** `VST::C_Sleep` already writes the
duration into a DPOF nonce's **immutable** `meta-data-chain` and `C_Unsleep` refuses an unmatured
one; `C_Freeze` and `C_Bless` are one-way by construction (no `C_Unfreeze`, no `C_Unbless`). The
forge writes **no lock state at all**.

`VF-39` is the assertion that retired the table: a freshly forged 25-year nonce refuses to
unsleep, and **DSP stored nothing** that could refuse it. A DSP-side copy of that rule would have
been a second place for it to live and a second place for it to drift from the copy actually
enforced.

### THE ONE STRUCTURAL CONSTRAINT: the conduit cannot be DSP1

Found by the suite, not by reading. The first run reached `C_MintVesta` and died on
`DALOS.pact:1481 — Keyset failure (keys-all): [PK_DSP...]`.

`DSP1|SC_NAME` is a **standard** account guarded by the dispenser **keyset**
(`UEV_StandardAccOwn` ends on a bare `enforce-guard`). That is right for the minter and the
injector — cronoton-driven, operator holds the key. **A forge door is driven by a user, who does
not**, so every door would have needed the operator's co-signature and no user could ever have
forged anything.

Resolved with the device already in this module: `VESTA-FORGE|CONDUIT = DSP2|SC_NAME`, the
**smart** twin, whose governor is rotated to `(create-capability-guard (DSP|VESTA-FORGE-GOV))`.
`UEV_SmartAccOwn` accepts a smart account's **governor** as one of three ownership proofs, so DSP
authorises the account itself with no signature from anybody. Same shape as `S2-BUCKET|SC_NAME`.

**This makes `DALOS|C_RotateGovernor` on DSP2 a required post-deploy transaction**, not test
scaffolding — see §29. `VF-32`/`VF-33` assert the conduit ends every call **flat**, which is also
what makes a trivially-true governor capability safe: a door that held it would have nothing
to take.

### Roles: the forge side is NOT the collect side

Worth stating because the two halves of this mechanic are authorised differently and the
difference is easy to carry the wrong way:

| | mint/burn authority |
|---|---|
| collect (`XI_1\|DominanceSplitPay`) | `AQP\|SC_NAME` is **autonomic** — no grant, ever, for any token |
| forge (`XI_VestaForgeBurnAndMint`) | the conduit is **not** autonomic — real burn role on Raw + Condensed, real mint role on VESTA |

`VF-1`/`VF-2`/`VF-3` pin it as a **contrast**. Asserting only that the conduit lacks the flag
cannot tell a reader whether `UR_AutonomicRoles` is consulted at all.

`VF-7`/`VF-8` are the negative half of the grant: the conduit may **not** mint Raw and may **not**
burn VESTA. A toggle applied to the wrong token, or applied too widely, is invisible to a test
that checks only the three positives.

### The floor, and a test that was wrong before the code was

`UC_VestaForgeOutput` floors to the output token's precision, because `DPTF::UEV_Amount` rejects
a non-conform amount so *some* direction must be chosen and minting one tick more than was paid
for is the error that compounds.

`CT_SLEEP_LADDER` carries **18** decimals and VESTA has **12**, so the floor bites at as little as
100 Raw: `VM(1)*100 = 101.197814134575|9135`. The first draft of the suite asserted the
full-precision figure and went red — **my test was wrong, the code was right.** Kept as
`VF-21`/`VF-22` with the floored figures and a note saying so, because the next reader's first
instinct on seeing a truncated ladder value will be that something is broken.

### What the suite actually pins

`REPL/modules/VESTA-FORGE.repl`, own entrypoint (it issues four tokens, grants roles and creates
three special links — appended mid-chain, all of that would join every later suite's fixture).
**60 assertions, 0 FAILUREs.**

The load-bearing one is `VF-37`: after forging 100 Raw into 130.52 VESTA asleep, the forger's
**liquid** VESTA does not move by one unit. The uplift is a price, not a bonus — all of it is
escrowed on `VST|SC_NAME` against a dated DPOF claim. A door that minted the uplift straight to
the user would pass a supply check, pass a burn check, and quietly hand out a 1.3x multiplier on
spendable tokens.

Two accounts, chosen as opposite ends of every ladder: **ANHD is tier 7.5** (max sleep 25 after
the cap, frozen 2.20x — every door open) and **EMMA is tier 0.0** (max sleep **0**, no frozen door
at all). EMMA is the control for `VF-43` and `VF-50`; without her the frozen ladder could return
`1.0x` below tier 3 and every other assertion would still pass.

`VF-48`/`VF-49`/`VF-50` assert three **distinct full messages**, and the discrimination was
negative-tested: swapping EMMA's expected `1..0` for ANHD's `1..25` makes `VF-50` fail. That check
matters because `UCv_SleepingMultiplier` would refuse 0 and 26 on its own — but with *"must be a
whole number of years in 1..25"*, which is true, unhelpful, and **the wrong reason for EMMA**,
whose limit is zero. `UEV_VestaSleepYears` exists for its message, so the message is what is
pinned.

`VF-47` is the one that separates two same-shaped 1:1 doors: after `C_MintBlessedVesta` the **Raw**
supply has not moved, which is the only way to prove the blessed door reads `condensed-id`.

### Ordering trap, hit a second time

`UEV_VestaSleepYears` runs **before** `with-capability`, not inside the defcap — `years` derives
`out`, which is an *argument* to the capability, and Pact evaluates `let` bindings before the body
they are bound for. Same trap as `UEV_RewardLinkShape` in §26, which indexed a list the defcap's
own arguments had already destructured. Written into the `@doc` at both sites.

### Authorisation before validation

`A_SetVestaTokens` puts its `UEV_id` checks and the distinctness enforce **inside**
`with-capability`. `A_SetIgnisDistributionLimits` one submodule up does the opposite, and that is
the shadowed-gate shape the 2026-09-14 ruling is about: a stranger passing a bad id would be
turned away by the validation and never reach the admin guard, so a red-team test could report a
refusal and prove nothing.

### One invariant no id check can see: the four tokens' DECIMALS

`A_SetVestaTokens` also enforces that all four tokens carry the **same precision**. The chain
Primal -> Raw/Condensed -> VESTA moves one unit of value through four tokens, and
`UC_VestaForgeOutput` floors to the **output** token's decimals. Give Raw more decimals than
VESTA and every forge call silently truncates the forger's input — **conservatively**, so nothing
breaks, nothing fails an assertion, and value evaporates on every call forever. Exactly the shape
an `enforce` is for, and the one bad configuration that looking at ids alone cannot detect.

`VF-14b` pins it with a fifth token issued for no other purpose: `XVESTA`, a well-formed
6-decimal DPTF, distinct from the other three and refused. `VF-18b`/`VF-18c` then prove the
refusal is still live *after* configuration and left the good row untouched — `A_SetVestaTokens`
is a `write`, so "the refusal did not disturb the row" is a real question, not a rhetorical one.

### Billing, measured

**`VF-51`: the plain door costs 85.33 IGNIS.** Worth an assertion of its own because the forge is
exactly the shape an unbilled operation takes: these are **citizen** `C_` functions, so they build
no `OutputCumulator` — billing happens inside each sovereign Talos leg, four of them for
`C_MintVesta` (transfer in, burn, mint, transfer out), each collecting separately. Nothing in DSP
would complain if a door were wired to a path that collected nothing, and **no other assertion in
the suite would either** — every balance, supply and escrow figure is identical whether the forge
is free or not.

The assertion is `> 0` deliberately. Pinning an exact figure here would pin the price of four
unrelated sovereign operations and go red on any legitimate repricing of one of them;
`[6.1.9]_PRICE-SWEEP.repl` and `[6.2.16]_AQP-PRICE-SWEEP.repl` are where prices belong. This pins
that the meter runs.

### Size

DSP: **145,272 -> 171,961 bytes**, deploying at **127,888 gas**. Against the 376,000-byte
transaction cap that is ample; DSP is nowhere near RPS's problem.

`_pricesync.py` moved `C_AddRewardLink`'s determinant count 6 -> 8 in the worksheet (the §26
re-signature, not the forge). **The price sheet came out byte-identical** — it is a SETUP
operation whose price does not key off determinant count — so no user-facing price moved. Checked
rather than assumed, because §24 is this body of work's standing lesson about repricing by
accident.

---

## 29. POST-DEPLOY TRANSACTIONS THE FORGE NEEDS

None of these is code, and none of them can be inferred from the module source — which is why
they are written here rather than left to be rediscovered. The forge is inert until all of them
have run, and `UEV_VestaForgeConfigured` refuses every door with its own message until the last
one does (`VF-9..VF-12` pin that refusal, and they can only be tested *before* the config row
exists — `A_SetVestaTokens` is a `write` with no delete).

1. **Issue Primal / Raw / Condensed VESTA** (DPTF). Native VESTA already exists.
2. **`DALOS|C_RotateGovernor DSP2|SC_NAME (create-capability-guard (DSP.DSP|VESTA-FORGE-GOV))`**
   — arms the conduit. Signed by the operator, once. **Without it every forge door needs the
   operator's key and no user can forge anything** (§28).
3. **`DPTF|A_DeployAccount`** for the conduit on Raw, Condensed and native VESTA — a role cannot
   be set on an account with no row.
4. **`DPTF|C_ToggleBurnRole`** conduit on Raw, and on Condensed.
   **`DPTF|C_ToggleMintRole`** conduit on native VESTA. Exactly those three: the forge never
   mints its own input and never burns its own output (`VF-7`/`VF-8`).
5. **`VST|C_CreateSleepingLink` / `C_CreateFrozenLink` / `C_CreateBlessedLink`** on native VESTA.
   `VST|C>SLEEP` enforces `DPTF::UEV_Sleeping`, so a missing link is not a degraded door — it is
   a door that cannot open.
6. **`DSP.A_SetVestaTokens primal raw condensed native`** — last, because every door dereferences
   that row in its first `let` binding.
7. **`create-table VestaForge|Config`** — WRITTEN, as
   `Deploy/PureV52/11_MANUAL_create-vesta-forge-table.pact`, and queued in `_livetables.py`'s
   `SHIPPING`. Runs immediately after the module deploy, because the form cannot resolve
   `ouronet-ns.DSP.VestaForge|Config` until `DispenserV8` is on chain. See §32 — and note that
   `AQP-DOM`'s three tables are the OPPOSITE case with the opposite repair (bundler
   `NEW_MODULES`, already applied), so neither fix substitutes for the other.

Step 4 is the one with no in-code trace. The conduit is not autonomic, so a missing grant surfaces
as a DPTF role error inside a *user's* transaction, naming a role nobody ever set.


---

## 30. OPEN SEAM: nothing makes the forge's config agree with the lane's splitees

The AQP lane holds `below-dptf-id` / `above-dptf-id` per `(fvt-id, reward-token)`. DSP's forge
holds `raw-id` / `condensed-id` in its own config row. **Nothing cross-checks them.**

Configure the lane with Raw = X and the forge with `raw-id` = Y and the system is quietly broken
in the worst available way: users accrue, collect X, and hold a token no door accepts. Every
assertion in both suites passes, because each half is internally consistent.

It is not closable today in the right direction. The check must run DSP -> AQP (citizen reads
sovereign, never the reverse), and DSP would need an FVT id to ask about — which it does not yet
have. **It will have five of them when the injector lands** (build order item 8), so that is the
moment to add it: `A_SetVestaTokens` verifying `raw-id`/`condensed-id` against
`RPS::UR_FVT-RG|BelowDptfId` / `|AboveDptfId` for each configured lane.

Until then it is a **post-deploy checklist item and a human one**. Recorded here rather than left
to be found, because the symptom appears at a user's first collect and points at neither module.


---

## 31. THE PureV51 BLOCKER WAS A STALE PROBE

Carried in every status report as *"the gate's only remaining failure: `DispenserV7` is live but
the chain's DSP lacks 42 Ignis-Distributor functions; the tool refuses to seal."* Read as a real
disagreement between the tree and the chain, and treated as something the owner had to resolve.

It was not. `Deploy/LIVE-INTERFACES.json` still recorded **`DispenserV5`**. One
`_liveinterfaces.py --probe` against the chain — the sanctioned way, the registry being evidence
written only by the probe — returned `104 interfaces: 96 live, 8 not on chain`, confirmed
`DispenserV7` IS live (which is what made the `V7 -> V8` bump mandatory rather than optional) and
`DispenserV8` is not, and `--check` came back:

```
live interfaces: clean -- PureV51 emits 1 interface(s), none already on chain
                 (104 in tree, 96 live, probe dated 2026-12-01)
```

**The tool was right the whole time and was being asked a question about a chain nobody had
looked at since V5.** The tool's own docstring says exactly this — *"a pin is a claim about the
chain, and an unverified claim about the chain is how all three of these start"* — and the stale
claim was in the registry, not in the tree.

The lesson is narrow and worth keeping: `--probe` needs network and so cannot be in the gate, and
anything the gate cannot re-derive **ages silently**. A `NOT PROBED` line is not a defect report,
it is the tool saying it has no evidence; the answer is to go and get some, never to hand-edit the
registry to agree.

Residual backlog the probe surfaced, **not blocking this round**: 41 live interfaces are unpinned
in files no round currently ships, of which `Bloodshed` (`2_CITIZEN/2_BloodshedMinter/01_BSD-L.pact`)
**will need a bump when it next ships**. Two more show comment-only drift with matching signatures
(`AgeOfZalmoxis`, `OUiThirteenV1`) and need nothing.

---

## 32. TWO NEW TABLES, TWO DIFFERENT REPAIRS — and `Deploy/1_Pure/` was shipping an outage

`_livetables.py --check` refused the round, and it was right. This round adds tables in **two
structurally different ways**, and the repair for one breaks the other.

### `AQP-DOM` — a module that has never been deployed

`Deploy/1_Pure/16_deploy.pact` was shipping **all three** of `DOM|T|Epoch` / `P|T` / `P|MT`
**commented out**. The bundler suppresses `create-table` for a module it believes is already
live, which is correct for an upgrade and simply false for a module that has never existed. The
emitted module would have **loaded, passed every signature check, and died on the first read of
the epoch history it exists to own** — the V1 outage shape, verbatim, which `_livetables.py`'s
own docstring was written to describe.

Fixed by adding `03b_DOM.pact` to the bundler's `NEW_MODULES`, which is where the probe's verdict
points: `--probe` returns **INCONCLUSIVE** on all three, because it cannot ask about a table whose
module is absent, and the docstring says that measurement is exactly what distinguishes a
`NEW_MODULES` entry from a probe-registry one. `16_deploy.pact` now emits the three ACTIVE while
the other module in the same file keeps its two suppressed.

**Caught by a tool, not by reading the emitted file** — and nothing in the REPL could ever have
caught it, because every fixture loads in genesis mode where every `create-table` runs.

### `DSP.VestaForge|Config` — one new table on a LIVE module

The opposite case and the opposite repair. Seven of DSP's eight tables are on chain (confirmed by
probe), so `NEW_MODULES` is the **wrong** tool: it is per-module, so it would un-suppress all
eight and abort the transaction on the first one that already exists.

So the new table ships in its own hand-written transaction —
`Deploy/PureV52/11_MANUAL_create-vesta-forge-table.pact` — the same pattern PureV51 used for the
three IgnisDistribution tables and PureV48 for the two OuroEmission ones, and it is registered in
`_livetables.py`'s `SHIPPING` queue so the exemption **expires by itself**: the tool reports the
entry STALE the first time a later probe finds the table live.

**The window before that file is the dangerous one, and the window after it is not.**
`UEV_VestaForgeConfigured` is a `with-default-read`, so a missing **row** is handled — every door
refuses with its own message until `A_SetVestaTokens` runs. A missing **table** is not catchable.
So the ordering constraint is only "run 02 right after 01", which is weaker than the
IgnisDistributor's (that one had to beat its cronoton's first post-genesis firing).

Both facts are now in §29's post-deploy list.


---

## 33. THE DOORS ARE GAS-FUNDED, AND IT IS NOT TALOS THAT DOES IT

The standing rule is *"everything must run from the Talos module, otherwise gas fails — that's the
architecture."* The forge looks like a violation: four **citizen** `C_` functions on DSP, no
`TS0x::VESTA|C_Mint*` wrapper, and `Deploy/TALOS-ABI.json` does not list them (it covers Talos
plus ATS/SWPLC; **no citizen `C_` has ever been in it**, `NOSFERATU::C_Spawn` included).

It is not a violation. `DALOS.GAS_PAYER` Case 1 whitelists a single top-level form by **prefix**,
and there are **four** prefixes (`01_DALOS.pact:474-479`):

```
(coin.C_        (ouronet-ns.TS        (ouronet-ns.DSP        (ouronet-ns.STOAICO.
```

`(take 15 …)` against `"(ouronet-ns.DSP"` is a **whole-module** grant. The Dispenser sits beside
Talos in that list because the daily minter always needed it, and every forge door inherits it for
free. So `(ouronet-ns.DSP.C_MintSleepingVesta …)` is a fundable transaction with no wrapper.

**Pinned (`VF-52`) because it is a load-bearing accident.** Nothing in DSP declares that its
functions are gas-payable; the property lives in a `take 15` inside DALOS, three modules away.
Narrow that prefix list — a perfectly reasonable hardening, and `RT-I` already narrowed the
*neighbouring* gassless-patron exemption for exactly that reason — and all four doors stop being
fundable, **with no error anywhere near the forge**.

`VF-53` is the control, and without it `VF-52` proves nothing: a Case 1 that funded everything
would pass it just as happily. `AQP-DSA` shares three letters with `DSP` and is a real module, so
it is the nearest shape that must still be refused. Method is `[RT-I]`'s and
`modules/DALOS-ADMIN.repl <<DALOS-G2a>>`'s — drive `GAS_PAYER` with `env-data`'s `exec-code` as
chainweb does during buy-gas, **one case per transaction**, because `test-capability` grants the
capability for the rest of the transaction and RT-I's own notes record a vacuous first draft that
did not.

**What this does NOT prove**: the station's prefix check is textual and never evaluates the form,
so this says the door is *fundable*, not that a given call succeeds. The IGNIS side is separate
and separately pinned (`VF-51`, 85.33 IGNIS for the plain door).


---

## 34. A VACUOUS ASSERTION, CAUGHT BY PINNING THE MESSAGE

`DSP|C>FORGE-VESTA`'s `@doc` claims an **absence**: no ownership check in the capability, because
the first leg of every door is a transfer out of `executor` and `DPTF|C>DEBIT` already enforces
`CAP_EnforceAccountOwnership` on it. Repeating it would be duplicated validation and would forbid
a delegated forge.

Every word of that is a claim about code in another module, so it got a test — and the **first
version of the test proved nothing.** It had ANHD signing and forging EMMA's Raw:

```
expected  'Keyset failure (keys-all): [PK_Ancie'          <- the claim
got       'Sleeping VESTA takes 1..0 whole years ...'      <- the reality
```

EMMA is tier 0.0, so `UEV_VestaSleepYears` refused on the **years** rule and the transfer leg was
never reached. An unqualified `expect-failure` — which is what I wrote first — would have carried
that forever: a green assertion titled *"same leg, same refusal"* that never touched the leg.

**What caught it was pinning the expected message, nothing else.** No reading of the test would
have; the fixture looks right and the refusal is real.

Fixed by running it the other way: **EMMA signs, ANHD is the victim.** ANHD is tier 7.5, so one
year is well inside his cap and the years rule has nothing to say, which leaves his keyset as the
only thing that can refuse — and `VF-54`/`VF-55` now assert exactly that, through the plain door
and through a stateful one (the stateful doors reach VST rather than a plain transfer, so a reader
should not have to assume the first leg is shared across all four).

The general rule, and it is the third time this body of work has paid for it: **`expect-failure`
without an expected message asserts only that something went wrong.** In a function with more
than one guard that is almost never the thing you meant to test. `VF-48`/`VF-49`/`VF-50` were
written with distinct messages for the same reason and negative-tested; this block was not, and
was wrong.


---

## 35. WHERE THE GATE STOOD BEFORE THE ROUND WAS CUT — SUPERSEDED BY §40

**SUPERSEDED 2026-12-01. The gate is GREEN (§40); `_registry.py` is clean.** This section was
written while PureV52 did not yet exist, and its headline — *"the gate's remaining failure is
`_registry.py`"* — stopped being true the moment the round shipped `04_TS02-C3.pact`. Kept
because the DIAGNOSIS is still the live explanation of how that check behaves: the drift is real,
both authorities are right, and the tool accepts it only while a pending round carries the
function. Read it for the mechanism, not for the status.


Every generated artefact this work touched has been regenerated and is clean:
`_suite_stats` / `fixround` / `_figuresync`, `_pricesync` (price sheet byte-identical, §28),
`_deploybundle`, `_docspages` / `_docsmodules` / `_docsref` / `_docsfigures`, `_auditbook`,
`_talosabi`, `_dotpin`, `_livetables` (§32), `_liveinterfaces` (§31).

**The gate's remaining failure is `_registry.py`, and it is correct:**

```
[entrypoints] TS02-C3.AQP-FVT|C_AddRewardLink   <-- NOT shipped by any pending round
    sources : [... 'reward-dptf-ids', 'segmentation', 'multiplet-family-id', 'dominance-split']
    registry: [... 'reward-dptf-id',  'segmentation', 'multiplet-family-id']
```

`Deploy/OURONET-REGISTRY.json` is built from the **chain** and must keep saying six parameters,
because that is what consumers may call today; the sources say seven, because that is what the
round will deploy. **Both are right.** Regenerating is the one genuinely dangerous move —
OuronetUI builds its calls from this artefact, so a seven-parameter entry against a
six-parameter chain is the slid-slot failure the tool's own comments record.

The tool accepts exactly this drift **when a pending round declares the function**. So the fix is
not a tool run, it is **cutting PureV52** with `04_TS02-C3.pact` in it. That is an owner-gated
act and is left undone deliberately.

**One side effect to know about.** Writing `Deploy/PureV52/11_MANUAL_create-vesta-forge-table.pact`
(§32) created `Deploy/PureV52/`, which moves `active_round()` off the sealed V51 and onto an
unsealed V52 containing **only that one file**. Consequences, measured: `_liveinterfaces` reports
*"PureV52 emits 0 interface(s)"* and is clean, `_livetables` is clean, `_deploybundle --check` is
clean. The registry failure above is **not** caused by it — V51 is sealed, and a sealed round
excuses nothing, so that drift was already fatal and was simply masked by the earlier
`_liveinterfaces` abort that §31 resolved. Cutting V52 properly settles both at once.

### Suites, run directly (the gate aborts before reaching them)

| | |
|---|---|
| `modules/VESTA-FORGE.repl` | **60 / 0** — the forge, end to end |
| `modules/AQP.repl` | 0 FAILUREs |
| `modules/AQP-DOMINANCE-E2E.repl` | the vault split, 0 FAILUREs |
| `modules/AQP-DOMINANCE-FARM-E2E.repl` | the farm split, 0 FAILUREs |
| `Z.repl` | 0 FAILUREs |


---

## 36. THE DEPLOY PIPELINE — PureV52, and the two defects cutting it found

`Deploy/PureV52/` — **11 transactions, 18 modules, 2,532,112 gas** (exec; the seventh-power size
charge is on top and every transaction stays inside the block). Scope, order, table modes and the
full post-deploy sequence are in its own `README.md`; this section records what deriving it
*found*, because two of the findings were real and neither was visible from the repo.

### Derived in the prescribed order, not from `git diff`

| step | result |
|---|---|
| live surface polled | all 7 bumps are exactly `highest live + 1` — **confirmed against the chain**, not counted from the repo |
| `_livemodules.py --diff` | 11 modules differ in shape; **5 are this work** (`RPS`, `AQP-FVT`, `AQP-RPSC`, `TS02-C3`, `DSP`), 6 are the documented BLOODSHED/NOSFERATU drift owned by no round |
| interface cascade | **18 files** — always a superset of the shape diff (5 → 18) |
| interface fixpoint | **closed**: 108 families, no current interface names a superseded version |
| dot-pin closure | **adds nothing**, verified against `_dotpin.py`'s edge registry rather than assumed |
| orphan check | **refused the first cut**, naming `AQP-INFO` |

**The dot-pin result needed checking precisely because it was going to be boring.** A broad round
refreshes every pin as a side effect — that is what hid the rule until PureV42 shipped five
modules and left six behind, taking `CC_Collect` down. This round ships the whole AQP cluster, so
the closure is empty; *that is a measurement, not a reason to skip it.*

**The documented tooling for this step does not exist.** `HOW-DEPLOY-ROUNDS-WORK.md` prescribes
`_dotpin.py --closure` and calls `--cover` *"the one to run, and it is the step that was
missing"*. `_dotpin.py` has neither — only `--upgrade MODULE` and `--check`. The closure here was
computed by iterating `--upgrade` to fixpoint and then verified directly against the `KNOWN` edge
list. **An agent following the procedure literally gets a flag error and may well hand-reason the
step instead**, which is the step PureV42 died on. Either the tool needs the two flags or the
document needs correcting; it should not stay as it is.

### Finding 1 — five unguarded reads of columns newer than the rows

**The one that could have halted the reward surface.** `FVT|RPS|Global` gains three fields and
`FVT|RPS|User` two; pre-existing rows carry none of them, and a bound or `at`-ed absent *column*
aborts — `with-default-read` defaults an absent ROW, and `try` does not catch it either (all three
idioms measured in `REPL/modules/S1-UNCLAIMED.repl`).

§7 of this document said *"defensive `contains` reads ⇒ no backfill needed"*, and for the full-row
readers that was true. **For five per-field readers it was false**: `UR_FVT-RG|Epoch`,
`|BelowDptfId`, `|AboveDptfId`, `UR_FVT-RU|LastEpoch` and `|RawPortion` each `at`-ed the field off
the full-row reader, which *happens* to rebuild the row defensively. Safety borrowed from another
function's implementation — and rebuilding seventeen fields to read one is exactly what a later
hand optimises away.

`UR_FVT-RG|Epoch` is the one that would have hurt: **AQP-FVT's collect calls it on every lane.**

Found by `_newcolumnsafety.py` — and only after `--probe`, because the ledger is written by the
probe and so **did not yet know the five columns were new**. The gate had been reporting
`new columns: clean` on stale evidence. Fixed in place; the guards are runtime no-ops today and
are what make that refactor safe rather than fatal. **No REPL could have caught this** — the
harness builds tables fresh from the current schema, so every row has every field.

A sixth finding was a **false positive worth fixing anyway**: the tool ledgers by field *name*
with the schema stripped, so `DOM|Epoch.epoch` — a brand-new table that cannot have old rows —
was flagged against `FVT|RPS|Global.epoch`. Resolved by not binding it: `UR_Epoch`'s four key
fields are *built into the row key*, so reading them back asked the table to confirm the question
it had just been asked. Smaller, clearer, and no waiver — which matters, because a waiver inside a
fatal check is how a check gets switched off.

### Finding 2 — `Deploy/1_Pure/` was shipping a latent outage

`AQP-DOM` has never been deployed, and the from-scratch bundle emitted **all three** of its
`create-table`s commented out. The module would have loaded, passed every signature check, and
died on the first read of the epoch history it exists to own — the V1 outage shape verbatim.
Fixed via `NEW_MODULES`; see §32 for why `DSP.VestaForge|Config` takes the *opposite* repair.

### Caught by the round's own checks

- **`AcquisitionRewardCostsV4` was emitted while already live.** `04b_RPSC.pact` hosts it beside
  the module, it did not change, and Pact cannot upgrade an interface even to an identical body —
  so transaction 05 would have **aborted and deployed nothing**. Pinned in `LIVE_INTERFACES`
  after verifying both ways, as that registry's discipline requires: the live interface is
  **4,449 bytes and byte-identical** to the tree block. The round now emits 8 interfaces, none
  already on chain.
  Worth knowing *why* it did not change: AQP-RPSC gained six functions this round and **none is
  declared in the interface** (grepped, not assumed) — a forced module-only exposure, since the
  alternative was a V5 bump with its own cascade for a contract that did not move.
- **`AQP-INFO` would have been silently skipped.** It names a bumped interface and is in no deploy
  chain, so the planner reported *"1 module(s) MUST redeploy this round but are in NO deploy
  chain"* and refused. Now an `extra` anchored behind `04_TS02-C3.pact`, which it reads across.
- **Containment**: all **40,228** code lines of the ten round files appear in the regenerated
  `1_Pure` bundle (plus the two AppReads sources, which `1_Pure` does not carry). `--check` does
  not look inside `Deploy/PureVn/`, so this is the only thing that proves the copies are fresh.

### What is deliberately NOT in the round

`02_IGNIS.pact` — **no new price key.** The four forge doors are citizen `C_`s that build no
cumulator; each bills inside existing Talos legs. `_pricesync.py` moved `C_AddRewardLink`'s
determinant count 6→8 and the **price sheet came out byte-identical**, so no user-facing price
moved. Checked rather than assumed, because §24 is this work's standing lesson about repricing by
accident.

`05_FVT.pact`-style comment-only changes, the BLOODSHED/NOSFERATU citizen drift, and DPMF (archive
mode, deliberately never redeployed) are all out of scope and named in the round's `excluded` map.


### The round replays clean against live content

`_livesandbox.py --round Deploy/PureV52` builds a virtual chain from the **chain's own source**
(no git in the path, which is the architectural fix for the 2026-10-24 false diagnoses) and
replays the round on top:

```
live surface: 503 modules + interfaces
closure: 134 live name(s) this round depends on
granting module admin for 16 upgraded module(s) in each tx
ROUND OK -- 10 transaction(s) composed clean against live content.
```

It **skips transaction 11** and says why: the sandbox's tables are empty, so a `create-table`
against it proves nothing. *It still has to be sent* — the tool is explicit that this is a gap in
what the simulation can answer, not a transaction to drop.

**What this does and does not establish.** It proves the round **composes** — every module binds
to the interfaces and modules the chain actually has, in this order. It does not prove the round's
effect on **calls**: a `/local` dirtyRead does not run the blessing check (`preflight=false`
returns SUCCESS where `preflight=true` aborts), so it cannot see a stale dot-pin. That is why the
dot-pin closure was verified statically against the edge registry rather than inferred from a
green replay.


---

## 37. `_dotpin.py --closure` AND `--cover` NOW EXIST

`HOW-DEPLOY-ROUNDS-WORK.md` has been telling readers to run two flags that were never
implemented. `_dotpin.py` carried `--upgrade MODULE` and `--check`, nothing else:

```
$ python3 REPL/tools/_dotpin.py --closure RPS,AQP-FVT
_dotpin.py: error: unrecognized arguments: --closure RPS,AQP-FVT
```

The document calls `--cover` *"the one to run, and it is the step that was missing"* — for the
step **PureV42 died on**, taking `AQP-FVT|CC_Collect` down on mainnet. So an agent following the
procedure literally gets an argparse error at precisely the point where the alternative is to
hand-reason the cascade, which is what happened. **A documented tool that does not exist is worse
than an undocumented gap**: the gap invites a question, the phantom invites a shrug.

Both are implemented. `--check`'s gate path is untouched (new read-only subcommands only), and it
still reports `dot-pin: clean -- 491 dot call site(s) across 49 registered pairs`.

### The quoted figure was not reproducible, and that is structural

The document also cited *"run against PureV42 it reports `ships 5 module(s); dot-pin closure
needs 11`"*. Measured: **ships 2 file(s)**, and **clean**.

Not a bug. `round_modules` selects by **grepping the tree** for the round's bumped interface
names, and the tree moved to `AcquisitionRewardPerShareV15` long ago — nothing names V13 any
more, so a historical round selects almost nothing. **`--cover` is only meaningful for the
pending round.** The document now says so, and the figure is marked as not a regression test.

### Validated with a synthetic negative over the current tree

A round shipping `RPS` alone must leave 8 files behind — and the test that matters is that **two
of them are second order**:

```
!! DOT-PIN CLOSURE NEEDS 9 -- 8 file(s) LEFT BEHIND:
   04b_RPSC.pact     (87 site(s) -> RPS)
   05_FVT.pact       (72 site(s) -> AQP-RPSC, RPS)      <- AQP-RPSC is itself only in the closure
   08b_EVCT.pact      (8 site(s) -> AQP-FVT, RPS)       <- second order, through AQP-FVT
   04_AQP-BOOT.pact  (32 site(s) -> AQP-FVT)            <- second order, and NO direct RPS edge
```

`AQP-BOOT` is the one a one-pass implementation misses entirely: it dot-calls **no** seed module.
That is the PureV43 fixpoint case — *"a one-pass answer is 6 modules where the answer is 8, and a
round one hop from correct is indistinguishable from correct until a call aborts weeks later."*

`--cover 2026-12-v52-vesta-forge` reports **clean: 18 files / 17 modules, the round contains its
own closure** — which is the same answer this round's cascade was derived with by hand, now
reproducible with one command.


---

## 38. THE FOUR DOORS TOOK AN `executor` THAT NOTHING PROVED

`_executorenforced.py`, from the gate:

```
03_DSP+.pact   C_MintVesta           used 3x, never proven
03_DSP+.pact   C_MintSleepingVesta   used 6x, never proven
03_DSP+.pact   C_MintFrozenVesta     used 5x, never proven
03_DSP+.pact   C_MintBlessedVesta    used 3x, never proven
```

The canon (StoicSyntax §2.2) requires an `executor` to be proven **directly, or indirectly by a
route the function's own `@doc` names**. The reason is attribution: the caller picks the name, so
an unproven `executor` means an event can implicate an account that was never involved.

**I had the route and the proof, and put them in the wrong place.** The justification was written
into `DSP|C>FORGE-VESTA`'s `@doc` — *"the first leg of every door is a transfer out of `executor`,
and `DPTF|C>DEBIT` already enforces `CAP_EnforceAccountOwnership` on it"* — and the behaviour was
tested (`VF-54`/`VF-55`). But the tool reads the **function's own** `@doc`, and the canon says the
same thing: the sentence has to live next to the entrypoint, because that is where the next reader
of `C_MintVesta` is standing.

Two corrections came out of writing it down properly:

- **The route I had written was not quite the real one.** `DPTF|C>DEBIT` is the burn path. The
  transfer path is `TFT::C_Transfer`, and its own `@doc` states the proof: *"every branch composes
  `DPTF|C>X-TRANSFER`"*, which runs `CAP_EnforceAccountOwnership sender`. The registered route is
  now `DPTF|C>X-TRANSFER` — traced, not guessed, and the full chain is written at each door:
  `XI_VestaForgeBurnAndMint -> TS01-C1::DPTF|C_Transfer -> TFT::C_Transfer -> DPTF|C>X-TRANSFER ->
  CAP_EnforceAccountOwnership`.
- **Registering a route is not a waiver**, and the tool enforces that: the `INDIRECT` entry names
  a substring the function's `@doc` must contain, so the claim cannot live only in the table.

Still **not** a direct check in the doors, deliberately — repeating
`CAP_EnforceAccountOwnership` there is the duplicated validation the conventions warn against, and
it would forbid a delegated forge for no gain. `VF-54`/`VF-55` are what make that defensible
rather than merely asserted.

`executor enforcement -- whole tree: 834 proven, 0 UNPROVEN.`


---

## 39. NINE CONFORMANCE VIOLATIONS, ALL MINE, THREE DIFFERENT KINDS

The first gate run to get past every static check reached `_conformance.py` and refused:
`VIOLATIONS: 9`. All nine were in code this work added.

**Seven were `x-protection-declared`** — every `X_` function carries a `;;Protection:` line
naming its class, and the line is **generated by `_xprotect.py --write`, never hand-written**
(*"a hand-edited line that drifts is worse than no line, because it reads as verified"*). Six new
`X_` functions had none; the seventh is the interesting one:

```
XI_1|FarmSplitInject
  DRIFT -- declared '... WI_RpsMember, WW_RpsMember, WU_MemberVault|AvailableRewards, ...'
           source says '... WI_RpsMember, WW_RpsMember, XI_DomRecord, WU_MemberVault|...'
```

Adding the epoch-row write to the farm split leg changed what that function's protection rests
on, and the declared line still described the function as it was before this round. Regenerated.

**One was `evented-x-band`.** `DOM|XE>WRITE-EPOCH` carried `@event`, against the owner ruling that
only the MAIN capability of a `C_`/`A_` entrypoint is evented: an inner capability cannot be
acquired except through the outer one, so its event carries nothing the outer event does not —
while making **one operation look like two to every indexer reading the chain**. Dropped, with the
reason written into the `@doc` so the next hand does not add it back.

**One was `dead-modref-binding`** — `P|A_AddIMP` in `AQP-DOM` bound
`(ref-U|LST:module{StringProcessorV2} U|LST)` and used it nowhere. Copied in with the policy
boilerplate, where the sibling `P|A_RemoveIMP` genuinely needs it (`UC_RemoveItem`). The pattern
appears twice in the file and only one is dead, which is why it had to be removed by line rather
than by pattern.

`VIOLATIONS: 0` after. Worth noting what kind of findings these are: none would have failed a
test, and none would have broken the deploy. They are the annotations that let the *next* audit
trust the file — and the `XI_1|FarmSplitInject` drift in particular is a declaration that had
quietly stopped being true about its own function.


---

## 40. GATE GREEN

```
GATE: 113 entrypoints, 381 files reachable
running 113 entrypoints on 16 workers ...
wall 383.9s   executed 40988 assertions (33878 positive, 7110 negative)

GATE GREEN
```

**0 FAILUREs, 0 BROKEN suites**, across every entrypoint — and `BROKEN` is the column that
decides, not the fail count: a load-time abort is not an assertion failure, so a broken suite
reports zero failures and an empty detail section. Checked both.

The gate also moved its own canonical figures, which is worth recording because it is what the
round added to the system's coverage:

| | before | after |
|---|---|---|
| gate entrypoints | 110 | **113** |
| assertions executed per full run | 38,918 | **40,988** |
| distinct assertions written | 8,002 | **8,113** |

### What was still red an hour before, and why none of it was a defect in the work

Every one of these had to be cleared, and each was a different kind of thing:

| failure | cause | resolution |
|---|---|---|
| `_figuresync` / `fixround` | new suites moved the assertion counts | regenerate |
| `_pricesync` | `C_AddRewardLink` determinants 6→8 | regenerate — **price sheet byte-identical** |
| `_auditbook` | chapter sources moved | rebuild |
| `_docspages` / `_docsmodules` / `_docsref` | generated regions | regenerate |
| `_docsfigures` | `wc -l` moved on every source edit | `fixfigures.py` (new) |
| `_talosabi` | `C_AddRewardLink` + 7 `AcquisitionSchemasV9→V10` previews | regenerate |
| `_liveinterfaces` | **stale probe** — registry still said `DispenserV5` | `--probe` (§31) |
| `_livetables` | two genuinely new tables | `NEW_MODULES` + `SHIPPING` (§32) |
| `_newcolumnsafety` | **five real unguarded reads** | fixed in place (§36) |
| `_registry` | `C_AddRewardLink` signature vs chain | **cutting the round** — "a deploy is owed, not a defect" |
| `_conformance` | 9 annotation/band violations | fixed (§39) |
| `_deploybundle` | RPS 214 B over the cap | trimmed my own prose, not the cap (§36) |
| `_executorenforced` | four doors' `executor` unproven | route named at each door (§38) |

Two of those thirteen were defects in the work (`_newcolumnsafety`, `_executorenforced`); one was
a defect in the *pipeline* (`_livetables`); one was stale evidence masquerading as a blocker for
weeks (`_liveinterfaces`); the rest were artefacts owed a regeneration. **The gate aborts at the
first failure**, which is why they surfaced one at a time and why the two real ones were behind
ten cosmetic ones.


---

## 41. EVERYTHING IS IN THE PIPELINE NOW — AND REHEARSING IT FOUND TWO THINGS

Owner instruction: *"All needed transactions, module updates, issuance, forge arming have to be
in the deploy pipeline."* They now are. `Deploy/PureV52/` is **13 transactions**:

```
01-10  the module deploys (unchanged)
11     create-table DSP.VestaForge|Config
12     issue Primal/Raw/Condensed + the SIX arming steps + A_SetVestaTokens
13     the Primal VESTA dominance lane on four FVTs
```

There is no longer a separate checklist. §29's post-deploy list is now §29-as-history: the
transactions it described are files 12 and 13.

### What "arming" means — the question, answered

Six things have to exist on chain that **no module deploy can create**, and until all six do,
every forge door refuses with its own message:

1. the three VESTA tokens (Primal, Raw, Condensed) issued;
2. the conduit's **governor rotated** to a capability guard — without this a user cannot forge
   at all, because the conduit would answer to the operator's key;
3. account rows for the conduit on each token (a role cannot be set on an absent row);
4. burn roles on Raw + Condensed, mint role on native VESTA — and a mint role on Primal for the
   minter that follows;
5. native VESTA's three special-state links (`UEV_Sleeping` is enforced, so a missing link is a
   door that cannot open);
6. `A_SetVestaTokens`, last, because every door dereferences that row in its first binding.

### REHEARSED, which nothing else in this tree does for a deploy file

`REPL/modules/VESTA-FORGE-ARMING.repl` executes files 12 and 13 **in order**, on a booted Vesta
vertical, across a deliberate block boundary, and then opens a door end to end.
**16 assertions, 0 failures.** A transaction that has never been run is a draft, and these two
are the product for whoever sends the round.

**It found a real defect.** File 12 was drafted with `(DALOS.GOV|DALOS|SC_NAME)` as patron —
copied from PureV51, whose manual steps are all IGNIS-priced or free. `DPTF|C_Issue` is
STOA-priced, and the fee transfer died:

```
coin.pact:144  Capability not acquired:
               CapabilityGuard {name: ouronet-ns.DALOS.DALOS|NATIVE-AUTOMATIC}
```

That patron's STOA account is a `c:` capability-guarded account and `DALOS|NATIVE-AUTOMATIC`
cannot be acquired from exec code. **It would have failed on mainnet at the first token, having
deployed nothing.** The patron is now the owner, whose STOA account is `k:`-guarded and who signs
the transaction anyway. File 13 keeps the gasless patron and is correct: the rehearsal proves
`C_AddRewardLink` works with it, matching PureV51.

**And the test caught its own first draft.** `TX-ARM-04` moves `prev-block-hash` to make the
id-derivation hazard real — in the default REPL every block shares one hash constant, so the
whole hazard is invisible. The first ordering put that transaction in the middle, and the next
one derived `VestaMakerVault-a1b2c3d4e5f6` and died on a missing row. The block-change
transaction now runs **last**, because nothing after it may call `UDC_Makeid` and the REPL has no
way to restore the default hash. `<<ARM-7>>`/`<<ARM-7b>>`/`<<ARM-8>>` are what justify file 12
being one transaction and file 13 being a separate one.

### THERE WAS NO BLOCKER — RETRACTED 2026-12-02, AND THE RETRACTION IS THE LESSON

**This section asserted that native VESTA did not exist and neither did `VestaMakerVault`, called
it a measurement, and made the whole Vesta vertical read as unbooted. Every part of that was
wrong.** It is kept rather than deleted because the way it was wrong is the point.

What it said, on 2026-12-01:

```
DPTF.UR_Konto       "VESTA-<every known suffix>"       -> absent
RPS.UR_FVT|FvtClass "VestaMakerVault-u-wSZ6mfnao2"     -> absent   (3 readers agree)
RPS.UR_FVT|FvtClass "UnityVault-g7T0BfIwYqWN"          -> 1        (control)
```

**Both probes asked about ids that do not exist.** Native VESTA's ticker is `VST`, not `VESTA`,
so no `VESTA-*` id was ever going to resolve — it is `VST-8Nh-JO8JO4F5`. And
`VestaMakerVault-u-w**S**Z6mfnao2` carries a capital `S` where the real id has the digit `5`:
`VestaMakerVault-u-w**5**Z6mfnao2`. There is also a second Vesta vault beside it,
`VestaMinerVault-u-w5Z6mfnao2`, which nothing here knew about.

**THE CONTROL IS WHAT MADE IT LOOK RIGOROUS, AND A CONTROL CANNOT CATCH THIS.** It proves the
probe can see *something*; it says nothing about whether the id you asked for is an id that
exists. Three readers agreeing about a string that is not on chain is three readers agreeing
about nothing. The section immediately below records a near-miss where a broken probe returned
`None` for the control too — that one was caught precisely because the control failed. This one
had a passing control and was wrong anyway, which is the more dangerous shape.

**The measurement that would have settled it is an ENUMERATION, not a lookup.** `(keys
DPTF|PropertiesTable)` and `(keys AQP-FVT.FVT|T)` need no guess about naming and cannot produce a
false absence.

Measured that way on 2026-12-02 — 25 DPTFs, 14 FVTs, and all six Vesta tokens live:

```
VST-8Nh-JO8JO4F5      VST      Vesta            24 dp     <- native, never re-issued
PVESTA-U5CAW3ZhwPuD   PVESTA   PrimalVesta      24 dp
RVESTA-U5CAW3ZhwPuD   RVESTA   RawVesta         24 dp     <- BELOW the dominance point
CVESTA-U5CAW3ZhwPuD   CVESTA   CondensedVesta   24 dp     <- ABOVE it
F|VST-8Nh-JO8JO4F5    F|VST    Frozen^Vesta     24 dp
B|VST-LBCiWgHD8zsl    B|VST    Blessed^Vesta    24 dp
```

**And all FIVE Primal VESTA dominance lanes are armed**, `DOMINANCE_SPLIT` with `RVESTA` below
and `CVESTA` above on every one:

| FVT | class |
|---|---|
| `OuroLpFarm-x_P-KU2bWWt9` | 0 — farm |
| `SilverStoaLpFarm-TauC554dYjI9` | 0 — farm |
| `StoicismVault-VbI5pmK2CWEf` | 1 — vault |
| `UnityVault-g7T0BfIwYqWN` | 1 — vault |
| `VestaMakerVault-u-w5Z6mfnao2` | 1 — vault |

So the two consequences this section drew are both void: the forge did not need native VESTA
issued (owner, 2026-12-02: *"we already have the Vesta token id, there is no need to issue the
native vesta"*), only Primal, Raw and Condensed — which is what PureV52 transaction 13 issues —
and VestaMaker's 13% has a lane, added by transaction 18 once the typo was found.

**What was NOT wrong:** that the fifth lane should be a separate transaction rather than stubbed
with a placeholder id. That call was right, and it is why adding it afterwards cost one small
transaction instead of a correction to a shipped one.

### A near-miss in my own probing, worth recording

My second probe helper read `r["data"]` from `_registry.rpc`, which returns the data *directly*.
It returned `None` for everything — including the control — and I was one step from reporting
"native VESTA does not exist" on a broken probe. The raw dump is what caught it. **A probe
without a positive control is not a measurement**, which is the same lesson §25 records about a
wrong "verified".


---

## 42. THE DISPENSER IS THE MINTER — AND IT ALREADY IS. WHICH ACCOUNT, THOUGH, IS FORCED

Owner, 2026-12-01: *"We use the Dispenser account to mint and burn Vesta tokens for the forge.
Probably it needs permissions to do so. So no extra account is needed for this. The dispenser
standard ouronet account is the minter, that's why it was created, and the dispenser is also the
minter of primal Vesta that will execute vault injections."*

**Every part of that is how it is built, and the one word to correct is "extra".**

### No extra account exists

`DSP2|SC_NAME` is `(+ "Σ" (drop 1 DSP1))` — the Dispenser's own SMART twin. It is declared in
`03_DSP+.pact` **at HEAD, before any of this work** (2 occurrences in the committed file), and it
is deployed: `DALOS.UR_AccountType` on it returns `true` against mainnet. The forge introduces no
account. The Dispenser mints and burns for the forge exactly as intended; the only question is
which of its two accounts can.

### And it is NOT a permissions problem

That was the natural reading and it is worth killing precisely, because the fix it implies does
not work. Roles ARE grantable to DSP1, and `PureV52/12` grants it the Primal mint role.

**Measured, by repointing `VESTA-FORGE|CONDUIT` at DSP1 with every role already granted:**

```
DALOS.pact:1481  Keyset failure (keys-all): [PK_DSP...]
  at ouronet-ns.DALOS.UEV_StandardAccOwn "Ѻ.hÜ5ĞÊÜεŞΓõ..."      <- DSP1
```

Permission to mint and proof of ownership are **separate gates**, and the second is the one that
bites. Read from source:

```
DPTF|C>MINT   (ref-DALOS::CAP_EnforceAccountOwnership client)   <- UNCONDITIONAL, line 1008
              (if origin (do (CAP_Owner id) (UEV_Virgin id) ...)
                         (UEV_AccountMintState id client true))  <- the ROLE, line 1018
DPTF|C>DEBIT  (ref-DALOS::CAP_EnforceAccountOwnership account)   <- same, on the debited side
```

The ownership check runs **before** the role check and does not care about it. So the forge's
conduit must be an account whose ownership the MODULE can prove — not merely one that holds the
roles.

### Why rotating DSP1's governor is not the escape

```pact
(defun UEV_StandardAccOwn (account:string)
    (enforce (= sovereign account) ...)
    (enforce (= account-guard governor) "Incompatible Governer Guard ...")
    (enforce-guard account-guard))
```

For a STANDARD account the governor **is** the account guard — the second enforce says so. So
module-authorising DSP1 means replacing the keyset on the account that mints the daily OURO and
KOSON emission and holds its balances. The only other route is the operator co-signing every
user's forge, which is not a user-facing door.

### The split, by trust boundary rather than by convenience

| | role | authorised by | driven by |
|---|---|---|---|
| **DSP1** (standard, keyset) | minter of Primal + the **vault injector** | the dispenser **keyset** | the **operator** |
| **DSP2** (smart, cap guard) | the **forge conduit** | capability guard over `DSP\|VESTA-FORGE-GOV` | a **user** |

DSP1 keyset-guarded is **correct** for the minter and injector: those are operator-driven, the
same shape `A_OuroMinterStageOne` already uses, and the operator holds that key. The forge is the
only user-driven path in the Dispenser, and it is the only reason the twin is used at all.

---

## 43. GATE GREEN -- 2026-12-01 19:48, the round is cut

`python3 REPL/tools/_gate.py` -> **`GATE GREEN`**, rc=0, **41,648 assertions**
(34,441 positive, 7,207 negative), **0 broken**, **0 `FAILURE` lines**, wall 390.9s.

Two staleness failures were cleared on the way, both of them generated-artefact drift
caused by this round's own additions and neither a defect:

1. *"a module page's generated region is stale"* -- `URCi_IssueAgency`, the three new
   `INFO_AQP-DSA|*` previews and the two `AA_Migrate*` migrations changed the per-module
   enumerations. Fixed by `_docspages.py --write`, `_docsmodules.py --write`,
   `_docsref.py --write`.
2. *"SKILL-INDEX.md does not catalogue every guidance document"* -- the tree gained
   `ARCHITECTURE/RPS-RATIONALE.md` (the 14 `;;` blocks moved out of RPS to free 11,640
   bytes) and the index is GENERATED from the tree, so writing the document is what
   put it in the chain. 96 -> **97** guidance documents. Fixed by
   `_skillindex.py --write`.

Note the shape of both: **the gate caught the consequence of a change nobody thought to
propagate**, which is the whole reason those nine artefacts are gate-fatal. Neither was
found by reading.

### The emitted round, measured

| tx | bytes | headroom to 376,000 |
|---|---:|---:|
| 01 | 211,350 | 164,650 |
| 02 | 358,127 | 17,873 |
| 03 | 306,305 | 69,695 |
| **04** | **369,757** | **6,243** |
| 05 | 60,319 | 315,681 |
| 06 | 346,748 | 29,252 |
| 07 | 335,970 | 40,030 |
| 08 | 293,298 | 82,702 |
| 09 | 294,179 | 81,821 |
| 10 | 223,955 | 152,045 |
| 11-15 | 3,721 / 3,730 / 12,868 / 5,884 / 5,112 | manual steps, negligible |

tx 04 (RPS) is the binding one and it only fits because of the rationale move. It is the
transaction to watch on any future RPS addition: **6,243 bytes of headroom is about one
medium `defun`.** The structural fix -- move the read-only dominance helpers to
`AQP-RPSC`, which is 16% full and deploys after RPS -- is still the right next step and
is deliberately NOT in this round.

### What is still owner-gated, not agent-gated

- **The four pre-existing schema drifts** (`DALOS|GasManagementTable` 1 row,
  `DEMIPAD|T|Properties` 1, `DEMIPAD|T|Ledger` 2, `STOAICO|T|User` 34 of which exactly 1
  carries `last-collected-round`). Found by `_schemadrift.py`, recorded in
  DEFECT-LEDGER §8.58. Recommendation stands: V53, because pulling DALOS into V52
  re-derives the whole interface cascade.
- **Booting the Vesta vertical** (`AQP-BOOT` Steps 15-20) -- prerequisite for tx 13/14.
- **Primal VESTA minter/injector + the VestaMinter cronoton** -- the Cronoton agent's.
- **OuronetUI**: VestaForge + UnifiedMiningIndex, after this deploys.

---

## 44. §7.24 — the migrations came OFF the modules, and the rule got a tool

Owner ruling, 2026-12-01, on top of the 2026-11-10 one:

> *"migrating/backfilling must not be done by writing functions. becuase these function remain
> there forever filling the module space up, being useless afterwards. Instead migration always is
> done by aquiring module admin, and writing directly at the table level whatever there is that
> needs writing. this is cannon, this is how it needs to be done."*

**The rule already existed** — `StoicSyntax-Prefixes.md` §7.24, *"A FIXUP TRANSACTION IS NEVER A
MODULE FUNCTION"*, owner ruling 2026-11-10, with a measured table of what the V26 round cost by
doing it both ways. I broke it twenty-one days later, in RPS, the module that table is about. Its
enforcement line read **`ENFORCED: by review`**. See DEFECT-LEDGER §8.59.

### What came out

| module | deleted | freed | confirmed spent (chain, not history) |
|---|---|---:|---|
| `RPS` | `AA_MigrateMinInject`, `AA_MigrateDominanceLane`, `AA_MigrateDominanceUser` | **7,292 B** | 25/25 lane rows carry `min-inject-amount` |
| `AQP-FVT` | `AA_MigrateStreamEligible` | 1,176 B | 14/14 FVT rows carry `stream-eligible` |
| `AQP-SCORE` | `AA_MigrateDriftLocked` | 2,317 B | 31/31 score rows carry `drift-locked` |
| `STOAICO` | `A_MigrateGeneralFields` + `GOV\|MIGRATE-GENERAL-FIELDS` | 4,026 B | General row carries `distribution-round` |

**14,811 bytes.** Each confirmed spent by `_schemadrift.py --probe` *before* deletion — deleting
one that had not run strands those rows for ever.

The 7,292 in RPS is the one that mattered. `04_deploy.pact` was at 375,875 bytes with **125** of
headroom:

| | before | after |
|---|---:|---:|
| `04_deploy.pact` | 375,875 B | **362,465 B** |
| size charge | 1,186,521 | **920,098** |
| transaction total | 1,564,022 | **1,297,599** |
| % of a block | **78%** | **65%** |

**266,423 gas off one transaction for deleting code that could never run again.** Seventh power:
bytes removed from the biggest file in a round are worth ~100× the same bytes removed from a small
one. Nothing attempted on that file came close.

### The round is now 16 transactions

| # | file | bytes | brings |
|---:|---|---:|---|
| 01–09 | `0N_deploy.pact` | — | unchanged, the AQP cascade (01 and 05 moved a few bytes on comment edits) |
| 10 | `10_deploy.pact` | 276,641 | `DSP` · **`STOAICO`** · the two AppReads |
| 11 | `11_MANUAL_register-aqp-dom-imc.pact` | 3,721 | `AQP-DOM.P\|A_AddIMP(RPS.SECURE)` |
| 12 | `12_MANUAL_create-vesta-forge-table.pact` | 3,730 | `create-table DSP.VestaForge\|Config` |
| 13 | `13_MANUAL_issue-and-arm-vesta-forge.pact` | 12,868 | EXOD issues 3 tokens + 6 arming steps |
| 14 | `14_MANUAL_add-primal-vesta-lanes.pact` | 5,884 | lanes on four FVTs |
| 15 | `15_MANUAL_backfill-dominance-fields.pact` | 8,945 | **top-level block**: 25 lane rows + 383 user rows |
| 16 | `16_MANUAL_backfill-preexisting-drift.pact` | 11,752 | **top-level block**: the four pre-existing drifts, **no module redeploy** |

**`STOAICO` is in transaction 10 for the deletion and nothing else.** It names no bumped
interface. Drop it and the round is still correct; the dead 4,026 bytes simply stay.

**`DALOS` and `DEMIPAD` are NOT in the round, and §7.24 is why that is possible.** Three of the
four drifts are in their tables. As module functions those repairs would have pulled DALOS in —
and DALOS declares `OuronetPolicyV2`, `OuronetDalosV3`, `OuronetConstantsV2`, so the cascade would
have reached most of the tree for a one-row fix. A top-level block adds no code on chain: blast
radius four tables, thirty-seven rows.

### Transaction 16 — what the drift actually was

Three of the four are **live breakage**, not latent risk, and §8.58's claim that *"nothing is
crashing today because every one of those fields reads through a guard"* was **wrong** — it
generalised from the one case that was guarded:

| table | short | field(s) | effect on chain today |
|---|---|---|---|
| `DALOS\|GasManagementTable` | 1/1 | `account-creation-stoa` | guarded; latent |
| `DEMIPAD\|T\|Properties` | 1/1 | `resident-wstoa`, `resident-sstoa` | **`UR_LaunchpadState` aborts** — typed full-row read |
| `DEMIPAD\|T\|Ledger` | 2/2 | 5 money fields | **`UR_AssetState` + 5 readers abort** |
| `STOAICO\|T\|User` | 33/34 | `last-collected-round` | **`UR_User0` + the straggler `select` abort** |

`last-collected-round` is written **0**, which is the module's own documented default, matches the
one post-upgrade row, and leaves the collect gate shut for everyone until the first `A_Inject`
opens round 1 (live `distribution-round` probed as 0). It hands nobody a free collect — the payout
is RPS-derived and the round counter only rate-limits it.

### Three things this repository believed that are false

1. **"A migration cannot be tested in the REPL."** `HOW-DEPLOY-ROUNDS-WORK.md` item 6 said so
   flatly. It is constructible: deploy the module with the OLD schema, insert, redeploy with the
   NEW one. `REPL/modules/MIGRATION-CANON.repl` does it over 383 rows. **This belief is most of
   why six backfill passes shipped with no test at all.**
2. **"Absence cannot be tested on a typed row."** Already corrected in §8.58, but item 6 still
   repeated it. All three `Deploy/2_Init/` passes are now conditional *and* top-level blocks.
3. **"A re-run is cheaper, it only reads."** 383 rows: **62,676** gas cold, **89,511** on the
   re-run — *dearer*, because the migrated rows are bigger and reads dominate. `<<MC-21>>`'s first
   draft asserted the opposite and would have been a green test carrying a false claim.

### Three new gate checks

| tool | asks | fatal on |
|---|---|---|
| `_fixupcanon.py --check` | is a one-shot migration living on a module? | an unregistered migration-shaped definition in the `A_`/`AA_`/`Ap_`/`AAp_`/`UM_` band, or a `defcap` carrying `MIGRATE`; **and** a registry entry whose definition is gone |
| `_schemadrift.py --check` | does every recorded live drift have a shipping repair? | a drift with no `REPAIRS` entry, a missing repair file, **or** an entry whose drift is gone (so it cannot decay into a suppression list) |
| `_cutround.py --check-pending` | does the pending round folder still match the generator? | any byte of difference; also replaces the three-step hand cut that clobbers `Deploy/1_Pure` (done wrong twice in one hour) |

`_fixupcanon` keys on the **band**, not on the presence of a write form. A write scan was tried and
is worse: `SWPI.A_RebuildGraph` contains no `update`/`write`/`insert` at all — it maps
`SWPT::XE_UpdateGraph` over every swpair — and is nonetheless a one-shot. It is one of three
registered exceptions, and the only one whose reason is *cannot be moved*: every write goes through
another module's `XE_` behind `P|UEV_IMC`, reachable only while `P|SWPI|CALLER` is composed, and a
top-level block cannot compose another module's capability.

### Tests point at the ARTEFACT, per §7.24's own instruction

- `modules/AQP-DOMINANCE-E2E.repl` `load`s `15_MANUAL_...` **twice** over a live
  `DOMINANCE_SPLIT` lane; `<<DE2E-32>>`/`<<DE2E-33>>` assert the epoch and both splitees survive,
  `<<DE2E-34>>` asserts the lane is actually live (epoch > 0) so those two *can* fail.
- `modules/STOAICO.repl` `load`s `16_MANUAL_...` across three module admins in one transaction;
  `<<SICO-D6>>` records that DEMIPAD's two tables are EMPTY in that harness, so the narrower thing
  those legs do prove is stated rather than implied.
- Both carry a negative half with the signature stripped (`<<DE2E-35>>`..`<<DE2E-37>>`,
  `<<SICO-D8>>`..`<<SICO-D12>>`). Without it the suite would pass identically with
  `acquire-module-admin` deleted from the file — the §7.2h shadowed-gate shape.
- `expect-failure` **cannot** wrap the `load` itself: a failed `load` leaves the loader mid-file
  and the next top-level form resolves inside the file's namespace
  (`Cannot find module: ouronet-ns.print`). A REPL artefact, not a finding — recorded so the next
  person does not chase it.

### Gate

`GATE GREEN`, rc=0, **41,687 assertions** (34,466 positive / 7,221 negative), **0 broken, 0
`FAILURE`**, 115 entrypoints, 390.9s. Run twice with identical counts. Four red runs on the way,
every one a generated artefact catching the consequence of these edits: module pages, SKILL-INDEX,
`AUTH-SURFACE` (the four deleted entrypoints, reported as `GONE` — correct, and regenerated), and
`_callarity` (the test module's `UR_Epoch` collided by name with `AQP-DOM.UR_Epoch`, 4 params vs 1).

**One near-miss worth knowing about.** A `fixfigures.py --from 1,071 --to 1,070` sweep rewrote the
LEFT cell of a hand-written comparison row in `10-architecture/03-the-module-map.md` and left the
right one at `1,070` too, producing *"1,070 | 1,070 | exactly one `defcap` is declared in an
interface"* — a row contradicting itself in its own three cells. Same class as §8.54. The row's
`defun` difference was separately stale by 3. Both fixed, and the page now carries a note saying
the row has drifted every time the tree moved and should be generated if it happens again.

---

## 45. THE CEILING — PureV56, and the three things it changed about what a dominance point IS

**Full derivation: `SPEC-vesta-elite-capacity.md` §12. Round: `Deploy/PureV56/README.md`.** This
section is the handover summary — what a successor must not re-derive, and the two open items.

### What changed

| | before V56 | after |
|---|---|---|
| upper bound on the point | **none** | `cap = 0.8 × V`, stored per epoch (`CT_DOM_MAX_SHARE`) |
| vault user figure | raw base score | **pre-DEB boosted** = `base + boost` |
| vault `V` | `URHC_SumMemberBaseScores` | **`URHC_SumMemberBoostedScores`** |
| farm user figure | raw base score (**wrong unit**) | `memberWeight × userBase / memberBase` — the member's own unit |
| farm `V` | `URC_FarmInjectDenominatorFresh` | unchanged (now Σ `URC_MemberFarmWeight`) |
| `RPS::XI_DomScalar` returns | `g` | **`V`** |
| `UC_BelowFromEpochs` form | `(deb/base) × min(base, point)` | `deb × min(1, point/figure)` |

### The five things not to re-derive

1. **`V` crosses the module boundary, not `g`.** `AcquisitionRewardPerShareV15` is live, so
   `XI_DomRecord`'s parameter list is frozen at seven and cannot carry a second derivative.
   `AQP-DOM::XE_WriteEpoch` derives both `g` and `cap` from the one `V`. This avoided bumping V15
   and cascading through AQP-FVT (86 refs), AQP-EVCT, TS02-C3 and two AppReads.
2. **Pact checks parameter NAMES on `implements`.** Renaming that slot to `fvt-value` makes the
   module refuse to load. Two names therefore outlive their meanings and say so in their `@doc`:
   `XI_DomScalar` (returns `V`) and `XI_DomRecord`'s `g` parameter (carries `V`).
3. **"Pre-DEB boosted" is the sum of TWO columns.** `total-boosted-score` is the **boost part
   alone** — reading it by itself gives 0.0 for every member with no boost link. Use
   `URC_ScoreBoostedTotal` / `URC_UserScoreBoostedTotal`.
4. **Never build the dominance ratio from the DEB columns.** `deb = (base + boost) × DEB` on both
   sides, so the factor cancels exactly and the whole DEB mechanic of V55 evaporates — silently,
   with every assertion green.
5. **A negative `cap` means "no ceiling recorded", a negative `g` means "no point existed".** Same
   sentinel value, two questions. The `>= 0.0` guard in `UC_BelowFromEpochs` is what keeps a
   pre-V56 row from reading as a no-point epoch and paying all Raw.

### The one place that chooses a basis

`RPS::URC_UserDominanceFigure`. **Module-only** — `AcquisitionRewardPerShareV15` is live, so it is
not declared, exactly like `URC_UserOwnClaimable` (§27). Both the collect
(`URHC_BelowShareOfPayout`) and the preview (`AQP-RPSC::URC_LiveClaimableSplit`, by dot call —
`("04b_RPSC.pact", "RPS")` is already in `_dotpin.py`'s registry) go through it. **Do not add a
second basis decision anywhere**: a preview that picks its own shows a split the collect will not
honour.

### Two open items

**1 — `VestaPower-yyjX6W3vjtLJ` is not flattened.** Owner ruling received; **not** in V56 because
`mx-*` is a score re-rate, not a config flip. Verified while settling it: a plain `VST|C_Freeze` is
strictly **1:1**, so VESTA's up-to-2.25× uplift is entirely the **forge**'s and `mx-frozen = 2.998`
compounds on top of it. `StoicPower` / `UnityPower` are 2.998/1.999 **with no forge**, so
flattening them would remove the only reward for locking into those vaults — a separate decision,
**still open**. `PureV52/17` flattened `UnifiedMiningIndex-yyjX6W3vjtLJ` (**VestaMinerVault**) and
not `VestaPower-yyjX6W3vjtLJ` (**VestaMakerVault**): same block-hash suffix, different scores.

**2 — The UI still renders the uncapped figure.** It must show the ceiling when it binds —
`800.0‰ (capped — computed 1,134.85‰)` — and should warn on a dominance lane whose member scores
carry `mx ≠ 1.000`, now that `mx-` sits inside the vault dominance figure.

### The finding worth carrying forward

All three defects were **in the join, not in a formula.** Every ladder was individually pinned and
individually right; the quantity that was wrong — *the product, as a share of the pool* — **was not
a named value anywhere in the code**, so no assertion could attach to it. It became visible when
the UI gave it a name and a unit and put it on a screen next to 1000‰.

**Every quantity here is a `decimal`.** A staked-STOA worth, a base score, a pre-DEB boosted score
and a DEB score are the same type and silently interchangeable. The habit that catches this is the
one `UC_DominanceScalar`'s own `@doc` already practised and nothing enforced: **state the unit of
every `decimal` parameter, and at any call site that joins two, state which conversion was applied
or why none was needed. Where that sentence cannot be written, the call is the defect.**
