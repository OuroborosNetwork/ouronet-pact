# PureV56 — the dominance ceiling, and the two bases it is measured against

**Seven transactions. Eleven modules, one interface bump, one NEW COLUMN on a LIVE table, NO
BACKFILL and no hand-authored step.**

| # | file | bytes | exec gas | size gas | total | what it deploys |
|---|---|---:|---:|---:|---:|---|
| 01 | `01_deploy.pact` | 83,923 | 20,651 | 33 | **20,684** | `AcquisitionDominanceV3` (interface) · `AQP-DOM` |
| 02 | `02_deploy.pact` | 358,406 | 377,501 | 850,351 | **1,227,852** | `RPS` |
| 03 | `03_deploy.pact` | 63,981 | 152,430 | 5 | **152,435** | `AQP-RPSC` |
| 04 | `04_deploy.pact` | 330,948 | 347,555 | 486,732 | **834,287** | `AQP-FVT` |
| 05 | `05_deploy.pact` | 328,529 | 474,738 | 462,368 | **937,106** | `AQP-VCT` · `MTX-AQP` · `AQP-DSA` |
| 06 | `06_deploy.pact` | 269,556 | 167,520 | 115,748 | **283,268** | `AQP-EVCT` · `DSP` |
| 07 | `07_deploy.pact` | 294,177 | *unmeasured* | 213,419 | **213,419+** | `AQP-INFO` · `AQP-BOOT` |

**~3.67M gas for the round**, largest transaction **1.23M — 61% of a block.** Transaction 07
reports zero exec gas because AQP-INFO and AQP-BOOT sit in **no deploy chain**; the planner has
nothing to measure them with, not because they are free.

> **WATCH TRANSACTION 02.** `RPS` grew ~8,500 source bytes this round and its emitted transaction
> is now **358,406 bytes against a planner cap of 376,000 and an arithmetic ceiling of ~404,983**
> (the size charge alone reaches 2.00M there). That is **~17.6 KB of planner headroom and ~46.6 KB
> of absolute headroom**, and the charge is **seventh-power**: the next 20 KB costs more than the
> last 200 did. `04b_RPSC.pact` exists because RPS ran out of room once already. The next thing
> that needs to live in RPS should be weighed against moving something out of it first.
>
> Transaction 06 got **7.4 KB smaller**, not bigger: `DispenserV11` is pinned in
> `LIVE_INTERFACES` and stripped. See *What is NOT in this round* below.

## Why this round exists

Three defects, **all in the same join, and not one of them in a formula.**

Every quantity in this subsystem is a `decimal`, so a staked-STOA worth, a base score, a boosted
score and a DEB score are the same type and silently interchangeable. Each individual ladder is
pinned against its published figures and each was **right**. What was wrong was what happened
where two of them met — which is why `UCv_DominanceBaseThreshold`'s 100%-correct test suite and
`UC_DominanceDebFactor`'s 50-bracket pin both stayed green through all three.

### 1 — The dominance point had no ceiling, and read 1,134.85‰ on a live vault

*(DEFECT-LEDGER §8.63.)* Found by the owner, on the UI:

> *"this is the stoicism vault. it reads the dominance point at 1134 promile. isnt that capped at
> a below of 1000 value from the pact code?"*

It was not. The point is `g × m_u` and **both factors grow**:

| factor | source | range |
|---|---|---|
| `g / V` | `UCv_DominanceBaseThreshold`, the published ladder | 0.88‰ … **845‰** |
| `m_u` | `UC_DominanceDebFactor`, the `CT_DEB` ladder | 1.0 … **4.71** |

Nothing multiplied them together was bounded, and the product is what matters. **Once
`point ≥ V`, every holder in the pool is "below their dominance point"**, the Raw share is 1.0 for
everybody, and a `DOMINANCE_SPLIT` lane pays **100% BELOW and 0% ABOVE**. `CVESTA` would have had
**no issuance path at all** on Stoicism.

The ladder alone is enough at the bottom, with no DEB involved: at `V = 10` the published threshold
is **84.508859%**, so `g = 8.450885` against a pool of 10. The curve is not self-limiting, which is
the thing it most looks like it ought to be.

