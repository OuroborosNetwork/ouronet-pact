;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 13 of 13  ·  CHAIN 0
;;  LQD|C_UnwrapUnity -- wrapped -> native, the round trip closes
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: your OURONET account's key
;;  EXPECT:    `wrap-backing` returns to its pre-file-12 value; `unbacked` stays 0
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: run 12 and 13 as a PAIR. `wrap-backing` is the native Unity held
;;  against wrapped units -- if wrap raises it and unwrap does not lower it by
;;  the same amount, wrapped Unity has become unbacked.
;; ---------------------------------------------------------------------------

(ouronet-ns.TS01-C2.LQD|C_UnwrapUnity
    "<YOUR-OURONET-ACCOUNT>" "<YOUR-OURONET-ACCOUNT>" 1.0)
