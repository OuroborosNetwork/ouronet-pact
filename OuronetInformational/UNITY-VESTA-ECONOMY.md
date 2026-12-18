# The Unity–Vesta Economy

**Status:** current as of 2026-12-04, against the live chain (StoaChain, `ouronet-ns`).
**Audience:** anyone writing about how Vesta is mined and how Unity is generated — in
particular the Unity website, which is stale on every section below.

Every figure here was read from the deployed contracts, not from a design document. Where a
number can be checked, the reader that produces it is named so it can be checked again.

---

## 0. The one-paragraph version

Vesta is not minted by a faucet and it is not a fixed drip. A daily emission is split across
five aggregators; staking in one accrues **Primal Vesta**, which is *burned* at collect and
reissued as **two** tokens — Raw and Condensed — divided at **your own dominance point**. Raw
goes through the **Forge**, where you choose a door: plain, Sleeping, Frozen or Blessed, each
paying a different uplift at a different cost in liquidity. The **Unity Vesta Vault** reads one
AQP score and pays Unity against it. So Unity generation sits at the end of a chain that starts
with an emission and passes through two places where your Elite standing changes the outcome.

---

## 1. The token chain

```
   daily emission  ──►  PVESTA (Primal)  ──► [ collect: BURNED, split at your dominance point ]
                                                 │
                        ┌────────────────────────┴────────────────────────┐
                        ▼                                                 ▼
                  RVESTA (Raw)                                    CVESTA (Condensed)
                   below the point                                  above the point
                        │                                                 │
                        │  THE FORGE                                      │ one door only
          ┌─────────────┼─────────────┐                                   ▼
          ▼             ▼             ▼                            B|VST (Blessed)
       VST native   Sleeping VST   Frozen VST                      1:1, stake-only
        1.00×        up to 1.305×   up to 2.25×                    25% transfer fee, for ever
```

**Live ids** (`DSP.UR_Vesta*Id`, read 2026-12-04):

| | |
|---|---|
| Primal | `PVESTA-U5CAW3ZhwPuD` |
| Raw | `RVESTA-U5CAW3ZhwPuD` |
| Condensed | `CVESTA-U5CAW3ZhwPuD` |
| Native | `VST-8Nh-JO8JO4F5` |

Never hard-code these. They are live readers for a reason — Blessed's real id does not even
share native Vesta's suffix.

---

## 2. Where the emission goes — five generators, fixed shares

The daily OURO/AURYN emission is injected into five aggregators. Shares are per mille and do
not move:

| share | aggregator | kind |
|---:|---|---|
| 6% | Unity Vault | vault |
| 13% | Vesta Maker Vault | vault |
| 20% | Stoicism Vault | vault |
| 27% | OuroLpFarm | farm |
| 34% | SilverStoaLpFarm | farm |

Two are **farms** (they admit LP scores from anybody) and three are **vaults** (single-purpose).
That distinction decides how your position is measured — see §4.

> **ONLY FOUR OF THE FIVE ARE RUNNING TODAY, and this table alone does not say so.** The Unity
> Vault's 6% has its OWN, LATER genesis — `VESTA-MINT|UNITY-GENESIS-BLOCK` in
> `2_CITIZEN/Stage_Z/03_DSP+.pact:3601`, set to **1,000,000**, the same height Unity emission
> begins at. Below it the day's emission row carries **four legs, not five**, and the daily mint
> is **94 PVESTA, not 100** (13 + 20 + 27 + 34). The gate is live at :3911,
> `(unity-active:bool (>= bh VESTA-MINT|UNITY-GENESIS-BLOCK))`.
>
> Added 2026-12-13 after a writer working from this section alone stated the current daily mint
> as 100. The shares above are correct and were never the problem; what was missing is that one
> of them has not started. Note also that VestaMinter's own floor is a SEPARATE constant
> (`VESTA-MINT|GENESIS-BLOCK` = 800,000) — there are two genesis blocks here and conflating them
> gets both wrong.

> **Live, 2026-12-04:** `URC_OuroEmissionLastMinted = 1`. Day 1 has minted. The emission was
> stuck before `Deploy/PureV62` because the mint derived its target vault ids with an id
> *generator* rather than resolving them; it now carries the five real ids.

---

## 3. Collecting: the Primal burn and the dominance split

A Vesta lane does not pay you Primal Vesta. At collect it **burns** the Primal you accrued and
mints two different tokens, divided at a threshold called your **dominance point**:

```
   the first  <your point>  of your figure  →  RAW        (goes to the Forge)
   everything above it                      →  CONDENSED  (one door: Blessed)
```

