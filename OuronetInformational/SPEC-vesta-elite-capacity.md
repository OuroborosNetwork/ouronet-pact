<!-- purpose: SETTLED AND IMPLEMENTED. The elite-AURYN mining-capacity design for the Primal
VESTA reward lane: DEB widens a user's Dominance Point (replacing the inverted (10-tier)/10 tier
factor), native elite AURYN multiplies the whole collection through a logarithmic capacity
ladder, and two new ledgers make the resulting VESTA expansion measurable. Read it before
changing any coefficient in 03b_DOM.pact -- Sec8 records seven proposals that were measured and
discarded, and Sec3.3 the Sybil theorem that says why splitting cannot be closed inside one
formula. -->
# SPEC — Elite AURYN mining capacity, the Dominance Point, and the Primal VESTA ledger

> **STATUS: LIVE ON CHAIN.** Implemented 2026-12-02, REPL-green, and SHIPPED -- `PureV55`
> (the elite-capacity rewrite) and `PureV56` (the 800permille ceiling and the two bases), both
> sealed against mainnet 2026-12-03 via `_liveinterfaces.py --seal`. This line read "AWAITING
> DEPLOY" until then.
>
> **WHERE EACH PART LIVES**, so nobody has to take this file's word for it:
>
> | design section | implementation |
> |---|---|
> | 2.2 DEB replaces the tier factor | `URC_UserDebFactor` -- renamed from `URC_UserTierFactor` 2026-12-02, reads `DALOS::UR_Elite-DEB` |
> | 2.3 the capacity multiplier | `UC_EliteMultiplier` / `URC_UserEliteMultiplier`, `03b_DOM.pact:636` |
> | 4 the collect-time top-up | `XE_BumpMint`, called from `04_RPS.pact:4768`; priced at `04b_RPSC.pact:744` |
> | 6 the Primal VESTA ledger | `DOM|T|Mint`, `03b_DOM.pact:467` |
>
> **THE LEDGER SHIPPED BETTER THAN SECTION 6 SPECIFIED** -- four counters, not five, and
> SELF-CHECKING: `below-minted + above-minted = base-paid + bonus-minted` by construction, so a
> row that does not balance is a defect rather than a figure nobody can audit. `bonus/base` over
> a known number of epochs is the expansion coefficient directly. Section 6 is left as written
> because the difference is instructive. Owner decisions of 2026-12-02, reached over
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

> **KNOWN VECTOR, QUANTIFIED 2026-12-03, STILL AN OWNER DECISION.** Sampling at collect means
> an account can hold elite AURYN for ONE BLOCK and have a long accrued window scaled by it.
> `RPS.XE_BumpMint`'s own `@doc` records the trade and points back at this section, so it is a
> deliberate cost rather than an oversight: *"Storing a per-account multiplier per epoch would
> scale the lane with its users -- the one thing this design exists not to do."*
>
> **THE SHAPE OF IT: the gain grows without bound with window length, the cost is fixed.** So
> for a long enough deferral the attack always pays; the only question is whether that window is
> reachable. Measured against the owner's real SilverStoaLpFarm position (92.33% of a 34/day
> lane, 31.39 Primal VESTA/day accrual, M = 2.831 at 116,641 native elite AURYN):
>
> - gain = `(M - 1) x accrual` = **1.8313 x accrual**
> - round-trip cost of borrowing the stack = 19% of it (10% in, 10% out), less the 25.1% of the
>   index burn the holder recaptures = **~50,416 OURO-equivalent**
>
> | 1 Primal VESTA worth | deferral needed to break even |
> |---|---|
> | 0.5 OURO | 1,754 days |
> | 1 OURO | 877 days |
> | 10 OURO | 88 days |
> | 50 OURO | 18 days |
> | 100 OURO | 9 days |
>
> **So the economics ARE the defence today, and they stop being one if VESTA appreciates
> against OURO.** That is the decision: it is a bet on a price ratio, not a closed hole.
>
> **TWO FIXES ARE RULED OUT, for reasons that will look like oversights later if not written
> down.** A min-over-window needs per-user-per-epoch storage, which is the asymptotic property
> the whole design is built to avoid. A low-water mark on the balance needs DPTF to tell AQP-DOM
> when elite AURYN moves, and **deploy order forbids it** -- DPTF is Stage 1 and loads before
> Stage 2, so it cannot call into AQP-DOM at all. `DPTF|BalanceSchema` carries no timestamp
> either (`balance`, `frozen`, four role flags, two select keys), so there is nothing free to
> read; adding one is a new column on the hottest table in the system, which is the exact shape
> that froze chain 0 for ~16h on 2026-11-09.
>
> **ONE CHEAP LEVER DOES EXIST, and it is cheap because the data is already there.** `last-epoch`
> is stored per user per lane -- it is where the dominance replay window starts (`04_RPS.pact`
> `UR_...LastEpoch`) -- so **the contract already knows how long an unsettled window is**, with
> no new table, no new column and no cross-stage call. Capping how many epochs of accrual `M`
> may scale would bound the gain at K days regardless of deferral, which makes the fixed cost
> always exceed it for a suitable K.
>
> **ITS HONEST COST: it penalises the patient holder, who is the person the multiplier exists to
> reward.** Somebody who holds elite AURYN continuously and collects once a year would be capped
> exactly like the borrower, and the contract cannot tell them apart -- distinguishing them is
> precisely the per-user history that is ruled out above. Any K is a statement about how often
> collecting is expected to be worth the gas.
>
> **NOT IMPLEMENTED. Needs an owner ruling on K, or on accepting the price bet.**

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

