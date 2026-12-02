<!-- purpose: SETTLED AND IMPLEMENTED. The elite-AURYN mining-capacity design for the Primal
VESTA reward lane: DEB widens a user's Dominance Point (replacing the inverted (10-tier)/10 tier
factor), native elite AURYN multiplies the whole collection through a logarithmic capacity
ladder, and two new ledgers make the resulting VESTA expansion measurable. Read it before
changing any coefficient in 03b_DOM.pact -- Sec8 records seven proposals that were measured and
discarded, and Sec3.3 the Sybil theorem that says why splitting cannot be closed inside one
formula. -->
# SPEC — Elite AURYN mining capacity, the Dominance Point, and the Primal VESTA ledger

> **STATUS: IMPLEMENTED 2026-12-02, REPL-GREEN, AWAITING DEPLOY.** Owner decisions of 2026-12-02, reached over
> a long design conversation in which four earlier proposals were measured and discarded. This file
> exists so the settled part is not re-derived: every number below was computed against the owner's
> real on-chain position, and the retractions are recorded because each one was a plausible design
> that fails a specific test.
>
> Scope: `03b_DOM.pact` (the algorithm), `04_RPS.pact` (the collect-time top-up), `03_DSP+.pact`
> (the VestaForge counters). Superseded text in `HANDOFF-vesta-dominance-lane.md` is listed in §9.

---

## 0. SCOPE — this is an AQP algorithm, not a VESTA feature

Owner ruling, 2026-12-02, recorded first because the filename misleads:

> *"this is not unique to Primal raw condensed vesta, but is rather the Dominance Point mechanic
> … this now settles the Dominance design as its own AQP algorithm for earning that ties into the
> Elite Account, and should be treated as such."*

Everything in §2–§5 and §11 is the **Dominance Point**: a general earning algorithm for any
reward lane of kind `DOMINANCE_SPLIT`, which names a REWARD token, a BELOW token and an ABOVE
token. `AQP-DOM` contains no reference to VESTA. Arm a lane with `(A, B, C)` and it behaves
identically, including its own automatically-created row in `DOM|T|Mint`.

**And a dominance lane needs three FRESHLY ISSUED tokens** (owner ruling, 2026-12-02): none may
carry an LP (`S|`/`W|`/`P|`) or Special (`F|`/`R|`/`B|`) prefix, and none may already be a reward
or reward-bearing token of an Autostake pair. Enforced per token by
`AQP-FVT::UEV_RewardLinkShape`. This is part of the algorithm, not a VESTA policy: a collect
**mints** the splitees in amounts AQP decides, `AQP|SC_NAME` holds autonomic mint on every token,
and there is no second gate downstream.

What is **VESTA's own** is the **Forge** — what RAW and CONDENSED can be turned into — and the
three uplift ladders that serve it (§10.6 of `HANDOFF-vesta-maker.md`). Those ladders sit in
`03b_DOM.pact` for deploy order alone, with one caller each, and the module banners say so.

The class asymmetry belongs to the algorithm, not to VESTA: a **farm** derives `fvt-value` from
the **WSTOA-equivalent** worth of LP staked across its aggregated scores (several LP tokens need
a common denominator); a **vault or treasury** uses its aggregated **raw base scores** with no
conversion. `DEFECT-LEDGER` §8.60 is the open tension in exactly that difference.

---

## 1. What the elite account is FOR

One sentence, because every failed proposal in §8 failed by forgetting it:

> **Holding native elite AURYN buys more VESTA mining capacity.** Hoarding elite AURYN on one
> account must beat splitting liquidity across many — not by punishing the splitter, but by making
> the hoarder's capacity genuinely larger.

The corollary the owner stated on 2026-12-02: a whale now has to work *harder* for Blessed VESTA
(their Dominance Point rises, so more of their collection arrives as Raw and less as Condensed),
while simultaneously earning *more total* Unified Mining Index generation capability than a
zero-elite account at the same stake. Both effects are intended.

---

## 2. The algorithm, in three parts

