;;  stoic-xchainV4.pact
;;
;;  V4 of <stoa-ns.stoic-xchain>. Same module name as V1, V2 and V3, so deploying
;;  this file is a third in-place MODULE UPGRADE, governed by ns-admin-keyset.
;;  The earlier files are left on disk for reference.
;;
;;  ---------------------------------------------------------------------------
;;  WHAT CHANGED FROM V3  --  THE GAS-LIMIT CEILING, 850 -> 2,000,000
;;  ---------------------------------------------------------------------------
;;  WHY. StoaChain now subsidises EVERY Unity movement from this one station
;;  (owner, 2026-12-10: "anyone moving UNITY forever, doesnt need to worry about
;;  having stoa to pay the gas"). The 850 ceiling refuses nearly all of it.
;;  Measured:
;;
;;      simple transfer          595    passes at 850
;;      routed depart          1,159    REFUSED
;;      cross-chain depart     1,244    REFUSED
;;      continuation         425-686    passes
;;      bulk transfer         far more  REFUSED
;;
;;  So the station paid for the one Unity operation that barely needs a subsidy
;;  and refused every one that does. 2,000,000 is StoaChain's per-transaction gas
;;  limit, so this ceiling now reads "anything the chain will accept".
;;
;;  ---------------------------------------------------------------------------
;;  AND IT DOES NOT RAISE THE WORST-CASE DRAIN RATE. AT ALL.
;;  ---------------------------------------------------------------------------
;;  Worth reading before approving, because the instinct is that a 2,350x higher
;;  ceiling is a 2,350x bigger hole. It is not: the ceiling was never the binding
;;  constraint.
;;
;;  The station pays `gas-only` at the price floor, so the most it can be made to
;;  spend per block per chain is
;;
;;      block gas limit  x  floor price
;;
;;  and the BLOCK gas limit is 2,000,000 -- the same number as the per-transaction
;;  limit (stoa-chain: docker/entrypoint.sh:131, BLOCK_GAS_LIMIT default 2000000).
;;  An attacker filling a block with 850-gas transactions fits 2,352 of them; one
;;  filling it with 2,000,000-gas transactions fits one. SAME GAS, SAME COST.
;;
;;      2,000,000 gas x 0.000000012321 STOA  =  0.0246 STOA per block per chain
;;      x 10 chains x 2 blocks/min           =  ~710 STOA per DAY
;;
;;  -- and that figure is TOTAL, SUSTAINED, FLEET-WIDE BLOCK SATURATION, which
;;  also means no honest transaction gets in and somebody notices within minutes.
;;  At the intended 100,000 STOA per station that is ~141 days of it. The ceiling
;;  moves neither number.
;;
;;  NOTE THE STATION IS NOT YET FUNDED: it held 999.996 STOA on 2026-12-10, which
;;  is ~1.4 days at the bound above. The 100,000 has to actually go in.
;;
;;  ---------------------------------------------------------------------------
;;  WHAT THE CEILING *DOES* CONTROL, AND THE OPEN QUESTION
;;  ---------------------------------------------------------------------------
;;  It controls WHICH transactions are eligible, not how fast money leaves.
;;  `coin.gas-only` is `(require-capability (GAS))` -- it asserts the gas payer
;;  granted only GAS and inspects NOTHING about what the transaction does. So the
;;  station funds ANY transaction at the floor price under the ceiling, Unity or
;;  not, with no signature from anybody.
;;
;;  That is already true at 850, where it buys only trivial transactions. At
;;  2,000,000 it buys arbitrary ones -- including expensive Ouronet operations
;;  somebody would otherwise pay for. That is FREE-RIDING, not drain: the bound
;;  above still holds, but the station stops being a Unity subsidy and becomes a
;;  general one.
;;
;;  THE FIX IS PAYLOAD GATING, and the precedent is in the tree already:
;;  `ouronet-ns.DALOS`'s GAS_PAYER reads `(at "exec-code" (read-msg))` and admits
;;  only whitelisted code prefixes. The same shape here would admit
;;      "(stoa-ns.UNITY."   and   "(coin.C_"
;;  with a CARVE-OUT FOR CONTINUATIONS, which carry no `exec-code` at all and so
;;  cannot be inspected -- and which this station must keep paying, because
;;  funding the far leg of a cross-chain transfer is its original job.
;;
;;  DELIBERATELY NOT DONE IN V4. It is a policy decision with a real failure mode
;;  -- a prefix test slightly wrong refuses honest traffic, and the symptom is a
;;  station that looks broken -- it needs its own negative tests, and the drain
;;  bound above does not depend on it. V4 raises the ceiling so the subsidy works
;;  at all. The whitelist is V5, if the owner wants it.
;;
;;  ---------------------------------------------------------------------------
;;  WHY THE PREDICATE KEEPS ITS EXACT NAME  (do not rename it)
;;  ---------------------------------------------------------------------------
;;  The live account guards store a reference to
;;      (stoic-xchain, enforce-at-or-below-current-min-gas-price, [])
;;  Keeping the name byte-identical makes the module upgrade safe whether user
;;  guards resolve module references dynamically or pin the version they were
;;  created with. See the V3 header for the full argument.
;;
;;  ---------------------------------------------------------------------------
;;  THE CEILING CHANGE NEEDS THE ROTATION. A MODULE UPGRADE ALONE DOES NOTHING.
;;  ---------------------------------------------------------------------------
;;  `create-user-guard` FREEZES its arguments, and the limit is passed as one.
;;  The live guard reads, verbatim:
;;      {"fun": "util.gas-guards.enforce-below-or-at-gas-limit", "args": [{"int": 850}]}
;;  That value is baked into the stored closure and NO upgrade of this module can
;;  reach it. Only rotating the account onto a freshly-built guard can -- which is
;;  the V1 lesson below, in the other direction. Deploy, THEN rotate, then read
;;  the guard back: a silent no-op here looks exactly like success.
;;
;;  ---------------------------------------------------------------------------
;;  HISTORY
;;  ---------------------------------------------------------------------------
;;  V1  Froze the floor at account-creation time. `create-user-guard` strictly
;;      evaluates and FREEZES its arguments, so
;;      (enforce-below-or-at-gas-price <computed floor>) baked in the floor as of
;;      genesis -- 10,000 ANU -- and never moved. Both stations therefore shared
;;      the same dead 0.00000001 STOA ceiling. Proven on pact 5.4.1:
;;      proof-user-guard-freezes.repl (passes) and show-frozen.repl, which prints
;;      pact's own "FROZEN: guard captured 1 but live block-height is 500".
;;  V2  Replaced it with an ARGUMENT-LESS predicate that reads the floor live at
;;      enforcement time, and added update-xchain-gas-account so live accounts
;;      could be rotated in place rather than recreated.
;;  V3  Added a 10 ANU buffer above the live floor, because Chainweb's 95 s
;;      creation-time slop can straddle a 10,800 s tick boundary and a
;;      correctly-priced transaction would otherwise be refused ~1 in 700.
;;  V4  Raises the gas-LIMIT ceiling from 850 to 2,000,000, and NAMES it, so the
;;      next person to ask what the station will fund can find the answer.
;;
;;  ---------------------------------------------------------------------------
;;  DEPLOY / USE
;;  ---------------------------------------------------------------------------
;;   1. Deploy this file, signed with ns-admin-keyset -> upgrades the module.
;;   2. Rotate both live stations -- THIS is what changes the ceiling:
;;        (stoa-ns.stoic-xchain.update-xchain-gas-account true)   ; kadena-xchain-gas
;;        (stoa-ns.stoic-xchain.update-xchain-gas-account false)  ; stoa-xchain-gas
;;      ns-admin-keyset satisfies BOTH gates: GOVERNANCE here, and the account's
;;      existing enforce-or(ns-admin-keyset, ..) admin branch, which is what
;;      coin.rotate -> ROTATE -> UEV_Rotate -> CAP_Account enforces.
;;   3. READ THE GUARD BACK and confirm the int is 2000000:
;;        (at "guard" (coin.details "stoa-xchain-gas"))
;;   4. Confirm a cross-chain Unity depart (1,244 gas) now pays from the station.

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
