# PureV55 — the elite-AURYN mining capacity rewrite

**Eight transactions. Eleven modules, two interface bumps, two new tables, NO BACKFILL.**

This round **inverts a sign that shipped in V52**. It is not a correction of a bug in the
arithmetic — the arithmetic was right — it is a reversal of an owner ruling by a later owner
ruling, and both are recorded so the next reader does not take it for a defect.

| # | file | bytes | exec gas | size gas | total | what it deploys |
|---|---|---:|---:|---:|---:|---|
| 01 | `01_deploy.pact` | 59,547 | 20,651 | 3 | **20,654** | `AcquisitionDominanceV2` (interface) · `AQP-DOM` |
| 02 | `02_deploy.pact` | 346,185 | 377,501 | 667,005 | **1,044,506** | `RPS` |
| 03 | `03_deploy.pact` | 62,240 | 152,430 | 4 | **152,434** | `AQP-RPSC` |
| 04 | `04_deploy.pact` | 326,336 | 347,555 | 441,191 | **788,746** | `AQP-FVT` |
| 05 | `05_deploy.pact` | 328,529 | 474,738 | 462,368 | **937,106** | `AQP-VCT` · `MTX-AQP` · `AQP-DSA` |
| 06 | `06_deploy.pact` | 276,933 | 167,520 | 139,828 | **307,348** | `AQP-EVCT` · `DispenserV11` (interface) · `DSP` |
| 07 | `07_deploy.pact` | 294,177 | *unmeasured* | 213,419 | **213,419+** | `AQP-INFO` · `AQP-BOOT` |
| 08 | `08_MANUAL_create-capacity-ledger-tables.pact` | 6,031 | — | — | small | `DOM|T|Mint` · `VestaForge|Ledger` |

**~3.46M gas for the round**, largest transaction **52% of a block**. Transaction 07 reports zero
exec gas because AQP-INFO and AQP-BOOT sit in **no deploy chain** — the planner has nothing to
measure them with, not because they are free. Their size charge is real and their exec cost is
roughly a quarter of a million; 07 is still the second cheapest transaction here.

## Why this round exists

Owner ruling, 2026-12-02:

> *"The purpose of the elite account is to increase the mining capacity with Vesta tokens. This
> means someone with a high elite account should be able to mint more vesta tokens that someone
> simply splitting. Thats what would make splitting into multiple accounts the liquidity not
> worth it."*

V52 shipped `m_u = (10 − EliteTierMajor)/10`. A **higher** Elite tier gave a **lower** Dominance
Point, so an elite-AURYN holder reached dominance *sooner* and could mint **less** Sleeping and
Frozen VESTA than a stranger at the same stake. That was also an owner ruling, on 2026-11-30, and
the reasoning on record was that an elite holder *"is already a whale and already enjoys the
higher Frozen multipliers."*

**It paid for account-splitting twice over.** N accounts each got a smaller share *and* a bigger
point. Measured against the real `CT_ET` brackets: 67,600 elite AURYN on one account gave `0.3 g`;
split 644 ways — each account under the 105-AURYN class-2 entry, so each at `m_u = 0.9` — it gave
`644 g`. **A 2,147× gain for splitting**, and worse the harder you split.

## What ships: two terms where there was one

**`m_u` becomes DEB**, clamped to `[1.0, 4.71]` (`AQP-DOM::UC_DominanceDebFactor`):

| elite AURYN | 0 | 100 | 600 | 1,650 | 6,700 | 17,100 | 116,600 | 166,600 |
|---|---|---|---|---|---|---|---|---|
| `m_u` | **1.00** | 1.07 | 1.21 | 1.47 | 1.85 | 2.59 | 4.50 | **4.71** |

Higher DEB ⇒ **wider** point ⇒ more of a collection arrives as free Raw.

**And a new capacity multiplier scales the WHOLE collection** (`UC_EliteMultiplier`):

```
M = 1 + 0.5 × log₂( 1 + floor(native elite AURYN) / 10,000 )
```

| native EA | 0 | 10,000 | 30,000 | 70,000 | 150,000 | 310,000 | 630,000 | 1,051,213 |
|---|---|---|---|---|---|---|---|---|
| `M` | **1.000000** | 1.500000 | 2.000000 | 2.500000 | 3.000000 | 3.500000 | 4.000000 | **4.364785** |

