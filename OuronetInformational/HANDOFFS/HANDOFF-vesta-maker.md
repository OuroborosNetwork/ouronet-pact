# HANDOFF — VestaMaker: the Dominance Point, the two payout tokens, and the VestaForge

**For the agent building the Unity Emission page and the VestaForge page.**
Written 2026-12-01, against the `Deploy/PureV52` round. Every figure here is either a literal in
the source or a value read from the live chain on that date; none is estimated. Where a number is
chain-read it says so, because the two kinds go stale differently.

Companions, and what each is for:

| document | answers |
|---|---|
| this file | what the mechanic IS, and what a UI must show |
| `HANDOFF-vesta-dominance-lane.md` | how it was built — 44 sections of construction history |
| `Deploy/PureV52/README.md` | what gets sent, in what order, and why |
| `ARCHITECTURE/RPS-RATIONALE.md` | the RPS design notes moved out of the module |

---

## 1. The shape of the thing, in one pass

```
          Primal VESTA  (the emission carrier — nobody ever holds it)
                 |
                 |  injected into a DOMINANCE_SPLIT reward lane on an FVT
                 v
          a staker collects
                 |
      +----------+-----------+        split per user, per epoch, by the DOMINANCE POINT
      |                      |
   below the point       above the point
      |                      |
   RAW VESTA            CONDENSED VESTA
      |                      |
      |                      +---- C_MintBlessedVesta --1:1--> BLESSED VESTA   (one-way)
      |
      +---- C_MintVesta ----------1:1---------------------> VESTA  (liquid, free)
      +---- C_MintSleepingVesta --x VM(years)-------------> VESTA, asleep N years
      +---- C_MintFrozenVesta ----x FM(elite tier)--------> VESTA, frozen (one-way)
```

**Four facts that every page has to get right, and that the diagram alone does not say:**

1. **Primal VESTA is never held by anyone.** It is burned at collect time and the same total is
   minted back as Raw + Condensed. Conservation is by construction: `above = payout − below`.
2. **Raw and Condensed are not currencies, they are tickets.** Neither is an end state. Both exist
   only to be burned by the forge.
3. **Raw and Condensed are DIFFERENT DOORS, not different rates.** Condensed reaches Blessed and
   nothing else. Raw never reaches Blessed. No forge function takes a token id, so there is no
   call shape in which the two can be confused.
4. **The uplift is a price, not a bonus.** Forging 100 Raw into 130.52 Sleeping VESTA does not put
   130.52 spendable VESTA into circulation — VST escrows the whole minted amount and hands back a
   dated claim. A UI that renders Sleeping and liquid VESTA in one "balance" number is lying.

---

## 2. The Dominance Point

### 2.1 What it is

A per-user threshold **measured in score**, not in tokens. The part of your base score **below**
your Dominance Point earns **Raw**; the part **above** it earns **Condensed**.

It is computed from two independent halves, and the separation is the thing that makes the whole
mechanic affordable on chain:

```
  lane half (tier-free, one number per inject, stored)   g
  user half (pure function of the Elite tier)            m_u = (10 − major) / 10

  the user's threshold for that epoch                    g × m_u
```

Because `m_u` factors out cleanly, **one stored number per inject serves every account at every
Elite tier**. There is no ranking of users, no sort, no fan-out. The Dominance Point is **O(1) per
user** and inject stays O(1) in stakers.

### 2.2 `g` — the lane half

`AQP-DOM::UC_DominanceScalar (fvt-value, threshold-floor)`:

```
  SF  = 1 + (V / 1000) / 1000                 "Scaling Factor"
  SL  = 2 + 5  / SF                           the logarithm base
  SN  = 25 + 75 / SF                          the numerator
  Base.Threshold%  = SN / log_SL(V)
  g                = Base.Threshold% / 100 × V
```

`V` is the **FVT's value**, and what that means depends on the class:

| FVT class | V is | floor |
|---|---|---|
| **0 — farm** | the fresh staked-STOA sum (`URC_FarmInjectDenominatorFresh`) | **10,000** (`CT_DOM_FARM_FLOOR`) |
| **1/2 — vault / treasury** | the RAW total base score of every enabled score entity | **none** (owner, 2026-11-30) |

"Raw" in both senses: no boost, no DEB, no bonus.