### 2.1 Base curve — UNCHANGED

`UCv_DominanceBaseThreshold` stays exactly as deployed (`03b_DOM.pact:405`):

```
sf = 1 + (value/1000)/1000
sl = 2 + 5/sf
sn = 25 + 75/sf
Base.Threshold% = sn / log(sl, value)
```

And `UC_DominanceScalar` still stores one tier-free scalar `g = Base.Threshold%/100 x value` per
inject, so the per-user term factors out of every sum. **That design survives and is the reason
this change is cheap.**

### 2.2 The tier factor is REPLACED by DEB

| | before | after |
|---|---|---|
| `UC_DominanceTierFactor` | `m_u = (10 - major)/10` | **DELETED** |
| new | — | `m_u = DEB(account)` |

The old factor made a higher tier *lower* the threshold (tier 7 → `m_u = 0.3`, a 70% reduction).
That is the inverse of §1 and is being removed. A user's own threshold becomes `g x DEB`.

DEB comes from the existing `DALOS::UR_Elite-DEB` — no new reader, no new table. It is derived
from `URC_EliteAurynzSupply`, which sums **native + frozen + reservation + vesting + sleeping +
hibernation**.

Worked, against the owner's live position:

| farm | live DP (old) | base `g` | DP = base x DEB 4.50 | owner stake | raw share |
|---|---|---|---|---|---|
| OuroLpFarm | 8.2118‰ | 27.3727‰ | **123.1771‰** | 43.5314‰ | **100%** (under DP) |
| SilverStoaLpFarm | 27.1611‰ | 90.5370‰ | **407.4165‰** | 923.2557‰ | **44.128%** |

### 2.3 NEW — the elite capacity multiplier

```
M(EA) = 1 + 0.5 x log2(1 + floor(EA) / 10000)
```

where `EA` is **NATIVE elite AURYN only**.

> **CRITICAL IMPLEMENTATION NOTE.** `EA` here is NOT `URC_EliteAurynzSupply`. That function sums
> six buckets (see §2.2) and is correct for DEB and the tier, but the owner ruled explicitly:
> *"no freezing or sleeping elite auryn counts for the elite auryn number."* The native amount is
> `(ref-DPTF::UR_AccountSupply (ref-DALOS::UR_EliteAurynID) account)`. **Two different numbers
> feed two different terms of the same formula.** Getting this wrong is silent — it would simply
> make frozen elite AURYN count twice.

Fractional elite AURYN does not count (`floor` to 0 decimals), per owner.

`M` multiplies the **entire** collection — the Raw leg *and* the Condensed leg. The Dominance
Point decides only the *split* between them. This was the single largest correction in the design
conversation; see §8.1.

Read the shape as: **every doubling of (EA + 10,000) adds half a multiplier.**

| native EA | M | extra |
|---|---|---|
| 0 | 1.000x | +0% |
| 1,000 | 1.069x | +6.9% |
| 10,000 | 1.500x | +50% |
| 30,000 | 2.000x | +100% |
| 70,000 | 2.500x | +150% |
| **116,641** (owner today) | **2.831336x** | **+183.13%** |
| 150,000 | 3.000x | +200% |
| 281,341 (all movable EA) | 3.432x | +243% |
| 465,271 (all EA incl. debt-locked) | 3.785x | +279% |
| **1,051,213** (max that can EVER exist) | **4.364785x** | **+336.48%** |

Marginal rate, if ever needed for a UI: `72.13 / (EA + 10,000)` percent per elite AURYN.

**No `CT_` table.** The closed form replaces the step ladder entirely; the question "how many steps
do we define" stops existing. `log` with an explicit base is already proven on chain in this very
module (`03b_DOM.pact:424`).

---

## 3. Settled properties (each one measured, not asserted)

### 3.1 The emission ceiling is provable and permanent

```
minted = E x SUM over accounts of (share_i x M_i),   SUM(share_i) = 1
      <= E x max(M)
```

