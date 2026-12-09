# RPS strays and dust — root cause, and the fix

Owner requirements, 2026-12-05/06, verbatim:

1. *"when i inject a token, and everybody else already collected, and that tokens still exists
   as positive non zero balance written for the ledger, and also exists on the account
   physically, then that amount ... must be 'brought in', together with the injected amount, to
   all the stakers."*
2. *"Collect must sweep the dust, when the last actor collects the last lane for a given token."*
3. *"After Evict successfully fires, all involved FVTs must read 0 on their supply."*

Plus: *"i dont like that scientific notation"* — `1.2e-23` on screen (UI, separate section).

---

## 1. WHAT IS ALREADY PROVEN CORRECT — do not re-litigate this

Two live experiments, measured against baselines:

| test | injected | distributed | retained |
|---|---|---|---|
| `SubsidiaryTreasury` AURYN (class 1, single-tier) | 10 | 9.99999999999999999999996 | **4.0e-23** |
| `OuroLpFarm` OURO (class 0, two-tier, multiplet ladder) | 10 | 9.999999999999999999999985 | **1.5e-23** |

The reward split arithmetic is **sound**, on both the single-tier treasury path and the
two-tier farm path, including the multiplet ladder `F|OURO|AURYN|ELITEAURYN`. Tier-2 handed the
member *exactly* `10.000000000000000000000000`. The retained amounts are `floor(weight x Δrps)`
at 24 dp across 145 and 28 legs respectively.

There is no bug in the reward maths. The problem is entirely in **what happens to the remainder.**

## 2. ROOT CAUSE

The last-claimant dust sweep is gated on `unclaimed-count == 1`. That count is a MAINTAINED
counter, reconstructed at accrual by `XI_2|RestoreUnclaimedFromCounts` (`04_RPS.pact:5645`) as:

```
restored = UR_FVT|EarningLegCount(fvt) + UR_FVT-RG|DormantClaimCount(fvt, dptf)
```

and decremented per leg at `04_RPS.pact:4318`, guarded by `(> payout 0.0)`.

**Both inputs are themselves maintained counters, and they drift.** Measured on mainnet
2026-12-06, immediately after a full successful evict of `OuroLpFarm`:

```
legs (present users x members)      27
legs with positive claimable         0
claimable-sum                        0
pot (available-rewards)        2.7e-23
EarningLegCount                     28      <- one phantom leg
stored unclaimed-count               1      <- 28 restored, 27 decremented, stuck
```

27 legs exist, `EarningLegCount` claims 28. The restore writes 28; the evictor collects and
decrements 27 times; the lane sticks at 1 forever, because the 28th leg belongs to no present
user and therefore can never be collected and never decremented.

Same shape on `SubsidiaryTreasury|AURYN`: restored 115 (112 + 3), evictor ran 82 transactions,
stuck at 33 against **0** truly-claimable legs.

### Both failure directions are live, and the second is dangerous

- **Drift UP** — the sweep can never fire, dust strands permanently. This is the 44.52 AURYN,
  the 54.19 OURO on `CompanySharesTreasury`, the 3.8e-11 WSTOA.
- **Drift DOWN** — `== 1` fires while others are owed and the claimant sweeps the whole pot.
  `OuroLpFarm|OURO` sat at **1 against 28 earning legs** before the 2026-12-06 inject. The
  restore corrected it to 28 before any payout, which is the only reason it was harmless.
  The schema comment at `00_AQP-SCHEMAS.pact:591` warns of exactly this.

**Conclusion: a counter of LEGS is the wrong gate.** It is a proxy for the question that
actually matters, and the proxy is reconstructible only from other proxies.

## 3. THE FIX — gate on an exact quantity, not a counted one

Add ONE decimal column to `FVT|RPS|Global`:

```
outstanding:decimal   ;;[M] exactly what the index has promised and not yet paid out
```

Every operation that changes it is already O(1):

| event | change |
|---|---|
| inject / stream release | `outstanding += Δrps * divisor` (what the index just promised) |
| payout to a leg | `outstanding -= payout` |
| bank / settle at unstake | **no change** — value moves index→pending, both inside outstanding |

Then, exactly and in O(1):

```
stray = available-rewards - outstanding
```

`stray` is the accumulated per-leg floor residue plus the inject-side remainder
(`amount - floor(amount/divisor)*divisor`, currently discarded by
`UC_ComputeInjectGainedRps` at `04_RPS.pact:940`). It is the money nobody can claim, computed
rather than inferred.

