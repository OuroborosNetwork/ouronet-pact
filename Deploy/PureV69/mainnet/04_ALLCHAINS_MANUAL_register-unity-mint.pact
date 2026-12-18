;; ===========================================================================
;;  *** MAINNET TRANSACTION -- StoaChain, networkId `stoa` ***
;;
;;  This is the REAL round. Target: StoaChain, networkId `stoa`.
;;  The mocknet counterpart lives in `../homunculus/` and is NOT this file.
;;
;;  The wallet refuses to submit a transaction carrying this line while
;;  Homunculus mode is active.
;; ===========================================================================

;; ---------------------------------------------------------------------------
;;  OURONET DEPLOY -- PureV69, file 04 of 06  ·  ALL TEN CHAINS
;;  *** HAND-AUTHORED ***
;;  Register `coin`'s mint authority on UNITY's CRITICAL inter-module chain.
;;  SIGN WITH: a Stoa master key (`GOV|STOA_MASTERS` is an `enforce-one` over
;;             seven master keysets, so ONE is enough). Sign it UNSCOPED.
;;
;;  AFTER 01-03, AND BEFORE 05. Every step of that order is forced by something,
;;  not chosen:
;;
;;    01  the two interfaces.  `coin` IMPLEMENTS `StoaChainIdsV1`, and an
;;        `implements` of a missing interface is FATAL AT LOAD -- 02 will not
;;        deploy without it.
;;    02  `coin` gains `UNITY|MINT` + `GOV|UNITY|GUARD`.  The guard registered
;;        below is `(create-capability-guard (UNITY|MINT))`, so it cannot be
;;        BUILT -- let alone registered -- until that capability exists.
;;    03  UNITY gains `XE_MintBlock`, and binds `coin` through a modref, which
;;        needs `coin` present at LOAD. Hence after 02, measured rather than
;;        assumed: binding an undeployed module gives `Cannot find module`.
;;    04  this file.
;;    05  the coinbase starts calling the mint. THE IRREVERSIBLE ONE.
;;
;;  *** THIS FILE MUST BE CONFIRMED ON ALL TEN CHAINS BEFORE 05 GOES ANYWHERE. ***
;;  `XE_MintBlock` opens with `(P|UEV_IMC-Critical)`, which is an `enforce`. A
;;  coinbase calling it with `coin`'s guard unregistered would ABORT -- every
;;  block, on every chain. Block production stops, and because a transaction
;;  needs a block, THIS FILE COULD NO LONGER BE SENT. The chain would be
;;  unrecoverable by any transaction. That is the 2026-11-09 outage repeated on
;;  purpose. One chain missed is one chain dead.
;;
;;  IT IS IDEMPOTENT AND SAFE TO RE-SEND. `P|A_AddCriticalIMP` returns
;;  "already registered" rather than erroring, and never grows the chain twice.
;;
;;  IT DOES NOT SEAL. `A_SealImp` latches the critical chain shut FOR EVER and
;;  is the LAST act of wiring -- run it only once a real block has been seen to
;;  mint. Sealing now would be irreversible with nothing yet proven, and the
;;  guard could never be corrected.
;;
;;  IT DOES NOT PRE-CREATE THE RECIPIENT ACCOUNTS, deliberately. Neither
;;  `stoa-foundation` nor the vault's `UVV|KONTO` has a UNITY account yet, and
;;  both are created by their first credit. That is safe because the guards the
;;  mint supplies are already the right ones -- `UVV|GUARD` is a `defconst`
;;  capability guard, and the foundation's is
;;  `(keyset-ref-guard "stoa-foundation-keyset")`, the same guard it holds on
;;  `coin`. Pre-creating them would add a NON-IDEMPOTENT step to this round
;;  (`create-account` fails if the account exists), a worse trade than the thing
;;  it protects against.
;;
;;  AFTERWARDS, VERIFY ON EVERY CHAIN -- /local, unsigned, free:
;;      (contains (coin.GOV|UNITY|GUARD) (stoa-ns.UNITY.P|UR_CriticalIMP))
;;        -> must be TRUE on ALL TEN before file 05 is sent anywhere
;;      (length (stoa-ns.UNITY.P|UR_CriticalIMP))     ;; expect 2, not 1
;;      (stoa-ns.UNITY.UR_CriticalImpSealed)          ;; expect false
;;      (stoa-ns.UNITY.UR_ChainIds)                   ;; the live modref read
;;  Entry 1 of the critical list stays UNITY's own SECURE guard (the default
;;  that keeps the surface gated before anything is registered); the second is
;;  the one added here. A chain still reporting 1 did not receive this step.
;;  Or run:  python3 REPL/tools/_unitylive.py --node <n> --network <net>
;; ---------------------------------------------------------------------------

;;THE DOT CALLS HERE ARE CORRECT AND ARE NOT A CANON VIOLATION. The in-module
;;rule -- "within a module code, there are no dot calls to another module" --
;;binds Pact that gets DEPLOYED, because a dot call inside a module inlines the
;;callee's dependency closure and pins its hash. This is a transaction: it is
;;not sitting in a module, nothing is compiled against it, and it pins nothing.
;;The owner's carve-out is explicit: "a tx that runs something on chain ... thats
;;something else entirely, its not sitting in a module, it simply calls a
;;function."
(stoa-ns.UNITY.P|A_AddCriticalIMP (coin.GOV|UNITY|GUARD))