`max(M)` is pinned by the most elite AURYN that can ever exist. From the live Emissions page:
OURO supply 2,567,525 + user negative spend 623,959 + treasury debt 0 = 3,191,484 spendable, over
an elite-auryndex of 3.036 → **1,051,213 elite AURYN maximum, forever**. Therefore:

> **VESTA emission can never exceed 4.364785x its nominal allocation.**

There is **no acceleration mechanism** — which is the owner's stated concern, and it holds. Unlike
Stoicism, where new servers raise the *rate* at which supply grows, nothing here can raise the
ceiling: it is a function of OURO supply, which is itself capped. The earlier step-ladder design
had no such bound (measured at ~47x and climbing with supply). **This bound is the main reason the
logarithmic form was chosen over the owner's original doubling ladder.**

Expected emission at today's distribution:

| farm | nominal/day | with multipliers | aggregate |
|---|---|---|---|
| OuroLpFarm | 27 | ~29.2 | 1.08x |
| SilverStoaLpFarm | 34 | ~91.5 | 2.69x |
| **these two** | **61** | **~120.6** | **~2.0x** |

(UnityVault 6 + VestaMakerVault 13 + StoicismVault 20 are not modelled here — the owner holds no
measured position in them. The 94→100/day total is the nominal base this multiplies.)

### 3.2 Splitting liquidity, elite AURYN held on one account

This is the owner's stated scenario (moving elite AURYN costs 10%, so it stays put).

- **OuroLpFarm — hoarding wins unconditionally.** The owner sits under his own DP, so every
  split account is already 100% Raw; splitting only divides `M`. No N helps, at any `M > 1`.
- **SilverStoaLpFarm** — best split is N=2 for a 1.08x Raw gain, at the cost of 29 VESTA of total
  collection. Hoarding wins whenever Condensed is worth **>9.7%** of Raw.

### 3.3 Spreading elite AURYN itself — the honest residual

NOT fully closed, and the owner accepted this knowingly.

The 10% transfer fee is **one-time** while the gain **repeats every epoch**, so the fee is not a
deterrent on any real horizon. Worse, the owner is right that the burn feeds the elite-auryndex and
he recaptures his own share of it: holding 25.07% of the 465,271 total, a 4-way spread costs him
only **5.7% of OURO value**, not 10%.

**The asymmetry that saves it: DEB and `M` read the AMOUNT, not the OURO value.** The index
recapture restores his wealth; it does not restore his tier. He emerges from a 4-way spread with
107,893 elite AURYN regardless of how far the index moved.

Measured cross-system cost of spreading:

| spread N | EA each | tier | DEB | OURO value kept | dispo capacity |
|---|---|---|---|---|---|
| 1 | 116,641 | 7.6 | 4.50 | 100% | 100% |
| 2 | 52,488 | 6.6 | 3.11 | 96.2% | 85.7% |
| 4 | 26,244 | 6.4 | 2.85 | 94.3% | 84.5% |
| 6 | 17,496 | 6.1 | 2.46 | 93.6% | 82.7% |

At the DP alone, a 3–4 way spread gains ~46% in Raw but gives up ~32% of total collection —
break-even Condensed value ~44%. Add the dispo loss (to 84.5%), the forging-multiplier loss, and
the virtual-spend-capacity loss, and it is unattractive overall.

> **This is a THEOREM, not an unfinished search.** Any per-account formula with `M(0) = 1` hands
> every account one unit of multiplier weight for free, so N accounts collect N units. The only
> closure is `M(0) = 0` — no elite AURYN, no VESTA — which the owner ruled out
> (*"Anyone must be able to collect raw with what they stake"*). **Do not reopen this.** The
> defence is deliberately spread across mechanics, per owner: *"splitting being undesirable is
> something that happens to multiple level mechanics."*

### 3.4 What is NOT exponential

`total = E x share x M` is strictly **linear** in share, and `M` does not depend on share at all.
`raw = E x M x min(share, DP)` is linear up to the DP and then **flat**. Nothing compounds within
one epoch. The appearance of runaway growth comes from the owner holding 41.5% of all *movable*
elite AURYN while also holding 92.3% of one farm — two large linear positions multiplying.

