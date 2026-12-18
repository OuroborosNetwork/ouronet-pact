;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 10 of 13  ·  CHAIN 0
;;  C_UVV|Collect -- take the 90% back out of the Vesta Vault
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: an OURONET account you control that holds an AQP score
;;  EXPECT:    the account's Unity claim is paid to its DALOS payment address
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: the vault pays OURONET accounts by AQP Score, resolved through
;;  DALOS at payout. This clone already carries 38 participants, vault-score
;;  249.073411. SUBSTITUTE AN OURONET ACCOUNT YOU CONTROL -- there is no `k:`
;;  form of this call.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_UVV|Collect
    "<YOUR-OURONET-ACCOUNT>"
    (at "guard" (coin.details "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c"))
)
;; BEFORE/AFTER: (stoa-ns.UNITY.URH_UVV|ScoreAudit)
;;               `drift` and `books-drift` must BOTH be 0 either side.
