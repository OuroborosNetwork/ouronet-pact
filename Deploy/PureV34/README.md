# PureV34 — `URH_14|PoolsForAsset`

**Generated** by `python3 REPL/tools/_purev34.py --write`. `--check` diffs it against the sources.

**One transaction, one module, `ouronet-ns`, chain 0.** Ouronet admin signs.

| file | bytes | contents |
|---|---|---|
| `01` | 31,724 | `OUiFourteenV2` + `O-UI-FOURTEEN` |

---

## Why

`URH_14|PoolForAsset` filters every pool by asset and ends on:

```pact
(if (= (length hit) 0) (ref-U|CT::CT_BAR) (at 0 hit))
```

**The first match. The rest discarded, and nothing said about them.** Correct while one asset
meant one pool — and wrong from the day `SStoaLpPool` was issued over the LP `DHOuroLp` already
took. `AQP-POOL` has **no uniqueness check on the asset**, deliberately: two pools over one
token is how a holder *chooses* which farm to stake into.

**What it cost, 2026-11-22.** OuronetUI filled its stake form's `pool-id` from that reader, so a
staker standing on the SStoaLpPool page staked **1,000,000 frozen LP into `DHOuroLp`**. Nothing
failed: the transaction succeeded, the wrong id was shown as a pre-filled SYSTEM value, and the
pool's own positions tab correctly reported nothing — because there genuinely was nothing in
*that* pool. **Every surface told the truth about the wrong pool.**

## What ships

`URH_14|PoolsForAsset:[string]` — every pool carrying the asset.

**The singular stays.** It is correct for a caller that already knows which pool it means, and
pinning its behaviour is what stops someone "fixing" it into a plural and breaking them. It now
carries a `!!` warning pointing here, naming the incident.

**The two answer differently on "none":** `BAR` from the singular, an **empty list** from the
plural. A caller must not test the plural against BAR.

## Additive — nothing cascades

`OUiFourteenV1 → V2`, and **no other module names that interface**. O-UI-FOURTEEN is an
AppRead; its only consumer is the UI, over `/local`.

## Two planner notes this round forced

**O-UI-FOURTEEN is in NO deploy chain.** AppReads load from `modules/APPREADS-OuronetUI.repl`,
which the planner never globs, so it arrives through `extra`.

**`extra` gained an append mode.** An entry previously required an anchor already in the round,
which is unsatisfiable when the round's only module is in no deploy chain: the planner reported
*"modules needing redeploy: 1 / modules deployed: 0"* and then died inside `max()` on an empty
batch list — a true statement delivered as a crash. `after = None` now appends.

`also` is **not** the answer for that case despite looking like it: `also` widens the keep-set,
but a file still has to appear in some loader block to be placed, and AppReads appear in none.

## Coverage

`modules/AQP-TWO-POOLS-ONE-LP.repl` already built the exact shape — two pools over one LP — and
asserted nothing about what an asset-keyed reader would answer. **The gap was not the fixture,
it was the question nobody asked of it.** Four assertions now:

| | |
|---|---|
| `<<2P-R1>>` | the plural returns **all three** pools over that LP (`DHOuroLp` was already there, from `[6.2.9]`) |
| `<<2P-R2>>` | including both this suite built, and the pre-existing Ouro pool |
| `<<2P-R3>>` | **the singular picks `DHOuroLp`** — the mainnet incident, reproduced |
| `<<2P-R3b>>` | …which is neither pool this suite is about |
| `<<2P-R4>>` | BAR from the singular on an unpooled asset, `[]` from the plural |

`<<2P-R3>>` asserts the **specific wrong answer**, not "returns something". *"It answers one of
them"* would have passed on chain too, because one-of-them is all it ever does.

## The UI fix does not need this round

OuronetUI's stake form was corrected separately: `PoolsTab` now passes its route's real pool-id
through `aqpPoolIdOverride`, so staking from a pool page uses **that** pool and never re-derives
one from the asset. That is live without any deploy. This reader is what lets the UI *show* the
sibling pools rather than silently pick one.