**Verified against the publication:** V = 100,000 gives Base.Threshold = **15.206151 %** at tier 0
(published 15.21) and **4.5618453 %** at tier 7 (published 4.56).

**The no-point sentinel is `−1.0`, not `0.0`.** `CT_DOM_NO_POINT = −1.0`. Zero would make
`min(base, 0) = 0`, so the Raw portion would be 0 and *everything* would collect as Condensed —
the exact inverse of "no dominance point". When `g` is `−1.0` the whole accrual is **Raw**.

Below `CT_DOM_MIN_VALUE = 1.000001` the formula is undefined (`log_SL(V)` is 0 at V = 1). Between
that and the policy floor the formula is **self-handling**: it returns a threshold above 100 % for
V below ~7, so every user is under it and collects all Raw with no rule needing to say so.

### 2.3 `m_u` — the Elite tier half

`m_u = (10 − major) / 10`, clamped to a major of [0, 10]:

| tier | T0 | T1 | T2 | T3 | T4 | T5 | T6 | T7 |
|---|---|---|---|---|---|---|---|---|
| `m_u` | 1.0 | 0.9 | 0.8 | 0.7 | 0.6 | 0.5 | 0.4 | 0.3 |

**Higher tier ⇒ lower threshold ⇒ dominance reached sooner ⇒ LESS Raw and MORE Condensed.**

That is deliberate (owner, 2026-11-30) and a UI should say so rather than let a user discover it:
an elite holder is already a whale and already enjoys the higher Frozen multipliers, so the
low-tier user gets a **larger Raw base on weaker multipliers** and the high-tier user a **smaller
Raw base on stronger ones**. The design trades one against the other on purpose.

### 2.4 How a user's Raw share is actually computed

`AQP-DOM::UC_BelowFromEpochs`:

```
  k   = deb-score / base-score                        the boost carrier, computed ONCE
  raw = Σ over unsettled epochs e of
            drps_e × k × min( base-score , g_e × m_u )
```

**Two different weights, deliberately.** Payment is measured on **DEB** score — what the RPS index
already pays on — while dominance is measured on **BASE** score. Owner ruling: *boosts buy yield,
not dominance.* `k` carries the ratio between them.

**The replay is per-epoch and unbounded.** Each inject writes one history row per lane (vaults) or
per member (farms) carrying `{drps, rps-after, g}`. A user who has not touched the lane for N
injects replays N rows. Measured: **~1.5 gas per epoch** (262 at n=180, 530 at n=365, 1,448 at
n=1000) against an inject that already costs 428,088. A staker idle for a decade of daily injects
costs a few hundred thousand gas. An earlier draft carried a replay cap; it protected against
nothing and was removed rather than left in place unused.

**What would change that is inject FREQUENCY, not idleness.** The VESTA emission is daily by
design (~365 epochs/year). A lane run hourly is 24× the rows for the same wall-clock gap, and the
bound would have to come back.

---

## 3. Earning Raw and Condensed

### 3.1 The lane

A reward lane whose `reward-kind` is **`DOMINANCE_SPLIT`** carries two extra ids —
`below-dptf-id` (Raw) and `above-dptf-id` (Condensed) — plus an `epoch` counter.

At **collect**, `RPS::XI_1|DominanceSplitPay` does exactly this:

1. **burn** the whole `payout` of the lane token (Primal) from AQP custody;
2. **mint** `raw` of the BELOW token and transfer it to the collector;
3. **mint** `payout − raw` of the ABOVE token and transfer it to the collector.

Only the denomination changes. A user wholly on one side of their Dominance Point makes the other
amount exactly 0, and the zero legs are skipped — minting zero of a token is a write that says
nothing and still bills.

### 3.2 Where the split is remembered

`FVT|RPS|User` carries `last-epoch` and `below-share`:

- **`below-share` is the Raw share OF `pending-rewards`** — so the Condensed share is always the
  difference, and the two can never disagree about the total.
- **`last-epoch` is where the next replay window starts.** `below-share` only means "the Raw share
  banked up to `last-epoch`"; the two are written together by `WU_RpsUser|BelowSettle` and must
  never be written apart.
- On a PLAIN or MULTIPLET_BASE lane both stay 0 and behaviour is bit-identical to before the
  fields existed.

**One implementation, three callers.** `URHC_BelowShareOfPayout` is the share, and it is what
settle writes, what collect pays from, and what `URC_LiveClaimableSplit` previews. There is no
second copy of the arithmetic to drift, so a preview cannot disagree with a collect.

