;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 10 of 10  ·  CHAIN 0
;;  NEGATIVE -- the HYBRID line is policed per partition
;;
;;  *** SEND FROM CHAIN 0. *** The `chainId` in the transaction's metadata must
;;  read "0". Sent from any other chain this file does not test what it says.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  *** GAS PAYER MUST BE `stoa-xchain-gas`. *** The subsidy reads `chain-data`'s
;;  `sender`. With any other payer the hook passes straight through, the
;;  transaction SUCCEEDS, and a success here is recorded as the failure.
;;
;;  WHAT IT TESTS. `C_HybridBulkTransmit` does NOT reach `XI_BulkSpend`. It
;;  goes through `XI_BulkSpendHybrid`, which carries its OWN pair of subsidy
;;  calls -- one per partition, the second with `iz-anew` true. So every
;;  assertion in files 01-09, including the whole bulk bar, says nothing about
;;  it: a copy of the policy in a second function is a second thing that can be
;;  wrong, and only a test that enters that function can tell you.
;;
;;  EXPECT:    *** ABORT: 'Subsidised account creation needs at least 100.0
;;             Unity per new account'. A PASS HERE IS THE FAILURE. ***
;;
;;  THE PARTITION IS THE RULE UNDER TEST. The existing leg's fee dwarfs the bar
;;  for the whole line -- fee(500.0) = 0.530084766085 against a bar of
;;  2 x fee(1.0) = 0.002366589324, 224 times over -- so if the two partitions
;;  were POOLED this would sail through. It must not: the new partition is judged on its
;;  own, and 99.0 is under the creation floor. That pooling is exactly the
;;  attack the floor exists to stop, since the capital lands in accounts the
;;  attacker controls and only the fee is a real cost.
;;
;;  *** THIS ONE IS UNSCOPED. *** `TRANSMIT_BULK` is unmanaged but composes
;;  `DEBIT`, which does `(enforce-guard (UR_Guard sender))` -- and a signature
;;  SCOPED to a capability cannot satisfy a bare `enforce-guard`. Sign with the
;;  miner key and an EMPTY capability list. Scoping it fails with
;;  `Keyset failure`, which reads like the wrong key rather than the wrong SHAPE
;;  of signature. This exact mistake was made writing the harness test for it.
;;
;;  AND NOTE WHAT AN UNSCOPED SIGNATURE MEANS. It authorises any amount from
;;  this account for the whole transaction -- there is no managed total. That is
;;  why `*Transmit*` is the in-protocol payout path and `TRANSFER_BULK` is the
;;  user-facing one.
;;
;;  THE EXISTING LEG WAS 5,000.0 UNTIL 2026-12-11 AND THE ACCOUNT COULD NOT
;;  AFFORD IT. The miner holds ~3,976 Unity on chain 0, so the line was
;;  unsendable for a reason that has nothing to do with what it tests -- the
;;  fixture was sized for rhetorical effect rather than against the balance,
;;  which is file 07's mistake repeated two hours later. A test fixture must be
;;  checked against the state it will run in, not only against the rule.
;;
;;  THE POSITIVE SIDE IS PINNED OFFLINE at `<<SUB-26>>`: the identical line with
;;  the new leg at 100.0 is accepted. Not repeated here, because it would move
;;  600 Unity and permanently create an account on the mocknet.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_HybridBulkTransmit "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    [["k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c"] ["v71-newbie-three"]]
    [(at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"))]
    [[500.0] [99.0]])

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;  *** LEAVE THE CAPABILITY LIST EMPTY -- sign UNSCOPED with the miner key. ***
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;;
;;  *** NO SCOPED CAPABILITY. *** Sign with the miner key and an EMPTY capability
;;  list -- see the header. `recvr` must be an existing UNITY account; the probe is
;;  Total moved would be 599.0, well inside the account.
;;  `recvr` probe: `(stoa-ns.UNITY.get-balance "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c")`.
;; ---------------------------------------------------------------------------
