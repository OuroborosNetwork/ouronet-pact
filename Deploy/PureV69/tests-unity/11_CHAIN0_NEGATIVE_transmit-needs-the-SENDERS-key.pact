;; ---------------------------------------------------------------------------
;;  V70 UNITY SURFACE TEST -- file 11  ·  CHAIN 0
;;  NEGATIVE -- C_Transmit must refuse a signature that is not the SENDER'S
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  SEND FROM CHAIN 0.
;;  SIGN WITH: ALICE ONLY (k:2cc72ef0...), PURE / unscoped.
;;             The sender below is the MINER. Do NOT add the miner as a signer.
;;
;;  EXPECT: *** ABORT -- "Keyset failure ( keys-all )" on the miner's guard. ***
;;          A SUCCESS HERE IS THE FAILURE.
;;
;;  THIS REPLACES AN EARLIER, WRONG VERSION OF TEST 11, and the mistake is worth
;;  recording. It asserted that a WALLET-signed C_Transmit must abort, reading
;;  C_Transmit's docstring -- "A wallet should NOT call this" -- as if it were an
;;  enforcement. It is guidance, not a guard. Simulated with the sender's own
;;  pure signature, transmit SUCCEEDS, and correctly:
;;      "5.0 Unity moved on chain 0. No volumetric fee."
;;
;;  WHAT THE CONTRACT ACTUALLY GUARANTEES. TRANSMIT is unmanaged and @event, but
;;  it composes X_TRANSFER -> DEBIT, and DEBIT is:
;;      (compose-capability (SECURE))
;;      (enforce-guard (UR_Guard sender))
;;      (enforce (!= sender "") "valid sender")
;;  The SENDER'S KEY is required either way. The real difference from C_Transfer
;;  is SCOPE, not authority:
;;      C_Transfer  @managed TRANSFER -- the signature is bound to one
;;                  sender/receiver/amount and the managed balance decrements.
;;      C_Transmit  guard only -- a blanket signature authorises ANY amount.
;;                  That is what "no per-transfer spending limit" means.
;;  So a wallet should prefer C_Transfer not because transmit is unauthorised,
;;  but because transmit is UNBOUNDED.
;;
;;  THE PROPERTY WORTH TESTING is the one the contract does claim: a signature
;;  that is NOT the sender's cannot move the sender's Unity. If this transaction
;;  SUCCEEDS, UR_Guard/DEBIT is not binding and every Unity account is spendable
;;  by anyone -- the worst defect this module could have.
;;
;;  CONFIRMED BY DRY RUN: the same call with no sender signature returns
;;  "Keyset failure ( keys-all ): 625ad78ab8...", i.e. the miner's guard is what
;;  refuses. Signing as alice exercises the same path with a real wrong key.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.C_Transmit
    "k:625ad78ab8c1df826d69e1f0e6457334b8e085b7d256d10be41726ced17fdf74"
    "k:2cc72ef06136150f52c01dcc3a135dbd03e5328fafd71442a933619b9337456c"
    5.0
)
