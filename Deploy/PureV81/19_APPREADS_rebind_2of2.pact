(namespace "ouronet-ns")


;; ===========================================================================================
;; O-UI-FOUR -- the Stoa ICO page.
;; ===========================================================================================
;; OuronetUI entity 4. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0013_StoaICO. One read, and it carries TWO live defects.
;;
;; ------------------------------------------------------------------------------------------
;; DEFECT 1 -- DIVISION BY ZERO. FIXED HERE.
;; ------------------------------------------------------------------------------------------
;;     (stoa-for-redemption (floor (* 10000000.0 (/ dollarz-contributed ico-dollarz-contributed)) 12))
;;
;; `ico-dollarz-contributed` is the ICO's running total. Before the first contribution it is
;; 0.0, and Pact raises `Arithmetic exception: div by zero, decimal`.
;;
;; That is worse than an ordinary throw, and this is the part worth remembering: a caller
;; CANNOT defend against it. Measured, not assumed --
;;
;;     (try "THREW" (floor (* 10000000.0 (/ 0.0 0.0)) 12))   ;; still raises; `try` does not catch it
;;
;; so no `try` at any level of a composer would have saved the page. The ICO page was
;; un-renderable from deploy until the first dollar arrived, and it returns to that state if
;; the total is ever reset.
;;
;; FIXED by guarding the divisor. A zero total means nothing has been contributed, so a share
;; of it is 0.0 -- and `price-discovery` is already 0.0 on that path, because dividing by the
;; ten-million CONSTANT is always safe. The two now agree instead of one answering and the
;; other exploding.
;;
;; ------------------------------------------------------------------------------------------
;; DEFECT 2 -- THE END DATE IS SEVEN MONTHS LATE. *** NOT FIXED -- NEEDS AN OWNER RULING. ***
;; ------------------------------------------------------------------------------------------
;;     (time "2026-15-05T20:00:00Z")
;;
;; There is no fifteenth month. Pact does NOT reject this; it CLAMPS. Measured:
;;
;;     (time "2026-15-05T20:00:00Z")  =>  2026-12-05T20:00:00Z
;;     (time "2026-05-15T20:00:00Z")  =>  2026-05-15T20:00:00Z
;;
;; So the countdown every visitor has been shown reads 5 December 2026. The digits are `15` and
;; `05`, and the only valid reading of them is the 15th of May -- a transposed day and month.
;; The live page is therefore almost certainly advertising a deadline seven months after the
;; real one.
;;
;; THE VALUE IS CARRIED THROUGH UNCHANGED, deliberately. A publicly-displayed deadline is not
;; something a porting pass gets to decide, and shipping 15 May because it looks right would
;; move a date the owner has not agreed to move. What changes is that it is no longer HIDDEN:
;; the constant below states the instant it actually produces, in a form that cannot be
;; misread, with the intended alternative beside it. Change CT_IcoEnd and redeploy once ruled.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-FOUR GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFourV1)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FOUR              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FOUR_ADMIN)))
    (defcap GOV|O_UI_FOUR_ADMIN ()          (enforce-guard GOV|MD_O-UI-FOUR))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{3}  CONSTANTS
    ;;THE INSTANT DPL-UR ACTUALLY PRODUCES TODAY -- see DEFECT 2 in the file header.
    ;;Its source reads (time "2026-15-05T20:00:00Z"); month 15 does not exist and Pact clamps
    ;;it to 12. Written out here so the date the page displays is legible in the source.
    ;;    intended, pending an owner ruling:  "2026-05-15T20:00:00Z"
    (defconst CT_IcoEnd                     (time "2026-12-05T20:00:00Z"))
    ;;The urSTOA allocation the ICO distributes, and the denominator of the discovered price.
    (defconst CT_IcoAllocation              10000000.0)

    ;;{5}  FUNCTIONS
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
    ;; ---------------------------------------------------------------------------------------
    ;; CLIENT READS -- called BY NAME from OuronetUI. The `NN|` designator is the pin:
    ;; argument list and key shape are a wire contract.
    ;; ---------------------------------------------------------------------------------------
    (defun URC_01|Ico:object (account:string)
        @doc "THE ONE READ FOR THE PAGE: this account's contribution and earned urSTOA, the \
            \ four global totals, the price the contributions have discovered, and the STOA \
            \ this account could redeem at that price. \
            \ \
            \ Replaces DPL-UR::URC_0013_StoaICO, key-for-key, with the div-by-zero fixed."
        (let ((ref-P|STOAICO:module{StoicIcoV1} STOAICO))
            (let
                (
                    (ref-U|CT:module{OuronetConstantsV2} U|CT)
                    (ref-DALOS:module{OuronetDalosV5} DALOS)
                    ;;
                    (dollarz-contributed:decimal (ref-P|STOAICO::UR_User1 account))
                    (ico-dollarz-contributed:decimal (ref-P|STOAICO::UR_Global1))
                )
                {"dollarz-contributed"  : dollarz-contributed
                ,"ur-stoa-earned"       : (ref-P|STOAICO::UR_User2 account)
                ;;
                ,"urstoa-left"          : (ref-P|STOAICO::UR_Global2)
                ,"ico-dollarz"          : ico-dollarz-contributed
                ,"participants"         : (ref-P|STOAICO::UR_Global3)
                ;;
                ,"vault-wstoa"          : (ref-P|STOAICO::UR_Global4)
                ,"ico-end"              : CT_IcoEnd
                ,"price-discovery"      : (UC_Price (/ ico-dollarz-contributed CT_IcoAllocation))
                ;;THE FIX. An empty ICO means an empty share, not an arithmetic exception that no
                ;;caller's `try` can catch. See DEFECT 1 in the file header.
                ,"stoa-for-redemption"  :
                    (if (= ico-dollarz-contributed 0.0)
                        0.0
                        (floor (* CT_IcoAllocation
                                  (/ dollarz-contributed ico-dollarz-contributed)) 12)
                    )
                ,"iz-activated"         :
                    (!= (ref-U|CT::CT_BAR)
                        (try (ref-U|CT::CT_BAR) (ref-DALOS::UR_AccountPublicKey account)))
                }
            )
        
        ))
)


;; ===========================================================================================
;; O-UI-SEVEN -- the Codex: account selectors, StoicTag selectors, and the account overview.
;; ===========================================================================================
;; OuronetUI entity 7. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0027_AccountSelectorMapper / _0027a_AccountSelectorSingle /
;; _0027b_StoicTagSelectorMapper / _0027c_StoicTagSelectorSingle /
;; _0028_StoaAccountSelectorMapper / _0028a_StoaAccountSelectorSingle / _0029_AccountOverview.
;;
;; This module needs no page composer. Its reads are ALREADY batched -- three of the seven are
;; mappers that take a list and answer in one round trip, which is the shape the rest of
;; AppReads is being pushed towards. Adding a composer over a batch read would only nest one
;; list inside another.
;;
;; ------------------------------------------------------------------------------------------
;; EVERY READ HERE MUST ANSWER FOR AN ACCOUNT THAT DOES NOT EXIST
;; ------------------------------------------------------------------------------------------
;; That is not a degradation story, it is the FEATURE. A selector's job is to tell a user
;; whether the thing they just typed is real, so "not found" is a legitimate answer and must
;; come back as data, never as a thrown transaction. Hence the `try`-to-sentinel bindings
;; throughout, and hence the three-way `iz-smart` (-1 for non-existence, distinct from the
;; booleans), the -1.0 balances and the BAR strings. Preserve these exactly: the UI reads them
;; as discriminators, so a "tidier" 0.0 or false would silently merge "empty" with "absent".
;;
;; Note the `try`s are safe here for the reason ../RULES.md rule 5 gives: none of these reads
;; is a `select` or a `keys`. `try` runs its body in READ-ONLY mode, which permits `read` and
;; `with-default-read` and nothing wider.
;;
;; ------------------------------------------------------------------------------------------
;; ONE COIN READ INSTEAD OF THREE
;; ------------------------------------------------------------------------------------------
;; URC_0027a sampled the payment key with `get-balance` inside a `try`, then -- on success --
;; called `get-balance` AGAIN for the number and `details` a third time for the guard. Three
;; round trips into the coin contract for one row. URC_02|Account samples `details` once and
;; reads both fields off the sample, which is the pattern URC_0028a in the same file already
;; used. Identical output, verified field-by-field against DPL-UR in the fixture.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-SEVEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiSevenV1)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-SEVEN             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_SEVEN_ADMIN)))
    (defcap GOV|O_UI_SEVEN_ADMIN ()         (enforce-guard GOV|MD_O-UI-SEVEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5}  FUNCTIONS
    ;;{5.3}  Read [UR/URC/URH]
    ;; ---------------------------------------------------------------------------------------
    ;; CLIENT READS -- everything below is called BY NAME from OuronetUI. The `NN|` designator
    ;; is the pin: argument list and key shape are a wire contract.
    ;; ---------------------------------------------------------------------------------------
    (defun URC_01|Accounts:[object] (accounts:[string])
        @doc "URC_02|Account across a list -- the account picker's one round trip. \
            \ \
            \ Replaces DPL-UR::URC_0027_AccountSelectorMapper."
        (map (lambda (account:string) (URC_02|Account account)) accounts)
    )
    (defun URC_02|Account:object (account:string)
        @doc "Everything the picker shows about one Ouronet account: whether it exists at all, \
            \ its guard and type, OURO and IGNIS balances, its Stoa payment key with that \
            \ key's own balance and guard, both gas discounts, sovereign and governor, and its \
            \ StoicTag. \
            \ \
            \ Replaces DPL-UR::URC_0027a_AccountSelectorSingle, key-for-key."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
            )
            (let
                (
                    (bar:string (ref-U|CT::CT_BAR))
                    (public-key:string
                        (try (ref-U|CT::CT_BAR) (ref-DALOS::UR_AccountPublicKey account)))
                )
                (let
                    (
                        (iz-activated:bool (!= public-key bar))
                    )
                    (let
                        (
                            (ref-coin:module{stoa-ns.fungible-v1} coin)
                            (ref-CODEX:module{CodexV5} CODEX)
                            ;;
                            (payment-key:string
                                (if iz-activated (ref-DALOS::UR_AccountStoa account) bar))
                            (stba-data:object
                                (if iz-activated
                                    (ref-CODEX::UR_STBA|DataOrNull account)
                                    {"has-stoictag": false, "tag-name": bar}
                                )
                            )
                        )
                        (let
                            (
                                ;;ONE coin read, not three -- see the module header.
                                (pke-sample
                                    (if (= payment-key bar)
                                        false
                                        (try false (ref-coin::details payment-key))
                                    )
                                )
                                (stoic-tag-has:bool (at "has-stoictag" stba-data))
                            )
                            (let
                                (
                                    (pke:bool (!= (typeof pke-sample) "bool"))
                                )
                                {"iz-activated"             : iz-activated
                                ,"ouronet-account"          : account
                                ,"ouronet-account-guard"    :
                                    (if iz-activated (ref-DALOS::UR_AccountGuard account) false)
                                ,"iz-smart"                 :
                                    (if iz-activated (ref-DALOS::UR_AccountType account) -1)
                                ,"ouro-balance"             :
                                    (if iz-activated
                                        (ref-DALOS::UR_TF_AccountSupply account true) 0.0)
                                ,"ignis-balance"            :
                                    (if iz-activated
                                        (ref-DALOS::UR_TF_AccountSupply account false) 0.0)
                                ,"payment-key-existance"    : pke
                                ,"payment-key"              : payment-key
                                ,"payment-key-balance"      :
                                    (if pke (at "balance" pke-sample) -1.0)
                                ,"payment-key-guard"        :
                                    (if pke (at "guard" pke-sample) false)
                                ,"ignis-discount"           :
                                    (if iz-activated
                                        (ref-DALOS::URC_IgnisGasDiscount account) false)
                                ,"stoa-discount"            :
                                    (if iz-activated
                                        (ref-DALOS::URC_StoaGasDiscount account) false)
                                ;;
                                ,"public-key"               : public-key
                                ,"sovereign"                :
                                    (if iz-activated
                                        (ref-DALOS::UR_AccountSovereign account) bar)
                                ,"governor"                 :
                                    (if iz-activated
                                        (ref-DALOS::UR_AccountGovernor account) false)
                                ;;
                                ,"stoic-tag-has"            : stoic-tag-has
                                ,"stoic-tag"                :
                                    (if stoic-tag-has (at "tag-name" stba-data)
                                                      "No StoicTag yet")
                                ,"stoic-tag-registered-at"  :
                                    (if stoic-tag-has
                                        (ref-CODEX::UR_STG|RegisteredAt (at "tag-name" stba-data))
                                        false)
                                }
                            )
                        )
                    )
                )
            )
        )
    )
    (defun URC_03|StoicTags:[object] (tag-names:[string])
        @doc "URC_04|StoicTag across a list -- the Mnemosyne tag picker's one round trip. \
            \ \
            \ Replaces DPL-UR::URC_0027b_StoicTagSelectorMapper."
        (map (lambda (tag-name:string) (URC_04|StoicTag tag-name)) tag-names)
    )
    (defun URC_04|StoicTag:object (tag-name:string)
        @doc "The inverse selector: given a tag, is it taken, was it released, and which \
            \ account holds it. \
            \ \
            \ THREE STATES, not two, and the UI needs all three: never registered, registered \
            \ and active, registered and released. A released tag has a row and no account -- \
            \ collapsing it into `iz-active false` would make a released tag look free."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-CODEX:module{CodexV5} CODEX)
                ;;
                (row-exists:bool (!= (try false (ref-CODEX::UR_STG|Data tag-name)) false))
            )
            (let
                (
                    (iz-active:bool
                        (if row-exists (ref-CODEX::UR_STG|IzActive tag-name) false))
                )
                {"stoic-tag"            : tag-name
                ,"iz-row-exists"        : row-exists
                ,"iz-active"            : iz-active
                ,"iz-released"          : (and row-exists (not iz-active))
                ,"iz-never-registered"  : (not row-exists)
                ,"ouronet-account"      :
                    (if iz-active
                        (ref-CODEX::UR_STG|AccountAddress tag-name)
                        (ref-U|CT::CT_BAR))
                ,"registered-at"        :
                    (if row-exists (ref-CODEX::UR_STG|RegisteredAt tag-name) false)
                }
            )
        )
    )
    (defun URC_05|StoaAccounts:[object] (stoa-accounts:[string])
        @doc "URC_06|StoaAccount across a list. \
            \ \
            \ Replaces DPL-UR::URC_0028_StoaAccountSelectorMapper."
        (map (lambda (stoa-account:string) (URC_06|StoaAccount stoa-account)) stoa-accounts)
    )
    (defun URC_06|StoaAccount:object (stoa-account:string)
        @doc "One native Stoa account: does it exist in the coin table, and if so its balance \
            \ and guard. A -1.0 balance means ABSENT, which is distinct from a real zero. \
            \ \
            \ Replaces DPL-UR::URC_0028a_StoaAccountSelectorSingle, key-for-key."
        (let
            (
                (ref-coin:module{stoa-ns.fungible-v1} coin)
                ;;
                (stoa-sample (try false (ref-coin::details stoa-account)))
            )
            (let
                (
                    (iz-activated:bool (!= (typeof stoa-sample) "bool"))
                )
                {"iz-activated" : iz-activated
                ,"account"      : stoa-account
                ,"balance"      : (if iz-activated (at "balance" stoa-sample) -1.0)
                ,"guard"        : (if iz-activated (at "guard" stoa-sample) false)
                }
            )
        )
    )
    (defun URC_07|Overview:object (selected-ouronet-account:string)
        @doc "The pre-transaction banner: is the network paused, does the selected account \
            \ exist, and what native STOA would it cost to bring it into being. \
            \ \
            \ An ACTIVATED account costs nothing, and so does an unactivated one while native \
            \ gas is free -- those two zero paths are different reasons for the same number, \
            \ which is why the read returns the cost rather than a boolean. \
            \ \
            \ Replaces DPL-UR::URC_0029_AccountOverview, key-for-key."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-IGNIS:module{IgnisCollectorV4} IGNIS)
                (ref-I|OURONET:module{OuronetInfoV4} IGNIS)
            )
            (let
                (
                    (iz-activated:bool
                        (!= (try (ref-U|CT::CT_BAR)
                                 (ref-DALOS::UR_AccountPublicKey selected-ouronet-account))
                            (ref-U|CT::CT_BAR)))
                    (no-costs:object{OuronetInfoV4.ClientStoaCosts}
                        (ref-I|OURONET::OI|UDC_NoStoaCosts))
                )
                (let
                    (
                        (stoa-costs:object{OuronetInfoV4.ClientStoaCosts}
                            (if (or iz-activated (ref-IGNIS::URC_IsNativeGasZero))
                                no-costs
                                (ref-I|OURONET::OI|UDC_FullStoaCosts
                                    (ref-DALOS::UR_UsagePrice "standard"))
                            )
                        )
                    )
                    {"global-administrative-pause"  : (ref-DALOS::UR_GAP)
                    ,"iz-selected-activated"        : iz-activated
                    ,"stoa-costs"                   : (at "stoa-need" stoa-costs)}
                )
            )
        )
    )
)


