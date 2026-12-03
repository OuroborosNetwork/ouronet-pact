<!-- purpose: HANDOFF to the emission/website agent. The Dominance Point algorithm changed on
chain (PureV55/V56/V57); this states the live rules, the figures, and exactly which published
claims are now false. -->
# HANDOFF — the Dominance Point changed. What the pages must now say.

**For: the emission agent, who maintains the public emission/issuance pages.**
**Live as of 2026-12-03.** Shipped by `PureV55`, `PureV56`, `PureV57`, all sealed against
mainnet. Design record: `OuronetInformational/SPEC-vesta-elite-capacity.md`.

---

## 0. The one-paragraph version

A collect no longer splits by elite TIER. It splits at a **Dominance Point** that your **DEB**
*widens* (it used to be *narrowed* by tier — the direction is reversed), capped at **800‰ of the
pool**. Separately and additively, the **amount of native elite AURYN** you hold multiplies **the
whole collection** through a logarithmic ladder. Two different quantities, two different jobs;
most of the wrong explanations come from merging them.

---

## 1. WHAT IS NOW FALSE — delete or rewrite on sight

| published claim | status |
|---|---|
| "a higher elite tier lowers your dominance point" | **FALSE, and backwards.** The old `m_u = (10 − major)/10` is GONE. DEB now *raises* it. |
| "the tier factor" / any `(10 − tier)/10` formula | **DELETED from the chain.** `UC_DominanceTierFactor` no longer exists. |
| "boosts buy yield, not dominance" | **Only true for FARMS.** Reversed for vaults 2026-12-03. |
| "raw is forged into condensed" | **FALSE.** Raw never becomes Condensed. See §4. |
| "the dominance point is uncapped" / any point above the pool | **FALSE since V56.** Hard ceiling 800‰. |
| "elite AURYN increases your raw share" | **Imprecise.** It multiplies the WHOLE collection; DEB is what moves the split. |

---

## 2. THE DOMINANCE POINT — what it is now

```
point = min( g × DEB , 0.8 × V )
```

- **`V`** — what the pool is worth. **FARM:** a sum of wrapped-STOA values. **VAULT:** score.
- **`g`** — the account-free scalar, computed once per inject and **stored**, never recomputed
  at collect (so editing a ladder cannot re-price epochs nobody has settled yet):
  ```
  sf = 1 + V/1,000,000
  sl = 2 + 5/sf
  sn = 25 + 75/sf
  Base.Threshold% = sn / log(sl, V)        g = Base.Threshold%/100 × V
  ```
- **`DEB`** — the viewer's Demiourgos Elite Bonus, **clamped [1.00, 4.71]**. It *multiplies* the
  point. A bigger holding stays below its own point longer and keeps more of each collect as Raw.
- **`0.8 × V`** — `CT_DOM_MAX_SHARE`. **Owner ruling 2026-12-03: "i would go for max 800 promile
  dominance point."** Without it, a point above the pool makes *every* holder "below" it, the
  lane pays only its BELOW token, and the ABOVE token would never be minted at all. The ceiling
  keeps the split a split.

**Below the point → Raw. Above it → Condensed.**

### The two bases — do not state one rule for both
- **FARM** — raw base score, converted to wrapped-STOA. *Boosts do not count.*
- **VAULT** — **pre-DEB BOOSTED**: base + boost. *Boosts DO count.* (Reversed 2026-12-03: the
  sleeping and frozen weights already sit in base, so base-vs-boosted was never the line between
  stake and reward — it was a line between two kinds of reward.)
- **Both are PRE-DEB.** Your figure and your point would both carry Elite-DEB if it were applied
  here, and the ratio would cancel it exactly.

---

## 3. THE CAPACITY MULTIPLIER — the other half, and it is not the same thing

```
M = 1 + 0.5 × log2( 1 + floor(native elite AURYN) / 10,000 )
```

**Read it as: every doubling of (holding + 10,000) adds half a multiplier.**

