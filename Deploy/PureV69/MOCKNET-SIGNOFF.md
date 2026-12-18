<!-- DRAFT -- NOT THE SIGN-OFF. Deliberately named .DRAFT.md so `_mocknet.py` does not see it.

     `_mocknet.py` looks for exactly `MOCKNET-SIGNOFF.md`, and an UNFILLED one is GATE-FATAL --
     harsher than having none at all, which is only PENDING. That is the right rule: a committed
     template passes a shallow check while recording nothing.

     Every figure below was read off the Homunculus mocknet while it ran. TWO fields are still
     placeholders because only the operator knows them: `backup-taken` and `operator`.

     UPDATED 2026-12-12: the `transactions` line and the verdict's parity claim were STALE.
     They described the mocknet as of file 16; seven cumulative UNITY re-deploys have landed
     since and the head is file 28. The parity claim ("the code that ran is the code that
     ships") was re-verified against file 28 rather than carried forward on trust — a sign-off
     whose central claim silently ages is worse than one that is missing, because it still reads
     as evidence.

     TO FINISH: fill those two, then rename this file to MOCKNET-SIGNOFF.md.
     `_mocknet.py --presend Deploy/PureV69` will then pass and the round may be sent.
-->

# PureV69 — MOCKNET SIGN-OFF

> Required because this round ships `coin`. See
> [`OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md`](../../OuronetInformational/HOW-MOCKNET-TESTING-WORKS.md) for why, and for the procedure.
>
> Figures below were read off the mocknet while it ran, not reconstructed afterwards.

backup-taken: 2026-12-09 19:09 UTC  (snapshot at `/Homunculus/snapshot/0`; its newest files — `sqlite/pact-v1-chain-0.sqlite` and `-chain-6.sqlite` — close at 20:09:49 +0100, and the directory itself at 20:09:51 +0100. Read off the machine, not recalled.)
network-name: homunculus
node: http://localhost:19848
target-block: 817,100 (mainnet ships 1,000,000; `--mock` proves the height is the ONLY differing line)
transactions: BASE ROUND — 01 interfaces · 02 coin+vault repair · 03 UNITY · 04 register-unity-mint · 05 coinbase mint · 06 O-UI-TWO, all ten chains except 06 (chain 0). THEN SEVEN CUMULATIVE UNITY RE-DEPLOYS, each carrying the WHOLE module rather than a patch, all ten chains: 14 result-strings · 16 grammar-canon · 21 subsidy+volumetric · 25 departure-note · 26 fee-line · 27 UNITY|FEE event · 28 UNITY|ESCROW_SWEPT event (2026-12-12). File 28 is the head; `Deploy/PureV69/homunculus/` holds the exact bytes of each.
operator: awp (owner). Ran the deploys and read the figures below off the running node.

## observation-1 — did the chain keep mining?

observation-1: PASS — all ten chains produced blocks across the boundary and after it.

Two samples, 240 s apart, taken AFTER the round was fully deployed and after the boundary was
crossed. Per chain, blocks gained: 9, 8, 8, 8, 8, 7, 8, 8, 9, 9. No chain was static.

A 60 s sample taken earlier showed chains 7 and 8 apparently static and was DISCARDED as too
short — at ~1.7 blocks/min a healthy chain can produce nothing in 60 s. That is the same
false-positive `_unitylive.py` was corrected for; it is recorded here because the shorter
window would have read as a partial stall and it was not one.

Nothing in the node logs matched the round's bad patterns: no `hash not blessed`, no
`Key not found in object`, no `CoinbaseFailure`.

RE-CONFIRMED 2026-12-12, AFTER THE SEVEN FOLLOW-UP RE-DEPLOYS. The observations above were
taken when file 16 was the head; files 21, 25, 26, 27 and 28 landed afterwards, and UNITY is
called by `coinbase` on every block — so a bad re-deploy could have stopped production at any
point after this section was written. Queried directly against the node that ran it
(`http://localhost:19848`, `nodeVersion: homunculus`), hours after file 28 went to all ten
chains:

  SAMPLE A  2026-12-12 20:44:54 UTC
    chain   0       1       2       3       4       5       6       7       8       9
    height  825117  825117  825117  825117  825117  825117  825116  825116  825117  825118

  SAMPLE B  2026-12-12 20:50:23 UTC   (5 min 29 s later)
    chain   0       1       2       3       4       5       6       7       8       9
    height  825129  825128  825128  825129  825129  825128  825127  825127  825128  825129
    gained  12      11      11      12      12      11      11      11      11      11

  EVERY CHAIN MOVED. Minimum gain 11 blocks, maximum 12, none static — so the
  re-deploys did not stall production on any chain, which is the one failure this
  whole procedure exists to catch.

Still ~8,000 blocks past the 817,100 boundary and advancing. Two samples rather than one,
for the reason this file already records: a stalled chain serves `/cut` perfectly well from
its last block, so a single reading is healthy-looking on a dead chain.

The coinbase was also confirmed ALIVE BEFORE the boundary — local coin supply rose 5.13 over 5
blocks while the mint was still a no-op, so block production was never dependent on the new path
being reached.

## observation-2 — was the new behaviour correct past the target block?

observation-2: PASS — figures below, all read from the chain.

PREMINE, at Unity height 0:
  stoa-foundation on chain 0 ....... 500,000,000 exactly
  stoa-foundation on chain 1 ....... NO ACCOUNT — the whole-block share is home-chain only
  (a chain-count defect would have paid 5,000,000,000; this is the bug `StoaChainIdsV1` exists for)

PER-BLOCK EMISSION, the braid identity at a live height:
  10 x 1.001229127334 + 90.110621460095 + 0 = 100.122912733435 = block-emission   EXACT

DISTRIBUTION, after 14 Unity blocks:
  every chain's producer .......... ~14.0089 banked, tracking its own block count
  chains 1-9 local supply ......... ~13 — the 10% share ONLY, no whole-block leakage
  chain 0 local supply ............ 500,001,183.70
  Vesta Vault (chain 0) ........... accumulating at ~90.11/block

CONSERVATION:
  unbacked ........................ 0 on all ten chains
  vault drift / books-drift ....... 0 / 0, before and after
  claims-exact == stoa-supply ..... exact (118,089.667203147927)

DUST / ZOMBIE, both vaults, measured live while the coinbase injected every block:
  URV zombie ...................... 1.31945e-07 -> 1.45834e-07, books-drift 0 throughout
  UVV booked + parked ............. 551.652127129669000000000000000000000000000000000000000000
                                    (supply delta ragged, zombie delta ragged, SUM exact to 48 dp)
  The retired last-claimant sweep is provably gone: claims-exact == supply, not ~2x supply.

## verdict

verdict: GREEN

The round deployed on all ten chains without stalling any of them, crossed the Unity boundary,
and produced the correct emission on both sides of it.

THE CODE THAT RAN IS THE CODE THAT SHIPS -- WITH ONE DOCUMENTED EXCEPTION, ADDED AFTER THE RUN.

*** AMENDED TWICE ON 2026-12-12, AND THE SECOND AMENDMENT RETRACTS THE FIRST. ***

After these observations were taken, two changes landed: the modules were named `COIN-V1` and
`UNITY-V1` in their `@doc`s, and every `;` comment was stripped from the emitted artefacts
(~26% of the bytes; the size charge is SEVENTH power, so UNITY's fell 66,223 -> 7,514 gas).

The first amendment recorded both as a DIVERGENCE from the tested bytes, on the stated grounds
that each "changes the module HASH". THAT WAS WRONG, and it was asserted rather than measured.

MEASURED IN THE REPL, same module, four deploys:

    A  with a comment        AZzv58EbO-xYjLmCKKGwau3wfx7mRUFY92NT8iFPPl0
    B  comment removed       AZzv58EbO-xYjLmCKKGwau3wfx7mRUFY92NT8iFPPl0
    C  @doc added            AZzv58EbO-xYjLmCKKGwau3wfx7mRUFY92NT8iFPPl0
    D  one defun body 1->2   MOOoaOtuYUYhNrvBq_oldBizsQK7-HAGH1FOZU_paJI

Pact hashes a module's DEFINITIONS, not its source text. Comments are discarded by the parser
and `@doc` is excluded, so neither change is visible to the hash -- confirmed against the live
mocknet, where `stoa-ns.UNITY` reads `J1w9ysjSfGPEFiL0_-Pz1N9WkwhgcBokTyC-T8G1F9c` on all ten
chains both before and after the re-send, while its source went from 242,644 to 182,384 chars.

SO THERE IS NO EXCEPTION TO DISCHARGE. The executable content observed by this sign-off is the
executable content that ships. Recorded rather than deleted because the wrong version of this
paragraph was briefly the basis for re-sending three transactions that could not have differed.

Measured after the regeneration: `mainnet/03` and `homunculus/29` differ in exactly THREE
places, each deliberate and each per-network --

  `UNITY|GENESIS-STOA-HEIGHT`      1000000 on mainnet, 817100 on the mocknet
  `(create-table UNITY|FreeMove)`  LIVE on mainnet, commented on the mocknet (file 21 made it)
  `(bless "Bzcze20p…")`            mocknet ONLY -- it names file 27's hash, which is not
                                   mainnet's predecessor. Mainnet ships no `bless` by owner
                                   ruling; see `DEPLOY.md`.

There is no fourth. SUPERSEDED BY THE AMENDMENT ABOVE, kept because it records the method. The claim was
re-established once already, on 2026-12-12, after seven cumulative re-deploys moved the
mocknet head from file 16 to file 28 -- at that point the two bodies differed in exactly TWO
places:

  `UNITY|GENESIS-STOA-HEIGHT`      1000000 on mainnet, 817100 on the mocknet
  `(create-table UNITY|FreeMove)`  LIVE on mainnet, commented here because mocknet file 21
                                   already created it and `create-table` ABORTS on an existing
                                   table

There is no third difference. Any other divergence between those two files is a defect, not a
configuration — that sentence is now stamped in file 28's own banner so the next reader does not
have to rediscover it.

MAINNET'S TABLE POSITION IS THE ONLY THING THAT DIFFERS IN KIND. The mocknet has been upgraded
seven times and therefore already holds every UNITY table; mainnet has not, so mainnet file 03
emits `create-table` LIVE for the tables it must still create and comments the rest.
`_coindeploy.py --check` reports which ones are emitted live and confirmed on 2026-12-12:
`*** NEW TABLE(S) EMITTED LIVE: UNITY|FreeMove ***`. That is a generated fact, re-derived on
every gate run, not a remembered one.

Surfaces exercised beyond the two required observations, each on a real chain: same-chain
transfer with the volumetric fee, transfer-create, guard rotation (permitted and refused), bulk
transfer, bulk-create, all three cross-chain routes (0->n, n->0, and the 3-step routed n->0->m)
with real SPV proofs, the fee escrow filling and draining, UVV collect, and the wrap/unwrap round
trip returning `wrap-backing` to 0 with `unbacked` still 0.
