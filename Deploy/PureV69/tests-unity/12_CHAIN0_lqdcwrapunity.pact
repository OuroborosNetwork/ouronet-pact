;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 12 of 13  ·  CHAIN 0
;;  LQD|C_WrapUnity -- native Unity -> wrapped, via Talos
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: your OURONET account's key
;;  EXPECT:    native Unity leaves the Stoa side; `wrap-backing` rises by the same amount
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: wrap is NOT on UNITY's wallet surface. `XE_WrapDeposit` is
;;  IMC-gated and satisfied from the CALL STACK, so no signature reaches it
;;  directly. The path is TS01-C2 -> LIQUID -> UNITY, which makes this the only
;;  file in the round that exercises Unity's INTER-MODULE surface.
;;  Preview first, it is free:
;;    (ouronet-ns.INFO-ONE.INFO_LIQUID|WrapUnity <patron> <executor> 1.0)
;; ---------------------------------------------------------------------------

(ouronet-ns.TS01-C2.LQD|C_WrapUnity
    "<YOUR-OURONET-ACCOUNT>" "<YOUR-OURONET-ACCOUNT>" 1.0)
