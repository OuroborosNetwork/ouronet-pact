;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 06 of 08  ·  CHAIN 0
;;  bulk: one large leg carrying small ones -- the owner's rule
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
;;  SIGN WITH: the miner, scoped (stoa-ns.UNITY.TRANSFER_BULK miner 200.018)
;;  EXPECT:    accepted: total fee clears recipients x fee(1.0)
;;
;;  OWNER'S RULE, 2026-12-10: *"if one leg generates at least the amount of
;;  fee that would be generated if each were to be 1 unity, that is okay, because
;;  that leg carries the fee of the legs."*
;;
;;  STATED AS A FEE TEST, NOT AN AMOUNT TEST, and file 07 is why.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransfer "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" "k:9ea91a7a6af95159274f7950763b3bc2f82c00e79d41b94063a8ef1f42327246"]
    [200.0 0.009 0.009])

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;(stoa-ns.UNITY.TRANSFER_BULK "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" 200.018)
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;;
;;  200.018 = 200.0 + 0.009 + 0.009, the plain sum of the amounts -- `UR_BulkTotal`.
;;
;;  THE FEE IS INSIDE THAT FIGURE, NOT BESIDE IT. `XI_BulkSpend` debits the sender
;;  exactly `total` and credits each recipient `amount - fee` (`UC_UnityNetAmounts`),
;;  so the cap needs no headroom for fees. Stated because the opposite is the
;;  natural assumption and it was asserted out loud on 2026-12-11 before being
;;  measured: a cap sized for amounts-plus-fees is not wrong here, but the same
;;  belief applied to a single transfer would have you over-authorising a spend.
;; ---------------------------------------------------------------------------
