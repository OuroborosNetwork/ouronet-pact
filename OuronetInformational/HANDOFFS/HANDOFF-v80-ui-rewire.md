# HANDOFF — V80 OuronetUI rewire

**Written 2026-12-23, before V80 is sent.** This is the UI half of
`HANDOFF-deb-boost-allocation.md`. It exists because the whole investigation started from
*"inject doesn't work"* and ended by deleting the surface the UI was built against.

---

## 1. WHAT TO DELETE, AND WHY IT IS DELETION RATHER THAN REWIRING

The UI currently contains a decision tree for choosing an inject. **There is no decision left.**

| component | what happens to it |
|---|---|
| `InjectChooser` | **delete the chooser.** It simulated two entrypoints, picked, or refused with instructions. One entrypoint, always fits. |
| `FvtUnstaleFlow` | **delete.** It fanned `Cp_FvtFixSlice` over disjoint slices. There is no fix phase. |
| `BatchedUnstaleFlow` | **delete.** |
| `UnstaleHeaderButton` | **delete.** |
| the `too-big` branch | **delete.** It was reachable only because the freshness proof did not fit. |
| `MasterCollectHeaderButton` | **keep**, but re-check its cost preview — `URCi_CollectFull` lost a leg. |

**Nine entrypoints are gone** (`C_InjectCurrent`, `CC_InjectFinalize`, `CCp_InjectFixChunk`,
`CCp_UnstaleAll`, `Cp_FvtFixSlice`, `C_UnstaleMyScores`, `C_LatchStreamEligible`,
`MTX-AQP|2|CC_Inject`) **plus eight `INFO_` previews.** Any hand-written `OpSpec` literal naming
one of them is dead: `aqpConsumerSpecs`, `fvtOwnerSpecs` and the components above.
`pactSignatures.generated.ts` / `executionSpecs.generated.ts` regenerate from the chain and will
drop them on their own; the hand-written literals will not.

**The user-visible error that started this** — `Module ouronet-ns.TS02-C3 has no such member:
AQP-FVT|CC_UnstaleMyScores` — must be fixed by **removing the call**, not by renaming it to
`C_UnstaleMyScores`. That function no longer exists either.

## 2. ONE RENAME

```
  AQP-FVT|CC_Inject  ->  AQP-FVT|C_Inject      (same arguments)
```

It stopped reaching a heavy read. The prefix is the contract.

## 3. WHAT TO BUILD — the allocation page

This is the real new work, and the owner named it: **a Boosted Scores page on the Elite account
view (T3).** The design is in `HANDOFF-deb-boost-allocation.md`; what the UI needs:

**DEB allocation.** `1 + small Elite tier` slots, so **2 at tier 1.1 and 50 at tier 7.7**. Show
them as the `7.7` grid the tier display already uses — a base position plus seven tiers of seven —
because that is the shape of the stored row (`base-id` + `tier-one-ids`..`tier-seven-ids`, each a
7-field object). A free slot is `BAR`.

```
  reads     AQP-SCORE.URC_DebSlots        <account>                 -> [string], flat, 50 long
            AQP-SCORE.URC_DebSlotCapacityOf <account>               -> integer, LIVE from the tier
            AQP-SCORE.URC_DebAllocated    <account> <entity>        -> bool
  write     TS02-C3.AQP-SCR|C_SetDebSlot  patron executor position entity-id
  preview   AQP-INFO.INFO_AQP-SCR|SetDebSlot patron account position entity-id
```

**CAPACITY IS NOT STORED.** `URC_DebSlots` returns all 50; only the first
`URC_DebSlotCapacityOf` of them are IN EFFECT. A tier that falls DIMS the surplus immediately and
a tier that rises relights it — the row is not rewritten. **Render the dormant tail as dormant,
not as empty**, or a user who drops a tier will think their allocations were destroyed.

**Booster allocation.** 7 slots **per account per boost class**, flat.