---

## 4. The collect-time top-up — IMPLEMENTED AS AN UNEQUAL BURN/MINT

The lane is funded with the nominal allocation, so the extra Primal VESTA has to come into
existence at collect. `XI_1|DominanceSplitPay` (`04_RPS.pact`) does it in the cheapest possible
way: **it burns the nominal amount and mints the scaled pair.**

```
lane holds        2.000 Primal VESTA for the account
account's M       1.123x
burn              2.000 Primal          (all the lane funded)
mint              raw-base x M  +  (2.000 - raw-base) x M   = 2.246 across Raw + Condensed
```

**There is no separate `mint the top-up` step, and adding one would be two writes for the same
net effect.** A dominance collect converts Primal into the Raw/Condensed pair in one breath, so
nobody ever holds the extra Primal; minting 0.246 Primal and immediately burning it would move
the same supply and cost an extra leg. The difference between the burn and the mints IS the
top-up, and `DOM|T|Mint.bonus-minted` is what records it so the difference is not invisible.

**Conservation still holds, against the scaled total:** `below + above = payout x M`, each leg
floored to the token's own precision. Because `M >= 1.0` and each nominal leg is already at that
precision, each scaled leg is `>=` its nominal self — so the bonus can never come out negative,
which is what lets the ledger take it as a subtraction rather than guarding it. **At `M = 1.0` the
arithmetic reduces exactly to the previous behaviour**, pinned by `<<DE2E-43>>` and `<<DE2E-47>>`.

Two events in the flow, and the counters sit at both ends:

1. **the unequal mint at collect** — `AQP-DOM::XE_BumpMint`, called once per dominance collect
   (`base-paid`, `bonus-minted`, `below-minted`, `above-minted`);
2. **the burn at forge time** — `DSP::WI_VestaForgeLedger`, called by each of the four doors with
   its own two figures (`raw-burned` / `condensed-burned`, and one of four mint columns).

## 5. No per-user epoch storage — sampling at collect

The owner raised and answered this himself: storing each account's elite AURYN and DEB per epoch
would scale with users, and **Ouronet does not store per-user epoch data**.

**Resolution: both terms are sampled at collect time from current standing.** `M` and DEB are read
live when the account claims, exactly as `m_u` is today (`URC_UserTierFactor`, `03b_DOM.pact:553`,
computes the factor at settle from current state — the stored per-epoch value is only the tier-free
scalar `g`).

This preserves the existing storage shape: **one `g` per inject, nothing per user.**

> **KNOWN VECTOR, UNRESOLVED.** Sampling at collect means an account can buy elite AURYN
> immediately before claiming a long accrued window and have the whole window scaled at the new
> multiplier. The mitigation discussed but not decided is a min-over-window on `M`. Flagged here so
> it is not discovered as a surprise; it needs an owner decision.

---

## 6. The Primal VESTA ledger — BUILT, as TWO rows in TWO modules

Purpose, in the owner's framing: compare Primal VESTA *consumed* against expected emission and
against native VESTA actually on chain, and derive the **expansion coefficient** — how fast supply
is expected to grow relative to the 100/day floor that would obtain if nobody held elite AURYN and
nobody slept or froze.

**It is two ledgers and not one, because no module can see both halves.** RPS is sovereign and
cannot call into a citizen module, and the forge is in `2_CITIZEN/Stage_Z/03_DSP+.pact`. So each
module counts only what it executes, and nothing writes across the boundary:

### 6.1 `AQP-DOM.DOM|T|Mint` — the way IN. Key = the lane token id.

| field | meaning |
|---|---|
| `base-paid` | nominal lane amount burned at collect — what the emission actually funded |
| `bonus-minted` | the elite expansion: minted beyond what was burned |
| `below-minted` | Raw minted |
| `above-minted` | Condensed minted |

`URC_MintExpansion = (base-paid + bonus-minted) / base-paid`. 1.0 if no collector held elite
AURYN; 4.364785 is the permanent ceiling. **The row is self-checking:** `below + above` must equal
`base + bonus`, pinned by `<<DE2E-29>>`.

