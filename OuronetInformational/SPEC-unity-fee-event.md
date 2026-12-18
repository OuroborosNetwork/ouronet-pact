# `UNITY|FEE` — Unity activity, per block, per chain

**Status:** implemented 2026-12-11. Ships to Homunculus as
`Deploy/PureV69/homunculus/27_ALLCHAINS_unity-REDEPLOY-fee-event.pact`; folded into
`Deploy/PureV69/mainnet/03_ALLCHAINS_unity.pact` for mainnet.
**Pinned by** `<<U-FEV1>>`..`<<U-FEV5>>` in `REPL/unity-harness.repl`.

## The question it answers

*How much Unity fee is being generated, per block, on each of the ten chains?* — as a measure
of economic activity over time.

## The event

```pact
(defcap UNITY|FEE:bool (amount:decimal injected:bool) @event true)
```

| | |
|---|---|
| `amount` | the volumetric fee charged, in Unity (12 dp) |
| `injected` | `true` — went straight into the Vesta Vault (home chain)<br>`false` — parked in **this** chain's escrow, awaiting carry |

Emitted **once per fee, on the chain and at the block where it was charged**, by
`XI_UnitySettleFee` — after the fee has been routed, so an indexer only ever sees fees that
actually landed somewhere.

**It carries no chain and no height on purpose.** Chainweb tags every event with the block and
chain it fired on; putting them in the parameters would duplicate the index and create a second
thing that can disagree with it.

## Why the two existing signals cannot answer it

This was not added before checking what was already there. Both existing signals are real and
both give a wrong answer to *this* question.

**`UNITY|FeeTally.fee-injected`** is **cumulative and chain-0 only**. A running total read at
the head says nothing about *when*; a time series cannot be recovered from it without having
sampled it at every height — which is the thing one would need the event to do.

**`UVV|INJECT`** fires on **arrival at the vault** and conflates three sources: fees, voluntary
`C_UVV|Inject` donations, and the **coinbase emission share**. It carries only `amount` —
`XI_UVV|Receive`'s `fee` flag never reaches it — so an indexer cannot separate activity from the
emission *schedule*, which is not activity at all.

**And both are late and misattributed off chain 0.** A fee charged on chain 5 goes to that
chain's escrow silently and reaches the vault only when a later departure drains it — recorded
under **chain 0's** height, at the block of the drain rather than of the transfer. Plotted from
arrivals, chain 5's activity appears on chain 0, hours or days late, in bursts that are escrow
sweeps rather than economic events.

## Why an event and not a table, and not the coinbase

The original request was a row per block. Measured:

```
2,880 blocks/day x 10 chains = 28,800 rows/day = 10.5 million rows/year, for ever
```

— most of them recording that **nothing happened**, since the majority of blocks carry no Unity
transfer at all. And written on `coin.coinbase`, the one path where an abort is not a failed
transaction but a **halted chain**: measured on Homunculus, the coinbase output sits in its own
block-payload field with `gas = 0` — no limit, no payer, no price, nothing to calibrate, and no
graceful failure. StoaChain paid ~16h and a fleet-wide rollback on 2026-11-09 for one schema
column read on that path.

An event costs no storage, is paid by the transaction that generated the fee, and Chainweb
indexes it per block per chain permanently whether or not anyone is listening yet.

## The defect this required fixing first

`XI_UnityDepart` **open-coded** `XI_UnitySettleFee`'s home-or-escrow branch, including its own
`(> fee 0.0)` guard where that function already returns early on zero. Two copies of *"where
does a fee go"*.

It was not a cosmetic duplication, and the event is what exposed it:

- emit in **one funnel** → every cross-chain departure's fee is invisible
- emit in the two **leaves** instead → a carried escrow is counted a **second time** when it
  reaches the vault, because `XI_UVV|Receive(carried, true)` is the same money moving, not new
  activity

**One funnel is what makes one emit both complete and non-duplicating.** The departure now calls
`XI_UnitySettleFee`; only the escrow **drain** stays inline, because draining is not fee routing
— a chain may be carrying earlier fees home when this transfer contributed none.

## Counting rules for an indexer

Each of these would otherwise produce a plausible-looking wrong chart.

- **A zero fee emits nothing.** Transfers under 1.0 Unity are below the dust floor
  (`VTT|RESCALE-FLOOR`), and a same-address cross-chain relocation is exempt by design.
  Absence means *no fee*, not a missing record — do not store zeros. (`<<U-FEV4>>`)
- **A carried escrow emits nothing.** Already counted when it was escrowed on its source chain.
  Do not double-count.
- **A cross-chain departure emits at most one event.** (`<<U-FEV5>>` — the regression test for
  the dedupe above.)
- **A bulk transfer of N legs emits ONE event** for the batch total, not N.
  `XI_BulkSpend` settles once per batch: *"N legs produce N fees, but a single escrow credit or
  a single vault injection, not N of them."*

## Availability and backfill

Live on a chain once file 27 has landed there. Probe by charging a fee and looking for a
`stoa-ns.UNITY.UNITY|FEE` event; its absence means the module predates the file.

**There is no history before the deploy height.** Events are not retroactive. Earlier activity
is recoverable only as the chain-0 cumulative `UNITY|FeeTally.fee-injected`, which has no
per-block resolution. Any chart must start at the deploy height and say so.
