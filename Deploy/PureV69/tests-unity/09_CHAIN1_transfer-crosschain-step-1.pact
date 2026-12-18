;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 09 of 13  ·  CHAIN 1
;;  transfer-crosschain STEP 1 -- continuation, with a REAL SPV proof
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  node http://localhost:19848  ·  networkId `homunculus`
;;
;;  SIGN WITH: nobody. A continuation needs the proof, not a signature.
;;  EXPECT:    the burned Unity reappears on chain 1. Supply conserved end to end.
;;
;;  NO PAYLOAD DATA. Every guard is read off the account's EXISTING `coin` row
;;  with `(at "guard" (coin.details ...))`, so nothing here needs `read-keyset`
;;  and no per-transaction payload has to be set. Verified: that expression
;;  satisfies `validate-principal`, which is what `UEV_Reserved` demands before
;;  it will open a `k:` account.
;;
;;  WHY: if the money burns on 0 and never lands on 1, it is gone, and no
;;  single-chain file in this round would notice.
;; ---------------------------------------------------------------------------

;; NOT AN EXEC. Use the wallet's CONTINUATION builder:
;;    pact-id  : <the request key from file 08>
;;    step     : 1
;;    rollback : false
;;    proof    : SPV of the chain-0 transaction, targeted at chain 1
;;    chain    : 1
