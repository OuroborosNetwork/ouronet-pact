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
  lane half (account-free, one number per inject, STORED)   g
  user half (the account's DEB, clamped to [1.0, 4.71])     m_u

  the user's threshold for that epoch                       g × m_u
```

Because `m_u` factors out cleanly, **one stored number per inject serves every account**. There is
no ranking of users, no sort, no fan-out. The Dominance Point is **O(1) per user** and inject stays
O(1) in stakers.

**AND A THIRD TERM ARRIVED ON 2026-12-02 THAT IS NOT PART OF THE THRESHOLD AT ALL.** The elite
capacity multiplier `M` (§2.3b) scales **the whole collection** — both legs — rather than deciding
where the line falls. Keep the two straight when drawing anything: `m_u` moves the LINE, `M` moves
the AMOUNT.

> **The sign of `m_u` was INVERTED on 2026-12-02 and this section used to say
> `m_u = (10 − major)/10`.** Read §2.3 before drawing anything that quotes a tier.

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

**Verified against the publication, for the BASE curve:** V = 100,000 gives Base.Threshold =
**15.206151 %** (published 15.21). The publication's companion figure of **4.56 % "at tier 7" is
now WRONG, not merely stale** — it was `15.206151 × (10−7)/10`, and that factor was deleted on
2026-12-02. Under the current rules a tier-7 account with the top DEB gets `15.206151 × 4.71 =
71.62 %`. See §2.3; the gitbook page needs correcting.

**The no-point sentinel is `−1.0`, not `0.0`.** `CT_DOM_NO_POINT = −1.0`. Zero would make
`min(base, 0) = 0`, so the Raw portion would be 0 and *everything* would collect as Condensed —
the exact inverse of "no dominance point". When `g` is `−1.0` the whole accrual is **Raw**.

Below `CT_DOM_MIN_VALUE = 1.000001` the formula is undefined (`log_SL(V)` is 0 at V = 1). Between
that and the policy floor the formula is **self-handling**: it returns a threshold above 100 % for
V below ~7, so every user is under it and collects all Raw with no rule needing to say so.

### 2.3 `m_u` — the elite half. **REWRITTEN 2026-12-02; the sign INVERTED.**

> **WHAT THIS SECTION USED TO SAY, because it was wrong in the direction that matters.**
> `m_u = (10 − major)/10`, clamped to [0,10] — T0 1.0, T1 0.9, … T7 **0.3** — and:
> *"Higher tier ⇒ lower threshold ⇒ dominance reached sooner ⇒ LESS Raw and MORE Condensed.
> That is deliberate (owner, 2026-11-30): an elite holder is already a whale and already enjoys
> the higher Frozen multipliers."*
>
> **Owner ruling, 2026-12-02, reverses it.** *"The purpose of the elite account is to increase
> the mining capacity with Vesta tokens. Someone with a high elite account should be able to mint
> more vesta tokens than someone simply splitting."* The old factor did the opposite, and it also
> **paid for account-splitting twice over** — N accounts got smaller shares AND a bigger point
> each. Measured: 67,600 elite AURYN on one account gave `0.3 g`; split 644 ways it gave `644 g`,
> a **2,147× gain for splitting**.

**`m_u` is now the account's DEB**, floored at 1.0 and capped at the top of `U|CT::CT_DEB`:

```
m_u = clamp( DALOS::UR_Elite-DEB(account) , 1.0 , 4.71 )      AQP-DOM::UC_DominanceDebFactor
```

| elite AURYN | 0 | 100 | 600 | 1,650 | 6,700 | 17,100 | 116,600 | 166,600 |
|---|---|---|---|---|---|---|---|---|
| class | NOVICE | NOVICE | INVESTOR | MOGUL | MAGNATE | TYCOON | TITAN | TITAN |
| `m_u` | **1.00** | 1.07 | 1.21 | 1.47 | 1.85 | 2.59 | 4.50 | **4.71** |

**Higher DEB ⇒ higher threshold ⇒ dominance reached LATER ⇒ MORE Raw and LESS Condensed.** A UI
should say this plainly: *your stake decides how much you earn; your elite AURYN decides how much
of it comes out free.*

**The floor of 1.0 is DALOS's own figure, not an arbitrary one.** `DALOS::UR_Elite` defaults an
absent row to `DALOS|PLEB`, whose `deb` is 1.0, and `deb < 1.0` is how DALOS encodes *"this
account does not exist"* (`UEV_EnforceAccountExists` **is** the test `deb >= 1.0`). So every
existing account already reads at least the floor, and the clamp exists to make a sub-1.0 factor
— which would *shrink* the point instead of widening it, the inverted sign all of this removes —
unrepresentable. It is also the owner's stated base case: *"someone holding no Deb and no elite
auryn works with the normal dominance point."*

**A consequence worth knowing before you call it a bug.** Small pools have very large thresholds
(42.25 % at V = 100), so `threshold × DEB` can exceed 100 % of the pool — and then **nobody is
dominant and everybody collects Raw**. That is the documented meaning of "no dominance point",
reached by arithmetic rather than by a sentinel, and it is deliberate: there is **no clamp**.

### 2.3b `M` — the NEW elite capacity multiplier

A second, independent elite term, and it multiplies the **whole collection** rather than the split:

```
M = 1 + 0.5 × log₂( 1 + floor(native elite AURYN) / 10,000 )    AQP-DOM::UC_EliteMultiplier
```

| native EA | 0 | 10,000 | 30,000 | 70,000 | 150,000 | 1,051,213 |
|---|---|---|---|---|---|---|
| `M` | **1.000000** | 1.500000 | 2.000000 | 2.500000 | 3.000000 | **4.364785** |

Read it as **every doubling of (EA + 10,000) adds half a multiplier**. It is the owner's own step
ladder — widths 10k, +20k, +40k, +80k … each worth +0.5× — expressed in closed form, which it
reproduces *exactly* at every band edge and which needs no `CT_` table.

**THE TWO TERMS READ TWO DIFFERENT ELITE-AURYN NUMBERS, ON PURPOSE.** DEB derives from
`ELITE::URC_EliteAurynzSupply`, which sums **six** buckets (native + frozen + reservation +
vesting + sleeping + hibernation). `M` reads `DPTF::UR_AccountSupply` on the elite AURYN id —
**native only**, per the owner: *"no freezing or sleeping elite auryn counts for the elite auryn
number."* So frozen elite AURYN buys **status** and **no capacity**: a TITAN whose whole holding
is frozen has the same `M` as a NOVICE with nothing.

**`M` is why VESTA emission has a provable ceiling.** `minted = E × Σ(shareᵢ × Mᵢ) ≤ E × max(M)`,
and `max(M)` is pinned by the most elite AURYN that can ever exist — OURO supply 2,567,525 plus
623,959 of user negative spend, over an elite-auryndex of 3.036, is **1,051,213**. So **VESTA
emission can never exceed 4.364785× its nominal allocation, permanently**, and nothing raises
that. Unlike Stoicism, where new servers raise the *rate* of supply growth, there is no
acceleration mechanism here.

### 2.4 How a user's Raw share is actually computed

`AQP-DOM::UC_BelowFromEpochs`:

```
  k   = deb-score / base-score                        the boost carrier, computed ONCE
  raw-base  = Σ over unsettled epochs e of
                  drps_e × k × min( base-score , g_e × m_u )
```

and then, **at collect only** (`04_RPS.pact::XI_1|DominanceSplitPay`):

```
  raw       = floor( raw-base × M )
  condensed = floor( (payout − raw-base) × M )
```

**The burn and the mints are deliberately unequal.** The lane funded `payout`; that is what is
burned. What is minted is `payout × M`, and the difference is the elite expansion. So
`raw + condensed ≠ payout` any more — it equals `payout × M` — and anything asserting the old
identity is asserting the absence of the mechanic. At `M = 1.0` it reduces exactly to the old
behaviour.

**The expansion is recorded, because nothing else can see it.** `AQP-DOM.DOM|T|Mint` (keyed by the
lane token) carries `base-paid`, `bonus-minted`, `below-minted`, `above-minted`;
`URC_MintExpansion` is `(base + bonus) / base`. The burn and the two mints are supply movements on
three *different* tokens, so no DPTF supply figure separates "earned" from "created by the
multiplier".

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
| `AQP-RPSC.URC_LiveClaimableSplit(...)` | the live split of what is claimable — **SIX fields, see below** |
| `AQP-DOM.URC_UserDominanceFactor(account)` | the account's `m_u` (its clamped DEB) |
| `AQP-DOM.URC_UserEliteMultiplier(account)` | the account's `M`, from **native** elite AURYN |
| `AQP-DOM.URC_MintExpansion(lane-token-id)` | the lane token's expansion coefficient so far |
| `AQP-DOM.UR_Mint{BasePaid,BonusMinted,BelowMinted,AboveMinted}(id)` | the four ledger columns |
| `DSP.URC_VestaForgeUplift()` | the forge's own uplift — native minted / input consumed |
| `DSP.URC_VestaForge{InputBurned,NativeMinted}()` | the two derived forge totals |
| `DSP.UR_Vesta{RawBurned,CondensedBurned}()` | what the doors have consumed |
| `DSP.UR_Vesta{Plain,Sleeping,Frozen,Blessed}Minted()` | what they minted, per end form |

**`URC_LiveClaimableSplit` IS IN `AQP-RPSC`, NOT `RPS`** — it always was, and this table used to
say `RPS`. It is also a **bare object return**, so it is module-only by the interface
object-return rule: reach it as `ouronet-ns.AQP-RPSC.URC_LiveClaimableSplit`.

**AND IT RETURNS SIX FIELDS SINCE 2026-12-02, not three:**

```
{total, multiplier, raw-base, condensed-base, raw, condensed}
```

| field | meaning |
|---|---|
| `total` | the NOMINAL accrual — the same figure every other lane shows |
| `raw-base` / `condensed-base` | the split of it. These two sum to `total` |
| `multiplier` | the collector's `M` |
| `raw` / `condensed` | what they **actually receive** — each base leg × `M`. These sum to `total × multiplier` |

A page showing only `raw`/`condensed` cannot tell a user which part was **earned** and which part
their **elite holding created**, and that difference is the one thing that makes elite AURYN
legible. Show both pairs. A non-dominance lane answers the whole total as `raw`, zero
`condensed`, and a `multiplier` of exactly `1.0`.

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

---

## 10. WHAT CHANGED — 2026-12-02, the ELITE CAPACITY REWRITE (`Deploy/PureV55`)

**Read this before touching the Unity Emission page or the VestaForge page.** It changes what two
numbers MEAN, adds a third, and makes one published figure wrong rather than stale. §2.3, §2.3b,
§2.4 and §4.6 above have been rewritten in place; this section is the summary and the UI
consequences.

### 10.1 The sign of `m_u` inverted, and it was an owner ruling either way

| | before (V52) | after (V55) |
|---|---|---|
| `m_u` | `(10 − EliteTierMajor) / 10` → T7 gives **0.3** | the account's **DEB**, clamped `[1.0, 4.71]` |
| direction | higher tier ⇒ **narrower** point ⇒ less free Raw | higher DEB ⇒ **wider** point ⇒ more free Raw |

Owner, 2026-12-02: *"The purpose of the elite account is to increase the mining capacity with
Vesta tokens. Someone with a high elite account should be able to mint more vesta tokens than
someone simply splitting."*

The old direction also **paid for account-splitting twice over** — N accounts each got a smaller
share *and* a bigger point. Measured against the real `CT_ET` brackets: 67,600 elite AURYN on one
account gave `0.3 g`; split 644 ways it gave `644 g`, **a 2,147× gain for splitting**.

**So do not treat the 2026-11-30 ruling quoted in §2.3 as the current one.** Both are owner
rulings; the later one wins. The quoted text is kept because a reader who finds the old wording in
the gitbook needs to know it was deliberate and then reversed.

### 10.2 A third term: the capacity multiplier `M`

```
M = 1 + 0.5 × log₂( 1 + floor(native elite AURYN) / 10,000 )
```

Every doubling of `(EA + 10,000)` adds half a multiplier. `M(0) = 1.0` **exactly** — nobody is ever
gated out of Raw.

| native EA | 0 | 10,000 | 30,000 | 70,000 | 150,000 | 1,051,213 |
|---|---|---|---|---|---|---|
| `M` | 1.000000 | 1.500000 | 2.000000 | 2.500000 | 3.000000 | **4.364785** |

**It multiplies the WHOLE collection, both legs.** The Dominance Point decides only the *split*.
One sentence for the page: **your stake decides how much you earn; your elite AURYN decides how
much of it comes out free, and how much there is.**

### 10.3 🔴 Two different elite-AURYN numbers, and a page will get this wrong

| term | reads | which elite AURYN |
|---|---|---|
| `m_u` | `UR_Elite-DEB` → `URC_EliteAurynzSupply` | **six buckets**: native + frozen + reservation + vesting + sleeping + hibernation |
| `M` | `DPTF::UR_AccountSupply` on the elite AURYN id | **native only** |

Owner: *"no freezing or sleeping elite auryn counts for the elite auryn number."*

So **frozen elite AURYN buys STATUS and no CAPACITY.** A TITAN whose whole holding is frozen has a
wide Dominance Point and the **same multiplier as a NOVICE with nothing**. If a page shows one
"elite AURYN" figure beside both terms it is lying about one of them — call the two readers
(`URC_UserDominanceFactor`, `URC_UserEliteMultiplier`) rather than deriving either from a balance.

### 10.4 The published 4.56% figure is now WRONG, not stale

It was `15.206151 × (10−7)/10`. The base curve is untouched and still gives **15.206151 %** at
`V = 100,000`; a tier-7 account at the top DEB now gets `15.206151 × 4.71 = 71.62 %`.

**Pages that must change:** anything quoting a `(10 − tier)/10` factor, any "DP by Elite tier"
table running 1.0 → 0.3, and the companion 4.56% figure. The REPL assertion `<<DOM-2>>` was
restated as the arithmetic identity (`base × 0.3`) so the external check on the *curve* survives
without asserting a factor the module no longer has.

### 10.5 The burn and the mints no longer balance, and a UI invariant dies with it

A dominance collect **burns the nominal lane amount and mints `payout × M`**. There is no separate
top-up mint; the difference *is* the top-up. So:

- **`raw + condensed = total` is NO LONGER TRUE.** It equals `total × multiplier`.
- `raw-base + condensed-base = total` still is, exactly.
- At `M = 1.0` everything reduces to V52's behaviour, to the last digit.

If any page or test asserts the old identity, it is now asserting the **absence** of the mechanic.

### 10.6 Two new ledgers — the expansion coefficient the owner asked for

The burn and the two mints are supply movements on **three different tokens**, so no supply figure
separates *"minted because it was earned"* from *"minted because the collector holds elite AURYN"*.

| reader | what it measures |
|---|---|
| `AQP-DOM.URC_MintExpansion(lane-token)` | **the way IN** — `(base-paid + bonus-minted) / base-paid` |
| `DSP.URC_VestaForgeUplift()` | **the way OUT** — native minted / forge input consumed |

```
VESTA per unit of nominal emission = URC_MintExpansion × URC_VestaForgeUplift
```

Divide by the number of epochs for a per-day figure. The four `UR_Mint*` columns and the six
`UR_Vesta*` columns underneath them are listed in §4.6.

**Both read 0.0 / 1.0 until the first collect and the first forge** — they go through
`with-default-read`, so a page must treat `1.0` as *"nothing has expanded yet"* and not as a
measurement.

### 10.7 The emission ceiling is now a publishable fact

```
minted = E × Σ(shareᵢ × Mᵢ)  ≤  E × max(M)
```

`max(M)` is pinned by the most elite AURYN that can **ever** exist — OURO supply 2,567,525 plus
623,959 of user negative spend, over an elite-auryndex of 3.036, is **1,051,213**:

> **VESTA emission can never exceed 4.364785× its nominal allocation. Permanently.**

There is **no acceleration mechanism.** Unlike Stoicism, where new servers raise the *rate* at
which supply grows, this ceiling is a function of OURO supply, which is itself capped. This is
worth stating on the page in those terms — it is the strongest thing that can be said about VESTA
supply, and it is only true because the ladder is logarithmic: the owner's original escalating
step ladder measured ~47× and **climbed with elite AURYN supply**.

### 10.8 Two consequences that look like bugs and are not

**A small pool can have NO dominance point at all.** Thresholds are large on small pools (42.25 %
at `V = 100`), so `threshold × DEB` can exceed 100 % of the pool — and then nobody is dominant and
everyone collects Raw. That is the documented meaning of "no dominance point", reached by
arithmetic rather than by the `−1.0` sentinel. **There is deliberately no clamp.**

**A big elite holder can be a MINOR provider.** On `OuroLpFarm` the owner's own 43.53‰ stake sits
under his DEB-widened point of 123.18‰, so he collects **100 % Raw** — and his `M` of 2.83 makes
that Raw larger than the nominal total. A page showing "you are below the dominance point" next to
"you received more than you accrued" is correct; both statements are about different quantities.

### 10.9 The sweep-dust ruling — CLOSED, but a UI still has to know one thing

Owner ruling, 2026-12-02: *"the last claimant sweep dust always has to be claimed as the below
token, not the above token."* A **last claimant** (global unclaimed-count 1, or member count 1 on
a farm) is paid the whole lane remainder, which exceeds their own accrual by accumulated floor
dust — and that dust used to arrive as **Condensed** even for a staker entirely *beneath* their
Dominance Point. Fixed in PureV55: the ABOVE leg is now the collector's own above-dominance share
and BELOW is the remainder, so the dust falls to Raw by construction. `DEFECT-LEDGER` §8.62.

**What a page must still account for.** `URC_LiveClaimableSplit` takes its total from
`URC_LiveClaimable`, which has **no sweep branch**. So for the last claimant on a lane:

| field | for a last claimant |
|---|---|
| `condensed` | **EXACT** |
| `raw`, `total` | a **FLOOR** — short by the dust the collect will pay them as Raw |

That is the better way round — the figure a client cannot reconcile is the one that can only be
revised **upward** — but do not present `total` as exact for a last claimant.

### 10.10 Still open — do not design around these as if settled

- **`M` is sampled at COLLECT**, not per epoch, so a long unsettled window is scaled at the
  multiplier held *then*. An account can buy elite AURYN immediately before claiming. Mitigation
  (a latched `min`) is specified and **not shipped**; needs an owner decision.
- **`DEFECT-LEDGER` §8.60** — on class-0 **farms** the Dominance Point is derived from a WSTOA
  denominator and then compared against a **base score**, with nothing converting between them
  (factor ~103×). The UI's dominance rail deliberately **disagrees with what a farm collect pays**
  and says so. Do not "correct" a display to match the chain here; the finding is open.

**Full derivation, the seven proposals measured and discarded, and the Sybil theorem that says
why splitting cannot be closed inside one formula:**
`OuronetInformational/SPEC-vesta-elite-capacity.md`.
