# HANDOFF — the mocknet node, for whoever builds it

<!-- purpose: HANDOFF to the node operator: what the mocknet is, why it exists, what to deploy on it, what to observe, and what to hand back. -->

**Scope split, owner, 2026-12-09:** *"Just finish the deploy pipeline, we test it in REPL to see
that it works correctly, and make a handoff for the other agent regarding the mockup fake node
testing… I'll take care of the node testing part with the other agent."*

The contracts and both deploy rounds are **done, REPL-tested and committed**. This document is the
seam. It carries the owner's own account of what this tier of testing *is*, because that is the
part that cannot be inferred from the files.

The canon is [`../HOW-MOCKNET-TESTING-WORKS.md`](../HOW-MOCKNET-TESTING-WORKS.md). Read it. What
follows adds the node-side specifics and the two rounds.

---

## 1. What this is, in the owner's words

> *"We'd be running a local instance of a chainweb node that is separate from the network, a
> single segregated node, but loaded with the live database, against which we deploy the whole
> deploy pipeline, and observe behaviour: if the chain continues mining, and if it starts
> producing unity correctly at the target block. That's why it needs another network name.*
>
> *Basically we clone the chain locally and test against a 'mockup' stoachain network, instead of
> releasing the code on mainnet and hoping for the best — basically our very own 'live' test net
> made of mainnet data, so to say.*
>
> *There is a backup flag with which you can output the whole live blockchain database and we
> deploy against it, we run a node separately with a different network name and we test against
> this isolated node which would mine via CPU mining to propagate blocks.*
>
> *We should canonize this way of testing, which means:*
> *1) pulling backup from the live chain.*
> *2) installing chainweb with a different mainnet name — meaning the chainweb we'd be running
> would have to be modified accordingly, so it doesn't collide with the real mainnet network.*
> *3) deploying the deploy pipeline against it.*
> *4) observing behaviour.*
>
> *This is a higher-end tier testing, only done when modifications involve the `coin` module,
> which can potentially break the network. And we want for the bugs to break the 'mockup'
> network, not observe all of a sudden that the live network is fucked.*
>
> *The final green light is earned once we deploy it on a mockup chain running locally on the
> server from an extracted backup with an artificially lower unity start blockheight. For example
> we deploy the contracts at a given block then wait 10-15 minutes for that blockheight to pass,
> and observe two things: 1) the deployment don't break and stalled the chain, 2) once the
> blockheight passed unity is generated correctly. Then and only then we have had passed all the
> tests."*

## 2. Why it is required here, and why no amount of REPL work replaces it

`coin` is the only module in the system whose code runs **unattended on every block** —
`coin.coinbase` is called by the miner, not by a user. Every other module can at worst break a
transaction. `coin` can break **block production**, and that failure is uniquely unrecoverable:

> a halted chain cannot accept its own repair, **because a transaction needs a block.**

StoaChain has paid for this once — **2026-11-09, ~16 hours, a fleet-wide rollback**, caused by one
added schema column being read on the coinbase path.

**A REPL cannot stall.** It has no block production at all; load a module, run assertions, process
exits. Our suite proves the *arithmetic* of the Unity split to twelve decimals and is completely
silent about whether ten chains keep moving. That is the gap you are closing.

## 3. What to build

A **single segregated chainweb node**, restored from a **backup of the live database**, running
under a **network name that is not mainnet's**, **CPU mining** its own blocks.

**Not a devnet.** A devnet proves code loads. This must prove code survives **the real rows** —
accounts that already exist, guards rotated years ago, a vault row written before a column
existed. That is exactly where the 2026-11-09 outage lived.

**The rename is the isolation**, and it is stronger than a firewall rule: a node on another
network cannot peer with mainnet *even by accident*, so there is no setting left that anyone can
get wrong in a way that leaks a mock transaction onto the real chain. Chainweb has to be modified
accordingly so the two cannot collide.

**Checked on our side — and it is the premise the whole method rests on:** the contracts carry
**no network dependence at all**. The only occurrence of the network string in `coin.pact` or
`0_Stoa/unity/01_UNITY.pact` is a `format` message about allocations. The mocknet therefore runs
**the same contract**. *If a module ever branches on the network name, tell us — the premise is
gone and the canon is wrong until it is fixed.*