One row per reward TOKEN, aggregated over every lane that pays it — so Primal VESTA has exactly
one row however many aggregators carry a Primal lane. **Token-level and not user-level,
deliberately:** a per-user row would scale the ledger with stakers, which is the one thing this
whole mechanic is built not to do. A user's own history is already their token balances.

### 6.2 `DSP.VestaForge|Ledger` — the way OUT. Single row.

| field | meaning |
|---|---|
| `raw-burned` | Raw consumed, across all three Raw doors |
| `condensed-burned` | Condensed consumed — the Blessed door only |
| `plain-minted` | native VESTA out of the 1:1 door — the only end form liquid on arrival |
| `sleeping-minted` | minted and escrowed on VST |
| `frozen-minted` | minted and frozen — the largest uplift, and one-way |
| `blessed-minted` | minted and blessed — 1:1, one-way |

`URC_VestaForgeNativeMinted` SUMS the four rather than storing a fifth counter that could
disagree with them. `URC_VestaForgeUplift = native minted / input consumed`.

**Why it cannot be derived from supplies:** each door burns ONE token and mints ANOTHER, so DPTF
records the movements and loses the pairing. Native VESTA supply says how much exists, never how
much of it exists because Raw was *frozen at 2.25x* rather than spent plainly at 1:1 — and the
Sleeping and Frozen uplifts are exactly where native VESTA outruns the Primal that paid for it.

### 6.3 The expansion coefficient is the PRODUCT

```
VESTA per unit of nominal emission  =  URC_MintExpansion  x  URC_VestaForgeUplift
                                       (elite, on the way in)  (uplift, on the way out)
```

The owner's note that actual VESTA runs higher than Primal consumed — because users also sleep and
freeze — is precisely the second factor, which is why it is measured separately rather than
inferred. Divide by the number of epochs for a per-day figure.

## 7. Backfill — ANSWERED: none needed, and here is the proof

The owner's belief was right, and the reason is worth keeping because it is a property of the
original design rather than luck.

**`DOM|Epoch` stores `drps`, `rps-after`, `g` — and no per-account term at all.** Its own `@doc`
said so before this change: *"`<g>` is the lane-level, TIER-FREE dominance scalar in force for
that inject; a user's own threshold is `g x (10-tier)/10`, **the tier term having factored
out**."* And `UC_BelowFromEpochs` takes that term as a **parameter**, supplied at settle by the
caller.

So changing `m_u` from `(10−tier)/10` to `DEB` **changes no stored row's meaning**. Every
`DOM|Epoch` row already written stays exactly correct; it is simply multiplied by a different
number when the user settles. That is what factoring the per-account term out buys, and it is why
this change costs one `create-table` instead of a migration.

Both new tables are **new**, so there are no rows to repair:

| table | module | first write |
|---|---|---|
| `DOM|T|Mint` | `AQP-DOM` | the first dominance collect on a lane token |
| `VestaForge|Ledger` | `DSP` | the first forge through any of the four doors |

Both readers use `with-default-read`, so a row that does not exist reads as zeroes. **This is
exactly what a new FIELD on an existing schema could not have offered** — `with-default-read`
defaults an absent ROW, never an absent FIELD — which is the reason each counter is a second
table rather than a column added to `DOM|Epoch` / `VestaForge|Config`.

**The one thing that WOULD have been expensive, and was not touched:** if `g`'s own derivation
had changed at inject, every pre-existing row would now be misread. `UCv_DominanceBaseThreshold`
and `UC_DominanceScalar` are byte-identical.

**The five live Primal lanes need nothing done to them.** They are armed, `DOMINANCE_SPLIT`, with
RVESTA below and CVESTA above, and their epoch counters are still 0 — no inject has opened an
epoch, because VestaMinter has not started. The first inject writes the first row under the new
rules and there is no history written under the old ones.

## 8. Retracted proposals — do not re-derive