> **QUEUED FOR THE NEXT ROUND THAT TOUCHES `03b_DOM.pact` — a comment, not a defect.**
> `URC_ScoreEntityUserBaseWeight`'s `@doc` still states the 2026-11-30 ruling as if it were
> general: *"payment is measured on DEB, dominance on RAW, so boosts buy yield but not
> dominance."* Since PureV56 that is the **FARM** half only; a vault's figure is pre-DEB BOOSTED
> and comes from the `...BoostedWeight` twin. The function is correct and nothing calls it
> wrongly — only its doc over-reaches.
>
> **Deliberately NOT shipped on its own.** Editing a comment changes the module's bytes, which
> puts `1_SOVEREIGN` out of parity with the chain and drags the whole generated chain behind it
> (deploy bundle, Audit Book, the `contract lines` prose figure). That is a real round's churn
> for a sentence. The repo already treats this exact case as tracked backlog — `_liveinterfaces`
> reports it as *"comment-only drift … signatures match"* — so it rides the next round that has
> a reason of its own to redeploy AQP-DOM.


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

---

## 12. The CEILING, and the three bases — 2026-12-03, `Deploy/PureV56`

Everything above describes the point as `g × m_u` with no upper bound. **That was wrong in three
ways, all in the same place, and none of them in a formula.**

### 12.1 Why all three survived every test

Every quantity in this subsystem is a `decimal`. A staked-STOA worth, a base score, a pre-DEB
boosted score and a DEB score are the **same type** and silently interchangeable. Each ladder is
pinned against its published figures and each was **right**:

- `UCv_DominanceBaseThreshold` — pinned against both published figures (15.21 and 4.56). Correct.
- `UC_DominanceDebFactor` — pinned against the full 50-bracket `CT_DEB` ladder. Correct.

The quantity that was wrong was **the product, as a share of the pool** — and it **was not a named
value anywhere in the code**, so there was nothing for an assertion to attach to. It became visible
only when the UI gave it a name and a unit and put it on a screen next to 1000‰.

**This is the generalisable finding of the whole subsystem: the defect lives in the join.** §8.60
reached it from the other end — two correct quantities, compared in different units.

### 12.2 The ceiling — 800‰

> **OWNER RULING, 2026-12-03:** *"i would go for max 800 promile dominance point."*

```pact
CT_DOM_MAX_SHARE = 0.8
point_e = min(g_e × m_u, cap_e)        cap_e = CT_DOM_MAX_SHARE × V_e
```

