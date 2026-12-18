;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 19 of 20  ·  CHAIN 0
;;  C_HybridBulkTransmit -- existing AND new recipients in one payout
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  SEND FROM CHAIN 0.
;;  SIGN WITH: the miner, **PURE / UNSCOPED** -- no capability to add.
;;
;;  EXPECT: alice credited; unity-henry created and credited; one transaction
;;
;;  WHY PURE AND NOT SCOPED. `TRANSMIT_BULK` is UNMANAGED, so there is no managed
;;  balance to install and nothing to scope to. Authority comes from `DEBIT`'s
;;  `(enforce-guard (UR_Guard sender))`, a bare guard check that only an unscoped
;;  signature satisfies -- the same reason the Unity wrap needs a pure signer.
;;  Contrast the TRANSFER_BULK files (06/07), which DO take a scoped capability
;;  bound to the total.
;;
;;  WHY IT EXISTS AT ALL, from its own docstring: `C_BulkTransmit` refuses an
;;  absent recipient and `C_BulkTransmitAnew` demands a guard for EVERY recipient
;;  including those that already exist -- which a distributor does not have and
;;  must not need. So the caller partitions the payout itself.
;;
;;  *** THE ARGUMENT SHAPE IS NESTED, AND IT IS THE TEST. ***
;;      receivers       [[existing...] [new...]]
;;      amounts         [[...]        [...]]        same shape
;;      receiver-guards [...]   covering the SECOND partition ONLY
;;  Get the partitioning wrong and it either aborts or -- worse -- credits the
;;  wrong account with the wrong guard. 3 REPL assertions, never run on a chain.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_HybridBulkTransmit "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    [["k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c"] ["unity-henry"]]
    [(at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"))]
    [[5.0] [5.0]])
