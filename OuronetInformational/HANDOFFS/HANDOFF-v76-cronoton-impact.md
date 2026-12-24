# HANDOFF — PureV76's impact on the running cronotons

**For the AncientHoldings Hub agent. Read before V76 is sent.**

## TL;DR — ONE CRONOTON LEG IS RENAMED AND WILL BREAK. The rest is a large speed-up.

**`AQP-EVCT|AAp_EvictMultiRewards` becomes `AQP-EVCT|Ap_EvictMultiRewards`.** That is the leg the
`evict-*` campaigns fire. It MUST be re-pointed in the same window V76 is deployed, or the next
daily eviction fails on `no such member`.

**DO NOT BE TALKED OUT OF `Ap_`. IT IS ABSENT FROM `Deploy/OURONET-REGISTRY.json` BY DESIGN, AND
ITS ABSENCE THERE IS NOT EVIDENCE OF ANYTHING.** Added 2026-12-24, after a post-V80 sweep
"discovered" that `Ap_EvictMultiRewards` does not exist on chain and recommended re-pointing the
campaigns at `Cp_EvictMultiRewards` instead. That recommendation was wrong and acting on it would
have broken the nightly job in the precise way this file exists to prevent -- `Cp_` is the PAID
client slice, so 753 gasless admin legs would have started billing IGNIS to a patron, or failing
for want of one.

The registry indexes **client** entrypoints. Every gasless admin door -- every `A_`, `AA_`, `Ap_`,
`AAp_` -- is outside its scope, so grepping it for one always returns nothing. All six evict doors
are deployed; verify against the chain-derived source cache, which is the authority for this
question:

```bash
python3 -c "import json; d=json.load(open('Deploy/LIVE-MODULES.json')); \
  print(sorted(f for f in d['modules']['TS02-C3']['shapes']['functions'] if 'Evict' in f))"
```

Confirmed 2026-12-24 against a snapshot probed after V80 sealed:
`AA_FullEvictRewards`, `A_EvictSingleReward`, **`Ap_EvictMultiRewards`**, `CC_FullEvictRewards`,
`C_EvictSingleReward`, `Cp_EvictMultiRewards`. Refresh it with `_livemodules.py --probe`; a Pact
module hash changes on any redeploy, so the cache is exact rather than approximate.

**CORRECTED 2026-12-21.** An earlier cut of this file said *"nothing breaks"*. That was true of
the round as it stood THEN -- V76 had renamed only three anchor-sync entrypoints, none of them in
a cronoton. It stopped being true when the owner ruled that the prefix is the contract with no
exceptions: nineteen entrypoints that no longer perform a heavy read were renamed DOWN from
`CC_`/`AA_` to `C_`/`A_`, and one of them is the eviction leg. The sentence is kept rather than
quietly deleted, because "nothing breaks" is exactly the kind of claim a reader acts on without
re-checking.

---

## 1 — What actually changes name

### 1a. The ones that matter to a cronoton — renamed DOWN, because they are no longer heavy

```
AQP-EVCT|AAp_EvictMultiRewards  ->  AQP-EVCT|Ap_EvictMultiRewards     <-- THE EVICT CAMPAIGN LEG
AQP-EVCT|AA_EvictSingleReward   ->  AQP-EVCT|A_EvictSingleReward
AQP-EVCT|CC_EvictSingleReward   ->  AQP-EVCT|C_EvictSingleReward
AQP-EVCT|CCp_EvictMultiRewards  ->  AQP-EVCT|Cp_EvictMultiRewards
```

Plus fifteen more on `AQP-FVT|*` and `AQP-POOL|*` (Collect, InjectCurrent, InjectStream,
LatchFarmTemplate, LatchStreamEligible, RecomputeMemberCounts, UnstaleMyScores, FvtFixSlice,
BatchDrain{Collectable,OrtoFungible}, BatchVacate{Collectables,OrtoFungible,TrueFungible}).
**Nineteen in total.** Each dropped a letter because its tree no longer reaches a table scan.

**THE IGNIS PRICE KEYS MOVED WITH THEM**, e.g. `"AQP-FVT|CC_Collect"` is now
`"AQP-FVT|C_Collect"`. The price is unchanged; only the key is.

### 1b. The ones that are STILL doubled, and must not be re-pointed

`AQP-EVCT|CC_FullEvictRewards`, `AQP-EVCT|AA_FullEvictRewards`, `AQP-FVT|CC_Inject` and
`AQP-FVT|CC_InjectFinalize` keep their names. They genuinely scan -- `CC_FullEvictRewards` builds
the whole plan inside the transaction, and the inject walks every user of the farm.

### 1c. And three that moved the OTHER way, `C_` -> `CC_`

```
DEPLOYED                                  ->  V76
AQP-POOL.C_SyncCollectableAnchors         ->  CC_SyncCollectableAnchors
TS02-C3.AQP-POOL|C_SyncNonFungibleAnchors ->  AQP-POOL|CC_SyncNonFungibleAnchors
TS02-C3.AQP-POOL|C_SyncSemiFungibleAnchors -> AQP-POOL|CC_SyncSemiFungibleAnchors
```

