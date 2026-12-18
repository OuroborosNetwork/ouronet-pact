;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 01 of 13  ·  CHAIN 0
;;  C_CreateAccount -- open Unity accounts for alice and bob
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: the miner key 625ad78a
;;  EXPECT:    two Unity accounts exist at zero. Dry-run says `Write succeeded`.
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: every later file moves money between these. The guards come from
;;  their coin rows, which already hold STOA -- so the Unity account opens with
;;  the SAME guard the account already uses, and `validate-principal` passes.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_CreateAccount "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" (at "guard" (coin.details "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c")))
(stoa-ns.UNITY.C_CreateAccount "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246" (at "guard" (coin.details "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246")))