## 4. What to deploy — ONE round, six transactions, order forced at every step

`Deploy/PureV69/` — the **chain scope is in every filename**, so you never have to look it up:

| # | file | chains | signer |
|---|---|---|---|
| 01 | `01_ALLCHAINS_interfaces.pact` — `StoaChainIdsV1` + `UnityMakerV2` | all ten | `stoa-ns` namespace admin |
| 02 | `02_ALLCHAINS_coin.pact` — coin + vault repair + mint authority | all ten | a Stoa master, **unscoped** |
| 03 | `03_ALLCHAINS_unity.pact` — UNITY, module-only | all ten | UNITY governance |
| 04 | `04_ALLCHAINS_MANUAL_register-unity-mint.pact` | all ten | a Stoa master, **unscoped** |
| 05 | `05_ALLCHAINS_coin-coinbase-mint.pact` — **THE IRREVERSIBLE ONE** | all ten | a Stoa master, **unscoped** |
| 06 | `06_CHAIN0_o-ui-two.pact` — the dot-pin closure | **chain 0** | `ouronet-ns` Demiurgoi |

`coin` is deployed **twice** — `02` without the coinbase call, `05` with it — and that is a
property of the gate, not a style choice (see below). Each round file carries its own header
restating its position and why.

**Why each step sits where it does:**

- **01 → 02** — `coin` `implements stoa-ns.StoaChainIdsV1`, and an `implements` of a missing
  interface is **fatal at load**. 02 will not deploy without it.
- **the interfaces are their own transaction** — a deployed interface can *never* be re-sent,
  even byte-identically. Bundling them in would make that transaction un-re-sendable, and `02`
  carries a repair block written to be idempotent *precisely so it can* be re-sent after a
  timeout.
- **02 → 03** — UNITY binds `coin` in a modref, and a modref needs its **module** present at
  load. Measured: `Cannot find module`.
- **02 → 04** — the guard is `(create-capability-guard (coin.UNITY|MINT))`; it cannot be built
  before that capability exists.
- **04 → 05, AND 04 MUST BE CONFIRMED ON ALL TEN CHAINS FIRST.** ⛔ The one that bites.
  `XE_MintBlock` opens with `(P|UEV_IMC-Critical)`, an `enforce`. Send `05` where the guard is
  unregistered and that chain's coinbase aborts **every block**, production stops, and `04` can
  then **never be sent** — a transaction needs a block. **One chain missed is one chain dead.**
  Verify per chain, `/local` and free:
  ```
  (contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))   ;; must be TRUE
  ```
- **05 → 06, and NOT 02 → 06.** `O-UI-TWO` dot-calls `coin`, so its closure pins coin's **hash**.
  Reshipped after `02` it would be pinned to the *intermediate* coin and `05` would strand it
  again with `hash not blessed`. A dot-pinned caller reships after the **last** deploy of what it
  pins.

**Send the whole pipeline, not a sample.** A test that sends the interesting transaction and skips
the rest has tested a sequence that will never happen.

**Do NOT send `A_SealImp`.** Sealing the critical IMP chain is irreversible and is the last act of
wiring, after a real block has been seen to mint.

### The lowered boundary

Unity genesis is Stoa block **1,000,001**; mainnet is near 815,000. Waiting for the real boundary
is not a test — so lower it on the mock:

```bash
python3 REPL/tools/_coindeploy.py --write              # the real rounds first
python3 REPL/tools/_coindeploy.py --mock <height>      # -> Deploy/PureV69/MOCK-<height>/
```

It **refuses to write unless exactly one line differs** from the real round — UNITY's
`(defconst UNITY|GENESIS-STOA-HEIGHT:integer …)` — diffed against the artefact **on disk**, which
is the only thing that can actually be sent. `MOCK.md` carries the proof. Four guards, all
negative-tested.

**Pick `<height>` from this node's own measured rate**, never by analogy with mainnet — CPU mining
will not match it:

```bash
python3 REPL/tools/_unitylive.py --node http://<mock> --network <mock-net> \
                                 --genesis 1000000 --watch 180 --advise 12
```