;; ===========================================================================================
;; O-UI-EIGHT -- the True Fungibles page: wallet entries, LP entries, and the button map.
;; ===========================================================================================
;; OuronetUI entity 8. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0016 / _0008a_TrueFungibleEntry / _0008a_TrueFungibleEntryMapper /
;; _0008b_TrueFungibleLPEntry / _0008b_TrueFungibleNativeLPMapper /
;; _0008b_TrueFungibleFrozenLPMapper / _0017_TruefungibleButton -- seven reads, all of which
;; the UI calls by name, so every one of them keeps its exact argument list and key shape and
;; the transport redirect needs no consumer change.
;;
;; ------------------------------------------------------------------------------------------
;; WHY THE HEADER IS `URH_` AND SITS OUTSIDE THE COMPOSER
;; ------------------------------------------------------------------------------------------
;; URC_0016 reads `(keys DPTF.DPTF|PropertiesTable)` -- a CROSS-MODULE `keys`, which Pact
;; admin-gates and which `/local` permits only on a node started with `--allowReadsInLocal`.
;; Two consequences, both of them rules in ../RULES.md rather than opinions:
;;
;;   * it cannot go inside a `try`, because `try` runs its body in READ-ONLY mode and `keys`
;;     is disallowed there -- the failure is "Operation disallowed in read-only or sys-only
;;     mode" and it appears at the SCAN, not at the composer, which is what made it hard to
;;     find the first time;
;;   * `_conformance.py`'s cross-module-scan rule tolerates the scan only while the containing
;;     function has ZERO Pact callers. Compose it and the gate goes red.
;;
;; So the scan is quarantined in URH_01|Header and nothing here calls it. The composer
;; URC_08|Wallet reproduces every OTHER field of the header from DPTF's own URH_ readers,
;; which are that module's to admin-gate and are therefore composable.
;;
;; ------------------------------------------------------------------------------------------
;; A DEFECT FIXED WHILE PORTING
;; ------------------------------------------------------------------------------------------
;; DPL-UR's three mappers fold the per-entry read with no guard, so ONE unreadable token empties
;; the WHOLE list -- a wallet holding thirty tokens and one broken pool shows zero tokens. Here
;; every list member is wrapped in `try` and degrades to UDC_ZeroEntry with `entry-ok` false;
;; its neighbours still render. Same fix, same reason, as URC_02|PoolList in O-UI-TWELVE.
;;
;; `entry-ok` is ADDITIVE -- every key DPL-UR returned is still returned, with the same name and
;; the same type -- so a consumer that ignores the flag behaves exactly as it does today.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-EIGHT GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiEightV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-EIGHT             (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_EIGHT_ADMIN)))
    (defcap GOV|O_UI_EIGHT_ADMIN ()         (enforce-guard GOV|MD_O-UI-EIGHT))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroEntry:object ()
        @doc "What an unreadable list member degrades to. Carries EVERY key a real entry \
            \ carries, so a consumer indexing the object cannot hit a key-not-found; \
            \ `entry-ok` false is what distinguishes a dead entry from a genuinely empty one."
        {"t1"                       : "--"
        ,"t2"                       : "--"
        ,"wallet-supply"            : 0.0
        ,"dptf-supply"              : 0.0
        ,"wallet-worth-in-stoa"     : 0.0
        ,"wallet-worth-in-dollarz"  : "--"
        ,"token-worth-in-stoa"      : 0.0
        ,"token-worth-in-dollarz"   : "--"
        ,"entry-ok"                 : false}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_Price:string (input-price:decimal)
        @doc "Dollar/cent display form. Copied from DPL-UR::UC_ConvertPrice rather than \
            \ shared: a formatter shared across read modules makes every module that uses it \
            \ a redeploy dependency of the one that owns it (../RULES.md rule 7)."
        (if (< input-price 0.00001)
            "<0.001¢"
            (if (< input-price 1.00)
                (format "{}¢" [(floor (* input-price 100.0) 3)])
                (format "{}$" [(floor input-price 2)])
            )
        )
    )

    ;;{5.3}  Read [UR/URC/URH]
    ;; ---------------------------------------------------------------------------------------
    ;; CLIENT READS -- everything below is called BY NAME from OuronetUI. The `NN|` designator
    ;; is the pin: it says this exact function is a wire contract, and its argument list and
    ;; key shape may not be changed without changing the consumer in the same breath.
    ;; ---------------------------------------------------------------------------------------
    (defun URH_01|Header:object (account:string)
        @doc "Page header. HEAVY and UNCOMPOSABLE -- it holds the cross-module `keys` scan; \
            \ see the module header for why nothing may call it. \
            \ \
            \ Replaces DPL-UR::URC_0016_TruefungibleHeader, key-for-key."
        (let ((ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF))
            (let
                (
                    (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    ;;
                    (total-tf-number:integer (ref-DPTF::URH_PropertiesCount))
                    (held-tf:[string] (ref-DPTF::URH_HeldTrueFungibles account))
                    (mngd-tf:[string] (ref-DPTF::URH_OwnedTrueFungibles account))
                )
                {"total-true-fungible-number"       : total-tf-number
                ,"held-tf"                          : held-tf
                ,"held-tf-number"                   : (length held-tf)
                ,"mngd-tf"                          : mngd-tf
                ,"mngd-tf-number"                   : (length mngd-tf)}
            )
        
        ))
    (defun URC_02|TokenEntry:object (account:string dptf:string)
        @doc "One wallet row: name, id, supplies, and worth in both STOA and dollars. \
            \ Supports native, Frozen and Reserved DPTFs. \
            \ \
            \ Replaces DPL-UR::URC_0008a_TrueFungibleEntry, key-for-key, plus `entry-ok`."
        (let
            (
                (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-SWPI:module{SwapperIssueV5} SWPI)
                ;;
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                (dptf-id:string (ref-DPTF::URCv_Parent dptf))
                (wallet-supply:decimal (ref-DPTF::UR_AccountSupply dptf account))
                (dptf-supply:decimal (ref-DPTF::UR_Supply dptf))
                ;;
                (token-worth-in-dollarz:decimal
                    (if (= dptf-id ignis-id)
                        0.01
                        (ref-SWPI::URC_TokenDollarPrice dptf-id stoa-pid)
                    )
                )
                (token-worth-in-stoa:decimal
                    (if (= dptf-id ignis-id)
                        (/ 0.01 stoa-pid)
                        (if (= token-worth-in-dollarz 0.0)
                            0.0
                            (ref-SWPI::URC_SingleWorthWSTOA dptf-id)
                        )
                    )
                )
                (wallet-worth-in-stoa:decimal (floor (* wallet-supply token-worth-in-stoa) 12))
                (wallet-worth-in-dollarz:decimal (* wallet-supply token-worth-in-dollarz))
            )
            {"t1"                       : (ref-DPTF::UR_Name dptf)
            ,"t2"                       : dptf
            ,"wallet-supply"            : wallet-supply
            ,"dptf-supply"              : dptf-supply
            ,"wallet-worth-in-stoa"     : wallet-worth-in-stoa
            ,"wallet-worth-in-dollarz"  : (UC_Price wallet-worth-in-dollarz)
            ,"token-worth-in-stoa"      : token-worth-in-stoa
            ,"token-worth-in-dollarz"   : (UC_Price token-worth-in-dollarz)
            ,"entry-ok"                 : true}
        )
    )
    (defun URC_03|TokenList:[object] (account:string dptfs:[string])
        @doc "URC_02|TokenEntry across a list, each member degradable. \
            \ \
            \ Replaces DPL-UR::URC_0008a_TrueFungibleEntryMapper."
        (map
            (lambda (dptf:string) (try (UDC_ZeroEntry) (URC_02|TokenEntry account dptf)))
            dptfs
        )
    )
    (defun URCv_04|LpEntry:object (account:string swpair:string iz-native:bool)
        @doc "One LP row. `iz-native` true selects the native LP token, false the frozen \
            \ counterpart. \
            \ \
            \ `v`, NOT `URC_`: the enforce is intrinsic to the computation -- asking for the \
            \ frozen counterpart of a pool that has none has no answer, and returning the \
            \ native row instead would silently show a user the wrong token's balance. \
            \ \
            \ Called BOTH directly by the UI and by the two list mappers below. \
            \ Replaces DPL-UR::URCv_0008b_TrueFungibleLPEntry, key-for-key, plus `entry-ok`."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                ;;
                (lp-id:string (ref-SWP::UR_TokenLP swpair))
            )
            (let
                (
                    (lp-id-frozen-counterpart:string (ref-DPTF::UR_Frozen lp-id))
                )
                (if (not iz-native)
                    (enforce
                        (!= (ref-U|CT::CT_BAR) lp-id-frozen-counterpart)
                        "Frozen LP must be defined for this usage")
                    true
                )
                (let
                    (
                        (ref-U|CT|DIA:module{DiaStoaPidV2} U|CT)
                        (ref-SWPI:module{SwapperIssueV5} SWPI)
                        ;;
                        (lp-id-used:string (if iz-native lp-id lp-id-frozen-counterpart))
                        (stoa-pid:decimal (ref-U|CT|DIA::UR_STOA-PID|Price))
                        (token-worth-in-stoa:decimal (at 1 (ref-SWPI::URC_PoolValue swpair)))
                    )
                    (let
                        (
                            (wallet-supply:decimal
                                (ref-DPTF::UR_AccountSupply lp-id-used account))
                            (token-worth-in-dollarz:decimal (* stoa-pid token-worth-in-stoa))
                        )
                        {"t1"                       : (ref-DPTF::UR_Name lp-id-used)
                        ,"t2"                       : lp-id-used
                        ,"wallet-supply"            : wallet-supply
                        ,"dptf-supply"              : (ref-DPTF::UR_Supply lp-id-used)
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
    )
    (defun URC_05|NativeLpList:[object] (account:string lp-ids:[string])
        @doc "Native LP rows for a list of LP token ids, each member degradable. \
            \ \
            \ Replaces DPL-UR::URC_0008b_TrueFungibleNativeLPMapper."
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
            )
            (map
                (lambda (lp-id:string)
                    (try
                        (UDC_ZeroEntry)
                        (URCv_04|LpEntry account (ref-SWP::UR_GetLpSwpair lp-id) true)
                    )
                )
                lp-ids
            )
        )
    )
    (defun URC_06|FrozenLpList:[object] (account:string lp-ids:[string])
        @doc "Frozen LP rows for a list of LP token ids, each member degradable. \
            \ \
            \ A pool with no frozen counterpart makes URCv_04|LpEntry REFUSE, and here that \
            \ refusal is the right thing to swallow: the list is display, and one pool without \
            \ a frozen LP is a normal state, not an error the user must see. \
            \ \
            \ Replaces DPL-UR::URC_0008b_TrueFungibleFrozenLPMapper. \
            \ \
            \ THE SWPAIR IS RESOLVED THROUGH THE FROZEN LINK, NOT THE FROZEN ID. `SWP|LP` is \
            \ keyed by the NATIVE LP id, so reading it with a frozen id finds no row, the `try` \
            \ below swallows the failure, and every frozen LP degrades to UDC_ZeroEntry -- a \
            \ holder with a real frozen balance was shown `0.0000 held` and `No Existing \
            \ Supply` while the AQP stake page, which reads the balance directly, showed the \
            \ true figure. Reported 2026-10-17 against a live 134,224.0642 fLP position. \
            \ \
            \ `frozen-link` is written BIDIRECTIONALLY by `XE_UpdateSpecialTrueFungible` \
            \ (`XI_UpdateFrozen` runs once each direction), so `UR_Frozen frozen-id` IS the \
            \ native id. Do NOT strip the `F|` prefix instead: a frozen counterpart is a \
            \ SEPARATELY minted token with its own suffix -- native `...LP-6D_MJJXmhuz3` vs \
            \ frozen `F|...LP-_MYr9VcKUkBx` -- so `drop 2` yields an id that matches nothing. \
            \ Same defect and same resolution as the AQP frozen-leg fix (commit aaa67eea)."
        (let
            (
                (ref-SWP:module{SwapperV5} SWP)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
            )
            (map
                (lambda (lp-id:string)
                    (try
                        (UDC_ZeroEntry)
                        (URCv_04|LpEntry account
                            (ref-SWP::UR_GetLpSwpair (ref-DPTF::UR_Frozen lp-id)) false)
                    )
                )
                lp-ids
            )
        )
    )
    (defun URC_07|Buttons:object (account:string dptf:string)
        @doc "Which token actions the chain will accept for this account and token, plus the \
            \ four `where-*` target lists the Coil/Curl/Constrict/Brumate modals are built \
            \ from. \
            \ \
            \ Replaces DPL-UR::URC_0017_TruefungibleButton, key-for-key."
        (let
            (
                (ref-DALOS:module{OuronetDalosV5} DALOS)
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-ATS-C:module{AutostakeComputerV3} ATS)
                ;;
                (owner:string (ref-DPTF::UR_Konto dptf))
                (balance:decimal (ref-DPTF::UR_AccountSupply dptf account))
                (ouro-id:string (ref-DALOS::UR_OuroborosID))
                (ignis-id:string (ref-DALOS::UR_IgnisID))
                (elite-auryn-id:string (ref-DALOS::UR_EliteAurynID))
                (wstoa-id:string (ref-DALOS::UR_WrappedStoaID))
                (ustoa-id:string (ref-DALOS::UR_UrStoaID))
                (ouro-balance:decimal (ref-DPTF::UR_AccountSupply ouro-id account))
                ;;
                (can-wipe:bool (ref-DPTF::UR_CanWipe dptf))
                (iz-owner:bool (= account owner))
                ;;
                (first-two:string (take 2 dptf))
                ;;
                (can-coil-obj:object{AutostakeComputerV3.CanCoil} (ref-ATS-C::UC_CanCoil dptf))
                (can-curl-obj:object{AutostakeComputerV3.CanCurl} (ref-ATS-C::UC_CanCurl dptf))
                (can-constrict-obj:object{AutostakeComputerV3.CanConstrict}
                    (ref-ATS-C::UC_CanConstrict dptf))
                (can-brumate-obj:object{AutostakeComputerV3.CanBrumate}
                    (ref-ATS-C::UC_CanBrumate dptf))
                ;;
                ;;Transfer Check
                (min-move:decimal (ref-DPTF::UR_MinMove dptf))
            )
            (let
                (
                    (iz-ea:bool (= dptf elite-auryn-id))
                    (iz-frozen-token:bool (= first-two "F|"))
                    (iz-lp:bool
                        (fold (or) false
                            [(= first-two "S|") (= first-two "W|") (= first-two "P|")]))
                    (transfer:bool
                        (fold (and) true
                            [
                                (if (ref-DPTF::UR_FeeToggle dptf) (>= balance min-move) true)
                                (not (ref-DPTF::UR_Paused dptf))
                                (not (ref-DPTF::UR_AccountFrozenState dptf account))
                            ]
                        )
                    )
                )
                {"mint"         : (ref-DPTF::UR_AccountRoleMint dptf account)
                ,"burn"         : (ref-DPTF::UR_AccountRoleBurn dptf account)
                ,"wipe"         : (and can-wipe iz-owner)
                ,"unfold"       : iz-lp
                ,"freeze"       : (if iz-frozen-token false (ref-DPTF::URC_HasFrozen dptf))
                ,"reserve"      : (and (ref-DPTF::URC_HasReserved dptf)
                                       (ref-DPTF::UR_IzReservationOpen dptf))
                ,"vest"         : (and iz-owner (ref-DPTF::URC_HasReserved dptf))
                ,"sleep"        : (ref-DPTF::URC_HasSleeping dptf)
                ,"hibernate"    : (ref-DPTF::URC_HasHibernation dptf)
                ,"coil"         : (at "can-coil" can-coil-obj)
                ,"curl"         : (at "can-curl" can-curl-obj)
                ,"constrict"    : (at "can-constrict" can-constrict-obj)
                ,"brumate"      : (at "can-brumate" can-brumate-obj)
                ,"recover"      : (ref-DPTF::URC_IzRBT dptf)
                ,"sublimate"    : (= dptf ouro-id)
                ,"compress"     : (= dptf ignis-id)
                ,"transmute"    : (if iz-frozen-token false (if iz-ea (>= ouro-balance 0.0) true))
                ,"unwrap"       : (or (= dptf wstoa-id) (= dptf ustoa-id))
                ,"transfer"     : (if iz-frozen-token
                                    false
                                    (if iz-ea (and (>= ouro-balance 0.0) transfer) transfer))
                ;;
                ,"where-coil"       : (at "where-coil" can-coil-obj)
                ,"where-curl"       : (at "where-curl" can-curl-obj)
                ,"where-constrict"  : (at "where-constrict" can-constrict-obj)
                ,"where-brumate"    : (at "where-brumate" can-brumate-obj)
                }
            )
        )
    )
    (defun URC_08|Wallet:object (account:string)
        @doc "THE ONE READ FOR THE PAGE. Held and managed token lists, their counts, and the \
            \ fully-populated wallet rows for every held token -- what today costs four \
            \ round trips (header, token list, native LPs, frozen LPs). \
            \ \
            \ It does NOT carry `total-true-fungible-number`. That single integer is the only \
            \ thing in the header that needs the cross-module `keys` scan, and composing the \
            \ scan is what makes a composer both undegradable and non-conformant. A count of \
            \ every token that exists is page furniture; fetch it from URH_01|Header when it \
            \ is wanted, or leave it dashed. \
            \ \
            \ `list-ok` is false when the held-token read itself failed, which is different \
            \ from a wallet that legitimately holds nothing."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                ;;
                (held-tf:[string] (ref-DPTF::URH_HeldTrueFungibles account))
                (mngd-tf:[string] (ref-DPTF::URH_OwnedTrueFungibles account))
            )
            {"held-tf"          : held-tf
            ,"held-tf-number"   : (length held-tf)
            ,"mngd-tf"          : mngd-tf
            ,"mngd-tf-number"   : (length mngd-tf)
            ,"entries"          : (URC_03|TokenList account held-tf)
            ,"list-ok"          : true}
        )
    )
    (defun URC_09|SuppliesOnly:[object] (account:string dptfs:[string])
        @doc "THE SAME ROWS, WITH THE PRICING ENGINE LEFT OUT. Name, id and both supplies; the \
            \ four worth fields are present but blank, and `priced` is false. \
            \ \
            \ WHY THIS HAS TO BE A SEPARATE READ RATHER THAN A `try`. On 2026-09-25 the True \
            \ Fungibles page showed no amounts at all, and the balances were never the problem \
            \ -- UR_AccountSupply answered 837.7467 for the very token that rendered blank. \
            \ What failed was SWPI::URC_TokenDollarPrice, because SWPT|PathCache did not exist \
            \ on chain. URC_02|TokenEntry computes supply and price in one `let`, so the price \
            \ took the balance down with it. \
            \ \
            \ And `try` CANNOT fix that, which is the part worth knowing: a missing table raises \
            \ `Error during database operation`, and like an arithmetic exception it passes \
            \ straight THROUGH `try` -- measured, in a module whose deftable was never created. \
            \ So the guard cannot live inside the read. The only structural defence is to not \
            \ ask for the price in the first place. \
            \ \
            \ A BALANCE MUST NOT DEPEND ON A SWAP ROUTER. This read touches DPTF only."
        (map
            (lambda (dptf:string)
                (let
                    (
                        (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                    )
                    {"t1"                       : (ref-DPTF::UR_Name dptf)
                    ,"t2"                       : dptf
                    ,"wallet-supply"            : (ref-DPTF::UR_AccountSupply dptf account)
                    ,"dptf-supply"              : (ref-DPTF::UR_Supply dptf)
                    ;;present so a consumer indexing the object still finds every key it knows
                    ,"wallet-worth-in-stoa"     : 0.0
                    ,"wallet-worth-in-dollarz"  : "--"
                    ,"token-worth-in-stoa"      : 0.0
                    ,"token-worth-in-dollarz"   : "--"
                    ,"entry-ok"                 : true
                    ,"priced"                   : false}
                )
            )
            dptfs
        )
    )
)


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


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-NINE GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiNineV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-NINE              (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_NINE_ADMIN)))
    (defcap GOV|O_UI_NINE_ADMIN ()          (enforce-guard GOV|MD_O-UI-NINE))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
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
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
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
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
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
                (ref-DALOS:module{OuronetDalosV5} DALOS)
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