### 3.3 Which FVTs carry the lane

**FIVE, AND ALL FIVE ARE LIVE** — measured on chain 2026-12-02, `DOMINANCE_SPLIT` on every one
with `RVESTA-U5CAW3ZhwPuD` below the point and `CVESTA-U5CAW3ZhwPuD` above it:

| FVT | class | armed by |
|---|---|---|
| `UnityVault-g7T0BfIwYqWN` | 1 — vault | `PureV52/14` |
| `StoicismVault-VbI5pmK2CWEf` | 1 — vault | `PureV52/14` |
| `OuroLpFarm-x_P-KU2bWWt9` | 0 — farm | `PureV52/14` |
| `SilverStoaLpFarm-TauC554dYjI9` | 0 — farm | `PureV52/14` |
| `VestaMakerVault-u-w5Z6mfnao2` | 1 — vault | `PureV52/18` |

`PureV52/14` shipped FOUR because the fifth was believed absent — a lookup against a mistyped id,
see the correction below. Transaction 18 added it once the real id was known, which is why the
fifth cost one small transaction rather than a correction to a shipped one.

**`VestaMinerVault-u-w5Z6mfnao2` does NOT carry the lane, and that is not an omission.** It is the
second Vesta vault, it pays a real WSTOA lane, and nothing has armed Primal VESTA on it. Verified
on chain rather than assumed: it has one reward lane and no `PVESTA` row.

**Still read `UR_FVT-RG|RewardKind` per lane and render what is there.** Five is today's answer,
not an invariant — a page that hardcodes five breaks the next time a vault is armed or retired.

> **CORRECTION, 2026-12-01 — and the UI must not inherit the old claim.** `PureV52/README.md`
> said a fifth vault, "`VestaMakerVault-u-wSZ6mfnao2`", was **absent**, "created by the unbooted
> AQP-BOOT Step 16". **That was a lookup against a mistyped id** — capital `S` for the digit `5`.
> A `keys` scan of `AQP-FVT.FVT|T` returns **14 FVTs** and **two** Vesta vaults, both live, both
> owned by EXOD, both class 1:
>
> | FVT | score entity | existing lane |
> |---|---|---|
> | `VestaMakerVault-u-w5Z6mfnao2` | `VestaPower-yyjX6W3vjtLJ` | `VST-8Nh-JO8JO4F5` |
> | `VestaMinerVault-u-w5Z6mfnao2` | `UnifiedMiningIndex-yyjX6W3vjtLJ` | `WSTOA-8Nh-JO8JO4F5` |
>
> Whether either should also carry the Primal VESTA lane is an **owner decision**, not an
> oversight to be silently fixed. File 14's header carries the exact call. Do not build a page
> that assumes four lanes or five — read `UR_FVT-RG|RewardKind` per lane and render what is there.

---

## 4. The VestaForge

Four `C_` functions in the **DSP** module (`2_CITIZEN/Stage_Z/03_DSP+.pact`, `[VestaForge
SubModule]`). They are the first user-callable entrypoints DSP has ever had; its other 23 are
`A_`/`AA_` operator ops.

| door | input | multiplier | output | reversible? |
|---|---|---|---|---|
| `C_MintVesta` | Raw | **1.0** | liquid VESTA | n/a |
| `C_MintSleepingVesta` | Raw | **VM(years)** | VESTA asleep N whole years | yes, at maturity |
| `C_MintFrozenVesta` | Raw | **FM(tier)** | VESTA frozen | **NO** |
| `C_MintBlessedVesta` | Condensed | **1.0** | BLESSED VESTA | **NO** |

### 4.1 What a door actually does

Every door runs the same three legs (`XI_VestaForgeBurnAndMint`) and then one tail leg:

1. the forger **transfers** the input token to the conduit;
2. the conduit **burns** it;
3. the conduit **mints** `output` native VESTA;
4. tail — plain: transfer to the forger. Sleeping: `VST|C_Sleep`. Frozen: `VST|C_Freeze`.
   Blessed: `VST|C_Bless`.

**The input is moved before it is burned, and it has to be.** `DPTF|C>BURN` enforces the burn
state on the account being *debited*, so burning straight out of the forger would require every
Raw holder to carry a burn role on Raw. One transfer to the Dispenser replaces that entirely.

