# Handoff: integrate Unity into StoaExplorer, as a sidekick of Stoa

**To:** whoever maintains **StoaExplorer** (`/home/ancientbox/ClaudeWS/StoaChain/seers/StoaExplorer`)
**From:** Ouronet / `_onchain/Ouronet` — owner of `Deploy/PureV69` and the `stoa-ns.UNITY` contract.
**Why now:** round PureV69 is **fully deployed on the Homunculus mocknet** and Unity starts being
minted at a known block. We need to watch the first mint happen, first-hand, on the explorer.
Mainnet is NOT deployed — it carries only the two interfaces from file 01.

---

## 1. What Unity is, in one paragraph

Unity is a second native coin on StoaChain, minted by `coin.coinbase` on every block once a
target Stoa height is passed. It is not a token contract users call — it is emission, like the
Stoa block reward, and it has its **own block height** that starts at zero on the day it begins.
Everything below follows from that: Unity height is a *view* of Stoa height, offset by a constant
the chain itself stores.

---

## 2. The arithmetic, read from the deployed module (not from this document)

| Unity height | what is minted | where it goes |
|---|---|---|
| **0** (the genesis mint) | **500,000,000** | 100% `foundation-emission` -> `stoa-foundation` |
| **1 and after** | `100.00455232346` and rising | `10 x 1.000045523234` to chain producers + `90.00409709112` to the Unity Vesta Vault |

The identity that must always hold:

    chain-emission x chains + stake-emission + foundation-emission = block-emission

At height 0 the chain and stake shares are **both zero** while the foundation share is the whole
500M. At height 1 the foundation share is **zero**. So the genesis block is not a normal block and
must not be rendered with the same template.

---

## 3. THE ONE RULE THAT WILL BREAK THE MOCKNET IF YOU GET IT WRONG

**Never hardcode 1,000,000.** Read the genesis height from the chain:

    stoa-ns.UNITY.UNITY|GENESIS-STOA-HEIGHT

- on **mainnet** it is `1000000`
- on **Homunculus** it is `817100`

The mocknet exists precisely so the boundary can be crossed on a throwaway chain before it
happens for real. An explorer with `1_000_000` baked in shows garbage on the only network where
the event can currently be observed — which is the network you are being asked to observe it on.
Same for the premine: read `stoa-ns.UNITY.UNITY|PREMINE` (`500000000.0`), don't retype it.

    unity_height = stoa_height - UNITY|GENESIS-STOA-HEIGHT

**Before genesis this is negative.** Do not render `-149` as a block number. Render the countdown:
*"Unity genesis in 149 blocks"*. That pre-genesis state is the most useful thing the panel can
show today, so build it first, not last.

---

## 4. THE SECOND RULE: the whole-block figures live on ONE chain

`chain-emission` is what **one** chain owes its producer and is paid on **all ten**.
`stake-emission` and `foundation-emission` are **whole-block** figures paid **once**, on the home
chain only — gated in `XE_MintBlock` by `UC_UnityIzHomeChain`.

    (stoa-ns.UNITY.UC_UnityIzHomeChain "0")  => true    ;; chain 0 is home
    (stoa-ns.UNITY.UC_UnityIzHomeChain "5")  => false

Read it; do not assume chain 0 forever. **Summing `block-emission` across ten chain boxes
multiplies the vault and the premine by ten.** That is the exact bug the contract's own docstring
calls out — *"90 Unity per block becomes 900"* — and an explorer that does it will report a 5
billion premine with total confidence.

So: the per-chain Unity box shows **chain-emission and that chain's Unity balance total**.
Network-wide figures (premine, vault, total supply) are a **separate panel**, sourced once.

---

## 5. What to build

### 5a. Ten more boxes, below the Stoa ten — both visible

`frontend-stoa/src/pages/DashboardPage.tsx` renders the Stoa row via
`frontend-stoa/src/components/ChainCard.tsx` (`ChainDisplayMode = 'indexed' | 'starting' |
'blocksIndexed'`). Add a second row of ten, same geometry, visually distinct (Unity colour), each
showing: `#chain`, Unity height, and that chain's minted-this-block share.

