;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 03 of 13  ·  CHAIN 0
;;  C_TransferAnew -- creates carol in the same movement
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: the miner, scoped (UNITY.TRANSFER miner carol 25.0)
;;  EXPECT:    carol's Unity account springs into existence holding the net amount
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: C_Transfer FAILS when the receiver has no account; this is the
;;  paired path that opens one. REPL asserts it 3 times -- thin.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_TransferAnew "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:afa4d5ec4f1070e58badaac237fbf16c19c0b08dd4b981b3e91937943714138d" (at "guard" (coin.details "k:afa4d5ec4f1070e58badaac237fbf16c19c0b08dd4b981b3e91937943714138d")) 25.0)