**No lock state lives in DSP.** VST already owns all of it: `C_Sleep` writes the duration into a
DPOF nonce's *immutable* meta-data chain and `C_Unsleep` refuses an unmatured nonce; freeze and
bless are one-way by construction — there is no `C_Unfreeze` and no `C_Unbless`. A second copy of
the maturity rule in DSP would have been free to drift from the copy that is enforced.

**Output is FLOORED, never rounded**, to the native token's own decimals. `DPTF::UEV_Amount`
rejects a non-conforming amount, so a direction had to be chosen and the only safe one is down:
minting one tick more than was paid for compounds forever; one tick less is a bounded rounding
loss. **Native VESTA has 24 decimals on chain** (`VST-8Nh-JO8JO4F5`), and the three forge tokens
inherit it — transaction 13 reads `DPTF.UR_Decimals` rather than writing a number. Read it live;
do not re-type it. *This line said "12 decimals" when first written — that was the REPL fixture's
VESTA, not the chain's, and it is exactly the mistake the sentence warns about.*

### 4.2 The conduit, and why it is DSP2

Every door passes value through **`DSP2|SC_NAME`** — the Dispenser's *smart* twin — not DSP1.

This is **not** a permissions problem, which is the natural first reading. Measured by repointing
the constant at DSP1 *with every role granted*: the forge still dies inside `UEV_StandardAccOwn`
with `Keyset failure (keys-all)`. Permission to mint and proof of ownership are separate gates —
`DPTF|C>MINT` runs `CAP_EnforceAccountOwnership` on the credited account **unconditionally**,
before it ever consults the mint state.

The split is by **trust boundary**:

- **DSP1** (standard, keyset-guarded) — minter of Primal and the vault injector. **Operator**-driven,
  so the operator signs. Correct.
- **DSP2** (smart, capability-guarded) — the forge conduit. **User**-driven, so it must be
  *module*-authorised; a user cannot hold the operator key.

DSP2's governor is rotated post-deploy to a capability guard over `DSP|VESTA-FORGE-GOV`. **A page
that offers a forge door before that rotation has happened will see every call fail.**

### 4.3 The numbers — Sleeping

`VM(n) = 1.2^(n − n²/100)` in **percent**, so the multiplier is `1 + VM/100`. **It is 25 stored
literals, not a runtime formula**: Pact's `^` on decimals drifts in the last digits (VM(10) is
exactly `1.2^9 = 5.159780352` and evaluates to `…351999999985`), and a transcendental in consensus
is a determinism question nobody should reopen.

| yr | × | yr | × | yr | × | yr | × | yr | × |
|---:|---|---:|---|---:|---|---:|---|---:|---|
| 1 | 1.011978 | 6 | 1.027963 | 11 | 1.059592 | 16 | 1.115930 | 21 | 1.205881 |
| 2 | 1.014295 | 7 | 1.032770 | 12 | 1.068573 | 17 | 1.130993 | 22 | 1.228428 |
| 3 | 1.016999 | 8 | 1.038263 | 13 | 1.078621 | 18 | 1.147474 | 23 | 1.252522 |
| 4 | 1.020140 | 9 | 1.044514 | 14 | 1.089814 | 19 | 1.165424 | 24 | 1.278142 |
| 5 | 1.023774 | 10 | 1.051598 | 15 | 1.102226 | 20 | 1.184884 | 25 | **1.305245** |

(Shown to 6 dp; the module carries 18. Use `AQP-DOM::UCv_SleepingMultiplier` for display, never a
re-typed constant.)

> **One published figure is WRONG and the chain uses the law.** Published VM(6) reads
> `2.796290116776372277`; the law gives `2.796290116676372277` — a transposed digit at the 11th
> decimal. Nineteen of twenty match to machine precision, so the TABLE is wrong and the LAW is
> right. **Flagged for correction in the gitbook.** A UI quoting the gitbook will disagree with the
> chain in the 11th decimal.

Years 21–25 are extrapolated from the same law at the owner's request. `f(n)` peaks at n = 50, so
1–25 is strictly increasing — no turnover inside the range.

### 4.4 The numbers — Max sleep years, by Elite tier

`max-years = clamp( 5×(major−2) + max(0, minor−3), 0, 25 )`

