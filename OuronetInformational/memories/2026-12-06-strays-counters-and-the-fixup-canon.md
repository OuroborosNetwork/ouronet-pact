# Strays, lane counters, and why a one-shot cannot be a function

2026-12-06. The V67 round (`Deploy/PureV67`) plus a full measurement of the reward book.
Everything below is read from mainnet, with the reader named. **Three claims in here
CORRECT earlier claims of mine** — those are marked, because the wrong versions were
written down with the same confidence.

## 1. StoicSyntax §7.24 has a SECOND reason, and it is stronger than the stated one

§7.24 forbids a one-shot migration living as a `defun` because Pact can never remove a
definition, so it is permanent dead surface. True, and the gate enforces it.

**The reason it does not state is that the recompute may not FIT IN A BLOCK.** V67's first
cut carried `A_RepairLaneCounters`, which derived its own figure by walking every
(user × member) leg through `URC_LiveClaimable`. Measured against mainnet, one lane per
`/local` call:

| lane | legs | gas |
|---|---|---|
| `SubsidiaryTreasury\|AURYN` | 145 | 265,609 |
| `OuroLpFarm\|OURO` | 27 | 1,317,533 |
| `CustodiansVault\|OURO` | 85 | **4,124,489** |

The StoaChain limit is **2,000,000**. So the admin door would have been **uncallable on the
lane with the most legs** — and note the cost is **not ordered by leg count**, so no
operator could have predicted which lanes worked. A repair that cannot be called is worse
than no repair, because it looks like one.

**The general lesson: a one-shot's figure wants deriving OFF chain anyway.** That is the
mode §7.24 assumes, and it is why the ruling demands the derivation be written down —
`Deploy/PureV67/02_MANUAL_fixup-lane-counters.pact` carries the measurement table, the
`/local` preflight, and the precondition no transaction can check.

**Gate-testing a hand-authored artefact:** `Kursan/dsa-v60-tests.repl` `<<V67-FIXUP>>`
loads the shipped file byte-for-byte under `chain-id "5"` and asserts it no-ops. Pact
compiles BOTH branches of the chain guard, so a typo in the branch that does not run fails
there. That is the bulk of the risk in a hand-authored file and nothing else in the repo
covers it. (The chain-0 half is NOT in the suite: a failing `load` sets the interpreter's
exit code even when `expect-failure` captures the message, so the block passed while the
run returned 1 and everything after it stopped executing. Measured, and recorded in the
file instead.)

## 2. The lane counters: 18 of 30 drifted, and what the repair actually enables

`unclaimed-count` arms the last-claimant dust sweep, which fires at **1**. It is RESTORED
at every accrual to `EarningLegCount + DormantClaimCount` and DECREMENTED per collect.
Three paths change weight without reaching that bookkeeping and **cannot** reach it —
AQP-POOL deploys at 03 and RPS at 04, so that module holds zero references to this one:
`Cp_DrainScoreSlice`, `CCp_BackfillScoreSlice`, the vacate nuke.

Swept all 30 live lanes (`keys FVT|T|RPS|Global`), comparing stored `unclaimed-count`
against the legs with a positive `URC_LiveClaimable`:

**18 store a positive count against ZERO claimable legs.** Seven of those hold real
balances summing to **6,960.448354** tokens — 3,752.37 GAS on SubsidiaryTreasury,
1,684.87 on CompanyShares, 1,406.03 on Snakes, and four smaller. The other eleven hold
floor dust (1e-23 to 3.8e-11). The remaining twelve lanes read 0 and were left alone.

**CORRECTION of an earlier figure:** I had this as *"6,960.45 across 14 lanes"*. The
tokens are across **7** lanes; the drifted counters are **18**; the population is **30**.
The 14 came from a partial sweep.

**REPAIRING `unclaimed-count` TO 0 DOES NOT FIRE THE SWEEP — it arms the FOLD.** The sweep
triggers at 1, not 0. What recovers the money is V67's PHASE 2a stray fold inside
`XI_FvtInjectCore`, which fires only when `unclaimed-count == 0`. The ordering is
load-bearing and verified in source: PHASE 2a reads the count, and
`XI_2|RestoreUnclaimedFromCounts` re-arms it AFTERWARDS. So the fixup is the precondition,
and the inject is the recovery. **I briefly believed the restore would undo the repair and
nearly redesigned around it; it does not, because the fold has already read the zero.**

