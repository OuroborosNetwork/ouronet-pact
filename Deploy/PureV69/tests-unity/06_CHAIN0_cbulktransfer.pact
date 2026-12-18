;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 06 of 13  ·  CHAIN 0
;;  C_BulkTransfer -- three legs that DISCRIMINATE the fee model
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: the miner, scoped (UNITY.TRANSFER_BULK ...) for the total
;;  EXPECT:    the miner is debited EXACTLY 15.0
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: most bulk fixtures cannot tell per-LEG from per-TRANSACTION
;;  billing. Measured here: the fee is EXACTLY LINEAR above the threshold --
;;  legs of 10/25/50 sum to 0.094663572992 and so does one fee on 85.0, to the
;;  last decimal. That fixture passes under BOTH hypotheses.
;;
;;  The fee is ZERO below ~10, and that non-linearity is the test:
;;      three legs of 5.0  ->  per-LEG fee 0          -> debit 15.0
;;                             per-TX fee on 15.0     -> debit 15.011832946624
;;  A debit of 15.0118... means every bulk payer with small legs is overcharged.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransfer "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" ["k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246" "k:afa4d5ec4f1070e58badaac237fbf16c19c0b08dd4b981b3e91937943714138d"] [5.0 5.0 5.0])