### 8.1 "the multiplier scales only the Raw leg"
Wrong, and it was mine. It inverted every conclusion: under it the owner's escalating ladder looked
Sybil-broken (best strategy N=10–11, a 2x gain from splitting) and a flat 10k ladder looked like the
fix. **The multiplier scales the whole collection.** Once corrected, the escalating ladder was fine
and the flat-ladder recommendation was withdrawn.

### 8.2 "flat ladder, every 10k = +1x"
Artefact of 8.1. Also inflationary: 11.2x emission on SilverStoaLpFarm at the owner's position.

### 8.3 the original escalating step ladder (10k/30k/60k/100k/150k, +1x each)
Sound on Sybil grounds once 8.1 was corrected, but gives 5.0x at the owner's holding with no
provable ceiling, and ~4.7x farm emission. Superseded by the log form for the §3.1 bound.

### 8.4 "retire DEB from the DP, use M for both"
Tested. Break-even Condensed value went *up* (43.7% → 46.1%). No improvement; DEB stays on the DP.

### 8.5 "a floor below the normal dominance point"
Owner rejected: *"Someone holding no Deb and no elite auryn works with the normal dominance
point."* Also fails §3.3 — a floor is a per-account gift that N accounts multiply.

### 8.6 "zero raw when no elite AURYN"
Owner rejected: *"Anyone must be able to collect raw with what they stake."* `M(0) = 1` is
therefore mandatory, which is exactly what makes §3.3 unclosable.

### 8.7 a geometric multiplier ladder with a single ratio
Retracted during the conversation: the real major entry points jump 2 → 105 AURYN (52x), so no
single ratio fits.

---

## 9. Corrections to existing figures

- **The owner's DEB is 4.50, not 4.71.** 116,641 EA is ET index 48 (bracket 116,600) → tier **7.6**,
  DEB 4.50. 4.71 requires 166,600 (tier 7.7). Quoted as 4.71 in conversation and in at least one
  draft.
- **The tier mapping** is ET index `i` → major `1 + floor((i-1)/7)`, minor `((i-1) mod 7) + 1`
  (`09_U_ATS.pact`, `UDC_Elite`). Index 0 is tiers 0.0/0.1.
- `HANDOFF-vesta-dominance-lane.md` and the public Emissions page both describe the
  `(10 - tier)/10` factor and must be rewritten — §2.2 inverts it.

---

## 10. Implementation record — 2026-12-02

Four modules, one interface cascade, one deploy round. **No manual step, no backfill, no
schema repair** (§7).

| file | what changed |
|---|---|
| `03b_DOM.pact` | `AcquisitionDominanceV1 → V2`. `UC_DominanceTierFactor` **deleted**; `UC_DominanceDebFactor` + `UC_EliteMultiplier` added. `URC_UserTierFactor` **renamed** `URC_UserDominanceFactor`; `URC_UserEliteMultiplier` and `URC_EliteBearer` added. `DOM|Mint` schema + `DOM|T|Mint` + 5 readers + `WI_Mint` + `XE_BumpMint` + `DOM|XE>BUMP-MINT`. `UC_BelowFromEpochs`/`URHC_BelowShare` parameter `tier-factor → dom-factor`. |
| `04_RPS.pact` | modref V2; `XI_1|DominanceSplitPay` scales both legs by `M` and calls `XE_BumpMint`; `URHC_BelowShareOfPayout` feeds the new factor. |
| `04b_RPSC.pact` | modref V2; `URC_LiveClaimableSplit` returns **six** fields (`total`, `multiplier`, `raw-base`, `condensed-base`, `raw`, `condensed`) instead of three. |
| `03_DSP+.pact` | `DispenserV10 → V11`; `VestaForge|LedgerSchema` + `VestaForge|Ledger` + 6 readers + 3 derived + `WI_VestaForgeLedger`; each of the four doors gained a numbered step 5. |

### The rename was deliberate, and matters more than it looks

