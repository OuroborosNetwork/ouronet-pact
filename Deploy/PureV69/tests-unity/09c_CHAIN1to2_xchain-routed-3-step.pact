;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- 09c  ·  1 -> 2 ROUTED  ·  THREE steps, via chain 0
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  SEND FROM CHAIN 1.  SIGN WITH: the miner.
;;
;;  SCOPED CAPABILITY (copy verbatim):
;;      (stoa-ns.UNITY.TRANSFER_XCHAIN "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" 50.0 "0")
;;
;;  EXPECT: step 0 @ chain 1 (debit + escrow drain), step 1 @ chain 0 (inject, pass on), step 2 @ chain 2 (credit)
;;
;;  WHY: a different defpact entirely -- a defpact's step count is LEXICAL,
;;  so the 2-step and 3-step routes cannot share one. This needs TWO
;;  continuations, not one: 1 -> 0 -> 2.
;;
;;  *** THE CAPABILITY'S TARGET CHAIN IS "0", NOT "2". *** The routed defpact
;;  acquires `(TRANSFER_XCHAIN sender receiver amount UNITY|HOME-CHAIN)` -- it
;;  signs for the hop to the HOME chain, not to the final destination. Signing
;;  "2" will be refused. Read from the source, not guessed.
;;
;;  RECEIVER IS THE GAS-PAYER KEY, NOT ALICE, AND THAT IS FORCED.  The guard is
;;  read inline with `(at "guard" (coin.details ...))`, which only resolves where
;;  that account's COIN row exists. Measured: on chain 1 only the miner and the
;;  gas-payer key have one -- alice's is on chains 0 and 2. And the receiver MUST
;;  differ from the sender, because `UC_UnityTransferFee` exempts a self-transfer
;;  by design, which is why tx 08 paid no fee at any size.
;;  fee(miner -> gaspayer, 50.0) = 0.05916473312
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.transfer-crosschain-routed "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" (at "guard" (coin.details "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f")) "2" 50.0)
;; RECORD THE REQUEST KEY -- then TWO continuations: chain 0, then chain 2.
