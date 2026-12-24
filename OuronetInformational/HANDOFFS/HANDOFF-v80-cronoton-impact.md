# HANDOFF — V80 cronoton impact (for the AncientHoldings Hub agent)

**Read this before V80 is sent.** Written 2026-12-23. The companion to
`HANDOFF-v76-cronoton-impact.md`, and it is a **larger** break than that one: V76 renamed one
leg, V80 renames one entrypoint, **deletes eight**, and **changes the arity of four DSP+ legs**.

The rename and the deploy are the same instant. There is no window in which both names resolve.

---

## 1. THE ARITY CHANGE — this is the one that will bite first

Four `03_DSP+` legs **lost their trailing `fresh:bool` argument**:

```
  WAS                                                 NOW
  DSP.AA_OuroMinterStageTwoLeg  day leg fresh    ->    day leg
  DSP.AA_IgnisDistributorLeg    day leg fresh    ->    day leg
  DSP.AA_VestaMinterLeg         day leg fresh    ->    day leg
  DSP.AA_CustodiansDrainStep    fvt-id fresh     ->    fvt-id
```

A campaign still passing the boolean fails with **`Attempted to apply a closure to too many
arguments`** — not "no such member", so a reader hunting a rename will not find it.

**WHY THE ARGUMENT COULD NOT SURVIVE.** `fresh` chose between two injects: `CC_Inject`, which
scanned every present user and repaired what it found, and `C_InjectCurrent`, which skipped the
scan and made the CALLER responsible for having established freshness off chain. There is one
inject now and nothing to establish. `true` was also never verifiable — passing it without doing
the off-chain read was not an error the chain could catch, it just mis-stated that injection's
reward shares. A caller-asserted safety property is not a safety property.

## 2. THE RENAME

```
  OLD:  ouronet-ns.TS02-C3.AQP-FVT|CC_Inject
  NEW:  ouronet-ns.TS02-C3.AQP-FVT|C_Inject
```

It stopped reaching a heavy read, so it lost a letter — the same rule as V76. **The prefix is the
contract.**

## 3. DELETED — nine entrypoints, no replacement for most of them

```
  AQP-FVT|C_InjectCurrent        ->  use AQP-FVT|C_Inject (they are the same call now)
  AQP-FVT|CC_InjectFinalize      ->  use AQP-FVT|C_Inject
  MTX-AQP|2|CC_Inject            ->  use AQP-FVT|C_Inject  (the 2-step defpact is gone)
  AQP-FVT|CCp_InjectFixChunk     ->  NOTHING. There is no fix phase to page.
  AQP-FVT|CCp_UnstaleAll         ->  NOTHING.
  AQP-FVT|Cp_FvtFixSlice         ->  NOTHING.
  AQP-FVT|C_UnstaleMyScores      ->  NOTHING.
  AQP-FVT|C_LatchStreamEligible  ->  NOTHING. Every FVT may stream, no latch required.
```

**IF A CAMPAIGN RUNS AN UNSTALE STEP BEFORE AN INJECT, DELETE THE STEP.** It is not replaced by a
cheaper step; the condition it repaired cannot occur. A score's deb and boost multipliers now
apply only to ALLOCATED entities, allocation capacity is read live from the Elite tier rather than
stored, and every path that moves either input propagates eagerly in its own transaction.

## 4. THE NEW SURFACE — TS02-C4, and why a cronoton may need it

If any campaign moves **Elite-Auryn** through `TS01-C1`, it will start failing with:

```
  <id> is an Elite-Auryn class token: use the TS02-C4 ELITE|C_* entrypoints,
  which recompute the affected scores
```

Re-point those legs:

```
  TS01-C1.DPTF|C_Transfer        ->  TS02-C4.ELITE|C_Transfer        (same arguments)
  TS01-C1.DPTF|C_BulkTransfer    ->  TS02-C4.ELITE|C_BulkTransfer    (same arguments)
  TS01-C1.DPTF|C_Mint            ->  TS02-C4.ELITE|C_Mint            (same arguments)
  TS01-C1.DPTF|C_Burn            ->  TS02-C4.ELITE|C_Burn            (same arguments)
  TS01-C1.DPTF|C_Wipe            ->  TS02-C4.ELITE|C_Wipe            (same arguments)
  TS01-C1.DPTF|C_WipeSlim        ->  TS02-C4.ELITE|C_WipeSlim        (same arguments)
  TS01-C1.DPTF|C_Transmute       ->  TS02-C4.ELITE|C_Transmute       (same arguments)
  TS01-C1.DALOS|C_UpdateEliteAccount -> TS02-C4.ELITE|C_UpdateEliteAccount
```

Argument lists are **identical** — the bodies are transplanted verbatim and a resettle leg is
appended. Only the module and the `ELITE|` prefix change.

**NOT affected:** freeze, reservation, vesting, sleep and hibernation toggles. The tier is a
function of the account's TOTAL and `URC_EliteAurynzSupply` sums the token together with all of
those counterparts, so a move between an account's own buckets cannot change it.

**ONE NEW REPAIR DOOR, and it is free:** `TS02-C4.ELITE|C_ResettleScores <account>` — recompute
one account's allocated scores at its current tier. Idempotent, bounded at 50 entities, charges no
IGNIS. Safe to run on a schedule if you ever want belt and braces; it will almost always write
nothing.

## 5. THE GAS NEWS

```
  inject, 220-member farm, before   2,140,625 gas   (99% of it the freshness proof)
  inject, 50-staker vault, after       29,222 gas   (O(1) in membership)
```