`URC_UserTierFactor` **no longer reads a tier at all**. Keeping the name over a different quantity
is how a caller goes on believing it is passing the thing it used to pass — the signature is
`(user-id) → decimal` either way, so nothing would have failed. Two call sites updated
(`04_RPS.pact`, `04b_RPSC.pact`).

### Two different elite-AURYN numbers feed one formula

Restated here because it is the single defect this change was most likely to ship:

- **DEB** (the Dominance Point factor) derives from `ELITE::URC_EliteAurynzSupply`, which sums
  **six** buckets — native, frozen, reservation, vesting, sleeping, hibernation.
- **`M`** (the capacity multiplier) reads `DPTF::UR_AccountSupply` on the elite AURYN id —
  **native only**, per the owner.

So frozen elite AURYN buys **status** (a wider point) and **no capacity** (no multiplier). A TITAN
whose whole holding is frozen has the same multiplier as a NOVICE with nothing. Reading the
six-bucket figure for `M` would not error; it would silently count frozen elite AURYN twice.

### The DEB floor is 1.0 because DALOS says so — CORRECTED after review

This section first claimed *"an account never Elite-fixed reads 0.0 there"*. **It does not.**
`DALOS::UR_Elite` defaults an absent row to `DALOS|PLEB`, whose `deb` is **1.0**
(`01_DALOS.pact:795`), so an untouched account already reads the floor.

The true fact is stronger: `deb < 1.0` is how DALOS encodes *"this account does not exist"* — the
only 0.0 is the `DALOS|VOID` sentinel, and `UEV_EnforceAccountExists` **is** the test
`deb >= 1.0`. So the clamp is **defence in depth** whose *value* is forced by DALOS's own
convention, and it is kept because a factor below 1.0 would make `min(base, g × m)` shrink rather
than grow — the inverted sign this change exists to remove. Pinned by `<<DOM-5>>`/`<<DOM-6>>`.

The cap (`CT_DOM_DEB_MAX = 4.71`) is pinned **to the ladder it came from** by `<<DOM-DEB-CAP>>`:
extending `U|CT::CT_DEB` without raising it would silently truncate the new brackets, and nothing
else in the tree can see that.

### Assertions added

| suite | what it pins |
|---|---|
| `[6.2.19]_AQP-DOMINANCE.repl` | `DOM-3..6c` the DEB factor and both clamps; `DOM-DEB-CAP`; `DOM-EM-0..11` every band edge the owner specified (10k→1.5, 30k→2.0, 70k→2.5, 150k→3.0, 310k→3.5, 630k→4.0, 1270k→4.5), the fractional floor, monotonicity, and `DOM-EM-CEIL` = 4.364785 at 1,051,213; `DOM-22/23/23b` the flipped direction |
| `modules/AQP-DOMINANCE-E2E.repl` | `DE2E-13/13b` conservation restated; `DE2E-17/17b/17c` the multiplier is applied and **Raw exceeds the nominal total**; `DE2E-24..29` the mint ledger closes; **`DE2E-40..47` a GENUINE two-leg split** |
| `modules/VESTA-FORGE.repl` | `VF-56..65` all six forge counters individually, the two derived totals, and this run's uplift of 1.176052x |

### One test had to be re-staged, and the reason IS the mechanic

`<<DE2E-17>>` used to assert that both halves of ANHD's split were non-zero, and it passed — under
the old factor his tier-7 holding gave him a Dominance Point of `g × 0.3 = 12.675` against a base
score of 60, so he was **dominant**. Under DEB 4.29 his point is `g × 4.29 = 181.25` and the whole
vault's base score is 100: **he cannot be dominant there at any share**, which is correct and is
the owner's own OuroLpFarm case.

Small pools have very large thresholds (42.25% at V=100), so `threshold × DEB` can exceed 100% of
the pool — and then nobody is dominant and everybody collects Raw. **That is not an error**; it is
the documented meaning of "no dominance point", reached by arithmetic instead of by a sentinel. I
deliberately did **not** add the 90% clamp discussed in conversation: it would be a knob whose only
effect is to make the largest holder in a tiny pool collect some Condensed, and un-clamped the
degenerate case is already the right answer.

