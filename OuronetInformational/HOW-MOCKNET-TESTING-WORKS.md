# How mocknet testing works — a cloned chain, and why `coin` cannot be tested any other way

<!-- purpose: MANDATORY before deploying any change to the `coin` module: clone the live chain to a renamed single-node network, deploy the whole pipeline, observe mining and emission. -->

Owner ruling, 2026-12-09. Written down because it is a **tier of testing**, not a step in one
round, and because the thing it protects against is the one failure this project cannot undo.

> *"We'd be running a local instance of a chainweb node that is separate from the network, a
> single segregated node, but loaded with the live database, against which we deploy the whole
> deploy pipeline, and observe behaviour: if the chain continues mining, and if it starts
> producing unity correctly at the target block. That's why it needs another network name.*
>
> *Basically we clone the chain locally and test against a "mockup" stoachain network, instead of
> releasing the code on mainnet and hoping for the best — basically our very own "live" test net
> made of mainnet data, so to say.*
>
> *This is a higher-end tier testing, only done when modifications involve the `coin` module,
> which can potentially break the network. And we want for the bugs to break the "mockup"
> network, not observe all of a sudden that the live network is fucked."*

## When it is required

**Any change to `coin`.** That is the whole trigger, and it is narrow on purpose — this is
expensive and it is not the tax on an ordinary round.

`coin` is the only module in the system whose code runs **unattended on every block**:
`coin.coinbase` is called by the miner, not by a user. Every other module can only break a
transaction. `coin` can break **block production**, and that failure is uniquely unrecoverable:

> a halted chain cannot accept its own repair, **because a transaction needs a block**.

StoaChain has already paid for that lesson once — 2026-11-09, ~16 hours, a fleet-wide rollback,
caused by one added schema column being read on the coinbase path. No amount of REPL testing
would have caught it, for the reason in the next section.

`REPL/tools/_mocknet.py` enforces this mechanically: a deploy round that ships `coin` must carry
a `MOCKNET-SIGNOFF.md` recording a real run. *"Only done when modifications involve the coin
module"* is a rule about when a human must do something, and a rule like that lasts about six
weeks unless something checks it.

**The fatality follows the act that needs the evidence, not the gate.** An unsent round with no
sign-off is **PENDING** — reported on every gate run, blocking nothing, because the node work is
frequently owned by somebody other than whoever is writing the contracts and a gate that stays
red for days on an obligation its reader cannot clear teaches people to stop reading it. What *is*
fatal: a **sealed** round with no sign-off (it reached mainnet without the test), a sign-off that
is still a template or not GREEN (a record saying nothing is worse than none), and
**`--presend Deploy/<round>`**, which refuses outright. Run `--presend` with your hand on the send
button.

## Why the REPL cannot substitute, stated once and plainly

**A REPL cannot stall.** It has no block production at all. Load a module, run some assertions,
and the process exits — there is no miner, no next block, and therefore no way to observe the
only failure that matters. The REPL suite can prove the *arithmetic* of an emission split to
twelve decimal places and still be completely silent about whether ten chains would keep moving.

Every other level of verification in this repo answers a different question:

| level | answers | cannot answer |
|---|---|---|
| `_gate.py` (44k assertions) | does the code do the right thing? | does a chain keep producing blocks? |
| `CANARY-coin-upgrade.repl` | does new code survive **old rows**? | ditto — one process, no mining |
| `_livemodules.py --diff` | does the repo match the chain? | nothing about behaviour |
| per-file simulate | does one transaction apply to the live tip? | the round as a sequence, and liveness |
| **mocknet** | **does the braid keep mining, and is the money right?** | — |

## The four steps

### 1. Pull a backup from the live chain

Dump the whole live blockchain database with the node's backup flag — all ten chains, pact state
and block outputs. **It must be the live database, not a devnet genesis.** The point of the
exercise is to meet the real rows: the accounts that already exist, the guards that were rotated
years ago, the vault row written before a column existed. A fresh chain has none of those, and
every one of them is a way an upgrade can fail.

### 2. Install chainweb under a DIFFERENT network name

The node must be built/configured with a network name that is **not** mainnet's, so it cannot
collide with the real network. **That rename is the isolation**, and it is a stronger guarantee
than a firewall rule or a closed port: a node on another network **cannot peer with mainnet even
by accident**. There is no setting left that someone can get wrong in a way that leaks a mock
transaction onto the real chain.

It is a **single segregated node** and it **mines on CPU** to produce its own blocks. Nothing
else propagates them, which is exactly what makes the observation meaningful: if the coinbase
aborts, the miner cannot build, and the height simply stops.

**The rename is safe because the contracts do not depend on it.** Checked 2026-12-09: the only
occurrence of the network string in `coin.pact` or `0_Stoa/unity/01_UNITY.pact` is a `format`
message about allocations. The mocknet runs **the same contract**, which is the premise the whole
method rests on. If a module ever *does* branch on the network name, that premise is gone and
this document is wrong until it is fixed.

**The name appears in TWO places for every read, and both must match the node:**

```
URL path segment   /chainweb/0.0/<network>/chain/<c>/pact/api/v1/local
command payload    "networkId": "<network>"
```

Get only one right and the node answers `404`, or rejects the command — which during *this* test
reads like a broken contract rather than a misaddressed request, the worst possible diagnosis at
the worst possible moment. Every read tool therefore takes `--node` / `--network` (or
`OURONET_NODE` / `OURONET_NETWORK`):