Raw is the useful side. Condensed has exactly one exit and it is permanent. So **a higher
dominance point is strictly better** — it means more of what you collect arrives as Raw.

### What the point is measured against

This is the part most often got wrong, and the three quantities are genuinely different:

| | |
|---|---|
| **the measure** — your position, and the pool total | **BASE** score. No boost, no DEB. On a farm it is converted to a WSTOA-equivalent of your staked LP. |
| **the threshold** — your point | `base point × your DEB`, DEB clamped to `[1.0, 4.71]` |
| **the payout scale** | `× M`, the elite-capacity multiplier, applied to **both** legs *after* the split |

So **DEB does not change what you are measured in — it widens your Raw band.** And `M` is a
*different* elite figure that scales the whole collection.

A worked example straight off a live screen: base point `43,385.561992 × DEB 4.50 =
195,235.028964`, which against that farm's total of `424,120.568455` is the `460.33‰` the bar
prints.

### The two elite multipliers are NOT the same number

| | from | does |
|---|---|---|
| **DEB** | total Elite AURYN — vested **and** non-vested | widens the dominance point (1.00 → 4.71) |
| **M** (elite capacity) | **native** Elite AURYN only — frozen and sleeping EA do **not** count | `M = 1 + 0.5 × log₂(1 + floor(EA)/10,000)`, scales the whole collection |

`M(0) = 1.0` exactly, so nobody is ever gated out of Raw by it.

---

## 4. Farms vs vaults — the same point, two bases

| | the figure your point is compared against |
|---|---|
| **farm** (OuroLpFarm, SilverStoaLpFarm) | your raw **base** over the member's total base, × what that member is worth to the farm — i.e. the **WSTOA-equivalent worth of your staked LP** |
| **vault** (Unity, Vesta Maker, Stoicism) | your **pre-DEB boosted** score (base + boost) |

The farm conversion is `staked LP × (pool STOA value / LP supply)`. Measured 2026-12-04:
OuroLpFarm totals **5,104,688** and SilverStoaLpFarm **424,120** WSTOA-equivalent.

A **registered triplet counts as ONE member**, not three: the hub rung carries the whole base
and the two satellites are 0, so the sum is the single underlying LP position.

---

## 5. The Forge — four doors out of Raw

Raw Vesta is not spendable. It goes through the Forge, and the door you pick is a **price, not a
bonus**: forging 100 Raw into 130 Sleeping locks all 130 away; it does not put 130 liquid Vesta
into circulation.

| door | input | output | uplift | reversible? |
|---|---|---|---|---|
| **Native** | Raw | `VST` | 1.00× | liquid |
| **Sleeping** | Raw | sleeping `VST` (a dated claim per nonce) | up to **1.305×** at 25 years | matures |
| **Frozen** | Raw | frozen `VST` | up to **2.25×** | **never** |
| **Blessed** | Condensed | `B|VST` | 1:1, stake-only | **never**, and a permanent 25% transfer fee |

Live ladder values (`AQP-DOM.UCv_SleepingMultiplier`, read 2026-12-04):

```
 1 year  1.011978141345759135      10 years 1.051597803520000000
 5 years 1.023774474086979700      25 years 1.305244862652117320
```

**Both doors are Elite-gated, and the gate is a door, not a discount:**

- **Frozen does not exist below Elite tier 3.** It is not "a 1.0× freeze" — there is no door.
  `UCv_FrozenMultiplier` at minor 7: tier 3.7 → **1.55×**, 5.7 → **1.90×**, 7.7 → **2.25×**.
- **Sleeping years are capped by tier.** `UC_MaxSleepYears` at minor 7: tier 1.7 → **0 years**
  (no door at all), 4.7 → **14**, 7.7 → **25**.

> **Live, 2026-12-04:** `URC_VestaForgeUplift = 1.0` — the forge-wide expansion answers 1.0
> before the first forge. Treat that as *"nothing forged yet"*, never as a measurement.

---

## 6. The Elite ladder, end to end

Your Elite tier is read from your **total** Elite AURYN (vested and non-vested) against 50 fixed
brackets. Chain-verified, 2026-12-04:

| Elite AURYN | tier | DEB | index | DSA fee floor |
|---:|:---:|---:|---:|---:|
| 0 | 0.0 | 1.00 | 0 | 50 pm (5.0%) |
| 1 | 1.1 | 1.01 | 1 | 49 pm |
| 100 | 1.7 | 1.07 | 7 | 43 pm |
| 600 | 2.7 | 1.21 | 14 | 36 pm |
| 6,600 | 4.7 | 1.77 | 28 | 22 pm |
| 66,600 | 6.7 | 3.24 | 42 | 8 pm |
| 166,600 | 7.7 | 4.71 | 49 | 1 pm (0.1%) |