| | ST1 | ST2 | ST3 | ST4 | ST5 | ST6 | ST7 |
|---|---:|---:|---:|---:|---:|---:|---:|
| **T1** | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **T2** | 0 | 0 | 0 | 1 | 2 | 3 | 4 |
| **T3** | 5 | 5 | 5 | 6 | 7 | 8 | 9 |
| **T4** | 10 | 10 | 10 | 11 | 12 | 13 | 14 |
| **T5** | 15 | 15 | 15 | 16 | 17 | 18 | 19 |
| **T6** | 20 | 20 | 20 | 21 | 22 | 23 | 24 |
| **T7** | 25 | 25 | 25 | 25 | 25 | 25 | 25 |

**Zero means there is no sleeping door at all** — all of tier 1, and tier 2 up to ST3. That is why
no separate permission rule exists: a zero maximum refuses every year through the range check.

**Show the cap in the refusal.** `UEV_VestaSleepYears` deliberately refuses with *"Sleeping VESTA
takes 1..N whole years at this account's Elite tier, not M"* rather than the generic
*"1..25"* — true, unhelpful, and the wrong reason.

**25 is not a free choice.** `VST|C>SLEEP` caps a sleep at 788,400,000 seconds and
788,400,000 / 31,536,000 = exactly 25. The ladder's ceiling and the chain's ceiling agree by
arithmetic, not by coincidence.

### 4.5 The numbers — Frozen, by Elite tier

`FM = 1 + (40 + 2.5×(minor−1) + 17.5×(major−3)) / 100`, and **tier 3 is a hard floor**.

| | ST1 | ST2 | ST3 | ST4 | ST5 | ST6 | ST7 |
|---|---:|---:|---:|---:|---:|---:|---:|
| **T1** | — | — | — | — | — | — | — |
| **T2** | — | — | — | — | — | — | — |
| **T3** | 1.400 | 1.425 | 1.450 | 1.475 | 1.500 | 1.525 | 1.550 |
| **T4** | 1.575 | 1.600 | 1.625 | 1.650 | 1.675 | 1.700 | 1.725 |
| **T5** | 1.750 | 1.775 | 1.800 | 1.825 | 1.850 | 1.875 | 1.900 |
| **T6** | 1.925 | 1.950 | 1.975 | 2.000 | 2.025 | 2.050 | 2.075 |
| **T7** | 2.100 | 2.125 | 2.150 | 2.175 | 2.200 | 2.225 | 2.250 |

**No duration term.** The multiplier is the Elite tier and nothing else, because a freeze is
irreversible — it is already the maximum commitment and has nothing to scale against.

**Below tier 3 the answer is "you cannot freeze", not "you freeze at 1.0×".** The enforce is the
only thing refusing a sub-tier-3 freeze, deliberately: *cannot freeze* and *freeze at no uplift*
are different answers and only one of them is a multiplier. **A UI must not render a 1.0× frozen
preview for a tier-2 account.**

### 4.6 Preview functions a page should call

| read | gives |
|---|---|
| `DSP.URC_VestaMaxSleepYears(account)` | the year cap for the picker. **0 ⇒ hide the sleeping door** |
| `DSP.URCv_VestaSleepingOutput(account, amount, years)` | the exact output, already floored to 12 dp |
| `DSP.URCv_VestaFrozenOutput(account, amount)` | the exact output; **throws below tier 3** |
| `DSP.UR_Vesta{Primal,Raw,Condensed,Native}Id()` | the four ids — **never hard-code them** |
| `RPS.URC_LiveClaimableSplit(...)` | the live Raw/Condensed split of what is claimable |

`URCv_VestaSleepingOutput` takes `account` and reads nothing from it — it is there so a client can
preview both doors through one shape.

**Everything refuses until `A_SetVestaTokens` has run.** `UEV_VestaForgeConfigured` gives its own
message precisely because Pact's bare row-not-found names the table and the key but not the
reason, and on a freshly deployed round the reason is simply "not armed yet".

---

## 5. The Unified Mining Index

### 5.1 What it weighs

`UnifiedMiningIndex-yyjX6W3vjtLJ` is the score entity on **`VestaMinerVault-u-w5Z6mfnao2`**
(class 1), in pool `VestaPool-yyjX6W3vjtLJ`, owned by EXOD. Its sibling
`VestaPower-yyjX6W3vjtLJ` scores `VestaMakerVault-u-w5Z6mfnao2` in the same pool.