**It is a share of `V`, not of the holder's figure, and that is the only version that bites.**
`min(figure, point)` already clamps at `V` because no figure can exceed it, so capping the point at
`V` would change nothing at all. `0.8 × V` sits **below the figure of anyone holding more than 80%
of the pool**, and those are precisely the holders the split exists to push into ABOVE.

The corollary — pinned by `<<DOM-CAP-13>>` — is that **a holder under the ceiling is bit-identical
with and without it**. The ceiling bounds the *point*; it is not a tax on ordinary stakers.

**The ladder alone exceeds 800‰ at the bottom, with no DEB at all.** `pct = sn / log_sl(V)` and
`log_sl(V)` collapses towards 1 as `V` approaches the base:

| `V` | published threshold | `g` | ceiling | clipped? |
|---:|---:|---:|---:|---|
| 10 | **84.508859%** | 8.450885 | 8.0 | **yes** |
| 100 | 42.250182% | 42.250182 | 80.0 | no |
| 10,000 | 20.894078% | 2,089.41 | 8,000 | no |
| 100,000 | 15.206151% | 15,206.15 | 80,000 | no |
| 452,095,562 | 0.882208% | 3,988,423 | 361,676,450 | no |

So the curve is **not self-limiting**, which is the thing it most looks like it ought to be
(`<<DOM-CAP-06/07/08>>`). And the measured case needed no such edge: Stoicism's base point is
~241‰ and a top-of-ladder DEB of 4.71 lifts it to **1,134.85‰** — an ordinary account on an
ordinary vault.

### 12.3 Stored, not recomputed — and `V` is what crosses the module boundary

`cap` is a **new column on `DOM|Epoch`**, written at inject beside `g`.

**Why stored:** both are functions of `V` through ladders that live in code. Recomputing at settle
would let an edit to `UCv_DominanceBaseThreshold` or to `CT_DOM_MAX_SHARE` **re-price epochs a
staker has not yet settled** — history they are owed against.

**Why `V` and not `g` is what RPS sends:** `RPS::XI_DomRecord` is declared on
`AcquisitionRewardPerShareV15`, which is **live**, so its parameter list is **frozen at seven** and
could not carry a second derivative. Sending the primitive and deriving both inside
`AQP-DOM::XE_WriteEpoch` shipped the ceiling **without bumping V15** and cascading through AQP-FVT
(86 references), AQP-EVCT, TS02-C3 and two AppReads. It also means the two columns come off the
**same `V` in one call**, which is the only arrangement in which they cannot disagree about which
inject they describe (`<<DE2E-9g/9h>>`).

**Pact checks parameter NAMES on `implements`.** Renaming that slot to `fvt-value` was tried and
the module stopped loading: *"does not correctly implement the function XI_DomRecord from Interface
ouronet-ns.AcquisitionRewardPerShareV15"*. So **two names outlive their meanings** for as long as
V15 does, and both say so in their own `@doc`:

| name | now returns / carries |
|---|---|
| `RPS::XI_DomScalar` | **`V`, the FVT value** — not the scalar `g` |
| `RPS::XI_DomRecord`'s `g` parameter | **`V`** |

### 12.4 The three bases

> **OWNER RULING, 2026-12-03:** *"for farms we leave as is, and for vaults we apply it to pre Deb
> boosted scores."*

| class | `V` (lane side) | user figure | unit |
|---|---|---|---|
| farm (0) | `URC_FarmInjectDenominatorFresh` = Σ `URC_MemberFarmWeight` | `URC_MemberFarmWeight(member) × userBase / memberBase` | **the member's own** — WSTOA for an LP member, capture units for a DSA one |
| vault / treasury (1, 2) | `URHC_SumMemberBoostedScores` | `URC_ScoreEntityUserBoostedWeight` | **pre-DEB boosted** |

`RPS::URC_UserDominanceFigure` is the **only** place that chooses, and both the collect
(`URHC_BelowShareOfPayout`) and the preview (`AQP-RPSC::URC_LiveClaimableSplit`) go through it — a
preview that picks its own basis shows a split the collect will not honour.

