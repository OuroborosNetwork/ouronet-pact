;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- 09d  ·  NEGATIVE  ·  the 2-step route must REFUSE a 1 -> 2 hop
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  SEND FROM CHAIN 1.  SIGN WITH: the miner.
;;
;;  SCOPED CAPABILITY (copy verbatim):
;;      (stoa-ns.UNITY.TRANSFER_XCHAIN "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" 50.0 "2")
;;
;;  EXPECT: *** ABORT: "Neither end is chain 0 -- use C_TransferAcrossRouted". A PASS HERE IS THE FAILURE. ***
;;
;;  WHY: the two variants are not interchangeable and the contract says so
;;  in an enforce. If the DIRECT route accepted a hop with neither end at chain
;;  0, the fee would be taken into an escrow that nothing ever drains -- money
;;  parked on a chain with no route home.
;;
;;  RECEIVER IS THE GAS-PAYER KEY, NOT ALICE, AND THAT IS FORCED.  The guard is
;;  read inline with `(at "guard" (coin.details ...))`, which only resolves where
;;  that account's COIN row exists. Measured: on chain 1 only the miner and the
;;  gas-payer key have one -- alice's is on chains 0 and 2. And the receiver MUST
;;  differ from the sender, because `UC_UnityTransferFee` exempts a self-transfer
;;  by design, which is why tx 08 paid no fee at any size.
;;  fee(miner -> gaspayer, 50.0) = 0.05916473312
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.transfer-crosschain "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" (at "guard" (coin.details "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f")) "2" 50.0)