### This answers all three requirements with one mechanism

**(1) Inject sweeps strays.** In `XI_1|InjectRewards` (`04_RPS.pact:~5438`), before
`XI_DistributeInjectAmount`:

```
stray = available-rewards - outstanding
if (and (> stray 0.0) (> divisor 0.0)):
    bump current-rps by (stray / divisor)      ;; index only -- tokens are ALREADY in the pot
    outstanding += floor(stray/divisor) * divisor
```
Then the existing `XI_DistributeInjectAmount(amount)` runs untouched. Additive, no behaviour
change when `stray == 0`.

**(2) Collect zeroes the lane.** At `04_RPS.pact:4318`, replace the counter decrement's role:

```
if (= outstanding 0.0) and (> available-rewards 0.0):
    pay available-rewards to this claimant     ;; the true last claimant
    available-rewards := 0.0
```
This is the `gc == 1` branch with an exact gate instead of a counted one. It cannot fire while
anyone is owed, because `outstanding > 0` is precisely "someone is owed".

**(3) Evict zeroes the lane.** Falls out of (2) for free — the evictor's last leg IS the last
claimant, so the same condition fires. No evict-specific code, and the invariant
"after an evict every lane reads 0" becomes checkable:
`assert available-rewards == 0 OR outstanding > 0`.

### What to do with `unclaimed-count`

Keep it — `URH_` readers and the UI use it — but **stop gating payouts on it.** It becomes
descriptive. That removes the drift-down hazard entirely without a migration of its own.

## 4. MIGRATION — the one thing that must not be got wrong

New rows get `outstanding = 0.0`. Existing rows must NOT: a 0 on a lane with real outstanding
claims would make the whole pot read as stray and be swept away from the people owed it.

Backfill, one-time admin op, O(n) per lane and that is acceptable because it runs once:

```
outstanding := Σ over legs of URC_LiveClaimable(leg)
```

**Measured today, the lanes that matter all read Σ claimable = 0**, so their entire pot is
genuinely stray and would be swept into the next injection — which is the owner's requirement
(1) delivering the 44.52 AURYN, the 54.19 + 5.36 OURO and the 3.8e-11 WSTOA back to stakers.
Do not assume that stays true; re-measure at migration time.

## 5. WHERE THE STRANDED VALUE IS, 2026-12-06

```
OURO   59.545814620690517354586968   CompanyShares 54.1895…  Snakes 5.3563…  (+2 dust lanes)
AURYN  57.641146090504672070608803   Subsidiary    44.5220…  Snakes 13.1192… (+1 dust lane)
PVESTA 26.000000000000000000000028   VestaMaker 26 ZOMBIE — legitimate escrow, not stranded
GAS    84301.370444243453008933074364  mostly GAS_QUARTER interactor fee income, NOT a stray
```
Every figure reconciles exactly to the `AQP-SCNAME` account balance. Nothing is missing; it is
all present and unclaimable.

## 6. SEPARATE, SMALLER: the scientific notation

`1.2e-23` is JavaScript's `Number` formatter. The chain sends `{"decimal": "0.0000…012"}` as a
STRING; by the time it prints in exponent form it has usually already been through `Number()`,
which holds 15–17 significant digits — so a 24-dp chain value is **lossy before it is
displayed**. Fix at the source (keep the string / use a decimal type through the lane readers),
not with a formatter, or the screen shows a rounded reconstruction of an already-damaged value.

## 7. NOT YET INVESTIGATED

- The member mini-vault ledger is inflated on 8 lanes — `StoicismVault|WSTOA` reads
  `272883.39` against a global pot of `0`. `04_RPS.pact:2503` states as an invariant that a
  class≠0 mini-vault "is never funded"; `XI_2|SettleMemberTier2` (`:4848`) credits it
  unconditionally, and the chain agrees with the code, not the comment. Currently inert (the
  member branch is farm-only and everything clamps to the global pot via `UC_CapToPot`).
  Suspected cause: the clamp at `05_FVT.pact:5064`, `new-ma = max(0, ma - payout)`, discards
  the negative remainder and ratchets upward.
- DPSF/DPNF collectable custody at `AQP|SC_NAME` (454 + 16,799 tracker rows) is unreconciled.

---
---

# V67 WORK ORDER — written 2026-12-06 after enumerating every site