**Owner's call: this is a COLLAPSE, not a MODE.** Both rows visible by default. The relationship
between the two heights is the thing being verified, and a mode that shows one at a time hides it.
If density is a problem, collapse the Unity row with its state plainly visible — never a hidden
mode whose "off" looks identical to "not implemented".

### 5b. A Unity MODE toggle — for everything else

Re-basing block lists, search and tx detail to Unity heights **is** a genuine mode and a toggle is
right there. It needs an unmissable indicator while active, in the manner of `VITE_BRAND`.

### 5c. A network-wide Unity panel

Total supply, the 500M premine, the Vesta Vault balance. Sourced **once**, from the home chain.

---

## 6. The readers to call

    stoa-ns.UNITY.UNITY|GENESIS-STOA-HEIGHT        ;; integer, THE offset
    stoa-ns.UNITY.UNITY|PREMINE                    ;; 500000000.0
    (stoa-ns.UNITY.URC_Emissions <stoa-height>)    ;; {block,chain,stake,foundation}-emission,
                                                   ;; chains, unity-block-height
    (stoa-ns.UNITY.UC_UnityIzHomeChain <chain>)    ;; bool
    (stoa-ns.UNITY.UR_Balance <account>)           ;; e.g. "stoa-foundation"
    (stoa-ns.UNITY.URH_UnitySupplyAudit)           ;; ledger / balances / unbacked
    (stoa-ns.UNITY.URH_UVV|ScoreAudit)             ;; the Vesta Vault books

`URC_Emissions` takes a **Stoa** height and returns `unity-block-height` for you — prefer it over
doing the subtraction yourself, so there is one definition of the offset.

---

## 7. Homunculus — where you must watch this happen

A clone of the live chain running isolated under a different network name, PoW off, mining its own
blocks. Round PureV69 is deployed there **now**; it is not on mainnet.

| | |
|---|---|
| node | `http://localhost:19848` (loopback on AncientIntel — tunnel it) |
| networkId | `homunculus` |
| chains | 0-9, same as stoa |
| explorer | `http://localhost:3022` — already branded "Homunculus Explorer" via `VITE_BRAND` |
| explorer API | `http://localhost:3023` · dashboard `http://localhost:3021` |
| compose | `docker/development/docker-compose.homunculus.yml` (`HOM_BRAND`, line ~116) |
| **Unity genesis** | **817,100** — NOT 1,000,000 |

    ssh -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -N \
        -L 19848:127.0.0.1:19848 -L 3022:127.0.0.1:3022 -L 3023:127.0.0.1:3023 ancientintel

The keepalives matter: without them the forwards reset and the page stops updating, which during a
boundary watch reads like a stalled chain rather than a dead tunnel.

---

## 8. What success looks like, in order

1. **Before the boundary** — Unity row shows the countdown; every chain says "no mint yet";
   network Unity supply is **0**. That is a real test of the pre-genesis path and the only one
   that can be run before the crossing.
2. **At unity height 0** — `stoa-foundation` is credited **exactly 500,000,000** on the home chain,
   once. Not 5,000,000,000.
3. **From unity height 1** — ten chains each pay ~`1.000045523234`; the Vesta Vault receives
   ~`90.00409709112` **per block, on the home chain only**.
4. **Always** — `URH_UnitySupplyAudit.unbacked` is `0`.

A cross-check that does not go through your code:

    python3 REPL/tools/_unitylive.py --node http://localhost:19848 \
        --network homunculus --genesis 817100 --watch 180

It asserts the braid identity, the premine, vault drift and the 90% leg, and it refuses to call
itself green until a chain has actually crossed. If the explorer and that tool disagree, the tool
is probably right — it reads the contract's own audit functions.

---

## 9. Mainnet, when it comes

Same code, `UNITY|GENESIS-STOA-HEIGHT` = `1000000`, read from the chain — so if §3 is honoured
there is nothing to change. Mainnet currently carries only the two interfaces from file 01; the
rest of the round is unsent and the explorer will correctly show no Unity there.

Questions about the contract, the emission schedule or the vault -> Ouronet (`_onchain/Ouronet`).
Questions about the mocknet node, the clone or the tunnels -> StoaChain (`_infra/stoa-chain`).