```
  reads     AQP-SCORE.URC_BoostSlots      <account> <boost-class-id> -> [string], 7 long
            AQP-SCORE.URC_BoostAllocated  <account> <bc> <entity>    -> bool
  write     TS02-C3.AQP-SCR|C_SetBoostSlot patron executor boost-class-id position entity-id
  preview   AQP-INFO.INFO_AQP-SCR|SetBoostSlot patron account bc position entity-id
```

**Rules the UI must surface rather than discover:**

- A slot may only be set to a score entity that **EXISTS** (triplet id or score id). The chain
  refuses otherwise with `Score Entity <id> does not exist`.
- Clearing a slot = setting it to `BAR`. One path, one capability, one price.
- Slots **auto-populate on stake** while a position is free. A user arriving at this page will
  usually find it already filled in — say so, or it reads as something they did not do.
- A full allocation **never evicts to make room.** A new deb-enabled score simply is not boosted.
  That is the thing users will ask about; it needs a sentence on the page, not in a tooltip.
- **A triplet counts as ONE position**, not three.
- An **unallocated** deb-enabled score earns at `deb = 1.0` and takes no booster promile. It still
  earns; it is just not multiplied. Showing it as "0" would be wrong.

## 4. WHAT CHANGED UNDERNEATH — three things the UI reads that moved

**`C_InjectStream` now works on EVERY FVT.** Any copy that says streaming needs the owner to latch
the aggregator first, or that latching costs the aggregator its boosts permanently, is wrong. The
latch is deleted. Remove the latch button and the warning that went with it.

**Collect got cheaper and its preview shape changed.** `XI_1|CollectPayCore`'s Phase 6 (a deb
refresh) and Phase 7 (the forced-fix penalty) are both gone, so `URCi_CollectFull` is now
*payout leg + collect leg* and no longer quotes a penalty term. `URC_CollectForcedFixIgnis` is
deleted. Anything rendering "includes a forced-fix penalty" should stop.

**`FVT|Schema` lost `stream-eligible`.** Reading that key will not compile against the new schema.
Pre-V80 rows keep the value as an unreachable orphan — if any client compares whole row objects
for equality, old and new rows will differ by that key.

## 5. THE ELITE-AURYN PATHS — this is the one that can break a working screen

After V80's step 04, `TS01-C1`'s generic DPTF ops **refuse an Elite-Auryn id**:

```
  <id> is an Elite-Auryn class token: use the TS02-C4 ELITE|C_* entrypoints,
  which recompute the affected scores
```

Every UI path that transfers, mints, burns, wipes or transmutes **Elite-Auryn** must move to
`TS02-C4`. Argument lists are identical — only the module and the `ELITE|` prefix change. The
full table is in `HANDOFF-v80-cronoton-impact.md` §4.

**Freeze / reserve / vest / sleep / hibernate are NOT affected** and must keep using the generic
ops: the tier is a function of the account's total, which a bucket move does not change.

**Detecting it generically:** `ELITE.URC_IzIdEA <id>` answers whether an id is an Elite-Auryn class
token. The same predicate gates both doors, so a client can route on it without a hard-coded list.

## 6. WHAT **NOT** TO DO

**Do not rebuild a staleness indicator.** `URH_FvtStalePresentUsers` survives and will answer, but
it is the **oracle** — it exists so tests can prove the invariant holds, and it costs >1.5M gas on
a 220-member farm. A dashboard that polls it has reintroduced the problem V80 removed, off chain
and at the UI's expense. If a screen wants to say "this farm is healthy", the honest answer is that
it structurally cannot be otherwise.

## 7. OUTSTANDING BEFORE ANY OF THIS SHIPS

The `@ouronet/talos-registry` publish and the UI dependency bump are **still outstanding from
before V80** — the package is staged into `node_modules` by hand, so a fresh `npm install`
restores the pre-V76 names. V80 adds nine deletions and a new module to that same gap. Publish
first; rewire against the published registry, not against a hand-staged tree.