```bash
python3 REPL/tools/_unitylive.py  --node http://<mock> --network <mock-net> ...
python3 REPL/tools/_vaultsweep.py --node http://<mock> --network <mock-net>
```

**Prove the node is mining BEFORE you deploy anything.** A chain that was already stuck tells you
nothing about your round, and "it stopped" is the verdict you are specifically looking for.

### 3. Deploy the whole deploy pipeline against it

**The whole pipeline, in order, not a sample.** Order is a safety property of a round — a module
may only reference modules already deployed, a guard cannot be registered before it exists, and a
closure must reship *after* the module it pins. A test that sends the interesting transaction and
skips the rest has tested something that will never happen.

If the change is gated on a future block height, **lower the gate on the mock** so the boundary
falls minutes away instead of months. Do it under proof: for the Unity work,
`_coindeploy.py --mock <height>` emits the round with the one constant changed and **refuses to
write** unless exactly one line differs from the real artefact — anchored to the file on disk,
which is the only thing that can actually be sent. A mock artefact is not the shipped artefact,
so every difference is an untested difference and must be enumerated rather than trusted.

Pick the height from **the mock node's own measured block rate** (`_unitylive.py --advise 12`),
never by analogy with mainnet. CPU mining will not match mainnet's rate. Too low and the gate
opens during the deploy, testing nothing; too high and it is a wait rather than a test.

#### The wallet must be pointed at the mocknet, and that is not the same as believing it is

**2026-12-09, PureV69.** File `01` of the round was sent to **mainnet, all ten chains**, while the
operator believed the target was Homunculus. Nothing in the UI contradicted them, for a reason
worth stating plainly: **the Homunculus toggle existed only as uncommitted files on one
workstation.** The build in use had no such mode, so it resolved the node URL and the `networkId`
the only way it knew how — the real network — and the send was correct by its own lights.

It cost nothing. The two interfaces are implemented by nothing on mainnet, all ten chains kept
producing, and an interface nobody implements is inert. **The next file would not have been
harmless.** `homunculus/03` carries the lowered genesis height, and on the live chain that starts
native Unity emission ~183,000 blocks early, irreversibly. `05` is the coinbase mint.

Three rules came out of it, all mechanical, because a rule an operator must remember at the moment
of sending is the rule that failed here:

1. **Every mock transaction says so, in its own bytes.** `--mock` stamps
   `*** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***` on **all six** files, not
   only the one it alters. The other five are byte-identical copies, and byte-identical is exactly
   what makes them dangerous. The mainnet files carry the counterpart stamp.
2. **The wallet refuses on mismatch, at the transport seam.** `assertRoundTargetMatches` in
   OuronetUI reads the stamp out of the *signed* command and throws — after every builder and hook
   has had its say, so there is no route around it. A toast would not do: the operator must be
   unable to proceed, not merely informed.
3. **Verify the target before the round, not after.** The mocknet handoff's own checklist —
   evaluate `(coin.UC_MinimumGasPriceANU)` on the mock, send one cheap transaction, confirm it
   appears in the **Homunculus** explorer, confirm the two tips differ. Four reads. The mis-deploy
   was visible in step 4 of that list and the list was not run.

**And confirm the build you are using has the mode at all.** A toggle that is absent renders as a
toggle that is off, and an operator cannot tell those apart from the page.

### 4. Observe behaviour

Two observations, and they must be reported **separately** — a tool that conflates them lets a
half-pass read as a pass:

1. **The deployment did not break or stall the chain.** Every chain still producing blocks, after
   the deploy and again some minutes later. **This needs two samples separated in time:** a
   stalled chain serves `/local` perfectly well from its last block, so every other figure reads
   healthy on a dead chain. The only evidence of liveness is the height **moving**.
2. **Past the target block, the new behaviour is correct.** For Unity that is: the per-chain
   share reaching block producers, whole-block shares on the home chain **only**, the vault's
   money and books moving together, supply fully backed, and the braid identity exact.

**If any chain stalls, nothing ships.** The round is cheap to rebuild. A halted mainnet is not.

Then write `MOCKNET-SIGNOFF.md` into the round folder — `_mocknet.py --template` emits the shape.
It is a **written judgement**, not a generated artefact, for the same reason
`Audit/AUDIT-V2-DELTA.md` needs one: facts can be generated, but *"I watched this and it was
fine"* cannot. A missing one fails the gate on purpose.

## Who does which half

The contracts and the deploy pipeline, and the node, are routinely different people — they were
on the day this was written. The seam is written down in
[`HANDOFFS/HANDOFF-mocknet-node.md`](HANDOFFS/HANDOFF-mocknet-node.md): what the node must be,
what to deploy on it, what to observe, and what to hand back. Hand that to whoever builds the
node; it restates none of this document.

## What this is not

- **Not a replacement for the gate.** Run the full REPL verification first; the mocknet is the
  last gate, not the only one. A bug the REPL can catch is a bug you should not be spending a
  chain clone on.
- **Not a per-round tax.** Ordinary `ouronet-ns` rounds do not need it. They cannot stop a block.
- **Not a devnet.** A devnet proves code loads. A mocknet proves code survives **your actual
  data** — which is where the 2026-11-09 outage lived.
- **Not optional once it applies.** *"We want for the bugs to break the mockup network, not
  observe all of a sudden that the live network is fucked."*
