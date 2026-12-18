;; ===========================================================================================
;; O-UI-NINE -- the Orto Fungibles page: wallet entries, sleeping LPs, buttons, hibernation.
;; ===========================================================================================
;; OuronetUI entity 9. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0018 / _0009a_OrtoFungibleEntry / _0009a_OrtoFungibleEntryMapper /
;; _0009b_OrtoFungibleLPEntry / _0009b_OrtoFungibleSleepingLPMapper / _0019_OrtofungibleButton /
;; _0020_HibernatingNonceData -- seven reads, every argument list and key shape preserved.
;;
;; ------------------------------------------------------------------------------------------
;; WHY THIS MODULE IS SHAPED DIFFERENTLY FROM O-UI-EIGHT
;; ------------------------------------------------------------------------------------------
;; An orto-fungible entry carries `wallet-nonces`, which comes from DPOF::URH_AccountNonces --
;; and that is a `select`. `try` runs its body in READ-ONLY mode, where `select` is DISALLOWED,
;; so the whole-entry `try` that guards O-UI-EIGHT's list CANNOT be used here. This is the same
;; constraint that forced URH_GoldenStoaNonces out of O-UI-TWO's dashboard composer, and it is
;; ../RULES.md rule 5.
;;
;; The answer is not to give up the guard, it is to put the guard where the failure is.
;; A nonce `select` does not throw -- a token with no rows returns `[]`. What throws is the
;; VALUATION: an unpriceable pool, a token whose parent has no market. So the valuation is
;; split into its own function, the `try` wraps THAT, and the nonce read stays outside in
;; normal mode. One broken price degrades one row; its neighbours still render.
;;
;; The sleeping-LP list needs no `try` at all. Its failure mode is an LP with no sleeping
;; counterpart, and whether one exists is a plain `UR_Sleeping` read -- so the list CHECKS
;; first and emits a dead row, instead of calling a function it knows will refuse. A guard you
;; can evaluate beforehand beats a refusal you have to catch.
;;
;; ------------------------------------------------------------------------------------------
;; THE HEADER IS `URH_` AND UNCOMPOSABLE
;; ------------------------------------------------------------------------------------------
;; URC_0018 holds TWO cross-module `keys` scans (`DPOF|T|Properties`, `DPOF|T|Nonces`). Same
;; quarantine as O-UI-EIGHT: nothing here calls URH_01|Header, because `_conformance.py`
;; tolerates a cross-module scan only in a function with zero Pact callers, and because a scan
;; inside `try` is the read-only-mode failure above.
;; ===========================================================================================

(namespace "ouronet-ns")

(interface OUiNineV2
    @doc "Orto Fungibles page reads: per-token wallet entries with their nonce lists, sleeping \
        \ LP entries, the per-token button map, and hibernation release maths."

    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroValuation:object ())
    ;;{5.2}  Compute [UC]
    (defun UC_Price:string (input-price:decimal))
    ;;{5.3}  Read [UR/URC/URH]
    (defun URC_TokenValuation:object (account:string dpof-id:string))
    (defun URC_LpValuation:object (account:string swpair:string sleeping-id:string))
    ;;  CLIENT READS -- see the banner in the module body.
    (defun URH_01|Header:object (account:string))
    (defun URC_02|TokenEntry:object (account:string dpof-id:string))
    (defun URC_03|TokenList:[object] (account:string dpofs:[string]))
    (defun URCv_04|LpEntry:object (account:string swpair:string))
    (defun URC_05|SleepingLpList:[object] (account:string lp-ids:[string]))
    (defun URC_06|Buttons:object (account:string dpof:string selected-nonces:[integer]))
    (defun URC_07|HibernatingNonce:object (dpof:string nonce:integer))
    (defun URC_08|Wallet:object (account:string))
    (defun URC_09|SuppliesOnly:[object] (account:string dpofs:[string]))
)