Everything below is measured or read from source. Nothing is assumed.

## A. THE COMPLETE MONEY SURFACE — three sites, and that is all

Grepped for every writer of `available-rewards`, global and member:

| # | site | what it does |
|---|---|---|
| IN | `04_RPS.pact:5293` | `XI_DistributeInjectAmount` flush — `available += (eff - royalty)` |
| OUT | `05_FVT.pact:5073-5074` | the ONLY payout. `new-ar = ar - payout`, and the member vault beside it |
| ADMIN | `04_RPS.pact:6448` | `A_RepairLanePot`, the existing manual override |

There is exactly ONE payout site. Both the global pot and the member mini-vault are
decremented together there. This is the single most important fact in this document: the
`outstanding` ledger has three touch points, not a scattered set.

NOTE the pot is decremented FROM OUTSIDE RPS, through `XE_RpsGlobal|AvailableRewards`
(`04_RPS.pact:6457`), an `XE_` door behind `P|UEV_IMC`. FVT calls it. That shapes the design
below.

## B. THE DESIGN — and it needs NO interface change

### B1. A new TABLE, not a new column

Do NOT add `outstanding` to `FVT|RPS|Global`. That schema lives in `AcquisitionSchemasV10`, a
LIVE interface named by 11 modules — and the codebase already records why a new field on a live
table is the wrong move (`00_AQP-SCHEMAS.pact:452`, the `DSA|AgencyAdmin` note):

> *"a new field on a LIVE table leaves every existing row without it, and `with-default-read`
> defaults an absent ROW, not an absent FIELD. A field would need a backfill transaction over
> every agency that already exists; a new table needs none."*

So, module-local to RPS:

```pact
(defschema FVT|RPS|Outstanding
    @doc "Key = <FVT-ID> | <DPTF-ID>. What the index has PROMISED and not yet paid."
    seeded:bool          ;;[M] false = never seeded; the sweep REFUSES to fire
    outstanding:decimal  ;;[M] exact, maintained O(1) at the three sites above
    fvt-id:string
    dptf-id:string)
(deftable FVT|T|RPS|Outstanding:{FVT|RPS|Outstanding})
```

A missing row reads `{seeded: false, outstanding: 0.0}` through `with-default-read`. **The
sweep is gated on `seeded`, so an unseeded lane can never be swept.** That is fail-safe: forget
the migration and nothing happens, rather than everything being declared stray.

### B2. NO INTERFACE CHANGE, and this is the part worth getting right

The obvious implementation adds an `XE_` so FVT can decrement `outstanding`. That would mean
`AcquisitionRewardPerShareV17 -> V18` and a cascade.

It is not needed. `XE_RpsGlobal|AvailableRewards(fvt, dptf, new-ar)` already has everything:
it can READ the old `available-rewards` itself, so `payout = old - new-ar`. Decrement
`outstanding` by that, inside the existing door, with **no signature change**.

So Stage A touches `04_RPS.pact` ONLY. No interface bump, no cascade, one module in the round.

### B3. The three maintenance points

```
inject flush (04_RPS.pact:5293)     outstanding += (promised this accrual)
pot-write door (04_RPS.pact:6457)   delta = old_available - new_available
                                    if delta > 0: outstanding -= delta
A_RepairLanePot (04_RPS.pact:6448)  leave alone; it is a manual override by design
```

Then, exactly and in O(1): `stray = available-rewards - outstanding`.

### B4. Two new admin entrypoints

- **`A_SeedOutstanding(fvt, dptf)`** — sets `outstanding := Σ URC_LiveClaimable over legs`,
  `seeded := true`. O(n) per lane, runs ONCE.
- **`A_SweepStray(fvt, dptf)`** — requires `seeded`; if `outstanding == 0` and
  `available-rewards > 0` and `divisor > 0`, bump `current-rps` by `available / divisor` and
  add the promise to `outstanding`. **Moves no tokens** — they are already in `AQP|SC_NAME`.
  Only the index moves, which makes the stray claimable by whoever is staked now.

`A_SweepStray` is what clears the existing 14 lanes WITHOUT the owner injecting anything.

## C. STAGING — A delivers the owner's main want; B is the follow-up

**STAGE A — RPS only, no interface change, no cascade.**
Table + the three maintenance points + both admin ops. Delivers requirement (1) and makes the
6,960.45 recoverable.