That is the owner's own step ladder — widths 10k, +20k, +40k, +80k … each worth `+0.5×` — in
closed form. Doubling step widths with a constant increment **is** a logarithm, so it reproduces
the ladder *exactly* at every band edge (pinned one by one by
`[6.2.19]_AQP-DOMINANCE.repl` `<<DOM-EM-1..7>>`), never deviates more than `+0.043×` inside a
band, and needs **no `CT_` table** — so the question *"how many steps do we define"* stops
existing.

Read it as: **your stake decides how much you earn; your elite AURYN decides how much of it comes
out free, and how much there is.**

## 🔴 Two different elite-AURYN numbers feed one formula

This is the one defect the change was most likely to ship, so it is stated three times in the
sources and once more here.

| term | reads | which elite AURYN |
|---|---|---|
| `m_u` (the Dominance Point) | `DALOS::UR_Elite-DEB` → `ELITE::URC_EliteAurynzSupply` | **six buckets**: native + frozen + reservation + vesting + sleeping + hibernation |
| `M` (the capacity multiplier) | `DPTF::UR_AccountSupply` on the elite AURYN id | **native only** |

Owner: *"no freezing or sleeping elite auryn counts for the elite auryn number."*

So **frozen elite AURYN buys STATUS and no CAPACITY.** A TITAN whose whole holding is frozen sits
on the same multiplier as a NOVICE with nothing. Reading the six-bucket figure for `M` would not
error — it would silently count frozen elite AURYN twice, which is why no assertion on
`UC_EliteMultiplier` alone could catch it and why the reader carries the warning in its own
`@doc`.

## The DEB floor is 1.0 because DALOS says so

**CORRECTED after review.** The first version of this section — and of the function's own
`@doc` — claimed *"an account that has never been Elite-fixed reads 0.0 there"*, and that a
factor of 0.0 would send every untouched account's whole accrual to Condensed. **Measured: it
does not.** `DALOS::UR_Elite` defaults an absent row to `DALOS|PLEB`, whose `deb` is **1.0**
(`01_DALOS.pact:795`), so an untouched account already reads exactly the floor and the clamp
never fires for it.

**What is true is stronger.** `deb < 1.0` is how DALOS *itself* encodes *"this account does not
exist"*: the only `0.0` anywhere is the `DALOS|VOID` sentinel, and
`UEV_EnforceAccountExists` **is** the test `deb >= 1.0`. So the real invariant is that every
existing account has `deb >= 1.0`, this clamp is **defence in depth** rather than a live rescue,
and its *value* is forced — 1.0 is DALOS's own figure for "exists and unremarkable", which is
exactly the owner's base case: *"someone holding no Deb and no elite auryn works with the normal
dominance point."*

**Keep it anyway, and the floor is the reason.** A factor below 1.0 would make `min(base, g × m)`
*shrink* rather than grow — the inverted sign this whole change exists to remove. The clamp makes
that unrepresentable instead of merely unintended. Pinned by `<<DOM-5>>`/`<<DOM-6>>`.

## The last-claimant sweep dust now pays as BELOW — owner ruling, 2026-12-02

> *"the last claimant sweep dust always has to be claimed as the below token, not the above
> token. so this needs to be fixed."*

Found by an adversarial review of this round's own diff. `URC_CollectClaimableRewards` pays a
**last claimant** (global unclaimed-count 1, or member count 1 on a farm) the whole lane
remainder — `available-rewards`, which exceeds their own accrual by accumulated per-inject floor
dust. `XI_1|DominanceSplitPay` derived the ABOVE leg as `payout − below`, so **every unit of that
dust became Condensed**, for a staker who may be entirely *beneath* their Dominance Point. Raw
reaches `C_MintFrozenVesta` at up to 2.25× where Condensed reaches only `C_MintBlessedVesta` at
1:1, so it cost the longest-staying staker real value.

**It shipped with the dominance lane in V52 and is live today** — but no Primal lane has ever
opened an epoch, so no collect has taken that branch.