The thresholds are steep and uneven by design: index 7→8 costs **5** AURYN; 48→49 costs
**50,000**.

One ladder, four separate consequences — worth stating because they are easy to conflate:

1. **DEB** widens your dominance point (more Raw).
2. **DEB** also decides your share *inside* any pool or agency you stake in.
3. **Elite tier** unlocks the Frozen door (tier ≥ 3) and your Sleeping year cap.
4. **Elite tier** sets the floor on the fee a DSA operator may charge — and, while the oracle is
   off, the size of the book they may take.

And **native** Elite AURYN separately drives `M`, which scales the whole collection.

---

## 7. Where Unity comes in

The **Unity Vesta Vault** (`stoa-ns.UNITY`) is linked to exactly one AQP score — currently
`UnifiedMiningIndex-yyjX6W3vjtLJ`, employed by `VestaPool`. Staking into that pool writes your
score row, and the **same** write mirrors your weight into the vault:

```
stake / unstake / drain / re-rate / deb refresh
        └─► WW_UserScore  ──  one writer  ──►  XB_UVV|Sync(account, new DEB weight)
```

Three properties that follow, and all three are enforced rather than hoped for:

- **The mirror is DEB, not base.** Your share of Unity matches your share of pool rewards,
  including whatever boost the score owner configured.
- **It is ABSOLUTE, not a delta.** A missed push is self-correcting on the next one.
- **The invariant is an equality:** `UR_UVV|VaultScore` **equals** the score's `total-deb-score`,
  always. It starts equal because a score cannot be made critical unless both sides are zero.

**Staking for somebody else credits THEM.** AQP separates the owner (whose tokens are spent and
to whom custody returns) from the beneficiary (who earns the score), and the vault follows the
beneficiary. Proved by `REPL/modules/UNITY-LINK.repl` `<<UL-27a>>`–`<<UL-27j>>`, which also
assert the owner's weight does **not** move.

> **Live, 2026-12-04:** the link is active (`UR_UVV|IzScoreCritical` true) and the vault reads
> **0**, because `UnifiedMiningIndex` has nothing staked in it yet. Vault score and score deb
> total are both zero — the invariant holds, with no population behind it.

---

## 8. What the website currently gets wrong

Checked against the live site, 2026-12-04. Each of these is a *factual* staleness, not a wording
preference:

1. **The Vesta split is not current.** Any description of a single Vesta payout is wrong: a
   collect burns Primal and mints **two** tokens at your dominance point.
2. **The dominance point is missing entirely**, and with it the whole reason Elite standing
   matters to a miner.
3. **The two elite multipliers are conflated.** DEB (total EA, widens the point) and M (native
   EA only, scales the payout) are different numbers from different balances.
4. **The Forge's four doors and their Elite gates are absent.** "Frozen does not exist below
   tier 3" is a hard gate, not a reduced rate.
5. **Uplift is described as a bonus.** It is a price — the uplift is locked, not liquid.
6. **The five-way emission split** (6/13/20/27/34) is not stated anywhere.

---

## 9. Readers, for anyone checking a number

| figure | reader |
|---|---|
| the four Vesta ids | `DSP.UR_Vesta{Primal,Raw,Condensed,Native}Id` |
| forge-wide uplift | `DSP.URC_VestaForgeUplift` (1.0 = nothing forged yet) |
| your sleeping output | `DSP.URCv_VestaSleepingOutput(account, amount, years)` |
| your frozen output | `DSP.URCv_VestaFrozenOutput(account, amount)` — **throws** below tier 3 |
| your sleep-year cap | `DSP.URC_VestaMaxSleepYears(account)` — 0 means no door |
| the ladders | `AQP-DOM.UCv_SleepingMultiplier(y)`, `UCv_FrozenMultiplier(maj,min)`, `UC_MaxSleepYears(maj,min)` |
| DEB (widens the point) | `AQP-DOM.URC_UserDominanceFactor(account)` |
| M (scales the payout) | `AQP-DOM.URC_UserEliteMultiplier(account)` |
| mint expansion | `AQP-DOM.URC_MintExpansion(primal-id)` — **2.741875** live |
| farm WSTOA total | `RPS.URC_FarmInjectDenominatorFresh(fvt-id)` |
| Unity vault total | `stoa-ns.UNITY.UR_UVV|VaultScore` |
| one participant's Unity weight | `stoa-ns.UNITY.UR_UVV|UserScore(account)` |

**A `-1` dominance point means NO point exists** (`CT_DOM_NO_POINT`) and the whole collection is
Raw. Do not render it as a threshold of −1.
