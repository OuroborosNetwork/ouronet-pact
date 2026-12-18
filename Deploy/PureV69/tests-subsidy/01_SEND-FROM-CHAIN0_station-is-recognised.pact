;; ---------------------------------------------------------------------------
;;  V71 UNITY GAS-SUBSIDY TEST -- file 01 of 08  ·  CHAIN 0
;;  the module can SEE who is paying -- a free read, costs nothing
;;
;;  *** SEND FROM CHAIN 0. *** The `chainId` in the transaction's metadata must
;;  read "0". Sent from any other chain this file does not test what it says.
;;
;;  *** HOMUNCULUS MOCKNET TRANSACTION -- DO NOT SEND TO MAINNET ***
;;
;;  *** RUN THIS ONE BOTH WAYS -- it is the ONLY file that should be. *** Once
;;  with the gas payer set to `stoa-xchain-gas`, once with your own key. The
;;  subsidy reads `chain-data`'s `sender` -- the gas payer -- so this read is
;;  simply asking whether the wallet is configured the way every later file
;;  assumes. A `false` on the first run and a `true` on the second means the
;;  payer field is not doing what you think, and nothing after this is a test.
;;
;;  IT IS A /local READ, so there is no gas and no signature -- but `meta.sender`
;;  STILL HAS TO BE SET, because that field is the entire subject. A simulate
;;  with the sender left blank returns `false` for a reason that has nothing to
;;  do with the station.
;;
;;  SIGN WITH: nobody -- run it in Simulate
;;  EXPECT:    true with the station as payer, false with your own key.
;;             BOTH results are required; one alone proves nothing.
;;
;;  WHY FIRST: every other file in this round is meaningless if this is
;;  false. Run it once with the station as gas payer and once with your own key.
;;  `chain-data`'s `sender` IS the gas payer, validated by `buy-gas`, so it cannot
;;  be spoofed -- but it CAN be misconfigured in the wallet, which looks the same
;;  from here and silently turns every later test into a no-op.
;; ---------------------------------------------------------------------------

(stoa-ns.UNITY.URC_UnityIzStationPaying)

;; ---------------------------------------------------------------------------
;;  SIGN WITH -- paste the line(s) below into the wallet's SCOPED capability
;;  field. Strip the leading `;;` and nothing else.
;;
;;  *** NO CAPABILITY AND NO SIGNER. *** Leave the signer list EMPTY.
;;
;;  GAS PAYER : stoa-xchain-gas   (see note)
;;  SEND FROM : chain 0
;;
;;  A /local read. No signature and no gas -- but `meta.sender` MUST still be
;;  set to `stoa-xchain-gas`, because that field is what this read inspects.
;;  Run it a SECOND time with your own key: the `false` is half the test.
;; ---------------------------------------------------------------------------