A holder's target weight for a score is:

```
    floor( Σ native  × 1.0,        p )
  + floor( Σ frozen  × mx-frozen,  p )
  + Σ over sleeping slots of   1 + (months / 300) × (mx-sleeping − 1)
```

`mx-sleeping` is a **CEILING, not a factor** — a sleeping lock reaches it only at the full 25-year
term. `mx-frozen` is **flat**, because a freeze is irreversible and already maximal.

### 5.2 PureV52 transaction 17 flattens it to 1.0 / 1.0 / 1.0

Chain-read 2026-12-01, both scores: `mx-frozen 2.998 · mx-sleeping 1.999 · mx-hibernated 1.0`.

At those values a unit of Frozen VESTA counted as **three** units of mining index and a 25-year
Sleeping unit as **two**. That is a second, independent reward for locking — and the **forge
already pays for the lock, in the mint itself**. Paying twice for one commitment compounds
invisibly. Flat 1.0 makes the index answer one question: **how much VESTA**.

`17_MANUAL_set-unified-mining-index-multipliers.pact` sets
`UnifiedMiningIndex-yyjX6W3vjtLJ` to **1.0 / 1.0 / 1.0**. It satisfies the invariant
`mx-frozen ≥ 2×mx-sleeping − 1` exactly at the boundary (1.0 ≥ 1.0) — which is the only point at
which all three variants can weigh the same.

> **`VestaPower-yyjX6W3vjtLJ` is NOT in that transaction.** It sits in the same pool at the same
> 2.998 / 1.999, is equally safe to change today, and was left alone because the owner asked for
> the Unified Mining Index. It is one more line if wanted.

### 5.3 The ordering constraint is one-way, and it is the real risk

`AQP-POOL::UEV_AQP|ScoreMxChangeSafe` **refuses a multiplier change while any frozen, sleeping or
hibernating position exists on the score**, because a change re-rates every such position and the
parallel re-rate sweep is not in this round.

Today both scores read `URC_AQP|ScoreMxChangeSafe = true` with `total-base-score = 0` — nothing is
staked, so the change is free. **The moment one account stakes Frozen or Sleeping VESTA into the
index, transaction 17 stops being possible** — not until the next round, but until the re-rate
sweep ships.

**For the UI that means:** the multipliers are effectively frozen once the vertical opens. Read
them live (`AQP-SCORE.UR_SCR|ScoreMx{Frozen,Sleeping,Hibernated}`); do not hard-code 1.0, and do
not hard-code 2.998 either.

---

## 6. What ties into the Unity emission

- **Primal VESTA is the emission carrier.** The minter and injector are **not** in PureV52 — the
  Cronoton agent is building them in DSP. Until they exist, the lanes are configured and empty.
- **The emission must agree with the lanes that exist.** VestaMaker's 13 % has nowhere to go until
  its lane does — the same shape as Unity's 6 % before block 1,000,000, which the design already
  handles as a no-op leg that is neither minted nor redistributed. **Key the legs off lanes that
  exist, not off a five-way table.**
- **The emission is daily by design** (~365 epochs/year). §2.4 explains why that number is
  load-bearing for replay cost.

### The one gap nobody checks, and a page can surface it

**Nothing cross-checks DSP's forge config against the lane's splitees.** Configure the lane with
Raw = X and the forge with `raw-id` = Y and users accrue, collect X, and hold a token no door
accepts — with every assertion in both suites passing, because each half is internally consistent.

A forge page is the natural place to catch it: compare `DSP.UR_VestaRawId()` against
`RPS.UR_FVT-RG|BelowDptfId(fvt, primal)` for each live lane and say so loudly if they differ. That
is three reads and it closes a hole that no test in the tree can see.

---

## 7. Things that will bite, collected

1. **Read the decimals, never type them.** Native VESTA is **24** on chain; this document said 12
   until it was checked, because 12 is what the REPL fixture uses. Floor, never round.
2. **Negative nonces are fragments**, not errors — relevant if a page shows DPOF sleeping nonces.
3. **The `−1.0` sentinel.** Treat `g < 0` as "no dominance point ⇒ all Raw". Never as zero.
4. **Tier direction is counter-intuitive.** Higher Elite tier ⇒ *less* Raw. Say it on the page.
5. **Below tier 3 there is no frozen door**, and below the sleep cap there is no sleeping door.
   Hide them; do not render a disabled 1.0×.
