# V71 — Unity gas-subsidy tests, on Homunculus

**NOT a deploy round.** Eight transactions that exercise the subsidy policy shipped in
PureV69's UNITY. Nothing here changes a contract. Spec:
[`SPEC-unity-gas-subsidy.md`](../../../OuronetInformational/SPEC-unity-gas-subsidy.md).

> **RE-CUT 2026-12-10, AND THE REASON IS WORTH READING.** The volumetric tax now charges from
> **1.0** instead of 10.0. Files 02–04 were written when it was blind below 10, so a 5.0 transfer
> generated no fee and fell through to the free allowance — that was how the old 02 reached the
> allowance branch and the old 03 reached the levy. A 5.0 transfer now **pays**, takes the fee
> branch, and never touches the allowance.
>
> So the allowance branch moved to where it was always specified to live: the **cross-chain
> self-move**, which is exempt by design and is now the only way a subsidised move can owe
> nothing. 02 tests the fee branch, 03 burns the allowance on a self-move, 04 proves the levy,
> and 08 confirms the destination chain was not charged. **No branch was lost; one became
> unreachable the easy way, which is the point of closing the hole.**

## Not `Deploy/PureV71/`, for the same reason V70 is not `PureV70`

`_liveinterfaces.py` treats the highest-numbered `PureV*` as the active round. A `PureV71`
folder would silently retire V69 from that guard while V69's files are still unsent. `PureVn`
means "a deploy round bound for mainnet"; this changes no contract.

## Prerequisites

1. **`homunculus/25_ALLCHAINS_unity-REDEPLOY-departure-note.pact` sent to all ten chains.**
   It carries 14, 16 and 21 — a UNITY transaction is the whole module either way — so it is the
   only UNITY file this round needs. 21 landed on 2026-12-11 and stays on disk as the record of
   what the mocknet ran; it is **not** re-cut, because re-cutting a sent transaction rewrites
   that record. (Older wording named 21 here.)
   It supersedes files 14, 16 and the earlier gas-subsidy cut of 21, and **creates
   `UNITY|FreeMove`** — the one table in this round that does not yet exist on chain.
2. **`homunculus/07_CHAIN0_u-dptf-volumetric-from-1.pact` sent to chain 0.** Not needed by any
   file here, but send it with 21 anyway: without it native Unity and wrapped Unity charge
   different fees on 1–10 units, and that divergence is the thing hardest to notice later.
3. **⛔ `homunculus/08` + `09` — THE GAS-STATION CEILING — sent to all ten chains, AFTER `05`.**
   **Files 03, 04, 06 and 07 CANNOT PASS WITHOUT THIS.** The station's guard refused anything
   over **850 gas** and a cross-chain depart measures **1,244**; a bulk is far more. The failure
   happens in the gas payer, *before* UNITY is entered, so it reads like a contract bug and is
   not one. 08 upgrades the module, **09 is what actually applies the ceiling** — read the guard
   back and confirm `2000000`, because a silent no-op looks exactly like success. And 08 must
   follow **05**: `stoic-xchain` dot-calls `coin`, so a copy pinned to the intermediate coin makes
   09 abort with `hash not blessed`.

   *(These are files 07/08/09 on Homunculus too — `_coindeploy.py --mock` mirrors the mainnet
   round verbatim and proves exactly one line differs. They were briefly numbered 22/23/24 as
   separate follow-ups, which put two files in the folder for each transaction.)*
4. **The gas payer must be `stoa-xchain-gas`.** This is the whole test. Send any of these with
   another payer and the hook passes straight through: the transaction behaves exactly as it did
   before the subsidy existed, succeeds, and proves nothing. **File 01 checks this first, free.**
5. Signer is the miner key, which holds Unity on every chain.

## Every file carries its own capability, at the bottom

Each `.pact` ends in a `SIGN WITH` block: the scoped capability to paste, the gas payer, and the
chain to send from. Strip the leading `;;` and nothing else.

**Convention for any future round** (operator request, 2026-12-11): the capability goes in the
transaction file, not in a conversation. A capability derived once and typed from memory on the
next send is how a wrong `amount` or a stale account gets into a managed cap — and a managed cap
with the wrong number fails in a way that looks like the contract refusing the operation.

