;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 15  ·  CHAIN 1 ONLY
;;  A LOCAL taxed transfer on a NON-HOME chain -- the only thing that leaves
;;  a visible balance in a chain's fee escrow.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  SEND FROM CHAIN 1.  SIGN WITH: the miner.
;;
;;  SCOPED CAPABILITY (copy verbatim):
;;      (stoa-ns.UNITY.TRANSFER "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 50.0)
;;
;;  EXPECT: chain 1's escrow goes 0 -> 0.05916473312 and STAYS there.
;;
;;  WHY THIS FILE EXISTS. The explorer shows "Fee escrow 0.000000000000" on
;;  every non-home chain and that reads like a broken panel. It is correct, and
;;  nothing in this round could make it read otherwise:
;;
;;    chain 0          never escrows at all -- the vault is there, so fees are
;;                     injected on the spot.
;;    cross-chain      `XI_UnityDepart` pays the fee INTO the escrow and then
;;                     drains the WHOLE escrow into `carried`, in the SAME
;;                     transaction. Measured either side of 09b: 0 before,
;;                     0 after, 0.05916473312 carried.
;;    LOCAL, non-home  the fee is escrowed and NOTHING sweeps it until the next
;;                     cross-chain departure from this chain. <- only this one.
;;
;;  So the escrow holds, by design, exactly what a chain's purely local traffic
;;  has produced since its last outbound cross-chain transfer. This file creates
;;  that state so it can be seen.
;;
;;  *** ORDERING MATTERS. SEND THIS AFTER 09b AND 09c. *** Any cross-chain
;;  departure from chain 1 sweeps the escrow back to zero, so a departure sent
;;  afterwards destroys the very observation this file exists to produce. That
;;  sweep-on-departure is deliberate -- an escrow cannot send itself home, so
;;  making the sweep a property of LEAVING is what stops a chain whose traffic
;;  all goes elsewhere from accumulating fees nothing ever collects.
;;
;;  RECEIVER IS ALICE, AND THAT IS FORCED. `C_Transfer` requires BOTH accounts
;;  to already exist -- it is the paired `C_TransferAnew` that opens one. On
;;  chain 1 only the MINER and ALICE hold Unity; alice got hers as the receiver
;;  of 09a. The gas-payer key holds Unity on chain 0 only, so naming it here
;;  fails with "No value found in table stoa-ns.UNITY_coin-table".
;;  Note `C_Transfer` takes NO guard, so alice's missing COIN row on chain 1 --
;;  which blocks the `(at "guard" (coin.details ...))` trick elsewhere in this
;;  round -- does not matter here.
;;
;;  READ IT AT:  (stoa-ns.UNITY.UR_UnityEscrowBalance)   on chain 1
;;  and on the explorer's Unity panel, chain 1, "Fee escrow".
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_Transfer
    "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c"
    50.0
)
