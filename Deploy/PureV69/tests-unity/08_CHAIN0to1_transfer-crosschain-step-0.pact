;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 08 of 13  ·  CHAIN 0 -> 1
;;  transfer-crosschain STEP 0 -- Unity is BURNED here
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: the miner, scoped (UNITY.TRANSFER_XCHAIN ...)
;;  EXPECT:    Unity leaves chain 0 and a PACT ID is returned. Record it.
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY THIS ROUND EXISTS ON A CHAIN AT ALL: a REPL cannot produce an SPV
;;  proof, so `transfer-crosschain` has ONE assertion in the whole tree and the
;;  half that matters has never executed. Until file 09 lands, this 5.0 Unity
;;  exists nowhere.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.transfer-crosschain "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" (at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74")) "1" 5.0)
;; *** RECORD THE REQUEST KEY. File 09 cannot be built without it. ***