**The farm branch is a SHARE, not a price, and the first version was a price.** Writing it as
`base-score × per-LP STOA value` is the obvious reading of *"convert the score to WSTOA"*, it is
what this section said for several hours, and **it would have killed every collect on a delegation
farm.** A DSA member has no swpair — `UR_FVT-SEL|Swpair` answers the `|` sentinel — so a per-LP
price reads `SWP|Pairs` under key `|`:

```
No value found in table ouronet-ns.SWP_SWP|Pairs for key: |
```

`CustodiansVault-ps_bB-76OYCJ` is a class-0 farm whose **five members are all delegations**.

**The UI had already hit it, on exactly this expression, and had already written down the rule that
prevents it.** `useVestaDominance.ts`'s `barCode` comment:

> *"the bar's weights must be the SAME expression the denominator is, branch for branch, so a
> future branch added there is a visible divergence here rather than a dead screen."*

So the farm figure is `URC_MemberFarmWeight(member) × userBase / memberBase`, and
`URC_MemberFarmWeight` was **factored out of `URC_FarmInjectDenominatorFresh`** so the two are one
expression rather than two that agree today. That makes the shares a **partition of `V`** by
construction, in every split mode and for every member kind:

```
Σ over users of ( memberWeight × base_u / memberBase )  =  memberWeight
Σ over members                                          =  Σ memberWeight  =  V
```

It also fixes `SPLIT|TVL` mode for free — where a member is worth the whole swpair TVL rather than
its staked part, and a per-LP price would have made the figures sum to **less** than `V`. **The
units are the member's own**: wrapped STOA for an LP member, delegation capture units for a DSA
one, exactly as `V` mixes the two. The front end may only print the STOA glyph when `delegMembers
= 0`, which it already enforces for the same reason.

**Pre-DEB, and NOT the DEB column, for a reason that is pure arithmetic.** `total-deb-score` is
`(base + boost) × Elite-DEB`, and the user's own figure carries the **same** factor:

```
point / figure  =  (g × DEB) / (figure × DEB)  =  g / figure
```

Applying dominance to the **final** score would have **annihilated this entire specification** —
the DEB term of §2.2 would have had no effect whatsoever — while every assertion stayed green. This
is why the owner's question *"would it be different applied to base score instead of final score"*
had to be answered before the round was built and not after.

**"Pre-DEB boosted" is the sum of TWO columns, not the one called `boosted`.**
`SCR|T|Score.total-boosted-score` holds the **boost part alone** (`02_SCORE.pact`'s own comment:
*"the boost PART"*), so reading it by itself values a member at its boost and reads **0.0 for every
member with no boost link** — most of them. `URC_ScoreBoostedTotal` and
`URC_UserScoreBoostedTotal` exist so the two-column reading is written down once.

**It also fixes the additive satellite.** A satellite carries `base-score = 0.0` with a positive
`boosted-score`, so under the old base-only figure its holder's `k` was `0.0` and their **whole
accrual went to ABOVE**. The sum makes them visible.

### 12.5 `UC_BelowFromEpochs` had to be rewritten, and that is the real content

The old body could not express §12.4:

```pact
(k:decimal (/ deb-score base-score))
(* d (* k (min base-score (* g dom-factor))))
```

`base-score` was doing **two unrelated jobs** — the dominance figure inside the `min`, *and* the
denominator of the boost carrier `k`. Algebraically that equals `deb × min(1, point/figure)`
**only while the dominance figure IS the payment basis.** The whole of §8.60 is that they are not.

The share form:

```
raw = Σ over epochs of  drps_e × deb × min(1, point_e / figure)
```

The units cancel **inside** the `min`, so the function's only requirement is that `figure`, `g` and
`cap` agree **with each other** — and `deb-score`, denominated in reward tokens, is no longer
entangled with them.

**Feeding the old form a converted figure would have multiplied every farm payout by the conversion
factor** — which on the real `OuroLpFarm` is **1,250** (`<<DFARM-10b>>`: the per-LP rate is
0.0008000169 WSTOA per unit of score).
`<<DOM-CAP-14/14b>>` pin the invariance (scale figure, `g` and `cap` together by 100× ⇒ identical
Raw); `<<DOM-CAP-15>>` pins the error it replaces (a 100× figure against an unscaled point pays
**50 instead of 5,000**).

