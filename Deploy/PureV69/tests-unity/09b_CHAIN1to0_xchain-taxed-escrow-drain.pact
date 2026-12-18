;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- 09b  ·  1 -> 0, TAXED  ·  THE ESCROW DRAIN
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;  SEND FROM CHAIN 1.  SIGN WITH: the miner.
;;
;;  SCOPED CAPABILITY (copy verbatim):
;;      (stoa-ns.UNITY.TRANSFER_XCHAIN "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" 50.0 "0")
;;
;;  EXPECT: fee lands in chain 1's ESCROW, the WHOLE escrow is drained and rides to chain 0, injected on arrival
;;
;;  WHY THIS IS THE INTERESTING ONE. The n -> 0 direction behaves
;;  completely differently from 09a: the vault is NOT on the source chain, so
;;  the fee cannot be injected where it is taken. It is paid into chain 1's
;;  escrow, the ENTIRE escrow is drained -- not just this fee -- and carried to
;;  chain 0 to be injected on arrival. Expect `carried` > 0 in the step-1
;;  result, which 09a must NOT have.
;;  CHECK EITHER SIDE:
;;    (stoa-ns.UNITY.UR_UnityEscrowBalance)   on chain 1: 0 before, 0 after
;;                                            (it is drained, not accumulated)
;;    (stoa-ns.UNITY.UR_UVV|VaultSupply)      on chain 0: RISES by the carried
;;
;;  RECEIVER IS THE GAS-PAYER KEY, NOT ALICE, AND THAT IS FORCED.  The guard is
;;  read inline with `(at "guard" (coin.details ...))`, which only resolves where
;;  that account's COIN row exists. Measured: on chain 1 only the miner and the
;;  gas-payer key have one -- alice's is on chains 0 and 2. And the receiver MUST
;;  differ from the sender, because `UC_UnityTransferFee` exempts a self-transfer
;;  by design, which is why tx 08 paid no fee at any size.
;;  fee(miner -> gaspayer, 50.0) = 0.05916473312
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.transfer-crosschain "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f" (at "guard" (coin.details "k:35d9be77f2a414cd8ce6ed83afd9d53bbdb5ef85723417131225b389a6c9e54f")) "0" 50.0)
;; RECORD THE REQUEST KEY -- step 1 runs on chain 0.
