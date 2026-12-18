;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 05 of 08  ·  CHAIN 0
;;  NEGATIVE -- under 1.0 the station must refuse to pay
;;
;;  *** SEND FROM CHAIN 0. *** The `chainId` in the transaction's metadata must
;;  read "0". Sent from any other chain this file does not test what it says.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  *** GAS PAYER MUST BE `stoa-xchain-gas`. *** That is the test. The subsidy
;;  reads `chain-data`'s `sender` -- the gas payer -- and the policy runs ONLY
;;  when it is the station. Send this with any OTHER payer and you have tested
;;  nothing: the hook passes straight through and the transaction behaves
;;  exactly as it did before the subsidy existed.
;;
;;  SIGN WITH: the miner, scoped (stoa-ns.UNITY.TRANSFER miner alice 0.5)
;;  EXPECT:    *** ABORT: 'Subsidy needs at least 1.0 Unity'. A PASS HERE IS THE FAILURE. ***
;;
;;  WHY A FLOOR AT ALL: dust moves cost the station real gas and can be
;;  repeated without limit. Below 1.0 even the rescaled tax rounds to nothing, so
;;  there would be no cost to the sender whatsoever.
;;  The same transfer paying its OWN gas must still succeed -- run it both ways.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_Transfer "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 0.5)

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;(stoa-ns.UNITY.TRANSFER "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 0.5)
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;;
;;  MUST ABORT under the station. Send it AGAIN paying your own gas, where it
;;  must SUCCEED -- a floor that refuses everyone is a broken transfer path.
;; ---------------------------------------------------------------------------