### 12.6 The legacy row, and the overloaded sentinel

`DOM|T|Epoch` has been **live since PureV52**, so `cap` is **a column newer than the table** — the
shape that froze chain 0 for ~16h on 2026-11-09. Every Primal lane reads **epoch 0** today, so no
row exists, *but the window between the probe and the deploy is open and one inject closes it*, and
an unguarded binding aborts **every collect on every dominance lane, permanently.**

`UR_Epoch` reads the row as a **bare `object`** through `try {}` and tests `contains`. A pre-V56
row reads as **uncapped**, which makes the sentinel mean two things:

| column | negative value means |
|---|---|
| `g` | **no dominance point existed** for that inject — the whole slice is Raw |
| `cap` | **no ceiling was recorded** — the point is unbounded, as it was when the row was written |

Stated at both ends because it is the kind of overload that reads as a bug. Without the `>= 0.0`
guard, `min(u, -1.0)` is `-1.0`, the epoch silently becomes a no-point one, and a legacy row pays
**all Raw** on an epoch whose threshold really did bite. It does not error — **it just stops
splitting.** `<<DOM-26b/26c/26d>>`.

**The bare `object` annotation is load-bearing**: annotating the binding with the schema makes
`try`'s own `{}` fallback fail the runtime typecheck. Caught by `<<DFARM-9>>`, the one assertion in
the tree that reads an epoch row which does not exist.

`_newcolumnsafety.py` **was not watching this schema** — the third time that registry has been
found blind to the schema about to change. `03b_DOM.pact` is now in it, pinned to the **pre-column**
interface (`V2`): an older baseline over-reports and never under-reports, while a hand-advanced one
silently stops watching.

### 12.7 The `mx-` corollary — vault dominance now reads the base score, where `mx-` lives

Because the vault figure is `base + boost`, and `mx-frozen` / `mx-sleeping` feed the **base** score
(`03_AQP.pact:2356` — `target = Σn × 1.0 + Σf × mx-frozen + Σ ledger(sleeping)`), those multipliers
are now inside the dominance figure. They were **already** there before this round; option C did
not introduce them.

> **OWNER POSITION, 2026-12-03:** *"We are already giving extra multipliers for sleeping and frozen
> tokens I don't think we should be weighting them extra again, so VestaPower should be having also
> 1,0 for both multipliers."*

**Verified, and it holds for VESTA only.** A plain `VST|C_Freeze` is strictly **1:1**:

```pact
;;1]Freezer sends dptf to VST|SC_NAME ...   (C_Transfer patron executor VST|SC_NAME dptf amount)
;;2]VST|SC_NAME mints F|dptf                (C_Mint patron VST|SC_NAME f-dptf amount)
;;3]VST|SC_Name sends F|dptf to freeze-output
```

So VESTA's up-to-2.25× uplift comes entirely from the **forge** (`DSP::C_MintFrozenVesta`), which
is Vesta's own mechanic — and `mx-frozen = 2.998` compounds on top of it.

| score | where the lock is paid | flattening to 1.0 |
|---|---|---|
| `VestaPower-yyjX6W3vjtLJ` | the **forge**, up to 2.25× *before* freezing | removes a genuine double-count ✔ |
| `StoicPower-8dDr4Cq6glCH` | **nowhere** — `VST\|C_Freeze` is 1:1 | removes the only reward for locking ✗ |
| `UnityPower-g7T0BfIwYqWN` | **nowhere** | same |

**Open decision.** Flattening Stoicism and Unity may still be what the owner wants (it makes
dominance purely about size), but it is a *different* decision and was not bundled into V56.

**And it is not a config flip.** Changing `mx-*` triggers the re-rate/backfill engine across
holders, and `PureV52/17`'s own header says to do it *before any frozen or sleeping position
exists*. `PureV52/17` already flattened `UnifiedMiningIndex-yyjX6W3vjtLJ` (**VestaMinerVault**);
`VestaPower-yyjX6W3vjtLJ` (**VestaMakerVault**, the one carrying a dominance lane) was **not** —
same block-hash suffix, different scores, which is exactly why it was missed.