**The fix inverts which leg is derived**, which is smaller than the proportional split I had
scoped before the ruling:

```pact
(own        (URC_UserOwnClaimable collector …))                 ;; NOT payout
(own-above  (- own (URHC_BelowShareOfPayout collector … own)))
(above-base (if (> own-above payout) payout own-above))         ;; clamp: raw-base >= 0
(raw-base   (- payout above-base))                              ;; absorbs the dust
```

ABOVE is the collector's **own** above-dominance share and nothing else; BELOW is the remainder,
so the dust falls to Raw **by construction**. The two still sum to `payout` exactly, so
conservation is untouched — and **off a sweep nothing changes at all** (`payout = own`, so this
reduces bit for bit to the previous form). Every pre-existing assertion stayed green, which is
the evidence for that claim rather than the assertion of it.

`own` is **recomputed, not threaded**: PHASE 1.1 runs before any settle, so a fresh read is
bit-identical to what `URC_CollectClaimableRewards` derived one frame up — and both now go through
the same new `URC_UserOwnClaimable`, so there is no second copy to drift. That reader is
**module-only**, because `AcquisitionRewardPerShareV15` is live and an interface cannot be
changed; the interface block is byte-identical and its `LIVE_INTERFACES` md5 pin still matches.

### The fixture had to be BUILT, and that is why the defect survived

The suite had run green over four injects with **`dust = 0` throughout** — the vault's divisor was
`60 + 100 = 160 = 2⁵ × 5`, so every inject amount divides exactly in decimal and no dust could
arise. Staking one more unit makes it `161 = 7 × 23`; `10/161` repeats, and the per-user floors
leave a genuine remainder of `1e-24`. The magnitude is irrelevant — the assertion is **binary**
(does the Condensed leg mint at all).

**Mutation-tested**, `TX-DE2E-06` / `<<DE2E-50..58>>`:

| | below | above |
|---|---|---|
| fixed | +44.550255192546583850931678 | **+0.0** |
| pre-ruling form restored | +44.550255192546583850931676 | **+0.000000000000000000000002** |

`<<DE2E-53/54/55>>` go red on the unfixed module; the three preconditions stay green in both, so
they are genuine guards and not the thing under test.

**And why nothing caught it before:** every assertion on this path compared the minted pair
against `URC_LiveClaimableSplit` — and the preview had the **same** blind spot, since its total
comes from `URC_LiveClaimable`, which has no sweep branch either. **Both sides of the cross-check
were derived from the same narrower quantity**, so they agreed and were both wrong.
`DEFECT-LEDGER` **§8.62**.

## The reframe that came with it: Dominance is an AQP algorithm, not a VESTA feature

Owner ruling, 2026-12-02, after reading the mechanic back:

> *"this is not unique to Primal raw condensed vesta, but is rather the Dominance Point mechanic
> … this now settles the Dominance design as its own AQP algorithm for earning that ties into the
> Elite Account, and should be treated as such, which I think might mean updating some pact
> code."*

It did. `03b_DOM.pact` was **written as though Primal VESTA were the mechanic** — its file
header, its interface `@doc`, its module `@doc`, the `DOM|Epoch` and `DOM|Mint` schemas and four
readers all named VESTA. Nothing in the *code* was wrong; the module genuinely is token-agnostic
and always was. What was wrong is that a reader could not tell, and the next dominance lane would
have been built by someone who thought they were extending a VESTA feature.

**No behaviour changed.** The prose now says what the code does: a `DOMINANCE_SPLIT` lane names a
REWARD, a BELOW and an ABOVE token; arm `(A, B, C)` and every property holds unchanged, including
its own automatically-created `DOM|T|Mint` row (keyed by reward token, `with-default-read`, so no
arming step). The class asymmetry is stated where the algorithm is defined: a **farm** derives
`fvt-value` from the **WSTOA-equivalent** worth of LP staked across its aggregated scores, a
**vault** from aggregated **raw base scores** with no conversion.

### And three functions in this module are not part of it

`UCv_SleepingMultiplier`, `UC_MaxSleepYears` and `UCv_FrozenMultiplier` are the **VESTA Forge's**
uplift schedules. **Measured, not assumed: one caller each, all three the same one**
(`03_DSP+.pact`), and nothing in the dominance half of the module calls any of them.

