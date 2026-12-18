# PureV69 — Unity surface tests, on Homunculus

**NOT a deploy round.** Ten transactions that exercise Unity's movement surface on the mocknet
after PureV69 has minted. Nothing here changes a contract.

> **FOLDED INTO `Deploy/PureV69/` ON 2026-12-14** (owner: *"lets fold those 2 in the v69 round"*).
> It was `Deploy/V70-UNITY-TESTS/`, a sibling of the rounds. These transactions verify the
> contracts PureV69 ships, so they belong with it; a top-level folder named for a round number it
> is not was the thing most able to be mistaken for one.
>
> **The hazard the old name was avoiding has now been PAID, not avoided** — see below. `PureV70`
> exists as of 2026-12-14 and carries the AQP farm-template fix.

## Why this is not `Deploy/PureV70/`

`PureVn` means "a deploy round bound for mainnet", and `_liveinterfaces.py` treats the
**highest-numbered** `PureV*` as the active round. Creating `PureV70` would silently retire V69
from that guard — **while V69's files 02–06 are still unsent on mainnet**. Verified by experiment,
not assumed: with a `Deploy/PureV70/` folder present, `active_round()` returns V70.

## Prerequisites

1. **The mint must have happened.** Unity genesis on Homunculus is **817,100**. Before it, every
   account has zero and all ten files fail for the boring reason.
2. **Homunculus mode on in OuronetUI**, banner visible. These are mocknet transactions.
3. **Signer: `k:625ad78a…ced17fdf74`** (`keys-all`, 1 key) — the wallet's Gas Payer key.
   File 09 is the exception and needs an **Ouronet** account you control.

   > ### ⛔ THIS REQUIRES THE NODE'S MINER TO BE CHANGED FIRST
   >
   > As of 2026-12-10 the Homunculus node mines to
   > **`k:d0f974362007714bb7949366f7ab868f9090b794654accc79191ad17c253d788`** — a node-generated
   > key, NOT the wallet's. Measured: +1.944 STOA over 4 blocks to `d0f97436`, **exactly 0** to
   > `625ad78a`. The 1,413,950 STOA that `625ad78a` holds is the CLONE's frozen copy of its
   > mainnet balance; it is not mining income and it does not grow.
   >
   > After Unity genesis the 10% chain share follows the miner, so it would land in an account
   > nobody here can sign for — and the 500M premine is behind `keyset-ref-guard
   > "stoa-foundation-keyset"`. **That leaves no spendable Unity at all, and every file below
   > fails for lack of funds rather than for any reason worth learning.**
   >
   > Ask the node owner to set the miner account to `k:625ad78a…ced17fdf74`. Verify before
   > running this round:
   >
   >     curl -s "http://localhost:19848/chainweb/0.0/homunculus/chain/0/header?minheight=<tip-5>&limit=3" \
   >          -H "Accept: application/json;blockheader-encoding=object"
   >     # then GET /payload/<payloadHash> and base64-decode minerData
   >
   > **Sample near the TIP, not from genesis.** `?limit=N` with no bounds returns heights 0..N-1,
   > which on a CLONE is mainnet's ancient history — that mistake is what first made this round
   > name the wrong signer.

Not used: `stoa-foundation`, which holds the 500M premine behind
`keyset-ref-guard "stoa-foundation-keyset"`. Moving the premine needs that keyset; none of these
ten files touch it.

## What is actually being proven

Measured REPL coverage of each op, so the value of each file is explicit rather than assumed:

| file | op | REPL assertions | what this file adds |
|---|---|---|---|
| 01 | `C_CreateAccount` | 18 | on-chain confirmation |
| 02 | `C_Transfer` | 14 | confirmation + the transfer FEE on a real balance |
| 03 | `C_TransferAnew` | 3 | thin |
| **04** | **`C_RotateAccount`** | **0** | **never tested anywhere — the highest-value file** |
| 05 | `C_BulkTransfer` | 4 | per-LEG vs per-TRANSACTION fee |
| 06 | `C_BulkTransferAnew` | 1 | thinnest of the bulk family |
| **07/08** | `transfer-crosschain` | **1** | **a REAL SPV proof — a REPL cannot make one** |
| 09 | `C_UVV\|Collect` | 20 | the 90% actually comes back out |
| 10 | `C_Transmit` | 7 | NEGATIVE — a wallet must be REFUSED |

Every call shape in this folder was arity-validated against the deployed module via `/local`:
all nine fail on STATE (row not found, capability not installed), never on arity or
"no such member". The files are well-formed; only the state is missing.

## Order

01 → 02 → 03 → 04 → 05 → 06 → 07 → **record the pact id** → 08 → 09 → 10.

07/08 are a `defpact`. File 08 is a **continuation**, not an exec: pact-id from 07, step 1,
rollback false, plus an SPV proof of the chain-0 transaction targeted at chain 1.

## Reading the results

    python3 REPL/tools/_homunculusround.py          # round state, all ten chains
    (stoa-ns.UNITY.UR_Balance "<account>")           # balances
    (stoa-ns.UNITY.UR_Guard "<account>")             # file 04's proof
    (stoa-ns.UNITY.UR_UnityFeeTally)                 # where the transfer fees went
    (stoa-ns.UNITY.URH_UVV|ScoreAudit)               # drift / books-drift must stay 0
    (stoa-ns.UNITY.URH_UnitySupplyAudit)             # `unbacked` must stay 0

**Two invariants hold across every file in this round**, and they are the ones to watch:
`URH_UnitySupplyAudit.unbacked == 0` and `URH_UVV|ScoreAudit.drift == 0`. A transfer path that
breaks either has created or destroyed Unity.

**File 10 passing is a FAILURE.** `C_Transmit`'s capability is unmanaged — authority comes from
whatever already holds the sender's `DEBIT` in scope. Its own docstring: *"A wallet should NOT
call this."* If a wallet-signed transmit succeeds, every Unity account is spendable without a
scoped signature.

## Cross-chain is the one that cannot be faked

Files 07/08 are why this round exists on a chain rather than in the REPL. A REPL cannot produce
an SPV proof, so `transfer-crosschain` has **one** assertion in the entire tree and the half that
matters — the proof — has never executed. If the Unity is burned on chain 0 and never appears on
chain 1, it is gone, and no single-chain test in this folder would notice.