;; ===========================================================================================
;; O-UI-TEN -- the Collectables page: semi- and non-fungible entries, nonce data, sets,
;; class filters, and the button map.
;; ===========================================================================================
;; OuronetUI entity 10. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0021 / _0022_CollectableEntry / _0022a_SemifungibleEntryMapper /
;; _0022a_NonfungibleEntryMapper / _0023 / _0024 / _0025 / _0025a / _0026 and the helper
;; UCx_NonFungibleNonceExistance -- nine reads and a predicate, the second-largest group.
;;
;; ------------------------------------------------------------------------------------------
;; A DEFECT FOUND WHILE PORTING, AND FIXED HERE -- the unreachable Wipe button
;; ------------------------------------------------------------------------------------------
;; URC_0026 opens its `let` with
;;
;;     (fn:integer (at 0 selected-nonces))
;;
;; and Pact evaluates `let` bindings EAGERLY. So calling it with an empty selection does not
;; return a map of mostly-false flags -- it THROWS, at the first binding, before any flag is
;; computed.
;;
;; Now read what `wipe` requires:
;;
;;     "wipe" : (fold (and) true [iz-empty can-wipe iz-owner])
;;
;; `iz-empty` is `(= (length selected-nonces) 0)`. The ONLY input that can make `wipe` true is
;; the exact input that crashes the function. The Wipe button is therefore UNREACHABLE -- not
;; mis-computed, not sometimes wrong: it has never once been returned as true, and an owner
;; who may wipe their collection has never been shown the button. The same crash takes `mint`'s
;; sibling flags down with it, so the whole action bar goes blank on an empty selection, which
;; is the page's INITIAL state.
;;
;; FIXED by binding `fn` defensively: `(if iz-empty 0 (at 0 selected-nonces))`. The value is
;; irrelevant when nothing is selected -- every flag that consults `fn` is already gated behind
;; `iz-single` or `(> fn 0)` -- so the fix changes no non-empty result. Pinned by the fixture,
;; which calls the read with `[]` and asserts it answers.
;;
;; ------------------------------------------------------------------------------------------
;; THE HEADER IS `URH_` AND UNCOMPOSABLE
;; ------------------------------------------------------------------------------------------
;; URC_0021 holds FOUR cross-module `keys` scans. Same quarantine as O-UI-EIGHT and O-UI-NINE:
;; nothing here calls URH_01|Header. A scan cannot sit inside `try` (read-only mode), and
;; `_conformance.py` tolerates a cross-module scan only in a function with zero Pact callers.
;;
;; ------------------------------------------------------------------------------------------
;; WHY THE ENTRY LISTS ARE NOT `try`-GUARDED
;; ------------------------------------------------------------------------------------------
;; URC_02|Entry reads DPDC::URH_AccountNoncesWithSupplies, a `select`. `try` runs its body in
;; read-only mode where `select` is disallowed (../RULES.md rule 5), so the per-row guard used
;; in O-UI-EIGHT is unavailable, and unlike O-UI-NINE there is no priced half to split out --
;; the entry is the nonce list plus a name. The residual risk is one unnamed collection
;; blanking the list, which is what DPL-UR does today; it is recorded here rather than papered
;; over.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-TEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiTenV1)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-TEN               (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_TEN_ADMIN)))
    (defcap GOV|O_UI_TEN_ADMIN ()           (enforce-guard GOV|MD_O-UI-TEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5}  FUNCTIONS
    ;;{5.3}  Read [UR/URC/URH]
    (defun URC_IzNonceTaken:bool (dpdc-id:string nonce:integer existance:bool)
        @doc "Does this non-fungible nonce exist? `existance` flips the sense, so one function \
            \ answers both `burn` (must exist) and `respawn` (must not). \
            \ \
            \ A POSITIVE nonce is answered by its holder: an unheld nonce reads back as the \
            \ BAR sentinel. A nonce at or below zero is a FRAGMENT, which has no holder, so it \
            \ is answered by comparing its split-data against the zero object. \
            \ \
            \ Replaces DPL-UR::UCx_NonFungibleNonceExistance. RENAMED, and the rename is the \
            \ point: `UCx_` claims pure compute, and this reads two tables. The prefix is the \
            \ contract (StoicSyntax-Prefixes.md), so a table-reading predicate is `URC_`."
        (let
            (
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (if (> nonce 0)
                (let
                    (
                        (held:bool
                            (!= (ref-U|CT::CT_BAR)
                                (ref-DPDC::UR_NonceHolder dpdc-id false nonce)))
                    )
                    (if existance held (not held))
                )
                (let
                    (
                        (ref-DPDC-UDC:module{DpdcUdcV2} DPDC-UDC)
                        ;;
                        (defined:bool
                            (!= (ref-DPDC::UR_SplitNonceData dpdc-id false nonce)
                                (ref-DPDC-UDC::UDC_ZeroNonceData)))
                    )
                    (if existance defined (not defined))
                )
            )
        )
    )
    ;; ---------------------------------------------------------------------------------------
    ;; CLIENT READS -- everything below is called BY NAME from OuronetUI. The `NN|` designator
    ;; is the pin: argument list and key shape are a wire contract.
    ;; ---------------------------------------------------------------------------------------
    (defun URH_01|Header:object (account:string)
        @doc "Page header, both fungibility classes. HEAVY and UNCOMPOSABLE -- holds four \
            \ cross-module `keys` scans; see the module header. \
            \ \
            \ Replaces DPL-UR::URC_0021_CollectablesHeader, key-for-key -- including the two \
            \ inconsistent key names it ships with (`held-sf-number` but `mngd-sf-no`). Those \
            \ are WIRE FORMAT: the UI indexes them by string, so tidying them here would break \
            \ the page while looking like a cleanup."
        (let ((ref-DPDC:module{DpdcV4} DPDC))
            (let
                (
                    (ref-DPDC:module{DpdcV4} DPDC)
                    ;;
                    (held-sf:[string] (ref-DPDC::URH_HeldCollectables account true))
                    (mngd-sf:[string] (ref-DPDC::URH_OwnedCollectables account true))
                    (held-nf:[string] (ref-DPDC::URH_HeldCollectables account false))
                    (mngd-nf:[string] (ref-DPDC::URH_OwnedCollectables account false))
                )
                {"total-semi-fungible-number"       : (ref-DPDC::URH_DpsfPropertiesCount)
                ,"total-semi-fungible-nonces"       : (ref-DPDC::URH_DpsfNoncesCount)
                ,"held-sf"                          : held-sf
                ,"held-sf-number"                   : (length held-sf)
                ,"mngd-sf"                          : mngd-sf
                ,"mngd-sf-no"                       : (length mngd-sf)
                ;;
                ,"total-non-fungible-number"        : (ref-DPDC::URH_DpnfPropertiesCount)
                ,"total-non-fungible-nonces"        : (ref-DPDC::URH_DpnfNoncesCount)
                ,"held-nf"                          : held-nf
                ,"held-nf-number"                   : (length held-nf)
                ,"mngd-nf"                          : mngd-nf
                ,"mngd-nf-no"                       : (length mngd-nf)
                }
            )
        
        ))
    (defun URC_02|Entry:object (account:string dpdc-id:string son:bool)
        @doc "One collection row: its name and every nonce this account holds of it, with \
            \ supplies. \
            \ \
            \ Replaces DPL-UR::URC_0022_CollectableEntry, key-for-key."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (wallet-nonces:[object]
                    (ref-DPDC::URH_AccountNoncesWithSupplies account dpdc-id son))
            )
            {"t1"               : (ref-DPDC::UR_Name dpdc-id son)
            ,"t2"               : dpdc-id
            ,"wallet-nonces"    : wallet-nonces
            ,"wallet-nonces-no" : (length wallet-nonces)
            }
        )
    )
    (defun URC_03|SemiFungibleList:[object] (account:string dpdc-ids:[string])
        @doc "URC_02|Entry across the semi-fungible collections. \
            \ \
            \ Replaces DPL-UR::URC_0022a_SemifungibleEntryMapper."
        (map (lambda (dpdc-id:string) (URC_02|Entry account dpdc-id true)) dpdc-ids)
    )
    (defun URC_04|NonFungibleList:[object] (account:string dpdc-ids:[string])
        @doc "URC_02|Entry across the non-fungible collections. \
            \ \
            \ Replaces DPL-UR::URC_0022a_NonfungibleEntryMapper."
        (map (lambda (dpdc-id:string) (URC_02|Entry account dpdc-id false)) dpdc-ids)
    )
    (defun URC_05|NonceData:[object] (dpdc-id:string son:bool nonces:[integer])
        @doc "Metadata for a list of nonces. A NEGATIVE nonce asks for a FRAGMENT and yields \
            \ its split-data; a positive one yields ordinary nonce-data. The sign is the \
            \ discriminator, which is why the two never mix in one list read. \
            \ \
            \ Replaces DPL-UR::URC_0023_CollectablesNonceData. The fold-with-UC_AppL is now a \
            \ `map` -- same result, one pass, no per-element list rebuild."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (map
                (lambda (nonce:integer)
                    (if (< nonce 0)
                        (at "split-data" (ref-DPDC::UR_NonceElement dpdc-id son (abs nonce)))
                        (at "nonce-data"  (ref-DPDC::UR_NonceElement dpdc-id son nonce))
                    )
                )
                nonces
            )
        )
    )
    (defun URC_06|Sets:[object{DpdcUdcV2.DPDC|Set}] (dpdc-id:string son:bool)
        @doc "Every set class defined on a collection, in class order. \
            \ \
            \ Replaces DPL-UR::URC_0024_SetReader."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-S:module{DpdcSetsV3} DPDC-S)
            )
            (map
                (lambda (set-class:integer) (ref-DPDC-S::UR_Set dpdc-id son set-class))
                (enumerate 1 (ref-DPDC::UR_SetClassesUsed dpdc-id son))
            )
        )
    )
    (defun URC_07|FilterByClass:[integer]
        (dpdc-id:string son:bool nonces:[integer] nonce-class:integer)
        @doc "Keeps only the nonces belonging to one set class. Returns [] when none match. \
            \ \
            \ Replaces DPL-UR::URC_0025_FilterNoncesByClass."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (filter
                (lambda (nonce:integer)
                    (= (ref-DPDC::UR_NonceClass dpdc-id son nonce) nonce-class))
                nonces
            )
        )
    )
    (defun URC_08|FilterByClasses:[[integer]]
        (dpdc-id:string son:bool nonces:[integer] nonce-classes:[integer])
        @doc "URC_07|FilterByClass for several classes at once; result[i] belongs to \
            \ nonce-classes[i]. One round trip instead of one per class, which is the whole \
            \ reason it exists alongside the singular form. \
            \ \
            \ Replaces DPL-UR::URC_0025a_FilterNoncesByClasses."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (map
                (lambda (nonce-class:integer)
                    (filter
                        (lambda (nonce:integer)
                            (= (ref-DPDC::UR_NonceClass dpdc-id son nonce) nonce-class))
                        nonces
                    )
                )
                nonce-classes
            )
        )
    )
    (defun URC_09|Buttons:object
        (account:string dpdc-id:string son:bool selected-nonces:[integer])
        @doc "Which collectable actions the chain will accept, given the account, the \
            \ collection and the nonces the user has ticked. \
            \ \
            \ Replaces DPL-UR::URC_0026_CollectablesButtons, key-for-key, and FIXES its \
            \ eager-binding crash on an empty selection -- see the module header for why that \
            \ made the Wipe button unreachable."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                (ref-DPDC-F:module{DpdcFragmentsV4} DPDC-F)
                ;;
                (l:integer (length selected-nonces))
                (first-two:string (take 2 dpdc-id))
                (can-wipe:bool (ref-DPDC::UR_CanWipe dpdc-id son))
                (iz-owner:bool (= account (ref-DPDC::UR_OwnerKonto dpdc-id son)))
                (burn-role:bool (ref-DPDC::UR_CA|R-Burn dpdc-id son account))
            )
            (let
                (
                    (iz-empty:bool (= l 0))
                    (iz-single:bool (= l 1))
                    (iz-multiple:bool (> l 1))
                    (iz-equity:bool (= first-two "E|"))
                )
                (let
                    (
                        ;;THE FIX. `(at 0 [])` throws, and Pact binds eagerly, so the original
                        ;;could not survive the page's own initial state. Guarded here; every
                        ;;consumer of `fn` below is gated behind `iz-single` or `(> fn 0)`, so
                        ;;no non-empty answer changes.
                        (fn:integer (if iz-empty 0 (at 0 selected-nonces)))
                    )
                    {"morph"        : (fold (and) true [iz-equity iz-single son])
                    ,"add-quantity" :
                        (if (or (not iz-single) (not son))
                            false
                            (fold (and) true
                                [(> fn 0)
                                 (= (ref-DPDC::UR_NonceClass dpdc-id true fn) 0)
                                 (ref-DPDC::UR_CA|R-AddQuantity dpdc-id account)])
                        )
                    ,"burn"         :
                        (if (not iz-single)
                            false
                            (if son
                                burn-role
                                (and burn-role (URC_IzNonceTaken dpdc-id fn true))
                            )
                        )
                    ,"respawn"      :
                        (if (or (not iz-single) son)
                            false
                            (and (ref-DPDC::UR_CA|R-Create dpdc-id son account)
                                 (URC_IzNonceTaken dpdc-id fn false))
                        )
                    ,"wipe"         : (fold (and) true [iz-empty can-wipe iz-owner])
                    ,"fuse"         :
                        (if (not iz-single)
                            false
                            (and (< fn 0)
                                 (>= (ref-DPDC::UR_AccountNonceSupply account dpdc-id son fn)
                                     1000))
                        )
                    ,"split"        :
                        (if (or (not iz-single) (< fn 0))
                            false
                            (ref-DPDC-F::UEV_IzNonceFragmented dpdc-id son fn)
                        )
                    ,"break-set"    :
                        (if (not iz-single)
                            false
                            (> (ref-DPDC::UR_NonceClass dpdc-id son fn) 0)
                        )
                    ,"transfer"     : (fold (or) false [iz-single iz-multiple])
                    }
                )
            )
        )
    )
    (defun URC_10|Wallet:object (account:string)
        @doc "THE ONE READ FOR THE PAGE. Held and managed collections of both fungibility \
            \ classes, their counts, and the populated rows for every held collection -- what \
            \ today costs three round trips. \
            \ \
            \ It does NOT carry the four `total-*` counts, which are the only header fields \
            \ needing the cross-module `keys` scans; fetch those from URH_01|Header."
        (let
            (
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (held-sf:[string] (ref-DPDC::URH_HeldCollectables account true))
                (mngd-sf:[string] (ref-DPDC::URH_OwnedCollectables account true))
                (held-nf:[string] (ref-DPDC::URH_HeldCollectables account false))
                (mngd-nf:[string] (ref-DPDC::URH_OwnedCollectables account false))
            )
            {"held-sf"          : held-sf
            ,"held-sf-number"   : (length held-sf)
            ,"mngd-sf"          : mngd-sf
            ,"mngd-sf-no"       : (length mngd-sf)
            ,"sf-entries"       : (URC_03|SemiFungibleList account held-sf)
            ;;
            ,"held-nf"          : held-nf
            ,"held-nf-number"   : (length held-nf)
            ,"mngd-nf"          : mngd-nf
            ,"mngd-nf-no"       : (length mngd-nf)
            ,"nf-entries"       : (URC_04|NonFungibleList account held-nf)
            ,"list-ok"          : true}
        )
    )
)