**Owner ruling:** *"i would go for max 800 promile dominance point."*

```
CT_DOM_MAX_SHARE = 0.8        point_e = min(g_e × m_u, cap_e)        cap_e = 0.8 × V_e
```

Three decisions inside that matter more than the constant:

- **It is a share of `V`, not of the holder's figure** — the only version that bites. `min(figure,
  point)` already clamps at `V` because no figure exceeds it, so capping the point at `V` would
  change nothing. `0.8 × V` sits below the figure of anyone holding **more than 80% of the pool**,
  and those are exactly the holders the split exists to push into ABOVE. A holder *under* the
  ceiling is **bit-identical** with and without it (`<<DOM-CAP-13>>`).
- **It is STORED, not recomputed at collect.** Both `g` and `cap` are functions of `V` through
  ladders that live in code. Recomputing at settle would let a ladder edit **re-price epochs a
  staker has not yet settled** — history they are owed against.
- **`XE_WriteEpoch` derives both, from one `V`, in one call** — the only arrangement in which the
  two columns cannot disagree about which inject they describe (`<<DE2E-9g/9h>>`).

### 2 — On every farm the point and the figure were in different units, ~1,250× apart

*(DEFECT-LEDGER §8.60, open since 2026-12-02, closed here.)* `V` on a farm is a sum of
**wrapped-STOA values**; the user's figure was a raw **score** — the LP amount, unpriced.

**Owner ruling:** *"for farms we leave as is, and for vaults we apply it to pre Deb boosted
scores."* So `V` stays WSTOA and the **user's figure** was converted to meet it, keeping the common
denominator a multi-LP farm needs.

**`UC_BelowFromEpochs` could not express that, and was rewritten.** Its old body was

```pact
(k:decimal (/ deb-score base-score))
(* d (* k (min base-score (* g dom-factor))))
```

in which `base-score` did **two unrelated jobs**: the dominance figure inside the `min`, *and* the
denominator of the boost carrier `k`. That equals `deb × min(1, point/figure)` **only while the
dominance figure IS the payment basis** — which is the whole defect. In the share form

```
raw = Σ over epochs of  drps_e × deb × min(1, point_e / figure)
```

the units cancel **inside** the `min`, so the only requirement is that `figure`, `g` and `cap`
agree **with each other**, and `deb-score` — denominated in reward tokens — is no longer entangled
with them. *Feeding the old form a converted figure would have multiplied every farm payout by the
conversion factor.*

`<<DFARM-10>>` pins the fix on the real `OuroLpFarm` triplet; `<<DFARM-10b>>` pins that it is **not
vacuous** — that farm's LP prices at **0.0008000169…** WSTOA per unit of score, a factor of
**1,250**, and at a rate of exactly 1.0 the old code would have been accidentally right and
`DFARM-10` could not tell the two bases apart. The rate is **read off SWP, not inferred from the
weight**: at zero stake the weight and the base are both `0.0` and their ratio is undefined, which
is how the first version of that guard managed to be vacuous *and* false at the same time.
`<<DFARM-10c>>` asserts the member's weight **is** the farm's whole denominator, so the
branch-for-branch identity is tested rather than intended.

### 3 — The vault basis, reversed

2026-11-30 ruled dominance on **raw base** (*"boosts buy yield, not dominance"*). 2026-12-03
reverses it to **pre-DEB boosted** for vaults, because the sleeping and frozen weights the `mx-`
multipliers apply **already sit in base** — so base-vs-boosted was never the line between stake and
reward, it was a line between two kinds of reward.

**Pre-DEB, and not the DEB column, for a reason that is pure arithmetic.** `total-deb-score` is
`(base + boost) × Elite-DEB`, and the user's own figure carries the **same** DEB factor, so a ratio
built from the deb columns cancels it exactly:

```
point / figure  =  (g × DEB) / (figure × DEB)  =  g / figure
```

Applying dominance to the **final** score would have **annihilated V55's entire mechanic** — the
DEB term would have had no effect whatsoever — while every assertion in the tree stayed green.

**And "pre-DEB boosted" is the sum of TWO columns, not the one called `boosted`.**
`SCR|T|Score.total-boosted-score` holds the **boost part alone** (`02_SCORE.pact`'s own comment:
*"the boost PART"*), so reading it by itself values a member at its boost and reads **0.0 for every
member with no boost link** — which is most of them. The name of that column is the trap;
`URC_ScoreBoostedTotal` and `URC_UserScoreBoostedTotal` exist so the two-column reading is written
down **once**.

## The three bases, and the one function that chooses between them

| class | `V` (lane side) | user figure | unit |
|---|---|---|---|
| farm (0) | `URC_FarmInjectDenominatorFresh` = Σ `URC_MemberFarmWeight` | `URC_MemberFarmWeight(member) × userBase / memberBase` | **the member's own** — WSTOA for an LP member, capture units for a DSA one |
| vault / treasury (1, 2) | `URHC_SumMemberBoostedScores` | `URC_ScoreEntityUserBoostedWeight` | **pre-DEB boosted score** |

`RPS::URC_UserDominanceFigure` is the **only** place that chooses, and it is reached by **both** the
collect (`URHC_BelowShareOfPayout`) and the preview (`AQP-RPSC::URC_LiveClaimableSplit`) — because
a preview that picks its own basis shows a split the collect will not honour.

`URC_MemberFarmWeight` was **factored out of** `URC_FarmInjectDenominatorFresh`, which carried the
delegation/LP branch inline. Two copies of a valuation whose entire purpose is to be *compared
against itself* is how a divergence stays invisible in both halves while being wrong in the ratio.

**AND THE FIRST ATTEMPT WAS `base × per-LP STOA`, WHICH WOULD HAVE KILLED THE COLLECT.** A
**delegation** member has no swpair — `UR_FVT-SEL|Swpair` answers the `|` sentinel — so pricing per
LP reads `SWP|Pairs` under key `|` and aborts:

```
No value found in table ouronet-ns.SWP_SWP|Pairs for key: |
```

`CustodiansVault-ps_bB-76OYCJ` is a class-0 farm whose **five members are all delegations**, so
every collect on a dominance lane there would have failed. The UI had hit exactly this expression
months earlier and its own comment recorded the rule that saves it: *the bar's weights must be the
SAME expression the denominator is, branch for branch.* The share form obeys that by construction —
and it also fixes `SPLIT|TVL` mode, where a member is worth the whole swpair TVL rather than its
staked part, so a per-LP price would have made the figures sum to **less** than `V`.

**One asymmetry is deliberate and documented.** In `SPLIT|TVL` mode `V` counts the whole swpair TVL
rather than the staked part, so the figures sum to **less** than `V` and every holder reads smaller
than they are. That direction is safe — it sends more of the accrual to BELOW, never less — and the
alternative, valuing one user at a whole pool's TVL, is not a share of anything.

## What is NOT in this round, and why

**`AcquisitionRewardPerShareV15` is not bumped, and that saved seven modules.**

`V` is what crosses the module boundary, not `g`. `RPS::XI_DomRecord` is declared on V15, which is
**live**, so its parameter list is frozen at seven and could not carry a second derivative. Sending
the **primitive** and deriving both in `AQP-DOM` shipped the ceiling without cascading through
AQP-FVT (86 references), AQP-EVCT, TS02-C3 and two AppReads.

**And Pact checks parameter NAMES on `implements`.** Renaming that slot from `g` to `fvt-value` was
tried and the module stopped loading:

```
Module ouronet-ns.RPS does not correctly implement the function XI_DomRecord
from Interface ouronet-ns.AcquisitionRewardPerShareV15
```

So **two names outlive their meanings** for as long as V15 does, and both say so in their own
`@doc`: `XI_DomRecord`'s `g` parameter now carries `V`, and `XI_DomScalar` now **returns** `V`. The
alternative was bumping a live interface to rename one argument.

## One interface in this round must NOT be sent, and the tool said so

`DispenserV11` went live **with V55** (`Deploy/PureV55/SHIPPED.json`, sealed 2026-12-03). V56 ships
`03_DSP+.pact` again *only* because DSP's modref to `AcquisitionDominanceV2` has to become `V3` —
the interface itself is untouched.

**Pact cannot upgrade an interface, even to a byte-identical body.** Re-emitting it aborts the
transaction, and an aborted transaction deploys **nothing** — not "everything except the
interface". Transaction 06 carries **`AQP-EVCT` as well as `DSP`**, so both would have been lost.

It is pinned in `LIVE_INTERFACES` and stripped, which is why transaction 06 got **7.4 KB smaller**
this round rather than larger. Caught by `_liveinterfaces.py --check` against the **assembled
round** in under a second, verified against `Deploy/LIVE-INTERFACES.json` before pinning
(`identical: true`, `live_bytes == repo_bytes == 7404`, 81 signatures matching) — a byte comparison
against `(at "code" (describe-module …))`, not a signature match.

**This is the registry's own pattern running one round later:** an interface you were right to
*send* last time is one you must *pin* this time, and nothing in the source distinguishes the two.

## The new column is guarded, and that is not belt-and-braces

`DOM|T|Epoch` has been **LIVE since PureV52** — `Deploy/LIVE-TABLES.json`, probed 2026-12-03,
carries `AQP-DOM.DOM|T|Epoch: true`. So `cap` is **a column newer than the table**: the exact shape
that **froze chain 0 for ~16 hours on 2026-11-09.**

Every Primal lane reads **epoch 0** today, so no row exists. But *the window between that probe and
this deploy is open, and one inject by the emission cronoton closes it* — and an unguarded binding
aborts **every collect on every dominance lane, permanently, until another round lands.** That
asymmetry is not a judgement call.

`UR_Epoch` therefore reads the row as a **bare `object`** through `try {}` and tests `contains`.
A pre-V56 row reads as **uncapped**.

**The sentinel is overloaded on purpose, and it is stated at both ends:** a negative `g` means
*"no point existed"*; a negative `cap` means *"no ceiling was recorded"*. Without the `>= 0.0`
guard in `UC_BelowFromEpochs`, `min(u, -1.0)` is `-1.0`, the epoch silently becomes a no-point one,
and a legacy row pays **all Raw** on an epoch whose threshold really did bite. It does not error —
it just stops splitting. Pinned by `<<DOM-26b/26c/26d>>`.

**Three idioms do not help here, all three measured** (`_newcolumnsafety.py`): `with-default-read`
defaults an absent **row** and the *binding* is what raises; `(try 0 (at "f" row))` does not catch
it; nor does `(try 0 (with-default-read …))`. Only object + `contains` survives.

**And the bare `object` annotation is load-bearing.** Annotating the binding
`object{AcquisitionDominanceV3.DOM|Epoch}` makes `try`'s own fallback illegal — `{}` fails the
runtime typecheck. Caught by `<<DFARM-9>>`, the one assertion in the tree that reads an epoch row
which does not exist.

**`_newcolumnsafety.py` was not watching this schema** — the *third* time that registry has been
found blind to the schema about to change (the first two were AQP and then DPTF). `03b_DOM.pact` is
now in it, pinned to the **pre-column** interface (`V2`) rather than to whatever is latest: an
older baseline over-reports and never under-reports, while a hand-advanced one silently stops
watching, which is how this gap opened.

## No backfill

| | |
|---|---|
| `DOM|T|Epoch` | **zero rows** — all five Primal lanes at epoch 0. New column needs no repair, and is guarded anyway. |
| `DOM|T|Mint` | untouched. Counters are cumulative and start at 0. |
| `FVT|T|RPS|User` | untouched. `below-share` / `last-epoch` keep their V55 meanings. |
| every other table | untouched. |

**This is the last cheap moment and it will not come again.** The moment one inject flushes on a
Primal lane, `DOM|T|Epoch` has rows and a schema change stops being free.

## Cascade

`AcquisitionDominanceV2 → V3`. **No interface names it**, so the first-order cascade is four
modules: `AQP-DOM`, `RPS`, `AQP-RPSC`, `DSP` (modref only — its own interface is unchanged).

The **dot-pin closure** makes the round eleven, and it is identical to V55's because the seed set
is the same four modules. `_dotpin.py --closure AQP-DOM,RPS,AQP-RPSC,DSP` reports seven more files,
two of them **second order** (`AQP-EVCT` and `AQP-BOOT`, reached through `AQP-FVT`):

```
04b_RPSC.pact (88 sites) · 05_FVT.pact (72) · 06_VCT.pact (72) · 07_MTX-AQP.pact (13)
08_DSA.pact (31) · 08b_EVCT.pact (8) · 09_AQP-INFO.pact (58) · 04_AQP-BOOT.pact (32)
```

A dot call resolves at the **caller's** deploy time and the tree blesses nothing, so a caller
pinned to a superseded hash aborts the moment the callee touches its own tables. `_livemodules.py
--diff` reports every one of those seven **identical to the chain**, which is true and is also the
trap. Shipping only the four would leave every `URCi_` cost preview and `INFO_` reader on the AQP
surface aborting on `hash not blessed` — which is exactly how PureV42 took `CC_Collect` down.

## Verification

| suite | result |
|---|---|
| `modules/AQP-DOMINANCE-E2E.repl` | green — the vault lane still splits two ways (22.267165 Raw / 7.732834 Condensed at `M = 1`), the ceiling is stored and **does not bite** (`<<DE2E-41b>>` asserts so explicitly, so `DE2E-42` keeps measuring the *threshold*) |
| `modules/AQP-DOMINANCE-FARM-E2E.repl` | green — `<<DFARM-10/10b/10c/11>>` pin the three bases on the real `OuroLpFarm` triplet |
| `[6.2.19]_AQP-DOMINANCE.repl` | green — `<<DOM-CAP-01…15>>` the ceiling, `<<DOM-26b/c/d>>` the legacy row |
| `_newcolumnsafety.py --check` | clean, **with `03b_DOM.pact` now in scope** |
| `_dotpin.py --cover` | clean |
| full gate | green |

## Order

Strictly 01 → 07. No init steps, no manual steps, nothing out of sequence.

After the round lands:

```bash
python3 REPL/tools/_registrylive.py --record
python3 REPL/tools/_liveinterfaces.py --seal PureV56
python3 REPL/tools/_livetables.py --probe
python3 REPL/tools/_newcolumnsafety.py --probe
```

Then drop `("2026-12-v56-dominance-ceiling", "Deploy/PureV56")` from `_cutround.py`'s `PENDING`.

## One manual step that is NOT in this folder

**`VestaPower-yyjX6W3vjtLJ` still carries `mx-frozen = 2.998` / `mx-sleeping = 1.999`.** Owner
position, 2026-12-03:

> *"We are already giving extra multipliers for sleeping and frozen tokens I don't think we should
> be weighting them extra again, so VestaPower should be having also 1,0 for both multipliers."*

That is **correct for VESTA and only for VESTA**, and the distinction was verified rather than
assumed: a plain `VST|C_Freeze` is strictly **1:1** — `amount` in, `amount` of `F|dptf` out — so
VESTA's up-to-2.25× uplift comes entirely from the **forge** (`DSP::C_MintFrozenVesta`), which is
Vesta's own mechanic. With dominance now reading the **base** score, where `mx-` lives, `2.998`
compounds on top of a multiplier the forge already paid.

`StoicPower-8dDr4Cq6glCH` and `UnityPower-g7T0BfIwYqWN` are **2.998 / 1.999 as well, and they have
no forge.** Flattening those would remove the *only* reward for locking into those vaults. It is a
separate decision and is **not** bundled here.

It is also **not a config flip** — changing `mx-*` triggers the re-rate/backfill engine across
holders, and `PureV52/17`'s own header says to do it *before any frozen or sleeping position
exists*. `PureV52/17` already flattened `UnifiedMiningIndex-yyjX6W3vjtLJ` (**VestaMinerVault**);
`VestaPower-yyjX6W3vjtLJ` (**VestaMakerVault**, the one carrying a dominance lane) was **not**.
Same block-hash suffix, different scores — which is exactly why it was missed.
