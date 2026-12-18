;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 18 of 20  ·  CHAIN 0
;;  C_BulkTransmitAnew -- bulk transmit that OPENS its receivers
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  SEND FROM CHAIN 0.
;;  SIGN WITH: the miner, **PURE / UNSCOPED** -- no capability to add.
;;
;;  EXPECT: two NEW accounts exist and hold 5.0 each
;;
;;  WHY PURE AND NOT SCOPED. `TRANSMIT_BULK` is UNMANAGED, so there is no managed
;;  balance to install and nothing to scope to. Authority comes from `DEBIT`'s
;;  `(enforce-guard (UR_Guard sender))`, a bare guard check that only an unscoped
;;  signature satisfies -- the same reason the Unity wrap needs a pure signer.
;;  Contrast the TRANSFER_BULK files (06/07), which DO take a scoped capability
;;  bound to the total.
;;
;;  WHY: 3 REPL assertions, never run live. Receivers are VANITY names, not
;;  `k:` ones, and that is forced: a `k:` account must be the principal of its own
;;  guard or `UEV_Reserved` aborts with "Single-key account protocol violation".
;;  A vanity name has no such constraint, so it can be opened with the miner's
;;  guard read inline from its coin row -- no payload, no read-keyset.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransmitAnew "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["unity-frank" "unity-grace"]
    [(at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74")) (at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"))]
    [5.0 5.0])
