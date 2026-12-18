;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 02 of 08  ·  CHAIN 0
;;  the FEE branch: the move pays, so the allowance is not touched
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
;;  SIGN WITH: the miner, scoped (stoa-ns.UNITY.TRANSFER miner alice 5.0)
;;  EXPECT:    "5.0 Unity moved on chain 0. Volumetric fee 0.005916473312
;;             injected to the vault."  -- and the allowance UNCHANGED
;;
;;  BEFORE: (stoa-ns.UNITY.URC_UnityFreeMoveReady "<miner>")  -> true
;;  AFTER : the same read                                      -> STILL true
;;
;;  THIS FILE USED TO TEST THE OPPOSITE, and that is the interesting part. Until
;;  2026-12-10 the volumetric tax was blind below 10 units, so a 5.0 move
;;  generated no fee and the policy fell through to the free allowance -- this
;;  file was called "a sub-floor transfer: free, and the allowance is spent".
;;  The tax now charges from 1.0, so 5.0 pays, the FEE branch carries it, and the
;;  allowance is left alone. The branch did not break; it stopped being reachable
;;  this way, which is the whole point of closing the hole.
;;
;;  WHY NOT BURNING IT MATTERS. Burning the allowance on a move that already paid
;;  would charge the user twice for one transfer -- the fee now, and a refused
;;  self-move later the same day.
;;
;;  AND THIS IS NOW THE COMMON CASE. Every move of 1.0 or more pays, so the fee
;;  branch carries essentially all subsidised traffic. That is what makes the
;;  subsidy affordable: the station's gas is covered by fees the movement itself
;;  generates, and the allowance is reserved for the one move that owes nothing.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_Transfer "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 5.0)

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;(stoa-ns.UNITY.TRANSFER "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c" 5.0)
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;; ---------------------------------------------------------------------------