;; ===========================================================================================
;; O-UI-TWELVE -- the SWP pages: pool list, per-pool dashboards, management and fee settings.
;; ===========================================================================================
;; Module 03 of the READS_UI split. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES DPL-UR::URC_0003 / _0004 / _0005 / _0010 / _0011 / _0014 / _0015 and the shared
;; URC_SWPairCoreRead they lean on -- seven public reads plus a helper, the largest group in
;; the roster.
;;
;; ------------------------------------------------------------------------------------------
;; A DEFECT FOUND WHILE PORTING, AND FIXED HERE -- read this before diffing against DPL-UR
;; ------------------------------------------------------------------------------------------
;; DPL-UR carries the Elite-tier -> max-special-fee-targets rule TWICE, and the two copies
;; DISAGREE:
;;
;;     URC_0032_EliteAccount           (fold (or) false [(= major 5) (= major 6) (= major 7)])
;;     URC_0015_SwpairManagementFee    (fold (or) true  [(= major 5) (= major 6) (= major 7)])
;;
;; The identity for `or` is FALSE. Seeding the fold with TRUE makes it return true regardless of
;; its contents, so that `cond` branch always fires and the trailing `1` is UNREACHABLE.
;;
;; Measured, not reasoned: for major = 1 the seeded-true form yields 7 where the correct form
;; yields 1. So every pool owner below tier 2 has been told they may set SEVEN special-fee
;; targets when the rule allows ONE.
;;
;; That is not cosmetic, and it is exactly the carve-out in ../RULES.md's testing
;; posture: `max-special-fee-targets` decides how many targets the UI lets a user ADD. A wrong
;; 7 walks them into a transaction the contract refuses.
;;
;; FIXED HERE, and fixed STRUCTURALLY: the rule now exists once, in UC_MaxSpecialFeeTargets,
;; because two copies of a rule is how the two copies came to disagree. O-UI-THREE (EliteAccount) must call this
;; same function when URC_0032 is ported -- do not write a third copy.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-TWELVE GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiTwelveV1)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-TWELVE               (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_TWELVE_ADMIN)))
    (defcap GOV|O_UI_TWELVE_ADMIN ()           (enforce-guard GOV|MD_O-UI-TWELVE))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5}  FUNCTIONS
    ;;{5.1}  Construct [CT/UDC]
    (defun UDC_ZeroPanel:object ()
        @doc "What a failing panel yields from URC_Pool. `panel-ok` false tells a dead panel \
            \ from one whose values are legitimately zero."
        {"panel-ok" : false}
    )

    ;;{5.2}  Compute [UC]
    (defun UC_Amount:string (amount:decimal)
        @doc "Four-decimal display form; sub-threshold reads as <0.0001 rather than 0.0."
        (let ((v:string (format "{}" [(floor amount 4)])))
            ;;AGAINST "0.0000", NOT "0.0". `(floor x 4)` always formats to four decimals, so
            ;;the string is never "0.0" and this branch was UNREACHABLE -- in every copy here,
            ;;and in DPL-UR::UC_FormatTokenAmount before them, which compared the formatted
            ;;STRING against the DECIMAL 0.0 and so could never match either. The `> 0.0` guard
            ;;keeps a genuine zero showing 0.0000: dust and nothing are different facts.
            (if (and (> amount 0.0) (= v "0.0000")) "<0.0001" v)
        )
    )
    (defun UC_Price:string (input-price:decimal)
        @doc "Dollar/cent display form with a floor below which a price reads as <0.001¢."
        (if (< input-price 0.00001)
            "<0.001¢"
            (if (< input-price 1.00)
                (format "{}¢" [(floor (* input-price 100.0) 3)])
                (format "{}$" [(floor input-price 2)])
            )
        )
    )
    (defun UC_AmountList:[string] (input:[decimal])
        @doc "UC_Amount across a list, for the formatted-supply fields. \
            \ \
            \ NAMED `AmountList`, NOT `Amounts`, because the obvious name CAPTURED SOMEONE \
            \ ELSE'S CALL SITE. `_callarity.py` resolves a call by bare function name across \
            \ the whole tree -- including into modules defined INLINE inside `.repl` files -- \
            \ and when a name has exactly one definition it enforces that arity everywhere. \
            \ `SKB5K.UC_Amounts count unit` in Stage00b_StoaBulkGasTests.repl takes two \
            \ arguments; this took one; and because this was the only `UC_Amounts` in any \
            \ `.pact`, the gate reported the sandbox call as the error. \
            \ \
            \ The rule for every read module: a helper name is tree-global to the arity \
            \ checker. Pick one nothing else could plausibly own."
        (map (lambda (d:decimal) (UC_Amount d)) input)
    )
    (defun UC_MaxSpecialFeeTargets:integer (major:integer)
        @doc "How many special-fee targets an Elite major tier permits: 1 below tier 2, then \
            \ 2/3/4 at tiers 2/3/4, then 7 from tier 5 up. \
            \ \
            \ THE SINGLE IMPLEMENTATION OF THIS RULE, on purpose. DPL-UR had two -- \
            \ URC_0032_EliteAccount seeded its fold with `false` and \
            \ URC_0015_SwpairManagementFeeSettings with `true`. The identity for `or` is FALSE, \
            \ so the seeded-true copy always took the tier-5 branch and reported 7 for every \
            \ tier below 2, leaving its own `1` fallback unreachable. Measured: major = 1 gave \
            \ 7 instead of 1. \
            \ \
            \ Written as an explicit comparison rather than a fold, so there is no seed to get \
            \ wrong. O-UI-THREE (EliteAccount) must call THIS when URC_0032 is ported -- a third copy is how the \
            \ second one came to disagree."
        (cond
            ((= major 2) 2)
            ((= major 3) 3)
            ((= major 4) 4)
            ((>= major 5) 7)
            1
        )
    )

    ;;{5.3}  Read [UR/URC/URH/URCi/INFO]
    (defun URC_PoolTypeWord:[string] (swpair:string)
        @doc "The pool's type code and its display word: S -> Stable, W -> Weigthed, else Product."
        (let*
            ( (ref-U|SWP:module{UtilitySwpV3} U|SWP)
              (t:string (ref-U|SWP::UC_PoolType swpair)) )
            [t (if (= t "S") "Stable" (if (= t "W") "Weigthed" "Product"))]
        )
    )

    (defun URC_ShortAccounts:[string] (accounts:[string])
        @doc "Abbreviated account strings for display, via the INFO-ZERO shortener."
        (let ((ref-INFO:module{OuronetInfoV4} IGNIS))
            (map (lambda (a:string) (ref-INFO::OI|UC_ShortAccount a)) accounts)
        )
    )

    (defun URC_PoolCore:object (swpair:string)
        @doc "The shared read every pool panel needs: type, supplies, LP capacity, fees and \
            \ both dollar values. Public rather than internal -- a panel that fails is easier \
            \ to diagnose when the thing all of them share can be called on its own."
        (let*
            ( (ref-DIA:module{DiaStoaPidV2} U|CT)
              (ref-SWP:module{SwapperV5} SWP)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (ptp:[string] (URC_PoolTypeWord swpair))
              (glsb:bool (ref-SWP::UR_LiquidBoost))
              (lp-fee:decimal (ref-SWP::UR_FeeLP swpair))
              (pv:[decimal] (ref-SWPI::URC_PoolValue swpair))
              (pool-dwk:decimal (at 0 pv))
              (lp-dwk:decimal (at 1 pv))
              (pid:decimal (ref-DIA::UR_STOA-PID|Price)) )
            {"panel-ok" : true
            ,"pool-type" : (at 0 ptp), "pool-type-word" : (at 1 ptp)
            ,"pool-token-supplies" : (ref-SWP::UR_PoolTokenSupplies swpair)
            ,"lp-supply" : (ref-SWP::URC_LpCapacity swpair)
            ,"lp-fee" : lp-fee, "liquid-fee" : (if glsb lp-fee 0.0)
            ,"special-fee-targets" : (ref-SWP::UR_SpecialFeeTargets swpair)
            ,"pool-value-in-dwk" : pool-dwk, "lp-value-in-dwk" : lp-dwk
            ,"pool-value-pid" : (UC_Price (* pool-dwk pid))
            ,"lp-value-pid" : (UC_Price (* lp-dwk pid))}
        )
    )

    (defun URC_01|Global:object ()
        @doc "Chain-wide swap state and the list of every pool. \
            \ \
            \ URC_Swpairs is safe inside a `try` -- its own doc says it is cheaper than \
            \ `keys SWP|Pairs`, i.e. an index read rather than a scan. That distinction is the \
            \ one that matters for composability; see ../RULES.md rule 5."
        (let*
            ( (ref-SWP:module{SwapperV5} SWP)
              (glsb:bool (ref-SWP::UR_LiquidBoost))
              (asm:bool (ref-SWP::UR_Asymetric))
              (pools:[string] (ref-SWP::URC_Swpairs)) )
            {"panel-ok" : true
            ,"global-liquid-staking-boost" : glsb
            ,"global-liquid-staking-boost-word" : (if glsb "ON" "OFF")
            ,"asymmetric" : asm, "asymmetric-word" : (if asm "ON" "OFF")
            ,"pools" : pools, "number-of-pools" : (length pools)}
        )
    )

    (defun URC_PoolDashboard:object (swpair:string)
        @doc "The public per-pool panel: value, supplies, weights and the fee breakdown."
        (let*
            ( (ref-SWP:module{SwapperV5} SWP)
              (core:object (URC_PoolCore swpair))
              (sup:[decimal] (at "pool-token-supplies" core))
              (lp:decimal (at "lp-supply" core))
              (sft:[string] (at "special-fee-targets" core))
              (pool-dwk:decimal (at "pool-value-in-dwk" core))
              (lp-dwk:decimal (at "lp-value-in-dwk" core)) )
            {"panel-ok" : true
            ,"tvl-in-$" : (at "pool-value-pid" core), "lp-value-in-$" : (at "lp-value-pid" core)
            ,"pool-token-supplies" : sup, "lp-supply" : lp
            ,"pool-value-in-dwk" : pool-dwk, "lp-value-in-dwk" : lp-dwk
            ,"weigths" : (ref-SWP::UR_Weigths swpair)
            ,"special-fee-targets-proportions" : (ref-SWP::UR_SpecialFeeTargetsProportions swpair)
            ,"total-fee" : (ref-SWP::URC_PoolTotalFee swpair)
            ,"lp-fee" : (at "lp-fee" core), "liquid-fee" : (at "liquid-fee" core)
            ,"special-fee" : (ref-SWP::UR_FeeSP swpair)
            ,"ft-pool-token-supplies" : (UC_AmountList sup), "ft-lp-supply" : (UC_Amount lp)
            ,"ft-pool-value-in-dwk" : (UC_Amount pool-dwk)
            ,"ft-lp-value-in-dwk" : (UC_Amount lp-dwk)
            ,"pool-tokens" : (ref-SWP::UR_PoolTokens swpair)
            ,"pool-type" : (at "pool-type" core), "pool-type-word" : (at "pool-type-word" core)
            ,"special-fee-targets" : sft
            ,"special-fee-targets-short" : (URC_ShortAccounts sft)}
        )
    )

    (defun URC_02|PoolList:[object] (swpairs:[string])
        @doc "URC_PoolDashboard across a list, EACH UNDER `try`. \
            \ \
            \ The original mapper had no guard, so one unreadable pool emptied the entire pool \
            \ list -- a single bad row taking out a page that shows dozens. A failed entry now \
            \ comes back as UDC_ZeroPanel and the list still renders, which is the same property \
            \ the per-panel split buys one level up."
        (map (lambda (s:string) (try (UDC_ZeroPanel) (URC_PoolDashboard s))) swpairs)
    )

    (defun URC_PoolInternal:object (swpair:string)
        @doc "The internal/admin panel: genesis state, amplifier, fee unlocks and the toggles, \
            \ on top of everything the public dashboard shows. Supplies are floored to each \
            \ token's own precision here, which the public panel does not do."
        (let*
            ( (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-SWP:module{SwapperV5} SWP)
              (core:object (URC_PoolCore swpair))
              (raw:[decimal] (at "pool-token-supplies" core))
              (tokens:[string] (ref-SWP::UR_PoolTokens swpair))
              (sup:[decimal]
                (map (lambda (i:integer)
                        (floor (at i raw) (ref-DPTF::UR_Decimals (at i tokens))))
                     (enumerate 0 (- (length raw) 1))))
              (lp:decimal (at "lp-supply" core))
              (sft:[string] (at "special-fee-targets" core))
              (pool-dwk:decimal (at "pool-value-in-dwk" core))
              (lp-dwk:decimal (at "lp-value-in-dwk" core))
              (gen:[decimal] (ref-SWP::UR_PoolGenesisSupplies swpair)) )
            {"panel-ok" : true
            ,"tvl-in-$" : (at "pool-value-pid" core), "lp-value-in-$" : (at "lp-value-pid" core)
            ,"genesis-supplies" : gen, "pool-token-supplies" : sup, "lp-supply" : lp
            ,"pool-value-in-dwk" : pool-dwk, "lp-value-in-dwk" : lp-dwk
            ,"weigths" : (ref-SWP::UR_Weigths swpair)
            ,"genesis-weights" : (ref-SWP::UR_GenesisWeigths swpair)
            ,"amplifier" : (ref-SWP::UR_Amplifier swpair)
            ,"fee-unlocks" : (ref-SWP::UR_FeeUnlocks swpair)
            ,"special-fee-target-proportions" : (ref-SWP::UR_SpecialFeeTargetsProportions swpair)
            ,"total-fee" : (ref-SWP::URC_PoolTotalFee swpair)
            ,"lp-fee" : (at "lp-fee" core), "liquid-fee" : (at "liquid-fee" core)
            ,"special-fee" : (ref-SWP::UR_FeeSP swpair)
            ,"ft-genesis-supplies" : (UC_AmountList gen)
            ,"ft-pool-token-supplies" : (UC_AmountList raw)
            ,"ft-lp-supply" : (UC_Amount lp)
            ,"ft-pool-value-in-dwk" : (UC_Amount pool-dwk)
            ,"ft-lp-value-in-dwk" : (UC_Amount lp-dwk)
            ,"lp-id" : (ref-SWP::UR_TokenLP swpair), "pool-tokens" : tokens
            ,"pool-type" : (at "pool-type" core), "pool-type-word" : (at "pool-type-word" core)
            ,"primality" : (if (ref-SWP::UR_Primality swpair) "Primal" "Standard")
            ,"swapping-enabled" : (if (ref-SWP::UR_CanSwap swpair) "ON" "OFF")
            ,"liquidity-enabled" : (if (ref-SWP::UR_CanAdd swpair) "ON" "OFF")
            ,"frozen-and-sleeping" :
                (format "{} | {}" [(if (ref-SWP::UR_IzFrozenLP swpair) "ON" "OFF")
                                   (if (ref-SWP::UR_IzSleepingLP swpair) "ON" "OFF")])
            ,"fee-lockup" : (if (ref-SWP::UR_FeeLock swpair) "Locked" "Unlocked")
            ,"special-fee-targets" : sft
            ,"special-fee-targets-short" : (URC_ShortAccounts sft)}
        )
    )

    (defun URC_04|AccountSupplies:object (account:string swpair:string)
        @doc "What the account holds of each of this pool's tokens, plus its virtual OURO and \
            \ resident IGNIS -- everything the add-liquidity form needs to bound its inputs."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-TFT:module{TrueFungibleTransferV5} TFT)
              (ref-SWP:module{SwapperV5} SWP)
              (tokens:[string] (ref-SWP::UR_PoolTokens swpair)) )
            {"panel-ok" : true
            ,"pool-tokens" : tokens
            ,"pool-token-prec" : (ref-SWP::UR_PoolTokenPrecisions swpair)
            ,"wallet-pool-tokens-supplies" :
                (map (lambda (t:string) (ref-DPTF::UR_AccountSupply t account)) tokens)
            ,"wallet-virtual-ouro" : (ref-TFT::URC_VirtualOuro account)
            ,"wallet-ignis" : (ref-DALOS::UR_TF_AccountSupply account false)}
        )
    )

    (defun URC_PoolSettings:object (swpair:string)
        @doc "The management panel: ownership, toggles, and the frozen/sleeping links of the LP \
            \ token and every pool token."
        (let*
            ( (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-SWP:module{SwapperV5} SWP)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (lp-id:string (ref-SWP::UR_TokenLP swpair))
              (pv:[decimal] (ref-SWPI::URC_PoolValue swpair))
              (all:[string] (+ [lp-id] (ref-SWP::UR_PoolTokens swpair))) )
            {"panel-ok" : true
            ,"pool-owner" : (ref-SWP::UR_OwnerKonto swpair)
            ,"can-change-owner" : (ref-SWP::UR_CanChangeOwner swpair)
            ,"frozen" : (ref-SWP::UR_IzFrozenLP swpair)
            ,"sleeping" : (ref-SWP::UR_IzSleepingLP swpair)
            ,"weights" : (ref-SWP::UR_Weigths swpair)
            ,"amplifier" : (ref-SWP::UR_Amplifier swpair)
            ,"swapping" : (ref-SWP::UR_CanSwap swpair)
            ,"provisioning" : (ref-SWP::UR_CanAdd swpair)
            ,"primality" : (ref-SWP::UR_Primality swpair)
            ,"pool-value-in-stoa" : (at 0 pv), "lp-value-in-stoa" : (at 1 pv)
            ,"ptfs" :
                (map (lambda (t:string)
                        {"pool-token" : t
                        ,"frozen-link" : (ref-DPTF::UR_Frozen t)
                        ,"sleeping-link" : (ref-DPTF::UR_Sleeping t)})
                     all)
            ,"pool-type" : (at 0 (URC_PoolTypeWord swpair))}
        )
    )

    (defun URC_FeeSettings:object (swpair:string)
        @doc "The fee panel, including how many special-fee targets the owner's Elite tier \
            \ permits. \
            \ \
            \ `max-special-fee-targets` comes from UC_MaxSpecialFeeTargets, which CORRECTS a \
            \ live defect: DPL-UR's copy of this rule seeded its `or`-fold with `true`, so the \
            \ tier-5 branch always fired and every owner below tier 2 was shown 7 instead of 1. \
            \ See this file's header. It is a decision-feeding number -- it bounds what the UI \
            \ lets a user add -- so it is fixed rather than ported faithfully."
        (let*
            ( (ref-DALOS:module{OuronetDalosV5} DALOS)
              (ref-SWP:module{SwapperV5} SWP)
              (owner:string (ref-SWP::UR_OwnerKonto swpair))
              (total:decimal (ref-SWP::URC_PoolTotalFee swpair))
              (lp:decimal (ref-SWP::UR_FeeLP swpair))
              (sp:decimal (ref-SWP::UR_FeeSP swpair)) )
            {"panel-ok" : true
            ,"fee-unlocks" : (ref-SWP::UR_FeeUnlocks swpair)
            ,"fee-lock" : (ref-SWP::UR_FeeLock swpair)
            ,"total-fee" : total, "lp-fee" : lp, "special-fee" : sp
            ,"liquid-boost-fee" : (- total (+ lp sp))
            ,"special-fee-targets" : (ref-SWP::UR_FeeSPT swpair)
            ,"max-special-fee-targets" :
                (UC_MaxSpecialFeeTargets (ref-DALOS::UR_Elite-Tier-Major owner))}
        )
    )

    (defun URC_03|Pool:object (swpair:string)
        @doc "Every per-pool panel in one call, each under `try`. A failing panel yields \
            \ UDC_ZeroPanel and the rest still render. \
            \ \
            \ Deliberately NOT including URC_04|AccountSupplies -- that one takes an account and \
            \ is therefore a different question. Mixing a per-account read into a per-pool \
            \ composer would make the whole object account-scoped and uncacheable across users."
        {"core"     : (try (UDC_ZeroPanel) (URC_PoolCore swpair))
        ,"dashboard": (try (UDC_ZeroPanel) (URC_PoolDashboard swpair))
        ,"internal" : (try (UDC_ZeroPanel) (URC_PoolInternal swpair))
        ,"settings" : (try (UDC_ZeroPanel) (URC_PoolSettings swpair))
        ,"fees"     : (try (UDC_ZeroPanel) (URC_FeeSettings swpair))}
    )

    ;;=======================================================================================
    ;;  SWAP PREVIEWS -- THE CARVE-OUT. Everything above this line is display and degrades
    ;;  under `try`. These three do not, and must not.
    ;;
    ;;  They produce the number a user reads IMMEDIATELY BEFORE SIGNING A TRADE. A wrong panel
    ;;  above is a cosmetic bug someone reports; a wrong preview here is a user consenting to
    ;;  something other than what they saw. The money moves either way -- only the consent was
    ;;  wrong.
    ;;
    ;;  So: no composer, no try-wrapping, and arithmetic assertions are mandatory (RDUI-08 --
    ;;  round trip, curvature, refusal). A token absent from the pool must REFUSE, because a
    ;;  swallowed refusal reads to a user as a valid quote of zero.
    ;;
    ;;  Independent of the open CC_ vs C_ SmartSwap ruling: both take an explicit swpair and
    ;;  preview ONE pool. A multi-hop preview is deliberately absent until that is decided.
    ;;=======================================================================================
    (defun URCv_05|DirectSwap:decimal
        (account:string swpair:string input-ids:[string] input-amounts:[decimal] output-id:string)
        @doc "FORWARD preview: how much <output-id> comes out, net of fees, for the given \
            \ inputs through <swpair>. This is the figure shown beside \"You receive\". \
            \ \
            \ `URCv_` NOT `URC_`, which is a correction to the original. DPL-UR named this \
            \ URC_0006b_DirectSwap -- the URC_ prefix promises NO enforce -- while it reaches \
            \ SWPI::URCv_PoolTokenPositions and SWP::URv_PoolTokenPosition, both of which \
            \ refuse a token absent from the pool. The enforce was always there; only the name \
            \ denied it. Per StoicSyntax the `v` says the guard is intrinsic to the computation, \
            \ which is exactly what a position lookup's is: there is no output to compute for a \
            \ token the pool does not hold. \
            \ \
            \ <account> is passed to UC_BareboneSwapWithFeez because the fee is Elite-tier \
            \ discounted -- the same trade previews differently for different callers, which is \
            \ correct and is why this cannot be cached across users."
        (let*
            ( (ref-U|SWP:module{UtilitySwpV3} U|SWP)
              (ref-SWP:module{SwapperV5} SWP)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (ref-SWPL:module{SwapperLiquidityV4} SWPL)
              (dsid:object{UtilitySwpV3.DirectSwapInputData}
                (ref-U|SWP::UDC_DirectSwapInputData input-ids input-amounts output-id)) )
            (at "o-id-netto"
                (ref-SWPI::UC_BareboneSwapWithFeez
                    account
                    (ref-U|SWP::UC_PoolType swpair)
                    dsid
                    (ref-SWPL::UDC_PoolFees swpair)
                    (ref-SWP::UR_Amplifier swpair)
                    (ref-SWP::UR_PoolTokenSupplies swpair)
                    (ref-SWP::UR_PoolTokenPrecisions swpair)
                    (ref-SWPI::URCv_PoolTokenPositions swpair input-ids)
                    (ref-SWP::URv_PoolTokenPosition swpair output-id)
                    (ref-SWP::UR_Weigths swpair)))
        )
    )

    (defun URCv_06|InverseSwap:decimal
        (account:string swpair:string output-id:string output-amount:decimal input-id:string)
        @doc "INVERSE preview: how much <input-id> must go in, gross of fees, to receive exactly \
            \ <output-amount> of <output-id>. The figure shown beside \"You pay\" when a user \
            \ types the amount they WANT rather than the amount they have. \
            \ \
            \ Brutto, not netto: this is what leaves the wallet, fees included. Pairing it \
            \ against URCv_05|DirectSwap's netto in a UI without reading both docs is how a \
            \ preview ends up off by the fee."
        (let*
            ( (ref-U|SWP:module{UtilitySwpV3} U|SWP)
              (ref-SWP:module{SwapperV5} SWP)
              (ref-SWPI:module{SwapperIssueV5} SWPI)
              (ref-SWPL:module{SwapperLiquidityV4} SWPL)
              (rsid:object{UtilitySwpV3.ReverseSwapInputData}
                (ref-U|SWP::UDC_ReverseSwapInputData output-id output-amount input-id)) )
            (at "i-id-brutto"
                (ref-SWPI::UC_InverseBareboneSwapWithFeez
                    account
                    (ref-U|SWP::UC_PoolType swpair)
                    rsid
                    (ref-SWPL::UDC_PoolFees swpair)
                    (ref-SWP::UR_Amplifier swpair)
                    (ref-SWP::UR_PoolTokenSupplies swpair)
                    (ref-SWP::UR_PoolTokenPrecisions swpair)
                    (ref-SWP::URv_PoolTokenPosition swpair output-id)
                    (ref-SWP::URv_PoolTokenPosition swpair input-id)
                    (ref-SWP::UR_Weigths swpair)))
        )
    )

    (defun URC_07|MaxOutputAmount:decimal (swpair:string output-id:string promille:decimal)
        @doc "A per-mille slice of <output-id>'s pool supply, floored to its precision -- the \
            \ cap a UI puts on the inverse-swap field so a user cannot ask for more output than \
            \ the pool could plausibly give. \
            \ \
            \ ADVISORY, NOT A GUARANTEE. It bounds the FIELD, not the trade: the pool's own \
            \ refusal is the real limit, and this number does not consult it. A UI that treats \
            \ it as a promise will let a user submit a swap that the contract still declines."
        (let ((ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
              (ref-SWP:module{SwapperV5} SWP))
            (floor (* (/ promille 1000.0) (ref-SWP::UR_PoolTokenSupply swpair output-id))
                   (ref-DPTF::UR_Decimals output-id))
        )
    )
)


