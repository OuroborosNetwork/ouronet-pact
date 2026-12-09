# HANDOFF — the mocknet node, for whoever builds it

<!-- purpose: HANDOFF to the node operator: what the mocknet must be, what to deploy on it, what to observe, and what to hand back. -->

**Scope split, owner, 2026-12-09:** *"We should prepare the contracts, and I'll handle the part
with the node with another agent. We just worry about making the deploy pipeline. The other agent
will concern itself with the network we'd be testing this on."*

So this document is the seam. The contracts and the deploy pipeline are **done and committed**;
what follows is everything the node side needs, and nothing about how to build Pact.

**Read [`../HOW-MOCKNET-TESTING-WORKS.md`](../HOW-MOCKNET-TESTING-WORKS.md) first** — it is the
canon and it is not restated here.

---

## 1. What you are building

A **single segregated chainweb node**, loaded with a **backup of the live database**, running
under a **network name that is not mainnet's**, mining on **CPU** so it produces its own blocks.

Not a devnet. A devnet proves code loads; this must prove code survives **the real rows** — the
accounts that already exist, the guards rotated years ago, the vault row written before a column
existed. That is where the 2026-11-09 outage lived.

**The rename is the isolation.** A node on another network cannot peer with mainnet even by
accident, so there is no setting left that someone can get wrong in a way that leaks a mock
transaction onto the real chain. Chainweb has to be modified accordingly so the two cannot
collide.

**Checked on our side, and it is the premise the whole method rests on:** the contracts carry **no
network dependence at all** — the only occurrence of the network string in `coin.pact` or
`0_Stoa/unity/01_UNITY.pact` is a `format` message about allocations. The mocknet therefore runs
*the same contract*. If a module ever branches on the network name, tell us: the premise is gone
and the canon is wrong until it is fixed.

## 2. What to deploy on it

`Deploy/PureV69/` — **five transactions, in this order**, and the order is forced rather than
preferred (reasons in `Deploy/PureV69/DEPLOY.md` §2–§3):

| # | file | chains | signer |
|---|---|---|---|
| 00 | `00_deploy.pact` — `StoaChainIdsV1` + `UnityMakerV2` | **all ten** | `stoa-ns` namespace admin |
| 01 | `01_deploy.pact` — `coin` + the vault repair | **all ten** | a Stoa master, **unscoped** |
| 02 | `02_deploy.pact` — `UNITY`, module-only | **all ten** | UNITY governance |
| 03 | `03_MANUAL_register-unity-mint.pact` | **all ten** | a Stoa master, **unscoped** |
| 04 | `04_deploy.pact` — `O-UI-TWO`, module-only | **chain 0** | `ouronet-ns` Demiurgoi |

**00 must land before 01**: `coin` implements `StoaChainIdsV1`, and an `implements` of a missing
interface is fatal at load. **01 before 02**: UNITY binds `coin` in a modref and a modref needs
its module present at load. **01 before 03**: the guard is built from `coin.UNITY|MINT`. The
interfaces are their own transaction because a deployed interface can never be re-sent, and 01's
repair block is deliberately re-sendable.

**Send the whole pipeline, not a sample.** A test that sends the interesting transaction and skips
the rest has tested a sequence that will never happen.

**Do NOT send `A_SealImp`.** Sealing the critical IMP chain is irreversible and is the last act of
wiring, after a real block has been seen to mint.

### The lowered boundary

Unity genesis is Stoa block **1,000,001** and mainnet is ~815,000, so waiting for the real
boundary is not a test. Generate a mock round with the gate lowered:

```bash
python3 REPL/tools/_coindeploy.py --write              # the real round first
python3 REPL/tools/_coindeploy.py --mock <height>      # -> Deploy/PureV69/MOCK-<height>/
```

It **refuses to write unless exactly one line differs** from the real round — UNITY's
`(defconst UNITY|GENESIS-STOA-HEIGHT:integer …)` — compared against the artefact **on disk**,
which is the only thing that can actually be sent. `MOCK.md` carries the proof. Four guards, all
negative-tested.

**Pick `<height>` from the node's own measured rate, never by analogy with mainnet** — CPU mining
will not match it:

```bash
python3 REPL/tools/_unitylive.py --node http://<mock> --network <mock-net> \
                                 --genesis 1000000 --watch 180 --advise 12
```

prints `HEIGHT ADVICE` with the height that is ~12 minutes out. Too low and the mint fires
*during* the deploy, testing nothing; too high and it is a wait rather than a test. **Leave room
for all five transactions to land first.**

## 3. What to observe

Two observations, reported **separately**. `_unitylive.py` does both and refuses to let a
half-pass read as a pass:

```bash
python3 REPL/tools/_unitylive.py  --node http://<mock> --network <mock-net> \
                                  --genesis <height> --watch 300
python3 REPL/tools/_vaultsweep.py --node http://<mock> --network <mock-net>
```

Both take `--node`/`--network` (or `OURONET_NODE` / `OURONET_NETWORK`). **The network name goes
in two places for every read** — a URL path segment *and* the `networkId` inside the command — so
getting one right gives a `404` or a rejected command, which during this test reads like a broken
contract rather than a misaddressed request.

1. **Did it break or stall the chain?** Every chain still producing blocks — **before** the
   deploy (prove the node is healthy first; a chain that was already stuck tells you nothing),
   immediately after, and again some minutes later. Watch the logs for `hash not blessed`,
   `Key not found in object`, or an aborting coinbase.
2. **Past the target block, is Unity generated correctly?** The table in
   `Deploy/PureV69/DEPLOY.md` §6 lists every check and what each failure would mean.

**If any chain stalls, nothing ships.** The round is cheap to rebuild; a halted mainnet is not.

## 4. What to hand back

```bash
python3 REPL/tools/_mocknet.py --template Deploy/PureV69
```

Fill it in from the real run — it asks for the backup time, the network name, the node, the
target block, which transactions went where, both observations **with figures**, who watched it,
and a verdict. **An unfilled template is fatal**, deliberately: a tick-box that passes while
recording nothing is worse than no check at all.

Then `python3 REPL/tools/_mocknet.py --presend Deploy/PureV69` must print **"Clear to send"**.

## 5. One thing you will hit, and it is ours not yours

**Observation 2 cannot be fully satisfied by this round.** `Deploy/PureV69` ships the mint and
wires it, but **nothing calls it yet** — the coinbase change is a separate, later round, because
registering the guard requires `coin` to define the capability first and a coinbase calling an
unregistered guard aborts every block on every chain.

So on this round you can prove **observation 1** completely, and observation 2 only to the extent
of *"the mint exists, is reachable, and minting it by hand produces the right figures"*. The full
boundary test — blocks crossing the target height and Unity appearing by itself — needs the
coinbase round, which is **blocked on a design decision on our side** (a deploy-order cycle; see
`DEPLOY.md` §4). We will tell you when it exists; the mocknet will then need re-running with both
rounds.

Worth knowing now so you build the node expecting to use it twice.