An inject no longer reads the staker set at all, so the figure is the same at 220 stakers and at a
million. **Any slice size an evict or inject campaign computes from a per-staker model is now
wrong in the cheap direction** — re-derive from simulation, not from this document.

Collect and every eviction leg also got cheaper: `XI_1|CollectPayCore`'s **Phase 6** (a deb refresh
on every collect) and **Phase 7** (the forced-fix penalty) are both deleted, and every evict leg
reached Phase 6 through `XE_EvictPay -> XI_CollectPay`.

## 6. ORDER OF OPERATIONS ON THE DAY

1. V80 lands (`Deploy/PureV80`, steps 01 → 04).
2. **Step 04 arms the Elite redirect.** Before it runs, the `TS01-C1` legs in §4 still work. After
   it, they refuse. If you want a soft landing, re-point them BEFORE the round — `TS02-C4` does
   not exist yet, so that is not possible; re-point them in the same window as §1 and §2 instead.
3. Re-point §2, drop §1's argument, delete §3's unstale steps.
4. Re-measure slice sizes by simulation.

**If the round has to be rolled back**, `(ouronet-ns.ELITE.A_SetOrchestrationLive false)` reopens
the generic Elite doors in one transaction. The renames and deletions are NOT reversible that way.

---

## 7. ADDED 2026-12-24 — THE ELITE-AURYN PARTITION IS WIDER THAN §4 SAID

§4 above listed eight entrypoints to re-point. **The final surface is fourteen**, and the three
groups below were added after that section was written. Re-read §4 as incomplete rather than wrong.

### 7a · The LIST transfers — a mixed list counts

```
  TS01-C1.DPTF|C_MultiTransfer      ->  TS02-C4.ELITE|C_MultiTransfer      (same arguments)
  TS01-C1.DPTF|C_MultiBulkTransfer  ->  TS02-C4.ELITE|C_MultiBulkTransfer  (same arguments)
```

**The rule is ANY, not ALL.** A list carrying nine ordinary token ids and one Elite-Auryn id is
refused by the generic door and accepted by the orchestrated one. A campaign that batches an
Elite-Auryn leg in with ordinary ones must move the WHOLE call, not split it.

Refusal text from the generic side: `… contains an Elite-Auryn class token: use the TS02-C4
ELITE|C_* entrypoints`.

### 7b · The dispo clear — ONE entrypoint is DELETED, not re-pointed

```
  TS01-C1.DPTF|C_ClearDispo         ->  TS02-C4.ELITE|C_ClearDispo         (same arguments)
  TS01-C1.DPTF|C_ClearDispoForeign  ->  GONE. No replacement.
```

**`DPTF|C_ClearDispoForeign` no longer exists at all.** Owner ruling 2026-12-24: a dispo clear is
triggered by the user on himself and nobody may run one on someone else. `DPTF|C>CLEAR-DISPO` now
enforces `executor == executee` in the core, so a three-account call could only abort. Its IGNIS
price key (`DPTF|C_ClearDispoForeign`, 51.0) and its `INFO_` preview are removed too.

Any campaign clearing a dispo **on behalf of another account must be retired, not re-pointed.**
If that was a real operational flow, say so before the round goes out — there is no door for it.

### 7c · The autostake surface — the guard keys on the PAIR

```
  TS01-C2.ATS|C_Coil            ->  TS02-C4.ELITE|C_Coil            (same arguments)
  TS01-C2.ATS|C_Curl            ->  TS02-C4.ELITE|C_Curl            (same arguments)
  TS01-C2.ATS|C_ColdRecovery    ->  TS02-C4.ELITE|C_ColdRecovery    (same arguments)
  TS01-C2.ATS|C_HotRecovery     ->  TS02-C4.ELITE|C_HotRecovery     (same arguments)
  TS01-C2.ATS|C_DirectRecovery  ->  TS02-C4.ELITE|C_DirectRecovery  (same arguments)
```

**It is NOT about the token you name — it is about the PAIR.** A coil's caller names a REWARD
token, and `08_ATS.pact`'s own mainnet note records that Elite-Auryn is *"a reward token
nowhere"*. What moves an Elite total is the reward-BEARING token the pair mints or burns.

Measured on chain 2026-12-23: **4 ATS pairs exist, exactly one bears ELITEAURYN** —
`EliteAuryndex-O136CBn22ncY`, as its COLD rbt. So in practice **only campaigns touching
EliteAuryndex are affected**, and every other pair keeps using the TS01-C2 entrypoints.

Both RBTs are tested, cold and hot, so a future pair issued with an Elite hot rbt is covered
automatically. Refusal text: `… bears an Elite-Auryn reward-bearing token: use the TS02-C4
ELITE|C_* entrypoints`.

**NOT affected on the ATS surface:** `C_Cull`, `C_Redeem`, `C_Fuel`, `C_Syphon`. Those move the
REWARD token, which on EliteAuryndex is AURYN.

### 7d · What this costs a campaign that re-points — usually nothing

Every orchestrated door reads the account's **stored** `deb` before the operation and compares
after. `deb` is a step function of the Elite-Aurynz total, so a movement that crosses no tier
skips the score work entirely: **one decimal comparison, no writes.** The resettle fires only on a
genuine tier crossing, and it collects **no IGNIS** — so an Elite transfer is quoted exactly what
the generic one was.

### 7e · One free repair door, safe to schedule

`TS02-C4.ELITE|C_ResettleScores <account>` — recompute one account's allocated scores at its
current tier. Idempotent, bounded at 50 entities, charges no IGNIS, callable by anyone for
anyone. If you want belt-and-braces after a window of uncertainty, this is the call; it will
almost always write nothing.