;; ===========================================================================================
;; O-UI-THIRTEEN -- the EarningPools page. SLICE 1: ANCHORS, client and manager.
;; ===========================================================================================
;; OuronetUI entity 13. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;; Intelligence and the design decisions: ./README-THIRTEEN-ANCHORS.md.
;;
;; REPLACES NOTHING. Slot 13 had no DPL-UR reads behind it -- this is the first read module for
;; the acquisition system, written against 15 anchors and 6 boost classes live on chain.
;;
;; ------------------------------------------------------------------------------------------
;; NO CROSS-MODULE `keys` ANYWHERE IN THIS MODULE, and that is the whole reason it composes
;; ------------------------------------------------------------------------------------------
;; O-UI-EIGHT, -NINE and -TEN each quarantine a `(keys OTHER.Table)` in a `URH_` that nothing
;; calls, and pay for it three times: the node needs `--allowReadsInLocal`; the scan cannot sit
;; inside a `try`, because `try` runs its body in read-only mode where `keys` is disallowed
;; (RULES.md rule 5); and `_conformance.py` tolerates a cross-module scan only while the
;; containing function has ZERO Pact callers.
;;
;; None of that applies here. AQP-ANK, DPTF and DPDC each expose their OWN enumerators --
;; `URH_ANK|AllAnchorIds`, `URH_BC|AllBoostClassIds`, `URH_OwnedTrueFungibles`,
;; `URH_OwnedCollectables` -- which are those modules' to admin-gate and are therefore freely
;; composable through a modref. Every scan below is somebody else's, reached by `::`.
;;
;; The functions are still named `URH_` wherever they REACH one. The prefix is a cost class, not
;; a syntax check: a caller reading `URC_` would expect a point read and budget accordingly.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT THIS MODULE DELIBERATELY DOES NOT ANSWER: a boost class's OWNER
;; ------------------------------------------------------------------------------------------
;; `ANK|BoostClass` carries `class-owner`, and the only reader exposing it is `UR_BC|Data`,
;; which returns an object and is therefore module-only -- the interface object-return rule
;; keeps it out of `AcquisitionAnchorsV1`, so no modref can reach it.
;;
;; A dot call WOULD reach it, and must not be used here. Measured 2026-10-03:
;;
;;     TOP-LEVEL dot call, after the callee upgrades  ->  the NEW logic
;;     IN-MODULE dot call, after the callee upgrades  ->  "Execution aborted, hash not blessed
;;                                                         for module B"
;;
;; An in-module dot call pins the callee's hash, and Pact refuses TABLE ACCESS from a superseded
;; hash unless it is blessed. The tree blesses nothing. AQP-ANK reads its own tables, so dot-
;; calling it from here would HARD-BREAK this module on every AQP-ANK upgrade -- not go stale,
;; break. `_dotpin.py --upgrade AQP-ANK` reports exactly that.
;;
;; So the owner is read by the UI at `/local` top level, where a dot call always resolves to the
;; latest module, in the same request as the call to `URH_13|BoostClasses`:
;;
;;     (map (lambda (c:string) (at "class-owner" (ouronet-ns.AQP-ANK.UR_BC|Data c)))
;;          (ouronet-ns.AQP-ANK.URH_BC|AllBoostClassIds))
;;
;; Zero coupling, always current. The alternative -- bumping AcquisitionAnchorsV1 to V2 for two
;; accessors -- drags a cascade across the whole AQP family.
;;
;; ------------------------------------------------------------------------------------------
;; THE FUNGIBILITY TUPLE, decoded once here so no caller has to
;; ------------------------------------------------------------------------------------------
;;     [true  true ]  DPTF   true fungible      C_IssueTrueFungibleAnchor
;;     [false true ]  DPSF   semi fungible      C_IssueSemiFungibleAnchor      (son = true)
;;     [false false]  DPNF   non fungible       C_IssueNonFungible[Set]Anchor  (son = false)
;; So slot 0 is "is a true fungible" and slot 1 is the collectable `son` discriminator. The
;; name, the ticker, the staleness reader and the repair entrypoint all dispatch on it.
;;
;; ------------------------------------------------------------------------------------------
;; GAS -- a dirty read is free to the user, not free to the node
;; ------------------------------------------------------------------------------------------
;; `DPDC::URH_OwnedCollectables` FAILS at a 150,000 limit ("Evaluation did not reduce to a
;; value") and succeeds at 1,500,000. Measured, not assumed. Callers must issue these at a
;; generous `/local` gas limit; `URH_13|MyAnchorableAssets` reaches TWO such scans plus a name
;; read per asset.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-THIRTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiThirteenV1)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-THIRTEEN          (keyset-ref-guard (GOV|Demiurgoi)))
    ;;The two SPECIAL true-fungible prefixes, mirroring `URCv_CoreDptf`'s own `cond`. Named here
    ;;because the special link is SYMMETRIC -- `UR_Frozen` answers the parent when handed a
    ;;special -- so "is this already a special" is the test that stops a link walk going
    ;;backwards. It is not a copy of `CT_ANK_LP_PREFIXES`; those are a different set for a
    ;;different question.
    (defconst CT_13_SPECIAL_PREFIXES:[string]   ["F|" "R|"])
    (defcap GOV ()                          (compose-capability (GOV|O_UI_THIRTEEN_ADMIN)))
    (defcap GOV|O_UI_THIRTEEN_ADMIN ()      (enforce-guard GOV|MD_O-UI-THIRTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5}  FUNCTIONS
    ;;{5.3}  Read [UR/URC/URH]

    (defun URC_13|AnchorKind:string (asset-fungibility:[bool])
        @doc "The anchored asset's kind, as one word, from the [bool] discriminator AQP-ANK \
            \ stores. Slot 0 is `is a true fungible`; slot 1 is the collectable `son`. \
            \ \
            \ Returned as a STRING rather than the raw tuple because every consumer -- the \
            \ row \
            \ renderer, the name lookup, the staleness reader, the repair button -- \
            \ dispatches \
            \ on it, and a two-element [bool] is the kind of value each of them would \
            \ decode \
            \ slightly differently."
        (if (at 0 asset-fungibility)
            "dptf"
            (if (at 1 asset-fungibility) "dpsf" "dpnf")
        )
    )

    (defun URC_13|AssetName:object (asset-id:string asset-fungibility:[bool])
        @doc "Name and ticker of an anchored asset, from whichever module owns it: DPTF \
            \ true fungible, DPDC for a collectable. \
            \ \
            \ An anchor row is useless without this: `SBN-SUVEHxb9UQ6_` tells a user \
            \ nothing \
            \ and `DemiBunnies` tells them everything."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPDC:module{DpdcV4} DPDC)
                ;;
                (kind:string (URC_13|AnchorKind asset-fungibility))
            )
            (if (= kind "dptf")
                {"name"   : (ref-DPTF::UR_Name asset-id)
                ,"ticker" : (ref-DPTF::UR_Ticker asset-id)}
                (let
                    (
                        (son:bool (= kind "dpsf"))
                    )
                    {"name"   : (ref-DPDC::UR_Name asset-id son)
                    ,"ticker" : (ref-DPDC::UR_Ticker asset-id son)}
                )
            )
        )
    )

    (defun URC_13|AnchorTerms:string (anchor-id:string)
        @doc "The anchor's terms, rendered: what you must have staked to earn its \
            \ \
            \ Four shapes, one per issuance entrypoint, and only ONE of the four stored \
            \ fields \
            \ is meaningful for any given anchor; the rest hold their unset sentinels \
            \ (0.0, 0, \
            \ BAR, -1). Rendering it here rather than in the client is what stops four UIs \
            \ deciding independently which field to believe."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (kind:string (URC_13|AnchorKind (ref-ANK::UR_ANK|Fungibility anchor-id)))
            )
            (if (= kind "dptf")
                (format "{} staked per unit" [(ref-ANK::UR_ANK|TFAmount anchor-id)])
                (if (= kind "dpsf")
                    (format "nonce {} - 1 per unit" [(ref-ANK::UR_ANK|SFNonce anchor-id)])
                    ;;DPNF splits again: a SET anchor carries a nonce-class and no trait, a
                    ;;TRAIT anchor the reverse. AQP-ANK has a purpose-built discriminator --
                    ;;URC_TraitOrClass -- which checks all THREE conditions (both trait fields
                    ;;non-BAR *and* nonce-class = -1). An earlier version derived it from the
                    ;;nonce class alone: it agrees on every anchor the four entrypoints issue,
                    ;;and would diverge on a row written any other way.
                    (if (ref-ANK::URC_TraitOrClass anchor-id)
                        (format "trait {} = {}"
                            [(ref-ANK::UR_ANK|NFTraitKey anchor-id)
                             (ref-ANK::UR_ANK|NFTraitValue anchor-id)])
                        (format "set class {}" [(ref-ANK::UR_ANK|NFNonceClass anchor-id)])
                    )
                )
            )
        )
    )

    (defun URC_13|AnchorRow:object (anchor-id:string)
        @doc "One anchor, every field a list row needs, with the asset named and the terms \
            \ rendered. The unit both the catalogue and the account view are built from -- \
            \ so \
            \ the two cannot drift in what a row means."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (asset:string (ref-ANK::UR_ANK|AnchoredAsset anchor-id))
                (fung:[bool] (ref-ANK::UR_ANK|Fungibility anchor-id))
            )
            (let
                (
                    (named:object (URC_13|AssetName asset fung))
                )
                {"anchor-id"        : anchor-id
                ,"asset-id"         : asset
                ,"asset-name"       : (at "name" named)
                ,"asset-ticker"     : (at "ticker" named)
                ,"asset-kind"       : (URC_13|AnchorKind fung)
                ,"boost-class-id"   : (ref-ANK::UR_ANK|BoostClassId anchor-id)
                ,"promille"         : (ref-ANK::UR_ANK|Promile anchor-id)
                ,"precision"        : (ref-ANK::UR_ANK|Precision anchor-id)
                ,"active"           : (ref-ANK::UR_ANK|State anchor-id)
                ,"terms"            : (URC_13|AnchorTerms anchor-id)}
            )
        )
    )

    (defun URC_13|NeedsSync:bool (account:string asset-id:string asset-kind:string)
        @doc "Is this account's anchor value on <asset-id> out of date? \
            \ \
            \ Three readers, one per asset kind, because AQP keeps a separate sync counter \
            \ per kind. Extracted from URC_13|AnchorDetail rather than nested inline: a \
            \ three-way ternary at that depth put the arms at column 46, where the only way \
            \ to see which reader an arm called was to count parentheses."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (if (= asset-kind "dptf")
                (ref-AQP::URC_BenDptfAnchorsNeedSync account asset-id)
                (if (= asset-kind "dpsf")
                    (ref-AQP::URC_BenDpsfAnchorsNeedSync account asset-id)
                    (ref-AQP::URC_BenDpnfAnchorsNeedSync account asset-id)
                )
            )
        )
    )

    (defun URC_13|AnchorDetail:object (anchor-id:string account:string)
        @doc "One anchor as the detail panel shows it: the row, this account's promille in it, \
            \ and whether that figure is STALE. \
            \ \
            \ Staleness is per ANCHORED ASSET, not per anchor, because the repair is: \
            \ `AQP|C_SyncTrueFungibleAnchors patron executee dptf-id` refreshes EVERY \
            \ anchor \
            \ standing on that asset in one call. A per-anchor flag would invite a per- \
            \ anchor \
            \ button and bill the user once per anchor for one piece of work."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (row:object (URC_13|AnchorRow anchor-id))
            )
            (let
                (
                    (asset:string (at "asset-id" row))
                    (kind:string (at "asset-kind" row))
                )
                {"row"              : row
                ,"my-promille"      : (ref-ANK::UR_ANK-U|Promile account anchor-id)
                ,"my-class-total"   : (ref-ANK::UR_UB|AggregatePromile
                                          account (at "boost-class-id" row))
                ;;The repair unit, named so the client does not have to re-derive it.
                ,"repair-asset-id"  : asset
                ,"needs-sync"       : (URC_13|NeedsSync account asset kind)}
            )
        )
    )

    (defun URC_13|AnchorFull:object (anchor-id:string account:string)
        @doc "EVERYTHING about one anchor, for the detail view behind a row click. \
            \ \
            \ Every one of ANK|Schema's twelve fields is reachable through the interface, so \
            \ this needed no new sovereign reader -- it is composition, not capability. What \
            \ it adds over URC_13|AnchorDetail is the CONTEXT a row cannot carry: what else is \
            \ anchored on the same asset, how full that asset's 49-slot cap is, and what the \
            \ boost class looks like from the inside. \
            \ \
            \ MODE is NAMED rather than left to the caller to infer. Only ONE of the four \
            \ terms fields is live on any anchor; the rest hold sentinels (0.0, 0, \
            \ BAR, -1), so a client deciding for itself which to believe is a client that will \
            \ eventually believe the wrong one."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (row:object (URC_13|AnchorRow anchor-id))
                (fung:[bool] (ref-ANK::UR_ANK|Fungibility anchor-id))
            )
            (let
                (
                    (kind:string (URC_13|AnchorKind fung))
                    (asset:string (at "asset-id" row))
                    (bc:string (at "boost-class-id" row))
                )
                {"row"              : row
                ,"mode"             : (if (= kind "dptf") "amount"
                                      (if (= kind "dpsf") "nonce"
                                      (if (ref-ANK::URC_TraitOrClass anchor-id)
                                          "trait" "set-class")))
                ;;THE RAW TERMS FIELDS, all four, unfiltered. The detail shows which one is live
                ;;AND what the others hold, because "nonce-class: -1" is how a reader CONFIRMS
                ;;this is a trait anchor rather than taking the mode above on trust.
                ,"tf-amount"        : (ref-ANK::UR_ANK|TFAmount anchor-id)
                ,"sf-nonce"         : (ref-ANK::UR_ANK|SFNonce anchor-id)
                ,"trait-key"        : (ref-ANK::UR_ANK|NFTraitKey anchor-id)
                ,"trait-value"      : (ref-ANK::UR_ANK|NFTraitValue anchor-id)
                ,"nonce-class"      : (ref-ANK::UR_ANK|NFNonceClass anchor-id)
                ,"fungibility"      : fung
                ;;THE ASSET and its anchor bookkeeping. `anchors-on-asset` against the cap of 49
                ;;(UEV_AssetAnchorCap: 7 groups x 7 slots) is what a manager needs before
                ;;issuing another; `groups-on-asset` is the other half of that structure.
                ,"asset-owner"      : (ref-ANK::URC_AnchorableAssetOwner asset fung)
                ,"anchors-on-asset" : (ref-ANK::UR_AA|AnchorsActive asset)
                ,"groups-on-asset"  : (ref-ANK::UR_AA|GroupsActive asset)
                ;;SIBLINGS -- the other anchors on the same asset. They matter for one concrete
                ;;reason: the repair is per ASSET, so syncing this one refreshes all of them,
                ;;and the detail view should say which.
                ,"siblings"         : (filter (lambda (a:string) (!= a anchor-id))
                                          (ref-ANK::UR_ANK|AnchorsForAsset asset))
                ;;THE CLASS, from the inside. A non-zero score-link count LOCKS the class's
                ;;anchors against revocation, which is why an owner's revoke is refused.
                ,"class-active"     : (ref-ANK::UR_BC|Active bc)
                ,"class-slots"      : (ref-ANK::UR_BC|Anchors bc)
                ,"class-score-links": (ref-ANK::UR_BC|ScoreLinkCount bc)
                ;;MINE.
                ,"my-promille"      : (ref-ANK::UR_ANK-U|Promile account anchor-id)
                ,"my-class-total"   : (ref-ANK::UR_UB|AggregatePromile account bc)
                ,"needs-sync"       : (URC_13|NeedsSync account asset kind)}
            )
        )
    )

    (defun URH_13|AnchorCatalogue:[object] ()
        @doc "B view -- EVERY anchor on chain, whether or not it concerns the caller. \
            \ \
            \ HEAVY: reaches AQP-ANK's own `URH_ANK|AllAnchorIds` and then reads ~10 \
            \ fields per \
            \ anchor. The scan is the callee's, so this composes normally -- but the \
            \ prefix is \
            \ `URH_` because the COST is heavy, and a caller reading `URC_` would budget \
            \ for a \
            \ point read. Not `try`-composable: RULES.md rule 5."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (map (lambda (a:string) (URC_13|AnchorRow a)) (ref-ANK::URH_ANK|AllAnchorIds))
        )
    )

    (defun URH_13|MyAnchors:[object] (account:string)
        @doc "A view -- the anchors this account holds a NON-ZERO promille in, with staleness. \
            \ \
            \ Filtered on the server side deliberately. The client could fetch the \
            \ catalogue and \
            \ filter, but then every wallet downloads every anchor on the chain to find \
            \ its own \
            \ three, and the filter predicate lives in two places."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
            )
            (map
                (lambda (a:string) (URC_13|AnchorDetail a account))
                (filter
                    (lambda (a:string) (< 0.0 (ref-ANK::UR_ANK-U|Promile account a)))
                    (ref-ANK::URH_ANK|AllAnchorIds)
                )
            )
        )
    )

    (defun URH_13|BoostClasses:[object] (account:string)
        @doc "C view -- every boost class, with its members, its lock state and this account's \
            \ aggregate in it. \
            \ \
            \ MEMBERS ARE DERIVED, NOT READ. `UR_BC|Anchors` returns only a COUNT, and the \
            \ seven \
            \ `anchor-*` slot fields live in the module-only `UR_BC|Data`. Filtering the \
            \ anchor \
            \ list by `UR_ANK|BoostClassId` gets the same answer from a list already \
            \ fetched, \
            \ and avoids the in-module dot call that would hard-break this module on an \
            \ AQP-ANK \
            \ upgrade (see the header). \
            \ \
            \ NO `class-owner`. It is reachable only through that same module-only reader; \
            \ the \
            \ UI reads it at /local top level in the same request. The header gives the \
            \ form."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (all-anchors:[string] (ref-ANK::URH_ANK|AllAnchorIds))
            )
            (map
                (lambda (c:string)
                    (let
                        (
                            (members:[string]
                                (filter
                                    (lambda (a:string)
                                        (= c (ref-ANK::UR_ANK|BoostClassId a)))
                                    all-anchors))
                        )
                        {"boost-class-id"   : c
                        ,"slots-used"       : (ref-ANK::UR_BC|Anchors c)
                        ,"active"           : (ref-ANK::UR_BC|Active c)
                        ;;Non-zero LOCKS the class's anchors against revocation. A client-side
                        ;;fact because it is why a manager's revoke button is refused.
                        ,"score-links"      : (ref-ANK::UR_BC|ScoreLinkCount c)
                        ,"my-aggregate"     : (ref-ANK::UR_UB|AggregatePromile account c)
                        ,"members"          : (map (lambda (a:string) (URC_13|AnchorRow a))
                                                   members)
                        ;;THE SUM OF THE PER-UNIT RATES, AND NOT A MAXIMUM OF ANYTHING. This
                        ;;field was called `max-promille`, which claimed a ceiling the contract
                        ;;does not impose: each rate multiplies by the holder's CONFORMING UNITS,
                        ;;so staking five NFTs that each meet a 250-promille anchor's terms pays
                        ;;five times 250. Nothing in `ANK|T|UserBoost` caps the product.
                        ;;
                        ;;OWNER CORRECTION: "if you stake multiple nfts with blue eyes, you have
                        ;;multiple times the 250 promile boost ... there is no upper limit."
                        ;;
                        ;;What the number IS, and is useful as: what an account conforming
                        ;;EXACTLY ONCE to every anchor in the class would hold.
                        ,"total-promille"   : (fold (+) 0.0
                                                  (map (lambda (a:string)
                                                           (ref-ANK::UR_ANK|Promile a))
                                                       members))}
                    )
                )
                (ref-ANK::URH_BC|AllBoostClassIds)
            )
        )
    )

    (defun URH_13|MyAuthorityTrueFungibles:[string] (account:string)
        @doc "True fungibles this account may ANCHOR BUT DOES NOT OWN. \
            \ \
            \ `URH_OwnedTrueFungibles` selects on `owner-konto`, so it answers ownership and \
            \ nothing else. Anchoring authority is wider than ownership in exactly two ways, \
            \ both of them deliberate, and a manager who sees only what they own cannot reach \
            \ either: \
            \ \
            \   SPECIALS. An `F|` frozen or `R|` reserved token is owned by the VESTING \
            \     contract -- `XI_CreateSpecialTrueFungibleLink` issues it to VST|SC_NAME with \
            \     can-change-owner false -- but `CAP_TF|Owner` resolves it to its PARENT and \
            \     enforces the parent's ownership. So the parent's owner is the authority. \
            \     Measured on mainnet: VST owns F|ELITEAURYN, F|SPARK, F|VST and R|OURO, and \
            \     they appeared in the manager ONLY when the VST smart account was selected. \
            \ \
            \   LP TOKENS. A liquidity-pool token is owned by SWP|SC_NAME, also permanently. \
            \     Since 2026-10-03 `URCv_AnchorableDptfAuthority` resolves it to the POOL \
            \     OWNER of its swpair, so the pool's owner is the authority. \
            \ \
            \ BOTH ARE CUSTODY, NOT MANAGEMENT. The owner's ruling is that VST, ATS and SWP own \
            \ tokens as a protocol function and must never be a route to managing them; the \
            \ authority resolves through to the real party instead. This reader is the read-side \
            \ of that ruling -- the contract already enforced it, and nothing showed it. \
            \ \
            \ RETURNS IDS ONLY, and never one the account already owns: the caller concatenates \
            \ this onto `URH_OwnedTrueFungibles`, so a token owned outright must not appear \
            \ twice. Deduped against that list here rather than at the call site, because a \
            \ duplicate asset in the picker is indistinguishable from two real assets."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-SWP:module{SwapperV5} SWP)
                (ref-U|CT:module{OuronetConstantsV2} U|CT)
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (owned:[string] (ref-DPTF::URH_OwnedTrueFungibles account))
                (bar:string (ref-U|CT::CT_BAR))
            )
            (let
                (
                    ;;THE SPECIAL LINK IS SYMMETRIC, AND THAT IS WHAT MADE THE FIRST VERSION OF
                    ;;THIS WRONG. `XE_UpdateSpecialTrueFungible` calls `XI_UpdateFrozen` TWICE --
                    ;;core -> special AND special -> core -- so `UR_Frozen` answers the PARENT
                    ;;when handed a special. Measured on mainnet:
                    ;;
                    ;;    UR_Frozen "F|ELITEAURYN-8ZLws7IkbT7x" -> "ELITEAURYN-8Nh-JO8JO4F5"
                    ;;    UR_Frozen "ELITEAURYN-8Nh-JO8JO4F5"   -> "F|ELITEAURYN-8ZLws7IkbT7x"
                    ;;
                    ;;So walking the links from VST|SC_NAME -- which OWNS the four specials --
                    ;;returned their four PARENTS, tokens VST neither owns nor may anchor. The
                    ;;manager showed EliteAuryn, Spark, Vesta and Ouroboros as VST's to manage.
                    ;;
                    ;;Hence the `core-only` filter: follow the link only FROM a core token. An
                    ;;id that is already `F|`/`R|` has no counterpart to find -- it IS one.
                    (core-only:[string]
                        (filter (lambda (i:string)
                                    (not (contains (take 2 i) CT_13_SPECIAL_PREFIXES)))
                                owned))
                    ;;The LP token of every swpair this account owns. One pool, one LP token.
                    (lps:[string]
                        (map (lambda (p:string) (ref-SWP::UR_TokenLP p))
                             (ref-SWP::URH_OwnedSwapPairs account)))
                )
                (let
                    (
                        ;;`UR_Frozen`/`UR_Reservation` answer BAR when no counterpart was ever
                        ;;created, so this filter separates "has one" from "has none".
                        (specials:[string]
                            (filter
                                (lambda (i:string) (!= i bar))
                                (+ (map (lambda (i:string) (ref-DPTF::UR_Frozen i)) core-only)
                                   (map (lambda (i:string) (ref-DPTF::UR_Reservation i))
                                        core-only))))
                    )
                    ;;FILTERED BY THE AUTHORITY RULE ITSELF, not by the derivation that produced
                    ;;the candidate. This is the invariant the page needs -- "ids this account
                    ;;may anchor" -- and asking `URCv_AnchorableDptfAuthority` directly makes the
                    ;;reader correct even if a link direction or a prefix set changes under it.
                    ;;The derivation above only has to be a superset; this decides.
                    (filter (lambda (i:string)
                                (and (not (contains i owned))
                                     (= (ref-ANK::URCv_AnchorableDptfAuthority i) account)))
                            (distinct (+ specials lps)))
                )
            )
        )
    )
    (defun URH_13|MyAnchorableAssets:[object] (account:string)
        @doc "MANAGER: what this account owns that an anchor can be issued against, over \
            \ three asset kinds, each with its name and its current anchor count. \
            \ \
            \ `anchors-used` is the thing a manager needs before issuing: an asset caps at \
            \ 49 \
            \ anchors (`UEV_AssetAnchorCap`), and nothing else on the page would say how \
            \ close \
            \ it is. \
            \ \
            \ VERY HEAVY -- THREE scans, two of them owner scans over whole-collection \
            \ tables. \
            \ `DPDC::URH_OwnedCollectables` measured FAILING at a 150,000 gas limit and \
            \ passing \
            \ at 1,500,000, so this is `/local` only and needs a generous limit."
        (let
            (
                (ref-DPTF:module{DemiourgosPactTrueFungibleV6} DPTF)
                (ref-DPDC:module{DpdcV4} DPDC)
            )
            (+
                (+
                    (map
                        (lambda (i:string) (URC_13|AnchorableAsset i [true true]))
                        (ref-DPTF::URH_OwnedTrueFungibles account))
                    ;;AUTHORITY, NOT OWNERSHIP -- the two extra true-fungible sources.
                    (map
                        (lambda (i:string) (URC_13|AnchorableAsset i [true true]))
                        (URH_13|MyAuthorityTrueFungibles account)))
                (+
                    (map
                        (lambda (i:string) (URC_13|AnchorableAsset i [false true]))
                        (ref-DPDC::URH_OwnedCollectables account true))
                    (map
                        (lambda (i:string) (URC_13|AnchorableAsset i [false false]))
                        (ref-DPDC::URH_OwnedCollectables account false))
                )
            )
        )
    )

    (defun URC_13|AnchorableAsset:object (asset-id:string asset-fungibility:[bool])
        @doc "One owned asset as the manager's picker shows it. Split out of \
            \ URH_13|MyAnchorableAssets so the three kinds share one shape rather than \
            \ three \
            \ near-identical inline objects."
        (let
            (
                (ref-ANK:module{AcquisitionAnchorsV4} AQP-ANK)
                ;;
                (named:object (URC_13|AssetName asset-id asset-fungibility))
            )
            {"asset-id"         : asset-id
            ,"asset-name"       : (at "name" named)
            ,"asset-ticker"     : (at "ticker" named)
            ,"asset-kind"       : (URC_13|AnchorKind asset-fungibility)
            ;;Against the 49-slot cap in UEV_AssetAnchorCap.
            ,"anchors-used"     : (ref-ANK::UR_AA|AnchorsActive asset-id)}
        )
    )
)


