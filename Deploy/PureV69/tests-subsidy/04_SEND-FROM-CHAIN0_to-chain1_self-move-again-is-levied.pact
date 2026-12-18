;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 04 of 08  ·  CHAIN 0 -> 1
;;  the LEVY branch: the same move again, now it costs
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
;;  *** NEEDS THE ROTATED GAS-STATION GUARD *** -- see file 03.
;;
;;  *** SEND THIS IMMEDIATELY AFTER 03, SAME DAY. *** The allowance recharges
;;  after 23h; wait too long and this file silently becomes a copy of 03.
;;
;;  SIGN WITH: the miner, scoped
;;             (stoa-ns.UNITY.TRANSFER_XCHAIN miner miner 50.0 "1")
;;  EXPECT:    "50.0 Unity departed chain 0 for chain 1. No volumetric fee.
;;             Nothing carried. Gas subsidised by the station; the daily free
;;             self-move was already used today, so 0.059164733120 was LEVIED
;;             on top."   -- and the sender is debited 50.0 PLUS that fee
;;
;;  THE LAST SENTENCE IS THE ONLY THING THAT DISTINGUISHES THIS FROM 03, and it
;;  needs file 25. Everything before it is byte-identical to 03's result.
;;
;;  WITHOUT FILE 25 THE SIMULATION LOOKS IDENTICAL TO 03 -- IT IS THE SAME
;;  TRANSACTION. That is
;;  the design, not a mistake: the only difference between the two is the state
;;  of the allowance when it runs. Read the GAS NUMBER to tell them apart
;;  WITHOUT sending: 03 took ~1,144, and the levy branch does strictly more work
;;  -- an extra `XI_Debit` plus a vault inject, which rewrites the vault's
;;  reward-per-share accounting. If this simulates at ~1,144 again, the levy did
;;  NOT fire, which means the allowance is still READY, which means 03 never
;;  landed or was not paid by the station. Stop and check before sending.
;;
;;  CHECK THE BALANCE, NOT THE MESSAGE. The result string reports the PUBLISHED
;;  fee, which is zero for a self-move. The levy shows up only as a balance
;;  delta:   debit == 50.0 + (stoa-ns.UNITY.UC_UnityVolumetricTax 50.0)
;;                 == 50.0 + 0.059164733120
;;
;;  THE DETERRENT, MADE VISIBLE. The self-exemption is the one hole an attacker
;;  can drive through -- bounce your own balance between chains forever on the
;;  station's gas. Once the day's allowance is gone the subsidised path assesses
;;  the move anyway. Pay the volumetric fee, or pay your own gas.
;;
;;  THE LEVY IS DEBITED, NOT CONJURED, and the order inside the module is the
;;  whole point. `XI_UnitySettleFee` only CREDITS; on the ordinary path the spend
;;  has already taken the money, but a self-move takes nothing, so the policy
;;  debits first. Settling alone would MINT the fee out of nothing. Confirm with
;;  (at "unbacked" (stoa-ns.UNITY.URH_UnitySupplyAudit)) -> 0.0
;;
;;  Needs a continuation on chain 1.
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
;;  Identical to 03 by design. Needs a continuation on chain 1 afterwards.
;; ---------------------------------------------------------------------------