## 3. The reward book is SOLVENT, and the obvious way to check it is wrong

Summing `FVT|RPS|Global.available-rewards` **plus** `FVT|MemberVault.available-rewards` per
token against `DPTF.UR_AccountSupply` on `AQP|SC_NAME` reports a **272,451-token
shortfall**, almost all of it `StoicismVault|StoicPower|WSTOA` reading 272,101.26 against a
zero pot.

**That sum is a DOUBLE COUNT and the shortfall is not real.** Two independent reasons a
member mini-vault cannot pay what it claims:

1. **The member branch of the sweep is FARM-ONLY** — the condition is
   `(= (UR_FVT|FvtClass fvt-id) 0)` AND `mc == 1`. Every inflated row is a class-1/2
   TREASURY, so that branch can never fire for it.
2. **`UC_CapToPot` clamps every payout to the LANE's `available-rewards`.** A member row
   reading 272,101 against a zero lane pot pays zero.

Reconciled the correct way — `available + zombie + royalty` per token against custody:

| token | book | held | unattributed |
|---|---|---|---|
| AURYN | 57.641146 | 57.641146 | 0.000000 |
| OURO | 59.545815 | 59.545815 | -0.000000 |
| PVESTA | 26.000000 | 26.000000 | 0.000000 |
| WSTOA, UNITY, VST | 0 | 0 | 0.000000 |
| **GAS** | 6,843.261394 | 84,462.930524 | **+77,619.669130** |

**Six of seven reconcile to the cent.** The seventh is a SURPLUS, the direction that cannot
overpay.

**AND THE GAS SURPLUS IS NOW TRACED — it is the contract's own gas float, not stranded
reward money.** `GAS-8Nh-JO8JO4F5` has ticker `GAS` and **name "Ignis"**: it IS the
virtual-gas token (supply 12,696,616). `AQP|SC_NAME` is itself the **IGNIS interactor** for
several legs of this family — stated in four docstrings across `01_ANK`, `02_SCORE` and
`04_RPS` (*"IGNIS interactor = AQP|SC_NAME (pool vault receiver)"*) — so it must carry a
GAS working balance in order to pay them. Ruled out first, in order: `zombie-rewards` 0;
`royalty-rewards` 0 (and the UI's royalty panel reads that same field, so there is no second
store); **`FVT|T|RPS|Stream` has ZERO rows**, so no stream is holding custody; and
**`AQP|T|BenDptfTotal` stakes no GAS at all** — the staked assets are
`F|W|SSTOA-OURO-WSTOA|LP-…` (186,401,948.42), `W|SSTOA-OURO-WSTOA|LP-…` (11,899,762.63),
`STOICISM` (2,303), `B|VST` (60.55) and `F|VST` (5.51). That is why GAS alone is surplus
while every other token matches to the cent.

**The consequence: the stray clamp is INERT ON GAS.** For a GAS lane `held` is dominated by
the gas float, so `min(pot, held)` cannot detect a book-versus-backing divergence there. No
NEW risk follows — `stray` is capped by `pot`, which was built by real injects — but on GAS
the net is decoration, and a divergence would need `A_RepairLanePot` to catch it.

**Consequence for the stray clamp.** PHASE 2a clamps the fold to
`UR_AccountSupply reward-dptf-id AQP|SC_NAME` — the SHARED balance, not the lane's
backing, because custody is one account by design. So `min(pot, held)` compares one lane's
pot against the whole chain's holding of that token and is **looser per lane than the
owner's rule sounds**. It is sound anyway because aggregate custody covers aggregate book
with room. **The condition to re-check is a token going collectively short, not the lane
counts.** Recorded in the code comment at the clamp.

## 4. Item 2's real blocker: the USER-level counter transition has no door

The permanent fix for §2's drift is Talos wrappers around the three paths. The blocker is
NOT what I previously wrote.

