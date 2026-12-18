;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 08 of 08  ·  CHAIN 1
;;  the destination chain's allowance must be UNTOUCHED -- a free read
;;
;;  *** SEND FROM CHAIN 1. *** The `chainId` in the transaction's metadata must
;;  read "1". Sent from any other chain this file does not test what it says.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  *** THE GAS PAYER DOES NOT MATTER HERE, and this is the one file where that
;;  is true. *** It reads a table; it never reaches the subsidy hook, so nothing
;;  in it depends on who pays. Run it in Simulate with whatever is selected.
;;  Every OTHER transaction in this round must be sent by `stoa-xchain-gas`.
;;
;;  SIGN WITH: nobody
;;  EXPECT:    true -- chain 1's allowance was never spent by files 03 and 04
;;
;;  RUN THIS AFTER 03 AND 04 HAVE BOTH LANDED on chain 1.
;;
;;  THE ALLOWANCE BURNS ON THE SOURCE CHAIN ONLY, and a draft burned both. It
;;  halves an attacker's rate, which is why it is tempting -- and it BREAKS
;;  CONSOLIDATION outright: a miner accruing on ten chains and sweeping to one
;;  burns the destination nine times, so the chain everything piles up on is
;;  never free again. The destination has no agency in a transfer; charging it
;;  was charging the recipient for someone else's send.
;;
;;  WHY A READ IS THE RIGHT TEST HERE. The bug this guards against is a WRITE
;;  that should not have happened, on a chain the operator is not watching. No
;;  transaction on chain 1 can reveal it -- only asking chain 1 whether its
;;  allowance is still there.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.URC_UnityFreeMoveReady "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74")

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;  *** NO CAPABILITY AND NO SIGNER. *** Leave the signer list EMPTY.
;;
;;  GAS PAYER : stoa-xchain-gas   (see note)
;;  SEND FROM : chain 1
;;
;;  A /local read on chain 1. No signature, no gas, and the gas payer does not
;;  matter -- it never reaches the subsidy hook. This is the ONE file where
;;  that is true.
;; ---------------------------------------------------------------------------