So genuine two-leg coverage moved to a new `TX-DE2E-05`, driven by **EMMA**, who holds no elite
AURYN: DEB 1.0, M 1.0, point `= g` itself. She stakes 60 more to reach 100 of 160 — the threshold
*falls* as the vault grows (38.35% at 160), so the gap opens from both directions — and lands at
`g = 61.34` against a base of 100, splitting 22.27 Raw / 7.73 Condensed. Because her `M` is exactly
1.0 that transaction is also the regression pin for **"the multiplier does not disturb an account
that has none"**, which no assertion on ANHD can reach.

### Still open

- **§5's sampling vector.** `M` is read at collect, so a long unsettled window is scaled at the
  multiplier held *then*. Mitigation would be a latched `min(m_at_last_settle, m_now)` on
  `FVT|T|RPS|User`, which already carries `below-share` and `last-epoch`. **Needs an owner
  decision**; not shipped.
- **`DEFECT-LEDGER §8.60`** — the base-score-vs-WSTOA unit mismatch on class-0 farms. Independent
  of this change and still OPEN. It is why the UI's dominance rail deliberately disagrees with what
  a farm collect pays.
- **The published 4.56% figure is now wrong, not stale.** It was `15.206151 × 0.3`. The gitbook
  page and `HANDOFF-vesta-dominance-lane.md` are the emission agent's to correct; `<<DOM-2>>` was
  restated as the arithmetic identity so the external check on the *curve* survives without
  asserting a factor the module no longer has.

---

## 11. The sweep-dust ruling — found by review, fixed in the same round

Owner ruling, 2026-12-02, after an adversarial review of the round's own diff:

> *"the last claimant sweep dust always has to be claimed as the below token, not the above
> token. so this needs to be fixed."*

`URC_CollectClaimableRewards` pays a **last claimant** the whole lane remainder, which exceeds
their own accrual by accumulated floor dust. `XI_1|DominanceSplitPay` derived ABOVE as
`payout − below`, so that dust became **Condensed** even for a staker entirely beneath their
Dominance Point — and Condensed reaches only Blessed at 1:1 where Raw reaches Frozen at up to
2.25×. **It shipped in V52**; no Primal lane has opened an epoch, so no collect has taken the
branch.

**The fix inverts which leg is derived.** ABOVE becomes the collector's own above-dominance
share, read off `own` rather than `payout`; BELOW is the remainder and absorbs the dust by
construction. Clamped so `raw-base` cannot go negative. Off a sweep `payout = own` and it reduces
bit for bit to the previous form — every pre-existing assertion stayed green.

`own` comes from a new **module-only** `RPS::URC_UserOwnClaimable`, which
`URC_CollectClaimableRewards` now also uses, so there is exactly one derivation. Module-only
because `AcquisitionRewardPerShareV15` is live and an interface cannot be changed; the interface
block stayed byte-identical and its `LIVE_INTERFACES` md5 pin still matches.

**The fixture had to be built, and that is the whole story of why this survived.** The suite ran
green over four injects with `dust = 0` throughout, because the divisor was `160 = 2⁵ × 5` and
every amount divides exactly in decimal. One extra staked unit makes it `161 = 7 × 23`, `10/161`
repeats, and a real `1e-24` remainder appears. Mutation-tested: `<<DE2E-53/54/55>>` go red on the
pre-ruling form (`above +2e-24`), green on the fix (`above +0.0`), while the three preconditions
stay green in both.

**And the reason no assertion reached it is worth more than the fix.** Every check on this path
compared the minted pair against `URC_LiveClaimableSplit` — whose total comes from
`URC_LiveClaimable`, which has **no sweep branch either**. Both sides of the cross-check were
derived from the same narrower quantity, so they agreed and were both wrong.
`URC_LiveClaimable`'s `@doc` already called itself *"a UI hint, not a promise"* for exactly that
under-estimate; nothing re-examined its standing when the split turned an amount into a
denomination. `DEFECT-LEDGER` §8.62.
