;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- 09a  ·  0 -> 1, TAXED  ·  2-step direct
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  SEND FROM CHAIN 0.  SIGN WITH: the miner.
;;
;;  SCOPED CAPABILITY (copy verbatim):
;;      (stoa-ns.UNITY.TRANSFER_XCHAIN "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 50.0 "1")
;;
;;  EXPECT: fee 0.05916473312 injected AT HOME on chain 0; carried 0; alice receives 49.94083526688 on chain 1
;;
;;  WHY: tx 08 was miner -> MINER, and `UC_UnityTransferFee` exempts a
;;  self-transfer by design -- *"moving your own money is not a transfer and is
;;  not taxed"*. So 08 proved the mechanism and NOT the fee. Receiver must
;;  differ for the tax to engage. On the 0 -> n direction the vault is on the
;;  SOURCE chain, so the fee is injected on the spot and nothing travels:
;;  expect `carried 0` in the step-1 result.
;;  Alice has NO Unity account on chain 1 -- the receiver-guard opens it.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.transfer-crosschain "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" (at "guard" (coin.details "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c")) "1" 50.0)
;; RECORD THE REQUEST KEY -- step 1 runs on chain 1.