**STAGE B — RPS + FVT.** At `05_FVT.pact:5073`, when `outstanding == 0` after this payout and
`available-rewards > 0`, pay the remainder to this claimant and zero the pot. Delivers (2) and
(3): the lane reads a true `0` the moment the last actor collects, and therefore after an evict.
This is the `gc == 1` branch with an EXACT gate replacing the counted one.

Ship A first. B needs A's ledger to be trustworthy before it can gate a payout on it.

## D. `unclaimed-count` — keep it, stop gating money on it

Leave the counter and its readers alone; the UI uses them. Once Stage B lands, **no payout
decision reads it**, which removes the drift-DOWN hazard (`== 1` firing while someone is owed)
without a migration of its own. `EarningLegCount` is demonstrably wrong (28 where 27 legs
exist) and becomes cosmetic.

## E. THE PROOF OBLIGATION — write this REPL before the Pact

One invariant carries the whole design:

```
available-rewards - outstanding == Σ (per-leg floor residue)
```

A fixture must hold it across the awkward orderings, not just the happy path:

1. inject -> collect all -> assert `outstanding == 0`, `stray == residue`
2. inject -> collect SOME -> unstake a non-collector to zero -> collect the rest
3. inject -> inject again before anyone collects (two accruals stacked)
4. a streamed lane (`XI_ReleaseStream`) -- accrual with no injection at all
5. a class-0 FARM (two-tier): pot -> member -> user, where Tier-2 and Tier-1 both round
6. a DOMINANCE_SPLIT lane (below/above shares)
7. `A_SweepStray` on a lane with `outstanding > 0` -> MUST refuse
8. `A_SweepStray` on an unseeded lane -> MUST refuse

(4), (5) and (6) are the ones most likely to break it: three accrual shapes, and `outstanding`
has to be credited identically by all three.

## F. DEPLOY SEQUENCE

| # | step | cost |
|---|---|---|
| 1 | Stage A round (RPS alone) | 1 tx |
| 2 | `A_SeedOutstanding` x 14 lanes -- RE-MEASURE `Σ claimable` first | 14 tx, free |
| 3 | `A_SweepStray` x 14 lanes | 14 tx, NO tokens spent |
| 4 | evict -> stakers paid, lanes read 0 | normal evict |
| 5 | Stage B round (RPS + FVT) | later |

**Step 2 is the dangerous one.** Today every material lane reads `Σ claimable = 0`, so seeding
`0` is correct. If anyone stakes and accrues between the deploy and the seed, a `0` would
declare their claim stray and sweep it away from them. Re-measure at the time; do not trust the
2026-12-06 reading.

## G. THE 14 LANES (2026-12-06), total 6,960.448354954715198358270178

```
GAS    3752.366229495869361670964810  SubsidiaryTreasury
GAS    1684.866573033707865168539332  CompanySharesTreasury
GAS    1406.028591713875782093570199  SnakesTreasury
OURO     54.189515223685276279944760  CompanySharesTreasury
AURYN    44.521979984256947163622687  SubsidiaryTreasury
AURYN    13.119166106247724906986106  SnakesTreasury
OURO      5.356299397005241074642178  SnakesTreasury
WSTOA  3.8e-11 Subsidiary · 1e-11 CodingDivision · 9e-12 Bloodshed · 5e-12 Nosferatu ·
       5e-12 WonderCoach
dust   ~1e-23  OuroLpFarm (OURO, PVESTA, GAS) · CustodiansVault (OURO, GAS) · Bloodshed (AURYN)
```

PVESTA's 26 is NOT on this list: `VestaMakerVault` ZOMBIE, legitimate escrow awaiting the next
injection. GAS's other ~77,458 is `GAS_QUARTER` interactor fee income, not a lane stray.

## H. STILL OPEN, not part of V67

- Member mini-vault inflated on 8 lanes (`StoicismVault|WSTOA` reads 272,883.39 against a
  global pot of 0). `04_RPS.pact:2503` asserts as an invariant that a class!=0 mini-vault "is
  never funded"; `:4848` credits it unconditionally and the chain agrees with the code. Inert
  today. The clamp at `05_FVT.pact:5063` is `new-ma = max(0, ma - payout)` -- it floors at 0,
  so it is not the inflator; the unconditional credit is the suspect.
- DPSF/DPNF collectable custody at `AQP|SC_NAME` (454 + 16,799 rows) unreconciled.
- UI: lane figures print as `1.2e-23` because they pass through JS `Number` (15-17 sig digits)
  before display. The chain sends a 24-dp STRING. Fix where the string is dropped, not in a
  formatter.

