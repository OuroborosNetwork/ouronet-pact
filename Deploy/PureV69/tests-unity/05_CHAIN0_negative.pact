;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 05 of 13  ·  CHAIN 0
;;  NEGATIVE -- rotating a principal to SOMEONE ELSE'S guard must FAIL
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: alice
;;  EXPECT:    *** ABORT. A PASS HERE IS THE FAILURE. ***
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: `is-principal` is true for a `k:` account and bob's guard does
;;  not validate as alice's principal, so `(or (not is-principal)
;;  (validate-principal ...))` is false and the enforce must fire. If this
;;  SUCCEEDS, a `k:` address no longer means what its name says -- the whole
;;  principal-account guarantee is gone.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_RotateAccount "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" (at "guard" (coin.details "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246")))
