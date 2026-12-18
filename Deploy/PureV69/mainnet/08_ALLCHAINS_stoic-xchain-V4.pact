;; ===========================================================================
;;  *** MAINNET TRANSACTION -- StoaChain, networkId `stoa` ***
;;
;;  This is the REAL round. Target: StoaChain, networkId `stoa`.
;;  The mocknet counterpart is mirrored into `../homunculus/` by
;;  `_coindeploy.py --mock` and is NOT this file.
;;
;;  OURONET DEPLOY -- PureV69, file 08 of 09  ·  ALL TEN CHAINS
;;  stoa-ns.stoic-xchain V4 -- THE GAS-STATION CEILING, 850 -> 2,000,000
;; ===========================================================================
;;
;;  WHAT IT DOES. Upgrades `stoa-ns.stoic-xchain` in place (same module name,
;;  governed by ns-admin-keyset) so that `UDC_XChainGasGuard` builds the station
;;  guard with a 2,000,000 gas-limit ceiling instead of 850.
;;
;;  *** DEPLOYING THIS CHANGES NOTHING ON ITS OWN. *** `create-user-guard` FREEZES
;;  its arguments: the ceiling is baked into each station's STORED guard closure,
;;  which reads verbatim
;;      {"fun": "util.gas-guards.enforce-below-or-at-gas-limit", "args": [{"int": 850}]}
;;  No module upgrade can reach that number. The ROTATION in the next file is what
;;  applies it -- and that is the same lesson this module already learned once, as
;;  V1, in the other direction.
;;
;;  WHY 2,000,000, AND WHY IT IS NOT A 2,350x BIGGER HOLE. The station pays
;;  `gas-only` at the price floor, so the most it can be made to spend per block
;;  per chain is (block gas limit x floor price) -- and StoaChain's BLOCK gas limit
;;  is also 2,000,000. Filling a block with 850-gas transactions fits 2,352 of
;;  them; filling it with 2,000,000-gas transactions fits one. Same gas, same cost,
;;  ~710 STOA/day under total fleet-wide saturation either way. The ceiling decides
;;  WHICH transactions are eligible, not how fast the money leaves. The full
;;  argument, and the free-riding question it leaves open, is in the module header.
;;
;;  MEASURED, which is why 850 had to move: cross-chain depart 1,244 gas, routed
;;  depart 1,159, bulk far more. At 850 the station funded a simple transfer (595)
;;  and refused every Unity movement that actually needs subsidising.
;;
;;  ALL TEN CHAINS -- a station exists on each, and all ten read 850 on 2026-12-10.
;;
;;  ---------------------------------------------------------------------------
;;  *** SEND THIS AFTER FILE 05. IT IS A DOT-PIN. ***
;;  ---------------------------------------------------------------------------
;;  `stoic-xchain` dot-calls `coin`, so its dependency closure PINS COIN'S HASH --
;;  and this round upgrades `coin` twice, in file 02 and in file 05. Deploy this
;;  before 05 and it is pinned to the INTERMEDIATE coin; 05 then supersedes that
;;  hash and the ROTATION aborts with `hash not blessed`, which reads like a
;;  permissions problem and is not one. Same rule as file 06, same reason.
;;
;;  WHAT IS SAFE THROUGHOUT, and it matters that it is: the station's HOT path --
;;  `enforce-at-or-below-current-min-gas-price`, reached through the guard
;;  PERSISTED on the account -- dot-calls only `coin.UC_MinimumGasPriceANU`, which
;;  is `chain-data` plus four defconsts with NO table read, so there is nothing to
;;  abort. And a persisted `create-user-guard` serialises as a FUNCTION NAME, not
;;  a hash, so it resolves against whatever coin is current. THE STATIONS KEEP
;;  PAYING GAS FOR THE WHOLE ROUND. Only the two ADMIN functions touch coin's
;;  tables -- `create-xchain-gas-account` and `update-xchain-gas-account` -- and
;;  the next file is one of them.
;; ===========================================================================

(namespace "stoa-ns")