**CORRECTION.** I had recorded: *"they need `FVT|StakeSettleBundle` hand-assembled, whose
canonical builder excludes this case by construction."* Both halves are false.
`URHC_BuildStakeSettleBundle` **is** declared on `AcquisitionRewardPerShareV17` and is
already called through `::` from `06_VCT` at ten sites — Talos can reach it today. It is
scoped to the pool's ACTIVE scores, which a drain removes, but the stake flows solve that
by **ORDERING**: snapshot the bundle BEFORE the mutation, apply the transitions after. A
wrapper can do the same, because at build time the score is still active.

**The actual blocker:**

| tier | mover | door? |
|---|---|---|
| MEMBER | `XE_ToggleScoreEntityLink` — moves earning-leg-count, dormant-claim-count and the deb mirror together | **YES**, on the interface |
| USER | `XI_2|BumpSelEarningUsers` / `XI_2|BumpFvtEarningLegs`, via `XI_1|BookUnclaimedForFvtRewardLine` ← `XI_BookStakeUnclaimedCounts` | **NO** — all three `XI_`, internal to RPS, named elsewhere only in COMMENTS |

So the wrappers need a **new `XE_` on RPS**, hence `AcquisitionRewardPerShareV17 → V18` and
the **11** modules that name it: RPS, RPSC, FVT, VCT, MTX-AQP, EVCT, DSA, AQP-INFO,
TS02-C3, O-UI-FOURTEEN, O-UI-FIFTEEN.

**Deploy size is NOT the obstacle and must not be offered as one.** Those 11 are 1,791,293
source bytes, but comments strip at emit — V67 measures the ratio at **0.4906** (565,585
source → 277,456 emitted), putting the cascade near 880 KB: **4 transactions of ~215 KB,
~110,000 gas in size charges.** Cheaper than rounds already sent.

**What is actually hard is the settle logic.** A wrapper that mis-snapshots the pre-state
forfeits rewards **silently** — no abort, no event, a holder simply paid less than earned.
That is a correctness problem bought with an interface bump, and it wants its own round
with its own tests.

### 4a. A BETTER DESIGN FOR IT, and it is already precedented on RPS

Do not build wrappers that ADJUST the counters at each transition. Build a door that
DERIVES them, modelled on **`XE_RecomputeMemberCounts`** (`04_RPS.pact`), whose docstring
is very nearly the specification:

> *"IT IS THE BACKFILL AND THE REPAIR, both. … because it DERIVES rather than adjusts, its
> result does not depend on the counters having been right before — which is what makes a
> drifted mirror recoverable instead of fatal."*