No cronoton calls these three. All three move in the **`C_` → `CC_`** direction: they always scanned an unbounded nonce rollup,
the prefix had been lying since they were written, and a static-analysis defect had hidden it. The
rename makes the label true; **the behaviour, the arguments and the authorisation are unchanged**
(`_authsurface.py` confirms identical enforces on both Talos shells).

Two IGNIS **price keys** move with them, inside the contracts:
`"AQP-POOL|C_Sync{Non,Semi}FungibleAnchors"` → `"...|CC_Sync..."`. Internal; the lookup moved in
the same commit, because `UC_IgnisComponents` fails fast on an unknown op-key.

**The cronoton surface, measured, and what happens to each:**

```
AQP-EVCT|AAp_EvictMultiRewards  ->  Ap_EvictMultiRewards   ** RENAMED -- RE-POINT THIS **
AQP-EVCT|AA_FullEvictRewards        unchanged  (still heavy, correctly)
AQP-EVCT|CC_FullEvictRewards        unchanged  (still heavy, correctly)
AQP-FVT|CC_Inject                   unchanged  (still heavy, correctly)
AQP-FVT|CC_InjectFinalize           unchanged  (still heavy, correctly)
AQP-FVT|C_AddRewardLink             unchanged
AQP-FVT|C_Issue                     unchanged
DSP|CUSTODIANS · DSP|IGNIS          unchanged
```

**One line to change, and it is the one that runs 753 times a night.**

## 2 — WHAT DID *NOT* GET RENAMED, AND WHY IT MATTERS TO YOU

V76 identified **31** client entrypoints carrying a doubled `CC_`/`AA_` prefix that reach no heavy
read at all — including `C_EvictSingleReward`, `Cp_EvictMultiRewards` and `C_Collect`.

**They were NOT renamed.** Their COST changed, not their NAME. Do not go looking for
`C_EvictSingleReward`; it does not exist. Every cronoton keeps the name it uses today.

## 3 — The part you will actually feel: eviction got ~46% cheaper per leg

Every evict leg used to pay a ~40,000-gas `select` inside the pay path:

```
XE_EvictPay -> XI_CollectPay -> XI_1|CollectPayCore -> XE_FixUserMemberDeb
                                                    -> RPS.URH_FVT-RG|EnabledRewardRows
```

That reader now point-reads `FVT|T|RPS|Lanes`. Measured, both figures by the same meter in the
same transaction:

```
one table scan    40,006 gas   (mainnet measures ~40,000 -- the models agree)
one evict leg     47,679       AFTER
one evict leg    ~87,685       BEFORE
```

On the 2026-12-21 OuroLpFarm campaign — **753 legs, one transaction each** — that is roughly
**30,000,000 gas** that was being spent opening one table over and over to re-read a list of at
most 49 entries.

**It lands on more than evict.** `XE_FixUserMemberDeb` sits in `XI_1|CollectPayCore`, so every
**collect, inject, sweep and unstale** pays the same scan today and will not after V76.

## 4 — What you can tune afterwards, and what NOT to assume

`Cp_EvictMultiRewards` / `Ap_EvictMultiRewards` take a **disjoint slice of legs** and are
explicitly parallel-safe; `URHC_BuildEvictSlicePlan(fvt-id, slice-count)` already partitions the
inventory. The campaign observed on 2026-12-21 was running at **one leg per transaction**.

With legs ~46% cheaper, more fit per transaction and per block. **But do not take a leg count from
this document.** The planner's own docstring is the rule:

> *"SLICE SIZE IS THE CALLER'S, and it should come from SIMULATION rather than from a constant: a
> triplet lane costs roughly 180,000 gas of ATS hops per leg while a plain DPTF lane costs a
> fraction of that, so one number cannot serve both."*

OuroLpFarm's legs are TRIPLET legs (`score-entity-type 3`), the expensive kind. A farm of plain
DPTF legs will fit many more. **Size by simulation, per farm, per run.**

One ceiling that does not move: StoaChain mines ~1.84M gas per 30-second block, so a campaign's
wall clock is `total gas / 1.84M` blocks no matter how the legs are packed. Cheaper legs shorten
it; bigger slices only reduce the transaction count.

## 5 — Order of operations on deploy day

1. V76 is sent (9 transactions; `03b` **must** land between `03` and `04`).
2. `Deploy/PureV76/00_VERIFY_short-indexes.pact` as `/local` — **must report 0 disagreements on
   BOTH halves.** If it does not, STOP: the score-entity index is empty, and an inject over an
   empty index divides by zero and sends the payout to escrow with nobody earning. It does not
   abort; it lies.
3. `_registrylive.py --record`, then the registry/npm regeneration — this is what republishes the
   entrypoint names the Hub and the UI resolve against.
4. Only then re-point anything at the three renamed names.

**The rename and the deploy are the same instant.** A cronoton calling
`AQP-EVCT|AAp_EvictMultiRewards` works until V76 lands and fails with `no such member` immediately
after; one calling `AQP-EVCT|Ap_EvictMultiRewards` fails until V76 lands and works immediately
after. There is no window in which both resolve, so the cronoton edit cannot be staged early --
it has to be made in the deploy window, and the next nightly campaign is the deadline.

If that window is uncomfortable, the safe play is to PAUSE the evict cronotons before sending
V76 and re-enable them after step 3. An eviction skipped for one night costs nothing: the legs
stay claimable and the next run picks them up.
