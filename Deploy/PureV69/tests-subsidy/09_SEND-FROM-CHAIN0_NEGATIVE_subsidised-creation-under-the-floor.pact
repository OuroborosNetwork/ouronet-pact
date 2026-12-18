;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 09 of 10  ·  CHAIN 0
;;  NEGATIVE -- a subsidised account creation below the 100.0 floor
;;
;;  *** SEND FROM CHAIN 0. *** The `chainId` in the transaction's metadata must
;;  read "0". Sent from any other chain this file does not test what it says.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  *** GAS PAYER MUST BE `stoa-xchain-gas`. *** The subsidy reads `chain-data`'s
;;  `sender`. With any other payer the hook passes straight through, the
;;  transaction SUCCEEDS, and a success here is recorded as the failure.
;;
;;  WHAT IT TESTS. `UEV_UnitySubsidyAnew` -- the 100.0-per-new-account floor.
;;  Nothing in files 01-08 enters it: that branch is reached only when
;;  `iz-anew` is true, which only the `*Anew` entrypoints set, and every earlier
;;  file uses `C_BulkTransfer` where it is false. Written, shipped and gated
;;  green with no test ever having executed it. Not a failing test -- an ABSENT
;;  one, which is harder to notice because the suite is green either way.
;;
;;  EXPECT:    *** ABORT: 'Subsidised account creation needs at least 100.0
;;             Unity per new account'. A PASS HERE IS THE FAILURE. ***
;;
;;  THE FIXTURE SEPARATES THE TWO RULES. 99.0 + 51.0 clears the FEE bar easily
;;  -- fee(99.0) alone beats 2 x fee(1.0) -- so a refusal can only be the
;;  creation floor. A fixture that failed both bars would prove neither.
;;
;;  WHY THE FLOOR IS 100 AND NOT THE 1.0 USED EVERYWHERE ELSE. The amount is not
;;  SPENT, it lands in the account being created, which the attacker controls --
;;  so their only real outlay is the fee, ~0.00118 per account. At a 1.0 floor a
;;  million permanent rows cost ~1,180 Unity, and state bloat is the one damage
;;  that cannot be refunded. At 100 the same million needs 100M Unity LOCKED, a
;;  fifth of the premine, while funding a newcomer with a real balance stays
;;  gasless.
;;
;;  THE POSITIVE SIDE IS PINNED OFFLINE, at `<<SUB-22>>` and `<<SUB-23>>` in
;;  `REPL/unity-harness.repl`: 100.0 each is accepted, and the created account
;;  holds 99.893983046230 -- the capital NET of its own fee, because the fee
;;  comes out of the leg rather than on top of the sender's debit. It is not
;;  repeated here because it would permanently create two accounts on the
;;  mocknet and make this file non-repeatable.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_BulkTransferAnew "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    ["v71-newbie-one" "v71-newbie-two"]
    [(at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74")) (at "guard" (coin.details "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"))]
    [99.0 51.0])

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;(stoa-ns.UNITY.TRANSFER_BULK "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74" 150.0)
;;
;;  GAS PAYER : stoa-xchain-gas
;;  SEND FROM : chain 0
;;
;;  150.0 = 99.0 + 51.0, the plain sum of the amounts. The two recipient names
;;  are deliberately NOT `k:` principals and do not exist in UNITY -- that is
;;  what makes this the creation path. Their guard is read from the miner's own
;;  `coin` account, so the transaction needs no `data` payload.
;; ---------------------------------------------------------------------------