The two reads (01, 08) carry the block too, saying explicitly that there is **no** capability and
the signer list must be empty. An absent block would be indistinguishable from one nobody wrote.

## Who pays the gas, file by file

**Everything that is a transaction is sent by `stoa-xchain-gas`.** The subsidy reads
`chain-data`'s `sender`, so with any other payer the hook passes straight through and the
transaction behaves exactly as it did before the subsidy existed — it succeeds, and proves
nothing. That applies to **02, 03, 04, 05, 06, 07**.

**The continuations of 03 and 04 are a different case.** The policy lives in `XI_UnityDepart`,
which is step 0 only — a continuation carries no inspectable code, so steps 1..n cannot be judged
at all and the payer there changes no outcome. Use the station anyway, because that is the path
a real user takes and the far leg is exactly what the cross-chain station exists to fund.

Two exceptions, for opposite reasons:

| file | payer | why |
|---|---|---|
| **01** | **both** — station, then your own key | the `false` run is half the test. It is what tells you the payer field is doing what you think |
| **08** | anything | a `/local` table read that never reaches the hook |
| **05** | station, **then your own key** | under subsidy it must ABORT; self-funded the same transfer must still SUCCEED. A floor that refuses everyone is not a floor |

01 and 08 are `/local` reads — no gas, no signature. But **01 still needs `meta.sender` set**,
because that field is the whole subject of the read; a simulate with it blank returns `false` for
a reason unrelated to the station.

## Which chain each file is sent from

**It is in the filename.** `NN_SEND-FROM-CHAINn_...` is the chain whose `chainId` must be in the
transaction's metadata — not the chain the money ends up on. `03_SEND-FROM-CHAIN0_to-chain1_...`
is submitted on **chain 0** and lands on chain 1 via a continuation.

That distinction is why the chain is in the *name* rather than left to the reader: a cross-chain
file names two chains, and sending it from the wrong one still succeeds. 03 fired from chain 1
would move 1 -> 0, burn chain 1's allowance, and print a plausible result — testing the mirror
image of what it claims to test, with nothing to tell you.

## Order, and the one piece of timing that matters

```
01  is the station recognised?            free read -- run it BOTH ways
02  a 5.0 transfer, which now PAYS        -> fee branch, allowance UNTOUCHED
02b NEGATIVE: under 1.0                   -> must ABORT  (own tx: managed cap)
03  cross-chain SELF-move, 0 -> 1         -> free, allowance BURNS on chain 0
04  the SAME self-move again              -> LEVIED   *** send immediately after 03 ***
05  NEGATIVE: under 1.0 subsidised        -> must ABORT
06  bulk, one big leg carrying dust       -> accepted
07  NEGATIVE: the near-miss fixture       -> must ABORT
08  chain 1's allowance                   -> free read, must still be READY
09  NEGATIVE: subsidised creation < 100   -> must ABORT  (the *Anew* branch)
10  NEGATIVE: hybrid, new partition < 100 -> must ABORT  (a DIFFERENT function)
```

**09 and 10 exist because 01–08 never enter their code.** `UEV_UnitySubsidyAnew` is reached only
when `iz-anew` is true, which only the `*Anew` entrypoints set — and `C_HybridBulkTransmit` does
not reach `XI_BulkSpend` at all, it goes through `XI_BulkSpendHybrid`, which carries its own pair
of subsidy calls. Both were written, shipped and gated green with no test ever having executed
them. Not failing tests; absent ones, which is harder to notice because the suite is green either
way.

**10 is signed UNSCOPED** — `TRANSMIT_BULK` is unmanaged but composes `DEBIT`, which does
`(enforce-guard (UR_Guard sender))`, and a scoped signature cannot satisfy a bare `enforce-guard`.
Scoping it fails with `Keyset failure`, which reads like the wrong key rather than the wrong
*shape* of signature.

**Their positive halves are pinned offline**, at `<<SUB-22>>`/`<<SUB-23>>` and `<<SUB-26>>` in
`REPL/unity-harness.repl`, rather than on chain — each would permanently create accounts on the
mocknet and make the file non-repeatable.

**04 must follow 03 on the same day.** The allowance recharges after 23h; wait too long and 04
silently becomes a second copy of 03 — it will pass, and it will have tested nothing.

**03 and 04 each need a continuation on chain 1**, same as any cross-chain move.