---

# V67 ADDENDUM — the agency fee gate must flip (owner ruling, 2026-12-06)

*"the operator is the one who has dominion over his fee, so it should have the button in the
My Agencies view. he simply of course cannot set it lower than what his elite account allows,
thats it"*

This SUPERSEDES the 2026-12-04 position recorded in `dsaSpecs.tsx`, which had the control
belonging to nobody because the chain and the ruling disagreed.

## The change

`08_DSA.pact`, `DSA|C>SET-AGENCY-FEE` (line ~789):

```pact
(enforce (= executor fvt-owner) "Only the FVT owner may change the agency fee")
```
becomes
```pact
(enforce (= executor operator) "Only the agency's own operator may change its fee")
```

`UEV_AgencyFeeAllowed` already enforces everything else and needs NO change — it bounds the
fee by `DSA_FEE_MAX` (500 = 50%) and by the floor the OPERATOR's Elite tier unlocks, and its
own doc already insists the tier read is the operator's and never the caller's. Under the new
gate those become the same account, which removes the hazard the doc warns about rather than
creating one.

## Why the UI already works for the owner today, and will need no change after the flip

`MyAgencies` shows "Set my fee" to every operator and ENABLES it only when
`fvt-owner == account`. An owner-operator (the common case for a vault you opened yourself)
can use it now; anybody else sees whose control it is. After the gate flips, the enable
condition becomes `operator == account`, which on that page is true by construction — one
line, and the button is simply always live.

## The Elite floor, measured

| tier | elite index | fee floor |
|---|---|---|
| 7.6 | 48 | 2 per mille = 0.2% |

The ceiling is 50.0% and no tier raises it: `DSA_FEE_MAX` is unconditional, because it
protects the DELEGATOR, while the floor protects the market and is exactly what Elite standing
buys down.

# V67 ADDENDUM 2 — the Elite grant was invisible, and it is the headline number

Owner, same day: *"i got Tier 7.6 this means i should be able to capture an extra 1+48 nodes
possible, that has to be shown here, i dont see it shown."*

`URC_AgencyAdmissionCap`'s oracle-OFF arm is `operator-base + (1 + elite-index) x unit`.
Measured on mainnet for AncientHoldings:

```
345,280  own base
980,000  Elite 7.6 grant   = (1 + 48) x 20,000  = 49 units
-------
1,325,280  admission cap    <- matches URC_AgencyAdmissionCap exactly
```

So an Elite tier is worth **49 units of other people's score** to an operator, and the panel
was printing only the 1,325,280 total. That decomposition is now on screen. It is the figure
an operator is choosing a tier FOR, and it had no surface anywhere in the app.

## Also surfaced, and it is a live hazard for every agency

`URC_CaptureUnits` is oracle-aware: with the protocol switch OFF it is `floor(base/unit)`; with
it ON it is `min(that, nodes reported)`. AncientHoldings holds 20 units of score and reports
**0 nodes** — so it captures 20 today and **0 the moment the oracle is switched on**. The panel
now shows both modes side by side with the live one marked and the zero-node case in red.

Before that switch is flipped protocol-wide, every agency's node count wants checking.


---

# V67 ITEM 1 — DONE 2026-12-06. Fee gate + fee staleness.

## Shipped in `08_DSA.pact`, `DSA|C>SET-AGENCY-FEE`

```
target = clamp(row, operator's Elite floor, DSA_FEE_MAX)
stale  = (row != target) OR (mirror != target)

enforce (or (= executor operator)                  ;; operator SETS, freely within bounds
            (and stale (= fee-per-mille target)))  ;; ANYONE REPAIRS, to the one legal value
```

Two owner rulings, 2026-12-06: *"the operator is the one who has dominion over his fee"* and
*"i as FVT admin, would only be allowed to repair."* Widened to PERMISSIONLESS because the same
owner also said *"i might forget or never realise there is a fee that is stale"* -- owner-only
just moves the missing incentive. One computed outcome means no discretion, so no permission.

THE FLOOR IS A MINIMUM, NOT A TARGET: 49 against a floor of 46 stays 49.

## THE LIVE DEFECT THIS FOUND -- two of five agencies mispaid

