;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 04 of 13  ·  CHAIN 0
;;  C_RotateAccount -- a principal re-rotated to its OWN guard
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: alice (the CURRENT guard authorises the rotation)
;;  EXPECT:    succeeds. Balance untouched.
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: `C_RotateAccount` has ZERO REPL assertions anywhere -- measured.
;;  `UEV_PureRotate` allows rotation only when the account is NOT a principal,
;;  or the new guard IS that principal's proper guard. These are `k:` accounts,
;;  so this -- re-rotating to its own guard -- is the ONLY form the contract
;;  permits, and file 05 proves the other form is refused.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_RotateAccount "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" (at "guard" (coin.details "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c")))
;; AFTER: (stoa-ns.UNITY.UR_Guard "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c")  unchanged
;;        (stoa-ns.UNITY.UR_Balance "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c") unchanged
