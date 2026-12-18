;; ===========================================================================
;;  *** MAINNET TRANSACTION -- StoaChain, networkId `stoa` ***
;;
;;  This is the REAL round. Target: StoaChain, networkId `stoa`.
;;  The mocknet counterpart is mirrored into `../homunculus/` by
;;  `_coindeploy.py --mock` and is NOT this file.
;;
;;  OURONET DEPLOY -- PureV69, file 09 of 09  ·  ALL TEN CHAINS
;;  ROTATE BOTH GAS STATIONS onto the V4 guard
;; ===========================================================================
;;
;;  THIS IS THE TRANSACTION THAT ACTUALLY CHANGES THE CEILING. The module upgrade
;;  in the previous file only changes what `UDC_XChainGasGuard` BUILDS; the live
;;  stations keep their frozen 850 closure until they are rotated onto a new one.
;;
;;  SIGN WITH ns-admin-keyset. It satisfies BOTH gates: `GOVERNANCE` inside
;;  stoic-xchain, and the admin branch of each account's existing
;;  enforce-or(ns-admin-keyset, ..) guard -- which is what
;;  coin.rotate -> ROTATE -> UEV_Rotate -> CAP_Account enforces.
;;
;;  TWO CALLS, TWO ACCOUNTS: `true` rotates the legacy `kadena-xchain-gas`,
;;  `false` rotates `stoa-xchain-gas`. Both are rotated because both are live and
;;  a half-rotated pair is the state nobody will remember to finish.
;;
;;  *** THEN READ THE GUARD BACK. A SILENT NO-OP LOOKS EXACTLY LIKE SUCCESS. ***
;;      (at "guard" (coin.details "stoa-xchain-gas"))
;;  The nested `enforce-below-or-at-gas-limit` argument must read 2000000. If it
;;  still reads 850, the rotation did not take and every Unity cross-chain move
;;  will go on failing in the gas payer, before UNITY is entered -- which looks
;;  like a contract bug and is not one.
;;
;;  AND THE ACCOUNTS KEEP THEIR BALANCES. A rotation changes the guard in place;
;;  it is not a re-creation. Confirm with (coin.get-balance "stoa-xchain-gas").
;;
;;  NOTE: the stations held ~1,000 STOA each on 2026-12-10, i.e. ~10,000 across the
;;  fleet, not the intended 100,000 per chain. Raising the ceiling does not fund
;;  them; that is a separate transfer.
;; ===========================================================================

(stoa-ns.stoic-xchain.update-xchain-gas-account true)
(stoa-ns.stoic-xchain.update-xchain-gas-account false)
