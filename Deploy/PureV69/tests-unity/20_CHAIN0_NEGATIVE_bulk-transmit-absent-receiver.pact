;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 20 of 20  ·  CHAIN 0
;;  NEGATIVE -- C_BulkTransmit must REFUSE an account that does not exist
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  SEND FROM CHAIN 0.
;;  SIGN WITH: the miner, **PURE / UNSCOPED** -- no capability to add.
;;
;;  EXPECT: *** ABORT. A PASS HERE IS THE FAILURE. ***
;;
;;  WHY PURE AND NOT SCOPED. `TRANSMIT_BULK` is UNMANAGED, so there is no managed
;;  balance to install and nothing to scope to. Authority comes from `DEBIT`'s
;;  `(enforce-guard (UR_Guard sender))`, a bare guard check that only an unscoped
;;  signature satisfies -- the same reason the Unity wrap needs a pure signer.
;;  Contrast the TRANSFER_BULK files (06/07), which DO take a scoped capability
;;  bound to the total.
;;
;;  WHY: this is the distinction that makes files 18 and 19 necessary. The
;;  docstring says `C_BulkTransmit` "refuses an absent recipient" -- if it instead
;;  CREATED one, it would do so with no guard supplied by anyone, and the funds
;;  would land in an account nobody could ever spend from. `unity-nobody` does not
;;  exist; confirmed absent before this file was written.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransmit "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["unity-nobody"]
    [5.0])