6. **DSP2's governor rotation is a post-deploy step with no in-code trace.** Before it, every door
   fails.
7. **`A_SetVestaTokens` must have run**, or every door refuses with its own message.
8. **Two Vesta vaults exist**, and a widely-copied README sentence says one of them does not.
   See §3.3.

---

## 9. WHAT CHANGED SINCE THIS WAS WRITTEN — 2026-12-01, later the same day

**THE ROUND IS DEPLOYED.** Transactions 01–17 are on chain. Verified by reading it, not by
assuming: RPS carries the dominance columns, `AQP-RPSC` holds the moved readers, `AQP-DOM` exists,
the forge is configured, and both backfills report **0 rows short**.

### The live ids — use these, do not derive them

| | |
|---|---|
| native VESTA | `VST-8Nh-JO8JO4F5` — name "Vesta", ticker VST, **24 decimals**, konto EXOD |
| Primal | `PVESTA-U5CAW3ZhwPuD` |
| Raw (BELOW splitee) | `RVESTA-U5CAW3ZhwPuD` |
| Condensed (ABOVE splitee) | `CVESTA-U5CAW3ZhwPuD` |

All three special-state links were already live on native VESTA before the round
(`Z|VST-…`, `F|VST-…`, `B|VST-LBCiWgHD8zsl`).

### Five lanes, not four — transaction 18

`VestaMakerVault-u-w5Z6mfnao2` was missed by transaction 14 (§3.3 explains the typo'd id that
caused it). `Deploy/PureV52/18_MANUAL_add-vestamaker-primal-lane.pact` adds it. **Still unsent at
the time of writing** — check `UR_FVT-RG|RewardKind` before assuming a page can render it.

The five emission targets and their shares: UnityVault **6 %**, VestaMakerVault **13 %**,
StoicismVault **20 %**, OuroLpFarm **27 %**, SilverStoaLpFarm **34 %**.
`VestaMinerVault-u-w5Z6mfnao2` is **not** one of them — it is where VESTA is *staked* and weighed
by the Unified Mining Index, and it carries a WSTOA lane.

### Two readers MOVED module, and the UI broke on it

`URC_StreamStatus` and `URC_FvtHasAnyMemberLink` are on **`AQP-RPSC`**, not `RPS`. Calling them on
RPS now fails with *"Module ouronet-ns.RPS has no such member"*, which is what took the reward-lane
panel down. Fixed in OuronetUI (`fvtChain.ts`, `fvtOwnerSpecs.tsx`). If a page reads either, read
it from AQP-RPSC.

### The Dominance Point, measured on a live lane

Every read a "where am I against the point" display needs, confirmed working:

| | read | OuroLpFarm, 2026-12-01 |
|---|---|---|
| `g` | `RPS.XI_DomScalar(fvt)` | `119,858.401837` |
| `V` farm | `RPS.URC_FarmInjectDenominatorFresh(fvt)` | `4,378,761.80` |
| `V` vault | `AQP-DOM.URHC_SumMemberBaseScores(ids, types)` | UnityVault: `0` |
| `m_u` | `AQP-DOM.URC_UserTierFactor(account)` | T3 → `0.7` |
| user base | `AQP-DOM.URC_ScoreEntityUserBaseWeight(user, pool, type, entity)` | |

threshold = `g × m_u`. On OuroLpFarm the point is at **2.737 %** of the farm at tier 0 and
**0.821 %** at tier 7.

**AND THE CASE THAT WILL MISLEAD IF UNHANDLED:** UnityVault reads **`g = −1`** today, because no
member is staked. That is `CT_DOM_NO_POINT` and means *no dominance point exists, the whole accrual
collects as Raw*. Drawing it as a point at zero says the exact opposite — see §2.2.

### THE POINT'S UNITS — read this before you draw a farm, 2026-12-02

The table above is correct and incomplete in the one way that matters: it does not say what UNIT
each figure is in, and on a **farm** two of them disagree.

`UC_DominanceScalar`'s own `@doc` states the rule — *"g = Base.Threshold% / 100 x `<fvt-value>`,
**in the same units as `<fvt-value>`**"* — and `XI_DomScalar` feeds it a different quantity per
class:

| class | `fvt-value` | so `g` is in |
|---|---|---|
| vault / treasury | `URHC_SumMemberBaseScores` | RAW BASE SCORE |
| **farm** | `URC_FarmInjectDenominatorFresh` | **WSTOA-equivalent staked worth** |

**So on a farm `g` is NOT in base-score units, and a bar measured in total pool score prints the
point in the wrong place.** Measured on `OuroLpFarm-x_P-KU2bWWt9`, 2026-12-02: base score
452,095,562.22 against a WSTOA denominator of 4,378,761.80 — a factor of **103.2474**. The point
rendered as **0.0795 ‰** instead of **16.4236 ‰**, and the published 2.7373 % could not be
reconciled with anything on screen.

Owner ruling, 2026-12-02:

> *"The bar for farms must be measured in wstoa equivalents of lp worth, we cant measure in total
> pool score, because the pool will be soon sporting multiple LP tokens, and all must be brought
> to a common denominator, with is the wstoa value."*

**Convert the USER per member, never once per farm.** A member's WSTOA weight is
`base x (stoa-value / lp-supply)` for ITS OWN swpair, and that rate differs per LP — which is the
multiple-LP case the ruling is about. The conversion is `userBase_i x (weight_i / base_i)` summed
over members, which reduces to the identity on a vault. Guard `base_i <= 0`: an unstaked member
has base 0.

**AND MIRROR THE DELEGATION BRANCH, or the read dies.** `URC_FarmInjectDenominatorFresh` takes
`URC_MemberEffectiveCaptureUnits` for a DSA member and `URC_MemberLevel2Weight` only for an LP
one, because a delegation member has NO swpair — `UR_FVT-SEL|Swpair` is the `"|"` sentinel.
Calling `URC_MemberLevel2Weight` on it fails the whole query with
`No value found in table ouronet-ns.SWP_SWP|Pairs for key: |`.
`CustodiansVault-ps_bB-76OYCJ` is a **class-0 farm whose five members are all delegations** — both
LP farms pass without the branch and this one does not. Capture units are also not a WSTOA worth,
so a farm holding any delegation member must not be labelled WSTOA or wear the STOA glyph.

**THE CHAIN STILL DISAGREES WITH THE PICTURE, and that is a known open defect, not your bug.**
`UC_BelowFromEpochs` caps the user with `min(base-score, g x m_u)` — a BASE SCORE against a
WSTOA-derived threshold, with no conversion. For the measured staker the contract pays **2.64 %
Raw / 97.36 % Condensed**, while in `g`'s own units they are BELOW their point and the accrual is
**100 % Raw**. Opposite answers. Reported to the owner 2026-12-02 and written up in
`Audit/records/DEFECT-LEDGER.md` §8.60 with both candidate fixes. **Do not "correct" your display
to match a collect** — the display follows the ruling; the chain is what is pending.

### A fragment nonce is a real nonce, and the UI had this wrong

`PoolsTab`'s collectable drill filtered legs with `nonce >= 0`, treating the tf sentinel `-1` and a
**fragment** nonce as the same thing. Measured on `CustodiansPool-ps_bB-76OYCJ`: a beneficiary
holding nonces −1, −2, −3 and 4 had three of four legs silently discarded. Resolve "has a nonce"
from `kind` (`tf` is the only kind without one), never from the sign. A test was asserting the
buggy filter verbatim, so it failed when the bug was fixed — write assertions against behaviour.

---

## 8. Source map

| what | where |
|---|---|
| dominance maths, the three ladders | `1_SOVEREIGN/STAGE_02/2_Core/03_AQP/03b_DOM.pact` |
| the lane, the split pay, the settle | `…/03_AQP/04_RPS.pact` |
| the four doors, the conduit, the config | `2_CITIZEN/Stage_Z/03_DSP+.pact` `[VestaForge SubModule]` |
| multiplier change gate | `…/03_AQP/03_AQP.pact` `UEV_AQP|ScoreMxChangeSafe` |
| ladders pinned year by year | `REPL/Stage_02/[6.2.19]_AQP-DOMINANCE.repl` `TX-DOM-05` |
| the four doors end to end | `REPL/modules/VESTA-FORGE.repl` |
| deploy files 13/14 rehearsed | `REPL/modules/VESTA-FORGE-ARMING.repl` |
| the lane end to end | `REPL/modules/AQP-DOMINANCE-E2E.repl` |