(module stoic-xchain GOVERNANCE
    ;;
    @doc "V4 - Module for initializing and MAINTAINING the <kadena-xchain-gas> and \
        \ <stoa-xchain-gas> Accounts needed to autonomously pay crosschain-transactions. \
        \ The gas-price ceiling is read live at enforcement time and carries a small \
        \ buffer above the protocol minimum, so a transaction priced at its own \
        \ creation-time floor is never rejected for having crossed a tick boundary."

    (use coin)
    (use util.guards)
    (use util.gas-guards)

    ;; -- Constants --
    ;; ANU permitted ABOVE the live protocol minimum. 1 is provably sufficient
    ;; (the 95 s creation-time slop cannot span more than one 10,800 s tick);
    ;; 10 gives an order of magnitude of margin at ~0.09% of today's floor.
    (defconst GAS-PRICE-BUFFER-ANU                  10)
    ;; The gas-LIMIT ceiling the station will fund. 2,000,000 is StoaChain's
    ;; per-transaction gas limit, so this reads "anything the chain accepts".
    ;; NAMED rather than inlined because the literal it replaces was passed as a
    ;; FROZEN argument into a stored user guard, where nothing could see it and
    ;; no module upgrade could reach it. See the header.
    (defconst GAS-LIMIT-CEILING                     2000000)

    ; -- Define the private/admin-only capability ---
    (defcap GOVERNANCE ()
        @doc "This is the Key Governing this module"
        (enforce-guard (keyset-ref-guard "ns-admin-keyset"))
    )

    ; -- Account name helper (single source of truth for both entrypoints) --
    (defun UC_XChainGasAccountName:string (kadena-or-stoa:bool)
        @doc "Legacy Kadena name when true, StoaChain name when false"
        (if kadena-or-stoa
            "kadena-xchain-gas"
            "stoa-xchain-gas"
        )
    )

    ; -- The live-floor price predicate --
    ; !! THE NAME OF THIS FUNCTION IS LOAD-BEARING. The already-created account
    ; !! guards reference it by name. See the header before touching it.
    (defun enforce-at-or-below-current-min-gas-price:bool ()
        @doc "Enforces the transaction gas price is at or below the CURRENT protocol \
            \ minimum plus GAS-PRICE-BUFFER-ANU. Takes NO argument on purpose: \
            \ coin.UC_MinimumGasPriceANU is read live in this body on every enforcement, \
            \ so the ceiling rises with the floor instead of freezing at guard-creation \
            \ time the way the V1 one did. The buffer absorbs the case where a tick \
            \ boundary falls between a transaction's creationTime and the block that \
            \ mines it."
        (let
            (
                (tx-gas-price-anu:decimal   (* (chain-gas-price) 1000000000000.0))
                (ceiling-anu:integer        (+ (coin.UC_MinimumGasPriceANU) GAS-PRICE-BUFFER-ANU))
            )
            (enforce
                (<= tx-gas-price-anu (dec ceiling-anu))
                (format "Gas Price {} ANU must be smaller than or equal to the current protocol minimum plus the {} ANU buffer, i.e. {} ANU"
                    [tx-gas-price-anu GAS-PRICE-BUFFER-ANU ceiling-anu])
            )
        )
    )

    ; -- The full gas-station guard, shared by create + update --
    ; Structurally identical to V1-V3: admin OR (gas-only AND price AND
    ; limit<=GAS-LIMIT-CEILING). Only the price sub-guard has ever changed, and it is the same
    ; guard for BOTH accounts -- there is no kadena/stoa branch, because the two
    ; V1 branches froze to the same 10,000 ANU value anyway.
    (defun UDC_XChainGasGuard:guard ()
        @doc "Builds the final gas-station guard: enforce-or(ns-admin, gas-restrictions)"
        (let
            (
                (gas-restriction-guard:guard
                    (create-user-guard
                        (util.gas-guards.enforce-guard-all
                            [
                                (create-user-guard (coin.gas-only))
                                (create-user-guard (enforce-at-or-below-current-min-gas-price))
                                (create-user-guard (util.gas-guards.enforce-below-or-at-gas-limit GAS-LIMIT-CEILING))
                            ]
                        )
                    )
                )
            )
            (create-user-guard
                (util.guards.enforce-or
                    (keyset-ref-guard "ns-admin-keyset")
                    gas-restriction-guard
                )
            )
        )
    )

    ; -- Create the xchain gas account (admin-only) --
    ; Signature deliberately unchanged from V1 so the module upgrade stays
    ; call-compatible. Not needed for the already-live accounts; use
    ; update-xchain-gas-account for those.
    (defun create-xchain-gas-account:string (kadena-or-stoa:bool)
        @doc "Creates the CrossChain Gas Paying Account, either in the legacy name of \
            \ <kadena-xchain-gas> or in the new StoaChain name, now being <stoa-xchain-gas>, \
            \ carrying the V4 live-floor guard."
        (with-capability (GOVERNANCE)
            (let
                (
                    (account-name:string (UC_XChainGasAccountName kadena-or-stoa))
                )
                (coin.C_CreateAccount account-name (UDC_XChainGasGuard))
                (format "Account <{}> succesfully created with live-floor guard" [account-name])
            )
        )
    )

    ; -- Upgrade an EXISTING account guard, in place (admin-only) --
    (defun update-xchain-gas-account:string (kadena-or-stoa:bool)
        @doc "Rotates an already-live CrossChain Gas Paying Account onto the current \
            \ live-floor guard, in place. The account keeps its name and its balance. \
            \ Sign with ns-admin-keyset: it satisfies GOVERNANCE here and the admin branch \
            \ of the existing account guard, which is what coin.rotate -> ROTATE -> \
            \ UEV_Rotate -> CAP_Account enforces."
        (with-capability (GOVERNANCE)
            (let
                (
                    (account-name:string (UC_XChainGasAccountName kadena-or-stoa))
                )
                (coin.C_RotateAccount account-name (UDC_XChainGasGuard))
                (format "Account <{}> succesfully rotated onto the live-floor guard" [account-name])
            )
        )
    )
    ;;
)