They are here for **deploy order**: the forge is citizen code in `Stage_Z`, a sovereign module
cannot call into it, and these are sovereign economics keyed on the Elite tier. A new quarantine
banner above them records that, **and records that this round is the cheapest moment to move
them** — all three are declared on `AcquisitionDominanceV2`, which is not yet on chain, so after
this ships a relocation costs a V3 bump.

**I did not move them, and the reason is a boundary question rather than a byte count.** Their
only consumer is `03_DSP+.pact`, which would co-locate them with the forge — but that is a
**citizen** module, and putting the VESTA uplift schedule there moves sovereign economics out of
sovereign space. A sovereign home of their own means a new module in a deploy chain with no room
for one. That is an owner call, so it is stated rather than taken.

## And a dominance lane now needs three FRESH tokens — owner ruling, 2026-12-02

> *"you need 3 tokens to use a dominance split. and i think we should enforce these 3 tokens
> cannot be a part of any autostake pair … so they need to be new tokens. also LP tokens also
> cant be used for this."*

`UEV_RewardLinkShape` refuses, per token and naming the offender: any `S|`/`W|`/`P|` (LP) or
`F|`/`R|`/`B|` (Frozen/Reservation/Blessed variant) prefix, and any token that is already an RT or
RBT of an Autostake pair (`DPTF::URC_IzRT` / `URC_IzRBT` — O(1) and authoritative, since DPTF
records the atspairs itself and restores the `[BAR]` sentinel when the last one is removed).

**The prefix list is copied from `ATS|C>ISSUE`**, which refuses exactly those six for a pair's own
RT and RBT. A dominance lane is the third mechanism to need the rule and the second to state it;
if a fourth appears the list should become a shared constant rather than a third copy.

**It is not optional defence.** A collect burns the reward token and **mints** the splitees in
amounts AQP decides, scaled by `M` and so unbounded above the nominal — and `AQP|SC_NAME` holds
**autonomic** mint and burn on every token, so no gate exists downstream of this one.

### It refused the test fixture, and that is the finding

Both dominance suites armed their lanes with existing fixture tokens, and
**`AURYN-98c486052a51` is a reward token of an Autostake pair** there. They had been minting
splitees against an ATS-paired token for as long as they existed.

**Checked against mainnet before changing anything**, because a rule that refuses what the owner
has already armed is a wrong rule and not a found defect: `PVESTA`/`RVESTA`/`CVESTA-U5CAW3ZhwPuD`
all answer **false** to `URC_IzRT` and `URC_IzRBT` and carry no forbidden prefix. **Production was
already compliant; only the fixtures were not.** Both suites now issue three fresh tokens and mint
only the lane token — because an inject *transfers* it from a holder while the splitees are minted
from nothing, which is the mechanic's own asymmetry in one line.

### Mutation-tested, with the two halves independently attributable

| mutation | result |
|---|---|
| delete the **prefix** refusal | `DE2E-9b`, `9c` **RED**; `9d`/`9e`/`9f` green |
| delete the **Autostake** refusal | `DE2E-9d` **RED**; `9b`/`9c`/`9e`/`9f` green |

In each case the un-refused call *succeeds* and names the lane that should never have existed.
**No LP token exists in that chain** (measured: the only prefixed tokens before `[6.2.4]` are
`F|VST` and `R|OURO`), so the refusal is shown against a real Special token and the LP half is
pinned at the **constant** by `<<DE2E-9f>>` — which fails if anyone trims those three prefixes out.

**Existing lanes are unaffected:** this validates at ARM time only, nothing re-validates a lane
that already exists, and this round arms none.

## Why ELEVEN modules when only four changed

First-order cascade is four: `AcquisitionDominanceV1 → V2` and `DispenserV10 → V11`, and **no
interface names either**, so AQP-DOM, RPS, AQP-RPSC and DSP.

The other seven are the **dot-pin closure**, and none of them changed shape — `_livemodules.py
--diff` reports every one **identical to the chain**, which is true and is the trap. A cross-module
call in dot notation resolves at the **caller's** deploy time, the tree contains zero `bless`
forms, and a caller pinned to a superseded hash aborts the moment the callee touches its own
tables:

```
Execution aborted, hash not blessed for module: ouronet-ns.RPS
```

`_dotpin.py --closure AQP-DOM,RPS,AQP-RPSC,DSP` names seven files, **two of them second order**
(`AQP-EVCT` and `AQP-BOOT`, reached through `AQP-FVT`). Shipping only the four would leave every
`URCi_` cost preview and `INFO_` reader on the AQP surface aborting — which is exactly how PureV42
took `AQP-FVT|CC_Collect` down on mainnet. `--cover` confirms the round contains its own closure.

## Transaction 08 is hand-authored, and the planner cannot emit it

`NEW_MODULES` is **per-module**: listing AQP-DOM or DSP there would un-suppress *all* of their
create-tables and abort the transaction on the first that already exists. So both new tables come
out into their own file, which is the repair the last three rounds that added a table to a live
module all took.

Caught by `_livetables.py --check`, which reported both as *"UNVERIFIED — its create-table is
suppressed and no probe covers it"*. They are now in that tool's `SHIPPING` queue, which
**expires itself** the first time a later probe finds them live.

**Order:** after both module batches, because the forms name `ouronet-ns.AQP-DOM.DOM|T|Mint` and
`ouronet-ns.DSP.VestaForge|Ledger`. There is no deadline on the other side — both readers default
to zero, so until it runs every ledger figure reads `0.0` and the expansion readers answer `1.0`.
The **writes** need the table, and both are user-driven (a dominance collect, a forge), not
scheduled.

## One test had to be re-staged, and the reason IS the mechanic

`<<DE2E-17>>` used to assert that both halves of ANHD's split were non-zero, and **it passed** —
under the old factor his tier-7 holding gave him a point of `g × 0.3 = 12.675` against a base
score of 60, so he was dominant. Under DEB 4.29 his point is `g × 4.29 = 181.25` and the whole
vault's base score is 100: **he cannot be dominant there at any share.** That is correct, and it
is the owner's own OuroLpFarm case.

Small pools have very large thresholds (42.25% at `V = 100`), so `threshold × DEB` can exceed 100%
of the pool — and then nobody is dominant and everybody collects Raw. **That is not an error**; it
is the documented meaning of *"no dominance point"*, reached by arithmetic instead of by a
sentinel. The 90% clamp discussed in conversation was **deliberately not added**: it would be a
knob whose only effect is to make the largest holder in a tiny pool collect some Condensed.

Genuine two-leg coverage moved to a new `TX-DE2E-05`, driven by **EMMA**, who holds no elite AURYN
— DEB 1.0, `M` 1.0, point `= g` itself. She stakes 60 more to reach 100 of 160; the threshold
*falls* as the vault grows (38.35% at 160), so the gap opens from both directions, and she lands at
`g = 61.34` against a base of 100 → **22.27 Raw / 7.73 Condensed**. Because her `M` is exactly 1.0
that transaction is also the regression pin for *"the multiplier does not disturb an account that
has none"*, which no assertion on ANHD can reach.

## No IMC registration is owed — asked of the chain, not assumed

`XE_BumpMint` is a **new `XE_` behind `P|UEV_IMC`**, called from RPS, which is exactly the shape
`HOW-DEPLOY-ROUNDS-WORK.md` item **9a** warns about and which `DEFECT-LEDGER` §8.57 records V52
being declared ready without. **The gate cannot tell you** — the REPL replays
`AQP-BOOT::C_Step0_WireImcAndGovernor` from scratch every run, so a from-scratch chain wires it
correctly and an upgraded chain may not.

And it cannot be inferred from behaviour either: no inject has opened an epoch on any Primal lane,
so `XE_WriteEpoch` has **never been exercised on mainnet**. So it was read directly:

```
(map (lambda (g:guard) (format "{}" [g])) (ouronet-ns.AQP-DOM.P|UR_IMP))
  => ['CapabilityGuard {name: ouronet-ns.AQP-DOM.SECURE, ...}',
      'CapabilityGuard {name: ouronet-ns.RPS.SECURE,     ...}']
```

