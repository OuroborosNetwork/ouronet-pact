;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 02 of 13  ·  CHAIN 0
;;  C_Transfer -- MANAGED cap, and the fee is real at this size
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: the miner, scoped (UNITY.TRANSFER miner alice 25.0)
;;  EXPECT:    alice receives 24.976334106752; the miner is debited 25.0
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: THE AMOUNT IS THE TEST. Measured on this chain, the Unity
;;  transfer fee is ZERO below ~10 Unity -- at 0.10 this file would have
;;  'tested' the fee by charging nothing. fee(25.0) = 0.023665893248.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_Transfer "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 25.0)