| native elite AURYN | M |
|---|---|
| 0 | **1.000×** |
| 10,000 | 1.500× |
| 30,000 | 2.000× |
| 70,000 | 2.500× |
| 150,000 | 3.000× |
| 630,000 | 4.000× |
| **1,051,213** — the most that can EVER exist | **≈4.365× — permanent ceiling** |

- **It multiplies the WHOLE collection**, Raw leg and Condensed leg alike. The Dominance Point
  decides *how* a collection splits; `M` decides *how much there is to split*.
- **`M(0) = 1.0` exactly.** Nobody is gated out: *"anyone must be able to collect raw with what
  they stake"* (owner).
- **NATIVE ONLY.** Frozen and sleeping elite AURYN do **not** count. (Note the asymmetry: DEB is
  derived from the *total*, six buckets. Two different numbers, two different terms.)
- **Fractions do not count** — the holding is floored to whole coins.
- **There is no step table.** The old doubling-ladder draft was replaced by this closed form.

### Emission can never run away, and this is provable
```
minted = E × Σ(share_i × M_i)   where Σ share_i = 1   ⟹   minted ≤ E × max(M)
```
`max(M)` is pinned by the maximum elite AURYN that can exist, which is pinned by OURO supply.
**VESTA emission can never exceed ~4.365× its nominal allocation.** There is no mechanism that
raises that ceiling — unlike Stoicism, where more servers raise the *rate* of supply growth.
Safe to state publicly as a hard bound.

---

## 4. RAW AND CONDENSED — the correction most worth making

They are the **two outputs of one collect**. **Neither turns into the other.** They are tickets,
not balances; forging is what spends them, and they open different doors:

```
RAW        → Native VESTA      (1:1)
RAW        → Sleeping VESTA    (× a duration multiplier)
RAW        → Frozen VESTA      (× a tier multiplier)
CONDENSED  → Blessed VESTA     (1:1)
```

That — and only that — is why "Raw has more ways out, Condensed has exactly one". That sentence
is true and was being used to explain a sequence that does not exist.

---

## 5. THE EXPANSION LEDGER — new, and it is what makes any of this auditable

`DOM|T|Mint`, one row per reward token, aggregated over every lane paying it:

| field | meaning |
|---|---|
| `base-paid` | what the lane actually funded |
| `bonus-minted` | what the multiplier added — **this is the expansion** |
| `below-minted` | Raw minted |
| `above-minted` | Condensed minted |

**`bonus / base` over a known number of epochs IS the expansion coefficient.** The row is
self-checking: `below-minted + above-minted = base-paid + bonus-minted` by construction.

Why it had to exist: a dominance-split collect **burns** the nominal lane amount and **mints**
the elite-scaled pair, so the two sides are deliberately unequal. Those are supply movements on
three different tokens, and no supply figure anywhere separates *"minted because it was earned"*
from *"minted because the collector holds elite AURYN"*. Without this row the expansion is
invisible in arrears.

---

## 6. Figures you may publish

- Nominal emission **94/day, rising to 100/day** once the fifth lane is written.
- Vault split: **UnityVault 6%, VestaMakerVault 13%, StoicismVault 20%, OuroLpFarm 27%,
  SilverStoaLpFarm 34%.**
- DEB range **[1.00, 4.71]**; ceiling **800‰**; multiplier ceiling **≈4.365×**.
- Elite AURYN: **~465,271 in existence**, **~281,341 movable**; theoretical maximum **1,051,213**.

---

## 7. Please do NOT write

- Any claim that splitting across accounts is impossible. It is **deterred, not closed** — a
  theorem, not an unfinished job: `M(0) = 1` is a per-account grant and N accounts collect N of
  them. The deterrent is spread across DEB, dispo, the forging multipliers and the 10% elite
  AURYN transfer fee. (`SPEC-vesta-elite-capacity.md` §3.3.)
- Any worked example using **DEB 4.71** for a holding of 116,641 — that is **4.50**, tier 7.6.
  4.71 needs 166,600.
- Any claim that the multiplier is "exponential". Collection is **linear** in share; Raw is
  linear to the point and then **flat**. Nothing compounds within an epoch.
