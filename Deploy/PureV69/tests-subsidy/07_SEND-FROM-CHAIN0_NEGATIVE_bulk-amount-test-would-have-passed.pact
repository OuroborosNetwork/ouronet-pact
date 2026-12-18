;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 07 of 08  ·  CHAIN 0
;;  NEGATIVE -- the fixture that an AMOUNT test would wrongly allow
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
;;  SIGN WITH: the miner, scoped (stoa-ns.UNITY.TRANSFER_BULK miner 4.7)
;;  EXPECT:    *** ABORT: total fee below recipients x fee(1.0). A PASS HERE IS THE FAILURE. ***
;;
;;  *** THE FIXTURE WAS RE-CUT 2026-12-11, AND THE OLD ONE SILENTLY PASSED. ***
;;  It was [9.91, 0.009, 0.009], scaled down from the harness's 100-leg case
;;  WITHOUT rescaling the big leg. The bar is `recipients x fee(1.0)`, so
;;  shrinking 100 recipients to 3 divides it by a hundred -- and once the tax
;;  began charging from 1.0, fee(9.91) = 0.010649651961 cleared a bar of
;;  0.003549883986 three times over. The transaction SUCCEEDED, and a success
;;  here is recorded as the failure, so it would have read as the fee bar being
;;  broken when the fixture was.
;;
;;  MEASURED ON CHAIN, not reasoned:
;;      [9.91, 0.009, 0.009]   fee 0.010649651961  bar 0.003549883986  -> PASSES
;;      [2.9,  0.9,   0.9  ]   fee 0.002366589324  bar 0.003549883986  -> ABORTS
;;
;;  AND IT STILL DEMONSTRATES WHAT THE FILE IS FOR. Total AMOUNT is 4.7, well
;;  clear of `3 x SUBSIDY-MIN` = 3.0, so an amount-based bar would wave it
;;  through -- while two of the three legs pay exactly nothing and the total fee
;;  falls short. That is the owner's reason for stating the rule as FEE: gas
;;  scales with leg COUNT and fee does not, so an amount test can always be
;;  satisfied by one large leg while the dust rides free.
;;
;;  WHY 2.9 AND NOT 2.99. Inside [1, 10) the rescale is still quantised to whole
;;  units -- the scaled amount's own units digit weighs zero, so fee(2.0),
;;  fee(2.5) and fee(2.9) are all 0.002366589324. The band is closed, not made
;;  continuous. 3.0 is the first amount that clears the 3-recipient bar, by one
;;  ulp: 0.003549883987 against 0.003549883986.
;;
;;  THIS FILE EXISTS TO PROVE THE RULE IS THE RIGHT ONE. A leg of 9.91 plus
;;  two of 0.009 almost carries them -- and under the rejected criterion
;;  'total >= number of receivers' a differently-shaped line like this passes while
;;  most legs pay nothing. Gas scales with leg COUNT; fee does not. Comparing
;;  collected fee against N x fee(1.0) ties the two together.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransfer "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246"]
    [2.9 0.9 0.9])

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;(stoa-ns.UNITY.TRANSFER_BULK "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" 4.7)
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;;
;;  4.7 = 2.9 + 0.9 + 0.9, the plain sum of the amounts. The fee is taken OUT of
;;  each leg, not added to the sender's debit, so the cap needs no headroom.
;;  MUST ABORT on the bulk fee bar.
;; ---------------------------------------------------------------------------