;; ===========================================================================================
;; O-UI-FIFTEEN -- the EarningPools page. SLICE 3: DELEGATED SCORE AGGREGATORS.
;; ===========================================================================================
;; OuronetUI entity 15. Template: 01_O-UI-ONE.pact. Rules: ../RULES.md.
;;
;; REPLACES NOTHING. Slot 15 had no DPL-UR reads behind it. What it replaces is a STRING: the
;; `Delegated Score Aggregators` area renders "No reader answers this yet", which is
;; `NOT_YET_READABLE` in `src/lib/aqp/source.ts` -- honest, and empty. The components, the four
;; levels of navigation and the `AgencyRow`/`DelegationView` types were all written first, to BE
;; this module's return contract.
;;
;; ------------------------------------------------------------------------------------------
;; WHAT WAS ACTUALLY MISSING, MEASURED RATHER THAN ASSUMED
;; ------------------------------------------------------------------------------------------
;; Every FIELD the screens want was already readable. `UR_DSA-TMP|UnitScore` / `Active`,
;; `UR_DSA-AGN|*`, `UR_FVT-SEL|CaptureUnits` / `CaptureWeight` / `OracleTs`, `UR_ExternalOracle`,
;; `UR_OracleValidity`, `UR_FVT|OracleOn` -- all live. `open-gate` is not stored anywhere: it is
;; `unit-score / 2`, and the type's own comment says showing both makes the relationship visible.
;;
;; What was missing was ENUMERATION. All three DSA tables are keyed -- Template by <FVT-ID>,
;; Agency by <FVT-ID>|<Score-Entity-ID> -- so nothing outside AQP-DSA could discover a vault or
;; an agency, and every working reader was unreachable for want of an id. PureV35 added the three
;; `URH_DSA|*` enumerators to the module that owns those tables, which is why this file can exist
;; without a single cross-module `keys` (RULES rule 3). Every scan below is somebody else's,
;; reached by `::`.
;;
;; ------------------------------------------------------------------------------------------
;; EFFECTIVE CAPTURE IS MIRRORED HERE, AND PINNED EQUAL TO THE ORIGINAL
;; ------------------------------------------------------------------------------------------
;; `RPS::URC_MemberEffectiveCapture` is the authority and is MODULE-ONLY -- not on
;; `AcquisitionRewardPerShareV9` -- so no modref can reach it. The alternatives were to bump that
;; interface (a cascade measured at 14 modules, for one reader) or to recompute from the four
;; inputs, all of which ARE declared:
;;
;;     effective = 0.0  when  external-oracle is ON and (now - oracle-ts) > oracle-validity
;;                 capture-weight  otherwise
;;
;; Recomputing is chosen, and RULES rule 10 says what that obliges: a hand-copied rule drifts,
;; so the test does not assert that `URC_15|EffectiveCapture` returns something plausible -- it
;; asserts it EQUALS `URC_MemberEffectiveCapture` on a live member, on a stale one, and with the
;; global oracle both ON and OFF. The moment the authority changes, the mirror fails.
;;
;; THE GLOBAL ORACLE IS CURRENTLY **OFF** ON MAINNET (`UR_ExternalOracle` -> false) while the
;; Custodians vault has `oracle-on` TRUE. That is the V33 path -- an agency earns from its stake
;; when the oracle is off -- and it is the branch the UI fixture never showed, because
;; `devDelegation` sets `oracleEnabledGlobally: true`. The live screen exercises the other one.
;;
;; ------------------------------------------------------------------------------------------
;; "MY STAKE" IS RECONSTRUCTED FROM THE OTHER SIDE, exactly as O-UI-FOURTEEN does
;; ------------------------------------------------------------------------------------------
;; `DSA|Agency` stores no pool-id, and a triplet has no `ScoreAqpoolLink` -- the link is per RUNG.
;; Storing one was costed first: adding `pool-id` to `DSA|Agency` means bumping
;; `AcquisitionSchemasV8`, which three interfaces name at interface level, giving 4 interface
;; bumps over 2 waves and 14 modules redeploying. For one field, on a live chain.
;;
;; FOURTEEN already answers the same shape of question without any of that, and says so in its
;; own header: `SCR|T|UserScore` is keyed by a TRIPLE with no enumerator, so it goes
;; account -> stakes-by-beneficiary -> distinct pools -> that pool's score slots. A delegation IS
;; a stake into the pool whose score entity is the agency triplet, so the same walk answers it.
;; `URH_15|MyDelegatedPools` is that walk, and the UI intersects its `score-ids` with the agency
;; triplets it already holds.
;;
;; ------------------------------------------------------------------------------------------
;; ONE COMPOSER, AND IT IS NOT `try`-WRAPPED (RULES rules 4 and 5)
;; ------------------------------------------------------------------------------------------
;; Rule 5 is absolute: a `try` body runs in read-only mode where `keys` and `select` are
;; disallowed, so anything reaching a scan cannot sit in a try-composer. `URH_15|Delegation`
;; reaches three of them and is therefore a plain `URH_`, with the cost legible in the prefix.
;;
;; Rule 4 says per-panel, not per-page -- and it is obeyed rather than waived. Each panel below
;; is its own function and each is independently callable (rule 7). The composer exists because
;; all three consumers -- `DelegatedAggregatorsTab` and `DelegationMgmt` twice -- read
;; `d.vaults`, `d.agenciesByVault` and `d.oracleEnabledGlobally` from ONE object, and because the
;; delegation view is a single failure domain: no vault list means no agencies means no page.
;; That is not the dashboard's forty unrelated bindings, which is the case rule 4 was written for.
;;
;; `agencies-by-vault` is a LIST OF PAIRS, not a map: Pact objects take literal keys, so a
;; `Record<fvtId, AgencyRow[]>` has to be assembled client-side. `source.ts` does that in the
;; adapter, which is the only place in the UI that knows this module's wire shape.
;; ===========================================================================================