**03 AND 04 PRINTED THE SAME RESULT STRING UNTIL FILE 25.** Both read
`No volumetric fee. Nothing carried.`, because the published fee is built from
`UC_UnityTransferFee`, which exempts a self-move by design — the levy in 04 falls *past* that
number and never reached the message. An operator running this round on 2026-12-11 hit exactly
that and had to be told to read a balance delta instead, which is a reporting defect rather than
an operator error.

`25_ALLCHAINS_unity-REDEPLOY-departure-note.pact` fixes it: `XI_UnityDepart` now returns the
carried sum **and** the subsidy note together, so a caller cannot report one without the other.

```
03   ... Nothing carried. Gas subsidised by the station; your daily free self-move was used.
04   ... Nothing carried. Gas subsidised by the station; the daily free self-move was already
         used today, so 0.059164733120 was LEVIED on top.
```

**Send 25 before running 03 and 04**, or the two are indistinguishable from the result and you
are back to reading balances. Either way the authoritative check is still
`URC_UnityFreeMoveReady` on chain 0 before and after: `true -> false` is 03 having worked,
`false` on both sides is 04 having been levied instead.

## Reading the results

```
(stoa-ns.UNITY.URC_UnityIzStationPaying)            is the station paying?
(stoa-ns.UNITY.URC_UnityFreeMoveReady "<acct>")     has the allowance recharged?
(stoa-ns.UNITY.UR_UnityFreeMoveAt    "<acct>")      when it was last burned
(stoa-ns.UNITY.UC_UnityVolumetricTax  <amount>)     the fee -- ONE formula now
(stoa-ns.UNITY.URH_UnitySupplyAudit)                `unbacked` must stay 0 throughout
(at "guard" (coin.details "stoa-xchain-gas"))       the ceiling: must read 2000000
```

**`UC_UnitySubsidyFee` and `UC_UnityBulkSubsidyFees` NO LONGER EXIST.** They rescaled the 1–10
band for the subsidised path only; the base tax does it for everybody now, so they became
pass-throughs — a second name for one formula, which is the thing that drifts. Use
`UC_UnityVolumetricTax` and `UC_UnityBulkFees`.

**Check balances, not result strings, for the levy.** The message reports the PUBLISHED fee,
which is zero on exactly the move that gets levied — a self-move. The levy appears only as a
balance delta: `debit == amount + UC_UnityVolumetricTax(amount)`.

**`unbacked = 0` is the invariant to watch across the whole round.** `XI_UnitySettleFee` only
CREDITS; the levy branch debits the sender first, because settling alone would mint the fee out
of nothing. That ordering is the single most dangerous line in the feature, and this is where it
is proven on a real chain.

## What a failure means

| file | a pass here means |
|---|---|
| 01 false with the station as payer | the wallet is not actually using the station; **every later file is a no-op** |
| 02 burning the allowance | a paying move is also spending the daily slot — users are charged twice for one transfer |
| 03 not burning chain 0's allowance | the self-move exemption is free and unlimited; the station can be bounced dry |
| 04 showing no extra debit | the self-exemption is not being overridden once the allowance is gone — the deterrent is absent |
| 02b, 05 or 07 succeeding | a floor is not enforced; the station funds dust |
| 09 succeeding | the 100-Unity creation floor is not applied; a million rows cost ~1,180 Unity |
| 10 succeeding | the hybrid partitions are pooled, so one large existing leg carries new accounts in under the floor |
| 08 reading false | the destination is being charged for someone else's send — consolidation is broken |

## And one thing this round does NOT test

The station funds **any** transaction at the price floor under the ceiling, Unity-related or not:
`coin.gas-only` asserts only that the payer granted `GAS` and inspects nothing about the payload.
Raising the ceiling to 2,000,000 does **not** raise the worst-case drain rate — StoaChain's
*block* gas limit is also 2,000,000, so a block of 850-gas transactions and a block of
2,000,000-gas transactions cost the station the same ~0.0246 STOA — but it does widen *which*
transactions can free-ride. The fix is payload gating (`ouronet-ns.DALOS`'s `GAS_PAYER` is the
precedent, with a carve-out for continuations, which carry no inspectable code). Deliberately not
in V4; see the `stoic-xchainV4.pact` header.