`RPS.SECURE` is live in AQP-DOM's imported-policy list, which matches `_impdiff.py`'s intended
composition exactly (`AQP-DOM (1): ouronet-ns.RPS.SECURE`). **An IMP list is per-MODULE, not
per-function**, so the registration V52 made for `XE_WriteEpoch` covers `XE_BumpMint` with no
further step. Nothing is owed.

## Verification

| check | result |
|---|---|
| `_livesurface.py --round Deploy/PureV55` | **clean** against 514 live names — versions, upgrade-mode, interface re-sends |
| `_liveinterfaces.py --check` | **clean** — emits 2 interfaces, neither already on chain |
| `_livesandbox.py --round Deploy/PureV55` | **ROUND OK** — 7 transactions composed clean against **live** source |
| `_dotpin.py --cover` | **clean** — the round contains its own closure |
| `_livetables.py --check` | **clean** — both new tables queued behind transaction 08 |
| `_cutround.py --check-pending` | **fresh** — the folder matches the generator byte for byte |
| `_gate.py` | **green**, 42,048 assertions, 0 broken |

Three interfaces had to be pinned in `LIVE_INTERFACES` before this round was sendable —
`AcquisitionRewardPerShareV15`, `AcquisitionFarmsVaultsTreasuriesV11`, `AcquisitionVacateV12`.
All three went live with V52 and are **co-hosted** in files this round must ship for the dot-pin
closure; none of them changed. Verified both ways before pinning, as that registry requires:
`(at "code" (describe-module …))` against mainnet is byte-identical to the tree block — 18,601 B,
19,257 B and 7,466 B, not one character different. Unpinned, transactions **02, 04 and 05 would
each abort and deploy nothing**, taking RPS, AQP-FVT, AQP-VCT, MTX-AQP and AQP-DSA with them.
`_liveinterfaces.py --check` and `_livesurface.py --round` named all three independently.

## After it lands

```bash
python3 REPL/tools/_livetables.py    --probe   # both new tables -> EXISTING, SHIPPING goes stale
python3 REPL/tools/_liveinterfaces.py --probe
python3 REPL/tools/_liveinterfaces.py --seal              # writes SHIPPED.json
python3 REPL/tools/_registry.py      --probe
python3 REPL/tools/_registrylive.py  --record
python3 REPL/tools/_schemadrift.py   --probe   # must stay 0 drifted -- this round adds no field
```

Then **drop the `PureV55` entry from `_cutround.py`'s `PENDING`** — a sealed round's folder is a
historical artefact and re-cutting it would rewrite what was actually sent.

## Still open, and NOT shipped here

- **The sampling vector.** `M` is read at **collect**, so a long unsettled window is scaled at the
  multiplier held *then* — an account can buy elite AURYN immediately before claiming. The
  mitigation is a latched `min(m_at_last_settle, m_now)` on `FVT|T|RPS|User`, which already carries
  `below-share` and `last-epoch`. **Needs an owner decision.** `SPEC-vesta-elite-capacity.md` §5.
- **Spreading elite AURYN itself is not closed, and cannot be inside one formula.** Any per-account
  formula with `M(0) = 1` hands every account one unit of multiplier weight for free, so N accounts
  collect N of them. The only closure is `M(0) = 0` — no elite AURYN, no VESTA — which the owner
  ruled out (*"anyone must be able to collect raw with what they stake"*). The deterrent is
  deliberately spread across DEB, dispo capacity, the forging multipliers and the 10% elite-AURYN
  transfer fee. §3.3 has the measured cross-system cost. **Do not reopen it in this module.**
- **`DEFECT-LEDGER` §8.60** — the base-score-vs-WSTOA unit mismatch on class-0 farms. Independent
  of this round and still OPEN.
- **The published 4.56% figure is now wrong, not stale.** It was `15.206151 × 0.3`. The gitbook
  page is the emission agent's to correct; `<<DOM-2>>` was restated as the arithmetic identity so
  the external check on the *curve* survives without asserting a factor the module no longer has.

**Full derivation, the seven proposals that were measured and discarded, and the Sybil theorem:**
`OuronetInformational/SPEC-vesta-elite-capacity.md`.