prints `HEIGHT ADVICE` naming the height ~12 minutes out. Too low and the mint fires *during* the
deploy, testing nothing; too high and it is a wait, not a test. **Leave room for all six
transactions to land first** — if sending takes longer than the window, raise `--advise` and
regenerate.

> Note: `--mock` lowers the height in file `03` (UNITY) and copies the rest unchanged — no other
> file in the round contains the genesis height, so nothing else needs a variant.

## 5. What to observe

**Prove the node is mining BEFORE you deploy anything.** A chain that was already stuck tells you
nothing about your round, and "it stopped" is precisely the verdict you are looking for.

```bash
python3 REPL/tools/_unitylive.py  --node http://<mock> --network <mock-net> \
                                  --genesis <height> --watch 300
python3 REPL/tools/_vaultsweep.py --node http://<mock> --network <mock-net>
```

Both take `--node`/`--network`, or `OURONET_NODE` / `OURONET_NETWORK` exported once. **The network
name goes in two places for every read** — a URL path segment *and* the `networkId` inside the
command — so getting one right gives a `404` or a rejected command, which during this test reads
like a broken contract rather than a misaddressed request.

**Observation 1 — it did not break or stall the chain.** Every chain still producing blocks:
before the deploy, immediately after, and again some minutes later. `_unitylive.py` polls to a
deadline and marks each chain the moment it advances (a 20-second window once reported six healthy
mainnet chains as stalled — the window was shorter than the block time). Watch the logs for
`hash not blessed`, `Key not found in object`, or an aborting coinbase.

**Observation 2 — past the target block, Unity is generated correctly.** `[4] CORRECTNESS` must be
green, and "correctly" means all of:

| check | what a failure would mean |
|---|---|
| every chain **still advancing** | the mint aborts on some block — the unrecoverable case |
| `unbacked = 0`, every chain | Unity exists that no account holds, or the reverse |
| the foundation holds **500,000,000** | the Unity-height-0 branch did not pay the premine |
| vault `drift = 0`, `books-drift = 0` | the vault's books disagree with its own rows |
| vault **balance ≥ books** | claims are unbacked — the money is not there |
| local supply **> 0** on every chain | the per-chain share is not reaching block producers |
| the **braid identity** holds | the chain count UNITY was deployed against is stale |
| vault/premine on **chain 0 only** | whole-block shares paid per chain — a **10× over-mint** |
| URV vault still coherent (`_vaultsweep`) | the dust retirement broke the vault it was meant to fix |

The tool reports the two observations **separately and refuses to conflate them** — on a chain
where a round has not landed, or which has not crossed the boundary, it says so and tells you it
is **not** the green light.

**If any chain stalls, nothing ships.** The rounds are cheap to rebuild; a halted mainnet is not.

## 6. What to hand back

```bash
python3 REPL/tools/_mocknet.py --template Deploy/PureV69
```

Fill it in from the real run: backup time, network name, node, target block, which transactions
went where, **both observations with figures**, who watched it, and a verdict. **An unfilled
template is fatal**, deliberately — a tick-box that passes while recording nothing is worse than
no check at all.

Then `python3 REPL/tools/_mocknet.py --presend Deploy/PureV69` must print **"Clear to send"**.

`--check` reports an untested round as **PENDING** on every gate run — visible, blocking nothing,
because this is your workstream and a gate that stays red on an obligation its reader cannot clear
teaches people to stop reading it. `--presend` is what refuses.

## 7. What we already know works, and what only you can answer

Proven in the REPL (`unity-harness.repl`, **670 assertions, 0 failures**):

- pre-genesis, the coinbase **completes** and mints nothing — `<<U-CB1/2>>`;
- one block past the boundary, the miner is paid its per-chain share, the vault's **account and
  books** both grow by the stake share, supply rises by exactly chain + stake, and the **STOA**
  emission still happens in the same call — `<<U-CB3–7>>`;
- holding nothing is **refused** and holding `coin.UNITY|MINT` **mints**, with coin's real guard
  on the sealed critical chain — `<<U-WIRE1–5>>`;
- the braid identity is exact, whole-block shares are confined to the home chain, and a miner
  whose Unity guard differs from its coin guard still gets paid without the stored guard being
  overwritten.

**What none of that can tell us: whether ten real chains keep mining across the boundary.** That
is yours, and it is the green light.