The fee is stored TWICE. `DSA|Agency.fee-per-mille` is what every screen shows;
`FVT|AgencyFee.fee-per-mille` is what the PAYOUT reads (`04_RPS.pact:4718`). The mirror exists
because RPS deploys at 04 and DSA at 08 -- RPS cannot reference forward, so the fee is carried
to where it is consumed. Forced by layering; the cost is a second thing that can drift.

Measured on mainnet 2026-12-06 (ONE delegation vault exists, so this is the whole population):

```
agency                      row  mirror  floor   verdict
MythicUnicorn                49       1     46   MIRROR DIVERGED -- paid 0.1%, advertises 4.9%
AncientHoldings              70      70      2   ok
DhVision                     50      50     23   ok
MikkiMouse                   25      25      5   ok
MultiMarketTranzactions      11       1     11   MIRROR DIVERGED -- paid 0.1%, advertises 1.1%
```

A FALSE LEAD, RECORDED SO IT IS NOT RE-RUN: the obvious hypothesis is that the self-service
open path skips the mirror write. IT DOES NOT. All three writers -- `C_SetAgencyFee` (2493/4),
`C_ReopenAgency` (2592/3), `C_AdmitAgency` (2671) -- write BOTH stores unconditionally, and
`CC_OpenAgency` reaches the third. The divergence is HISTORICAL, from a round before one of
those paths existed. Current code cannot produce it.

ACTION AFTER DEPLOY: repair both agencies. Now callable by anyone, including a cronoton.

## Tests, `Kursan/dsa-v60-tests.repl`

`<<V60-03>>` owner may not pick a fee / nor at a legal value / nor a stranger / operator's own
change lands. `<<V60-04>>` mirror desynced -> a STRANGER repairs it -> row untouched -> the door
SHUTS once nothing is stale. That last pair is the point: a repair reachable when nothing is
broken is "anyone may set the fee" in disguise.

The divergence is induced by a DIRECT TABLE WRITE under `env-module-admin`, and that is correct
rather than lazy: `XE_SetAgencyFee` sits behind `P|UEV_IMC` (a capability guard the REPL cannot
satisfy) and no production path can reach this state anyway. A state today's code cannot produce
can only be recreated by writing it. The subject under test is the repair, not the provenance.

# V67 ITEM 2 — FEASIBILITY SETTLED, NOT YET WRITTEN

GOOD NEWS: no interface bump. `AcquisitionRewardPerShareV17` has 11 consumers and a bump was
the feared cost; it is not needed, because the doors already exist:

```
XE_BankScorePendingRewards (beneficiary-id, pool-id, plan:object)      <- the SETTLE
XE_BookStakeUnclaimedCounts (beneficiary-id, pool-id, settle-bundle)
XE_CheckpointStakeRps       (beneficiary-id, pool-id, settle-bundle)
```

`plan` is a PLAIN OBJECT -- `{score-entity-type, score-entity-id, fvt-id, reward-dptf-ids}` --
so a Talos wrapper can construct one for a score that `URC_PoolActiveScoreIds` excludes. That
exclusion is exactly what blocked this: `URHC_BuildStakeSettleBundle` derives its scope from
the active list, and a mid-revoke score is by definition not on it.

SCOPE GREW: the drain does not only need counter bookkeeping, it needs the SETTLE, or it
forfeits accrued rewards on the way out. Same door covers both.

## The two things to solve before writing it

1. **The score -> member join.** `Cp_DrainScoreSlice` is handed `(pool-id, score-id)`. The plan
   needs `(fvt-id, score-entity-id, score-entity-type)`. For a DSA agency the RPS member is the
   TRIPLET, not the rung being drained. `URHC_BuildStakeSettleBundle` avoids this by starting
   from the pool's ACTIVE scores and walking forward -- the direction this case cannot use.
2. **`FVT|StakeSettleBundle` construction.** `XE_BookStakeUnclaimedCounts` and
   `XE_CheckpointStakeRps` take the five-field bundle whose canonical builder deliberately
   excludes this case. Hand-assembling it in a Talos is possible and is the thing most likely
   to be got subtly wrong -- OWNER CONFIRMATION WANTED before doing so.

# V67 ITEMS 3 AND 4 — unchanged, blocked on 2

3. `A_RepairLaneCounters`, one-time, 14 lanes, sibling of the existing `A_RepairLanePot`.
4. Inject fold (one condition on a trustworthy `unclaimed-count == 0`, clamped to the physical
   balance) + the dust sweep that already exists at `05_FVT.pact:5073`.
