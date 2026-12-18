;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 03 of 08  ·  CHAIN 0 -> 1
;;  the ALLOWANCE branch: the one move that owes nothing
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
;;  *** NEEDS THE ROTATED GAS-STATION GUARD. *** A cross-chain depart measured
;;  1,244 gas and the station's guard refuses anything over 850. Send
;;  Deploy/PureV69/homunculus/08_ALLCHAINS_stoic-xchain-V4.pact AND then 09_ALLCHAINS_\
;;  rotate-gas-stations.pact first -- 08 alone does nothing, because the ceiling lives in a
;;  FROZEN guard argument and only the rotation installs it. Without both, this aborts in the
;;  GAS PAYER before UNITY is ever entered, which reads like a contract bug and is not one.
;;
;;  SIGN WITH: the miner, scoped
;;             (stoa-ns.UNITY.TRANSFER_XCHAIN miner miner 50.0 "1")
;;  EXPECT:    "50.0 Unity departed chain 0 for chain 1. No volumetric fee.
;;             Nothing carried. Gas subsidised by the station; your daily free
;;             self-move was used."   -- and the allowance on CHAIN 0 flips to spent
;;
;;  *** THAT LAST SENTENCE NEEDS FILE 25. *** Before it, 03 and 04 printed the
;;  SAME result and the only way to tell them apart was a balance delta on
;;  another chain. If you see the message end at "Nothing carried.", the module
;;  on this chain predates `25_ALLCHAINS_unity-REDEPLOY-departure-note.pact` --
;;  the test is still valid, you just cannot read its outcome.
;;
;;  BEFORE: (stoa-ns.UNITY.URC_UnityFreeMoveReady "<miner>") on chain 0 -> true
;;  AFTER : the same read on chain 0                                    -> false
;;
;;  A SELF-MOVE IS THE ONLY SUBSIDISED MOVE THAT CAN OWE NOTHING, now that the
;;  tax charges from 1.0. `UC_UnityTransferFee` exempts sender == receiver by
;;  design -- there is no counterparty and nothing changes hands, so charging it
;;  would tax a holder for where they keep their own coins -- and the subsidy
;;  floor refuses anything under 1.0 outright. So a zero ordinary fee under
;;  subsidy means "self-move" and nothing else, which is exactly the case the
;;  23-hour allowance was specified for.
;;
;;  AND A SELF-MOVE EXISTS ONLY CROSS-CHAIN. `UEV_SenderWithReceiver` forbids
;;  sender == receiver on every same-chain transfer, so this shape is the only
;;  way the exemption can be reached at all.
;;
;;  Needs a continuation on chain 1, same as any cross-chain move.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.transfer-crosschain "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" (at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74")) "1" 50.0)

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;(stoa-ns.UNITY.TRANSFER_XCHAIN "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" 50.0 "1")
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;;
;;  Needs a continuation on chain 1 afterwards.
;; ---------------------------------------------------------------------------