It is a different counter pair (`FVT|T|MemberCounts`, enabled/disabled MEMBERS, for the
farm gate's coherence check), so it does **not** solve §4 — but it proves the SHAPE is an
accepted one on this module: `XE_` + `P|UEV_IMC` + `RPS|XE>WRITE`, and **a heavy scan is
legal in that position** (*"this runs at the top of its own client function, not underneath
another module's capability, so the database is not in the read-only mode that AQP-BOOT's
`GOV|AQP_BOOT_ADMIN` imposes"*).

A derive door needs no pre-state snapshot, no settle bundle and no ordering discipline, so
the silent-forfeiture risk above largely goes away. Talos calls it AFTER a drain, backfill
or vacate.

**Affordability — a LOWER BOUND, not a measurement.** A (users × members) walk of
`URC_UserScoreTripleIsNonZero` costs **91,396 / 113,712 / 187,785 gas** on OuroLpFarm /
CustodiansVault / SubsidiaryTreasury — 22-45x cheaper than the 4.12M `URC_LiveClaimable`
walk, and comfortably inside a block. Called a lower bound because the probe that produced
it was reading rows that **do not exist** (see below), and a present row may cost more.

**THE ARGUMENT PAIRING IS THE TRAP, and it caught me on the first attempt.**
`URC_UserScoreTripleIsNonZero(beneficiary, pool-id, score-id)` reads `SCR|T|UserScore`
keyed by that triple. In `URC_BuildPreScoreNzFlags` the score-ids come from
`AQP-POOL::URC_PoolActiveScoreIds pool-id` — **individual score ids inside one pool, NOT
triplet ids.** A triplet member's user rows live **per RUNG**, each with its own pool. My
probe passed the triplet id as `score-id` and so read absent rows, returning `false`
everywhere: it reported "derived 0 against stored 28" on CustodiansVault and OuroLpFarm,
which looked exactly like catastrophic counter drift and was nothing of the kind.

**That near-miss is the argument for giving item 2 its own round with its own tests.** The
mistake was made in a READ-ONLY probe and caught in minutes by reading the one function
that feeds the real transitions. The same mistake inside a wrapper writes a wrong counter
and nothing anywhere reports it. Independently, note that stored `EarningLegCount` DOES
equal the sum of its per-member `EarningUserCount` on all 14 FVTs — the aggregate is
coherent with its parts, so there is no evidence of drift between those two, and the §2
drift is in `unclaimed-count` alone.

## 5. `A_RepairLanePot`'s §7.24 exemption rested on a FALSE reason

`REPL/tools/_fixupcanon.py` excused it with: the write it performs,
`WU_RpsGlobal|AvailableRewards`, is behind `require-capability (SECURE)`, which a top-level
block cannot acquire, so it **physically cannot** set the field.

**That is wrong.** A top-level block does not need the `WU_` writer — under
`acquire-module-admin` it can `update` the table DIRECTLY, and SECURE never enters the
picture because the capability lives inside the writer, not on the table. **Demonstrated:**
V67 repairs `unclaimed-count` on the SAME row of the SAME table that way, and that field is
guarded by `WU_RpsGlobal|UnclaimedCount` behind the same SECURE. Loaded under chain-id 0 in
a fixture, the write reaches the DATABASE and fails on `No row found during update` — an
error AFTER authorisation, which is the proof authorisation was granted.

The entry stands on the reason the false one obscured: **it is not a one-shot.** The
condition it repairs is one the contract can still ENTER, so the door must stay reachable.
A one-shot retires by being sent once; this does not. The false reason was kept in the file
alongside the correction, because a registered reason outliving its truth is the same rot
the patron-slot registry suffered.

## 6. The live agency fee state, and what V67 repairs

All five agencies on `CustodiansVault-ps_bB-76OYCJ`, measured with the floor derived from
each OPERATOR's Elite tier:

| agency | row | mirror | floor | target | |
|---|---|---|---|---|---|
| MythicUnicorn | 49 | **1** | 46 | 49 | **STALE** — advertises 4.9%, paid 0.1% |
| MultiMarketTranzactions | 11 | **1** | 11 | 11 | **STALE** — advertises 1.1%, paid 0.1% |
| AncientHoldings | 70 | 70 | 2 | 70 | ok |
| DhVision | 50 | 50 | **21** | 50 | ok |
| MikkiMouse | 25 | 25 | 5 | 25 | ok |

Note MythicUnicorn: **49 against a floor of 46 is CORRECT and stays 49.** The floor is a
minimum, not a target (owner, 2026-12-06: *"if the floor is 46 and someone has 49, its
allowed. nobody needs to have the floor"*). What is broken is the MIRROR.

**DhVision's floor is 21 and I first recorded it as 23 — I cannot prove which way that
error went, and the distinction matters enough to write down.** Re-read an hour later the
operator is Elite **5.1**, index **29**, and `max(50 - 29, 1) = 21` is self-consistent. So
either my first reading was a transcription slip, or the tier MOVED between the two reads.
It cannot be settled retroactively. Benign either way: the floor fell, which means the index
ROSE, and a rising tier LOWERS the floor and therefore cannot make a standing fee illegal.
DhVision reads row 50 == mirror 50 and stays "do not touch" under either figure.

**The lesson is about re-reading, not about DhVision.** A floor is DERIVED from a live
Elite tier, so it is not a constant and must never be cached in an instruction. This is
exactly the mechanism the V67 stale check exists for -- *"a tier can FALL, so a fee legal
when set becomes illegal with nobody having acted."* `Deploy/PureV67`'s shipped fixup file
was written to cite only the three clean agencies' ROWS (70 / 50 / 25) and to say they "sit
above their floors" WITHOUT naming a floor, which is why that artefact needed no correction
when this figure moved. Prefer that shape in any future instruction.

**The mirror exists because RPS deploys at 04 and DSA at 08, so RPS cannot reference
forward** — `FVT|AgencyFee` is what the payout reads, `DSA|Agency.fee-per-mille` is what
every screen shows. A false lead, recorded so it is not re-run: the obvious cause is that
the self-service open skips the mirror write. **It does not** — all three writers
(`C_SetAgencyFee`, `C_ReopenAgency`, `C_AdmitAgency`) write both stores unconditionally and
`CC_OpenAgency` reaches the third. The divergence is HISTORICAL; current code cannot
produce it.

**WHO MAY REPAIR: THE VAULT OWNER, as ruled — after a wider version was built and
withdrawn.** Owner, 2026-12-06: *"i as FVT admin, would only be allowed to repair. he is
allowed to set it within its allowed boundries."* Two actions, two parties: the OPERATOR
sets anywhere inside their legal range, the VAULT OWNER repairs and only to the one computed
value.

V67 first shipped it **permissionless**, reasoning from his other remark the same day —
*"i might forget or never realise there is a fee that is stale"* — that handing the repair
to one party only relocates the missing incentive, and that a repair with exactly ONE legal
outcome carries no discretion to abuse, so needs no permission. **That was never ruled on
and still looks sound.** It was withdrawn on **asymmetry, not merit**: an over-tight gate is
loosened by a later round at the cost of one conjunct, whereas a permissionless door, once
live, has ALREADY let anyone write, and Pact cannot un-grant it. Widening past an explicit
ruling nobody confirmed is not a call to make on the deploying side of that asymmetry.

**To adopt the wider reading, delete the `(= executor fvt-owner)` conjunct** — nothing else
in the capability changes. `dsa-v60-tests.repl` `<<V60-04>>` pins which variant is live: it
asserts a STRANGER is refused *even with the mirror desynced* (the assertion that would have
passed under the permissionless gate, and is the whole narrowing), that the VAULT OWNER
succeeds, and that the door shuts on the owner too once nothing is stale. That fixture can
tell the three parties apart only because `<<V60-03>>` moves the vault to EMMA and leaves
the agency with ANHD — owner, operator and bystander as three distinct accounts.

## 7. UI: scientific notation was TWO losses, and the type was the blocker

Owner: *"i dont like that sicentific notation, we need to be displaying the exact decimalic
number."* Screen read `1.2e-23`.

- **Loss A — the string is discarded.** `num()` in `src/lib/aqp/chain.ts` is the dominant
  one; every AQP amount typed `number` traces to it.
- **Loss B — exponential notation.** The damage is in the PRINTING, not the parsing:
  `Number("0.000000000000000000000012")` is a fine double, and `String()` on any double
  below 1e-6 emits exponent form. `toLocaleString`'s `maximumFractionDigits` **caps at
  20**, so a 24-place chain decimal printed as twenty zeros in the very tooltip whose job
  is full precision.

**The structural blocker was `Money`'s `v: number`** — no caller COULD be precise, because
a chain decimal had to be narrowed through `Number()` to be passed at all. Fixing the
decoders alone changes nothing. `Money` now takes `number | string`; `expandExponential`
was added to `src/lib/decimalMath.ts` (which had no exponent expander — nothing in `src/`
could turn `"1.2e-23"` back into digits); `rawDecimal`/`numStr`/`trimDecimal` no longer
emit exponent text, `trimDecimal` being the worst because its trailing-zero regex finds
nothing to strip in exponent text and passed it straight to the DOM.

**Convention to follow:** dual fields — `claimable` + `claimableRaw`, `available` +
`availableRaw`. The number is for predicates (`> 0`, comparisons); the string is for the
screen. V67 added `amountRaw` (royalty pot) and `zombieRaw` to match.

**Also fixed:** a stale score row made MythicUnicorn's panel read
`captured 140,000 / total 140,000 — splits the reward`, which is **indistinguishable from a
genuinely unboosted agency**. `useFvtStaleUsers` membership is the chain's answer for the
signed-in account, and the panel now says so and names the real button (`Unstale all`).
