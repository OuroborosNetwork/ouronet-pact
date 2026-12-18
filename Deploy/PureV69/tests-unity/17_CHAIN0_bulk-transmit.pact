;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 17 of 20  ·  CHAIN 0
;;  C_BulkTransmit -- bulk under the UNMANAGED capability
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  SEND FROM CHAIN 0.
;;  SIGN WITH: the miner, **PURE / UNSCOPED** -- no capability to add.
;;
;;  EXPECT: three existing accounts credited; miner debited EXACTLY 15.0
;;
;;  WHY PURE AND NOT SCOPED. `TRANSMIT_BULK` is UNMANAGED, so there is no managed
;;  balance to install and nothing to scope to. Authority comes from `DEBIT`'s
;;  `(enforce-guard (UR_Guard sender))`, a bare guard check that only an unscoped
;;  signature satisfies -- the same reason the Unity wrap needs a pure signer.
;;  Contrast the TRANSFER_BULK files (06/07), which DO take a scoped capability
;;  bound to the total.
;;
;;  WHY: the in-protocol payout path, 6 REPL assertions and never run on a
;;  chain. Same legs as file 06 (5/5/5) ON PURPOSE -- each is under the ~10-Unity
;;  taxable threshold, so per-LEG billing charges 0 and the debit is exactly 15.0.
;;  A debit of 15.011832946624 would mean the fee is taken on the TOTAL, which
;;  would overcharge every bulk payer whose legs sit under the threshold.
;;  File 06 proved that for TRANSFER_BULK; this proves the UNMANAGED path bills
;;  the same way rather than merely succeeding.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransmit "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246" "k:afa4d5ec4f1070e58badaac237fbf16c19c0b08dd4b981b3e91937943714138d"]
    [5.0 5.0 5.0])