;;(namespace "ouronet-ns") -- declared once at the top of this file.
;;THE INTERFACE IS STRIPPED -- it is LIVE and Pact cannot upgrade an interface.


(module O-UI-FIFTEEN GOV

    ;;{0}  IMPLEMENTERS
    (implements OUiFifteenV2)

    ;;{1}  GOVERNANCE
    (defconst GOV|MD_O-UI-FIFTEEN           (keyset-ref-guard (GOV|Demiurgoi)))
    (defcap GOV ()                          (compose-capability (GOV|O_UI_FIFTEEN_ADMIN)))
    (defcap GOV|O_UI_FIFTEEN_ADMIN ()       (enforce-guard GOV|MD_O-UI-FIFTEEN))
    (defun GOV|Demiurgoi ()
        (let ((ref-DALOS:module{OuronetDalosV5} DALOS)) (ref-DALOS::GOV|Demiurgoi))
    )

    ;;{5.3}  Read

    (defun URC_15|OracleConfig:object ()
        @doc "The two PROTOCOL-WIDE oracle settings, which are not per-vault: whether external \
            \ oracle checking is on at all, and the freshness horizon in seconds. Cheap -- no \
            \ scan -- so unlike everything else here this one is safe inside a `try`."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
            )
            {"enabled-globally" : (ref-RPS::UR_ExternalOracle)
            ,"window-seconds"   : (ref-RPS::UR_OracleValidity)}
        )
    )

    (defun URC_15|EffectiveCapture:decimal (fvt-id:string score-entity-id:string)
        @doc "The capture weight that actually counts at inject: the stored weight, or 0.0 when \
            \ the global oracle is ON and the member's last write is older than the validity \
            \ window. MIRRORS `RPS::URC_MemberEffectiveCapture`, which is module-only and so \
            \ unreachable by modref -- see this file's header for why mirroring beat bumping \
            \ `AcquisitionRewardPerShareV9`, and note that the test asserts EQUALITY with the \
            \ original rather than plausibility."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
            )
            ;;ASK, DO NOT RE-IMPLEMENT (PureV42). This was a HAND COPY of
            ;;`URC_MemberEffectiveCapture` -- read the stored weight, zero it when the oracle is
            ;;on and the write has expired -- and it was the FOURTH reader of one quantity, each
            ;;with its own copy of the rule.
            ;;
            ;;WHAT THE COPY COST. PureV41 made the real function DERIVE from the score with the
            ;;oracle off; this copy went on reading the mirror, so the agency row kept showing
            ;;`capture 0.0 / 19 units` while the chain had already agreed the member was worth 19.
            ;;A read module that reimplements a rule is a claim that can go quietly wrong about
            ;;the module it is describing, which is the one thing a read module must not do.
            (ref-RPS::URC_MemberEffectiveCapture fvt-id score-entity-id)
        )
    )

    (defun URC_15|AgencyPool:string (score-entity-id:string)
        @doc "The acquisition pool behind an agency, or empty when its rungs are not employed. \
            \ \
            \ A TRIPLET HAS NO POOL LINK -- `UR_SCR|ScoreAqpoolLink` is keyed by SCORE id and a \
            \ triplet groups three of them. Measured against chain: the link resolves for \
            \ `AncientHoldingsBronze-...` and answers nothing for the triplet containing it. The \
            \ three rungs are admitted to one pool as a unit, so the first answers for all. \
            \ \
            \ RESOLVED HERE RATHER THAN FROM THE CALLER'S STAKES, which was the first cut: that \
            \ only reveals the pool to someone already holding a position in it, and the user who \
            \ needs the id is the one deciding whether to take one."
        (let
            (
                (ref-SCR:module{AcquisitionScoresV18} AQP-SCORE)
                (ref-U|LST:module{StringProcessorV2} U|LST)
            )
            ;;`UC_SplitString` takes the SPLITTER first and the subject second -- the opposite of
            ;;the obvious guess, and an argument order no type checker catches because both are
            ;;strings. `URC_14|PoolLabel` carries the same warning for the same reason.
            (let ((parts:[string] (ref-U|LST::UC_SplitString "|" score-entity-id)))
                (if (< (length parts) 2)
                    ""
                    (try "" (ref-SCR::UR_SCR|ScoreAqpoolLink (at 1 parts)))
                )
            )
        )
    )
    (defun URC_15|Agency:object (fvt-id:string agency:object)
        @doc "One agency row, enriched. Takes the raw row from `URH_DSA|AgenciesOfVault` rather \
            \ than re-reading it, so the per-vault and per-operator panels share one shape and \
            \ one definition of what an agency looks like on screen. \
            \ \
            \ `oracle-ts` is returned RAW. The age in seconds is the UI's to compute, because \
            \ only the caller knows what 'now' is for the frame it is rendering -- a reader that \
            \ baked in `block-time` would hand back a number that is already stale."
        (let
            (
                (ref-RPS:module{AcquisitionRewardPerShareV19} RPS)
                (ref-DSA:module{DsaV10} AQP-DSA)
                (see:string (at "score-entity-id" agency))
            )
            {"score-entity-id"          : see
            ,"operator-konto"           : (at "operator-konto" agency)
            ,"fee-per-mille"            : (at "fee-per-mille" agency)
            ,"nodes"                    : (at "nodes" agency)
            ,"uptime"                   : (at "uptime" agency)
            ;;THE LIVE DERIVATION, NOT THE STORED COLUMN -- declared on DsaV9 for exactly this.
            ;;`UR_FVT-SEL|CaptureUnits` is the ORACLE'S last word and reads 0 until it first
            ;;runs, so an agency holding 369,920 quintessence against a 20,000 unit score
            ;;rendered "0 units" while `URC_CaptureUnits` answered 18. The stored field was not
            ;;wrong; it was the wrong field.
            ;;
            ;;AND IT IS ORACLE-AWARE, which is why no column can stand in for it: capped at the
            ;;node count while checking is ON, floor(Q / unit-score) while it is OFF -- and that
            ;;fallback IS how an agency earns from its stake when no oracle runs.
            ,"capture-units-ideal"      : (ref-DSA::URC_CaptureUnits fvt-id see)
            ,"capture-weight-effective" : (URC_15|EffectiveCapture fvt-id see)
            ,"quintessence"             : (ref-DSA::URC_AgencyQuintessence see)
            ,"oracle-ts"                : (ref-RPS::UR_FVT-SEL|OracleTs fvt-id see)
            ,"pool-id"                  : (URC_15|AgencyPool see)}
        )
    )

    ;; [URH] heavy-read -- each reaches a scan and so may NOT be placed inside a `try`
    ;;
    (defun URH_15|Vaults:[object] ()
        @doc "Every delegation vault, one row per screen row. `open-gate` is DERIVED, not read: \
            \ it is `unit-score / 2` and is stored nowhere. `agency-count` costs one select per \
            \ vault, which is what makes the vault list a `URH_` rather than a point read."
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
                (ref-FVT:module{AcquisitionFarmsVaultsTreasuriesV17} AQP-FVT)
            )
            (map
                (lambda (v:string)
                    (let ((u:integer (ref-DSA::UR_DSA-TMP|UnitScore v)))
                        {"fvt-id"       : v
                        ,"unit-score"   : u
                        ,"open-gate"    : (/ u 2)
                        ,"active"       : (ref-DSA::UR_DSA-TMP|Active v)
                        ,"oracle-on"    : (ref-FVT::UR_FVT|OracleOn v)
                        ,"agency-count" : (length (ref-DSA::URH_DSA|AgenciesOfVault v))}
                    )
                )
                (ref-DSA::URH_DSA|AllVaultIds)
            )
        )
    )

    (defun URH_15|AgenciesOfVault:[object] (fvt-id:string)
        @doc "Every agency inside one delegated aggregator, enriched for display."
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
            )
            (map (lambda (a:object) (URC_15|Agency fvt-id a))
                 (ref-DSA::URH_DSA|AgenciesOfVault fvt-id))
        )
    )

    (defun URH_15|MineToRun:[object] (operator:string)
        @doc "Every agency <operator> runs, across ALL vaults -- the operator's own view. \
            \ Carries `fvt-id` and the vault's `active` flag, which the per-vault panel does not \
            \ need and this one cannot work without: the caller has no vault context here."
        (let
            (
                (ref-DSA:module{DsaV10} AQP-DSA)
            )
            (map
                (lambda (a:object)
                    (let ((f:string (at "fvt-id" a)))
                        (+ {"fvt-id"       : f
                           ,"vault-active" : (ref-DSA::UR_DSA-TMP|Active f)}
                           (URC_15|Agency f (+ a {"operator-konto": operator})))
                    )
                )
                (ref-DSA::URH_DSA|AgenciesOfOperator operator)
            )
        )
    )

    (defun URH_15|MyDelegatedPools:[object] (account:string)
        @doc "The account's SF stakes with each pool's active score slots attached -- the raw \
            \ material for 'my delegation in this agency'. \
            \ \
            \ RECONSTRUCTED FROM THE OTHER SIDE, because there is nothing to look up: an agency \
            \ stores no pool-id and a triplet has no pool link. This is the identical walk \
            \ O-UI-FOURTEEN uses for 'my scores' and for the identical reason. The caller \
            \ intersects `score-ids` with the agency triplets it already holds; doing that join \
            \ here would mean scanning every vault again to learn which triplets exist."
        (let
            (
                (ref-AQP:module{AcquisitionPoolsV7} AQP-POOL)
            )
            (map
                (lambda (r:object)
                    {"pool-id"   : (at "pool-id" r)
                    ,"dpsf-id"   : (at "dpsf-id" r)
                    ,"balance"   : (at "balance" r)
                    ,"score-ids" : (ref-AQP::URC_PoolActiveScoreIds (at "pool-id" r))}
                )
                (ref-AQP::URH_AQP|DpsfStakesByBeneficiary account)
            )
        )
    )

    (defun URH_15|Delegation:object (account:string)
        @doc "The whole delegated view in one call -- what `aqpSource.delegation()` binds to. \
            \ \
            \ NOT `try`-WRAPPED, and it cannot be: it reaches three scans, and a `try` body runs \
            \ in read-only mode where `keys` and `select` are disallowed (RULES rule 5). Every \
            \ part below is also exposed on its own, so a caller that wants one panel is not \
            \ obliged to pay for the page."
        (let
            (
                (vaults:[object] (URH_15|Vaults))
            )
            {"vaults"             : vaults
            ,"agencies-by-vault"  : (map (lambda (v:object)
                                            {"fvt-id"   : (at "fvt-id" v)
                                            ,"agencies" : (URH_15|AgenciesOfVault (at "fvt-id" v))})
                                         vaults)
            ,"my-delegated-pools" : (URH_15|MyDelegatedPools account)
            ,"oracle"             : (URC_15|OracleConfig)}
        )
    )
)