(module O-UI-NINE GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiNineV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-NINE              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_NINE_ADMIN)))
    (defcap GOV|O_UI_NINE_ADMIN ()          (enforce-guard GOV|MD_O-UI-NINE))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV4} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroValuation:object ()
        @doc "What an unpriceable row degrades to. Every key the live valuation returns, so a \
            \ consumer indexing the merged entry cannot hit a key-not-found."
        {"t1"                       : "--"
        ,"wallet-supply"            : 0.0
        ,"dpof-supply"              : 0.0
        ,"wallet-worth-in-stoa"     : 0.0
        ,"wallet-worth-in-dollarz"  : "--"
        ,"token-worth-in-stoa"      : 0.0
        ,"token-worth-in-dollarz"   : "--"
        ,"entry-ok"                 : false}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_Price:string (input-price:decimal)
        @doc "Dollar/cent display form. Copied, not shared -- ../RULES.md rule 7."
        (if (< input-price 0.00001)
            "<0.001¢"
            (if (< input-price 1.00)
                (format "{}¢" [(floor (* input-price 100.0) 3)])
                (format "{}$" [(floor input-price 2)])
            )
        )
    )

    ;;{5.3}  Read [UR/URC/URH]
    (defun URC_TokenValuation:object (account:string dpof-id:string)
        @doc "The priceable half of a wallet row -- everything that can throw. Kept separate \
            \ so its caller can wrap it in `try` without dragging the nonce `select` into \
            \ read-only mode. Contains NO select and NO keys; that is the whole point."
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (dptf-id:string (ref-DPOF::URCv_Parent dpof-id))
                (wallet-supply:decimal (ref-DPOF::UR_AccountSupply dpof-id account))
            )
            (let
                (
                    (token-worth-in-dollarz:decimal
                        (ref-SWPI::URC_TokenDollarPrice dptf-id stoa-pid))
                )
                (let
                    (
                        (token-worth-in-stoa:decimal
                            (if (= token-worth-in-dollarz 0.0)
                                0.0
                                (ref-SWPI::URC_SingleWorthWSTOA dptf-id)
                            )
                        )
                    )
                    {"t1"                       : (ref-DPOF::UR_Name dpof-id)
                    ,"wallet-supply"            : wallet-supply
                    ,"dpof-supply"              : (ref-DPOF::UR_Supply dpof-id)
                    ,"wallet-worth-in-stoa"     : (floor (* wallet-supply token-worth-in-stoa) 12)
                    ,"wallet-worth-in-dollarz"  :
                        (UC_Price (* wallet-supply token-worth-in-dollarz))
                    ,"token-worth-in-stoa"      : token-worth-in-stoa
                    ,"token-worth-in-dollarz"   : (UC_Price token-worth-in-dollarz)
                    ,"entry-ok"                 : true}
                )
            )
        )
    )
    (defun URC_LpValuation:object (account:string swpair:string sleeping-id:string)
        @doc "The priceable half of a sleeping-LP row. Same contract as URC_TokenValuation -- \
            \ same keys, no select, safe under `try` -- but priced off the pool rather than \
            \ off the parent token's market."
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                ;;
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (wallet-supply:decimal (ref-DPOF::UR_AccountSupply sleeping-id account))
                (token-worth-in-stoa:decimal (at 1 (ref-SWPI::URC_PoolValue swpair)))
            )
            (let
                (
                    (token-worth-in-dollarz:decimal (* stoa-pid token-worth-in-stoa))
                )
                ;;`sleeping-id` IS A DPOF, AND THIS LINE READ IT AS A DPTF. A sleeping LP is an
                ;;ORTOFUNGIBLE -- it has no row in `DPTF|PropertiesTable` -- so `DPTF::UR_Name`
                ;;aborted the whole valuation with "No value found in table ... for key: Z|...".
                ;;Every other field here already used `ref-DPOF`; only the NAME was wrong, which
                ;;is why the row carried correct nonce data beside a zeroed everything-else.
                ;;
                ;;IT WAS INVISIBLE BECAUSE THE CALLER WRAPS THIS IN `try`. `URCv_04|LpEntry` has
                ;;`(try (UDC_ZeroValuation) (URC_LpValuation ...))`, whose fallback is a full
                ;;object rather than a `false`, so the abort degraded silently into a dead row:
                ;;`entry-ok false`, `t1 "--"`, supplies 0.0 -- indistinguishable from a pool that
                ;;genuinely has no sleeping counterpart. The UI rendered "No Existing Supply"
                ;;over a batch of 10,000 LP. Measured on mainnet 2026-10-10.
                {"t1"                       : (ref-DPOF::UR_Name sleeping-id)
                ,"wallet-supply"            : wallet-supply
                ,"dpof-supply"              : (ref-DPOF::UR_Supply sleeping-id)
                ,"wallet-worth-in-stoa"     : (floor (* wallet-supply token-worth-in-stoa) 12)
                ,"wallet-worth-in-dollarz"  : (UC_Price (* wallet-supply token-worth-in-dollarz))
                ,"token-worth-in-stoa"      : token-worth-in-stoa
                ,"token-worth-in-dollarz"   : (UC_Price token-worth-in-dollarz)
                ,"entry-ok"                 : true}
            )
        )
    )
    ;; ---------------------------------------------------------------------------------------
    ;; CLIENT READS -- everything below is called BY NAME from OuronetUI. The `NN|` designator
    ;; is the pin: argument list and key shape are a wire contract.
    ;; ---------------------------------------------------------------------------------------
    (defun URH_01|Header:object (account:string)
        @doc "Page header. HEAVY and UNCOMPOSABLE -- holds two cross-module `keys` scans; see \
            \ the module header. \
            \ \
            \ Replaces DPL-UR::URC_0018_OrtofungibleHeader, key-for-key."
        (let ((ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF))
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    ;;
                    (held-of:[string] (ref-DPOF::URH_HeldOrtoFungibles account))
                    (mngd-of:[string] (ref-DPOF::URH_OwnedOrtoFungibles account))
                )
                {"total-orto-fungible-number"       : (ref-DPOF::URH_PropertiesCount)
                ,"total-orto-fungible-nonces"       : (ref-DPOF::URH_NoncesCount)
                ,"held-of"                          : held-of
                ,"held-of-number"                   : (length held-of)
                ,"mngd-of"                          : mngd-of
                ,"mngd-of-number"                   : (length mngd-of)}
            )
        
        ))
    (defun URC_02|TokenEntry:object (account:string dpof-id:string)
        @doc "One wallet row: the nonce list, read in normal mode, merged over a valuation \
            \ that is allowed to fail. \
            \ \
            \ Replaces DPL-UR::URC_0009a_OrtoFungibleEntry, key-for-key, plus `entry-ok`."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (wallet-nonces:[integer] (ref-DPOF::URH_AccountNonces account dpof-id))
            )
            (+  {"t2"               : dpof-id
                ,"wallet-nonces"    : wallet-nonces
                ,"wallet-nonces-no" : (length wallet-nonces)}
                (try (UDC_ZeroValuation) (URC_TokenValuation account dpof-id))
            )
        )
    )
    (defun URC_03|TokenList:[object] (account:string dpofs:[string])
        @doc "URC_02|TokenEntry across a list. Degradation is per-row and lives inside the \
            \ entry, not here, because the nonce `select` cannot be wrapped. \
            \ \
            \ Replaces DPL-UR::URC_0009a_OrtoFungibleEntryMapper."
        (map (lambda (dpof:string) (URC_02|TokenEntry account dpof)) dpofs)
    )
    (defun URCv_04|LpEntry:object (account:string swpair:string)
        @doc "One sleeping-LP row. \
            \ \
            \ `v`, NOT `URC_`: a pool with no sleeping counterpart has no row, and returning \
            \ the native LP instead would show a user a balance that is not theirs. The list \
            \ below never provokes this refusal -- it checks first -- so the enforce exists \
            \ for the direct caller. \
            \ \
            \ Replaces DPL-UR::URCv_0009b_OrtoFungibleLPEntry, key-for-key, plus `entry-ok`."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                ;;
                (sleeping-id:string (ref-DPTF::UR_Sleeping (ref-SWP::UR_TokenLP swpair)))
            )
            (enforce
                (!= (ref-U|CT::CT_BAR) sleeping-id)
                "Sleeping LP must be defined for this usage")
            (let
                (
                    (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                    ;;
                    (wallet-nonces:[integer] (ref-DPOF::URH_AccountNonces account sleeping-id))
                )
                (+  {"t2"               : sleeping-id
                    ,"wallet-nonces"    : wallet-nonces
                    ,"wallet-nonces-no" : (length wallet-nonces)}
                    (try (UDC_ZeroValuation) (URC_LpValuation account swpair sleeping-id))
                )
            )
        )
    )
    (defun URC_05|SleepingLpList:[object] (account:string lp-ids:[string])
        @doc "Sleeping-LP rows for a list of LP token ids. \
            \ \
            \ DPL-UR's mapper called the entry unconditionally, so ONE pool without a sleeping \
            \ counterpart made the entry REFUSE and emptied the whole list. Here the presence \
            \ of the counterpart is checked first -- it is a plain read -- and an absent one \
            \ yields a dead row while its neighbours render. \
            \ \
            \ Replaces DPL-UR::URC_0009b_OrtoFungibleSleepingLPMapper."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV5} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
            )
            (map
                (lambda (lp-id:string)
                    (if (= (ref-U|CT::CT_BAR) (ref-DPTF::UR_Sleeping lp-id))
                        (+ {"t2" : (ref-U|CT::CT_BAR), "wallet-nonces" : [], "wallet-nonces-no" : 0}
                           (UDC_ZeroValuation))
                        (URCv_04|LpEntry account (ref-SWP::UR_GetLpSwpair lp-id))
                    )
                )
                lp-ids
            )
        )
    )
    (defun URC_06|Buttons:object (account:string dpof:string selected-nonces:[integer])
        @doc "Which nonce actions the chain will accept, given the account, the token and the \
            \ nonces the user has ticked. Every flag is a function of the SELECTION as well as \
            \ the token, which is why this takes a nonce list and the true-fungible twin does \
            \ not. \
            \ \
            \ Replaces DPL-UR::URC_0019_OrtofungibleButton, key-for-key."
        (let
            (
                (ref-DALOS:module{OuronetDalosV4} DALOS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                (ref-VST:module{VestingV5} VST)
                ;;
                (iz-smart:bool (ref-DALOS::UR_AccountType account))
                (iz-owner-ats:bool (= (ref-DPOF::UR_Konto dpof) (ref-DALOS::GOV|ATS|SC_NAME)))
                (iz-owner:bool (= account (ref-DPOF::UR_Konto dpof)))
                (has-addq:bool (ref-DPOF::UR_R-AddQuantity dpof account))
                (has-create:bool (ref-DPOF::UR_R-Create dpof account))
                (has-burn:bool (ref-DPOF::UR_R-Burn dpof account))
                (has-segmentation:bool (ref-DPOF::UR_Segmentation dpof))
                (can-wipe:bool (ref-DPOF::UR_CanWipe dpof))
                ;;
                (l:integer (length selected-nonces))
                (first-two:string (take 2 dpof))
                (iz-rbt:bool (ref-DPOF::URC_IzRBT dpof))
            )
            (let
                (
                    (iz-empty:bool (= l 0))
                    (iz-single:bool (= l 1))
                    (iz-vested:bool (= first-two "V|"))
                    (iz-sleeping:bool (= first-two "Z|"))
                    (iz-hibernated:bool (= first-two "H|"))
                )
                (let
                    (
                        (cull-amount:decimal
                            (if (and iz-single (or iz-vested iz-sleeping))
                                (at 0 (ref-VST::URC_CullMetaDataAmountWithObject
                                          dpof (at 0 selected-nonces)))
                                0.0
                            )
                        )
                        (nonce-supply:decimal
                            (if iz-single
                                (ref-DPOF::UR_NonceSupply dpof (at 0 selected-nonces))
                                -1.0
                            )
                        )
                        (redeem-and-revert:bool
                            (fold (and) true
                                [iz-single (not iz-smart) iz-owner-ats iz-rbt]))
                    )
                    {"add-quantity" : (fold (and) true [iz-single has-addq])
                    ,"mint"         : (fold (and) true [iz-empty has-addq has-create])
                    ,"burn"         : (fold (and) true [iz-single has-burn])
                    ,"wipe"         : (fold (and) true [iz-empty can-wipe iz-owner])
                    ,"unvest"       : (fold (and) true
                                        [iz-single iz-vested (not iz-smart) (> cull-amount 0.0)])
                    ,"unsleep"      : (fold (and) true
                                        [iz-single iz-sleeping (not iz-smart)
                                         (= cull-amount nonce-supply)])
                    ;;`not iz-single`, NOT `not iz-empty`. Merging one nonce is refused on chain
                    ;;-- `VST|C>MERGE` calls `UEV_NoncesForMerging`, which enforces `>= 2` -- so
                    ;;`not iz-empty` enabled a button for an operation that cannot succeed. The
                    ;;user reached the modal, the INFO preview quoted a price and printed
                    ;;"Succesfully merged ... Nonces [1]", and only the signed transaction would
                    ;;have failed. Reported 2026-10-10; measured: the real path returns
                    ;;"Merging requires at least 2 nonces" while the preview returns success.
                    ;;
                    ;;`slumber` ONE LINE BELOW IS THE PROOF THIS WAS A SLIP, not a reading of the
                    ;;rule: it is the hibernating twin, it calls the SAME `UEV_NoncesForMerging`
                    ;;via `VST|C>SLUMBER`, and it already said `not iz-single`. Two buttons over
                    ;;one guard disagreed about that guard's precondition.
                    ,"merge"        : (fold (and) true [(not iz-single) iz-sleeping])
                    ,"awake"        : (fold (and) true [iz-single iz-hibernated])
                    ,"slumber"      : (fold (and) true [(not iz-single) iz-hibernated])
                    ,"redeem"       : redeem-and-revert
                    ,"revert"       : redeem-and-revert
                    ,"transmit"     : (fold (and) true [(not iz-empty) has-segmentation])
                    ,"transfer"     : (not iz-empty)
                    ;;ANY SELECTION, ANY LEG. `CC_StakeOrtoFungible` accepts a native, sleeping
                    ;;or hibernating dpof alike -- staking is not restricted to a leg kind, only
                    ;;to holding the nonce at all, which `selected-nonces` already proves by
                    ;;construction (ticked from the wallet's own holdings). Mirrors `transfer`,
                    ;;the other operation with no leg-kind precondition. Added 2026-10-11 so the
                    ;;sleeping-LP nonce view's Stake button is chain-gated like every button
                    ;;beside it, rather than locally assumed enabled.
                    ,"stake"        : (not iz-empty)
                    }
                )
            )
        )
    )
    (defun URC_07|HibernatingNonce:object (dpof:string nonce:integer)
        @doc "What it costs to wake a hibernating nonce NOW. The fee decays linearly from 800 \
            \ promille at mint to zero at the release date; past release it is zero. \
            \ \
            \ Replaces DPL-UR::URC_0020_HibernatingNonceData, key-for-key."
        (let
            (
                (ref-U|ATS:module{UtilityAtsV3} U|ATS)
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (precision:integer (ref-DPOF::UR_Decimals dpof))
                (nonce-supply:decimal (ref-DPOF::UR_NonceSupply dpof nonce))
                (meta-data-chain:[object] (ref-DPOF::UR_NonceMetaData dpof nonce))
            )
            (let
                (
                    (mint-time:time (at "mint-time" (at 0 meta-data-chain)))
                    (release-time:time (at "release-date" (at 0 meta-data-chain)))
                )
                (let
                    (
                        (hibernating-period:decimal (diff-time release-time mint-time))
                        (elapsed-time:decimal
                            (diff-time (at "block-time" (chain-data)) mint-time))
                    )
                    (let
                        (
                            (hibernating-fee-promile:decimal
                                (if (>= elapsed-time hibernating-period)
                                    0.0
                                    (floor
                                        (- 800.0
                                           (* 800.0 (/ elapsed-time hibernating-period)))
                                        4)
                                )
                            )
                        )
                        (let
                            (
                                (remainder:decimal
                                    (if (= hibernating-fee-promile 0.0)
                                        nonce-supply
                                        (at 0 (ref-U|ATS::UC_PromilleSplit
                                                  hibernating-fee-promile
                                                  nonce-supply precision))
                                    )
                                )
                            )
                            {"dptf-id"                  : (ref-DPOF::UR_Hibernation dpof)
                            ,"nonce-supply"             : nonce-supply
                            ,"mint-time"                : mint-time
                            ,"release-time"             : release-time
                            ,"hibernating-fee-promile"  : hibernating-fee-promile
                            ,"remainder"                : remainder
                            ,"hibernating-fee"          : (- nonce-supply remainder)}
                        )
                    )
                )
            )
        )
    )
    (defun URC_08|Wallet:object (account:string)
        @doc "THE ONE READ FOR THE PAGE. Held and managed token lists, their counts, and a \
            \ fully-populated row -- nonces included -- for every held token. \
            \ \
            \ It does NOT carry the two `total-*` counts. Those are the only fields in the \
            \ header needing a cross-module `keys` scan, and composing a scan makes the \
            \ composer both undegradable and non-conformant. Fetch them from URH_01|Header \
            \ when they are wanted."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
                ;;
                (held-of:[string] (ref-DPOF::URH_HeldOrtoFungibles account))
                (mngd-of:[string] (ref-DPOF::URH_OwnedOrtoFungibles account))
            )
            {"held-of"          : held-of
            ,"held-of-number"   : (length held-of)
            ,"mngd-of"          : mngd-of
            ,"mngd-of-number"   : (length mngd-of)
            ,"entries"          : (URC_03|TokenList account held-of)
            ,"list-ok"          : true}
        )
    )
    (defun URC_09|SuppliesOnly:[object] (account:string dpofs:[string])
        @doc "O-UI-EIGHT's URC_09|SuppliesOnly for orto-fungibles: name, id, both supplies and \
            \ the nonce list, with the four worth fields blank and `priced` false. \
            \ \
            \ This module already splits the valuation out and wraps it in `try`, which handles \
            \ an unpriceable TOKEN -- but not an unavailable pricing ENGINE. A missing table \
            \ raises an error that passes straight through `try`, so when SWPT|PathCache did \
            \ not exist the whole page went blank despite the split. The only defence against \
            \ that is a read that never asks for a price, which is this one."
        (let
            (
                (ref-DPOF:module{DemiourgosPactOrtoFungibleV4} DPOF)
            )
            (map
                (lambda (dpof:string)
                    (let
                        (
                            (wallet-nonces:[integer] (ref-DPOF::URH_AccountNonces account dpof))
                        )
                        {"t1"                       : (ref-DPOF::UR_Name dpof)
                        ,"t2"                       : dpof
                        ,"wallet-supply"            : (ref-DPOF::UR_AccountSupply dpof account)
                        ,"dpof-supply"              : (ref-DPOF::UR_Supply dpof)
                        ,"wallet-nonces"            : wallet-nonces
                        ,"wallet-nonces-no"         : (length wallet-nonces)
                        ,"wallet-worth-in-stoa"     : 0.0
                        ,"wallet-worth-in-dollarz"  : "--"
                        ,"token-worth-in-stoa"      : 0.0
                        ,"token-worth-in-dollarz"   : "--"
                        ,"entry-ok"                 : true
                        ,"priced"                   : false}
                    )
                )
                dpofs
            )
        )
    )
)
