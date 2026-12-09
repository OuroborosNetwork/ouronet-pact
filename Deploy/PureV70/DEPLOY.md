# Deploy/PureV70 — DEPLOY CARD · **THE COINBASE STARTS MINTING UNITY**

> ## STATUS 2026-12-09 — BUILT, GATE GREEN, **NOT SENT**
>
> **One transaction, and it is the only irreversible act in the whole Unity rollout.**
> It must not be sent until **(a)** every transaction of `Deploy/PureV69` is on all ten chains,
> and **(b)** the mocknet boundary test has been run — see
> [`HOW-MOCKNET-TESTING-WORKS.md`](../../OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md).

| | |
|---|---|
| transactions | **1** — `00_deploy.pact`, **all ten chains**, a Stoa master (unscoped) |
| what changes | `coin.coinbase` gains **one call**: `UNITY::XE_MintBlock` |
| interfaces · tables | **0 · 0** |
| size | 112,015 B → size charge **~245 gas**; exec ~126 K of 2 M |
| verified | gate **GREEN** · `unity-harness` **670/0**, incl. `<<U-CB1–7>>` |

## What it does, and what it deliberately does not

```pact
(with-capability (UNITY|MINT)
    (let ((ref-UNITY:module{stoa-ns.UnityMakerV2} stoa-ns.UNITY))
        (ref-UNITY::XE_MintBlock account account-guard
                                 (at "block-height" (chain-data)))))
```

**It mints nothing for about 185,000 blocks.** Unity genesis is Stoa block 1,000,001 and the chain
is near 815,000. `XE_MintBlock` **returns a sentence** before then rather than enforcing — which
is why sending this early is *safer* than gating it in `coin`: the cross-module path, the IMC
guard and the modref binding all go live at a moment somebody **chose**, under observation, and
run a quarter of a million times before a single Unity exists. Gate it in `coin` instead and the
path is first exercised at block 1,000,000, unattended.

**A modref, never a dot call.** A dot call would inline UNITY's dependency closure and pin its
hash into `coin`, destroying the only remedy the design has: a bad emission is fixed by upgrading
**UNITY alone** — one module, one namespace, atomic, no block missed, `coin` untouched. Unity has
no kill switch, so that remedy *is* the safety story.

## ⛔ PureV69 FILE 03 MUST ALREADY HAVE RUN ON EVERY CHAIN

`XE_MintBlock` opens with `(P|UEV_IMC-Critical)`, an **`enforce`**. Send this with `coin`'s guard
unregistered and the coinbase aborts **on every block**, block production stops, and the
registration can then **never be sent** — a transaction needs a block. That is the 2026-11-09
outage, deliberately.

Verify on **all ten** chains before sending anywhere, `/local` and free:

```
(contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))   ;; must be TRUE
```

or `python3 REPL/tools/_unitylive.py --node <n> --network <net>`, whose `[2] WIRING` section
answers exactly this per chain and distinguishes *"round 00 not landed"* from *"present but not
registered"*.

## Why this is a separate round at all

**Two coin deploys are unavoidable, and it is a property of the gate rather than of style.** Any
registration involving `coin` needs `coin` to already exist — the guard is
`(create-capability-guard (coin.UNITY|MINT))`, so it cannot be built before that capability does.
And the coinbase must not call the mint before the guard is registered. So the order is forced:

```
coin WITHOUT the call  →  UNITY  →  register the guard  →  coin WITH the call
   (PureV69/01)          (69/02)      (69/03)                (THIS ROUND)
```

Which was also the owner's own account of how it was done the first time — *"we deployed coin,
then deployed unity then upgraded coin and so forth"* — and it is **proven**, not assumed:

```
1] coin-A loaded -> stage 1
2] unity loaded, sees 2 chains
3] coin-B loaded -> stage 2 ; unity via modref says 2
4] unity still answers after coin was upgraded under it: 2
5] and coin-B reaches unity: 2
```

## The artefact is GENERATED, and `coin.pact` stays the live mirror

`_coindeploy.py --write` composes this file as `00_StoaSandbox/coin.pact` **plus one anchored
block**; `--check` is fatal in the gate.

**The block is not in `coin.pact` on purpose.** A modref *value* binding needs its module present
at **load** — measured: `Cannot find module`. The Stoa sandbox deploys `coin` at phase 04 and
UNITY at the end of Stage 1, so putting the call in `coin.pact` would make **every REPL suite in
the repo fail to load**. The sandbox cannot be reordered either, because UNITY binds `coin` for
the chain set. So `coin.pact` remains the single hand-maintained source and the live mirror, and
the coinbase variant is composed — two hand-kept coin sources would drift, and the symptom would
be shipping a module that is not the one the gate's assertions ran against.

Four guards, and they refuse rather than guess: the anchor must appear **exactly once**, `coin`
must still define `UNITY|MINT`, `coin.pact` must **not** already name `stoa-ns.UNITY`, and the
result must contain **exactly one** `ref-UNITY::XE_MintBlock`. All four read **stripped code**,
not raw text — the first version checked raw and refused to emit, because `coin.pact` *mentions*
`stoa-ns.UNITY` three times in comments.

## What the REPL proves — `<<U-CB1–7>>`

It loads **this artefact** as a real coin upgrade, after UNITY and after the guard is registered
and the chain sealed (the live ordering), then calls `coin.coinbase`:

| | |
|---|---|
| `U-CB1/2` | at height 815,000 the coinbase **completes** and mints **no** Unity |
| `U-CB3` | one block past genesis, the miner is paid its per-chain share |
| `U-CB4/5` | the vault's **account** and its **books** both grow by the stake share |
| `U-CB6` | local Unity supply rose by chain + stake and nothing else |
| `U-CB7` | the **STOA** emission still happened in the same coinbase |

Only the **height** moves between `01` and `02` — nothing is redeployed — which is exactly what
happens on chain at the boundary.

**And the REPL still cannot answer the question that matters: whether ten real chains keep
mining across it.** A REPL has no block production. That is the mocknet test, and it is the
green light.
