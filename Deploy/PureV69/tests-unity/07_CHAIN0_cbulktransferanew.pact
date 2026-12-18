;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 07 of 13  ·  CHAIN 0
;;  C_BulkTransferAnew -- bulk that OPENS david and emilian
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: the miner, scoped for the total
;;  EXPECT:    two further Unity accounts created and funded in one transaction
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: REPL asserts this ONCE -- the thinnest of the bulk family.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransferAnew "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["k:c4f10bb533db3690ce86e27102dc9b98907c8a83786ca16a727c9a8ebfbe716c" "k:11cd20672e0b414864b3b55f81f3980a74a021928c80b607d9e678043b34da80"]
    [(at "guard" (coin.details "k:c4f10bb533db3690ce86e27102dc9b98907c8a83786ca16a727c9a8ebfbe716c")) (at "guard" (coin.details "k:11cd20672e0b414864b3b55f81f3980a74a021928c80b607d9e678043b34da80"))]
    [5.0 5.0])
